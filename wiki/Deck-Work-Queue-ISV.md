# Deck work queue: Interslavic completion pass

Interslavic (`isv`), completion session of 2026-12-23. Tracker #1195.

## B1Progress

| Measure | Before | decks-live now | After #2371 and #2372 |
|---|---|---|---|
| Words | 10 / 2,792 | 10 / 2,792 | 2,792 / 2,792 |
| Grammar topics | 0 / 60 | 0 / 60 | 57 / 57 |
| Culture cards | 0 / 72 | 72 / 72 | 72 / 72 |
| Stage | Alpha | Alpha | Complete |

The 3 Cyrillic script topics became alphabet decks and left the grammar count, as the path's header says.

## Pull requests

| PR | Branch | Content | State |
|---|---|---|---|
| #2370 | `decks/isv-c-culture` | culture (72), 1 proverb, 6 creators, 6 recommendations | merged |
| #2371 | `decks/isv-c-words` | word units | open, CI green, reviewed; merge first |
| #2372 | `decks/isv-c-grammar` | grammar, sound differences, Cyrillic, 20 situation cards | open, CI green, reviewed; stacked on #2371, merge second |

## Sources

| Source | Used for | Licence note |
|---|---|---|
| Wikimedia Incubator test Wiktionary (`Wt/isv`, dump) | words, grammar tables, proverb | CC BY-SA 4.0 by Wikimedia site terms; the dump does not state it; test wiki, no speaker check |
| Wikimedia Incubator test Wikipedia (`Wp/isv`, dump) | culture card titles, word ranking | as above |
| English Wikipedia (dump of 2026-12-01) | culture meanings, creators, recommendations | CC BY-SA 4.0 |
| Tatoeba | example sentence tables, situations | CC BY 2.0 FR |

The Wikimedia APIs answered 429 (four calls, then none); everything after came from dumps.wikimedia.org. kaikki has no Interslavic extract; en.wiktionary has only 98 appendix entries (not used).

## Open items

| Item | Reason |
|---|---|
| False friends unit (30 words) | No source marks them as false friends; the choice is the builder's judgement. Keep, replace or drop |
| Speaker check | `docs/review-queue/isv.md`: test-wiki content, proverb `isv-9100`, inferred scripts and levels in recommendations |
| Theme placement | Words were placed from their English glosses; later B1 units are loose |
| Proverbs | 1 found with a sourced English meaning (Tatoeba and Incubator searched; Wikisource not) |
| Recommendation left out | The 2025 novel *Nehaj Nesut Nas Běle Oblaky*: no birth year for the author |
