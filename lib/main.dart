import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'app/app_info.dart';
import 'app/added_decks.dart';
import 'app/app_log.dart';
import 'app/app_state.dart';
import 'app/synonym_loader.dart';
import 'app/backup_store.dart';
import 'app/catalog_set.dart';
import 'app/deck_catalog.dart';
import 'app/blob_dictionary_store.dart';
import 'app/channel_download_hold.dart';
import 'app/deck_downloads.dart';
import 'app/dictionary_decode.dart';
import 'app/dictionary_service.dart';
import 'app/downloaded_decks.dart';
import 'app/file_blob_store.dart';
import 'app/file_snapshot_store.dart';
import 'app/media_image_cache.dart';
import 'app/junk_cleanup.dart';
import 'app/language_unit_job.dart';
import 'app/links.dart';
import 'app/mail_share.dart';
import 'app/ota_installer.dart';
import 'app/home_widget_gateway.dart';
import 'app/plugin_home_widget_gateway.dart';
import 'app/plugin_reminder_scheduler.dart';
import 'app/private_import.dart';
import 'app/private_store.dart';
import 'app/profile.dart';
import 'app/profile_storage.dart';
import 'app/reminder_scheduler.dart';
import 'app/report_mail.dart';
import 'app/shared_deck_source.dart';
import 'app/startup_marks.dart';
import 'app/summary_store.dart';
import 'app/system_settings.dart';
import 'app/wallpaper_colours.dart';
import 'core/haptics/system_haptic_engine.dart';
import 'core/review/review_problems.dart';
import 'core/decks/deck_fetch.dart';
import 'core/decks/deck_link.dart';
import 'core/dictionary/dictionary_packs.dart';
import 'core/network/download_hold.dart';
import 'core/network/network_probe.dart';
import 'core/sound/system_sound_check.dart';
import 'core/speech/asr/on_device_speech_engine.dart';
import 'core/speech/asr/preferred_speech_engine.dart';
import 'core/speech/mic_capture.dart';
import 'core/speech/record_pcm_recorder.dart';
import 'core/speech/native_listen.dart';
import 'core/speech/system_speech_engine.dart';
import 'core/tts/system_clip_player.dart';
import 'core/tts/system_tts_engine.dart';
import 'core/tts/volume_monitor.dart';
import 'app/asr_pack_downloader.dart';
import 'app/channel_asr_runtime.dart';
import 'app/file_asr_pack_store.dart';
import 'app/file_asr_pack_locator.dart';
import 'core/updates/apk_install.dart';
import 'core/updates/github_release_check.dart';
import 'core/updates/github_release_notes.dart';
import 'ui/widgets/visible_listenable_builder.dart';

export 'app.dart' show FluenoughApp;

