// The design language's header card (wiki/Design-Language.md).

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/ui/theme.dart';
import 'package:fluenough/ui/widgets/header_card.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget card, {
  double textScale = 1.0,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: Center(child: SizedBox(width: 320, child: card)),
    ),
  ),
);

void main() {
  testWidgets('a tap on the band opens, and its button keeps its own tap', (
    tester,
  ) async {
    var opened = 0;
    var updated = 0;
    await _pump(
      tester,
      HeaderCard(
        badge: const CardBadge(icon: Icons.star),
        title: const Text('Hindi'),
        trailing: IconButton(
          icon: const Icon(Icons.sync),
          tooltip: 'Update',
          onPressed: () => updated++,
        ),
        onTap: () => opened++,
        child: const SizedBox(height: 48, child: Text('Under the band')),
      ),
    );
    await tester.tap(find.text('Hindi'));
    expect((opened, updated), (1, 0));
    await tester.tap(find.byTooltip('Update'));
    expect((opened, updated), (1, 1));
    await tester.tap(find.text('Under the band'));
    expect((opened, updated), (1, 1));
  });

  testWidgets('the title and the line under it are read as one', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const HeaderCard(
        badge: CardBadge(icon: Icons.star),
        title: Text('Hindi'),
        subtitle: Text('3 of 80 units'),
      ),
    );
    SemanticsData read() =>
        tester.getSemantics(find.text('Hindi')).getSemanticsData();
    expect(read().label, 'Hindi\n3 of 80 units');
    // A band that opens something is that button, words and all.
    await _pump(
      tester,
      HeaderCard(
        badge: const CardBadge(icon: Icons.star),
        title: const Text('Hindi'),
        subtitle: const Text('3 of 80 units'),
        onTap: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(read().label, 'Hindi\n3 of 80 units');
    expect(read().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('large text makes the card taller, not its badge', (
    tester,
  ) async {
    const card = HeaderCard(
      badge: CardBadge(icon: Icons.star),
      title: Text('A title of several words that has to wrap here'),
      subtitle: Text('And a line under it'),
    );
    await _pump(tester, card);
    final badge = tester.getSize(find.byType(CardBadge));
    final height = tester.getSize(find.byType(HeaderCard)).height;
    await _pump(tester, card, textScale: 1.4);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CardBadge)), badge);
    expect(tester.getSize(find.byType(HeaderCard)).height, greaterThan(height));
    expect(tester.takeException(), isNull);
  });
}
