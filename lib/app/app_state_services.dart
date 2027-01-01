part of 'app_state.dart';

/// The home widget, reminders, a restored backup and the first-run records.
extension AppStateServices on AppState {
  /// Each language the profile learns with its cards due today and by the end
  /// of tomorrow, for the medium home-screen widget. Counted from the log
  /// alone, as [hasDueInLog] and [dueForecast] count, so no language is
  /// loaded for it, and a language with no card due is left out.
  List<HomeWidgetLanguageDue> _homeWidgetLanguages(DateTime at) {
    final modes = _modes(ignorePauses: true);
    final leeches = progress.leechEffects;
    final profile = currentProfile;
    final asked = _askedByLog(<String>{
      for (final language in languages)
        if (profile.learns(language.code)) language.code,
    });
    final result = <HomeWidgetLanguageDue>[];
    for (final language in languages) {
      if (!profile.learns(language.code)) continue;
      final due = progress.dueByDay(
        at,
        days: 2,
        counts: (key) =>
            languageOfId(key.cardId) == language.code &&
            asked(key) &&
            modes.contains(key.mode) &&
            !leeches.isSetAside(key),
      );
      if (due[1] <= 0) continue;
      result.add(
        HomeWidgetLanguageDue(
          code: language.code,
          name: language.name,
          dueToday: due[0],
          dueNext: due[1],
        ),
      );
    }
    return result;
  }

  /// The learner tapped a reminder: Today opens, and the shown language is
  /// read first when it is not loaded yet (one language at a time,
  /// ADR-0062), so that Today plans from its cards. Never throws.
  Future<void> reminderOpened() async {
    shellTab.value = ShellTab.today;
    final shown = shownLanguage;
    if (shown != null) await ensureLoaded(shown);
  }

  /// [LanguageMigration.migrateLanguages], after reading the courses whose
  /// level it takes from their placed decks: read one language at a time,
  /// only the shown one is loaded (ADR-0062). What is read here is let go.
  /// Runs at once, with nothing to wait for, when nothing is to be read.
  Future<void> _migrateLanguages() async {
    final read = <String>[];
    if (_perLanguage) {
      final set = deckCatalog.catalogSet;
      set.adult = settings.adultContent;
      for (final code in coursesLevelledByPlacement) {
        if (set.loadOf(code).isLoaded || !_onPhone(code)) continue;
        try {
          await set.ensureLoaded(code);
          read.add(code);
        } on Object {
          // Told in the log by the catalog set: its level waits.
        }
      }
      // What was worked out as placed before these were read.
      if (read.isNotEmpty) _forgetPending();
    }
    migrateLanguages();
    for (final code in read) {
      if (code != shownLanguage) deckCatalog.catalogSet.drop(code);
    }
  }

  Future<IntroEvidence> _introEvidence() async {
    final practised = <String>{
      for (final event in progress.log) languageOfId(event.deckId),
    };
    // A course whose level offer is still queued has not started.
    final started = <String>{...learningCodes, ...practised}
      ..removeAll(settings.placementOffers);
    return IntroEvidence(
      answered: progress.log.practised.isNotEmpty,
      started: started,
      setUp: settings.learningChosen,
      reviewing:
          settings.reviewDecks ||
          settings.raterCode != null ||
          settings.reviewerKey != null ||
          settings.reviewIntroShown,
      reminder:
          settings.reminder ||
          settings.reminderTime != SettingsNotifier.defaultReminderTime,
      hardCards:
          <String>{
            for (final leech in progress.index.leeches()) leech.key.cardId,
          }.length >=
          kHardCards,
      readingWithoutLatin: await _readingWithoutLatin(started, practised),
      backup: await backups.hasOneOfTheirs(),
      handMinutes: <String>{
        for (final code in started)
          if (settings.dailyMinutesFor(code) != DailyBudget.defaultMinutes)
            code,
      },
    );
  }

  /// The courses among [started] that need no offer to hide the Latin
  /// readings: hidden already, or a script already learnt. Read one language
  /// at a time, a course that was [practised] is read for this and let go.
  Future<Set<String>> _readingWithoutLatin(
    Set<String> started,
    Set<String> practised,
  ) async {
    if (!settings.showRomanisation) return started;
    final done = <String>{};
    for (final code in started.intersection(practised)) {
      // A course with no letter decks has no script to have learnt, and is
      // not read for this.
      if (deckDownloads?.index?.language(code)?.scriptDecks == false) continue;
      var read = false;
      if (_perLanguage) {
        final set = deckCatalog.catalogSet;
        if (!set.loadOf(code).isLoaded) {
          if (!_onPhone(code)) continue;
          try {
            await set.ensureLoaded(code);
          } on Object {
            continue; // Told in the log by the catalog set.
          }
          read = true;
          _forgetPending();
        }
      }
      if (courseUnits(code).any(isScriptUnit) && scriptLearned(code)) {
        done.add(code);
      }
      if (read && code != shownLanguage) deckCatalog.catalogSet.drop(code);
    }
    return done;
  }

  /// The wallpaper colour the themes are made from: set only while the
  /// learner has Wallpaper colours on and the phone gives one. Null means
  /// the chosen seed colour applies, as it does on every phone without a
  /// palette, whatever a restored backup says.
  Color? get wallpaperInUse =>
      features.isAvailable(Feature.dynamicColour) && settings.dynamicColour
      ? wallpaper.seed
      : null;
}
