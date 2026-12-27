/// The levels in the app (wiki/Plan-Language-Selection.md, slice 3): a
/// learner from before is given them, English can be said to be "Not yet" and
/// stays so, lessons stop and start again with what was practised, and Undo
/// puts it all back.
library;

import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/catalog_set.dart';
import 'package:fluenough/app/course_explaining.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_migration.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/summary_store.dart';
import 'package:fluenough/core/languages/explaining.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/picker.dart';

const _speak = SkillKey(SkillKind.speak);
const _hear = SkillKey(SkillKind.hear);
const _read = SkillKey(SkillKind.read, 'latin');
const _write = SkillKey(SkillKind.write, 'latin');

/// A Spanish deck and a Tamil course whose A1 is one deck.
const _twoCourses = <String, String>{
  'decks/es/es-en-a.yaml': '''
schema: 1
id: es-en-a
name: "A"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: es-0001, target: "uno", native: "one" }
''',
  'decks/ta/ta-path.yaml': '''
schema: 1
kind: path
id: ta-path
language: ta
units:
  - decks: [ta-a]
    milestone: A1
''',
  'decks/ta/ta-en-a.yaml': '''
schema: 1
id: ta-en-a
name: "A"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: ta-0001, target: "அ", native: "a", reading: "a" }
''',
};

