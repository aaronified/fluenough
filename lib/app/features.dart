/// Everything the design draws, and which of it this version can do.
///
/// The UI is built from the design as a whole (docs/adr/0008). A feature
/// whose backend has not landed is still built and shown, disabled, with a
/// "Feature incoming" badge; see `IncomingFeature` in
/// `lib/ui/widgets/incoming.dart`. This file is the single switch.
///
/// **To turn a feature on**, the PR that lands its backend adds it to
/// [Feature.available] — a one-line diff in a file nobody else edits — and
/// adds a widget test showing the screen working live.
///
/// This is interface policy, which is why it lives in `lib/app` and not in
/// `lib/core`.
enum Feature {
  // Drills.
  drillRecognition(10),
  drillProduction(11),
  drillListening(13),
  drillSpeaking(89),
  drillGrammar(2),
  drillPair(31),
  drillReading(98),
  translitInput(47),

  // Today.
  dailyFacts(48),
  // The Situations card: cheatsheets of key phrases for everyday moments.
  situations(724),

  // The Decks tab's path: newer decks downloaded, hours left in the decks
  // written so far and hours spent, and
  // books, films and songs beyond the course.
  deckUpdates(210),
  hoursLeft(227),
  beyondCourse(215),

  // Data.
  persistence(5),
  stats(18),
  leeches(19),
  logExport(20),
  logImport(20),
  cloudBackup(112),
  // Backing up to one file on the phone, the recent list, and the backup an
  // app update makes (#470, docs/BACKUP-FORMAT.md).
  localBackup(470),
  // Restoring from a backup: replaces the append-only review log, the one
  // logged exception to AGENTS.md rule 9 (owner, 2026-10-17, #470).
  localRestore(470),

  // Adding decks.
  importFile(22),
  importUrl(22),
  importCsv(0),
  // Your decks: the deck template (#495). Sending a deck to the project was
  // retired by the private languages plan (owner, 2026-11-06, #1017).
  deckTemplates(495),
  // Private languages (#1017): a package exported, a course downloaded to
  // change, and a starter package.
  privateExport(1017),
  privateDownload(1017),
  privateStarter(1017),

  // Feedback: support, bug reports and feedback by mail. Until it is on,
  // every report button opens a new GitHub issue instead.
  feedbackMail(160),

  // The app's own log, its section in Settings, and the box that attaches
  // it to a report.
  logs(162),

  // Settings.
  reminder(90),
  // The Android home-screen widget (#108): cards due and the streak.
  homeWidget(108),
  uiLanguage(46),
  // Settings > Voices opens the phone's text-to-speech settings, through
  // the app's own platform channel (lib/app/system_settings.dart).
  voiceSettingsLink(0),

  // Appearance.
  appearance(15),
  colourSeeds(0),
  dynamicColour(0),
  contrast(26),
  cardSize(26),

  // Profiles.
  profiles(204),
  pinLock(204),
  deleteProfile(204);

  const Feature(this.issue);

  /// The issue whose PR turns this feature on, or, for a feature that is
  /// already on, the issue that asked for it.
  ///
  /// 0 means no issue exists yet. That is allowed only for the features the
  /// UI plan lists as having none — profiles and PINs, colour seeds and
  /// wallpaper colours, in-app CSV import, and the voice settings link, which
  /// was built without one — and `test/app/features_test.dart` holds the
  /// list.
  final int issue;

  /// What this version ships switched on.
  ///
  /// The recognition, production and listening drills run on the bundled
  /// decks through `DeckParser`, `AnswerGrader` and in-memory FSRS. Everything
  /// else waits for its backend.
  static const Set<Feature> available = <Feature>{
    Feature.drillRecognition,
    Feature.drillProduction,
    Feature.drillListening,
    Feature.drillGrammar,
    Feature.drillSpeaking,
    Feature.drillReading,
    Feature.translitInput,
    Feature.persistence,
    Feature.appearance,
    Feature.colourSeeds,
    Feature.dynamicColour,
    Feature.contrast,
    Feature.cardSize,
    Feature.stats,
    Feature.leeches,
    Feature.dailyFacts,
    Feature.situations,
    Feature.logExport,
    Feature.logImport,
    Feature.localBackup,
    Feature.localRestore,
    Feature.importFile,
    Feature.importUrl,
    Feature.deckTemplates,
    Feature.privateExport,
    Feature.privateDownload,
    Feature.privateStarter,
    Feature.voiceSettingsLink,
    Feature.feedbackMail,
    Feature.logs,
    Feature.hoursLeft,
    Feature.deckUpdates,
    Feature.reminder,
    Feature.homeWidget,
    Feature.uiLanguage,
  };
}

/// Which [Feature]s are switched on, read by widgets through `AppState`.
///
/// Production uses [FeatureRegistry.shipped]. Tests and the debug gallery use
/// [FeatureRegistry.all] to see every screen live, or [FeatureRegistry.only]
/// to pin a state.
class FeatureRegistry {
  const FeatureRegistry.only(this._on) : _browser = false;

  /// What this version ships: [Feature.available].
  const FeatureRegistry.shipped() : _on = Feature.available, _browser = false;

  /// Every feature on, as if every backend had landed.
  FeatureRegistry.all()
    : _on = Set<Feature>.unmodifiable(Feature.values),
      _browser = false;

  /// What the web build ships (`lib/main_web.dart`): the same features, in a
  /// browser, which has no notifications and no APK to install. A row for
  /// what a browser cannot do at all is not drawn ([hasNotifications],
  /// [hasApkUpdates]), unlike an incoming feature, which is shown disabled.
  const FeatureRegistry.web() : _on = Feature.available, _browser = true;

  final Set<Feature> _on;
  final bool _browser;

  bool isAvailable(Feature feature) =>
      // A reminder setting restored from an Android backup must not make the
      // service schedule a notification a browser cannot show.
      (feature != Feature.reminder || hasNotifications) &&
      (feature != Feature.homeWidget || !_browser) &&
      _on.contains(feature);

  /// Built but not yet switched on: shown disabled, with a badge.
  bool isIncoming(Feature feature) => !isAvailable(feature);

  /// Whether the app runs in a browser, where words that name "your phone"
  /// or Android's settings name the browser instead.
  bool get inBrowser => _browser;

  /// Whether the platform can show the daily reminder's notifications. A
  /// browser tab cannot fire one at a set time with the page closed, so the
  /// web build draws no Reminders row and no switch (owner, 2026-11-05).
  bool get hasNotifications => !_browser;

  /// Whether the app updates itself by downloading an APK. The web build is
  /// updated by its service worker, so it draws no Updates row.
  bool get hasApkUpdates => !_browser;
}
