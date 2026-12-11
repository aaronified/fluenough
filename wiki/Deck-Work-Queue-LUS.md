# Deck work queue: Mizo A1 plan

Status (2026-12-11): owner order: Mizo (`lus`, tracker #1189) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-KFY](Deck-Work-Queue-KFY.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `lus`, Latin script. No change |
| Before | decks-live: phrasebook (Claude-written, doubtful), first words, English layers, `lus-path.yaml` with unit 1 built |
| Sources | en.wiktionary Mizo entries through the kaikki.org dump already in `dictionaries/lus` (742 entries, read 2026-12-11); no live Wiktionary fetch was needed (the API answered 429 at first) |
| Engine | None |

Decisions made by the builder:

- **Words:** picked by A1 theme from the dump; each gloss is Wiktionary's, trimmed only by dropping later senses (the full gloss is in the card note) or a Wiktionary label prefix.
- **Reading:** none (Latin script). **IPA:** none; the dump carries no Wiktionary pronunciation and no Mizo engine exists.
- **Spelling:** Wiktionary's headword, with its tone marks and ṭ; the older first-words cards use plain forms (flagged in the review queue).
- **Themes:** only existing themes; days sit in `calendar`, colours in `describing`, speech and feeling verbs in `more-verbs`, pointing words in `questions`.
- **No examples, no grammar, no script decks:** the source gives none.

## 2. Built

| Unit | Cards |
|---|---|
| family | 20 |
| numbers-big | 10 |
| calendar | 8 |
| time | 13 |
| animals | 21 |
| food | 19 |
| body | 14 |
| things | 20 |
| places | 18 |
| describing (with colours) | 32 |
| everyday-verbs | 33 |
| more-verbs | 18 |
| questions | 16 |

247 cards (`lus-1100` to `lus-1346`).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2015 | decks-live | 13 word units, the path, `docs/review-queue/lus.md` |

Left for the owner: a Mizo speaker's review of `docs/review-queue/lus.md`. Branch to delete after merge: `decks/lus-a1-wave1`.
