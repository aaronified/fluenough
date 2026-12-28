/// Which courses a person can review, when they are asked whether they want
/// to, and which placement tests wait for them (wiki/Plan-Onboarding.md,
/// sections 6 and 7).
///
/// Pure Dart, like the rest of `lib/core`: the screens ask here, and the
/// rules are tested without a device.
library;

import '../languages/language_levels.dart' show SkillLevel;
import '../languages/language_skills.dart';
import '../progress/streak.dart' show dateOnly;
import '../review/review_pairs.dart';
import 'intros.dart';

/// A course with decks on the phone: [added] by the learner from a file, or
/// [private] to a language of their own, or else Fluenough's.
typedef PhoneCourse = ({ReviewPair pair, bool added, bool private});

/// Fluenough's own courses: those [listed] in the deck index, downloaded or
/// not, then those of the decks on the phone that came with the app or were
/// downloaded. Added decks and private languages do not count.
List<ReviewPair> fluenoughCourses({
  Iterable<ReviewPair> listed = const <ReviewPair>[],
  Iterable<PhoneCourse> onPhone = const <PhoneCourse>[],
}) => <ReviewPair>{
  ...listed,
  for (final course in onPhone)
    if (!course.added && !course.private) course.pair,
}.toList();

/// Those of [courses] that [reviewer] can review, in their order: both
/// languages known and both scripts read.
List<ReviewPair> reviewableCourses(
  Iterable<ReviewPair> courses,
  ReviewerLanguages reviewer,
) => <ReviewPair>[
  for (final course in courses)
    if (reviewer.canReview(course)) course,
];

/// The first known language whose script was never answered, which alone
/// keeps every course from being reviewed, or null.
String? unansweredScript(ReviewerLanguages reviewer) {
  for (final code in reviewer.known) {
    if (!reviewer.readsScript.containsKey(code)) return code;
  }
  return null;
}

/// Whether a language set to [levels], by skill id, is known well enough to
/// review in it: signed, or spoken and heard with one script read and
/// written, each at "I get by" or better, and in a language [learned] at
/// "Know it". The letters of [appScript] are read and written already.
bool knownToReview(
  Map<String, int> levels, {
  bool learned = false,
  String? appScript,
}) {
  final least = learned ? SkillLevel.well : SkillLevel.getBy;
  bool knows(SkillKey key) => (levels[key.id] ?? SkillLevel.notYet) >= least;
  if (knows(const SkillKey(SkillKind.gesture))) return true;
  if (!knows(const SkillKey(SkillKind.speak)) ||
      !knows(const SkillKey(SkillKind.hear))) {
    return false;
  }
  if (appScript != null) return true;
  return <String>{for (final id in levels.keys) ?SkillKey.parse(id)?.script}
      .any(
        (script) =>
            knows(SkillKey(SkillKind.read, script)) &&
            knows(SkillKey(SkillKind.write, script)),
      );
}

/// The learner as a reviewer, as setup's answers would leave them: the
/// languages [known] by level and skill id, those being [learning], the
/// scripts read, and the [app]'s language, which counts as known. [appScripts]
/// names, for each other language written in the app's letters, that script.
ReviewerLanguages reviewerFromAnswers({
  required Map<String, Map<String, int>> known,
  required Set<String> learning,
  required Map<String, bool> scriptsRead,
  required String app,
  Map<String, String> appScripts = const <String, String>{},
}) {
  final ownKnown = !learning.contains(app);
  return ReviewerLanguages(
    known: <String>{
      for (final MapEntry(key: code, value: levels) in known.entries)
        if (code != app &&
            knownToReview(
              levels,
              learned: learning.contains(code),
              appScript: appScripts[code],
            ))
          code,
      if (ownKnown) app,
    },
    readsScript: <String, bool>{...scriptsRead, if (ownKnown) app: true},
  );
}

/// Whether to ask "Help make Fluenough better?": not asked before, reviewing
/// off and never turned on or wished for on this phone, and at least one
/// course the person can review.
bool reviewQuestionDue({
  required Intro? asked,
  required bool reviewingOn,
  required bool hasCode,
  required bool hasKey,
  required bool wished,
  required bool guideSeen,
  required Iterable<ReviewPair> reviewable,
}) =>
    asked == null &&
    !reviewingOn &&
    !hasCode &&
    !hasKey &&
    !wished &&
    !guideSeen &&
    reviewable.isNotEmpty;

/// Whether the question may come as a card on [today]: never on the day the
/// offers were [filled] from history, which is the day of the update that
/// brought the question or of a restore, nor before they were.
bool reviewCardDayReached(DateTime? filled, DateTime today) =>
    filled != null && calendarDaysBetween(filled, today) > 0;

/// Whether a change gave the first course to review: none [before], some
/// [after]. What the question is asked on.
bool gaveFirstCourse(Iterable<ReviewPair> before, Iterable<ReviewPair> after) =>
    before.isEmpty && after.isNotEmpty;

/// The course whose two languages the question names: the first of
/// [courses] with the language [justSaved] in it, else the first.
ReviewPair? questionCourse(List<ReviewPair> courses, {String? justSaved}) {
  for (final course in courses) {
    if (course.target == justSaved || course.native == justSaved) {
      return course;
    }
  }
  return courses.isEmpty ? null : courses.first;
}

/// The languages whose level test waits: each one being [learning] that
/// [hasTest], was neither taken nor [placed], whose offer was [skipped], and
/// that "Beginner" or the offer's use has not ended.
List<String> levelTestsWaiting({
  required Iterable<String> learning,
  required bool Function(String code) hasTest,
  required bool Function(String code) placed,
  required bool Function(String code) skipped,
  required Intros intros,
}) => <String>[
  for (final code in learning)
    if (hasTest(code) &&
        !placed(code) &&
        skipped(code) &&
        intros[IntroId.level(code)]?.outcome == null)
      code,
];

/// The languages whose review test waits, for a person who [wants] to review
/// and has neither a code nor a good key: the [ticked] courses' with a test,
/// else those of the [reviewable] ones.
List<String> reviewTestsWaiting({
  required bool wants,
  required bool hasCode,
  required bool hasKey,
  required Iterable<ReviewPair> ticked,
  required Iterable<ReviewPair> reviewable,
  required bool Function(String language) hasTest,
}) {
  if (!wants || hasCode || hasKey) return const <String>[];
  Set<String> tested(Iterable<ReviewPair> courses) => <String>{
    for (final course in courses)
      if (hasTest(course.target)) course.target,
  };
  final chosen = tested(ticked);
  return (chosen.isNotEmpty ? chosen : tested(reviewable)).toList();
}

/// The calendar days after "Not now" before the card's review test returns.
const int kReviewCardDays = 7;

/// Whether Today's card shows its review test on [today], after "Not now" on
/// the days [dismissed]: at first, then again [kReviewCardDays] days after
/// each of the first two, and never after the third.
bool reviewCardShows(Iterable<DateTime> dismissed, DateTime today) {
  final days = <DateTime>{for (final day in dismissed) dateOnly(day)}.toList()
    ..sort();
  if (days.isEmpty) return true;
  if (days.length > 2) return false;
  return calendarDaysBetween(days.last, today) >= kReviewCardDays;
}

/// Whether Today's card shows a level test: until it is dismissed, once.
bool levelCardShows(Iterable<DateTime> dismissed) => dismissed.isEmpty;
