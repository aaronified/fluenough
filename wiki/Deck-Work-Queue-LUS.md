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
| describing (with colours) | 36 |
| everyday-verbs | 33 |
| more-verbs | 19 |
| questions | 16 |

247 cards (`lus-1100` to `lus-1346`).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2015 | decks-live | 13 word units, the path, `docs/review-queue/lus.md` |

Left for the owner: a Mizo speaker's review of `docs/review-queue/lus.md`. Branch to delete after merge: `decks/lus-a1-wave1`.

## 4. Completion pass (2026-12-23)

| Measure | Before | After (#2351, #2352) |
|---|---|---|
| Words toward B1 | 276 / 2646 (10.4%) | 810 / 2757 (29.4%) |
| Grammar topics | 0 / 18 | 4 / 18 |
| Culture cards | 0 / 72 | 72 / 72 |
| Stage | Alpha | Alpha |

The plan total rose because `words` was raised on units whose decks exceed it. None was lowered.

| PR | What | State (2026-12-23) |
|---|---|---|
| #2351 | 534 word cards, 4 grammar tables | merged |
| #2352 | culture, 7 proverbs, 32 facts, 16 creators, 6 situation sheets | green and reviewed, open |

Gaps:

| Gap | Reason |
|---|---|
| Words | Wiktionary (entries and translation tables) and the Incubator test wiki are used up, apart from about 45 variants, stem II forms and unsourced multi-word parts. Tatoeba: no Mizo sentences found |
| 14 grammar topics | No sourced forms with English meanings |
| Stem I/II verb pairs (about 150) | No plan topic fits them; owner to decide |
| Situations: taxi, traffic, rail, hotel, post, bank, emergency, work | No sourced sentence with English. archive.org downloads (Lorrain and Savidge 1898, Lewin 1874) are blocked by the network policy |
| Recommendations | Only *Khawnglung Run* has an article; no plot and no director birth year |

Branches to delete after merge: `decks/lus-c-words`, `decks/lus-c-culture`.
