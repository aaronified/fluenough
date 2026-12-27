// One language's page (wiki/Plan-Language-Selection.md, slice 3): what a
// learner sees and keeps when they move its sliders, learn it, stop it, or
// answer what a level check found. At 1.4x text.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/features/languages/explaining_sheets.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/hindi_courses.dart';
import 'support/picker.dart';

const _speak = SkillKey(SkillKind.speak);
const _hear = SkillKey(SkillKind.hear);
const _readDevanagari = SkillKey(SkillKind.read, 'devanagari');

/// A Bengali and English speaker learning Hindustani, whose course has
/// [telugu]'s units in Telugu too.
AppState _bengaliLearner({Set<String> telugu = const <String>{}}) =>
    AppState.test(
      decks: MemoryDeckSource(
        hindi(bengali: const <String>{'a'}, telugu: telugu),
      ),
      settings: SettingsNotifier(
        spokenLanguages: const <String>['bn', 'en'],
        learningLanguages: const <String>['hi'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'bn': true, 'en': true},
    );

Future<AppState> _pump(WidgetTester tester, {AppState? state}) {
  usePhone(tester, textScale: 1.4);
  return pumpScreen(
    tester,
    LanguagesPage(spokenList: pickerSpokenList),
    state: state ?? _bengaliLearner(),
  );
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await scrollListTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

void main() {
  testWidgets('a knob moved on a course\'s page is saved at once: "Know it" is '
      'known, and lessons leave it', (tester) async {
    final state = await _pump(tester);
    await _tap(tester, 'language-hi');
    await tapStop(tester, 'speak', SkillLevel.well, stops: 4);
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    final standing = state.standingOf(hi);
    // Speaking well says understanding well too.
    expect(standing.level(_speak), SkillLevel.well);
    expect(standing.level(_hear), SkillLevel.well);
    expect(standing.practises(_speak), isFalse);
    expect(standing.practises(_hear), isFalse);
    expect(standing.practises(_readDevanagari), isTrue);
    // The switches are the ones Settings keeps for the language.
    expect(state.settings.isOffFor(Skill.speaking, 'hi'), isTrue);
    expect(state.settings.isOffFor(Skill.listening, 'hi'), isTrue);
    expect(state.learningCodes, contains('hi'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Know it" leaves the last skill lessons practise in them, and '
      'says why', (tester) async {
    final state = _bengaliLearner();
    state.settings.setLanguageSkills('hi', <String, String>{'speak': 'learn'});
    state.settings.setOffFor(Skill.listening, 'hi', true);
    await _pump(tester, state: state);
    await _tap(tester, 'language-hi');
    await tapStop(tester, 'speak', SkillLevel.well, stops: 4);
    expect(find.text(_l10n(tester).skillsKeptOn), findsOneWidget);
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    expect(state.standingOf(hi).practises(_speak), isTrue);
    expect(state.standingOf(hi).level(_speak), SkillLevel.well);
    expect(state.learningCodes, contains('hi'));
  });

  testWidgets('a switch turns lessons\' practice of a skill off and on, '
      'leaving its level', (tester) async {
    final state = await _pump(tester);
    await _tap(tester, 'language-hi');
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    final level = state.standingOf(hi).level(_readDevanagari);
    for (final on in <bool>[false, true]) {
      await _tap(tester, 'practise-hear');
      await _tap(tester, 'practise-read:devanagari');
      expect(state.standingOf(hi).practises(_hear), on);
      expect(state.standingOf(hi).practises(_readDevanagari), on);
      expect(state.settings.isOffFor(Skill.listening, 'hi'), !on);
    }
    expect(state.standingOf(hi).level(_readDevanagari), level);
  });

  testWidgets('the only skill lessons practise cannot be switched off', (
    tester,
  ) async {
    final state = _bengaliLearner();
    state.settings.setLanguageSkills('hi', <String, String>{
      _readDevanagari.id: 'learn',
    });
    state.settings.setOffFor(Skill.listening, 'hi', true);
    state.settings.setOffFor(Skill.speaking, 'hi', true);
    await _pump(tester, state: state);
    await _tap(tester, 'language-hi');
    await _tap(tester, 'practise-read:devanagari');
    expect(find.text(_l10n(tester).skillsNeedOne), findsOneWidget);
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    expect(state.standingOf(hi).practises(_readDevanagari), isTrue);
  });

  testWidgets('a switch of an activity off in Settings does nothing until '
      '"Turn on" turns the activity on', (tester) async {
    final state = _bengaliLearner();
    state.settings.setSkillEnabled(Skill.listening, false);
    await _pump(tester, state: state);
    await _tap(tester, 'language-hi');
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    final before = state.standingOf(hi).practises(_hear);
    await _tap(tester, 'practise-hear');
    expect(state.standingOf(hi).practises(_hear), before);

    await _tap(tester, 'turn-on-hear');
    expect(state.settings.isEnabled(Skill.listening), isTrue);
    expect(find.byKey(const ValueKey<String>('turn-on-hear')), findsNothing);
    await _tap(tester, 'practise-hear');
    expect(state.standingOf(hi).practises(_hear), !before);
  });

  testWidgets('a language only known has no switches', (tester) async {
    await _pump(tester);
    await _tap(tester, 'languages-known');
    await _tap(tester, 'known-bn');
    expect(
      find.byKey(const ValueKey<String>('slider-read:bengali')),
      findsOneWidget,
    );
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('one who speaks it and cannot yet read it is told that lessons '
      'start with the script', (tester) async {
    await _pump(tester);
    // Tall enough that the whole page is built, so that the line is found
    // wherever it is.
    tester.view.physicalSize = const Size(390 * 3, 4000 * 3);
    await _tap(tester, 'language-hi');
    final line = find.text(_l10n(tester).startsWithScript);
    expect(line, findsNothing);
    await tapStop(tester, 'speak', SkillLevel.getBy, stops: 4);
    expect(line, findsOneWidget);
    await tapStop(tester, 'read:devanagari', SkillLevel.getBy, stops: 4);
    expect(line, findsNothing);
  });

  testWidgets('learning a language written in two scripts asks which, and '
      'lessons practise that one', (tester) async {
    final state = await _pump(
      tester,
      state: AppState.test(
        settings: SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: const <String>['es'],
          learningChosen: true,
        )..scriptsRead = <String, bool>{'en': true},
      ),
    );
    await _tap(tester, 'languages-add');
    await tester.enterText(
      find.byKey(const ValueKey<String>('languages-add-search')),
      'Hindustani',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'add-hi');
    await _tap(tester, 'script-devanagari');
    final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');
    final practised = state.standingOf(hi).practised;
    expect(state.learningCodes, contains('hi'));
    expect(practised, contains(const SkillKey(SkillKind.read, 'devanagari')));
    expect(practised.where((k) => k.script == 'perso_arabic'), isEmpty);
  });

  for (final move in <bool>[true, false]) {
    testWidgets('reading the language that explains a course less well asks, '
        'naming the course, and ${move ? 'Move moves it' : 'Keep keeps it'}', (
      tester,
    ) async {
      final state = _bengaliLearner();
      await state.load();
      state.chooseNative('hi', 'bn');
      await _pump(tester, state: state);
      await _tap(tester, 'languages-known');
      await _tap(tester, 'known-bn');
      await tapStop(tester, 'read:bengali', 0, stops: 4);
      final l10n = _l10n(tester);
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining(
            courseName(l10n, state, pickerSpokenList, 'hi'),
          ),
        ),
        findsWidgets,
      );
      await _tapText(
        tester,
        find.descendant(
          of: dialog,
          matching: find.byType(move ? OutlinedButton : TextButton),
        ),
      );
      expect(state.courseNative('hi'), move ? 'en' : 'bn');
      expect(state.settings.languageLevelsOf('bn')!['read:bengali'], 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('stopping a language can be undone', (tester) async {
    final state = await _pump(tester);
    await _tap(tester, 'language-hi');
    final before = state.settings.languageSkillsOf('hi');
    await _tap(tester, 'languages-stop');
    expect(state.learningCodes, isNot(contains('hi')));
    await _tapText(tester, find.text(_l10n(tester).commonUndo));
    expect(state.learningCodes, contains('hi'));
    expect(state.settings.languageSkillsOf('hi'), before);
  });

  testWidgets('Undo goes at the next tap elsewhere', (tester) async {
    await _pump(tester);
    await _tap(tester, 'language-hi');
    await _tap(tester, 'languages-stop');
    final undo = find.text(_l10n(tester).commonUndo);
    expect(undo, findsOneWidget);
    await _tapText(tester, find.byType(AppBar).first);
    expect(undo, findsNothing);
  });

  testWidgets('a reading level said on the explaining sheet is undone with '
      'the choice', (tester) async {
    final state = _bengaliLearner(telugu: const <String>{'a'});
    await state.load();
    await _pump(tester, state: state);
    await _tap(tester, 'language-hi');
    final was = state.courseNative('hi');
    await _tap(tester, 'languages-explained');
    await _tap(tester, 'explain-ask-te');
    await _tap(tester, 'read-te-2');
    expect(state.courseNative('hi'), 'te');
    await _tapText(tester, find.text(_l10n(tester).commonUndo));
    expect(state.courseNative('hi'), was);
    expect(state.settings.languageLevelsOf('te'), isNull);
  });

  for (final use in <bool>[true, false]) {
    testWidgets('a check that found less offers both levels: '
        '${use ? 'its own' : 'mine'} can be kept', (tester) async {
      final state = _bengaliLearner();
      await state.load();
      state.settings.setLevelClash('hi', (skill: 'hear', said: 2, found: 1));
      await _pump(tester, state: state);
      await _tap(tester, 'language-hi');
      final l10n = _l10n(tester);
      expect(
        find.byKey(const ValueKey<String>('languages-clash')),
        findsOneWidget,
      );
      expect(find.text(l10n.clashUse), findsOneWidget);
      expect(find.text(l10n.clashKeep), findsOneWidget);
      await _tapText(tester, find.text(use ? l10n.clashUse : l10n.clashKeep));
      expect(
        find.byKey(const ValueKey<String>('languages-clash')),
        findsNothing,
      );
      expect(state.settings.levelClashOf('hi'), isNull);
      if (use) {
        expect(state.settings.languageLevelsOf('hi')!['hear'], 1);
      }
    });
  }
}
