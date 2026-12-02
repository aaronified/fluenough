// A language whose unit could not be read says so on its pages and offers
// Try again, which reads it (APP-UI-002): it is not drawn as a language with
// nothing in it.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/catalog_set.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_files.dart';
import 'package:fluenough/app/language_unit_job.dart';
import 'package:fluenough/app/summary_store.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/ui/widgets/language_unit_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

String _deck(String code, String name, String iso) =>
    '''
schema: 1
id: $code-en-words
name: "$code words"
language: { code: $code, iso639_3: $iso, name: $name, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: $code-1, target: "w1", native: "n1" }
  - { id: $code-2, target: "w2", native: "n2" }
''';

class _Source implements DeckSource {
  _Source(this.files);

  final Map<String, String> files;

  @override
  Future<List<String>> list() async => files.keys.toList()..sort();

  @override
  Future<String> read(String path) async =>
      files[path] ?? (throw StateError('no deck file at $path'));
}

void main() {
  testWidgets('a failed language says so, and Try again reads it', (
    tester,
  ) async {
    usePhone(tester);
    final files = <String, String>{
      'decks/es/es-en-words.yaml': _deck('es', 'Spanish', 'spa'),
      'decks/hi/hi-en-words.yaml': _deck('hi', 'Hindustani', 'hin'),
    };
    final shas = <String, String>{
      for (final path in files.keys)
        path: path.replaceAll('/', '-').padLeft(64, '0'),
    };
    final snapshots = <String, MemorySnapshotStore>{};
    final failing = <String>{};
    final state = (await tester.runAsync(() async {
      final state = AppState.test(
        catalog: DeckCatalog(
          _Source(files),
          mode: CatalogMode.lazy,
          summaries: SummaryBook(MemorySnapshotStore()),
          languageSnapshots: LanguageSnapshots(
            storeFor: (code) =>
                snapshots.putIfAbsent(code, MemorySnapshotStore.new),
            readerFor: (code) => MemorySnapshotReader(snapshots[code]?.text),
            app: '1.0.0',
            knownShas: () async => Map<String, String>.of(shas),
          ),
          languageRunner: (job) async {
            if (failing.contains(job.code)) throw StateError('cannot read');
            return runLanguageJob(job);
          },
        ),
        tts: FixedTtsEngine(const <String>{'en', 'es', 'hi'}),
      );
      await state.load();
      for (var i = 0; i < 4; i++) {
        await pumpEventQueue();
      }
      failing.add('hi');
      state.showLanguage('hi');
      await state.ensureLoaded('hi');
      return state;
    }))!;
    addTearDown(state.dispose);
    expect(state.languageLoad('hi').phase, LoadPhase.failed);

    await pumpScreen(
      tester,
      const LanguageUnitLoader(language: 'hi', child: Text('the page')),
      state: state,
      settle: false,
    );
    final l10n = l10nOf(tester);
    expect(find.text('the page'), findsNothing);
    expect(find.text(l10n.commonDecksFailed), findsOneWidget);
    expect(find.text(l10n.commonLanguageFailedBody), findsOneWidget);

    failing.clear();
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pump();
    // Wait, capped, for the read; never for the frames to settle.
    for (var i = 0; i < 40; i++) {
      if (find.text('the page').evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.text('the page'), findsOneWidget);
    expect(state.languageLoad('hi').isLoaded, isTrue);
  });
}
