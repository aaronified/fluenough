/// When each card, and each skill of a card, was first known, replayed from
/// the review log (#322, decision 1 of the achievements mockup).
///
/// "Known" is the app's one rule (`RecentAnswers`, `leavesKnown`): a card's
/// skill is known when its last review was right and FSRS gave at least
/// `kKnownRecall` chance of recall at that moment; a card is known when every
/// skill it has been answered in is. This class replays the log oldest first
/// and notes the first moment each became true. A later lapse never takes a
/// moment back: a card counts once it has EVER been known, so an achievement
/// is never lost. The log itself is never edited (ADR-0005).
///
/// Beside it, the same moments with a placed pair (placement credit that is
/// its first review) counted as known from its placement, for the badges
/// the owner counts placed cards towards: levels, sets and Master (Q4 of
/// the app audit, APP-CORE-012).
library;

import '../models/drill_mode.dart';
import '../models/review_event.dart';
import '../progress/mastery.dart' show leavesKnown, masterySkillOf;
import '../progress/recent_answers.dart' show ParametersOfReview;
import '../scheduling/fsrs.dart';

List<double> _defaultParameters(ReviewEvent event) => Fsrs.w;

/// The first moments of a language's cards, from its reviews.
class KnownHistory {
  KnownHistory._(
    this._cardKnown,
    this._pairKnown,
    this._readingPassed,
    this._passed,
    this._cardReached,
    this._pairReached,
    this._readingReached,
  );

  /// Replays [log], oldest first, whatever the language of its cards; the
  /// caller passes one language's reviews. [parametersOf] gives the
  /// parameters that schedule a review's pair, so that this and Progress
  /// agree about a card.
  factory KnownHistory.of(
    Iterable<ReviewEvent> log, {
    ParametersOfReview parametersOf = _defaultParameters,
  }) {
    final known = _Firsts();
    // The same, with a placed pair counted as known at its placement.
    final reached = _Firsts();
    final passed = <DrillMode, Map<String, DateTime>>{};
    for (final e in log.answered) {
      // Placement credit merged from another phone's log after an answer
      // given here has a state before it, but is no review the learner gave
      // (APP-CORE-010): it neither passes nor makes a card known. Credit
      // that is a pair's first review is placed ([ReviewEvent.isPlaced]).
      if (e.hasCreditShape && !e.isPlaced) continue;
      if (e.mode == DrillMode.reading) {
        // A passage's question is no skill of a card to know; answering it
        // right is as far as it goes.
        if (e.passed) {
          if (!e.isPlaced) known.readingPassed(e);
          reached.readingPassed(e);
        }
        continue;
      }
      if (masterySkillOf(e.mode) == null) continue;
      if (e.passed && !e.isPlaced) {
        final byMode = passed[e.mode] ??= <String, DateTime>{};
        byMode.putIfAbsent(e.cardId, () => e.at);
      }
      final isKnown = leavesKnown(e, parameters: parametersOf(e));
      known.review(e, isKnown);
      reached.review(e, isKnown || e.isPlaced);
    }
    return KnownHistory._(
      known.card,
      known.pair,
      known.reading,
      passed,
      reached.card,
      reached.pair,
      reached.reading,
    );
  }

  final Map<String, DateTime> _cardKnown;
  final Map<String, DateTime> _pairKnown;
  final Map<String, DateTime> _readingPassed;
  final Map<DrillMode, Map<String, DateTime>> _passed;
  final Map<String, DateTime> _cardReached;
  final Map<String, DateTime> _pairReached;
  final Map<String, DateTime> _readingReached;

  /// When [cardId] was first known, or, for a passage's question, first
  /// answered right; null if it never was. Placement credit is no knowledge
  /// here: this is what the learner earned.
  DateTime? cardKnownAt(String cardId) =>
      _cardKnown[cardId] ?? _readingPassed[cardId];

  /// When [cardId]'s skill [mode] was first known (every script variant of
  /// it known), or null.
  DateTime? pairKnownAt(String cardId, DrillMode mode) =>
      _pairKnown['$cardId|${mode.name}'];

  /// [cardKnownAt], with a placed pair counted as known from its placement
  /// (owner, Q4 of the app audit, APP-CORE-012): what the level, set and
  /// Master badges read, so that a card placement credited, which "No
  /// reviews" never asks again, does not keep them locked for good. A card
  /// placed and later answered counts once, at the earlier moment.
  DateTime? cardReachedAt(String cardId) =>
      _cardReached[cardId] ?? _readingReached[cardId];

  /// [pairKnownAt], with a placed pair counted as known from its placement,
  /// as [cardReachedAt].
  DateTime? pairReachedAt(String cardId, DrillMode mode) =>
      _pairReached['$cardId|${mode.name}'];

  /// The cards first answered right in [mode], with the moment each was, in
  /// no order. A placement credit is not an answer.
  Map<String, DateTime> passedIn(DrillMode mode) =>
      _passed[mode] ?? const <String, DateTime>{};
}

/// The first moment each card, and each skill of a card, became known, as
/// one replay notes them.
class _Firsts {
  final Map<String, DateTime> card = <String, DateTime>{};
  final Map<String, DateTime> pair = <String, DateTime>{};
  final Map<String, DateTime> reading = <String, DateTime>{};

  /// For each card, its last review in each skill (mode and script), and
  /// whether that review left the skill known.
  final Map<String, Map<String, _Last>> _last = <String, Map<String, _Last>>{};

  void readingPassed(ReviewEvent e) {
    reading.putIfAbsent(e.cardId, () => e.at);
  }

  void review(ReviewEvent e, bool known) {
    final bySkill = _last[e.cardId] ??= <String, _Last>{};
    bySkill['${e.mode.name}|${e.script ?? ''}'] = _Last(e.mode, known);
    if (bySkill.values.every((l) => l.known)) {
      card.putIfAbsent(e.cardId, () => e.at);
    }
    final ofMode = bySkill.values.where((l) => l.mode == e.mode);
    if (ofMode.every((l) => l.known)) {
      pair.putIfAbsent('${e.cardId}|${e.mode.name}', () => e.at);
    }
  }
}

class _Last {
  const _Last(this.mode, this.known);

  final DrillMode mode;
  final bool known;
}
