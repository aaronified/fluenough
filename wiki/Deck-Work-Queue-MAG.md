# Deck work queue: Magahi A1 plan

Status (2026-12-08): owner order: Magahi (`mag`, tracker #1183) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-RAJ](Deck-Work-Queue-RAJ.md). Deck PR: #2008 (`decks/mag-a1-wave1` to `decks-live`). No engine; no `phonetic` fields.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `mag`, Devanagari only. No change |
| Before | decks-live: `mag-phrasebook`, `mag-first-words` (Claude-written), English layers, `mag-path.yaml` of 259 planned units, a 17-entry dictionary pack |
| Source | kaikki.org Magahi extract (Wiktionary dump 2026-10-30): 835 records, only 20 with a Devanagari headword; 815 are Kaithi, a script the repo does not support. Fetched once, 2026-12-08 |
| Engine | None. Readings are letter-for-letter from `tools/transcribe.py hi`, flagged |

## 2. What was built

- 3 word units, 9 cards, ids mag-1100 to mag-1108: family (महतारी, धिआ), things (हर, लाँगल, केबाड़, केबाड़ी, पान), everyday verbs (बोलल, पड़ल). English layers with a sourcing note per card, a `wiktionary: true` flag, and `docs/review-queue/mag.md`.

## 3. Not built, and why

| Item | Why |
|---|---|
| More words | Wiktionary has no more Devanagari Magahi lemmas; the other 815 are Kaithi. Transliterating Kaithi to Devanagari would be new, unsourced spellings, so it was not done |
| Skipped Devanagari entries | हम (already in first words), है (weak form of हकै), -गो (classifier), मगह (a place name), अचार (gloss is only "achar"), अहे (addressing term), सकल (two homographs), अगुआ and सतीं (no matching theme unit) |
| Script decks, grammar, sentences, IPA, `phonetic` | no source gives them; no engine; none composed |
| Dictionary pack | already live (17 entries); nothing to add. A Kaithi pack waits on Kaithi support (owner decision of 2026-12-06 was Kaithi headwords, which the converter drops) |

## 4. Left for the owner

- Decide whether to add Kaithi as a supported script; that would unlock the 815 sourced headwords.
- A Magahi speaker's review of `docs/review-queue/mag.md` and of the older Claude-written cards.
- Branch to delete after merge: `decks/mag-a1-wave1`.

## 5. Wave 2: Kaithi (2026-12-12)

Owner: "Add Kaithi". Code #2057 (script support) and #2058 (Noto Sans Kaithi on decks-live) are merged. PR #2059 (`decks/mag-a1-wave2` to `decks-live`) adds 771 Kaithi cards, `mag-2001` to `mag-2772` (`mag-2319` left out as a vulgar slang sense; ids are not reused), in six decks (`mag-kaithi-nouns-1` to `-3`, `-verbs`, `-adjectives`, `-other-words`) with English layers. Kaithi target, Wiktionary's own romanisation as the reading, up to three Wiktionary glosses, Devanagari spelling in `target_scripts` only where Wiktionary gives one. Core files gated to app 0.15.6 in `decks/min_app.json`.

Not built, and gaps left open:

| Item | State |
|---|---|
| Affix titles, interpunct compounds (⸱), hyphenated reduplicatives, names, one interjection, entries whose senses are all vulgar, rare, obsolete or offensive | left out |
| Kaithi script decks (letters, conjuncts, numerals) | no plan: `tools/gen_planned_paths.py` gives `mag` only `script="devanagari"` and has no Kaithi script plan (compare `meitei_mayek`, which has letters, lonsum, cheitap, numerals units); not a one-line change |
| Kaithi dictionary pack | the dictionary converter drops Kaithi headwords; a pack needs a tool change that promotes the Kaithi headword (and keeps the Devanagari form as a second script) |
| Copies on decks-live | decks-live keeps its own `lib/l10n/app_en.arb` (script names) and `lib/core/decks/font_check.dart` (font-check samples), which main's tools tests read there; a new script added on main must be copied to both, as `kaithi` was in #2059 |
| Reviewer | a Magahi speaker: readings are Wiktionary's romanisation, not ISO 15919; `docs/review-queue/mag.md` |


## 6. Completion pass (2026-12-23)

Merged to `decks-live`: #2340 (words), #2342 (culture, situations, creators, recommendations).

| Measure (B1Progress) | Before | After |
|---|---|---|
| Planned words to B1 | 2733 | 2733 |
| Written | 48 (1%) | 1052 (38%) |
| Culture | 0/72 | 72/72 (77 cards) |
| Stage | alpha | alpha |

- Words: 387 Devanagari words whose target is a Wikimedia **Incubator** Wp/mag article title and whose meaning is the English Wikipedia title of the same Wikidata item (read from the official dumps); the Kaithi Wiktionary words moved into themed units, ids unchanged.
- Culture: Incubator title plus the English Wikipedia first sentence. Situations: 14 sheets. Creators: 3. Recommendations: Bhaiyaa (1961), Fool Bahadur (1928).
- All Incubator cards are in `docs/review-queue/mag.md`.
- Dumps only: the Wikimedia APIs returned 429 and were not called again.

| Gap | Reason |
|---|---|
| Proverbs | No Magahi proverb with an English source: none found in the English Wikisource title index, the Gutenberg catalogue, or (by title) English Wikipedia; Incubator Wq/mag has no sayings |
| Remaining words to B1 | Wiktionary is used up; Tatoeba has no Magahi sentences; the remaining Incubator titles are mostly place names and advanced maths and physics terms with no unit. Some units stay empty (numbers 1-20, market, directions, illness, hobbies, cinema, weddings, sports, verbs-4) |
| Grammar, sentences, script decks, IPA | No source; no engine |

Open for a speaker: the phrasebook cards (`mag-9001` to `mag-9019`, older) look Bhojpuri in places.

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list).
