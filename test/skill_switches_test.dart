// What a learner's lessons ask follows their skill switches and how well they
// know the letters (wiki/Plan-Language-Selection.md): a switch off leaves its
// cards out of lessons and due counts, known letters leave the letter decks,
// "Know it" switches Understand off and saying less switches it on again, and
// what was stored before the switches is brought to them once.

import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_migration.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/models/card.dart' as models show Card;
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/features/decks/path_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/picker.dart';

const _speak = SkillKey(SkillKind.speak);
const _hear = SkillKey(SkillKind.hear);
const _read = SkillKey(SkillKind.read, 'tamil');
const _write = SkillKey(SkillKind.write, 'tamil');

/// A Tamil course: a letter deck, then words, then a passage, which its path
/// lists with the letters as needing the alphabet.
const _tamil = <String, String>{
  'decks/ta/ta-path.yaml': '''
schema: 1
kind: path
id: ta-path
language: ta
alphabet: [ta-script, ta-story]
units:
  - [ta-script]
  - [ta-words]
  - [ta-story]
''',
  'decks/ta/ta-en-script.yaml': '''
schema: 1
id: ta-en-script
name: "Letters"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: ta-9001, target: "அ", native: "a", reading: "a", pos: letter }
''',
  'decks/ta/ta-en-words.yaml': '''
schema: 1
id: ta-en-words
name: "Words"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: ta-0001, target: "நீர்", native: "water", reading: "neer" }
''',
  'decks/ta/ta-en-story.yaml': '''
schema: 1
id: ta-en-story
name: "Story"
kind: reading
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
passages:
  - id: ta-story-01
    title: "Water"
    sentences:
      - { text: "நீர்.", reading: "neer." }
    questions:
      - { id: ta-0002, prompt: { en: "Is this about water?" }, answer: true }
''',
};

final DateTime _now = DateTime(2026, 9, 28, 12);

