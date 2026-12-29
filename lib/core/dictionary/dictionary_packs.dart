import 'dart:convert';

import '../decks/deck_fetch.dart';
import '../decks/sha256.dart';
import 'dictionary_entry.dart';
import 'dictionary_index.dart';
import 'dictionary_store.dart';
import 'pack_manifest.dart';
import 'pack_reader.dart';

/// Why a dictionary could not be downloaded, as [DeckFetcher]'s failures and
/// the pack's own checks tell it (ADR-0037's decks, the same words).
enum DictionaryFailure {
  /// GitHub could not be reached, or the connection broke part-way.
  offline,

  /// GitHub refused for now: too many requests from this network.
  rateLimited,

  /// A file did not arrive as the index lists it: changed since the index
  /// was read, missing, or damaged on the way.
  badFile,

  /// The files arrived whole but the app cannot read the pack.
  invalid,

  /// The phone could not keep the files: it may be full.
  storage,

  /// The pack needs a newer app than this one (`min_app`).
  appTooOld,
}

/// What a language's dictionary is, on this phone, beside what is offered.
enum DictionaryPackState {
  /// No pack is offered for the language: if one is installed, it is kept.
  notOffered,

  /// Offered, not on the phone.
  notInstalled,

  /// On the phone, as offered.
  upToDate,

  /// On the phone, and a newer pack is offered: the old one keeps working
  /// until it is updated.
  updateReady,

  /// Offered, but it needs a newer app than this one.
  appTooOld,
}

/// How far a download has got: files and bytes, of how many.
typedef DictionaryProgress = ({int done, int total, int bytes, int totalBytes});

/// The index, or why it could not be read.
typedef DictionaryIndexResult = ({
  DictionaryIndex? index,
  DictionaryFailure? failure,
});

/// What a language's dictionary is, from [listing] (what is offered, or null)
/// and [installed] (what is on the phone, or null) for an app at [appVersion].
/// A pack that is installed and not older than the offer is up to date: a
/// download never goes back to an older one.
DictionaryPackState packState(
  PackListing? listing,
  InstalledPack? installed,
  String appVersion,
) {
  if (listing == null) return DictionaryPackState.notOffered;
  if (installed != null && installed.version.compareTo(listing.version) >= 0) {
    return DictionaryPackState.upToDate;
  }
  if (listing.needsNewerApp(appVersion)) return DictionaryPackState.appTooOld;
  return installed == null
      ? DictionaryPackState.notInstalled
      : DictionaryPackState.updateReady;
}

/// Reads the index of dictionaries, downloads and removes packs, and opens
/// the installed one: the dictionary's counterpart of the deck downloads,
/// on the same [DeckFetcher] (the packs are in the decks repository beside
/// the decks, `dictionaries/`) and with the same checks: every file against the
/// size and SHA-256 the index lists, one retry past any cache when a file
/// does not match.
///
/// A download is written file by file under its version and committed last,
/// so one that stops leaves the installed pack working, and a retry keeps
/// the files that already arrived. Holds no state: a screen's service holds
/// what is downloading.
class DictionaryPacks {
  DictionaryPacks({
    required this.fetcher,
    required this.store,
    required this.appVersion,
    Future<String> Function(List<int> bytes)? hash,
    this.shardDecoder,
  }) : _hash = hash ?? ((bytes) async => sha256Hex(bytes));

  /// Where the index is, under the branch the decks come from.
  static const String indexPath = 'dictionaries/index.json';

  final DeckFetcher fetcher;
  final DictionaryStore store;

  /// The running app's version, as `min_app` is compared to it.
  final String appVersion;

  final Future<String> Function(List<int> bytes) _hash;

  /// Where a shard is unzipped and split: null in place, or an isolate, so
  /// that scrolling the Words tab never waits for it.
  final ShardDecoder? shardDecoder;

  /// Downloads and reads the index of dictionaries on offer. With [fresh] a
  /// cache between GitHub and the phone is bypassed, for a check the learner
  /// asked for.
  Future<DictionaryIndexResult> loadIndex({bool fresh = false}) async {
    final fetched = await fetcher.fetch(indexPath, fresh: fresh);
    final bytes = fetched.bytes;
    if (bytes == null) {
      return (index: null, failure: _failureOf(fetched.failure));
    }
    try {
      return (index: DictionaryIndex.parse(utf8.decode(bytes)), failure: null);
    } on Object {
      // Not UTF-8, not JSON, or of a format this app does not read.
      return (index: null, failure: DictionaryFailure.invalid);
    }
  }

