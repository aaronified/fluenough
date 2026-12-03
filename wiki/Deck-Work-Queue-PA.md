# Deck work queue: Punjabi A1 plan

Status (2026-12-03): owner order: Punjabi (`pa`, tracker #351) to the A1 mark of `pa-path.yaml` (unit 47, `pa-grammar-future`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks. One course with two scripts, Gurmukhi (the deck script) and Shahmukhi (`target_scripts: perso_arabic`), as Hindustani offers Devanagari or Perso-Arabic. Shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), [Deck-Work-Queue-UK](Deck-Work-Queue-UK.md) and [Deck-Work-Queue-HI](Deck-Work-Queue-HI.md): engine PR to main, deck PRs to decks-live. Readings and IPA come from `tools/transcribe.py pa`, never by hand.

## 1. Audit (2026-12-03)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `pa`, `iso639_3: pan`, scripts gurmukhi and shahmukhi, Majhi standard. No new entry needed |
| Before | decks-live: `pa-phrasebook`, `pa-first-words` (hand-written `ipa`), English layers, `pa-path.yaml` with unit 1 built (121 units planned) |
| A1 mark | unit 47 (`pa-grammar-future`): 46 units before it to build; 3 are script units, 11 are grammar units |
| Engine | none for Gurmukhi: `BLOCKS` in `tools/transcribe.py` has no 0x0A00 block |
| Sources | kaikki.org Punjabi dump and en.wiktionary, Wikipedia "Punjabi phonology" and "Punjabi grammar" (CC BY-SA 4.0); no NC source |

## 2. Plan

1. Engine: `pa` in `tools/transcribe.py` (Gurmukhi block, tippi and bindi, addak gemination, tone from ਘ ਝ ਢ ਧ ਭ and ਹ, inherent-vowel deletion). PR to main.
2. Script decks: Gurmukhi letters, vowel signs, subjoined and nukta letters, tone spelling; Shahmukhi letters and shapes.
3. Word and grammar units 2 to 46 of the path, each with English layer; sentences decks for the grammar units.
4. `pa` entry in `tools/phonetic_languages.yaml` and `decks/pa/pa-phonetics.yaml`, then `phonetic` on every card.
5. `docs/review-queue/pa.md`.

## 3. Final state

(filled in when A1 is complete)
