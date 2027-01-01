part of 'deck_downloads.dart';

/// The index, shared texts, resources, fonts and what is on the phone.
extension DeckDownloadsIndex on DeckDownloads {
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

  IndexStatus get indexStatus => _indexStatus;

  /// When the last check reached GitHub.
  DateTime? get checkedAt => _checkedAt;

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

  bool _indexFailed(DeckDownloadFailure failure, String why) {
    // An index read before stays in use: only its status says it is old.
    _indexStatus = IndexStatus.failed;
    _indexFailure = failure;
    _log?.warning('Deck index failed (${failure.name}): $why');
    _notify();
    return false;
  }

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

  /// Whether some files of [language] cannot be downloaded until the app
  /// is updated: they are of a newer schema than it reads, or need a newer
  /// app than this one (`min_app`, ADR-0052).
  bool needsNewerApp(String language, List<String> spoken) {
    final entry = _index?.language(language);
    if (entry == null) return false;
    final natives = _courseOf(language)?.shown ?? entry.nativesFor(spoken);
    return entry.appTooOld || entry.unreadable(natives).isNotEmpty;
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
}
