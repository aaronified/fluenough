// The cold start's background work stays out of the learner's way: after an
// update the caches of the other languages are made again only while no tab
// is sliding, and the summaries file is written from pieces so that no write
// encodes every language again on the UI isolate.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/catalog_set.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_files.dart';
import 'package:fluenough/app/language_unit_job.dart';
import 'package:fluenough/app/summary_store.dart';
import 'package:fluenough/core/decks/language_summary.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:flutter_test/flutter_test.dart';

String _deck(String code, String name, String iso, int count) =>
    '''
schema: 1
id: $code-en-words
name: "$code words"
language: { code: $code, iso639_3: $iso, name: $name, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
${[for (var i = 0; i < count; i++) '  - { id: $code-$i, target: "w$i", native: "n$i" }'].join('\n')}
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

class _Phone {
  final Map<String, String> files = <String, String>{
    'decks/es/es-en-words.yaml': _deck('es', 'Spanish', 'spa', 2),
    'decks/fr/fr-en-words.yaml': _deck('fr', 'French', 'fra', 2),
  };
  final Map<String, String> shas = <String, String>{
    'decks/es/es-en-words.yaml': 'es-1'.padLeft(64, '0'),
    'decks/fr/fr-en-words.yaml': 'fr-1'.padLeft(64, '0'),
  };
  final Map<String, MemorySnapshotStore> snapshots =
      <String, MemorySnapshotStore>{};
  final MemorySnapshotStore summaryFile = MemorySnapshotStore();
  final List<String> jobs = <String>[];

  DeckCatalog catalog() => DeckCatalog(
    _Source(files),
    mode: CatalogMode.lazy,
    summaries: SummaryBook(summaryFile),
    languageSnapshots: LanguageSnapshots(
      storeFor: (code) => snapshots.putIfAbsent(code, MemorySnapshotStore.new),
      readerFor: (code) => MemorySnapshotReader(snapshots[code]?.text),
      app: '1.0.0',
      knownShas: () async => Map<String, String>.of(shas),
    ),
    languageRunner: (job) async {
      jobs.add(job.code);
      return runLanguageJob(job);
    },
  );

  Future<AppState> launch({bool sliding = false}) async {
    final state = AppState.test(
      catalog: catalog(),
      tts: FixedTtsEngine(const <String>{'en', 'es', 'fr'}),
    );
    addTearDown(state.dispose);
    state.shellTabMoving.value = sliding;
    await state.load();
    for (var i = 0; i < 4; i++) {
      await pumpEventQueue();
    }
    return state;
  }
}

void main() {
  test('other languages are made again only while no tab slides', () async {
    final phone = _Phone();
    await phone.launch();
    // The next launch finds the French files changed, as after an update.
    phone.files['decks/fr/fr-en-words.yaml'] = _deck('fr', 'French', 'fra', 3);
    phone.shas['decks/fr/fr-en-words.yaml'] = 'fr-2'.padLeft(64, '0');
    phone.jobs.clear();
    final state = await phone.launch(sliding: true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(phone.jobs, <String>['es'], reason: 'French waits for the slide');
    state.shellTabMoving.value = false;
    for (var i = 0; i < 20 && phone.jobs.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(phone.jobs, <String>['es', 'fr']);
    final set = state.deckCatalog.catalogSet;
    expect(set.summaryOf('fr')?.decks.single.cards, 3);
  });

  test('the summaries file is the same text whole or in pieces', () async {
    final phone = _Phone();
    final state = await phone.launch();
    final set = state.deckCatalog.catalogSet;
    final book = SummaryBook(phone.summaryFile);
    await book.open();
    expect(book.all.map((s) => s.code).toSet(), <String>{'es', 'fr'});
    expect(phone.summaryFile.text, encodeSummaries(book.all));
    // One summary put again changes its piece only, and the file is still
    // exactly what encoding the whole book gives.
    await book.put(set.summaryOf('fr')!);
    expect(phone.summaryFile.text, encodeSummaries(book.all));
    expect(decodeSummaries(phone.summaryFile.text).keys, <String>{'es', 'fr'});
  });
}
