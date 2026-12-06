# Deck work queue: Nepali A1 plan

Status (2026-12-03): owner orders: third list, "A1 only"; up to 3 language sessions at a time; every language must have something people can start with. Scope is Nepali (`ne`, tracker #353) to the A1 mark of `ne-path.yaml` (unit 35, `ne-animals`), then stop. No A2/B1, no genre decks. The shape follows [Deck-Work-Queue-UK](Deck-Work-Queue-UK.md), [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md) and [Deck-Work-Queue-PS](Deck-Work-Queue-PS.md) (engine PR to main, deck PRs to decks-live). Nepal-standard Nepali is assumed (owner's order did not name a variety; see the owner list below).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `ne` in `assets/languages.yaml`: `iso639_3: npi`, नेपाली, devanagari, indo_aryan. It already existed; no new entry, font or script was needed |
| Before | decks-live: `ne-phrasebook` (20 cards), `ne-first-words`, English layers, `ne-path.yaml` with 1 unit built; the A1 mark was already planned at unit 35, so 34 units were to be built |
| Older cards | hand-written readings and `ipa` |
| Sources | kaikki.org Nepali dump (2,337 entries) and en.wiktionary; en.wikipedia "Nepali language" (phonology) and "Nepali grammar"; CC BY-SA 4.0; no NC source |
| Engine | `nepali()` in `tools/transcribe.py`: reading on the ISO 15919 base (च c, छ ch), so the reading is "based on" ISO 15919; IPA with the affricates t͡s t͡sʰ d͡z d͡zʱ (Wikipedia and Wiktionary give them; the old cards had t͡ʃ); श ष स all s; inherent vowel ʌ; medial schwa deletion between open syllables (सरकार sarkār), kept before r l y v, after ह and in conjuncts; final schwa dropped in nouns, kept in verb endings छ -इन/-एन/-ऐन and in listed words; a hint decides for bare stems; व is b beside i e o ai (a heuristic); output NFC |

## 2. What was learned

- **The Nepali Wiktionary is small** (about 1.9k usable entries). Coverage by planned unit: adverbs 39 of 54, food 57 of 69, clothes 18 of 28, numbers 1 to 20 17 of 22. Basic words with no Nepali entry were left out (कान, पेट, दाल, गाडी, माथि, तल, बायाँ, मन्दिर, रेल, बाँदर, बेच्नु, बोलाउनु).
- **Source errors:** the जानु past is गयो/गए (the Wiktionary table prints जायो, which is wrong). The हुनु present table teaches हुन्छु (become), while the be-verb unit teaches छ.
- **Grammar shape:** nouns carry no gender field, so gender is taught by the agreement unit. Case markers and postpositions are written joined to the noun.
- **Validator traps met:**
  - `ipa` must be NFC: the engine emitted decomposed nasal vowels, fixed in the engine and in the deck values.
  - Layer meanings with separate sentences need `;`.
  - A Devanagari phrase in a layer note needs its reading in parentheses.
  - Pattern entries with the same lemma are duplicates, so negative rows needed their own lemma.
- **Review findings (repaired before merge):** a/an errors in English layers, a masculine adjective used with female animals, and an impolite example (आइमाई).

## 3. Final state, 2026-12-03

A1 stops here by the owner's order. Each PR had CI checked and one Sonnet review:

| PR | Base | What |
|---|---|---|
| #1846 | main | Engine `nepali()`: medial-schwa fix and NFC fix, after one review (one blocker, medial schwa) |
| #1850 | decks-live | 25 word units (about 700 cards); 3 script decks (letters, conjuncts, accent marks: 96 cards); sound-differences (28 cards); 5 grammar units (be-verb, postpositions, gender-agreement, present, imperatives) with sentences decks; the 39 older cards regenerated; the path to unit 35; `docs/review-queue/ne.md`. Review: one blocker (duplicate lemma) and NITs, all fixed |
| #1855 | main | `ne` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1856 | decks-live | `decks/ne/ne-phonetics.yaml` (2 rules: post-vocalic ɖ→ɽ, intervocalic r→ɾ) and `phonetic` on 894 cards. Review: one defect (nasal vowel with ɖ), fixed |

Left for the owner:
- A Nepali speaker's review of `docs/review-queue/ne.md`: honorific forms, example sentences, number spellings, glosses, dropped words, and the unverified spellings डेउडि, घर्रा, सुत्लि, बदाम्, साप. Also the negative of the ऊ (f) form, खाँदिने vs खाँदिन; ढाका टोपी; and धोती, cloth sense only.
- A phonetician's review of the two narrow rules and the engine's choices: affricates, sibilants, and schwa.
- `ne-facts.yaml` (30+ facts) was not written; it is owed.
- Nepal vs Indian Nepali variety.
- 24 pronoun cards and some verb cards have no examples.
- Units 36 to 87 and every genre deck are out of scope.
- Branches `decks/ne-a1-wave1`, `decks/ne-phonetics-wave1`, `tools/ne-transcribe` and `phonetics/ne-registry` are left to delete.

Lessons: a researched candidate list (JSON per unit), built before the first wave, kept the Haiku builders accurate. A Haiku worker flagged the reading scheme (छ → cha) as a bug, so state the scheme in the brief. Validate NFC in the engine. Wiktionary's REST API rate-limits, so use the kaikki dump.
