/// What leaving a language's page asks (wiki/Plan-Onboarding.md, sections 6
/// and 8): to skip letters now read, to have courses explained in a language
/// now known, and "Help make Fluenough better?", asked when a change to the
/// languages known gives the first course to review.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/invitations.dart';
import '../../app/review_ask.dart';
import '../../app/review_courses.dart';
import '../../app/review_tests.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/widgets/snack.dart';
import '../languages/explaining_sheets.dart' show courseName;
import 'review_course_actions.dart';
import 'review_test_flow.dart';

/// Runs [go], which shows where the languages a person knows are set and ends
/// when that is closed, then asks what the change allows: to skip letters now
/// read, to have courses explained in the language, and the reviewing question
/// if it gave them the first course they can review. [justSaved] is the
/// language it was about, one of [all], the languages of the catalog.
Future<void> askAfterLanguages(
  BuildContext context,
  Future<void> Function() go, {
  String? justSaved,
  List<SpokenLanguage> all = const <SpokenLanguage>[],
}) async {
  // What opened it may be gone by the time it is closed, such as the row of
  // a language just stopped.
  final state = AppScope.read(context);
  final navigator = Navigator.of(context);
  final saved = all.where((l) => l.code == justSaved).firstOrNull;
  final before = reviewableCoursesOf(state);
  // Only what the change newly allows is asked: what was already open was
  // answered, or left, before.
  final skips = saved == null
      ? const <LetterSkip>[]
      : state.letterSkipsFor(saved);
  final moves = saved == null
      ? const <String>[]
      : <String>[for (final o in state.explainOffersFor(saved.code)) o.course];
  await go();
  if (saved != null) {
    for (final skip in state.letterSkipsFor(saved)) {
      if (skips.contains(skip) || !navigator.mounted) continue;
      await _askSkipLetters(navigator.context, state, all, skip);
    }
    for (final offer in state.explainOffersFor(saved.code)) {
      if (moves.contains(offer.course) || !navigator.mounted) continue;
      await _askExplain(navigator.context, state, all, offer);
    }
  }
  if (!navigator.mounted ||
      !gaveFirstCourse(before, reviewableCoursesOf(state))) {
    return;
  }
  await askAboutReviewing(navigator.context, state, justSaved: justSaved);
}

/// "Skip the Devanagari letters in Marathi?"
Future<void> _askSkipLetters(
  BuildContext context,
  AppState state,
  List<SpokenLanguage> all,
  LetterSkip skip,
) async {
  final course = all.where((l) => l.code == skip.course).firstOrNull;
  if (course == null) return;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final script = l10n.scriptNameOr(skip.script, skip.script);
      return AlertDialog(
        title: Text(
          l10n.lettersSkipTitle(
            script,
            courseName(l10n, state, all, skip.course),
          ),
        ),
        content: SingleChildScrollView(
          child: Text(l10n.lettersSkipBody(script)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.offerKeepThem),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.lettersSkipYes),
          ),
        ],
      );
    },
  );
  if (yes == true) state.skipLetters(course, skip.script);
}

/// "Explain Marathi in Hindustani?" The languages that explain need not be
/// courses, so they are named from [all].
Future<void> _askExplain(
  BuildContext context,
  AppState state,
  List<SpokenLanguage> all,
  ExplainOffer offer,
) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final to = courseName(l10n, state, all, offer.to);
      return AlertDialog(
        title: Text(
          l10n.explainInTitle(courseName(l10n, state, all, offer.course), to),
        ),
        content: SingleChildScrollView(child: Text(l10n.explainNoLoss)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.explainKeep(courseName(l10n, state, all, offer.from)),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.cardSwitch(to)),
          ),
        ],
      );
    },
  );
  if (yes == true) state.chooseNative(offer.course, offer.to);
}

/// The words under the question's title, of the two languages of [course].
String reviewAskBodyOf(
  AppLocalizations l10n,
  AppState state,
  ReviewPair course,
) => l10n.reviewAskBody(
  reviewLanguageName(l10n, state, course.target),
  reviewLanguageName(l10n, state, course.native),
);

/// The small line under them: where no course in [courses] has a test, there
/// is none to pass before the code.
String reviewAskNoteOf(
  AppLocalizations l10n,
  AppState state,
  List<ReviewPair> courses,
) => courses.any(state.hasReviewTest)
    ? l10n.reviewAskNote
    : l10n.reviewAskNoteNoTest;

/// Asks "Help make Fluenough better?" where it is due, over [context]'s
/// screen. "Yes" offers one test, or turns reviewing on at once where there
/// is none; "No" and the back button keep a No. A tap outside does nothing.
Future<void> askAboutReviewing(
  BuildContext context,
  AppState state, {
  String? justSaved,
}) async {
  final courses = state.reviewAskCourses();
  final course = questionCourse(courses, justSaved: justSaved);
  if (course == null) return;
  // Each dialog reads its own words: a Save that changed the app's language
  // asks before the screen under it is drawn again.
  final yes = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      return AlertDialog(
        title: Text(l10n.reviewAskTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Text(reviewAskBodyOf(l10n, state, course)),
              Text(
                reviewAskNoteOf(l10n, state, courses),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.reviewQuestionNo),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.reviewQuestionYes),
          ),
        ],
      );
    },
  );
  state.answerReviewAsk(yes ?? false);
  // A toast's Undo stays above the dialog, and can have taken the course back:
  // with it gone there is nothing to test, and no code is made without one.
  if (yes != true ||
      !context.mounted ||
      !reviewableCoursesOf(state).contains(course)) {
    return;
  }
  // Answered without a tap, as a screen reader answers, the Undo still shows:
  // it goes, so that the course stays for what follows.
  hideAppSnackBar();
  final test = state.reviewTestOffer(inQuestion: course);
  if (test == null) {
    state.reviewing.turnOn();
    await showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.reviewAskOnTitle(l10n.reviewSettingsSwitch)),
          content: SingleChildScrollView(
            child: Text(l10n.reviewAskOnWhere(l10n.navSettings, l10n.navDecks)),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonGotIt),
            ),
          ],
        );
      },
    );
    return;
  }
  final take = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(l10n.reviewTestOfferTitle),
        content: SingleChildScrollView(
          child: ReviewTestWords(state: state, course: test),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.webInstallLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.reviewTestTake),
          ),
        ],
      );
    },
  );
  if (take == true && context.mounted) {
    await takeReviewTest(context, state, test);
  }
}