/// Builds the app's services and starts it. This is the only place that
/// names a concrete service: everything below reads them through `AppScope`
/// (docs/adr/0007).
Future<void> main() async {
  // The start-up clock runs from here, before anything is awaited (#1699).
  final clock = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  // Where ota_update downloads: files/ota_update in the app's own storage,
  // which getApplicationSupportDirectory is on Android. The app log is
  // there too, in logs/, so that it outlives a crash (#162).
  final files = await getApplicationSupportDirectory();
  final appDirMs = clock.elapsedMilliseconds;
  final log = AppLog(store: FileLogStore(File('${files.path}/logs/app.log')));
  logErrors(log);
  ReviewProblems.sink = log.warning;
  await log.open();
  log.event('App started: ${AppInfo.version}');
  final marks = StartupMarks(log, clock: clock)
    ..record('app dir', appDirMs)
    ..mark('log opened')
    ..watchFrames('launch');
  // The profile database opens here; its review log is read after the first
  // frame, which the catalog's loading waits for (#857).
  final storage = await openProfileStorage(
    Profile.defaultProfile,
    onStage: marks.mark,
    // The review log is replayed under the catalog's skill map, which
    // `AppState` hands over once the catalog is read (#1699).
    awaitSkills: true,
  );
  marks.mark('db opened');
  // A report's app log is written to shared/ in the cache, the folder
  // MainActivity's FileProvider lends to the mail app (ADR-0021).
  final cache = await getTemporaryDirectory();
  final share = ChannelMailShare(folder: Directory('${cache.path}/shared'));
  // The decks, downloaded from GitHub into the app's own storage (#210,
  // ADR-0037); only the theme list is bundled.
  final downloaded = FileDownloadedDecks(
    Directory('${files.path}/downloaded'),
    parseOffUi: true,
    onFallback: log.warning,
  );
  // Keeps the app running while a download goes on, so that leaving the app
  // does not cut it off (Android: a foreground service).
  final DownloadHold? downloadHold = Platform.isAndroid
      ? DownloadHold(ChannelBackgroundWork(), log: log.warning)
      : null;
  final deckDownloads = DeckDownloads(
    fetcher: GitHubDeckFetcher(
      userAgent: 'fluenough/${AppInfo.version}',
      hold: downloadHold,
    ),
    files: downloaded,
    clock: DateTime.now,
    log: log,
    marks: marks,
    // A download's hashes and checks run on isolates, not the UI one
    // (#1699).
    batchCheck: (batch) => checkBatchInIsolate(batch, onFallback: log.warning),
    hasher: (bytes) => sha256InIsolate(bytes, onFallback: log.warning),
    // The fonts load after the first frame, the learner's first (#1699).
    deferFonts: true,
    // The index and the review queue parse on isolates (#1699).
    parseOffUi: true,
    // Only the learner's and the content fonts at launch, the others when
    // their language is used.
    fontsOnDemand: true,
    // The culture pictures, as binary files (not in the deck files: they
    // are fetched on demand and pruned with their course).
    images: MediaImageCache(
      store: FileBlobStore(Directory('${files.path}/culture-images')),
      onProblem: (problem) => log.warning('Culture images: $problem'),
    ),
  );
  // The dictionaries of the Words tab, downloaded from the same branch as the
  // decks, one language at a time and only when asked for. A pack's hashes
  // are checked on an isolate, as the decks' are.
  final dictionaries = DictionaryService(
    packs: DictionaryPacks(
      fetcher: GitHubDeckFetcher(
        userAgent: 'fluenough/${AppInfo.version}',
        hold: downloadHold,
      ),
      store: BlobDictionaryStore(
        FileBlobStore(Directory('${files.path}/dictionaries')),
      ),
      appVersion: AppInfo.version,
      hash: (bytes) => sha256InIsolate(bytes, onFallback: log.warning),
      shardDecoder: (bytes) => shardInIsolate(bytes, onFallback: log.warning),
    ),
    log: log.warning,
  );
  // The daily reminder's notifications (#90). Without them the reminder's
  // switch stays off.
  ReminderScheduler reminderScheduler = const NullReminderScheduler();
  try {
    reminderScheduler = await marks.span(
      'reminder plugin',
      PluginReminderScheduler.start,
    );
  } catch (e) {
    log.warning('Reminder error: start failed: $e');
  }
  // The home-screen widget's data (#108): Android only. Without the plugin
  // the widget keeps what it last stored.
  final HomeWidgetGateway homeWidgetGateway = Platform.isAndroid
      ? PluginHomeWidgetGateway()
      : const NullHomeWidgetGateway();
  // Private language packages (#1017), kept apart from every other deck.
  final privateStore = FilePrivateStore(
    Directory('${files.path}/private'),
    log: log,
  );
  if (kDebugMode) {
    // The dev import path: every folder of private-dev/ is a package.
    await importDevPackages(
      Directory('${files.path}/private-dev'),
      store: privateStore,
      appVersion: AppInfo.version,
      log: log,
    );
  }
  final asrPacks = FileAsrPackLocator(
    Directory('${files.path}/asr'),
    log: log.warning,
  );
  // Downloads the on-device listener (#1004); Telugu only for now. Add a
  // language here once its pack is published in the manifest.
  final asrInstaller = AsrPackDownloader(
    manifestUrl: Uri.parse(AppLinks.asrManifest),
    store: FileAsrPackStore(Directory('${files.path}/asr'), log: log.warning),
    log: log.warning,
    supported: const <String>{'te'},
    hold: downloadHold,
  );
  // The SHA-256 of each file the downloads hold, from their manifest, so
  // that no file is hashed to be checked against a snapshot.
  Future<Map<String, String>> knownShas() async => <String, String>{
    for (final e in (await downloaded.manifest()).entries)
      e.key: e.value.sha256,
  };
  // Their sizes, from the same manifest: a language job leaves a deck file
  // unread when its snapshot has the file's tree, and checks that the file
  // is still there, this long.
  Future<Map<String, int>> knownSizes() async => <String, int>{
    for (final e in (await downloaded.manifest()).entries) e.key: e.value.size,
  };
  final catalog = DeckCatalog(
    // Deck-owned data (the theme list) downloaded with the decks comes
    // first; the copy bundled in the app is the fallback (owner,
    // 2026-11-11).
    DeckSources(<DeckSource>[
      SharedDeckSource(() => deckDownloads.sharedTexts),
      AssetDeckSource(),
      downloaded,
    ]),
    added: FileDeckStore(Directory('${files.path}/decks')),
    privateStore: privateStore,
    log: log,
    marks: marks,
    // One language at a time, from the cache (ADR-0062), unless the hidden
    // catalogMode setting says whole; see kLazyCatalogDefault to roll back.
    mode: catalogModeFor(storage.settings.catalogMode),
    parser: (texts) => parseInIsolate(texts, onFallback: log.warning),
    // The decks' YAML, kept as JSON between launches and read again
    // only for a file whose SHA-256 changed (#875, ADR-0048). The files
    // are read on the same isolate, never on the UI one (ADR-0062).
    snapshots: CatalogSnapshots(
      store: FileSnapshotStore(File('${files.path}/catalog-snapshot.json')),
      app: AppInfo.version,
      knownShas: knownShas,
      runner: (job) => runJobInIsolate(job, onFallback: log.warning),
    ),
    // The per-language caches of the lazy mode (ADR-0062): one snapshot
    // per language, and the language summaries. Unused while the catalog
    // is read whole.
    languageSnapshots: fileLanguageSnapshots(
      directory: Directory('${files.path}/catalog-snapshots'),
      legacy: File('${files.path}/catalog-snapshot.json'),
      app: AppInfo.version,
      knownShas: knownShas,
      knownSizes: knownSizes,
    ),
    summaries: SummaryBook(
      FileSnapshotStore(File('${files.path}/language-summaries.json')),
    ),
    languageRunner: (job) =>
        runLanguageJobInIsolate(job, onFallback: log.warning),
    languageVerifier: (job) => verifyInIsolate(job, onFallback: log.warning),
  );
  // The hidden tabs are built in the background only after the launch
  // window, and a slow build names itself in the marks.
  VisibleListenableBuilder.warmUpDelay = const Duration(seconds: 6);
  VisibleListenableBuilder.warmQuiet = const Duration(seconds: 3);
  VisibleListenableBuilder.onSlowBuild = (label, ms, {required warm}) {
    marks.record(
      'tab build $label',
      ms,
      extra: <String, Object?>{'warm': warm},
    );
  };
  final state = AppState(
    catalog: catalog,
    // The Find my level question banks, made once per language and deck set.
    bankStore: FileBlobStore(Directory('${files.path}/placement-banks')),
    deckDownloads: deckDownloads,
    dictionaries: dictionaries,
    deckLinks: HttpDeckLinkFetcher(),
    progress: storage.progress,
    synonymLoader: loadSynonymSets,
    settings: storage.settings,
    tts: SystemTtsEngine(),
    clips: SystemClipPlayer(),
    speech: PreferOnDeviceSpeechEngine(
      // The AI listener, used only for a language whose pack is installed
      // in files/asr/<code>/ (#1004). The online path stays the system
      // recogniser's, as before.
      aiListener: OnDeviceSpeechEngine(
        packs: asrPacks,
        recorder: RecordPcmRecorder(log: log.warning),
        runtime: ChannelAsrRuntime(log: log.warning),
        log: log.event,
      ),
      system: SystemSpeechEngine(
        null,
        RecordMicCapture(),
        const ChannelNativeListener(),
        // recordWhileRecognising: off, no recording while the online recogniser
        // listens (#1107).
        false,
      ),
      packs: asrPacks,
      log: log.warning,
    ),
    asrPacks: asrInstaller,
    volume: SystemVolumeMonitor(),
    soundCheck: SystemSoundCheck(),
    networkProbe: SystemNetworkProbe(),
    systemSettings: const ChannelSystemSettings(),
    wallpaperSource: const ChannelWallpaperSource(),
    hapticEngine: const SystemHapticEngine(),
    reminderScheduler: reminderScheduler,
    homeWidgetGateway: homeWidgetGateway,
    reports: MailReportSender(
      address: AppLinks.feedbackEmail,
      links: const LauncherLinks(),
      share: share,
    ),
    // Review files go the same way (docs/plans/deck-browser.md).
    mailShare: share,
    log: log,
    marks: marks,
    // The start is left alone for a few seconds: no update check, no
    // voice check of the languages not learned (device log, 0.13.1).
    launchQuiet: const Duration(seconds: 8),
    releases: GitHubReleaseCheck(userAgent: 'fluenough/${AppInfo.version}'),
    releaseNotes: GitHubReleaseNotes(userAgent: 'fluenough/${AppInfo.version}'),
    // Backups, kept in the app's own storage, which an update leaves
    // alone (#470).
    backupStore: FileBackupStore(Directory('${files.path}/backups')),
    installer: OtaApkInstaller(directory: '${files.path}/ota_update'),
    downloads: FileDownloadStore(Directory('${files.path}/ota_update')),
  );
  // Marks for measuring the start (#857): storage and the catalog are ready
  // off the first frame, and the first frame that shows the decks is the
  // one after the catalog's notification.
  unawaited(
    storage.progress.ready.then(
      (_) => marks.mark('storage ready'),
      onError: (_) {},
    ),
  );
  void catalogReady() {
    if (state.status == CatalogStatus.loading) return;
    state.removeListener(catalogReady);
    marks.mark('catalog ready');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      marks
        ..mark('first ready frame')
        // How many queues the first screen cost and how often Today's
        // numbers were worked out for it, then the same ten seconds in:
        // what the start's notifications made it work out again.
        ..count('queues, first ready frame', state.queueCounts.toCounts())
        ..summary();
      Timer(
        const Duration(seconds: 10),
        () =>
            marks.count('queues, ten seconds on', state.queueCounts.toCounts()),
      );
      unawaited(deckDownloads.loadFontsInBackground());
    });
  }

  state.addListener(catalogReady);
  runApp(FluenoughApp(state: state, splash: true));
  marks.mark('runApp');
  // Junk (old update files, half-written downloads, stale report
  // attachments) is cleaned once a day, a little after the first frame so
  // that it never delays the start (#493).
  final junk = JunkCleanup(
    files: DiskJunkFiles(
      updates: Directory('${files.path}/ota_update'),
      downloads: downloaded.directory,
      cache: cache,
    ),
    stamp: FileJunkStamp(File('${files.path}/junk-cleanup.stamp')),
    log: log,
    version: AppInfo.version,
    hasPending: () => storage.settings.pendingUpdate != null,
  );
  unawaited(Future<void>.delayed(const Duration(seconds: 15), junk.runIfDue));
}
