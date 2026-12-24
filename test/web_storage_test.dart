// What the web build keeps in the browser's storage: the decks a learner adds
// (#2437) and the backups the app keeps (#2440) are there after a reload, and
// a browser that refuses its storage never stops the app.

import 'package:fluenough/app/added_decks.dart';
import 'package:fluenough/app/app_info.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/backup_files.dart';
import 'package:fluenough/app/backup_store.dart';
import 'package:fluenough/app/blob_store.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/saved_file.dart';
import 'package:fluenough/core/backup/app_backup.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/kinds_course.dart';
import 'support/memory_blob_store.dart';

const String _deck = '''
schema: 1
id: "hi-en-my-words"
language: { code: "hi", iso639_3: "hin", name: "Hindi" }
''';

const String _added = '''
schema: 1
id: "zz-en-mine"
name: "Mine"
kind: "vocab"
language: { code: "zz", iso639_3: "zzz", name: "Testlang", script: "latin", tts: "es-ES" }
native: { code: "en", iso639_3: "eng", name: "English" }
license: "CC-BY-SA-4.0"
cards:
  - id: "zz-my-0001"
    target: "sol"
    native: "sun"
''';

/// The browser's decks, one of which is listed but cannot be read.
class _OneUnreadable extends MemoryDeckStore {
  _OneUnreadable(super.decks);

  @override
  Future<String> read(String path) => path.endsWith('broken.yaml')
      ? Future<String>.error(StateError('refused'))
      : super.read(path);
}

/// The app with its backups in [blobs], as a page load makes it.
AppState _app(
  MemoryBlobStore blobs, {
  BackupFiles files = const PickerBackupFiles(),
}) {
  final state = AppState.test(
    backupStore: BlobBackupStore(blobs),
    backupFiles: files,
  );
  addTearDown(state.dispose);
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the decks a learner adds', () {
    test('are there after a reload, until they are removed', () async {
      final blobs = MemoryBlobStore();
      await BlobDeckStore(blobs).save('hi-en-my-words', _deck);

      final reloaded = BlobDeckStore(blobs);
      const path = 'added/hi-en-my-words.yaml';
      expect(await reloaded.list(), <String>[path]);
      expect(await reloaded.read(path), _deck);
      expect(await reloaded.languageOf(path), 'hi');

      await reloaded.remove('hi-en-my-words');
      expect(await BlobDeckStore(blobs).list(), isEmpty);
    });

    test('storage that is full says the deck was not saved, as an exception '
        'the page tells the learner of', () async {
      final blobs = MemoryBlobStore()..failWrites = true;
      await expectLater(
        BlobDeckStore(blobs).save('hi-en-my-words', _deck),
        throwsA(isA<BlobStoreException>()),
      );
    });

    test('storage that is denied leaves no added decks, and says so', () async {
      final problems = <String>[];
      final store = BlobDeckStore(
        MemoryBlobStore()..failReads = true,
        onProblem: problems.add,
      );
      expect(await store.list(), isEmpty);
      expect(problems, hasLength(1));
    });

    test('one that cannot be read leaves the other decks in place', () async {
      final mine = kindsDeck('zz', 'words', <KindsCard>[
        kindsCard('zz-0001', 'casa', 'house'),
      ]);
      final catalog = await DeckCatalog(
        MemoryDeckSource(mine),
        added: _OneUnreadable(<String, String>{
          'broken': _deck,
          'zz-en-mine': _added,
        }),
      ).load();
      expect(<String>[
        for (final deck in catalog.decks) deck.id,
      ], unorderedEquals(<String>['zz-en-words', 'zz-en-mine']));
    });
  });

  group('the backups kept', () {
    test('Back up now is listed after a reload, and can be read', () async {
      final blobs = MemoryBlobStore();
      final first = _app(blobs, files: FixedBackupFiles());
      expect(await first.backups.backUpNow(), isTrue);
      expect(first.backups.recent, hasLength(1));

      final reloaded = _app(blobs);
      await reloaded.backups.load();
      final kept = reloaded.backups.recent.single;
      expect(kept.kind, BackupKind.you);
      expect((await reloaded.backups.read(kept)).appVersion, AppInfo.version);
    });

    test('a damaged one is not listed, and hides no other', () async {
      final blobs = MemoryBlobStore();
      await _app(blobs).backups.keep(BackupKind.you);
      blobs.data['broken.fnbackup'] = blobs.data.values.first.sublist(0, 9);
      expect(await BlobBackupStore(blobs).list(), hasLength(1));
    });

    test('storage that is full fails as an exception', () async {
      final blobs = MemoryBlobStore()..failWrites = true;
      await expectLater(
        _app(blobs).backups.keep(BackupKind.you),
        throwsA(isA<BlobStoreException>()),
      );
    });
  });

  test('a browser says nothing of the file it downloads, which counts as '
      'saved; on the phone nothing is a dialog cancelled', () {
    expect(fileWasSaved(null, inBrowser: true), isTrue);
    expect(fileWasSaved(null, inBrowser: false), isFalse);
    expect(fileWasSaved(Uri(path: 'a.fnbackup'), inBrowser: false), isTrue);
  });

  test('a report can say what it runs on in a browser, which has no '
      'operating system to ask (#2439)', () async {
    expect(await AppInfo.system(inBrowser: true), startsWith('Web browser'));
  });
}
