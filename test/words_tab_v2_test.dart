// The Words tab's second design: picking a letter on the rail, homograph
// groups, the "In decks · New" pill, where the rail hides, and the source line.

import 'dart:convert';
import 'dart:io';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/core/dictionary/dictionary_entry.dart';
import 'package:fluenough/core/dictionary/headword_group.dart';
import 'package:fluenough/core/dictionary/pack_manifest.dart';
import 'package:fluenough/core/dictionary/rail_letters.dart';
import 'package:fluenough/core/progress/recent_answers.dart';
import 'package:fluenough/features/words/alphabet_rail.dart';
import 'package:fluenough/features/words/dictionary_entry_page.dart';
import 'package:fluenough/features/words/word_card.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:fluenough/features/words/words_parts.dart';
import 'package:fluenough/features/words/words_text.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/dictionary_fixture.dart';
import 'support/harness.dart';

DictionaryEntry _entry(int number, String headword, [String? gloss]) =>
    DictionaryEntry(
      number: number,
      headword: headword,
      pos: 'noun',
      senses: <DictionarySense>[
        DictionarySense(gloss: gloss ?? 'meaning $number'),
      ],
    );

PackManifest _manifestWithJump(List<Map<String, Object?>> jump) {
  final text = File('$dictionaryFixtures/es/manifest.json').readAsStringSync();
  final json = jsonDecode(text) as Map<String, Object?>;
  json['jump'] = jump;
  return PackManifest.parse(jsonEncode(json));
}

Finder onWords(Finder finder) =>
    find.descendant(of: find.byType(WordsPage), matching: finder);

Future<AppState> _openEs(WidgetTester tester) async {
  usePhone(tester, textScale: 1.4);
  // A short screen, so that a jump has somewhere to go.
  tester.view.physicalSize = const Size(390 * 3, 760 * 3);
  final service = await fixtureService(installed: const <String>['es']);
  final state = AppState.test(dictionaries: service);
  await pumpApp(tester, state: state);
  state.showLanguage('es');
  state.shellTab.value = ShellTab.words;
  await tester.pumpAndSettle();
  return state;
}

