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
