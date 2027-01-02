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

part 'app_state_catalog.dart';
part 'app_state_courses.dart';
part 'app_state_lessons.dart';
part 'app_state_loading.dart';
part 'app_state_memos.dart';
part 'app_state_services.dart';
part 'app_state_sessions.dart';
part 'app_state_speech.dart';
part 'app_state_today.dart';

/// A native language that teaches a course, as the learner is offered it
/// (ADR-0036): the language, and how many of the language's written units
/// its decks teach, of how many. Both are null for a language with no
/// path, where coverage is not defined.
typedef NativeOption = ({LanguageInfo native, int? covered, int? total});

/// The current time. Injected so that tests and the gallery can fix it.
typedef Clock = DateTime Function();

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

  /// The daily reminder (#90): its permission, its plan and the
  /// notifications. Switched on and off in Settings > Reminders.
  late final ReminderService reminders;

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

  final Map<String, (Object, Object?)> _courseMemo =
      <String, (Object, Object?)>{};

  /// How many times [memoCourse] has worked a value out, for tests.
  @visibleForTesting
  int courseMemoComputed = 0;

  /// Reads the bundled synonym sets (ADR-0050); null for none, as in tests.
  final SynonymLoader? _synonymLoader;
  SynonymSets _synonyms = SynonymSets.empty;
  Future<void>? _synonymsLoading;

  final TtsEngine _tts;

  /// Plays a card's own recording (#518).
  final ClipPlayer _clips;

  final CardMedia? _media;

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

  /// Every deck that parsed, in path order. Empty until loaded. Read one
  /// language at a time, the decks of the languages whose units are read, so
  /// only what is about the shown language, or about a language that was
  /// read first ([ensureLoaded], [decksOf]), may use it (ADR-0062).
  List<DeckEntry> get decks => _view.decks;

  Catalog? _decksOfView;
  final Map<String, List<DeckEntry>> _wholeDecksOf =
      <String, List<DeckEntry>>{};

  /// Whether the catalog is read one language at a time (ADR-0062).
  bool get readsPerLanguage => _perLanguage;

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

  Catalog? _adultOf;
  bool _adultOn = false;
  Catalog _adultScoped = Catalog.empty;

  /// The catalog as the learner has it ([decks] and the hidden decks), for what
  /// reads more of it than the decks: search, topics, culture.
  Catalog get catalogView => _view;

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

  /// The shared theme path (ADR-0010), and one theme on it.
  List<DeckTheme> get themes => _catalog.themes;
  DeckTheme? themeOf(DeckEntry entry) => _catalog.themeById(entry.deck.theme);

  /// [language]'s situation sheets (#724), or null where it has none.
  SituationsFile? situationsOf(String language) =>
      _filesOf(language).situations[language];

  DeckEntry? deckById(String id) => _view.byId(id) ?? worksDeckById(id);

  /// [deckById], or a deck no native speaker has rated yet (#630): what a
  /// review of it reads, sent from the review screens alone.
  DeckEntry? reviewDeckById(String id) {
    for (final entry in reviewDecksOf(languageOfId(id))) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  /// The deck a card came from.
  DeckEntry? deckOf(Card card) =>
      _view.byId(card.deckId) ?? worksDeckById(card.deckId);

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

  /// What the learner has learned of each language, worked out when it was
  /// last asked and kept with what it was worked out from (4.3).
  final LearnedCache learnedCache = LearnedCache();

  final Set<String> _learnedPending = <String>{};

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

  /// Shows only [code]'s content across the app. Kept in Settings. With
  /// [allOff], as on Progress, it turns Progress's All off too (#528).
  void showLanguage(String code, {bool allOff = false}) {
    settings.languageChoice = code;
    if (allOff) settings.progressAll = false;
    // The bar shows the choice at once; the content draws a skeleton until
    // the language's unit is read (ADR-0062).
    if (_perLanguage) unawaited(ensureLoaded(code));
  }

  /// The language whose numbers Progress shows, or null for every
  /// language's together ([progressShowsAll]).
  String? get progressLanguage => progressShowsAll ? null : shownLanguage;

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

  /// Shows each course that waits for a language
  /// ([SettingsNotifier.courseNext]) in it, once every file of it is on the
  /// phone and no drill or lesson is open, and takes off the phone what a
  /// course no longer uses ([DeckDownloadsJobs.prune]). Never throws.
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

  /// Whether the phone can say [language]'s cards: it has the voice, or the
  /// course's other voice stands in for it ([backupVoice]).
  bool hasVoice(LanguageInfo language) =>
      voiceStatus(language) == VoiceStatus.available ||
      backupVoice(language) != null;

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

  // Batching (#852): Today's value for a language that is not among the
  // first few is worked out in an idle slot, one language at a time, and
  // until then the last one worked out shows, so that no frame works out
  // every language of a learner of forty.
  static const int _lazyAfter = 4;
  final Map<String, (Object, Object?)> _lazy = <String, (Object, Object?)>{};
  final Map<String, void Function()> _lazyPending = <String, void Function()>{};
  bool _lazyScheduled = false;
  bool _lazyNotifying = false;

  /// Whether the language at [index] of Today's order is one of those
  /// worked out at once.
  static bool firstLanguage(int index) => index < _lazyAfter;

  /// Set by the tests, which have no idle slots to wait for.
  @visibleForTesting
  bool lazyOff = false;
  bool get _lazyOff => lazyOff;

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

  TodaySummary? _todayPending;
  bool _todayScheduled = false;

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

  _NewWords? _newWordsAt;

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

  /// Whether [entry] is one of its course's decks that need the alphabet:
  /// a script, spelling or reading deck.
  bool needsAlphabet(DeckEntry entry) =>
      pathOf(entry)?.alphabet.contains(entry.id) ?? false;

  /// Whether [unit] is one of the course's script units: every deck needs the
  /// alphabet, and one of them teaches letters. A unit of passages alone is
  /// none.
  bool isScriptUnit(List<DeckEntry> unit) =>
      unit.every(needsAlphabet) && unit.any((e) => letterScriptOf(e) != null);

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

  // ---------------------------------------------------------------------------
  // Lessons (ADR-0024)

  /// Whether [card] has been taught: some skill of it has been drilled.
  bool isTaught(Card card) =>
      DrillMode.drills.any((mode) => progress.stateOf(card.id, mode) != null);

  /// Whether a choice question [ask] about [card] has enough options, as a
  /// lesson asks it: what hears the form is chosen by ear ([Ask.hearAndChoose]).
  bool _canChooseInLesson(Card card, Ask ask) => canChoose(
    card,
    ask == Ask.hearMeaning && hearsForm(card) ? Ask.hearAndChoose : ask,
  );

  /// How many times [canLearn] has worked a card out, for tests.
  @visibleForTesting
  int learnChecks = 0;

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

  /// Whether a lesson in [language] was finished today.
  bool lessonDoneToday(String language) {
    final at = settings.lessonDoneAt(language);
    return at != null && isSameDay(at, now());
  }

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

  DateTime? _batchAt;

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
