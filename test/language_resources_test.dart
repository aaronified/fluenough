// Where else to learn a language (#832): the card on a language's page,
// from the language's resources file. A language with a file shows the card,
// one without shows nothing new, at most three are shown, the learner of a
// language already learned can hide one for good, and its button opens the
// right address.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/links.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/features/languages/language_page.dart';
import 'package:fluenough/features/languages/language_views.dart';

import 'support/deck_remote.dart';
import 'support/harness.dart';
import 'support/picker.dart';

/// The repository's own Japanese resources file.
final String _jaFile = File('decks/ja/ja-resources.yaml').readAsStringSync();

String _file(int count) =>
    'schema: 1\nkind: "resources"\nid: "ja-resources"\nlanguage: "ja"\n'
    'resources:\n${[for (var i = 0; i < count; i++) '  - id: "ja-res-a$i"\n    name: "App $i"\n'
          '    url: "https://example.org/$i"\n    kind: "app"\n'
          '    why: "Line $i."\n'].join()}';

/// Japanese's page, with [file] as its resources file on GitHub, the learner
/// learning it with [learned].
Future<AppState> _pumpPage(
  WidgetTester tester, {
  String? file,
  bool learned = false,
  FixedLinks? links,
  SettingsNotifier? settings,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view
    ..physicalSize = const Size(360 * 3, 780 * 3)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final downloads = DeckDownloads(
    fetcher: FakeDeckRemote(<String, String>{
      'decks/ja/ja-resources.yaml': ?file,
      'decks/es/es-path.yaml':
          'schema: 1\nkind: path\nid: es-path\nlanguage: es\nunits: []\n',
    }),
    files: MemoryDownloadedDecks(),
    clock: () => DateTime(2026, 10, 24),
    mismatchRetryDelays: const <Duration>[],
  );
  final state = AppState.test(
    deckDownloads: downloads,
    links: links,
    settings:
        settings ??
        (SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: learned ? const <String>['ja'] : const <String>[],
        )..learningChosen = true),
  );
  addTearDown(state.dispose);
  await state.load();
  await downloads.refreshIndex();
  final view = languageViews(
    state,
    pickerSpokenList,
  ).firstWhere((v) => v.code == 'ja');
  await pumpScreen(
    tester,
    LanguagePage(view: view, all: pickerSpokenList),
    state: state,
    themeMode: themeMode,
  );
  return state;
}

/// Scrolls the page to its end, where the card is.
Future<void> _toEnd(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
  await tester.pumpAndSettle();
}

Finder _card() => find.byKey(const ValueKey<String>('sheet-resources'));
Finder _visit(String id) => find.byKey(ValueKey<String>('sheet-resource-$id'));
Finder _hide(String id) =>
    find.byKey(ValueKey<String>('sheet-resource-hide-$id'));

void main() {
  group('the card on a language\'s page', () {
    testWidgets('Japanese shows Wagotabi, and its button opens its site', (
      tester,
    ) async {
      final links = FixedLinks();
      await _pumpPage(tester, file: _jaFile, links: links);
      await _toEnd(tester);
      expect(_card(), findsOneWidget);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.resourceTitle('Japanese')), findsOneWidget);
      expect(find.textContaining('Wagotabi is a fun game'), findsOneWidget);
      // A language not learned yet: nothing to hide.
      expect(_hide('ja-res-wagotabi'), findsNothing);

      await tester.ensureVisible(_visit('ja-res-wagotabi'));
      await tester.pumpAndSettle();
      await tester.tap(_visit('ja-res-wagotabi'));
      await tester.pumpAndSettle();
      expect(links.asked, <String>['https://www.wagotabi.com/']);
    });

    testWidgets('a language with no file shows nothing new', (tester) async {
      await _pumpPage(tester);
      await _toEnd(tester);
      expect(_card(), findsNothing);
    });

    testWidgets('three are shown, and no more, whatever the file holds', (
      tester,
    ) async {
      await _pumpPage(tester, file: _file(5));
      await _toEnd(tester);
      for (var i = 0; i < 3; i++) {
        expect(_visit('ja-res-a$i'), findsOneWidget);
      }
      expect(_visit('ja-res-a3'), findsNothing);
    });

    testWidgets('hiding one on a language learned is kept for good', (
      tester,
    ) async {
      final state = await _pumpPage(tester, file: _file(2), learned: true);
      await _toEnd(tester);
      await tester.ensureVisible(_hide('ja-res-a0'));
      await tester.pumpAndSettle();
      await tester.tap(_hide('ja-res-a0'));
      await tester.pumpAndSettle();
      expect(_visit('ja-res-a0'), findsNothing);
      expect(_visit('ja-res-a1'), findsOneWidget);

      // Kept across a restart, and not shown again.
      final again = SettingsNotifier()..restore(state.settings.toStored());
      expect(again.hiddenResources, <String>{'ja-res-a0'});
      await _pumpPage(tester, file: _file(2), learned: true, settings: again);
      await _toEnd(tester);
      expect(_visit('ja-res-a0'), findsNothing);
      expect(_visit('ja-res-a1'), findsOneWidget);

      await tester.ensureVisible(_hide('ja-res-a1'));
      await tester.pumpAndSettle();
      await tester.tap(_hide('ja-res-a1'));
      await tester.pumpAndSettle();
      expect(_card(), findsNothing);
    });

    for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('fits a 360 dp phone at 1.4x text in ${mode.name}', (
        tester,
      ) async {
        await _pumpPage(
          tester,
          file: _file(3),
          learned: true,
          textScale: 1.4,
          themeMode: mode,
        );
        await _toEnd(tester);
        expect(_card(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the app gets the resources file', () {
    DeckDownloads downloadsOf(FakeDeckRemote remote) => DeckDownloads(
      fetcher: remote,
      files: MemoryDownloadedDecks(),
      clock: () => DateTime(2026, 10, 24),
      mismatchRetryDelays: const <Duration>[],
    );

    test(
      'from the index, once, and only for a language that has one',
      () async {
        final remote = FakeDeckRemote(<String, String>{
          'decks/ja/ja-resources.yaml': _jaFile,
          'decks/es/es-path.yaml':
              'schema: 1\nkind: path\nid: es-path\nlanguage: es\nunits: []\n',
        });
        final downloads = downloadsOf(remote);
        await downloads.open();
        await downloads.refreshIndex();

        final found = await downloads.resourcesFor('ja');
        expect(found.single.url, 'https://www.wagotabi.com/');
        expect(await downloads.resourcesFor('es'), isEmpty);
        expect(await downloads.resourcesFor('xx'), isEmpty);
        await downloads.resourcesFor('ja');
        expect(
          remote.asked.where((p) => p == 'decks/ja/ja-resources.yaml'),
          hasLength(1),
        );
        // It is no deck of the language: its decks never include it.
        expect(downloads.index!.language('ja')!.files, isEmpty);
      },
    );

    test('a file that does not match the index gives nothing', () async {
      final remote = FakeDeckRemote(<String, String>{
        'decks/ja/ja-resources.yaml': _jaFile,
      });
      final downloads = downloadsOf(remote);
      await downloads.open();
      await downloads.refreshIndex();
      remote.served['decks/ja/ja-resources.yaml'] = _file(1);
      expect(await downloads.resourcesFor('ja'), isEmpty);
    });
  });
}
