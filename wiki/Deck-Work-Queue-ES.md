# Deck work queue: Spanish completion pass (2026-12-17)

Owner order 2026-12-16: "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba."

## B1Progress (computed from `decks-live` `decks/index.json`, logic of `lib/core/decks/language_catalog.dart`)

| Measure | Before | After |
|---|---|---|
| Planned words up to B1 (units 0 to 101) | 2060 | 2060 |
| Written words (min of has, planned) | 2060 (100%) | 2060 (100%) |
| Grammar topics written / planned | 32 / 32 | 32 / 32 |
| Unwritten units up to B1 | 0 | 0 |
| Culture | 72 / 72 (`es-culture-1` to `-4`, 18 each) | 72 / 72 |
| Stage | Complete | Complete |
| Situation sheets | 10 of 14 icons | 13 of 14 icons (adds school, work, travel) |

B1 plus culture is already met, and it is the smaller target, so no new word, grammar or culture cards were needed. Nothing was composed: the new sheets list ids of existing cards only.

## Situations

`decks/es/es-situations.yaml` now has 13 sheets. Unused icon: `bank`, because `post-bank` already covers the bank (an icon is used once per file).

## Gaps and exhausted sources

- No Spanish card exists for classroom phrases beyond the six in `es-school-sentences`; the school sheet is words-led. Adding phrases means new Tatoeba-sourced cards, left for a later batch.
- Culture beyond 72: only from public-domain English translations with translator, year and rights recorded; none identified in this pass.
- Wiktionary/Tatoeba maximum was not pursued, as B1 plus culture is the smaller target.
