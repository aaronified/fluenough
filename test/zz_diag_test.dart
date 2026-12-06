import 'dart:io';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/dictionary_service.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/dictionary/dictionary_packs.dart';
import 'package:fluenough/core/dictionary/dictionary_store.dart';
import 'package:fluenough/features/words/alphabet_rail.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

class _F implements DeckFetcher {
  const _F();
  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    final file = File(
      'test/fixtures/dictionary_big/${path.substring('dictionaries/'.length)}',
    );
    if (!file.existsSync()) return const Fetched.failed(FetchFailure.notFound);
    return Fetched(file.readAsBytesSync());
  }
}

void main() {
  testWidgets('diag', (tester) async {
    usePhone(tester, textScale: 1.4);
    tester.view.physicalSize = const Size(390 * 3, 760 * 3);
    final service = DictionaryService(
      packs: DictionaryPacks(
        fetcher: const _F(),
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
    final cs = find.descendant(
      of: find.byType(WordsPage),
      matching: find.byType(CustomScrollView),
    );
    final scroll = find
        .descendant(of: cs, matching: find.byType(Scrollable))
        .first;
    String dump(String tag) {
      final p = tester.state<ScrollableState>(scroll).position;
      final ys = <String>[];
      for (final t in ['F', 'G', 'H', 'f0299', 'g0000', 'g0001', 'h0000']) {
        for (final e
            in find.descendant(of: cs, matching: find.text(t)).evaluate()) {
          ys.add('$t@${tester.getTopLeft(find.byWidget(e.widget)).dy.round()}');
        }
      }
      return '$tag px=${p.pixels.round()} max=${p.maxScrollExtent.round()} $ys';
    }

    final out = StringBuffer(dump('start'));
    final rail = tester.widget<AlphabetRail>(find.byType(AlphabetRail));
    for (final i in <int>[2, 5, 8, 9, 4, 6]) {
      rail.onPick(i);
    }
    out.write('\n${dump('sync')}');
    for (var k = 0; k < 8; k++) {
      await tester.pump();
      out.write('\n${dump('f$k')}');
    }
    await tester.pumpAndSettle();
    out.write('\n${dump('settled')}');
    fail(out.toString());
  });
}
