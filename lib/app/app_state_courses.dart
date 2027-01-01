part of 'app_state.dart';

/// A course: the language it is taught from, its units and its scripts.
extension AppStateCourses on AppState {
  /// The languages the learner may have [language]'s course explained in,
  /// each with its coverage (ADR-0036, ADR-0064): those it is made in
  /// ([CourseExplaining.madeIn]) that the learner speaks, or, when they speak
  /// none of them, every one. Empty if no deck teaches [language].
  List<NativeOption> nativeOptions(String language) {
    // From the index and the language's summary in the directory: no unit is
    // read for it (ADR-0062).
    final options = madeIn(language);
    final spoken = <NativeOption>[
      for (final option in options)
        if (settings.rankOf(option.native.code) != null) option,
    ];
    return spoken.isEmpty ? options : spoken;
  }

  /// Whether to ask the learner which language to learn [language] from:
  /// more than one they speak teaches it, and they have not chosen among
  /// these. Asked on opening the course the first time, and once more when
  /// a native language starts teaching a course already chosen for; never
  /// again for the same choice.
  bool needsNativeChoice(String language) {
    if (!offersNativeChoice(language)) return false;
    final offered = settings.nativesOffered(language);
    return settings.courseNative(language) == null ||
        nativeOptions(language).any((o) => !offered.contains(o.native.code));
  }

  /// Whether the learner has a choice of languages to learn [language]
  /// from: more than one they speak teaches it. Settings then offers
  /// "Learn Telugu from".
  bool offersNativeChoice(String language) {
    final options = nativeOptions(language);
    return options.length > 1 &&
        options.every((o) => settings.rankOf(o.native.code) != null);
  }

  /// Records that the learner chose [native] to explain [language]'s course,
  /// among the options offered now: their own choice, and what it is shown
  /// in. A course on the phone without all of that language's files goes on
  /// as it is until they have arrived ([SettingsNotifier.courseNext]), and
  /// choosing the language it is in keeps it.
  void chooseNative(String language, String native) {
    final offered = <String>[
      for (final option in nativeOptions(language)) option.native.code,
    ];
    settings.setCourseNative(language, native, offered: offered);
    showCourseIn(language, native, offered: offered);
  }

  /// Shows [language]'s course in [native], of [offered], or has it wait for
  /// that language's files, which are then downloaded. Not the learner's own
  /// choice for the course ([chooseNative]).
  void showCourseIn(
    String language,
    String native, {
    required List<String> offered,
  }) {
    if (_mustWaitFor(language, native)) {
      settings.setCourseNext(language, native);
    } else {
      settings.setCourseUse(language, native, offered: offered);
    }
    unawaited(_fetchNative(language, native));
  }

  /// Whether [language]'s course, on the phone and shown in another, lacks
  /// files of [native].
  bool _mustWaitFor(String language, String native) {
    final downloads = deckDownloads;
    final use = settings.courseUse(language);
    return downloads != null &&
        use != null &&
        use != native &&
        downloads.hasDecks(language) &&
        downloads.missingIn(language, courseChain(language, native)).isNotEmpty;
  }

  /// Downloads what [language]'s course lacks once the learner chose [native]
  /// for it, then settles it. A course not downloaded yet is left to its own
  /// download, and a paused one stays paused.
  Future<void> _fetchNative(String language, String native) async {
    final downloads = deckDownloads;
    if (downloads != null &&
        downloads.hasDecks(language) &&
        !downloads.isPaused(language) &&
        (settings.courseNext(language) != null ||
            !nativesOnPhone(language).contains(native))) {
      await downloads.downloadRest(language, settings.spokenLanguages);
    }
    await settleDownloads();
  }

