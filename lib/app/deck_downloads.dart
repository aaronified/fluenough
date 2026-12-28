import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/decks/deck_fetch.dart';
import '../core/decks/deck_index.dart';
import '../core/decks/language_resources.dart';
import '../core/decks/sha256.dart';
import '../core/decks/script_fonts.dart' show contentFontScripts;
import '../core/logs/log_entry.dart' show describeError;
import '../core/decks/shared_data.dart';
import '../core/languages/language_skills.dart' show englishCode;
import '../core/review/review_queue.dart';
import 'app_info.dart';
import 'app_log.dart';
import 'deck_catalog.dart';
import 'downloaded_decks.dart';
import 'fair_slots.dart';
import 'media_image_cache.dart';
import 'script_fonts.dart';
import 'startup_marks.dart';

/// A downloaded deck file to check: its path and bytes. Plain data, so that a
/// batch crosses to an isolate.
typedef DeckFileBytes = ({String path, Uint8List bytes});

/// What is wrong with a downloaded file: its path, why, and
/// whether it was not UTF-8 at all.
typedef DeckFileProblem = ({String path, String why, bool notUtf8});

/// Checks [files] in order, as [DeckCatalog.checkFile] reads a download
/// (UTF-8, then the whole parse of its `kind`), and returns the first
/// problem, or null when every file is good. Pure: it runs on any isolate.
DeckFileProblem? checkDeckBatch(List<DeckFileBytes> files) {
  for (final file in files) {
    final String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException {
      return (path: file.path, why: 'not UTF-8', notUtf8: true);
    }
    final problem = DeckCatalog.checkFile(file.path, text);
    if (problem != null) {
      return (path: file.path, why: problem, notUtf8: false);
    }
  }
  return null;
}

/// Checks a batch of downloaded files somewhere ([checkDeckBatch]).
typedef DeckBatchCheck = Future<DeckFileProblem?> Function(
  List<DeckFileBytes> files,
);

/// [checkDeckBatch] on the calling isolate: for tests.
Future<DeckFileProblem?> checkBatchInPlace(List<DeckFileBytes> files) async =>
    checkDeckBatch(files);

/// [checkDeckBatch] on an isolate of its own, so that parsing every file of a
/// download never holds the UI isolate (#1699). Where an isolate cannot run it
/// checks in place, with the same result.
Future<DeckFileProblem?> checkBatchInIsolate(
  List<DeckFileBytes> files, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await _checkOnIsolate(files);
  } catch (e, stack) {
    onFallback?.call(
      describeError(
        'Checking the download on an isolate failed; checking on the UI '
        'isolate',
        e,
        stack,
      ),
    );
    return checkDeckBatch(files);
  }
}

// The closures sent to an isolate are made in functions of their own, with
// only the data they need in scope: a closure carries the whole context it is
// made in, and one made in a function that also holds a log callback could
// not be sent.
Future<DeckFileProblem?> _checkOnIsolate(List<DeckFileBytes> files) =>
    Isolate.run(() => checkDeckBatch(files));

Future<String> _hashOnIsolate(Uint8List data) =>
    Isolate.run(() => sha256Hex(data));

/// How large a file is, in bytes, before its hash is worked out on an
/// isolate: under it the isolate costs more than the hash.
const int isolateHashBytes = 32 * 1024;

/// The SHA-256 of [bytes] on an isolate of its own when they are large, in
/// place otherwise or where no isolate can run.
Future<String> sha256InIsolate(
  List<int> bytes, {
  void Function(String message)? onFallback,
}) async {
  if (bytes.length < isolateHashBytes) return sha256Hex(bytes);
  try {
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    return await _hashOnIsolate(data);
  } catch (e, stack) {
    onFallback?.call(
      describeError(
        'Hashing the download on an isolate failed; hashing on the UI '
        'isolate',
        e,
        stack,
      ),
    );
    return sha256Hex(bytes);
  }
}

/// Why a language's decks could not be downloaded (ADR-0037).
enum DeckDownloadFailure {
  /// GitHub could not be reached, or the connection broke part-way.
  offline,

  /// GitHub refused for now: too many requests from this network.
  rateLimited,

  /// A file did not arrive as the index lists it: changed on GitHub since
  /// the index was read, missing, or damaged on the way.
  badFile,

  /// A file arrived whole but the app cannot read it: the decks on the
  /// phone are kept.
  invalid,

  /// The phone could not keep the files: it may be full.
  storage,

  /// The index is of a format this app is too old to read, or the language
  /// needs a newer app than this one (`min_app`, ADR-0052).
  appTooOld,

  /// GitHub no longer offers the language.
  notOffered,
}

/// Where the index is in loading.
enum IndexStatus { none, loading, ready, failed }

/// How far a language's download has got: files and bytes, of how many.
typedef DownloadProgress = ({int done, int total, int bytes, int totalBytes});

/// How much of a language is on the phone, for a learner who speaks some
/// languages, counting what is downloading (the language picker's bar,
/// #211): its decks and bytes, of how many, and the bytes of the first
/// [decksBeforeReady] decks, where it can be learned.
typedef LanguageDownload = ({
  int decks,
  int totalDecks,
  int bytes,
  int totalBytes,
  int readyBytes,
  bool ready,
});

/// What a language is, on this phone, beside what GitHub offers.
enum LanguageDownloadState {
  /// None of its files are on the phone.
  notOnPhone,

  /// Its files are downloading.
  downloading,

  /// Its last download failed: [DeckDownloads.failureOf] says why.
  failed,

  /// Its first decks are in and it can be learned, but the rest are not.
  partial,

  /// Every file is in, and an update is waiting.
  updateWaiting,

  /// Every file is in, as the last index read lists it.
  upToDate,

  /// On the phone, but GitHub no longer offers it: it is kept.
  notOffered,
}

/// What a course is downloaded for (ADR-0064,
/// wiki/Plan-Language-Selection.md, Downloads): [shown], the languages it is
/// shown through now, best first, each deck taking the first that has it,
/// empty before that is settled; [next], the same for the language it waits
/// to be shown in, empty when it waits for none; and [also], the languages
/// whose every layer of it is downloaded.
typedef CourseWants = ({
  List<String> shown,
  List<String> next,
  Set<String> also,
});

/// Checks [text], the file at [path], before it is used: null when the app
/// can read it, else what is wrong.
typedef DeckFileCheck = String? Function(String path, String text);

/// Downloads decks from GitHub and keeps them up to date (#210, ADR-0037).
///
/// - The **index**, `decks/index.json` on `main`, lists every language and
///   its files. The last one read is kept, so that the app knows its
///   languages offline.
/// - **A language** downloads its first [decksBeforeReady] decks on its
///   path, with its own files, and can then be learned
///   ([downloadFirst]); the rest follow ([downloadRest]).
/// - **Updates** are looked for at most once a day ([checkForUpdates]),
///   unless the learner turns that off ([checksAutomatically]). When decks
///   have changed the app asks; "Not now" leaves them waiting on Languages I'm
/// learning.
/// - **Cancelling** a language's download ([cancel]) keeps what is in and
///   stops the rest, which then waits on Languages I'm learning rather
///   than resuming at launch.
/// - **Only what is used** (ADR-0064): a course downloads what explains it
///   ([courseWants]), and a layer it no longer uses is deleted ([prune]).
/// - **Removing** a language deletes its files ([remove]). Progress is in
///   the review log, by card id, so it stays, and comes back with the
///   decks.
/// - **Fonts** (ADR-0042): a language's decks come with the fonts of the
///   scripts they are shown in, which phones often draw wrongly or lack.
///   They download first, with the same size and SHA-256 checks, and are
///   loaded for [fonts] to hand out. A font shared by several languages is
///   downloaded once, and removing a language deletes only the fonts no
///   language on the phone still lists.
///
/// Every file is checked against the index's SHA-256, then read as the app
/// reads it ([DeckCatalog.checkFile]), before it replaces one on the phone;
/// a batch with any file that fails is not used at all. A file that does
/// not match may have changed on `main` since the index was read, so the
/// index is read again once, and the download tried again with it. A file
/// GitHub no longer lists stays on the phone unless a new file takes its
/// place.
class DeckDownloads extends ChangeNotifier {
  DeckDownloads({
    required this.fetcher,
    required this.files,
    required this._clock,
    this._log,
    this.check = DeckCatalog.checkFile,
    ScriptFonts? scriptFonts,
    MediaImageCache? images,
    this.appVersion = AppInfo.version,
    this.reviewQueueTimeout = const Duration(seconds: 5),
    this.mismatchRetryDelays = const <Duration>[
      Duration(seconds: 1),
      Duration(seconds: 3),
    ],
    this.marks,
    this.batchCheck,
    this.hasher,
    this.deferFonts = false,
    this.otherFontsDelay,
    this.fontsOnDemand = false,
    this.parseOffUi = false,
  }) : fonts = scriptFonts ?? ScriptFonts(),
       images = images ?? MediaImageCache();

  /// How long after the last check an automatic one is due.
  static const Duration interval = Duration(days: 1);

  /// How many decks one write keeps, so that a download cut short keeps
  /// what came before it.
  static const int decksPerWrite = 10;

  /// How many recordings and images one write keeps.
  static const int mediaPerWrite = 50;

  /// How many files are downloaded at once, over every language: shared
  /// between the languages downloading in turn, so that a large one never
  /// holds them all while another waits.
  static const int maxConcurrentFetches = 6;

  static const String _indexNote = 'index.json';
  static const String _stateNote = 'state.json';
  static const String _queueNote = 'review-queue.json';
  static const String _queueAtNote = 'review-queue-at.txt';

  /// How long after the review queue was read an automatic read is due, and
  /// how long after one that failed.
  static const Duration reviewQueueInterval = Duration(days: 1);
  static const Duration reviewQueueRetry = Duration(hours: 1);

  /// How long the review queue's read is waited for: one try, with none of
  /// the fetcher's retry waits, and the kept copy is used after it.
  final Duration reviewQueueTimeout;

  /// The waits before each fresh refetch of a file that does not match the
  /// index: GitHub's cache may hold an older copy of the file or of the
  /// index for minutes, and the index is rewritten a little after a merge.
  /// Empty for no refetch.
  final List<Duration> mismatchRetryDelays;

  final DeckFetcher fetcher;
  final DownloadedDecks files;

  /// Start-up and update timing marks (#1699), or null (tests).
  final StartupMarks? marks;

  /// Checks the files of a download as a batch, off the UI isolate (the app
  /// gives [checkBatchInIsolate]). Null checks them one by one in place with
  /// [check], as tests do.
  final DeckBatchCheck? batchCheck;

  /// Works out a download's SHA-256 off the UI isolate (the app gives
  /// [sha256InIsolate]). Null hashes in place.
  final Future<String> Function(List<int> bytes)? hasher;

  /// Whether [open] leaves the fonts for [loadFontsInBackground], which the
  /// app calls after the first frame (#1699): reading and registering a font
  /// takes seconds with the big ones, and nothing before the first frame
  /// needs them. False loads them in [open], as before (tests).
  final bool deferFonts;

  /// Whether the deck index and the review queue, which are megabytes of
  /// JSON, are parsed on an isolate (#1699). The app says so; tests parse in
  /// place.
  final bool parseOffUi;

