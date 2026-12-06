# Deck work queue: Maithili A1 plan

**RESUMED (2026-12-06, owner: "Restart the deck works. 2 at a time.").** Maithili A1 is one of the two running language sessions (with Punjabi A1). It had been paused on 2026-12-04 (owner: one deck stream at a time).

Done: engine `maithili()` (PR #1862 to main, reviewed, review fixes and the validator change allowing ᵊ pushed, main merged in); A1 decks built and pushed on `decks/mai-a1-wave1` (PR #1865 to decks-live: 25 word units, 3 script decks, sound differences, 17 grammar units with sentences decks, examples on all word cards; one Sonnet review, blockers fixed).
Next: (1) merge #1862 to main, then re-run #1865's CI (its only red checks were the ᵊ IPA error, fixed by #1862's validator change) and merge it; (2) narrow IPA: `mai` entry in `tools/phonetic_languages.yaml` (main) and `decks/mai/mai-phonetics.yaml` + `phonetic` fields (decks-live); (3) `mai-facts.yaml` only if cheap; (4) native-speaker review of `docs/review-queue/mai.md`; (5) delete branches `decks/mai-a1-wave1`, `tools/mai-transcribe` after merge.
Open PRs: #1862 (main), #1865 (decks-live).

Status (2026-12-04): owner order: build Maithili (`mai`, tracker #1175) to the A1 mark of `mai-path.yaml` (unit 47, `mai-grammar-future`), then stop. No A2/B1, no genre decks. The shape follows [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md) and [Deck-Work-Queue-UK](Deck-Work-Queue-UK.md): engine PR to main, deck PRs to decks-live.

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

## 3. State

See the pull requests below; this section is updated when A1 is complete.

| PR | Base | What |
|---|---|---|
| #1862 | main | Engine `maithili()` and tests; one review, one bug (anusvara reading) fixed |
