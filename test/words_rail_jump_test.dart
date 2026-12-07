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
const String _letters = 'test/fixtures/dictionary_letters';
const String _dupes = 'test/fixtures/dictionary_dupes';

class _BigFetcher implements DeckFetcher {
  const _BigFetcher([this.folder = _big]);

  final String folder;

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    final file = File('$folder/${path.substring('dictionaries/'.length)}');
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

Future<void> _open(
  WidgetTester tester, [
  String folder = _big,
  double height = 760,
]) async {
  usePhone(tester, textScale: 1.4);
  tester.view.physicalSize = Size(390 * 3, height * 3);
  final service = DictionaryService(
    packs: DictionaryPacks(
      fetcher: _BigFetcher(folder),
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

  testWidgets('after a rail jump every letter on the screen shows its words', (
    tester,
  ) async {
    await _open(tester, _letters);
    final rail = tester.widget<AlphabetRail>(find.byType(AlphabetRail));
    expect(rail.sections, hasLength(26));
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final pick in <int>[10, 3, 20]) {
      rail.onPick(pick);
      await tester.pumpAndSettle();
      var seen = 0;
      for (final letter in 'abcdefghijklmnopqrstuvwxyz'.split('')) {
        final header = find.descendant(
          of: _onWords(find.byType(CustomScrollView)),
          matching: find.text(letter.toUpperCase()),
        );
        if (header.evaluate().isEmpty) continue;
        final top = tester.getTopLeft(header.first).dy;
        // The header is under the search pill's row when it is pinned.
        if (top < 100 || top >= height) continue;
        seen++;
        // At least one word of the letter (its header stays pinned while the
        // last of its words scroll past, so the first may be above).
        expect(
          find.descendant(
            of: _onWords(find.byType(CustomScrollView)),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  RegExp('^$letter\\d{4}\$').hasMatch(w.data ?? ''),
            ),
          ),
          findsWidgets,
          reason: 'letter $letter at $top has no words on the screen',
        );
      }
      expect(seen, greaterThan(0));
    }
  });

  testWidgets('a fling across letters keeps moving over their borders', (
    tester,
  ) async {
    await _open(tester, _letters);
    tester.widget<AlphabetRail>(find.byType(AlphabetRail)).onPick(1);
    await tester.pumpAndSettle();
    final start = _offset(tester);
    await tester.fling(_listScrollable, const Offset(0, -300), 8000);
    final seen = <double>[_offset(tester)];
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(_offset(tester));
    }
    // Moving the whole time: no frame of the first 40 stands still.
    for (var i = 4; i < seen.length; i++) {
      expect(seen[i], greaterThan(seen[i - 1]), reason: 'stalled at frame $i');
    }
    await tester.pumpAndSettle();
    // Far enough to have crossed at least two letters (each one 3 to 14
    // words of about 100 px).
    expect(_offset(tester) - start, greaterThan(2200));
  });

