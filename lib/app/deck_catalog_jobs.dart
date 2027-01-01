part of 'deck_catalog.dart';

/// Parses deck files, keyed by path, into a [Catalog].
typedef CatalogParser = Future<Catalog> Function(Map<String, String> files);

/// [DeckCatalog.parseAll] in place, on the calling isolate.
Future<Catalog> parseInPlace(Map<String, String> files) async =>
    DeckCatalog.parseAll(files);

/// [DeckCatalog.parseAll] on an isolate of its own (#875): parsing every
/// downloaded deck's YAML takes seconds on a phone, which on the UI isolate
/// is the first screens frozen. The files are text and the catalog is plain
/// data, so both cross without copying the catalog back. Where an isolate
/// cannot run (the web) or the catalog cannot cross, it parses in place, so
/// the result is the same either way.
///
/// When it falls back, [onFallback] hears why, so that the log says the
/// parsing moved to the UI isolate (#1699); the fallback itself is kept.
Future<Catalog> parseInIsolate(
  Map<String, String> files, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await _parseOnIsolate(files);
  } catch (e, stack) {
    tellFallback(
      onFallback,
      'Parsing the decks on an isolate failed',
      e,
      stack,
    );
    return DeckCatalog.parseAll(files);
  }
}

// The closures sent to an isolate are made in functions of their own, with
// only the data they need in scope: a closure carries the whole context it is
// made in, and one made beside a log callback could not be sent (#1699).
Future<Catalog> _parseOnIsolate(Map<String, String> files) =>
    Isolate.run(() => DeckCatalog.parseAll(files));

Future<CatalogOutcome> _runOnIsolate(CatalogJob job) =>
    Isolate.run(() => runCatalogJob(job));

/// Tells [onFallback], if given, that [what] failed and the work moved to the
/// UI isolate. Never throws.
void tellFallback(
  void Function(String message)? onFallback,
  String what,
  Object error,
  StackTrace stack,
) {
  try {
    onFallback?.call(
      describeError('$what; it runs on the UI isolate', error, stack),
    );
  } on Object {
    // Telling the log must not stop the fallback.
  }
}

/// Where the catalog's snapshot (#875, ADR-0048) is kept between launches.
/// Native only: the web build has no store and parses as before.
abstract interface class SnapshotStore {
  /// The snapshot's text, or null if there is none.
  Future<String?> read();

  /// Replaces the snapshot, whole or not at all.
  Future<void> write(String text);
}

/// A [SnapshotStore] in memory. For tests.
class MemorySnapshotStore implements SnapshotStore {
  MemorySnapshotStore([this.text]);

  String? text;

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String text) async => this.text = text;
}

/// What a catalog load hands [runCatalogJob]: the files, their SHA-256s, and
/// the snapshot the last launch left, if any. Text only, so that it crosses
/// to an isolate as it is.
class CatalogJob {
  const CatalogJob({
    required this.files,
    required this.shas,
    required this.snapshot,
    required this.app,
    this.disk,
  });

  /// The deck files' text read already, by path.
  final Map<String, String> files;

  /// The files the job reads for itself, on its own isolate, so that their
  /// text is never on the UI isolate (ADR-0062); null for none.
  final DeckFiles? disk;

  /// The SHA-256 of the files the phone already knows by path, such as the
  /// downloads' manifest. A file it lacks is hashed by the job.
  final Map<String, String> shas;

  /// The stored snapshot's text, or null.
  final String? snapshot;

  /// The running app's version: a snapshot of another one is not used.
  final String app;
}

/// What [runCatalogJob] finds: the catalog, and the snapshot to store when
/// it differs from the one the job was given.
class CatalogOutcome {
  const CatalogOutcome(
    this.catalog,
    this.snapshot, {
    this.filesRead = 0,
    this.bytesRead = 0,
    this.hashed = 0,
    this.unreadable = const <String>[],
    this.reused = 0,
  });

  final Catalog catalog;

  /// How many files the job read itself, their bytes, how many it had to
  /// hash, those it could not read, and how many kept trees it reused.
  final int filesRead;
  final int bytesRead;
  final int hashed;
  final List<String> unreadable;
  final int reused;

  /// The text of a snapshot to write, or null when the stored one is still
  /// right (or none can be made).
  final String? snapshot;
}

