// Where a unit stands on the path, and how much of it is learnt: units that
// are switched off or can only be read count neither as done nor as to do
// (#2398), a unit begun ahead of the one up next says so (#2399), and its tile
// and its page show the same count (#2400).
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/decks/culture_options.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/decks/path_model.dart';
import 'package:fluenough/features/decks/unit_page.dart';

import 'support/harness.dart';

String _deck(String id, List<String> cards, {String extra = ''}) =>
    '''
schema: 1
id: hi-en-$id
name: "$id"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
${extra}cards:
${cards.map((c) => '  - { $c }').join('\n')}
''';

const List<String> _letters = <String>['क', 'ख', 'ग', 'घ', 'च', 'छ', 'ज', 'झ'];

/// [count] words of a deck, each spelled as no other is.
List<String> _words(String id, int row, int count) => <String>[
  for (var n = 1; n <= count; n++)
    'id: hi-en-$id-000$n, target: "${_letters[row]}${_letters[n]}", '
        'native: "$id $n", reading: "$id$n"',
];

/// First: three words and two phrasebook phrases. Second and third: three
/// words each. Then multi-word verbs that can only be spoken, which no phone
/// here can hear, and proverbs.
Future<AppState> _learner(MemoryProgress progress) async {
  final state = AppState.test(
    decks: MemoryDeckSource(<String, String>{
      'decks/hi/hi-en-first.yaml': _deck('first', <String>[
        ..._words('first', 0, 3),
        'id: hi-en-first-0004, target: "क ख ग", native: "good day", '
            'reading: "ka kha ga", pos: phrase, phrasebook: true',
        'id: hi-en-first-0005, target: "ख ग क", native: "thank you", '
            'reading: "kha ga ka", pos: phrase, phrasebook: true',
      ]),
      'decks/hi/hi-en-second.yaml': _deck('second', _words('second', 1, 3)),
      'decks/hi/hi-en-third.yaml': _deck('third', _words('third', 2, 3)),
      'decks/hi/hi-en-verbs.yaml': _deck('verbs', <String>[
        for (final c in _words('verbs', 3, 2))
          '$c, modes: [recognition, production, listening]',
      ], extra: 'genre: multiword\n'),
      'decks/hi/hi-en-sayings.yaml': _deck(
        'sayings',
        _words('sayings', 4, 2),
        extra: 'genre: proverbs\n',
      ),
      'decks/hi/hi-path.yaml': '''
schema: 1
kind: path
id: hi-path
language: hi
units:
  - [hi-first]
  - [hi-second]
  - [hi-third]
  - [hi-verbs]
  - [hi-sayings]
''',
    }),
    progress: progress,
    settings: SettingsNotifier(
      spokenLanguages: const <String>['en'],
      learningLanguages: const <String>['hi'],
      learningChosen: true,
    ),
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

void _learn(MemoryProgress progress, String deck, int from, int to) {
  for (var n = from; n <= to; n++) {
    progress.record(
      deckId: 'hi-en-$deck',
      cardId: 'hi-en-$deck-000$n',
      mode: DrillMode.recognition,
      grade: 4,
      now: DateTime(2026, 9, 27, 10),
    );
  }
}

List<UnitStatus> _statuses(AppState state) => <UnitStatus>[
  for (final unit in courseView(state, 'hi')!.units) unit.status,
];

void main() {
  test('a unit is done once no card left in it can be learned', () async {
    final words = _words('mixed', 0, 4);
    final progress = MemoryProgress();
    final state = AppState.test(
      decks: MemoryDeckSource(<String, String>{
        'decks/hi/hi-en-mixed.yaml': _deck('mixed', <String>[
          words.first,
          // One way to be asked only, so it can never be learned.
          'id: hi-en-mixed-0009, target: "झझ", native: "form", '
              'reading: "form", '
              'modes: [recognition, production, listening, speaking]',
          ...words.skip(1),
        ]),
        'decks/hi/hi-path.yaml': '''
schema: 1
kind: path
id: hi-path
language: hi
units:
  - [hi-mixed]
''',
      }),
      progress: progress,
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['hi'],
        learningChosen: true,
      ),
    );
    addTearDown(state.dispose);
    await state.load();
    final deck = state.deckById('hi-en-mixed')!;

    // The card left after the one that cannot be learned still counts.
    _learn(progress, 'mixed', 1, 3);
    expect(state.isFinished(deck), isFalse);
    expect(state.notStudiedIn(deck), 1);
    expect(_statuses(state), <UnitStatus>[UnitStatus.upNext]);

    _learn(progress, 'mixed', 4, 4);
    expect(state.isFinished(deck), isTrue);
    expect(state.notStudiedIn(deck), 0);
    expect(_statuses(state), <UnitStatus>[UnitStatus.done]);
  });

  test('nothing learnt is nothing done; a unit that cannot be practised and '
      'one switched off are left out of the counts (#2398)', () async {
    final state = await _learner(MemoryProgress());
    expect(_statuses(state), <UnitStatus>[
      UnitStatus.upNext,
      UnitStatus.ahead,
      UnitStatus.ahead,
      UnitStatus.viewOnly,
      UnitStatus.ahead,
    ]);
    expect(courseView(state, 'hi')!.doneCount, 0);
    expect(courseView(state, 'hi')!.unitCount, 4);

    state.settings.setCultureFor('hi', const CultureOptions(items: false));
    expect(_statuses(state).last, UnitStatus.off);
    expect(courseView(state, 'hi')!.doneCount, 0);
    expect(courseView(state, 'hi')!.unitCount, 3);

    state.settings.setCultureFor('hi', CultureOptions.defaults);
    expect(_statuses(state).last, UnitStatus.ahead);
    expect(courseView(state, 'hi')!.unitCount, 4);
  });

  test('every unit that can be done, done, is the whole course, with the '
      'culture units off', () async {
    final progress = MemoryProgress();
    _learn(progress, 'first', 1, 5);
    _learn(progress, 'second', 1, 3);
    _learn(progress, 'third', 1, 3);
    final state = await _learner(progress);
    state.settings.setCultureFor('hi', const CultureOptions(items: false));
    final view = courseView(state, 'hi')!;
    expect(view.doneCount, 3);
    expect(view.unitCount, 3);
    expect(view.upNext, isNull);
  });

  test('a unit after the one up next is in progress once a card of it is '
      'learnt (#2399)', () async {
    final progress = MemoryProgress();
    _learn(progress, 'first', 1, 2);
    _learn(progress, 'third', 1, 1);
    final state = await _learner(progress);
    expect(_statuses(state).take(3), <UnitStatus>[
      UnitStatus.upNext,
      UnitStatus.ahead,
      UnitStatus.inProgress,
    ]);
    final third = courseView(state, 'hi')!.units.elementAt(2);
    final counts = unitCounts(state, third.content);
    expect((counts.wordsLearnt, counts.words), (1, 3));
  });

  testWidgets('a unit\'s tile and its page show the same count, the '
      'phrasebook in it, and the tile says what is begun or off (#2400)', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    final progress = MemoryProgress();
    _learn(progress, 'first', 1, 2);
    _learn(progress, 'first', 4, 4);
    _learn(progress, 'second', 1, 1);
    final state = await _learner(progress);
    state.settings.setCultureFor('hi', const CultureOptions(items: false));
    await pumpScreen(tester, const DecksPage(), state: state);
    final l10n = l10nOf(tester);
    final path = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    Future<void> shown(String text) async {
      await tester.scrollUntilVisible(find.text(text), 100, scrollable: path);
      expect(find.text(text), findsOneWidget);
    }

    await shown(
      '${l10n.pathUnitWordsLearnt(2, 3)} · ${l10n.pathUnitSentences(1, 2)}',
    );
    await shown(
      '${l10n.pathUnitInProgress} · ${l10n.pathUnitWordsLearnt(1, 3)}',
    );
    await shown('${l10n.pathUnitViewOnly} · ${l10n.pathUnitWordsLearnt(0, 2)}');
    await shown('${l10n.pathUnitOff} · ${l10n.pathUnitWordsLearnt(0, 2)}');
    expect(tester.takeException(), isNull);

    await pumpScreen(
      tester,
      const UnitPage(deckId: 'hi-en-first'),
      state: state,
    );
    expect(find.text(l10n.unitFraction('2', '3')), findsOneWidget);
    expect(find.text(l10n.unitWordsLearnt), findsOneWidget);
    expect(find.text(l10n.unitFraction('1', '2')), findsOneWidget);
    expect(find.text(l10n.unitSentencesLearnt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