/// The Words tab's own vertical scrollable (the chips scroll sideways).
Finder get _listScrollable => find
    .descendant(
      of: onWords(find.byType(CustomScrollView)),
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _tapChip(WidgetTester tester, String label) async {
  final chip = find.ancestor(
    of: onWords(find.textContaining(label)),
    matching: find.byType(FilterChip),
  );
  if (chip.evaluate().isEmpty) {
    await tester.scrollUntilVisible(chip, 200, scrollable: _listScrollable);
  }
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

bool _onScreen(WidgetTester tester, Finder finder) {
  if (finder.evaluate().isEmpty) return false;
  final top = tester.getTopLeft(finder.first).dy;
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  return top >= 0 && top < height;
}

void main() {
  group('headwordGroup', () {
    Future<DictionaryEntry?> Function(int) loader(List<DictionaryEntry?> all) =>
        (n) async => n >= 0 && n < all.length ? all[n] : null;

    test('is every entry of the headword, with no cap, drawn once', () async {
      final all = <DictionaryEntry>[
        _entry(0, 'ala'),
        for (var i = 1; i <= 12; i++) _entry(i, 'banco'),
        _entry(13, 'cama'),
      ];
      final group = await headwordGroup(1, all.length, loader(all));
      expect(group!.map((e) => e.number), <int>[
        for (var i = 1; i <= 12; i++) i,
      ]);
      expect(await headwordGroup(2, all.length, loader(all)), isNull);
      expect((await headwordGroup(0, all.length, loader(all)))!, hasLength(1));
      expect((await headwordGroup(13, all.length, loader(all)))!, hasLength(1));
    });

    test('is null for an entry that cannot be read', () async {
      final none = loader(<DictionaryEntry?>[null]);
      expect(await headwordGroup(0, 1, none), isNull);
    });
  });

  group('railSections', () {
    test('puts a symbol or number under its own # header', () {
      final manifest = _manifestWithJump(<Map<String, Object?>>[
        <String, Object?>{'l': '#', 'n': 0},
        <String, Object?>{'l': 'a', 'n': 2},
        <String, Object?>{'l': 'c', 'n': 4},
      ]);
      final sections = railSections(manifest, railSets['es']);
      expect(sections.map((s) => s.letter), <String>['#', 'A', 'C']);
      expect(sections.map((s) => s.count), <int>[2, 2, 4]);
    });

    test('ignores a set that has none of the pack\'s letters', () {
      final manifest = _manifestWithJump(<Map<String, Object?>>[
        <String, Object?>{'l': 'क', 'n': 0},
        <String, Object?>{'l': 'ख', 'n': 3},
      ]);
      final sections = railSections(manifest, railSets['es']);
      expect(sections.map((s) => s.letter), <String>['क', 'ख']);
    });
  });

  testWidgets('a word card with several meanings numbers every one', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    await pumpScreen(
      tester,
      Scaffold(
        body: WordCard(
          entries: <DictionaryEntry>[
            _entry(0, 'banco', 'bench'),
            _entry(1, 'banco', 'bank'),
            _entry(2, 'banco', 'shoal'),
          ],
          level: null,
          standingKnown: true,
          onlyInside: false,
          onTap: (_) {},
        ),
      ),
    );
    for (final text in <String>['1', '2', '3', 'bench', 'bank', 'shoal']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('a word only inside phrases says "In decks · New", not a '
      'level', (tester) async {
    usePhone(tester, textScale: 1.4);
    Widget card({required bool onlyInside}) => WordCard(
      entries: <DictionaryEntry>[_entry(0, 'casa')],
      level: MasteryLevel.fresh,
      standingKnown: true,
      onlyInside: onlyInside,
      onTap: (_) {},
    );
    await pumpScreen(tester, Scaffold(body: card(onlyInside: true)));
    final l10n = l10nOf(tester);
    expect(find.text(l10n.wordsInDecksNew), findsOneWidget);
    expect(find.byType(InDecksNewPill), findsOneWidget);
    expect(find.text(l10n.unitNew), findsNothing);
    await pumpScreen(tester, Scaffold(body: card(onlyInside: false)));
    expect(find.text(l10n.wordsInDecksNew), findsNothing);
    expect(find.text(l10n.unitNew), findsOneWidget);
  });

  testWidgets('the entry page of a sentence-only word says "In decks · New"', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    final service = await fixtureService(installed: const <String>['es']);
    final reader = (await service.reader('es'))!;
    final number = (await reader.byHeadword('niño')).single.number;
    final decks = MemoryDeckSource(<String, String>{
      'decks/es/es-en-kids.yaml': '''
schema: 1
id: es-en-kids
name: "Kids"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: es-en-kids-0001, target: "Ese niño juega con su perro", native: "That boy plays with his dog" }
''',
    });
    await pumpScreen(
      tester,
      DictionaryEntryPage(
        request: DictionaryEntryRequest(language: 'es', number: number),
      ),
      state: AppState.test(dictionaries: service, decks: decks),
    );
    expect(find.text(l10nOf(tester).wordsInDecksNew), findsOneWidget);
  });

  testWidgets('picking a letter on the rail lands on its first word', (
    tester,
  ) async {
    await _openEs(tester);
    final handle = tester.ensureSemantics();
    final l10n = l10nOf(tester);
    final rail = find.semantics.byLabel(l10n.wordsRailLabel);
    expect(onWords(find.byType(AlphabetRail)), findsOneWidget);
    expect(_onScreen(tester, onWords(find.text('piar'))), isFalse);
    tester.semantics.increase(rail);
    await tester.pumpAndSettle();
    expect(_onScreen(tester, onWords(find.text('casa'))), isTrue);
    tester.semantics.increase(rail);
    await tester.pumpAndSettle();
    // Third letter of the pack: N, whose first word is "nino".
    expect(_onScreen(tester, onWords(find.text('nino'))), isTrue);
    expect(_onScreen(tester, onWords(find.text('a'))), isFalse);
    tester.semantics.increase(rail);
    await tester.pumpAndSettle();
    expect(_onScreen(tester, onWords(find.text('piar'))), isTrue);
    expect(_onScreen(tester, onWords(find.text('casa'))), isFalse);
    handle.dispose();
  });

  testWidgets('the rail hides while searching and under a chip but All', (
    tester,
  ) async {
    await _openEs(tester);
    expect(onWords(find.byType(AlphabetRail)), findsOneWidget);
    await _tapChip(tester, l10nOf(tester).wordsPillInDecks);
    expect(onWords(find.byType(AlphabetRail)), findsNothing);
    await _tapChip(tester, l10nOf(tester).wordsPillAll);
    expect(onWords(find.byType(AlphabetRail)), findsOneWidget);
    await tester.enterText(onWords(find.byType(TextField)), 'casa');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(onWords(find.byType(AlphabetRail)), findsNothing);
  });

  testWidgets('the source line says where the words come from and nothing '
      'about checking', (tester) async {
    final state = await _openEs(tester);
    final l10n = l10nOf(tester);
    final manifest = (await state.dictionaries.reader('es'))!.manifest;
    final line = sourceLine(l10n, manifest.sources)!;
    expect(line, contains('Wiktionary (CC BY-SA 4.0)'));
    expect(line, contains('Tatoeba (CC BY 2.0 FR)'));
    expect(line, contains(l10n.wordsSourceEngines));
    expect(line.toLowerCase(), isNot(contains('verified')));
    expect(line.toLowerCase(), isNot(contains('checked')));
    expect(onWords(find.text(line)), findsOneWidget);
    expect(
      sourceLine(l10n, <String, PackSource>{
        'w': const PackSource(name: 'Wiktionary', licence: 'CC BY-SA 4.0'),
      }),
      'Words and meanings from Wiktionary (CC BY-SA 4.0)',
    );
  });
}
