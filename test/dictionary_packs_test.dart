// Downloading, updating and removing a language's dictionary: the same
// checks as the deck downloads, over the tiny packs in test/fixtures/dictionary.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluenough/app/blob_dictionary_store.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/dictionary/dictionary_index.dart';
import 'package:fluenough/core/dictionary/dictionary_packs.dart';
import 'package:fluenough/core/dictionary/dictionary_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_blob_store.dart';

const String _dir = 'test/fixtures/dictionary';

/// The decks repository on GitHub, as the fixtures hold it. [stale] paths
/// answer wrongly until asked fresh, as a cache does; [damaged] ones always do.
class _Fetcher implements DeckFetcher {
  final List<String> asked = <String>[];
  final Set<String> stale = <String>{};
  final Set<String> damaged = <String>{};
  FetchFailure? failure;

  /// Fails every file after this many have been served.
  int? failAfter;

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    asked.add(fresh ? '$path (fresh)' : path);
    final served = asked.where((a) => !a.contains('index.json')).length - 1;
    if (failure case final failure?) return Fetched.failed(failure);
    if (failAfter != null && served >= failAfter!) {
      return const Fetched.failed(FetchFailure.offline);
    }
    final file = File('$_dir/${path.substring('dictionaries/'.length)}');
    if (!file.existsSync()) return const Fetched.failed(FetchFailure.notFound);
    final bytes = file.readAsBytesSync();
    if (damaged.contains(path) || (!fresh && stale.contains(path))) {
      return Fetched(Uint8List.fromList(bytes.reversed.toList()));
    }
    return Fetched(bytes);
  }
}

DictionaryPacks _packs(
  _Fetcher fetcher,
  DictionaryStore store, {
  String app = '0.14.0',
}) => DictionaryPacks(fetcher: fetcher, store: store, appVersion: app);

Future<PackListing> _listing(_Fetcher fetcher, String language) async {
  final result = await _packs(fetcher, MemoryDictionaryStore()).loadIndex();
  return result.index!.of(language)!;
}

