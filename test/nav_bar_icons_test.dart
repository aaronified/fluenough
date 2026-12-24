// Every bottom tab shows a different, filled icon when it is selected, so
// the learner can see which tab they are on (owner report, 2026-12-06: the
// Words icon did not change and the Decks icon barely did).
import 'package:fluenough/ui/theme.dart';
import 'package:fluenough/ui/widgets/nav_label_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  for (final width in <double>[360, 320]) {
    testWidgets('at ${width.round()} px and 1.4x text every tab label stays on '
        'one line and the icons line up', (tester) async {
      usePhone(tester, textScale: 1.4);
      tester.view.physicalSize =
          Size(width, 640) * tester.view.devicePixelRatio;
      const labels = <String>[
        'Today',
        'Decks',
        'Words',
        'Progress',
        'Settings',
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              bottomNavigationBar: NavigationBar(
                labelTextStyle: navLabelStyle(context, labels),
                destinations: <Widget>[
                  for (final label in labels)
                    NavigationDestination(
                      icon: const Icon(Icons.circle_outlined),
                      label: label,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final heights = <double>{
        for (final label in labels) tester.getSize(find.text(label)).height,
      };
      expect(heights, hasLength(1), reason: 'one line each');
      final icons = <double>{
        for (var i = 0; i < labels.length; i++)
          tester.getCenter(find.byIcon(Icons.circle_outlined).at(i)).dy,
      };
      expect(icons, hasLength(1));
    });
  }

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
