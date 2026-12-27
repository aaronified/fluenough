// The app's language, in its own script, is what a learner is taken to know
// (owner, 2026-12-27). With the app in Hindi or Bengali, English can be
// learnt and the Latin script is not assumed; with it in any other language,
// English and the Latin script stay known by default.

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/setup.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/features/languages/language_pick_list.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';

const _natives = <String, String>{
  'hi': '{ code: hi, iso639_3: hin, name: Hindi }',
  'bn': '{ code: bn, iso639_3: ben, name: Bengali }',
};

String _core(String id, String card, String target) =>
    '''
schema: 1
id: $id
part: core
language: { code: en, iso639_3: eng, name: English, script: latin }
license: CC0-1.0
tags: [script]
cards:
  - { id: $card, target: "$target" }
''';

String _layer(String native, String name, String card) =>
    '''
schema: 1
id: en-$native-$name
kind: layer
core: en-$name
native: ${_natives[native]}
name: "A"
license: CC0-1.0
cards:
  "$card": { native: "g ($native)" }
''';

/// English as the real course is taught: from Hindi and Bengali, with no
/// English layer, an alphabet unit first, then words, and a script guide.
Map<String, String> _english() => <String, String>{
  'decks/en/en-path.yaml': '''
schema: 1
kind: path
id: en-path
language: en
alphabet: [en-script-letters]
units:
  - [en-script-letters]
  - [en-words]
''',
  'decks/en/en-script-letters.yaml': _core('en-script-letters', 'en-9101', 'a'),
  'decks/en/en-words.yaml': _core(
    'en-words',
    'en-0001',
    'water',
  ).replaceFirst('tags: [script]\n', ''),
  'decks/en/en-script.yaml': '''
schema: 1
kind: "script"
part: "core"
id: "en-script"
language: "en"
features:
  - id: "two-cases"
    example: "A"
    letters: ["A", "a"]
''',
  for (final native in _natives.keys) ...<String, String>{
    'decks/en/$native/en-$native-script-letters.yaml': _layer(
      native,
      'script-letters',
      'en-9101',
    ),
    'decks/en/$native/en-$native-words.yaml': _layer(
      native,
      'words',
      'en-0001',
    ),
    'decks/en/$native/en-$native-script.yaml':
        '''
schema: 1
id: "en-$native-script"
kind: "layer"
core: "en-script"
native: ${_natives[native]}
name: "Guide in $native"
intro: "Intro."
features:
  "two-cases":
    name: "Cases"
    text: "Two shapes."
''',
  },
};

const _speak = SkillKey(SkillKind.speak);
const _hear = SkillKey(SkillKind.hear);
const _readLatin = SkillKey(SkillKind.read, 'latin');
const _writeLatin = SkillKey(SkillKind.write, 'latin');

