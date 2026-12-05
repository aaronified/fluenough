// The Words tab, the entry page and Settings' Dictionaries page, over the
// tiny packs of test/fixtures/dictionary (Bengali, Spanish).

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/core/progress/recent_answers.dart';
import 'package:fluenough/features/settings/dictionaries_page.dart';
import 'package:fluenough/features/words/dictionary_entry_page.dart';
import 'package:fluenough/features/words/words_parts.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dictionary_fixture.dart';
import 'support/harness.dart';

Future<AppState> _openWords(
  WidgetTester tester, {
  required List<String> installed,
  String language = 'bn',
}) async {
  usePhone(tester, textScale: 1.4);
  final service = await fixtureService(installed: installed);
  final state = AppState.test(dictionaries: service);
  await pumpApp(tester, state: state);
  state.showLanguage(language);
  state.shellTab.value = ShellTab.words;
  await tester.pumpAndSettle();
  return state;
}

/// [finder] inside the Words tab: the other tabs stay built beside it.
Finder onWords(Finder finder) =>
    find.descendant(of: find.byType(WordsPage), matching: finder);

void main() {
  testWidgets('offline, the tab says it could not check, and offers to retry', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    final state = await pumpApp(tester);
    state.shellTab.value = ShellTab.words;
    await tester.pumpAndSettle();
    final l10n = l10nOf(tester);
    expect(find.text(l10n.wordsIndexFailedTitle), findsOneWidget);
    expect(find.text(l10n.commonRetry), findsOneWidget);
  });

  testWidgets('a language with a dictionary on offer: download it, then '
      'search it', (tester) async {
    final state = await _openWords(tester, installed: const <String>[]);
    final l10n = l10nOf(tester);
    final name = state.languageByCode('bn')!.name;
    expect(find.text(l10n.wordsDownloadTitle(name)), findsOneWidget);
    await tester.tap(onWords(find.byType(FilledButton)));
    await tester.pumpAndSettle();
    expect(state.dictionaries.installedOf('bn'), isNotNull);
    expect(find.text(l10n.wordsSearchLabel(name)), findsOneWidget);
    // The five pills, each with its count.
    expect(onWords(find.byType(FilterChip)), findsNWidgets(5));
    expect(
      find.text(l10n.wordsPillWithCount(l10n.wordsPillAll, '3')),
      findsOneWidget,
    );
    // The pill says what it counts: words that appear in the decks.
    expect(l10n.wordsPillInDecks, 'Matched in decks');
    expect(onWords(find.textContaining(l10n.wordsPillInDecks)), findsOneWidget);
  });

  testWidgets('searching by the reading finds the Bengali word', (
    tester,
  ) async {
    await _openWords(tester, installed: const <String>['bn']);
    await tester.enterText(onWords(find.byType(TextField)), 'kitab');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('কিতাব'), findsWidgets);
    await tester.enterText(onWords(find.byType(TextField)), 'xyzzy');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(l10nOf(tester).wordsNoResultsTitle), findsOneWidget);
  });

  testWidgets('a word is New, Learning or Known, and the pill says it', (
    tester,
  ) async {
    usePhone(tester);
    await pumpScreen(
      tester,
      Scaffold(
        body: Column(
          children: <Widget>[
            for (final level in MasteryLevel.values) StatusPill(level: level),
          ],
        ),
      ),
    );
    final l10n = l10nOf(tester);
    expect(find.text(l10n.unitNew), findsOneWidget);
    expect(find.text(l10n.wordsLearning), findsOneWidget);
    expect(find.text(l10n.unitKnown), findsOneWidget);
  });

  testWidgets('the Spanish entry, reached by a plural, says which form was '
      'typed and shows meanings, examples, forms and the licence', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    final service = await fixtureService(installed: const <String>['es']);
    final reader = (await service.reader('es'))!;
    final number = (await reader.byHeadword('niño')).single.number;
    await pumpScreen(
      tester,
      DictionaryEntryPage(
        request: DictionaryEntryRequest(
          language: 'es',
          number: number,
          form: 'niños',
        ),
      ),
      state: AppState.test(dictionaries: service),
    );
    final l10n = l10nOf(tester);
    expect(
      find.text(l10n.wordsEntryFormNoteTags('niños', 'plural')),
      findsOneWidget,
    );
    expect(find.text(l10n.wordsEntryMeanings), findsOneWidget);
    expect(find.textContaining('child; boy'), findsOneWidget);
    expect(find.text('The boy plays.'), findsWidgets);
    // Tatoeba's credit: the author, the translator, and each licence named.
    // The deck cards that have the word come first, so scroll to the credit.
    await tester.dragUntilVisible(
      find.text(l10n.wordsEntryTatoebaBy('ana'), skipOffstage: false),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(
      find.text(l10n.wordsEntryTatoebaBy('ana'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text(l10n.wordsEntryTatoebaTranslation('ben'), skipOffstage: false),
      findsOneWidget,
    );
    await tester.dragUntilVisible(
      find.text(l10n.wordsEntrySources),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.textContaining('CC BY 2.0 FR'), findsWidgets);
    expect(
      find.text(l10n.wordsEntryOrigin, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('the entry lists every card with the word: five first, then '
      'all, and a card opens in a sheet', (tester) async {
    usePhone(tester, textScale: 1.4);
    final service = await fixtureService(installed: const <String>['es']);
    final reader = (await service.reader('es'))!;
    final number = (await reader.byHeadword('niño')).single.number;
    const sentences = <String>[
      'Ese niño juega con su perro',
      'Mi niño duerme en la casa',
      'El niño come pan cada día',
      'Aquel niño lee un libro hoy',
      'Un niño ríe mucho en casa',
    ];
    final decks = MemoryDeckSource(<String, String>{
      'decks/es/es-en-kids.yaml':
          '''
schema: 1
id: es-en-kids
name: "Kids"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: es-en-kids-0001, target: "niño", native: "boy" }
  - { id: es-en-kids-0002, target: "el niño", native: "the boy" }
${[for (final (i, t) in sentences.indexed) '  - { id: es-en-kids-${(i + 3).toString().padLeft(4, '0')}, target: "$t", native: "s$i" }'].join('\n')}
''',
    });
    await pumpScreen(
      tester,
      DictionaryEntryPage(
        request: DictionaryEntryRequest(language: 'es', number: number),
      ),
      state: AppState.test(dictionaries: service, decks: decks),
    );
    final l10n = l10nOf(tester);
    String meta(String fit) => l10n.wordsCardMeta(fit, 'Kids');
    final scroll = find.byType(Scrollable).first;
    // Seven cards hold the word: one word, one phrase, five sentences.
    await tester.scrollUntilVisible(
      find.text(l10n.wordsEntryInDecks),
      300,
      scrollable: scroll,
    );
    expect(find.text(meta(l10n.wordsCardFitWord)), findsOneWidget);
    expect(find.text(meta(l10n.wordsCardFitPhrase)), findsOneWidget);
    expect(find.text(meta(l10n.wordsCardFitSentence)), findsNWidgets(3));
    await tester.scrollUntilVisible(
      find.text(l10n.wordsEntryShowAll('7')),
      300,
      scrollable: scroll,
    );
    await tester.ensureVisible(find.text(l10n.wordsEntryShowAll('7')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.wordsEntryShowAll('7')));
    await tester.pumpAndSettle();
    expect(find.text(meta(l10n.wordsCardFitSentence)), findsNWidgets(5));
    expect(find.text(l10n.wordsEntryShowFewer), findsOneWidget);
    // A card opens as a lesson shows it, with a way to its deck.
    await tester.ensureVisible(find.text(meta(l10n.wordsCardFitWord)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(meta(l10n.wordsCardFitWord)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.wordsCardOpenDeck), findsOneWidget);
    expect(find.text('boy'), findsWidgets);
  });

  testWidgets('the Words tab says how many words the course plans', (
    tester,
  ) async {
    await _openWords(tester, installed: const <String>['es'], language: 'es');
    final line = find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').startsWith('Course: '),
    );
    // The summary card is tall at 1.4x: the line sits below the fold.
    await tester.scrollUntilVisible(
      onWords(line),
      200,
      scrollable: find
          .descendant(
            of: onWords(find.byType(CustomScrollView)),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(onWords(line), findsOneWidget);
    expect(
      (tester.widget(onWords(line)) as Text).data,
      contains('words planned'),
    );
  });

  testWidgets('an entry that is not in the pack says so', (tester) async {
    usePhone(tester);
    final service = await fixtureService(installed: const <String>['es']);
    await pumpScreen(
      tester,
      const DictionaryEntryPage(
        request: DictionaryEntryRequest(language: 'es', number: 999),
      ),
      state: AppState.test(dictionaries: service),
    );
    expect(find.text(l10nOf(tester).wordsEntryNotFound), findsOneWidget);
  });

  testWidgets('Settings, Dictionaries: download, then remove after asking', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    final service = await fixtureService();
    final state = AppState.test(dictionaries: service);
    await pumpScreen(tester, const DictionariesPage(), state: state);
    final l10n = l10nOf(tester);
    expect(find.text('Spanish'), findsOneWidget);
    expect(find.text('Bengali'), findsOneWidget);
    await tester.tap(find.text(l10n.dictionariesDownload).first);
    await tester.pumpAndSettle();
    expect(service.installed, hasLength(1));
    // Remove asks first; Cancel keeps it.
    await tester.tap(find.text(l10n.dictionariesRemove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.commonCancel));
    await tester.pumpAndSettle();
    expect(service.installed, hasLength(1));
    await tester.tap(find.text(l10n.dictionariesRemove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.dictionariesRemove).last);
    await tester.pumpAndSettle();
    expect(service.installed, isEmpty);
  });
}
