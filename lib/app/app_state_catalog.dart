part of 'app_state.dart';

/// What the catalog holds: decks, themes, paths, summaries and languages.
extension AppStateCatalog on AppState {
  /// Whether the catalog is read one language at a time, from the cache
  /// (ADR-0062), and not every language together. Hidden behind a setting.
  bool get _perLanguage => deckCatalog.mode == CatalogMode.lazy;

  /// What is loaded, as one catalog: every language when read whole, else
  /// the languages whose units are loaded.
  Catalog get _catalog =>
      _perLanguage ? deckCatalog.catalogSet.catalog : _wholeCatalog;

  CatalogStatus get status => _status;

  /// Where the shown language's content is: [status] while the catalog loads
  /// and when it is read whole; read one language at a time, loading while
  /// the shown language's unit is read, and failed if that read failed. The
  /// screens that draw a language's content draw a skeleton for loading.
  CatalogStatus get contentStatus {
    if (_status != CatalogStatus.ready || !_perLanguage) return _status;
    final shown = shownLanguage;
    if (shown == null) return _status;
    return switch (deckCatalog.catalogSet.loadOf(shown).phase) {
      LoadPhase.loaded => CatalogStatus.ready,
      LoadPhase.failed => CatalogStatus.failed,
      LoadPhase.notLoaded || LoadPhase.loading => CatalogStatus.loading,
    };
  }

  /// Why the catalog failed to load, when [status] is [CatalogStatus.failed].
  /// A deck that fails to parse is not this: it is a [BrokenDeck].
  Object? get loadError => _loadError;

  /// The decks of [language] as the learner has them. Read one language at a
  /// time, the loaded unit's own list, the same list until that unit is read
  /// again, so that what is kept against it (a card lookup, the tags,
  /// Progress's numbers) stays while another language loads (ADR-0062).
  /// Empty while the unit is not loaded. Read whole, [language]'s part of
  /// [decks], kept until the catalog or Adult content changes.
  List<DeckEntry> decksOf(String language) {
    if (_perLanguage) {
      final unit = deckCatalog.catalogSet.unitOf(language);
      if (unit == null) return const <DeckEntry>[];
      return unit.scopedFor(adult: settings.adultContent).decks;
    }
    final view = _view;
    if (!identical(_decksOfView, view)) {
      _wholeDecksOf.clear();
      _decksOfView = view;
    }
    final kept = _wholeDecksOf[language];
    if (kept != null) return kept;
    return _wholeDecksOf[language] = List<DeckEntry>.unmodifiable(<DeckEntry>[
      for (final entry in view.decks)
        if (entry.language.code == language) entry,
    ]);
  }

  /// The decks a card or rule with [id] may be in: its language's (an id
  /// starts with it, and is permanent) when the catalog is read one language
  /// at a time, where only that unit may be loaded; else every deck.
  List<DeckEntry> decksHolding(String id) =>
      _perLanguage ? decksOf(languageOfId(id)) : decks;

  /// What a value kept about [language]'s decks is kept against: the list of
  /// its decks, or with no language every loaded deck's. The same object for
  /// as long as those decks are the same ones.
  Object decksKeyOf(String? language) =>
      language == null ? decks : decksOf(language);

  /// Every deck, adult decks and rude cards too, whatever "Adult content"
  /// says. Only what names a rude word to warn of it reads this: the sound-
  /// alike warning, which hides the word itself (#628).
  List<DeckEntry> get allDecks => _catalog.decks;

  /// Every deck of [language], adult decks and rude cards too, whatever
  /// "Adult content" says: what the sound-alike warning and the reviewer's
  /// pages read (#628). Read one language at a time, the loaded unit's own
  /// list, empty while it is not loaded (ADR-0062); the reviewer's screens
  /// read the unit first ([ensureLoaded]). Read whole, [language]'s part of
  /// [allDecks], kept until the catalog changes.
  List<DeckEntry> allDecksOf(String language) {
    if (_perLanguage) {
      return deckCatalog.catalogSet.unitOf(language)?.catalog.decks ??
          const <DeckEntry>[];
    }
    final catalog = _catalog;
    if (!identical(_allOfCatalog, catalog)) {
      _wholeAllOf.clear();
      _allOfCatalog = catalog;
    }
    final kept = _wholeAllOf[language];
    if (kept != null) return kept;
    return _wholeAllOf[language] = List<DeckEntry>.unmodifiable(<DeckEntry>[
      for (final entry in catalog.decks)
        if (entry.language.code == language) entry,
    ]);
  }

