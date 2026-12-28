// Where reviewing is found (wiki/Plan-Onboarding.md, sections 9, 13 and 14):
// the row at the top of Decks, the course cards of the Review decks page and
// what they say where there is no course, one question turning reviewing on,
// and "How reviewing works" at the first review of cards.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/review/review_pairs.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/languages/verification_mark.dart';
import 'package:fluenough/features/review/daily_questions_page.dart';
import 'package:fluenough/features/review/how_reviewing_works.dart';
import 'package:fluenough/features/review/review_decks.dart';
import 'package:fluenough/features/review/review_page.dart';
import 'package:fluenough/features/settings/reviewing_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';

import 'support/deck_remote.dart';
import 'support/harness.dart';
import 'support/picker.dart';
import 'support/review_fixture.dart';

const ReviewPair _teEn = ReviewPair('te', 'en');

/// A learner who speaks [spoken] and reads the scripts of those in
/// [scripts]: by default one who can review Telugu explained in English.
SettingsNotifier _person({
  List<String> spoken = const <String>['en', 'te'],
  Map<String, bool> scripts = const <String, bool>{'en': true, 'te': true},
  List<String> learning = const <String>['te'],
}) => SettingsNotifier(
  spokenLanguages: spoken,
  learningLanguages: learning,
  learningChosen: true,
)..scriptsRead = scripts;

/// Someone who speaks English alone, and so can review nothing.
SettingsNotifier _englishOnly() => _person(
  spoken: const <String>['en'],
  scripts: const <String, bool>{'en': true},
);

Future<AppState> _state(SettingsNotifier settings) async {
  final state = await reviewState(settings: settings);
  addTearDown(state.dispose);
  return state;
}

