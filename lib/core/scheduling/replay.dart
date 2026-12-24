import '../models/leech_action.dart';
import '../models/review_event.dart';
import 'ask.dart';
import 'fsrs.dart';
import 'skill_map.dart';
import 'skill_parameters.dart';

/// One review as the log keeps it: enough to replay it.
typedef LoggedReview = ({
  ProgressKey key,
  String deckId,
  DateTime at,
  int grade,
  Duration elapsed,
  String? answerGiven,
  String? script,
  Ask? asked,
  bool attempt,
});

/// What [replayReviews] gives.
typedef Replayed = ({
  List<ReviewEvent> events,
  Map<ProgressKey, FsrsState> states,
  List<ReviewEvent> scriptEvents,
  Map<ScriptKey, FsrsState> scriptStates,
});

/// The pairs of card and moment of [reviews] that count as studying, for
/// [SkillParameters.lastStudiedIn]: a learn attempt schedules nothing, so it
/// does not choose a language's parameters either.
Iterable<({String cardId, DateTime at})> studiesOf(
  Iterable<LoggedReview> reviews,
) => <({String cardId, DateTime at})>[
  for (final r in reviews)
    if (!r.attempt) (cardId: r.key.cardId, at: r.at),
];

/// Replays [reviews], in the order given, through [Fsrs.next]: every review
/// with its pair's state before and after it, and each pair's state at the
/// end (ADR-0005).
///
/// A pair reset in [effects] starts fresh at its reset: reviews before it
/// replay as they happened, the first one after it starts from a fresh
/// state, and a pair with no review since its reset has no state at the end.
/// An undone reset is not in [effects], so it changes nothing.
///
/// A learn attempt ([ReviewEvent.attempt]) gives its event and changes no
/// state (wiki, Plan-Learned-Rule).
///
/// With [skills], a right answer also counts in part for the skills it
/// implies, of the same card, where that pair has a state ([implyReview]).
/// Without, each pair is its own reviews alone: what the database's
/// `card_states` caches.
///
/// With [skills], the answers that read or write a script also make the
/// script skills (#556, #653, [scriptReview]): their reviews, [scriptEvents], and
/// their states, [scriptStates], kept apart from the word skills' because
/// they are never drilled or logged. Replaying the whole log rebuilds them,
/// so a learner with script-deck answers from before the skills existed
/// has them as if they had always been kept.
///
/// Each pair is scheduled with the parameters [parameters] gives its skill
/// in its language: the same for the whole log, so that the replay is
/// deterministic, and gives what recording each review with them gave.
Replayed replayReviews(
  Iterable<LoggedReview> reviews, {
  LeechEffects effects = LeechEffects.none,
  SkillMap? skills,
  SkillParameters? parameters,
}) {
  final chosen = parameters ?? SkillParameters.none;
  final all = reviews.toList();
  // A card whose only reviews are walkthrough views (a graded-0 `Ask.teach`
  // row, no answer ever) was never learned: it gets no state (owner,
  // 2026-11-16, "reset the old fake taught marks"). A card with any real
  // answer replays as it always did, its views included. The rows stay in the
  // log; replaying it again gives the same states.
  final answered = <String>{
    for (final review in all)
      if (review.asked != Ask.teach && !review.attempt) review.key.cardId,
  };
  final states = <ProgressKey, FsrsState>{};
  final restarted = <ProgressKey>{};
  final events = <ReviewEvent>[];
  final scriptStates = <ScriptKey, FsrsState>{};
  final scriptEvents = <ReviewEvent>[];
  for (final review in all) {
    final key = review.key;
    final resetAt = effects.resetAt(key);
    if (resetAt != null && review.at.isAfter(resetAt) && restarted.add(key)) {
      states.remove(key);
    }
    final before = states[key];
    final after = Fsrs.next(
      before,
      review.grade,
      now: review.at,
      rated: review.answerGiven == null,
      parameters: chosen.forPair(key),
    );
    final skipped =
        review.attempt ||
        (review.asked == Ask.teach && !answered.contains(key.cardId));
    if (!skipped) states[key] = after;
    if (skills != null && !skipped) {
      implyReview(states, skills, review, parameters: chosen);
      scriptReview(
        scriptStates,
        scriptEvents,
        skills,
        review,
        parameters: chosen,
      );
    }
    events.add(
      ReviewEvent(
        at: review.at,
        deckId: review.deckId,
        cardId: key.cardId,
        mode: key.mode,
        grade: review.grade,
        elapsed: review.elapsed,
        answerGiven: review.answerGiven,
        script: review.script,
        asked: review.asked,
        attempt: review.attempt,
        before: before,
        after: after,
      ),
    );
  }
  for (final key in effects.resets.keys) {
    if (!restarted.contains(key)) states.remove(key);
  }
  return (
    events: events,
    states: states,
    scriptEvents: scriptEvents,
    scriptStates: scriptStates,
  );
}

