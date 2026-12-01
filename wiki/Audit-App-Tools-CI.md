# Audit: tools and CI (`tools/`, `.github/`)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 4.

Read on `main` at `72e2f0b4b`, and `decks-live`'s own `.github/workflows/ci.yml` and `.github/actions/main-tools/action.yml` at `f2b99dbb9`. The only thing run was `tools/transcribe_decks.py --check` (read-only) over ten small languages extracted from `decks-live`. No test, no validator, no `deck_index.py`.

**What was read:** `ci.yml` on both branches, `tests-only.yml`, the outline of `release.yml`, the action pins and triggers of all thirteen workflows, the sentence-bank checks and the language-block checks of `validate_decks.py`, the header and options of `transcribe_decks.py`, `phonetic_languages.yaml`'s header, `tools/release_reader/release_reader_test.dart`. **Not read:** the other 10,000 lines of `validate_decks.py`, `transcribe.py`'s engines (6,866 lines), `deck_index.py`, `review_bot.py`, `mail_to_issues.py`, `prepare_release.py`, `brand_android.py`, the readme generators, `pages.yml`, `asr-export.yml`.

**Known gaps, not reported again** (the brief names them): hyphenated words and Swahili prenasal IPA in the validator; in the engines, older cards with hand-written `ipa`, Italian e and o openness, Russian stress, the Korean reading `ttatteuthada` against `ttatteutada`. The counts measured for them are in APP-TOOLS-001 and in the decks page.

**What held up.** The gates run `if: always()` and fail on a skipped or cancelled job. `decks-live`'s "Released app reads the decks" builds this change's own index and reads the real decks with the latest release's code, and the index job runs `--strict-released`. `tests-only.yml` validates its file list against a pattern before use. The release workflow checks the tag against `pubspec.yaml`, checks the APK's signature and removes the signing material in an `always()` step.

---

## APP-TOOLS-001: `transcribe_decks.py --fix --all` would replace correct IPA with the engine's guess in languages the engine cannot know

- **Severity:** Medium (a tool hazard: one command, hundreds of wrong values, and CI would pass). **Confidence:** High.
- **Evidence.** `--fix --all` rewrites "every difference" between the stored `reading` and `ipa` and what `transcribe.py` computes. Only two classes are left alone: text not in the deck's script, and a suffix (`_unsafe`, `transcribe_decks.py:225`). There is no per-language switch. Measured with `--check` on `decks-live` (2026-11-28):

  | Language | Entries that differ | What differs |
  |---|---|---|
  | ru | 760 (219 of them readings) | Stress the spelling does not show: stored `strɐˈna`, computed `ˈstranə`; stored `ʊˈʐɛ`, computed `ˈuʐə`. The stored values are the right ones. The 219 reading differences are a capital letter (`eto noga.` against `Eto noga.`). |
  | it | 581 | Open and close e and o: stored `ˈnɔno`, computed `ˈnono`. |
  | de | 246 | Vowel length the spelling does not show: stored `ˈbyːçɐ`, computed `ˈbʏçɐ`. |
  | fa | 62 (+1 unreadable) | See APP-DECK-003: here the stored side is the inconsistent one. |
  | id | 34 | See APP-DECK-003. |
  | nl | 13 | Phrase stress. |
  | pl | 9 | Stress exceptions: stored `ˈfizɨka`, computed `fiˈzɨka`. |
  | ko | 6 | The known `ttatteuthada` reading. |
  | sw, el | 0 | Agree. |

  The validator cannot tell `strɐˈna` from `ˈstranə`, so a run of `--fix --all decks/ru ru` would pass every check. CLAUDE.md tells deck workers that IPA is "written by the tools of that plan, never by hand", which makes reaching for `--all` natural.
- **Suggested fix.** A per-language entry in `tools/phonetic_languages.yaml` (or a small table in `transcribe_decks.py`): `lexical: ["stress"]`, `["vowel-quality"]`, `["length"]`. With any of these, `--fix --all` exits 2 with "the engine cannot know <what> for <lang>; fix the listed cards by id", unless `--force-lexical` is given. `--check` prints the count of lexical-only differences apart from the others (compare the two values with stress marks, `ː` and the e/ɛ o/ɔ pairs folded), so that the real differences stand out.
- **Test idea.** "The tool refuses to rewrite every Russian value at once", and "a difference that is only stress is counted apart".
- **Risk.** None to the decks; the tool only becomes harder to misuse.
- **Effort:** S. **Agent:** Sonnet.

## APP-TOOLS-002: third-party actions are pinned by tag in jobs that hold the signing key and a write token

