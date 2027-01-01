part of 'deck_downloads.dart';

/// Updates to what was downloaded, and removing it.
extension DeckDownloadsUpdates on DeckDownloads {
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
}