  /// The packs on the phone, by language.
  Future<Map<String, InstalledPack>> installed() => store.installed();

  /// Downloads [listing]'s files and installs the pack, calling [onProgress]
  /// after each file. Returns null on success, else why it stopped. Never
  /// throws.
  Future<DictionaryFailure?> install(
    PackListing listing, {
    void Function(DictionaryProgress progress)? onProgress,
  }) async {
    if (listing.needsNewerApp(appVersion)) return DictionaryFailure.appTooOld;
    final language = listing.language;
    final version = listing.version;
    final total = listing.files.length;
    var totalBytes = 0;
    for (final file in listing.files) {
      totalBytes += file.bytes;
    }
    var done = 0;
    var bytes = 0;
    onProgress?.call((done: 0, total: total, bytes: 0, totalBytes: totalBytes));
    for (final file in listing.files) {
      try {
        if (!await _kept(language, version, file)) {
          final failure = await _download(language, version, file);
          if (failure != null) return failure;
        }
      } on Object {
        return DictionaryFailure.storage;
      }
      done++;
      bytes += file.bytes;
      onProgress?.call((
        done: done,
        total: total,
        bytes: bytes,
        totalBytes: totalBytes,
      ));
    }
    try {
      final stored = await store.read(language, version, 'manifest.json');
      if (stored == null) return DictionaryFailure.badFile;
      final manifest = PackManifest.parse(utf8.decode(stored));
      // The files are tied to the index by their hashes; the manifest only
      // has to be about the same language.
      if (manifest.language != language) {
        return DictionaryFailure.invalid;
      }
    } on DictionaryFormatException {
      return DictionaryFailure.invalid;
    } on FormatException {
      return DictionaryFailure.invalid;
    } on Object {
      return DictionaryFailure.storage;
    }
    try {
      await store.commit(language, (version: version, bytes: listing.bytes));
    } on Object {
      return DictionaryFailure.storage;
    }
    return null;
  }

  /// Removes [language]'s dictionary and anything of a download that did not
  /// finish. Never throws.
  Future<bool> remove(String language) async {
    try {
      await store.remove(language);
      return true;
    } on Object {
      return false;
    }
  }

  /// A reader over [language]'s installed pack, or null when none is
  /// installed. Throws a [DictionaryFormatException] when the pack on the
  /// phone cannot be read: the screen offers to download it again.
  Future<DictionaryPackReader?> open(String language) async {
    final pack = (await store.installed())[language];
    if (pack == null) return null;
    return DictionaryPackReader.open(
      (file) => store.read(language, pack.version, file),
      decoder: shardDecoder,
    );
  }

  /// Whether [file] is already stored, whole, from an earlier try.
  Future<bool> _kept(
    String language,
    String version,
    PackFileListing file,
  ) async {
    final held = await store.read(language, version, file.name);
    return held != null &&
        held.length == file.bytes &&
        await _hash(held) == file.sha256;
  }

  /// Downloads [file] and stores it; null when it is in, else why not.
  Future<DictionaryFailure?> _download(
    String language,
    String version,
    PackFileListing file,
  ) async {
    final path = 'dictionaries/${file.path}';
    var fetched = await fetcher.fetch(path);
    var body = fetched.bytes;
    if (body != null && !await _matches(body, file)) {
      // A cache between GitHub and the phone may hold an older file than the
      // index: ask once past it.
      fetched = await fetcher.fetch(path, fresh: true);
      body = fetched.bytes;
    }
    if (body == null) return _failureOf(fetched.failure);
    if (!await _matches(body, file)) return DictionaryFailure.badFile;
    await store.write(language, version, file.name, body);
    return null;
  }

  Future<bool> _matches(List<int> body, PackFileListing file) async =>
      body.length == file.bytes && await _hash(body) == file.sha256;

  static DictionaryFailure _failureOf(FetchFailure? failure) =>
      switch (failure) {
        FetchFailure.rateLimited => DictionaryFailure.rateLimited,
        FetchFailure.notFound ||
        FetchFailure.badReply => DictionaryFailure.badFile,
        _ => DictionaryFailure.offline,
      };
}
