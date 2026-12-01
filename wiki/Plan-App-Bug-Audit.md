# Plan: app bug audit

Source of truth: this wiki page.

Owner's order (2026-12-01): a whole-app bug audit and an elaborate fix plan. The audit fixed nothing. It read the code on `main` at `72e2f0b4b` and the decks on `decks-live` at `f2b99dbb9`, and wrote these pages. This page is the master plan: what was found, in what order to fix it, how to test and release the fixes, and what the owner has to decide first.

## Stage status

A resumed run continues at the first stage not marked done.

| Stage | Area | Page | Status |
|---|---|---|---|
| 1 | Core logic (`lib/core`) | [Audit-App-Core](Audit-App-Core) | done |
| 2 | App layer (`lib/app`) | [Audit-App-App-Layer](Audit-App-App-Layer) | done |
| 3 | UI (`lib/features`, `lib/ui`) | [Audit-App-UI](Audit-App-UI) | done (code read and scans; nothing drawn) |
| 4 | Tools and CI (`tools/`, `.github/`) | [Audit-App-Tools-CI](Audit-App-Tools-CI) | done (sampled) |
| 5 | Deck content integrity (sample) | [Audit-App-Decks](Audit-App-Decks) | done (structural sample of 28 languages) |
| 6 | Cross-cutting (security, performance, data loss, crashes) | [Audit-App-Cross-Cutting](Audit-App-Cross-Cutting) | done |
| 7 | This master plan | this page | done |

## Method

