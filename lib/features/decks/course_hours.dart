import 'package:flutter/foundation.dart' hide Category;

import '../../app/app_state.dart';
import '../../core/models/card.dart';
import '../../core/models/drill_mode.dart';
import '../../core/models/review_event.dart';
import '../../core/progress/unlocks.dart' show tableOf;
import '../../core/scheduling/fsrs.dart';
import '../../core/scheduling/lesson.dart' show ruleCellsPerLesson;
import '../../core/scheduling/placed_review.dart';
import '../../core/scheduling/study_hours.dart';
import '../../core/private/private_ids.dart';

/// Hours spent learning a language, and about how many are left in its
/// course's decks: the course card's hours row (#227).
typedef CourseHours = ({double spent, double left});

/// How many times [courseHours] has worked the hours out, rather than
/// reading them from [AppStateSessions.derived].
@visibleForTesting
int courseHoursComputed = 0;

/// [language]'s hours, from [state]'s log and the decks its course has.
/// Worked out once, and again only after progress, settings or the decks
/// change ([AppStateSessions.derived]).
///
/// Spent counts every review of the language, each capped at a minute
/// ([StudyHours.capped]), and the time on its teach cards (#886). Left
/// counts only the units whose decks exist,
/// not the units planned to B1 (owner, 2026-10-10): each pair of a card in
/// them and a mode it can be drilled in now (`AppState.drillableModes`, so
/// skills switched off, those the phone cannot do and pairs set aside are
/// left out), not yet remembered: the skills Today has still to introduce
/// count whole. Placed words set in stone are never asked, so they are left
/// out too (#2415). A rule or grammar table counts for the few cells a
/// lesson on it asks, not for every cell its words make (#2485). Script decks are in the course only for
/// a learner of the alphabet (`AppState.courseUnits`).
CourseHours courseHours(AppState state, String language) => state.derived((
  #courseHours,
  language,
), () => _courseHours(state, language));

List<ReviewEvent> _reviewsOf(AppState state, String language) => <ReviewEvent>[
  for (final review in state.progress.log.practised)
    if ((state.deckById(review.deckId)?.language.code ??
            languageOfId(review.cardId)) ==
        language)
      review,
];

CourseHours _courseHours(AppState state, String language) {
  courseHoursComputed++;
  final reviews = _reviewsOf(state, language);
  final pairs = _pairsToLearn(state, language, (card, mode) {
    if (state.placedReviewOf(card, mode) == PlacedReview.setInStone) {
      return null;
    }
    return (mode, state.progress.stateOf(card.id, mode));
  });
  final parameters = state.progress.parameters;
  return (
    // Teach cards are timed too (#886), in the settings beside the log.
    spent: StudyHours.hours(
      StudyHours.spent(reviews) +
          state.settings.teachTimeTotal(language: language).time,
    ),
    left: StudyHours.hours(
      StudyHours.left(
        pairs,
        times: StudyHours.answerTimes(reviews),
        missShare: StudyHours.missShare(reviews),
        parametersOf: (mode) => parameters.of(language, mode),
      ),
    ),
  );
}

/// The pairs of [language]'s course as [pairOf] gives them, each once; a pair
/// it gives none for is left out. Of a table's cells, those furthest along in
/// each skill, [ruleCellsPerLesson] of them.
List<(DrillMode, FsrsState?)> _pairsToLearn(
  AppState state,
  String language,
  (DrillMode, FsrsState?)? Function(Card card, DrillMode mode) pairOf,
) {
  final pairs = <(DrillMode, FsrsState?)>[];
  final tables = <(String, DrillMode), List<(DrillMode, FsrsState?)>>{};
  final seen = <ProgressKey>{};
  final modesOf = state.drillableModesNow();
  for (final unit in state.courseUnits(language)) {
    for (final entry in unit) {
      for (final card in entry.cards) {
        final table = tableOf(card);
        for (final mode in modesOf(card)) {
          if (!seen.add((cardId: card.id, mode: mode))) continue;
          final pair = pairOf(card, mode);
          if (pair == null) continue;
          (table == null ? pairs : tables[(table, mode)] ??= []).add(pair);
        }
      }
    }
  }
  int days((DrillMode, FsrsState?) pair) => pair.$2?.intervalDays ?? -1;
  for (final cells in tables.values) {
    if (cells.length > ruleCellsPerLesson) {
      cells.sort((a, b) => days(b).compareTo(days(a)));
    }
    pairs.addAll(cells.take(ruleCellsPerLesson));
  }
  return pairs;
}

/// Whether [language]'s hours left can be told: nothing of its course is on
/// its way to the phone or still being read, which would change the figure
/// with no practice in between (#2486).
bool hoursLeftSettled(AppState state, String language) =>
    state.languageLoad(language).isLoaded &&
    !(state.deckDownloads?.hasJob(language) ?? false);

/// About how many hours are left to the end of B1 in [language]'s course
/// (#227; owner, 2026-10-23: "Hours left" counts "To the end of B1"): the
/// hours left in the decks written so far ([courseHours]), plus for each
/// unit up to B1 with no decks yet the average of what a written unit takes
/// from new, at the learner's own time per answer. Null where the language
/// has no decks to take the average from, and while its decks arrive
/// ([hoursLeftSettled]). Kept like [courseHours]. The one figure Decks and
/// Progress both show (#2486).
double? hoursLeftToB1(AppState state, String language) =>
    !hoursLeftSettled(state, language)
    ? null
    : state.derived((
        #hoursLeftToB1,
        language,
      ), () => _hoursLeftToB1(state, language));

double? _hoursLeftToB1(AppState state, String language) {
  final units = state.courseUnits(language);
  if (units.isEmpty) return null;
  final inDecks = courseHours(state, language).left;
  final coming = state.coursePathOf(language)?.unitsToWrite ?? 0;
  if (coming == 0) return inDecks;
  final reviews = _reviewsOf(state, language);
  final fresh = _pairsToLearn(state, language, (_, mode) => (mode, null));
  final parameters = state.progress.parameters;
  final perUnit =
      StudyHours.hours(
        StudyHours.left(
          fresh,
          times: StudyHours.answerTimes(reviews),
          missShare: StudyHours.missShare(reviews),
          parametersOf: (mode) => parameters.of(language, mode),
        ),
      ) /
      units.length;
  return inDecks + perUnit * coming;
}
