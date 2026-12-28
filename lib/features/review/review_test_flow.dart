/// "Take the test" (wiki/Plan-Onboarding.md, section 7): the wish to review,
/// the course ticked and downloaded, the review test, and the page that ends
/// it with the reviewer code.
library;

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/language_directory_loader.dart';
import '../../app/language_offer.dart';
import '../../app/language_skills.dart';
import '../../app/review_tests.dart';
import '../../core/onboarding/review_test.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/snack.dart';
import '../placement/find_level_entry.dart' show downloadForLevel;
import '../placement/find_level_flow.dart';
import 'review_course_actions.dart';
import 'review_test_done_page.dart';

/// Takes the review test of [course]. Asking for it is the wish to review:
/// the course is ticked under Languages you review and downloaded, and the
/// test runs, explained in the language the course is taught from. When it
/// is finished, only that is kept ([ReviewTests.recordReviewTest]), and the
/// page that says so follows. Offline, a failed download or a test left
/// part-way leaves everything as it was, the wish kept.
Future<void> takeReviewTest(
  BuildContext context,
  AppState state,
  ReviewPair course,
) async {
  // What follows is shown over the navigator, not from the button that asked:
  // the button may be gone by then. The list of languages is read through the
  // bundle of the page that asked.
  final navigator = Navigator.of(context);
  final host = navigator.context;
  final bundle = DefaultAssetBundle.of(context);
  state.settings.reviewWish = true;
  tickReviewCourse(state, course);
  final l10n = AppLocalizations.of(host)!;
  final code = course.target;
  final name = reviewLanguageName(l10n, state, code);
  if (!await downloadForLevel(
    host,
    state,
    code,
    title: l10n.reviewTestShort(name),
    message: l10n.reviewTestDownloading,
    cancellable: true,
  )) {
    return;
  }
  if (!host.mounted) return;
  final directory = await loadLanguageDirectory(bundle, state);
  if (!host.mounted) return;
  final language = directory.where((l) => l.code == code).firstOrNull;
  if (language == null) {
    showAppSnackBar(host, l10n.findLevelNoCourse(name));
    return;
  }
  final end = await startFindLevel(
    host,
    state: state,
    code: code,
    name: name,
    built: state.builtLevelIn(code, course.native),
    skills: state.skillsOf(language),
    shape: state.skillShape(language),
    review: ReviewTestMode(
      native: course.native,
      onTaken: (result) =>
          state.recordReviewTest(course, reviewTestResult(result)),
    ),
  );
  if (end != FindLevelEnd.done || !host.mounted) return;
  await navigator.push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/review-test-done'),
      builder: (_) => ReviewTestDonePage(state: state, course: course),
    ),
  );
}