- **Severity:** Medium (supply chain; nothing is wrong today). **Confidence:** High.
- **Evidence.** `release.yml` runs `subosito/flutter-action@v2` and `softprops/action-gh-release@v3` in the job that restores `KEYSTORE_BASE64` and has `contents: write`. A tag can be moved by whoever controls the action's repository; a moved `v2` runs with the workspace that the keystore is then written into. The same tags are used in eleven other places. `actions/create-github-app-token@v2` handles the bot's private key in `feedback-mail.yml` and `reviewer-revocation.yml`.
- **Suggested fix.** Pin every third-party action (not `actions/*`, which GitHub owns, though pinning those too is harmless) to a full commit SHA with the version in a comment: `uses: subosito/flutter-action@<sha> # v2.x.y`. Start with `release.yml`. Same change on `decks-live`'s `ci.yml`, by hand (it is not overlaid).
- **Test idea.** `tools/test_review_bot.py` already reads the workflow files; add "every action from outside `actions/` is pinned to a commit".
- **Effort:** S. **Agent:** Haiku (mechanical, with the SHAs given by the architect).

## APP-TOOLS-003: only the latest release is checked against a deck change

- **Severity:** Low (accepted so far; raised because APP-CORE-004 makes the failure total). **Confidence:** High.
- **Evidence.** Both CIs take `git tag --list 'v*' --sort=-v:refname | head -n 1`. A phone on an older release reads the same `decks-live`. `min_app` (ADR-0052) keeps new files from old apps, but a change to the index itself (a new key under `files`, a path of a new shape) is read by every app, and an app refuses the whole index for one entry it cannot read (APP-CORE-004).
- **Suggested fix.** Run the reader for the latest release and for the oldest release still supported (a matrix of two tags; the owner names the oldest), or record in ADR-0052 that only the latest is supported for deck updates. After APP-CORE-004 ships, apps from that release on lose one entry, not the index.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** owner question Q6.

## APP-TOOLS-004: `decks-live`'s CI checks an app snapshot that nothing updates

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `decks-live` is "a snapshot copy of the repo with its own history" (CLAUDE.md); its `lib/app/app_info.dart` says version `0.8.6`. Its `ci.yml` runs `python3 tools/check_ui_strings.py lib/` in "Decks: validate". The overlay action checks out `tools assets test` from main, not `lib`, so main's current checker runs over the 0.8.6 `lib/`. The day the checker gains a rule that old code breaks, every deck pull request fails "Validate decks" for a reason no deck change can fix.
- **Suggested fix.** Remove the `check_ui_strings.py` step from `decks-live`'s `ci.yml` (main checks the real `lib/`). Longer term, #1677 (a decks repository of its own) removes the snapshot.
- **Effort:** S. **Agent:** Haiku (one step removed, on `decks-live`, through a pull request there).

## APP-TOOLS-005: one workflow uses older action versions

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `asr-export.yml` uses `actions/checkout@v4`, `actions/setup-python@v5` and `actions/upload-artifact@v4`; every other workflow uses `@v7`, `@v7` and `@v7`.
- **Suggested fix.** Bring it in line, in the same pull request as APP-TOOLS-002.
- **Effort:** S. **Agent:** Haiku.

## APP-TOOLS-007: a bank sentence's grammar steps are not checked against any course

- **Severity:** Low (the feature is not built yet: #317 to #321 are open). **Confidence:** Medium.
- **Evidence.** `check_sentence_bank_file` (`validate_decks.py:9609`) checks that each `steps` entry is a lowercase id, and `lib/core/data/sentence_bank.dart` calls them "ids of the courses' grammar steps", but nothing compares them with the step ids a path defines. A misspelled step would never unlock its sentence, silently. The app and the validator agree on the rest (the type tags, the difficulty range, the 20 tiles, tiles making up the target without spaces and punctuation, each order a rearranging); they differ in that the validator demands `schema: 1` exactly while the app reads any schema that is not a larger whole number (APP-CORE-009).
- **Suggested fix.** When the drill is built (#320), have the validator collect the grammar step ids of every path and warn for a bank step no course has; make both sides read the schema the same way.
- **Effort:** S. **Agent:** Sonnet, with #320.

## APP-TOOLS-009: the validator does not ask a right-to-left language to say so

- **Severity:** Low (the app fix in APP-UI-001 is what matters). **Confidence:** High.
- **Evidence.** `validate_decks.py:1297` only checks that `rtl`, when present, is a boolean. Persian, Pashto and Yiddish have a right-to-left `script` and no `rtl: true`; released apps read the raw flag in four places (APP-UI-001).
- **Suggested fix.** After APP-UI-001 ships: nothing needed. Before then, or for apps already installed: add `rtl: true` to the language blocks of `fa`, `ps` and `yi` on `decks-live` (a deck change, no release), and make the validator require it when `script` is one of `arabic`, `perso_arabic`, `shahmukhi`, `hebrew`, `thaana`, `syriac`, `nko`, `adlam` (the app's `rtlScripts`; read the rest of that set in `lib/core/models/deck.dart:84`). This is the fastest way to fix the tiles for learners on 0.13.2.
- **Effort:** S. **Agent:** Haiku for the three language blocks (every file of the three languages carries the block: a find-and-replace, on a deck branch), Sonnet for the validator rule.

---

## Not verified

- Whether `mail_to_issues.py` and `review_bot.py` treat mail and issue text as data everywhere (they run with a write token on `workflow_run`); not read.
- `prepare_release.py` and the What's new headline rule against the current CHANGELOG; not read.
- The README markers test (#1780) and the readme generators; not read.