  testWidgets(
    'on a tall screen every letter on it is drawn at first, with no scroll '
    'event',
    (tester) async {
      await _open(tester, _letters, 6000);
      await tester.pumpAndSettle();
      final height =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      var seen = 0;
      for (final letter in 'abcdefghijklmnopqrstuvwxyz'.split('')) {
        final header = find.descendant(
          of: _onWords(find.byType(CustomScrollView)),
          matching: find.text(letter.toUpperCase()),
        );
        if (header.evaluate().isEmpty) continue;
        final top = tester.getTopLeft(header.first).dy;
        if (top < 100 || top >= height) continue;
        seen++;
        expect(
          find.descendant(
            of: _onWords(find.byType(CustomScrollView)),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  RegExp('^$letter\\d{4}\$').hasMatch(w.data ?? ''),
            ),
          ),
          findsWidgets,
          reason: 'letter $letter at $top has no words on the screen',
        );
      }
      expect(seen, greaterThan(3));
    },
  );

  testWidgets('scrolling away and back draws the rows already read at once, '
      'with no blank frames', (tester) async {
    await _open(tester, _letters);
    final words = find.descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'^[a-z]\d{4}$').hasMatch(w.data ?? ''),
      ),
    );
    tester.widget<AlphabetRail>(find.byType(AlphabetRail)).onPick(3);
    await tester.pumpAndSettle();
    expect(words, findsWidgets);
    await tester.drag(_listScrollable, const Offset(0, -900));
    await tester.pumpAndSettle();
    final away = _offset(tester);
    expect(away, greaterThan(0));
    // Back to where it was: the rows there were read before.
    await tester.drag(_listScrollable, const Offset(0, 900));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(words, findsWidgets, reason: 'blank frame $i going back');
    }
    await tester.pumpAndSettle();
    // And forth again to the same place: the same rows, at once.
    await tester.drag(_listScrollable, const Offset(0, -900));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(words, findsWidgets, reason: 'blank frame $i going forth');
    }
  });

  testWidgets('a rail jump to a late letter before any row loaded does not '
      'move the list when rows fill in', (tester) async {
    await _open(tester, _letters);
    tester.widget<AlphabetRail>(find.byType(AlphabetRail)).onPick(20);
    await tester.pumpAndSettle();
    final header = find.descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.text('U'),
    );
    expect(header, findsWidgets);
    final before = tester.getTopLeft(header.first).dy;
    final offset = _offset(tester);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(_offset(tester), closeTo(offset, 2));
    expect(tester.getTopLeft(header.first).dy, closeTo(before, 2));
  });

  for (final folder in <String>[_big, _letters]) {
    testWidgets('a finger dragged down the rail from the edge handle takes '
        'the list along letter by letter ($folder)', (tester) async {
      await _open(tester, folder);
      final box = tester.getRect(find.byType(AlphabetRail));
      final finger = await tester.startGesture(
        Offset(box.right - 20, box.center.dy),
      );
      await tester.pump();
      var last = _offset(tester);
      var moved = 0;
      for (var i = 0; i < 16; i++) {
        await finger.moveBy(const Offset(0, 24));
        await tester.pump(const Duration(milliseconds: 16));
        expect(_bubble, findsOneWidget, reason: 'drag lost at step $i');
        if (_offset(tester) != last) moved++;
        last = _offset(tester);
      }
      expect(moved, greaterThan(4));
      final bottom = last;
      // And back up: the list follows the other way, the same gesture.
      for (var i = 0; i < 16; i++) {
        await finger.moveBy(const Offset(0, -24));
        await tester.pump(const Duration(milliseconds: 16));
        expect(_bubble, findsOneWidget, reason: 'drag lost going up at $i');
      }
      expect(_offset(tester), lessThan(bottom));
      await finger.up();
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);
    });
  }

  testWidgets('a drag on the awake rail beats the list under it', (
    tester,
  ) async {
    await _open(tester, _letters);
    await tester.fling(_listScrollable, const Offset(0, -200), 600);
    await tester.pump(const Duration(milliseconds: 100));
    final box = tester.getRect(find.byType(AlphabetRail));
    final finger = await tester.startGesture(Offset(box.right - 17, 150));
    var seen = 0;
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
      if (_bubble.evaluate().isNotEmpty) seen++;
    }
    expect(seen, greaterThan(15));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a letter header counts words, one per headword, not entries, '
      'and every card is drawn, jumps and scrolls', (tester) async {
    await _open(tester, _dupes);
    tester.widget<AlphabetRail>(find.byType(AlphabetRail)).onPick(0);
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    final counts = find.descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'^\d+ words?$').hasMatch(w.data ?? ''),
      ),
    );
    final shown = <String>[
      for (final t in tester.widgetList<Text>(counts)) t.data!,
    ];
    // A: a0000 (noun, verb) and a0001 are 2 words in 3 entries.
    expect(shown, contains('2 words'));
    expect(shown, isNot(contains('7 words')));
    final cards = find.descendant(
      of: _onWords(find.byType(CustomScrollView)),
      matching: find.text('a0000'),
    );
    expect(cards, findsWidgets);
    expect(
      find.descendant(
        of: _onWords(find.byType(CustomScrollView)),
        matching: find.text('a0001'),
      ),
      findsWidgets,
    );
    final rail = tester.widget<AlphabetRail>(find.byType(AlphabetRail));
    expect(rail.sections, hasLength(6));
    // The totals: 25 entries, 17 words.
    expect(find.textContaining('17'), findsWidgets);
    for (final pick in <int>[5, 2, 4, 0]) {
      tester.widget<AlphabetRail>(find.byType(AlphabetRail)).onPick(pick);
      await tester.pumpAndSettle();
      final letter = 'abcdef'[pick];
      if (pick == 2) {
        // C: 4 words in 7 entries.
        final now = <String>[
          for (final t in tester.widgetList<Text>(counts)) t.data!,
        ];
        expect(now, contains('4 words'));
        expect(now, isNot(contains('7 words')));
      }
      expect(
        find.descendant(
          of: _onWords(find.byType(CustomScrollView)),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text && RegExp('^${letter}0000\$').hasMatch(w.data ?? ''),
          ),
        ),
        findsWidgets,
        reason: 'letter $letter drawn after a jump',
      );
    }
  });
}
