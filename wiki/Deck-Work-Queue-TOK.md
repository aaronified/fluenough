# Deck work queue: Toki Pona completion pass

Status (2026-12-23): both PRs are reviewed and green, **not merged** (the session's permission check refused the merge).

## Audit (before)

B1Progress (`language_catalog.dart`, from decks-live's index): planned words 138, written 138 (100%), grammar 28/28, stage Complete, culture 0/72. No situations, topics, facts, proverbs, creators or recommendations.

## PRs, in merge order

| Order | PR | What | Head |
|---|---|---|---|
| 1 | #2362 | 13 situation sheets, 33 topics, 50 facts | `fdb3a7d` |
| 2 | #2364 | culture 72/72 (`tok-12000`..`tok-12071`), 26 proverbs (`tok-12100`..`tok-12125`), 3 creators, 4 recommendations, `docs/review-queue/tok.md` | `5ca7a07` |

B1Progress after both: words and grammar unchanged (138/138, 28/28, Complete); culture 72/72.

## Gaps

| Gap | Reason |
|---|---|
| `rail` situation sheet | no card names a bus or a train |
| Recommendations: 4 of about 20 | a creator needs a sourced birth year; Wikidata was not searched (Wikimedia API returned 429) |
| Wiktionary quotes from lipu tenpo, lipu kule, mun monsuta | authors use pen names with no known birth year |
| Tatoeba sentences as culture | CC BY 2.0 FR is not an allowed `licensed` basis |

## For the owner

- 63 of the 72 culture cards are Beatrix Potter in jan Ke Tami's CC0 translation, not original Toki Pona culture.
- The 35 cards from Sonja Lang's book are labelled `CC0-1.0`; the sources say "public domain" (English Wikisource and Wikipedia, citing a post on X that no agent has read). The validator has no basis for a living author's public-domain release.
- Situations and cards are not checked by a Toki Pona speaker.