- **Reading, not running.** Tests run only in CI and the validator is not run locally (CLAUDE.md), so nothing was executed but read-only scripts: counts over the deck files read from git, and `tools/transcribe_decks.py --check` on ten small languages. No device, no emulator, no screenshot.
- **Trace, then report.** A finding is in these pages only if its path was followed in the code: where the value comes from, which branch it takes, what the learner sees. Each says its confidence, and each page ends with what was not verified and what would settle it.
- **Intent first.** ADR-0062, the Architecture page, the plans a finding touches and CLAUDE.md were read before judging. What is decided is listed as "Checked and not a finding", not as a bug.
- **Open issues.** The 174 open issues were listed; none is a bug report, so no finding duplicates one. Findings that touch planned work name the issue (#317 to #321, #842, #1677).
- **Finding ids** are `APP-CORE-nnn`, `APP-LAYER-nnn`, `APP-UI-nnn`, `APP-TOOLS-nnn`, `APP-DECK-nnn`, `APP-CROSS-nnn`. `APP-TOOLS-006` and `-008` were never used.

## Scope, and what was not covered

About 200,000 lines of Dart, 76,000 of Python and 105 MB of deck YAML cannot be read line by line in one pass. Each page lists what was read in full, in part and not at all. In short:

- **Covered well:** grading, FSRS, the session queue, mastery, achievements, cloze, the caches of ADR-0062 after #1798, the downloader and its file store, backup and restore, the updater, the junk clean-up, the start-up path, both CI files, the structure of 28 languages' decks.
- **Covered by scan only:** the 500 UI files (direction, labels, disposal, heavy work in `build`).
- **Not covered:** `lib/core/placement` (14,000 lines; its gates run in CI), the reviewer's screens and tools (`lib/features/review`, `lib/core/review`, `review_bot.py`, `mail_to_issues.py`), the private-package store and import, the on-device listener, the parsers line by line, `validate_decks.py` beyond three areas, the IPA engines, the web build, anything that needs a screen (text at 1.4x, themes, contrast, screen readers), the truth of any deck content.

The honest summary: the code is careful. Fallbacks, atomic writes, hash checks, `tryParse` and isolates are the rule, and the deck structure is clean. The findings are where two careful parts do not meet: a grader that strips punctuation at the ends and a speech check that allows no edit; two flags for "right to left"; a tolerant index reader that is strict for its oldest keys.

## Findings

45 entries: 0 Critical, 5 High, 14 Medium, 24 Low, 2 data tables. "Owner" is the agent that should do the fix (CLAUDE.md, "Which model does what"): Haiku only for a small, fully specified edit.

| ID | Sev. | Area | Title | Effort | Owner |
|---|---|---|---|---|---|
| APP-CORE-001 | High | grading, Say | A spoken answer with a comma inside it, or an unlisted end mark, is always wrong | S | Sonnet |
| APP-CORE-002 | High | grading, Say | Japanese kana words cannot be said right when the recogniser returns kanji | S code, L content | Sonnet, deck workers |
| APP-UI-001 | High | drills, placement | Persian, Pashto and Yiddish word tiles are laid out left to right | S | Haiku + Sonnet test |
| APP-DECK-001 | High | decks | Three right-to-left languages do not say `rtl: true` | S | Haiku deck worker |
| APP-DECK-002 | High | decks | 4,766 of 5,792 Japanese cards have no spelling a recogniser returns | L | deck workers |
| APP-CORE-003 | Medium | grading | Typed answers keep ؟ ۔ and … as letters | S | Sonnet |
| APP-CORE-004 | Medium | deck index | One bad file entry refuses the whole index | S | Sonnet |
| APP-CORE-005 | Medium | caches | Nothing forces `LanguageSummary.format` to be raised | S | Sonnet |
| APP-CORE-012 | Medium | achievements | With "No reviews" after placement, level and set badges are unreachable | S or M | Sonnet |
| APP-LAYER-001 | Medium | progress | A failed write of a review is never shown | S | Sonnet |
| APP-LAYER-002 | Medium | backup | A backup with its log missing restores as an empty log | S | Sonnet |
| APP-LAYER-003 | Medium | backup | Decks the learner added are in no backup | M | Sonnet |
| APP-LAYER-006 | Medium | downloads | Removing a language or a font writes the file list outside the lock | S | Sonnet |
| APP-UI-002 | Medium | all screens | A language whose unit failed to load looks empty, with no retry | M | Sonnet |
| APP-TOOLS-001 | Medium | deck tools | `transcribe_decks.py --fix --all` would replace correct IPA | S | Sonnet |
| APP-TOOLS-002 | Medium | CI | Third-party actions pinned by tag beside the signing key | S | Haiku |
| APP-CROSS-001 | Medium | links | A picture's licence link is opened whatever its scheme | S | Sonnet |
| APP-CROSS-002 | Medium | Android | Automatic backup left at its default | S | Sonnet |
| APP-CROSS-003 | Medium | build | No lockfile | S | Sonnet |
| APP-CORE-006 | Low | session queue | Known-card sampling can hit a null deck entry | S | Haiku + Sonnet test |
| APP-CORE-007 | Low | cloze | German nouns shown in lowercase | S | Sonnet |
| APP-CORE-008 | Low | deck index | A too-long version number throws | S | Haiku |
| APP-CORE-009 | Low | sentence bank | Schema check passes a schema that is not a whole number | S | Haiku |
| APP-CORE-010 | Low | achievements | Merged placement credit can count as an answer | M | Sonnet |
| APP-CORE-011 | Low | grading | Greek accents and Cyrillic ё are not folded | S | Sonnet |
| APP-LAYER-004 | Low | backup | Listing backups unpacks each one whole, on the UI isolate | M | Sonnet |
| APP-LAYER-005 | Low | backup, updater | A `.part` backup is never removed; a kept update installs without a fresh backup | S | Haiku, Sonnet |
| APP-LAYER-007 | Low | achievements | The whole log is copied to an isolate after each answer | M | Sonnet |
| APP-LAYER-008 | Low | settings | A setting whose write failed is never written again | S | Haiku |
| APP-LAYER-009 | Low | backup | A backup can be kept while progress is in memory only | S | Sonnet |
| APP-LAYER-010 | Low | downloads | A rebuilt file list hashes every deck on the UI isolate | S | Sonnet |
| APP-LAYER-011 | Low | downloads | A download in groups removes replaced files with its first batch | S | Sonnet |
| APP-UI-003 | Low | cloze | Display side of APP-CORE-007 | none | n/a |
| APP-UI-004 | Low | backup | List and restore question show different counts (APP-LAYER-002) | none | n/a |
| APP-TOOLS-003 | Low | CI | Only the latest release is checked against a deck change | S | Sonnet |
| APP-TOOLS-004 | Low | CI | `decks-live`'s CI checks a 0.8.6 snapshot of `lib/` | S | Haiku |
| APP-TOOLS-005 | Low | CI | One workflow uses older action versions | S | Haiku |
| APP-TOOLS-007 | Low | validator | Bank sentences' grammar steps are checked against no course | S | Sonnet, with #320 |
| APP-TOOLS-009 | Low | validator | A right-to-left language is not asked to say so | S | Sonnet |
| APP-DECK-003 | Low | decks | Persian and Indonesian first words write IPA inconsistently | M | Sonnet, Haiku |
| APP-DECK-004 | Low | decks | Stress marks are not all-or-nothing within a language | S | Haiku |
| APP-DECK-007 | Low | decks | Cards with no note (baseline counts) | none | queue pages |
| APP-CROSS-004 | Low | backup | A saved backup holds the reviewer key in the clear | S | Sonnet |
| APP-DECK-005 | data | decks | How many cards APP-CORE-001 reaches | n/a | n/a |
| APP-DECK-006 | data | decks | Almost no sentence lists another word order | n/a | n/a |

By area: core 12 (2 High, 4 Medium, 6 Low), app layer 11 (4 Medium, 7 Low), UI 4 (1 High, 1 Medium, 2 Low that only point elsewhere), tools and CI 7 (2 Medium, 5 Low), decks 7 (2 High, 3 Low, 2 data), cross-cutting 4 (3 Medium, 1 Low).

## Recommended order of fixes

**First, a policy question.** CLAUDE.md says "Bug fixes are only for decks and reviews" (owner, 2026-10-16) and "no new work unless the owner asks for it". Most of what follows is an app bug fix. The plan assumes the owner's order for this audit covers fixing what it found; that is question Q0 below, and nothing here starts before it is answered.

**Agent limits apply** (at most two agents at once; one Sonnet coder; an extra Sonnet only while a review runs). "Parallel" below means "touches different files, so the two may be open at once", in practice one Sonnet package and one Haiku package side by side, never two Sonnet coders. Each package is one pull request to `main` (or to `decks-live` where marked), with one behaviour test and one Sonnet review.

### Wave 0: no release needed

| WP | What | Findings | Where | Who | Notes |
|---|---|---|---|---|---|
| D1 | Add `rtl: true` to the language blocks of `fa`, `ps`, `yi` and the six Urdu-script `hi` cores | APP-DECK-001 | `decks-live` | Haiku deck worker | Fixes the tiles for apps already installed. A deck pull request: "Validate decks" and "Released app reads the decks" only. |
| C1 | Pin third-party actions to commits; bring `asr-export.yml` in line | APP-TOOLS-002, -005 | `.github/workflows` on `main`; `ci.yml` on `decks-live` by hand | Haiku, SHAs given by the architect | Workflow-only; CI runs everything. Serial with C2. |
| C2 | Remove the `check_ui_strings.py lib/` step from `decks-live`'s CI | APP-TOOLS-004 | `decks-live` | Haiku | After C1's `decks-live` half, same file. |
| T1 | Guard `--fix --all` by language; count lexical-only differences apart | APP-TOOLS-001 | `tools/transcribe_decks.py`, `tools/phonetic_languages.yaml`, its test | Sonnet | Do before any deck worker is asked to fix IPA (D3). |

### Wave 1: the patch release (0.13.3)

Learner-facing correctness. These five can be open in any order; the pairs that share a file are marked serial.

| WP | What | Findings | Files | Who | Order |
|---|---|---|---|---|---|
| A1 | Spoken answers ignore punctuation; typed answers strip every end mark; Greek and ё fold | APP-CORE-001, -003, -011 | `lib/core/grading/answer_grader.dart`, `diacritics.dart`, `pair_match.dart`; `lib/features/drill/drill_session.dart` (`_gradeSpoken`); `test/grading_test.dart` | Sonnet | First. |
| A2 | A spoken answer is right in any script's spelling of the card | APP-CORE-002 (code half) | `drill_session.dart` (`_gradeSpoken`) | Sonnet | Serial after A1 (same function). Useful only once Q1 is answered and spellings exist; the code is harmless before. |
| A3 | `rightToLeft` in the four files | APP-UI-001 | `rearrange_drill.dart`, `v3_question_view.dart`, `placement_questions.dart`, `target_text.dart` | Haiku; the test by Sonnet | Parallel with A1. |
| A4 | The index loses one entry, not itself; a bad version is no requirement | APP-CORE-004, -008 | `lib/core/decks/deck_index.dart`, `app_version.dart` | Sonnet | Parallel with A1, A3. |
| A5 | A failed write shows the "not saved" notice; a setting is retried | APP-LAYER-001, -008 | `lib/app/database_progress.dart`, `stored_settings.dart` | Sonnet (Haiku for the settings half) | Parallel. |
| A6 | A backup that lost a part is refused | APP-LAYER-002 (closes APP-UI-004) | `lib/core/backup/app_backup.dart` | Sonnet | Parallel with A1 to A5; serial with B1 to B3 (same files). |
| A7 | The summary's golden test | APP-CORE-005 | `test/language_summary_test.dart`, one fixture | Sonnet | Parallel. Merge before any later package that touches a parser. |

### Wave 2: after the patch release (0.13.4 or with the next feature release)

| WP | What | Findings | Files | Who | Order |
|---|---|---|---|---|---|
| B1 | Read one zip entry for the list; no read-back; one list per prune; clear `.part`; no backup of nothing | APP-LAYER-004, -005 (first half), -009 | `zip_files.dart`, `app_backup.dart`, `backup_store.dart`, `backups.dart` | Sonnet | After A6. |
| B2 | A kept update installs with a fresh backup | APP-LAYER-005 (second half) | `update_checker.dart` | Sonnet | Parallel with B1. |
| B3 | Added decks in the backup | APP-LAYER-003 | `app_backup.dart`, `backups.dart`, `app_state.dart` wiring, two wiki pages | Sonnet | After B1; needs Q3. |
| W1 | Removal inside the write lock; unique temporary names; replaced files removed with their replacement; file list hashed off the UI isolate | APP-LAYER-006, -011, -010 | `deck_downloads.dart`, `downloaded_decks.dart` | Sonnet | One package or three small ones, serial (same two files). |
| U1 | A failed language says so and offers to try again | APP-UI-002 | `language_unit_loader.dart`, Today and Decks where they do not use it, one ARB string | Sonnet | Parallel with B and W. `app_en.arb` is a contended file: its own small commit. |
| Q1 | Sampling's null entry | APP-CORE-006 | `session_queue.dart` | Haiku; test by Sonnet | Parallel. |
| L1 | Only `https` (and the app's own `mailto` and UPI) is opened; creators drop other links | APP-CROSS-001 | `lib/app/links.dart`, `lib/core/data/creators.dart` | Sonnet | Parallel. Raise `LanguageSummary.format` if A7's golden test says the credits changed. |
| H1 | Achievements: placed cards and badges; merged credit; no whole-log copy | APP-CORE-012, -010, APP-LAYER-007 | `achievement_evaluator.dart`, `known_history.dart`, `achievements_holder.dart` | Sonnet | Serial, in that order; -012 needs Q4. |
| Z1 | Cloze keeps capitals | APP-CORE-007 (closes APP-UI-003) | `lib/core/progress/cloze.dart` | Sonnet | Needs Q5 (or decide: fix). |
| S1 | Sentence bank schema and canonical tiles; validator checks steps | APP-CORE-009, APP-TOOLS-007 | `sentence_bank.dart`, `validate_decks.py` | Haiku, Sonnet | With #320, not before. |
| V1 | Validator asks for `rtl: true` | APP-TOOLS-009 | `validate_decks.py` | Sonnet | After D1 has merged, or every deck pull request goes red. |
| N1 | Android backup rules | APP-CROSS-002 | `tools/brand_android.py`, its test | Sonnet | Needs Q7. |
| K1 | Commit `pubspec.lock`, enforce it in CI | APP-CROSS-003 | `.gitignore`, `pubspec.lock`, `ci.yml`, `release.yml`, `tests-only.yml` | Sonnet | Needs Q8. Serial with C1 (workflow files). |
| R1 | Reader for an older release too | APP-TOOLS-003 | both `ci.yml` | Sonnet | Needs Q6. |
| P1 | Reviewer key and saved backups | APP-CROSS-004 | `app_backup.dart` or the sheet's text | Sonnet | Needs Q9. After B1. |

### Deck work (the deck stream, when the owner schedules it)

| WP | What | Findings | Who |
|---|---|---|---|
| D2 | Kanji spellings for the kana cards, by tool | APP-DECK-002, APP-CORE-002 | Sonnet writes the tool; deck workers run and check |
| D3 | Triage the Persian, Indonesian and Dutch differences; list unmarked words of two syllables or more | APP-DECK-003, -004 | Sonnet triage, Haiku edits |
| D4 | Other word orders as `alt_target` for the free-order languages, or the decision not to | APP-DECK-006 | needs Q2 |

D2 needs Q1 and T1. D3 needs T1.

### What must be serial

- A1 then A2 (one function). A6 then B1 then B3 then P1 (the backup files). W1's parts (two files). H1's parts (one evaluator). C1 then C2 then K1 then R1 (workflow files).
- A7 before L1 and before anything else that changes a parser, so that the golden test exists to catch a missed format number.
- D1 before V1. T1 before D2 and D3.

## CI and test strategy

- **Tests run only in CI.** A coder pushes and stops; the orchestrator reads CI. While red, rerun the failing job, or the failing files with the `Tests only` workflow (inputs `ref`, `files`), then the full CI once.
- **One behaviour per package.** Each finding names its test as what a learner or a deck author sees ("a sentence said without its comma is right"). No test per branch, none for coverage. Where a test already covers the neighbourhood (`test/grading_test.dart`'s group for #130), extend that group instead of adding a file.
- **Compile traps to check in each diff before pushing** (AGENTS.md): type promotion only on a local `final` (APP-LAYER-001's `_writeError`, APP-UI-002's `languageLoad(code)`), `use_null_aware_elements`, `prefer_const_constructors`, `unawaited_futures` (B2's `_backup` call is `unawaited` on purpose), 80 columns and collapsed arguments for `dart format`, no bare angle brackets in doc comments, a new user-visible string only through `app_en.arb` (U1 has one).
- **`lib/core` stays free of Flutter.** A1's `\p{P}` needs `RegExp(..., unicode: true)`, which is core Dart. APP-CORE-011 reuses `lib/core/review/nfc_data.dart`, already in core.
- **Contended files:** `lib/l10n/app_en.arb` (U1), nothing in `lib/core/data/` but `creators.dart` (L1) and `sentence_bank.dart` (S1), no migration, no `pubspec.yaml` change except K1's lockfile.
- **Deck packages** (D1 to D4) need only "Validate decks" and "Released app reads the decks". `tools/deck_index.py` is never run locally.
- **Changelog** (`.claude/skills/changelog/SKILL.md`): a line only where a learner sees or feels it. A1 ("Speaking no longer marks a right sentence wrong for its comma"), A3, A5, A6, U1, Z1, B3, N1 if it changes what is backed up. Not A4, A7, B1, W1, Q1, C1, K1, T1, V1.

## Release plan

- **0.13.3, a patch release, once A1, A3, A4, A5 and A6 are merged** (A7 with it, though it changes no behaviour). A1 and A3 are the two a learner meets every day; A4 protects every later release from a bad index; A5 and A6 close the two paths to losing reviews. A2 may ride along.
- **This is also the first release with #1798's caches.** A summary written by 0.13.2 carries format 4 and is kept. Nothing between 0.13.2 and `72e2f0b4b` changes what a summary holds (the commits since are tools and #1798 itself), so no number needs raising for it.
- **When to raise `LanguageSummary.format` (now 4):** in the same pull request as any change to what `summariseLanguage` writes or to a rule it reads: `Card.hearsForm`, `isAdultDeck`, `B1Unit` counting, `voiceSampleOf`, `creditsOfDecks`, the script letters, or a parser that feeds one of them. Of the packages here, only **L1** can (dropping a non-https credit link changes the credits); A7's golden test will say. A1, A3, A4, A5, A6, B, W, U1, Q1, H1, Z1 do not touch a summary.
- **When to raise `CatalogSnapshot.format` (now 1):** only when the shape of a kept tree changes: a major version of the `yaml` package, or a change to `plainTree` or `treeToJson`. None of the packages does. K1 (the lockfile) freezes `yaml` at what CI resolves today, which is the right moment to note its version beside the number.
- **`decks-live` first where it helps:** D1 reaches every installed app the day it merges; the same fix in the app (A3) reaches only those who update.
- **The owner releases** by running the Release workflow from main; no agent tags.

## Risks

- **A1 changes grading.** It can only turn "wrong" into "right" for spoken answers, and "near miss" into "right" for typed ones, but FSRS fits per skill (ADR-0035) were made on the old grades for Say: expect Say intervals to lengthen for affected learners. No migration; the log is not touched.
- **A4 makes the reader tolerant**, so a bad index entry stops being loud. The log line must stay, and `decks-live`'s CI stays the gate.
- **A5 changes when the "not saved" notice shows.** Check every reader of `progressIsSaved`.
- **B1 stops verifying a whole backup to list it.** A damaged one is then found at restore, which reads and checks everything before changing anything.
- **N1 and K1 change the build**, not the code: one CI cycle each to prove, and N1 needs a real install-and-restore on a phone, which no agent can do.
- **The audit's own limits.** Two High findings (APP-CORE-001, -002) rest on how a phone's recogniser writes what it hears, which was not observed. One line in the app log of the recogniser's raw text for two cards settles both before a line of code is written.

## Open questions for the owner

- **Q0. Are these fixes in scope?** CLAUDE.md keeps bug fixes to decks and reviews and other bugs "wait for a contributor". Options: (a) the owner's agents do waves 0 to 2 (downside: tokens and attention away from the deck stream); (b) only wave 0 and wave 1, the rest become `direct-code` issues for contributors (downside: wave 2 waits); (c) all become issues (downside: the two High app bugs stay in the released app).
- **Q1. Japanese and Say** (APP-CORE-002). (a) Give kana cards their kanji spelling and accept every script when spoken (downside: 4,766 cards of content, by tool); (b) switch Say off for kana-only cards (downside: no speaking practice for most of the course); (c) leave it (downside: right answers marked wrong).
- **Q2. Other word orders in tiles** (APP-DECK-006). Today only the target's order and listed `alt_target`s are right, by a written rule. (a) Keep the rule and list the orders for the free-order languages (downside: content for thousands of cards); (b) for a language a native reviewer has flagged, accept any order of the same tiles (`kFreeOrderLanguages` exists for placement and is empty; downside: an order that changes the emphasis is accepted); (c) leave it.
- **Q3. Added decks in backups** (APP-LAYER-003): carry them, as private packages are carried (downside: larger backups), or say in the wiki that they are not.
- **Q4. Placed cards and badges** (APP-CORE-012): count a placed card for level, set and Master badges; or tell the learner to review placed words once; or leave.
- **Q5. Cloze capitals** (APP-CORE-007): keep German nouns capitalised (default if no answer: yes).
- **Q6. The oldest release that must keep reading `decks-live`** (APP-TOOLS-003): only the latest, or a named older one too.
- **Q7. Android's automatic backup** (APP-CROSS-002): the database only, or off.
- **Q8. Commit `pubspec.lock`** (APP-CROSS-003): yes or no.
- **Q9. The reviewer key in a saved backup** (APP-CROSS-004): leave it out, say so on the sheet, or leave as is.

Defaults the audit would take where the owner does not answer (CLAUDE.md, "Do not stop for confirmation"): Q5 fix; Q8 yes; Q9 leave as is; Q6 latest only, recorded in ADR-0052. Q0, Q1, Q2, Q3, Q4 and Q7 have no safe default.

## Proposed rule changes

Not made here (CLAUDE.md and AGENTS.md were not edited). For the owner to accept or not:

1. **AGENTS.md, Compile traps:** "A change to what `summariseLanguage` writes, or to a rule it reads, raises `LanguageSummary.format` in the same pull request; the golden test says when (APP-CORE-005)."
2. **AGENTS.md, rule 10's layout half:** "Ask `LanguageInfo.rightToLeft`, never `rtl`, for the direction of text." Better still, make the raw field private after A3.
3. **AGENTS.md, Failure modes table:** "Running `transcribe_decks.py --fix --all` on a language whose stress or vowel quality the spelling does not show: replaces checked IPA with a guess."
4. **CLAUDE.md, Git, PRs and CI:** if Q8 is yes, "A dependency changes only by a pull request that changes `pubspec.lock`."
5. **wiki/Deck-Format.md, Grading:** after A1, say that a spoken answer is compared without punctuation, and list the end marks by class instead of by character.
6. **wiki/Backup-and-Restore.md:** after Q3 and Q7, say what is and is not in a backup, and what Android does.

## Next step

Answer Q0. If the fixes are in scope: open one issue per work package of waves 0 and 1 with this page's row and the finding's section as its body, label each `direct-code` (every decision for them is made), and start D1 and A1.
