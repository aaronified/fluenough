import 'dart:async';
import 'dart:math';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../core/data/course_path.dart';
import '../core/placement/item_registry.dart' show RegItem;
import '../core/widget/home_widget_summary.dart';
import '../core/private/private_ids.dart' show coreIdOfDeck, languageOfId;
import 'achievements_holder.dart';
import 'blob_store.dart';
import 'interface_locale.dart';
import 'dictionary_service.dart';
import 'placement_bank.dart';
import '../core/feedback/report.dart';
import '../core/haptics/haptic.dart';
import '../core/languages/language_skills.dart';
import '../core/logs/log_entry.dart';
import '../core/models/card.dart';
import '../core/models/card_set.dart';
import '../core/models/deck.dart';
import '../core/models/drill_mode.dart';
import '../core/models/number_rules.dart';
import '../core/models/reading.dart';
import '../core/models/romanisation.dart';
import '../core/models/script_guide.dart';
import '../core/models/sound_contrasts.dart';
import '../core/notes/note_rotation.dart';
import '../core/numbers/number_practice.dart';
import '../core/onboarding/intros.dart';
import '../core/onboarding/pace.dart';
import '../core/scheduling/lesson_rules.dart';
import '../core/scheduling/picture_choice.dart';
import '../core/scheduling/placed_review.dart';
import '../core/scheduling/placement_withdrawal.dart' show momentOf;
import '../core/scheduling/daily_budget.dart';
import '../core/scheduling/daily_timer.dart';
import '../core/scheduling/script_split.dart';
import '../core/scheduling/skill_map.dart';
import '../core/scheduling/session_queue.dart';
import '../core/scheduling/study_hours.dart';
import '../core/network/network_probe.dart';
import '../core/sound/sound_check.dart';
import '../core/speech/asr/asr_pack_installer.dart';
import '../core/speech/speech_engine.dart';
import '../core/tts/clip_player.dart';
import '../core/tts/tts_engine.dart';
import '../core/tts/volume_monitor.dart';
import '../core/updates/apk_install.dart';
import '../core/updates/release_check.dart';
import '../core/updates/release_notes.dart';
import '../core/data/themes.dart';
import '../core/grading/synonym_sets.dart';
import '../core/decks/adult_gate.dart';
import '../core/decks/language_summary.dart'
    show LanguageSummary, SummaryStamp, skillMapOf;
import '../core/decks/language_unit.dart' show isSharedUnitPath;
import '../core/models/fact.dart';
import '../core/models/situation.dart';
import '../core/scheduling/ability.dart';
import '../core/scheduling/daily_fact.dart';
import '../core/scheduling/learn_sequence.dart';
import '../core/scheduling/lesson.dart';
import '../core/scheduling/lesson_sets.dart';
import 'added_decks.dart';
import '../core/decks/deck_index.dart';
import '../core/decks/deck_link.dart';
import 'app_log.dart';
import 'recommendation_progress.dart';
import 'recommendation_questions.dart';
import '../core/decks/weave.dart' show cultureGenres;
import 'card_media.dart';
import 'card_sets.dart';
import 'unlocks.dart';
import 'daily_plan.dart';
import '../core/decks/ipa_course.dart';
import '../core/decks/script_fonts.dart';
import 'catalog_set.dart';
import 'deck_catalog.dart';
import 'private_languages.dart';
import 'private_store.dart';
import 'deck_downloads.dart';
import 'font_check.dart';
import 'deck_import.dart';
import 'features.dart';
import 'haptics.dart';
import 'course_explaining.dart';
import 'language_choice.dart';
import 'language_migration.dart';
import 'language_offer.dart' show learnedFiguresOf;
import 'language_unit_job.dart' show summariseLanguage;
import 'learned_cache.dart';
import 'language_skills.dart';
import 'links.dart';
import 'log_files.dart';
import 'mail_share.dart';
import 'fsrs_tuner.dart';
import 'database_progress.dart';
import 'memory_progress.dart';
import 'startup_language.dart';
import 'startup_marks.dart';
import 'pacing.dart';
import '../features/stats/progress_numbers.dart';
import 'profile.dart';
import 'queue_counts.dart';
import 'home_widget_gateway.dart';
import 'home_widget_service.dart';
import 'home_widget_words.dart';
import 'reminder_scheduler.dart';
import 'reminder_service.dart';
import 'reminder_words.dart';
import 'repository_decks.dart';
import 'backup_files.dart';
import 'backup_store.dart';
import 'backups.dart';
import 'review_tests.dart';
import 'reviewing.dart';
import 'session.dart';
import 'settings.dart';
import 'shell_tab.dart';
import 'synonym_loader.dart';
import 'skill.dart';
import 'today_summary.dart';
import 'system_settings.dart';
import 'update_checker.dart';
import 'wallpaper_colours.dart';
import 'web_install.dart';

/// A native language that teaches a course, as the learner is offered it
/// (ADR-0036): the language, and how many of the language's written units
/// its decks teach, of how many. Both are null for a language with no
/// path, where coverage is not defined.
typedef NativeOption = ({LanguageInfo native, int? covered, int? total});

/// The current time. Injected so that tests and the gallery can fix it.
typedef Clock = DateTime Function();

/// A language the learner can choose to learn: from the decks on GitHub's
/// index (#210), or the catalog's where nothing downloads. [taughtFrom] is
/// the name of the language its decks teach from when the learner speaks
/// none of those it is taught from ("Taught from English"); [size] what
/// choosing it downloads, 0 when it is on the phone.
typedef OfferedLanguage = ({
  String code,
  String name,
  String? icon,
  String? taughtFrom,
  int size,
});

/// Where the deck catalog is in loading.
enum CatalogStatus { loading, ready, failed }

/// Whether the phone can speak a language.
enum VoiceStatus {
  /// Not asked yet, or the answer is not back. Treated as no voice, except
  /// in the counts of what is left to do, which expect one (#857).
  checking,
  available,
  missing,
}

/// What came of switching speaking on (#89, ADR-0014).
enum SpeechSetup {
  /// The recogniser is ready.
  ready,

  /// The microphone permission was refused.
  refused,

  /// The microphone is allowed, but the phone has no speech recogniser.
  noRecogniser,
}

/// Whether the phone can recognise speech in a language (#89, ADR-0014).
enum SpeechStatus {
  /// The recogniser has not been readied: speaking has not been switched
  /// on since launch, the microphone was refused, or the phone has no
  /// recogniser. Says nothing of the Settings switch.
  off,

  /// The recogniser has not answered yet.
  checking,

  /// Recognised on the phone, as far as is known: listens ask to stay on
  /// it.
  onDevice,

  /// Recognised only online, which the learner has not allowed.
  onlineOnly,

  /// Recognised only online, and the learner has allowed it.
  online,

  /// Not recognised on this phone, on the device or online.
  missing,
}

/// A deck's numbers, as its row and its detail screen show them.
///
/// [due] is the reviews waiting right now, in every skill the learner has on:
/// what a deck's badge counts.
typedef DeckCounts = ({int due, int learned});

/// Everything the interface reads and does, in one place (ADR-0007).
///
/// Services arrive through the constructor, so that a test builds the whole
/// app from fakes: [AppState.test]. Screens reach this through `AppScope`
/// and never import a concrete service.
///
/// **What notifies.** This object notifies only on app-level changes: the
/// catalog loading, voices being checked, and the current profile or the
/// profile list changing. Settings and progress change far more often and
/// have their own notifiers, [settings] and [progress]; listen to those with
/// a `ListenableBuilder` where they are shown.
class AppState extends ChangeNotifier {
  AppState({
    required DeckCatalog catalog,
    required this.progress,
    required this._tts,
    this._clips = const NullClipPlayer(),
    this._media,
    this._speech = const NullSpeechEngine(),
    this._asrPacks = const NullAsrPackInstaller(),
    this.soundCheck = const NullSoundCheck(),
    this.networkProbe = const NullNetworkProbe(),
    this.features = const FeatureRegistry.shipped(),
    this._clock = DateTime.now,
    this.logFiles = const PickerLogFiles(),
    this._backupFiles = const PickerBackupFiles(),
    this._backupStore,
    this._recommendationMarks,
    this.deckFiles = const PickerDeckFiles(),
    this.deckLinks = const NullDeckLinkFetcher(),
    this.links = const LauncherLinks(),
    this.systemSettings = const NullSystemSettings(),
    WebInstall? webInstall,
    WallpaperSource wallpaperSource = const NullWallpaperSource(),
    this._hapticEngine = const NullHapticEngine(),
    this._hapticClock,
    ReminderScheduler reminderScheduler = const NullReminderScheduler(),
    HomeWidgetGateway homeWidgetGateway = const NullHomeWidgetGateway(),
    this.reports = const NullReportSender(),
    this._mailShare = const NullMailShare(),
    AppLog? log,
    this._releases = const NullReleaseCheck(),
    this.releaseNotes = const NullReleaseNotes(),
    this._installer = const NullApkInstaller(),
    this._downloads = const NullDownloadStore(),
    this._fitRunner = fitInIsolate,
    this._paceRunner = paceInIsolate,
    this._progressRunner = progressInIsolate,
    this._achievementsRunner = achievementsInIsolate,
    this.deckDownloads,
    DictionaryService? dictionaries,
    this.marks,
    this.launchQuiet,
    BlobStore? bankStore,
    BankRunner? bankRunner,
    this._synonymLoader,
    SettingsNotifier? settings,
    VolumeMonitor? volume,
    List<Profile> profiles = const <Profile>[Profile.defaultProfile],
    String? currentProfileId,
    Random? random,
    this._secureRandom,
  }) : assert(profiles.isNotEmpty, 'there is always a profile'),
       random = random ?? Random(),
       dictionaries = dictionaries ?? DictionaryService.offline(),
       webInstall = webInstall ?? WebInstall.off(),
       wallpaper = WallpaperColours(wallpaperSource),
       volume = volume ?? FixedVolumeMonitor(),
       deckCatalog = catalog,
       settings = settings ?? SettingsNotifier(),
       _ownsSettings = settings == null,
       log = log ?? AppLog(),
       _ownsLog = log == null,
       placementBanks = PlacementBanks(store: bankStore, runner: bankRunner),
       _profiles = List<Profile>.of(profiles),
       _currentProfileId = currentProfileId ?? profiles.first.id {
    _day = dateOnly(now());
    homeWidget = HomeWidgetService(
      gateway: homeWidgetGateway,
      available: () => features.isAvailable(Feature.homeWidget),
      summary: homeWidgetSummary,
      texts: () => homeWidgetTextsFor(
        interfaceLocale(
          this.settings.appLocale,
          PlatformDispatcher.instance.locales,
        ),
      ),
      clock: now,
      // The medium widget's Start button opens Today, as a reminder does.
      onStart: () => unawaited(reminderOpened()),
      // One already there is never offered, even after it is taken off.
      onAdded: () => this.settings.intros = this.settings.intros.ended(
        IntroId.widget,
        IntroOutcome.done,
      ),
      log: (message) => this.log.warning(message),
    );
    // What is pending follows progress, settings and this state's own
    // changes: the catalog, voices and the profile.
    for (final source in <Listenable>[this, this.settings, progress]) {
      source.addListener(_forgetPending);
    }
    progress.addListener(_progressChanged);
    this.settings.addListener(_settingsChanged);
    recommendationProgress.addListener(_marksChanged);
    addListener(_structureChanged);
    _loggedTab = shellTab.value;
    shellTab.addListener(_logTab);
    shellTabMoving.addListener(_logTab);
    deckDownloads
      ?..onFilesChanged = _filesDownloaded
      ..onSharedChanged = _sharedFilesChanged;
    _asrSub = _asrPacks.changes.listen((_) => asrChanges.value++);
    unawaited(_asrPacks.refresh());
    deckDownloads
      ?..wantsFont = fontCheck.wants
      ..usesFont = fontCheck.uses
      ..courseWants = courseWantsOf
      ..lessonOpen = (() => _lessonsOpen > 0)
      ..learningLanguages = () => <String>{
        ...learningCodes,
        // The languages the learner speaks: the interface's scripts load
        // with the learner's, so that no glyph is a box.
        ...this.settings.spokenLanguages,
      };
    this.settings.addListener(_reviewerToDownloads);
    _reviewerToDownloads();
    this.settings.addListener(_settleReviewSoon);
    deckDownloads?.addListener(_reviewIndexChanged);
    this.settings.addListener(_languageShownChanged);
    addListener(_rememberShown);
    addListener(_ensureShownLoaded);
    reminders = ReminderService(
      scheduler: reminderScheduler,
      settings: this.settings,
      available: () => features.isAvailable(Feature.reminder),
      forecast: dueForecast,
      words: () => reminderWordsFor(
        interfaceLocale(
          this.settings.appLocale,
          PlatformDispatcher.instance.locales,
        ),
      ),
      clock: now,
      // A tap on a reminder opens Today.
      onOpened: () => unawaited(reminderOpened()),
      log: (message) => this.log.event(message),
    );
  }

  /// The Android home-screen widget (#108): stores the shown language, the
  /// cards due and the streak where the widget reads them, when progress
  /// changes and when the app is left. Nothing where the build has no widget.
  late final HomeWidgetService homeWidget;

  /// What the home-screen widget shows now: the shown language's name, the
  /// cards due today and by the end of tomorrow as Today counts reviews
  /// (the shown language's decks, the skills switched on, nothing set aside)
  /// and the streak. Null while no language is shown. Only the pairs of the
  /// shown language are read, and only where the widget is built in.
  HomeWidgetSummary? homeWidgetSummary() {
    final code = shownLanguage;
    if (code == null) return null;
    final at = now();
    final due = progress.dueByDay(at, days: 2, counts: _countsAsDue());
    final name = <String>[
      for (final language in languages)
        if (language.code == code) language.name,
    ];
    return HomeWidgetSummary(
      language: name.isEmpty ? '' : name.first,
      languageCode: code,
      day: DateTime(at.year, at.month, at.day),
      dueToday: due[0],
      dueNext: due[1],
      streak: progress.streakAt(at),
      practisedToday: progress.practisedOn(at),
      languages: _homeWidgetLanguages(at),
    );
  }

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

  /// The daily reminder (#90): its permission, its plan and the
  /// notifications. Switched on and off in Settings > Reminders.
  late final ReminderService reminders;

  /// The learner tapped a reminder: Today opens, and the shown language is
  /// read first when it is not loaded yet (one language at a time,
  /// ADR-0062), so that Today plans from its cards. Never throws.
  Future<void> reminderOpened() async {
    shellTab.value = ShellTab.today;
    final shown = shownLanguage;
    if (shown != null) await ensureLoaded(shown);
  }

  /// The language shown when this state last notified, so that a change
  /// in settings that shows another rebuilds every screen that reads this
  /// state (#461), as the catalog loading or the profile changing do.
  String? _lastShown;
  bool _lastProgressAll = false;
  bool _lastAdult = false;

  void _rememberShown() {
    _lastAdult = settings.adultContent;
    _lastShown = shownLanguage;
    _lastProgressAll = progressShowsAll;
  }

  void _languageShownChanged() {
    final shown = shownLanguage;
    final all = progressShowsAll;
    final adult = settings.adultContent;
    if (shown == _lastShown && all == _lastProgressAll && adult == _lastAdult) {
      return;
    }
    _lastAdult = adult;
    _lastShown = shown;
    _lastProgressAll = all;
    homeWidget.changed();
    // The setting that moved already bumped the settings version, which
    // drops what is kept for a queue.
    _notifyKeepingStructure();
  }

  /// A reviewer is offered a deck update when only proposals changed, as
  /// they see them; a learner is not (#444).
  void _reviewerToDownloads() => deckDownloads?.reviewer = settings.reviewDecks;

  bool _reviewSettling = false;
  DeckIndex? _reviewIndex;

  /// [ReviewTests.settleReviewWish], once what changed has been taken in:
  /// someone waiting for a review test may no longer have one to wait for.
  void _settleReviewSoon() {
    if (_reviewSettling) return;
    _reviewSettling = true;
    scheduleMicrotask(() {
      _reviewSettling = false;
      if (!_disposed) settleReviewWish();
    });
  }

  /// The deck list arrived or changed: it may say which courses have a test.
  void _reviewIndexChanged() {
    final index = deckDownloads?.index;
    if (identical(index, _reviewIndex)) return;
    _reviewIndex = index;
    _settleReviewSoon();
  }

  /// Logs the tab the shell settled on. While the pages slide the bar
  /// follows them through tabs nobody opened, so nothing is logged until
  /// they stop, and a drag that springs back logs nothing.
  void _logTab() {
    if (shellTabMoving.value || shellTab.value == _loggedTab) return;
    _loggedTab = shellTab.value;
    log.event('Opened tab ${_loggedTab.name}');
  }

  ShellTab _loggedTab = ShellTab.today;

  /// Where a drill's chance comes from, such as the order of a question's
  /// options: seeded in tests and the gallery, so that they repeat.
  final Random random;

  /// Which note of a card to show next (#421): one at a time, every note
  /// once before any repeats.
  late final NoteRotation noteRotation = NoteRotation(random);

  /// Whether the phone's media volume is at zero (ADR-0026).
  final VolumeMonitor volume;

  /// Whether a question that needs sound should ask for the volume to be
  /// raised: sound is on in the app, but the phone is at zero. Such
  /// questions are still asked; with sound off they are skipped instead.
  bool get needsVolume => settings.soundOn && volume.muted;

  /// An app on fakes, for widget tests: the repository's decks, as a phone
  /// that downloaded every language has them, unless [decks] is given (or a
  /// [catalog], which then is the one read), decks added in memory, no voices
  /// unless [tts] has some, empty in-memory progress, links that open unless
  /// [links] says otherwise, phone settings
  /// that open nothing unless [systemSettings] does, no network
  /// for the update check unless [releases] answers, none for the release
  /// notes unless [releaseNotes] does, no download unless
  /// [installer] does one, a clock fixed at [now] — by default Monday 28
  /// September 2026, 19:00, the evening the design is drawn on — and chance
  /// seeded the same every time.
  factory AppState.test({
    DeckSource? decks,
    DeckCatalog? catalog,
    TtsEngine tts = const NullTtsEngine(),
    ClipPlayer clips = const NullClipPlayer(),
    CardMedia media = const NoCardMedia(),
    SpeechEngine speech = const NullSpeechEngine(),
    AsrPackInstaller asrPacks = const NullAsrPackInstaller(),
    SoundCheckEngine soundCheck = const NullSoundCheck(),
    NetworkProbe networkProbe = const NullNetworkProbe(),
    ProgressStore? progress,
    FeatureRegistry features = const FeatureRegistry.shipped(),
    DateTime? now,
    LogFiles logFiles = const PickerLogFiles(),
    BackupFiles backupFiles = const PickerBackupFiles(),
    BackupStore? backupStore,
    RecommendationMarkStore? recommendationMarks,
    DeckFiles deckFiles = const PickerDeckFiles(),
    DeckLinkFetcher deckLinks = const NullDeckLinkFetcher(),
    DeckStore? addedDecks,
    PrivateStore? privateStore,
    LinkOpener? links,
    SystemSettings systemSettings = const NullSystemSettings(),
    WebInstall? webInstall,
    WallpaperSource wallpaperSource = const NullWallpaperSource(),
    HapticEngine hapticEngine = const NullHapticEngine(),
    Duration Function()? hapticClock,
    ReminderScheduler reminderScheduler = const NullReminderScheduler(),
    HomeWidgetGateway homeWidgetGateway = const NullHomeWidgetGateway(),
    ReportSender reports = const NullReportSender(),
    MailShare mailShare = const NullMailShare(),
    AppLog? log,
    ReleaseCheckEngine releases = const NullReleaseCheck(),
    ReleaseNotesEngine releaseNotes = const NullReleaseNotes(),
    ApkInstaller installer = const NullApkInstaller(),
    DownloadStore downloads = const NullDownloadStore(),
    FitRunner fitRunner = fitInPlace,
    PaceRunner paceRunner = paceInPlace,
    ProgressRunner progressRunner = progressInPlace,
    AchievementRunner achievementsRunner = achievementsInPlace,
    DeckDownloads? deckDownloads,
    DictionaryService? dictionaries,
    Duration? launchQuiet,
    BlobStore? bankStore,
    BankRunner? bankRunner,
    SettingsNotifier? settings,
    VolumeMonitor? volume,
    List<Profile> profiles = const <Profile>[Profile.defaultProfile],
    String? currentProfileId,
    bool freshHints = false,
  }) {
    final fixed = now ?? DateTime(2026, 9, 28, 19);
    var made = catalog;
    made ??= DeckCatalog(
      decks ?? RepositoryDeckSource(),
      added: addedDecks ?? MemoryDeckStore(),
      privateStore: privateStore,
    );
    final state = AppState(
      catalog: made,
      progress: progress ?? MemoryProgress(),
      tts: tts,
      clips: clips,
      media: media,
      speech: speech,
      asrPacks: asrPacks,
      soundCheck: soundCheck,
      networkProbe: networkProbe,
      features: features,
      clock: () => fixed,
      logFiles: logFiles,
      backupFiles: backupFiles,
      backupStore: backupStore ?? MemoryBackupStore(),
      recommendationMarks: recommendationMarks,
      deckFiles: deckFiles,
      deckLinks: deckLinks,
      links: links ?? FixedLinks(),
      systemSettings: systemSettings,
      webInstall: webInstall,
      wallpaperSource: wallpaperSource,
      hapticEngine: hapticEngine,
      hapticClock: hapticClock ?? steppingClock(),
      reminderScheduler: reminderScheduler,
      homeWidgetGateway: homeWidgetGateway,
      reports: reports,
      mailShare: mailShare,
      log: log,
      releases: releases,
      releaseNotes: releaseNotes,
      installer: installer,
      downloads: downloads,
      fitRunner: fitRunner,
      paceRunner: paceRunner,
      progressRunner: progressRunner,
      achievementsRunner: achievementsRunner,
      deckDownloads: deckDownloads,
      dictionaries: dictionaries,
      launchQuiet: launchQuiet,
      bankStore: bankStore,
      // A test's bank is never built unless the test says how: the real
      // build is an isolate and a long wait.
      bankRunner:
          bankRunner ?? (_, _, _, _) => Completer<List<RegItem>?>().future,
      settings: settings,
      volume: volume,
      profiles: profiles,
      currentProfileId: currentProfileId,
      random: Random(0),
      secureRandom: Random(1),
    );
    // Past the first-launch setup (#53, #117), unless a test brings its
    // own: speaking English, and learning every language.
    if (settings == null) {
      state.settings
        ..spokenLanguages = const <String>['en']
        ..learningChosen = true;
    }
    // Past the hints of the first lesson too, unless a test is about them
    // ([freshHints]) or brings its own offers.
    final intros = state.settings.intros;
    if (!freshHints && intros.version == 0 && intros.entries.isEmpty) {
      state.settings.intros = intros
          .ended(IntroId.swipe, IntroOutcome.done)
          .ended(IntroId.sound, IntroOutcome.done)
          .ended(IntroId.languageBar, IntroOutcome.done);
    }
    return state;
  }

  /// Which features are switched on. Read it; wrap what it says is incoming
  /// in `IncomingFeature`.
  final FeatureRegistry features;

  /// The learner's settings. Has its own notifier.
  final SettingsNotifier settings;

  /// The font check (#611): what to ask the learner about the scripts of
  /// their courses, and what their answers do.
  FontCheck get fontCheck =>
      _fontCheck ??= FontCheck(settings: settings, downloads: deckDownloads);
  FontCheck? _fontCheck;

  /// Scheduling state and the review log. Has its own notifier.
  final ProgressStore progress;

  /// The recommended works the learner marked completed, and the gate on their
  /// questions (deck-kinds plan, D13, T25). Has its own notifier; kept in the
  /// progress database and the backups.
  late final RecommendationProgress recommendationProgress =
      RecommendationProgress(
        _recommendationMarks ?? markStoreFor(progress),
        log: log,
      );
  final RecommendationMarkStore? _recommendationMarks;

  /// Where the review log's backup is saved and read from (#20).
  final LogFiles logFiles;

  final BackupFiles _backupFiles;
  final BackupStore? _backupStore;

  /// Backing up and restoring the whole app, and the backups kept on the
  /// phone (#470). Has its own notifier.
  late final Backups backups = Backups(
    settings: settings,
    progress: progress,
    store: _backupStore ?? MemoryBackupStore(),
    files: _backupFiles,
    clock: _clock,
    log: log,
    languagesOnPhone: () => deckDownloads?.languagesOnPhone ?? <String>{},
    restored: _downloadRestored,
    completedWorks: () => recommendationProgress.completed,
    restoreMarks: recommendationProgress.replaceMarks,
    privateSnapshot: () => privateBackupSnapshot(),
    restorePrivate: (packages, tombstones) =>
        restorePrivatePackages(packages, tombstones),
    addedSnapshot: addedDecksSnapshot,
    restoreAdded: restoreAddedDecks,
  );

