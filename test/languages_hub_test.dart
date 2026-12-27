// The Languages page (wiki/Plan-Language-Selection.md, slice 4; the mockup
// language-selection): a card for each course with its tiles, the cards that
// ask about what explains the lessons, the app's language, and the languages
// known. At 1.4x text.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/course_explaining.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/features/languages/language_page.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/hindi_courses.dart';
import 'support/picker.dart';

/// A learner of Hindustani explained in English who also reads Bengali, which
/// the course has a unit in. With [offered], Bengali was offered before.
AppState _hindiLearner({bool offered = false}) => AppState.test(
  decks: MemoryDeckSource(hindi(bengali: const <String>{'a'})),
  settings:
      SettingsNotifier(
          spokenLanguages: const <String>['bn', 'en'],
          learningLanguages: const <String>['hi'],
          learningChosen: true,
        )
        ..scriptsRead = <String, bool>{'bn': true, 'en': true}
        ..setCourseUse('hi', 'en', offered: <String>['en', if (offered) 'bn'])
        ..languageModel = '2',
);

Future<AppState> _pump(
  WidgetTester tester,
  AppState state, {
  ThemeMode mode = ThemeMode.light,
}) {
  usePhone(tester, textScale: 1.4);
  return pumpScreen(
    tester,
    LanguagesPage(spokenList: pickerSpokenList),
    state: state,
    themeMode: mode,
  );
}

Finder _key(String key) => find.byKey(ValueKey<String>(key));

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = _key(key);
  await scrollListTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