void main() {
  final ta = pickerSpokenList.firstWhere((l) => l.code == 'ta');

  SettingsNotifier learner() => SettingsNotifier(
    spokenLanguages: const <String>['en'],
    learningLanguages: const <String>['ta'],
    learningChosen: true,
  );

  Future<AppState> loaded([
    SettingsNotifier? settings,
    Map<String, String> decks = _tamil,
  ]) async {
    final state = AppState.test(
      decks: MemoryDeckSource(decks),
      settings: settings ?? learner(),
      now: _now,
    );
    addTearDown(state.dispose);
    await state.load();
    return state;
  }

  models.Card card(AppState state, String deck) =>
      state.deckById(deck)!.cards.single;

  /// A word and a letter, each read once and due again.
  Future<AppState> withDue() async {
    final state = await loaded();
    for (final deck in <String>['ta-en-script', 'ta-en-words']) {
      state.progress.record(
        deckId: deck,
        cardId: card(state, deck).id,
        mode: DrillMode.recognition,
        grade: 1,
        now: _now.subtract(const Duration(days: 3)),
      );
    }
    return state;
  }

  void flip(AppState state, SkillKey key) =>
      state.applyStanding(ta, state.standingOf(ta).flipped(key).standing);

  void say(AppState state, SkillKey key, int level) => state.applyStanding(
    ta,
    state.standingOf(ta).withLevel(key, level, shape: state.skillShape(ta)),
  );

  Set<String> dueCards(AppState state) => <String>{
    for (final item
        in state.buildSession(const DrillRequest.today(language: 'ta')).due)
      item.card.id,
  };

  List<String> courseIds(AppState state) => <String>[
    for (final unit in state.courseUnits('ta'))
      for (final entry in unit) entry.id,
  ];

  test('Read off leaves seen words out of lessons and due counts, and keeps '
      'the letter drills', () async {
    final state = await withDue();
    expect(dueCards(state), <String>{'ta-0001', 'ta-9001'});
    expect(state.dueForecast(days: 1), <int>[2]);

    flip(state, _read);

    expect(dueCards(state), <String>{'ta-9001'});
    expect(state.dueForecast(days: 1), <int>[1]);
    final word = state.drillableModes(card(state, 'ta-en-words'));
    expect(word, isNot(contains(DrillMode.recognition)));
    expect(word, contains(DrillMode.production));
    expect(
      state.drillableModes(card(state, 'ta-en-script')),
      contains(DrillMode.recognition),
    );
  });

  test('letters said to be known leave the letter decks, and nothing of them '
      'stays due', () async {
    final state = await withDue();

    // Writing this well says reading as well.
    say(state, _write, SkillLevel.well);

    expect(dueCards(state), <String>{'ta-0001'});
    expect(state.dueForecast(days: 1), <int>[1]);
    expect(courseIds(state), <String>['ta-en-words', 'ta-en-story']);
    // Lessons still practise reading and writing the words.
    expect(
      state.standingOf(ta).practised,
      containsAll(<SkillKey>[_read, _write]),
    );
  });

  test('a passage listed with the letter decks follows the Read switch, and '
      'stays when the letters are known', () async {
    final state = await loaded();
    final question = card(state, 'ta-en-story');
    state.progress.record(
      deckId: 'ta-en-story',
      cardId: question.id,
      mode: DrillMode.reading,
      grade: 1,
      now: _now.subtract(const Duration(days: 3)),
    );

    flip(state, _read);

    expect(dueCards(state), isEmpty);
    expect(state.dueForecast(days: 1), <int>[0]);
    expect(state.hasDueInLog('ta'), isFalse);
    expect(state.drillableModes(question), isNot(contains(DrillMode.reading)));

    flip(state, _read);
    say(state, _write, SkillLevel.well);

    expect(dueCards(state), <String>{question.id});
    expect(state.dueForecast(days: 1), <int>[1]);
    expect(state.hasDueInLog('ta'), isTrue);
    // No script unit is left to get past.
    expect(state.scriptLearned('ta'), isTrue);
  });

  test('a passage in one unit with the letters does not hold the script run '
      'back, nor its unit where nothing can ask it', () async {
    final state = await loaded(null, <String, String>{
      ..._tamil,
      'decks/ta/ta-path.yaml': '''
schema: 1
kind: path
id: ta-path
language: ta
alphabet: [ta-script, ta-story]
units:
  - [ta-script, ta-story]
  - [ta-words]
''',
    });
    state.progress.record(
      deckId: 'ta-en-script',
      cardId: 'ta-9001',
      mode: DrillMode.recognition,
      grade: 4,
      now: _now.subtract(const Duration(days: 3)),
    );
    UnitStatus first() => courseView(state, 'ta')!.units.first.status;
    // The passage still waits, and the script is learned all the same.
    expect(state.scriptLearned('ta'), isTrue);
    expect(first(), UnitStatus.upNext);

    // Read and Understand off: the passage can be asked in no mode.
    flip(state, _read);
    flip(state, _hear);

    expect(first(), UnitStatus.done);
    expect(state.scriptLearned('ta'), isTrue);
  });

  test('a passage listed with the letter decks is no script left to teach and '
      'no new letter', () async {
    final state = await loaded();
    for (final (deck, id) in <(String, String)>[
      ('ta-en-script', 'ta-9001'),
      ('ta-en-words', 'ta-0001'),
    ]) {
      state.progress.record(
        deckId: deck,
        cardId: id,
        mode: DrillMode.recognition,
        grade: 4,
        now: _now.subtract(const Duration(days: 3)),
      );
    }
    final lesson = DrillRequest.lesson(language: 'ta');
    expect(
      <String>{for (final item in state.lessonFor(lesson)) item.card.id},
      <String>{'ta-0002'},
    );
    expect(state.lessonFor(lesson, scriptOnly: true), isEmpty);
    expect(state.scriptUntaughtCards('ta'), isEmpty);

    state.progress.record(
      deckId: 'ta-en-story',
      cardId: 'ta-0002',
      mode: DrillMode.reading,
      grade: 4,
      now: _now,
    );

    expect(state.newWordsToday(_now), 1);
    expect(state.newLettersToday(_now), 0);
    expect(state.scriptWordsToday(_now), 0);
  });

  test('a course learned without its alphabet and never saved gets the '
      'switches its card shows', () async {
    final state = await loaded(learner()..setLearnsAlphabet('ta', false));

    expect(state.standingOf(ta).practised, <SkillKey>{_speak, _hear});
    final word = state.drillableModes(card(state, 'ta-en-words'));
    expect(word, isNot(contains(DrillMode.recognition)));
    expect(word, isNot(contains(DrillMode.production)));

    // Changing another control moves none of that.
    say(state, _speak, SkillLevel.little);

    expect(state.drillableModes(card(state, 'ta-en-words')), word);
    expect(state.settings.learnsAlphabet('ta'), isFalse);
  });

  test('a script read already and never saved is read in lessons, and its '
      'letters are not taught', () async {
    final state = await loaded(
      learner()
        ..setLearnsAlphabet('ta', false)
        ..scriptsRead = <String, bool>{'ta': true},
    );

    expect(state.standingOf(ta).practised, <SkillKey>{_speak, _hear, _read});
    expect(state.standingOf(ta).level(_write), SkillLevel.well);
    final word = state.drillableModes(card(state, 'ta-en-words'));
    expect(word, contains(DrillMode.recognition));
    expect(word, isNot(contains(DrillMode.production)));
    expect(courseIds(state), <String>['ta-en-words', 'ta-en-story']);
  });

  test('a course in the app\'s own language, never saved, is taught the '
      'letters its card says it practises', () async {
    final state = await loaded(learner()..appLocale = const Locale('ta'));

    expect(
      state.standingOf(ta).practised,
      containsAll(<SkillKey>[_read, _write]),
    );
    expect(courseIds(state), contains('ta-en-script'));
  });

  test('a script no lesson taught stays untaught where its Read or its Write '
      'was "Know it"', () async {
    // Read at "Know it" and Write skipped, and the other way round.
    for (final (known, skipped, asked, notAsked)
        in <(SkillKey, SkillKey, DrillMode, DrillMode)>[
          (_read, _write, DrillMode.recognition, DrillMode.production),
          (_write, _read, DrillMode.production, DrillMode.recognition),
        ]) {
      final state = await loaded(
        learner()
          ..languageModel = '2'
          ..setLanguageSkills('ta', <String, String>{
            _speak.id: 'learn',
            _hear.id: 'learn',
            known.id: 'know',
          })
          ..setLanguageLevels('ta', <String, int>{
            known.id: SkillLevel.well,
            skipped.id: SkillLevel.notYet,
          })
          ..setScriptsLearned('ta', <String>{}),
      );

      // A letter answered before is not asked again.
      for (final mode in <DrillMode>[
        DrillMode.recognition,
        DrillMode.production,
      ]) {
        state.progress.record(
          deckId: 'ta-en-script',
          cardId: 'ta-9001',
          mode: mode,
          grade: 1,
          now: _now.subtract(const Duration(days: 3)),
        );
      }

      expect(state.standingOf(ta).practised, <SkillKey>{_speak, _hear, known});
      expect(courseIds(state), <String>['ta-en-words', 'ta-en-story']);
      expect(dueCards(state), isEmpty);
      final word = state.drillableModes(card(state, 'ta-en-words'));
      expect(word, contains(asked));
      expect(word, isNot(contains(notAsked)));
      expect(state.scriptLearned('ta'), isTrue);
    }
  });

  test('"Know it" switches Understand off, saying less switches it on again, '
      'and a switch turned off by hand stays off', () async {
    final state = await loaded();
    bool off() => state.settings.isOffFor(Skill.listening, 'ta');

    say(state, _hear, SkillLevel.well);
    expect(off(), isTrue);
    say(state, _hear, SkillLevel.getBy);
    expect(off(), isFalse);

    flip(state, _hear);
    expect(off(), isTrue);
    say(state, _hear, SkillLevel.well);
    say(state, _hear, SkillLevel.little);
    expect(off(), isTrue);
  });

  test('a backup restored keeps which switches "Know it" turned off', () async {
    final state = await loaded();
    say(state, _hear, SkillLevel.well);

    final again = await loaded(
      SettingsNotifier()..restore(state.settings.toStored()),
    );
    say(again, _hear, SkillLevel.getBy);

    expect(again.settings.isOffFor(Skill.listening, 'ta'), isFalse);
  });

  test("clearing a language's settings switches what \"Know it\" turned off "
      'back on', () async {
    final state = await loaded();
    say(state, _hear, SkillLevel.well);

    state.settings.clearLanguageSettings('ta');

    expect(state.settings.isOffFor(Skill.listening, 'ta'), isFalse);
    expect(state.settings.autoOffOf('ta'), isEmpty);
  });

  test('what was stored before the switches comes to them once, and again '
      'from an old backup', () async {
    // Speak at "Know it", Understand practised, Read skipped, Write at
    // "Know it".
    final old = learner()
      ..languageModel = '2'
      ..setLanguageSkills('ta', <String, String>{
        _speak.id: 'know',
        _hear.id: 'learn',
        _write.id: 'know',
      })
      ..setLanguageLevels('ta', <String, int>{
        _speak.id: SkillLevel.well,
        _hear.id: SkillLevel.well,
        _read.id: SkillLevel.notYet,
        _write.id: SkillLevel.well,
      });
    final stored = old.toStored();

    for (var run = 0; run < 2; run++) {
      final state = await loaded(SettingsNotifier()..restore(stored));
      state.migrateLanguages();

      final standing = state.standingOf(ta);
      expect(standing.practised, <SkillKey>{_hear, _write});
      expect(standing.auto, <SkillKey>{_speak});
      expect(state.settings.isOffFor(Skill.speaking, 'ta'), isTrue);
      expect(state.settings.isOffFor(Skill.listening, 'ta'), isFalse);
      expect(standing.level(_write), SkillLevel.well);
    }
  });
}
