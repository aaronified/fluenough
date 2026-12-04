// ignore_for_file: prefer_initializing_formals
// (a named parameter cannot start with an underscore)
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/decks/deck_fetch.dart';
import '../core/dictionary/dictionary_index.dart';
import '../core/dictionary/dictionary_packs.dart';
import '../core/dictionary/dictionary_store.dart';
import '../core/dictionary/pack_reader.dart';
import 'app_info.dart';

/// The dictionaries as the screens see them (docs/mockups/dictionary.md,
/// wiki Plan-Dictionary): which packs are offered, which are on the phone,
/// what is downloading and how far, what failed, and the reader of each
/// installed pack. The work is [DictionaryPacks]'s; this keeps the state
/// and tells the screens when it changes.
///
/// Nothing is read or fetched until a screen calls [load]: the Words tab,
/// or Settings, Dictionaries. A pack is downloaded one language at a time,
/// only when the learner asks for it, and the old pack keeps working until
/// the update has arrived whole.
class DictionaryService extends ChangeNotifier {
  DictionaryService({
    required DictionaryPacks packs,
    this.available = true,
    void Function(String message)? log,
  }) : _packs = packs,
       _log = log;

  /// A service with no network and memory for storage: the default of tests
  /// and the gallery, which never reach GitHub.
  factory DictionaryService.offline() => DictionaryService(
    packs: DictionaryPacks(
      fetcher: const NullDeckFetcher(),
      store: MemoryDictionaryStore(),
      appVersion: AppInfo.version,
    ),
  );

  /// A service for a build that cannot read packs (the web build has no
  /// gzip): the Words tab says so, and nothing is fetched.
  factory DictionaryService.unavailable() => DictionaryService(
    packs: DictionaryPacks(
      fetcher: const NullDeckFetcher(),
      store: MemoryDictionaryStore(),
      appVersion: AppInfo.version,
    ),
    available: false,
  );

  final DictionaryPacks _packs;
  final void Function(String message)? _log;

  /// Whether this build can read dictionaries at all.
  final bool available;

  DictionaryIndex? _index;
  DictionaryFailure? _indexFailure;
  Map<String, InstalledPack> _installed = const <String, InstalledPack>{};
  bool _loaded = false;
  bool _installedRead = false;
  Future<void>? _reading;
  Future<void>? _loading;
  final Map<String, DictionaryProgress> _progress =
      <String, DictionaryProgress>{};
  final Map<String, DictionaryFailure> _failed = <String, DictionaryFailure>{};
  final Map<String, Future<DictionaryPackReader?>> _readers =
      <String, Future<DictionaryPackReader?>>{};
  bool _disposed = false;

  /// Whether what is on the phone has been read: before it, a screen shows
  /// a spinner rather than "not downloaded".
  bool get loaded => _loaded;

  /// Whether what is on the phone is known, from [load] or [readInstalled]
  /// (always, for a build that cannot read dictionaries).
  bool get installedKnown => !available || _loaded || _installedRead;

  /// Reads only what is on the phone, never the network: for a row that
  /// says how many dictionaries are downloaded before the Words tab or the
  /// Dictionaries page was opened. Does nothing once it is known.
  Future<void> readInstalled() {
    if (installedKnown) return Future<void>.value();
    return _reading ??= () async {
      try {
        _installed = await _packs.installed();
      } on Object catch (e) {
        _log?.call('Dictionaries: reading what is on the phone failed: $e');
      }
      _installedRead = true;
      _notify();
    }();
  }

  /// Whether the index is being read now.
  bool get loadingIndex => _loading != null;

  /// The index of the packs on offer, or null until it was read once.
  DictionaryIndex? get index => _index;

  /// Why the index could not be read the last time, or null.
  DictionaryFailure? get indexFailure => _indexFailure;

  /// The packs on the phone, by language.
  Map<String, InstalledPack> get installed => _installed;

  /// The pack on offer for [language], or null.
  PackListing? listingOf(String language) => _index?.of(language);