/// Parses [job]'s files into a catalog, reading the YAML of only those the
/// snapshot cannot vouch for, and says what the next snapshot is.
///
/// A file's kept tree is used only if its SHA-256 matches. If a file that
/// used one then fails to parse, the whole job is parsed again from YAML, so
/// that the error names the line it is on. Pure: no storage, no Flutter.
CatalogOutcome runCatalogJob(CatalogJob job) {
  final unreadable = <String>[];
  final read = job.disk?.readAll(unreadable) ?? const <String, String>{};
  final files = read.isEmpty
      ? job.files
      : <String, String>{...job.files, ...read};
  var bytes = 0;
  for (final text in read.values) {
    bytes += text.length;
  }
  final outcome = parseWithSnapshot(
    files: files,
    knownShas: job.shas,
    snapshot: job.snapshot,
    app: job.app,
    parse: DeckCatalog.parseAll,
  );
  return CatalogOutcome(
    outcome.catalog,
    outcome.snapshot,
    filesRead: read.length,
    bytesRead: bytes,
    hashed: outcome.hashed,
    unreadable: unreadable,
    reused: outcome.reused,
  );
}

/// What [parseWithSnapshot] found.
class SnapshotParse {
  const SnapshotParse(
    this.catalog,
    this.snapshot,
    this.hashed,
    this.reused,
    this.shas, {
    this.files = 0,
    this.filesRead = 0,
    this.bytesRead = 0,
  });

  final Catalog catalog;

  /// The text of a snapshot to write, or null when the stored one is still
  /// right (or none can be made).
  final String? snapshot;

  /// How many files had no known SHA-256 and were hashed.
  final int hashed;

  /// How many files' kept trees were used in place of reading their YAML.
  final int reused;

  /// The SHA-256 of every file, as the phone knew it or as it was hashed.
  final Map<String, String> shas;

  /// How many files were parsed, from a kept tree or from their YAML.
  final int files;

  /// How many files were read from the disk it was given, and the length of
  /// their text.
  final int filesRead;
  final int bytesRead;
}

