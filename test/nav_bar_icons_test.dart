// Every bottom tab shows a different, filled icon when it is selected, so
// the learner can see which tab they are on (owner report, 2026-12-06: the
// Words icon did not change and the Decks icon barely did).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('tapping a tab swaps its outlined icon for a filled one', (
    tester,
  ) async {
    usePhone(tester, textScale: 1.4);
    await pumpApp(tester);
    final l10n = l10nOf(tester);
    final tabs = <(String, IconData, IconData)>[
      (l10n.navToday, Icons.home_outlined, Icons.home),
      (l10n.navDecks, Icons.layers_outlined, Icons.layers),
      (l10n.navWords, Icons.book_outlined, Icons.book),
      (l10n.navProgress, Icons.insert_chart_outlined, Icons.insert_chart),
      (l10n.navSettings, Icons.settings_outlined, Icons.settings),
    ];
    Finder inBar(IconData icon) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    );
    for (final (label, outlined, filled) in tabs) {
      expect(outlined, isNot(filled), reason: '$label: icons must differ');
    }
    for (final (label, _, _) in tabs) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      for (final (other, outlined, filled) in tabs) {
        final selected = other == label;
        expect(
          inBar(filled),
          selected ? findsOneWidget : findsNothing,
          reason: '$other filled icon while $label is selected',
        );
        expect(
          inBar(outlined),
          selected ? findsNothing : findsOneWidget,
          reason: '$other outlined icon while $label is selected',
        );
      }
    }
  });
}