/// Counts [review] for the script skill [skills] says it feeds (#556,
/// #653), in [states], and as a review of that skill's own, in [events]:
/// the skill's pair, in its script, is reviewed as the word skill's is,
/// with the parameters of the script skill, so that the two schedules are
/// never one. In a script deck a full review; elsewhere the share
/// [SkillMap.scriptOf] gives ([Fsrs.partial]). A leech reset or set-aside
/// of the word skill's pair does not touch the script skills.
void scriptReview(
  Map<ScriptKey, FsrsState> states,
  List<ReviewEvent> events,
  SkillMap skills,
  LoggedReview review, {
  SkillParameters? parameters,
}) {
  final target = skills.scriptOf(review);
  if (target == null) return;
  final chosen = parameters ?? SkillParameters.none;
  final key = (
    cardId: review.key.cardId,
    mode: target.skill,
    script: target.script,
  );
  final before = states[key];
  final after = Fsrs.partial(
    before,
    review.grade,
    target.share,
    now: review.at,
    rated: review.answerGiven == null,
    parameters: chosen.forPair((cardId: key.cardId, mode: key.mode)),
  );
  states[key] = after;
  events.add(
    ReviewEvent(
      at: review.at,
      deckId: review.deckId,
      cardId: key.cardId,
      mode: key.mode,
      grade: review.grade,
      elapsed: review.elapsed,
      answerGiven: review.answerGiven,
      script: target.script,
      asked: review.asked,
      share: target.share,
      before: before,
      after: after,
    ),
  );
}

/// Credits [review], if right, in part to each skill [skills] says it
/// implies, of the same card, in [states] (ADR-0034). A pair with no state
/// is not started by it: it is new until it is asked itself. Each implied
/// pair moves with its own skill's [parameters].
void implyReview(
  Map<ProgressKey, FsrsState> states,
  SkillMap skills,
  LoggedReview review, {
  SkillParameters? parameters,
}) {
  if (review.grade < Fsrs.passingGrade) return;
  for (final MapEntry(key: mode, value: share)
      in skills
          .impliedBy(review.key.mode, review.deckId, cardId: review.key.cardId)
          .entries) {
    final key = (cardId: review.key.cardId, mode: mode);
    final state = states[key];
    if (state != null) {
      states[key] = Fsrs.implied(
        state,
        share,
        now: review.at,
        parameters: (parameters ?? SkillParameters.none).forPair(key),
      );
    }
  }
}

/// [event] as the log keeps it.
LoggedReview logged(ReviewEvent event) => (
  key: event.key,
  deckId: event.deckId,
  at: event.at,
  grade: event.grade,
  elapsed: event.elapsed,
  answerGiven: event.answerGiven,
  script: event.script,
  asked: event.asked,
  attempt: event.attempt,
);

/// [reviews] oldest first, keeping the order they were given in for a tie.
/// The log replays by time, not by when a row was written, so that a
/// backup's older history merged in (#20) takes its place.
List<LoggedReview> inTimeOrder(Iterable<LoggedReview> reviews) {
  final indexed = reviews.indexed.toList()
    ..sort((a, b) {
      final byTime = a.$2.at.compareTo(b.$2.at);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
  return <LoggedReview>[for (final (_, r) in indexed) r];
}

/// [actions] oldest first, keeping their order for a tie.
List<LeechAction> actionsInTimeOrder(Iterable<LeechAction> actions) {
  final indexed = actions.indexed.toList()
    ..sort((a, b) {
      final byTime = a.$2.at.compareTo(b.$2.at);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
  return <LeechAction>[for (final (_, a) in indexed) a];
}
