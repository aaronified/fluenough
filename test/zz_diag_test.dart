import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/features/words/alphabet_rail.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/dictionary_fixture.dart';
import 'support/harness.dart';

void main() {
  testWidgets('diag', (tester) async {
    usePhone(tester, textScale: 1.4);
    tester.view.physicalSize = const Size(390 * 3, 760 * 3);
    final service = await fixtureService(installed: const <String>['es']);
    final state = AppState.test(dictionaries: service);
    await pumpApp(tester, state: state);
    state.showLanguage('es');
    state.shellTab.value = ShellTab.words;
    await tester.pumpAndSettle();
    final scroll = find
        .descendant(
          of: find.descendant(
            of: find.byType(WordsPage),
            matching: find.byType(CustomScrollView),
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    String dump(String tag) {
      final p = tester.state<ScrollableState>(scroll).position;
      final texts = <String>[];
      for (final t in [
        'A',
        'C',
        'N',
        'P',
        'a',
        'agua',
        'casa',
        'casar',
        'nino',
        'piar',
      ]) {
        final f = find.descendant(
          of: find.descendant(
            of: find.byType(WordsPage),
            matching: find.byType(CustomScrollView),
          ),
          matching: find.text(t),
        );
        for (final e in f.evaluate()) {
          texts.add(
            '$t@${tester.getTopLeft(find.byWidget(e.widget)).dy.round()}',
          );
        }
      }
      return '$tag px=${p.pixels.round()} max=${p.maxScrollExtent.round()} $texts';
    }

    final out = StringBuffer(dump('start'));
    final rail = tester.widget<AlphabetRail>(find.byType(AlphabetRail));
    rail.onPick(1);
    out.write(' | ${dump('sync')}');
    await tester.pump();
    out.write(' | ${dump('f1')}');
    await tester.pump();
    out.write(' | ${dump('f2')}');
    await tester.pumpAndSettle();
    out.write(' | ${dump('settled')}');
    fail(out.toString());
  });
}
