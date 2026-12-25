# Deck work queue: Awadhi A1 plan

Status (2026-12-10): owner order: Awadhi (`awa`, tracker #1185) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-HNE](Deck-Work-Queue-HNE.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `awa`, Devanagari. No change |
| Before | decks-live: phrasebook, first words, English layers, `awa-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Awadhi lemmas: 94 members; wikitext of 93 read on 2026-12-10 (`होब` not fetched: rate limit) |
| Engine | None |

Decisions made by the builder:

- **Reading** is a letter-for-letter ISO 15919 reading from `tools/transcribe.py hi`, flagged in every card note and in `docs/review-queue/awa.md`.
- **IPA** only on चीठी and सोहारी (Wiktionary's, syllable dots removed).
- **Left out:** rare, literary or archaic entries, technical and cultural items beyond A1, proper nouns other than the language name, and all Kaithi-only headwords (none built; Kaithi is not taught).
- **No examples, no `bases`, no gender field, no grammar:** Wiktionary gives none for Awadhi.

## 2. Built

| Unit | Cards |
|---|---|
| pronouns and small words | 8 |
| family | 4 |
| everyday-verbs | 7 |
| adverbs | 4 |
| describing | 7 |
| time | 4 |
| animals | 6 |
| things | 13 |
| places | 3 |

56 cards (`awa-1100` to `awa-1155`).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2012 | decks-live | 9 word units, the path, `docs/review-queue/awa.md` |

Left for the owner: an Awadhi speaker's review of `docs/review-queue/awa.md`. Branch to delete after merge: `decks/awa-a1-wave1`.

Lesson: the MediaWiki API answered 429 for the whole session; the plain category page and `index.php?action=raw` worked at 4 s gaps (about 10 minutes for 94 pages).

## 4. Completion pass, 2026-12-23

| PR (decks-live) | Added | Sources | State |
|---|---|---|---|
| [#2341](https://github.com/aaronified/fluenough/pull/2341) | 72 culture cards, 10 creators, 3 recommendations, 7 situation sheets | Awadhi and English Wikipedia dumps | Merged (by the orchestrator) |
| [#2343](https://github.com/aaronified/fluenough/pull/2343) | 185 word cards, 5 phrases, 66 examples, 8 grammar decks | English Wiktionary dumps, English Wikipedia, Tatoeba | **Open**: CI green, review applied; not merged by this session (its merges are refused) |

| B1Progress for `awa` | Before | After #2343 (computed) |
|---|---|---|
| Planned words written | 95 / 2550 (3.7%) | 280 / 2829 (9.9%) |
| Grammar topics | 0 / 20 | 8 / 19 |
| Culture | 0 / 72 | 72 / 72 |
| Stage | alpha | alpha |

The planned total rose because the first wave's lowered word counts were restored. `ergative-agreement` was dropped (no agentive postposition, English Wikipedia).

Gaps:

- **Words.** Wiktionary and Tatoeba are close to used up.
- **Grammar not built** (no sourced paradigm or too few examples): sound differences, letters, conjuncts, accent marks, compound verbs, comparison, subjunctive, passive, relative clauses, conditionals, reported speech.
- **Proverbs.** Awadhi Wikipedia's page अवधी में कहावत has Awadhi proverbs with no English meaning; none found with one.
- **Recommendations.** Hanuman Chalisa, Vinaya Patrika, Chandayan and Madhumalati lack a year; Wikidata dumps were not searched.
- **Branches to delete after merge:** `decks/awa-c-words`, `decks/awa-c-culture`.

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list; no source read).