  Future<DeckIndex> _parseIndex(String text) => parseOffUi
      ? parseIndexInIsolate(
          text,
          appVersion: appVersion,
          onFallback: _log?.warning,
        )
      : Future<DeckIndex>.sync(
          () => DeckIndex.parse(text, appVersion: appVersion),
        );

  Future<ReviewQueue> _parseQueue(String text) => parseOffUi
      ? parseReviewQueueInIsolate(text, onFallback: _log?.warning)
      : Future<ReviewQueue>.sync(() => ReviewQueue.parse(text));

  /// With [deferFonts], how long after the first fonts the rest are loaded:
  /// the fonts of the languages the learner learns and the content fonts
  /// come first, the others (the language picker's scripts) after this
  /// wait. Null loads the rest at once after the first.
  final Duration? otherFontsDelay;

  /// With [deferFonts], whether only the content fonts and those of the
  /// languages in use load at launch, and every other font when its language
  /// is used ([loadFontsFor]), never in a pass of its own (the app says so).
  /// A Telugu learner's phone no longer reads and registers the Toki Pona
  /// font, 580 KB, in the launch window (device log, 0.13.1: 3.6 s). Without
  /// the index the first pass is the content fonts only; the learner's
  /// follow when the index is known. False loads the rest after
  /// [otherFontsDelay], as before (tests).
  final bool fontsOnDemand;

  /// The codes of the languages the learner learns, to load their fonts
  /// first. Set by `AppState`; null loads every font in one pass.
  Iterable<String> Function()? learningLanguages;

  /// What [language]'s course is downloaded for. Set by `AppState`; null
  /// takes the languages the learner speaks.
  CourseWants Function(String language)? courseWants;

  /// Whether a drill or lesson page is open: nothing is deleted while one
  /// is. Set by `AppState`; null says none is.
  bool Function()? lessonOpen;

  /// [language]'s [courseWants], once its course is settled.
  CourseWants? _courseOf(String language) {
    final wants = courseWants?.call(language);
    return wants == null || wants.shown.isEmpty ? null : wants;
  }

  /// The languages whose layers of [entry] download for a course not yet
  /// settled: those a learner who speaks [spoken] would learn it from, what
  /// [courseWants] keeps besides, and English, which fills in for a unit not
  /// written in them.
  List<String> _spokenNatives(IndexLanguage entry, List<String> spoken) {
    final listed = <String>{for (final n in entry.natives) n.code};
    final also = courseWants?.call(entry.code).also ?? const <String>{};
    return <String>{
      ...entry.nativesFor(spoken),
      for (final code in <String>[...also, englishCode])
        if (listed.contains(code)) code,
    }.toList();
  }

  /// The files of [entry] wanted on the phone, but for the hidden decks added
  /// ([_wantedFiles]): what its course is shown through, and with [next]
  /// what it waits for; before that is settled, [_spokenNatives].
  List<IndexFile> _wanted(
    IndexLanguage entry,
    List<String> spoken, {
    bool next = true,
  }) {
    final course = _courseOf(entry.code);
    if (course == null) return entry.filesFor(_spokenNatives(entry, spoken));
    return entry.filesForCourse(<List<String>>[
      course.shown,
      if (next && course.next.isNotEmpty) course.next,
    ], every: course.also);
  }

  /// The files that make [entry] ready to learn: its first decks as its
  /// course is shown, or before that is settled, in the languages spoken.
  List<IndexFile> _firstWanted(IndexLanguage entry, List<String> spoken) {
    final course = _courseOf(entry.code);
    return course == null
        ? entry.firstFiles(entry.nativesFor(spoken), count: decksBeforeReady)
        : entry.firstOf(
            entry.filesForCourse(<List<String>>[course.shown]),
            count: decksBeforeReady,
          );
  }

  List<IndexFile> _notOnPhone(List<IndexFile> listed) => <IndexFile>[
    for (final file in listed)
      if (!_onPhone.containsKey(file.path)) file,
  ];

  // Progress notifications are kept to one per [progressNotifyMs], however
  // many files arrive: the UI redraws the bar, not once per file.
  static const int progressNotifyMs = 100;
  final Stopwatch _progressClock = Stopwatch()..start();
  int _lastProgressNotify = -progressNotifyMs;

  void _notifyProgress() {
    final now = _progressClock.elapsedMilliseconds;
    if (now - _lastProgressNotify < progressNotifyMs) return;
    _lastProgressNotify = now;
    _notify();
  }

  /// Why the files last changed, for the log of the reload that follows.
  String changeCause = 'files downloaded';

  Future<T> _span<T>(
    String what,
    FutureOr<T> Function() body, {
    String isolate = 'main',
    Map<String, Object?> extra = const <String, Object?>{},
  }) {
    final m = marks;
    return m == null
        ? Future<T>.sync(body)
        : m.span(what, body, isolate: isolate, extra: extra);
  }

  // What an update spent on fetching and hashing, summed over its files, and
  // how many files and bytes it checked: one log line each when it ends.
  int _fetchMs = 0;
  int _shaMs = 0;
  int _fetchedFiles = 0;
  int _fetchedBytes = 0;

  void _recordUpdateTotals() {
    final m = marks;
    if (m == null) return;
    m
      ..record(
        'update: fetch',
        _fetchMs,
        extra: <String, Object?>{
          'files': _fetchedFiles,
          'bytes': _fetchedBytes,
        },
      )
      ..record(
        'update: sha',
        _shaMs,
        extra: <String, Object?>{'files': _fetchedFiles},
      );
    _fetchMs = 0;
    _shaMs = 0;
    _fetchedFiles = 0;
    _fetchedBytes = 0;
  }

  final DeckFileCheck check;

  /// This app's version: a language or deck whose `min_app` is newer is not
  /// downloaded, and the app says it needs updating (ADR-0052).
  final String appVersion;

  /// The script fonts loaded from what is on the phone (ADR-0042).
  final ScriptFonts fonts;
  final DateTime Function() _clock;
  final AppLog? _log;

  /// Whether a course's download brings the font of [script] (#611): true
  /// once the learner answered the font check "No, it shows boxes". Null
  /// brings every font, as before the check. A font already on the phone is
  /// kept up to date whatever it says.
  bool Function(String script)? wantsFont;

  /// Whether the font of [script] on the phone is drawn with: false after
  /// the learner said the phone's own font draws it. Null draws with every
  /// font on the phone.
  bool Function(String script)? usesFont;

  /// Called once files on the phone have changed, so that the catalog is
  /// read again. Set by `AppState`.
  Future<void> Function()? onFilesChanged;

  /// Called after [onFilesChanged], once for each language whose files
  /// changed (a download, an update, a removal), with its code, or with null
  /// for a change that belongs to no one language (the shared files). The
  /// catalog makes that language's unit and summary again (ADR-0062).
  Future<void> Function(String? language)? onLanguageChanged;

  /// Called, instead of [onFilesChanged], when only deck-owned files (the
  /// shared ones: creators, recommendations, themes, sections) changed, with
  /// their paths, so that the catalog can patch them in place of a full read
  /// (#1699). Set by `AppState`; without it [onFilesChanged] is called.
  Future<void> Function(Set<String> paths)? onSharedChanged;

  DeckIndex? _index;
  IndexStatus _indexStatus = IndexStatus.none;
  DeckDownloadFailure? _indexFailure;
  Map<String, IndexFile> _onPhone = const <String, IndexFile>{};
  Map<String, IndexFont> _fontsOnPhone = const <String, IndexFont>{};
  final Set<String> _fontsFetching = <String>{};
  final Map<String, List<String>> _fontScripts = <String, List<String>>{};
  DateTime? _checkedAt;
  String? _declined;
  bool _autoCheck = true;
  bool _reviewer = false;
  List<String>? _spoken;
  Set<String> _complete = <String>{};
  Set<String> _paused = <String>{};

  /// The [_wantsKey] each finished language was last seen with, by code.
  Map<String, String> _wants = <String, String>{};

  /// The finished languages unmarked because they want a file not here.
  final Set<String> _unfinished = <String>{};
  final Set<String> _stopping = <String>{};
  final Map<String, Set<String>> _fetched = <String, Set<String>>{};
  final Map<String, DownloadProgress> _progress = <String, DownloadProgress>{};
  final Map<String, DeckDownloadFailure> _failures =
      <String, DeckDownloadFailure>{};
  final Map<String, Future<DeckDownloadFailure?>> _jobs =
      <String, Future<DeckDownloadFailure?>>{};
  Map<String, LanguageChanges> _updates = const <String, LanguageChanges>{};
  bool _asked = false;
  bool _updating = false;
  Future<void> _lock = Future<void>.value();
  late final FairSlots _slots = FairSlots(maxConcurrentFetches);
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Resources

  final Map<String, ({String sha256, List<LanguageResource> found})>
  _resources = <String, ({String sha256, List<LanguageResource> found})>{};
  final Map<String, Future<List<LanguageResource>>> _resourceJobs =
      <String, Future<List<LanguageResource>>>{};

  /// Where else to learn [language] (#832): the suggestions of its resources
  /// file, at most three, or none when the index lists no file, the file
  /// cannot be had, or it is not whole. The file is not a deck: it is
  /// fetched when first wanted, checked against the index's hash, kept as
  /// a note, and read from there until the index lists another. Never
  /// throws, and never waits on anything but its one small file.
  Future<List<LanguageResource>> resourcesFor(String language) {
    final listed = _index?.language(language)?.resources;
    if (listed == null || listed.isEmpty) {
      return Future<List<LanguageResource>>.value(const <LanguageResource>[]);
    }
    final file = listed.first;
    final known = _resources[language];
    if (known != null && known.sha256 == file.sha256) {
      return Future<List<LanguageResource>>.value(known.found);
    }
    return _resourceJobs[language] ??= _readResources(language, file)
        .whenComplete(() {
          // A block, not an arrow: `remove` returns this very future, which
          // `whenComplete` would then wait on for ever.
          _resourceJobs.remove(language);
        });
  }

  Future<List<LanguageResource>> _readResources(
    String language,
    IndexFile file,
  ) async {
    final note = 'resources-$language.yaml';
    try {
      var text = await files.readNote(note);
      if (text == null || sha256Hex(utf8.encode(text)) != file.sha256) {
        final fetched = await _fetchChecked(file);
        final bytes = fetched.bytes;
        if (bytes == null) return const <LanguageResource>[];
        text = utf8.decode(bytes);
        await files.writeNote(note, text);
      }
      final found = parseLanguageResources(text);
      _resources[language] = (sha256: file.sha256, found: found);
      return found;
    } on Object catch (e) {
      _log?.warning('Resources of $language could not be read: $e');
      return const <LanguageResource>[];
    }
  }

  // ---------------------------------------------------------------------------
  // Deck-owned data (owner, 2026-11-11)

  /// The deck-owned files on the phone, by path (`decks/themes.yaml`): each
  /// was downloaded, matched the index's hash and passed [checkSharedText]
  /// before it was kept, and is checked again when read from the phone.
  final Map<String, String> _shared = <String, String>{};

  /// The text of each deck-owned file on the phone. A file not here is
  /// read from the app's own bundled copy, which is also what an offline
  /// first start and an old app use.
  Map<String, String> get sharedTexts =>
      Map<String, String>.unmodifiable(_shared);