  /// The catalog as the learner has it: without the adult decks and the rude
  /// cards while Adult content is off, so that the counts, lessons, finished
  /// decks and the word sheet read one list (#628). No level keeps a deck or a
  /// card out of it (owner, 2026-11-16: everything is viewable and learnable).
  Catalog get _view {
    final adult = settings.adultContent;
    // One language at a time, each unit was scoped by its worker, and only a
    // change of the setting scopes a loaded unit again, that unit alone.
    if (_perLanguage) {
      return deckCatalog.catalogSet.scopedCatalog(adult: adult);
    }
    if (!identical(_adultOf, _catalog) || _adultOn != adult) {
      _adultOf = _catalog;
      _adultOn = adult;
      final watch = Stopwatch()..start();
      _adultScoped = _catalog.forAdult(adult: adult);
      marks?.record(
        'forAdult',
        watch.elapsedMilliseconds,
        extra: <String, Object?>{'adult': adult},
      );
    }
    return _adultScoped;
  }

  /// [catalogView] for what is about [language] alone, as the learner has it:
  /// read one language at a time, that language's unit (ADR-0062), the same
  /// catalog until the unit is read again, so that what is kept against it (a
  /// search index, the topics) stays while another language loads, and empty
  /// while the unit is not loaded (a screen of it reads the unit first,
  /// [ensureLoaded]). Read whole, the whole catalog.
  Catalog catalogOf(String language) {
    if (!_perLanguage) return _view;
    final unit = deckCatalog.catalogSet.unitOf(language);
    if (unit == null) return Catalog.empty;
    return unit.scopedFor(adult: settings.adultContent);
  }

  /// [catalogOf] with Adult content left as the files hold it, for the
  /// language's data files (facts, number rules, sounds, romanisation, script
  /// guides) which the setting never touches.
  Catalog _filesOf(String language) {
    if (!_perLanguage) return _catalog;
    return deckCatalog.catalogSet.unitOf(language)?.catalog ?? Catalog.empty;
  }

  /// The hidden decks a learner added from a search result, which are on the
  /// phone (D3): the only decks outside [decks] that Today's reviews and a
  /// deck's own page read. Never in the Decks tab's lists, the path,
  /// placement or the counts.
  List<DeckEntry> get addedHiddenDecks => _view.hidden;

  /// Whether [entry] is a culture or proverbs deck while culture items are
  /// off for its language: the path leaves it out of its counts (#2398).
  bool isSwitchedOff(DeckEntry entry) =>
      !settings.cultureFor(entry.language.code).items &&
      cultureGenres.contains(entry.deck.genre);

  /// Every deck file that did not parse, for the "couldn't read" rows. Read
  /// one language at a time, those of the languages whose units are read:
  /// the rows show a language's broken files once it is read.
  List<BrokenDeck> get brokenDecks => _catalog.broken;

  /// The theme each deck is taught under, by deck id: its own, or for a deck
  /// with none, such as grammar, that of a theme deck in its unit of the
  /// course's path. The Decks tab searches by it.
  Map<String, DeckTheme> get themesByDeck {
    final out = <String, DeckTheme>{};
    for (final code in <String>{for (final e in decks) e.language.code}) {
      for (final unit in courseUnits(code)) {
        final theme = unit.map(themeOf).nonNulls.firstOrNull;
        if (theme == null) continue;
        for (final entry in unit) {
          out[entry.id] = theme;
        }
      }
    }
    for (final entry in decks) {
      if (themeOf(entry) case final own?) out[entry.id] = own;
    }
    return out;
  }

  /// The facts that name [card], in [language]'s facts file, for the
  /// languages the learner knows, each with its text in them, best known
  /// first (#546): what the Facts section at the end of a card's sheet
  /// lists. Empty when none names the card.
  List<CardFact> factsNaming(Card card, LanguageInfo language) {
    final file = _filesOf(language.code).facts[language.code];
    if (file == null) return const <CardFact>[];
    final spoken = factLanguageChoices;
    return <CardFact>[
      for (final fact in factsNamingCard(file.facts, card.id, spoken: spoken))
        (fact: fact, texts: factTexts(fact, spoken)),
    ];
  }

  /// The languages Today's fact can be shown in (#926): those the learner
  /// knows, in their order, the app's among them ([knownLanguages]).
  List<String> get factLanguageChoices => knownLanguages;

  /// Those of [factLanguageChoices] whose box is checked.
  Set<String> get factLanguagesChecked =>
      checkedFactLanguages(factLanguageChoices, settings.factLanguages);

  /// A tap on [code]'s box of the fact card's menu; the last checked one
  /// stays checked.
  void toggleFactLanguage(String code) {
    settings.factLanguages = toggledFactLanguages(
      factLanguageChoices,
      settings.factLanguages,
      code,
    );
  }

