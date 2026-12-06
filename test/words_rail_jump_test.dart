// The Words tab over a pack of 5,000 entries in ten letters
// (test/fixtures/dictionary_big): a rapid run of rail picks lands on the
// last letter, the list then scrolls and a word opens, and the rail lets go
// of the finger when it lifts or the touch is cancelled.

import 'dart:io';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/dictionary_service.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/dictionary/dictionary_packs.dart';
import 'package:fluenough/core/dictionary/dictionary_store.dart';
import 'package:fluenough/features/words/alphabet_rail.dart';
import 'package:fluenough/features/words/dictionary_entry_page.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

const String _big = 'test/fixtures/dictionary_big';

class _BigFetcher implements DeckFetcher {
  const _BigFetcher();

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    final file = File('$_big/${path.substring('dictionaries/'.length)}');
    if (!file.existsSync()) return const Fetched.failed(FetchFailure.notFound);
    return Fetched(file.readAsBytesSync());
  }
}

Finder _onWords(Finder finder) =>
    find.descendant(of: find.byType(WordsPage), matching: finder);

Finder get _listScrollable => find
    .descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.byType(Scrollable),
    )
    .first;

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(_listScrollable).position.pixels;

Finder get _bubble =>
    find.byWidgetPredicate((w) => w is Text && w.style?.fontSize == 34);

Future<void> _open(WidgetTester tester) async {
  usePhone(tester, textScale: 1.4);
  tester.view.physicalSize = const Size(390 * 3, 760 * 3);
  final service = DictionaryService(
    packs: DictionaryPacks(
      fetcher: const _BigFetcher(),
      store: MemoryDictionaryStore(),
      appVersion: '0.14.0',
    ),
  );
  await service.load();
  await service.download('es');
  final state = AppState.test(dictionaries: service);
  await pumpApp(tester, state: state);
  state.showLanguage('es');
  state.shellTab.value = ShellTab.words;
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a rapid run of rail picks lands on the last letter, and the '
      'list then scrolls and a word opens', (tester) async {
    await _open(tester);
    final rail = tester.widget<AlphabetRail>(find.byType(AlphabetRail));
    expect(rail.sections, hasLength(10));
    // Letters picked one after another with no frame between, as a finger
    // dragging along the rail does.
    for (final i in <int>[2, 5, 8, 9, 4, 6]) {
      rail.onPick(i);
    }
    await tester.pumpAndSettle();
    final header = find.descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.text('G'),
    );
    expect(header, findsWidgets);
    expect(tester.getTopLeft(header.first).dy, lessThan(300));
    expect(_onWords(find.text('g0000')), findsOneWidget);

    final before = _offset(tester);
    await tester.drag(_listScrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_offset(tester), greaterThan(before));
    await tester.drag(_listScrollable, const Offset(0, 300));
    await tester.pumpAndSettle();

    await tester.tap(_onWords(find.text('g0000')));
    await tester.pumpAndSettle();
    expect(find.byType(DictionaryEntryPage), findsOneWidget);
  });

  testWidgets('the rail lets go when the finger lifts and when the touch is '
      'cancelled', (tester) async {
    await _open(tester);
    final box = tester.getRect(find.byType(AlphabetRail));
    final at = Offset(box.right - 10, box.center.dy);
    for (final cancel in <bool>[false, true]) {
      final finger = await tester.startGesture(at);
      await finger.moveBy(const Offset(0, 30));
      await tester.pump();
      await finger.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(_bubble, findsOneWidget);
      if (cancel) {
        await finger.cancel();
      } else {
        await finger.up();
      }
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);
    }
  });
}
