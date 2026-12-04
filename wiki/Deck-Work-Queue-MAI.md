# Deck work queue: Maithili A1 plan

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