void main() {
  SpokenLanguage language(String code) =>
      pickerSpokenList.firstWhere((l) => l.code == code);

  bool taught(String app) => app == 'hi' || app == 'bn';

  const apps = <String>['en', 'gu', 'ta', 'te', 'hi', 'bn'];

  AppState stateWith(String app) {
    final state = AppState.test(
      decks: MemoryDeckSource(_english()),
      settings: SettingsNotifier(
        appLocale: Locale(app),
        spokenLanguages: <String>[app],
        learningChosen: true,
      )..languageModel = '2',
    );
    addTearDown(state.dispose);
    return state;
  }

  /// A first launch with the app in [app], on the way through setup.
  Future<(AppState, SetupAnswers)> setUpIn(
    String app, {
    SetupDraft? draft,
  }) async {
    final state = AppState.test(
      decks: MemoryDeckSource(_english()),
      settings: SettingsNotifier(),
    );
    addTearDown(state.dispose);
    await state.load();
    final setup = SetupAnswers(state, draft: (draft ?? SetupDraft())..app = app)
      ..begin(pickerSpokenList)
      ..leaveApp();
    return (state, setup);
  }

  Set<String> decksOfCourse(AppState state) => <String>{
    for (final unit in state.courseUnits('en'))
      for (final entry in unit) entry.id,
  };

  test('every interface language names its own script', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final code = locale.languageCode;
      expect(interfaceScripts[code], language(code).script, reason: code);
    }
  });

  test("the app's language is known in its own script, and English and the "
      'Latin script only where English is not learnt from it', () {
    for (final app in apps) {
      final state = stateWith(app);
      final english = state.skillsOf(language('en'));
      expect(english.isAllLeave, taught(app), reason: app);
      if (!taught(app)) {
        expect(english, englishKnownByDefault(), reason: app);
      }
      expect(
        state.scriptsReadKnown.contains('latin'),
        !taught(app),
        reason: app,
      );
      final own = language(app);
      final skills = state.skillsOf(own);
      for (final key in <SkillKey>[
        _speak,
        _hear,
        SkillKey(SkillKind.read, own.script),
        SkillKey(SkillKind.write, own.script),
      ]) {
        expect(skills.stateOf(key), SkillState.know, reason: '$app $key');
      }
    }
    // Hindi's other script is not taken as known.
    expect(
      stateWith('hi')
          .skillsOf(language('hi'))
          .stateOf(const SkillKey(SkillKind.read, 'perso_arabic')),
      SkillState.leave,
    );
  });

  test("the phone's language is not said to be known before the app's "
      'language is picked', () async {
    final state = AppState.test(
      decks: MemoryDeckSource(_english()),
      settings: SettingsNotifier(appLocale: const Locale('te')),
    );
    addTearDown(state.dispose);
    await state.load();
    final setup = SetupAnswers(state)..begin(pickerSpokenList);
    expect(setup.draft.known, isEmpty);
  });

  test('a course starts with the scripts assumed as Know it', () async {
    for (final app in apps) {
      final (_, setup) = await setUpIn(app);
      expect(
        setup.courseStanding(language('es')).level(_readLatin),
        taught(app) ? SkillLevel.notYet : SkillLevel.well,
        reason: app,
      );
    }
    final (_, hindi) = await setUpIn('hi');
    expect(
      hindi
          .courseStanding(language('mr'))
          .level(const SkillKey(SkillKind.read, 'devanagari')),
      SkillLevel.well,
    );
  });

  test('with the app in Hindi, a fresh install learns English with its '
      'alphabet', () async {
    final (state, setup) = await setUpIn(
      'hi',
      draft: SetupDraft()..learn.add('en'),
    );
    final preset = setup.courseStanding(language('en'));
    for (final key in <SkillKey>[_readLatin, _writeLatin]) {
      expect(preset.practised, contains(key));
      expect(preset.level(key), SkillLevel.notYet);
    }

    setup.save();

    expect(decksOfCourse(state), contains('en-hi-script-letters'));
  });

  test('saying they know the Latin script drops the alphabet', () async {
    final (state, setup) = await setUpIn(
      'hi',
      draft: SetupDraft()..learn.add('en'),
    );
    final english = language('en');
    // The Write knob takes Read along.
    setup.setCourseSkills(
      'en',
      setup
          .courseStanding(english)
          .atStop(
            _writeLatin,
            knowItStop,
            shape: state.skillShape(english),
            course: true,
          ),
    );

    setup.save();

    expect(decksOfCourse(state), contains('en-hi-words'));
    expect(decksOfCourse(state), isNot(contains('en-hi-script-letters')));
  });

  test('reading another language in Latin letters starts them as Know '
      'it', () async {
    final (_, setup) = await setUpIn(
      'bn',
      draft: SetupDraft()
        ..known['fr'] = <String, int>{
          _readLatin.id: SkillLevel.getBy,
          _writeLatin.id: SkillLevel.getBy,
        },
    );
    final preset = setup.courseStanding(language('en'));
    expect(preset.level(_readLatin), SkillLevel.well);
    expect(preset.practised, isNot(contains(_readLatin)));
  });

  test('what was saved is kept when the app is changed to Hindi', () {
    final state = stateWith('en')..ensureEnglishKnown();
    state.settings.setLanguageSkills('es', <String, String>{
      _speak.id: SkillState.learn.name,
      _readLatin.id: SkillState.learn.name,
    });
    state.settings.appLocale = const Locale('hi');

    state.ensureLatinKnown();

    expect(state.skillsOf(language('en')), englishKnownByDefault());
    expect(
      state.settings.languageSkillsOf('es')![_readLatin.id],
      SkillState.learn.name,
    );
  });

  test('an install in Hindi is not given English', () {
    final state = stateWith('hi')..ensureEnglishKnown();
    expect(state.settings.languageSkillsOf('en'), isNull);
    expect(state.settings.spokenLanguages, <String>['hi']);
  });

  test('the script guide is worded in the language that explains the '
      'course', () async {
    for (final app in <String>['hi', 'bn']) {
      final state = stateWith(app);
      await state.load();
      final deck = state.deckById('en-$app-words')!;
      expect(state.scriptGuideFor(deck.language)!.name, 'Guide in $app');
    }
  });

  testWidgets("the finder leaves out the app's language, not English", (
    tester,
  ) async {
    usePhone(tester);
    Future<void> expectListed(String app, Map<String, bool> listed) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: LanguagePickList(
            views: <LanguageView>[
              for (final code in <String>['en', 'hi', 'bn'])
                LanguageView(language(code), null),
            ],
            onPick: (_) {},
            isAdded: (_) => false,
          ),
        ),
        state: stateWith(app),
      );
      for (final MapEntry(key: code, value: there) in listed.entries) {
        await tester.enterText(
          find.byKey(const ValueKey<String>('languages-add-search')),
          language(code).name,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey<String>('soon-$code')),
          there ? findsOneWidget : findsNothing,
          reason: '$app lists $code',
        );
      }
    }

    await expectListed('en', <String, bool>{'en': false, 'bn': true});
    await expectListed('bn', <String, bool>{'en': true, 'bn': false});
    // Hindi has another script to learn.
    await expectListed('hi', <String, bool>{'en': true, 'hi': true});
  });
}
