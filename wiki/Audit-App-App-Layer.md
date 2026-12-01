# Audit: app layer (`lib/app`, `lib/main.dart`)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 2.

Read on `main` at `72e2f0b4b`. Nothing was run.

**What was read in full:** `deck_downloads.dart`, `downloaded_decks.dart` (the file store), `backups.dart`, `backup_store.dart`, `core/backup/app_backup.dart` (decode and encode), `update_checker.dart`, `junk_cleanup.dart` with `core/cleanup/junk_policy.dart`, `achievements_holder.dart`, `reminder_service.dart`, `links.dart`, `stored_settings.dart`, `profile_storage.dart`, `language_unit_job.dart`, `placement_credit.dart`, `language_skills.dart` (`removeUnneededDecks`). **Read in part:** `app_state.dart` (5,796 lines: the load, reload and after-launch flows, the memo caches and their stamp, `buildSession`, `ensureLoaded`), `catalog_set.dart` (to line 478), `deck_catalog.dart` (`parseWithSnapshot`), `database_progress.dart` (read failure, write queue, import), `memory_progress.dart` (import, erase), `settings.dart` (`restore`), `main.dart` (to `runApp`). **Not read:** `private_store.dart`, `private_import.dart`, `private_languages.dart`, `reviewing.dart`, `placement.dart`, `placement_bank.dart`, `asr_pack_downloader.dart`, `ota_installer.dart`, `home_widget_service.dart`, `media_image_cache.dart`, `fsrs_tuner.dart`, the web files.

**What held up.** A download is checked by size and SHA-256, parsed as the app reads it, and written beside its place and renamed in; a batch with one bad file is not used. The index is re-read once when a file does not match. A failed database open or a failed log read falls back to memory and Today says progress is not saved. A restore keeps a copy first and records itself. Settings parse with `tryParse` throughout. The reload after a download is coalesced. The memo caches (`memoToday`, `memoCourse`, `keptFor`) are stamped with the language's progress version, the settings version, the structure version, the unit version and a 30-second clock, which covers what they read. These are not findings.

---

## APP-LAYER-001: a failed write of a review is never shown to the learner

- **Severity:** Medium (rare, but the loss is the one kind that cannot be repaired). **Confidence:** High.
- **Evidence.** `lib/app/database_progress.dart:466`: every write is queued, and a failure is kept and reported to the log only:
  ```dart
  onError: (Object error, StackTrace stack) {
    _writeError ??= error;
    FlutterError.reportError(...
  ```
  `_writeError` is read only by `flush()` (line 653), and nothing in `lib/app` or `lib/features` calls `progress.flush()`. `persists` (line 274) is `!_readFailed`, so Today's "progress is not saved" notice (`today_page.dart:156`, `progressIsSaved`) covers a failed read but not a failed write.
- **How it fails.** The phone's storage fills up, or SQLite returns an I/O error. The learner answers; memory records it, the insert into `reviews` fails, the next ones fail too. The session, Today's numbers and the streak all look right until the app restarts, when every answer since the first failure is gone.
- **User impact.** Silent loss of reviews, the only data that cannot be rebuilt (AGENTS.md rule 9).
- **Suggested fix.** In `DatabaseProgress`: make `persists` false once `_writeError` is set (`bool get persists => !_readFailed && _writeError == null;`) and call `notifyListeners()` when it first is, so the existing notice shows. Keep the failed write's event in memory and retry the queue's failed writes once on the next successful one (optional, second step). Add one line to the app log with the review count not saved.
- **Test idea.** "When a review cannot be saved, Today says progress is not being saved": a `DatabaseProgress` over a database whose `reviews` insert throws; record once; `persists` is false and a listener was told.
- **Risk.** `progressIsSaved` gates other things (the onboarding tour lists `Feature.persistence`); check each reader still makes sense for "was saving, now is not".
- **Effort:** S. **Agent:** Sonnet. **Depends on:** none.

## APP-LAYER-002: a backup with its log missing restores as an empty log

- **Severity:** Medium. **Confidence:** High.
- **Evidence.** `lib/core/backup/app_backup.dart:294`:
  ```dart
  final logBytes = files['log.jsonl'];
  if (logBytes == null) {
    log = LogJsonl.encode(const <LoggedReview>[], const <LeechAction>[]);
  ```
  and `settings.json`, `reviewer.json`, `downloads.json` are read with `_object(files, part)`, which returns an empty map for a missing part. The manifest written by `encode()` lists `'parts'` and `'reviews': reviews.length`, but `decode()` never compares them with what the zip holds. `Backups.restore` then calls `progress.replaceAll(backup.reviews, ...)` with nothing.
