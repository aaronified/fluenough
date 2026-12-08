# Deck work queue: Rajasthani A1 plan

Status (2026-12-08): owner order: Rajasthani (`raj`, tracker #1182) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-TCY](Deck-Work-Queue-TCY.md). Deck PR: #2007 (`decks/raj-a1-wave1` to `decks-live`). No engine; no `phonetic` fields.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `raj`, Devanagari. No change |
| Before | decks-live: `raj-phrasebook`, `raj-first-words` (Claude-written, partly doubtful), English layers, `raj-path.yaml` of 259 planned units with unit 1 built. No dictionary pack |
| Source | en.wiktionary has **no Rajasthani language** (Category:Rajasthani lemmas and Rajasthani language are 404). The nearest is Marwari (`mwr`, a Rajasthani language): Category:Marwari lemmas, 302 pages (about 250 Devanagari words, the rest Sindhi-style letters and names), read as raw wikitext on 2026-12-08 at 3 s spacing. Decision by the architect: teach these as Rajasthani, flagged on every card and in the review queue. Tatoeba not used |
| Engine | None: no citable rule set. Readings are letter-for-letter from `tools/transcribe.py hi`, flagged (Wiktionary's `tr=` is often etymological) |

## 2. What was built

- 10 word units, 88 cards, ids raj-1100 to raj-1187: family (7), body (10), animals (9), nature (10), food (12), things (14), places (7), everyday verbs (10), describing (5), time (4). Each has an English layer, a `wiktionary: true` flag and a sourcing note per card, and replaces its planned unit in the path.
- `docs/review-queue/raj.md` on decks-live holds the doubts.

## 3. Not built, and why

| Item | Why |
|---|---|
| Script decks, grammar units | no Rajasthani source; Marwari entries give no table or rule |
| Example sentences, `bases`, IPA, `phonetic` | no source gives plain sentences or readable IPA; none was composed |
| Words skipped | names, places, religion terms, rare or archaic words, entries with a doubtful gloss, and duplicates of existing first-words cards (बाप, भाई, लुगाई, पाणी, घर, कुण) |
| Dictionary pack | no kaikki extract for `raj`; kaikki's Marwari extract is a different language code and was not used (see [Dictionary-Queue](Dictionary-Queue.md)) |

## 4. Left for the owner

- A Rajasthani speaker's review of `docs/review-queue/raj.md` (above all: are these Marwari spellings right for the course) and of the older Claude-written cards.
- A published grammar and a phonetician for an engine and IPA.
- Branch to delete after merge: `decks/raj-a1-wave1`.