/// Someone who can review a course whose decks [remote] has and the phone
/// does not.
Future<AppState> _awayCourse(FakeDeckRemote remote) async {
  final here = MemoryDownloadedDecks()
    ..notes['index.json'] = indexFor(remote.files);
  final now = DateTime(2026, 9, 28, 19);
  final state = AppState.test(
    decks: here,
    deckDownloads: DeckDownloads(
      fetcher: remote,
      files: here,
      clock: () => now,
    ),
    settings: _person(learning: const <String>[]),
    now: now,
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

Future<void> _tapShown(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The Review decks page with the list of languages at hand, which its read
/// of the asset is not in a widget test.
Widget _page() => withLanguageList(const ReviewingPage());

/// The line of a course card that says how far its language is checked, drawn
/// once the page has read the list of languages.
Finder _verificationLine(AppLocalizations l10n) {
  final lines = <String>{
    for (final state in NativeVerification.values)
      verificationDetail(l10n, state),
  };
  return find.byWidgetPredicate(
    (widget) => widget is Text && lines.contains(widget.data),
  );
}

/// The button of the page where there is no course.
Finder _emptyButton() => find.descendant(
  of: find.byType(NoReviewCourses),
  matching: find.byType(FilledButton),
);

void main() {
  group('the row at the top of Decks', () {
    testWidgets('is there for someone who can review, and opens the Review '
        'decks page with their course', (tester) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        const DecksPage(),
        state: await _state(_person()),
      );
      final l10n = l10nOf(tester);
      final row = find.byKey(ReviewDecksRow.rowKey);
      expect(
        find.descendant(
          of: row,
          matching: find.text(l10n.reviewSettingsSwitch),
        ),
        findsOneWidget,
      );
      await _tapShown(tester, row);
      expect(find.byType(ReviewingPage), findsOneWidget);
      expect(find.byKey(ReviewCourseCard.oneKey(_teEn)), findsOneWidget);
    });

    testWidgets('is not there for someone who cannot review, and comes as soon '
        'as they can', (tester) async {
      usePhone(tester);
      final state = await pumpScreen(
        tester,
        const DecksPage(),
        state: await _state(_englishOnly()),
      );
      expect(find.byKey(ReviewDecksRow.rowKey), findsNothing);
      state.settings
        ..spokenLanguages = const <String>['en', 'te']
        ..scriptsRead = const <String, bool>{'en': true, 'te': true};
      await tester.pumpAndSettle();
      expect(find.byKey(ReviewDecksRow.rowKey), findsOneWidget);
    });

    testWidgets('is not drawn over the results of a culture search', (
      tester,
    ) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        const DecksPage(),
        state: await _state(_person()),
      );
      expect(find.byKey(ReviewDecksRow.rowKey), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'year:1990 ');
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsOneWidget);
      expect(find.byKey(ReviewDecksRow.rowKey), findsNothing);
    });

    testWidgets('is there for someone who learns nothing', (tester) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        const DecksPage(),
        state: await _state(_person(learning: const <String>[])),
      );
      expect(find.byKey(ReviewDecksRow.rowKey), findsOneWidget);
    });
  });

  group('the Review decks page with no course', () {
    testWidgets('says a language is missing, and offers to add one', (
      tester,
    ) async {
      usePhone(tester);
      await pumpScreen(tester, _page(), state: await _state(_englishOnly()));
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewNoCourses), findsOneWidget);
      // No switch to turn on for nothing.
      expect(find.byType(Switch), findsNothing);
      await _tapShown(tester, find.widgetWithText(FilledButton, l10n.knownAdd));
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('names the language whose script was never asked about', (
      tester,
    ) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        _page(),
        state: await _state(_person(scripts: const <String, bool>{'en': true})),
      );
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewScriptsGateTitle), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Telugu'), findsOneWidget);
    });
  });

  group('"Answer one question"', () {
    testWidgets('asks to turn reviewing on, ticks the course, and opens a '
        'question', (tester) async {
      usePhone(tester);
      final state = await pumpScreen(
        tester,
        _page(),
        state: await _state(_person()),
      );
      final l10n = l10nOf(tester);
      final button = find.byKey(ReviewCourseCard.oneKey(_teEn));

      await _tapShown(tester, button);
      expect(find.text(l10n.reviewTurnOnTitle), findsOneWidget);
      await _tapShown(tester, find.text(l10n.commonCancel));
      expect(state.reviewing.on, isFalse);
      expect(state.settings.reviewPairs, isNull);

      await _tapShown(tester, button);
      await _tapShown(tester, find.text(l10n.reviewTurnOn));
      expect(state.reviewing.on, isTrue);
      expect(state.reviewing.code, isNotNull);
      expect(state.settings.reviewPairs, <String>{_teEn.key});
      expect(find.byType(DailyQuestionsPage), findsOneWidget);
      expect(
        find.text(l10n.reviewQuestionYes, skipOffstage: false),
        findsOneWidget,
      );
      // One question is not a review of cards: the guide waits for that.
      expect(find.byType(HowReviewingWorks), findsNothing);
      expect(state.settings.reviewIntroShown, isFalse);
    });

    testWidgets('says what will download for a course not on the phone, gets '
        'it and asks', (tester) async {
      usePhone(tester);
      final remote = FakeDeckRemote(reviewCourse());
      final state = await pumpScreen(
        tester,
        _page(),
        state: await _awayCourse(remote),
      );
      final l10n = l10nOf(tester);
      expect(
        remote.asked.where((path) => path.startsWith('decks/te/')),
        isEmpty,
      );
      await _tapShown(tester, find.byKey(ReviewCourseCard.oneKey(_teEn)));
      // The banner above the usual words: what comes, and that it is for
      // reviewing only.
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('for reviewing only'),
        ),
        findsOneWidget,
      );
      await _tapShown(tester, find.text(l10n.reviewTurnOn));
      expect(remote.asked, contains('decks/te/$wordsDeck.yaml'));
      expect(find.byType(DailyQuestionsPage), findsOneWidget);
      expect(
        find.text(l10n.reviewQuestionYes, skipOffstage: false),
        findsOneWidget,
      );
      expect(state.settings.learningLanguages, isEmpty, reason: 'not learned');
      expect(state.settings.reviewPairs, <String>{_teEn.key});
    });

    testWidgets('says why the decks did not come, and gets them on Retry', (
      tester,
    ) async {
      usePhone(tester);
      final remote = FakeDeckRemote(reviewCourse());
      await pumpScreen(tester, _page(), state: await _awayCourse(remote));
      final l10n = l10nOf(tester);
      final question = find.text(l10n.reviewQuestionYes, skipOffstage: false);
      remote.failAll = FetchFailure.offline;
      await _tapShown(tester, find.byKey(ReviewCourseCard.oneKey(_teEn)));
      await _tapShown(tester, find.text(l10n.reviewTurnOn));
      expect(find.byType(DailyQuestionsPage), findsOneWidget);
      expect(find.text(l10n.downloadsOffline), findsOneWidget);
      expect(question, findsNothing);

      remote.failAll = null;
      await _tapShown(
        tester,
        find.widgetWithText(FilledButton, l10n.commonRetry),
      );
      expect(find.text(l10n.downloadsOffline), findsNothing);
      expect(question, findsOneWidget);
    });
  });

  group('"How reviewing works"', () {
    testWidgets('does not open when reviewing is turned on', (tester) async {
      usePhone(tester);
      final state = await pumpScreen(
        tester,
        _page(),
        state: await _state(_person()),
      );
      final l10n = l10nOf(tester);
      await _tapShown(tester, find.byType(Switch));
      await _tapShown(tester, find.text(l10n.reviewTurnOn));
      expect(state.reviewing.on, isTrue);
      expect(find.byType(HowReviewingWorks), findsNothing);
    });

    testWidgets('opens at the first review of cards, once', (tester) async {
      usePhone(tester);
      final state = await reviewState(reviewing: true);
      addTearDown(state.dispose);
      state.settings.reviewIntroShown = false;
      await pumpScreen(
        tester,
        const ReviewPage(deckId: wordsDeck),
        state: state,
      );
      expect(find.byType(HowReviewingWorks), findsOneWidget);
      expect(state.settings.reviewIntroShown, isTrue);
      await pumpScreen(
        tester,
        const ReviewPage(deckId: wordsDeck),
        state: state,
      );
      expect(find.byType(HowReviewingWorks), findsNothing);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the Decks row, the course card, the turn-on dialog and the '
          'empty pages fit, ${mode.name}', (tester) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];
          await pumpScreen(
            tester,
            const DecksPage(),
            state: await _state(_person()),
            themeMode: mode,
          );
          expect(find.byKey(ReviewDecksRow.rowKey), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'Decks, $locale');

          await pumpScreen(
            tester,
            _page(),
            state: await _awayCourse(FakeDeckRemote(reviewCourse())),
            themeMode: mode,
          );
          expect(_verificationLine(l10nOf(tester)), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'card, $locale');
          await _tapShown(tester, find.byKey(ReviewCourseCard.oneKey(_teEn)));
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'dialog, $locale');

          await pumpScreen(
            tester,
            _page(),
            state: await _state(_englishOnly()),
            themeMode: mode,
          );
          expect(tester.widget<FilledButton>(_emptyButton()).enabled, isTrue);
          expect(tester.takeException(), isNull, reason: 'empty, $locale');

          await pumpScreen(
            tester,
            _page(),
            state: await _state(
              _person(scripts: const <String, bool>{'en': true}),
            ),
            themeMode: mode,
          );
          expect(_emptyButton(), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'script, $locale');
        }
      });
    }
  });
}