void main() {
  final en = pickerSpokenList.firstWhere((l) => l.code == 'en');
  final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
  final ta = pickerSpokenList.firstWhere((l) => l.code == 'ta');

  AppState stateWith(SettingsNotifier settings) {
    final state = AppState.test(settings: settings);
    addTearDown(state.dispose);
    return state;
  }

  SettingsNotifier before() => SettingsNotifier(
    spokenLanguages: const <String>['ta'],
    learningLanguages: const <String>['es'],
    learningChosen: true,
  )..scriptsRead = <String, bool>{'ta': false};

  group('a learner from before', () {
    test('gets Well for what is known, New for a course, English Well', () {
      final state = stateWith(before())..migrateLanguages();
      final settings = state.settings;
      expect(settings.languageModel, '3');
      expect(settings.languageLevelsOf('en'), <String, int>{
        'speak': 3,
        'hear': 3,
        'read:latin': 3,
        'write:latin': 3,
      });
      final tamil = settings.languageLevelsOf('ta')!;
      expect(tamil['speak'], SkillLevel.well);
      expect(tamil['hear'], SkillLevel.well);
      final spanish = state.standingOf(es);
      // Latin letters are known with the app in English; reading and writing
      // Spanish stay in lessons.
      expect(spanish.practised, <SkillKey>{_speak, _hear, _read, _write});
      expect(spanish.level(_speak), SkillLevel.notYet);
      expect(spanish.level(_read), SkillLevel.well);
    });

    test('is moved once', () {
      final state = stateWith(before())..migrateLanguages();
      final stored = state.settings.toStored();
      state.migrateLanguages();
      expect(state.settings.toStored(), stored);
    });

    test('a new install gets no levels', () {
      final state = stateWith(SettingsNotifier())..migrateLanguages();
      expect(state.settings.languageModel, '3');
      expect(state.settings.languageLevelsOf('en'), isNull);
    });
  });

  test(
    'a course not read at launch is levelled from its placed decks',
    () async {
      // One language at a time, only Spanish, the one shown, is read.
      final state = AppState.test(
        catalog: DeckCatalog(
          MemoryDeckSource(_twoCourses),
          mode: CatalogMode.lazy,
          summaries: SummaryBook(MemorySnapshotStore()),
        ),
        settings:
            SettingsNotifier(
                spokenLanguages: const <String>['en'],
                learningLanguages: const <String>['es', 'ta'],
                learningChosen: true,
              )
              ..languageChoice = 'es'
              ..placedDecks = const <String>{'ta-en-a'},
      );
      addTearDown(state.dispose);
      await state.load();
      expect(state.settings.languageModel, '3');
      expect(state.settings.languageLevelsOf('ta')!['speak'], SkillLevel.getBy);
    },
  );

  test('Japanese added is practised in kana and kanji both', () {
    final ja = pickerSpokenList.firstWhere((l) => l.code == 'ja');
    final state = stateWith(before())..migrateLanguages();
    state.learnLanguage(ja);
    expect(
      <String>{for (final key in state.standingOf(ja).practised) ?key.script},
      <String>{'kana', 'han'},
    );
  });

  test('a reading level said well leaves the lessons as they were', () {
    final state = stateWith(before())..migrateLanguages();
    final read = SkillKey(SkillKind.read, ta.scripts.first);
    state.applyStanding(
      ta,
      LanguageStanding(
        levels: <SkillKey, int>{read: SkillLevel.notYet},
        practised: <SkillKey>{read},
      ),
    );
    state.setReadLevel(ta, SkillLevel.well);
    expect(state.learningCodes, contains('ta'));
    expect(state.standingOf(ta).practised, <SkillKey>{read});
    expect(state.standingOf(ta).level(read), SkillLevel.well);
  });

  test('English "Not yet" stays after a relaunch', () {
    // With the app in English it could not be said: it is locked.
    final state = stateWith(before()..appLocale = const Locale('gu'))
      ..migrateLanguages();
    state.applyStanding(
      en,
      state
          .standingOf(en)
          .withLevel(_read, SkillLevel.notYet, shape: state.skillShape(en)),
    );
    expect(state.standingOf(en).level(_read), SkillLevel.notYet);
    expect(state.readLevelOf('en'), ReadLevel.notYet);

    final again = stateWith(
      SettingsNotifier()..restore(state.settings.toStored()),
    )..migrateLanguages();
    again.ensureEnglishKnown();
    expect(again.standingOf(en).level(_read), SkillLevel.notYet);
    expect(again.standingOf(en).level(_write), SkillLevel.notYet);
    expect(again.standingOf(en).level(_speak), SkillLevel.well);
  });

  test('a course stopped and learned again practises what it did', () {
    final state = stateWith(before())..migrateLanguages();
    final shape = state.skillShape(es);
    state.applyStanding(
      es,
      state.standingOf(es).withLevel(_speak, SkillLevel.little, shape: shape),
    );
    // "Know it" on Understand switches it off.
    state.applyStanding(
      es,
      state.standingOf(es).withLevel(_hear, SkillLevel.well, shape: shape),
    );
    final practised = state.standingOf(es).practised;
    expect(practised, <SkillKey>{_speak, _read, _write});

    state.stopLearning(es);
    expect(state.learningCodes, isNot(contains('es')));
    expect(state.standingOf(es).level(_speak), SkillLevel.little);
    expect(state.listsLanguage(es), isTrue);

    state.learnLanguage(es);
    expect(state.learningCodes, contains('es'));
    expect(state.standingOf(es).practised, practised);
    expect(state.standingOf(es).level(_speak), SkillLevel.little);
  });

  test('a language forgotten is in no list, and Undo puts it back', () {
    // English can be forgotten only where it is not the app's language.
    final state = stateWith(before()..appLocale = const Locale('gu'))
      ..migrateLanguages();
    final undo = state.languageUndo();
    final spoken = state.settings.spokenLanguages;

    state.forgetLanguage(en);
    expect(state.listsLanguage(en), isFalse);
    expect(state.settings.spokenLanguages, isNot(contains('en')));
    expect(state.readLevelOf('en'), isNull);

    undo();
    expect(state.settings.spokenLanguages, spoken);
    expect(state.standingOf(en).level(_read), SkillLevel.well);
  });

  test('a level said of a script is what the explaining rule reads', () {
    final state = stateWith(before())..migrateLanguages();
    final script = ta.scripts.first;
    final read = SkillKey(SkillKind.read, script);
    state.applyStanding(
      ta,
      state
          .standingOf(ta)
          .withLevel(read, SkillLevel.little, shape: state.skillShape(ta)),
    );
    expect(state.readLevelOf('ta'), ReadLevel.little);
    expect(state.settings.scriptsRead['ta'], isFalse);
  });
}