  /// The units of [language]'s course, in teaching order: the course
  /// explained in [courseNative]'s language, or [native] where given, a unit
  /// not written in it taught from another ([courseDecksOf]). Its path's
  /// units, or without a path each deck as a unit, in catalog order; a deck
  /// its path leaves out follows as a unit of its own. Without its alphabet,
  /// the decks the path marks as needing it are left out. Empty if no deck
  /// teaches [language]. Whether the profile learns it does not matter:
  /// placement asks before it does.
  ///
  /// [alphabet] overrides whether the alphabet is learned, [scripts] which
  /// scripts are (over [alphabet]), and [native] which language explains it,
  /// for placement, which asks before any is saved.
  List<List<DeckEntry>> courseUnits(
    String language, {
    bool? alphabet,
    Set<String>? scripts,
    String? native,
  }) {
    final teaching = <DeckEntry>[
      for (final entry in decks)
        if (entry.language.code == language) entry,
    ];
    if (teaching.isEmpty) return const <List<DeckEntry>>[];
    final use = native ?? courseNative(language);
    if (use == null) return const <List<DeckEntry>>[];
    final path = coursePathOf(language, native: use);
    final course = courseDecksOf(language, native: use, from: teaching);
    // Learned without its alphabet, the course leaves out the decks that
    // need it; with several scripts, those of each script not learned.
    if (path != null) {
      course.removeWhere(
        (e) =>
            path.alphabet.contains(e.id) &&
            (!learnsScriptOf(
                  e.language,
                  alphabet: alphabet,
                  scripts: scripts,
                ) ||
                _teachesKnownLetters(e)),
      );
    }
    final byId = <String, DeckEntry>{for (final e in course) e.id: e};
    return <List<DeckEntry>>[
      if (path != null)
        for (final unit in path.units)
          if (<DeckEntry>[for (final id in unit) ?byId[id]] case final found
              when found.isNotEmpty)
            found,
      for (final entry in course)
        if (path?.unitOf(entry.id) == null) <DeckEntry>[entry],
    ];
  }

  /// Whether [entry] needs an alphabet the learner is not learning: its
  /// course leaves it out (#47), as it does a letter deck of a script whose
  /// letters they know. It can still be opened and studied.
  bool leavesOut(DeckEntry entry) =>
      needsAlphabet(entry) &&
      (!learnsScriptOf(entry.language) || _teachesKnownLetters(entry));

  /// Whether [entry], one of the decks that need the alphabet, teaches letters
  /// the learner reads and writes well. A passage deck among them teaches
  /// none: it needs the script, and is read.
  bool _teachesKnownLetters(DeckEntry entry) =>
      entry.deck.kind != DeckKind.reading &&
      lessonRulesOf(entry.language.code).knowsLetters(entry.language.script);

  /// The script whose letters [entry] teaches, where it is one of its
  /// course's letter decks; null for any other deck, a passage deck listed
  /// with them included, which the Read switch governs.
  String? letterScriptOf(DeckEntry entry) =>
      needsAlphabet(entry) && entry.deck.kind != DeckKind.reading
      ? entry.language.script
      : null;

