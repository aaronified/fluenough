/// The review test (wiki/Plan-Onboarding.md, section 7): "Find my level" run
/// only to record that it was taken, before a person reviews a language.
///
/// Pure Dart, like the rest of `lib/core`.
library;

import '../placement/assurance_model.dart' show PlacementDeclaration;
import '../placement/declaration_options.dart';
import '../placement/v3_result.dart';
import '../review/review_pairs.dart';

/// The answers to "How well do you know it?" before a review test of a course
/// [built] to a level: the level test's, less "Beginner". Where one is left
/// (a course written only to A1) there is nothing to ask.
List<PlacementDeclaration> reviewDeclarationOptions(int built) =>
    <PlacementDeclaration>[
      for (final option in declarationOptionsFor(built))
        if (option != PlacementDeclaration.beginner) option,
    ];

/// What [result] found, in a line for whoever reads the reviews: each skill
/// the run had in play, then how many questions it asked. It is a note, not
/// proof: there is no pass mark.
String reviewTestResult(V3Result result) => <String>[
  for (final skill in result.skills)
    '${skill.skill.name} ${_found(skill, result.totalUnits)}',
  '${result.items} questions',
].join(', ');

String _found(V3SkillResult skill, int totalUnits) {
  switch (skill.status) {
    case V3Status.placed:
      final range = skill.percentRange(totalUnits);
      final percent = range.low == range.high
          ? '${range.low}%'
          : '${range.low}-${range.high}%';
      return '${range.level.name} $percent';
    case V3Status.notTested:
      return 'not tested';
    case V3Status.selfRated:
      return 'self rated';
    case V3Status.needsScript:
      return 'needs the script';
  }
}

/// The course whose review test a dialog offers, which is one only: the
/// course [inQuestion] where it is [reviewable] and [hasTest]; else the first
/// of the [ticked] ones that has, else the first reviewable one. Null where
/// none has a test.
ReviewPair? offeredReviewTest({
  ReviewPair? inQuestion,
  Iterable<ReviewPair> ticked = const <ReviewPair>[],
  required Iterable<ReviewPair> reviewable,
  required bool Function(ReviewPair course) hasTest,
}) {
  final courses = reviewable.toList();
  if (inQuestion != null &&
      courses.contains(inQuestion) &&
      hasTest(inQuestion)) {
    return inQuestion;
  }
  final first = ticked.toSet();
  for (final course in courses) {
    if (first.contains(course) && hasTest(course)) return course;
  }
  for (final course in courses) {
    if (hasTest(course)) return course;
  }
  return null;
}
