// The theme's component styles carry the design's sizes (owner, 2027-01-02).
//
// `ThemeData.textTheme` holds colours and weights only: `Theme.of` adds the
// type scale's sizes to it, and never to a component's style. A component
// style made from the bare text theme is therefore drawn at Flutter's own 14,
// whatever the design says: page titles at 14 for 22, buttons and the rows'
// titles at 14 for 16. These tests read what is drawn, not the theme's fields,
// so they fail however the sizes are lost.
import 'package:fluenough/ui/theme.dart';
import 'package:fluenough/ui/widgets/fit_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

/// The style [text] is drawn in, all of it resolved.
TextStyle _drawn(WidgetTester tester, String text) =>
    _paragraph(tester, text).text.style!;

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

Future<void> _pumpTitle(
  WidgetTester tester,
  String title, {
  List<Widget> actions = const <Widget>[],
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: FitTitle(title),
        actions: actions,
      ),
    ),
  ),
);

void main() {
  for (final (name, theme) in <(String, ThemeData)>[
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('$name: titles, buttons, rows and the bar are drawn at the '
        'design\'s sizes', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Page')),
            body: Column(
              children: <Widget>[
                FilledButton(onPressed: () {}, child: const Text('Filled')),
                OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                TextButton(onPressed: () {}, child: const Text('Plain')),
                const ListTile(title: Text('Row'), subtitle: Text('Under')),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              destinations: const <Widget>[
                NavigationDestination(icon: Icon(Icons.home), label: 'Here'),
                NavigationDestination(icon: Icon(Icons.book), label: 'There'),
              ],
            ),
          ),
        ),
      );
      // Size over line height, and the weight: the design's type scale
      // (`AppTextStyles` in lib/ui/theme.dart).
      final expected = <String, (double, double, FontWeight)>{
        'Page': (22, 28, FontWeight.w600),
        'Filled': (16, 24, FontWeight.w700),
        'Outlined': (16, 24, FontWeight.w600),
        'Plain': (14, 20, FontWeight.w600),
        'Row': (16, 24, FontWeight.w600),
        'Under': (14, 20, FontWeight.w400),
        // The bar keeps the size it has always had, selected or not.
        'Here': (14, 20, FontWeight.w600),
        'There': (14, 20, FontWeight.w600),
      };
      for (final MapEntry(key: text, value: (size, line, weight))
          in expected.entries) {
        final style = _drawn(tester, text);
        expect(style.fontSize, size, reason: '$text: size');
        expect(
          style.fontSize! * style.height!,
          closeTo(line, 0.5),
          reason: '$text: line height',
        );
        expect(style.fontWeight, weight, reason: '$text: weight');
        expect(style.fontFamily, interfaceFontFamily, reason: '$text: font');
      }
    });
  }

  group('a page title on its app bar', () {
    // The test font's letters are as wide as the text is tall, so a title of
    // n letters at size s is n * s wide. The phone is 390 wide: beside the
    // back button the title has about 310.
    const full = 22.0;

    testWidgets('that fits is drawn at the design\'s size', (tester) async {
      usePhone(tester);
      await _pumpTitle(tester, 'Settings');
      expect(_drawn(tester, 'Settings').fontSize, full);
      expect(_paragraph(tester, 'Settings').didExceedMaxLines, isFalse);
    });

    testWidgets('too wide at 1.4x is set smaller, on one line, whole', (
      tester,
    ) async {
      usePhone(tester, textScale: 1.4);
      // 15 letters: 330 wide at 22, and 462 at 1.4x.
      const title = 'Voices and more';
      await _pumpTitle(tester, title);
      final paragraph = _paragraph(tester, title);
      final size = paragraph.text.style!.fontSize!;
      expect(size, lessThan(full));
      expect(size, greaterThan(FitTitle.smallest - 0.001));
      expect(paragraph.maxLines, 1);
      expect(paragraph.didExceedMaxLines, isFalse);
      final bar = tester.getRect(find.byType(AppBar));
      final box = tester.getRect(find.text(title));
      expect(box.right, lessThanOrEqualTo(bar.right));
      expect(box.top, greaterThanOrEqualTo(bar.top));
      expect(box.bottom, lessThanOrEqualTo(bar.bottom));
      // It takes the room there is: it is not made smaller than it must be.
      expect(paragraph.size.width, greaterThan(bar.width * 0.7));
    });

    testWidgets('too long for one line at the smallest size takes two lines '
        'inside the bar, at 1.4x', (tester) async {
      usePhone(tester, textScale: 1.4);
      // 22 letters: 431 wide at 14 and 1.4x, beside a button 266 are left.
      const title = 'Unkind words in Telugu';
      await _pumpTitle(
        tester,
        title,
        actions: <Widget>[
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      );
      final paragraph = _paragraph(tester, title);
      expect(paragraph.text.style!.fontSize, closeTo(FitTitle.smallest, 0.001));
      expect(paragraph.maxLines, 2);
      expect(paragraph.didExceedMaxLines, isFalse);
      final bar = tester.getRect(find.byType(AppBar));
      final box = tester.getRect(find.text(title));
      expect(box.top, greaterThanOrEqualTo(bar.top));
      expect(box.bottom, lessThanOrEqualTo(bar.bottom));
      expect(
        box.right,
        lessThanOrEqualTo(tester.getRect(find.byType(IconButton).last).left),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('a label that wraps, at 1.4x', () {
    // Two words, the second on its own line: 14 letters are wider than the
    // room in any of these buttons, 10 are not. A text button's letters are
    // smaller, so it is narrower.
    const label = 'everywhere now';
    const second = TextSelection(baseOffset: 11, extentOffset: 14);

    Future<void> pumpButton(
      WidgetTester tester,
      Widget button, {
      double width = 300,
    }) {
      usePhone(tester, textScale: 1.4);
      return tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(width: width, child: button),
            ),
          ),
        ),
      );
    }

    for (final (name, button) in <(String, Widget)>[
      ('filled', FilledButton(onPressed: () {}, child: const Text(label))),
      ('outlined', OutlinedButton(onPressed: () {}, child: const Text(label))),
    ]) {
      testWidgets('has each line centred in a $name button', (tester) async {
        await pumpButton(tester, button);
        final paragraph = _paragraph(tester, label);
        final word = paragraph.getBoxesForSelection(second).single.toRect();
        expect(word.top, greaterThan(0), reason: 'the label wraps');
        final middle = paragraph.localToGlobal(Offset(word.center.dx, 0)).dx;
        expect(
          middle,
          closeTo(tester.getRect(find.byWidget(button)).center.dx, 0.5),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('starts each line at the text\'s edge in a text button', (
      tester,
    ) async {
      await pumpButton(
        tester,
        TextButton(onPressed: () {}, child: const Text(label)),
        width: 260,
      );
      final paragraph = _paragraph(tester, label);
      final word = paragraph.getBoxesForSelection(second).single.toRect();
      expect(word.top, greaterThan(0), reason: 'the label wraps');
      // Half the style's letter spacing (0.1) sits before the first letter.
      expect(word.left, closeTo(0, 0.1));
      expect(tester.takeException(), isNull);
    });
  });
}
