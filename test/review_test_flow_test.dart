// The review test (wiki/Plan-Onboarding.md, sections 7, 13 and 14): it keeps
// only that it was taken, makes the reviewer code, waits on one card on Today
// and is offered wherever reviewing is found while there is no code.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_offer.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/placement_credit.dart';
import 'package:fluenough/app/placement_outcomes.dart';
import 'package:fluenough/app/placement_recheck.dart';
import 'package:fluenough/app/placement_run_setup.dart';
import 'package:fluenough/app/review_courses.dart';
import 'package:fluenough/app/review_tests.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/onboarding/review_test.dart';
import 'package:fluenough/core/placement/assurance_model.dart';
import 'package:fluenough/core/placement/outcome_log.dart';
import 'package:fluenough/core/placement/placement_check.dart'
    show kV2PlacementModel;
import 'package:fluenough/core/placement/placement_questions.dart'
    show PlacementSkill;
import 'package:fluenough/core/placement/v3_result.dart';
import 'package:fluenough/core/placement/v3_session.dart';
import 'package:fluenough/core/review/review_pairs.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/decks/unit_page.dart';
import 'package:fluenough/features/languages/language_page.dart';
import 'package:fluenough/features/languages/language_skills_sheet.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/placement/v3_run_page.dart';
import 'package:fluenough/features/review/review_course_actions.dart'
    show tickReviewCourse;
import 'package:fluenough/features/review/review_decks.dart';
import 'package:fluenough/features/review/review_test_done_page.dart';
import 'package:fluenough/features/settings/reviewing_page.dart';
import 'package:fluenough/features/settings/settings_page.dart';
import 'package:fluenough/features/today/today_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';

import 'support/harness.dart';
import 'support/picker.dart';
import 'support/review_fixture.dart';
import 'support/v3_small_bank.dart';

const ReviewPair _teEn = ReviewPair('te', 'en');

/// The settings the review test may write: the wish, the course ticked, what
/// was taken, and the reviewer code with reviewing on. Its paused run has a
/// setting of its own, gone again once the test is finished.
const Set<String> _reviewKeys = <String>{
  'review_wish',
  'review_pairs',
  'review_tests',
  'review_decks',
  'rater_code',
};

/// The settings that differ from [before], the review test's own left out:
/// none, where nothing is learned, placed or verified.
Set<String> _changedSince(Map<String, String> before, AppState state) {
  final after = state.settings.toStored();
  return <String>{
    for (final key in <String>{...before.keys, ...after.keys})
      if (before[key] != after[key]) key,
  }.difference(_reviewKeys);
}

/// Someone who speaks English and Telugu, learns Telugu and can review it.
SettingsNotifier _reviewer() => SettingsNotifier(
  spokenLanguages: const <String>['en', 'te'],
  learningLanguages: const <String>['te'],
  learningChosen: true,
)..scriptsRead = const <String, bool>{'en': true, 'te': true};

/// [settings] on the small Telugu course, which has a review test where
/// [testable].
Future<AppState> _onCourse(
  SettingsNotifier settings, {
  bool testable = true,
}) async {
  final state = await reviewState(settings: settings, testable: testable);
  addTearDown(state.dispose);
  return state;
}

