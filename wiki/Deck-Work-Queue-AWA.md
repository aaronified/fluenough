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
