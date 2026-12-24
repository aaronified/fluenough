import '../scheduling/ask.dart';
import '../scheduling/fsrs.dart';
import 'drill_mode.dart';

/// Identifies one scheduling state: a card, in one mode. Not a deck: a card
/// listed in several decks, or learned from several native languages, has
/// one schedule (ADR-0018).
typedef ProgressKey = ({String cardId, DrillMode mode});

/// Identifies one script skill's state (#653): a card, a script skill
/// ([DrillMode.readScript] or [DrillMode.writeScript]) and the script it is
/// in, so that Hindustani's Devanagari and Perso-Arabic are each read and
/// written apart.
typedef ScriptKey = ({String cardId, DrillMode mode, String script});

/// One answered card: a row of the review log (docs/DESIGN.md, ADR-0005).
class ReviewEvent {
  const ReviewEvent({
    required this.at,
    required this.deckId,
    required this.cardId,
    required this.mode,
    required this.grade,
    required this.elapsed,
    required this.before,
    required this.after,
    this.answerGiven,
    this.script,
    this.asked,
    this.share = 1,
    this.attempt = false,
  });

  final DateTime at;

  /// The deck the card was answered in. Not part of its [key].
  final String deckId;
  final String cardId;
  final DrillMode mode;

  /// The grade recorded, 0–5 ([Fsrs.ratingOf]).
  final int grade;

  /// How long the learner took to answer.
  final Duration elapsed;

  /// What was typed, for a machine-graded mode. Null for recognition.
  final String? answerGiven;

  /// The script the card was shown in, or the answer typed in (#653): one
  /// the learner learns. Null when it was shown or typed in transliteration,
  /// in a script not learned, and for reviews from before it was kept.
  final String? script;

  /// How the card was asked (ADR-0024): typed, chosen, matched or put in
  /// order. Null for reviews from before it was kept (#653).
  final Ask? asked;

  /// For a script skill's review, the share of a review it counts for
  /// (#653): 1 in a script deck, `SkillMap.implied` elsewhere. 1 for every
  /// other review.
  final double share;

  /// Whether this is a learn attempt (wiki, Plan-Learned-Rule): the answer to
  /// a question about an item that did not become learned by it. Kept so that
  /// every answer is in the log, and counted as practice, but the scheduler
  /// and every reader of how well a card is known skip it: [after] is never
  /// the pair's state.
  final bool attempt;

  /// The state going in, or null if this was the pair's first review.
  final FsrsState? before;

  final FsrsState after;

  ProgressKey get key => (cardId: cardId, mode: mode);

  /// A script skill's review's key ([script] is set on every one).
  ScriptKey get scriptKey => (cardId: cardId, mode: mode, script: script ?? '');

  /// Whether this review introduced a new pair.
  bool get wasNew => before == null;

  /// Whether this row is a card's first view in a walkthrough (#694,
  /// ADR-0024), not an answer: graded 0 so that FSRS schedules the card at
  /// its lowest window, and skipped by every reader that counts answers
  /// (accuracy, lapses, the FSRS fit, study time, streaks, mastery).
  bool get isView => asked == Ask.teach;

  /// Whether this row has the shape of what placement credit writes
  /// (`creditPlacement`): grade 5, no time taken, no answer given, asked its
  /// own way (or not recorded). A real answer has an elapsed time or an
  /// answer given. The same test as `hasCreditShape` on a logged review.
  bool get hasCreditShape =>
      grade == 5 &&
      elapsed == Duration.zero &&
      answerGiven == null &&
      (asked == null || asked == Ask.own);

  /// Whether this review is a pair's PLACED state: placement credit that is
  /// the pair's first review. A pair whose last review is placed has been
  /// credited by placement and not yet answered by the learner; Progress
  /// shows it as placed, never as earned (owner, 2026-11-07). The log it is
  /// read from has withdrawn credit left out already.
  bool get isPlaced => before == null && hasCreditShape;

  /// Whether this review counts as remembered: not Again.
  bool get passed => grade >= Fsrs.passingGrade;

  @override
  String toString() => 'ReviewEvent($deckId/$cardId ${mode.name}, $grade)';
}

/// Reading the log as what the learner answered.
extension ReviewEventAnswers on Iterable<ReviewEvent> {
  /// The reviews that are answers the scheduler took: those that are not a
  /// walkthrough's view of a card ([ReviewEvent.isView]) or a learn attempt
  /// ([ReviewEvent.attempt]). What a card's standing is read from.
  Iterable<ReviewEvent> get answered =>
      where((event) => !event.isView && !event.attempt);

  /// Every answer the learner gave, learn attempts included: what time,
  /// streaks, days and the day's summary count. Placement credit is no answer
  /// ([ReviewEvent.hasCreditShape]), so a day with nothing else is no day of
  /// practice (#2411).
  Iterable<ReviewEvent> get practised =>
      where((event) => !event.isView && !event.hasCreditShape);
}

/// The smallest elapsed time a real answer is recorded with: one whole
/// millisecond, because the log stores elapsed time in whole milliseconds
/// (the database column, the JSONL backup and the replay snapshot all do), so
/// anything shorter would be stored as 0 and read back as credit.
const Duration kRealAnswerMinimum = Duration(milliseconds: 1);

/// The elapsed time to record for a REAL answer: [elapsed], unless the answer
/// would have the shape of placement credit ([ReviewEvent.hasCreditShape]:
/// grade 5, no time taken, no answer given, asked its own way or not
/// recorded), when it is [kRealAnswerMinimum]. Only `creditPlacement` writes
/// that shape (0 ms); a real answer is never mistaken for placement
/// (Progress counts it as placed, and the log can withdraw it).
///
/// Rows written BEFORE this existed cannot be told apart: a real grade 5 with
/// no time and no answer (a self-graded flip) was stored as 0 ms, exactly as
/// credit is. They are not reinterpreted: they read as credit, as they always
/// have.
Duration realElapsed({
  required int grade,
  required Duration elapsed,
  String? answerGiven,
  Ask? asked,
}) =>
    grade == 5 &&
        elapsed == Duration.zero &&
        answerGiven == null &&
        (asked == null || asked == Ask.own)
    ? kRealAnswerMinimum
    : elapsed;
