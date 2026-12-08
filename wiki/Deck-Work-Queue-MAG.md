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
