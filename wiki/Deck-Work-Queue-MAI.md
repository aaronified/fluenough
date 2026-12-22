# Deck work queue: Maithili A1 plan

Status (2026-12-06): Maithili A1 is built and merged; narrow IPA is in review/CI. Scope is the A1 mark of `mai-path.yaml` (unit 47, `mai-grammar-future`); no A2/B1, no genre decks. The shape follows [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md) (engine PR to main, deck PRs to decks-live).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `mai` already in `assets/languages.yaml` (मैथिली, devanagari, indo_aryan); no new entry needed |
| Before | decks-live: `mai-phrasebook`, `mai-first-words`, English layers, a 121-unit path with 1 unit built |
| Sources | en.wikipedia "Maithili language" and Maithili Wikipedia (CC BY-SA, used as attestation counts), en.wiktionary (Module:mai-IPA, mai-translit; about 110 usable entries in the wiktextract dump), Grierson 1909 (public domain; OCR garbles Devanagari), Tatoeba (8 sentences). No NC source |
| Engine | `maithili()` in `tools/transcribe.py` (PR #1862): inherent vowel ə; medial schwa weakened to ᵊ, not deleted; final schwa dropped; affricates t͡ɕ t͡ɕʰ d͡ʑ d͡ʑʱ; ऐ/औ əɪ̯/əʊ̯; reading based on ISO 15919 |

## 2. What was learned

- **No open Maithili dictionary exists.** The kaikki Maithili dump URL is a 404; Wiktionary is small. Words were kept only if attested (Maithili Wikipedia count, Wiktionary); every gloss and example sentence is derived, not taken from a dictionary, and needs a native reader.
- **Dropped for no attestation:** बड़द, पैंट, चादरि, जीह, अँगुरी, घुट्ना and others (`notes.md` in the research set; rows in `docs/review-queue/mai.md`). Clothes, quantities and market are therefore thinner than planned.
- **Source errors:** Maithili Wikipedia uses छी for every person (a Hindi/Nepali bot artefact); Wikipedia and Wiktionary "ergative" forms are old oblique forms; Wiktionary numerals छऒ/नऒ/सोड़ह are replaced by the everyday छह/नौ/सोलह.
- **Taught as verified:** no ergative; genitive -क (केर alternative); केँ object, मे locative, सँ from/with; plural -सभ; verb agrees with subject and honour, not number; present -ैत + be (छी, अछि, छथि); future -ब.
- **Not confirmed, kept out or marked unverified:** familiar second-person endings (छह vs छेँ, future -बेँ), the "mid" honorific level, third-person future endings other than जेताह, the definite -टा, नीक लगैत अछि.
- **Engine choices that differ from the older hand-written cards** (tʃ, ɛ, ɾ): the whole course now uses the engine's style.

## 3. Final state, 2026-12-06

| PR | Base | What |
|---|---|---|
| #1862 | main | Engine `maithili()` and tests, plus `ᵊ` allowed in the validator's IPA set. One review: anusvara reading fixed |
| #1865 | decks-live | 25 word units (about 523 cards), 3 script decks (letters, vowel signs, conjuncts), sound differences, 17 grammar units with sentences decks, examples on all word cards, `docs/review-queue/mai.md`. One review: two blockers (ᵊ, honorific on own relatives) and nits fixed. Merged |
| #1964 | main | `mai` entry in `tools/phonetic_languages.yaml` (rules only). One review (shared with #1965): no blockers |
| #1965 | decks-live | `decks/mai/mai-phonetics.yaml` (one rule: post-vocalic ɖ/ɖʱ to ɽ/ɽʱ) and `phonetic` on 773 cards; only mai-0495 differs from its broad form. Merge after #1964 |

Left for the owner:
- A Maithili speaker's review of `docs/review-queue/mai.md`: every gloss and sentence is derived (no open Maithili dictionary); words dropped for no attestation (बड़द, पैंट, चादरि, जीह, अँगुरी, घुट्ना); छथि on brother, sister, wife; अहाँकेँ joined or apart; कए vs कऽ रहल (the engine cannot read ऽ).
- Not taught as fact: familiar-you endings (छह/छेँ, future -बेँ), the mid honorific level, third-person future endings other than जेताह, the definite -टा.
- A phonetician's review: inherent vowel ə vs ɔ; weak medial ᵊ vs deletion; final i/u transposition (अछि as əit͡ɕʰ) and nasal-adjacent nasalisation not modelled; ɖ to ɽ is free variation in the source, so the rule is weak (mai-0495 रेडियो shows [ɾeːɽɪjoː]); श/ष as s; व as ʋ everywhere; the engine's style (t͡ɕ, ə) replaced the old hand-written cards' tʃ and ɔ.
- `mai-facts.yaml` not written (sources too thin to do it cheaply).
- Clothes (10 of 27), quantities (12 of 28), market (4 of 8) are thin; closed-group set cards were not written.
- Branches to delete after merge: `decks/mai-a1-wave1`, `tools/mai-transcribe`, `phonetics/mai-registry`, `phonetics/mai-wave1`.

Lessons: kaikki has no Maithili dump (404), so the raw wiktextract dump and Maithili Wikipedia counts were the only usable sources. The engine's weak-schwa ᵊ was not in the validator's IPA set: check the validator before choosing IPA symbols. State the honorific rule in the builder brief, since frame sentences otherwise gave छथि to a speaker's own children.

## 4. Completion pass (2026-12-22)

| B1Progress (from decks-live) | Before | After |
|---|---|---|
| Planned words written (to B1) | 556 / 2645 (21%) | 625 / 2645 (23%) |
| Grammar topics taught | 18 / 52 | 18 / 52 |
| Culture cards | 0 / 72 | 72 / 72 |
| Path units written | 47 / 121 | 68 / 121 |
| Stage | Beta (A1) | Beta (A1) |

Merged to decks-live: #2318 (69 word cards from the Wiktionary pack in the A2/B1 units, 13 situation sheets), #2319 (4 culture decks, 8 creators).

The target was "the Wiktionary and Tatoeba maximum, or B1 and culture, whichever is smaller": the source maximum is reached, far short of B1.

| Gap | Reason |
|---|---|
| Words, 2020 short of B1 | The Wiktionary Maithili pack has 155 entries; all suitable ones are on cards. Many new units are very thin (as little as 1 word of 16) |
| Grammar, sentence decks | No sourced material: Tatoeba has 8 Maithili sentences |
| Proverbs | No sourced list with an English meaning found in the maiwiki dump; Wikisource was not searched |
| Situations | Built from existing cards only; no new sourced phrases |
| Recommendations | Unchanged at 2: no sourced birth year for Nitin Chandra, publication year for Chanda Jha's Ramayana or printed script for Varna Ratnakara (Wikidata not searched) |
| Culture | No pictures; the 8 new creators are cited by no card (the sources are anonymous articles) |

Speaker checks are in `docs/review-queue/mai.md`. Wikimedia APIs rate-limited this session, so culture was built from the official dumps (dumps.wikimedia.org, owner-approved 2026-12-22).
