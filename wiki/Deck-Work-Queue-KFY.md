# Deck work queue: Kumaoni A1 plan

Status (2026-12-11): owner order: Kumaoni (`kfy`, tracker #1187) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-AWA](Deck-Work-Queue-AWA.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `kfy`, Devanagari. No change |
| Before | decks-live: phrasebook (Claude-written, doubtful), first words, English layers, `kfy-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Kumaoni lemmas: 11 members, all read on 2026-12-11 (plain `index.php?action=raw`, 4 s gaps, no 429) |
| Engine | None |

Decisions made by the builder:

- **Reading**: Wiktionary's own transliteration where the entry gives one (5 cards); otherwise a letter-for-letter ISO 15919 reading from `tools/transcribe.py hi`, flagged in every card note and in `docs/review-queue/kfy.md`.
- **IPA** only where Wiktionary gives a broad one (4 cards, syllable dots removed).
- **Left out:** मैं (already a first-words card) and लहर ("excitement", beyond A1).
- **No examples, no gender field, no grammar:** Wiktionary gives none for these entries.

## 2. Built

| Unit | Cards |
|---|---|
| everyday-verbs | 2 |
| food | 4 |
| things | 3 |

9 cards (`kfy-1100` to `kfy-1108`).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2013 | decks-live | 3 word units, the path, `docs/review-queue/kfy.md` |

Why so thin: Wiktionary has only 11 Kumaoni lemmas. Everything else (numbers, body, places, grammar, script decks) needs a source beyond Wiktionary and was not invented. Left for the owner: a Kumaoni speaker's review of `docs/review-queue/kfy.md`. Branch to delete after merge: `decks/kfy-a1-wave1`.

## 4. Completion pass (2026-12-23)

PR #2349 to decks-live. Sources: raw wiktextract (kaikki.org), English and Hindi Wikipedia official dumps (the Wikimedia API returned 429; owner approved dumps on 2026-12-22).

| Added | Count |
|---|---|
| Wiktionary words (`kfy-1109` to `kfy-1113`) | 5 |
| Culture cards (`kfy-3000` to `kfy-3072`, not `3025`) | 72 |
| Creators | 2 |
| Recommendations | 1 |
| Situation sheets | 6 |

| B1Progress | Before | After |
|---|---|---|
| Written / planned words | 48 / 2691 (1.8%) | 53 / 2829 (1.9%) |
| Culture | 0 / 72 | 72 / 72 |
| Grammar topics | 0 / 20 | 0 / 20 |
| Stage | alpha | alpha |

Planned words of everyday-verbs, food and things went back to 36, 69 and 42; wave 1 had lowered them to the card counts.

| Gap | Reason |
|---|---|
| Words | Wiktionary is used up: 11 Kumaoni entries and 4 translations |
| Tatoeba | No Kumaoni sentences |
| Wiktionary Incubator | No `Wt/kfy` pages |
| Grammar, script decks, sentences | No source found |
| Proverbs | Upreti, *Proverbs & Folklore of Kumaun and Garhwal* (1894, archive.org `cu31924089930774`) has them; archive.org download hosts are blocked in the cloud environment. Wikiquote and Wikisource titles show none |
| Kumaoni spellings of culture names | Names are Hindi Wikipedia or article forms, flagged for review |

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list).