  /// After a restore, what the restored settings lack is filled in
  /// ([LanguageMigration.migrateLanguages]), then the languages the backup
  /// lists that are not on the phone download, one after another, with the
  /// usual progress.
  void _downloadRestored(List<String> languages) {
    // What was offered is worked out again, from what the restore left.
    final moved = _migrateLanguages().then((_) async {
      if (!_disposed) await _fillIntros(afterRestore: true);
    });
    final downloads = deckDownloads;
    if (downloads == null) return;
    unawaited(() async {
      await moved;
      for (final code in languages) {
        if (_disposed) return;
        if (downloads.languagesOnPhone.contains(code)) continue;
        try {
          await downloadLanguage(code);
        } on Object catch (e) {
          log.warning(
            'Restored language $code not downloaded: ${e.runtimeType}',
          );
        }
      }
      // A level read from placed decks waited for them.
      if (!_disposed) await _migrateLanguages();
    }());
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

  /// Fills `intros` from what this install already did
  /// (wiki/Plan-Onboarding.md, section 11): once for each version of the
  /// offers, for those it brought, and for every offer [afterRestore]. A
  /// fresh install has nothing to fill, and is only stamped with the version.
  Future<void> _fillIntros({bool afterRestore = false}) async {
    try {
      if (!afterRestore && settings.intros.version >= kIntroVersion) return;
      final fresh = !settings.learningChosen && progress.log.isEmpty;
      final done = fresh ? const <String>[] : (await _introEvidence()).done;
      settings.intros = settings.intros.filledWith(
        done,
        _clock(),
        again: afterRestore,
      );
    } on Object catch (e) {
      log.warning('Offers not filled: ${e.runtimeType}');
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

  /// Where a deck to add is read from, and its template saved to (#22).
  final DeckFiles deckFiles;

  /// Where a deck linked by address is downloaded from (#22).
  final DeckLinkFetcher deckLinks;

  /// Opens links in the browser, or the app that handles them.
  final LinkOpener links;

  /// Opens the phone's own settings: Settings > Voices' "Install voices in
  /// phone settings".
  final SystemSettings systemSettings;

  /// Installing the web build, and whether the browser keeps its storage
  /// (#1012). Off in the apps: only `main_web.dart` gives it a browser.
  final WebInstall webInstall;

  /// The phone's wallpaper colour, for Wallpaper colours (Android 12 and
  /// later; nothing elsewhere).
  final WallpaperColours wallpaper;

  final HapticEngine _hapticEngine;
  final Duration Function()? _hapticClock;

  /// Every haptic the app plays, by meaning, gated by the "Vibrate on touch"
  /// setting (Plan-Haptics). Screens say what happened and never call
  /// `HapticFeedback` themselves.
  late final Haptics haptics = Haptics(
    engine: _hapticEngine,
    enabled: () => settings.haptics,
    clock: _hapticClock,
  );

  /// The wallpaper colour the themes are made from: set only while the
  /// learner has Wallpaper colours on and the phone gives one. Null means
  /// the chosen seed colour applies, as it does on every phone without a
  /// palette, whatever a restored backup says.
  Color? get wallpaperInUse =>
      features.isAvailable(Feature.dynamicColour) && settings.dynamicColour
      ? wallpaper.seed
      : null;

  /// Where a report from the bug icon goes once mail is on (ADR-0021): the
  /// reporter's mail app, or nowhere in a build that was given none.
  final ReportSender reports;

  /// Reviewer mode (docs/plans/deck-browser.md): the rater code, the
  /// reviews kept until sent, and the mail that sends them to [AppLinks.feedbackEmail]
  /// through [_mailShare], the phone's share.
  late final Reviewing reviewing = Reviewing(
    settings: settings,
    clock: _clock,
    random: _secureRandom ?? Random.secure(),
    share: _mailShare,
    address: AppLinks.feedbackEmail,
    deckById: reviewDeckById,
    log: log,
  );
  final MailShare _mailShare;

  /// Where rater codes come from: the phone's secure source, unless a test
  /// gives a seeded one.
  final Random? _secureRandom;

  /// The app's own log (#162): errors, warnings and key events, which
  /// Settings shows and a report attaches if the reporter agrees.
  final AppLog log;

  /// The Find my level question banks, made in the background and kept.
  final PlacementBanks placementBanks;
  final bool _ownsLog;

  /// Settings' "Check for updates", the check at launch, and installing
  /// what it finds (ADR-0017). Has its own notifier; what it finds is kept
  /// in [settings].
  late final UpdateChecker updates = UpdateChecker(
    engine: _releases,
    settings: settings,
    clock: _clock,
    installer: _installer,
    downloads: _downloads,
    backUp: (version) => backups.keep(BackupKind.update, forVersion: version),
  );
  final ReleaseCheckEngine _releases;

  /// Settings' "What's new": the app's recent releases and their notes,
  /// fetched when the page opens and never before (ADR-0031).
  final ReleaseNotesEngine releaseNotes;
  final ApkInstaller _installer;
  final DownloadStore _downloads;

  /// Fits FSRS to the learner: Settings' "Adjust to me", and the automatic
  /// refit after a review (ADR-0035). Has its own
  /// notifier.
  late final FsrsTuner tuner = FsrsTuner(
    progress: progress,
    clock: _clock,
    runner: _fitRunner,
    log: log,
  );
  final FitRunner _fitRunner;

  /// How each skill is paced beside how it started: How you learn, and
  /// Today's strip and tile marks. Worked out off the main thread, only
  /// when asked for. Has its own notifier.
  late final Pacing pacing = Pacing(
    progress: progress,
    clock: _clock,
    runner: _paceRunner,
  );
  final PaceRunner _paceRunner;

  /// What Progress shows from the review log (the mastery and the weakest
  /// tags), worked out off the main thread and read without waiting (#857).
  /// Has its own notifier.
  late final ProgressNumbersHolder progressNumbers = ProgressNumbersHolder(
    state: this,
    runner: _progressRunner,
  );
  final ProgressRunner _progressRunner;

  /// The achievements (#322): every badge as a rule over the review log,
  /// derived and never stored. Worked out off the main thread from the
  /// language's decks and the whole log, and read without waiting, as
  /// [progressNumbers] is; recomputed only when the log, the language's decks
  /// or its skills marked Leave change. Has its own notifier.
  late final AchievementsHolder achievements = AchievementsHolder(
    state: this,
    runner: _achievementsRunner,
  );
  final AchievementRunner _achievementsRunner;

  /// The catalog loader. Screens read decks through [decks] and [deckById];
  /// this is exposed so that gallery fixtures can share one loaded catalog.
  final DeckCatalog deckCatalog;

  /// Downloads the decks from GitHub and keeps them up to date (#210,
  /// ADR-0037). Has its own notifier. Null where decks do not download, as
  /// in tests and the gallery: the catalog's decks are then all there is.
  final DeckDownloads? deckDownloads;

  /// The dictionaries downloaded for the Words tab: which are offered, which
  /// are on the phone, and the reader of each (wiki Plan-Dictionary). Has its
  /// own notifier. Without a network, as in tests and the gallery, none is
  /// ever offered.
  final DictionaryService dictionaries;

  /// Start-up timing marks (#1699); null in tests.
  final StartupMarks? marks;

  /// Times [body] as the span [what] when marks are kept.
  Future<T> _span<T>(
    String what,
    FutureOr<T> Function() body, {
    Map<String, Object?> extra = const <String, Object?>{},
  }) {
    final m = marks;
    return m == null ? Future<T>.sync(body) : m.span(what, body, extra: extra);
  }

  /// How long the start is left alone before the background work that is
  /// not needed to draw the first screens begins: the voice check of the
  /// languages the learner does not learn, the deck update check and the
  /// clean-up of decks no longer wanted. Null runs them at once, as tests
  /// do. The app gives a few seconds: until then the UI isolate has its
  /// frames, and a tab opened right after launch is not made to wait behind
  /// platform calls, a multi-megabyte index and its notifications.
  final Duration? launchQuiet;

  int _todayNumbersLogged = 0;

  (_TodayStamp, Object?)? _todayMemo;

  /// What Today's numbers were last worked out for, kept or not: what
  /// [queueCounts] tells a fresh working-out from.
  _TodayStamp? _todayWorkedFor;

  /// [compute]'s value for Today's numbers, worked out once for what they
  /// read: progress, settings, the decks, the voices, the pace and the
  /// clock's half minute, and kept until one changes. Today rebuilds for
  /// each of them and for every other notification, and worked the numbers
  /// out again each time, 300 to 450 ms on a phone (device log, 0.13.1).
  /// [variant] says whether Today is on view, as the pace is asked for then.
  /// A result that still waits for an idle slot ([lazyFor]) is not kept.
  T memoToday<T>(Object variant, T Function() compute) {
    final stamp = (
      _stampOf('*'),
      variant,
      _voiceChanges,
      pacing.latest,
      shownLanguage,
      _status,
    );
    final kept = _todayMemo;
    if (kept != null && kept.$1 == stamp) return kept.$2 as T;
    queueCounts.countToday(_todayChangedIn(_todayWorkedFor, stamp));
    _todayWorkedFor = stamp;
    final value = compute();
    _todayMemo = _lazyPending.isEmpty ? (stamp, value) : null;
    return value;
  }

  /// What differs between two of Today's stamps, for [queueCounts]. With
  /// nothing changed the last numbers were not kept, a value of theirs
  /// still waiting for its idle slot.
  static String _todayChangedIn(_TodayStamp? from, _TodayStamp to) {
    if (from == null) return 'first';
    final parts = <String>[
      if (from.$1 != to.$1) _changedIn(from.$1, to.$1),
      if (from.$2 != to.$2) 'on view',
      if (from.$3 != to.$3) 'voices',
      if (from.$4 != to.$4) 'pace',
      if (from.$5 != to.$5) 'language',
      if (from.$6 != to.$6) 'status',
    ];
    return parts.isEmpty ? 'idle value pending' : parts.join('+');
  }

  /// The day the screens were last told of.
  late DateTime _day;

  /// Tells the screens once the calendar day has changed, for an app left
  /// open past midnight or opened again the next day: the date, the ring,
  /// the streak and what is due are the new day's (#2408). Nothing happens
  /// while it is still the same day.
  void checkDay() {
    final today = dateOnly(now());
    if (_disposed || today == _day) return;
    _day = today;
    _derived.clear();
    _notifyKeepingStructure();
  }

  final Map<String, (Object, Object?)> _courseMemo =
      <String, (Object, Object?)>{};

  /// How many times [memoCourse] has worked a value out, for tests.
  @visibleForTesting
  int courseMemoComputed = 0;

  /// [compute]'s value for [language]'s course path, worked out once for what
  /// it reads (that language's progress, the settings, its decks, the voices
  /// and the clock's half minute) and kept until one changes, so that the
  /// Decks tab rebuilding for the search bar, a folded level or another
  /// notification does not walk every unit of the course again (device log,
  /// 0.13.2: 2.5 to 4 s each time).
  T memoCourse<T>(String language, T Function() compute) {
    final stamp = (_stampOf(language), _voiceChanges);
    final kept = _courseMemo[language];
    if (kept != null && kept.$1 == stamp) return kept.$2 as T;
    final value = compute();
    courseMemoComputed++;
    _courseMemo[language] = (stamp, value);
    return value;
  }

  /// Logs how long Today's numbers took to work out, for the first few
  /// builds only: the first ready frame's share of the start (#1699).
  void noteTodayNumbers(int ms) {
    if (_todayNumbersLogged >= 3) return;
    _todayNumbersLogged++;
    marks?.record(
      'TodayNumbers.of',
      ms,
      extra: <String, Object?>{'build': _todayNumbersLogged},
    );
  }

  /// Reads the bundled synonym sets (ADR-0050); null for none, as in tests.
  final SynonymLoader? _synonymLoader;
  SynonymSets _synonyms = SynonymSets.empty;
  Future<void>? _synonymsLoading;

  /// The English synonym sets, [SynonymSets.empty] until [warmSynonyms] has
  /// read them: an answer given before then is graded without them.
  SynonymSets get synonyms => _synonyms;

  /// Starts reading the synonym sets, once. Never throws: a file that cannot
  /// be read is no sets.
  void warmSynonyms() {
    final load = _synonymLoader;
    if (load == null) return;
    _synonymsLoading ??= () async {
      try {
        _synonyms = await load();
      } catch (_) {
        _synonyms = SynonymSets.empty;
      }
    }();
  }

  final TtsEngine _tts;

  /// Plays a card's own recording (#518).
  final ClipPlayer _clips;

  final CardMedia? _media;

  /// Where cards' recordings and images are on the phone: those downloaded
  /// with their decks, unless one was given.
  CardMedia get media => _media ?? deckDownloads?.files ?? const NoCardMedia();

  /// The file on the phone of [path], a card's recording or image, or null
  /// where there is none.
  String? mediaFile(String? path) =>
      path == null ? null : media.localPath(path);
  final SpeechEngine _speech;

  // The on-device listener's packs (#1004, Plan-Speech-Offline-Alert)
  final AsrPackInstaller _asrPacks;
  StreamSubscription<AsrInstallChange>? _asrSub;
  final Map<String, int> _asrSizes = <String, int>{};
  final Set<String> _asrSizeAsked = <String>{};

  /// Counts every change of an on-device listener pack's state, so that the
  /// Voices page rebuilds on download progress without this whole state
  /// notifying.
  final ValueNotifier<int> asrChanges = ValueNotifier<int>(0);

  /// The languages that have an on-device listener to install (Telugu only
  /// for now).
  Set<String> get asrLanguages => _asrPacks.languages;

  /// Where [code]'s on-device listener stands: not installed, downloading,
  /// installed or failed.
  AsrInstallState asrState(String code) => _asrPacks.stateOf(code);

  /// What [code]'s listener downloads, in bytes, once the manifest has
  /// said; null before that or when it could not be fetched.
  int? asrSize(String code) => _asrSizes[code];

  /// Asks the manifest for [code]'s size, once (again after a failed try).
  void askAsrSize(String code) {
    if (_asrSizes.containsKey(code) || !_asrSizeAsked.add(code)) return;
    unawaited(() async {
      try {
        final size = await _asrPacks.sizeOf(code);
        if (size != null) {
          _asrSizes[code] = size;
        } else {
          _asrSizeAsked.remove(code);
        }
      } catch (e) {
        _asrSizeAsked.remove(code);
        log.warning('Speech error: asr size ${_errorCode(e)}');
      }
      if (!_disposed) asrChanges.value++;
    }());
  }

  /// Downloads [code]'s on-device listener. Completes when it is installed,
  /// failed or cancelled; the state says which.
  Future<void> installAsrPack(String code) async {
    try {
      await _asrPacks.install(code);
    } catch (e) {
      log.warning('Speech error: asr install ${_errorCode(e)}');
    }
    if (!_disposed) await recheckSpeech();
  }

  /// Stops [code]'s download, keeping what came to resume.
  void cancelAsrPack(String code) {
    try {
      _asrPacks.cancel(code);
    } catch (e) {
      log.warning('Speech error: asr cancel ${_errorCode(e)}');
    }
  }

  /// Deletes [code]'s on-device listener.
  Future<void> removeAsrPack(String code) async {
    try {
      await _asrPacks.remove(code);
    } catch (e) {
      log.warning('Speech error: asr remove ${_errorCode(e)}');
    }
    if (!_disposed) await recheckSpeech();
  }

  /// The microphone and speaker, for the first launch's sound check (#89).
  final SoundCheckEngine soundCheck;

  /// Asked why the network failed, once, after a speech network failure.
  final NetworkProbe networkProbe;
  final Clock _clock;
  final bool _ownsSettings;

  /// The current time, from the injected clock.
  DateTime now() => _clock();

  /// Whether reviews outlive the app: persistence ships and [progress] is a
  /// store that keeps them. Today says so when not.
  bool get progressIsSaved =>
      features.isAvailable(Feature.persistence) && progress.persists;

  /// The tab the shell shows. A notifier of its own, so that a page pushed
  /// over the shell — the summary's "Done", Today's "See all" — can switch
  /// tabs; use `AppNavigator.selectTab` or `AppNavigator.backToShell`.
  final ValueNotifier<ShellTab> shellTab = ValueNotifier<ShellTab>(
    ShellTab.today,
  );

  /// A request, from a page over the shell, for the Decks screen to show its
  /// culture list (`AppNavigator.openCultureList`). The Decks screen clears it
  /// once it has acted on it.
  final ValueNotifier<CultureListRequest?> decksCultureRequest =
      ValueNotifier<CultureListRequest?>(null);

  /// True while the tab pages slide; see `TabPager.moving`.
  final ValueNotifier<bool> shellTabMoving = ValueNotifier<bool>(false);

  /// True once What's New, the deck update question or the font check has
  /// opened in this run of the app: Today then holds back what it would offer
  /// (wiki/Plan-Onboarding.md, section 8). Not kept.
  final ValueNotifier<bool> promptedThisOpen = ValueNotifier<bool>(false);

  // ---------------------------------------------------------------------------
  // Decks

  CatalogStatus _status = CatalogStatus.loading;

  /// The catalog as the whole read made it; read through [_catalog].
  Catalog _wholeCatalog = Catalog.empty;
  Object? _loadError;
  Future<void>? _loading;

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

  /// Where [code]'s unit is in loading; loaded for every language when the
  /// catalog is read whole.
  LanguageLoad languageLoad(String code) =>
      _perLanguage ? deckCatalog.catalogSet.loadOf(code) : LanguageLoad.loaded;

  /// Reads [code]'s unit now if it is not loaded, in a worker (ADR-0062): a
  /// thin pass-through to the catalog set that tells the screens when it is
  /// done, and does nothing when the catalog is read whole. Never throws: a
  /// language that cannot be read is told in the log and stays failed, and a
  /// later call tries again.
  Future<void> ensureLoaded(String code) async {
    // Its fonts, when the learner has them on the phone: only the fonts of
    // the languages in use load at launch, the others when they are used.
    unawaited(deckDownloads?.loadFontsFor(<String>[code]));
    if (!_perLanguage || _disposed) return;
    final set = deckCatalog.catalogSet;
    if (set.loadOf(code).isLoaded) return;
    set.adult = settings.adultContent;
    try {
      await set.ensureLoaded(code);
    } on Object {
      // Told in the log by the catalog set.
    }
    if (_disposed) return;
    // Another language's queues stay as they were: only this unit's version
    // moved, and what is kept about this language reads it.
    _notifyKeepingStructure();
    if (set.loadOf(code).isLoaded) {
      unawaited(refreshVoices(tags: _voiceTagsOf(<String>{code})));
    }
  }

  /// Reads the shown language's unit when it is not read yet, as after the
  /// learner picked another language, switched profile or removed the shown
  /// one. A unit that failed is not read again until [ensureLoaded] asks.
  void _ensureShownLoaded() {
    if (!_perLanguage || _disposed || _status != CatalogStatus.ready) return;
    final shown = shownLanguage;
    if (shown == null) return;
    if (deckCatalog.catalogSet.loadOf(shown).phase != LoadPhase.notLoaded) {
      return;
    }
    unawaited(ensureLoaded(shown));
  }

  /// Why the catalog failed to load, when [status] is [CatalogStatus.failed].
  /// A deck that fails to parse is not this: it is a [BrokenDeck].
  Object? get loadError => _loadError;

  /// Every deck that parsed, in path order. Empty until loaded. Read one
  /// language at a time, the decks of the languages whose units are read, so
  /// only what is about the shown language, or about a language that was
  /// read first ([ensureLoaded], [decksOf]), may use it (ADR-0062).
  List<DeckEntry> get decks => _view.decks;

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

  Catalog? _decksOfView;
  final Map<String, List<DeckEntry>> _wholeDecksOf =
      <String, List<DeckEntry>>{};

  /// The decks a card or rule with [id] may be in: its language's (an id
  /// starts with it, and is permanent) when the catalog is read one language
  /// at a time, where only that unit may be loaded; else every deck.
  List<DeckEntry> decksHolding(String id) =>
      _perLanguage ? decksOf(languageOfId(id)) : decks;

  /// Whether the catalog is read one language at a time (ADR-0062).
  bool get readsPerLanguage => _perLanguage;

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

  Catalog? _allOfCatalog;
  final Map<String, List<DeckEntry>> _wholeAllOf = <String, List<DeckEntry>>{};

  /// The decks of [language] the Offensive words review lists: the learner's
  /// [decksOf] and, only with Adult content on (owner, 2026-10-24, #630:
  /// "Require Adult on"), the adult decks no native speaker has rated yet,
  /// which no learner sees and only a reviewer reads, in the catalog's order.
  List<DeckEntry> reviewDecksOf(String language) {
    final shown = <String, DeckEntry>{
      for (final entry in decksOf(language)) entry.path: entry,
    };
    final adult = settings.adultContent;
    return <DeckEntry>[
      for (final entry in allDecksOf(language))
        if (isUnratedAdultDeck(entry.deck))
          ?(adult ? entry : null)
        else
          ?shown[entry.path],
    ];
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

  Catalog? _adultOf;
  bool _adultOn = false;
  Catalog _adultScoped = Catalog.empty;

  /// The catalog as the learner has it ([decks] and the hidden decks), for what
  /// reads more of it than the decks: search, topics, culture.
  Catalog get catalogView => _view;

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

  /// [decks] and the hidden decks a learner added: what a session may drill.
  ///
  /// The questions of the completed recommended works join them as reading
  /// decks (D13, T25), and the culture and proverbs decks leave them while
  /// the Culture switch of their language's details is off (D11, T20).
  ///
  /// Kept until the catalog, the settings or the structure change: every
  /// session built for a deck or a unit reads it, and the path builds one for
  /// each unit (device log, 0.13.2).
  List<DeckEntry> get drillDecks {
    final view = _view;
    final kept = _drillDecksMemo;
    if (kept != null &&
        identical(kept.$1, view) &&
        kept.$2 == _settingsVersion &&
        kept.$3 == _structureVersion) {
      return kept.$4;
    }
    final list = List<DeckEntry>.unmodifiable(<DeckEntry>[
      for (final entry in <DeckEntry>[...decks, ...addedHiddenDecks])
        if (!isSwitchedOff(entry)) entry,
      ...worksDecks,
    ]);
    _drillDecksMemo = (view, _settingsVersion, _structureVersion, list);
    return list;
  }

  (Catalog, int, int, List<DeckEntry>)? _drillDecksMemo;

  /// Whether [entry] is a culture or proverbs deck while culture items are
  /// off for its language: the path leaves it out of its counts (#2398).
  bool isSwitchedOff(DeckEntry entry) =>
      !settings.cultureFor(entry.language.code).items &&
      cultureGenres.contains(entry.deck.genre);

  /// Every deck file that did not parse, for the "couldn't read" rows. Read
  /// one language at a time, those of the languages whose units are read:
  /// the rows show a language's broken files once it is read.
  List<BrokenDeck> get brokenDecks => _catalog.broken;

  /// The shared theme path (ADR-0010), and one theme on it.
  List<DeckTheme> get themes => _catalog.themes;
  DeckTheme? themeOf(DeckEntry entry) => _catalog.themeById(entry.deck.theme);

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

  /// [language]'s situation sheets (#724), or null where it has none.
  SituationsFile? situationsOf(String language) =>
      _filesOf(language).situations[language];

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

  DeckEntry? deckById(String id) => _view.byId(id) ?? worksDeckById(id);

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

  /// [deckById], or a deck no native speaker has rated yet (#630): what a
  /// review of it reads, sent from the review screens alone.
  DeckEntry? reviewDeckById(String id) {
    for (final entry in reviewDecksOf(languageOfId(id))) {
      if (entry.id == id) return entry;
    }
    return null;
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

  /// The deck a card came from.
  DeckEntry? deckOf(Card card) =>
      _view.byId(card.deckId) ?? worksDeckById(card.deckId);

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

  /// Every language the catalog teaches, one per code. Read one language at
  /// a time, from the directory of language summaries, which is complete from
  /// the start: no language has to be loaded to be listed.
  List<LanguageInfo> get languages => _perLanguage
      ? deckCatalog.catalogSet.directory(adult: settings.adultContent)
      : _view.languages;

  /// The summary of [code] in the language directory (ADR-0062,
  /// Plan-Lazy-Language-Loading, 3.4): what every screen that lists or names
  /// languages reads, with no unit loaded. Read one language at a time, the
  /// kept summary, else the loaded unit's own. Read whole, worked out from
  /// the composed catalog the first time it is asked and kept until the
  /// catalog or Adult content changes, so that both modes answer alike.
  /// Null when no deck on the phone teaches [code].
  LanguageSummary? summaryOf(String code) {
    if (_perLanguage) {
      final set = deckCatalog.catalogSet;
      return set.summaryOf(code) ?? set.unitOf(code)?.summary;
    }
    final view = _view;
    if (!identical(_summariesOf, view)) {
      _wholeSummaries.clear();
      _summariesOf = view;
    }
    if (_wholeSummaries.containsKey(code)) return _wholeSummaries[code];
    final teaches = view.decks.any((entry) => entry.language.code == code);
    if (!teaches) return _wholeSummaries[code] = null;
    return _wholeSummaries[code] = summariseLanguage(view, code, _wholeStamp);
  }

  Catalog? _summariesOf;
  final Map<String, LanguageSummary?> _wholeSummaries =
      <String, LanguageSummary?>{};
  static const SummaryStamp _wholeStamp = SummaryStamp(
    format: LanguageSummary.format,
    filesDigest: '',
    app: '',
  );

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

  /// What the learner has learned of each language, worked out when it was
  /// last asked and kept with what it was worked out from (4.3).
  final LearnedCache learnedCache = LearnedCache();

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

  final Set<String> _learnedPending = <String>{};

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

  Future<void> _refreshLearned(String language) async {
    try {
      final set = deckCatalog.catalogSet;
      final wasLoaded = set.loadOf(language).isLoaded;
      await ensureLoaded(language);
      if (_disposed || !set.loadOf(language).isLoaded) return;
      learnedCache.keep(
        language,
        learnedStampOf(language),
        learnedFiguresOf(this, language),
      );
      if (!wasLoaded && language != shownLanguage) set.drop(language);
      _notifyKeepingStructure();
    } on Object catch (e, stack) {
      log.warning(describeError('Counting the $language words', e, stack));
    } finally {
      _learnedPending.remove(language);
    }
  }

  /// The languages the language bar at the top of Today, Decks and
  /// Progress offers (#461, #528): those the profile learns that have
  /// decks, in the order the learner chose them ([LanguageChoice.options]).
  /// Progress's All is not one of these.
  List<LanguageInfo> get languageChoices {
    final profile = currentProfile;
    final learned = <String, LanguageInfo>{
      for (final language in languages)
        if (profile.learns(language.code)) language.code: language,
    };
    return <LanguageInfo>[
      for (final code in LanguageChoice.options(
        // The learner's order: as chosen, else as the profile lists them.
        learning: <String>[
          ...<String>{...settings.learningLanguages, ...?profile.languages},
        ],
        available: learned.keys,
      ))
        learned[code]!,
    ];
  }

  /// The language the whole app shows, by code (#461, #528): the one
  /// chosen in the language bar while the profile still learns it, else
  /// the first of [languageChoices]. Null only while there is none.
  String? get shownLanguage => LanguageChoice.shown(
    settings.languageChoice,
    <String>[for (final language in languageChoices) language.code],
  );

  /// Whether [code]'s lessons, decks and numbers show, given the
  /// [shownLanguage].
  bool showsLanguage(String code) => LanguageChoice.shows(shownLanguage, code);

  /// Shows only [code]'s content across the app. Kept in Settings. With
  /// [allOff], as on Progress, it turns Progress's All off too (#528).
  void showLanguage(String code, {bool allOff = false}) {
    settings.languageChoice = code;
    if (allOff) settings.progressAll = false;
    // The bar shows the choice at once; the content draws a skeleton until
    // the language's unit is read (ADR-0062).
    if (_perLanguage) unawaited(ensureLoaded(code));
  }

  /// Whether Progress counts every language together (#528). Never: the
  /// All button was removed (owner, 2026-11-16), so a stored `progress_all`
  /// is ignored. The setting stays only so old stores restore without a
  /// migration.
  bool get progressShowsAll => false;

  /// The language whose numbers Progress shows, or null for every
  /// language's together ([progressShowsAll]).
  String? get progressLanguage => progressShowsAll ? null : shownLanguage;

  /// Loads the catalog, then checks which languages have a voice. Safe to
  /// call more than once; later calls wait on the first.
  Future<void> load() => _loading ??= _load();

  /// Once the decks are read: the first read, and any reading again under
  /// way, as after a download.
  Future<void> catalogSettled() async {
    await load();
    await _reloading;
  }

  /// Reads the catalog again from its source, for "Try again" after the
  /// catalog failed to load: back to [CatalogStatus.loading], then the same
  /// as [load]. A load already under way is joined rather than repeated.
  Future<void> reload() {
    final loading = _loading;
    if (loading != null && _status == CatalogStatus.loading) return loading;
    deckCatalog.invalidate();
    _status = CatalogStatus.loading;
    _loadError = null;
    _notifyStructural('reload');
    return _loading = _load();
  }

  /// Whether decks can be added: the catalog has somewhere to keep them.
  bool get canAddDecks => deckCatalog.added != null;

  /// What adding [text], the file [fileName], as a deck would do (#22).
  DeckCheck checkDeck(String text, String fileName) => checkAddedDeck(
    text,
    fileName: fileName,
    decks: decks,
    refsFrom: _catalog.decks.followedBy(_catalog.hidden),
  );

  /// Keeps [text], the file of [deck], with the decks added before,
  /// replacing one with its id, and reads the catalog again. The path puts
  /// it where its wildcards say (`CoursePath.placing`).
  Future<void> addDeck(Deck deck, String text) async {
    await deckCatalog.added!.save(deck.id, text);
    log.event('Deck added: ${deck.id}');
    await _reloadDecks();
  }

  /// The decks the learner added, each its file's text by deck id, as a
  /// backup carries them (APP-LAYER-003). One that cannot be read is
  /// logged and left out.
  Future<Map<String, String>> addedDecksSnapshot() async {
    final store = deckCatalog.added;
    if (store == null) return const <String, String>{};
    final found = <String, String>{};
    for (final path in await store.list()) {
      try {
        if (!path.startsWith(addedDeckPrefix) || !path.endsWith('.yaml')) {
          continue;
        }
        final id = path.substring(
          addedDeckPrefix.length,
          path.length - '.yaml'.length,
        );
        found[id] = await store.read(path);
      } on Object catch (e) {
        log.warning('Added deck not backed up: ${e.runtimeType}');
      }
    }
    return found;
  }

  /// Adds back the decks of a backup being restored ([decks], text by id),
  /// each checked as adding it from a file is ([checkDeck]); a deck that no
  /// longer passes, or whose file names another id, is left out and its id
  /// returned. The catalog is read again once.
  Future<List<String>> restoreAddedDecks(Map<String, String> decks) async {
    final store = deckCatalog.added;
    if (store == null) {
      log.warning('Added decks in a backup; none can be kept here');
      return decks.keys.toList();
    }
    final skipped = <String>[];
    var kept = 0;
    for (final MapEntry(key: id, value: text) in decks.entries) {
      try {
        final check = checkDeck(text, '$id.yaml');
        if (check is DeckAccepted && check.deck.id == id) {
          await store.save(id, text);
          kept++;
        } else {
          log.warning('Added deck $id from a backup was left out');
          skipped.add(id);
        }
      } on Object catch (e) {
        log.warning('Added deck $id not restored: ${e.runtimeType}');
        skipped.add(id);
      }
    }
    if (kept > 0) await _reloadDecks(cause: 'added decks restored');
    return skipped;
  }

  /// Forgets the added deck [deckId]. Its cards' history stays, and comes
  /// back if the deck is added again.
  Future<void> removeDeck(String deckId) async {
    await deckCatalog.added!.remove(deckId);
    log.event('Deck removed: $deckId');
    await _reloadDecks();
  }

  /// [_reloadDecks] for the private language packages (#1017): a package
  /// installed, updated, removed, turned on or off.
  Future<void> reloadDecks() => _reloadDecks();

  /// Reads the catalog again without going back to loading, so the screen
  /// that added or removed a deck stays.
  Future<void> _reloadDecks({String cause = 'decks changed'}) async {
    log.event('Decks reload: $cause');
    await _span('reloadDecks', () async {
      if (_perLanguage) {
        await _reloadLanguages();
      } else {
        deckCatalog.invalidate();
        _wholeCatalog = await deckCatalog.load();
        _status = CatalogStatus.ready;
        _loadError = null;
        _mapSkills();
      }
      // A different skill map is replayed on an isolate: wait for it, so
      // that the decks and the progress change together.
      if (progress case final DatabaseProgress p) await p.skillsSettled;
      _logKindProblems();
      // A course whose decks have just arrived is given what explains it.
      settleCourses();
      _notifyStructural('decks reloaded');
      await refreshVoices(tags: _voiceScopeAfterLaunch());
    }, extra: <String, Object?>{'cause': cause});
  }

  /// Set when the theme list or the sections changed, which every language
  /// unit is read with: the loaded units are read again.
  bool _sharedUnitChanged = false;

  /// [_reloadDecks] when the catalog is read one language at a time: only the
  /// languages whose files changed are made again, in a worker, by comparing
  /// each language's cache with the files (ADR-0062); a change of a shared
  /// file reads the loaded units again. No other language is touched.
  Future<void> _reloadLanguages() async {
    final set = deckCatalog.catalogSet;
    set.adult = settings.adultContent;
    try {
      if (_sharedUnitChanged) {
        _sharedUnitChanged = false;
        final loaded = set.loadedCodes;
        final shown = shownLanguage;
        if (shown != null && loaded.remove(shown)) loaded.insert(0, shown);
        set.invalidate();
        for (final code in loaded) {
          try {
            await set.ensureLoaded(code);
          } on Object catch (e, stack) {
            log.warning(describeError('Reading $code again failed', e, stack));
          }
        }
      } else {
        set.rescan();
        await set.verifyAndRebuild();
      }
    } on Object catch (e, stack) {
      log.warning(describeError('Reading the changed decks failed', e, stack));
    }
    _status = CatalogStatus.ready;
    _loadError = null;
    _mapSkills();
  }

  /// Reports to the log what in the decks' kind fields, and in the sections
  /// file, could not be read and was left out (deck-kinds plan, T10, T11):
  /// each costs only itself, and none is swallowed.
  void _logKindProblems() {
    try {
      for (final problem in _catalog.kindProblems) {
        log.warning('Deck kind field: $problem');
      }
      for (final problem in _catalog.sections.problems) {
        log.warning('Sections file: $problem');
      }
    } on Object catch (error, stack) {
      log.error(describeError('Deck kind problems failed', error, stack));
    }
  }

  // ---------------------------------------------------------------------------
  // Deck downloads (#210, ADR-0037)

  /// Reads the catalog again once downloaded files are on the phone, after
  /// the first load if it is still under way.
  Future<void> _filesDownloaded() async {
    if (_disposed) return;
    await _loading;
    if (!_disposed) {
      await _reloadCoalesced(deckDownloads?.changeCause ?? 'files downloaded');
    }
    // Not waited for: a download waits for this, and what settles may queue
    // behind it.
    unawaited(settleDownloads());
  }

  /// The drill and lesson pages open: a course waiting for a language goes on
  /// as it was while one is ([settleDownloads]).
  int _lessonsOpen = 0;

  /// A drill or lesson page opened.
  void beginLesson() => _lessonsOpen++;

  /// A drill or lesson page closed.
  void endLesson() {
    if (_lessonsOpen > 0) _lessonsOpen--;
    if (_lessonsOpen == 0) unawaited(settleDownloads());
  }

  /// Shows each course that waits for a language
  /// ([SettingsNotifier.courseNext]) in it, once every file of it is on the
  /// phone and no drill or lesson is open, and takes off the phone what a
  /// course no longer uses ([DeckDownloads.prune]). Never throws.
  Future<void> settleDownloads() async {
    // After what is being built now: a page may be closing.
    await Future<void>.value();
    final downloads = deckDownloads;
    if (downloads == null) return;
    for (final code in downloads.languagesOnPhone) {
      if (_disposed || _lessonsOpen > 0) return;
      try {
        if (settings.courseNext(code) case final next?
            when downloads.hasNext(code)) {
          settings.setCourseUse(
            code,
            next,
            offered: <String>[for (final o in madeIn(code)) o.native.code],
          );
        }
        await downloads.prune(code, settings.spokenLanguages);
      } on Object catch (e) {
        log.warning('Downloads of $code could not be settled: $e');
      }
    }
  }

  /// Tries again each course whose language waits for its download, as at
  /// launch and on return to the app. A paused download stays paused. Never
  /// throws.
  Future<void> retryWaiting() async {
    final downloads = deckDownloads;
    if (downloads == null) return;
    for (final code in downloads.languagesOnPhone) {
      if (_disposed) return;
      if (settings.courseNext(code) == null ||
          downloads.isPaused(code) ||
          downloads.hasJob(code) ||
          downloads.hasNext(code)) {
        continue;
      }
      try {
        await downloads.downloadRest(code, settings.spokenLanguages);
      } on Object catch (e) {
        log.warning('Waiting language of $code could not be fetched: $e');
      }
    }
    await settleDownloads();
  }

  Future<void>? _reloading;
  bool _reloadAgain = false;
  String _reloadCause = '';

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

  /// Deck-owned files ([paths]: creators, recommendations, sections, themes)
  /// changed after a check: those that are small and independent of the decks
  /// are patched into the catalog, and the rest is a full reload. Either way
  /// one change, one log line with its cause (#1699).
  Future<void> _sharedFilesChanged(Set<String> paths) async {
    if (_disposed) return;
    await _loading;
    final downloads = deckDownloads;
    if (_disposed || downloads == null) return;
    // One language at a time, nothing is patched into a whole catalog: the
    // files of a language are checked against its cache, and the theme list
    // and the sections, which every unit is read with, read the units again.
    if (_perLanguage) {
      if (paths.any(isSharedUnitPath)) _sharedUnitChanged = true;
      await _reloadCoalesced('shared-file, per language');
      return;
    }
    if (_reloading != null) {
      await _reloadCoalesced('shared-file, after a reload');
      return;
    }
    final texts = <String, String>{
      for (final path in paths) path: ?downloads.sharedTexts[path],
    };
    final patched = texts.length == paths.length
        ? deckCatalog.patchShared(_catalog, texts)
        : null;
    if (patched == null) {
      await _reloadCoalesced('shared-file, full reload');
      return;
    }
    log.event('Decks reload: shared-file patched, ${paths.length} files');
    deckCatalog.replaceLoaded(patched);
    _wholeCatalog = patched;
    _logKindProblems();
    _notifyStructural('shared files patched');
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

  /// The codes of the languages the current profile learns.
  Set<String> get learningCodes =>
      currentProfile.languages ?? settings.learningLanguages.toSet();

  /// The languages the learner can choose to learn, in the index's order
  /// then the catalog's: every language on GitHub, and every one on the
  /// phone. Where decks do not download, the catalog's languages.
  List<OfferedLanguage> get languagesOnOffer {
    final spoken = settings.spokenLanguages;
    final index = deckDownloads?.index;
    final onPhone = deckDownloads?.languagesOnPhone ?? const <String>{};
    final offered = <String, OfferedLanguage>{};
    for (final language in index?.languages ?? const <IndexLanguage>[]) {
      final natives = language.nativesFor(spoken);
      final chain = downloadChain(language.code);
      final files = chain.isEmpty
          ? language.filesFor(natives)
          : language.filesForCourse(<List<String>>[chain]);
      offered[language.code] = (
        code: language.code,
        name: language.name,
        icon: language.icon,
        taughtFrom: language.taughtFromOther(spoken)
            ? language.natives
                  .where((n) => n.code == natives.first)
                  .firstOrNull
                  ?.name
            : null,
        size: onPhone.contains(language.code)
            ? 0
            : files.fold(0, (sum, file) => sum + file.size),
      );
    }
    for (final language in languages) {
      offered.putIfAbsent(
        language.code,
        () => (
          code: language.code,
          name: language.name,
          icon: language.icon,
          taughtFrom: null,
          size: 0,
        ),
      );
    }
    return offered.values.toList();
  }

  /// Those of [codes] that must download before they can be learned.
  List<String> languagesToDownload(Iterable<String> codes) {
    final downloads = deckDownloads;
    if (downloads == null) return const <String>[];
    final spoken = settings.spokenLanguages;
    return <String>[
      for (final code in codes)
        if (!downloads.isReady(code, spoken)) code,
    ];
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

  /// Downloads [language]'s first decks, and the rest behind them. Null
  /// once it can be learned, else why not.
  Future<DeckDownloadFailure?> downloadLanguage(String language) {
    final downloads = deckDownloads!;
    final started = downloads.download(language, settings.spokenLanguages);
    // The font check asks about the scripts the course is read in, once
    // the index says which they are (#611).
    unawaited(
      downloads.ensureIndex().then((known) {
        if (known) _askAboutFonts(language);
      }),
    );
    return started;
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

  /// Starts from the caches (ADR-0062, cache-first): the kept summaries give
  /// the languages and the skill map at once, so the review log is replayed
  /// under the map while only the language to show is read, in a worker from
  /// its snapshot. Nothing is made again here for a cache that is valid; the
  /// first start in this mode, with no summaries yet, makes them now, and
  /// [_verifyCaches] later checks the rest off the UI isolate.
  Future<void> _loadStartup() async {
    final set = deckCatalog.catalogSet;
    set.adult = settings.adultContent;
    await _span('catalog.summaries', set.openCache);
    final codes = await set.codesOnPhone();
    final missing = <String>[
      for (final code in codes)
        if (set.summaryOf(code) == null) code,
    ];
    var listed = codes;
    if (missing.isEmpty) {
      // The languages the summaries list that still have files.
      final onPhone = codes.toSet();
      listed = <String>[
        for (final l in set.directory(adult: settings.adultContent))
          if (onPhone.contains(l.code)) l.code,
      ];
    }
    final startup = _startupLanguage(listed);
    final first = startup == null ? null : set.ensureLoaded(startup);
    first?.ignore();
    // With every summary kept the skill map is known now, and the review log
    // is replayed under it while the language is read.
    if (missing.isEmpty) _mapSkills();
    if (first != null) {
      try {
        await first;
      } on Object {
        // Told in the log by the catalog set: the language shows as failed,
        // with a retry, and the app opens on what else works.
      }
    }
    for (final code in missing) {
      if (code == startup) continue;
      try {
        await set.summarise(code);
      } on Object catch (e, stack) {
        log.warning(describeError('Reading the $code decks failed', e, stack));
      }
    }
    if (missing.isNotEmpty) _mapSkills();
    if (set.loadedCodes.isEmpty) await set.loadShared();
  }

  /// Checks every kept cache against the files on the phone, in a worker and
  /// without reading a deck, and makes again only the languages whose cache
  /// does not match: one at a time, in idle slots, the shown language first
  /// (ADR-0062). The new cache replaces the old and is swapped in.
  Future<void> _verifyCaches() async {
    try {
      final set = deckCatalog.catalogSet;
      final verdicts = await set.verify();
      final stale = <String>[
        for (final e in verdicts.entries)
          if (!e.value.matches) e.key,
      ];
      final shown = shownLanguage;
      if (shown != null && stale.remove(shown)) stale.insert(0, shown);
      var pending = false;
      for (final code in stale) {
        if (_disposed) return;
        log.event('The $code cache does not match: ${verdicts[code]}');
        await _untilQuiet();
        if (_disposed) return;
        set.adult = settings.adultContent;
        await set.summarise(code);
        if (_disposed) return;
        pending = true;
        // The skill map and the rebuild of every screen are the work this
        // loop leaves on the UI isolate: done at once for the language on
        // screen, and once for all the others at the end, not once for each.
        if (code == shown) {
          _mapSkills();
          _notifyStructural('cache made again');
          pending = false;
        }
      }
      if (pending) {
        await _untilQuiet();
        if (_disposed) return;
        _mapSkills();
        _notifyStructural('caches made again');
      }
    } on Object catch (e, stack) {
      log.warning(describeError('Checking the decks cache failed', e, stack));
    }
  }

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

  Future<void> _load() async {
    try {
      // Progress may still be reading its log (#857): the catalog reads
      // meanwhile, and nothing shows or records until both are done.
      // `ignore` is safe: `ready` never throws (a failed read falls back to
      // unsaved in-memory progress), and it is awaited below in any case.
      final progressReady = progress.ready..ignore();
      // What is downloaded, before the catalog reads it. Never the network.
      final downloads = deckDownloads;
      if (downloads != null) await _span('downloads.open', downloads.open);
      if (_perLanguage) {
        // From the caches: only the language to show is read, and the skill
        // map comes from the summaries (ADR-0062).
        await _span('catalog', _loadStartup);
      } else {
        _wholeCatalog = await _span('catalog', deckCatalog.load);
        // The skill map first: the review log is replayed under it, so that
        // no replay is left to make on the UI isolate (#1699).
        _mapSkills();
      }
      await _span('progress ready (waited)', () => progressReady);
      await recommendationProgress.load();
      // Before anything is drawn or removed (ADR-0064).
      await _migrateLanguages();
      await _fillIntros();
      // What each finished language is finished for, before a choice can
      // move it.
      downloads?.wantsChanged(settings.spokenLanguages);
      _status = CatalogStatus.ready;
      log.event('Decks loaded: ${decks.length}');
      marks?.count('loaded', <String, Object?>{
        'decks': decks.length,
        'cards': decks.fold<int>(0, (sum, d) => sum + d.cards.length),
        'reviews': progress.log.length,
        'languages': <String>{for (final d in decks) d.language.code}.length,
      });
      _logKindProblems();
      unawaited(_afterLaunch());
      if (_perLanguage) unawaited(_verifyCaches());
      _settleReviewSoon();
    } catch (error, stack) {
      _loadError = error;
      _status = CatalogStatus.failed;
      log.error(describeError('Decks failed to load', error, stack));
      // The review log may be waiting for a skill map: none can come now, so
      // the wait is ended (an empty map, only before the log is read; a
      // progress that is ready is left as it is).
      try {
        if (progress case final DatabaseProgress p) p.releaseSkillsWait();
      } on Object catch (e, s) {
        log.error(describeError('Skill map release failed', e, s));
      }
    }
    _notifyStructural('catalog loaded');
    // Never asks: only a permission granted before lets the phone be
    // checked at launch (ADR-0014). Not awaited: the check can take
    // seconds, and until it answers speaking waits, not the app. Started
    // before the voices are asked, so that neither waits for the other.
    unawaited(_checkSpeechQuietly());
    if (launchQuiet == null) {
      await refreshVoices();
    } else {
      unawaited(_checkVoicesAtLaunch());
    }
  }

  /// The voice check at launch when the start is left alone ([launchQuiet]):
  /// the languages the learner learns and speaks first, a handful of
  /// platform calls, and every other language after the quiet time and an
  /// idle slot. Asking all of them at once took 3.5 s of the UI isolate's
  /// attention in the launch window (device log, 0.13.1). Never throws.
  Future<void> _checkVoicesAtLaunch() async {
    try {
      final mine = <String>{
        ...learningCodes,
        ...settings.spokenLanguages,
        ?shownLanguage,
      };
      await refreshVoices(tags: _voiceTagsOf(mine));
      await Future<void>.delayed(launchQuiet!);
      if (_disposed) return;
      await _idleSlot();
      if (_disposed) return;
      final all = <String>{for (final l in voiceLanguages) l.ttsTag};
      await refreshVoices(tags: all.difference(_voices.keys.toSet()));
    } on Object catch (e, stack) {
      log.warning(describeError('Voice check at launch failed', e, stack));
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

  Future<void> _checkSpeechQuietly() async {
    try {
      if (!await _speech.hasPermission() || _disposed) return;
    } catch (e) {
      log.warning('Speech error: permission ${_errorCode(e)}');
      return;
    }
    await startSpeech(quiet: true);
  }

  /// A speech or voice error's code for the app log: the engine's own, or
  /// else the error's type. Never what was said or spoken.
  static String _errorCode(Object error) => switch (error) {
    SpeechError(:final code) || TtsFailure(:final code) => code,
    _ => '${error.runtimeType}',
  };

  // ---------------------------------------------------------------------------
  // Speech recognition (#89, ADR-0014)

  bool? _speechReady;
  bool _speechChecking = false;
  Set<String> _speechLanguages = const <String>{};

  /// Whether the recogniser is ready: null until speaking has been switched
  /// on, false if the microphone was refused or the phone has none.
  bool? get speechReady => _speechReady;

  /// Whether this build has a recogniser at all, asked or not: without one
  /// there is no speaking to offer.
  bool get hasRecogniser => _speech is! NullSpeechEngine;

  /// Whether this build speaks at all: without an engine there is no voice
  /// missing from the phone to tell of.
  bool get hasSpeaker => _tts is! NullTtsEngine;

  /// Readies the recogniser and asks which languages it knows. Asks for the
  /// microphone permission if it has not been granted, so call it only when
  /// the learner switches speaking on.
  ///
  /// With [quiet], a browser with no recogniser (Firefox) is not logged as
  /// an error: the launch check would log it on every visit.
  Future<SpeechSetup> startSpeech({bool quiet = false}) async {
    var queues = _queueInputs();
    _speechChecking = true;
    queues = _notifyVoiceChange(queues);
    var setup = SpeechSetup.noRecogniser;
    try {
      final ready = await _speech.start();
      _speechReady = ready;
      _speechLanguages = ready ? await _recognised() : const <String>{};
      setup = ready
          ? SpeechSetup.ready
          : await _speech.hasPermission()
          ? SpeechSetup.noRecogniser
          : SpeechSetup.refused;
      if (setup != SpeechSetup.ready &&
          !(quiet &&
              _speech is OnlineOnlySpeech &&
              setup == SpeechSetup.noRecogniser)) {
        log.warning('Speech error: start ${setup.name}');
      }
    } catch (e) {
      log.warning('Speech error: start ${_errorCode(e)}');
      _speechReady = false;
      _speechLanguages = const <String>{};
    } finally {
      _speechChecking = false;
      if (!_disposed) _notifyVoiceChange(queues);
    }
    return setup;
  }

  /// The languages the recogniser lists, or none when it cannot say, which
  /// goes to the app log: every language is then tried on the device.
  Future<Set<String>> _recognised() async {
    try {
      return await _speech.languages();
    } catch (e) {
      log.warning('Speech error: languages ${_errorCode(e)}');
      return const <String>{};
    }
  }

  /// Asks the recogniser again which languages it knows, and forgets what
  /// listens found, for after installing a language pack. Does nothing
  /// unless speaking has been set up, so it never asks for the microphone.
  Future<void> recheckSpeech() async {
    if (_speechReady != true) return;
    settings.forgetFoundSpeech();
    await startSpeech();
  }

  /// Switches speaking on, asking for the microphone first (ADR-0014), or
  /// off. It stays off unless the recogniser is ready. Returns what came of
  /// switching it on, or [SpeechSetup.ready] for switching it off. Either
  /// way speaking is not offered again (wiki/Plan-Onboarding.md, section 8).
  Future<SpeechSetup> setSpeaking(bool on) async {
    if (!on) {
      settings
        ..setSkillEnabled(Skill.speaking, false)
        ..intros = settings.intros.ended(IntroId.speaking, IntroOutcome.done);
      return SpeechSetup.ready;
    }
    final setup = await startSpeech();
    settings
      ..setSkillEnabled(Skill.speaking, setup == SpeechSetup.ready)
      ..intros = settings.intros.ended(
        IntroId.speaking,
        setup == SpeechSetup.ready ? IntroOutcome.done : IntroOutcome.refused,
      );
    return setup;
  }

  /// Whether the phone can recognise [language], and where.
  ///
  /// Android 13 and later list only the on-device recogniser's languages,
  /// so one it does not list may still be heard online. A phone that lists
  /// none, because it cannot say, is tried on the device. Either way the
  /// first listen settles it, and is remembered in [settings].
  SpeechStatus speechStatus(LanguageInfo language) {
    if (_speechChecking) return SpeechStatus.checking;
    if (_speechReady != true) return SpeechStatus.off;
    final code = language.code;
    if (settings.speechUnsupported.contains(code)) return SpeechStatus.missing;
    // A browser recognises online only: the learner is asked first.
    final listed =
        _speech is! OnlineOnlySpeech &&
        (_speechLanguages.isEmpty || _speechLanguages.contains(code));
    if (listed && !settings.speechNotOnDevice.contains(code)) {
      return SpeechStatus.onDevice;
    }
    return settings.allowsOnlineSpeech(code)
        ? SpeechStatus.online
        : SpeechStatus.onlineOnly;
  }

  /// The shown language, when it is one the profile learns, speaking is on
  /// for it and the phone can recognise it only online, which the learner
  /// has not allowed: what Today says, and alerts once, so that its speaking
  /// questions are not skipped without a word (#233). Null otherwise,
  /// including in a browser, whose recogniser always listens online and asks
  /// first.
  LanguageInfo? get speechOnlineOnlyShown {
    final code = shownLanguage;
    if (code == null || _speech is OnlineOnlySpeech) return null;
    if (!settings.isEnabled(Skill.speaking) ||
        settings.isOffFor(Skill.speaking, code) ||
        !currentProfile.learns(code)) {
      return null;
    }
    final language = languageByCode(code);
    if (language == null || language.isNotation) return null;
    return speechStatus(language) == SpeechStatus.onlineOnly ? language : null;
  }

  /// Whether a speaking drill in [language] can be graded now.
  bool canHear(LanguageInfo language) =>
      // A private language with no voice has its speaking drills hidden
      // (#1017, task 14).
      !privateNoVoice(language) &&
      switch (speechStatus(language)) {
        SpeechStatus.onDevice || SpeechStatus.online => true,
        _ => false,
      };

  /// Whether a speaking question in [language] can be asked now, or asked
  /// after the learner is asked to allow listening online: a browser's
  /// recogniser, which only ever listens online. Find my level and placement
  /// plan Say on it, and a refused ask leaves Say not tested.
  bool canHearAfterAsking(LanguageInfo language) =>
      canHear(language) ||
      (_speech is OnlineOnlySpeech &&
          speechStatus(language) == SpeechStatus.onlineOnly);

  /// Listens for [language]: on the device while it may be recognised
  /// there, otherwise online if the learner allowed it. What a listen finds
  /// out is remembered: a language the device does not know, so that the
  /// drill can ask before going online, and one online does not know
  /// either, which is then [SpeechStatus.missing].
  Future<SpeechHeard> listenFor(LanguageInfo language) async {
    final code = language.code;
    final bool onDevice;
    switch (speechStatus(language)) {
      case SpeechStatus.onDevice:
        onDevice = true;
      case SpeechStatus.online:
        onDevice = false;
      case SpeechStatus.onlineOnly:
        return _logUnheard(
          language,
          const SpeechHeard.failed(SpeechFailure.notOnDevice),
        );
      case SpeechStatus.missing:
        return _logUnheard(
          language,
          const SpeechHeard.failed(SpeechFailure.unsupported),
        );
      case SpeechStatus.off || SpeechStatus.checking:
        return _logUnheard(
          language,
          const SpeechHeard.failed(SpeechFailure.noRecogniser),
        );
    }
    final heard = await _speech.listen(
      bcp47: language.ttsTag,
      onDevice: onDevice,
    );
    if (heard.failed) _logUnheard(language, heard);
    switch (heard.failure) {
      case SpeechFailure.notOnDevice when onDevice:
        settings.foundSpeech(code);
      case SpeechFailure.unsupported:
        settings.foundSpeech(code, unsupported: true);
      default:
    }
    return heard;
  }

  /// Puts a listen that gave nothing to grade in the app log (#162): the
  /// language, why, and the recogniser's own code, or "none" when the app
  /// knew beforehand. Never what was said. Returns [heard].
  SpeechHeard _logUnheard(LanguageInfo language, SpeechHeard heard) {
    final why = heard.failure ?? SpeechFailure.noMatch;
    log.warning(
      'Speech error: ${language.ttsTag} ${why.name} ${heard.code ?? 'none'}',
    );
    return heard;
  }

  /// Stops a listen early, keeping what was heard. A failure goes to the
  /// app log.
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (e) {
      log.warning('Speech error: stop ${_errorCode(e)}');
    }
  }

  // ---------------------------------------------------------------------------
  // Voices

  final Map<String, bool> _voices = <String, bool>{};

  /// Whether the phone has a voice for [language], by its `ttsTag`.
  ///
  /// A notation has none, and nothing to check: the IPA's examples are said
  /// in their own languages' voices (ADR-0041), and braille is read, not
  /// heard (ADR-0043).
  VoiceStatus voiceStatus(LanguageInfo language) => language.isNotation
      ? VoiceStatus.missing
      : switch (_voices[language.ttsTag]) {
          true => VoiceStatus.available,
          false => VoiceStatus.missing,
          null => VoiceStatus.checking,
        };

  /// Whether the phone can say [language]'s cards: it has the voice, or the
  /// course's other voice stands in for it ([backupVoice]).
  bool hasVoice(LanguageInfo language) =>
      voiceStatus(language) == VoiceStatus.available ||
      backupVoice(language) != null;

  /// The course's other voice that says [language]'s cards while the
  /// deck's own is missing from the phone, or null (#641): another voice
  /// tag of the same course that the phone has, in a script that
  /// [language]'s decks also give each card in (`target_scripts`). The
  /// Perso-Arabic decks are voiced `ur-PK`; with only the Hindi voice,
  /// `hi-IN`, installed, it says each card's Devanagari spelling.
  LanguageInfo? backupVoice(LanguageInfo language) => derived<LanguageInfo?>((
    'backupVoice',
    language.ttsTag,
    language.code,
    language.script,
    _unitStamp(language.code),
  ), () => _backupVoice(language));

  LanguageInfo? _backupVoice(LanguageInfo language) {
    // Only once the phone has said the deck's own voice is missing.
    if (language.isNotation || _voices[language.ttsTag] != false) return null;
    for (final other in voiceLanguages) {
      if (other.code == language.code &&
          other.ttsTag != language.ttsTag &&
          other.script != language.script &&
          _voices[other.ttsTag] == true &&
          _spelledIn(language, other.script)) {
        return other;
      }
    }
    return null;
  }

  /// Whether a deck voiced as [language] gives its cards in [script] too,
  /// not only names the script among the language's. Read one language at a
  /// time, the loaded decks are asked and the answer is kept against the
  /// language's unit, so that it is worked out again once the unit is read.
  bool _spelledIn(LanguageInfo language, String script) => derived<bool>(
    ('spelledIn', language.ttsTag, script, _unitStamp(language.code)),
    () => decks.any(
      (d) =>
          d.language.ttsTag == language.ttsTag &&
          d.deck.cards.any((c) => c.targetScripts.containsKey(script)),
    ),
  );

  /// Every voice the course of [code] uses, one language block per voice
  /// tag, in the order its decks name them: `hi-IN` and `ur-PK` for
  /// Hindustani.
  List<LanguageInfo> voiceBlocksOf(String code) => <LanguageInfo>[
    for (final language in voiceLanguages)
      if (language.code == code) language,
  ];

  /// Whether a voice can exist for [code]: its decks on the phone declare one
  /// (a `tts` tag), or none are on the phone to say. A language whose decks
  /// declare none, as a constructed language's often do, has no voice to
  /// test or install.
  bool hasDeclaredVoice(String code) {
    final blocks = voiceBlocksOf(code);
    return blocks.isEmpty || blocks.any((language) => language.tts != null);
  }

  /// Whether [language] can be heard now: the phone has a voice for it, and
  /// sound is on in Settings. What decides whether listening is drilled;
  /// with sound off it is skipped, as on a phone with no voice at all.
  /// [voiceStatus] stays the phone's own, for the Voices page; [hasVoice] is
  /// what decides whether a speaker shows.
  bool canSpeak(LanguageInfo language) =>
      settings.soundOn && hasVoice(language);

  /// [canSpeak], but a phone still being asked counts as having the voice:
  /// what the counts use, so that Listening is not dropped and then added
  /// back when the check answers (#857). Almost every phone has the voice,
  /// so the counts rarely move. A drill that needs the sound to play can
  /// still find it missing and says so then.
  bool _countsAsSpoken(LanguageInfo language) =>
      canSpeak(language) ||
      (settings.soundOn && voiceStatus(language) == VoiceStatus.checking);

  /// [canHear] for the counts, with the recogniser still being readied
  /// counted as able to (#857).
  bool _countsAsHeard(LanguageInfo language) =>
      canHear(language) || speechStatus(language) == SpeechStatus.checking;

  /// Every voice the app can say a word in: for each language the decks
  /// teach, one block per distinct voice tag its decks name (`hi-IN` and
  /// `ur-PK` for Hindustani, #641), then the languages they teach from,
  /// one per code, where no deck teaches them. The notations, which have
  /// no voice, left out. An IPA card's examples are said in these (ADR-0041).
  List<LanguageInfo> get voiceLanguages {
    // Asked for by every deck's voice check, so kept until the catalog
    // changes, or until the directory does when it is read one language at a
    // time.
    final epoch = _perLanguage
        ? deckCatalog.catalogSet.summaries?.epoch ?? 0
        : 0;
    if (identical(_voiceCatalog, _catalog) && _voiceEpoch == epoch) {
      return _voiceList;
    }
    final found = <String, LanguageInfo>{};
    for (final entry in _catalog.decks) {
      final language = entry.language;
      if (!language.isNotation) {
        found.putIfAbsent(
          '${language.code}/${language.ttsTag}',
          () => language,
        );
      }
    }
    // A language whose unit is not read has its voice asked about as well,
    // as its summary names it (ADR-0062, P-C5).
    final known = _perLanguage
        ? deckCatalog.catalogSet.knownSummaries
        : const <LanguageSummary>[];
    for (final summary in known) {
      final language = summary.info;
      if (!language.isNotation) {
        found.putIfAbsent(
          '${language.code}/${language.ttsTag}',
          () => language,
        );
      }
    }
    final codes = <String>{for (final language in found.values) language.code};
    for (final entry in _catalog.decks) {
      final native = entry.deck.native;
      if (codes.add(native.code)) {
        found['${native.code}/${native.ttsTag}'] = native;
      }
    }
    for (final summary in known) {
      for (final course in summary.courses) {
        final native = course.nativeLanguage;
        if (codes.add(native.code)) {
          found['${native.code}/${native.ttsTag}'] = native;
        }
      }
    }
    _voiceCatalog = _catalog;
    _voiceEpoch = epoch;
    return _voiceList = List<LanguageInfo>.unmodifiable(found.values);
  }

  Catalog? _voiceCatalog;
  int _voiceEpoch = 0;
  List<LanguageInfo> _voiceList = const <LanguageInfo>[];

  /// The language with [code], as the decks name it, or null when none does:
  /// what an example in that language is said in.
  LanguageInfo? languageByCode(String code) {
    for (final language in voiceLanguages) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// Asks the engine about every catalog language again, for when the
  /// learner has been off to install a voice.
  ///
  /// With [tags], only those voices: the others keep their last answer.
  Future<void> refreshVoices({Set<String>? tags}) async {
    // Every language is asked at once, and this notifies once, when the
    // last has answered (#857).
    final all = <String>{for (final l in voiceLanguages) l.ttsTag};
    final asked = tags == null ? all : all.intersection(tags);
    if (asked.isEmpty && tags != null) return;
    final answers = await _span(
      'refreshVoices',
      () => Future.wait(<Future<bool>>[
        for (final tag in asked) _voiceAvailable(tag),
      ]),
      extra: <String, Object?>{'tags': asked.length},
    );
    // A language read after the first screens asks without being waited for.
    if (_disposed) return;
    final before = _queueInputs();
    for (final (index, tag) in asked.indexed) {
      _voices[tag] = answers[index];
    }
    // The answers move the queues only if the counts see a difference: a
    // phone that has the voice, as nearly all do, changes nothing (#857).
    _notifyVoiceChange(before);
  }

  /// Asks the engine about the voices of [languages] not asked about yet:
  /// setup reads its questions aloud in languages no deck may name.
  Future<void> checkVoices(Iterable<LanguageInfo> languages) async {
    final asked = <String>{
      for (final language in languages)
        if (!_voices.containsKey(language.ttsTag)) language.ttsTag,
    }.toList();
    if (asked.isEmpty) return;
    final answers = await Future.wait(<Future<bool>>[
      for (final tag in asked) _voiceAvailable(tag),
    ]);
    if (_disposed) return;
    final before = _queueInputs();
    for (final (index, tag) in asked.indexed) {
      _voices[tag] = answers[index];
    }
    _notifyVoiceChange(before);
  }

  Future<bool> _voiceAvailable(String tag) async {
    try {
      return await _tts.isLanguageAvailable(tag);
    } catch (e) {
      log.warning('Voice error: $tag availability ${_errorCode(e)}');
      return false;
    }
  }

  /// The voices the engine offers for [language]: none when it cannot say,
  /// which goes to the app log.
  Future<List<TtsVoice>> voicesFor(LanguageInfo language) async {
    try {
      return await _tts.voicesFor(language.ttsTag);
    } catch (e) {
      log.warning('Voice error: ${language.ttsTag} voices ${_errorCode(e)}');
      return const <TtsVoice>[];
    }
  }

  /// Speaks [text] in [language] at the learner's speech rate, or slower,
  /// in the voice chosen for it on the Voices page (#123). Completes when
  /// playback ends. Does nothing without a voice, or while sound is off in
  /// Settings.
  ///
  /// Returns the engine's error code when it could not speak, or null. The
  /// error goes to the app log too, by its code and the language, never
  /// the text.
  Future<String?> speak(
    String text,
    LanguageInfo language, {
    bool slower = false,
  }) async {
    if (!settings.soundOn) return null;
    try {
      await _tts.speak(
        text,
        bcp47: language.ttsTag,
        rate: settings.ttsRate(slower: slower),
        voice: settings.voiceFor(language.code),
      );
      return null;
    } catch (e) {
      final code = _errorCode(e);
      log.warning('Voice error: ${language.ttsTag} $code');
      return code;
    }
  }

  /// Says [card]'s target in [language]: its own recording, a person's
  /// voice, where it has one on the phone (#518), else the phone's voice
  /// ([speak]). A recording is only ever of exactly the card's text, so a
  /// sentence with none is always spoken. A recording that cannot play is
  /// logged, and the phone's voice says the card instead.
  Future<String?> speakCard(
    Card card,
    LanguageInfo language, {
    bool slower = false,
  }) async {
    if (!settings.soundOn) return null;
    if (mediaFile(card.audio) case final file?) {
      try {
        // "Slower" plays a recording at 0.7 times its speed.
        await _clips.play(file, rate: slower ? 0.7 : 1);
        return null;
      } catch (e) {
        log.warning('Recording error: ${card.id} ${e.runtimeType}');
      }
    }
    // While the deck's own voice is missing, the course's other voice says
    // the card's spelling in its own script (#641). A card with none, such
    // as a bare mark, is not said.
    if (backupVoice(language) case final backup?) {
      final spelling = card.targetIn(
        backup.script,
        firstScript: language.script,
      );
      return spelling == null ? null : speak(spelling, backup, slower: slower);
    }
    return speak(card.target, language, slower: slower);
  }

  Future<void> stopSpeaking() async {
    await _clips.stop();
    await _tts.stop();
  }

  // ---------------------------------------------------------------------------
  // Profiles

  final List<Profile> _profiles;
  String _currentProfileId;
  int _nextProfile = 1;

  /// Everyone practising on this phone. In memory until #3.
  List<Profile> get profiles => List<Profile>.unmodifiable(_profiles);

  /// The profile practising now. A profile with no languages of its own,
  /// such as the default one, learns those its settings name once the
  /// learner has chosen (#117): profiles are not stored yet (#3), and
  /// settings are. A profile made with its own languages keeps them.
  Profile get currentProfile {
    final profile = profileById(_currentProfileId) ?? _profiles.first;
    final chosen = settings.learningLanguages;
    return chosen.isEmpty || profile.languages != null
        ? profile
        : profile.copyWith(languages: chosen.toSet());
  }

  Profile? profileById(String id) {
    for (final profile in _profiles) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  /// Makes [id] the current profile. Checking a PIN first is the caller's
  /// business: see [checkPin].
  void selectProfile(String id) {
    if (id == _currentProfileId || profileById(id) == null) return;
    _currentProfileId = id;
    _notifyStructural('profile');
  }

  /// Sets the languages the current profile learns (#117): its own, if it
  /// was made with some, else the setting a profile without its own follows.
  void setLearningLanguages(List<String> codes) {
    final i = _profiles.indexWhere((p) => p.id == _currentProfileId);
    final at = i < 0 ? 0 : i;
    final profile = _profiles[at];
    if (profile.languages == null) {
      settings.learningLanguages = codes;
      settleCourses();
      return;
    }
    _profiles[at] = profile.copyWith(languages: codes.toSet());
    _notifyStructural('profile');
    settleCourses();
  }

  /// Adds a profile and returns it. It does not become current; call
  /// [selectProfile] for that.
  Profile createProfile({
    required String name,
    required Set<String> languages,
    AvatarShape shape = AvatarShape.cookie,
    AvatarTone tone = AvatarTone.secondary,
    String? pin,
    String nativeLanguage = 'en',
  }) {
    var id = 'profile-${_nextProfile++}';
    while (profileById(id) != null) {
      id = 'profile-${_nextProfile++}';
    }
    final profile = Profile(
      id: id,
      name: name.trim(),
      languages: Set<String>.unmodifiable(languages),
      shape: shape,
      tone: tone,
      pin: pin,
      nativeLanguage: nativeLanguage,
    );
    _profiles.add(profile);
    _notifyStructural('profile');
    return profile;
  }

  /// Whether [pin] opens [profileId]. A profile without a PIN opens with any.
  bool checkPin(String profileId, String pin) {
    final profile = profileById(profileId);
    return profile != null && (profile.pin == null || profile.pin == pin);
  }

  // ---------------------------------------------------------------------------
  // Sessions

  /// The modes a session may use: skills the learner has switched on, whose
  /// drill is available, and which the scheduler knows.
  Set<DrillMode> get sessionModes => _modes(ignorePauses: false);

  Set<DrillMode> _modes({required bool ignorePauses}) => <DrillMode>{
    for (final skill in Skill.values)
      if (settings.isEnabled(skill) &&
          (ignorePauses || !settings.isPaused(skill, now())) &&
          features.isAvailable(skill.feature))
        ...skill.modes,
  };

  /// Whether lessons ask a card a mode: its language's switches and, for a
  /// letter deck, how well its letters are known ([LessonRules]). With
  /// [studying], a learner chose the cards, so a letter deck the course
  /// leaves out is asked all the same. Each deck's rules are read once.
  bool Function(Card card, DrillMode mode) _lessonsAsk({
    bool studying = false,
  }) {
    final decks = <String, bool Function(DrillMode mode)>{};
    return (card, mode) => decks.putIfAbsent(card.deckId, () {
      final entry = deckOf(card);
      if (entry == null) return (_) => true;
      final rules = lessonRulesOf(entry.language.code);
      final letters = letterScriptOf(entry);
      return (mode) => rules.allows(mode, letters: letters, studying: studying);
    })(mode);
  }

  /// Whether lessons ask a pair of one of [languages], whose units are not
  /// loaded: only the log says whether its card is a letter one.
  bool Function(ProgressKey key) _askedByLog(Set<String> languages) {
    final letters = <String>{};
    // A passage's question is kept with the letter decks and is no letter.
    final passages = <String>{};
    for (final event in progress.log) {
      if (!languages.contains(languageOfId(event.cardId))) continue;
      if (event.mode == DrillMode.reading) {
        passages.add(event.cardId);
      } else if (progress.skills.isScriptDeck(event.deckId)) {
        // Heard only, it is told by its deck, where that one is loaded.
        if (deckById(event.deckId)?.deck.kind == DeckKind.reading) {
          passages.add(event.cardId);
        } else {
          letters.add(event.cardId);
        }
      }
    }
    letters.removeAll(passages);
    final rules = <String, LessonRules>{
      for (final code in languages) code: lessonRulesOf(code),
    };
    return (key) =>
        rules[languageOfId(key.cardId)]?.allowsSome(
          key.mode,
          letters: letters.contains(key.cardId),
        ) ??
        false;
  }

  /// Whether a pair counts as due, as Today counts it: in the decks the
  /// profile learns, in the skills switched on and lessons ask, and not set
  /// aside.
  ///
  /// A language the catalog has not read (one language at a time, ADR-0062)
  /// counts by the log: a pair of a language the profile learns that is on
  /// the phone is due without a look at the language's cards, which are not
  /// loaded. It differs from the exact count only by a card a deck update
  /// removed, and is exact once the language is loaded. Only a count across
  /// languages ([onlyShown] false) reads this; the shown language is loaded.
  bool Function(ProgressKey key) _countsAsDue({bool onlyShown = true}) {
    final modes = _modes(ignorePauses: true);
    final learned = <String, Card>{};
    for (final entry
        in onlyShown ? profileDecks : _learnedDecks(onlyShown: false)) {
      for (final card in entry.cards) {
        learned.putIfAbsent(card.id, () => card);
      }
    }
    final asks = _lessonsAsk();
    final byLog = onlyShown ? const <String>{} : _learnedUnloadedLanguages();
    final logged = byLog.isEmpty ? null : _askedByLog(byLog);
    final leeches = progress.leechEffects;
    return (key) {
      final card = learned[key.cardId];
      return (card != null
              ? asks(card, key.mode)
              : logged?.call(key) ?? false) &&
          modes.contains(key.mode) &&
          !leeches.isSetAside(key) &&
          !_restsAsPlaced(key);
    };
  }

  /// The languages the profile learns that are on the phone and whose units
  /// are not loaded: the ones a count of due pairs takes from the log alone.
  /// None when the catalog is read whole.
  Set<String> _learnedUnloadedLanguages() {
    if (!_perLanguage) return const <String>{};
    final profile = currentProfile;
    final set = deckCatalog.catalogSet;
    return <String>{
      for (final language in languages)
        if (profile.learns(language.code) &&
            !set.loadOf(language.code).isLoaded)
          language.code,
    };
  }

  /// Whether [language] has a review due now, counted from the log alone:
  /// for a language whose unit is not loaded, such as the dot on the language
  /// bar or the next language a summary offers. The same pairs
  /// [dueForecast] counts, so the two agree.
  bool hasDueInLog(String language) {
    final modes = _modes(ignorePauses: true);
    final asked = _askedByLog(<String>{language});
    final leeches = progress.leechEffects;
    final due = progress.dueByDay(
      now(),
      days: 1,
      counts: (key) =>
          languageOfId(key.cardId) == language &&
          asked(key) &&
          modes.contains(key.mode) &&
          !leeches.isSetAside(key) &&
          !_restsAsPlaced(key),
    );
    return due.first > 0;
  }

  /// Cards due tomorrow, as Today will count them: in the decks the profile
  /// learns, in the skills switched on, and not set aside.
  int dueTomorrow() => progress.dueTomorrow(now(), counts: _countsAsDue());

  /// Cards due by the end of each of the next [days] days, counted as Today
  /// counts them and across every language the profile learns (the language
  /// bar's choice does not narrow it): index 0 is today. What the daily
  /// reminder is planned from (#90).
  ///
  /// A language not loaded (one language at a time, ADR-0062) counts from the
  /// log alone, with no unit read: see [_countsAsDue].
  List<int> dueForecast({int days = 7}) => progress.dueByDay(
    now(),
    days: days,
    counts: _countsAsDue(onlyShown: false),
  );

  /// Whether this version can drill anything in [entry]: some card has a
  /// mode whose drill is available. A grammar deck cannot until its drill
  /// ships (#14). The learner's own skill switches do not count here.
  bool canDrill(DeckEntry entry) {
    final shipped = <DrillMode>{
      for (final skill in Skill.values)
        if (features.isAvailable(skill.feature)) ...skill.modes,
    };
    return entry.cards.any(
      (card) => card
          .modesIn(ttsAvailable: true, siblings: siblingsOf(card))
          .any(shipped.contains),
    );
  }

  /// The languages with something to do in Today's session, each its own
  /// session (`DrillRequest.today(language:)`), in the order the learner
  /// chose to learn them, then the decks' order.
  List<LanguageInfo> get todayLanguages {
    final all = <String, LanguageInfo>{
      for (final entry in profileDecks) entry.language.code: entry.language,
    };
    final chosen = settings.learningLanguages;
    final order = <String>[
      ...chosen.where(all.containsKey),
      ...all.keys.where((code) => !chosen.contains(code)),
    ];
    return <LanguageInfo>[
      for (final (index, code) in order.indexed)
        // A language not worked out yet has nothing shown until it is.
        if (lazyFor<bool>(
              'hasToday',
              code,
              () => buildSession(DrillRequest.today(language: code)).isNotEmpty,
              first: firstLanguage(index),
            ) ??
            false)
          all[code]!,
    ];
  }

  /// The languages the summary after [finished]'s part of Today offers
  /// next (#528): the others of [languageChoices], in their order, with
  /// something left in their own session. Starting one switches the
  /// language bar to it.
  List<LanguageInfo> nextTodayLanguages(String finished) => <LanguageInfo>[
    for (final language in languageChoices)
      if (language.code != finished && _hasTodayWork(language.code)) language,
  ];

  /// Whether [code] has something left in its own session: its queue, or for
  /// a language not read yet, a review due in the log (the cards are not
  /// loaded to ask).
  bool _hasTodayWork(String code) {
    final request = DrillRequest.today(language: code);
    return isSessionLoading(request)
        ? hasDueInLog(code)
        : buildSession(request).isNotEmpty;
  }

  /// The queue for [request], built by [SessionQueue] from the catalog, the
  /// progress store, the settings, the feature registry and the voices.
  ///
  /// Today's counts, a deck's counts and the drill itself all come from
  /// here, so they always agree.
  /// [ignorePauses] builds it as if no skill were paused: a pause lasts an
  /// hour and does not make a deck finished, so [notStudiedIn] ignores it.
  SessionQueue buildSession(DrillRequest request, {bool ignorePauses = false}) {
    // One language at a time, a queue for a language not read yet is empty
    // and not kept: the caller reads it first ([ensureRequestLoaded]).
    if (isSessionLoading(request)) return SessionQueue.empty;
    // A queue is immutable, so one built for the same request is shared
    // until progress, settings or this state change (#852).
    List<String>? sorted(Iterable<String>? values) =>
        values == null ? null : (values.toList()..sort());
    final key = (
      'buildSession',
      sorted(request.deckIds)?.join('\u0000'),
      request.skill,
      sorted(request.skills?.map((s) => s.name))?.join(','),
      sorted(request.tags)?.join('\u0000'),
      request.newOnly,
      request.numbers,
      request.untaught,
      request.revise,
      request.lesson,
      request.daily,
      request.language,
      request.limit,
      sorted(request.cardIds)?.join('\u0000'),
      request.script,
      // A drillable-only queue reads the voices and the recogniser as they
      // are, not as the counts take them, so it follows every answer of
      // theirs (#1009).
      request.drillableOnly ? _voiceChanges : null,
      ignorePauses,
    );
    // The cache is per language, so an answer in one leaves the others'
    // queues cached (#852). A request over several languages is scoped '*'.
    var scope = request.language;
    if (scope == null && request.deckIds != null) {
      for (final id in request.deckIds!) {
        final code = deckById(id)?.language.code;
        scope = scope == null || scope == code ? code : '*';
      }
    }
    scope ??= '*';
    // Approximation: the clock counts in 30 second steps, so a card that
    // falls due shows up to 30 seconds late in a cached queue.
    final stamp = _stampOf(scope);
    final cache = _sessions.putIfAbsent(scope, _SessionCache.new);
    if (cache.stamp != stamp) {
      if (cache.queues.isNotEmpty) {
        queueCounts.countDropped(_changedIn(cache.stamp, stamp));
      }
      cache.queues.clear();
      cache.stamp = stamp;
    }
    final kept = cache.queues[key];
    if (kept != null) return kept;
    sessionBuilds[scope] = (sessionBuilds[scope] ?? 0) + 1;
    queueCounts.sessions++;
    // Building a skill's tile may ask for the day's queue, so the map is not
    // held open meanwhile.
    final queue = _buildSession(request, ignorePauses: ignorePauses);
    return cache.queues[key] = queue;
  }

  /// Whether the language [request] draws on is on the phone and not read
  /// yet, so that [buildSession] has nothing to build from: the caller waits
  /// on [ensureRequestLoaded] and builds again. Never true when the catalog
  /// is read whole. A request that names no language takes the language the
  /// bar shows.
  bool isSessionLoading(DrillRequest request) {
    if (!_perLanguage) return false;
    final named = request.languages;
    final codes = named.isNotEmpty ? named : <String>{?shownLanguage};
    return codes.any((code) => !languageLoad(code).isLoaded && _onPhone(code));
  }

  /// Whether the language [code] is on the phone and its unit is not read
  /// yet or being read, so that a screen of it draws a spinner and not an
  /// empty state. Never true when the catalog is read whole, nor for a unit
  /// that failed.
  bool isLanguageReading(String code) {
    if (!_perLanguage) return false;
    final phase = languageLoad(code).phase;
    return (phase == LoadPhase.notLoaded || phase == LoadPhase.loading) &&
        _onPhone(code);
  }

  bool _onPhone(String code) => summaryOf(code) != null;

  /// Reads the units [request] draws on that are not loaded, in a worker, so
  /// that [buildSession] and the lesson and daily builders have the cards.
  /// Does nothing when the catalog is read whole. Never throws: a language
  /// that cannot be read stays failed and its session is empty.
  Future<void> ensureRequestLoaded(DrillRequest request) async {
    if (!_perLanguage) return;
    final named = request.languages;
    final codes = named.isNotEmpty ? named : <String>{?shownLanguage};
    for (final code in codes) {
      if (_onPhone(code)) await ensureLoaded(code);
    }
  }

  /// What [skill]'s tile on Today counts and starts (#1009): every card
  /// waiting in the skill, whatever the day's time budget, and only what can
  /// be drilled now. The tile's number is this queue's length and tapping
  /// the tile drills this queue ([DrillRequest.tile]), so the two cannot
  /// differ. Empty while the skill is switched off.
  SessionQueue skillTile(Skill skill) => settings.isEnabled(skill)
      ? buildSession(DrillRequest.tile(skill))
      : SessionQueue.empty;

  // Versions that say what a cached queue was built from (#852). An answer
  // follows the progress store's own version of its language (a baseline
  // change touches them all); any other change to progress, a settings
  // change and a structural change (decks, voices, profile) bump the rest.
  final Map<String, _SessionCache> _sessions = <String, _SessionCache>{};
  int _anyProgressVersion = 0;
  int _otherProgressVersion = 0;
  int _settingsVersion = 0;
  int _structureVersion = 0;
  String? _recordingLanguage;

  /// How many queues were built, by scope, for the tests: no answer may
  /// build one for a language it did not touch.
  @visibleForTesting
  final Map<String, int> sessionBuilds = <String, int>{};

  /// How often the queues and Today's numbers were worked out and what is
  /// kept of them was dropped, with why, for the start's marks.
  final QueueCounts queueCounts = QueueCounts();

  void _progressChanged() {
    homeWidget.changed();
    _anyProgressVersion++;
    final language = _recordingLanguage;
    if (language == null) {
      _otherProgressVersion++;
      // An import or a restore changes the log other than at its end; a
      // refit does not, and keeps what was counted.
      final length = progress.log.length;
      if (_newWordsAt?.read != length) _newWordsAt = null;
      if (_timesRead != length) {
        _answerTimes.clear();
        _timesRead = 0;
      }
    }
  }

  void _settingsChanged() {
    // One of the app's own records (a fact shown, a badge earned, the update
    // check) is read by no queue: what is kept stays.
    if (!settings.notifyingOwnRecord) _settingsVersion++;
    // A language newly wanted is a download to finish, not an update.
    deckDownloads?.wantsChanged(settings.spokenLanguages);
  }

  /// A work was marked or un-marked completed: its questions join or leave the
  /// lessons and reviews, so what was kept for a queue is dropped (T25).
  void _marksChanged() {
    _structureVersion++;
    queueCounts.countStructural('work marked');
    _forgetPending();
  }

  final Map<String, _Kept> _keptValues = <String, _Kept>{};

  /// [compute]'s value for [key] about language [code], kept until that
  /// language's progress, the settings or the structure change: an answer
  /// in another language leaves it (#853).
  T keptFor<T>(String code, Object key, T Function() compute) {
    final stamp = _stampOf(code);
    final kept = _keptValues.putIfAbsent(code, _Kept.new);
    if (kept.stamp != stamp) {
      if (kept.values.isNotEmpty) {
        queueCounts.countDropped(_changedIn(kept.stamp, stamp));
      }
      kept.values.clear();
      kept.stamp = stamp;
    }
    if (kept.values.containsKey(key)) return kept.values[key] as T;
    // [compute] may ask for other values kept about the language, so the map
    // is not held open while it runs.
    final value = compute();
    kept.values[key] = value;
    return value;
  }

  void _structureChanged() {
    if (_lazyNotifying || _keepStructure) return;
    _structureVersion++;
    queueCounts.countStructural(_structureCause ?? 'other');
  }

  /// Why the notification being sent is a structural change, for
  /// [queueCounts]; null outside [_notifyStructural].
  String? _structureCause;

  /// Notifies of a structural change (decks, voices, profile), which drops
  /// what is kept for every queue, and says why in [queueCounts].
  void _notifyStructural(String cause) {
    _structureCause = cause;
    try {
      notifyListeners();
    } finally {
      _structureCause = null;
    }
  }

  /// Set while a notification is sent about a change that leaves every
  /// queue as it was (#857): it is not a structural change, so nothing
  /// kept for a queue is dropped.
  bool _keepStructure = false;

  /// Notifies without calling the change structural.
  void _notifyKeepingStructure() {
    _keepStructure = true;
    try {
      notifyListeners();
    } finally {
      _keepStructure = false;
    }
  }

  /// How many times the voices or the recogniser changed: what a
  /// drillable-only queue is kept against ([DrillRequest.drillableOnly]).
  int _voiceChanges = 0;

  /// What the queues read from the voices and the recogniser, as the counts
  /// see it (#857): for each language the decks teach, whether it counts as
  /// spoken and as heard.
  List<bool> _queueInputs() {
    final seen = <String>{};
    final inputs = <bool>[];
    for (final entry in decks) {
      final language = entry.language;
      if (!seen.add('${language.code}/${language.ttsTag}/${language.script}')) {
        continue;
      }
      inputs
        ..add(_countsAsSpoken(language))
        ..add(_countsAsHeard(language));
    }
    return inputs;
  }

  /// Notifies about a change to the voices or the recogniser. It is a
  /// structural change only if what the queues read from them changed since
  /// [before]; returns what they read now.
  List<bool> _notifyVoiceChange(List<bool> before) {
    // What was worked out from the old answers must not be read again.
    _derived.clear();
    _voiceChanges++;
    final now = _queueInputs();
    var same = now.length == before.length;
    for (var i = 0; same && i < now.length; i++) {
      same = now[i] == before[i];
    }
    if (same) {
      _notifyKeepingStructure();
    } else {
      _notifyStructural('voices');
    }
    return now;
  }

  /// What a value kept for language [scope] ('*' for all) was worked out
  /// from. Approximation: the clock counts in 30 second steps, so a card
  /// that falls due shows up to 30 seconds late in a kept value.
  _Stamp _stampOf(String scope) => (
    answers: scope == '*' ? _anyProgressVersion : progress.versionOf(scope),
    progress: _otherProgressVersion,
    settings: _settingsVersion,
    structure: _structureVersion,
    clock: now().millisecondsSinceEpoch ~/ 30000,
    unit: _unitStamp(scope),
  );

  /// What differs between two stamps, for [queueCounts].
  static String _changedIn(_Stamp? from, _Stamp to) {
    if (from == null) return 'first';
    final parts = <String>[
      if (from.answers != to.answers) 'answer',
      if (from.progress != to.progress) 'progress',
      if (from.settings != to.settings) 'settings',
      if (from.structure != to.structure) 'structure',
      if (from.clock != to.clock) 'clock',
      if (from.unit != to.unit) 'unit',
    ];
    return parts.isEmpty ? 'nothing' : parts.join('+');
  }

  /// What the loaded units were read as, for a value kept about [scope]
  /// ('*' for all): reading another language's unit leaves a language's kept
  /// values as they were, and reading its own drops them (ADR-0062). Always 0
  /// when the catalog is read whole.
  int _unitStamp(String scope) {
    if (!_perLanguage) return 0;
    final set = deckCatalog.catalogSet;
    return scope == '*' ? set.versionSum : set.versionOf(scope);
  }

  // Batching (#852): Today's value for a language that is not among the
  // first few is worked out in an idle slot, one language at a time, and
  // until then the last one worked out shows, so that no frame works out
  // every language of a learner of forty.
  static const int _lazyAfter = 4;
  final Map<String, (Object, Object?)> _lazy = <String, (Object, Object?)>{};
  final Map<String, void Function()> _lazyPending = <String, void Function()>{};
  bool _lazyScheduled = false;
  bool _lazyNotifying = false;

  /// [compute]'s value for [kind] of language [code], the one worked out
  /// for the current stamp, or when [first] (one of the first languages)
  /// worked out now. Otherwise the last value, or null when there is none
  /// yet, and a refresh is queued.
  T? lazyFor<T>(
    String kind,
    String code,
    T Function() compute, {
    required bool first,
  }) {
    final key = '$kind/$code';
    final stamp = _stampOf(code);
    final kept = _lazy[key];
    if (kept != null && kept.$1 == stamp) return kept.$2 as T?;
    if (first || _lazyOff) {
      final value = compute();
      _lazy[key] = (stamp, value);
      _lazyPending.remove(key);
      return value;
    }
    _lazyPending[key] = () => _lazy[key] = (_stampOf(code), compute());
    _scheduleLazy();
    return kept?.$2 as T?;
  }

  /// Whether the language at [index] of Today's order is one of those
  /// worked out at once.
  static bool firstLanguage(int index) => index < _lazyAfter;

  /// Set by the tests, which have no idle slots to wait for.
  @visibleForTesting
  bool lazyOff = false;
  bool get _lazyOff => lazyOff;

  void _scheduleLazy() {
    if (_lazyScheduled || _disposed) return;
    _lazyScheduled = true;
    try {
      SchedulerBinding.instance.scheduleTask<void>(_runLazy, Priority.idle);
    } catch (_) {
      _lazyScheduled = false;
      _lazyOffNow();
    }
  }

  /// Without a scheduler there is nothing to wait for: work the queue out.
  void _lazyOffNow() {
    while (_lazyPending.isNotEmpty) {
      _lazyPending.remove(_lazyPending.keys.first)!();
    }
  }

  void _runLazy() {
    _lazyScheduled = false;
    if (_disposed || _lazyPending.isEmpty) return;
    _lazyPending.remove(_lazyPending.keys.first)!();
    // Tell the screens without making every kept value stale.
    _lazyNotifying = true;
    try {
      notifyListeners();
    } finally {
      _lazyNotifying = false;
    }
    if (_lazyPending.isNotEmpty) _scheduleLazy();
  }

  // ---------------------------------------------------------------------------
  // Today's saved summary (#875)

  /// What a saved summary was worked out for: see [TodaySummaries.stamp].
  String get _todayStamp => TodaySummaries.stamp(
    languages: <String>[
      ...<String>{...settings.learningLanguages, ...?currentProfile.languages},
    ],
    enabled: <Skill>[
      for (final skill in Skill.values)
        if (settings.isEnabled(skill)) skill,
    ],
    day: now(),
  );

  /// The language a summary is kept under: the one shown, or `*`. Worked
  /// out from the languages learned alone, never the catalog: a summary is
  /// read while the catalog loads, when [shownLanguage] has no language
  /// yet, so it must be filed under the same name before and after.
  String get _todayScope =>
      LanguageChoice.shown(settings.languageChoice, <String>[
        ...<String>{
          ...settings.learningLanguages,
          ...?currentProfile.languages,
        },
      ]) ??
      '*';

  /// The skill-tile numbers Today last showed for the language shown, read
  /// from the small summary saved with the settings, so that Today can draw
  /// its tiles while the catalog loads. Null when none was saved, or when it
  /// is stale: written by another app version, for other languages or with
  /// other skills switched on, or on another day.
  TodaySummary? get savedToday => TodaySummaries.read(
    saved: settings.todaySummary,
    stamp: _todayStamp,
    language: _todayScope,
  );

  TodaySummary? _todayPending;
  bool _todayScheduled = false;

  /// Keeps [summary], Today's live numbers for the language shown, for the
  /// next launch. Debounced: the latest of those given by the end of the
  /// frame is written, and nothing is written if it is what is saved
  /// already. It waits for the frame's end, not for an idle slot, because
  /// an idle task leaves a timer pending when the screen is closed.
  void rememberToday(TodaySummary summary) {
    if (_disposed) return;
    _todayPending = summary;
    // The stamp and the scope are read when it is written, so that a
    // change of language in between is not filed under the old one.
    _todayLanguage = _todayScope;
    if (_todayScheduled) return;
    _todayScheduled = true;
    try {
      SchedulerBinding.instance.addPostFrameCallback((_) => flushToday());
    } catch (_) {
      // Without a scheduler there is nothing to wait for.
      flushToday();
    }
  }

  String? _todayLanguage;

  /// Writes the pending summary now. The tests call it, having no frame to
  /// wait for.
  @visibleForTesting
  void flushToday() {
    _todayScheduled = false;
    final summary = _todayPending;
    final language = _todayLanguage;
    _todayPending = null;
    if (_disposed || summary == null || language == null) return;
    final text = TodaySummaries.write(
      saved: settings.todaySummary,
      stamp: _todayStamp,
      language: language,
      summary: summary,
    );
    if (text != settings.todaySummary) settings.todaySummary = text;
  }

  /// Whether [deckId] is a script deck with something of the script to teach:
  /// a passage deck listed with the letters holds none.
  bool _isScriptTaught(String deckId) =>
      progress.skills.isScriptDeck(deckId) &&
      deckById(deckId)?.deck.kind != DeckKind.reading;

  /// Words first drilled today, counted from the log once and then from
  /// the answers added since, so an answer costs one event and not the
  /// whole log. A word placement credited today was not taught, so it is not
  /// one of them (#2411). [now] is the clock.
  int newWordsToday(DateTime now) {
    final today = dateOnly(now);
    final log = progress.log;
    var at = _newWordsAt;
    if (at == null || at.day != today || log.length < at.read) {
      at = _newWordsAt = _NewWords(today);
    }
    for (var i = at.read; i < log.length; i++) {
      final e = log[i];
      // A word tried and not learned yet is no new word (Plan-Learned-Rule).
      if (e.attempt) continue;
      final pair = (e.cardId, e.mode);
      if (e.hasCreditShape) {
        at.creditedPairs[pair] = momentOf(e.at);
      } else if (e.at.isBefore(today)) {
        at.answeredEarlier.add(pair);
      } else if (isSameDay(e.at, now)) {
        at.answeredToday.add(pair);
      }
      if (e.at.isBefore(today)) {
        at.earlier.add(e.cardId);
        at.earlierPairs.add((e.cardId, e.mode));
      } else if (isSameDay(e.at, now)) {
        (e.hasCreditShape ? at.credited : at.todays).add(e.cardId);
        at.todaysPairs.putIfAbsent((
          e.cardId,
          e.mode,
        ), () => e.at.millisecondsSinceEpoch ~/ 1000);
        if (e.mode != DrillMode.reading && _isScriptTaught(e.deckId)) {
          at.todaysScript.putIfAbsent(
            e.cardId,
            () => e.at.millisecondsSinceEpoch ~/ 1000,
          );
        }
      }
    }
    at.read = log.length;
    return at.todays
        .where((id) => !at!.earlier.contains(id) && !at.credited.contains(id))
        .length;
  }

  /// Of [newWordsToday], the letters: the cards of script decks, which Today
  /// counts apart from words (#2480).
  int newLettersToday(DateTime now) {
    newWordsToday(now);
    final at = _newWordsAt!;
    return at.todaysScript.keys
        .where((id) => !at.earlier.contains(id) && !at.credited.contains(id))
        .length;
  }

  /// Script words first drilled today (a card of a script deck), for the
  /// day's [DailyBudget.catchUpScriptWords]. Letters placement credited
  /// today are not taught by the day's session, so they do not count.
  int scriptWordsToday(DateTime now) {
    newWordsToday(now);
    final at = _newWordsAt!;
    var count = 0;
    for (final MapEntry(key: id, value: seconds) in at.todaysScript.entries) {
      if (at.earlier.contains(id)) continue;
      if (settings.placedAtOf(Abilities.languageOf(id)).contains(seconds)) {
        continue;
      }
      count++;
    }
    return count;
  }

  /// New skills first answered today in [language], of words taught before
  /// today or credited by placement today (never the words a lesson taught
  /// today: their skills come with the lesson). What the day's
  /// [DailyBudget.newPairsPerDay] is spent on, so that on the day of
  /// placement none is offered.
  int newPairsToday(DateTime now, String language) {
    newWordsToday(now);
    final at = _newWordsAt!;
    final placed = settings.placedAtOf(language);
    var count = 0;
    for (final MapEntry(key: pair, value: seconds) in at.todaysPairs.entries) {
      if (at.earlierPairs.contains(pair) ||
          Abilities.languageOf(pair.$1) != language) {
        continue;
      }
      if (at.earlier.contains(pair.$1) || placed.contains(seconds)) count++;
    }
    return count;
  }

  _NewWords? _newWordsAt;

  /// Whether today's answer to the pair was the spot check of its credit: the
  /// first answer since placement credited it. Read from the log, as the
  /// pair's state no longer says so once it is answered (#2414).
  bool _wasSpotCheckedToday(String cardId, DrillMode mode) {
    newWordsToday(now());
    final at = _newWordsAt!;
    final pair = (cardId, mode);
    final credited = at.creditedPairs[pair];
    return credited != null &&
        at.answeredToday.contains(pair) &&
        !at.answeredEarlier.contains(pair) &&
        settings.placedAtOf(languageOfId(cardId)).contains(credited);
  }

  SessionQueue _buildSession(
    DrillRequest request, {
    bool ignorePauses = false,
  }) {
    final ids = request.deckIds;
    final language = request.language;
    // A request that names a language takes its decks even while the bar
    // shows another, as the summary offers the next language (#528).
    final List<DeckEntry> decks;
    if (ids != null) {
      decks = <DeckEntry>[
        for (final entry in drillDecks)
          if (ids.contains(entry.id)) entry,
      ];
    } else if (language == null) {
      decks = profileDecks;
    } else {
      decks = _learnedDecks(onlyShown: false, language: language);
    }
    final scope = request.script;
    final tags = request.tags;
    List<Card> tagged(Iterable<Card> cards) => <Card>[
      for (final card in cards)
        if (tags.isEmpty || card.tags.any(tags.contains)) card,
    ];
    // The script decks' Recognition and Write are the Script tile's, apart
    // from the word skills' (owner, 2026-10-24).
    final split = ScriptSplit(progress.skills.scriptDecks);
    // A script not learned has no Script tile and nothing to practise (#1104).
    final cards = split.cardsFor(
      scope,
      tagged(<Card>[
        for (final entry in decks)
          if (scope != ScriptScope.only || !leavesOut(entry)) ...entry.cards,
      ]),
    );

    // A named skill is drilled even if switched off in Settings, as the
    // deck page offers it, but not while it is paused.
    final named = request.named;
    final modes = split.modesFor(
      scope,
      named == null
          ? _modes(ignorePauses: ignorePauses)
          : <DrillMode>{
              for (final skill in named)
                if (features.isAvailable(skill.feature) &&
                    (ignorePauses || !settings.isPaused(skill, now())))
                  ...skill.modes,
            },
    );

    // A new pair is a new skill of a word already taught: a word is new
    // once, in its lesson (ADR-0024). Only an untaught request takes those
    // of words not taught yet.
    final newLimit = request.revise ? 0 : cards.length;

    // A skill switched off for a language is not drilled in it (#89), and
    // nothing is heard while sound is off.
    // A request for [DrillRequest.drillableOnly] counts a voice or a
    // recogniser still being checked as missing (#1009).
    final strict = request.drillableOnly;
    final voiced = derived<Map<String, bool>>(
      ('voiced', strict),
      () => <String, bool>{
        for (final entry in drillDecks)
          entry.id:
              (strict
                  ? canSpeak(entry.language)
                  : _countsAsSpoken(entry.language)) &&
              !settings.isOffFor(Skill.listening, entry.language.code),
      },
    );
    final heard = derived<Map<String, bool>>(
      ('heard', strict),
      () => <String, bool>{
        for (final entry in drillDecks)
          entry.id:
              (strict
                  ? canHear(entry.language)
                  : _countsAsHeard(entry.language)) &&
              !settings.isOffFor(Skill.speaking, entry.language.code),
      },
    );
    final leeches = progress.leechEffects;
    final asks = _lessonsAsk(studying: ids != null || request.cardIds != null);
    final fromToday =
        ids == null &&
        request.cardIds == null &&
        !request.revise &&
        !request.lesson &&
        !request.numbers;
    // A tile of Today: one skill's share of the day. It holds the spot checks
    // the day picked and no others, and a placed word's skill never asked is
    // not waiting: the day introduces a few at a time (#2413).
    final tile = fromToday && (named != null || scope == ScriptScope.only);
    final daySpots = tile && _hasPlacedWords
        ? <(String, DrillMode)>{
            for (final item in buildSession(
              DrillRequest.today(language: language),
              ignorePauses: ignorePauses,
            ).due)
              (item.card.id, item.mode),
          }
        : null;
    SessionQueue queueOf(
      List<Card> cards, {
      required int newCardLimit,
      bool Function(Card card)? canIntroduce,
    }) => SessionQueue.build(
      cards: cards,
      stateOf: (card, mode) => progress.stateOf(card.id, mode),
      hasVoice: (card) => voiced[card.deckId] ?? false,
      canHear: (card) => heard[card.deckId] ?? false,
      now: now(),
      newCardLimit: newCardLimit,
      isSetAside: (card, mode) =>
          leeches.isSetAside((cardId: card.id, mode: mode)) ||
          split.leavesOut(scope, card, mode) ||
          !asks(card, mode),
      reviseAll: request.revise,
      // A session of new cards only offers a card's new pair even while
      // another of its pairs is due, so a deck with reviews due is not
      // taken for finished.
      newEvenIfDue: request.newOnly,
      // Today and a language's review show a few of a deck's known cards
      // for the deck (#680); a deck's own review, a lesson and revising
      // show them all.
      sampleKnown: fromToday,
      // A session of one skill samples a deck by what the deck had today in
      // every skill that is on, as Today's does: else a miss in another
      // skill makes Today ask more cards than the skill's tile then finds.
      sampleModes: fromToday ? _modes(ignorePauses: ignorePauses) : null,
      // What placement credited follows its course's choice (#761), but
      // only in Today: from a deck page the learner can revise or practise
      // placed words, whatever the choice.
      placedOf: fromToday ? placedReviewOf : null,
      spotChecked: fromToday && _hasPlacedWords
          ? (card, mode) => _wasSpotCheckedToday(card.id, mode)
          : null,
      daySpots: daySpots == null
          ? null
          : (card, mode) => daySpots.contains((card.id, mode)),
      modes: modes,
      canIntroduce: canIntroduce,
      siblingsOf: siblingsOf,
    );

    final queue = queueOf(
      cards,
      newCardLimit: newLimit,
      canIntroduce: request.untaught
          ? null
          : tile
          ? (card) => isTaught(card) && !_isPlacedCard(card)
          : isTaught,
    );
    return request.newOnly ? queue.withoutDue() : queue;
  }

  // ---------------------------------------------------------------------------
  // The path (#117, ADR-0013)

  List<List<DeckEntry>>? _pendingUnits;
  Set<String>? _placed;

  void _forgetPending() {
    if (_lazyNotifying) return;
    _pendingUnits = null;
    _placed = null;
    _derived.clear();
  }

  /// Values worked out from progress, settings and the decks, kept until
  /// any of them changes, so that a screen rebuilding for another reason
  /// does not work them out again.
  final Map<Object, Object?> _derived = <Object, Object?>{};

  /// [compute]'s value for [key], worked out once and kept until progress,
  /// settings or this state changes. [key] must name what [compute] reads
  /// besides those.
  T derived<T>(Object key, T Function() compute) {
    if (_derived.containsKey(key)) return _derived[key] as T;
    final value = compute();
    _derived[key] = value;
    return value;
  }

  /// Whether placement found the learner already knows [entry]. It reads
  /// Done and Today does not teach it, though it can still be studied.
  ///
  /// Placement is saved by deck id, in the course it was taken in. What it
  /// found holds in the language's other courses too (ADR-0036), so that
  /// changing the language a course is learned from keeps it: a deck reads
  /// as placed where its core's deck in another course was placed, and so
  /// does every deck of a unit of the language's path placed whole in
  /// another course.
  bool isPlaced(DeckEntry entry) =>
      (_placed ??= _placedAcross()).contains(entry.id);

  /// How [card] is reviewed when its deck is placed (#761, #860): by its
  /// course's choice, [SettingsNotifier.placedReviewOf], whatever the card's
  /// history, as placement is by deck. A pair placement credited in a deck
  /// that is not placed, because another skill was found lower, follows the
  /// choice too, until the learner answers it (#2414). Null for any other
  /// card, and for a course set to Keep reviewing, whose placed words are
  /// reviewed as any are.
  PlacedReview? placedReviewOf(Card card, DrillMode mode) {
    final entry = deckById(card.deckId);
    if (entry == null) return null;
    final choice = settings.placedReviewOf(entry.language.code);
    if (choice == PlacedReview.keepReviewing) return null;
    return isPlaced(entry) || _isCredited(card.id, mode) ? choice : null;
  }

  /// Whether the pair still stands as placement credited it: its one review
  /// is the credit, which the learner has not answered since.
  bool _isCredited(String cardId, DrillMode mode) {
    final moments = settings.placedAtOf(languageOfId(cardId));
    if (moments.isEmpty) return false;
    final state = progress.stateOf(cardId, mode);
    return state != null &&
        isPlacementOnly(state) &&
        moments.contains(momentOf(state.lastReviewAt));
  }

  /// Whether placement found [card] known: its deck is placed, or one of its
  /// skills still stands as credited.
  bool _isPlacedCard(Card card) {
    final entry = deckById(card.deckId);
    return (entry != null && isPlaced(entry)) ||
        DrillMode.drills.any((mode) => _isCredited(card.id, mode));
  }

  /// Whether a credited pair rests by its course's choice, so that no count
  /// of reviews to come takes it for one: never reviewed, or spot-checked a
  /// few a day ([kSpotChecksPerDay]).
  bool _restsAsPlaced(ProgressKey key) =>
      settings.placedReviewOf(languageOfId(key.cardId)) !=
          PlacedReview.keepReviewing &&
      _isCredited(key.cardId, key.mode);

  /// Whether any course has placed words.
  bool get _hasPlacedWords =>
      settings.placedDecks.isNotEmpty ||
      languages.any((l) => settings.placedAtOf(l.code).isNotEmpty);

  /// Whether answering [item] writes no review (#761): a pair placement
  /// credited in a course set to Set in stone, which the learner can still
  /// revise or practise from a deck page, as it counts as learnt already.
  bool keepsOutOfLog(SessionItem item) =>
      placedReviewOf(item.card, item.mode) == PlacedReview.setInStone;

  Set<String> _placedAcross() {
    final placed = settings.placedDecks;
    if (placed.isEmpty) return const <String>{};
    final out = <String>{...placed};
    // The same core's deck in each course: hi-en-market is hi-bn-market. Read
    // from the placed ids alone, so that it holds once the first is off the
    // phone (ADR-0064).
    final cores = <String>{for (final id in placed) ?coreIdOfDeck(id)};
    for (final entry in decks) {
      final course = '${entry.language.code}-${entry.deck.native.code}-';
      if (entry.id.startsWith(course) &&
          cores.contains(coreIdOfDeck(entry.id))) {
        out.add(entry.id);
      }
    }
    // A unit placed whole in one course is placed in each, decks its
    // native language alone has included: the courses read one path, so
    // their plans' units line up.
    final byLanguage = <String, List<CoursePath>>{};
    for (final path in _catalog.paths.values) {
      byLanguage.putIfAbsent(path.language, () => <CoursePath>[]).add(path);
    }
    for (final paths in byLanguage.values) {
      for (final from in paths) {
        for (final (i, unit) in from.plan.indexed) {
          if (unit.decks.isEmpty || !unit.decks.every(placed.contains)) {
            continue;
          }
          for (final to in paths) {
            if (i < to.plan.length) out.addAll(to.plan[i].decks);
          }
        }
      }
    }
    return out;
  }

  /// Whether nothing is left that a lesson may teach in [entry]: it is
  /// placed, this version can drill nothing in it, or every card a lesson
  /// may teach is taught. A closed sentence does not count.
  bool _isTaughtOut(DeckEntry entry) =>
      isPlaced(entry) ||
      isSwitchedOff(entry) ||
      !canDrill(entry) ||
      notStudiedOpenIn(entry) == 0;

  /// Whether the path is past [entry]: it is placed, this version can drill
  /// nothing in it, or every card in it is learned in the skills on.
  bool isFinished(DeckEntry entry) => keptFor<bool>(
    entry.language.code,
    ('isFinished', entry.id),
    () =>
        isPlaced(entry) ||
        isSwitchedOff(entry) ||
        !canDrill(entry) ||
        // A unit none of whose cards can be learned yet is never done: only
        // one the learner has begun is (it just never holds the path back,
        // see [_isTaughtOut]). A passage deck the lessons can ask in no mode
        // is done all the same, as nothing would ever begin it. Only whether
        // a card is left is asked, not how many ([_notStudied]).
        ((entry.deck.kind == DeckKind.reading || entry.cards.any(isTaught)) &&
            _notStudied(entry).isEmpty),
  );

  /// The units Today teaches new cards from: for each language the profile
  /// learns, the first unit of its course's path that is not finished and
  /// the one after it. The course is the one taught from [courseNative]
  /// ([courseUnits]). A course
  /// without a path is taught as if each deck were a unit, in catalog order,
  /// and a deck its path leaves out follows it as a unit of its own.
  List<List<DeckEntry>> get pendingUnits => _pendingUnits ??= _findPending();

  /// Whether [entry] is in one of the [pendingUnits].
  bool isPending(DeckEntry entry) =>
      pendingUnits.any((unit) => unit.any((e) => e.id == entry.id));

  List<List<DeckEntry>> _findPending() {
    // Every language learned, whichever is shown: where a course's path
    // has got to does not depend on the language menu.
    final languages = <String>{
      for (final entry in _learnedDecks(onlyShown: false)) entry.language.code,
    };
    return List<List<DeckEntry>>.unmodifiable(<List<DeckEntry>>[
      for (final code in languages)
        ...courseUnits(code).where((unit) => !unit.every(_isTaughtOut)).take(2),
    ]);
  }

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

  /// The language [language]'s course is explained in (ADR-0064): what is
  /// recorded for it, once its decks are on the phone, else what the rule
  /// says of those that are. A unit not written in it is taught from another
  /// ([courseDecksOf]). Null if no deck teaches [language].
  String? courseNative(String language) {
    final here = nativesOnPhone(language);
    if (here.isEmpty) return null;
    final use = settings.courseUse(language);
    if (use != null && here.contains(use)) return use;
    return explainByRule(language, here) ?? here.first;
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

  /// The scripts [language]'s cards are read in, in course order: those
  /// the learner learns (#623). None when they learn none. [scripts]
  /// overrides what is saved, as placement's choice does before it is.
  List<String> learnedScripts(LanguageInfo language, {Set<String>? scripts}) {
    final learned = scriptsLearnedOf(language.code, scripts: scripts);
    return <String>[
      for (final script in _courseScripts(language))
        if (learned.contains(script)) script,
    ];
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

  /// [language] in the script its text is shown in to this learner: its own,
  /// unless they read only another ([_shownScripts]).
  LanguageInfo languageShown(LanguageInfo language) {
    final shown = _shownScripts(language);
    return shown.isEmpty || shown.contains(language.script)
        ? language
        : language.inScript(shown.first);
  }

  /// The script [_spellingShown] draws the main text in.
  String _mainScript(
    String? Function(String script, {required String firstScript}) spelling,
    LanguageInfo language, {
    Set<String>? scripts,
  }) {
    final shown = _shownScripts(language, scripts: scripts);
    return _mainOf(spelling, language.script, shown);
  }

  /// The one of [shown] a text written first in [first] is drawn in, by the
  /// [spelling]s it has; [first] where it has none of them.
  static String _mainOf(
    String? Function(String script, {required String firstScript}) spelling,
    String first,
    List<String> shown,
  ) {
    if (shown.isEmpty || shown.contains(first)) return first;
    for (final script in shown) {
      if (spelling(script, firstScript: first) != null) return script;
    }
    return first;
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

  /// Whether [entry] is one of its course's decks that need the alphabet:
  /// a script, spelling or reading deck.
  bool needsAlphabet(DeckEntry entry) =>
      pathOf(entry)?.alphabet.contains(entry.id) ?? false;

  /// Whether [unit] is one of the course's script units: every deck needs the
  /// alphabet, and one of them teaches letters. A unit of passages alone is
  /// none.
  bool isScriptUnit(List<DeckEntry> unit) =>
      unit.every(needsAlphabet) && unit.any((e) => letterScriptOf(e) != null);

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

  /// The cards a [ask] question about [card] takes its other options from
  /// (ADR-0024): its deck's other cards of the same kind, each showing a
  /// different option, or, when they show fewer than three, those of every
  /// deck of its course as well. A rules table's form, or its meaning, is
  /// chosen among its own row's alone ([formChoices], DECK-FORMAT.md, Rules
  /// decks).
  List<Card> choicePool(Card card, Ask ask) {
    final pool = _choicePool(card, ask, sameScript: _sameScriptAs(card, ask));
    if (!card.isSign || ask.choosesAmongForms) return pool;
    // A sign is chosen among sign pictures (ADR-0056): where the course has
    // three other signs to offer, nothing else is.
    final signs = <Card>[
      for (final other in pool)
        if (other.isSign) other,
    ];
    return signs.map(ask.optionOf).toSet().length >= 3 ? signs : pool;
  }

  /// Which cards are shown in the script [card] is, where [ask] chooses among
  /// words of a course written in several: an option in another script would
  /// give the answer away, and be one the learner may not read (#2418). Null
  /// where every card is.
  bool Function(Card other)? _sameScriptAs(Card card, Ask ask) {
    if (ask.choosesMeaning || ask.choosesPicture || card.isSign) return null;
    final language = deckOf(card)?.language;
    if (language == null || _courseScripts(language).length < 2) return null;
    final shown = _shownScripts(language);
    String scriptOf(Card c) => _mainOf(
      c.targetIn,
      (_view.byId(c.deckId)?.language ?? language).script,
      shown,
    );
    final script = scriptOf(card);
    return (other) => scriptOf(other) == script;
  }

  List<Card> _choicePool(
    Card card,
    Ask ask, {
    bool Function(Card other)? sameScript,
  }) {
    final entry = deckOf(card);
    if (entry == null) return const <Card>[];
    // Never a second right answer: another card of the same meaning (#2391).
    final same = SameMeaning(card);
    if (ask.choosesAmongForms) {
      return <Card>[
        for (final c in formChoices(card, ask, entry.cards))
          if (!same.overlaps(c)) c,
      ];
    }
    final right = ask.optionOf(card);
    final cell = card.isGrammarCell;
    bool alike(Card c) =>
        c.id != card.id &&
        c is! QuestionCard &&
        !c.practiceOnly &&
        c.isGrammarCell == cell &&
        ask.optionOf(c) != right &&
        !same.overlaps(c) &&
        (sameScript?.call(c) ?? true);
    final own = entry.cards.where(alike).toList();
    if (own.map(ask.optionOf).toSet().length >= 3) return own;
    final pool = <Card>[
      ...own,
      for (final other in decksOf(entry.language.code))
        if (other.id != entry.id &&
            other.language.code == entry.language.code &&
            other.deck.native.code == entry.deck.native.code)
          ...other.cards.where(alike),
    ];
    // Too few words in the learner's script to choose among: any will do.
    return sameScript != null && pool.map(ask.optionOf).toSet().length < 3
        ? _choicePool(card, ask)
        : pool;
  }

  /// The other cards of [card]'s course whose word answers [card]'s meaning as
  /// well as its own does (#2391): cuántas for "how many".
  Iterable<Card> sameMeaningAs(Card card) sync* {
    final entry = deckOf(card);
    if (entry == null) return;
    final same = SameMeaning(card);
    for (final other in decksOf(entry.language.code)) {
      if (other.language.code != entry.language.code ||
          other.deck.native.code != entry.deck.native.code) {
        continue;
      }
      for (final c in other.cards) {
        if (c.id != card.id &&
            c is! QuestionCard &&
            !c.practiceOnly &&
            same.answeredBy(c)) {
          yield c;
        }
      }
    }
  }

  /// [card]'s minimal-pair partner (ADR-0034), as a deck of its language and
  /// native language lists it, or null.
  Card? pairOf(Card card) {
    final id = card.pair;
    return id == null ? null : cardInCourseOf(card, id);
  }

  /// The card [id], as a deck of [card]'s language and native language lists
  /// it, else as another of its course's decks does, or null where the learner
  /// has no such card in that course.
  Card? cardInCourseOf(Card card, String id) {
    final entry = deckOf(card);
    if (entry == null) return null;
    final decks = decksOf(entry.language.code);
    for (final other in decks) {
      if (other.language.code != entry.language.code ||
          other.deck.native.code != entry.deck.native.code) {
        continue;
      }
      for (final c in other.cards) {
        if (c.id == id) return c;
      }
    }
    // A unit explained in another language (ADR-0064).
    for (final other in courseDecksOf(entry.language.code, from: decks)) {
      for (final c in other.cards) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  /// Whether a [ask] question about [card] has at least two wrong options
  /// to offer, or, choosing among a rules table's forms or their meanings,
  /// one (DECK-FORMAT.md, Rules decks: a row of two forms is still a choice).
  /// Without, it is asked its own way.
  bool canChoose(Card card, Ask ask) {
    // A picture choice looks among the cards of the card's own deck alone,
    // and needs three pictures to offer that cannot be taken for it (#91).
    if (ask.choosesPicture) {
      final entry = deckOf(card);
      return entry != null && canChoosePicture(card, entry.cards);
    }
    return _canChooseAmong(card, ask);
  }

  bool _canChooseAmong(Card card, Ask ask) =>
      choicePool(card, ask).map(ask.optionOf).toSet().length >=
      (ask.choosesAmongForms ? 1 : 2);

  /// The items of the session for [request], each asked as a review asks it
  /// ([reviewAsks]): what a drill runs.
  List<SessionItem> sessionItems(DrillRequest request) =>
      _asked(_limited(buildSession(request).items, request.limit));

  /// [items], each asked as a review asks it ([reviewAsks]).
  List<SessionItem> _asked(List<SessionItem> items) => reviewAsks(
    items,
    canChoose: (item) => canChoose(
      item.card,
      item.ask == Ask.own ? Ask.chooseMeaning : item.ask,
    ),
    hearsForm: (item) => hearsForm(item.card),
    recallsFirst: (item) => recallsFirst(item.card, item.mode),
    typed: (item) => isTyped(item.card),
    siblingsOf: siblingsOf,
    canHear: (item) {
      final language = deckOf(item.card)?.language;
      return language != null && canSpeak(language);
    },
    canCloze: (item) => canCloze(item.card),
  );

  // ---------------------------------------------------------------------------
  // The day's session (#521, #485)

  /// The most new words one daily session teaches (owner, 2026-10-30).
  static const int dailyNewCap = DailyPlanner.newCap;

  /// What the log says of the time answers took, for [language] (every
  /// language when null). The log is read once, each answer added to its
  /// language's tally as it comes, so an answer costs one event however
  /// long the log is (#852).
  final Map<String?, _AnswerTimes> _answerTimes = <String?, _AnswerTimes>{};
  int _timesRead = 0;
  Object? _timesFirst;

  _AnswerTimes _timesIn(String? language, DateTime at) {
    final log = progress.log;
    // A replayed or replaced log is read again from its start.
    if (_timesRead > log.length ||
        (_timesRead > 0 && !identical(_timesFirst, log.first))) {
      _answerTimes.clear();
      _timesRead = 0;
    }
    if (_timesRead == 0 && log.isNotEmpty) _timesFirst = log.first;
    for (var i = _timesRead; i < log.length; i++) {
      final e = log[i];
      // Placement's credit took the learner no time, so it says nothing of
      // their pace.
      if (e.isView || e.hasCreditShape) continue;
      // Whole milliseconds, as the log is stored: the day must not lose a
      // minute when it is read again after a restart (#2404).
      final time = Duration(
        milliseconds: StudyHours.capped(e.elapsed).inMilliseconds,
      );
      final day = dateOnly(e.at);
      for (final key in <String?>{Abilities.languageOf(e.cardId), null}) {
        final tally = _answerTimes.putIfAbsent(key, _AnswerTimes.new);
        tally.seconds.add(time.inMilliseconds / 1000);
        tally.byDay[day] = (tally.byDay[day] ?? Duration.zero) + time;
      }
    }
    _timesRead = log.length;
    final tally = _answerTimes.putIfAbsent(language, _AnswerTimes.new);
    tally.day = at;
    return tally;
  }

  /// Seconds a card takes this learner in [language] (every language when
  /// null): their own median once they have answered 20 cards, else 17.5.
  double secondsPerCardIn(String? language) =>
      _timesIn(language, now()).secondsPerCard;

  /// The time spent on [language] today, or on the day of [on]: answers,
  /// teach cards and the session's clock.
  Duration dailySpent(String language, {DateTime? on}) {
    final at = on ?? now();
    return _timesIn(language, at).spent +
        settings.teachTimeOn(at, language: language) +
        settings.clockTimeOn(at, language: language);
  }

  /// What the summary of [language]'s day shows (#1007): today's answers in
  /// it, read from the log, so that the ring of a day that has ended opens
  /// the summary the session ended on, even after a restart.
  SessionResult dailyResult(String language) {
    final at = now();
    final today = dateOnly(at);
    final decks = decksOf(language);
    final answers = <SessionAnswer>[
      for (final e in progress.log.practised)
        if (!e.at.isBefore(today) && Abilities.languageOf(e.cardId) == language)
          SessionAnswer(
            skill: Skill.of(e.mode),
            grade: e.grade,
            time: e.elapsed,
          ),
    ];
    return SessionResult(
      answers: answers,
      startedAt: today,
      endedAt: at,
      language: language,
      dayDone: decks.isNotEmpty && dailyPlanFor(decks.first.language).done,
    );
  }

  /// Whether [language]'s course has anything to teach this learner: a
  /// sign language learned without SignWriting has no unit at all (#2406).
  bool hasLessons(String language) =>
      courseUnits(language).any((unit) => unit.any((e) => e.cards.isNotEmpty));

  /// What the daily planner is given for [language], and plans: the same
  /// for Today ([dailyPlanFor]) and for the session ([nextDailyRound]), so
  /// that Today's numbers are the session's (#886, #885).
  DailyRound _planDaily(
    String language, {
    required Duration left,
    required int due,
    required int backlog,
    required int closest,
    required int fresh,
    required DateTime at,
    int paced = 0,
    int scriptFresh = 0,
    int taught = 0,
    bool whole = false,
    int cap = DailyPlanner.newCap,
  }) {
    final times = _timesIn(language, at);
    final teach = settings.teachTimeTotal(language: language);
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: times.secondsPerCard,
    );
    final plan = whole ? DailyPlanner.whole : DailyPlanner.next;
    // [due] is the reviews really due, of which [backlog] can pile up; [paced]
    // are the new skills of taught words the day introduces (they are
    // reviewed like the rest but never counted as waiting).
    return plan(
      left: left,
      due: due + paced,
      newAvailable: fresh,
      closest: closest,
      secondsPerReview: times.secondsPerCard,
      secondsPerTeach: DailyBudget.secondsPerTeach(teach.time, teach.cards),
      taughtSoFar: taught,
      catchingUp: DailyBudget.isCatchingUp(backlog, dayCards),
      catchUpNew: scriptFresh,
      cap: cap,
    );
  }

  /// The cards a daily round draws on in [language], none of them in
  /// [asked]: those due, the most forgotten first, and those not due, the
  /// closest to due first.
  ///
  /// [due] holds only the pairs really due (a state that is due): the new
  /// skills of a taught word, never asked, are [fresh], and no backlog
  /// (wiki, Plan-Today-Backlog).
  ///
  /// A card already reviewed today is never one of the closest: the session
  /// would not ask it again, so Today must not promise it either (#1007).
  /// Both read their pools from here, so what Today offers is what a
  /// session serves.
  ///
  /// With [keepGoing] (#1010), the closest are only those Keep going may pull
  /// forward ([DailyBudget.canPullForward]): due within a couple of days and
  /// not so fresh that the review is wasted. Today's own numbers never ask
  /// for it, so Keep going moves neither the tiles nor the chips.
  _DailyPools _dailyPools(
    String language,
    DateTime at,
    Set<String> asked, {
    bool keepGoing = false,
  }) {
    final queue = buildSession(DrillRequest.today(language: language));
    final due = <SessionItem>[
      for (final item in DailyBudget.mostForgottenFirst(queue.due, at))
        if (!asked.contains(item.card.id)) item,
    ];
    final fresh = _inPathOrder(language, <SessionItem>[
      for (final item in queue.fresh)
        if (!asked.contains(item.card.id)) item,
    ]);
    final today = dateOnly(at);
    final closest = <SessionItem>[
      for (final item in buildSession(
        DrillRequest(revise: true, language: language),
      ).items)
        if (item.state != null &&
            !item.state!.isDue(at) &&
            item.state!.lastReviewAt.isBefore(today) &&
            // A placed word is never a filler: it is never reviewed, or
            // spot-checked a few a day (#2414).
            placedReviewOf(item.card, item.mode) == null &&
            (!keepGoing ||
                DailyBudget.canPullForward(
                  item.state!,
                  at,
                  parameters: progress.parameters.forPair((
                    cardId: item.card.id,
                    mode: item.mode,
                  )),
                )) &&
            !asked.contains(item.card.id))
          item,
    ]..sort((a, b) => a.state!.dueAt.compareTo(b.state!.dueAt));
    return _DailyPools(
      due: due,
      closest: closest,
      fresh: fresh,
      // Spot checks are no backlog, however many a day has (#2414).
      backlog: due.where((item) => !_isSpotCheck(item)).length,
    );
  }

  /// Whether [item] is due only as a spot check of a placed word.
  bool _isSpotCheck(SessionItem item) =>
      placedReviewOf(item.card, item.mode) == PlacedReview.spotCheck &&
      isPlacedKnown(item.state!);

  /// [items] in the course's path order (the unit their deck is in), then
  /// in the order given: so that the first deck listed does not take every
  /// new skill of the day while later units wait (wiki, Plan-Today-Backlog).
  List<SessionItem> _inPathOrder(String language, List<SessionItem> items) {
    if (items.length < 2) return items;
    final unitOf = <String, int>{
      for (final (i, unit) in courseUnits(language).indexed)
        for (final entry in unit) entry.id: i,
    };
    int rank(SessionItem item) => unitOf[item.card.deckId] ?? 1 << 20;
    final ranked = <(SessionItem, int)>[
      for (final (i, item) in items.indexed) (item, i),
    ];
    ranked.sort((a, b) {
      final byUnit = rank(a.$1).compareTo(rank(b.$1));
      return byUnit != 0 ? byUnit : a.$2.compareTo(b.$2);
    });
    return <SessionItem>[for (final r in ranked) r.$1];
  }

  /// The new skills of taught words that [language]'s day introduces from
  /// [fresh], in path order: the day's [DailyBudget.newPairsPerDay] less
  /// those already introduced today, and none while the [due] reviews are a
  /// backlog (wiki, Plan-Today-Backlog).
  List<SessionItem> _pacedPairs(
    String language,
    DateTime at,
    List<SessionItem> fresh, {
    required int due,
    required int spent,
  }) {
    if (fresh.isEmpty) return const <SessionItem>[];
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: _timesIn(language, at).secondsPerCard,
    );
    if (DailyBudget.isCatchingUp(due, dayCards)) return const <SessionItem>[];
    final room = DailyBudget.newPairsPerDay(dayCards) - spent;
    // A reading passage's questions are never split.
    return room <= 0
        ? const <SessionItem>[]
        : SessionQueue.takeWhole(fresh, room);
  }

  /// How many of [fresh] script words may be taught while catching up, when
  /// [spent] were taught today: five a day in all (wiki, Plan-Today-Backlog).
  int _scriptRoom(int fresh, int spent) =>
      min(fresh, max(0, DailyBudget.catchUpScriptWords - spent));

  /// The cards of [language]'s script decks not taught yet: the script the
  /// learner has yet to read, which a backlog of reviews never holds back
  /// (wiki, Plan-Today-Backlog). A script deck of a script the learner does
  /// not learn is not in the course, so only the script being learned is
  /// here.
  List<Card> scriptUntaughtCards(String language) => <Card>[
    for (final card in untaughtCards(language))
      if (_isScriptTaught(card.deckId)) card,
  ];

  /// [language]'s day: its minutes, what is spent, what waits, and what
  /// the rest of the budget buys. What it buys is the session's own plan
  /// ([DailyPlanner.whole]) for the time left, so that Today and the
  /// session agree (#886, #885).
  DailyPlan dailyPlanFor(LanguageInfo language) {
    final code = language.code;
    final at = now();
    final goal = settings.dailyMinutesFor(code);
    final extra = settings.dailyExtraFor(code, at);
    final minutes = max(DailyBudget.minMinutes, goal + extra);
    final times = _timesIn(code, at);
    // Teach cards are timed like answers (#886), in the settings.
    final spent = dailySpent(code, on: at);
    final finished = settings.isDayFinished(code, at, minutes);
    final left = finished ? 0 : minutes * 60 - spent.inSeconds;
    // With the day done, the split is what "Keep going" would buy, from
    // the pools and under the caps Keep going serves by (#1010).
    final going = left <= 0;
    final pools = _dailyPools(code, at, const <String>{}, keepGoing: going);
    final fresh = untaughtCards(code).length;
    final dayCards = DailyBudget.cardsFor(
      goal,
      secondsPerCard: times.secondsPerCard,
    );
    final paced = _pacedPairs(
      code,
      at,
      pools.fresh,
      due: pools.backlog,
      spent: newPairsToday(at, code),
    );
    final round = _planDaily(
      code,
      left: left > 0
          ? Duration(seconds: left)
          : const Duration(minutes: DailyBudget.stepMinutes),
      due: pools.due.length,
      backlog: pools.backlog,
      closest: pools.closest.length,
      fresh: fresh,
      at: at,
      paced: paced.length,
      scriptFresh: _scriptRoom(
        scriptUntaughtCards(code).length,
        scriptWordsToday(at),
      ),
      whole: true,
      taught: going ? newWordsToday(at) : 0,
      cap: going
          ? DailyBudget.keepGoingNewCap(due: pools.backlog, dayCards: dayCards)
          : DailyPlanner.newCap,
    );
    final teach = settings.teachTimeTotal(language: code);
    return DailyPlan(
      language: language,
      goalMinutes: goal,
      extraMinutes: extra,
      spent: spent,
      secondsPerCard: times.secondsPerCard,
      secondsPerTeach: DailyBudget.secondsPerTeach(teach.time, teach.cards),
      due: pools.due.length,
      finished: finished,
      hasLessons: hasLessons(code),
      newAvailable: min(dailyNewCap, fresh),
      split: DailySplit(
        reviews: round.reviews + round.fillers,
        newWords: round.newWords,
        catchingUp: DailyBudget.isCatchingUp(pools.backlog, dayCards),
      ),
    );
  }

  /// Adds [minutes] (negative to take off) to [language]'s day today, never
  /// taking it below the least a day may be.
  void addDailyMinutes(String language, int minutes) {
    final at = now();
    final goal = settings.dailyMinutesFor(language);
    final extra = settings.dailyExtraFor(language, at) + minutes;
    settings.setDailyExtra(
      language,
      max(DailyBudget.minMinutes - goal, extra),
      at,
    );
  }

  /// The day's session in [language], run on a clock (#886): the time left
  /// today, which is the day's minutes less what is spent, or a step of
  /// minutes once it is all spent ("Keep going"). Null for a language the
  /// learner has no decks of.
  ///
  /// With [keepGoing] (#1010), or once the minutes are all spent, it is a
  /// Keep going stretch: a five minute clock shown as the time taken, and
  /// the rule of [nextDailyRound] for it.
  DailyRun? startDaily(String language, {bool keepGoing = false}) {
    final info = <LanguageInfo>[
      for (final entry in decksOf(language)) entry.language,
    ].firstOrNull;
    if (info == null) return null;
    final plan = dailyPlanFor(info);
    final left = Duration(minutes: plan.minutes) - plan.spent;
    // The budget is spent, or Keep going was asked for: this stretch is
    // shown as the time taken (#1009).
    final going = keepGoing || plan.finished || left <= Duration.zero;
    if (!going) settings.noteDayOpened(language, now(), plan.minutes);
    return DailyRun(
      language: language,
      clock: DailyCountdown(
        budget: going ? const Duration(minutes: DailyBudget.stepMinutes) : left,
        now: now(),
        countsUp: going,
      ),
      spentAtStart: plan.spent,
      dayMinutes: plan.minutes,
      keepGoing: going,
      taughtBefore: newWordsToday(now()),
      pairsBefore: newPairsToday(now(), language),
      scriptBefore: scriptWordsToday(now()),
    );
  }

  /// Whether a Keep going stretch in [language] has anything to serve now
  /// (#1010): the same question [nextDailyRound] answers for its first
  /// round, asked of a stretch that is thrown away, so that it changes
  /// nothing. The summary offers Keep going only while this is true, and
  /// says so when it is not.
  bool keepGoingHasWork(String language) {
    final run = DailyRun(
      language: language,
      clock: DailyCountdown(
        budget: const Duration(minutes: DailyBudget.stepMinutes),
        now: now(),
        countsUp: true,
      ),
      keepGoing: true,
      taughtBefore: newWordsToday(now()),
      pairsBefore: newPairsToday(now(), language),
      scriptBefore: scriptWordsToday(now()),
    );
    return nextDailyRound(run).isNotEmpty;
  }

  /// The next round of [run]'s session, built only when the last is done
  /// (#886, owner, 2026-10-29 and 2026-10-30): empty when the time is used
  /// up or nothing is left to ask.
  ///
  /// The round's size follows the time left ([DailyPlanner.next]). While
  /// reviews are due they come most forgotten first, with new words
  /// between. With none due, new words are taught, up to 15 in all, and
  /// asked twice with older reviews mixed in; the rest of the time is
  /// filled with reviews of the cards closest to due.
  List<SessionItem> nextDailyRound(DailyRun run) {
    final at = now();
    final language = run.language;
    final going = run.keepGoing;
    final pools = _dailyPools(language, at, run.asked, keepGoing: going);
    final due = pools.due;
    final closest = pools.closest;
    var fresh = untaughtCards(language).length;
    final scriptSpent = max(
      scriptWordsToday(at),
      run.scriptBefore + run.scriptTaught,
    );
    var scriptFresh = _scriptRoom(
      scriptUntaughtCards(language).length,
      scriptSpent,
    );
    final paced = _pacedPairs(
      language,
      at,
      pools.fresh,
      due: pools.backlog,
      spent: max(newPairsToday(at, language), run.pairsBefore + run.pairs),
    );
    // Keep going teaches against the whole day's taught total, not just this
    // stretch's, under a cap a little over the day's (#1010).
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: _timesIn(language, at).secondsPerCard,
    );
    final cap = going
        ? DailyBudget.keepGoingNewCap(due: pools.backlog, dayCards: dayCards)
        : DailyPlanner.newCap;
    final taughtSoFar = going
        ? max(newWordsToday(at), run.taughtBefore + run.taught)
        : run.taught;
    for (var attempt = 0; attempt < 2; attempt++) {
      final round = _planDaily(
        language,
        left: run.clock.remainingAt(at),
        due: due.length,
        backlog: pools.backlog,
        closest: closest.length,
        fresh: fresh,
        at: at,
        paced: paced.length,
        scriptFresh: scriptFresh,
        taught: taughtSoFar,
        cap: cap,
      );
      if (round.isEmpty) return const <SessionItem>[];
      // Some new skills are kept a place even when the due reviews would
      // fill the round, so that they never wait for ever.
      final reserve = min(
        min(paced.length, DailyBudget.newPairsMinPerDay(dayCards)),
        round.reviews,
      );
      final head = due.take(round.reviews - reserve).toList();
      final picked = round.reviews > 0
          ? <SessionItem>[...head, ...paced.take(round.reviews - head.length)]
          : closest.take(round.fillers).toList();
      final servedPairs = picked.where(paced.contains).length;
      final older = _asked(picked);
      var learning = const <SessionItem>[];
      if (round.newWords > 0) {
        learning = lessonFor(
          DrillRequest.lesson(language: language),
          words: round.newWords,
          beyondRoom: true,
          fillers: older,
          exclude: run.asked,
          // Catching up, only the script yet to be read is taught.
          scriptOnly: DailyBudget.isCatchingUp(pools.backlog, dayCards),
        );
        if (learning.isEmpty) {
          // Nothing to teach after all: plan again without new words.
          fresh = 0;
          scriptFresh = 0;
          continue;
        }
      }
      // The new words are laid out by the learn rule, a question of an older
      // review between theirs where it needs one; the other reviews come
      // before and after them, never inside.
      final spare = older.where((o) => !learning.any((l) => identical(l, o)));
      final rest = spare.toList();
      final before = (rest.length / 2).round();
      final items = <SessionItem>[
        ...rest.take(before),
        ...learning,
        ...rest.skip(before),
      ];
      if (items.isEmpty) return items;
      final shown = <SessionItem>[
        for (final item in learning)
          if (item.ask.onlyShows) item,
      ];
      final taughtIds = <String>{};
      final scriptIds = <String>{};
      for (final item in shown.isEmpty ? learning : shown) {
        final members = item.group.isEmpty ? <SessionItem>[item] : item.group;
        taughtIds.addAll(members.map((member) => member.card.id));
        scriptIds.addAll(
          members
              .where((member) => _isScriptTaught(member.card.deckId))
              .map((member) => member.card.id),
        );
      }
      run.taught += taughtIds.length;
      run.pairs += servedPairs;
      run.scriptTaught += scriptIds.length;
      for (final item in items) {
        run.asked.add(item.card.id);
        for (final member in item.group) {
          run.asked.add(member.card.id);
        }
      }
      return items;
    }
    return const <SessionItem>[];
  }

  final Expando<FormSiblings> _siblingIndex = Expando<FormSiblings>();

  /// The siblings of [card] in its deck ([formSiblings]), the deck's cards
  /// grouped once.
  List<Card> siblingsOf(Card card) {
    final entry = deckOf(card);
    if (entry == null) return const <Card>[];
    return (_siblingIndex[entry] ??= FormSiblings(entry.cards)).of(card);
  }

  /// Whether an answer about [card] can be typed: false for the IPA
  /// (`typed: false` in its language block), whose production is chosen
  /// (ADR-0041).
  bool isTyped(Card card) =>
      !card.isSign && (deckOf(card)?.language.typed ?? true);

  /// The ability layer (ADR-0034), rebuilt when the log grows.
  Abilities get abilities {
    final log = progress.log;
    final skills = progress.skills;
    if (_abilities == null ||
        _abilitiesAt != log.length ||
        _abilitiesSkills != skills) {
      _abilities = Abilities.replay(
        <({String cardId, String deckId, DrillMode mode, int grade})>[
          for (final e in log.answered)
            (cardId: e.cardId, deckId: e.deckId, mode: e.mode, grade: e.grade),
        ],
        skills: skills,
      );
      _abilitiesAt = log.length;
      _abilitiesSkills = skills;
    }
    return _abilities!;
  }

  Abilities? _abilities;
  int _abilitiesAt = -1;
  SkillMap? _abilitiesSkills;

  /// The strength from which a pair never asked in [mode] starts at recall
  /// rather than choice: the learner gets most words right there.
  static const double recallFirstStrength = 0.8;

  /// How many answers a strength must rest on before it is trusted.
  static const int recallFirstAnswers = 20;

  /// Whether [card], never asked in [mode], starts at recall (ADR-0034):
  /// the learner's ability there says a choice would be too easy.
  bool recallsFirst(Card card, DrillMode mode) {
    final language = Abilities.languageOf(card.id);
    final a = abilities;
    return a.answersIn(language, mode) >= recallFirstAnswers &&
        a.strength(language, mode) >= recallFirstStrength;
  }

  /// Whether hearing [card] asks for what was heard rather than what it
  /// means: a letter or a digit (`pos`), a card marked `hears: form`
  /// ([Card.hearsForm]), which is script practice (ADR-0034); a generated
  /// number is marked so.
  bool hearsForm(Card card) => card.hearsForm;

  /// At most [limit] of [items], one per word, picked at random: a quick
  /// revision (ADR-0029). All of them, in order, when [limit] is null.
  List<SessionItem> _limited(List<SessionItem> items, int? limit) {
    if (limit == null) return items;
    final shuffled = List<SessionItem>.of(items)..shuffle(random);
    final words = <String>{};
    return <SessionItem>[
      for (final item in shuffled)
        if (words.length < limit && words.add(item.card.id)) item,
    ];
  }

  /// How many words a revision of [skills] can pick from, or of every skill
  /// switched on when null.
  ///
  /// With [script], the script decks' share of it (Today's tiles).
  ///
  /// With [drillableOnly], only the words it can drill now
  /// ([DrillRequest.drillableOnly]).
  int revisableIn(
    Set<Skill>? skills, {
    ScriptScope script = ScriptScope.any,
    bool drillableOnly = false,
  }) => <String>{
    for (final item in buildSession(
      DrillRequest(
        revise: true,
        skills: skills,
        script: script,
        drillableOnly: drillableOnly,
      ),
    ).items)
      item.card.id,
  }.length;

  // ---------------------------------------------------------------------------
  // Lessons (ADR-0024)

  /// Whether [card] has been taught: some skill of it has been drilled.
  bool isTaught(Card card) =>
      DrillMode.drills.any((mode) => progress.stateOf(card.id, mode) != null);

  /// The learn attempt of [card] as a lesson would lay it out, or null where
  /// it cannot be learned yet.
  LearnAttempt? _learnAttemptOf(Card card) => lessonAttempt(
    card,
    modesOf: drillableModesNow(),
    canChoose: _canChooseInLesson,
    straightToQuestion: (card) => card.rule != null,
    typed: isTyped,
    siblingsOf: siblingsOf,
  );

  /// Whether a choice question [ask] about [card] has enough options, as a
  /// lesson asks it: what hears the form is chosen by ear ([Ask.hearAndChoose]).
  bool _canChooseInLesson(Card card, Ask ask) => canChoose(
    card,
    ask == Ask.hearMeaning && hearsForm(card) ? Ask.hearAndChoose : ask,
  );

  /// Whether [card] can be learned: two different questions can be asked of
  /// it now (the learn rule). A card that cannot stays viewable, is never
  /// taught, and never holds a unit back or fills a lesson (owner, 2026-11-16).
  /// A reading question is an exam item and is not learned.
  bool canLearn(Card card) {
    if (card is QuestionCard) return true;
    return derived<bool>(('canLearn', card.id, _catalog), () {
      learnChecks++;
      return _learnAttemptOf(card) != null;
    });
  }

  /// How many times [canLearn] has worked a card out, for tests.
  @visibleForTesting
  int learnChecks = 0;

  /// The cards a walkthrough of [decks] covers (#694): every card of every
  /// deck, in the order the decks come and each deck's own, a card once,
  /// whatever is taught (owner, 2026-10-31: taught status is information
  /// only). With [tags], only the cards carrying one of them. A reading
  /// deck has none: its passages' questions are not walked.
  List<({Card card, DeckEntry entry})> walkCards(
    Iterable<DeckEntry> decks, {
    Set<String> tags = const <String>{},
  }) {
    final seen = <String>{};
    return <({Card card, DeckEntry entry})>[
      for (final entry in decks)
        if (entry.deck.kind != DeckKind.reading)
          for (final card in entry.cards)
            if (card is! QuestionCard &&
                (tags.isEmpty || card.tags.any(tags.contains)) &&
                seen.add(card.id))
              (card: card, entry: entry),
    ];
  }

  /// How many of [cards] a walkthrough would teach: not taught yet and with
  /// a mode to drill. Zero is when the control reads Relearn.
  int newToWalk(Iterable<Card> cards) => cards
      .where((card) => !isTaught(card) && drillableModes(card).isNotEmpty)
      .length;

  /// The modes [card] can be drilled in now: those it takes, switched on
  /// and not paused, by ear only with a voice and sound on and by mouth
  /// only with a recogniser, each on for its language, and none set aside.
  Set<DrillMode> drillableModes(Card card) => drillableModesNow()(card);

  /// [drillableModes] for many cards: the skills switched on and the
  /// leeches set aside read once, not once a card.
  Set<DrillMode> Function(Card card) drillableModesNow() {
    final modes = _modes(ignorePauses: false);
    final leeches = progress.leechEffects;
    return (card) => _drillableModes(card, modes, leeches);
  }

  Set<DrillMode> _drillableModes(
    Card card,
    Set<DrillMode> modes,
    LeechEffects leeches,
  ) {
    final entry = deckOf(card);
    if (entry == null) return const <DrillMode>{};
    final language = entry.language;
    final rules = lessonRulesOf(language.code);
    final letters = letterScriptOf(entry);
    // A letter deck the course leaves out is still studied from its page.
    final studying = letters != null && leavesOut(entry);
    return <DrillMode>{
      for (final mode in card.modesIn(
        ttsAvailable:
            _countsAsSpoken(language) &&
            !settings.isOffFor(Skill.listening, language.code),
        speechAvailable:
            _countsAsHeard(language) &&
            !settings.isOffFor(Skill.speaking, language.code),
        siblings: siblingsOf(card),
      ))
        if (modes.contains(mode) &&
            !leeches.isSetAside((cardId: card.id, mode: mode)) &&
            rules.allows(mode, letters: letters, studying: studying))
          mode,
    };
  }

  /// The cards a lesson in [language] can teach, in their order: from
  /// [deckId], or from [deckIds], a unit's decks in their order,
  /// or else from the pending units (ADR-0013). Those not taught
  /// yet that can be drilled now, and with [tags] given, only those
  /// carrying one of them: a deck page's tag chips. A sentence waits until
  /// its words and rules are known, and a rules table's cell until its word
  /// is ([Unlocks.isOpen], ADR-0046).
  List<Card> untaughtCards(
    String language, {
    String? deckId,
    Set<String>? deckIds,
    Set<String> tags = const <String>{},
  }) {
    final from = deckId == null ? deckIds : <String>{deckId};
    final cards = from != null
        ? <Card>[for (final id in from) ...?deckById(id)?.cards]
        : <Card>[
            ..._alternating(<List<DeckEntry>>[
              for (final unit in pendingUnits)
                if (unit.first.language.code == language)
                  <DeckEntry>[
                    for (final entry in unit)
                      if (!isSwitchedOff(entry)) entry,
                  ],
            ]),
            // The questions of completed works come after the path's own
            // cards, as reading items (T25).
            ...workQuestionCards(language),
          ];
    final seen = <String>{};
    final gate = unlocksFor(language);
    return <Card>[
      for (final card in cards)
        if ((tags.isEmpty || card.tags.any(tags.contains)) &&
            seen.add(card.id) &&
            !isTaught(card) &&
            gate.isOpen(card) &&
            drillableModes(card).isNotEmpty &&
            canLearn(card))
          card,
    ];
  }

  /// The items of the lesson [request] asks for (ADR-0024), or none when
  /// there is nothing left to teach.
  ///
  /// When the first card left is a reading question, the lesson is its
  /// passage: the questions about it, heard, then read. Otherwise it is up
  /// to nine words before the next passage, as [lessonItems] picks them,
  /// each taught, checked and practised ([lessonPlan]).
  ///
  /// A set card one of them is a member of (DECK-FORMAT.md, Set cards)
  /// comes first, whole or in parts, with every new member of it taught in
  /// the lesson, whatever the cap; a rules table's cell it taught goes
  /// straight to its question ([lessonSets], #515).
  ///
  /// With [words], the lesson teaches that many words at most, the easiest
  /// first: the new words of a day's session (#485).
  ///
  /// With [beyondRoom], [words] is not held to what the mastery bar leaves
  /// room for: the daily session's own cap says how many (#886, owner,
  /// 2026-10-30: "Placement allows. But capped at 15").
  ///
  /// With [fillers], reviews that can be asked between a lesson's questions
  /// to keep the gap of the learn rule where fewer than three new words are
  /// left to make a group ([learnSequence]); those used are in the lesson.
  /// Words in [exclude] are not taught: a day's session leaves out those it
  /// already tried, whose attempt failed.
  ///
  /// With [scriptOnly], only the cards of script decks are taught: what a
  /// day teaches while the learner is catching up (wiki, Plan-Today-Backlog).
  List<SessionItem> lessonFor(
    DrillRequest request, {
    int? words,
    bool beyondRoom = false,
    List<SessionItem> fillers = const <SessionItem>[],
    Set<String> exclude = const <String>{},
    bool scriptOnly = false,
  }) {
    final cards = <Card>[
      for (final card in untaughtCards(
        request.language!,
        deckIds: request.deckIds,
        tags: request.tags,
      ))
        if (!exclude.contains(card.id) &&
            (request.passage == null ||
                card is QuestionCard && card.passage.id == request.passage) &&
            (!scriptOnly || _isScriptTaught(card.deckId)))
          card,
    ];
    if (cards.isEmpty) return const <SessionItem>[];
    final first = cards.first;
    if (first is QuestionCard) {
      final questions = <QuestionCard>[
        for (final card in cards)
          if (card is QuestionCard && card.sharesPassage(first)) card,
      ];
      return inPassages(<SessionItem>[
        for (final mode in const <DrillMode>[
          DrillMode.reading,
          DrillMode.listening,
        ])
          for (final question in questions)
            if (drillableModes(question).contains(mode))
              SessionItem(card: question, mode: mode, state: null),
      ]);
    }
    final taught = cards.takeWhile((card) => card is! QuestionCard);
    // As many new items as the mastery bar allows (ADR-0046): fewer while
    // words and rules taught are not known yet.
    final gate = unlocksFor(request.language!);
    final room = lessonRoom(inProgressIn(request.language!));
    final size = words == null ? room : (beyondRoom ? words : min(room, words));
    final modesOf = drillableModesNow();
    LessonSets build(int size) {
      final picked = lessonItems(taught, room: size);
      final lesson = lessonSets(
        picked,
        sets: _lessonSets(picked),
        // A set's members are taught whole, but none the gate holds back
        // (ADR-0046).
        isNew: (card) =>
            !isTaught(card) &&
            gate.isOpen(card) &&
            modesOf(card).isNotEmpty &&
            canLearn(card),
        isKnown: isTaught,
      );
      return lesson;
    }

    var lesson = build(size);
    // The learn rule needs two other questions between a word's two; a last
    // group of fewer than three new words is spaced by reviews of learned
    // cards, or else completed with the next words of the unit.
    var spare = _distinct(fillers);
    final short = lesson.cards.length % learnOpenMax;
    if (short != 0 && spare.length < learnOpenMax - short) {
      spare = _distinct(<SessionItem>[
        ...spare,
        ..._reviewFillers(request.language!, lesson.cards),
      ]);
      if (spare.length < learnOpenMax - short) {
        final more = build(size + learnOpenMax - short);
        if (more.cards.length > lesson.cards.length) lesson = more;
      }
    }
    final spareSet = Set<SessionItem>.identity()..addAll(spare);
    return <SessionItem>[
      for (final part in lesson.parts)
        SessionItem.set(part, DrillMode.recognition),
      for (final item in lessonPlan(
        lesson.cards,
        modesOf: modesOf,
        canChoose: _canChooseInLesson,
        // A rule is shown by its rule card before each cell (owner,
        // 2026-11-16: every item is shown, then asked at once).
        straightToQuestion: (card) => card.rule != null,
        typed: isTyped,
        siblingsOf: siblingsOf,
        fillers: spare,
      ))
        if (!spareSet.contains(item) &&
            item.ask == Ask.hearMeaning &&
            hearsForm(item.card))
          item.askedAs(Ask.hearAndChoose)
        else
          item,
    ];
  }

  /// [items] with a review asked once only: one per card and mode.
  static List<SessionItem> _distinct(List<SessionItem> items) {
    final seen = <(String, DrillMode)>{};
    return <SessionItem>[
      for (final item in items)
        if (seen.add((item.card.id, item.mode))) item,
    ];
  }

  /// Two reviews of cards of [language] already learned, other than
  /// [picked], to ask between the questions of a lesson's last new words.
  List<SessionItem> _reviewFillers(String language, List<Card> picked) {
    final ids = <String>{for (final card in picked) card.id};
    return <SessionItem>[
      for (final item in sessionItems(
        DrillRequest(revise: true, language: language),
      ))
        if (item.group.isEmpty && !ids.contains(item.card.id)) item,
    ].take(learnGap).toList();
  }

  // ---------------------------------------------------------------------------
  // The sounds of a word (ADR-0041)

  /// Whether the current profile learns the IPA course.
  bool get learnsIpa => currentProfile.learns(ipaLanguageCode);

  /// Adds the IPA course to the languages the current profile learns. A profile that learned every language, having chosen
  /// none, keeps learning them: they are named, and the IPA with them.
  void addIpaCourse() {
    final codes = learningCodes.isEmpty
        ? <String>[
            for (final language in languages)
              if (!language.isNotation) language.code,
          ]
        : learningCodes.toList();
    if (!codes.contains(ipaLanguageCode)) codes.add(ipaLanguageCode);
    setLearningLanguages(codes);
  }

  /// The IPA cards whose symbols occur in the IPA of [card], in the
  /// course's order, as the course is taught from [courseNative]'s language,
  /// or an empty list for a card with no IPA or while the IPA decks are not
  /// on the phone. Of the whole chart: the symbols of a word are what the word
  /// needs.
  List<Card> soundsOfWord(Card card) {
    final ipa = card.ipa;
    if (ipa == null) return const <Card>[];
    final native = courseNative(ipaLanguageCode);
    final seen = <String>{};
    final ipaDecks = _ipaDecks();
    final cards = <Card>[
      for (final entry
          in native == null
              ? ipaDecks
              : courseDecksOf(ipaLanguageCode, from: ipaDecks))
        for (final c in entry.cards)
          if (seen.add(c.id)) c,
    ];
    // A course taught from no language the learner speaks still has cards.
    if (cards.isEmpty && native != null) {
      for (final entry in ipaDecks) {
        cards.addAll(entry.cards.where((c) => seen.add(c.id)));
      }
    }
    return ipaCardsFor(ipa, cards);
  }

  /// The decks of the IPA course on the phone, rude cards and all as the
  /// files hold them. Read one language at a time, the `ipa` unit's: a
  /// dependency language, read when "The sounds of this word" opens
  /// ([ensureIpaReady]), and empty until then.
  List<DeckEntry> _ipaDecks() {
    if (_perLanguage) return allDecksOf(ipaLanguageCode);
    return <DeckEntry>[
      for (final entry in _catalog.decks)
        if (entry.language.isIpa) entry,
    ];
  }

  /// Whether the sounds of a word can be looked up now: the `ipa` unit is
  /// read, or is not on the phone at all (the screens offer to add the
  /// course), or the catalog is read whole. False while it is being read.
  bool get ipaReady => !isLanguageReading(ipaLanguageCode);

  /// Reads the `ipa` unit when it is on the phone and not read yet
  /// (Plan-Lazy-Language-Loading, P-C4): the IPA course is a dependency of
  /// every card's sounds, not a language the shown one needs.
  Future<void> ensureIpaReady() async {
    if (isLanguageReading(ipaLanguageCode)) {
      await ensureLoaded(ipaLanguageCode);
    }
  }

  /// Every answer the IPA course can ask for: its cards' targets and their
  /// alternatives, once each, whichever language the course is taught from.
  /// The IPA keyboard's symbols are found from them (#836); empty while the
  /// IPA decks are not on the phone.
  List<String> ipaAnswerTargets() {
    // Read one language at a time, the symbols are in the directory, so that
    // typing never waits for the unit (ADR-0062).
    if (_perLanguage) {
      final loaded = deckCatalog.catalogSet.unitOf(ipaLanguageCode);
      if (loaded == null) {
        return summaryOf(ipaLanguageCode)?.ipaSymbols ?? const <String>[];
      }
    }
    final seen = <String>{};
    for (final entry in _ipaDecks()) {
      for (final card in entry.cards) {
        seen.add(card.target);
        seen.addAll(card.altTarget);
      }
    }
    return seen.toList();
  }

  /// The session of "The sounds of this word" for [card], or null where
  /// there are none to practise: its IPA cards, recorded in the IPA course.
  DrillRequest? soundsOfWordRequest(Card card) {
    final cards = soundsOfWord(card);
    if (cards.isEmpty) return null;
    return DrillRequest.sounds(<String>{for (final c in cards) c.id});
  }

  /// The items of the sounds session [request] asks for: each card taught,
  /// checked and practised as a lesson does (ADR-0024), in the course's
  /// order, every one of them, whatever it has been taught before.
  List<SessionItem> soundsItems(DrillRequest request) {
    final ids = request.cardIds ?? const <String>{};
    final byId = <String, Card>{};
    final ipaDecks = _perLanguage
        ? decksOf(ipaLanguageCode)
        : <DeckEntry>[
            for (final entry in decks)
              if (entry.language.isIpa) entry,
          ];
    final course = <String>{
      for (final e in courseDecksOf(ipaLanguageCode, from: ipaDecks)) e.id,
    };
    for (final entry in ipaDecks) {
      for (final card in entry.cards) {
        if (!ids.contains(card.id)) continue;
        // One card, as the course teaches it where it does.
        if (!byId.containsKey(card.id) || course.contains(entry.id)) {
          byId[card.id] = card;
        }
      }
    }
    final modesOf = drillableModesNow();
    return lessonPlan(
      <Card>[for (final id in ids) ?byId[id]],
      modesOf: modesOf,
      canChoose: canChoose,
      typed: isTyped,
      // A sound already learned is practised, its answers recorded as they
      // come; one not learned yet follows the learn rule.
      tracked: (card) => !isTaught(card),
    );
  }

  /// The sets of the courses [picked] is taught in.
  List<ResolvedSet> _lessonSets(List<Card> picked) {
    final courses = <(String, String)>{
      for (final card in picked)
        if (deckOf(card) case final entry?)
          (
            entry.language.code,
            borrowedFrom(entry) == null
                ? entry.deck.native.code
                : courseNative(entry.language.code)!,
          ),
    };
    return <ResolvedSet>[
      for (final (language, native) in courses) ...courseSets(language, native),
    ];
  }

  /// Whether a lesson in [language] was finished today.
  bool lessonDoneToday(String language) {
    final at = settings.lessonDoneAt(language);
    return at != null && isSameDay(at, now());
  }

  /// Whether [language]'s course has decks that need its alphabet, so that
  /// it can be learned without them.
  bool hasAlphabet(String language) =>
      summaryOf(language)?.hasAlphabet ?? false;

  /// [units]' cards, one from each unit in turn, so that a day's new cards
  /// mix the pending units rather than finishing one first.
  static List<Card> _alternating(List<List<DeckEntry>> units) {
    final queues = <List<Card>>[
      for (final unit in units) <Card>[for (final e in unit) ...e.cards],
    ];
    final mixed = <Card>[];
    for (var i = 0; queues.any((q) => i < q.length); i++) {
      for (final queue in queues) {
        if (i < queue.length) mixed.add(queue[i]);
      }
    }
    return mixed;
  }

  /// Cards in [deck] not taught yet, that some skill the learner has on can
  /// drill (ADR-0024). None left means the deck is finished: its badge says
  /// Done when nothing is due, and it can be revised. A taught word's other
  /// skills come with its reviews.
  int notStudiedIn(DeckEntry deck) => keptFor<int>(deck.language.code, (
    'notStudiedIn',
    deck.id,
  ), () => _notStudied(deck).toSet().length);

  /// The ids of the cards [notStudiedIn] counts, each worked out only as it
  /// is asked for. [canLearn] lays out a card's learn attempt, which looks
  /// through its deck for options: asked of every cell of a rules table of
  /// thousands, that grows with the square of its size. So [isFinished], which
  /// the path asks of every deck of a course, and [hasNotStudied] stop at the
  /// first.
  Iterable<String> _notStudied(DeckEntry deck) {
    final queue = buildSession(
      DrillRequest.untaught(deck.id),
      ignorePauses: true,
    );
    return queue.fresh
        .where((item) => !isTaught(item.card) && canLearn(item.card))
        .map((item) => item.card.id);
  }

  /// Whether [notStudiedIn] counts any card of [deck], without working out
  /// the rest: what a deck's badge asks.
  bool hasNotStudied(DeckEntry deck) => keptFor<bool>(deck.language.code, (
    'hasNotStudied',
    deck.id,
  ), () => _notStudied(deck).isNotEmpty);

  /// [notStudiedIn] without the cards a lesson may not teach yet: a closed
  /// sentence, a cell of a word not known yet (ADR-0046). The path moves on
  /// from a unit when this is none, so that sentences waiting for their
  /// words do not hold the unit back.
  int notStudiedOpenIn(DeckEntry deck) {
    final gate = unlocksFor(deck.language.code);
    return <String>{
      for (final item in buildSession(
        DrillRequest.untaught(deck.id),
        ignorePauses: true,
      ).fresh)
        if (!isTaught(item.card) &&
            gate.isOpen(item.card) &&
            canLearn(item.card))
          item.card.id,
    }.length;
  }

  /// How numbers are spelled in [language], or null for a language with no
  /// number rules (#54).
  NumberRules? numberRulesFor(LanguageInfo language) =>
      _filesOf(language.code).numberRules[language.code];

  /// Whether [language] has number rules, which a button that offers number
  /// practice reads: read one language at a time, from the directory, so that
  /// the button is drawn without the unit.
  bool hasNumberRules(String language) => _perLanguage
      ? summaryOf(language)?.hasNumbers ?? false
      : _catalog.numberRules.containsKey(language);

  /// The script guide for a deck in [language] (#30, ADR-0016): the guide
  /// for the deck's own script ([LanguageInfo.script]), else the language's
  /// default guide, or null if it has neither, worded in the language that
  /// explains the course.
  ScriptGuide? scriptGuideFor(LanguageInfo language) => _filesOf(language.code)
      .scriptGuideFor(
        language.code,
        language.script,
        native: courseNative(language.code),
      );

  /// The code of the language whose unit holds the script guide with [key],
  /// from the directory (`scriptGuideKeys`), so that the Tips page reads that
  /// unit first. Null when the catalog is read whole, where every guide is
  /// there, and when no language on the phone has the guide.
  String? scriptGuideLanguage(String key) {
    if (!_perLanguage) return null;
    for (final language in languages) {
      final keys = summaryOf(language.code)?.scriptGuideKeys;
      if (keys != null && keys.contains(key)) return language.code;
    }
    return null;
  }

  /// The script guide with [key] (`ScriptGuide.key`), with the language as
  /// one of its script decks names it: the Tips page shows the guide's
  /// letters in that language's script. Null if no script deck on the phone
  /// uses it.
  (ScriptGuide, LanguageInfo)? scriptGuideByKey(String key) {
    for (final entry in decks) {
      if (!entry.isScript) continue;
      final guide = scriptGuideFor(entry.language);
      if (guide != null && guide.key == key) return (guide, entry.language);
    }
    return null;
  }

  /// [language]'s sound contrasts (#89, ADR-0015), or null if it has no
  /// sounds file, worded in the language that explains the course.
  SoundContrasts? soundsFor(LanguageInfo language) =>
      _filesOf(language.code)
          .soundsFor(language.code, native: courseNative(language.code));

  /// How [language] is romanised (#47), or null if it has no romanisation
  /// file.
  Romanisation? romanisationFor(LanguageInfo language) =>
      _filesOf(language.code).romanisations[language.code];

  /// A card in [language] whose target is [text], as the grader compares
  /// them, for saying what a word heard instead means. Null if no deck has
  /// one.
  Card? cardSaying(LanguageInfo language, String text) {
    final wanted = normaliseForContrast(text);
    if (wanted.isEmpty) return null;
    for (final entry in decksOf(language.code)) {
      if (entry.language.code != language.code) continue;
      for (final card in entry.cards) {
        if (normaliseForContrast(card.target) == wanted) return card;
      }
    }
    return null;
  }

  /// Generated numbers to practise in [deck]'s language, in the skills the
  /// learner has on, by ear only with a voice and sound on. Never recorded
  /// (ADR-0011).
  List<SessionItem> numberPracticeFor(DeckEntry deck, {Random? random}) {
    final rules = numberRulesFor(deck.language);
    if (rules == null) return const <SessionItem>[];
    return numberPractice(
      rules,
      deckId: deck.id,
      modes: <DrillMode>{
        for (final mode in sessionModes)
          if (mode != DrillMode.listening || canSpeak(deck.language)) mode,
      },
      random: random ?? Random(),
    );
  }

  /// How many reviews are due in [entries] together, decks of one language,
  /// every skill on: the words of them the day would ask, so that the Decks
  /// tab counts what Today does, a placed word by its course's choice
  /// (#2412). Nothing is due where no card of them has been drilled, so a
  /// deck or a unit never started builds no session at all; the path asks
  /// this for every unit of a course.
  int dueInDecks(List<DeckEntry> entries) {
    if (!entries.any((entry) => entry.cards.any(isTaught))) return 0;
    final language = entries.first.language.code;
    // Kept with the clock, as the day's queue is: what is due changes with no
    // answer given.
    final due = keptFor<Set<String>>(language, 'dueToday', () {
      final request = DrillRequest.today(language: language);
      return <String>{
        for (final item in buildSession(request).due) item.card.id,
      };
    });
    return <String>{
      for (final entry in entries)
        for (final card in entry.cards)
          if (due.contains(card.id)) card.id,
    }.length;
  }

  /// A deck's due reviews and cards learned, in every skill the learner has
  /// on.
  DeckCounts countsFor(DeckEntry deck) {
    return (
      due: dueInDecks(<DeckEntry>[deck]),
      learned: progress.learnedIn(deck.cards.map((card) => card.id)),
    );
  }

  /// Records [grade] for [item] the moment the answer is given, and returns
  /// the review. Minimal pairs have no mode and are not recorded. With
  /// "Adjust automatically" on, the review's skill is then refitted in the
  /// background if it has grown enough ([FsrsTuner.afterReview]).
  ///
  /// [script] is the script the learner learns that the card was shown, or
  /// the answer typed, in, null for transliteration, and [asked] how it was
  /// asked: what the script skills are worked out from (#653).
  ///
  /// A grade 5 with no [elapsed] time and no [answerGiven] has the shape of
  /// placement credit (`ReviewEvent.hasCreditShape`); this never writes it
  /// for a real answer (see below), and `creditPlacement` alone writes it.
  ///
  /// An [attempt] is an answer about an item not learned by it, given [at]:
  /// logged, and skipped by the scheduler (`ReviewEvent.attempt`).
  ReviewEvent record(
    SessionItem item,
    int grade, {
    Duration elapsed = Duration.zero,
    String? answerGiven,
    String? script,
    Ask? asked,
    bool attempt = false,
    DateTime? at,
  }) {
    _recordingLanguage = deckById(item.card.deckId)?.language.code;
    // A real answer is never written in the shape of placement credit
    // (grade 5, no time, no answer): see [realElapsed].
    elapsed = realElapsed(
      grade: grade,
      elapsed: elapsed,
      answerGiven: answerGiven,
      asked: asked,
    );
    final ReviewEvent event;
    try {
      event = progress.record(
        deckId: item.card.deckId,
        cardId: item.card.id,
        mode: item.mode,
        grade: grade,
        now: at ?? _batchAt ?? now(),
        elapsed: elapsed,
        answerGiven: answerGiven,
        script: script,
        asked: asked,
        attempt: attempt,
      );
    } finally {
      _recordingLanguage = null;
    }
    if (settings.autoAdjust) tuner.afterReview(event);
    return event;
  }

  DateTime? _batchAt;

  /// Records [answers] together, as one moment: every review is written with
  /// the same time, in order, so that the two answers that made an item
  /// learned give it one first schedule (the learn rule).
  List<ReviewEvent> recordAll(List<AnswerRecord> answers) {
    _batchAt = now();
    try {
      // One review for each (card, mode) pair: where two answers of an attempt
      // fall in one pair, the later is the one written.
      final last = <(String, DrillMode), AnswerRecord>{
        for (final a in answers) (a.item.card.id, a.item.mode): a,
      };
      return <ReviewEvent>[
        for (final a in last.values)
          record(
            a.item,
            a.grade,
            elapsed: a.elapsed,
            answerGiven: a.answerGiven,
            script: a.script,
            asked: a.asked,
          ),
      ];
    } finally {
      _batchAt = null;
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _todayPending = null;
    unawaited(_asrSub?.cancel());
    asrChanges.dispose();
    reminders.dispose();
    homeWidget.dispose();
    settings
      ..removeListener(_forgetPending)
      ..removeListener(_reviewerToDownloads)
      ..removeListener(_settleReviewSoon)
      ..removeListener(_languageShownChanged);
    progress.removeListener(_forgetPending);
    progress.removeListener(_progressChanged);
    settings.removeListener(_settingsChanged);
    recommendationProgress
      ..removeListener(_marksChanged)
      ..dispose();
    removeListener(_structureChanged);
    removeListener(_ensureShownLoaded);
    shellTab
      ..removeListener(_logTab)
      ..dispose();
    shellTabMoving
      ..removeListener(_logTab)
      ..dispose();
    decksCultureRequest.dispose();
    promptedThisOpen.dispose();
    updates.dispose();
    wallpaper.dispose();
    _fontCheck?.dispose();
    deckDownloads
      ?..removeListener(_reviewIndexChanged)
      ..onFilesChanged = null
      ..onSharedChanged = null;
    dictionaries.dispose();
    tuner.dispose();
    pacing.dispose();
    progressNumbers.dispose();
    achievements.dispose();
    volume.dispose();
    if (_ownsSettings) settings.dispose();
    if (_ownsLog) log.dispose();
    super.dispose();
  }
}

/// One answer to record: [AppState.recordAll].
typedef AnswerRecord = ({
  SessionItem item,
  int grade,
  Duration elapsed,
  String? answerGiven,
  String? script,
  Ask? asked,
});

/// A fact that names a card, and its text in the learner's languages (#546).
typedef CardFact = ({Fact fact, List<({String code, String text})> texts});

/// A language's fact for today, and its text in the learner's languages.
typedef TodayFact = ({
  LanguageInfo language,
  Fact fact,
  List<({String code, String text})> texts,
});

/// The time answers took in one language, as [AppState] caches it.
class _AnswerTimes {
  /// What each answer took, in seconds, each capped as hours spent caps it.
  final List<double> seconds = <double>[];

  /// The time answers took, by day.
  final Map<DateTime, Duration> byDay = <DateTime, Duration>{};

  /// The day [spent] asks about.
  DateTime day = DateTime.fromMillisecondsSinceEpoch(0);

  /// The time answers took on [day].
  Duration get spent => byDay[dateOnly(day)] ?? Duration.zero;

  double _perCard = DailyBudget.defaultSecondsPerCard;
  int _perCardAt = -1;

  /// The median answer time. Approximation: the median of a long log moves
  /// little with one answer, so it is worked out again only every 25
  /// answers once the learner has the 20 that count.
  double get secondsPerCard {
    if (_perCardAt < 0 ||
        seconds.length < DailyBudget.ownTimeAnswers + 25 ||
        seconds.length - _perCardAt >= 25) {
      _perCard = DailyBudget.secondsPerCard(seconds);
      _perCardAt = seconds.length;
    }
    return _perCard;
  }
}

/// One language's, or every language's, queues built for [AppState]
/// requests, with what they were built from.
class _SessionCache {
  _Stamp? stamp;
  final Map<Object, SessionQueue> queues = <Object, SessionQueue>{};
}

/// What a daily round draws on ([AppState._dailyPools]).
class _DailyPools {
  const _DailyPools({
    required this.due,
    required this.closest,
    required this.fresh,
    required this.backlog,
  });

  /// Pairs really due, the most forgotten first.
  final List<SessionItem> due;

  /// How many of [due] can be a backlog: all but the spot checks of placed
  /// words.
  final int backlog;

  /// Pairs not due, the closest to due first.
  final List<SessionItem> closest;

  /// The new skills of taught words, never asked: no backlog.
  final List<SessionItem> fresh;
}

/// The words first drilled today, counted as far as [read] answers of the
/// log.
class _NewWords {
  _NewWords(this.day);
  final DateTime day;
  int read = 0;
  final Set<String> earlier = <String>{};
  final Set<String> todays = <String>{};

  /// The words placement credited today.
  final Set<String> credited = <String>{};

  /// The `(card, skill)` pairs answered before today and those answered
  /// today, for [AppState.newPairsToday].
  final Set<(String, DrillMode)> earlierPairs = <(String, DrillMode)>{};
  final Map<(String, DrillMode), int> todaysPairs =
      <(String, DrillMode), int>{};

  /// The pairs placement credited, each with the second it did, and those
  /// answered by the learner before today and today, for the day's spot
  /// checks.
  final Map<(String, DrillMode), int> creditedPairs =
      <(String, DrillMode), int>{};
  final Set<(String, DrillMode)> answeredEarlier = <(String, DrillMode)>{};
  final Set<(String, DrillMode)> answeredToday = <(String, DrillMode)>{};

  /// The cards of script decks answered today.
  final Map<String, int> todaysScript = <String, int>{};
}

/// What Today's numbers were worked out from ([AppState.memoToday]).
typedef _TodayStamp = (_Stamp, Object, int, Object?, String?, CatalogStatus);

/// What a kept value was worked out from ([AppState._stampOf]).
typedef _Stamp = ({
  int answers,
  int progress,
  int settings,
  int structure,
  int clock,
  int unit,
});

/// Values kept for one language, with what they were worked out from.
class _Kept {
  _Stamp? stamp;
  final Map<Object, Object?> values = <Object, Object?>{};
}
