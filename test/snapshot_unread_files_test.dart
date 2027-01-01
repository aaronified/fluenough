// A warm load of a language does not read a deck file whose tree its
// snapshot holds under the hash the phone knows (Plan-Refactor, batch 4),
// and every file the snapshot cannot vouch for is read as it always was: a
// changed file, a removed one, one with no known hash, and all of them when
// the snapshot or one of its trees is damaged.
import 'dart:convert';
import 'dart:io';

import 'package:fluenough/app/catalog_set.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_files.dart';
import 'package:fluenough/app/disk_deck_files.dart';
import 'package:fluenough/app/language_unit_job.dart';
import 'package:fluenough/core/data/yaml_tree.dart';
import 'package:fluenough/core/decks/sha256.dart';
import 'package:flutter_test/flutter_test.dart';

String _deck(String id, int from, int count, {String word = 'w'}) =>
    '''
schema: 1
id: $id
name: "$id"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
${[for (var i = 0; i < count; i++) '  - { id: es-${from + i}, target: "$word$i", native: "n$i" }'].join('\n')}
''';

const String _a = 'decks/es/es-a.yaml';
const String _b = 'decks/es/es-b.yaml';
const String _c = 'decks/es/es-c.yaml';

/// The files of one language on a phone's disk, which tells every read made
/// of it, and what the phone knows of each file: its hash and its size.
class _Disk implements DeckFiles {
  _Disk() {
    put(_a, _deck('es-en-a', 1000, 2));
    put(_b, _deck('es-en-b', 2000, 2));
    put(_c, _deck('es-en-c', 3000, 2));
  }

  final Map<String, String> texts = <String, String>{};
  final Map<String, String> shas = <String, String>{};
  final Map<String, int> sizes = <String, int>{};

  /// Files that are listed and are not on the disk. A file that is there,
  /// of the right size, and cannot be read is not told from a sound one by
  /// the real `holds`, which only asks the disk for its size.
  final Set<String> missing = <String>{};

  /// Every file read, in the order it was read.
  final List<String> read = <String>[];

  /// Writes a file as a download does: the phone knows its hash and size.
  void put(String path, String text) {
    texts[path] = text;
    final bytes = utf8.encode(text);
    shas[path] = sha256Hex(bytes);
    sizes[path] = bytes.length;
  }

  @override
  Iterable<String> get paths => texts.keys;

  @override
  Map<String, String> readAll(List<String> failed) =>
      readPaths(texts.keys.toList(), failed);

  @override
  Map<String, String> readPaths(Iterable<String> paths, List<String> failed) {
    final out = <String, String>{};
    for (final path in paths) {
      if (!texts.containsKey(path)) continue;
      if (missing.contains(path)) {
        failed.add(path);
        continue;
      }
      read.add(path);
      out[path] = texts[path]!;
    }
    return out;
  }

  @override
  bool holds(String path, {int? size}) =>
      texts.containsKey(path) &&
      !missing.contains(path) &&
      (size == null || utf8.encode(texts[path]!).length == size);

  /// Runs the language's job over the files as they are now.
  LanguageOutcome load(
    String? snapshot, {
    Map<String, String> memory = const <String, String>{},
    bool sized = true,
  }) {
    read.clear();
    return runLanguageJob(
      LanguageJob(
        code: 'es',
        files: memory,
        disk: this,
        shas: Map<String, String>.of(shas),
        sizes: sized ? Map<String, int>.of(sizes) : const <String, int>{},
        app: '1.0.0',
        snapshot: MemorySnapshotReader(snapshot),
      ),
    );
  }

  /// What parsing every file from its YAML gives.
  Catalog fromYaml() => DeckCatalog.parseLanguage('es', <String, String>{
    for (final e in texts.entries)
      if (!missing.contains(e.key)) e.key: e.value,
  });
}

/// What a catalog holds of these small decks, to compare.
String _describe(Catalog c) => jsonEncode(<String, Object?>{
  'decks': <Object?>[
    for (final d in c.decks)
      <Object?>[
        d.path,
        d.id,
        d.deck.name,
        <Object?>[
          for (final card in d.cards)
            <Object?>[card.id, card.target, card.native],
        ],
      ],
  ],
  'broken': <Object?>[
    for (final b in c.broken) <Object?>[b.path, b.error.message, b.error.line],
  ],
});

