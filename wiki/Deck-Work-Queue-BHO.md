# Deck work queue: Bhojpuri A1 plan

Status (2026-12-08): owner order: Bhojpuri (`bho`, tracker #1180) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine ... without any made up content, as everything shall be from wiktionary"). Shape follows [Deck-Work-Queue-DOI](Deck-Work-Queue-DOI.md) and [Deck-Work-Queue-RAJ](Deck-Work-Queue-RAJ.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `bho`, Devanagari. No change (the code is `bho`, not `bhj`) |
| Before | decks-live: `bho-phrasebook` (about 20 cards), `bho-first-words` (39 cards, Claude-written), English layers, `bho-path.yaml` of the planned units with unit 1 built |
| Sources | en.wiktionary Category:Bhojpuri lemmas via the MediaWiki API: 433 members, about 300 Devanagari entries; wikitext of 210 of them read on 2026-12-08, the Bhojpuri section of each (headword template, gender, gloss) |
| Engine | None. Wiktionary's Bhojpuri entries have no IPA line and no `tr=`, so nothing is citable |

Decisions made by the builder:

- **Reading** is a letter-for-letter ISO 15919 reading from `tools/transcribe.py hi` (the Hindi tables), the validator needs one for Devanagari; it is flagged in every card note and in `docs/review-queue/bho.md`. Same convention as Rajasthani #2007.
- **One Wiktionary entry is one card**; the card shows the first sense and the full gloss goes in the note where it is longer.
- **Left out:** proper nouns, forms of other entries, farm-tool terms, rare bird species, anatomy that is vulgar, weather words (a later unit than the A1 mark), words the first words already teach.
- **No examples, no `bases`, no IPA, no `phonetic`:** none sourced, none composed.

## 2. What was learned

- The Wiktionary API rate-limits this session heavily (HTTP 429, about one success in five to ten tries); wikitext was fetched in batches of 30 titles with a User-Agent and 150 s waits.
- kaikki has no Bhojpuri extract (404), so the raw wikitext is the only source.
- Of about 300 Devanagari entries many are rare (birds, farm tools, taxa); about 85 were usable at A1.

Not built, with the reason:

| Unit | Why |
|---|---|
| sound differences, script letters, conjuncts, accent marks | no source for a Bhojpuri letter or sound list |
| questions, pronouns, about-me, adverbs, quantities, work, market, directions, transport, home, clothes, body | no usable entries among the pages read |
| grammar units | Wiktionary gives no paradigm or rule; every table cell would be composed |
| dictionary pack | no extract, no wikitext importer; see [Dictionary-Queue](Dictionary-Queue.md) |

## 3. Final state, 2026-12-08

| PR | Base | What |
|---|---|---|
| #2009 | decks-live | 9 word units (85 cards, `bho-1100` to `bho-1184`), the path, `docs/review-queue/bho.md`. Open |

Left for the owner:

- A Bhojpuri speaker's review of `docs/review-queue/bho.md` and of the old first words and phrasebook.
- About 90 entries not yet fetched (rate limit); a possible wave 2.
- A published grammar or a speaker for grammar, examples and IPA; a phonetician for any engine.
- Branch to delete after merge: `decks/bho-a1-wave1`.

Lessons: batch the Wiktionary wikitext requests, one at a time, long waits between retries; run the fetch detached so a watcher timeout does not kill it.

## 4. Completion pass, 2026-12-23

| PR (decks-live) | Added | Sources | State |
|---|---|---|---|
| [#2337](https://github.com/aaronified/fluenough/pull/2337) | 531 cards; 215 grammar cells; 10 of 21 grammar topics | Wiktionary dictionary pack and Swadesh list, Wikipedia tables, 1 Tatoeba example | **Open, not merged**: CI green, review applied; merge refused by the session's permission system |
| [#2338](https://github.com/aaronified/fluenough/pull/2338) | 72 culture cards, 1 proverb, 12 creators, 5 recommendations, 7 situation sheets | Bhojpuri and English Wikipedia, English Wikiquote | **Open, not merged**: CI green, review applied |

Merge order: #2337, then #2338 (conflict in `docs/review-queue/bho.md` only: keep both blocks).

| B1Progress for `bho` | Before (decks-live index) | With both (computed from the PR heads) |
|---|---|---|
| Planned words written | 124 / 2578 (4.8%) | 653 / 2858 (22.8%) |
| Grammar topics | 0 / 20 | 10 / 21 |
| Culture | 0 / 72 | 72 / 72 |
| Stage | alpha | alpha |

The planned total rose because the first wave's lowered word counts were restored.

Gaps:

- **Words.** Wiktionary is used up. Left out: forms composed only from romanisation, compounds whose parts no source glosses, a few doubtful entries.
- **Grammar not built:** be-verb (no paradigm), gender agreement (romanised only), sound differences, letters, conjuncts, accent marks, compound verbs, subjunctive, passive, conditional, reported speech (no sourced forms).
- **Proverbs.** Hindi Wiktionary lists about 460 Bhojpuri proverbs with Hindi meanings only. Owner decision: may English meanings be translated from the Hindi ones?
- **Recommendations.** Wikidata returned 429; Heera Dom, Teg Ali Teg, Kundan Kumar, Ramnath Pandey and Gabarghichor still lack years.
- **Branches to delete after merge:** `decks/bho-c-words`, `decks/bho-c-culture`.

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list).