  /// Today's fact for each language the profile learns that has facts
  /// (#48), with its text in each language the learner knows, best known
  /// first. Choosing one records it as shown today, after this call, so
  /// that it stays today's fact.
  List<TodayFact> todaysFacts() {
    final spoken = factLanguageChoices;
    final learned = <String, LanguageInfo>{
      for (final entry in profileDecks) entry.language.code: entry.language,
    };
    // A fact that names a card being studied comes first (#546): a card
    // with a schedule state that is not new, so answered in some skill.
    final studied = <String>{
      for (final key in progress.states.keys) key.cardId,
    };
    final today = <TodayFact>[];
    // Read one language at a time, Today shows the shown language's fact
    // alone (Plan-Lazy-Language-Loading, Q3), whichever units are read.
    final only = _perLanguage ? shownLanguage : null;
    for (final language in learned.values) {
      if (only != null && language.code != only) continue;
      final file = _filesOf(language.code).facts[language.code];
      if (file == null) continue;
      final shown = settings.factsShownFor(language.code);
      final fact = factForToday(
        file.facts,
        spoken: spoken,
        shownAt: shown,
        now: now(),
        studied: studied,
      );
      if (fact == null) continue;
      today.add((
        language: language,
        fact: fact,
        texts: shownFactTexts(fact, spoken, settings.factLanguages),
      ));
      final at = shown[fact.id];
      if (at == null || !isSameDay(at, now())) {
        final code = language.code;
        final id = fact.id;
        final when = now();
        Future<void>.microtask(() => settings.markFactShown(code, id, when));
      }
    }
    return today;
  }

  /// [deckById], or, for a deck whose layer is off the phone (ADR-0064), the
  /// same deck as another language teaches it: what a deck id kept in the
  /// settings still names.
  DeckEntry? deckStandingFor(String id) {
    final entry = deckById(id);
    if (entry != null) return entry;
    final core = coreIdOfDeck(id);
    if (core == null) return null;
    return decks.where((e) => coreIdOfDeck(e.id) == core).firstOrNull;
  }

  /// The path of [entry]'s own course (ADR-0013), or null if it has none.
  /// What is shown is [coursePathOf], which borrows decks.
  CoursePath? pathOf(DeckEntry entry) => _catalog.pathOf(entry);

  /// [language]'s course path as it is shown: explained in [native], else in
  /// [courseNative]'s language, each deck from the first of the course's
  /// languages that has it (ADR-0064). Null if it has no path, or no deck
  /// teaches it.
  CoursePath? coursePathOf(String language, {String? native}) {
    final use = native ?? courseNative(language);
    if (use == null) return null;
    return _catalog.coursePathOf(language, courseChain(language, use));
  }

  /// The decks of [language]'s course, the one method that answers it
  /// (ADR-0064): those explained in its language ([native], else
  /// [courseNative]'s), and those its path borrows from another. Of [from],
  /// else of [decksOf].
  List<DeckEntry> courseDecksOf(
    String language, {
    String? native,
    Iterable<DeckEntry>? from,
  }) {
    final use = native ?? courseNative(language);
    if (use == null) return <DeckEntry>[];
    final onPath =
        coursePathOf(language, native: use)?.deckIds.toSet() ??
        const <String>{};
    return <DeckEntry>[
      for (final entry in from ?? decksOf(language))
        if (entry.language.code == language &&
            (entry.deck.native.code == use || onPath.contains(entry.id)))
          entry,
    ];
  }

  /// The language [language]'s course is explained in, [native] or else
  /// [courseNative]'s, with its name; null if it has none.
  LanguageInfo? courseNativeInfo(String language, {String? native}) {
    final use = native ?? courseNative(language);
    if (use == null) return null;
    for (final option in madeIn(language)) {
      if (option.native.code == use) return option.native;
    }
    return null;
  }

  /// The language [entry] is explained in, when its course borrows it from
  /// another than its own (ADR-0064): what it is marked with, "in English".
  /// Null for any other deck.
  LanguageInfo? borrowedFrom(DeckEntry entry) {
    final language = entry.language.code;
    final use = courseNative(language);
    if (use == null || entry.deck.native.code == use) return null;
    return coursePathOf(language)?.unitOf(entry.id) == null
        ? null
        : entry.deck.native;
  }

  /// [language]'s own path (ADR-0036), shared by every native language it
  /// is taught from, with the units it plans and its regions; null if it
  /// has none.
  LanguagePath? languagePathOf(String language) =>
      _catalog.languagePaths[language];

  /// The decks in the languages the current profile learns, and of those,
  /// only the [shownLanguage]'s while one is chosen (#461): what Today
  /// teaches and reviews, so that its counts and its sessions agree.
  ///
  /// Each language's course decks ([courseDecksOf]) come first, then those
  /// taught from a language
  /// the learner speaks, best known first (#53); otherwise the catalog's
  /// order holds. A review takes a card shared across native languages from
  /// the first deck that has it, so it is shown as the course teaches it.
  List<DeckEntry> get profileDecks => derived<List<DeckEntry>>(
    'profileDecks',
    () => _learnedDecks(onlyShown: true),
  );

