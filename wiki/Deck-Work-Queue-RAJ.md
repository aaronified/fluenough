# Deck work queue: Rajasthani

Status (2026-12-23): completion pass merged to `decks-live` (#2339, branch `decks/raj-c-words`). Goal: the smaller of the Wiktionary + Tatoeba maximum and B1 + culture; the former is far smaller.

## Completion pass (2026-12-23)

| B1Progress | Before | After |
|---|---|---|
| Words written / planned | 127 / 2517 (5.0%) | 368 / 2829 (13.0%) |
| Grammar topics | 0 / 20 | 0 / 20 |
| Path units written | 11 / 88 | 26 / 88 |
| Stage | alpha | alpha |

- Planned words: the A1 wave (#2007) had lowered them on ten units; they are restored (2517 to 2829).
- Added: 241 words (Wiktionary Marwari, Mewari, Dhundhari entries and translation tables, Wikivoyage), 13 phrases (Wikivoyage Rajasthani phrasebook), 17 culture cards, 6 situations, 2 creators, 1 recommendation.
- Culture titles come from **Wikimedia Incubator** test wikis (Wp/raj, Wp/rwr); all are in the review queue.
- Sources were read from official dumps (dumps.wikimedia.org) after the API returned 429. kaikki and Tatoeba have no Rajasthani-family data.

| Gap | Reason |
|---|---|
| Proverbs | none in Wiktionary, Hindi Wikisource or the Incubator |
| Culture beyond 17 cards | only Incubator titles give a Rajasthani-language name |
| Grammar, script decks, IPA, examples | no citable source |
| Recommendations beyond one | the film found (Bai Chali Sasariye) has no sourced birth year for its director |

## Earlier: A1 wave 1 (2026-12-08)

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

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list).