  /// Reads the deck-owned files kept on the phone. A kept file this app
  /// cannot read, as after an update that changed what it reads, is left
  /// out and logged: the bundled copy is used. Never throws, never reaches
  /// the network.
  Future<void> _openShared() async {
    // The fixed paths, and the per-language files (creators, recommendations)
    // the index kept on the phone lists: a file is only kept when the index
    // listed it, so the kept index names every one there can be.
    final paths = <String>{
      ...sharedKinds.keys,
      for (final file in _index?.shared ?? const <SharedFile>[]) file.path,
    };
    for (final path in paths) {
      try {
        final text = await files.readNote(sharedNoteName(path));
        if (text == null) continue;
        final problem = checkSharedText(path, text);
        if (problem != null) {
          _log?.warning(
            'Deck-owned file kept on the phone is not used, the bundled copy '
            'is: $problem',
          );
          continue;
        }
        _shared[path] = text;
      } on Object catch (e) {
        _log?.warning('Deck-owned file $path could not be read: $e');
      }
    }
  }

  /// Brings the deck-owned files up to the index just read: each one the
  /// index lists, that this app can read, whose hash is not the one on the
  /// phone, is downloaded, checked against its size and hash, read as the
  /// app reads it, and only then kept. A file that fails any step is left
  /// out and logged; what was on the phone stays, and so does the bundled
  /// copy. Calls [onFilesChanged] when a file changed. Never throws.
  Future<void> _refreshShared() async {
    final index = _index;
    if (index == null) return;
    final changedPaths = <String>{};
    try {
      for (final file in index.shared) {
        try {
          final why = file.unusableReason;
          if (why != null) {
            _log?.warning('Deck-owned file not downloaded: $why');
            continue;
          }
          final kept = _shared[file.path];
          if (kept != null && sha256Hex(utf8.encode(kept)) == file.sha256) {
            continue;
          }
          final fetched = await _fetchChecked(
            IndexFile(path: file.path, size: file.size, sha256: file.sha256),
          );
          final bytes = fetched.bytes;
          if (bytes == null) continue;
          final text = utf8.decode(bytes);
          final problem = checkSharedText(file.path, text);
          if (problem != null) {
            _log?.warning(
              'Deck-owned file ${file.path} downloaded but not used: $problem',
            );
            continue;
          }
          await files.writeNote(sharedNoteName(file.path), text);
          _shared[file.path] = text;
          changedPaths.add(file.path);
          _log?.event('Deck-owned file updated: ${file.path}');
        } on Object catch (e) {
          _log?.warning('Deck-owned file ${file.path} failed: $e');
        }
      }
    } on Object catch (e) {
      _log?.warning('Deck-owned files failed: $e');
    }
    if (changedPaths.isNotEmpty) {
      // One call for every file the index changed, never one per file.
      try {
        final patch = onSharedChanged;
        if (patch != null && !_disposed) {
          changeCause = 'shared-file';
          await patch(changedPaths);
        } else {
          await _filesChanged('shared-file');
        }
      } on Object catch (e) {
        _log?.warning('Deck-owned files: the catalog could not be read: $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // The index

  /// The last index read, or null if none ever was.
  DeckIndex? get index => _index;

  IndexStatus get indexStatus => _indexStatus;

  /// Why the index could not be read, when [indexStatus] is failed.
  DeckDownloadFailure? get indexFailure => _indexFailure;

  /// When the last check reached GitHub.
  DateTime? get checkedAt => _checkedAt;

  ReviewQueue _reviewQueue = ReviewQueue.empty;

  /// The deck builders' questions for reviewers, as last read (2026-11-06):
  /// empty until [refreshReviewQueue] has reached GitHub once.
  ReviewQueue get reviewQueue => _reviewQueue;

  DateTime? _queueRead;
  DateTime? _queueFailed;

  /// Reads the review queue, `decks/review-queue.json`, from GitHub and
  /// keeps it. Best effort and cheap: with "Check for deck updates
  /// automatically" off nothing is asked unless [manual] (the learner's own
  /// "Check for deck updates", which reads it too for a reviewer); it is
  /// asked at most once a day, an hour after a failure; and it is tried once,
  /// not waiting through the fetcher's retries, so offline the copy kept is
  /// used. Returns whether it was read.
  Future<bool> refreshReviewQueue({bool manual = false}) async {
    final now = _clock();
    if (!manual) {
      if (!_autoCheck) return false;
      final read = _queueRead;
      if (read != null && now.difference(read) < reviewQueueInterval) {
        return false;
      }
      final failed = _queueFailed;
      if (failed != null && now.difference(failed) < reviewQueueRetry) {
        return false;
      }
    }
    try {
      final fetched = await fetcher
          .fetch('decks/review-queue.json')
          .timeout(reviewQueueTimeout);
      final bytes = fetched.bytes;
      if (bytes == null) {
        _queueFailed = now;
        return false;
      }
      final text = utf8.decode(bytes);
      _reviewQueue = await _parseQueue(text);
      _queueRead = now;
      _queueFailed = null;
      await files.writeNote(_queueNote, text);
      await files.writeNote(_queueAtNote, now.toIso8601String());
      _notify();
      return true;
    } on Object catch (e) {
      _queueFailed = now;
      _log?.warning('Deck downloads: could not read the review queue: $e');
      return false;
    }
  }

  /// Reads what is on the phone: the files, the last index and the state
  /// kept beside them. Deletes what a download cut short left. Never
  /// touches the network.
  Future<void> open() async {
    try {
      await _span('downloads: clean', files.clean);
      _onPhone = await _span('downloads: manifest', files.manifest);
      _fontsOnPhone = await _span(
        'downloads: font manifest',
        files.fontManifest,
      );
      final text = await files.readNote(_indexNote);
      if (text != null) {
        final index = await _span(
          'downloads: index parse',
          () => _parseIndex(text),
          isolate: parseOffUi ? 'worker' : 'main',
          extra: <String, Object?>{'bytes': text.length},
        );
        _index = index;
        _indexStatus = IndexStatus.ready;
        unawaited(_pruneImages(index));
        for (final problem in index.problems) {
          _log?.warning('Deck index kept on the phone: $problem');
        }
      }
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not read what is kept: $e');
    }
    await _span('downloads: shared', _openShared);
    try {
      final queue = await files.readNote(_queueNote);
      if (queue != null) {
        _reviewQueue = await _span(
          'downloads: review queue',
          () => _parseQueue(queue),
          isolate: parseOffUi ? 'worker' : 'main',
          extra: <String, Object?>{'bytes': queue.length},
        );
      }
      final at = await files.readNote(_queueAtNote);
      _queueRead = at == null ? null : DateTime.tryParse(at);
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not read the review queue: $e');
    }
    try {
      final state = await files.readNote(_stateNote);
      if (state != null) {
        final json = jsonDecode(state);
        if (json is Map) {
          final checked = json['checked'];
          _checkedAt = checked is String ? DateTime.tryParse(checked) : null;
          final declined = json['declined'];
          _declined = declined is String ? declined : null;
          _autoCheck = json['auto'] != false;
          _complete = <String>{
            if (json['complete'] case final List<Object?> codes)
              for (final code in codes)
                if (code is String) code,
          };
          _paused = <String>{
            if (json['paused'] case final List<Object?> codes)
              for (final code in codes)
                if (code is String) code,
          };
          _wants = <String, String>{
            if (json['wants'] case final Map<Object?, Object?> wants)
              for (final MapEntry(:key, :value) in wants.entries)
                if (key is String && value is String) key: value,
          };
        }
      }
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not read their state: $e');
    }
    if (!deferFonts) await _span('downloads: fonts', _loadFonts);
    _notify();
  }

  /// Loads the fonts on the phone for the learner's languages and the
  /// content fonts, then the others after [otherFontsDelay], off the first
  /// frame's path (#1699). Called once, after the first frame, by the app.
  /// Does nothing without [deferFonts], whose fonts [open] loaded. Never
  /// throws: a font that fails is logged and its script keeps the phone's
  /// font.
  Future<void> loadFontsInBackground() async {
    if (!deferFonts || _disposed) return;
    try {
      final first = _firstFontScripts();
      await _serialFonts(
        () => _span(
          'fonts: learner and content',
          () => _loadFonts(onlyScripts: first),
          extra: <String, Object?>{
            'scripts': first?.length ?? 'all',
            'indexKnown': _index != null,
          },
        ),
      );
      if (fontsOnDemand) return;
      final delay = otherFontsDelay;
      if (delay != null) {
        await Future<void>.delayed(delay);
        if (_disposed) return;
      }
      await _serialFonts(() => _span('fonts: the others', _loadFonts));
    } on Object catch (e, st) {
      _log?.error(
        describeError('Deck downloads: loading fonts in background', e, st),
      );
    }
  }

  /// The scripts of the fonts loaded first: the content fonts and those of
  /// the languages the learner learns, as the index lists them; null (every
  /// font) when that cannot be told yet.
  Set<String>? _firstFontScripts() {
    final index = _index;
    final learning = learningLanguages;
    if (index == null || learning == null) {
      return fontsOnDemand ? contentFontScripts.toSet() : null;
    }
    return _scriptsOf(index, learning());
  }

  Set<String> _scriptsOf(DeckIndex index, Iterable<String> languages) =>
      <String>{
        ...contentFontScripts,
        for (final code in languages)
          for (final font in index.language(code)?.fonts ?? const <IndexFont>[])
            font.script,
      };

  Future<void> _fontsChain = Future<void>.value();

  /// Runs [job] after the font loads before it: two passes never register a
  /// font twice.
  Future<void> _serialFonts(Future<void> Function() job) {
    final next = _fontsChain.then((_) => job());
    _fontsChain = next.then((_) {}, onError: (Object _) {});
    return next;
  }

  /// Loads the fonts on the phone of [languages], when they are not loaded
  /// yet: what a language needs once it is in use (it was selected, or the
  /// index became known). Does nothing without [fontsOnDemand] or the index,
  /// or when they are all loaded. Never throws.
  Future<void> loadFontsFor(Iterable<String> languages) async {
    if (!deferFonts || !fontsOnDemand || _disposed) return;
    try {
      final index = _index;
      if (index == null) return;
      final scripts = _scriptsOf(index, languages);
      final waiting = _fontsOnPhone.values.any(
        (font) =>
            scripts.contains(font.script) &&
            !fonts.isLoaded(font) &&
            (usesFont == null || usesFont!(font.script)),
      );
      if (!waiting) return;
      await _serialFonts(
        () => _span(
          'fonts: for ${languages.join(', ')}',
          () => _loadFonts(onlyScripts: scripts),
        ),
      );
    } on Object catch (e, st) {
      _log?.error(describeError('Deck downloads: loading fonts of', e, st));
    }
  }

  /// Loads the fonts on the phone that are not loaded yet, so that text in
  /// their scripts is drawn in them (ADR-0042); with [onlyScripts], only those
  /// scripts'. A font that cannot be read leaves its script in the phone's
  /// own font. A file two scripts share (the Japanese font is kept for both
  /// of its scripts) is read once. The font list notifies once per five
  /// fonts and at the end, not once per font, so that the app is not
  /// redrawn for each.
  Future<void> _loadFonts({Set<String>? onlyScripts}) async {
    final read = <String, Uint8List?>{};
    var sinceNotified = 0;
    for (final font in _fontsOnPhone.values.toList()) {
      if (_disposed) break;
      if (fonts.isLoaded(font)) continue;
      if (onlyScripts != null && !onlyScripts.contains(font.script)) continue;
      if (usesFont != null && !usesFont!(font.script)) continue;
      try {
        final watch = Stopwatch()..start();
        final cached = read.containsKey(font.sha256);
        final Uint8List? bytes;
        if (cached) {
          bytes = read[font.sha256];
        } else {
          bytes = await files.readFont(font.path);
          read[font.sha256] = bytes;
        }
        final readMs = watch.elapsedMilliseconds;
        if (bytes != null && !await fonts.load(font, bytes, notify: false)) {
          _log?.warning('Deck downloads: could not load ${font.path}');
        }
        marks?.record(
          'font ${font.path}',
          watch.elapsedMilliseconds,
          extra: <String, Object?>{
            'bytes': bytes?.length,
            'readMs': readMs,
            'fileShared': cached,
          },
        );
        if (++sinceNotified >= 5) {
          sinceNotified = 0;
          fonts.notifyLoaded();
        }
        // Between fonts the UI isolate gets its frames back.
        if (deferFonts) await Future<void>.delayed(Duration.zero);
      } on Object catch (e) {
        _log?.warning('Deck downloads: could not read ${font.path}: $e');
      }
    }
    fonts.notifyLoaded();
  }

  /// Reads the index from GitHub again, and keeps it. Returns whether it
  /// was read; [indexFailure] says why not.
  ///
  /// With [fresh], a copy of the index in a cache is bypassed: set once a
  /// file has not matched the index.
  Future<bool> refreshIndex({bool fresh = false}) async {
    _indexStatus = IndexStatus.loading;
    _indexFailure = null;
    _notify();
    final fetched = await fetcher.fetch('decks/index.json', fresh: fresh);
    final bytes = fetched.bytes;
    if (bytes == null) {
      return _indexFailed(_failureOf(fetched.failure!), 'not downloaded');
    }
    final String text;
    final DeckIndex index;
    try {
      text = utf8.decode(bytes);
      index = await _parseIndex(text);
    } on IndexTooNewException catch (e) {
      return _indexFailed(DeckDownloadFailure.appTooOld, '$e');
    } on FormatException catch (e) {
      return _indexFailed(DeckDownloadFailure.badFile, e.message);
    }
    _index = index;
    _indexStatus = IndexStatus.ready;
    unawaited(_pruneImages(index));
    _checkedAt = _clock();
    try {
      await files.writeNote(_indexNote, text);
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not keep the index: $e');
    }
    await _saveState();
    _log?.event('Deck index read: ${index.languages.length} languages');
    for (final problem in index.problems) {
      _log?.warning('Deck index: $problem');
    }
    _notify();
    await _span('refreshShared', _refreshShared);
    return true;
  }

  bool _indexFailed(DeckDownloadFailure failure, String why) {
    // An index read before stays in use: only its status says it is old.
    _indexStatus = IndexStatus.failed;
    _indexFailure = failure;
    _log?.warning('Deck index failed (${failure.name}): $why');
    _notify();
    return false;
  }

  /// Makes sure an index is known: the one kept, or one read now.
  Future<bool> ensureIndex() async => _index != null || await refreshIndex();

  /// Runs [attempt], [language]'s download or update. When a file did not
  /// match the index, it may have changed on `main` since the index was
  /// read: the index is read again, the updates waiting worked out again
  /// from it, and [attempt] run once more. Returns why it failed, if it did.
  Future<DeckDownloadFailure?> _againIfStale(
    String language,
    Future<DeckDownloadFailure?> Function() attempt,
  ) async {
    final failure = await attempt();
    if (failure != DeckDownloadFailure.badFile) return failure;
    _log?.event('Deck files did not match the index: reading it again');
    if (!await refreshIndex(fresh: true)) {
      return _failed(language, _indexFailure ?? DeckDownloadFailure.badFile);
    }
    if (_spoken case final spoken?) _findUpdates(spoken);
    _failures.remove(language);
    return attempt();
  }

  // ---------------------------------------------------------------------------
  // What is on the phone

  /// Every language with a file on the phone.
  Set<String> get languagesOnPhone => <String>{
    for (final file in _onPhone.values) file.language,
  };

  /// The deck files downloaded to the phone, as the index listed them.
  Iterable<IndexFile> get filesOnPhone => _onPhone.values;

  /// The bytes [language]'s files take on the phone.
  int sizeOnPhone(String language) => _onPhone.values
      .where((f) => f.language == language)
      .fold(0, (sum, f) => sum + f.size);

  /// Whether [language] can be learned by someone who speaks [spoken]: its
  /// first decks and its own files are on the phone. Without an index, as
  /// offline with none kept, whether any deck of it is.
  bool isReady(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) {
      return _onPhone.values.any(
        (f) => f.language == language && !f.isLanguageFile && !f.isMedia,
      );
    }
    if (entry.appTooOld) return false;
    return _notOnPhone(_firstWanted(entry, spoken)).isEmpty;
  }

  /// Whether any deck of [language] is on the phone, whatever else is
  /// missing: whether it can be studied at all, offline.
  bool hasDecks(String language) => _onPhone.values.any(
    (f) => f.language == language && !f.isLanguageFile && !f.isMedia,
  );

  /// The files of [language] a learner who speaks [spoken] has yet to
  /// download, as the index lists them.
  List<IndexFile> missing(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return const <IndexFile>[];
    return _notOnPhone(_wanted(entry, spoken));
  }

  /// [missing] of the course as it is shown now, without the language it
  /// waits for: what the course on screen lacks.
  List<IndexFile> missingShown(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return const <IndexFile>[];
    return _notOnPhone(_wanted(entry, spoken, next: false));
  }

  /// The files of [language]'s course taken through [chain] alone that are
  /// not on the phone.
  List<IndexFile> missingIn(String language, List<String> chain) {
    final entry = _index?.language(language);
    if (entry == null) return const <IndexFile>[];
    return _notOnPhone(entry.filesForCourse(<List<String>>[chain]));
  }

  /// The bytes still to download to review [language]'s course in [native]:
  /// what the course wants, with every layer of that one.
  int bytesToReview(String language, String native, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return 0;
    final wanted = <String, IndexFile>{
      for (final file in <IndexFile>[
        ..._wanted(entry, spoken),
        ...entry.filesForCourse(<List<String>>[
          <String>[native],
        ]),
      ])
        file.path: file,
    };
    return _notOnPhone(wanted.values.toList()).fold(0, (s, f) => s + f.size);
  }

  /// Whether every file of the language [language]'s course waits for is on
  /// the phone; false while it waits for none, or with no index listing it.
  bool hasNext(String language) {
    final next = courseWants?.call(language).next ?? const <String>[];
    return next.isNotEmpty &&
        _index?.language(language) != null &&
        missingIn(language, next).isEmpty;
  }

  /// Whether some files of [language] cannot be downloaded until the app
  /// is updated: they are of a newer schema than it reads, or need a newer
  /// app than this one (`min_app`, ADR-0052).
  bool needsNewerApp(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return false;
    final natives = _courseOf(language)?.shown ?? entry.nativesFor(spoken);
    return entry.appTooOld || entry.unreadable(natives).isNotEmpty;
  }

  /// How many decks, over every language the index lists, wait for an app
  /// update: new decks whose `min_app` is newer than this app, which are
  /// not downloaded (ADR-0052). A deck is counted once, its core and
  /// layers together; one already on the phone is not counted.
  int decksNeedingApp(List<String> spoken) {
    final waiting = <String>{};
    for (final entry in _index?.languages ?? const <IndexLanguage>[]) {
      final natives = _courseOf(entry.code)?.shown ?? entry.nativesFor(spoken);
      for (final file in entry.needingNewerApp(natives)) {
        final deck = file.deck;
        if (deck != null && !_onPhone.containsKey(file.path)) {
          waiting.add('${entry.code}/$deck');
        }
      }
    }
    return waiting.length;
  }

  /// How [language] stands on this phone.
  LanguageDownloadState stateOf(String language, List<String> spoken) {
    if (_progress.containsKey(language)) {
      return LanguageDownloadState.downloading;
    }
    if (_failures.containsKey(language)) return LanguageDownloadState.failed;
    if (!languagesOnPhone.contains(language)) {
      return LanguageDownloadState.notOnPhone;
    }
    final index = _index;
    if (index != null && index.language(language) == null) {
      return LanguageDownloadState.notOffered;
    }
    if (_updates.containsKey(language)) {
      return LanguageDownloadState.updateWaiting;
    }
    if (missing(language, spoken).isNotEmpty) {
      return LanguageDownloadState.partial;
    }
    return LanguageDownloadState.upToDate;
  }

  /// How far [language]'s download has got, while it downloads.
  DownloadProgress? progressOf(String language) => _progress[language];

  /// The script of a font [language]'s download is still fetching, or null
  /// when it fetches none: the downloads then say the font is coming too
  /// (ADR-0042).
  String? fontDownloading(String language) {
    final scripts = _fontScripts[language];
    return scripts == null || scripts.isEmpty ? null : scripts.first;
  }

  /// The fonts of [entry] not on the phone, or changed since.
  List<IndexFont> _fontsToFetch(IndexLanguage entry) => <IndexFont>[
    for (final font in entry.fonts)
      if (_fontsOnPhone[font.path]?.sha256 != font.sha256 &&
          (wantsFont == null ||
              wantsFont!(font.script) ||
              _fontsOnPhone.containsKey(font.path)))
        font,
  ];

  /// The size of the fonts a download of [language] would bring, for a
  /// size said before it (ADR-0042).
  int fontBytesToFetch(String language) {
    final entry = _index?.language(language);
    if (entry == null) return 0;
    return _fontsToFetch(entry).fold(0, (sum, font) => sum + font.size);
  }

  /// The font of [script] the index offers, or null.
  IndexFont? fontOffered(String script) {
    for (final language in _index?.languages ?? const <IndexLanguage>[]) {
      for (final font in language.fonts) {
        if (font.script == script) return font;
      }
    }
    return null;
  }

  /// Whether the font of [script] is on the phone.
  bool hasFont(String script) =>
      _fontsOnPhone.values.any((font) => font.script == script);

  /// Whether the font of [script] is downloading on its own ([downloadFont]).
  bool isFontDownloading(String script) => _fontsFetching.contains(script);

  /// Downloads the font of [script] alone, as the learner asked in the font
  /// check (#611), checks it as every font is, and loads it. Null once it
  /// is on the phone, else why not.
  Future<DeckDownloadFailure?> downloadFont(String script) async {
    if (_fontsFetching.contains(script)) return null;
    _fontsFetching.add(script);
    _notify();
    final key = 'font:$script';
    try {
      if (!await ensureIndex()) return _indexFailure;
      final font = fontOffered(script);
      if (font == null) return DeckDownloadFailure.notOffered;
      final failure = await _downloadFonts(key, <IndexFont>[font], (_) {});
      // One already on the phone, from a course, is loaded at once.
      if (failure == null) await _loadFonts();
      return failure;
    } finally {
      _failures.remove(key);
      _fontsFetching.remove(script);
      _notify();
    }
  }

  /// Deletes the downloaded font of [script], when the learner asks to
  /// (#611). It stays drawn with the phone's own font; a course that needs
  /// it downloads it again only if the learner says so.
  Future<void> removeFont(String script) async {
    final paths = <String>[
      for (final font in _fontsOnPhone.values)
        if (font.script == script) font.path,
    ];
    fonts.unload(script);
    if (paths.isEmpty) return;
    try {
      // Under the write lock, as every change to the phone's files is.
      await _writing(() async {
        await files.removeFonts(paths);
        _fontsOnPhone = await files.fontManifest();
      });
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not remove fonts: $e');
    }
    _notify();
  }

  /// How much of [language] a learner who speaks [spoken] has on the phone,
  /// with what has arrived of a download under way: its decks (a deck
  /// counts once all its files are in) and bytes, of all it has for them,
  /// and where the first [decksBeforeReady] decks end. Null without an
  /// index that lists it.
  LanguageDownload? languageDownload(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return null;
    final wanted = _wanted(entry, spoken);
    final fetched = _fetched[language] ?? const <String>{};
    bool isIn(IndexFile f) =>
        _onPhone.containsKey(f.path) || fetched.contains(f.path);
    final byDeck = <String, List<IndexFile>>{};
    for (final file in wanted) {
      if (file.deck case final deck?) {
        (byDeck[deck] ??= <IndexFile>[]).add(file);
      }
    }
    // A deck counts once a learner can open it: a core alone teaches nobody.
    final teaching = byDeck.values.where((files) => files.any((f) => !f.core));
    return (
      decks: teaching.where((files) => files.every(isIn)).length,
      totalDecks: teaching.length,
      bytes: wanted.where(isIn).fold(0, (sum, f) => sum + f.size),
      totalBytes: wanted.fold(0, (sum, f) => sum + f.size),
      readyBytes: _firstWanted(entry, spoken).fold(0, (sum, f) => sum + f.size),
      ready: isReady(language, spoken),
    );
  }

  /// Whether [language]'s download was cancelled: the rest waits on
  /// Languages I'm learning, and is not resumed at launch.
  bool isPaused(String language) => _paused.contains(language);

  /// Whether [language]'s download was finished once: what it lacks now is an
  /// update, offered as one, not a download cut short.
  bool isFinished(String language) => _complete.contains(language);

  /// Why [language]'s last download failed, until it is tried again.
  DeckDownloadFailure? failureOf(String language) => _failures[language];

  bool isDownloading(String language) => _progress.containsKey(language);

  /// Whether [language] has a job under way or waiting, from the moment it
  /// is asked for: [isDownloading] only once the index is read and its
  /// files are known. What [cancel] needs to stop.
  bool hasJob(String language) =>
      _jobs.containsKey(language) || _progress.containsKey(language);

  // ---------------------------------------------------------------------------
  // Downloading a language

  /// Stops [language]'s download, keeping what is in: each deck whose
  /// files have all arrived, and the language's own files. The rest waits
  /// on Languages I'm learning ([downloadRest]), and is not resumed at
  /// launch ([isPaused]).
  Future<void> cancel(String language) async {
    _paused.add(language);
    if (_jobs.containsKey(language)) _stopping.add(language);
    _failures.remove(language);
    _log?.event('Deck download cancelled: $language');
    _notify();
    await _saveState();
  }

  /// Lets [language] download again after [cancel], when the learner asks.
  void _unpause(String language) {
    _stopping.remove(language);
    if (_paused.remove(language)) unawaited(_saveState());
  }

  /// Downloads what [language] needs before it can be learned by someone
  /// who speaks [spoken] ([isReady]). Reads the index first if none is
  /// kept. Returns null once it is ready, else why not.
  Future<DeckDownloadFailure?> downloadFirst(
    String language,
    List<String> spoken,
  ) {
    _unpause(language);
    return _first(language, spoken);
  }

  Future<DeckDownloadFailure?> _first(String language, List<String> spoken) =>
      _job(
        language,
        () => _againIfStale(language, () async {
          if (!await ensureIndex()) return _indexFailure;
          final entry = _index!.language(language);
          if (entry == null) return DeckDownloadFailure.notOffered;
          if (entry.appTooOld) return DeckDownloadFailure.appTooOld;
          return _fetchAndKeep(
            language,
            _firstWanted(entry, spoken),
            groups: false,
            fonts: _fontsToFetch(entry),
          );
        }),
      );

  /// Downloads the rest of [language] for someone who speaks [spoken], a
  /// few decks at a time, and marks it complete. Returns null when all of
  /// it is in, else why not; what came before a failure is kept.
  Future<DeckDownloadFailure?> downloadRest(
    String language,
    List<String> spoken,
  ) {
    _unpause(language);
    return _rest(language, spoken);
  }

  Future<DeckDownloadFailure?> _rest(String language, List<String> spoken) =>
      _job(
        language,
        () => _againIfStale(language, () async {
          if (!await ensureIndex()) return _indexFailure;
          final entry = _index!.language(language);
          if (entry == null) return DeckDownloadFailure.notOffered;
          if (entry.appTooOld) return DeckDownloadFailure.appTooOld;
          final failure = await _fetchAndKeep(
            language,
            _wanted(entry, spoken),
            groups: true,
            fonts: _fontsToFetch(entry),
          );
          // A language chosen while this ran is left to the run it starts.
          if (failure == null &&
              !_paused.contains(language) &&
              missing(language, spoken).isEmpty) {
            _finish(language);
            await _saveState();
          }
          return failure;
        }),
      );

  /// "Try again" for [language], on the phone, whose last download or
  /// update failed: its update again, when one is waiting, else the rest
  /// of its decks. The rest alone would skip the files an update changes.
  Future<DeckDownloadFailure?> retry(String language, List<String> spoken) =>
      _updates.containsKey(language)
      ? update(<String>[language])
      : downloadRest(language, spoken);

  /// Downloads [language]'s first decks, then the rest in the background,
  /// as on first launch and when a language is added. Completes once it is
  /// ready, with null, or with why it is not.
  Future<DeckDownloadFailure?> download(
    String language,
    List<String> spoken,
  ) async {
    final failure = await downloadFirst(language, spoken);
    if (failure == null && !_paused.contains(language)) {
      unawaited(_rest(language, spoken));
    }
    return failure;
  }

  /// At launch: finishes the languages whose download was cut short, in
  /// the background, from the index kept. Touches the network only if one
  /// was.
  Future<void> resume(Iterable<String> learning, List<String> spoken) async {
    for (final language in <String>{...learning, ...languagesOnPhone}) {
      if (_complete.contains(language) || _paused.contains(language)) continue;
      if (_index?.language(language) == null) continue;
      if (missing(language, spoken).isEmpty) {
        _finish(language);
        await _saveState();
        continue;
      }
      if (!languagesOnPhone.contains(language)) continue;
      await _rest(language, spoken);
    }
  }

  // ---------------------------------------------------------------------------
  // Only what is used (ADR-0064, wiki/Plan-Language-Selection.md, Downloads)

  void _finish(String language) {
    _complete.add(language);
    _unfinished.remove(language);
    if (_wantsKey(language) case final key?) _wants[language] = key;
  }

  /// What [language]'s [courseWants] says, as one string; null before the
  /// index lists it, and with no [courseWants].
  String? _wantsKey(String language) {
    if (_index?.language(language) == null) return null;
    final wants = courseWants?.call(language);
    if (wants == null) return null;
    return <String>[
      wants.shown.join(','),
      wants.next.join(','),
      (wants.also.toList()..sort()).join(','),
    ].join('|');
  }

  /// Looks again at what each finished language wants: one that now wants a
  /// file not on the phone is a download to finish ([resume] takes it, and
  /// it is no update), and one that no longer does is finished again. Called
  /// by `AppState` when a setting that [courseWants] reads changes.
  void wantsChanged(List<String> spoken) {
    var moved = false;
    for (final language in <String>{..._complete, ..._unfinished}) {
      final key = _wantsKey(language);
      final old = _wants[language];
      if (key == null || key == old) continue;
      _wants[language] = key;
      moved = true;
      if (old == null) continue;
      final lacking = missing(language, spoken).isNotEmpty;
      if (lacking && _complete.remove(language)) {
        _unfinished.add(language);
        _updates = Map<String, LanguageChanges>.of(_updates)..remove(language);
      } else if (!lacking && _unfinished.remove(language)) {
        _complete.add(language);
      }
    }
    if (!moved) return;
    _notify();
    unawaited(_saveState());
  }

  /// Takes off the phone the layers [language]'s course no longer uses.
  /// Nothing is deleted unless the kept index lists the language, the course
  /// is settled ([courseWants]), every file it wants is on the phone and no
  /// drill or lesson is open ([lessonOpen]). Only a layer the index lists
  /// goes, by its path: never a hidden deck's, nor one this app cannot read,
  /// nor the last layer of a deck that stays. The learner's progress, which
  /// is in the review log, stays. Never throws.
  Future<void> prune(String language, List<String> spoken) async {
    try {
      if (_unwanted(language, spoken).isEmpty) return;
      await _job(language, () async {
        var gone = 0;
        // Asked again in the write itself: a lesson may have opened, or the
        // choice changed, while this waited its turn.
        await _writing(() async {
          final paths = _unwanted(language, spoken);
          if (paths.isEmpty) return;
          await files.putAll(const <IndexFile, List<int>>{}, remove: paths);
          _onPhone = await files.manifest();
          gone = paths.length;
        });
        if (gone == 0) return null;
        _log?.event('Unused layers removed for $language: $gone files');
        _notify();
        await _filesChanged('files removed', <String>[language]);
        return null;
      });
    } on Object catch (e, stack) {
      _log?.error('Layers of $language could not be removed: $e\n$stack');
    }
  }

  /// The paths of [language]'s layers [prune] may delete now; empty when any
  /// of its conditions does not hold.
  List<String> _unwanted(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null ||
        _courseOf(language) == null ||
        (lessonOpen?.call() ?? false)) {
      return const <String>[];
    }
    final wanted = _wanted(entry, spoken);
    if (_notOnPhone(wanted).isNotEmpty) return const <String>[];
    final paths = <String>{for (final file in wanted) file.path};
    final kept = <String>{
      for (final file in wanted)
        if (file.native != null) file.layerKey,
    };
    final hidden = <String>{
      for (final shelf in entry.shelves)
        if (shelf.hidden) shelf.file.path,
    };
    return <String>[
      for (final file in entry.files)
        if (file.native != null &&
            file.readable &&
            _onPhone.containsKey(file.path) &&
            !paths.contains(file.path) &&
            !hidden.contains(file.path) &&
            kept.contains(file.layerKey))
          file.path,
    ];
  }

  // ---------------------------------------------------------------------------
  // Hidden decks (deck-kinds plan, D3, T12)

  /// The hidden decks of [language] that are on the phone, by deck key
  /// ([IndexShelf.deckKey]): those a learner added. A hidden deck is on the
  /// phone only because it was added, so this is the set the Decks tab lists
  /// under "Added from search".
  Set<String> hiddenDecksOnPhone(String language) {
    final entry = _index?.language(language);
    if (entry == null) return const <String>{};
    return <String>{
      for (final shelf in entry.shelves)
        if (shelf.hidden && _onPhone.containsKey(shelf.file.path))
          shelf.deckKey,
    };
  }

  /// Whether the hidden deck [deckKey] of [language] is on the phone.
  bool hasHiddenDeck(String language, String deckKey) =>
      hiddenDecksOnPhone(language).contains(deckKey);

  /// The languages whose layers of the hidden deck [deckKey] are fetched:
  /// the first the course is shown through that has it, else those a learner
  /// who speaks [spoken] would learn it from.
  List<String> _hiddenNatives(
    IndexLanguage entry,
    String deckKey,
    List<String> spoken,
  ) {
    final have = <String>{
      for (final shelf in entry.shelves)
        if (shelf.hidden && shelf.deckKey == deckKey) ?shelf.file.native,
    };
    final first = _courseOf(entry.code)?.shown.where(have.contains).firstOrNull;
    return first == null ? entry.nativesFor(spoken) : <String>[first];
  }

  /// Downloads the hidden deck [deckKey] of [language] for a learner who
  /// speaks [spoken]: "Add to my courses" on a search result. Its core and
  /// the layer of [native], the language of the result tapped, or with none
  /// those of the language it is taught in ([_hiddenNatives]) are fetched,
  /// each checked against the index's hash and read as the app reads it, and
  /// kept together; a file on the phone already is not fetched again.
  /// Returns null once it is on the phone, else why not:
  /// [DeckDownloadFailure.appTooOld] when its files need a newer app
  /// (`min_app`), [DeckDownloadFailure.notOffered] when the index lists no
  /// hidden deck by that key. Never throws.
  Future<DeckDownloadFailure?> fetchHidden(
    String language,
    String deckKey,
    List<String> spoken, {
    String? native,
  }) {
    return _job(
      language,
      () => _againIfStale(language, () async {
        try {
          if (!await ensureIndex()) return _indexFailure;
          final entry = _index!.language(language);
          if (entry == null) return DeckDownloadFailure.notOffered;
          if (entry.appTooOld) return DeckDownloadFailure.appTooOld;
          final natives = native != null
              ? <String>[native]
              : _hiddenNatives(entry, deckKey, spoken);
          // A deck is fetched whole or not at all: if any of its files needs
          // a newer app, none is downloaded.
          final needed = entry.hiddenAppNeeded(deckKey, natives);
          if (needed != null) {
            _log?.warning(
              'Hidden deck $deckKey needs app $needed, not downloaded',
            );
            return DeckDownloadFailure.appTooOld;
          }
          final wanted = entry.hiddenFilesFor(deckKey, natives);
          if (wanted.isEmpty) {
            _log?.warning('Hidden deck $deckKey is not offered for $language');
            return DeckDownloadFailure.notOffered;
          }
          final failure = await _fetchAndKeep(language, wanted, groups: false);
          if (failure == null) {
            _log?.event('Hidden deck added from search: $deckKey');
          }
          return failure;
        } on Object catch (e, stack) {
          _log?.error('Hidden deck $deckKey could not be fetched: $e\n$stack');
          return DeckDownloadFailure.storage;
        }
      }),
    );
  }

  /// Takes the hidden deck [deckKey] of [language] off the phone again. Only a
  /// hidden deck the index lists is ever removed, never a visible one's files.
  /// The learner's progress, which is in the review log, stays. Never throws.
  Future<void> removeHidden(String language, String deckKey) async {
    try {
      final entry = _index?.language(language);
      if (entry == null) {
        _log?.warning('Hidden deck $deckKey not removed: no index is known');
        return;
      }
      final paths = <String>[
        for (final shelf in entry.shelves)
          if (shelf.hidden &&
              shelf.deckKey == deckKey &&
              _onPhone.containsKey(shelf.file.path))
            shelf.file.path,
      ];
      if (paths.isEmpty) return;
      await _writing(() async {
        await files.putAll(const <IndexFile, List<int>>{}, remove: paths);
        _onPhone = await files.manifest();
      });
      _log?.event('Hidden deck removed from the phone: $deckKey');
      _notify();
      await _filesChanged('files downloaded', <String>[language]);
    } on Object catch (e, stack) {
      _log?.error('Hidden deck $deckKey could not be removed: $e\n$stack');
    }
  }

  /// The files [entry] wants on the phone: [_wanted], and the files of each
  /// hidden deck a learner added, in the layers on the phone, so that an
  /// added deck is updated with the rest.
  List<IndexFile> _wantedFiles(IndexLanguage entry, List<String> spoken) {
    final added = <String, Set<String>>{};
    for (final shelf in entry.shelves) {
      if (!shelf.hidden || !_onPhone.containsKey(shelf.file.path)) continue;
      final layers = added[shelf.deckKey] ??= <String>{};
      if (shelf.file.native case final native?) layers.add(native);
    }
    return <IndexFile>[
      ..._wanted(entry, spoken),
      // With no layer of it known on the phone (renamed, say), those a new
      // fetch would take.
      for (final MapEntry(:key, :value) in added.entries)
        ...entry.hiddenFilesFor(
          key,
          value.isEmpty ? _hiddenNatives(entry, key, spoken) : value,
        ),
    ];
  }

  /// Runs [body] as [language]'s one job: a second call while it runs
  /// waits for the first.
  Future<DeckDownloadFailure?> _job(
    String language,
    Future<DeckDownloadFailure?> Function() body,
  ) {
    final running = _jobs[language];
    late final Future<DeckDownloadFailure?> next;
    next = (running ?? Future<DeckDownloadFailure?>.value(null))
        .then((_) => body())
        .whenComplete(() {
          if (identical(_jobs[language], next)) _jobs.remove(language);
        });
    _jobs[language] = next;
    return next;
  }

  /// Fetches those of [wanted] not on the phone, checks each, and keeps
  /// them, with what they replace removed. With [groups], a few decks at a
  /// time, each deck's files together; else all in one write. The [fonts]
  /// the language needs come first, each kept as it arrives.
  Future<DeckDownloadFailure?> _fetchAndKeep(
    String language,
    List<IndexFile> wanted, {
    required bool groups,
    List<IndexFont> fonts = const <IndexFont>[],
  }) async {
    final changes = changesFor(language, wanted, _onPhone, reviewer: _reviewer);
    // Files not on the phone, and those whose proposals alone changed,
    // which come along with them (#444). A change a learner sees waits
    // for them to update.
    final fetch = <IndexFile>[
      for (final file in changes.fetch)
        if (!_onPhone.containsKey(file.path) || changes.quiet.contains(file))
          file,
    ];
    if (fetch.isEmpty && fonts.isEmpty || _stopping.remove(language)) {
      _failures.remove(language);
      _notify();
      return null;
    }
    _failures.remove(language);
    final total = fetch.length + fonts.length;
    final fetchBytes = fetch.fold(0, (sum, f) => sum + f.size);
    final fontBytes = fonts.fold(0, (sum, f) => sum + f.size);
    final totalBytes = fetchBytes + fontBytes;
    var done = 0;
    var bytes = 0;
    _fontScripts[language] = <String>[for (final font in fonts) font.script];
    _progress[language] = (
      done: 0,
      total: total,
      bytes: 0,
      totalBytes: totalBytes,
    );
    _notify();
    final batches = groups ? _batches(fetch) : <List<IndexFile>>[fetch];
    // A file replaced under another path goes with the write that brings
    // the file of its role, and any left over with the last write
    // (APP-LAYER-011): a download cut short never leaves a deck with
    // neither its old file nor its new one.
    final replaced = <String, List<String>>{};
    for (final path in changes.remove) {
      final role = _onPhone[path]?.role ?? 'file:$path';
      (replaced[role] ??= <String>[]).add(path);
    }
    final fetched = _fetched[language] = <String>{};
    void kept(IndexFont font) {
      done++;
      bytes += font.size;
      _progress[language] = (
        done: done,
        total: total,
        bytes: bytes,
        totalBytes: totalBytes,
      );
      _notify();
    }

    try {
      final fontFailure = await _downloadFonts(language, fonts, kept);
      if (fontFailure != null) return fontFailure;
      for (final (i, batch) in batches.indexed) {
        final remove = <String>[
          for (final file in batch) ...?replaced.remove(file.role),
          if (i == batches.length - 1)
            for (final rest in replaced.values) ...rest,
        ];
        final result = await _fetchFiles(language, batch, (file) {
          fetched.add(file.path);
          done++;
          bytes += file.size;
          _progress[language] = (
            done: done,
            total: total,
            bytes: bytes,
            totalBytes: totalBytes,
          );
          _notifyProgress();
        }, cancellable: true);
        if (result.failure case final failure?) {
          return _failed(language, failure);
        }
        final got = result.got;
        if (result.stopped) {
          return await _stopped(language, batch, got, remove);
        }
        final failure = await _keep(language, got, remove);
        if (failure != null) return _failed(language, failure);
      }
    } finally {
      _progress.remove(language);
      _fetched.remove(language);
      _fontScripts.remove(language);
      _stopping.remove(language);
    }
    _log?.event('Decks downloaded for $language: $total files');
    _notify();
    await _filesChanged('files downloaded', <String>[language]);
    return null;
  }

  /// After [cancel]: keeps those of [got], fetched of [batch], that leave
  /// whole decks on the phone, with the language's own files, and stops.
  /// A batch that replaces files ([remove]) is kept whole or not at all.
  Future<DeckDownloadFailure?> _stopped(
    String language,
    List<IndexFile> batch,
    Map<IndexFile, List<int>> got,
    List<String> remove,
  ) async {
    final whole = <IndexFile, List<int>>{
      if (remove.isEmpty)
        for (final MapEntry(key: file, value: bytes) in got.entries)
          if (file.deck == null ||
              batch.where((f) => f.deck == file.deck).every(got.containsKey))
            file: bytes,
    };
    _log?.event(
      'Deck download stopped for $language: ${whole.length} more files kept',
    );
    if (whole.isEmpty) {
      _notify();
      return null;
    }
    final failure = await _keep(language, whole, const <String>[]);
    if (failure != null) return _failed(language, failure);
    _notify();
    await _filesChanged('files downloaded', <String>[language]);
    return null;
  }

  /// [files] in writes of up to [decksPerWrite] decks, each deck's files
  /// (a core, its layers) together and the language's own files first, so
  /// that every write leaves decks the catalog can read whole. The cards'
  /// recordings and images come last, [mediaPerWrite] to a write.
  static List<List<IndexFile>> _batches(List<IndexFile> files) {
    final own = <IndexFile>[
      for (final f in files)
        if (f.deck == null && !f.isMedia) f,
    ];
    final media = <IndexFile>[
      for (final f in files)
        if (f.isMedia) f,
    ];
    final byDeck = <String, List<IndexFile>>{};
    for (final f in files) {
      if (f.deck case final deck?) {
        (byDeck[deck] ??= <IndexFile>[]).add(f);
      }
    }
    final batches = <List<IndexFile>>[];
    var current = <IndexFile>[...own];
    var decks = 0;
    for (final group in byDeck.values) {
      // A core before its layers, so a write never holds a layer alone.
      group.sort((a, b) => (a.core ? 0 : 1).compareTo(b.core ? 0 : 1));
      current.addAll(group);
      if (++decks == decksPerWrite) {
        batches.add(current);
        current = <IndexFile>[];
        decks = 0;
      }
    }
    if (current.isNotEmpty) batches.add(current);
    for (var i = 0; i < media.length; i += mediaPerWrite) {
      batches.add(media.sublist(i, min(i + mediaPerWrite, media.length)));
    }
    return batches;
  }

  /// Downloads [files] of [language] up to [maxConcurrentFetches] at a
  /// time, sharing that bound fairly with the other languages, and calls
  /// [onFetched] as each arrives. Stops starting files at the first
  /// failure, and, with [cancellable], once [language] is cancelled; files
  /// already on their way finish. The files fetched are in [got], in the
  /// order of [files], whenever they arrived; [stopped] says a file was
  /// left unstarted because of the cancel.
  Future<
    ({
      Map<IndexFile, List<int>> got,
      DeckDownloadFailure? failure,
      bool stopped,
    })
  >
  _fetchFiles(
    String language,
    List<IndexFile> files,
    void Function(IndexFile file) onFetched, {
    bool cancellable = false,
  }) async {
    final results = List<List<int>?>.filled(files.length, null);
    DeckDownloadFailure? failure;
    var stopped = false;
    var next = 0;
    // Whether no more files are to be started.
    bool halted() {
      if (next >= files.length) return true;
      if (failure != null) return true;
      if (cancellable && _stopping.contains(language)) {
        stopped = true;
        return true;
      }
      return false;
    }

    Future<void> worker() async {
      while (!halted()) {
        await _slots.acquire(language);
        try {
          // Things change while waiting for a slot.
          if (halted()) return;
          final index = next++;
          final result = await _fetchChecked(files[index]);
          if (result.failure case final why?) {
            failure ??= why;
          } else {
            results[index] = result.bytes;
            onFetched(files[index]);
          }
        } finally {
          _slots.release(language);
        }
      }
    }

    await Future.wait(<Future<void>>[
      for (var i = 0; i < min(maxConcurrentFetches, files.length); i++)
        worker(),
    ]);
    return (
      got: <IndexFile, List<int>>{
        for (var i = 0; i < files.length; i++) files[i]: ?results[i],
      },
      failure: failure,
      stopped: stopped,
    );
  }

  // ---------------------------------------------------------------------------
  // Creators' images (deck-kinds plan, D5, T15 glue)

  /// The pictures kept for the culture screens, in the store beside the
  /// decks and bounded in memory (`MediaImageCache`).
  ///
  /// Before this cache a picture was kept as a base64 note
  /// (`creator-image-<sha>.b64`) and in an unbounded map. Those notes are no
  /// longer read: they are left unused (the notes store has no delete), and a
  /// picture in one is fetched again into the binary store. They take at
  /// most the pictures of one release (1024 px, a few hundred KB each).
  final MediaImageCache images;

  /// The creator image at [path] (`decks/creators/images/te-x.jpg`, as a
  /// creator's `image.file` names it), downloaded when it is first shown and
  /// kept on the phone: only when the index lists it in `shared_media`, and
  /// only when its size and hash match, as for any file. A second call while
  /// one runs waits for it, and a kept one is read from the phone, so it is
  /// shown offline. Returns null when it is not listed, cannot be reached or
  /// does not match; the screen then draws its placeholder. Never throws,
  /// and logs what it could not do.
  Future<Uint8List?> creatorImage(String path) async {
    try {
      if (_index == null && !await ensureIndex()) return null;
      SharedMediaFile? listed;
      for (final media in _index?.sharedMedia ?? const <SharedMediaFile>[]) {
        if (media.path == path) listed = media;
      }
      if (listed == null) {
        _log?.warning('Creator image is not in the index: $path');
        return null;
      }
      final media = listed;
      return await images.load(media.sha256, media.size, () async {
        final fetched = await _fetchChecked(
          IndexFile(path: path, size: media.size, sha256: media.sha256),
        );
        final bytes = fetched.bytes;
        return bytes == null ? null : Uint8List.fromList(bytes);
      });
    } on Object catch (e, stack) {
      _log?.error('Creator image $path could not be loaded: $e\n$stack');
      return null;
    }
  }

  /// The culture pictures (portraits and posters) the index lists for
  /// [language], empty until the index is known.
  List<SharedMediaFile> picturesOf(String language) => <SharedMediaFile>[
    for (final media in _index?.sharedMedia ?? const <SharedMediaFile>[])
      if (media.language == language) media,
  ];

  /// Downloads every culture picture of [language] that is not on the phone
  /// yet, one at a time, so that they show offline ("Download pictures",
  /// wiki/Plan-Culture-Media.md). [onProgress] hears the pictures done and
  /// the total after each. Returns how many could not be fetched; a failed
  /// one is logged and costs only itself. Never throws.
  Future<int> downloadPictures(
    String language, {
    void Function(int done, int total)? onProgress,
  }) async {
    var failed = 0;
    try {
      if (_index == null && !await ensureIndex()) return 0;
      final listed = picturesOf(language);
      onProgress?.call(0, listed.length);
      for (final (i, media) in listed.indexed) {
        try {
          if (await creatorImage(media.path) == null) failed++;
        } on Object catch (e, stack) {
          failed++;
          _log?.error('Picture ${media.path} could not be loaded: $e\n$stack');
        }
        onProgress?.call(i + 1, listed.length);
      }
    } on Object catch (e, stack) {
      _log?.error('Pictures of $language could not be downloaded: $e\n$stack');
      failed++;
    }
    return failed;
  }

  /// Deletes the kept pictures [index] does not list: orphans of a removal
  /// that ran before the index was known.
  Future<void> _pruneImages(DeckIndex index) => images.prune(<String>{
    for (final media in index.sharedMedia) media.sha256,
  });

  /// Forgets the kept pictures of [language]'s creators, as its removal
  /// does. A picture the index lists for no language, or for another, stays.
  Future<void> _removeImagesOf(String language) async {
    final listed = _index?.sharedMedia ?? const <SharedMediaFile>[];
    final others = <String>{
      for (final media in listed)
        if (media.language != language) media.sha256,
    };
    await images.remove(<String>[
      for (final media in listed)
        if (media.language == language && !others.contains(media.sha256))
          media.sha256,
    ]);
  }

  /// [file], downloaded and checked against its size and hash.
  Future<({List<int>? bytes, DeckDownloadFailure? failure})> _fetchChecked(
    IndexFile file,
  ) async {
    final fetchWatch = Stopwatch()..start();
    var fetched = await fetcher.fetch(file.path);
    _fetchMs += fetchWatch.elapsedMilliseconds;
    _fetchedFiles++;
    _fetchedBytes += fetched.bytes?.length ?? 0;
    var retries = 0;
    while (true) {
      final bytes = fetched.bytes;
      if (bytes == null) {
        _log?.warning(
          'Deck download failed (${fetched.failure!.name}'
          '${fetched.cause == null ? '' : ': ${fetched.cause}'}): '
          '${file.path}',
        );
        return (bytes: null, failure: _failureOf(fetched.failure!));
      }
      final shaWatch = Stopwatch()..start();
      final hasher = this.hasher;
      final hash = hasher == null ? sha256Hex(bytes) : await hasher(bytes);
      _shaMs += shaWatch.elapsedMilliseconds;
      if (bytes.length == file.size && hash == file.sha256) {
        return (bytes: bytes, failure: null);
      }
      // A cache between GitHub and the phone may hold an older copy, or the
      // file may be newer than the index: fetch it again past the cache. A
      // file that is newer than the index is found out by the caller, which
      // reads the index again ([_againIfStale]).
      if (retries >= mismatchRetryDelays.length) {
        _log?.warning(
          'Deck download did not match the index after $retries fresh '
          'tries: ${file.path} is ${bytes.length} bytes, $hash; the index '
          'lists ${file.size} bytes, ${file.sha256}',
        );
        return (bytes: null, failure: DeckDownloadFailure.badFile);
      }
      _log?.warning(
        'Deck download did not match the index (${bytes.length} bytes, '
        '$hash; wanted ${file.size}, ${file.sha256}): fetching '
        '${file.path} again',
      );
      await Future<void>.delayed(mismatchRetryDelays[retries++]);
      fetched = await fetcher.fetch(file.path, fresh: true);
    }
  }

  /// Downloads [fonts] for [language], one at a time, keeps each as it
  /// arrives and loads it, and calls [onKept] after each, including one
  /// that another language's download brought in the meantime. Returns why
  /// it stopped, or null when all are in.
  Future<DeckDownloadFailure?> _downloadFonts(
    String language,
    List<IndexFont> fonts,
    void Function(IndexFont font) onKept,
  ) async {
    for (final font in fonts) {
      if (_fontsOnPhone[font.path]?.sha256 != font.sha256) {
        final asFile = IndexFile(
          path: font.path,
          size: font.size,
          sha256: font.sha256,
        );
        await _slots.acquire(language);
        final ({List<int>? bytes, DeckDownloadFailure? failure}) result;
        try {
          result = await _fetchChecked(asFile);
        } finally {
          _slots.release(language);
        }
        if (result.failure case final failure?) {
          return _failed(language, failure);
        }
        try {
          await _writing(
            () => files.putFonts(<IndexFont, List<int>>{font: result.bytes!}),
          );
          _fontsOnPhone = await files.fontManifest();
        } on Object catch (e) {
          _log?.error('Downloaded font could not be kept: $e');
          return _failed(language, DeckDownloadFailure.storage);
        }
        await _loadFonts();
      }
      _fontScripts[language]?.remove(font.script);
      onKept(font);
    }
    return null;
  }

  /// Checks every file of [got] as the app reads it, then keeps them all,
  /// with [remove] removed, or keeps none.
  Future<DeckDownloadFailure?> _keep(
    String language,
    Map<IndexFile, List<int>> got,
    List<String> remove,
  ) async {
    final checkWatch = Stopwatch()..start();
    var checkedBytes = 0;
    try {
      return await _keepChecked(got, remove);
    } finally {
      for (final MapEntry(key: file, value: bytes) in got.entries) {
        if (!file.isMedia) checkedBytes += bytes.length;
      }
      marks?.record(
        'update: check + keep',
        checkWatch.elapsedMilliseconds,
        extra: <String, Object?>{'files': got.length, 'bytes': checkedBytes},
      );
    }
  }

  Future<DeckDownloadFailure?> _keepChecked(
    Map<IndexFile, List<int>> got,
    List<String> remove,
  ) async {
    // A recording or an image is checked by its hash alone: it is not
    // a deck, and is never read as one.
    final batchCheck = this.batchCheck;
    if (batchCheck != null) {
      // The whole parse of every file, in one job on an isolate (#1699).
      final found = await batchCheck(<DeckFileBytes>[
        for (final MapEntry(key: file, value: bytes) in got.entries)
          if (!file.isMedia)
            (
              path: file.path,
              bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
            ),
      ]);
      if (found != null) {
        if (found.notUtf8) {
          _log?.warning('Downloaded deck is not UTF-8: ${found.path}');
        } else {
          _log?.warning('Downloaded deck failed its check: ${found.why}');
        }
        return DeckDownloadFailure.invalid;
      }
    } else {
      for (final MapEntry(key: file, value: bytes) in got.entries) {
        if (file.isMedia) continue;
        final String text;
        try {
          text = utf8.decode(bytes);
        } on FormatException {
          _log?.warning('Downloaded deck is not UTF-8: ${file.path}');
          return DeckDownloadFailure.invalid;
        }
        final problem = check(file.path, text);
        if (problem != null) {
          _log?.warning('Downloaded deck failed its check: $problem');
          return DeckDownloadFailure.invalid;
        }
      }
    }
    try {
      await _writing(() async {
        await _span(
          'update: putAll',
          () => files.putAll(got, remove: remove),
          extra: <String, Object?>{'files': got.length},
        );
        _onPhone = await _span('update: manifest save', files.manifest);
      });
    } on Object catch (e) {
      _log?.error('Downloaded decks could not be kept: $e');
      return DeckDownloadFailure.storage;
    }
    return null;
  }

  DeckDownloadFailure _failed(String language, DeckDownloadFailure failure) {
    _failures[language] = failure;
    _notify();
    return failure;
  }

  /// One write to the phone's files at a time, whichever language asks:
  /// downloads run side by side, what they keep does not.
  Future<T> _writing<T>(Future<T> Function() body) {
    final result = _lock.then((_) => body());
    _lock = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  static DeckDownloadFailure _failureOf(FetchFailure failure) =>
      switch (failure) {
        FetchFailure.offline => DeckDownloadFailure.offline,
        FetchFailure.rateLimited => DeckDownloadFailure.rateLimited,
        FetchFailure.notFound ||
        FetchFailure.badReply => DeckDownloadFailure.badFile,
      };

  // ---------------------------------------------------------------------------
  // Updates

  /// The updates waiting, by language: files changed or added on GitHub
  /// since the language was downloaded.
  Map<String, LanguageChanges> get updates =>
      Map<String, LanguageChanges>.unmodifiable(_updates);

  /// The bytes the waiting updates would download.
  int get updateBytes => _updates.values.fold(0, (sum, c) => sum + c.bytes);

  /// Whether to ask now whether to update: an update is waiting that the
  /// learner has not answered "Not now" to, and has not been asked about
  /// since the app opened.
  bool get askToUpdate =>
      !_asked && _updates.isNotEmpty && _fingerprint() != _declined;

  /// Whether an update is downloading.
  bool get updating => _updating;

  /// Whether the app looks for deck updates by itself, at launch, at most
  /// once a day. On unless the learner turns it off: each check is a
  /// request to GitHub (ADR-0037). "Check for deck updates" works either
  /// way.
  bool get checksAutomatically => _autoCheck;

  Future<void> setChecksAutomatically(bool on) async {
    if (on == _autoCheck) return;
    _autoCheck = on;
    _notify();
    await _saveState();
  }

  /// Whether the learner reviews decks (Settings' "Review decks"): then a
  /// change to reviewers' proposals alone is an update, as they see
  /// proposals; for a learner it is not, and comes along quietly with the
  /// next change they do see (#444). Set by `AppState`.
  bool get reviewer => _reviewer;

  set reviewer(bool on) {
    if (on == _reviewer) return;
    _reviewer = on;
    if (_spoken case final spoken?) _findUpdates(spoken);
  }

  /// Compares the index with the files on the phone, at most once a day
  /// unless [force]. Reads the index first. Afterwards [updates] says what
  /// changed, and [askToUpdate] whether to ask.
  Future<void> checkForUpdates(
    List<String> spoken, {
    bool force = false,
  }) async {
    _spoken = spoken;
    final last = _checkedAt;
    if (!force && last != null && _clock().difference(last) < interval) {
      _findUpdates(spoken);
      return;
    }
    if (!await refreshIndex()) return;
    if (force && _reviewer) await refreshReviewQueue(manual: true);
    _findUpdates(spoken);
    if (_updates.isNotEmpty) {
      _log?.event('Deck updates found for ${_updates.keys.join(', ')}');
    }
  }

  /// Works out [updates] from the index kept and the files on the phone,
  /// for the languages whose download was finished.
  void _findUpdates(List<String> spoken) {
    final index = _index;
    if (index == null) return;
    final updates = <String, LanguageChanges>{};
    for (final language in languagesOnPhone) {
      if (!_complete.contains(language)) continue;
      final entry = index.language(language);
      if (entry == null) continue;
      final changes = changesFor(
        language,
        _wantedFiles(entry, spoken),
        _onPhone,
        reviewer: _reviewer,
        // Only the fonts an update would fetch: one the learner chose not to
        // download is no update (#2437).
        fonts: _fontsToFetch(entry),
        fontsOnPhone: _fontsOnPhone,
      );
      if (!changes.isEmpty) updates[language] = changes;
    }
    _updates = updates;
    _notify();
  }

  /// Answers "Not now": the update waits on Languages I'm learning, and
  /// is not asked about again until something else changes.
  Future<void> declineUpdate() async {
    _asked = true;
    _declined = _fingerprint();
    await _saveState();
    _notify();
  }

  /// Marks the question asked, so that it is asked once per launch.
  void markAsked() {
    _asked = true;
    _notify();
  }

  /// Downloads the updates waiting for [languages], or for all. Each
  /// language's update is kept whole or not at all. Returns null when all
  /// are in, else the first failure; the other languages are still tried.
  Future<DeckDownloadFailure?> update([Iterable<String>? languages]) async {
    _asked = true;
    _updating = true;
    _notify();
    marks?.watchFrames('update', window: const Duration(seconds: 30));
    final updateWatch = Stopwatch()..start();
    DeckDownloadFailure? first;
    var changed = false;
    final changedLanguages = <String>[];
    try {
      // Every language at once: they share the bound on files in flight.
      final failures = await Future.wait(<Future<DeckDownloadFailure?>>[
        for (final language in (languages ?? _updates.keys).toList())
          if (_updates.containsKey(language))
            _job(
              language,
              () => _againIfStale(language, () async {
                // Read here, as the index read again may have changed them.
                final changes = _updates[language];
                return changes == null ? null : _applyUpdate(language, changes);
              }),
            ).then((failure) {
              if (failure == null) {
                changed = true;
                changedLanguages.add(language);
                _updates = Map<String, LanguageChanges>.of(_updates)
                  ..remove(language);
              }
              return failure;
            }),
      ]);
      first = failures.nonNulls.firstOrNull;
    } finally {
      _updating = false;
      _notify();
    }
    marks?.record(
      'update: all languages',
      updateWatch.elapsedMilliseconds,
      extra: <String, Object?>{'changed': changed},
    );
    _recordUpdateTotals();
    if (changed) await _filesChanged('update', changedLanguages);
    return first;
  }

  Future<DeckDownloadFailure?> _applyUpdate(
    String language,
    LanguageChanges changes,
  ) async {
    _failures.remove(language);
    final total = changes.fetch.length + changes.fonts.length;
    final totalBytes = changes.bytes;
    var done = 0;
    var bytes = 0;
    _progress[language] = (
      done: 0,
      total: total,
      bytes: 0,
      totalBytes: totalBytes,
    );
    _fontScripts[language] = <String>[
      for (final font in changes.fonts) font.script,
    ];
    _notify();
    void kept(IndexFont font) {
      done++;
      bytes += font.size;
      _progress[language] = (
        done: done,
        total: total,
        bytes: bytes,
        totalBytes: totalBytes,
      );
      _notify();
    }

    try {
      final fontFailure = await _downloadFonts(language, changes.fonts, kept);
      if (fontFailure != null) return fontFailure;
      final result = await _fetchFiles(language, changes.fetch, (file) {
        done++;
        bytes += file.size;
        _progress[language] = (
          done: done,
          total: total,
          bytes: bytes,
          totalBytes: totalBytes,
        );
        _notifyProgress();
      });
      if (result.failure case final failure?) {
        return _failed(language, failure);
      }
      final got = result.got;
      final failure = await _keep(language, got, changes.remove);
      if (failure != null) return _failed(language, failure);
    } finally {
      _progress.remove(language);
      _fontScripts.remove(language);
    }
    _log?.event(
      'Decks updated for $language: ${changes.fetch.length} files, '
      '${changes.fonts.length} fonts, ${changes.remove.length} replaced',
    );
    return null;
  }

  /// A fingerprint of the updates waiting, to know whether the learner
  /// already said "Not now" to them. For a learner, a file's content hash:
  /// a proposal made since is no reason to ask again (#444).
  String _fingerprint() {
    final parts = <String>[
      for (final changes in _updates.values) ...<String>[
        for (final f in changes.fetch)
          if (_reviewer)
            '${f.path}:${f.sha256}'
          else if (!changes.quiet.contains(f))
            '${f.path}:${f.contentSha256}',
        for (final path in changes.remove) '-$path',
        for (final f in changes.fonts) 'font:${f.path}:${f.sha256}',
      ],
    ]..sort();
    return sha256Hex(utf8.encode(parts.join('\n')));
  }

  // ---------------------------------------------------------------------------
  // Removing a language

  /// Deletes every file of [language]. Its progress stays, in the review
  /// log, and comes back if it is downloaded again.
  Future<void> remove(String language) async {
    await _job(language, () async {
      // Under the write lock (APP-LAYER-006): a download of another
      // language that read the file list before this removal saved it
      // would write the removed files back into it.
      await _writing(() async {
        await files.removeLanguage(language);
        _onPhone = await files.manifest();
      });
      _complete.remove(language);
      _unfinished.remove(language);
      _wants.remove(language);
      _failures.remove(language);
      // Nothing of it is left to finish: no longer cancelled.
      _paused.remove(language);
      _stopping.remove(language);
      _updates = Map<String, LanguageChanges>.of(_updates)..remove(language);
      await _saveState();
      await _removeUnusedFonts();
      await _removeImagesOf(language);
      _log?.event('Language removed from the phone: $language');
      return null;
    });
    _notify();
    await _filesChanged('files downloaded', <String>[language]);
  }

  /// Deletes the fonts no language on the phone lists any more, after one
  /// was removed (ADR-0042). A font shared with a language that stays is
  /// kept. Where a language on the phone is not in the index, what it needs
  /// is not known, and every font stays.
  Future<void> _removeUnusedFonts() async {
    final index = _index;
    if (index == null) return;
    final used = <String>{};
    for (final code in languagesOnPhone) {
      final entry = index.language(code);
      if (entry == null) return;
      used.addAll(<String>[for (final font in entry.fonts) font.path]);
    }
    final unused = <String>[
      for (final path in _fontsOnPhone.keys)
        if (!used.contains(path)) path,
    ];
    if (unused.isEmpty) return;
    try {
      await _writing(() async {
        await files.removeFonts(unused);
        _fontsOnPhone = await files.fontManifest();
      });
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not remove fonts: $e');
    }
  }

  // ---------------------------------------------------------------------------

  Future<void> _saveState() async {
    try {
      await files.writeNote(
        _stateNote,
        jsonEncode(<String, Object?>{
          'checked': ?_checkedAt?.toIso8601String(),
          'declined': ?_declined,
          if (!_autoCheck) 'auto': false,
          'complete': _complete.toList()..sort(),
          if (_paused.isNotEmpty) 'paused': _paused.toList()..sort(),
          if (_wants.isNotEmpty) 'wants': _wants,
        }),
      );
    } on Object catch (e) {
      _log?.warning('Deck downloads: could not keep their state: $e');
    }
  }

  Future<void> _filesChanged([
    String cause = 'files downloaded',
    List<String>? languages,
  ]) async {
    changeCause = cause;
    await _loadFonts();
    final changed = onFilesChanged;
    if (changed != null && !_disposed) await changed();
    final told = onLanguageChanged;
    if (told == null || _disposed) return;
    try {
      for (final language in languages ?? <String?>[null]) {
        await told(language);
      }
    } on Object catch (e) {
      _log?.warning('Deck downloads: a language could not be read again: $e');
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    // Closes the connection kept for the next file.
    if (fetcher case final GitHubDeckFetcher github) github.close();
    fonts.dispose();
    super.dispose();
  }
}
