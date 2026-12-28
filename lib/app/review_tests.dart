/// The review test as the app asks about it (wiki/Plan-Onboarding.md,
/// section 7): which courses have one, who waits for it before reviewing,
/// when the reviewer code is made, and what a finished test records.
library;

import '../core/onboarding/intros.dart';
import '../core/onboarding/review_rules.dart';
import '../core/onboarding/review_test.dart';
import '../core/placement/declaration_options.dart';
import '../core/progress/streak.dart' show dateOnly;
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'language_offer.dart';
import 'language_skills.dart';
import 'review_courses.dart';

extension ReviewTests on AppState {
  /// Whether the courses there are to review are known: the decks are read,
  /// and where decks download, the deck list has arrived.
  bool get deckListArrived =>
      status == CatalogStatus.ready &&
      (deckDownloads == null || deckDownloads!.index != null);

  /// Whether [course] has a review test: its path is written to A1 or past.
  bool hasReviewTest(ReviewPair course) =>
      builtLevelIn(course.target, course.native) >= builtA1;

  /// A reviewer code or a good signed reviewer key: no test is needed, and
  /// none is promised.
  bool get needsNoReviewTest => reviewing.code != null || reviewing.key != null;

  /// Wants to review and has neither: reviewing waits for a test.
  bool get waitsForReviewCode =>
      (settings.reviewWish || settings.reviewDecks) && !needsNoReviewTest;

  /// The courses ticked under Languages you review that can be reviewed.
  Set<ReviewPair> get tickedReviewCourses => reviewedPairs(
    chosenPairs: settings.reviewPairs,
    chosenLanguages: settings.reviewLanguages,
    offered: ownCoursesOf(this),
    reviewer: reviewerLanguages(),
  );

  /// The one test a dialog offers ([offeredReviewTest]): that of the course
  /// [inQuestion], else of the first reviewable course with one, the ticked
  /// ones first where [tickedFirst].
  ReviewPair? reviewTestOffer({
    ReviewPair? inQuestion,
    bool tickedFirst = false,
  }) => offeredReviewTest(
    inQuestion: inQuestion,
    ticked: tickedFirst ? tickedReviewCourses : const <ReviewPair>{},
    reviewable: reviewableCoursesOf(this),
    hasTest: hasReviewTest,
  );

  /// The course of [language] whose test is offered: a ticked one first, then
  /// any the person can review. Null where none has a test.
  ReviewPair? reviewTestOf(String language) => offeredReviewTest(
    ticked: tickedReviewCourses,
    reviewable: <ReviewPair>[
      for (final course in reviewableCoursesOf(this))
        if (course.target == language) course,
    ],
    hasTest: hasReviewTest,
  );

  /// The courses whose test waits, one for each language
  /// ([reviewTestsWaiting]): empty for someone who does not wait.
  List<ReviewPair> reviewTestsWaitingNow() {
    if (!waitsForReviewCode) return const <ReviewPair>[];
    final reviewable = reviewableCoursesOf(this);
    final ticked = tickedReviewCourses;
    return <ReviewPair>[
      for (final language in reviewTestsWaiting(
        wants: true,
        hasCode: false,
        hasKey: false,
        ticked: <ReviewPair>[
          for (final course in reviewable)
            if (ticked.contains(course)) course,
        ],
        reviewable: reviewable,
        hasTest: (language) => reviewTestOf(language) != null,
      ))
        ?reviewTestOf(language),
    ];
  }

  /// Sets right what someone waiting for a test has: reviewing is off until a
  /// test is finished, and the code is made where none is needed (a good
  /// key, a test already taken) or where the courses the person can review
  /// have no test, never before the deck list has arrived. With no course
  /// they can review at all, they go on waiting.
  void settleReviewWish() {
    if (!settings.reviewWish && !settings.reviewDecks) return;
    if (reviewing.code != null) return;
    if (reviewing.key != null) {
      reviewing.turnOn();
      return;
    }
    // A key kept on this phone is read with the keyring, which may not be
    // loaded yet.
    if ((settings.reviewerKey ?? '').isNotEmpty) return;
    if (!deckListArrived) return;
    final reviewable = reviewableCoursesOf(this);
    // Nothing to review, as when a level is lowered or a script not yet
    // answered for, is not the same as courses that have no test: lowering a
    // level must not be a way past the test.
    if (settings.reviewTests.isEmpty &&
        (reviewable.isEmpty || reviewable.any(hasReviewTest))) {
      // Reviewing left on with no code, as a restore can leave it, is the
      // wish to review.
      if (settings.reviewDecks) {
        settings.reviewWish = true;
        settings.reviewDecks = false;
      }
      return;
    }
    reviewing.turnOn();
  }

  /// Keeps that the review test of [course] was finished, and [result] with
  /// it, then makes the reviewer code where there is none and turns
  /// reviewing on. This is all a review test writes: no review, placed deck,
  /// verified mark or lesson course.
  void recordReviewTest(ReviewPair course, String result) {
    settings.reviewTests = <String, ReviewTestRecord>{
      ...settings.reviewTests,
      course.target: (
        day: dateOnly(now()),
        native: course.native,
        result: result,
      ),
    };
    settings.setReviewTestRun(course.target, null);
    reviewing.turnOn();
  }
}