  List<DeckEntry> _learnedDecks({required bool onlyShown, String? language}) {
    final profile = currentProfile;
    final shown = language ?? (onlyShown ? shownLanguage : null);
    final mine = <DeckEntry>[
      // The hidden decks a learner added join Today's reviews (D3).
      for (final entry in drillDecks)
        if (profile.learns(entry.language.code) &&
            LanguageChoice.shows(shown, entry.language.code))
          entry,
    ];
    final taught = <String>{
      for (final code in <String>{for (final e in mine) e.language.code})
        for (final e in courseDecksOf(code, from: mine)) e.id,
    };
    int rank(DeckEntry e) => taught.contains(e.id)
        ? -1
        : settings.rankOf(e.deck.native.code) ??
              settings.spokenLanguages.length;
    final byRank = mine.indexed.toList()
      ..sort((a, b) {
        final order = rank(a.$2).compareTo(rank(b.$2));
        return order != 0 ? order : a.$1.compareTo(b.$1);
      });
    return <DeckEntry>[for (final (_, entry) in byRank) entry];
  }

  /// What the language's chip shows: its icon, else the glyph of its first
  /// deck (ADR-0027), from the directory and not from a scan of the decks.
  String glyphOf(LanguageInfo language) {
    if (language.icon case final icon?) return icon;
    if (!_perLanguage) {
      // Read whole, the first deck's glyph is a short scan, and no summary
      // has to be worked out for it.
      for (final entry in decks) {
        if (entry.language.code == language.code) {
          return entry.language.icon ?? entry.glyph;
        }
      }
      return '';
    }
    return summaryOf(language.code)?.glyph ?? '';
  }

  /// The ids of the decks the learner has for [language]: those a deck list
  /// shows, with the adult decks only while Adult content is on. For what
  /// names the decks a placement replaces, from the directory.
  Set<String> deckIdsOf(String language) {
    final summary = summaryOf(language);
    if (summary == null) return const <String>{};
    final adult = settings.adultContent;
    return <String>{
      for (final deck in summary.decks)
        if (!deck.hidden && (adult || !deck.adult)) deck.id,
    };
  }

  /// How many decks the learner added themselves (not bundled, not private),
  /// across every language: "Your decks" on the Languages page.
  int get ownDeckCount {
    if (!_perLanguage) {
      return decks.where((entry) => !entry.bundled && !entry.private).length;
    }
    final adult = settings.adultContent;
    var count = 0;
    for (final language in languages) {
      final summary = summaryOf(language.code);
      if (summary == null) continue;
      for (final deck in summary.decks) {
        if (!deck.hidden &&
            (adult || !deck.adult) &&
            !deck.bundled &&
            !deck.private) {
          count++;
        }
      }
    }
    return count;
  }

  /// What a figure for [language] in [learnedCache] is worked out from: the
  /// log's version for the language, what its decks are (the files' digest
  /// of the summary, or read whole the catalog itself) and the course the
  /// learner is taught from. A restore or an import touches every language's
  /// version, so every kept figure is stale after one.
  LearnedStamp learnedStampOf(String language) {
    final Object content = _perLanguage
        ? summaryOf(language)?.stamp.filesDigest ?? ''
        : identityHashCode(_view);
    return (progress.versionOf(language), content, courseNative(language));
  }

  /// Works out [language]'s figures in the background, for a language whose
  /// unit is not loaded and whose kept figure is stale or missing: reads its
  /// unit in a worker, works the figures out, keeps them and lets the unit go
  /// again unless it is the shown language. One at a time, as every read is.
  /// Does nothing when the catalog is read whole, where every unit is loaded.
  void queueLearnedRefresh(String language) {
    if (!_perLanguage || _disposed) return;
    // A unit that failed to read is not read again for this: its figures stay
    // as they were until the learner opens the language and retries.
    final phase = deckCatalog.catalogSet.loadOf(language).phase;
    if (phase == LoadPhase.failed || !_learnedPending.add(language)) return;
    unawaited(_refreshLearned(language));
  }

  /// Whether [code]'s lessons, decks and numbers show, given the
  /// [shownLanguage].
  bool showsLanguage(String code) => LanguageChoice.shows(shownLanguage, code);

  /// Whether Progress counts every language together (#528). Never: the
  /// All button was removed (owner, 2026-11-16), so a stored `progress_all`
  /// is ignored. The setting stays only so old stores restore without a
  /// migration.
  bool get progressShowsAll => false;
}
