# Deck work queue: Chhattisgarhi A1 plan

Status (2026-12-08): owner order: Chhattisgarhi (`hne`, tracker #1184) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-BHO](Deck-Work-Queue-BHO.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `hne`, Devanagari. No change |
| Before | decks-live: `hne-phrasebook` (19 phrases, doubtful), `hne-first-words` (39 cards, Claude-written), English layers, `hne-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Chhattisgarhi lemmas via the MediaWiki API: only 16 members, all Devanagari; wikitext of all 16 read on 2026-12-08 |
| Engine | None. Four entries have an IPA line, none has a `tr=` |

Decisions made by the builder:

- **Reading** is a letter-for-letter ISO 15919 reading from `tools/transcribe.py hi`, flagged in every card note and in `docs/review-queue/hne.md` (same convention as Bhojpuri and Rajasthani).
- **IPA** only on the four cards whose entry has one (छत्तीसगढ़, छत्तीसगढ़ी, भाखा, हाट), with syllable dots and the tie bar removed.
- **Left out:** Sita and Eid (proper nouns outside A1), एकोत ("on one side", obscure).
- **No examples, no `bases`, no gender (none sourced), no grammar.**

## 2. Built

| Unit | Cards |
|---|---|
| things | पानी, भाखा, जस, छत्तीसगढ़ी |
| places | हाट, जघा, छत्तीसगढ़ |
| everyday-verbs | जरना, फिरना, बिसरना |
| adverbs | इहाँ, अंते |
| numbers-big | सहस |

13 cards (`hne-1100` to `hne-1112`). Not built: every other planned unit and all grammar, because Wiktionary has no more Chhattisgarhi entries and gives no paradigm or rule.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2010 | decks-live | 5 word units, the path, `docs/review-queue/hne.md`. CI green on a0e946fa |

Left for the owner: a Chhattisgarhi speaker's review of `docs/review-queue/hne.md` and of the older first words and phrasebook; a published grammar or speaker for anything beyond this. Branch to delete after merge: `decks/hne-a1-wave1`.

Lesson: the Wiktionary API answered at once with a User-Agent and `maxlag` (no 429 this time); the whole category fits in two requests.
