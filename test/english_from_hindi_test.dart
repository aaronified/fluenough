// The app's language, in its own script, is what a learner is taken to know
// (owner, 2026-12-27), and is locked, English with the app in English too.
// With the app in Hindi or Bengali, English can be learnt and the Latin script
// is not assumed; with it in any other language, English and the Latin script
// stay known by default.

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/placement_recheck.dart';
import 'package:fluenough/app/placement_run_setup.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/setup.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/grading/answer_grader.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/core/models/card.dart' as models show Card;
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/placement/placement_questions.dart'
    show PlacementSkill;
import 'package:fluenough/core/scheduling/session_queue.dart';
import 'package:fluenough/features/drill/drill_session.dart';
import 'package:fluenough/features/languages/known_languages_page.dart'
    show levelsSummary;
import 'package:fluenough/features/languages/language_page.dart';
import 'package:fluenough/features/languages/language_pick_list.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/features/placement/path_places.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';
import 'support/v3_write.dart';

const _natives = <String, String>{
  'hi': '{ code: hi, iso639_3: hin, name: Hindi }',
  'bn': '{ code: bn, iso639_3: ben, name: Bengali }',
};

String _core(String id, String card, String target, {bool letter = false}) =>
    '''
schema: 1
id: $id
part: core
language: { code: en, iso639_3: eng, name: English, script: latin }
license: CC0-1.0
tags: [script]
cards:
  - { id: $card, target: "$target"${letter ? ', pos: letter' : ''} }
''';

String _layer(String native, String name, String card, [String? meaning]) =>
    '''
schema: 1
id: en-$native-$name
kind: layer
core: en-$name
native: ${_natives[native]}
name: "A"
license: CC0-1.0
cards:
  "$card": { native: "${meaning ?? 'g ($native)'}" }
''';

