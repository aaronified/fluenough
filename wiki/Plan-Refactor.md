# Plan: refactor for a leaner and faster app

Source of truth: this wiki page.

Owner's order (2027-01-01): "refactor the code. One agent max at a time." and "The refactor must make the app leaner and faster as well." The refactor must not change what the app does.

This page was written on 2027-01-01 from `main` at `d1d1268e0` and the 0.21.0 release APK. It measured and planned; it changed no app code. Every number below says how it was taken and what it cannot tell.

**Status (2027-01-01).** Batches 1 and 2 are built, in one pull request. In the harness of 2.3 the first drawing of Today went from 6.5 s of long main-thread tasks to 2.8 s, and Today is worked out once instead of three times; the numbers are in 2.5. The release APK leaves out x86_64 (owner decision, section 5): a release build is 128.9 MB instead of 205.7 MB. Batches 3 and 4 are built: a warm load of a language reads its snapshot and no deck file, and uses the snapshot's trees without copying them. In the measurement of 2.6 a warm load of Spanish went from about 0.47 s to about 0.37 s and of Japanese from about 1.6 s to about 1.27 s, with 10 to 20% less memory at its peak. One corner is handled differently from before, and is told in batch 4. The other batches are not started.

## Summary

- **Size.** The APK is 205.7 MB, and 202.8 MB of it (98.6%) is native libraries for three kinds of processor. Nearly half of the file (99.5 MB) is the speech runtime (ONNX Runtime) for the on-device listener, which only Telugu uses today. The app's own code is 20.6 MB per processor kind; decks, dictionaries and speech models are not in the APK at all.
- **A refactor of the Dart code cannot make the APK much smaller.** Unused code is already left out by the compiler. Every large saving is a choice about what is released and for which phones, so they are listed under "Owner decisions", each with its measured gain. Together they could bring the download from 206 MB to about 34 MB.
- **Speed.** The start has already been worked on a great deal (isolates, one language at a time, snapshots). What is left is on the UI thread: the first drawing of Today spends most of its time building practice queues, and inside that, looking up a deck by its id by walking the whole deck list once per card. That one lookup was 30% of the busy time in the measurement here. It is the first batch.
- **Code health.** 234,000 lines of Dart in 825 files. Very little is duplicated (0.4%). The problem is a handful of very large files: `lib/app/app_state.dart` has 6,707 lines and four more have over 2,500.

## 1. Size

### 1.1 What was measured, and how

- The APK attached to release v0.21.0 (`app-release.apk`, 205,728,919 bytes) was downloaded and read as a zip file with a Python script; nothing in it was run. "Download" below is the bytes an entry takes in the APK. "Unpacked" is its size once decompressed.
- **An Android SDK could not be set up here**: the session's network rules refuse `dl.google.com`, where the SDK comes from. So `flutter build apk --analyze-size` was not run. In its place the Dart code was compiled for arm64 with `flutter assemble ... android_aot_bundle_release_android-arm64` and Flutter's code-size option, which needs no Android SDK. Once stripped, the result is 20,644,744 bytes, exactly the size of `lib/arm64-v8a/libapp.so` in the release, so the breakdown in 1.4 is of the same code the release ships.
- Limits: the per-package breakdown is for arm64 only. No phone was used, so "installed size" is worked out from how the APK is packed, not read from a phone.

### 1.2 The APK by part