  /// What is on the phone for [language], or null.
  InstalledPack? installedOf(String language) => _installed[language];

  /// What [language]'s dictionary is, from what is offered and installed.
  DictionaryPackState stateOf(String language) =>
      packState(listingOf(language), installedOf(language), _packs.appVersion);

  bool isDownloading(String language) => _progress.containsKey(language);

  /// How far [language]'s download has got, or null when none is running.
  DictionaryProgress? progressOf(String language) => _progress[language];

  /// Why [language]'s last download stopped, or null.
  DictionaryFailure? failureOf(String language) => _failed[language];

  /// Every language with a pack on offer or on the phone, in the index's
  /// order, the installed ones the index no longer lists after them.
  List<String> get languages => <String>[
    ...?_index?.packs.keys,
    for (final code in _installed.keys)
      if (_index?.packs.containsKey(code) != true) code,
  ];

  /// Reads what is on the phone and the index of what is on offer. Safe to
  /// call again: a call while one runs joins it. With [fresh] the index is
  /// asked for past any cache, for a check the learner asked for.
  Future<void> load({bool fresh = false}) {
    if (!available) return Future<void>.value();
    final running = _loading;
    if (running != null) return running;
    final done = _load(fresh).whenComplete(() {
      _loading = null;
      _notify();
    });
    _loading = done;
    _notify();
    return done;
  }

  Future<void> _load(bool fresh) async {
    try {
      _installed = await _packs.installed();
    } on Object catch (e) {
      _log?.call('Dictionaries: reading what is on the phone failed: $e');
    }
    _loaded = true;
    _notify();
    final result = await _packs.loadIndex(fresh: fresh);
    if (result.index != null) _index = result.index;
    _indexFailure = result.failure;
  }

  /// Downloads (or updates) [language]'s dictionary. Does nothing when none
  /// is offered, or one is already downloading.
  Future<void> download(String language) async {
    final listing = listingOf(language);
    if (!available || listing == null || isDownloading(language)) return;
    _failed.remove(language);
    _progress[language] = (
      done: 0,
      total: listing.files.length,
      bytes: 0,
      totalBytes: listing.bytes,
    );
    _notify();
    final failure = await _packs.install(
      listing,
      onProgress: (progress) {
        _progress[language] = progress;
        _notify();
      },
    );
    _progress.remove(language);
    if (failure != null) {
      _failed[language] = failure;
      _log?.call('Dictionary $language: download stopped: ${failure.name}');
    } else {
      unawaited(_readers.remove(language));
      _log?.call('Dictionary $language: ${listing.version} installed');
    }
    try {
      _installed = await _packs.installed();
    } on Object catch (e) {
      _log?.call('Dictionaries: reading what is on the phone failed: $e');
    }
    _notify();
  }

  /// Removes [language]'s dictionary from the phone.
  Future<void> delete(String language) async {
    unawaited(_readers.remove(language));
    _failed.remove(language);
    final removed = await _packs.remove(language);
    if (!removed) _log?.call('Dictionary $language: removing it failed');
    try {
      _installed = await _packs.installed();
    } on Object catch (e) {
      _log?.call('Dictionaries: reading what is on the phone failed: $e');
    }
    _notify();
  }

  /// The reader of [language]'s installed pack, kept until the pack changes;
  /// null when none is installed. Throws a `DictionaryFormatException` when
  /// the pack on the phone cannot be read: the screen offers to download it
  /// again.
  Future<DictionaryPackReader?> reader(String language) {
    final kept = _readers[language];
    if (kept != null) return kept;
    final opened = _packs.open(language);
    _readers[language] = opened;
    // A failed open is not kept: the next call tries again.
    unawaited(
      opened.then<void>(
        (_) {},
        onError: (Object e) {
          if (identical(_readers[language], opened)) _readers.remove(language);
          _log?.call('Dictionary $language: cannot be opened: $e');
        },
      ),
    );
    return opened;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