void main() {
  test('the index lists the packs, and a pack installs and opens', () async {
    final fetcher = _Fetcher();
    final store = MemoryDictionaryStore();
    final packs = _packs(fetcher, store);
    final index = (await packs.loadIndex()).index!;
    expect(index.packs.keys, unorderedEquals(<String>['es', 'bn']));
    final es = index.of('es')!;
    expect((es.name, es.words, es.complete), ('Spanish', 8, true));

    final progress = <DictionaryProgress>[];
    expect(await packs.install(es, onProgress: progress.add), isNull);
    expect(progress.first.done, 0);
    expect(progress.last.done, es.files.length);
    expect(progress.last.bytes, es.bytes);

    expect((await packs.installed())['es'], (
      version: '2026-10-30',
      bytes: es.bytes,
    ));
    final reader = (await packs.open('es'))!;
    expect((await reader.search('niños')).single.entry.headword, 'niño');
    expect(await packs.open('bn'), isNull);
  });

  test('a download that stops leaves what works, and a retry keeps the files '
      'that arrived', () async {
    final fetcher = _Fetcher();
    final store = MemoryDictionaryStore();
    final packs = _packs(fetcher, store);
    final es = await _listing(fetcher, 'es');
    expect(await packs.install(es), isNull);

    // A newer pack of the same language, which stops after three files.
    final newer = PackListing(
      language: es.language,
      name: es.name,
      version: '2026-12-01',
      complete: true,
      reviewed: false,
      words: es.words,
      forms: es.forms,
      bytes: es.bytes,
      files: es.files,
      sources: es.sources,
    );
    fetcher
      ..asked.clear()
      ..failAfter = 3;
    expect(await packs.install(newer), DictionaryFailure.offline);
    expect(
      (await packs.installed())['es']?.version,
      '2026-10-30',
      reason: 'the old pack is installed until the new one is',
    );
    expect((await (await packs.open('es'))!.search('casa')), isNotEmpty);

    fetcher
      ..asked.clear()
      ..failAfter = null;
    expect(await packs.install(newer), isNull);
    expect(fetcher.asked, hasLength(es.files.length - 3));
    expect((await packs.installed())['es']?.version, '2026-12-01');
    expect(
      store.fileCount,
      es.files.length,
      reason: 'the old version\'s files are gone',
    );
  });

  test('a file that does not match the index is asked for again past the '
      'cache, once', () async {
    final fetcher = _Fetcher()..stale.add('dictionaries/es/e0001.jsonl.gz');
    final packs = _packs(fetcher, MemoryDictionaryStore());
    final es = await _listing(fetcher, 'es');
    expect(await packs.install(es), isNull);
    expect(fetcher.asked, contains('dictionaries/es/e0001.jsonl.gz (fresh)'));

    // Damaged for good: refused, and nothing is installed.
    final broken = _Fetcher()..damaged.add('dictionaries/es/e0000.jsonl.gz');
    final bad = _packs(broken, MemoryDictionaryStore());
    expect(await bad.install(es), DictionaryFailure.badFile);
    expect(await bad.installed(), isEmpty);
  });

  test('why a download or the index failed', () async {
    final fetcher = _Fetcher();
    final es = await _listing(fetcher, 'es');
    for (final (failure, expected) in <(FetchFailure, DictionaryFailure)>[
      (FetchFailure.offline, DictionaryFailure.offline),
      (FetchFailure.rateLimited, DictionaryFailure.rateLimited),
      (FetchFailure.notFound, DictionaryFailure.badFile),
    ]) {
      final packs = _packs(
        _Fetcher()..failure = failure,
        MemoryDictionaryStore(),
      );
      expect(await packs.install(es), expected);
      expect((await packs.loadIndex()).failure, expected);
    }
    // A pack for a newer app is refused before anything is fetched.
    final old = _packs(
      fetcher..asked.clear(),
      MemoryDictionaryStore(),
      app: '0.13.4',
    );
    expect(await old.install(es), DictionaryFailure.appTooOld);
    expect(fetcher.asked, isEmpty);
  });

  test('what a language shows: offered or not, on the phone or not, an '
      'update waiting, a newer app needed', () async {
    final es = await _listing(_Fetcher(), 'es');
    const same = (version: '2026-10-30', bytes: 1);
    const older = (version: '2026-09-01', bytes: 1);
    const newer = (version: '2026-12-01', bytes: 1);
    expect(packState(null, same, '0.14.0'), DictionaryPackState.notOffered);
    expect(packState(es, null, '0.14.0'), DictionaryPackState.notInstalled);
    expect(packState(es, same, '0.14.0'), DictionaryPackState.upToDate);
    expect(packState(es, newer, '0.14.0'), DictionaryPackState.upToDate);
    expect(packState(es, older, '0.14.0'), DictionaryPackState.updateReady);
    expect(packState(es, null, '0.13.4'), DictionaryPackState.appTooOld);
    expect(packState(es, same, '0.13.4'), DictionaryPackState.upToDate);
  });

  test('removing a dictionary removes its files and nothing of another '
      'language', () async {
    final fetcher = _Fetcher();
    final store = MemoryDictionaryStore();
    final packs = _packs(fetcher, store);
    final index = (await packs.loadIndex()).index!;
    await packs.install(index.of('es')!);
    await packs.install(index.of('bn')!);
    expect(await packs.remove('es'), isTrue);
    expect((await packs.installed()).keys, <String>['bn']);
    expect(store.fileCount, index.of('bn')!.files.length);
  });

  group('the blob store behind it', () {
    test(
      'keeps packs by language and version, and commits in one step',
      () async {
        final blobs = MemoryBlobStore();
        final store = BlobDictionaryStore(blobs);
        Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));
        await store.write('es', '2026-10-30', 'manifest.json', bytes('a'));
        await store.write('zh-Hans', '2026-10-30', 'manifest.json', bytes('z'));
        expect(await store.installed(), isEmpty);
        await store.commit('es', (version: '2026-10-30', bytes: 9));
        await store.commit('zh-Hans', (version: '2026-10-30', bytes: 7));
        expect(await store.installed(), <String, InstalledPack>{
          'es': (version: '2026-10-30', bytes: 9),
          'zh-Hans': (version: '2026-10-30', bytes: 7),
        });
        await store.write('es', '2026-12-01', 'manifest.json', bytes('b'));
        await store.commit('es', (version: '2026-12-01', bytes: 10));
        expect(await store.read('es', '2026-10-30', 'manifest.json'), isNull);
        expect(
          await store.read('es', '2026-12-01', 'manifest.json'),
          bytes('b'),
        );
        expect(
          await store.read('zh-Hans', '2026-10-30', 'manifest.json'),
          bytes('z'),
          reason: 'another language\'s files are not touched',
        );
        await store.remove('es');
        expect((await store.installed()).keys, <String>['zh-Hans']);
      },
    );
  });
}