/// English as the real course is taught: from Hindi and Bengali, with no
/// English layer, the alphabet units first, then words, and a script guide.
Map<String, String> _english() => <String, String>{
  'decks/en/en-path.yaml': '''
schema: 1
kind: path
id: en-path
language: en
alphabet: [en-script-letters, en-script-capitals]
units:
  - [en-script-letters]
  - [en-script-capitals]
  - [en-words]
''',
  'decks/en/en-script-letters.yaml': _core(
    'en-script-letters',
    'en-9101',
    'a',
    letter: true,
  ),
  'decks/en/en-script-capitals.yaml': _core(
    'en-script-capitals',
    'en-9201',
    'A',
    letter: true,
  ),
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
    'decks/en/$native/en-$native-script-capitals.yaml': _layer(
      native,
      'script-capitals',
      'en-9201',
      'G ($native)',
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
const _readDevanagari = SkillKey(SkillKind.read, 'devanagari');
const _writeDevanagari = SkillKey(SkillKind.write, 'devanagari');
const _readUrdu = SkillKey(SkillKind.read, 'perso_arabic');
const _writeUrdu = SkillKey(SkillKind.write, 'perso_arabic');

/// Hindustani as the Hindi app knows it: Devanagari and speech, at "I get by"
/// as an earlier setup saved them.
final Map<String, int> _hindiSaid = <String, int>{
  for (final key in <SkillKey>[
    _speak,
    _hear,
    _readDevanagari,
    _writeDevanagari,
  ])
    key.id: SkillLevel.getBy,
};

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

  Finder track(SkillKey key) =>
      find.byKey(ValueKey<String>('slider-${key.id}'));

  /// Whether a screen reader can move [key]'s slider neither way.
  void expectLocked(WidgetTester tester, SkillKey key) => expect(
    tester.getSemantics(track(key)),
    isSemantics(hasIncreaseAction: false, hasDecreaseAction: false),
    reason: key.id,
  );

  /// [code]'s own page.
  Future<AppState> openPage(
    WidgetTester tester,
    AppState state,
    String code,
  ) async {
    usePhone(tester, textScale: 1.4);
    if (state.status == CatalogStatus.loading) await state.load();
    await pumpScreen(
      tester,
      LanguagePage(
        view: languageViews(
          state,
          pickerSpokenList,
        ).firstWhere((v) => v.code == code),
        all: pickerSpokenList,
      ),
      state: state,
    );
    return state;
  }

  /// A Write drill of the one card of [deckId].
  DrillSession write(AppState state, String deckId) {
    final session = DrillSession(
      state: state,
      items: <SessionItem>[
        SessionItem(
          card: state.deckById(deckId)!.cards.single,
          mode: DrillMode.production,
          state: null,
        ),
      ],
    );
    addTearDown(session.dispose);
    return session;
  }

  Future<AppState> learningEnglish() async {
    final state = stateWith('hi');
    await state.load();
    state.learnLanguage(language('en'));
    return state;
  }

  test('a capital letter of the alphabet has to be typed as one, and a small '
      'letter is as forgiving as before', () async {
    final state = await learningEnglish();
    AnswerOutcome typed(String deck, String answer) =>
        (write(state, deck)..check(answer)).answer!.graded!.outcome;

    expect(typed('en-hi-script-capitals', 'a'), AnswerOutcome.wrong);
    expect(typed('en-hi-script-capitals', 'A'), AnswerOutcome.exact);
    // A phone keyboard capitalises by itself.
    expect(typed('en-hi-script-letters', 'A'), AnswerOutcome.exact);
  });

  test('an English letter written counts for the Script skill', () async {
    final state = await learningEnglish();

    write(state, 'en-hi-script-letters').check('a');

    expect(
      <(String, DrillMode, String?)>[
        for (final e in state.progress.scriptLog) (e.cardId, e.mode, e.script),
      ],
      <(String, DrillMode, String?)>[
        ('en-9101', DrillMode.writeScript, 'latin'),
      ],
    );
  });

  for (final read in <bool>[true, false]) {
    test(
      'after Find my level ${read ? 'with English words read, the alphabet '
                'counts as passed' : 'with no words read, the path still '
                'opens the letters'}',
      () async {
        final state = await learningEnglish();
        expect(PathPlaces.of(state, 'en').letters?.number, 1);
        final plan = state.placementRunPlan('en')!;

        FinishedV3(plan, <PlacementSkill>{
          PlacementSkill.read,
          PlacementSkill.write,
        }, read).write(state, 'en', plan);

        for (final deck in <String>[
          'en-hi-script-letters',
          'en-hi-script-capitals',
        ]) {
          expect(state.isFinished(state.deckById(deck)!), read, reason: deck);
        }
        expect(PathPlaces.of(state, 'en').letters?.number, read ? null : 1);
      },
    );
  }

  test('word-order tiles keep the capital of the English I, and no other', () {
    models.Card sentence(String deck, String text) =>
        models.Card(id: '$deck-1', deckId: deck, target: text, native: 'x');
    final english = sentence('en-words', "Here I am, I'm In.");
    final italian = sentence('it-words', 'I bambini.');

    expect(english.tilesOfSpelling(english.target), <String>[
      'here',
      'I',
      'am',
      ',',
      "I'm",
      'in',
      '.',
    ]);
    expect(italian.tilesOfSpelling(italian.target), <String>[
      'i',
      'bambini',
      '.',
    ]);
  });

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

  test("adding Hindustani's other script with the app in Hindi practises only "
      'that', () async {
    final (state, setup) = await setUpIn(
      'hi',
      draft: SetupDraft()
        ..learn.add('hi')
        ..scripts['hi'] = <String>['perso_arabic'],
    );
    final hindustani = language('hi');
    final urdu = <SkillKey>{_readUrdu, _writeUrdu};
    expect(setup.courseStanding(hindustani).practised, urdu);

    setup.save();

    final standing = state.standingOf(hindustani);
    expect(standing.practised, urdu);
    for (final key in <SkillKey>[
      _speak,
      _hear,
      _readDevanagari,
      _writeDevanagari,
    ]) {
      expect(standing.level(key), SkillLevel.well, reason: key.id);
    }
  });

  test("a level already saved of the app's language is shown as Know it, not "
      'taught and not written over', () async {
    final state = stateWith('hi');
    await state.load();
    state.settings.setLanguageLevels('hi', _hindiSaid);
    final hindustani = language('hi');
    expect(state.standingOf(hindustani).level(_speak), SkillLevel.well);

    state.learnLanguage(hindustani, scripts: <String>{'perso_arabic'});

    expect(state.standingOf(hindustani).practised, <SkillKey>{
      _readUrdu,
      _writeUrdu,
    });
    final kept = state.settings.languageLevelsOf('hi')!;
    for (final MapEntry(:key, :value) in _hindiSaid.entries) {
      expect(kept[key], value, reason: key);
    }
  });

  test(
    "the app's script counts as read over an older answer that it is not",
    () {
      final state = stateWith('bn');
      state.settings.scriptsRead = <String, bool>{'bn': false};

      expect(state.scriptsReadKnown, contains('bengali'));
      expect(state.settings.scriptsRead['bn'], isFalse, reason: 'kept');
    },
  );

  test('a course of the language the app is changed to is left as it is, and '
      'is known once stopped', () async {
    final state = stateWith('en');
    await state.load();
    final bengali = language('bn');
    state.learnLanguage(bengali);
    final practised = state.standingOf(bengali).practised;
    expect(practised, contains(_speak));

    state.settings.appLocale = const Locale('bn');

    expect(state.standingOf(bengali).practised, practised);
    expect(state.lockedKeys(bengali), isEmpty);
    expect(state.reviewerLanguages().known, isNot(contains('bn')));
    expect(state.factLanguageChoices, isNot(contains('bn')));

    state.stopLearning(bengali);

    expect(state.reviewerLanguages().known, contains('bn'));
    expect(state.factLanguageChoices, contains('bn'));

    expect(state.standingOf(bengali).practised, isEmpty);
    expect(state.standingOf(bengali).level(_speak), SkillLevel.well);
    expect(
      state.settings.languageLevelsOf('bn')![_speak.id],
      SkillLevel.notYet,
    );
  });

  test('English said only to be read keeps the Latin script known in writing, '
      'in setup and after', () async {
    final (state, setup) = await setUpIn(
      'gu',
      draft: SetupDraft()
        ..learn.add('es')
        ..known['en'] = <String, int>{_readLatin.id: SkillLevel.well},
    );
    final spanish = language('es');
    final preset = setup.courseStanding(spanish);
    expect(preset.level(_writeLatin), SkillLevel.well);
    expect(preset.practised, isNot(contains(_writeLatin)));

    setup.save();

    expect(state.standingOf(spanish).level(_writeLatin), SkillLevel.well);
    expect(state.standingOf(spanish).practised, isNot(contains(_writeLatin)));
  });

  test('English said not to be read leaves the Latin script to be learnt, '
      'writing too', () async {
    final (_, setup) = await setUpIn(
      'gu',
      draft: SetupDraft()
        ..learn.add('es')
        ..known['en'] = <String, int>{_readLatin.id: SkillLevel.notYet},
    );
    final preset = setup.courseStanding(language('es'));
    for (final key in <SkillKey>[_readLatin, _writeLatin]) {
      expect(preset.level(key), SkillLevel.notYet, reason: key.id);
    }
  });

  test('an install that said only how it reads English still knows how to '
      'write Latin', () {
    final state = stateWith('gu');
    state.settings.setLanguageLevels('en', <String, int>{
      _readLatin.id: SkillLevel.well,
    });

    expect(
      state.autoKnownKeysOf('es', state.skillShape(language('es'))),
      containsAll(<SkillKey>[_readLatin, _writeLatin]),
    );
  });

  testWidgets("on Hindustani's page with the app in Hindi, speech and "
      'Devanagari do not move and the other script does', (tester) async {
    final state = stateWith('hi');
    state.settings.setLanguageLevels('hi', _hindiSaid);
    await openPage(tester, state, 'hi');

    expect(find.text(l10nOf(tester).languagesAppLockedSkills), findsOneWidget);
    for (final key in <SkillKey>[_speak, _readDevanagari]) {
      expectLocked(tester, key);
      await tapStop(tester, key.id, 0, stops: 4);
    }
    expect(state.settings.languageLevelsOf('hi'), _hindiSaid);

    await tapStop(tester, _readUrdu.id, SkillLevel.little, stops: 4);

    final kept = state.settings.languageLevelsOf('hi')!;
    expect(kept[_readUrdu.id], SkillLevel.little);
    for (final MapEntry(:key, :value) in _hindiSaid.entries) {
      expect(kept[key], value, reason: key);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("on the page of the app's own language nothing moves", (
    tester,
  ) async {
    final state = await openPage(tester, stateWith('bn'), 'bn');

    expect(
      find.text(l10nOf(tester).languagesAppLocked('Bengali')),
      findsOneWidget,
    );
    for (final key in <SkillKey>[
      _speak,
      _hear,
      const SkillKey(SkillKind.read, 'bengali'),
      const SkillKey(SkillKind.write, 'bengali'),
    ]) {
      expectLocked(tester, key);
      await tapStop(tester, key.id, 0, stops: 4);
    }
    expect(state.settings.languageLevelsOf('bn'), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('in an English course learnt from Hindi, reading does not go to '
      'Skip, and writing does', (tester) async {
    final state = stateWith('hi');
    await state.load();
    state.learnLanguage(language('en'));
    await openPage(tester, state, 'en');

    await tapStop(tester, _readLatin.id, 3, stops: 5);
    await tapStop(tester, _readLatin.id, 0, stops: 5);
    expect(state.standingOf(language('en')).practised, contains(_readLatin));
    expect(
      state.standingOf(language('en')).level(_readLatin),
      SkillLevel.notYet,
      reason: 'the knob stops at New',
    );

    await tapStop(tester, _writeLatin.id, 0, stops: 5);
    final practised = state.standingOf(language('en')).practised;
    expect(practised, contains(_readLatin));
    expect(practised, isNot(contains(_writeLatin)));
  });

  for (final (app, name) in const <(String, String)>[
    ('gu', 'Gujarati'),
    ('en', 'English'),
  ]) {
    testWidgets("setup's languages you know shows $name, the app's language, "
        'as Well, and locked', (tester) async {
      usePhone(tester, textScale: 1.4);
      final state = AppState.test(
        decks: MemoryDeckSource(_english()),
        settings: SettingsNotifier(),
      );
      addTearDown(state.dispose);
      final script = language(app).script;
      final own = <SkillKey>[
        _speak,
        _hear,
        SkillKey(SkillKind.read, script),
        SkillKey(SkillKind.write, script),
      ];
      await pumpScreen(
        tester,
        OnboardingFlow(
          startAt: SetupSteps.known,
          choices: pickerSpokenList,
          draft: SetupDraft()
            ..app = app
            ..settledApp = app
            ..known[app] = <String, int>{
              for (final key in own) key.id: SkillLevel.getBy,
            },
        ),
        state: state,
      );
      final text = l10nOf(tester);
      final shown = levelsSummary(
        text,
        LanguageStanding(
          levels: <SkillKey, int>{for (final key in own) key: SkillLevel.well},
        ),
      );
      expect(find.text(shown), findsOneWidget);

      await tester.tap(find.byKey(ValueKey<String>('setup-known-head-$app')));
      await tester.pumpAndSettle();

      expect(find.text(text.languagesAppLocked(name)), findsOneWidget);
      for (final key in own) {
        expectLocked(tester, key);
      }
    });
  }

  test('English taken out and then made the app language asks for no level '
      'when setup changes the app back', () async {
    final state = stateWith('gu');
    await state.load();
    state.forgetLanguage(language('en'));
    state.settings.appLocale = const Locale('en');

    final setup = SetupAnswers(state, redo: true)
      ..begin(pickerSpokenList)
      ..chooseApp('gu')
      ..leaveApp();

    expect(setup.needsLevel, isNull);
  });

  for (final first in const <String>['gu', 'hi']) {
    test('set up in $first without saying English, then again in English: '
        'English is known, and stays known when the app leaves it', () async {
      final (state, setup) = await setUpIn(first);
      setup.save();

      SetupAnswers(state, redo: true)
        ..begin(pickerSpokenList)
        ..chooseApp('en')
        ..leaveApp()
        ..saveChanges();
      state.settings.appLocale = const Locale('gu');

      expect(state.skillsOf(language('en')), englishKnownByDefault());
      expect(state.reviewerLanguages().known, contains('en'));
      expect(state.reviewerLanguages().readsScript['en'], isTrue);
    });
  }

  test("the app's language counts as known for reviews and facts once the app "
      'is switched to it, with nothing saved for it', () {
    final state = stateWith('gu');
    state.settings
      ..spokenLanguages = <String>['gu', 'en']
      ..scriptsRead = <String, bool>{'gu': true, 'en': true}
      ..reviewPairs = <String>{'en/bn'};
    expect(state.reviewsLanguage('en'), isFalse);

    state.settings.appLocale = const Locale('bn');

    expect(state.reviewsLanguage('en'), isTrue);
    expect(state.factLanguageChoices, <String>['gu', 'en', 'bn']);
    expect(state.settings.spokenLanguages, <String>['gu', 'en']);
    expect(state.settings.languageSkillsOf('bn'), isNull);
    expect(state.settings.languageLevelsOf('bn'), isNull);
    expect(state.settings.scriptsRead, <String, bool>{'gu': true, 'en': true});
  });

  test('an English course picked before the app was changed to English is '
      'dropped', () async {
    final (state, setup) = await setUpIn(
      'hi',
      draft: SetupDraft()..learn.add('en'),
    );

    setup
      ..chooseApp('en')
      ..leaveApp()
      ..save();

    expect(state.learningCodes, isNot(contains('en')));
    expect(state.skillsOf(language('en')), englishKnownByDefault());
  });

  testWidgets("setup's summary locks speech and Devanagari for a Hindustani "
      'course', (tester) async {
    usePhone(tester, textScale: 1.4);
    final state = AppState.test(
      decks: MemoryDeckSource(_english()),
      settings: SettingsNotifier(),
    );
    addTearDown(state.dispose);
    await pumpScreen(
      tester,
      OnboardingFlow(
        startAt: SetupSteps.check,
        choices: pickerSpokenList,
        draft: SetupDraft()
          ..app = 'hi'
          ..settledApp = 'hi'
          ..known['hi'] = _hindiSaid
          ..learn.add('hi')
          ..scripts['hi'] = <String>['perso_arabic'],
      ),
      state: state,
    );
    final tile = find.byKey(const ValueKey<String>('setup-skills-hi'));
    await scrollListTo(tester, tile);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    ({Map<String, int> levels, List<String> practised})? set() =>
        SetupDraft.fromJson(state.settings.setupDraft)?.skills['hi'];
    expectLocked(tester, _speak);
    await tapStop(tester, _speak.id, 1, stops: 5);
    expect(set(), isNull);

    await tapStop(tester, _readUrdu.id, 3, stops: 5);
    expect(set()!.practised, contains(_readUrdu.id));
    expect(set()!.practised, isNot(contains(_speak.id)));
  });
}