/// Parses [files] with [parse], reading the YAML of only those the
/// [snapshot] cannot vouch for, and says what the next snapshot is. A file
/// whose SHA-256 [knownShas] lacks is hashed. With [forceWrite] a snapshot is
/// returned even when the stored one lists the same files, as when it was
/// only a seed taken from another file. Pure but for the reads [disk] makes:
/// no storage, no Flutter.
///
/// [disk] holds files whose text is not read yet (Plan-Refactor, batch 4).
/// One of them is not read at all when the snapshot has its tree under the
/// SHA-256 that [knownShas] holds for it and the file is still there, with
/// the size [knownSizes] holds for it if it holds one: its parsers are given
/// the kept tree, found by the file's path, which is all they would have
/// read its text for. Every other one is read, and hashed if its SHA-256 is
/// not known, as before: a file with no known SHA-256 (a deck the learner
/// added, a private package), one whose SHA-256 is not the snapshot's (a
/// changed file), one the snapshot lacks, and one whose size is not the
/// known one. If the kept trees cannot be parsed, every file is read, and
/// all are parsed from their YAML. A file that cannot be read is left out
/// and its path is added to [unreadable].
SnapshotParse parseWithSnapshot({
  required Map<String, String> files,
  required Map<String, String> knownShas,
  required String? snapshot,
  required String app,
  required Catalog Function(Map<String, String> files) parse,
  bool forceWrite = false,
  DeckFiles? disk,
  Map<String, int> knownSizes = const <String, int>{},
  List<String>? unreadable,
}) {
  final failed = unreadable ?? <String>[];
  final stored = CatalogSnapshot.tryDecode(snapshot);
  // The text at hand, by path: what was given, then what the disk holds,
  // which replaces a given text of the same path when it can be read.
  final texts = <String, String>{...files};
  // The files of the disk that are not read: the snapshot vouches for each.
  final unread = <String>{};
  var filesRead = 0;
  var bytesRead = 0;
  void take(Map<String, String> read) {
    filesRead += read.length;
    for (final text in read.values) {
      bytesRead += text.length;
    }
    texts.addAll(read);
  }

  final order = <String>[...files.keys];
  if (disk != null) {
    final wanted = <String>[];
    for (final path in <String>{...disk.paths}) {
      if (!files.containsKey(path)) order.add(path);
      final known = knownShas[path];
      if (stored != null &&
          known != null &&
          stored.files[path]?.sha == known &&
          disk.holds(path, size: knownSizes[path])) {
        unread.add(path);
      } else {
        wanted.add(path);
      }
    }
    take(disk.readPaths(wanted, failed));
  }
  // The files there are, in the order they were given: those with a text,
  // and those left unread.
  List<String> present() => <String>[
    for (final path in order)
      if (unread.contains(path) || texts.containsKey(path)) path,
  ];
  var paths = present();
  var hashed = 0;
  final shas = <String, String>{};
  for (final path in paths) {
    final known = knownShas[path];
    if (known != null) {
      shas[path] = known;
      continue;
    }
    hashed++;
    shas[path] = sha256Hex(utf8.encode(texts[path]!));
  }
  final reusable = stored?.reusable(shas) ?? const <String, Object?>{};
  // A file whose tree is kept is parsed from the tree, found by its path:
  // its text, read or not, is not looked at.
  final kept = <String, Object?>{
    for (final path in reusable.keys) keptTreeText(path): reusable[path],
  };
  var scope = YamlTreeScope(kept);
  var used = reusable;
  Catalog? fromKept;
  // Whether a kept tree was found not to be one: the stored snapshot is
  // then written again, though it lists the same files.
  var damaged = false;
  if (kept.isNotEmpty) {
    try {
      final parsed = scope.run(
        () => parse(<String, String>{
          for (final path in paths)
            path: reusable.containsKey(path)
                ? keptTreeText(path)
                : texts[path]!,
        }),
      );
      if (!scope.damaged &&
          !parsed.broken.any((b) => reusable.containsKey(b.path))) {
        fromKept = parsed;
      }
    } on Object {
      fromKept = null;
    }
    damaged = scope.damaged;
  }
  final Catalog catalog;
  if (fromKept != null) {
    catalog = fromKept;
  } else {
    // The YAML is the truth: the files left unread are read now, and one
    // that cannot be read is left out, as it would have been.
    if (disk != null && unread.isNotEmpty) {
      take(disk.readPaths(unread.toList(), failed));
      unread.clear();
      paths = present();
      shas.removeWhere((path, _) => !texts.containsKey(path));
    }
    scope = YamlTreeScope(const <String, Object?>{});
    used = const <String, Object?>{};
    catalog = scope.run(
      () =>
          parse(<String, String>{for (final path in paths) path: texts[path]!}),
    );
  }
  SnapshotParse found(String? snapshot) => SnapshotParse(
    catalog,
    snapshot,
    hashed,
    used.length,
    shas,
    files: paths.length,
    filesRead: filesRead,
    bytesRead: bytesRead,
  );
  try {
    final brokenPaths = <String>{for (final b in catalog.broken) b.path};
    final next = <String, SnapshotFile>{};
    for (final path in paths) {
      if (brokenPaths.contains(path)) continue;
      final sha = shas[path];
      if (sha == null) continue;
      final Object? tree;
      if (used.containsKey(path)) {
        tree = used[path];
      } else {
        final text = texts[path];
        if (text == null) continue;
        final node = scope.parsed[withoutBom(text)] ?? scope.parsed[text];
        if (node == null) continue;
        tree = treeToJson(plainTree(node));
      }
      next[path] = SnapshotFile(sha: sha, tree: tree);
    }
    final snap = CatalogSnapshot(app: app, files: next);
    if (!forceWrite && !damaged && stored != null && stored.sameFilesAs(snap)) {
      return found(null);
    }
    return found(snap.encode());
  } on Object {
    return found(null);
  }
}

/// Runs a [CatalogJob] somewhere.
typedef CatalogJobRunner = Future<CatalogOutcome> Function(CatalogJob job);

/// [runCatalogJob] in place, on the calling isolate.
Future<CatalogOutcome> runJobInPlace(CatalogJob job) async =>
    runCatalogJob(job);

/// [runCatalogJob] on an isolate of its own, as [parseInIsolate] parses:
/// reading the snapshot's JSON is off the UI isolate too. In place where an
/// isolate cannot run.
Future<CatalogOutcome> runJobInIsolate(
  CatalogJob job, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await _runOnIsolate(job);
  } catch (e, stack) {
    tellFallback(
      onFallback,
      'Reading the decks on an isolate failed',
      e,
      stack,
    );
    return runCatalogJob(job);
  }
}

/// The snapshot a [DeckCatalog] keeps and reads (#875, ADR-0048).
class CatalogSnapshots {
  CatalogSnapshots({
    required this.store,
    required this.app,
    this.knownShas,
    this.runner = runJobInPlace,
  });

  final SnapshotStore store;

  /// The app's version (`AppInfo.version`).
  final String app;

  /// The SHA-256 of each file the phone already knows by path, such as the
  /// downloads' manifest. Files it lacks are hashed here.
  final Future<Map<String, String>> Function()? knownShas;

  final CatalogJobRunner runner;
}
