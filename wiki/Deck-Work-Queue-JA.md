# Deck work queue: Japanese completion pass (2026-12-17)

Owner order 2026-12-16: "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba." Earlier Japanese rule kept: basic kanji only (about 1000 kanji by B1 stays deferred, issue #1146).

## 1. B1Progress for `ja` (measured 2026-12-17)

Computed with the logic of `B1Progress.of` (`lib/core/decks/language_catalog.dart`) over `decks/index.json` on `decks-live` (d56982ac3), native `en`.

| Measure | Before | Target | Result |
|---|---|---|---|
| Path units | 170 (A1 mark at 45, A2 mark, B1 mark at 168) | all written | 170 of 170 written |
| Planned words up to B1 | 3,205 | 3,205 | 3,205 written (100%) |
| Grammar topics up to B1 | 85 | 85 | 85 taught (100%) |
| Culture cards | 72 (`ja-culture-1` to `4`, 18 each) | 72 | 72 of 72 (100%) |
| Stage | Complete | Complete | Complete |

Japanese is already Complete on the app's measure, so the B1-plus-culture bound is met. No path word count is lowered.

## 2. Gaps and sources

| Gap | Status |
|---|---|
| Situations: 10 sheets (taxi, shops, eat, doctor, rail, traffic, hotel, post, greeting, emergency); `bank`, `school`, `work`, `travel` icons unused | Done: PR #2144 merged to decks-live (14 sheets; bank 8/19, school 13/20, work 12/20, travel 12/20 phrases/words, existing sourced `ja-` cards only). Review nits (non-blocking): a few weak-fit cards (`ja-1867`, `ja-1873`, `ja-1875`, `ja-1835`, `ja-0730`) |
| Kanji beyond the basic set | Deferred by owner rule (#1146) |
| Culture decks | Full (72 of 72); no further public-domain translation is needed |
| Dictionary | Pack built (75,643 entries, Wiktionary only; no Tatoeba, because a Japanese sentence has no spaces to link words to entries): see [Dictionary-Lang-ja](Dictionary-Lang-ja.md) |

Exhausted sources: none queued beyond the above. Tatoeba and Wiktionary additions past the B1 plan would exceed "B1+culture, whichever is smaller" and are not built.
