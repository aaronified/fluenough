# Audit: cross-cutting (security, privacy, performance, dependencies, data loss, crashes)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 6.

Read on `main` at `72e2f0b4b`. Nothing was run. This page holds the findings that belong to no one layer, and then lists, by theme, the findings of the other pages, so that each theme can be read in one place.

---

## APP-CROSS-001: a picture's licence and source links are opened whatever their scheme

- **Severity:** Low for the app's own decks, Medium for a private package from someone else. **Confidence:** High for the code path; whether a private package's creators file reaches the culture screens was not traced to the end.
- **Evidence.** Every other link that comes from deck data is checked for `https` where it is read: recommendations (`lib/core/data/recommendations.dart:132`), a language's resources (`language_resources.dart:78`), citations (`citations.dart:271`), voice apps (`voice_apps.dart:115`), and a work's routes again where they are shown (`work_page.dart:100`). A creator's or a work's picture is the exception: `lib/core/data/creators.dart:261` and `:301` read `source.url`, `source_url` and `licence_url` with `plainText(...)` only, and `cultureImageLink` (`lib/features/culture/culture_picture.dart:31`) hands `image?.licenceUrl ?? image?.sourceUrl` to `openLink`, which calls `launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)` (`lib/app/links.dart:88`). The deck validator checks these two keys for `https` (`validate_decks.py:8668`), so `decks-live` is safe. A private language package is checked on the phone by `lib/core/private/private_check.dart`, which lists `creators` and `recommendations` among the kinds a package may hold and has no link check at all (a search for `url` and `http` in the file finds nothing).
- **How it fails.** A `.fnzip` from another person carries a creators file whose picture credit has `licence_url: "upi://pay?pa=...&am=..."` or `tel:` or `intent:`. The learner taps "Licence" under the picture and the phone opens the payment app, prefilled.
- **Suggested fix.** One place, not many: in `LauncherLinks.open` (`lib/app/links.dart`), refuse any URL whose scheme is not `https`, `mailto` (the report mail) or `upi` (the support page's own constant), returning false so that the caller copies the text instead. And in `creators.dart`, drop a `licence_url` or `source_url` that is not `https`, with a line in `problems`, as the other parsers do.
- **Test idea.** "A link from a deck that is not https is not opened; it is offered to copy."
- **Risk.** A legitimate non-https link somewhere: the scan found none (`AppLinks` are all `https` but the UPI one).
- **Effort:** S. **Agent:** Sonnet.

## APP-CROSS-002: Android's automatic backup is left at its default, and the app's own files do not fit it

- **Severity:** Medium (needs an owner decision). **Confidence:** Medium: `tools/brand_android.py` was searched for `allowBackup`, `dataExtractionRules` and `fullBackupContent` and has none, and `flutter create`'s manifest sets none, so the platform default (on) applies; the built manifest itself was not inspected.
- **Evidence and consequences.** With Auto Backup on, Android copies the app's data to the learner's Google account, up to 25 MB, and restores it on reinstall. The app's data folder holds the database (the review log), but also `downloaded/` (a language is tens of megabytes; all of `decks-live` is 85.6 MB), `ota_update/` (an APK), `backups/` (up to five full backups), the snapshot and summary caches, `logs/` and `culture-images/`. Two outcomes, neither chosen:
  - over 25 MB (most learners): Android backs up nothing, silently. A learner who assumes "my phone backs up my apps" has no copy of their progress unless they used Back up now;
  - under 25 MB: the review log, the settings (with a reviewer's key and rater code) and the app log go to the cloud without the app having said so, and a reinstall brings back the database together with stale caches and a file list for deck files that may not have been restored whole.
- **Suggested fix (owner decides).** (a) Back up the database only: `tools/brand_android.py` writes `res/xml/data_extraction_rules.xml` and `full_backup_content.xml` that include the database file and exclude everything else, and sets them on `<application>`. Then every learner's progress survives a lost phone, at a few megabytes. Say so in Backup-and-Restore. (b) Turn it off (`android:allowBackup="false"`) and keep the app's own backup as the only one, which is what the wiki describes today. Either is better than the default.
- **Test idea.** `tools/test_brand_android.py`: "the manifest says what Android may back up".
- **Risk.** With (a), a restore by Android onto a newer app runs the migrations as an update would; onto an older app (a downgrade) the database is newer than the app: check what drift does (it throws unless `onUpgrade` handles it), and decide.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** owner question Q7.

## APP-CROSS-003: no lockfile, so a release can be built from packages no test ran against

- **Severity:** Medium (latent). **Confidence:** High.
- **Evidence.** `.gitignore:17` ignores `pubspec.lock`, and `git ls-files` has none. `pubspec.yaml` uses caret ranges (`drift: ^2.35.0`, `http: ^1.6.0`, `file_picker: ^13.1.0`, `speech_to_text: ^7.5.0`, `record: ^7.1.1`, `audioplayers: ^6.8.1`, `ota_update: ^7.1.0`) and two `any`. Every CI run and the release run `flutter pub get` afresh. `release.yml`'s "Did CI already pass?" job lets a release reuse an earlier green CI run for the same commit and skip the test shards; the build job then resolves the packages again, possibly to versions newer than the ones those tests ran with. The pubspec itself shows the care this defeats ("Pinned to releases at least two weeks old" for three packages).
- **How it fails.** A plugin publishes a minor version with a regression (or a compromised one) between the last green CI and the release; the released APK contains it, untested.
- **Suggested fix.** Commit `pubspec.lock` (it is the recommendation for an application), and make CI run `flutter pub get --enforce-lockfile`. Updating a package becomes a pull request that changes the lockfile, with CI on it. AGENTS.md rule 6 ("Do not add a dependency without agreement") gains a mechanical check for free.
- **Risk.** `flutter create` in CI may rewrite nothing in the lockfile; `intl: any` and `sqlite3: any` resolve to what the lockfile says, which is the point. Contributors on another Flutter patch version may see the lockfile change: say in Development-Setup to use the pinned `FLUTTER_VERSION`.
- **Effort:** S. **Agent:** Sonnet (it needs one CI cycle to generate the file: a job that runs `flutter pub get` and uploads `pubspec.lock` as an artifact, since no agent has the SDK). **Depends on:** owner question Q8.

## APP-CROSS-004: what a backup file holds, in the clear

- **Severity:** Low (documented; raised so that it is a decision). **Confidence:** High.
- **Evidence.** A `.fnbackup` is an unencrypted zip (`ZipFiles.encode`, stored) with `settings.json`, `reviewer.json` (`rater_code`, `reviewer_key`, the reviewer's answers: `AppBackup.reviewerKeys`) and the whole review log, each answer with what the learner typed (`answer` in `log_jsonl.dart`). "Back up now" hands it to the phone's file picker, and from there to any folder or cloud drive. The reviewer key is a signed credential the owner issued; whoever has the file can review as that person until it is revoked.
- **Suggested fix.** Nothing urgent. Options: leave `reviewer_key` out of a backup the learner saves outside the app (keep it in the kept copies), or say on the Back up now sheet that the file holds the reviewer key.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** owner question Q9.

---

## By theme: where the other pages' findings sit

### Security and privacy

- Links from deck data: APP-CROSS-001. Deck from a link: `https` only, redirects by hand, 2 MB cap, never run (`deck_link.dart`): no finding. Private packages: zip limits, safe names, no symbolic links (`zip_files.dart`): no finding, but `private_check.dart` itself was not read line by line.
- The app log never holds what was said (`AppState._logUnheard`: "Never what was said") and the 99 log calls in `lib/app` were scanned for typed or heard text: none found.
- App updates: the APK's SHA-256 is checked when GitHub gives one, else its size and a recorded hash, and Android checks the signature: no finding. The on-device listener's pack is checked by SHA-256 against its manifest (`asr_pack_downloader.dart:230`).
- Workflows: APP-TOOLS-002 (actions pinned by tag beside the signing key).
- Android backup: APP-CROSS-002. Backup file contents: APP-CROSS-004.

### Performance

The start-up work of #1699, #1777, #1786 and #1798 is in place (worker isolates for the index, the parse, the hashes and the replay; fonts on demand; memo caches for Today and the course). What is left, in the order it is likely to be felt:

1. APP-LAYER-004: every backup unpacked whole to list them; a kept backup costs about eleven decodes.
2. APP-LAYER-007: the whole review log copied to an isolate for achievements after each answer.
3. APP-LAYER-010: the file list rebuilt by hashing every deck on the UI isolate when `files.json` cannot be read.
4. `DeckDownloads.languagesOnPhone`, `sizeOnPhone` and `stateOf` each walk every file on the phone, and a Languages row calls all three; with every language downloaded (7,174 files) and a progress notification every 100 ms during a download, that is a visible cost. Keep a per-language tally updated when `_onPhone` changes. Not given an id: Low, and only for a learner with many languages.
5. `StoredSettings._save` rebuilds every stored setting on each settings notification (APP-LAYER-008's note).

The 250 to 580 ms of Today's numbers is behind `memoToday`; its stamp changes every 30 seconds and with any answer, and nothing rebuilds Today on a timer, so it is paid once per visit. Not measured here.

### Data loss

- APP-LAYER-001 (a failed write is silent), APP-LAYER-002 (a backup without its log restores as empty), APP-LAYER-003 (added decks are in no backup), APP-LAYER-009 (a backup of nothing can push out real ones), APP-CROSS-002 (no cloud copy unless chosen).
- Migrations: `lib/core/data/database.dart` was not read. AGENTS.md rule 9 and the triggers that guard `reviews` are the protection; a downgrade (an older APK over a newer database) was not checked.
- Cache invalidation: APP-CORE-005 (the summary's format number is the only guard since #1798).

### Crashes and dead ends

- APP-CORE-006 (a null deck entry while Today builds), APP-CORE-008 and APP-CORE-004 (the index refused whole for one entry), APP-UI-002 (a failed language shows as empty with no way to retry).
- `main()` awaits the storage and the plugins before `runApp`; each is in a `try` or returns a fallback (`openProfileStorage` falls back to memory, the reminder plugin's start is caught). `getApplicationSupportDirectory()` and `log.open()` are not guarded: if either throws, the app stays on the launch screen. Low, not given an id.

### Dependencies

- APP-CROSS-003 (no lockfile). The `yaml` package's tree shape is what `CatalogSnapshot` caches (APP-CORE-005's note): a major bump of `yaml` needs `CatalogSnapshot.format` raised.
