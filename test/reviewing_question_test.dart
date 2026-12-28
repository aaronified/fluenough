// The reviewing question (wiki/Plan-Onboarding.md, sections 6, 13 and 14):
// asked when a language page, a skills sheet or a Save of setup gives the
// first course to review, else by the card after a lesson.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/invitations.dart';
import 'package:fluenough/app/language_offer.dart';
import 'package:fluenough/app/review_courses.dart';
import 'package:fluenough/app/review_tests.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/onboarding/pace.dart';
import 'package:fluenough/core/review/review_pairs.dart';
import 'package:fluenough/features/languages/language_page.dart';
import 'package:fluenough/features/languages/language_sheets.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/features/placement/find_level_preparing.dart';
import 'package:fluenough/features/review/review_ask.dart';
import 'package:fluenough/l10n/app_localizations.dart';

import 'support/harness.dart';
import 'support/picker.dart';
import 'support/review_fixture.dart';
import 'support/setup_courses.dart';

const ReviewPair _teEn = ReviewPair('te', 'en');

/// Someone who speaks English only and learns nothing: Telugu is what would
/// give them a course to review.
SettingsNotifier _english() => SettingsNotifier(
  spokenLanguages: const <String>['en'],
  learningLanguages: const <String>[],
  learningChosen: true,
)..scriptsRead = const <String, bool>{'en': true};

/// [settings] on the small Telugu course, which has a review test where
/// [testable].
Future<AppState> _state(
  SettingsNotifier settings, {
  bool testable = true,
}) async {
  final state = await reviewState(settings: settings, testable: testable);
  addTearDown(state.dispose);
  return state;
}

LanguageView _telugu(AppState state) => LanguageView(
  pickerSpokenList.firstWhere((l) => l.code == 'te'),
  state.catalogLanguageFromDirectory('te'),
);

/// A screen with a button that opens Telugu's page, or the sheet of its
/// skills.
Widget _opener(AppState state, {bool sheet = false}) => withLanguageList(
  Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => sheet
              ? showSkillsSliders(context, pickerSpokenList, _telugu(state))
              : showLanguagePage(context, pickerSpokenList, _telugu(state)),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);

/// Sets each of [keys] to "I get by" on what is open.
Future<void> _getBy(WidgetTester tester, List<String> keys) async {
  for (final key in keys) {
    await tapStop(tester, key, SkillLevel.getBy, stops: 4);
  }
}

const List<String> _everything = <String>[
  'speak',
  'hear',
  'read:telugu',
  'write:telugu',
];

/// Android's back button.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Opens Telugu's page from [_opener], says what is known, and leaves it.
Future<void> _addTelugu(
  WidgetTester tester, {
  List<String> keys = _everything,
}) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await _getBy(tester, keys);
  await _back(tester);
}

/// A screen tall enough that every skill of a page is drawn.
void _useTallPhone(WidgetTester tester) {
  usePhone(tester);
  tester.view.physicalSize = const Size(390 * 3, 3000 * 3);
}

Future<AppState> _pumpOpener(
  WidgetTester tester, {
  SettingsNotifier? settings,
  bool testable = true,
  bool sheet = false,
}) async {
  _useTallPhone(tester);
  final state = await _state(settings ?? _english(), testable: testable);
  await pumpScreen(tester, _opener(state, sheet: sheet), state: state);
  return state;
}

Intro? _asked(AppState state) => state.settings.intros[IntroId.reviewAsk];

