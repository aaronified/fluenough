# Audit: app core (`lib/core`)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 1.

Read on `main` at `72e2f0b4b` (2026-12-01), with `decks-live` at `f2b99dbb9` for the deck counts. Nothing was run but read-only scripts over the deck files; no test, no validator.

**What was read in full:** `grading/` (answer grader, canonical, diacritics, meaning rules, romanised, pair match, self grade), `scheduling/` (FSRS, session queue, deck sampling, script split, daily budget, reminder schedule, study hours), `progress/` (mastery, practice week, cloze), `achievements/` (evaluator, pacing, known history), `data/` (catalog snapshot, YAML tree, sentence bank, log JSONL time handling), `decks/` (language unit, app version, deck link, the index parser's entry points), `backup/zip_files.dart`, `updates/release_check.dart`. **Read in part:** `deck_index.dart`, `replay_snapshot.dart` (the stamp), `language_summary.dart`, `card.dart` (`modesIn`, `acceptedAnswers`). **Not read:** `placement/` (14,000 lines; only the free-order constant and the credit path), `review/` (reviewer tools), `deck_parser.dart` and the other parsers line by line, `fsrs_fit.dart`, `search/`, `speech/asr/`, `private/`.

**What held up.** FSRS matches its description (same-day formula, day counting in UTC days, clamps). The log import converts times to local. The zip reader bounds every offset and refuses unsafe names for packages. Deck links are `https` only, redirects are followed by hand, and replies are capped. The replay snapshot's stamp covers the log, the fits, the withdrawals and the skill map. These are not findings.

Severity: Critical (data loss or a crash for most learners), High (a feature gives wrong results for many), Medium (wrong in a real but narrower case, or a resilience gap), Low (rare, cosmetic or hardening). Confidence is in the finding being real as described.

---

## APP-CORE-001: a spoken answer with a comma inside it, or an unlisted end mark, is always marked wrong

- **Severity:** High. **Confidence:** High for the code path; Medium for how often a phone's recogniser returns punctuation (not checked on a device).
- **Evidence.** `lib/features/drill/drill_session.dart:1086` grades speech with no typo allowance:
  ```dart
  final grader = AnswerGrader(
    articles: deck.language.articles,
    typoDistance: 0,
    longTypoDistance: 0,
  );
  ```
  and `lib/core/grading/answer_grader.dart:266` (`_normalise`) removes punctuation only at the two ends, from a fixed list:
  ```dart
  RegExp(r'''^[¿¡"'(\[]+|[.,!?;:"')\]।॥。．，！？；：]+$''')
  ```
  A card's accepted answers for speaking are its raw `target` and `alt_target` (`card.dart:838`). So for `hi-4613` (सुनिए, स्टेशन कहाँ है?) the learner must be heard as `सुनिए, स्टेशन कहाँ है` with the comma. A recogniser that returns `सुनिए स्टेशन कहाँ है` gives: pass 1 not equal, pass 2 (diacritics, article) not equal, pass 3 allows 0 edits, so `AnswerOutcome.wrong`, grade 1.
  The same happens at the end of a sentence whose last mark is not in the list: the Arabic question mark `؟` (13 Persian and 13 Pashto first-phrase targets end in it), the Urdu full stop `۔`, the ellipsis `…`.
- **How many cards.** A read-only count of top-level card targets on `decks-live` with punctuation inside the sentence (block-style cards only, so an undercount): hi 87, bn 105, es 95, fr 130, ta 51, te 46, ja 49, zh 40, mr 27, de 12. Examples: `es-0110` (Hola, profesor, ¿dónde está el libro?), `fr-0268`, `de-4657`, `el-0019`, `ru-0022`.
- **Inconsistency that confirms it is unintended.** The Say result's own word comparison, `differingWords` in `lib/core/grading/heard_reading.dart`, trims the punctuation at each word's edges, so it would underline no word as different while the grade says wrong.
- **User impact.** A learner who says the sentence perfectly is told it is wrong, the pair is recorded as Again (a lapse), and the scheduler brings it back early. It also feeds the fitted FSRS parameters for Say.
- **Suggested fix.** In `AnswerGrader`, add `bool ignorePunctuation` (default false). When set, `_normalise` removes every Unicode punctuation character (`\p{P}`, `unicode: true`) that is not inside a word (keep an apostrophe or hyphen between two letters: `l'eau`, `aujourd'hui`, `c'est-à-dire`), then collapses spaces. Pass it from `_gradeSpoken` (and from `matchPair` in `pair_match.dart`, which builds the same kind of grader). Typed answers keep today's rule (see APP-CORE-003 for their end marks).
- **Test idea.** "A sentence said without its comma is right": `_gradeSpoken`-level test through a `DrillSession` with a `FixedSpeechEngine` answer `Hola profesor dónde está el libro` for `Hola, profesor, ¿dónde está el libro?` records grade 5; and "a different word is still wrong".
- **Risk of the fix.** Two targets that differ only by punctuation would grade the same when spoken; none should exist. Lojban's `.` and `,` rule is separate and must stay as it is.
- **Effort:** S. **Agent:** Sonnet (grader change with a design choice about word-internal marks). **Depends on:** none. Do with APP-CORE-003 in one pull request (same function).

## APP-CORE-002: Japanese words written in kana cannot be said right when the recogniser returns kanji

- **Severity:** High for Japanese learners with Say on. **Confidence:** Medium: the code path is verified; that Android's `ja-JP` recogniser returns 私 for わたし is general knowledge, not checked on a device here.
- **Evidence.** Most Japanese cards are kana only by decision (ADR-0053: "earlier cards stay kana"), for example `ja-0067` `target: "わたし"`, `reading: "watashi"`. `DrillSession._gradeSpoken` compares the recogniser's text with `target` and `alt_target` only, exact or diacritics folded. `_writtenAnswers` (`drill_session.dart:698`) adds the other script's spelling only when the learner writes in it, and a kana-only card has no kanji spelling to add. Nothing converts kanji to kana or compares readings.
- **User impact.** Say for Japanese marks right answers wrong for every word that has a usual kanji spelling, which is most of the vocabulary. The same class of problem exists for any language whose recogniser spells differently from the deck (Hindustani words the recogniser returns in English or with digits), but Japanese is systematic.
- **Suggested fix (needs an owner decision, see the master plan).** Options: (a) a deck key the grader already reads: let a kana-only card list its kanji spelling in `alt_target` or `target_scripts.han`, and make `_gradeSpoken` accept every script's spelling of the card whatever script the learner writes in (a small code change: build the spoken candidates from `card.target`, `card.altTarget` and all `card.targetScripts` values); content then fills the spellings. (b) Switch Say off for kana-only cards until they have a kanji spelling (`Card.modesIn` cannot see this; it would be a rule in `AppState._countsAsHeard` per card). (c) Leave as is and document it.
- **Test idea.** "A word said is right whichever script the phone writes it in": a card with `target: わたし` and `target_scripts: {han: 私}`, learner writing kana, recogniser answers 私, grade 5.
- **Risk.** Accepting every script's spelling is safe: they are the same word by construction.
- **Effort:** S for the code, L for the content. **Agent:** Sonnet for the code; deck workers (Haiku) for the spellings, by tool where a dictionary gives them. **Depends on:** owner decision Q1.

## APP-CORE-003: typed answers keep the Arabic question mark, the Urdu full stop and the ellipsis as letters

- **Severity:** Medium. **Confidence:** High.
- **Evidence.** The same list in `_normalise` (`answer_grader.dart:274`). The deck format says "strip terminal punctuation" (wiki Deck-Format, Grading, step 4). `؟` (U+061F), `۔` (U+06D4), `،` (U+060C), `…` (U+2026), `‽`, the Armenian and Ethiopic marks and the guillemets are not in it. With `target: "تو اینجا هستی؟"` and the answer typed without `؟`, pass 1 and pass 2 fail and pass 3 finds distance 1: `closeTypo`, shown as a near miss to self-judge and recorded as Hard (3) at best, instead of exact (5). For a target shorter than 3 letters plus the mark, it is wrong outright.
- **User impact.** Persian, Pashto and Hindustani in the Urdu script: right answers are called typos. Small today (26 targets found), growing with those courses.
- **Suggested fix.** Replace the two hand lists with Unicode classes: leading `[\p{Ps}\p{Pi}\p{Po}]+` limited to marks (or simply `^[\p{P}\s]+|[\p{P}\s]+$` with `unicode: true`), keeping the Lojban branch before it. Keep a trailing apostrophe that belongs to a word (Toki Pona and Hawaiian okina are letters `ʻ`, category Lm, so they are safe; ASCII `'` at the end is already stripped today).
- **Test idea.** Extend the existing group "a sentence-final mark is not part of the answer (#130)" in `test/grading_test.dart` with `؟`, `۔` and `…`, both ways round.
- **Risk.** A target that is only punctuation (the Greek deck has a card whose target is `·`; script decks teach marks) must still be answerable: when stripping leaves nothing, compare the unstripped text. Add that guard and a test for it.
- **Effort:** S. **Agent:** Sonnet (one pull request with APP-CORE-001).

## APP-CORE-004: one bad file entry in the deck index refuses the whole index

- **Severity:** Medium (resilience; the blast radius is every installed app at once). **Confidence:** High.
- **Evidence.** `lib/core/decks/deck_index.dart:821`:
  ```dart
  final files = <IndexFile>[
    for (final file in _list(json['files'])) parse(file),
    for (final file in _list(json['script_guides'])) parse(file),
    for (final file in _list(json['situations'])) parse(file),
  ```
  and `media` the same. `IndexFile._parse` throws `FormatException` for a path that does not match `_filePath` (`^decks/[a-z]{2,3}/(?:[a-z]{2,3}/)?[a-z0-9]+(?:-[a-z0-9]+)*\.yaml$`) or `mediaPathPattern` (`.opus` and `.webp` only), a bad size or a bad hash. The exception leaves `IndexLanguage._parse` and `DeckIndex.parse`. The newer keys (`shelves`, `topics`, `fonts`, `shared_media`) are read with a `try` per entry and a `problems` line; the older ones are not.
- **How it fails.** `decks-live` gains a file the pattern does not allow (a third folder level, an underscore, an image in another format) or a language entry with a bad `code`. Every app, of every version, then fails to read the index: no download, no update, for all languages, until `decks-live` is fixed. The CI check "Released app reads the decks" reads the sample fixture with the latest release only (see APP-TOOLS-003), so it would not catch it.
- **Suggested fix.** In `IndexLanguage._parse`, read `files`, `script_guides`, `situations` and `media` entry by entry in a `try`, adding `'$code: a file entry was left out: $e'` to `problems` (the field exists). In `DeckIndex.parse`, read each language in a `try` and add a problem line for one that cannot be read, instead of throwing; keep throwing only for "not JSON", "no version" and `IndexTooNewException`. The downloader already logs `problems`.
- **Test idea.** "An index with one unreadable file still gives the other files and the other languages", and "the problem is named for the log".
- **Risk.** A language missing one file would download without it: a deck whose English layer is skipped shows as broken. That is the behaviour of the newer keys already, and better than no index. Checked: a skipped entry deletes nothing from the phone, because `changesFor` removes a file only when another file of the same role is listed (`deck_index.dart:1119`).
- **Effort:** S. **Agent:** Sonnet. **Depends on:** none (APP-LAYER-010 gains from it).

## APP-CORE-005: nothing forces `LanguageSummary.format` to be raised when a summary's content changes

- **Severity:** Medium (latent since #1798; no stale value exists today). **Confidence:** High.
- **Evidence.** #1798 removed the app version from the cache checks (`lib/app/language_unit_job.dart:173`):
  ```dart
  bool _stampIs(SummaryStamp stamp, String digest) {
    return stamp.format == LanguageSummary.format && stamp.filesDigest == digest;
  }
  ```
  A summary is worked out by app code from the parsed decks (`summariseLanguage`, same file, line 341): which cards are heard as forms, which decks are adult, the B1 units, the credits, the voice sample, the IPA symbols. Any future change to one of those rules, or to a parser that feeds them, changes what a fresh summary would say, while the kept one is still accepted because the files did not change. The loaded catalog itself is always parsed fresh, so the summary and the catalog would disagree: the skill map (built from summaries, and part of the replay stamp), the language lists, counts on the picker and the Sources page.
  The snapshot (`CatalogSnapshot.format`) is safer: it holds YAML trees, which depend only on the `yaml` package; a major bump of that package is the only risk.
- **How it fails.** A release changes `Card.hearsForm` (or `isAdultDeck`, or `B1Unit` counting) and forgets the number. Learners who update keep the old summary for every language whose files have not changed since; a hidden adult deck stays listed, or a letter's Hear is credited to the wrong skill, until a deck update happens to touch that language.
- **Suggested fix.** A guard test, not more code: `test/language_summary_test.dart` gets "the summary of the sample language is the one kept for format N": it summarises `test/fixtures/sample-decks`, encodes it without the stamp, and compares it with a golden file named for the format (`test/fixtures/summary-golden-4.json`). Changing a rule changes the output, the test fails, and its message says: raise `LanguageSummary.format` and write the new golden file. Add the same sentence to AGENTS.md's compile traps (proposed rule change, master plan).
- **Test idea.** As above; it is the fix.
- **Risk.** The golden file churns when the sample decks change; keep the fixture small and say so in the test's message.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** none.

## APP-CORE-006: Today's known-card sampling can hit a null deck entry

- **Severity:** Low. **Confidence:** Medium (the path exists; the state that reaches it is rare).
- **Evidence.** `lib/core/scheduling/session_queue.dart:377`:
  ```dart
  final count = sampleCount(
    <FsrsState>[for (final i in items) i.state!],
    byDeck[deck]!,
  ```
  `byDeck` is filled from `card.modesIn(...)` called **without** `siblings`, and with `sampleModes ?? modes`; the due items come from `pairsOf`, which calls `modesIn` **with** `siblings` and with `modes`. `modesIn` adds `grammar` and `grammarUnderstood` to a word that has sibling forms (`card.dart:745`). So a due, known pair in a sibling-given grammar mode, in a deck where no pair has a state in any mode the no-siblings call allows (the learner switched the word skills off after learning the forms, or the deck's only states are in modes now switched off), gives `byDeck[deck] == null` and a null-check error while Today builds its session.
- **User impact.** Today would fail to build for that language until the state changes. Unlikely, but the failure is total when it happens.
- **Suggested fix.** `byDeck[deck] ?? const <FsrsState>[]`, and pass `siblings: siblingsOf?.call(card) ?? const <Card>[]` in the `byDeck` loop so that the two calls agree.
- **Test idea.** "A deck whose only reviewed skill is a word's forms is still sampled": one card with a sibling, a known due grammar state, no other state, `sampleKnown: true`; the queue builds and holds the item.
- **Risk.** None beyond the count of samples changing by the pairs now seen.
- **Effort:** S. **Agent:** Haiku (two-line edit, fully specified) with the test written by Sonnet, or Sonnet for both.

## APP-CORE-007: a cloze shows its words in lowercase, which is a spelling mistake for German nouns

- **Severity:** Low. **Confidence:** High that it happens; whether it is wanted is the owner's call.
- **Evidence.** `lib/core/progress/cloze.dart:44`: `clozeKey(word) => word.replaceAll(_edgeMarks, '').toLowerCase()`, used for the answer and for every option (`ClozeView.answer`, "in lowercase, so that a capital never shows where a word goes"), and `filled(word)` puts the lowercase word into the sentence. For German (`de`, built to A1) every noun is capitalised by rule: the options read `hund`, `haus`, and the filled sentence reads `Ich habe einen hund.`
- **User impact.** German learners are shown, and choose, misspelled nouns. Other languages lose only the sentence-initial capital, which is the intent.
- **Suggested fix.** Keep case for comparison only: compare with `clozeKey`, but show each option as its card's `target` is written, and the answer as the card's `target` when the gap is not the first word of the sentence (so that position is still not given away), lowercase otherwise unless the card's own target is capitalised.
- **Test idea.** "A German noun keeps its capital in the options and in the filled sentence; a sentence's first word does not give itself away".
- **Risk.** A capital can hint at a proper noun; acceptable, the deck writes it so.
- **Effort:** S. **Agent:** Sonnet. **Depends on:** owner decision Q5 (or decide: fix).

## APP-CORE-008: a version with a number too long for an `int` throws while the index is read

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `lib/core/decks/app_version.dart:13`: `int.parse(match.group(i)!)` after `^(\d+)\.(\d+)\.(\d+)$`. `cleanMinApp` is documented as "a bad value costs the requirement and never the index", but `min_app: "0.99999999999999999999.0"` matches the pattern and `int.parse` throws `FormatException`, which leaves `IndexFile._parse` (see APP-CORE-004). `release_check.dart:154` does this correctly with `int.tryParse`.
- **Suggested fix.** `int.tryParse`, returning null from `parseAppVersion` when any part is null.
- **Test idea.** "A `min_app` that is not a real version is no requirement": the index with that value still parses.
- **Effort:** S. **Agent:** Haiku. **Depends on:** none.

## APP-CORE-009: the sentence bank's schema check passes a schema that is not a whole number

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `lib/core/data/sentence_bank.dart:232`: `if (schema is int && schema > supportedSentenceBankSchema)`. A file with `schema: "2"` (quoted, as AGENTS.md rule 2 pushes authors to do) or `schema: 2.0` is read as schema 1. Also `_letters(tiles.join()) != _letters(target)` compares without `canonical()`, so tiles typed in decomposed form against a precomposed target drop the answer (to `problems`, quietly).
- **Suggested fix.** Read the schema as `int` or as a string of digits; refuse anything else. Run both sides of the tiles check through `canonical()` from `grading/canonical.dart`.
- **Test idea.** "A bank of a later schema written as text is refused"; "tiles spelled with a combining mark make up a precomposed target".
- **Effort:** S. **Agent:** Haiku for the schema; Sonnet if the canonical import is added. **Depends on:** the validator must agree (APP-TOOLS-007).

## APP-CORE-010: placement credit merged from another phone's log can count as an answer the learner gave

- **Severity:** Low. **Confidence:** Medium (reasoned from the code; needs two devices to see).
- **Evidence.** `lib/core/models/review_event.dart:97`: `bool get isPlaced => before == null && hasCreditShape;`. Credit is a grade 5 with no elapsed time and no answer. `MemoryProgress.importLog` merges an imported log by time (`inTimeOrder`). If phone B placed a word that phone A had already answered earlier, the merged replay gives the credit a `before`, so it is no longer `isPlaced`: `KnownHistory` and `evaluateAchievements` count it as an answer (answer totals, a streak day, and `leavesKnown` is true because no time passed since `before`... only when `before` was reviewed at least a day earlier and recall was 85% or more), and `Fsrs.ratingOf(5, rated: true)` schedules it as Easy.
- **User impact.** After merging two phones' logs, a few words may show as known, and a day as practised, by credit alone.
- **Suggested fix.** Use `hasCreditShape` alone for "is no answer" in `achievement_evaluator.dart` (`_countAnswers`, `firstLesson`) and in `KnownHistory.of` (skip, or never let it set `known`), and decide whether the replay should skip a credit whose pair already has a state (it is what `creditPlacement` does at write time: "A pair that already has a review keeps it").
- **Test idea.** "Credit that lands after a real answer, in a merged log, is not an answer": no streak day, no answer count, schedule unchanged.
- **Risk.** A self-rated Easy answered in zero milliseconds has the credit shape; the drill never records zero elapsed for a shown card, but confirm in `DrillSession.rate`.
- **Effort:** M. **Agent:** Sonnet. **Depends on:** none.

## APP-CORE-011: the diacritic table does not fold Greek accents or Cyrillic ё

- **Severity:** Low. **Confidence:** High.
- **Evidence.** `lib/core/grading/diacritics.dart` is a hand table of Latin letters plus named combining marks. After `nfc()`, Greek `έ` is U+03AD, which is not in it; neither is `ё` (U+0451) or `й`. Typing `καλημερα` for `καλημέρα` therefore fails pass 2 and reaches pass 3 as an edit: "near miss" to self-judge (Hard) instead of "right, mind the accent" (Good); a word of one or two letters (`ή`, `ώς`) is wrong outright. Greek and Russian are built to A1 on `decks-live`.
- **Suggested fix.** The app already ships NFC data (`lib/core/review/nfc_data.dart`, with canonical decompositions). In `foldDiacritics`, for a letter the table does not list, decompose it canonically and drop the combining marks (general category Mn) when its base letter is Latin, Greek or Cyrillic; leave every other script alone (Indic vowel signs are Mn or Mc and must stay). Keep the table for the letters that fold to something else (`ß`, `æ`, `ḫ`).
- **Test idea.** "A Greek word typed without its accent is right, flagged"; "й is not folded to и" (decide: `й` and `ё` are separate letters in Russian; fold `ё` only, as Russians themselves write `е`).
- **Risk.** Folding too much: Greek `ϊ` versus `ι` changes a word rarely; flagged-correct is the right outcome.
- **Effort:** S. **Agent:** Sonnet.

## APP-CORE-012: with "No reviews" after placement, level and set badges can never be earned

- **Severity:** Medium (needs an owner decision). **Confidence:** High for the rule; the reachability was reasoned, not run.
- **Evidence.** Placement credit "counts for nothing" in achievements by decision (Plan-Achievements, Evaluator), and `KnownHistory` makes a card known only by an answer that has a state before it (`leavesKnown`, `progress/mastery.dart:32`: `e.before != null`). A level badge needs every card up to its mark known (`achievement_evaluator.dart:149`, `_allKnown(def, facts.cardIdsUpTo(mark))`), and a deck-set or Master badge every card of its decks. With the course's placed-review choice `PlacedReview.setInStone` ("No reviews: the placed pairs count as known and wait for nothing", `scheduling/placed_review.dart:10`), `SessionQueue.build` never offers a placed pair (`session_queue.dart:280`). So the cards placement credited are never answered, never "known" to the evaluator, and the A1 badge, and every set that holds a placed deck, stays locked for good, however far the learner goes. With the default `spotCheck` the cards come back a few a day and the badge is reachable, slowly.
- **User impact.** A learner who tested out of A1 and chose not to review it sees A1 locked on the achievements page while studying A2.
- **Suggested fix (owner decides).** (a) Count a placed card as known for level, set and Master badges, dated at the placement, and keep "counts for nothing" for streaks, answer counts and word counts; or (b) leave the rule and say on the badge sheet that placed words must be reviewed once, with a button that starts that review (a deck-page revise is allowed for placed words already); or (c) leave as is.
- **Test idea.** "A learner placed past A1 who keeps studying can earn the A1 badge" (whichever way is chosen).
- **Effort:** S for (a), M for (b). **Agent:** Sonnet. **Depends on:** owner question Q4.

---

## Checked and not a finding

- **Other word orders in word-order tiles.** `DrillSession.checkOrder` accepts the target's order and each `alt_target` only; `kFreeOrderLanguages` in `placement/item_generators.dart` is empty by a written rule ("a language is only listed here when no reordering of a sentence's words reverses who does what"). This is decided, not a bug. The cost is real, though, for Telugu, Hindustani, Russian and Sanskrit: a correct sentence in another order is recorded as Again. It is raised as owner question Q2 in the master plan, with the content count from the decks audit (APP-DECK-006).
- **A card missed stays out of the session.** "Again is not re-queued" (`session_queue.dart`, class comment) is decided.
- **Typo tolerance in CJK and kana.** One wrong character in a three-character word is a near miss, as one wrong letter is in Latin. AGENTS.md lists "making the grader stricter" as a failure mode; left alone.
- **`sampleCount` and a miss at 22:00 answered right at 21:00 the next day** counts as "failed today" because days elapsed are whole 24-hour days. Follows from the documented day counting; negligible.

## Not verified, and what would settle it

- APP-CORE-001 and -002 on a device: say `es-0110` and `ja-0067` with Say on and read the Say result. A log line of the recogniser's raw text would settle both in a minute (the log already has speech entries).
- Whether any language's recogniser returns end punctuation by default (then terminal marks matter for Say as well).
- `placement/` was not audited beyond the credit path; its simulation gates run in CI.
