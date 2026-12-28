/// The reviewing question as the app asks it (wiki/Plan-Onboarding.md,
/// section 6): whether it is due, and what an answer keeps.
library;

import '../core/onboarding/intros.dart';
import '../core/onboarding/review_rules.dart';
import '../core/progress/streak.dart' show dateOnly;
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'review_courses.dart';
import 'review_tests.dart';

extension ReviewAsk on AppState {
  /// The courses the question would be about: those the person can review,
  /// where it was never asked and reviewing was never on or wished for. Empty
  /// where it is not due, and while the deck list has not arrived and no
  /// course on the phone has a test, as which way the question ends is not
  /// known yet.
  List<ReviewPair> reviewAskCourses() {
    final reviewable = reviewableCoursesOf(this);
    final due = reviewQuestionDue(
      asked: settings.intros[IntroId.reviewAsk],
      reviewingOn: settings.reviewDecks,
      hasCode: reviewing.code != null,
      hasKey: (settings.reviewerKey ?? '').isNotEmpty,
      wished: settings.reviewWish,
      guideSeen: settings.reviewIntroShown,
      reviewable: reviewable,
    );
    if (!due || !(deckListArrived || reviewable.any(hasReviewTest))) {
      return const <ReviewPair>[];
    }
    return reviewable;
  }

  /// Whether the question's card waits for a later day ([holdReviewAsk]).
  bool get reviewAskHeld =>
      settings.intros[IntroId.reviewHeld]?.days.contains(dateOnly(now())) ??
      false;

  /// Holds the question's card back for the rest of today, where a change of
  /// the app's language gave the first course to review (section 6). Kept with
  /// the offers, so that it holds after a restart too.
  void holdReviewAsk() {
    settings.intros = settings.intros.shownOn(IntroId.reviewHeld, now());
  }

  /// Keeps the answer, so that the question is never asked again, and with
  /// [yes] the wish to review. No code is made and nothing is ticked or
  /// downloaded here.
  void answerReviewAsk(bool yes) {
    settings.intros = settings.intros.ended(
      IntroId.reviewAsk,
      yes ? IntroOutcome.done : IntroOutcome.refused,
    );
    if (yes) settings.reviewWish = true;
  }
}