void main() {
  group('the question on leaving a language\'s page', () {
    testWidgets('asks once, when the page gives the first course, and No is '
        'kept for good', (tester) async {
      final state = await _pumpOpener(tester);
      expect(reviewableCoursesOf(state), isEmpty);

      await _addTelugu(tester);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewAskTitle), findsOneWidget);
      expect(
        find.text(l10n.reviewAskBody('Telugu', 'English')),
        findsOneWidget,
      );
      expect(find.text(l10n.reviewAskNote), findsOneWidget);

      // A tap outside does nothing.
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewAskTitle), findsOneWidget);

      await tester.tap(find.text(l10n.reviewQuestionNo));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(_asked(state)?.outcome, IntroOutcome.refused);
      expect(state.settings.reviewWish, isFalse);
      expect(state.reviewing.on, isFalse);
      expect(state.reviewing.code, isNull);

      // Taken away and given back: never asked again.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      for (final key in _everything) {
        await tapStop(tester, key, SkillLevel.notYet, stops: 4);
      }
      await _back(tester);
      expect(reviewableCoursesOf(state), isEmpty);
      await _addTelugu(tester);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('the back button counts as No', (tester) async {
      final state = await _pumpOpener(tester);
      await _addTelugu(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      await _back(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(_asked(state)?.outcome, IntroOutcome.refused);
    });

    testWidgets('Yes offers the one test; Later leaves it waiting, with '
        'nothing made, ticked or downloaded', (tester) async {
      final state = await _pumpOpener(tester);
      await _addTelugu(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewTestOfferTitle), findsOneWidget);
      expect(find.text(l10n.reviewTestOfferBody('Telugu')), findsOneWidget);

      await tester.tap(find.text(l10n.webInstallLater));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(_asked(state)?.outcome, IntroOutcome.done);
      expect(state.settings.reviewWish, isTrue);
      expect(state.reviewing.on, isFalse);
      expect(state.reviewing.code, isNull);
      expect(state.settings.reviewPairs, isNull);
      expect(state.reviewTestsWaitingNow(), <ReviewPair>[_teEn]);
    });

    testWidgets('Take the test ticks the course and opens it', (tester) async {
      final state = await _pumpOpener(tester);
      await _addTelugu(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.reviewTestTake));
      await tester.pumpAndSettle();
      await settleAssets(tester);
      // The first screen of the run, while its questions are made.
      expect(find.byType(FindLevelPreparingPage), findsOneWidget);
      expect(state.settings.reviewPairs, <String>{_teEn.key});
      expect(state.reviewing.code, isNull);
    });

    testWidgets('Yes turns reviewing on at once where no course has a test', (
      tester,
    ) async {
      final state = await _pumpOpener(tester, testable: false);
      await _addTelugu(tester);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewAskNoteNoTest), findsOneWidget);
      expect(find.text(l10n.reviewAskNote), findsNothing);

      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.reviewAskOnTitle(l10n.reviewSettingsSwitch)),
        findsOneWidget,
      );
      expect(
        find.text(l10n.reviewAskOnWhere(l10n.navSettings, l10n.navDecks)),
        findsOneWidget,
      );
      expect(state.reviewing.on, isTrue);
      expect(state.reviewing.code, isNotNull);
      await tester.tap(find.text(l10n.commonGotIt));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('asks nothing where the page gives no course', (tester) async {
      final state = await _pumpOpener(tester);
      // Spoken and understood, and not read: nothing to check yet.
      await _addTelugu(tester, keys: <String>['speak', 'hear']);
      expect(find.byType(AlertDialog), findsNothing);
      expect(_asked(state), isNull);
    });

    testWidgets('asks nothing of someone who wished to review and took it '
        'back', (tester) async {
      final state = await _pumpOpener(tester);
      state.settings.reviewWish = true;
      state.reviewing.turnOff();
      await _addTelugu(tester);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('the sheet of skills asks as it closes', (tester) async {
      final state = await _pumpOpener(tester, sheet: true);
      await _addTelugu(tester);
      expect(find.text(l10nOf(tester).reviewAskTitle), findsOneWidget);
      expect(_asked(state), isNull, reason: 'not answered yet');
    });
  });

  group('a change of the app\'s language', () {
    testWidgets('asks nothing there, and holds the card back until a later '
        'day', (tester) async {
      usePhone(tester);
      // An install some weeks old, whose offers were filled long ago.
      final state = await _state(
        _english()
          ..intros = Intros(
            version: kIntroVersion,
            filled: DateTime(2026, 9, 1),
          ),
      );
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppLanguageSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
        state: state,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final telugu = find.byKey(const ValueKey<String>('app-language-te'));
      await tester.ensureVisible(telugu);
      await tester.pumpAndSettle();
      await tester.tap(telugu);
      await tester.pumpAndSettle();

      expect(reviewableCoursesOf(state), <ReviewPair>[_teEn]);
      expect(find.byType(AlertDialog), findsNothing);
      expect(_asked(state), isNull);
      expect(state.summaryInvitation(state.languages.single), isNull);

      /// The app opened again on [day] of September, from what was stored.
      Future<Introduction?> invitationOn(int day) async {
        final again = AppState.test(
          decks: MemoryDeckSource(reviewCourse(testable: true)),
          settings: SettingsNotifier()..restore(state.settings.toStored()),
          now: DateTime(2026, 9, day, 19),
        );
        addTearDown(again.dispose);
        await again.load();
        return again.summaryInvitation(again.languages.single);
      }

      // A restart the same day keeps the hold.
      expect(await invitationOn(28), isNull);
      expect(await invitationOn(29), Introduction.reviewing);
    });
  });

  group('a Save of setup gone through again', () {
    /// Goes through setup again from someone learning Spanish, adds Telugu as
    /// known, and saves.
    Future<AppState> saveTelugu(WidgetTester tester) async {
      _useTallPhone(tester);
      final settings = SettingsNotifier(
        appLocale: const Locale('en'),
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      )..scriptsRead = const <String, bool>{'en': true};
      final state = AppState.test(
        decks: MemoryDeckSource(<String, String>{
          ...setupCourses(),
          ...reviewCourse(testable: true),
        }),
        settings: settings,
      );
      addTearDown(state.dispose);
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OnboardingFlow(redo: true, choices: pickerSpokenList),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        state: state,
      );
      Future<void> tapKey(String key) async {
        final finder = find.byKey(ValueKey<String>(key));
        await scrollListTo(tester, finder);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tapKey('setup-straight');
      await tapKey('setup-edit-known');
      await tapKey('setup-another');
      await tester.enterText(
        find.byKey(const ValueKey<String>('known-search')),
        'Telugu',
      );
      await tester.pumpAndSettle();
      await tapKey('known-pick-te');
      await _getBy(tester, _everything);
      // Back to the summary, then Save.
      await tapKey('setup-next');
      expect(find.byType(AlertDialog), findsNothing);
      await tapKey('setup-next');
      return state;
    }

    testWidgets('asks when it gives the first course', (tester) async {
      await saveTelugu(tester);
      expect(find.byType(OnboardingFlow), findsNothing);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewAskTitle), findsOneWidget);
      expect(
        find.text(l10n.reviewAskBody('Telugu', 'English')),
        findsOneWidget,
      );
    });

    testWidgets('makes no code where the toast\'s Undo took the course back '
        'under the question', (tester) async {
      final state = await saveTelugu(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.commonUndo));
      await tester.pumpAndSettle();
      expect(reviewableCoursesOf(state), isEmpty);
      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(state.reviewing.on, isFalse);
      expect(state.reviewing.code, isNull);
      // The answer is kept: they want to review, once there is a course.
      expect(_asked(state)?.outcome, IntroOutcome.done);
      expect(state.settings.reviewWish, isTrue);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the dialogs keep both answers in view, ${mode.name}', (
        tester,
      ) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];
          for (final testable in <bool>[true, false]) {
            // Telugu already known, so that the question is due whichever
            // language the app is in.
            final state = await _state(
              SettingsNotifier(
                spokenLanguages: const <String>['en', 'te'],
                learningLanguages: const <String>[],
                learningChosen: true,
              )..scriptsRead = const <String, bool>{'en': true, 'te': true},
              testable: testable,
            );
            await pumpScreen(
              tester,
              Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => askAboutReviewing(context, state),
                    child: const Text('open'),
                  ),
                ),
              ),
              state: state,
              themeMode: mode,
            );
            await tester.tap(find.text('open'));
            await tester.pumpAndSettle();
            final reason = '$locale, testable: $testable';
            expect(tester.takeException(), isNull, reason: reason);
            final l10n = l10nOf(tester);
            for (final answer in <String>[
              l10n.reviewQuestionNo,
              l10n.reviewQuestionYes,
            ]) {
              expect(
                find.text(answer).hitTestable(),
                findsOneWidget,
                reason: reason,
              );
            }
            await tester.tap(find.text(l10n.reviewQuestionYes));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: reason);
            final last = testable ? l10n.reviewTestTake : l10n.commonGotIt;
            expect(
              find.text(last).hitTestable(),
              findsOneWidget,
              reason: reason,
            );
          }
        }
      });
    }
  });
}