| Part | Download (bytes) | Share | Why it is there |
|---|---:|---:|---|
| Native libraries, x86_64 | 76,767,016 | 37.3% | `flutter build apk --release` builds one "universal" APK for three kinds of processor (`.github/workflows/release.yml`). x86_64 is emulators and the Chromebooks that have an x86 processor, which can also run ARM libraries by translation. Left out of the release from 2027-01-01 (section 5). |
| Native libraries, arm64-v8a | 68,557,496 | 33.3% | Almost every phone sold in the last several years. |
| Native libraries, armeabi-v7a | 57,461,572 | 27.9% | Older and low-cost 32-bit phones. |
| Java/Kotlin code (dex) | 1,008,181 | 0.5% | The plugins' Android side and ONNX Runtime's Java classes; already shrunk by R8. Unpacked 2,179,300. |
| Android resources | 512,631 | 0.2% | Icons, the home-screen widget's layouts, plugin resources. |
| Pictures (`assets/pictures/`, 86 PNG) | 393,477 | 0.2% | The emoji pictures cards name; looked up by name from deck data. |
| Fonts | 299,228 | 0.1% | Roboto in three weights (272,500), the braille font (6,532), Material icons after tree-shaking (20,196). |
| Licence notices | 121,249 | 0.1% | Flutter's NOTICES file. |
| CHANGELOG.md | 65,267 | 0.0% | Bundled whole for the "What's new" sheet. Unpacked 195,601. |
| Other files (Kotlin metadata, OkHttp's suffix list, commons-codec tables, signatures, data YAML) | about 221,000 | 0.1% | Come with the libraries. |
| The zip's own directory and alignment | 321,424 | 0.2% | Part of any APK. |
| **Total** | **205,728,919** | | |

There are no decks, dictionaries or speech models in the APK: all are downloaded after install (`pubspec.yaml`, "The decks are not bundled").

### 1.3 The native libraries by library

| Library | arm64-v8a | armeabi-v7a | x86_64 | All three | Share of APK | Why |
|---|---:|---:|---:|---:|---:|---|
| `libonnxruntime.so` (+ its JNI part) | 34,300,736 | 24,242,932 | 40,916,520 | 99,460,188 | 48.3% | ONNX Runtime, the full `onnxruntime-android` 1.31.1 library, added by `tools/brand_android.py` for the on-device listener (#1004). Telugu only for now. |
| `libapp.so` | 20,644,744 | 22,807,112 | 20,972,424 | 64,424,280 | 31.3% | All the Dart code, compiled: the app, Flutter's framework, the packages. |
| `libflutter.so` | 11,747,864 | 8,615,900 | 13,051,424 | 33,415,188 | 16.2% | The Flutter engine. Fixed cost of a Flutter app. |
| `libsqlite3.so` | 1,732,360 | 1,713,736 | 1,709,544 | 5,155,640 | 2.5% | SQLite with FTS5, brought by `drift` and `sqlite3` for the database and the Decks search. |
| `libdartjni.so` | 131,792 | 81,892 | 117,104 | 330,788 | 0.2% | Brought by `path_provider_android` through `package:jni`. |

### 1.4 The Dart code (`libapp.so`, arm64, 20.6 MB)

| What | Bytes | Share |
|---|---:|---:|
| The app's own code (`package:fluenough`) | 10,234,326 | 49.7% |
| of which the interface strings in six languages (`lib/l10n`, 3,821 strings each) | 2,758,673 | 13.4% |
| of which `lib/app` | 1,402,533 | 6.8% |
| of which `lib/core/data` (the deck parsers, the database) | 713,958 | 3.5% |
| of which `lib/features/review` | 528,347 | 2.6% |
| of which `lib/core/placement` | 449,185 | 2.2% |
| Flutter's framework (`package:flutter`) | 4,284,021 | 20.8% |
| Not attributed to a package (shared data, stubs) | 3,007,000 | 14.6% |
| Dart's own libraries | 1,700,000 | 8.3% |
| `flutter_localizations` | 391,599 | 1.9% |
| `drift` + `sqlite3` | 222,899 | 1.1% |
| `intl`, `yaml`, and every other package | about 756,000 | 3.7% |

Largest single files of the app in the compiled code: each interface language is 0.45 to 0.51 MB (English 0.38 MB); `app_state.dart` 256 KB; `deck_parser.dart` 191 KB; `review_sheets.dart` 157 KB; `settings.dart` 137 KB.

The debug gallery and the fixture files are already left out of a release by the compiler (606 bytes remain).

### 1.5 Download size and installed size

- **Download: 205.7 MB.** The native libraries are stored in the APK without compression (this is the Android build tools' default, so that a phone can run them straight from the APK). GitHub serves the file as it is.
- **Installed: about 206 MB for the app itself**, on every phone, because the APK is kept whole and the libraries are run from inside it. A phone uses only one of the three processor folders; the other two (115 to 148 MB) sit unused on the phone. On top of that come what Android compiles from the dex (a few MB, not measured) and the learner's data: the decks they download (all languages on the decks repository are about 86 MB) and dictionaries (Finnish alone is 31.8 MB).
- If the libraries were compressed inside the APK they would take 83.7 MB instead of 202.8 MB (measured by compressing each one with deflate level 9): arm64 27.5 MB, armeabi-v7a 26.4 MB, x86_64 29.8 MB.

### 1.6 Two compiler options, measured

The arm64 Dart code was compiled three ways and stripped:

| Build | `libapp.so` arm64 | Change |
|---|---:|---:|
| As released | 20,644,744 | |
| With `--split-debug-info` | 17,564,552 | minus 3.08 MB (14.9%) |
| With `--split-debug-info --obfuscate` | 17,367,944 | minus 3.28 MB (15.9%) |

Limit: measured for arm64 only; the other two are assumed to shrink by about the same share (about 9 MB over the universal APK).

## 2. Speed

### 2.1 What happens before the first frame

Read in `lib/main.dart`. Before `runApp` the app awaits, in this order: the app's files folder, opening the app log, opening the profile database (`openProfileStorage`), the cache folder, and the start of the reminder plugin (`PluginReminderScheduler.start`). Everything else is constructed without waiting. The catalog, the review log's replay, the fonts, the update check and the junk clean-up all run after the first frame, and the deck work runs on worker isolates.

The app already times its own start (`StartupMarks`, written to the app log: `db opened`, `reminder plugin`, `catalog ready`, `first ready frame`, `TodayNumbers.of`, `tab build <name>`). **There is no Android phone here, so none of these were read.** The owner's app log from a cold start holds the real numbers, and batch 2 uses them.

### 2.2 Loading a language's decks

What a start does for the shown language, on a worker isolate (`runLanguageJob` in `lib/app/language_unit_job.dart`, `parseWithSnapshot` in `lib/app/deck_catalog.dart`): it reads every deck file of the language as text, reads the language's snapshot (the files' YAML trees kept as JSON), decodes it, copies each tree into new maps (`treeFromJson`), and runs the parsers over the trees. The file texts are read even when the snapshot already holds every tree, because the trees are looked up by the file's whole text.

Measured with a scratch Dart program that uses only `lib/core` (`loadYamlTree`, `plainTree`, `treeToJson`, `treeFromJson`, `DeckParser`), compiled with `dart compile exe`, on the decks repository's files as of 2026-12-25 (a language's own files plus its English layer), second and third runs:

| Stage | Spanish (479 files, 4.3 MB) | Telugu (417 files, 6.1 MB) | Japanese (720 files, 16.4 MB) |
|---|---:|---:|---:|
| Read the files and decode UTF-8 | 23 to 31 ms | 26 to 43 ms | 88 to 102 ms |
| SHA-256 of every file (only for files the phone has no hash for) | 55 to 65 ms | 84 to 90 ms | about 230 ms |
| YAML to trees (first start after a download or a changed file) | about 590 ms | 550 to 574 ms | 1,680 to 1,742 ms |
| Snapshot: decode the JSON | 73 to 87 ms | 63 to 69 ms | 266 to 285 ms |
| Snapshot: copy the trees (`treeFromJson`) | about 75 ms | 63 to 87 ms | 155 to 196 ms |
| Deck parsers over the kept trees | 159 to 167 ms | 108 to 126 ms | 367 to 427 ms |
| Snapshot size | 3.9 MB | 5.4 MB | 12.7 MB |

So a normal (warm) start costs about 0.35 s for Spanish and 0.9 to 1.0 s for Japanese on this machine, of which about a third (reading the texts and copying the trees) does nothing the parsers need.

Limits: a desktop x86 processor with the files already in the operating system's cache; a mid-range phone is perhaps three to five times slower and reads from flash. The parser line leaves out the non-deck files (path, facts, situations and so on: 126 of Telugu's files, 289 of Japanese's), merging cores with layers, and building the summary, so the real job is longer than the table's sum. The ratios between stages are the useful part.

### 2.3 The UI thread: first Today and the first visit to each tab

Method: the whole app shell, drawn by a scratch entry point on the gallery's fixture state (`AppState.test`, seeded history, five languages of the decks repository loaded whole), built with `flutter build web --release`, in headless Chromium at 360x780. Main-thread tasks over 50 ms were collected with the browser's long-task observer, and the app's own `VisibleListenableBuilder.onSlowBuild` reported tab builds of 100 ms or more.

| Step | Main-thread tasks over 50 ms | Tab builds of 100 ms or more |
|---|---|---|
| Show the shell (Today) for the first time | 151, 2610, 2648, 779, 122, 737 ms (7.0 s in all) | Today three times: 870, 513, 702 ms |
| Decks, first visit | 393, 159, 64 ms | Decks once: 195 ms |
| Words, first visit | 63 ms | none |
| Progress, first visit | 70, 70, 52, 51 ms | none |
| Settings, first visit | 138, 52 ms | none |
| Any tab, second visit | none over 65 ms | none |
| Open the first unit from Decks | 111, 129, 95, 62 ms | none |

Where the first Today's time goes: a CPU profile of the same step in a `--profile` web build (names kept), 9.2 s busy:

| Function | Time | Note |
|---|---:|---|
| `SessionQueue.build` (through `AppState.buildSession`) | 4.68 s, with what it calls | Today's queue, one queue per language for the language bar's dots, the script queue. |
| `Catalog.byId` | 2.75 s, its own time | A loop over every deck, then every hidden deck, comparing ids (`lib/app/deck_catalog.dart:633`). Called once per card through `deckOf`, `siblingsOf`, `placedReviewOf` and `isTyped`. |
| `LanguageWork.languageHasWork` | 2.76 s, with what it calls | The language bar's dot; builds a session per language. |
| `TodayNumbers.of` | 2.51 s, with what it calls | Today's numbers. |
| `placedReviewOf` | 1.78 s, with what it calls | Mostly `byId`. |
| `Card.modesIn` with `siblingsOf` | 1.33 s, with what it calls | Mostly `byId`. |
| `ProgressHours.of` / `courseHours` | 1.16 s, with what it calls | |
| `untaughtCards` | 0.45 s, with what it calls | |

(The "with what it calls" figures overlap: `byId` is inside most of them.)

Two things stand out:

1. **Finding a deck by id is a walk of the whole list, done for every card.** It is 30% of the busy time here.
2. **Today was worked out three times in a row.** Today's memo (`memoToday`) and the per-language kept values are dropped whenever `AppState` notifies for a reason not marked as "changes no queue" (`_structureChanged` raises `_structureVersion` on every such notification), and `memoToday` keeps nothing while another language's value is still waiting for an idle slot. During a start there are several such notifications.

Limits, which matter: this is JavaScript in a desktop browser, not compiled ARM code on a phone; the fixture has five languages loaded at once, where the app loads one, so the deck list walked by `byId` is several times longer than on a phone; the history is seeded, not a real log. The absolute times do not carry over. The ranking does, and it agrees with what the code's own comments record from device logs: Today's numbers took 300 to 450 ms on a phone (0.13.1), and the Decks tab 2.5 to 4 s before its memo (0.13.2).

The Decks tab in the same profile was 2.1 s busy, nearly all of it drawing (browser work), with no app function over 120 ms.

Point 2 above was a reading of the code, and the counts batch 2 added showed it to be wrong for this harness: see 2.5.

### 2.4 Other things read in the code

- **Lists.** 72 `ListView(children: ...)` and 73 `SingleChildScrollView` against 10 lazy builders. A `ListView` with children still builds its rows lazily, so most are fine. Today is one `SingleChildScrollView`: everything below the fold (streak, situations, culture) is built and laid out for the first frame. Not measured apart from the whole.
- **Synchronous file reads** are in five files (`disk_deck_files.dart`, `downloaded_decks.dart`, `repository_decks.dart`, `file_snapshot_store.dart`, `card_media.dart`); the deck ones run on the worker isolates. No finding.
- **One notifier for the whole app.** 137 files subscribe to `AppState` with `AppScope.of(context)` (198 places). Hidden tabs already sleep (`VisibleListenableBuilder`). The cost is less the rebuilds than the dropped memos in point 2 above.
- The audit of 2026-12 already lists smaller costs (backups unpacked whole to list them, the review log copied to an isolate after each answer, the download tallies walking every file; [Audit-App-Cross-Cutting](Audit-App-Cross-Cutting)). They are bug-audit items and are not repeated as batches here.

### 2.5 After batches 1 and 2 (2027-01-01)

Measured the same way as 2.3 (the same scratch entry point, fixture state and five languages, `flutter build web --release`, headless Chromium at 360x780, the same script), on the same machine on the same day. "Before" was measured again rather than copied from 2.3, so that the three columns come from one session; each figure is the two runs' range.

| Step | Before | After batch 1 | After batches 1 and 2 |
|---|---|---|---|
| Show the shell (Today) for the first time: main-thread tasks over 50 ms, in all | 6.47 to 6.54 s (six tasks, the longest 2.42 to 2.46 s) | 4.08 to 4.21 s (six tasks, the longest 1.79 to 1.81 s) | 2.79 s (five tasks, the longest 1.87 to 1.90 s) |
| Today builds of 100 ms or more in that step | three: 771 to 784, 480 to 487, 666 to 681 ms | three: 572 to 578, 314 to 319, 422 to 438 ms | one: 571 to 601 ms |
| Session queues built in that step | not counted | 42 | 14 |
| Times Today's numbers were worked out in that step | not counted | 3 (first, then a settings notification twice) | 1 |
| Decks, first visit: tasks over 50 ms, in all | 490 to 492 ms | 426 to 449 ms | 459 to 485 ms |
| Open the first unit from Decks: tasks over 50 ms, in all | not measured again | 342 to 378 ms | 403 to 406 ms |

The CPU profile of the first Today (`--profile` web build, as in 2.3) went from 9.2 s busy to 4.1 s busy. `Catalog.byId` went from 2.75 s of its own time to 2 ms (the making of its map, once). `SessionQueue.build` with what it calls went from 4.68 s to 0.88 s, `LanguageWork.languageHasWork` from 2.76 s to 0.40 s, `TodayNumbers.of` from 2.51 s to 0.73 s, `placedReviewOf` from 1.78 s to 0.11 s.

What made Today work its numbers out three times, as the new counts tell it (`today why=first x1; settings x2`, `dropped why=settings x10`): not a notification of `AppState`, but three of the settings, each of which raised the settings' version and so dropped every kept queue. All three are records the app writes for itself just after the first frame: the version whose "What's new" was seen, the fact shown today, and the badges earned. On a phone the fact is written on the first start of each day, the badges when one is newly earned, and the update check's time once a day a few seconds in.

The screens did not change: Today (three scroll pages), the five tabs and the first unit's page were captured from the "before" and the "after" builds and the nine PNG files are the same byte for byte.

Limits: as in 2.3 (a desktop browser, five languages loaded at once, seeded history). The fixture's profile has earned badges and a fact that were never recorded, so it writes all three records at the first start; a phone's ordinary start writes fewer. The phone's own numbers are the two new log lines (batch 2).

### 2.6 After batches 3 and 4 (2027-01-01)

Measured as 2.2 was: a scratch Dart program over `lib/core` only, compiled with `dart compile exe`, on the same files (the decks repository's Spanish, Telugu and Japanese with their English layers; the file counts and bytes are those of 2.2), on the same machine. It differs from 2.2's program in one way: it reads the snapshot with the app's own reader (`CatalogSnapshot.tryDecode`), so "decode the snapshot" is one figure where 2.2 had two (decode the JSON, copy the trees). "Before" is `main` as it was before this batch, measured again in the same session; each figure is the range of runs three to seven of one process.

| Stage | Spanish (479 files) | Telugu (417 files) | Japanese (720 files) |
|---|---:|---:|---:|
| Decode the snapshot, before | 144 to 161 ms | 140 to 160 ms | 343 to 465 ms |
| Decode the snapshot, after batch 3 | 84 to 107 ms | 84 to 87 ms | 233 to 265 ms |
| Deck parsers over the kept trees, before | 175 to 203 ms | 122 to 151 ms | 390 to 423 ms |
| Deck parsers over the kept trees, after batch 3 | 173 to 199 ms | 134 to 148 ms | 390 to 426 ms |
| Write the snapshot's text again (only when a file changed), before | 100 to 118 ms | 97 to 133 ms | 330 to 409 ms |
| Write the snapshot's text again, after batch 3 | 45 to 64 ms | 49 to 51 ms | 136 to 156 ms |

So the copy is gone (about 60 ms for Spanish and Telugu, about 180 ms for Japanese), the parsers read the decoded JSON at the speed they read the copy, and a snapshot that has to be written again is made in under half the time, because a tree that was kept is no longer copied on its way out either.

Batch 4 takes the read stage away. The same program, same runs:

| Stage | Spanish (479 files) | Telugu (417 files) | Japanese (720 files) |
|---|---:|---:|---:|
| Read the files and decode UTF-8 (before batch 4) | 15 to 21 ms | 28 to 42 ms | 74 to 111 ms |
| Ask the disk whether each file is there, and its size (after batch 4) | 2.8 to 3.1 ms | 2.5 to 2.7 ms | 4.3 to 4.8 ms |

**The whole language job, end to end.** Section 6 said this could not be timed, because the job imports Flutter. It was timed here with a scratch stand-in for the four Flutter libraries its files import (a few empty classes: nothing of Flutter runs in the job), compiled with `dart compile exe`. The program runs the app's own `runLanguageJob` over a language's files where they are on disk (every file of the language, all its explaining languages included, and the shared files, so more files than the table above), with the real SHA-256 and size of each as the downloads' manifest would hold them. Each figure is one warm load in a process of its own, which reads the snapshot's file, runs the job and works out the language's summary; three runs each.

| One warm load | Spanish (482 files) | Telugu (760 files) | Japanese (723 files) |
|---|---:|---:|---:|
| Before | 459 to 489 ms | 1,032 to 1,056 ms | 1,550 to 1,627 ms |
| After batch 3 | 375 to 395 ms | 892 to 926 ms | 1,280 to 1,367 ms |
| After batches 3 and 4 | 363 to 380 ms | 833 to 871 ms | 1,252 to 1,282 ms |
| Deck files read, before and after batch 3 | 482 | 760 | 723 |
| Deck files read, after batch 4 | 1 | 1 | 2 |
| Peak memory of the process, before | 111 to 113 MB | 152 to 153 MB | 238 to 250 MB |
| Peak memory, after batch 3 | 94 to 95 MB | 154 to 155 MB | 245 to 247 MB |
| Peak memory, after batches 3 and 4 | 87 MB | 136 to 137 MB | 216 to 217 MB |

The one or two files still read are the language's files that do not parse (a phonetics file of Spanish, for one): a broken file is never kept in a snapshot, so it is read every time, as before.

So a warm load is 18 to 22% shorter than it was, and nearly all of that is batch 3. Batch 4's part is small here because the files were in the operating system's cache, where reading 16 MB takes a tenth of a second; what it saves on a phone, where the files come from flash, is not measured. Its clearer gain here is memory: the text of every file is no longer held while the language is parsed.

Limits: a desktop processor with the files in the operating system's cache; no phone. The stage tables time the deck parsers only, as 2.2 did. Peak memory is the whole process, the Dart runtime included, in a process that does one load and ends; the worker on a phone shares its process with the app.

## 3. Code health

Measured with scratch scripts over `lib/` (825 Dart files; 234,154 lines outside `lib/l10n`).

**Files too large to work in** (lines):

| File | Lines | After batches 7 and 8 |
|---|---:|---:|
| `lib/app/app_state.dart` | 6,707 | 3,197 |
| `lib/core/data/deck_parser.dart` | 3,526 | 637 |
| `lib/features/review/review_sheets.dart` | 3,500 | 1,708 |
| `lib/app/settings.dart` | 3,017 | 2,702 |
| `lib/app/deck_downloads.dart` | 2,638 | 1,511 |
| `lib/features/drill/drill_session.dart` | 2,377 | 1,201 |
| `lib/app/deck_catalog.dart` | 2,304 | 1,457 |
| `lib/core/placement/item_generators.dart` | 2,075 | not in a batch |

Another 18 files have 1,000 to 1,700 lines. `tools/brand_android.py` (over 1,600 lines) holds the app's Kotlin as Python strings.

**Duplicated code.** 608 of 136,973 code lines (0.4%) sit in a block of 14 or more lines that appears twice. The pairs: `choice_drill.dart` and `picture_choice_drill.dart` (34 lines), `review_page.dart` and `offensive_review_page.dart` (28), `choice_tile.dart` and `picture_tile.dart` (21), `braille_keyboard.dart` and `ipa_keyboard.dart` (17), `card_fields.dart` and `card_notes.dart` (16), `sections.dart` and `sentence_bank.dart` (16). Duplication is not this code's problem. Batch 9 merged the six pairs (2027-01-01).

**Dead code and unused files.**

- Four files in `lib/` are reached from neither entry point (`main.dart`, `main_web.dart`): `lib/features/profiles/spoken_languages_picker.dart` (158 lines, used by nothing, tests included), and three used only by tests or tools: `lib/core/data/placement_course.dart` (267), `lib/core/placement/profile_fitting.dart` (190), `lib/core/scheduling/wrong_one.dart` (107).
- About 35 public functions are named once in `lib/` and nowhere in `test/` (a rough text scan; a dozen more hits were framework overrides). Another 61 are used by tests only. Each needs the analyzer's confirmation before it goes.
- 106 of the 3,821 interface strings are used by no code (`commonKeep`, `decksSearchHint`, `settingsSoundOn`, the old `known*` and `spoken*` sets, and others), in all six languages.
- `light.png` and `dark.png` at the repository's root (220 KB each) are tracked and named by nothing.
- The whole-catalog loading path is still in the code beside the per-language one (`CatalogMode.whole`, `kLazyCatalogDefault`, the hidden `catalogMode` setting). [Plan-Lazy-Language-Loading](Plan-Lazy-Language-Loading) calls its removal P-D. See "Owner decisions".

Batch 6 removed the first file, 50 of the functions, 87 of the strings and the two pictures (2027-01-01); what it kept and why is under Batch 6.

None of this is in the APK: the compiler already leaves unused code out. Removing it makes the source leaner, not the download.

**Unused dependencies and assets.** None found. Every package in `pubspec.yaml` is imported by the app, and every bundled asset is read (the pictures by a name built from deck data). `pubspec.lock` is not committed, so a release resolves its packages afresh (already recorded as APP-CROSS-003).

`lib/core` imports Flutter in five files, all in the folders AGENTS.md rule 3 exempts (`tts`, `speech`, `haptics/system_haptic_engine.dart`). No finding.

## 4. The batches

Each batch is one pull request that one agent can finish. One agent works at a time (owner, 2027-01-01). Each keeps the app's behaviour; CI's `flutter analyze` and the full `flutter test` must be green, with one review, as for any code change. A batch adds a CHANGELOG line only where a learner can feel it (the speed batches), following the changelog skill. Card ids, deck files, `decks/`, the index and the download protocol are not touched by any batch.

Order: best gain for least risk first.

To save CI runs and reviews, the batches go in four pull requests: 1 and 2 (Today), 3 and 4 (loading), 6 and 9 (unused and repeated code), 7 and 8 (the large files). Batches 5 and 10 wait for the app log from a phone.

### Batch 1. Find a deck by its id through an index

- **Goal.** Remove the largest single cost measured on the UI thread.
- **Changes.** `Catalog.byId` in `lib/app/deck_catalog.dart` answers from a map from id to entry, built once per `Catalog` the first time it is asked (decks first, then hidden decks, the first entry of an id winning, exactly as the loop answers today). Nothing else changes.
- **Expected gain.** `byId` was 2.75 s of 9.2 s (30%) of the first Today in the web profile of 2.3. On a phone the list is one language's decks, so the share will be smaller; the log marks of batch 2 will say.
- **Risk.** Low. A `Catalog` is not changed after it is built; the one thing to keep is which entry wins when an id appears twice.
- **How behaviour is shown unchanged.** The existing suite reads decks through `byId` everywhere (`session_cache_test`, `lesson_and_review_today_test`, `lazy_catalog_test`, `catalog_set_test`, `deck_format_catalog_test`). Add one test: for a catalog with hidden decks and a repeated id, the indexed answer equals the old loop's for every id and for an unknown id.
- **Done (2027-01-01).** As planned. `Catalog` copies its two lists into fixed lists when it is made, so the map cannot go stale. Test: `test/catalog_by_id_test.dart`. Measured in 2.5: the first Today's long tasks fell from about 6.5 s to about 4.1 s.

### Batch 2. Work Today out once at the start, and log how often it is worked out

- **Goal.** Stop Today's numbers, the language bar's dots and their session queues from being rebuilt by notifications that change no queue.
- **Changes.** First add counts to the start marks the app already writes to its log: how many session queues were built, and how many times `memoToday` and the per-language kept values were dropped, before the first ready frame and in the first ten seconds, each with the reason. Then, guided by those counts, mark the start-time notifications that change no queue (fonts loaded, voices checked, the download index read, the tab logged) as such (`_keepStructure`), and let `memoToday` keep its value when the only thing pending is another language's idle-slot value.
- **Expected gain.** In the harness Today was built three times (870, 513 and 702 ms); the aim is once. The phone's own numbers come from the new log lines.
- **Risk.** Medium. A value kept too long would show a stale count. Every case kept must be one where no queue can differ.
- **How behaviour is shown unchanged.** `session_cache_test`, `today_tiles_test`, `today_summary_test`, `today_backlog_test`, `language_bar_dot_test`, `shell_language_bar_test`, `startup_marks_test`, `startup_stalls_test`. Add a test in the style of `courseMemoComputed`: after each kind of notification now kept, the session built again equals the kept one; and after an answer, a settings change and a deck change the value is rebuilt.
- **Done (2027-01-01), and it differs from the plan above where the counts said so.**
  - *The counts.* `QueueCounts` (`lib/app/queue_counts.dart`) counts the session queues built, the times Today's numbers were worked out and the times a language's kept values were dropped, each by what had changed in its stamp (`answer`, `progress`, `settings`, `structure`, `clock`, `unit`, and for Today also `on view`, `voices`, `pace`, `language`, `status`, or `idle value pending`), and the structural notifications by their cause (`catalog loaded`, `decks reloaded`, `voices`, `profile` and so on). `main.dart` writes them to the app log twice: `Startup: queues, first ready frame: ...` and, ten seconds later, `Startup: queues, ten seconds on: ...`.
  - *What was kept.* The start-time notifications of `AppState` the plan named were already kept (`_notifyKeepingStructure`: voices that answer as before, a unit read, the day, the shown language) or are not notifications of `AppState` at all (the fonts, the download index and the tab each have a notifier of their own, or none). What the counts showed instead is in 2.5: the settings' own records. So `SettingsNotifier` now says when a notification is of one of six records the app writes for itself (`notifyingOwnRecord`): the day a fact was shown, the badges earned, the update check's time, the newest release it found, the update downloaded, and the version whose news was seen. `AppState` does not raise the settings' version for those. Each was checked by reading every place that reads it: the fact record is read by `todaysFacts` alone, the badges by the achievements' own jobs, the update records by the update checker, its banner and its Settings section, the version by the "What's new" prompt. None is read by a queue, a count, the path or Today's numbers. Every listener is still told and the store still saves them; a setting that a listener changes while a record is being told is told as a setting.
  - *What was left alone.* `memoToday` still keeps nothing while a value waits for an idle slot. The only values that wait are the day plans of the fifth and later languages, which Today's numbers themselves hold (each language's ring), so a kept value would show a stale ring. It did not happen in the harness (`idle value pending` was never counted), and on a phone one language is loaded at a time. Any other setting, and every structural notification, drops what is kept as before.
  - *Tests.* `test/own_record_settings_test.dart`: for each of the six records, the queues, the language dots and Today's numbers are the very same values after it is written, and equal to what a fresh state that starts with the record works out; an answer, a learner's setting, a deck change, and a setting changed inside a record's notification all work them out again. `test/startup_marks_test.dart`: the counts and their log line.
  - *Measured* in 2.5: Today is built once instead of three times, and the first Today's long tasks fell from about 4.1 s (after batch 1) to 2.8 s.

### Batch 3. Use the snapshot's trees without copying them

- **Goal.** A shorter warm load of a language.
- **Changes.** In `lib/core/data/yaml_tree.dart`, the nodes made from a kept tree read the decoded JSON directly; only a map stored as `~pairs` (number keys) is converted. `treeFromJson`'s full copy goes.
- **Expected gain.** 75 ms of about 350 ms for Spanish and 155 to 196 ms of about 950 ms for Japanese on the desktop (about 20% of the warm load), and less memory in the worker.
- **Risk.** Low to medium. The parsers must see the same values and types as before.
- **How behaviour is shown unchanged.** `yaml_tree_test`, `catalog_snapshot_test`, `catalog_isolate_test`, `language_unit_test`. Add a test that parses every file of the sample deck pack from YAML and from a snapshot round trip and compares the resulting catalogs.
- **Done (2027-01-01).**
  - *What was built.* A snapshot's trees are used as `jsonDecode` gives them back. `CatalogSnapshot.tryDecode` no longer copies them, the nodes the parsers read (`lib/core/data/yaml_tree.dart`) read the decoded JSON where it is, and a map kept as `~pairs` is made into a map when a parser first reaches it. `SnapshotFile.tree` now holds a tree as JSON holds it, so a snapshot that is written again does not copy the kept trees a second time. The snapshot's layout and its `format` number are unchanged: a snapshot already on a phone is read as it is, and an older app reads one this app wrote.
  - *One thing moved, and how it is kept safe.* The copy used to check every `~pairs` map while the snapshot was decoded, and a snapshot with a bad one was no snapshot at all. That check now happens when the map is reached. A bad one throws, and the scope the parsers run in remembers it (`YamlTreeScope.damaged`) whatever the parser makes of the error; the files are then all read from their YAML, as for any failed read of kept trees, and the snapshot is written again even though it lists the same files, so that the bad one does not stay. Nothing but a damaged snapshot file has such a map.
  - *How it was checked here* (tests run only in CI). A scratch program read all 27,343 YAML files of the decks repository and the sample deck: for each, the nodes over the decoded JSON answered every question (keys, their types and order, `containsKey` on the map and on its `nodes`, each value and its type) as the nodes over the old copy did and as the YAML's own nodes do, and the deck parsers gave the same deck or the same error from all three; 31 of the files have a map with keys that are not text. A second scratch program ran the app's own language job on Toki Pona, Spanish, Telugu, Japanese and Hindustani: the catalog parsed from YAML, the one from a cold load and the one from a warm load given text that is not YAML were compared field by field by reflection (up to 177 million characters of description for one language) and were the same, as were the summaries.
  - *Tests.* `test/yaml_tree_test.dart` now keeps its tree through JSON, as the app does, and checks number, boolean and null keys, a key spelt `~pairs`, that nothing is copied, and that pairs that are not pairs are told as damage at the root and deeper. `test/snapshot_same_catalog_test.dart`: every file of the sample deck gives the same catalog, and each of its languages the same unit and summary, from YAML and from a snapshot round trip; each kept tree reads as its YAML does; a snapshot decoded and written again is the same text.
  - *Measured* in 2.6: decoding the snapshot takes about 40% less time.

### Batch 4. Do not read a deck file's text when the snapshot already has its tree

- **Goal.** A warm start reads one snapshot file for the language, not the snapshot and every deck file.
- **Changes.** The language job asks the snapshot first, by path and by the hash the phone's manifest already holds, and reads from disk only the files whose tree is missing or whose hash differs. `YamlTreeScope` finds kept trees by path instead of by the file's whole text. A file the learner added, a private package and anything with no known hash are read and hashed as today.
- **Expected gain.** The read stage of 2.2 (23 to 102 ms on a desktop with cached files, more on a phone's flash) and the memory of holding every file's text (16 MB of UTF-8 for Japanese).
- **Risk.** Medium. It changes how the parse functions are handed their input, and the fallback (a broken snapshot entry means read the YAML) must stay.
- **How behaviour is shown unchanged.** `catalog_snapshot_test`, `language_unit_test`, `language_unit_retry_test`, `lazy_catalog_test`, `catalog_isolate_test`. Add tests: a changed file is re-read; a removed file leaves the snapshot; a damaged snapshot falls back to YAML; the catalog from a warm load equals the one from a cold load.
- **Done (2027-01-01), with one difference from before that the reviewer should weigh.**
  - *The plan's reasoning, checked against the code.* It holds. A deck file's text was used for one thing only, in every parser: as the key `loadYamlTree` found the kept tree by (each of the 16 places that hand a file's text to the YAML reader was read, and the catalog's own loop over the files; none looks at the text itself). And which tree is used was never decided by the text: a tree is used when the SHA-256 the snapshot holds for the path is the one the phone holds, which for a downloaded file is the downloads' manifest's, not a hash of the text on disk. So leaving the text unread changes nothing the parsers see.
  - *What was built.* The language job (`runLanguageJob`) reads the snapshot first. `parseWithSnapshot` then leaves a file of the job's disk unread when three things hold: the phone holds a SHA-256 for it, the snapshot has the file's tree under that SHA-256, and the file is still on the disk with the size the manifest holds (one `stat`, no read; `DeckFiles.holds`). Every other file is read as before. The parsers are handed, for a file whose tree is kept, a short text that stands for its path (`keptTreeText`, which begins with a character no YAML file may hold), and `YamlTreeScope` holds the tree under it: so a kept tree is found by path, and the parse functions' signatures did not change. This is done for every file with a kept tree, read or not, so the tests (which have their files in memory) run the same code a phone does. If the kept trees do not parse (a file that used one is broken, a tree is damaged, the parse throws), the files left unread are read then and everything is parsed from YAML, as before. The sizes come from the downloads' manifest beside the hashes (`LanguageSnapshots.knownSizes`, `LanguageJob.sizes`). The snapshot's layout is unchanged.
  - *What is read as before.* A file with no hash in the manifest (a deck the learner added, a private package, the shared theme list and sections) is read and hashed on every load. A file a download changed has a new hash and is read. A file the snapshot lacks is read. A file that is gone, or is a folder, is tried, fails, is left out and told in the log. A file whose size is not the manifest's is read. A snapshot that is missing, damaged or of another format means every file is read. The load of every language at once (`runCatalogJob`: the roll-back mode, the tests, the web build) reads every file, as it did; it was left alone because nothing measured asks for it.
  - *The one difference.* A deck file that is on the disk with exactly the length the phone knows, and that cannot be read: its bytes changed without the app writing them and are no longer UTF-8 text, or opening it fails (an I/O or permission error). Before, reading it failed, so its deck was left out and a line went to the app log. Now it is not read (the disk is only asked for its size), so its deck is still shown, from the tree kept when the file was last read under the same hash, and no line is logged. Nothing cheaper than reading a file can tell this case, so it cannot be kept and the read also saved. It was judged acceptable because what is shown is what the manifest's hash vouches for, because the same damage that leaves the file readable text was never noticed before either (the kept tree was used then too), and because a file cut short or grown is still caught by its size. **If the reviewer wants this case as it was, batch 4's commit is reverted on its own; batch 3 does not depend on it.**
  - *How it was checked here* (tests run only in CI). A scratch program ran the app's own job over Spanish (482 files) and Toki Pona (277 files) copied to a work folder, through 26 states of the files and the snapshot, once with the code before and once with the code after, and compared for each state a digest of the whole catalog (every field, by reflection), the summary, the counts, the unreadable files, and the text of the snapshot written. The states: cold; warm; a downloaded change; a change behind the app's back of the same length, and longer; a listed file gone; a file cut short in the middle of a character; a folder in a file's place; a file with no known hash, unchanged and changed; a snapshot cut short, not JSON, of another format, and with a damaged tree; a file given both as text and on disk; a hash that is not the snapshot's; a file no longer listed, and listed again; a core gone, so that its layers' kept trees break; no sizes known. In 25 of them the two gave the same result to the byte, while the files read fell from all of them to the few the snapshot could not vouch for (482 to 1 for a warm load of Spanish). The 26th is the difference above.
  - *Tests.* `test/snapshot_unread_files_test.dart`, with a disk that tells every read made of it: a warm load reads no file and is the cold load's catalog and summary; a changed file is read again, alone; a file whose hash is not the snapshot's is read; the hash the phone holds decides (a file changed behind the app's back is not read when its size is the same, is read when it is not, and its kept tree is used either way, as before); a listed file that cannot be opened is left out and told; a removed file leaves the catalog and the snapshot; a file with no known hash is read and hashed every time; a damaged snapshot, and a damaged tree in one, fall back to the YAML of every file and the snapshot is written again; a kept tree that no longer parses has every file read; a file that is gone by the time of the fallback is left out; the disk's text wins over a text given; `DiskDeckFiles` on a real folder; the sizes reach the job. `test/snapshot_same_catalog_test.dart` (batch 3) holds the sample deck to the same catalog both ways.
  - *Measured* in 2.6.

### Batch 5. Start the reminder plugin after the first frame

- **Goal.** One less wait before `runApp`.
- **Changes.** `main()` hands `AppState` a scheduler that starts the plugin on first use or just after the first frame, whichever comes first, instead of awaiting `PluginReminderScheduler.start` before `runApp`. A failed start still leaves the reminder's switch off.
- **Expected gain.** Not measured here. The app log's `reminder plugin` mark on the owner's phone is the number. Skip this batch if it is under 50 ms.
- **Risk.** Low to medium: a reminder tapped to open the app, and rescheduling at launch, must still work.
- **How behaviour is shown unchanged.** `reminder_schedule_test`, `reminder_service_test`, `startup_marks_test`. Add a test that a call made before the plugin has started is carried out once it has.

### Batch 6. Remove what nothing uses

- **Goal.** Leaner source.
- **Changes.** Delete `spoken_languages_picker.dart`; delete the public functions the analyzer confirms unused (the scan's 35 candidates); remove the 106 unused strings from all six `.arb` files; remove `light.png` and `dark.png` from the root. The three files only tests and tools use stay where they are.
- **Expected gain.** About 160 lines of Dart plus the confirmed functions, about 640 string entries, 440 KB of tracked files. No change to the APK.
- **Risk.** Low. A string or function that is reached by a name built at run time would be missed by the scan, so each deletion must compile and pass.
- **How behaviour is shown unchanged.** `flutter analyze` and the full suite; the `.arb` files still hold the same keys as each other.
- **Done (2027-01-01).** 1,043 lines of Dart, 87 interface strings in each of the six languages (936 lines of the `.arb` files) and the two pictures (440 KB) are gone. The APK does not change: none of it was compiled in.
  - **How each deletion was proved.** A name was deleted only when it is written exactly once, as a whole word, in every tracked text file of the repository: `lib/`, `test/`, `tools/` (the Kotlin held as Python strings included), `tool/`, the workflows, `docs/`, the wiki and the root files, leaving out only `decks/`, `dictionaries/`, `review-answers/`, the changelog and this page. The generated `*.g.dart` files were searched as well. Dart has no way to call a function or read a string by a name built at run time, and the tests and tools that read the `.arb` files (`hint_test`, `daily_questions_test`, `planned_languages_test`, `tools/check_arb.py`, `tools/readme_languages.py`, the brand tools) read keys by a prefix or by names that stay. After the deletions `flutter analyze` (which covers `test/`) reports nothing, `tools/check_arb.py` reports nothing, and the six `.arb` files hold the same keys.
  - **Files.** `lib/features/profiles/spoken_languages_picker.dart` (imported by nothing; the one page that named it, Plan-Deck-Owned-Data, no longer does), `light.png` and `dark.png` (named by nothing; they came in with a documentation commit on 2026-12-12).
  - **Functions and getters (50).** `activeDays`, `adultOn`, `asksInOwnScript`, `asksScriptsInOwnScript`, `atCap`, `balancePattern`, `balancedKeep`, `brailleDots`, `buildAsync`, `buildBaseQuestions`, `canAddDecks`, `checkBatchInPlace`, `checkedByChecks`, `cuesNeutral`, `deckDescription`, `effectiveDeckPairSwaps`, `flaggedRefs`, `fromCard` (`TimelineWork`), `groupByFamily`, `halfOnMiss`, `hasB1Plan`, `isCognate`, `isFactsFile`, `isolatingTotal`, `knownShare`, `levelOfDeck`, `lowerBound`, `mailAt`, `matchesAll`, `minimumQuestions`, `nativesInOrder`, `newIntroducedOn`, `ofDeck`, `parseLog`, `pickLocalised`, `pickerOrder`, `placedUnit`, `probabilityFailingOnly`, `pseudowordCount`, `randomNumber`, `readAnswers`, `readAnswersOf`, `replaceDeck`, `runCourses`, `showFlagged`, `speakerTaps`, `timeLeft`, `toggleValue`, `undoQuestion`, `updateCredit`.
  - **What those left with no user, found by a second pass of the same proof or by the analyzer.** `FamilyGroup`, `taughtFromSpoken`, `creditSlip`, `creditBase`, `creditKappa`, `PlacementBaseQuestion`, `PlacementSplit`, `PlacementPart`, `placementTopicOrder`, the private `_rangeEnd` and `_only`, and two imports.
  - **Strings.** 87 keys, with their descriptions, from all six files. The scan of this page counted 106; 102 are used by no code today. Nine more went with the code above, which was their only reader: `skillProductionDeckDesc`, `skillListeningDeckDesc`, `skillSpeakingDeckDesc`, `skillGrammarDeckDesc`, `skillReadingDeckDesc` and `skillPairDeckDesc` (read only by `deckDescription`), and `knownFamilyCount`, `knownFamilyExpanded` and `knownFamilyCollapsed` (read only by the deleted languages picker). That makes 96 keys removed.
  - **Kept, and why.**
    - 16 strings no code uses, because another wiki page names them: `deckMetaTheme`, `downloadsTaughtFrom`, `howYouLearnCardMore`, `languagesTileStatusA1`, `progressOpen`, `progressSentencesTitle`, `readingToQuestions`, `settingsLearn`, `settingsSound`, `settingsSpoken`, `skillRecognitionDeckDesc` (left with no reader when `deckDescription` went), `unitPhrasebook` (the translators' glossary, Translation-Terms, gives them as the places a term appears), `skillReadScript`, `skillWriteScript`, `skillsRow` (Plan-Language-Selection) and `learnNotYet` (Plan-Learned-Rule). They can go once those pages are corrected.
    - `placementProfileOf` (`lib/app/settings.dart`), used by nothing: it is the only reader of a record the app writes on purpose, "so that a placement can be told from the constants that made it".
    - `PlacementQuestionRequest` and the enums it is made of (`PlacementTopic`, `PlacementQuestionRole`, `PlacementVariant`), used by nothing outside their file: Plan-Placement-V2 describes the first by name. `PlacementSkill`, in the same file, is used.
    - Every enum value, used or not (for example `pickMany`, `tilesWord`, and the unused variants of `PlacementVariant`): an enum can be read back by its name from saved data.
    - Everything in the database tables (`lib/core/data/tables/`), whose getters are columns read by generated code, and every override of a framework or package member.
    - Every name that is also written somewhere else, in a test, a tool or a page, even if only there: the 61 functions only tests use, and the three files only tests and tools use, stay as planned.
    - The whole-catalog loading path (`CatalogMode.whole`): an owner decision (section 5).
  - No test was removed or changed: none exercised any of this.

### Batch 7. Split `app_state.dart` without changing a line of logic

- **Goal.** No file of 6,707 lines.
- **Changes.** Move cohesive groups of members (the memo caches, session building, Today, downloads and the catalog, reviewing) into files of their own as parts of the same library, so that private members stay private and no call changes. No renames, no new classes.
- **Expected gain.** Files of under about 1,500 lines. No speed or size change.
- **Risk.** Low: code moves only.
- **How behaviour is shown unchanged.** The compiled code is the same apart from file names; `flutter analyze` and the full suite. The review checks the diff is moves only.

- **Done (2027-01-01).** `app_state.dart` went from 6,785 lines (it had grown since the count above) to 3,197, with nine new parts of the same library: `app_state_services.dart` (155 lines), `app_state_memos.dart` (195), `app_state_speech.dart` (370), `app_state_catalog.dart` (467), `app_state_loading.dart` (272), `app_state_sessions.dart` (811), `app_state_today.dart` (572), `app_state_courses.dart` (437) and `app_state_lessons.dart` (355). The goal of about 1,500 lines was not reached: what is left cannot move without changing a line or taking a risk, and "How the split was done" below says why.

#### How the split was done (batches 7 and 8)

- **The mechanism.** Dart cannot write one class in several files. A whole top-level declaration (a class, a function, a constant) moves to a part as it is. A member of a class moves into an `extension` on that class, in a part of the same library, so that it still sees the class's private members. This is how the code already did it (`_KindReading on _Reader`, `CardSets on AppState`). The extensions of public classes have public names (`AppStateToday`, `DrillSessionSound`, `SettingsStored` and so on), because other files call the members in them.
- **A member stays in its class** when an extension cannot hold it, or when holding it could change what the app does:
  - a field, a constructor, a static member, an operator, or a member with an annotation other than `@override`;
  - it overrides or implements a member of a supertype, or calls `super`;
  - it calls a protected member directly (`setState`, `notifyListeners`): the analyzer refuses that in an extension;
  - it names one of the class's static members without the class name: an extension does not see them;
  - it is used without being called (a tear-off, such as `addListener(_progressChanged)`): two tear-offs of an extension's method are never equal, so a listener could not be removed again;
  - its name is called somewhere on a value of type `dynamic` (tests do this): such a call cannot reach an extension;
  - a subclass declares a member of the same name (the tests' `HeldDecks` and `_LateDecks` extend `DeckDownloads`): an extension's member cannot be overridden;
  - it uses a name that the library also has at the top level: in an extension the top-level name would be found first. `app_state.dart` imports `dart:math`, whose `log` would take the place of `AppState.log` in 37 members (941 lines);
  - it is written straight under another member that stays, with no empty line between them;
  - some file uses it without importing the class's own file (most screens reach the settings through `AppScope` alone). Moving it would need a new import in that file, so no file outside the seven was touched.
- **Tests, tools and pages that read these files.** `test/hint_test.dart` fails a file that has an icon-only tap target and no `Hint`: the rate sheet's `_Choice` therefore stays in `review_sheets.dart`. `test/core_no_flutter_test.dart`, `test/haptics_test.dart`, `test/corner_radii_test.dart` and `tools/check_ui_strings.py` scan every file of `lib/` line by line and see the same lines as before. `_value`, which `tools/validate_decks.py` names in `deck_parser.dart`, `_Reader.top` (the `schema` check ADR-0052 names there), `ThemeSeed` (named in `docs/mockups/settings.html`) and `DeckDownloads.resourcesFor` (named in Plan-Deck-Owned-Data) stay in the files those pages give. The audits and older plans that give `file:line` places were already out of date, and are left as the record of what was read then; a name they give may now be in a part of the same library.
- **How it is shown to be moves only.**
  1. A script reads each commit's diff: every line removed is added again, unchanged and as many times, and the only other lines added are `part` and `part of` lines, one `extension ... on ... {` line with one line of words above it and one closing brace for each extension. All seven commits pass; 11,192 lines moved.
  2. A second script resolves every file of `lib/`, `test/` and `tool/` with the Dart analyzer, before and after, and compares what each name and each expression means (the declaration a name points to, and each expression's type), declaration by declaration, counting a member of one of the new extensions as a member of its class. All 21,866 declarations give the same answer. This is the check for the dangers of an extension: a name that would now point somewhere else shows up here.
  3. `flutter analyze` reports nothing, `dart format` changes nothing, and the web build compiles. The tests run in CI.
- **A warning for later work.** `flutter analyze` once reported four errors that were not there: its cache on the disk was out of date after a file's extension had been private and then public again. Setting `ANALYZER_STATE_LOCATION_OVERRIDE` to an empty folder gives a true answer.
- **What would bring the files under 1,500 lines**, none of it done: add `import 'settings.dart';` (and the like) to the files that use these classes without importing them, about 134 files for the settings, 40 for `AppState`, 31 for `DeckDownloads` and 7 for `DrillSession`, which frees about 1,121, 530, 314 and 31 lines; give `dart:math` a prefix in `app_state.dart` (941 lines); write the class name before the static members used (630 lines in `app_state.dart`, 991 in `settings.dart`, where `restore` alone is 623). Each of these changes lines, so each is more than a move.

### Batch 8. Split the other very large files the same way

- **Goal.** As batch 7, for `deck_parser.dart`, `review_sheets.dart`, `settings.dart`, `deck_downloads.dart`, `drill_session.dart` and `deck_catalog.dart`.
- **Changes.** Moves only, one commit per file. `lib/core` keeps its no-Flutter rule.
- **Expected gain.** No file over about 1,500 lines among them.
- **Risk.** Low.
- **How behaviour is shown unchanged.** As batch 7.

- **Done (2027-01-01)**, one commit for each file, as batch 7 (see "How the split was done" above).

  | File | Before | After | New parts (lines) |
  |---|---:|---:|---|
  | `lib/core/data/deck_parser.dart` | 3,526 | 637 | `deck_parser_fields.dart` (379), `deck_parser_deck.dart` (621), `deck_parser_notes.dart` (398), `deck_parser_core.dart` (726), `deck_parser_layer.dart` (378), `deck_parser_passages.dart` (435) |
  | `lib/features/review/review_sheets.dart` | 3,500 | 1,708 | `review_sheets_card.dart` (644), `review_sheets_suggest_results.dart` (428), `review_sheets_suggest_boxes.dart` (342), `review_sheets_rate.dart` (393) |
  | `lib/app/settings.dart` | 3,054 | 2,702 | `settings_stored.dart` (266), `settings_records.dart` (94) |
  | `lib/app/deck_downloads.dart` | 2,634 | 1,511 | `deck_downloads_index.dart` (347), `deck_downloads_jobs.dart` (533), `deck_downloads_updates.dart` (259) |
  | `lib/features/drill/drill_session.dart` | 2,373 | 1,201 | `drill_session_progress.dart` (400), `drill_session_answers.dart` (311), `drill_session_sound.dart` (193), `drill_session_questions.dart` (289) |
  | `lib/app/deck_catalog.dart` | 2,403 | 1,457 | `deck_catalog_entries.dart` (520), `deck_catalog_jobs.dart` (431) |

  - `deck_parser.dart`: the parts have no imports, so `lib/core` still imports no Flutter. Of the reader, only `top`, `id` and `cards` stay in the class (`id` and `cards` are names that tests call on `dynamic` values).
  - `deck_catalog.dart`: only whole declarations moved (the catalog and its entries; the parsing jobs and snapshots). `DeckCatalog` itself is mostly static (`parseAll` is 495 lines), which an extension cannot hold.
  - `review_sheets.dart` is still 1,708 lines: 1,167 lines of the "Suggest a change" sheet call `setState` directly and 304 are overrides.
  - `settings.dart` is still 2,702 lines. Only the stored form (`toStored`), two renames and the two record classes at the end moved. Nearly every other member is read by files that do not import `settings.dart`, and `restore` (623 lines) names the class's static keys.
  - `deck_downloads.dart` is at 1,511 lines: the rest is fields, members the tests' subclasses override, members used as tear-offs and members that name static members.

### Batch 9. One copy of the repeated drill and review widgets

- **Goal.** Remove the six duplicated blocks of section 3.
- **Changes.** The shared part of each pair becomes one widget or function used by both.
- **Expected gain.** About 130 lines. Small.
- **Risk.** Low to medium: the two screens of a pair must draw exactly as before.
- **How behaviour is shown unchanged.** The drill and review widget tests and the layout tests at 1.4x text; the screen-capture harness's before and after pictures of the choice drills, the picture drills, both review pages and both keyboards.
- **Done (2027-01-01).** The six pairs each have one copy of what they repeated; 144 fewer lines in all (12 files changed and 5 new ones, 781 lines added and 925 removed). Nothing a learner can see changes, so there is no changelog line.
  - **What was merged.** Every shared part is a function that returns the same widgets as before, so no widget is added between the old ones and the widget tree does not change.
    - `choice_drill.dart` and `picture_choice_drill.dart`: the frame with its feedback, the word shown, the word heard with Slower, and the two-by-two pictures (also the signs of a choice of signs) are in `lib/features/drill/choice_parts.dart`.
    - `choice_tile.dart` and `picture_tile.dart`: the colours, icon and screen-reader word of a choice's state and its tappable surface are `ChoiceLook` in `choice_tile.dart`. The reading drill, the reviewer check and both placements draw their choices through the same `ChoiceTile`.
    - `braille_keyboard.dart` and `ipa_keyboard.dart`: typing into the field and deleting back are in `lib/ui/widgets/keyboard_edit.dart`; each keyboard says only how far one backspace goes.
    - `review_page.dart` and `offensive_review_page.dart`: the word of a row (word, reading, meaning, lines under it, the tap that opens it) is `reviewWordCell` in `lib/features/review/review_word_cell.dart`, used by the three rows.
    - `card_fields.dart` and `card_notes.dart`: `pairsOf` is in `lib/core/models/card_pairs.dart`; `card_notes.dart` exports it, so no caller changes. The two copies were the same text.
    - `sections.dart` and `sentence_bank.dart`: reading the root of a file of a kind and its lists of mappings are in `lib/core/data/kind_file.dart`, with the same messages.
  - **Pictures compared.** The harness drew 47 screens before and after, each in its three variants (English light 1.0x, English dark 1.4x, Bengali light 1.4x) and down to three screens of scrolling: 243 pictures, all the same pixel for pixel. (One first differed by a blinking text cursor and was the same when drawn again.) The screens:
    - the choice drills: choose the meaning, choose the word and choose what was heard, each before answering, answered right and answered wrong; hear and choose the meaning, the same three states;
    - the picture drills, word shown and word heard: before answering, answered right, and answered wrong three ways;
    - both keyboards, as first drawn and after keys, space and backspace were pressed (the field's text is in the picture);
    - the ordinary review page: a unit's cards, a card checked, a card's sheet, suggest a change;
    - the offensive review's explanation, its age question and its empty list, for Spanish and Hindustani;
    - other screens that draw a `ChoiceTile` or sit around the changed ones: the three reading questions, two placement questions, a lesson, a session's first card and its answer, typing in the script, Today, a unit's word and a deck's word sheet.
  - **Semantics, keys, focus and gestures.** For the same 47 screens (English, light) the harness wrote out the semantics tree (labels, values, hints, flags such as button, enabled, selected and focusable, actions such as tap and focus, and every rectangle) and the whole widget tree (every widget with its key). The 47 semantics trees are the same before and after, character for character. So are the widget trees, but for one line in one of them, a "needs paint" mark on an animation that depends on when the tree was read.
  - **The parts that are not screens.** A scratch program gave the three readers of `kind_file.dart` 33 inputs (the real `sections.yaml`, sentence bank and Telugu answers, with and without a byte-order mark, and empty, broken, wrong-kind, newer-schema and badly listed files): results, problems and error messages are the same before and after. `flutter analyze` reports nothing.
  - **Could not be compared by picture.**
    - The two rows of the offensive review (`_WordRow` and `_PairRow`): no deck the harness can load lists an offensive word, so the page draws empty. They use the same `reviewWordCell` as the ordinary row, which was compared; their own buttons were not touched.
    - A choice among signs: the harness has no sign-language deck. It draws the same `pictureOptions` as the picture drill, which was compared.
    - A choice of a rules table's form and its meaning (`Ask.chooseForm`, `Ask.chooseFormMeaning`) and the reviewer check page were not drawn; they go through the same code as the screens above.
    - Sound, and the keyboards inside a drill (they were drawn alone, on a page of the harness).
  - **Left as it is.** The deck heading of the two review pages still repeats for 14 lines (its texts and tallies differ); it was not one of the six blocks.
  - No test was changed. The tests were not run here (they run only in CI).

### Batch 10 (only if batch 2's log lines still show a slow first Today). Build Today's lower sections when they scroll into view

- **Goal.** A lighter first frame of Today.
- **Changes.** Today's sections become the children of a lazy list in place of one `SingleChildScrollView`, with the same order, spacing and scroll position.
- **Expected gain.** Not measured apart from the whole; decide from the phone's `tab build today` mark after batches 1 and 2.
- **Risk.** Medium: scrolling to a section and restoring the scroll position must behave the same.
- **How behaviour is shown unchanged.** `today_tiles_test`, `today_script_tiles_test`, `today_summary_test`, the layout tests, and before and after pictures of Today at every scroll page.

## 5. Owner decisions

These would change which phones can install the app, what is in the release, or how it is built, so they are not batches. Gains are measured on the 0.21.0 APK.

| Question | Measured gain | Main downside |
|---|---|---|
| Leave x86_64 out of the release APK? **Done** (owner, 2027-01-01, see below). | 76.8 MB (37% of the APK). Measured on a release build in CI: 128,904,937 bytes against 205,728,919. | Chromebooks with an x86 processor are not shut out: Google's ChromeOS device-support page says they run ARM code by translation (32-bit ARM on every one that runs Android apps), so they install the APK and run it translated, which is slower than x86_64 code was. An x86_64 emulator image without ARM translation cannot run the release APK; debug builds keep x86_64. |
| Ship the speech runtime (ONNX Runtime) outside the APK, downloaded with a language's listener pack, or build a cut-down runtime with only the operations the model uses? | Downloading it: 34.3 MB for arm64, 99.5 MB of the universal APK (48%). A cut-down build: not measured. | Downloading: the app would fetch and load native code (checked by SHA-256 as the pack's files are), and the release must publish the library files. Cutting down: ONNX Runtime must be built from source in the release workflow for each kind of processor. |
| Release one APK per kind of processor (or arm64 only) instead of one universal APK? | An arm64 APK would be about 71 MB and an armeabi-v7a one about 60 MB, against 206 MB. | The in-app updater and the release page must pick the right file; today "a single file leaves nobody guessing" (the release workflow's words). arm64 only would shut out 32-bit phones. |
| Compress the native libraries inside the APK? **Not done** (owner, 2027-01-01, see below). | Download 205.7 MB to about 86.6 MB (58% less). For the universal APK the phone's use also falls, to about 155 MB (the APK plus one unpacked set of libraries). | Android then unpacks the libraries at install, which is slower, and for a one-processor APK the phone's use would go up, not down (about 99 MB against 71 MB). Worth less if the APK is split. |
| Build with `--split-debug-info`, and with `--obfuscate`? | 3.08 MB per kind of processor (14.9% of the Dart code), 3.28 MB with obfuscation; about 9 MB of the universal APK. | Errors in the app log show addresses instead of names unless the release's symbol file is kept and used to read them. Obfuscation also changes any type name the app prints. |
| Remove the old whole-catalog loading path (P-D of Plan-Lazy-Language-Loading)? | Less code in the busiest files (`deck_catalog.dart`, `catalog_set.dart`, `app_state.dart`); size gain not measured. | The hidden roll-back switch (`catalogMode`) goes; after that a roll-back is a revert and a new release. |

Taken together (arm64 only, the speech runtime downloaded, split debug info), the APK would be about 34 MB: 68.6 MB of arm64 libraries, minus 34.3 MB, minus 3.1 MB, plus 2.9 MB of everything else.

### Answers

- **x86_64 and compression** (owner, 2027-01-01, asked "Should I change the release build to leave out x86_64 and compress the libraries, as its own pull request?": "Don't compress if that means longer install (how much longer?)"). x86_64 is left out of the release APK, and the libraries stay uncompressed, as they were. How much longer an install would take with compressed libraries is not measured: it needs a phone, and there is none here.
- **What was built.** `tools/brand_android.py` adds a block to the generated Gradle file that drops every library that is not `arm64-v8a` or `armeabi-v7a` from release builds, whichever plugin or dependency brought it (Flutter's `--target-platform` alone leaves ONNX Runtime's and the plugins' x86_64 libraries in). The release workflow also passes `--target-platform android-arm,android-arm64`, and a new step (`tools/check_apk_libs.py`) fails the release if the APK holds a library outside those two folders, lacks one of them, or one of them lacks `libflutter.so` or `libapp.so` (the plugins' libraries fill both folders whatever Flutter built, so a folder alone proves nothing). It is still one file, `app-release.apk`, so the in-app updater and the release page are unchanged. Nothing in the app reads or expects an x86_64 library.
- **Measured** on a release build made in CI on the pull request's branch (signed with the debug key, so a signed release may differ by a few kilobytes): 128,904,937 bytes (128.9 MB), against 205,728,919 (205.7 MB) for the 0.21.0 release, 76.8 MB or 37.3% less. `lib/` holds `arm64-v8a` (68,557,496 bytes) and `armeabi-v7a` (57,461,572 bytes) only, six libraries each, all stored without compression. The debug APK of the same run still holds `lib/x86_64/`.
- The other rows' gains above were measured on the 0.21.0 APK, with x86_64 in it. With x86_64 out, compressing would bring the download from 128.9 MB to about 57 MB (the two ARM sets compressed are 53.9 MB, section 1.5).

Not proposed, for the record: the six interface languages cost 2.76 MB per kind of processor, and the only way to shrink that is to ship fewer of them.

## 6. What was not measured

- Anything on a phone: cold-start time, the marks in the app log, frame times, memory. There is no Android device or emulator here.
- `flutter build apk --analyze-size`: no Android SDK could be downloaded (the network rules refuse `dl.google.com`).
- The Dart code's breakdown for armeabi-v7a and x86_64, and the two compiler options for them.
- A cut-down ONNX Runtime's size.
- The whole language job (`runLanguageJob`) end to end was not timed when this page was written: it imports Flutter, so only its `lib/core` stages were. It was timed for batches 3 and 4, on a desktop (2.6).
- What batch 4 saves on a phone, where deck files are read from flash and not from a cache.
- Each screen beyond the five tabs and one unit page.
- Tests were not run (they run only in CI).
- Batches 7 and 8: the Android build was not made (no Android SDK here); the web build was, and it compiles.