  /// The script [code]'s course starts with: the one most of its decks use.
  String primaryScript(String code) {
    // Read one language at a time, a language whose unit is not read has no
    // deck to count: its summary holds the answer (ADR-0062).
    if (_perLanguage && !languageLoad(code).isLoaded) {
      final summary = summaryOf(code);
      if (summary != null) return summary.primaryScript;
    }
    // The script most of the course's decks are written in: a deck in the
    // second script lists that script first, so the first deck found could
    // be one of those.
    final counts = <String, int>{};
    for (final entry in decks) {
      if (entry.language.code != code) continue;
      final language = entry.language;
      // A deck written in kanji lists kana beside it and is read on top of
      // kana (ADR-0053): it counts for the kana the course starts with, so
      // that a Japanese course with more kanji decks than kana ones is
      // still learned in kana by default.
      final script =
          language.script == kanjiScript &&
              language.allScripts.contains(kanaScript)
          ? kanaScript
          : language.script;
      counts[script] = (counts[script] ?? 0) + 1;
    }
    if (counts.isEmpty) return 'latin';
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Whether the learner learns the script [language] is written in here:
  /// a script deck's own (#623), so a Devanagari reader learning
  /// Perso-Arabic skips the Devanagari script units. A script the language
  /// does not list follows whether the alphabet is learned at all.
  ///
  /// [alphabet] overrides whether the alphabet is learned, for placement,
  /// which asks before it saves: true means the scripts chosen, or the
  /// primary script where none is stored, never every script. [scripts]
  /// overrides both: the scripts chosen and not saved yet.
  bool learnsScriptOf(
    LanguageInfo language, {
    bool? alphabet,
    Set<String>? scripts,
  }) {
    final code = language.code;
    final listed = _courseScripts(language);
    if (!listed.contains(language.script)) {
      if (scripts != null) return scripts.isNotEmpty;
      return alphabet ?? settings.learnsAlphabet(code);
    }
    return scriptsLearnedOf(
      code,
      alphabet: alphabet,
      scripts: scripts,
    ).contains(language.script);
  }

  /// The scripts [code] is learned in: [scripts] where given; else as
  /// [alphabet] says, where given (see [learnsScriptOf]); else as saved.
  Set<String> scriptsLearnedOf(
    String code, {
    bool? alphabet,
    Set<String>? scripts,
  }) {
    if (scripts != null) return scripts;
    final primary = primaryScript(code);
    if (alphabet == null) {
      return settings.scriptsLearned(code, primary: primary);
    }
    if (!alphabet) return const <String>{};
    final chosen = settings.hasScriptsChosen(code)
        ? settings.scriptsLearned(code, primary: primary)
        : const <String>{};
    return chosen.isEmpty ? <String>{primary} : chosen;
  }

  /// [language]'s scripts, in course order: its course's primary first.
  Set<String> _courseScripts(LanguageInfo language) => <String>{
    primaryScript(language.code),
    ...language.allScripts,
  };

  /// The scripts the learner reads through the languages they know (#554,
  /// Languages I know): a script answered for a language by name
  /// (`hi:perso_arabic`), and a language's own script answered by its code
  /// alone, as its decks, or else the deck index, name it.
  Set<String> get scriptsReadKnown => scriptReadersKnown.keys.toSet();

  /// The languages the learner knows that they read each script through,
  /// by code, in the order answered: the script pills say it (Read known), and
  /// placement checks a script only where one does (#481).
  Map<String, List<String>> get scriptReadersKnown {
    final readers = <String, List<String>>{};
    for (final MapEntry(:key, :value) in settings.scriptsRead.entries) {
      if (!value) continue;
      final parts = key.split(':');
      final script = parts.length == 2 ? parts[1] : ownScriptOf(key);
      if (script == null) continue;
      readers.putIfAbsent(script, () => <String>[]).add(parts.first);
    }
    // The Latin script is read through English (#926), where that is assumed,
    // and the app's own script through the app's language: an older answer
    // that it is not read counts only while a course of that language goes.
    final app = appLanguageCode;
    if (assumesEnglish(app)) {
      readers.putIfAbsent(latinScript, () => <String>[englishCode]);
    }
    if (interfaceScripts[app] case final script?
        when settings.scriptsRead[app] != false ||
            !learningCodes.contains(app)) {
      readers.putIfAbsent(script, () => <String>[app]);
    }
    return readers;
  }

  /// The script [code] is written in first: its decks', or the deck
  /// index's for a language with none on the phone. Null if neither knows.
  String? ownScriptOf(String code) {
    if (decks.any((e) => e.language.code == code) ||
        (_perLanguage && summaryOf(code) != null)) {
      return primaryScript(code);
    }
    for (final language
        in deckDownloads?.index?.languages ?? const <IndexLanguage>[]) {
      if (language.code == code) return language.script;
    }
    return null;
  }

  /// The scripts [language]'s cards are shown in, in course order: those
  /// learned; for a language written in several but learned in none, those
  /// the learner reads already through a language they know, which need not
  /// be learned to be read (owner, 2026-10-20). A language written in one
  /// script and learned without it shows none, as before.
  List<String> _shownScripts(LanguageInfo language, {Set<String>? scripts}) {
    var learned = learnedScripts(language, scripts: scripts);
    if (scripts == null) {
      // Cards are shown in the scripts whose Read is on, where any is.
      final read = <String>[
        ...learned.where(lessonRulesOf(language.code).readsIn),
      ];
      if (read.isNotEmpty) learned = read;
    }
    final all = _courseScripts(language);
    if (learned.isNotEmpty || all.length < 2) return learned;
    final read = scriptsReadKnown;
    return <String>[
      for (final script in all)
        if (read.contains(script)) script,
    ];
  }

  /// Whether [language]'s cards show their reading first (#47): the
  /// learner learns none of its scripts and reads none of them already
  /// ([_shownScripts]). What drills and placement both ask; [scripts] as
  /// for [learnedScripts].
  bool readsFirst(LanguageInfo language, {Set<String>? scripts}) =>
      _shownScripts(language, scripts: scripts).isEmpty;

  /// The other spellings of [card] to show beneath [targetShown]'s, smaller
  /// (#623): each script the learner learns or reads already that the card
  /// has a spelling in and that is not the main text's (owner, 2026-11-22).
  /// None for a card or a course with one script. [scripts] as for
  /// [learnedScripts].
  List<({String text, LanguageInfo language})> otherSpellings(
    Card card,
    LanguageInfo language, {
    Set<String>? scripts,
  }) => _otherSpellings(card.targetIn, language, scripts: scripts);

  /// [otherSpellings] of an example sentence (`target_scripts`, ADR-0053):
  /// the kana line under a Japanese example written in kanji.
  List<({String text, LanguageInfo language})> exampleOtherSpellings(
    CardExample example,
    LanguageInfo language, {
    Set<String>? scripts,
  }) => _otherSpellings(example.targetIn, language, scripts: scripts);

  List<({String text, LanguageInfo language})> _otherSpellings(
    String? Function(String script, {required String firstScript}) spelling,
    LanguageInfo language, {
    Set<String>? scripts,
  }) {
    final first = language.script;
    final all = _courseScripts(language);
    if (all.length < 2) {
      return const <({String text, LanguageInfo language})>[];
    }
    // Every script the learner learns or already reads (owner, 2026-11-22),
    // in course order, whether or not the main text is in the primary one.
    final learned = learnedScripts(language, scripts: scripts);
    final read = scriptsReadKnown;
    final main = _mainScript(spelling, language, scripts: scripts);
    return <({String text, LanguageInfo language})>[
      for (final script in all)
        if (script != main &&
            (learned.contains(script) || read.contains(script)))
          if (spelling(script, firstScript: first) case final text?)
            (text: text, language: language.inScript(script)),
    ];
  }

  /// How [card] is shown as [language]'s text: the learner's script and
  /// that script's language, which draws it in its direction (#623). The
  /// card's own target and [language] unless they learn only another
  /// script (or, learning none, read only another), and the card has its
  /// spelling in it. [scripts] as for [learnedScripts].
  ({String text, LanguageInfo language}) targetShown(
    Card card,
    LanguageInfo language, {
    Set<String>? scripts,
  }) => _spellingShown(card.target, card.targetIn, language, scripts: scripts);

  /// [targetShown] of an example sentence (ADR-0053).
  ({String text, LanguageInfo language}) exampleShown(
    CardExample example,
    LanguageInfo language, {
    Set<String>? scripts,
  }) => _spellingShown(
    example.target,
    example.targetIn,
    language,
    scripts: scripts,
  );

  ({String text, LanguageInfo language}) _spellingShown(
    String target,
    String? Function(String script, {required String firstScript}) spelling,
    LanguageInfo language, {
    Set<String>? scripts,
  }) {
    final first = language.script;
    final shown = _shownScripts(language, scripts: scripts);
    if (shown.isEmpty || shown.contains(first)) {
      return (text: target, language: language);
    }
    for (final script in shown) {
      if (spelling(script, firstScript: first) case final text?) {
        return (text: text, language: language.inScript(script));
      }
    }
    return (text: target, language: language);
  }

  /// Whether the learner is past [language]'s script units: the first run
  /// of script units on its path ([isScriptUnit]), each letter deck in them
  /// finished or placed.
  /// Until then typed answers start in Latin letters and count in full. True
  /// for a course with no such units.
  bool scriptLearned(String language) {
    // The script units of the scripts learned (#623): one skipped is not
    // waited for.
    final units = courseUnits(language);
    if (units.isEmpty || coursePathOf(language) == null) return true;
    final start = units.indexWhere(isScriptUnit);
    if (start < 0) return true;
    for (final unit in units.skip(start)) {
      if (!isScriptUnit(unit)) break;
      // A passage beside the letters is not waited for.
      if (!unit.every((e) => letterScriptOf(e) == null || isFinished(e))) {
        return false;
      }
    }
    return true;
  }
}
