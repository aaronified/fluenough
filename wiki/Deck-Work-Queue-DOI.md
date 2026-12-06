# Deck work queue: Dogri A1 plan

Status (2026-12-06): owner order: Dogri (`doi`, tracker #1170) to A1, thin, everything from Wiktionary (or Wikipedia where Wiktionary lacks it), nothing composed. Shape follows [Deck-Work-Queue-MNI](Deck-Work-Queue-MNI.md) and [Deck-Work-Queue-KOK](Deck-Work-Queue-KOK.md). No engine was written; no `phonetic` fields.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `doi`, Devanagari. No change |
| Before | decks-live: `doi-phrasebook` (19 cards, mostly doubtful), `doi-first-words` (39 cards), English layers, `doi-path.yaml` of 121 units with unit 1 built. No dictionary pack (no kaikki extract) |
| Sources | en.wiktionary Category:Dogri lemmas: 49 pages (about 37 Devanagari entries, the rest Dogra-script entries), each with a one-line gloss; en.wikipedia "Dogri language" (phonology tables, tone-letter rules). Tatoeba not used |
| Engine | None: Wikipedia's tone rules and tables are not a complete letter-to-sound rule set, so a `transcribe.py` function would be composed. Readings are Wiktionary's transliterations |

## 2. What was built

- `doi-script-letters`: 10 vowels with their Wikipedia IPA and the 6 tone letters (घ झ ढ ध भ ढ़) with the values Wikipedia gives.
- 19 word cards in 5 units, ids doi-1100 and up: body (3), everyday verbs (2), things (7), places (2), animals (3, the A1 mark). Gender is Wiktionary's `g` where given.
- The path lists them; `docs/review-queue/doi.md` on decks-live holds the doubts.

## 3. Not built, and why

| Item | Why |
|---|---|
| Every other unit (questions, pronouns, family, numbers, verbs, adverbs, time, food and so on) | the 49 Wiktionary entries are mostly already in the first words; a unit needs words the source does not have |
| Words dropped: अम्ब mango, कम्म work, ञ्याणा child, भित्त (glossed door, doubtful), राकश demon | a unit of one word, a duplicate of बच्चा, or a doubtful gloss |
| Grammar units | no source gives a table or a rule with Devanagari forms |
| Example sentences, `bases`, IPA on word cards, `phonetic` | no source gives plain sentences or IPA; none was composed |
| Accent-marks and conjunct script decks | the ह् and apostrophe tone marks are described in prose only; left as planned units |

## 4. Left for the owner

- A Dogri speaker's review of `docs/review-queue/doi.md` and of the old cards, which are Claude-written and mostly doubtful.
- A phonetician or published grammar (Bahri 2001, Sharma 1982) for an engine, tones and the narrow IPA.
- Branches to delete after merge: `decks/doi-a1-wave1`.

Lessons: `kaikki.org` has no Dogri extract, so the Wiktionary category page and per-entry raw wikitext are the source; the Wiktionary API rate-limits a session, so fetch entries slowly with a User-Agent.