/// Someone who speaks English and knows Spanish, with the bundled decks.
Future<AppState> _spanishKnower({DateTime? now}) async {
  final state = AppState.test(
    bankRunner: (_, _, _, _) async => smallV3Bank(),
    now: now,
    settings: SettingsNotifier(
      spokenLanguages: const <String>['en', 'es'],
      learningChosen: true,
    )..scriptsRead = const <String, bool>{'en': true, 'es': true},
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

LanguageView _spanish(AppState state) => LanguageView(
  pickerSpokenList.firstWhere((l) => l.code == 'es'),
  state.catalogLanguageFromDirectory('es'),
);

final Finder _testRow = find.byKey(
  const ValueKey<String>('languages-review-test'),
);

final Finder _dontKnow = find.byKey(
  const ValueKey<String>('find-level-dont-know'),
);

Future<void> _tapShown(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// What an earlier level test of Spanish left behind: credit nobody has
/// confirmed, a Verified mark, a paused run, and an outcome with reviews
/// since, mostly missed, to learn from.
Future<void> _seedLevelTest(AppState state) async {
  await state.ensureLoaded('es');
  final decks = state.placementRunPlan('es')!.decks;
  state.creditPlacement(
    'es',
    placed: <String>{decks.first.id},
    model: kV2PlacementModel,
  );
  state.settings
    ..setVerifiedSkills('es', <String>{'read'})
    ..setPlacementRun('es', '{"events":[]}')
    ..setPlacementOutcomes('es', <PlacementOutcome>[
      PlacementOutcome(
        language: 'es',
        day: state.now().toUtc().millisecondsSinceEpoch ~/ 86400000 - 30,
        profileVersion: 1,
        band: 'a1',
        skills: const <String, SkillOutcome>{
          'read': SkillOutcome(start: 6, low: 4, high: 8, label: 'sure'),
        },
      ),
    ]);
  for (final deck in decks.take(6)) {
    for (final card in deck.cards) {
      state.progress.record(
        deckId: deck.id,
        cardId: card.id,
        mode: DrillMode.recognition,
        grade: 1,
        now: state.now().add(const Duration(minutes: 1)),
        elapsed: const Duration(seconds: 3),
      );
    }
  }
}

/// Answers the question on screen rightly where it is a pick or a typed word,
/// else "I don't know".
Future<void> _answer(WidgetTester tester, V3Run run) async {
  final question = run.question!;
  switch (question.mode) {
    case V3Mode.pick:
      final right = question.item!.correct;
      await _tapShown(
        tester,
        find.byKey(ValueKey<String>('find-level-option-$right')),
      );
    case V3Mode.type:
      await tester.enterText(
        find.byKey(const ValueKey<String>('find-level-answer')),
        question.item!.accepted.first,
      );
      await tester.pump();
      await _tapShown(
        tester,
        find.byKey(const ValueKey<String>('find-level-check')),
      );
    default:
      await _tapShown(tester, _dontKnow);
  }
}

/// Spanish's page, then its test row, which opens "How well do you know
/// Spanish?". [on] is the learner, else a fresh one. [before] is told the
/// settings as they were before the tap.
Future<AppState> _startSpanishTest(
  WidgetTester tester, {
  AppState? on,
  void Function(AppState state)? before,
}) async {
  final state = on ?? await _spanishKnower();
  await pumpScreen(
    tester,
    withLanguageList(
      LanguagePage(view: _spanish(state), all: pickerSpokenList),
    ),
    state: state,
  );
  await scrollListTo(tester, _testRow);
  before?.call(state);
  await _tapShown(tester, _testRow);
  return state;
}

void main() {
  group('the rules of the review test', () {
    test('there is no "Beginner" to answer', () {
      expect(reviewDeclarationOptions(1), <PlacementDeclaration>[
        PlacementDeclaration.amateur,
      ]);
      expect(reviewDeclarationOptions(3), <PlacementDeclaration>[
        PlacementDeclaration.expert,
        PlacementDeclaration.advanced,
        PlacementDeclaration.amateur,
      ]);
    });

    test('its result is a line of what was found and what was asked', () {
      final result = V3Result(
        skills: const <V3SkillResult>[
          V3SkillResult(
            skill: PlacementSkill.read,
            status: V3Status.placed,
            startUnit: 5,
          ),
          V3SkillResult(skill: PlacementSkill.hear, status: V3Status.notTested),
        ],
        levels: PlacementLevels(10, maxParts: 20),
        readout: null,
        script: null,
        items: 20,
        seconds: 100,
        endReason: null,
      );
      final percent = (500 / result.totalUnits).round();
      expect(
        reviewTestResult(result),
        'read fluent $percent%, hear not tested, 20 questions',
      );
    });

    test('a dialog offers the course in question, else a ticked one, else '
        'the first with a test', () {
      const es = ReviewPair('es', 'en');
      const none = ReviewPair('xx', 'en');
      bool has(ReviewPair course) => course != none;
      ReviewPair? offered(
        ReviewPair? inQuestion, {
        List<ReviewPair> ticked = const <ReviewPair>[],
        List<ReviewPair> reviewable = const <ReviewPair>[none, _teEn, es],
      }) => offeredReviewTest(
        inQuestion: inQuestion,
        ticked: ticked,
        reviewable: reviewable,
        hasTest: has,
      );
      expect(offered(es), es);
      expect(offered(none, ticked: <ReviewPair>[es]), es);
      expect(offered(none), _teEn);
      expect(offered(null, reviewable: <ReviewPair>[none]), isNull);
    });
  });

  group('the reviewer code', () {
    test(
      'is made at once where no course they can review has a test',
      () async {
        final state = await _onCourse(_reviewer(), testable: false);
        state.settings.reviewWish = true;
        await pumpEventQueue();
        expect(state.reviewing.code, isNotNull);
        expect(state.reviewing.on, isTrue);
      },
    );

    test('waits for the test where a course has one, and turning reviewing '
        'off then unticks the courses', () async {
      final state = await _onCourse(_reviewer());
      state.settings.reviewWish = true;
      await pumpEventQueue();
      expect(state.reviewing.code, isNull);
      // Reviewing left on with no code, as a restore can leave it, is the
      // wish to review.
      state.settings.reviewDecks = true;
      await pumpEventQueue();
      expect(state.reviewing.on, isFalse);
      expect(state.settings.reviewWish, isTrue);
      expect(state.reviewing.code, isNull);

      tickReviewCourse(state, _teEn);
      state.reviewing.turnOff();
      await pumpEventQueue();
      expect(state.settings.reviewWish, isFalse);
      expect(state.settings.reviewPairs, isEmpty);
    });

    test(
      'still waits where a lowered level leaves nothing to review',
      () async {
        final state = await _onCourse(_reviewer());
        state.settings.reviewWish = true;
        await pumpEventQueue();

        // Telugu is taken back. No course to review is not a course with no
        // test, so this is no way to a code.
        state.settings.spokenLanguages = const <String>['en'];
        await pumpEventQueue();

        expect(reviewableCoursesOf(state), isEmpty);
        expect(state.reviewing.code, isNull);
        expect(state.reviewing.on, isFalse);
        expect(state.settings.reviewWish, isTrue);
      },
    );

    test('is made when the test is finished, and only that is kept', () async {
      final state = await _onCourse(_reviewer());
      final before = state.settings.toStored();
      state.settings.reviewWish = true;
      await pumpEventQueue();

      state.recordReviewTest(_teEn, 'read fluent 50%, 20 questions');

      expect(state.reviewing.code, isNotNull);
      expect(state.reviewing.on, isTrue);
      expect(state.settings.reviewTests['te'], (
        day: dateOnly(state.now()),
        native: 'en',
        result: 'read fluent 50%, 20 questions',
      ));
      expect(_changedSince(before, state), isEmpty);
      expect(state.progress.log, isEmpty);
    });
  });

  group('the run', () {
    testWidgets('writes no learning data: it keeps that it was taken, and '
        'ends on the code', (tester) async {
      usePhone(tester);
      late Map<String, String> before;
      late String log;
      final state = await _startSpanishTest(
        tester,
        before: (state) {
          before = state.settings.toStored();
          log = (state.progress as MemoryProgress).exportJsonl();
        },
      );
      final l10n = l10nOf(tester);

      await tester.tap(find.byKey(const ValueKey<String>('find-level-expert')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 60 && _dontKnow.evaluate().isNotEmpty; i++) {
        await _tapShown(tester, _dontKnow);
      }

      expect(find.byType(ReviewTestDonePage), findsOneWidget);
      expect(find.text(l10n.reviewTestFinished), findsOneWidget);
      final code = state.reviewing.code;
      expect(code, isNotNull);
      expect(find.text('$code'), findsOneWidget);
      expect(state.reviewing.on, isTrue);
      final taken = state.settings.reviewTests['es']!;
      expect(taken.day, dateOnly(state.now()));
      expect(taken.native, 'en');
      expect(taken.result, endsWith('questions'));

      expect(_changedSince(before, state), isEmpty);
      expect((state.progress as MemoryProgress).exportJsonl(), log);
      expect(state.progress.withdrawals, isEmpty);
      expect(state.settings.placementRunOf('es'), isNull);
      expect(state.settings.reviewTestRunOf('es'), isNull);
    });

    testWidgets('after an earlier level test, answered rightly, leaves all '
        'that test wrote as it was', (tester) async {
      usePhone(tester);
      // A date after the check of unconfirmed credit began.
      final state = await _spanishKnower(now: DateTime(2026, 12, 20, 19));
      await _seedLevelTest(state);
      expect(state.unconfirmedMomentsOf('es'), isNotEmpty);
      late Map<String, String> before;
      late String log;
      await _startSpanishTest(
        tester,
        on: state,
        before: (state) {
          before = state.settings.toStored();
          log = (state.progress as MemoryProgress).exportJsonl();
        },
      );

      await tester.tap(find.byKey(const ValueKey<String>('find-level-expert')));
      await tester.pumpAndSettle();
      final run = tester.widget<V3RunPage>(find.byType(V3RunPage)).run;
      for (var i = 0; i < 60 && _dontKnow.evaluate().isNotEmpty; i++) {
        await _answer(tester, run);
      }

      expect(find.byType(ReviewTestDonePage), findsOneWidget);
      expect(run.rightAnswers, greaterThan(0));
      // Reading is asked, though the level test verified it.
      expect(state.settings.reviewTests['es']!.result, contains('read '));
      expect(_changedSince(before, state), isEmpty);
      expect((state.progress as MemoryProgress).exportJsonl(), log);
      expect(state.progress.withdrawals, isEmpty);
      // There was something to learn from the outcome, which a run that
      // looked would have written.
      state.refreshPlacementSignals('es', state.placementRunPlan('es')!);
      expect(
        state.settings.placementOutcomesOf('es').single.signals,
        isNotEmpty,
      );
    });

    testWidgets('left part-way, is kept in a setting of its own, past a '
        'restart, and offered back', (tester) async {
      usePhone(tester);
      final state = await _startSpanishTest(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.byKey(const ValueKey<String>('find-level-expert')));
      await tester.pumpAndSettle();
      await _tapShown(tester, _dontKnow);
      await tester.tap(find.byTooltip(l10n.drillEndSession));
      await tester.pumpAndSettle();

      expect(find.text(l10n.reviewTestPaused), findsOneWidget);
      final run = state.settings.reviewTestRunOf('es');
      expect(run, isNotNull);
      expect(state.settings.placementRunOf('es'), isNull);
      expect(state.reviewing.code, isNull);
      final reopened = SettingsNotifier()..restore(state.settings.toStored());
      expect(reopened.reviewTestRunOf('es'), run);

      // The toast goes before the row under it is tapped.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await scrollListTo(tester, _testRow);
      await _tapShown(tester, _testRow);
      expect(
        find.text(l10n.reviewTestResumeBody('Spanish', 1)),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.findLevelResumeGo));
      await tester.pumpAndSettle();
      expect(find.text(l10n.placementQuestionNumber(2)), findsOneWidget);
    });
  });

  group('while the code waits', () {
    testWidgets('a known language\'s sheet has the button, until the test is '
        'taken', (tester) async {
      usePhone(tester);
      final state = await _spanishKnower();
      state.settings.reviewWish = true;
      await pumpScreen(
        tester,
        Scaffold(
          body: LanguageSkillsSheet(view: _spanish(state), details: true),
        ),
        state: state,
      );
      final button = find.byKey(
        const ValueKey<String>('languages-review-take'),
      );
      expect(button, findsOneWidget);

      state.recordReviewTest(const ReviewPair('es', 'en'), '20 questions');
      await tester.pumpAndSettle();
      expect(button, findsNothing);
    });

    testWidgets('the Decks row, the course card and the Settings row say so', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _onCourse(_reviewer()..reviewWish = true);
      await pumpScreen(tester, const DecksPage(), state: state);
      var l10n = l10nOf(tester);
      expect(
        find.descendant(
          of: find.byKey(ReviewDecksRow.rowKey),
          matching: find.text(l10n.reviewWaitingDecks('Telugu')),
        ),
        findsOneWidget,
      );

      await pumpScreen(
        tester,
        withLanguageList(const ReviewingPage()),
        state: state,
      );
      l10n = l10nOf(tester);
      await scrollListTo(tester, find.byKey(ReviewCourseCard.testKey(_teEn)));
      expect(find.byKey(ReviewCourseCard.testKey(_teEn)), findsOneWidget);
      expect(find.byKey(ReviewCourseCard.oneKey(_teEn)), findsNothing);

      await pumpScreen(tester, const SettingsPage(), state: state);
      l10n = l10nOf(tester);
      await scrollListTo(tester, find.text(l10n.reviewWaitingRow));
      expect(find.text(l10n.reviewWaitingRow), findsOneWidget);
    });

    testWidgets('a unit\'s Review button offers the test', (tester) async {
      usePhone(tester);
      final state = await _onCourse(_reviewer()..reviewWish = true);
      // A unit has its Review button for a course ticked to be reviewed.
      tickReviewCourse(state, _teEn);
      await pumpScreen(tester, const UnitPage(deckId: wordsDeck), state: state);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.unitReview));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewTestOfferTitle), findsOneWidget);
      await tester.tap(find.text(l10n.reviewFirstNotNow));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(state.reviewing.code, isNull);
    });
  });

  group('the card on Today', () {
    final card = find.byKey(const ValueKey<String>('today-tests'));
    final where = find.byKey(const ValueKey<String>('today-tests-where'));
    final cross = find.byKey(const ValueKey<String>('today-tests-not-now'));

    testWidgets('"Not now" says where the test is; it comes back twice, a week '
        'apart, and never again', (tester) async {
      usePhone(tester);
      final settings = _reviewer()..reviewWish = true;
      AppState? shown;
      addTearDown(() => shown?.dispose());
      late AppLocalizations l10n;

      /// Today, opened [day] days after the first time.
      Future<void> today(int day) async {
        await tester.pumpWidget(const SizedBox());
        shown?.dispose();
        final state = shown = AppState.test(
          decks: MemoryDeckSource(reviewCourse(testable: true)),
          settings: settings,
          now: DateTime(2026, 10, 1 + day, 19),
        );
        await pumpScreen(tester, const TodayPage(), state: state);
        l10n = l10nOf(tester);
      }

      /// The cross, with whether a return is still to come.
      Future<void> putOff({required bool comesBack}) async {
        await _tapShown(tester, cross);
        expect(card, findsNothing);
        expect(where, findsOneWidget);
        expect(
          find.text(l10n.reviewTestComesBack),
          comesBack ? findsOneWidget : findsNothing,
        );
        await _tapShown(tester, find.text(l10n.commonGotIt));
        expect(where, findsNothing);
        expect(card, findsNothing);
      }

      await today(0);
      expect(find.text(l10n.reviewTestShort('Telugu')), findsOneWidget);
      await putOff(comesBack: true);
      await today(6);
      expect(card, findsNothing);
      await today(7);
      expect(card, findsOneWidget);
      await putOff(comesBack: true);
      await today(14);
      expect(card, findsOneWidget);
      await putOff(comesBack: false);
      await today(60);
      expect(card, findsNothing);
    });

    testWidgets('is not shown in an open that asked something else, or once '
        'there is a code', (tester) async {
      usePhone(tester);
      final state = await _onCourse(_reviewer()..reviewWish = true);
      await pumpScreen(tester, const TodayPage(), state: state);
      expect(card, findsOneWidget);
      state.promptedThisOpen.value = true;
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      state.promptedThisOpen.value = false;
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      state.recordReviewTest(_teEn, '20 questions');
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Today\'s cards, the end page and the dialogs fit, '
          '${mode.name}', (tester) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        final many = AppState.test(
          settings:
              SettingsNotifier(
                  spokenLanguages: const <String>['en', 'es', 'te', 'bn', 'mr'],
                  learningChosen: true,
                )
                ..scriptsRead = const <String, bool>{
                  'en': true,
                  'es': true,
                  'te': true,
                  'bn': true,
                  'mr': true,
                }
                ..reviewWish = true,
        );
        addTearDown(many.dispose);
        await many.load();
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];

          final one = await _onCourse(_reviewer()..reviewWish = true);
          tickReviewCourse(one, _teEn);
          await pumpScreen(
            tester,
            const TodayPage(),
            state: one,
            themeMode: mode,
          );
          expect(tester.takeException(), isNull, reason: 'one, $locale');
          await _tapShown(
            tester,
            find.byKey(const ValueKey<String>('today-tests-not-now')),
          );
          expect(tester.takeException(), isNull, reason: 'where, $locale');

          await pumpScreen(
            tester,
            const UnitPage(deckId: wordsDeck),
            state: one,
            themeMode: mode,
          );
          await tester.tap(find.byTooltip(l10nOf(tester).unitReview));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'dialog, $locale');

          // Four languages waiting: three rows, then "Show all".
          await pumpScreen(
            tester,
            const TodayPage(),
            state: many,
            themeMode: mode,
          );
          expect(tester.takeException(), isNull, reason: 'many, $locale');
          await _tapShown(tester, find.text(l10nOf(tester).reviewTestShowAll));
          expect(tester.takeException(), isNull, reason: 'all, $locale');

          one.recordReviewTest(_teEn, '20 questions');
          await pumpScreen(
            tester,
            ReviewTestDonePage(state: one, course: _teEn),
            state: one,
            themeMode: mode,
          );
          expect(tester.takeException(), isNull, reason: 'end, $locale');
        }
      });
    }
  });
}