void main() {
  group('a language newly made for a course', () {
    testWidgets('is offered on a card, and nothing moves until it is taken', (
      tester,
    ) async {
      final state = await _pump(tester, _hindiLearner());
      expect(_key('card-switch'), findsOneWidget);
      expect(state.settings.courseUse('hi'), 'en');
      expect(state.usualExplaining, 'en');
      await _tap(tester, 'card-keep');
      expect(_key('card-switch'), findsNothing);
      expect(state.settings.courseUse('hi'), 'en');
      expect(state.usualExplaining, 'en');
      expect(state.settings.useOffered('hi'), contains('bn'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('in the app\'s new language, Keep does not ask again', (
      tester,
    ) async {
      final state = await _pump(tester, _hindiLearner());
      await _tap(tester, 'languages-app');
      await _tap(tester, 'app-language-bn');
      await _tap(tester, 'card-keep');
      expect(_key('card-switch'), findsNothing);
      expect(_key('card-app-move'), findsNothing);
      expect(state.usualExplaining, 'en');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Switch makes it the usual language, and Undo puts it back', (
      tester,
    ) async {
      final state = await _pump(tester, _hindiLearner());
      await _tap(tester, 'card-switch');
      expect(state.usualExplaining, 'bn');
      expect(state.settings.courseUse('hi'), 'bn');
      await tester.tap(find.text(_l10n(tester).commonUndo));
      await tester.pumpAndSettle();
      expect(state.usualExplaining, 'en');
      expect(state.settings.courseUse('hi'), 'en');
      expect(tester.takeException(), isNull);
    });
  });

  for (final move in <bool>[true, false]) {
    testWidgets('changing the app language moves nothing; the card asks, and '
        '${move ? 'Move moves the lessons' : 'Keep leaves them'}', (
      tester,
    ) async {
      final state = await _pump(tester, _hindiLearner(offered: true));
      expect(_key('card-app-move'), findsNothing);
      await _tap(tester, 'languages-app');
      await _tap(tester, 'app-language-bn');
      expect(state.settings.appLocale, const Locale('bn'));
      expect(state.settings.courseUse('hi'), 'en');
      expect(state.usualExplaining, 'en');

      await _tap(tester, move ? 'card-app-move' : 'card-app-keep');
      expect(_key('card-app-move'), findsNothing);
      expect(state.usualExplaining, move ? 'bn' : 'en');
      expect(state.settings.courseUse('hi'), move ? 'bn' : 'en');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('each tile of a course card opens what it names', (tester) async {
    final state = await _pump(tester, _hindiLearner(offered: true));
    final l10n = _l10n(tester);

    await _tap(tester, 'tile-explained-hi');
    expect(_key('explain-bn'), findsOneWidget);
    await _tap(tester, 'explain-close');

    await _tap(tester, 'tile-minutes-hi');
    await _tap(tester, 'minutes-hi-30');
    expect(state.settings.dailyMinutesFor('hi'), 30);
    await _tap(tester, 'sheet-close');
    expect(
      find.descendant(
        of: _key('tile-minutes-hi'),
        matching: find.text(l10n.minutesValue(30)),
      ),
      findsOneWidget,
    );

    await _tap(tester, 'tile-skills-hi');
    expect(_key('slider-speak'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('past five courses, the last studied is first, the rest wait '
      'behind Show all, and the chips filter by what is practised', (
    tester,
  ) async {
    final state = AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['es', 'fr', 'de', 'hi', 'bn', 'te'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'en': true},
    );
    await state.load();
    // Spanish with its reading switched off.
    final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
    state.applyStanding(
      es,
      state
          .standingOf(es)
          .flipped(const SkillKey(SkillKind.read, 'latin'))
          .standing,
    );
    state.progress.record(
      deckId: 'te-en-a',
      cardId: 'te-en-a-0001',
      mode: DrillMode.recognition,
      grade: 4,
      now: DateTime(2026, 9, 28, 9),
    );
    usePhone(tester);
    // Tall enough for every card to be built.
    tester.view.physicalSize = const Size(390 * 3, 6000 * 3);
    await pumpScreen(
      tester,
      LanguagesPage(spokenList: pickerSpokenList),
      state: state,
    );
    final l10n = _l10n(tester);
    expect(find.text(l10n.languagesSectionLearning(6)), findsOneWidget);
    expect(
      tester.getTopLeft(_key('course-te')).dy,
      lessThan(tester.getTopLeft(_key('course-es')).dy),
    );
    // Bengali is the sixth.
    expect(_key('course-bn'), findsNothing);
    expect(_key('skill-filter-all'), findsNothing);
    expect(find.text(l10n.unitShowAll(6)), findsOneWidget);

    await _tap(tester, 'languages-show-all');
    expect(_key('course-bn'), findsOneWidget);
    await _tap(tester, 'skill-filter-read');
    expect(_key('course-hi'), findsOneWidget);
    expect(_key('course-es'), findsNothing);
    await _tap(tester, 'skill-filter-all');
    expect(_key('course-es'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the languages known list the app\'s first, and adding one opens '
      'its page', (tester) async {
    await _pump(
      tester,
      AppState.test(
        settings: SettingsNotifier(
          spokenLanguages: const <String>['bn', 'en'],
          learningLanguages: const <String>['es'],
          learningChosen: true,
        )..scriptsRead = <String, bool>{'bn': true, 'en': true},
      ),
    );
    final l10n = _l10n(tester);
    await _tap(tester, 'languages-known');
    expect(
      tester.getTopLeft(_key('known-en')).dy,
      lessThan(tester.getTopLeft(_key('known-bn')).dy),
    );
    expect(
      find.descendant(
        of: _key('known-en'),
        matching: find.textContaining(l10n.settingsAppLanguage),
      ),
      findsOneWidget,
    );
    expect(_key('known-es'), findsNothing);

    await _tap(tester, 'known-add');
    // Found by its name in a language the app is not in, as Add a language
    // finds it.
    await tester.enterText(_key('known-search'), 'ফরাসি');
    await tester.pumpAndSettle();
    expect(_key('known-pick-fr'), findsOneWidget);
    await tester.enterText(_key('known-search'), 'French');
    await tester.pumpAndSettle();
    await _tap(tester, 'known-pick-fr');
    expect(find.byType(LanguagePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the page, the app language sheet and the languages known fit '
        'at 1.4x text in ${mode.name}', (tester) async {
      await _pump(tester, _hindiLearner(), mode: mode);
      expect(tester.takeException(), isNull);
      await _tap(tester, 'languages-app');
      expect(tester.takeException(), isNull);
      await _tap(tester, 'sheet-close');
      await _tap(tester, 'languages-known');
      expect(tester.takeException(), isNull);
    });
  }
}
