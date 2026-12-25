/// The language that explains each course (ADR-0064): a unit not written in
/// it is taught from another and marked, and a learner from before it sees
/// what they saw.
library;

import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/course_explaining.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_migration.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/decks/deck_index.dart';
import 'package:fluenough/core/decks/language_catalog.dart';
import 'package:fluenough/core/languages/explaining.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/hindi_courses.dart';

/// A Tamil deck that only Bengali explains.
const _tamil = '''
schema: 1
id: ta-bn-a
name: "A"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: bn, iso639_3: ben, name: Bengali }
license: CC0-1.0
cards:
  - { id: ta-bn-0001, target: "அ", native: "a (bn)", reading: "a" }
''';

/// A learner who speaks Bengali and English, with the app in English.
SettingsNotifier _learns([List<String> learning = const <String>['hi']]) =>
    SettingsNotifier(
      appLocale: const Locale('en'),
      spokenLanguages: const <String>['bn', 'en'],
      learningLanguages: learning,
    );

Future<AppState> _learner(
  Map<String, String> files, {
  SettingsNotifier? settings,
}) async {
  final state = AppState.test(
    decks: MemoryDeckSource(files),
    settings: settings ?? _learns(),
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

List<List<String>> _units(AppState state) => <List<String>>[
  for (final unit in state.courseUnits('hi'))
    <String>[for (final entry in unit) entry.id],
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a unit not written in the course\'s language', () {
    test('is taught from English, and marked', () async {
      final state = await _learner(hindi(bengali: const <String>{'a'}));
      state.chooseNative('hi', 'bn');
      expect(_units(state), <List<String>>[
        <String>['hi-bn-a'],
        <String>['hi-en-b'],
        <String>['hi-en-c'],
      ]);
      expect(state.borrowedFrom(state.deckById('hi-en-b')!)?.code, 'en');
      expect(state.borrowedFrom(state.deckById('hi-bn-a')!), isNull);
      // A deck the course does not take is not marked.
      expect(state.borrowedFrom(state.deckById('hi-en-a')!), isNull);
      expect(<String>[
        for (final e in state.courseDecksOf('hi')) e.id,
      ], unorderedEquals(<String>['hi-bn-a', 'hi-en-b', 'hi-en-c']));
    });

    test('only a unit no language has stays coming', () async {
      final files = hindi(bengali: const <String>{'a'});
      files['decks/hi/hi-path.yaml'] = '''
schema: 1
kind: path
id: hi-path
language: hi
units:
  - [hi-a]
  - [hi-b]
  - [hi-c]
  - planned: { id: hi-colours, theme: colours, words: 0 }
    listening_passages:
      - { id: heard, text: { en: "Heard" } }
    reading_passages:
      - { id: read, text: { en: "Read" } }
''';
      final state = await _learner(files);
      state.chooseNative('hi', 'bn');
      final plan = state.coursePathOf('hi')!.plan;
      expect(plan.map((u) => u.isComing), <bool>[false, false, false, true]);
    });

    test('keeps what placement found', () async {
      final state = await _learner(hindi(bengali: const <String>{'a'}));
      state.chooseNative('hi', 'en');
      state.settings.placedDecks = const <String>{'hi-en-a', 'hi-en-b'};
      state.chooseNative('hi', 'bn');
      expect(state.isPlaced(state.deckById('hi-bn-a')!), isTrue);
      expect(state.isPlaced(state.deckById('hi-en-b')!), isTrue);
      expect(state.isPlaced(state.deckById('hi-en-c')!), isFalse);
    });

    test('a chosen language not on the phone does not crash', () async {
      final settings = _learns()
        ..setCourseNative('hi', 'te')
        ..setCourseUse('hi', 'te')
        ..languageModel = '1';
      final state = await _learner(
        hindi(bengali: const <String>{'a'}),
        settings: settings,
      );
      expect(state.courseNative('hi'), 'en');
      expect(_units(state), hasLength(3));
    });
  });

  test('a unit with only its sentences in the course\'s language counts the '
      'borrowed words', () {
    const borrowed = <B1Unit>[B1Unit(words: 10, has: 8)];
    final filled = filledUnits(
      const <B1Unit>[B1Unit(words: 10, has: 0)],
      <List<B1Unit>>[borrowed],
    );
    expect(filled.single.has, 8);
    const unit = IndexUnit(has: <String, int>{'bn': 0, 'en': 8});
    expect(
      B1Unit.fromIndex(unit, 'bn', others: const <String>['bn', 'en']).has,
      8,
    );
  });

  group('moving a learner from before', () {
    test('keeps the language they chose, and fills its gaps', () async {
      final settings = _learns()
        ..setCourseNative('hi', 'bn', offered: const <String>['bn', 'en']);
      final state = await _learner(
        hindi(bengali: const <String>{'a'}),
        settings: settings,
      );
      expect(state.courseNative('hi'), 'bn');
      expect(state.settings.courseNative('hi'), 'bn');
      expect(state.settings.explainingLanguage, 'bn');
      expect(state.settings.languageModel, '2');
      expect(_units(state).first, <String>['hi-bn-a']);
      // A second run changes nothing.
      final stored = state.settings.toStored();
      state.migrateLanguages();
      expect(state.settings.toStored(), stored);
    });

    test('keeps the best covered where they chose none', () async {
      final state = await _learner(hindi(bengali: const <String>{'a'}));
      expect(state.courseNative('hi'), 'en');
      expect(state.settings.courseNative('hi'), isNull);
      expect(state.settings.explainingLanguage, 'en');
      expect(state.settings.courseUse('hi'), 'en');
    });

    test('a course not in the usual language keeps it as its own', () async {
      final files = hindi(bengali: const <String>{'a'})
        ..['decks/ta/ta-bn-a.yaml'] = _tamil;
      final state = await _learner(
        files,
        settings: _learns(const <String>['hi', 'ta']),
      );
      expect(state.settings.explainingLanguage, 'en');
      expect(state.courseNative('hi'), 'en');
      expect(state.courseNative('ta'), 'bn');
      expect(state.settings.courseNative('ta'), 'bn');
      expect(state.settings.courseNative('hi'), isNull);
    });

    test('a backup from before is moved as the app is', () async {
      final old = _learns()
        ..setCourseNative('hi', 'bn', offered: const <String>['bn', 'en']);
      final stored = old.toStored()
        ..remove('language_model')
        ..remove('course_explaining')
        ..remove('explaining_language');
      final state = await _learner(
        hindi(bengali: const <String>{'a'}),
        settings: SettingsNotifier()..restore(stored),
      );
      expect(state.settings.languageModel, '2');
      expect(state.courseNative('hi'), 'bn');
    });

    test('a new install only records that it has moved', () async {
      final state = await _learner(hindi(), settings: SettingsNotifier());
      expect(state.settings.languageModel, '2');
      expect(state.settings.explainingLanguage, isEmpty);
      expect(state.settings.courseUse('hi'), isNull);
    });
  });

  group('lowering the reading of a language that explains lessons', () {
    Future<AppState> inBengali() async {
      final state = await _learner(hindi(bengali: const <String>{'a'}));
      state.chooseUsualExplaining('bn');
      return state;
    }

    test('offers to move them, and moving does', () async {
      final state = await inBengali();
      expect(state.settings.courseUse('hi'), 'bn');
      final move = state.explainingMoveFor('bn', ReadLevel.little)!;
      expect(move.to, 'en');
      expect(move.usual, isTrue);
      expect(move.moved, <String, String>{'hi': 'en'});
      expect(move.stay, isEmpty);
      state.applyExplainingMove(move);
      expect(state.settings.explainingLanguage, 'en');
      expect(state.settings.courseUse('hi'), 'en');
    });

    test('asks nothing while it is still read "I get by"', () async {
      final state = await inBengali();
      expect(state.explainingMoveFor('bn', ReadLevel.getBy), isNull);
      // The app's own language is never moved from.
      state.chooseUsualExplaining('en');
      expect(state.explainingMoveFor('en', ReadLevel.notYet), isNull);
    });
  });
}
