import 'dart:io';
import 'dart:typed_data';

import '../core/backup/app_backup.dart';
import 'blob_store.dart';

/// A backup the app keeps in its own storage (#470): what made it, when,
/// and how much it holds. [id] names it to its [BackupStore].
class StoredBackup {
  const StoredBackup({required this.id, required this.info});

  final String id;
  final BackupInfo info;

  BackupKind get kind => info.kind;
  DateTime get createdAt => info.createdAt;
}

/// The backups kept on the phone: the ones the learner made, the ones the
/// app made as an update began to download, and the copies a restore kept.
/// In the app's own storage, which an app update leaves alone.
abstract interface class BackupStore {
  /// Every backup kept, newest first. A file that is not a backup is not
  /// listed.
  Future<List<StoredBackup>> list();

  /// Keeps [backup], and says what it was kept as.
  Future<StoredBackup> add(AppBackup backup);

  /// The file of [backup].
  Future<Uint8List> read(StoredBackup backup);

  Future<void> delete(StoredBackup backup);
}

/// [BackupStore] in a directory, one `.fnbackup` file per backup.
class FileBackupStore implements BackupStore {
  FileBackupStore(this.directory);

  final Directory directory;

  int _count = 0;

  /// What a backup is written as before it is moved into place.
  static const String _partial = '.part';

  /// How old a half-written backup must be to be deleted: older than any
  /// write still going on.
  static const Duration stalePart = Duration(days: 1);

  /// Every backup kept, newest first, each read from its manifest alone.
  /// A half-written backup older than [stalePart], left when the app was
  /// stopped during the write (APP-LAYER-005), is deleted on the way: it is
  /// the store's own temporary file, and nothing else would ever remove it.
  @override
  Future<List<StoredBackup>> list() async {
    if (!await directory.exists()) return const <StoredBackup>[];
    final found = <StoredBackup>[];
    await for (final entity in directory.list()) {
      if (entity is File && entity.path.endsWith(_partial)) {
        await _removeIfStale(entity);
        continue;
      }
      if (entity is! File || !entity.path.endsWith('.${AppBackup.extension}')) {
        continue;
      }
      try {
        found.add(
          StoredBackup(
            id: entity.uri.pathSegments.last,
            info: BackupInfo.peek(await entity.readAsBytes()),
          ),
        );
      } on Object {
        // Not a backup, or one a newer app made: left alone, not listed.
      }
    }
    return _newestFirst(found);
  }

  static Future<void> _removeIfStale(File part) async {
    try {
      final age = DateTime.now().difference(await part.lastModified());
      if (age > stalePart) await part.delete();
    } on FileSystemException {
      // Gone already, or not ours to delete: listed as nothing either way.
    }
  }

  @override
  Future<StoredBackup> add(AppBackup backup) async {
    await directory.create(recursive: true);
    final name = _storedName(backup, _count++);
    final file = File('${directory.path}/$name');
    // Written beside, then moved in: a backup cut short is never listed.
    final partial = File('${file.path}$_partial');
    final bytes = backup.encode();
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(file.path);
    // Its manifest, from the bytes in hand: the file is not read back
    // (APP-LAYER-004).
    return StoredBackup(id: name, info: BackupInfo.peek(bytes));
  }

  @override
  Future<Uint8List> read(StoredBackup backup) =>
      File('${directory.path}/${backup.id}').readAsBytes();

  @override
  Future<void> delete(StoredBackup backup) async {
    final file = File('${directory.path}/${backup.id}');
    if (await file.exists()) await file.delete();
  }
}

/// [BackupStore] in a [BlobStore], the browser's IndexedDB on the web, one
/// key per backup, so that the backups kept outlast a reload (#2440).
///
/// A browser may refuse its storage at any time: then [list] is empty, told
/// to [onProblem], and [add] and [delete] throw a [BlobStoreException].
class BlobBackupStore implements BackupStore {
  BlobBackupStore(this._blobs, {this.onProblem});

  final BlobStore _blobs;

  /// Told what the browser's storage would not do.
  final void Function(String problem)? onProblem;

  int _count = 0;

  @override
  Future<List<StoredBackup>> list() async {
    final found = <StoredBackup>[];
    try {
      for (final key in await _blobs.keys()) {
        final bytes = await _blobs.read(key);
        if (bytes == null) continue;
        try {
          found.add(StoredBackup(id: key, info: BackupInfo.peek(bytes)));
        } on Object {
          // Not a backup, or one a newer app made: left alone, not listed.
        }
      }
    } on Object catch (error) {
      onProblem?.call('the backups kept could not be listed: $error');
    }
    return _newestFirst(found);
  }

  @override
  Future<StoredBackup> add(AppBackup backup) async {
    final name = _storedName(backup, _count++);
    final bytes = backup.encode();
    await _blobs.keep(<String, Uint8List>{name: bytes});
    return StoredBackup(id: name, info: BackupInfo.peek(bytes));
  }

  @override
  Future<Uint8List> read(StoredBackup backup) async =>
      await _blobs.read(backup.id) ??
      (throw StateError('no backup kept as ${backup.id}'));

  @override
  Future<void> delete(StoredBackup backup) =>
      _blobs.keep(const <String, Uint8List>{}, deletes: <String>[backup.id]);
}

/// [BackupStore] in memory, for tests and the gallery.
class MemoryBackupStore implements BackupStore {
  final Map<String, Uint8List> _files = <String, Uint8List>{};
  int _count = 0;

  /// How many are kept.
  int get length => _files.length;

  @override
  Future<List<StoredBackup>> list() async => _newestFirst(<StoredBackup>[
    for (final MapEntry(:key, :value) in _files.entries)
      StoredBackup(id: key, info: BackupInfo.peek(value)),
  ]);

  @override
  Future<StoredBackup> add(AppBackup backup) async {
    final id = 'backup-${_serial(_count++)}';
    final bytes = backup.encode();
    _files[id] = bytes;
    return StoredBackup(id: id, info: BackupInfo.peek(bytes));
  }

  @override
  Future<Uint8List> read(StoredBackup backup) async => _files[backup.id]!;

  @override
  Future<void> delete(StoredBackup backup) async => _files.remove(backup.id);
}

/// Newest first; made in the same instant, the one added later first.
List<StoredBackup> _newestFirst(List<StoredBackup> backups) =>
    backups..sort((a, b) {
      final byTime = b.createdAt.compareTo(a.createdAt);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });

/// The file name [backup] is kept as, the [count]th kept since launch: when it
/// was made, to the millisecond, and what made it.
String _storedName(AppBackup backup, int count) {
  final at = backup.createdAt;
  String two(int n) => n.toString().padLeft(2, '0');
  final stamp =
      '${at.year}${two(at.month)}${two(at.day)}-'
      '${two(at.hour)}${two(at.minute)}${two(at.second)}-'
      '${at.millisecond.toString().padLeft(3, '0')}-${_serial(count)}';
  return 'fluenough-backup-$stamp-${backup.kind.name}.${AppBackup.extension}';
}

/// [n] as a fixed-width number, so that names sort in the order made.
String _serial(int n) => n.toString().padLeft(6, '0');
