# Deck work queue: Tulu A1 plan

Status (2026-12-08): owner order: Tulu (`tcy`, tracker #1181) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine ... without any made up content, as everything shall be from wiktionary"). Shape follows [Deck-Work-Queue-DOI](Deck-Work-Queue-DOI.md). Deck PR: #2006 (`decks/tcy-a1-wave1` to `decks-live`). No engine; no `phonetic` fields.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `tcy`, Kannada script. No change; Tigalari is not supported in the app and is not built |
| Before | decks-live: `tcy-phrasebook` (20 cards, all doubtful), `tcy-first-words` (24 cards, 7 doubtful), English layers, `tcy-path.yaml` of 121 units with unit 1 built. No dictionary pack |
| Source | en.wiktionary Category:Tulu lemmas: 383 pages, 276 with Kannada-script titles, read as raw wikitext on 2026-12-08 (the Wiktionary API rate-limited the session; `action=raw` at 3 s spacing worked). Tatoeba not used |
| Engine | None: no citable Tulu rule set. Readings are Wiktionary's `tr=` where its entry has one, otherwise a letter-for-letter reading from `tools/transcribe.py kn`, flagged in the review queue |

## 2. What was built

- 9 word units, 92 cards, ids tcy-1100 to tcy-1191: numbers 6 to 10, 100 and zero (7), body (10), animals (15), nature (14), food (16), things (12), places (6), describing (6), everyday verbs (6). Each has an English layer, a `wiktionary: true` flag and a sourcing note per card, and replaces its planned unit in the path.
- `docs/review-queue/tcy.md` on decks-live holds the doubts.

## 3. Not built, and why

| Item | Why |
|---|---|
| Script decks (Kannada letters, conjuncts) | no Tulu-specific source; Tulu uses the Kannada letters (the `kn` script decks exist) and Tigalari is unsupported |
| Grammar units | Wiktionary's Tulu entries give no table or rule with Kannada-script forms |
| Example sentences, `bases`, IPA, `phonetic` | no source gives plain sentences or readable IPA (`{{tcy-IPA}}` is a Lua template); none was composed |
| Words skipped | ಅಥವಾ (or), ಅನಂತರ, ಅಯ್ಯೋ (three words, no unit); ದಿನ, ಪುದರ್, ಬಾಸೆ, ಮಾನವ, ನಾಪಿಕೆ (no planned unit they fit); entries with no gloss, a doubtful gloss (ಅಮ್ಮೆ glossed father is kept as before; ಅಜ್ಜೆ is glossed grandfather but marked feminine), or two meanings (ತೋಳ್ arm and wolf); plants, trees, tools and place names too specific for A1 |
| Dictionary pack | no kaikki extract (see [Dictionary-Queue](Dictionary-Queue.md)); the 276 raw entries would need a Wiktionary-wikitext importer the repo does not have |

## 4. Left for the owner

- A Tulu speaker's review of `docs/review-queue/tcy.md` and of the older cards, which are Claude-written and partly doubtful (first-words spellings ರಡ್ಡ್ and ಐನ್ differ from Wiktionary's ಎರಡ್ and ಅಯಿನ್).
- A published grammar (for example Bhat 1967, Brigel's Tulu grammar) and a phonetician for an engine and IPA.
- Branches to delete after merge: `decks/tcy-a1-wave1`.

Lessons: fetch Wiktionary entries as `index.php?action=raw&title=` at 3 s spacing with a User-Agent; the category list page is plain HTML, not the API.

## 5. Completion pass (2026-12-23)

| Measure (app's B1Progress) | Before | After |
|---|---|---|
| Words toward B1 | 116 / 2530 (the first wave had lowered planned sizes) | 1013 / 2814 (36%), planned sizes restored |
| Grammar topics | 0 / 17 | 0 / 17 |
| Stage | Alpha | Alpha |
| Culture | 0 / 72 | 72 / 72 |

Merged: #2345 (words from the English Wiktionary and Tulu Wiktionary dumps), #2347 (culture, 23 proverbs from Brigel 1872 on Tulu Wikisource, 8 situation sheets, 1 creator). Wikimedia APIs returned 429, so the official dumps were used. Nothing from Incubator.

| Gap | Reason |
|---|---|
| Remaining words | no further Wiktionary entry with an English meaning and a Kannada-script headword (same-meaning duplicates and unsuited entries dropped); Tatoeba showed no Tulu export |
| Grammar | Wikipedia's Tulu tables are romanised only; Brigel's Wikisource scan is unproofread and its Kannada forms are garbled |
| Recommendations | a creator needs a birth year and death year or `living`; none of the sourced Tulu film directors or authors has both |
| More creators | same |

For a Tulu speaker: `docs/review-queue/tcy.md` on decks-live (includes whether ಏಪ, cards tcy-0023 and tcy-9019, means "when" rather than "where"). Branches to delete: `decks/tcy-c-words`, `decks/tcy-c-culture`, `decks/tcy-a1-wave1`.

## Script and small Indic units (2026-12-25)

PR #2568 (waiting to merge): script letters and conjuncts from the Kannada script decks. Left out: ಶ್ರ, ವ್ಯ and ಸ್ಥ (no sourced Tulu attestation); examples (the only phrases are doubtful phrasebook cards).
