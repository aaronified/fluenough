# Audit: UI (`lib/features`, `lib/ui`, `lib/l10n`)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 3.

Read on `main` at `72e2f0b4b`. Nothing was run, and nothing was drawn: this stage is a code read and pattern scans, with no device, emulator or screenshot. What only a screen can show is listed at the end as not covered.

**How it was done.** `lib/features` and `lib/ui` are about 100,000 lines in 500 files, so they were scanned for patterns, and the hits read: left and right layout (36 hits, none a bug), the direction given to right-to-left text (48 uses), icon buttons without a tooltip (48 buttons, all have one), tappable areas without a label (15 hits; the five read are labelled by a `Semantics` around them), controllers, timers, subscriptions and listeners created against those released (every file balances once read), heavy work in `build` (`buildSession`, `courseView`, `countsFor`, mastery and hours: all behind `memoCourse`, `derived`, a page's own cache or the session cache), and the translation files. **Read in full:** `drill_page.dart` (lifecycle), `cloze_drill.dart`, `rearrange_drill.dart` (direction), `answer_field.dart`, the rearrange and spoken-answer parts of `drill_session.dart`, the restore parts of `backup_section.dart`. **Not read:** most pages.

**What held up.** `use_build_context_synchronously` is in the lint set CI runs (`flutter_lints`), so the 64 places a scan flagged as "context after await" were sampled and are guarded or on another branch. Layout uses the directional classes throughout. Only English ships (`app_en.arb`, 3,347 keys), so there is no translation to be out of step. The Decks and Today patterns fixed in #1798 do not recur elsewhere in a form the scan could find.

---

## APP-UI-001: Persian, Pashto and Yiddish word tiles are laid out left to right

- **Severity:** High for those courses. **Confidence:** High.
- **Evidence.** `LanguageInfo` has two answers to "right to left" (`lib/core/models/deck.dart:46`):
  ```dart
  final bool rtl;
  bool get rightToLeft => rtl || rtlScripts.contains(script);
  ```
  The doc comment says why: Hindustani's Perso-Arabic "runs right to left though its deck is not marked". On `decks-live` only Hebrew's language block says `rtl: true`; Persian (`{ code: "fa", ..., script: "perso_arabic", tts: "fa-IR" }`), Pashto (`script: "perso_arabic"`) and Yiddish (`script: "hebrew"`) do not. For them `rtl` is false and `rightToLeft` is true. `LanguageInfo.inScript(other)` returns `this` unchanged when `other` is the language's first script, so it does not repair the flag either. Four places read the raw flag:
  - `lib/features/drill/rearrange_drill.dart:53`: `final direction = !latin && writing.rtl ? TextDirection.rtl : TextDirection.ltr;` (the word-order tiles of every review and lesson);
  - `lib/features/placement/v3_question_view.dart:251` (Find my level's tiles) and `:271` (its typed answer field);
  - `lib/features/placement/placement_questions.dart:330` (the older placement's tiles);
  - `lib/ui/widgets/target_text.dart:455`: `text: language.rtl ? '$_rli$found$_pdi' : found` (a quoted word inside a note or a feedback line is isolated only when the flag is set).
  Everything else (`TargetText`, `AnswerField`, the cloze, the Say result, the grammar drill) uses `rightToLeft` and is right.
- **How it fails.** A Persian sentence asked as tiles: the first word the learner places sits at the left, the next to its right. The row then reads, right to left as Persian is read, in reverse order, while the grade (by order placed) says correct. The same comment in the file says this is what #619 fixed for Urdu; it stayed fixed only for a language whose right-to-left script is its second.
- **User impact.** Sentence tiles in Persian, Pashto and Yiddish show the sentence backwards; a quoted word with punctuation beside it can show its marks on the wrong side.
- **Suggested fix.** Replace `.rtl` with `.rightToLeft` in the four files (five lines). Optionally make the validator ask for `rtl: true` on a language block whose `script` is one of the right-to-left scripts, so that old apps are right too (APP-TOOLS-009).
- **Test idea.** "A sentence of a language whose first script runs right to left is put in order from the right": a deck with `script: perso_arabic` and no `rtl`, a rearrange item; the `Wrap` of tiles has `TextDirection.rtl`.
- **Risk.** None seen: `rightToLeft` is `rtl ||`, so nothing that was right-to-left stops being so.
- **Effort:** S. **Agent:** Haiku (five named lines, no judgement) with the test by Sonnet, or Sonnet for both.

## APP-UI-002: a language whose unit failed to load looks like a language with nothing in it

- **Severity:** Medium. **Confidence:** Medium (the code path is clear; when a unit load fails in practice was not established).
- **Evidence.** `AppState.isLanguageReading` (`lib/app/app_state.dart:3134`) is "Never true ... for a unit that failed", and `_ensureShownLoaded` does not read a failed unit again ("A unit that failed is not read again until `ensureLoaded` asks"). No file in `lib/features` or `lib/ui` reads `LoadPhase.failed` or `LanguageLoad.message` (a search finds none); every screen asks only `isLanguageReading` (17 places) and otherwise draws its content. With the unit not loaded, `decksOf(language)` is empty, so Today, Decks and Progress draw their empty states. The whole-catalog failure has a "Try again" (`AppState.reload`, `DrillPage._retry`); the per-language one, the default since ADR-0062, has none.
- **How it fails.** `CatalogSet._load` throws (the worker could not read the language's files, or ran out of memory on a large language); the log gets "Reading the te decks failed"; the learner sees a course with no units and nothing due, and nothing on screen says why or offers to try again. Switching to another language and back does not retry, because the phase is `failed`, not `notLoaded`.
- **Suggested fix.** In `LanguageUnitLoader` (`lib/ui/widgets/language_unit_loader.dart`), which already wraps the screens that need a unit: when `state.languageLoad(code).phase == LoadPhase.failed`, draw the catalog-failed panel with "Try again", which calls `deckCatalog.catalogSet.invalidate(code)` then `state.ensureLoaded(code)`. Today and Decks, if they do not use the loader, get the same check.
- **Test idea.** "When a language cannot be read, its screens say so and offer to try again; trying again reads it."
- **Effort:** M. **Agent:** Sonnet. **Depends on:** none.

## APP-UI-003: a cloze writes German nouns in lowercase

The display side of APP-CORE-007 (`ClozeDrill` shows `view.filled(...)` and the options as `ClozeView` gives them). Fix there; no separate UI work.

## APP-UI-004: the backup list and the restore question can show different review counts

- **Severity:** Low. **Confidence:** High.
- **Evidence.** The list row shows the manifest's count (`backup_section.dart:430`, `backup.info.reviews`), the restore question the parsed log's (`backup_section.dart:237`, `backup.reviews.length`). They differ exactly in the case of APP-LAYER-002 (a backup that lost its log shows "1,234 reviews" in the list and 0 in the question).
- **Suggested fix.** None beyond APP-LAYER-002, which refuses such a file.

---

## Not verified, and what would settle it

- **Typing with a composing keyboard.** `AnswerField` sets `autocorrect: false` and `enableSuggestions: false` (`lib/ui/widgets/answer_field.dart:109`). On Android that asks the keyboard for no suggestions. Keyboards that type by choosing from candidates (pinyin for Chinese, romaji for Japanese, Latin-to-Devanagari transliteration layouts) may show no candidate bar under that flag, depending on the keyboard. Check on a phone: Chinese Write with Gboard pinyin, Japanese Write with Gboard romaji, Hindustani Write with the "Hindi (transliteration)" layout. If one fails, set `enableSuggestions` true for languages whose script is `han`, `kana` or typed by transliteration.
- **Text at 1.4x, the two themes, contrast.** Nothing was drawn. The layout tests in CI are the check; `DrillFrame`'s top bar is the one fixed height (64) found around text, and its text is one tabular number.
- **Screen readers.** Labels exist where the scan looked; whether the reading order of a drill is sensible was not walked.
- **Complex scripts.** Line heights are set per direction (`TargetSizes.rtlHeight`); clipping of stacked Telugu or Khmer marks, and sitelen pona ligatures, need eyes on a phone.
- **Back navigation.** `DrillPage` asks before ending a session and pops with `maybePop`; deep links and the reminder's tap were not traced.

## Not covered

Every page not named above, in particular the reviewer's screens (`lib/features/review`, 14,000 lines), the language picker, onboarding, the Voices page (#842 plans its redesign), the situations editor and the private-package pages.
