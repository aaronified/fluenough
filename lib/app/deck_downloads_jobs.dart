part of 'deck_downloads.dart';

/// A language's download: starting, fetching, checking and keeping files.
extension DeckDownloadsJobs on DeckDownloads {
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
}
