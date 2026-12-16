# Deck work queue: Telugu completion pass

Source of truth: this wiki page. Telugu completion pass of 2026-12-16 (owner order: "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba"). Related: [Plan-Language-Completeness](Plan-Language-Completeness.md), [Plan-Culture-Telugu](Plan-Culture-Telugu.md), [Dictionary-Lang-te](Dictionary-Lang-te.md).

## 1. B1Progress for `te`

Method: `B1Progress.of` in `lib/core/decks/language_catalog.dart`, mirrored in Python over `decks/index.json` of `decks-live` (2026-12-16), course taught from English. Words = Σ min(words a unit has, its planned words) ÷ Σ planned words over the units up to the one marked B1. Culture = culture-genre shelf cards ÷ 72, capped at 1.

| Measure | Before this pass | After this pass |
|---|---|---|
| Units in path / B1 unit index | 121 / 116 | 121 / 116 |
| Planned words to B1 | 2,873 | 2,873 |
| Written words | 2,873 (100%) | 2,873 (100%) |
| Units to B1 not written, or short of plan | 0 | 0 |
| Grammar topics taught / planned | 59 / 59 | 59 / 59 |
| A1 and B1 written to their end | yes / yes | yes / yes |
| Culture cards (`te-culture-1` to `-4`, 18 each) | 72 of 72 | 72 of 72 |
| Stage | Complete | Complete |
| Situation sheets | 10 | 13 (pull request #2135) |

B1 plus culture is already met, and it is the smaller bound against the Wiktionary and Tatoeba maximum, so no word, grammar or culture gap remains on the app's measure. The path file's planned word counts were not touched.

## 2. Situations

`decks/te/te-situations.yaml` on `decks-live` had 10 sheets (taxi, shops, eat, doctor, traffic, rail, hotel, post-bank, greetings, emergencies). Pull request #2135 adds three, using the icons the file did not yet use: `school`, `work`, `travel`. Rules kept: sheets list ids of existing Telugu cards only, titles are English only (no composed Telugu), every card is a widely used word or phrase already in a deck.

The remaining icon `bank` is not given its own sheet: bank phrases sit on `post-bank` and no further sourced bank cards exist. The icon set is fixed by `SITUATION_ICONS` in `tools/validate_decks.py`, so a 14th sheet needs a new icon, which is an app change.

## 3. Dictionary gaps and exhausted sources

| Item | Status and one-line reason |
|---|---|
| Wiktionary headwords | Exhausted: 14,362 entries in the dictionary pack, the whole Telugu-script Wiktionary extract after the block lists ([Dictionary-Lang-te](Dictionary-Lang-te.md)). |
| Tatoeba sentences | Exhausted: 162 Tatoeba sentences on 117 entries, all that Tatoeba's `tel` set has with English translations. |
| Culture beyond 72 | Not planned: the target is 72 and met; more poets were dropped for the reasons in [Plan-Culture-Telugu](Plan-Culture-Telugu.md). |
| Telugu titles on the new sheets | Left out: no sourced rendering exists; owner order bars composed content. |

## 4. Review status

All additions are unreviewed and reach the learner through the app's review mechanism (`docs/review-queue/te.md`); owner, 2026-11-13: no named reviewer.
