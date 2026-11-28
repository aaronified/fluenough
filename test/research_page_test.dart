// Settings' Research and standards page (#214, #287): what a learner sees of
// the standards, the research and the decks' sources, and what a tap opens.

import 'dart:io';
import 'dart:typed_data';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/citations_source.dart';
import 'package:fluenough/app/links.dart';
import 'package:fluenough/features/settings/research_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

const String _fixture = '''
schema: 1
kind: "citations"
groups:
  - id: "standards"
    kind: "standard"
    title: "Standards"
    entries:
      - id: "cefr"
        title: "CEFR"
        issuer: "Council of Europe"
        year: "2001"
        url: "https://example.org/cefr"
        line: "Levels."
        checked: true
  - id: "spacing"
    kind: "research"
    title: "Spacing"
    line: "Spread out."
    entries:
      - id: "cepeda-2006"
        title: "Distributed practice"
        authors: "Cepeda, N."
        year: "2006"
        venue: "Psych Bull"
        checked: false
  - id: "hidden"
    kind: "research"
    title: "Not shown yet"
    line: "Something the app does not do."
    appliesWhen: "aFeatureThisVersionLacks"
    entries:
      - id: "ref-1"
        title: "A study of something unbuilt"
        authors: "A, B."
        year: "2020"
        checked: false
''';

class _Bundle extends AssetBundle {
  _Bundle(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async => text;
}

/// A phone tall enough to draw the whole page, so no row is left unbuilt
/// below the fold.
void _useTallPhone(WidgetTester tester, {double textScale = 1.0}) {
  tester.view
    ..physicalSize = const Size(390 * 3, 20000 * 3)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps frames until [finder] finds something, at most 20 times.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('it lists the standards and the research, says which are '
      'checked, leaves out a group of an unbuilt feature, and a linked '
      'standard opens its link', (tester) async {
    _useTallPhone(tester);
    final links = FixedLinks();
    await pumpScreen(
      tester,
      ResearchPage(source: CitationsSource(_Bundle(_fixture))),
      state: AppState.test(links: links),
      settle: false,
    );
    final l10n = l10nOf(tester);
    await _until(tester, find.text('CEFR'));
    expect(find.text(l10n.researchStandards), findsOneWidget);
    expect(find.text(l10n.researchResearch), findsOneWidget);
    expect(find.text('Spread out.'), findsOneWidget);
    expect(find.text('Distributed practice'), findsOneWidget);
    expect(find.text('Cepeda, N. (2006)'), findsOneWidget);
    // One checked, one not: each says so, the unchecked one still shown.
    expect(find.text(l10n.researchChecked), findsOneWidget);
    expect(find.text(l10n.researchUnchecked), findsOneWidget);
    expect(find.text('A study of something unbuilt'), findsNothing);
    // The decks' sources are the page's third section.
    expect(find.text(l10n.researchDeckSources), findsOneWidget);
    final thanks = find.byKey(const ValueKey<String>('thanks-wikimedia'));
    expect(thanks, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('citation-cefr')));
    await tester.pump();
    expect(links.asked, <String>['https://example.org/cefr']);
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the real list draws at 1.4x text, ${mode.name} theme, '
        'every citation labelled', (tester) async {
      _useTallPhone(tester, textScale: 1.4);
      final text = File('assets/citations.yaml').readAsStringSync();
      await pumpScreen(
        tester,
        ResearchPage(source: CitationsSource(_Bundle(text))),
        themeMode: mode,
        settle: false,
      );
      await _until(tester, find.text('Standards'));
      final cefr = find.byKey(const ValueKey<String>('citation-cefr'));
      expect(cefr, findsOneWidget);
      expect(find.text(l10nOf(tester).researchUnchecked), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
