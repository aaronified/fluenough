part of 'app_state.dart';

/// Loading and reloading the catalog, downloads and the start of the app.
extension AppStateLoading on AppState {
  /// Loads the catalog, then checks which languages have a voice. Safe to
  /// call more than once; later calls wait on the first.
  Future<void> load() => _loading ??= _load();

  /// Once the decks are read: the first read, and any reading again under
  /// way, as after a download.
  Future<void> catalogSettled() async {
    await load();
    await _reloading;
  }

  /// What adding [text], the file [fileName], as a deck would do (#22).
  DeckCheck checkDeck(String text, String fileName) => checkAddedDeck(
    text,
    fileName: fileName,
    decks: decks,
    refsFrom: _catalog.decks.followedBy(_catalog.hidden),
  );

  /// [_reloadDecks] for the private language packages (#1017): a package
  /// installed, updated, removed, turned on or off.
  Future<void> reloadDecks() => _reloadDecks();

  /// A drill or lesson page opened.
  void beginLesson() => _lessonsOpen++;

  /// A drill or lesson page closed.
  void endLesson() {
    if (_lessonsOpen > 0) _lessonsOpen--;
    if (_lessonsOpen == 0) unawaited(settleDownloads());
  }

  /// [_reloadDecks], one at a time: a call while one runs does not start a
  /// second beside it but asks for one more after it, whatever the number of
  /// calls (#1699). Every reload logs its cause.
  Future<void> _reloadCoalesced(String cause) {
    final running = _reloading;
    if (running != null) {
      _reloadAgain = true;
      _reloadCause = cause;
      return running;
    }
    return _reloading = () async {
      try {
        var why = cause;
        do {
          _reloadAgain = false;
          await _reloadDecks(cause: why);
          why = _reloadCause;
        } while (_reloadAgain && !_disposed);
      } finally {
        _reloading = null;
      }
    }();
  }

  /// At launch, once the catalog is read: finishes downloads cut short,
  /// then looks for deck updates, at most once a day, unless the learner
  /// has turned that off. In the background.
  Future<void> _afterLaunch() async {
    ensureLatinKnown();
    dropUnspokenLanguages();
    final downloads = deckDownloads;
    if (downloads == null || _disposed) return;
    // The launch window is left alone: the clean-up and the check for
    // updates, whose index is megabytes read, parsed, kept and announced,
    // wait for the quiet time and an idle slot (device log, 0.13.1: the
    // check took 7.8 s of the UI isolate's attention while Settings opened).
    if (launchQuiet case final quiet?) {
      await Future<void>.delayed(quiet);
      if (_disposed) return;
      await _idleSlot();
      if (_disposed) return;
    }
    // What the Languages page left out is removed now, at this open (#907).
    await removeUnneededDecks();
    if (!settings.learningChosen || _disposed) return;
    final spoken = settings.spokenLanguages;
    await downloads.resume(learningCodes, spoken);
    await retryWaiting();
    if (!_disposed && downloads.checksAutomatically) {
      await _span(
        'afterLaunch refreshIndex',
        () => downloads.checkForUpdates(spoken),
      );
    }
    // The index is known now: the fonts of the languages in use that were
    // not known at launch load.
    if (!_disposed) {
      unawaited(downloads.loadFontsFor(<String>{...learningCodes, ...spoken}));
    }
  }

  /// The languages the current profile learns with no deck on the phone,
  /// that GitHub offers or may: what the app downloads before it opens, as
  /// after updating from a version that bundled its decks. A language with
  /// some of its decks in is not one: what it lacks, such as the decks of a
  /// language the learner has since said they speak, comes in the
  /// background or as an update, and the app opens offline. Empty until the
  /// catalog is read, and where decks do not download.
  List<String> get missingLanguages {
    final downloads = deckDownloads;
    if (downloads == null ||
        _status == CatalogStatus.loading ||
        !settings.learningChosen) {
      return const <String>[];
    }
    final index = downloads.index;
    return <String>[
      for (final code in learningCodes)
        if (!downloads.hasDecks(code) &&
            (index == null || index.language(code) != null))
          code,
    ];
  }

  /// Offers the font check for the scripts [language]'s text is actually
  /// shown to this learner in, that have a font to download and no answer yet
  /// (ADR-0042): the ones they learn, or read already ([_shownScripts]). A
  /// learner who reads the romanisation, or the Latin spelling of a deck
  /// written in another script, is shown no such script and is asked nothing.
  /// Called where a deck or a card is opened, so a script whose course was
  /// downloaded before it had a font, or that the learner chose later, is
  /// still checked.
  void offerFonts(LanguageInfo language) {
    fontCheck.request(<String>{
      for (final script in _shownScripts(language))
        fontScriptFor(language.code, script),
    });
  }