- **How it fails.** A backup file that lost a part (unzipped and zipped again by hand, which the format page allows; a sync tool that dropped an entry; a partial copy that still has a valid end record). The list of backups shows the manifest's review count (`backup_section.dart:430`, `backup.info.reviews`); the restore question shows the parsed count (`:237`, `backup.reviews.length`, here 0), which is the learner's one chance to notice before the restore writes zero reviews and default settings. The copy kept first (`BackupKind.restore`) is the only way back, and the learner has to know to use it.
- **Suggested fix.** In `AppBackup.decode`: when the manifest has a `parts` list, every name in it must be in the zip, else `FormatException('not a whole backup: <name> is missing')`; and when the manifest's `reviews` is an `int`, it must equal `backup.reviews.length`, else the same exception. A backup with no `parts` key (if any older version wrote none) keeps today's tolerant reading.
- **Test idea.** "A backup file that lost its log is refused, and nothing changes": encode a backup with two reviews, drop `log.jsonl` from the zip, `decode` throws `FormatException`.
- **Risk.** A backup whose manifest count differs for a benign reason (a line the reader skips). `encode()` counts `reviews.length` from the same parser, so they agree by construction; confirm with the existing round-trip test.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** none.

## APP-LAYER-003: decks the learner added by file or link are not in a backup

