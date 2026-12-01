# Audit: deck content integrity (sample)

Source of truth: this wiki page. Part of [Plan: App Bug Audit](Plan-App-Bug-Audit), stage 5.

Read from `decks-live` at `f2b99dbb9` (2026-11-28); the branch has moved since (`cd4de8f3b` on 2026-12-01), so the newest merges are not in these numbers. The deck files were read from git and parsed with PyYAML by read-only scripts; `tools/transcribe_decks.py --check` was run over ten small languages. The validator and `deck_index.py` were not run. This is a structural sample, not a reading of the content: no meaning, note or translation was judged.

**Languages measured (28):** te, hi, bn, es, fr, ja, zh, mr, kn, as, gu, ta, sa, ko, ml, it, el, pl, sw, ru, de, fa, ps, id, nl, tok, yi, he. About 60,000 cards in 3,400 core decks.

## What is clean

In every language measured:

- every YAML file loads;
- no card id is defined in two core decks, and every id has the form `<lang>-NNNN`;
- every core deck has its English layer, every layer names a core that exists, and every card a core defines has an entry in the layer (the layer entries that are not the core's own cards are `ref` cards defined in another deck, which is by design, ADR-0018);
- every deck an `achievement_sets` entry names exists and is on the path (15 languages have sets, 14 to 32 each);
- `decks/te/te-sentence-answers.yaml` answers 127 of the bank's 282 sentences, every answer is for a bank sentence, every answer's tiles make up its target, and 20 list other orders.

So the validator and the reviews are doing their job on structure. The findings below are about content that passes the validator and still meets a bug in the app, or is inconsistent with itself.

---

## APP-DECK-001: three right-to-left languages do not say `rtl: true`

- **Severity:** High with APP-UI-001 (it is what makes the tiles run the wrong way); none once the app is fixed. **Confidence:** High.
- **Evidence.** Language blocks on `decks-live`: Hebrew `{ ..., script: "hebrew", rtl: true }`; Persian `{ code: "fa", ..., script: "perso_arabic", tts: "fa-IR" }`, Pashto `{ code: "ps", ..., script: "perso_arabic" }`, Yiddish `{ code: "yi", ..., script: "hebrew" }`: no `rtl`. Hindustani has six core decks whose block's script is `perso_arabic`, also without it.
- **Suggested fix.** Add `rtl: true` to those blocks (every file of `fa`, `ps`, `yi`, and the six `hi` files), by pull request to `decks-live`. This reaches installed apps without a release, so do it first; APP-UI-001 then makes the flag unnecessary, and APP-TOOLS-009 keeps it honest.
- **Effort:** S. **Agent:** Haiku deck worker (find and replace in named files).

## APP-DECK-002: 4,766 of 5,792 Japanese cards have no spelling a recogniser would return

- **Severity:** High with APP-CORE-002. **Confidence:** High for the count.
- **Evidence.** Cards of `decks/ja` whose `target` has no kanji and which carry neither `target_scripts` nor `alt_target`: 4,766 (for example `ja-0067` わたし). Of the 312 core decks, 273 are `script: "kana"` and 38 `script: "han"`.
- **Suggested fix.** Whichever option the owner picks in Q1. If spellings are added: `target_scripts.han` on the kana cards, from a dictionary by tool (the kanji decks already use the key the other way round).
- **Effort:** L. **Agent:** deck workers, after a tool written by Sonnet.

## APP-DECK-003: the first-word decks of Persian and Indonesian write IPA inconsistently

- **Severity:** Low. **Confidence:** Medium (the engine and the deck disagree; which is right was judged only for the examples below).
- **Evidence** (`transcribe_decks.py --check`, and counts of single-word cards):
  - **Persian**, 62 of 310 entries differ. Stress is marked on some words and not on others (`kuˈtʃæk` beside `pedæɾ`, `xɒːne`, `bozoɾg`, `kodʒɒː`: 14 single words with a stress mark, 8 without). A doubled consonant is missing (`fa-0115` بچه stored `bætʃe`, computed `bætʃˈtʃe`). `fa-0015`'s word چطور has a reading the Persian romanisation does not allow (`CannotRead: not a letter of the Persian reading: 'c'`). Two values use the ASCII `g` where the IPA letter is `ɡ` (`bozoɾg`).
  - **Indonesian**, 34 of 325: ASCII `g` (`ˈtiga`), a syllable dot in one word only (`ˈa.ir`), a glottal stop written in one word (`ˈmaʔaf`) that the engine does not write, and stress that differs on schwa-initial words (`ˈəmpat` against `əmˈpat`).
  - **Dutch**, 13 of 350: phrase stress (`tɔt ˈzins` against `tɔt zins`).
  - ASCII `g` inside `ipa` elsewhere: French 15 cards, Bengali 1. The app grades the two as one letter (`canonical.dart`), so this is appearance only.
- **Suggested fix.** These decks were written before their engines were merged (#1791, #1785, #1792 on 2026-12-01). Run `--check` per language, decide per difference class which side is right, fix the deck or the engine, and give the validator a rule that `ipa` holds no ASCII `g`. Do not use `--fix --all` blind (APP-TOOLS-001).
- **Effort:** M. **Agent:** Sonnet to triage the classes; Haiku deck worker for the listed edits.

## APP-DECK-004: stress marks are not all-or-nothing within a language

- **Severity:** Low. **Confidence:** Low (a count by a rough rule: single-word cards whose IPA is longer than four characters; a word of one syllable needs no mark, and those are counted here).
- **Evidence.** Single-word cards with a stress mark, and without: Russian 607 and 39, German 548 and 73, Polish 558 and 28, Persian 14 and 8, Dutch 13 and 2. Italian, Greek, Swahili, Spanish and Toki Pona mark every one.
- **What would settle it.** List the unmarked words of two syllables or more per language (the engines know syllables); if any exist, they are deck fixes.
- **Effort:** S to measure. **Agent:** Haiku.

## APP-DECK-005: how many cards the spoken-answer bug reaches

Data for APP-CORE-001 and APP-CORE-003, not a deck defect: punctuation is right in a sentence.

| Language | Cards | Targets with punctuation inside | Targets ending in a mark the grader keeps |
|---|---|---|---|
| zh | 4,484 | 297 | 1 (…) |
| es | 3,078 | 166 | 0 |
| fr | 3,130 | 124 | 10 (…) |
| sa | 2,661 | 116 | 0 |
| bn | 4,424 | 109 | 1 (…) |
| as | 2,772 | 105 | 1 (…) |
| hi | 3,499 | 91 | 0 |
| ja | 5,802 | 63 | 0 |
| ta | 3,271 | 53 | 0 |
| te | 3,104 | 49 | 1 (…) |
| gu | 3,107 | 49 | 0 |
| tok | 637 | 43 | 0 |
| kn | 2,644 | 38 | 1 (…) |
| mr | 2,952 | 28 | 0 |
| el | 952 | 22 | 0 |
| ml | 952 | 19 | 0 |
| de | 1,083 | 12 | 0 |
| fa | 50 | 0 | 4 (؟) |
| ps | 50 | 0 | 4 (؟) |

Card examples (the sentences under a card) are not counted; the earlier count of 13 Persian and 13 Pashto targets ending in ؟ included them.

## APP-DECK-006: almost no sentence lists another word order

Data for owner question Q2 (see "Checked and not a finding" in the core page): a word-order answer is right only in the target's order or an `alt_target`'s.

| Language | Cards of three words or more | With an `alt_target` |
|---|---|---|
| ja | 1,301 | 0 |
| hi | 1,190 | 14 |
| bn | 1,177 | 18 |
| mr | 1,102 | 12 |
| zh | 1,067 | 0 |
| es | 941 | 0 |
| fr | 783 | 0 |
| as | 781 | 12 |
| gu | 765 | 0 |
| kn | 649 | 28 |
| ta | 573 | 0 |
| sa | 559 | 0 |
| te | 493 | 0 |
| tok | 351 | 0 |
| de | 295 | 0 |
| ru | 55 | 0 |

For Telugu, Tamil, Sanskrit, Gujarati and Russian, where the subject, object and adverb can change places freely, a learner who builds a correct sentence in another order is marked wrong on every one of these cards. Telugu's sentence-answers file shows the remedy exists in the format (20 of 127 answers list `orders`); the ordinary sentence cards do not use it.

## APP-DECK-007: cards with no note

- **Severity:** Low (a measure against the owner's rule of 2026-11-15, "write a note on every card with any real teachable point"; a card with nothing to teach needs none). **Confidence:** High for the counts.
- **Evidence.** Core cards with no `notes` key: zh 1,000 of 4,484; as 946 of 2,772; hi 837 of 3,499; gu 727 of 3,107; bn 702 of 4,424; ja 539 of 5,802; tok 501 of 637; mr 469; ko 441 of 995; ta 394; kn 333; fr 186; ml 98; te 91; Greek and Polish 0; Sanskrit 5.
- **Suggested fix.** None here: it is the completeness work each language's queue page already tracks. The numbers are a baseline.

---

## Not covered

- Whether a meaning, a note, a reading or an IPA value is right. The transcription check compares two machines' outputs, not either with the truth.
- `decks/index.json` against the files (its workflow regenerates it), media files and their hashes, fonts, the creators and recommendations files, the review queue's coverage (it loads: 12 languages, format as expected).
- The 100 or so languages with five files each (first words only) beyond the four read (fa, ps, id, nl, yi, he).
- Path references: a path names reading decks by their core id (`te-reading-food`) and the files are per native language (`te-en-reading-food.yaml`); the script did not resolve these, the validator does.
