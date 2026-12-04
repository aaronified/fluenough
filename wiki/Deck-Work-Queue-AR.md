# Deck work queue: Arabic A1 plan

Status (2026-12-04): owner order: Arabic (`ar`, tracker #374) to the A1 mark of `ar-path.yaml` (unit 34, `ar-animals`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks; a facts file only if cheap. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply. Shape follows [Deck-Work-Queue-FA](Deck-Work-Queue-FA.md) (Perso-Arabic script, engine reads the reading), [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md) and [Deck-Work-Queue-EL](Deck-Work-Queue-EL.md): engine PR to main, deck PRs to decks-live. Readings are written by the deck author from the dictionary; IPA comes from the engine in `tools/transcribe.py`, never by hand.

## 1. Audit (2026-12-04)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ar`, `iso639_3: arb`, Arabic, own name العربية, script `arabic` (right to left), family `afroasiatic`, TTS `ar-SA`. No new entry or font needed. Card ids `ar-NNNN` are permanent |
| Before | decks-live: `ar-phrasebook`, `ar-first-words` (hand-written `ipa`), English layers, `ar-path.yaml` with unit 1 built (91 units planned) |
| A1 mark | unit 34 (`ar-animals`, `milestone: A1`): 33 units to build, 3 script units and 5 grammar units |
| Engine | none: `tools/transcribe.py` has no Arabic reader (Perso-Arabic tables serve Urdu and Persian only) |
| Sources | kaikki.org Arabic dump and en.wiktionary, Wikipedia "Arabic phonology" and "Modern Standard Arabic" (CC BY-SA 4.0); no NC source |

## 2. Decisions

- **Dialect: Modern Standard Arabic is the course standard** (owner order, 2026-12-04). The path file's scheme note ("choose dialect (Egyptian/Levantine) for speaking") is not followed at A1: the words and the readings are MSA, the form every Arabic speaker reads and writes. Where a very common spoken word differs sharply (for example Egyptian إزيك, Levantine شو, Gulf وش for "what"), the card's note says so in one line; no dialect has its own cards at A1. A dialect course would be its own course and is out of scope.
- **Pausal readings.** Beginners are taught MSA without case and mood endings: readings write كتاب as `kitāb`, not `kitābun`; accusative tanwin on adverbs stays (`shukran`); ta marbuta is `-a`.
- **Unvocalised script, reading carries the vowels.** Like Persian, the card's `reading` is the engine's source; no tashkeel on targets except where a note teaches it (the vowel-marks deck).
- Readings are *based on* a DIN 31635-style scheme (ā ī ū, ʿ ʾ, ṣ ḍ ṭ ẓ ḥ), never claimed to follow it.

## 3. Plan

1. Engine: `arabic_ipa(reading)` in `tools/transcribe.py` (PR to main), then the `ar` rules-only entry in `tools/phonetic_languages.yaml` (separate PR to main).
2. Script decks: letters (28), letter forms (initial, medial, final, isolated), vowel marks and the other signs.
3. Word and grammar units 2 to 34 of the path, each with English layer; sentences decks for the grammar units.
4. `decks/ar/ar-phonetics.yaml` and `phonetic` on every card.
5. `docs/review-queue/ar.md` for a native speaker.

## 4. Final state

(pending)