- **Severity:** Medium (needs an owner decision: it may be intended). **Confidence:** High that they are left out; Medium that it matters, because the wiki says a backup "does not hold the app's deck files" and does not mention added decks.
- **Evidence.** `AppBackup` carries `log`, `settings`, `downloads` (language codes) and `privatePackages` (`app_backup.dart:176` to 200). The decks kept by `FileDeckStore` under `added/` (`lib/app/added_decks.dart:22`, ADR-0020; the Import page is still routed, `routes.dart:203`) are in none of them. Private packages are carried with the reason "they exist nowhere else" (`backups.dart:132`); the same is true of a deck added from a file.
- **User impact.** After a restore on a new phone, or a reinstall, the learner's added decks are gone. Their reviews are in the log, by card id, but no deck holds the cards, so they are never asked again and count for nothing.
- **Suggested fix.** Carry them as private packages are: a part `added-decks.json` listing each deck id, and one file per deck under `added-decks/`; on restore, `deckCatalog.added.save(id, text)` for each that passes `checkAddedDeck`, skipping and naming the ones that do not. Backup format version stays 1 (an unknown part is ignored by older apps, as `decode` documents). Update `wiki/Backup-Format.md` and `Backup-and-Restore.md`.
- **Test idea.** "A deck the learner added comes back with a restore."
- **Risk.** Size: an added deck is at most 2 MB (the link fetcher's cap); a learner with many makes larger backups. Acceptable.
- **Effort:** M. **Agent:** Sonnet. **Depends on:** owner question Q3.

## APP-LAYER-004: reading the list of backups unpacks every backup whole, several times, on the UI isolate

- **Severity:** Low today, Medium for a long-time learner. **Confidence:** High.
- **Evidence.** `BackupInfo.peek` (`app_backup.dart:72`) is `AppBackup._manifestOf(ZipFiles.decode(bytes)).info`: it copies every entry out of the zip and computes each entry's CRC-32 in Dart to read one small JSON. `FileBackupStore.list()` (`backup_store.dart:44`) calls it for every kept backup after `readAsBytes()`. `Backups.keep` calls `_store.add` (encode, write, read back, peek) and then `_prune`, which calls `list()` twice. So one kept backup costs one encode and up to eleven whole decodes; `Backups.load()` (opening Your data) costs five. Backups are stored, not deflated, and a review line is about 150 bytes: 50,000 reviews make a 7 MB backup, so `keep` reads and checksums about 80 MB on the UI isolate. `keep` runs when an app update starts to download, before a restore and before deleting a language's data.
- **User impact.** A freeze of a second or more at those moments for learners with large logs, growing with the log.
- **Suggested fix.** Add `ZipFiles.readEntry(bytes, name)` that walks the central directory and unpacks one entry, and use it in `BackupInfo.peek`. In `FileBackupStore.add`, build the `BackupInfo` from the `AppBackup` in hand instead of reading the file back. In `Backups._prune`, list once and remove the deleted ones from that list. Later: run `encode` in `Isolate.run`.
- **Test idea.** "The list of backups shows each one's date and review count" already exists in spirit; add "a damaged entry other than the manifest does not hide a backup from the list" only if that behaviour is wanted (today a damaged log hides the backup; decide and say so).
- **Risk.** `peek` no longer verifies the whole file, so a backup with a damaged log is listed and fails only when restored. The restore reads and checks the whole file before changing anything, so this is safe; the list could mark it later.
- **Effort:** M. **Agent:** Sonnet.

## APP-LAYER-005: a backup cut short leaves a `.part` file that nothing removes, and a kept update installs without a fresh backup

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `FileBackupStore.add` writes `<name>.part` and renames it (`backup_store.dart:79`). `main.dart:291` puts the store in `files/backups`. The junk cleanup's areas are `ota_update`, `downloaded` and the cache folder (`main.dart:323`); `JunkPolicy` says it never names "the backups in `backups/`". So a `.part` left by the app being killed during the write stays for good. The likeliest moment is the update backup, which `UpdateChecker._install` starts unawaited beside the APK download (`update_checker.dart`, "At the same moment as the download, in parallel with it"), just before the installer replaces the app.
  Separately, `_installDownloaded` (the path for a download kept from an earlier try) calls no `_backUp`: the update backup is then the one made when the download first started, which can be days old.
- **Suggested fix.** In `FileBackupStore.list()`, delete any `*.part` older than a day (it is the store's own temporary name). In `UpdateChecker._installDownloaded`, call `_backup(backUp, version)` as `_install` does.
- **Test idea.** "Installing a kept download keeps a backup first"; "a half-written backup is cleared and never listed".
- **Effort:** S. **Agent:** Haiku for the `.part` clean-up (fully specified), Sonnet for the updater line and its test.

## APP-LAYER-006: removing a language, or a font, writes the file list outside the write lock

- **Severity:** Medium. **Confidence:** Medium (the interleaving is reasoned from the code, not reproduced).
- **Evidence.** `DeckDownloads._writing` (`deck_downloads.dart`, "One write to the phone's files at a time, whichever language asks") guards `putAll` and `putFonts`. But `remove(language)` runs under that language's own `_job` only:
  ```dart
  await _job(language, () async {
    await files.removeLanguage(language);
    _onPhone = await files.manifest();
  ```
  and `removeFont` and `_removeUnusedFonts` call `files.removeFonts` unguarded. In `FileDownloadedDecks` both `putAll` and `removeLanguage` do "copy the manifest, change files, save the copy" (`downloaded_decks.dart`, `final known = await manifest(); ... await _save(known);`), and `writeNote` writes one fixed temporary name, `files.json.part`.
- **How it fails.** Language Y is downloading (many `putAll` calls of ten decks each) while the learner removes language X on Languages I'm learning. If `putAll` took its copy of the manifest before `removeLanguage` saved, `putAll`'s later save writes X's entries back: `_onPhone` lists files that are no longer on disk, X shows as on the phone (`languagesOnPhone`, `stateOf`), and its unit load finds no files, until the next launch rebuilds the manifest from the disk. The other order loses Y's just-written entries (they are fetched again, harmless). And two `writeNote` calls that overlap can make the second `rename` throw (the first already moved `files.json.part`), which `_keepChecked` reports as `DeckDownloadFailure.storage`: "the phone may be full".
- **Suggested fix.** Run the bodies of `remove`, `removeFont` and `_removeUnusedFonts` inside `_writing(...)`, as `removeHidden` already does. In `FileDownloadedDecks.writeNote`, use a temporary name that is unique per call (`'$name.$counter.part'`), and keep `clean()` deleting anything ending `.part`.
- **Test idea.** "Removing one language while another downloads leaves both as the learner asked": a `DownloadedDecks` fake whose `putAll` waits on a completer; start a download of Y, call `remove(X)`, let both finish; `languagesOnPhone` has Y and not X, and Y's files are all listed.
- **Risk.** A removal now waits for a batch in flight (under a second); fine.
- **Effort:** S. **Agent:** Sonnet.

## APP-LAYER-007: achievements copy the whole review log to an isolate each time progress changes

- **Severity:** Low (performance). **Confidence:** High for the code; the cost on a device is not measured.
- **Evidence.** `lib/app/achievements_holder.dart:258`: `log: <ReviewEvent>[...progress.log.answered]`, sent with `Isolate.run(() => computeAchievements(job))`. The key (`_keyOf`) includes `progress.version`, so every answer makes the next `of(language)` start a new job, and sending a message copies the object graph on the sending isolate: every `ReviewEvent` with its `FsrsState` before and after. On failure the fallback computes on the UI isolate (`achievementsInIsolate`'s `catch`).
- **User impact.** After each session, a pause proportional to the log on the UI isolate (tens of milliseconds at 10,000 reviews, more later), and a full replay of the log in the worker.
- **Suggested fix.** Send what the rules need, not the events: for each answered event `(cardId, mode index, script, at, grade, isPlaced, before stability, before lastReviewAt)` in typed lists (`Int64List`, `Float64List`) wrapped in `TransferableTypedData`, or keep a `KnownHistory` in the holder and feed it only the events after the last one it saw (the log is append-only; an import or restore changes `_otherProgressVersion`, which resets it).
- **Test idea.** "A new answer does not replay the whole log": count the events the evaluator is given on the second call.
- **Effort:** M. **Agent:** Sonnet. **Depends on:** APP-CORE-010 and APP-CORE-012 touch the same evaluator; do them first.

## APP-LAYER-008: a setting whose write fails is never written again

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `lib/app/stored_settings.dart:46`: `_saved = now;` is set before the queued `put` runs, and the `catchError` only reports. A failed `put` (disk full) leaves `_saved` saying the value is stored, so the next `_save` sees no difference and never retries. `_snapshot` also rebuilds the whole stored map (`settings.toStored()`, every setting JSON-encoded) on every settings notification.
- **Suggested fix.** In the `catchError`, remove the failed keys from `_saved` so the next change writes them again. Leave the full snapshot (measure before optimising).
- **Test idea.** "A setting that could not be saved is saved with the next change."
- **Effort:** S. **Agent:** Haiku (fully specified) or Sonnet.

## APP-LAYER-009: a backup can be kept while progress is in memory only

- **Severity:** Low. **Confidence:** High.
- **Evidence.** When the database cannot be opened, `openProfileStorage` returns `MemoryProgress()` and default settings (`profile_storage.dart:66`). `Backups.keep` and `backUpNow` do not look at `progress.persists`: an update that starts to download, or "Back up now", writes a backup of an empty log, and `_prune` keeps the five newest of any kind. Five such backups would push every real one out.
- **Suggested fix.** In `Backups.keep`, when `!progress.persists` (and, after APP-LAYER-001, when a write has failed), keep nothing and log why; in `backUpNow`, tell the learner. `_prune` should never delete the newest backup whose review count is greater than zero in favour of ones with zero.
- **Test idea.** "With progress not saved, no backup replaces a real one."
- **Effort:** S. **Agent:** Sonnet.

## APP-LAYER-010: after a first-time rebuild of the file list, every deck file is hashed on the UI isolate

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `FileDownloadedDecks.manifest()` (`downloaded_decks.dart:124`): when `files.json` cannot be read ("A manifest that cannot be read is rebuilt from the files below"), each file on disk is read with `readAsBytes()` and hashed with `sha256Hex(bytes)` in place. `decks-live` is 85.6 MB in 7,174 files (ADR-0062). The manifest is parsed with the strict `DeckIndex.parse` (see APP-CORE-004), so one entry an app update no longer accepts triggers the rebuild.
- **Suggested fix.** Hash with the `hasher` the downloads already have (`sha256InIsolate`), in chunks with a yield between files; or mark such files "unknown" and let the next index check fetch only those whose size differs.
- **Test idea.** None new (behaviour is unchanged); the startup log's `downloads: manifest` span is the measure.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** APP-CORE-004 makes the trigger rarer.

## APP-LAYER-011: a download in groups removes replaced files with its first batch

- **Severity:** Low. **Confidence:** Medium.
- **Evidence.** `_fetchAndKeep` (`deck_downloads.dart`): `var remove = changes.remove;` is passed to `_keep` with the first batch and then emptied. `changes.remove` are files on the phone whose role is now listed under another path. With `groups: true` (the rest of a language, ten decks a write) the file that replaces one may be in a later batch; a failure or a cancel in between leaves that role with no file until the next try.
- **Suggested fix.** Remove a path only in the batch that holds the file of the same role (`IndexFile.role`), or after the last batch.
- **Test idea.** "A download cut short never leaves a deck with neither its old file nor its new one."
- **Effort:** S. **Agent:** Sonnet.

---

## Checked and not a finding

- **Stale caches after #1798 in the app layer.** `memoCourse` and `memoToday` are in-memory and stamped; they cannot outlive the process. The on-disk caches are covered in APP-CORE-005.
- **`removeUnneededDecks` at launch** removes only languages the learner edited and left with no Learn skill, that no profile learns and no review uses; an unreadable entry is kept. It deletes deck files only, never progress.
- **A unit load discarded by `invalidate()`** leaves the language "not loaded", and `_ensureShownLoaded` reads it again on the next notification.
- **The reminder** plans seven days ahead and is planned again on resume, on pause and when its settings change; nothing fires while the app is open.
- **`_courseMemo` and `_derived`** hold one entry per language until asked again; they keep an old unit's objects alive after `drop`, which is memory only.

## Not verified

- The interleaving in APP-LAYER-006 was not reproduced.
- `private_store.dart`, `private_import.dart` and `asr_pack_downloader.dart` write files of their own; whether they leave temporary files, and whether the ASR pack is checked by hash, was not read.
- `home_widget_service.dart` and the Android side of the widget (`tools/brand_android.py` writes it) were not read.