  /// The font check: [language]'s scripts the learner reads that have a
  /// font to download and no answer yet.
  void _askAboutFonts(String language) {
    final fonts = deckDownloads?.index?.language(language)?.fonts;
    if (fonts == null || fonts.isEmpty) return;
    // The language block's script comes first in the index's list.
    final scripts = <String>[for (final font in fonts) font.script];
    final learned = settings.scriptsLearned(
      language,
      primary: readingScriptOf(scripts.first),
    );
    // The font each learned script is drawn in: Arabic's is Naskh, and
    // Shahmukhi's the Urdu one.
    final wanted = <String>{
      for (final script in learned) fontScriptFor(language, script),
    };
    fontCheck.request(
      scripts.where(
        (script) =>
            wanted.contains(script) ||
            learned.contains(readingScriptOf(script)),
      ),
    );
  }

  /// Deletes [language]'s decks from the phone, and stops learning it. Its
  /// progress stays in the review log, by card id, and comes back with its
  /// decks.
  Future<void> removeLanguage(String language) async {
    if (learningCodes.contains(language)) {
      setLearningLanguages(<String>[
        for (final code in learningCodes)
          if (code != language) code,
      ]);
    }
    await deckDownloads!.remove(language);
  }

  /// Tells progress which cards ask for what is heard rather than what it
  /// means ([hearsForm]), so that a right answer there implies Write, not
  /// Recognition (ADR-0034).
  void _mapSkills() {
    final watch = Stopwatch()..start();
    // One language at a time, the map is the union of what each language's
    // summary holds: no card of any deck is looped over here, and loading a
    // unit never changes it (ADR-0062).
    if (_perLanguage) {
      progress.skills = skillMapOf(deckCatalog.catalogSet.knownSummaries);
      marks?.record(
        'mapSkills',
        watch.elapsedMilliseconds,
        extra: <String, Object?>{
          'reviews': progress.log.length,
          'from': 'summaries',
        },
      );
      return;
    }
    final scriptDecks = <String>{
      for (final entry in decks)
        if (needsAlphabet(entry)) entry.id,
    };
    // The decks listed under `alphabet:` in a path are also the script
    // skills' (#556): their answers make Read script and Write script,
    // rebuilt from the log whenever the decks are read.
    // Script-deck answers from before the script was kept per answer
    // count for the course's primary script (#653).
    final skills = SkillMap(
      formHeardCards: <String>{
        for (final entry in decks)
          for (final card in entry.cards)
            if (hearsForm(card)) card.id,
      },
      scriptDecks: scriptDecks,
      scriptCores: <String>{for (final id in scriptDecks) ?coreIdOfDeck(id)},
      primaryScripts: <String, String>{
        for (final code in <String>{for (final e in decks) e.language.code})
          code: primaryScript(code),
      },
    );
    progress.skills = skills;
    marks?.record(
      'mapSkills',
      watch.elapsedMilliseconds,
      extra: <String, Object?>{'reviews': progress.log.length},
    );
  }

  /// The language the app opens on, worked out as [languageChoices] and
  /// [shownLanguage] work it out but over [codes], the languages on the
  /// phone, so that no catalog is needed (ADR-0062).
  String? _startupLanguage(Iterable<String> codes) => StartupLanguage.resolve(
    chosen: settings.languageChoice,
    learning: <String>[
      ...<String>{...settings.learningLanguages, ...?currentProfile.languages},
    ],
    learns: currentProfile.learns,
    available: codes,
  );

  /// Completes once the learner is not moving between tabs and a frame has
  /// nothing to draw, so that rebuilding caches in the background never
  /// shares a moment with a tap on the bar (a cold start's first taps).
  Future<void> _untilQuiet() async {
    while (!_disposed && shellTabMoving.value) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await _idleSlot();
  }

  /// Completes in an idle slot between frames, or at once where there is no
  /// scheduler to wait for.
  Future<void> _idleSlot() {
    try {
      final binding = SchedulerBinding.instance;
      return binding.scheduleTask<void>(() {}, Priority.idle);
    } catch (_) {
      return Future<void>.value();
    }
  }

  /// The voice tags of the languages with [codes].
  Set<String> _voiceTagsOf(Set<String> codes) => <String>{
    for (final l in voiceLanguages)
      if (codes.contains(l.code)) l.ttsTag,
  };

  /// Which voices a reload of the decks asks about again: every one when the
  /// start is not left alone, else those asked before and the languages
  /// learned, so that a reload in the launch window does not ask them all.
  Set<String>? _voiceScopeAfterLaunch() => launchQuiet == null
      ? null
      : <String>{
          ..._voices.keys,
          ..._voiceTagsOf(<String>{...learningCodes, ?shownLanguage}),
        };
}
