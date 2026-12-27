// English is known in every skill until the learner says otherwise, and the
// Latin script by everyone (#926): the defaults, an install from before, and
// what other profiles and the downloads see.

import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/picker.dart';

void main() {
  final en = pickerSpokenList.firstWhere((l) => l.code == 'en');
  final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
  final hi = pickerSpokenList.firstWhere((l) => l.code == 'hi');

  AppState stateWith(SettingsNotifier settings) {
    final state = AppState.test(settings: settings);
    addTearDown(state.dispose);
    return state;
  }

  const allKnow = <SkillKey>[
    SkillKey(SkillKind.speak),
    SkillKey(SkillKind.hear),
    SkillKey(SkillKind.read, 'latin'),
    SkillKey(SkillKind.write, 'latin'),
  ];

  test('a learner with no English entry has it known in all four skills', () {
    final state = stateWith(
      SettingsNotifier(
        spokenLanguages: const <String>['hi'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    // Before anything runs, the page already reads it as known.
    final before = state.skillsOf(en);
    for (final key in allKnow) {
      expect(before.stateOf(key), SkillState.know, reason: '$key');
    }

    state.ensureEnglishKnown();

    final skills = state.skillsOf(en);
    for (final key in allKnow) {
      expect(skills.stateOf(key), SkillState.know, reason: '$key');
    }
    // The older lists follow, English after the learner's own languages.
    expect(state.settings.spokenLanguages, <String>['hi', 'en']);
    expect(state.settings.scriptsRead['en'], isTrue);
    // English is known, never learned.
    expect(state.learningCodes, isNot(contains('en')));
    expect(skills.anyLearn, isFalse);
  });

  test('a first launch is left to the setup', () {
    final state = stateWith(SettingsNotifier());
    state.ensureEnglishKnown();
    expect(state.settings.spokenLanguages, isEmpty);
    expect(state.settings.languageSkillsOf('en'), isNull);
  });

  test('English left out stays out: it is not made Well again', () {
    // With the app in English it could not be left out: it is locked.
    final state = stateWith(
      SettingsNotifier(
        appLocale: const Locale('gu'),
        spokenLanguages: const <String>['hi'],
        learningChosen: true,
      ),
    );
    state.applySkills(en, LanguageSkills());
    expect(state.skillsOf(en).isAllLeave, isTrue);
    state.ensureEnglishKnown();
    expect(state.skillsOf(en).isAllLeave, isTrue);
    expect(state.settings.languageLevelsOf('en'), <String, int>{
      for (final key in allKnow) key.id: 0,
    });
  });

  test('the Latin script is known for a language written in it', () {
    final state = stateWith(
      SettingsNotifier(
        spokenLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    final skills = state.skillsOf(es);
    expect(
      skills.stateOf(const SkillKey(SkillKind.read, 'latin')),
      SkillState.know,
    );
    expect(
      skills.stateOf(const SkillKey(SkillKind.write, 'latin')),
      SkillState.know,
    );
    expect(state.scriptsReadKnown, contains('latin'));
  });

  test('a language in the pool is not listed because of the Latin script', () {
    final state = stateWith(
      SettingsNotifier(
        spokenLanguages: const <String>['hi'],
        learningChosen: true,
      ),
    );
    expect(state.skillsOf(es).isAllLeave, isTrue);
  });

  test('Spanish learned: every skill practised, the Latin letters known', () {
    final state = stateWith(
      SettingsNotifier(
        spokenLanguages: const <String>['hi'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    expect(state.skillShape(hi).any((k) => k.script == 'latin'), isFalse);
    expect(state.skillsOf(hi).held.where((k) => k.script == 'latin'), isEmpty);
    final standing = state.standingOf(es);
    for (final key in allKnow) {
      expect(standing.practises(key), isTrue, reason: '$key');
    }
    for (final kind in const <SkillKind>[SkillKind.read, SkillKind.write]) {
      expect(standing.level(SkillKey(kind, 'latin')), SkillLevel.well);
    }
  });

  test('the Latin letters of a saved course are known once, and lessons go on '
      'practising its words', () {
    // With the app in Gujarati the Latin letters are not locked, and English
    // is still assumed.
    final state = stateWith(
      SettingsNotifier(
        appLocale: const Locale('gu'),
        spokenLanguages: const <String>['hi'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    state.settings.setLanguageSkills('es', <String, String>{
      for (final key in allKnow) key.id: 'learn',
    });
    state.settings.setLanguageLevels('es', <String, int>{
      for (final key in allKnow) key.id: SkillLevel.notYet,
    });
    const write = SkillKey(SkillKind.write, 'latin');

    state.ensureLatinKnown();

    for (final kind in const <SkillKind>[SkillKind.read, SkillKind.write]) {
      final key = SkillKey(kind, 'latin');
      expect(state.standingOf(es).level(key), SkillLevel.well);
      expect(state.standingOf(es).practises(key), isTrue);
    }
    // A level said after is kept.
    state.applyStanding(
      es,
      state
          .standingOf(es)
          .withLevel(write, SkillLevel.little, shape: state.skillShape(es)),
    );
    state.ensureLatinKnown();
    expect(state.standingOf(es).level(write), SkillLevel.little);
  });

  test('English known changes no profile\'s learned languages', () {
    final state = stateWith(
      SettingsNotifier(
        spokenLanguages: const <String>['hi'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    state.createProfile(name: 'B', languages: <String>{'bn'});
    state.ensureEnglishKnown();
    expect(state.learningCodes, isNot(contains('en')));
    for (final profile in state.profiles) {
      expect(profile.languages ?? const <String>{}, isNot(contains('en')));
    }
    state.selectProfile(state.profiles.last.id);
    expect(state.learningCodes, isNot(contains('en')));
    expect(state.skillsOf(en), englishKnownByDefault());
  });

  test('a saved Kashmiri or Sindhi Arabic answer is read as its '
      'Perso-Arabic one, and a backup keeps it', () {
    final settings = SettingsNotifier()
      ..restore(const <String, String>{
        'scripts_read': '{"ks:arabic":true,"sd:arabic":false,"hi":true}',
      });
    expect(settings.scriptsRead, <String, bool>{
      'ks': true,
      'sd': false,
      'hi': true,
    });
    final ks = pickerSpokenList.firstWhere((l) => l.code == 'ks');
    expect(ks.scriptsReadIn(settings.scriptsRead), <String>['perso_arabic']);
    final again = SettingsNotifier()..restore(settings.toStored());
    expect(again.scriptsRead, settings.scriptsRead);
  });
}