/// The paths of the decks a catalog shows, sorted.
List<String> _paths(Catalog c) =>
    <String>[for (final d in c.decks) d.path]..sort();

Map<String, dynamic> _filesOf(String snapshot) =>
    (jsonDecode(snapshot) as Map<String, dynamic>)['files']
        as Map<String, dynamic>;

void main() {
  test('a warm load reads no file, and is the cold load\'s catalog', () {
    final disk = _Disk();
    final cold = disk.load(null);
    expect(disk.read, <String>[_a, _b, _c]);
    expect(cold.filesRead, 3);
    expect(cold.reused, 0);
    expect(cold.parsed, 3);
    expect(cold.hashed, 0);
    expect(cold.catalog.decks, hasLength(3));
    expect(_describe(cold.catalog), _describe(disk.fromYaml()));
    final snapshot = cold.snapshot!;

    final warm = disk.load(snapshot);
    expect(disk.read, isEmpty, reason: 'the snapshot vouches for every file');
    expect(warm.filesRead, 0);
    expect(warm.bytesRead, 0);
    expect(warm.reused, 3);
    expect(warm.parsed, 0);
    expect(warm.hashed, 0);
    expect(warm.unreadable, isEmpty);
    expect(warm.snapshot, isNull, reason: 'the stored one is still right');
    expect(_describe(warm.catalog), _describe(cold.catalog));
    expect(
      jsonEncode(warm.summary.toJson()),
      jsonEncode(cold.summary.toJson()),
    );

    // The same with no sizes known: a file that is there is enough.
    final unsized = disk.load(snapshot, sized: false);
    expect(disk.read, isEmpty);
    expect(_describe(unsized.catalog), _describe(cold.catalog));
  });

  test('a changed file is read again, and only it', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;

    disk.put(_b, _deck('es-en-b', 2000, 3));
    final changed = disk.load(snapshot);
    expect(disk.read, <String>[_b]);
    expect(changed.reused, 2);
    expect(changed.parsed, 1);
    expect(_describe(changed.catalog), _describe(disk.fromYaml()));
    expect(changed.catalog.byId('es-en-b')!.cards, hasLength(3));
    final next = changed.snapshot!;
    expect((_filesOf(next)[_b] as Map)['sha'], disk.shas[_b]);
    expect(_filesOf(next).keys, <String>[_a, _b, _c]);

    final after = disk.load(next);
    expect(disk.read, isEmpty);
    expect(after.snapshot, isNull);
    expect(_describe(after.catalog), _describe(changed.catalog));
  });

  test('a file the phone holds another hash for is read again', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;
    disk.shas[_c] = 'f' * 64;

    final outcome = disk.load(snapshot);
    expect(disk.read, <String>[_c]);
    expect(outcome.reused, 2);
    expect(_describe(outcome.catalog), _describe(disk.fromYaml()));
    expect((_filesOf(outcome.snapshot!)[_c] as Map)['sha'], 'f' * 64);
  });

  test('the hash the phone holds is what a kept tree answers to', () {
    // As it was before a file could be left unread: a file's text was only
    // ever the key its kept tree was found by, and the hash the phone holds
    // decided whether that tree was used.
    final disk = _Disk();
    final cold = disk.load(null);
    final snapshot = cold.snapshot!;

    // Other text of the same length, and the phone's hash and size as they
    // were: the file is not read.
    disk.texts[_b] = _deck('es-en-b', 2000, 2, word: 'x');
    final same = disk.load(snapshot);
    expect(disk.read, isEmpty);
    expect(_describe(same.catalog), _describe(cold.catalog));
    expect(same.snapshot, isNull);

    // Another length: the file is read, and its kept tree is still the one
    // the hash vouches for.
    disk.texts[_b] = _deck('es-en-b', 2000, 5);
    final longer = disk.load(snapshot);
    expect(disk.read, <String>[_b]);
    expect(longer.reused, 3);
    expect(_describe(longer.catalog), _describe(cold.catalog));
    expect(longer.snapshot, isNull);
  });

  test('a listed file that is not on the disk is left out, and told', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;

    disk.missing.add(_b);
    final outcome = disk.load(snapshot);
    expect(outcome.unreadable, <String>[_b]);
    expect(disk.read, isEmpty);
    expect(outcome.catalog.byId('es-en-b'), isNull);
    expect(outcome.catalog.decks, hasLength(2));
    expect(_describe(outcome.catalog), _describe(disk.fromYaml()));
    expect(_filesOf(outcome.snapshot!).keys, <String>[_a, _c]);
  });

  test('a removed file leaves the catalog and the snapshot', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;

    disk.texts.remove(_c);
    final outcome = disk.load(snapshot);
    expect(disk.read, isEmpty);
    expect(outcome.catalog.byId('es-en-c'), isNull);
    expect(_describe(outcome.catalog), _describe(disk.fromYaml()));
    expect(_filesOf(outcome.snapshot!).keys, <String>[_a, _b]);
  });

  test('a file with no known hash is read and hashed on every load', () {
    // A deck the learner added, a private package.
    final disk = _Disk();
    disk.shas.remove(_a);
    disk.sizes.remove(_a);
    final cold = disk.load(null);
    expect(cold.hashed, 1);
    final snapshot = cold.snapshot!;

    final warm = disk.load(snapshot);
    expect(disk.read, <String>[_a]);
    expect(warm.hashed, 1);
    expect(warm.reused, 3, reason: 'its text is the one the snapshot read');
    expect(warm.snapshot, isNull);
    expect(_describe(warm.catalog), _describe(cold.catalog));

    // Its text changes: nothing vouches for the kept tree any more.
    disk.texts[_a] = _deck('es-en-a', 1000, 4);
    final edited = disk.load(snapshot);
    expect(disk.read, <String>[_a]);
    expect(edited.reused, 2);
    expect(edited.parsed, 1);
    expect(edited.catalog.byId('es-en-a')!.cards, hasLength(4));
    expect(_describe(edited.catalog), _describe(disk.fromYaml()));
    expect(edited.snapshot, isNotNull);
  });

  test('a damaged snapshot falls back to the YAML of every file', () {
    final disk = _Disk();
    final cold = disk.load(null);
    final snapshot = cold.snapshot!;

    for (final damaged in <String>[
      snapshot.substring(0, snapshot.length ~/ 2),
      'not json at all',
      '',
      jsonEncode(<String, Object?>{
        ...jsonDecode(snapshot) as Map<String, dynamic>,
        'format': 99,
      }),
    ]) {
      final outcome = disk.load(damaged);
      expect(disk.read, <String>[_a, _b, _c], reason: damaged);
      expect(outcome.reused, 0, reason: damaged);
      expect(_describe(outcome.catalog), _describe(cold.catalog));
      expect(outcome.snapshot, snapshot, reason: 'it is written again');
    }
  });

  test('a damaged tree in the snapshot falls back to the YAML', () {
    final disk = _Disk();
    final cold = disk.load(null);
    final snapshot = cold.snapshot!;
    final json = jsonDecode(snapshot) as Map<String, dynamic>;
    ((json['files'] as Map)[_b] as Map)['tree'] = <String, Object?>{
      '~pairs': 7,
    };

    final outcome = disk.load(jsonEncode(json));
    // No file was read at first, each being vouched for; then all of them.
    expect(disk.read, <String>[_a, _b, _c]);
    expect(outcome.reused, 0);
    expect(outcome.parsed, 3);
    expect(_describe(outcome.catalog), _describe(cold.catalog));
    expect(outcome.snapshot, snapshot, reason: 'the damaged one is replaced');
  });

  test('a kept tree that no longer parses has every file read', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;

    // A download gives the first file the id of the third, whose kept tree
    // is then a deck that cannot be shown.
    disk.put(_a, _deck('es-en-c', 1000, 2));
    final outcome = disk.load(snapshot);
    expect(disk.read, <String>[_a, _b, _c]);
    expect(outcome.reused, 0);
    expect(outcome.parsed, 3);
    expect(outcome.catalog.broken.map((b) => b.path), <String>[_c]);
    expect(_describe(outcome.catalog), _describe(disk.fromYaml()));
    expect(_filesOf(outcome.snapshot!).keys, <String>[_a, _b]);
  });

  test('a file left unread that is gone by the fallback is left out', () {
    final disk = _Disk();
    final snapshot = disk.load(null).snapshot!;
    final json = jsonDecode(snapshot) as Map<String, dynamic>;
    ((json['files'] as Map)[_a] as Map)['tree'] = <String, Object?>{
      '~pairs': 7,
    };
    final fickle = _Fickle(disk, <String>{_b});

    final outcome = runLanguageJob(
      LanguageJob(
        code: 'es',
        files: const <String, String>{},
        disk: fickle,
        shas: Map<String, String>.of(disk.shas),
        sizes: Map<String, int>.of(disk.sizes),
        app: '1.0.0',
        snapshot: MemorySnapshotReader(jsonEncode(json)),
      ),
    );
    expect(outcome.unreadable, <String>[_b]);
    expect(_paths(outcome.catalog), <String>[_a, _c]);
    expect(_filesOf(outcome.snapshot!).keys, <String>[_a, _c]);
    expect(
      <String>[for (final d in outcome.summary.decks) d.path]..sort(),
      <String>[_a, _c],
    );
  });

  test('the disk\'s text of a file is the one read, over a text given', () {
    final disk = _Disk();
    const given = <String, String>{_b: ': : not yaml ['};
    final cold = disk.load(null, memory: given);
    expect(cold.catalog.broken, isEmpty);
    expect(cold.catalog.decks, hasLength(3));

    final warm = disk.load(cold.snapshot, memory: given);
    expect(disk.read, isEmpty);
    expect(_describe(warm.catalog), _describe(cold.catalog));

    // The given text is what is left when the disk's is not there. With
    // the snapshot, the hash the phone holds still vouches for the kept
    // tree, as it did; without one, the given text is what is parsed.
    disk.missing.add(_b);
    final kept = disk.load(cold.snapshot, memory: given);
    expect(kept.unreadable, <String>[_b]);
    expect(_describe(kept.catalog), _describe(cold.catalog));
    final without = disk.load(null, memory: given);
    expect(without.unreadable, <String>[_b]);
    expect(without.catalog.broken.map((b) => b.path), <String>[_b]);
    expect(_paths(without.catalog), <String>[_a, _c]);
  });

  test('a text given, with no disk, is parsed from its kept tree', () {
    final disk = _Disk();
    final job = LanguageJob(
      code: 'es',
      files: disk.texts,
      shas: disk.shas,
      app: '1.0.0',
    );
    final cold = runLanguageJob(job);
    final warm = runLanguageJob(
      LanguageJob(
        code: 'es',
        files: <String, String>{
          for (final path in disk.texts.keys) path: ': : not yaml [',
        },
        shas: disk.shas,
        app: '1.0.0',
        snapshot: MemorySnapshotReader(cold.snapshot),
      ),
    );
    expect(warm.reused, 3);
    expect(warm.filesRead, 0);
    expect(_describe(warm.catalog), _describe(cold.catalog));
  });

  test('the text that stands for an unread file is no file\'s text', () {
    final text = keptTreeText(_a);
    expect(text, isNot(keptTreeText(_b)));
    expect(withoutBom(text), text);
    // Outside a scope that holds its tree it is not YAML, so that it can
    // never be taken for an empty file.
    expect(() => loadYamlTree(text), throwsA(anything));
    expect(
      DeckCatalog.parseAll(<String, String>{_a: text}).broken,
      hasLength(1),
    );
  });

  group('deck files on a disk', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('fluenough'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('say whether a file is there, and its size, without reading', () {
      final one = File('${dir.path}/one.yaml')..writeAsStringSync('héllo');
      Directory('${dir.path}/folder').createSync();
      final files = DiskDeckFiles(<String, String>{
        'decks/one.yaml': one.path,
        'decks/none.yaml': '${dir.path}/none.yaml',
        'decks/folder.yaml': '${dir.path}/folder',
      });
      expect(files.holds('decks/one.yaml'), isTrue);
      expect(files.holds('decks/one.yaml', size: 6), isTrue, reason: 'bytes');
      expect(files.holds('decks/one.yaml', size: 5), isFalse);
      expect(files.holds('decks/none.yaml'), isFalse);
      expect(files.holds('decks/folder.yaml'), isFalse);
      expect(files.holds('decks/unlisted.yaml'), isFalse);
    });

    test('read only the files asked for', () {
      final one = File('${dir.path}/one.yaml')..writeAsStringSync('one');
      final two = File('${dir.path}/two.yaml')..writeAsStringSync('two');
      final files = DiskDeckFiles(<String, String>{
        'decks/one.yaml': one.path,
        'decks/two.yaml': two.path,
        'decks/none.yaml': '${dir.path}/none.yaml',
      });
      final failed = <String>[];
      expect(
        files.readPaths(<String>[
          'decks/two.yaml',
          'decks/none.yaml',
          'decks/unlisted.yaml',
        ], failed),
        <String, String>{'decks/two.yaml': 'two'},
      );
      expect(failed, <String>['decks/none.yaml']);
      expect(files.readAll(<String>[]), <String, String>{
        'decks/one.yaml': 'one',
        'decks/two.yaml': 'two',
      });
    });

    test('are left unread by a warm load, and read after a change', () {
      final disk = _Disk();
      final locations = <String, String>{};
      for (final e in disk.texts.entries) {
        final file = File('${dir.path}/${e.key.split('/').last}')
          ..writeAsStringSync(e.value);
        locations[e.key] = file.path;
      }
      LanguageOutcome load(String? snapshot) => runLanguageJob(
        LanguageJob(
          code: 'es',
          files: const <String, String>{},
          disk: DiskDeckFiles(locations),
          shas: Map<String, String>.of(disk.shas),
          sizes: Map<String, int>.of(disk.sizes),
          app: '1.0.0',
          snapshot: MemorySnapshotReader(snapshot),
        ),
      );

      final cold = load(null);
      expect(cold.filesRead, 3);
      final warm = load(cold.snapshot);
      expect(warm.filesRead, 0);
      expect(warm.reused, 3);
      expect(_describe(warm.catalog), _describe(cold.catalog));

      // The file is deleted behind the app's back: it is left out and told,
      // as a file that could not be read always was.
      File(locations[_c]!).deleteSync();
      final fewer = load(cold.snapshot);
      expect(fewer.unreadable, <String>[_c]);
      expect(_paths(fewer.catalog), <String>[_a, _b]);

      // A download writes it again, with another text.
      disk.put(_c, _deck('es-en-c', 3000, 6));
      File(locations[_c]!).writeAsStringSync(disk.texts[_c]!);
      final again = load(cold.snapshot);
      expect(again.filesRead, 1);
      expect(again.catalog.byId('es-en-c')!.cards, hasLength(6));
    });
  });

  test('files already read, and several sets of files, answer the same', () {
    const memory = MemoryDeckFiles(<String, String>{'a': '1', 'b': '2'});
    expect(memory.holds('a'), isTrue);
    expect(memory.holds('a', size: 99), isTrue, reason: 'no disk to ask');
    expect(memory.holds('c'), isFalse);
    expect(memory.readPaths(<String>['b', 'c'], <String>[]), <String, String>{
      'b': '2',
    });

    const joined = JoinedDeckFiles(<DeckFiles>[
      memory,
      MemoryDeckFiles(<String, String>{'c': '3'}),
    ]);
    expect(joined.holds('c'), isTrue);
    expect(joined.holds('d'), isFalse);
    expect(
      joined.readPaths(<String>['c', 'a', 'd'], <String>[]),
      <String, String>{'a': '1', 'c': '3'},
    );
  });

  test('a language\'s job is given the sizes the phone knows', () async {
    final disk = _Disk();
    LanguageJob? seen;
    final set = CatalogSet(
      source: MemoryDeckSource(disk.texts),
      app: '1.0.0',
      snapshots: LanguageSnapshots(
        storeFor: (_) => MemorySnapshotStore(),
        readerFor: (_) => const MemorySnapshotReader(null),
        app: '1.0.0',
        knownShas: () async => disk.shas,
        knownSizes: () async => <String, int>{...disk.sizes, 'decks/fr/x': 1},
      ),
      runner: (job) async {
        seen = job;
        return runLanguageJob(job);
      },
    );
    await set.ensureLoaded('es');
    expect(seen!.sizes, disk.sizes);
    expect(seen!.shas, disk.shas);
  });
}

/// A disk on which the files in [fickle] are there when asked and cannot be
/// opened when read.
class _Fickle implements DeckFiles {
  _Fickle(this.disk, this.fickle);

  final _Disk disk;
  final Set<String> fickle;

  @override
  Iterable<String> get paths => disk.paths;

  @override
  bool holds(String path, {int? size}) => disk.holds(path, size: size);

  @override
  Map<String, String> readAll(List<String> failed) =>
      readPaths(disk.texts.keys.toList(), failed);

  @override
  Map<String, String> readPaths(Iterable<String> paths, List<String> failed) {
    final wanted = paths.toList();
    failed.addAll(wanted.where(fickle.contains));
    return disk.readPaths(wanted.where((p) => !fickle.contains(p)), failed);
  }
}
