import 'package:flutter/material.dart';

import 'app.dart';
import 'app/achievements_holder.dart';
import 'app/added_decks.dart';
import 'app/app_info.dart';
import 'app/app_log.dart';
import 'app/app_state.dart';
import 'app/backup_store.dart';
import 'app/browser_blob_store.dart';
import 'app/synonym_loader.dart';
import 'app/deck_catalog.dart';
import 'app/deck_downloads.dart';
import 'app/dictionary_service.dart';
import 'app/features.dart';
import 'app/links.dart';
import 'app/media_image_cache.dart';
import 'app/report_mail.dart';
import 'app/pacing.dart';
import 'core/review/review_problems.dart';
import 'features/stats/progress_numbers.dart';
import 'app/profile.dart';
import 'app/profile_storage.dart';
import 'app/shared_deck_source.dart';
import 'app/stored_downloaded_decks.dart';
import 'app/web_install.dart';
import 'app/web_platform.dart';
import 'app/web_deck_fetcher.dart';
import 'core/decks/deck_link.dart';
import 'app/web_frame.dart';
import 'core/scheduling/skill_fit.dart';
import 'core/sound/system_sound_check.dart';
import 'core/speech/web_speech_engine.dart';
import 'core/tts/system_tts_engine.dart';

/// The web build's entry point (`.github/workflows/pages.yml`). Like
/// `main.dart` it is the one place that names concrete services, but it
/// names none that reads files, runs a platform channel or installs an APK:
/// the browser has none of them, and runs fitting and pacing in place, as it
/// has no isolates. Everything left out is the `AppState`
/// default, which does nothing.
///
/// Progress and settings are kept in the browser's storage by drift. The
/// decks and script fonts are downloaded from GitHub once, and kept in the
/// browser's IndexedDB (#1012) so that a reload, online or not, opens with
/// them, as are the decks a learner adds and the backups the app keeps; a
/// browser that denies or fills its storage keeps them in memory for the
/// visit, as it always did.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final log = AppLog(store: MemoryLogStore());
  logErrors(log);
  ReviewProblems.sink = log.warning;
  await log.open();
  log.event('App started: ${AppInfo.version}');
  final storage = await openProfileStorage(Profile.defaultProfile);
  final downloaded = await StoredDownloadedDecks.load(
    await openBrowserBlobStore(),
    onProblem: (problem) => log.warning('Stored decks: $problem'),
  );
  final addedBlobs = await openBrowserBlobStore(name: 'fluenough_added_decks');
  final backupBlobs = await openBrowserBlobStore(name: 'fluenough_backups');
  final deckDownloads = DeckDownloads(
    fetcher: WebDeckFetcher(),
    files: downloaded,
    clock: DateTime.now,
    log: log,
    images: MediaImageCache(
      store: await openBrowserBlobStore(name: 'fluenough_culture_images'),
      onProblem: (problem) => log.warning('Culture images: $problem'),
    ),
  );
  runApp(
    FluenoughApp(
      frame: webPhoneFrame,
      splash: true,
      state: AppState(
        catalog: DeckCatalog(
          DeckSources(<DeckSource>[
            // The shared deck data the decks repository publishes, over the
            // copies that came with the app, as `main.dart` reads it: the
            // culture's creators and recommendations come only from here
            // (#2438).
            SharedDeckSource(() => deckDownloads.sharedTexts),
            AssetDeckSource(),
            downloaded,
          ]),
          // Kept in the browser, so that a deck added is there after a
          // reload (#2437); in memory where the browser denies its storage.
          added: addedBlobs == null
              ? MemoryDeckStore()
              : BlobDeckStore(
                  addedBlobs,
                  onProblem: (problem) => log.warning('Added decks: $problem'),
                ),
        ),
        bankStore: await openBrowserBlobStore(name: 'fluenough_placement'),
        deckDownloads: deckDownloads,
        backupStore: backupBlobs == null
            ? null
            : BlobBackupStore(
                backupBlobs,
                onProblem: (problem) => log.warning('Backups: $problem'),
              ),
        // The browser has no gzip to read a dictionary pack with: the Words
        // tab says so.
        dictionaries: DictionaryService.unavailable(),
        deckLinks: HttpDeckLinkFetcher(),
        progress: storage.progress,
        synonymLoader: loadSynonymSets,
        settings: storage.settings,
        tts: SystemTtsEngine(),
        // The Web Speech API where the browser has one (Chrome, Edge,
        // Safari); Firefox has none and says so. "Hear yourself" records
        // through the browser's microphone.
        speech: WebSpeechEngine(),
        soundCheck: SystemSoundCheck(),
        // A browser has no notifications at a set time and no APK: those
        // rows are not drawn.
        features: const FeatureRegistry.web(),
        // A report opens the reporter's mail app by a mailto link.
        reports: const MailReportSender(
          address: AppLinks.feedbackEmail,
          links: LauncherLinks(),
        ),
        // A browser has no isolates: fitting and pacing run in place.
        fitRunner: (job) async => SkillFit.run(job),
        paceRunner: paceInPlace,
        progressRunner: progressInPlace,
        achievementsRunner: achievementsInPlace,
        webInstall: WebInstall(openWebPlatform()),
        log: log,
      ),
    ),
  );
}
