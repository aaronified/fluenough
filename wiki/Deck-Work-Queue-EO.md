# Deck work queue: Esperanto A1 plan

Status (2026-12-11): owner order: Esperanto (`eo`, tracker #388) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Sentences may come from Tatoeba with attribution. Shape follows [Deck-Work-Queue-KHA](Deck-Work-Queue-KHA.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `eo`, Latin script, constructed. No change |
| Before | decks-live: phrasebook (20), first words (10), English layers, `eo-path.yaml` of 112 units with unit 1 built |
| Sources | The Esperanto dictionary pack on decks-live (17,889 lemmas, from the kaikki.org Wiktionary extract of 2026-10-30, with Tatoeba sentences); the kaikki dump itself for IPA and categories; en.wiktionary category pages read on 2026-12-11 |
| Engine | None for Esperanto in `tools/` |

Decisions made by the builder:

- **Which words:** Wiktionary's own basic-word categories, in the pack: `Category:Esperanto BRO1` to `BRO4` (Baza Radikaro Oficiala, groups 1 to 4) and the NEAB GCSE topic lists `GCSE0` to `GCSE16`. Together 705 headwords, 694 usable after dropping the letter-name entries, `la` (its first entry is the solfège note) and words the first deck already teaches. A frequency count (Wiktionary's Wikipedia and Tekstaro 2023 lists) was tried first and set aside: it ranks encyclopedia words (army, government) above beginner words.
- **Units:** a GCSE topic maps to a planned unit of the path (Personal identification to about-me, House and Home to home, Education and Career to work, Holidays and Travel to transport, Food and Drink to food, Places and Services to places, Shopping and Money to market, Health to body, Weather to weather, and so on); BRO words without a topic go to a hand-made grouping (days, months, body, family, animals) or by part of speech. Each unit replaced its planned entry in `eo-path.yaml`.
- **Gloss:** the first Wiktionary sense, cut at the first full stop, colon or, if over 70 characters, comma or bracket.
- **No readings:** Esperanto is written as read.
- **IPA** only where the Wiktionary entry gives a /IPA/ (690 of 694), with its stress mark.
- **Examples:** up to two Tatoeba sentences per card (shortest first, at most 70 characters, English translation from Tatoeba), each with its Tatoeba id and author in `source` and in the card's note (CC BY 2.0 FR); only sentences whose every word the pack could resolve, with `bases` from its inflection tables (CI rejects an example word with no base).
- **Not built:** sounds and script guide, the grammar units, the rest of BRO 5 to 9 (the A2 plan); no source text for grammar.

## 2. Built

694 cards (`eo-0031` to `eo-0724`), 24 decks in 24 units: pronouns 28, family 12, numbers 11, about-me 45, everyday-verbs 45, adverbs 63, describing 59, location 33, more-verbs 80, work 34, market 24, food 20, transport 51, body 14, places 16, home 12, time 18, daily-life 10, calendar 17, animals 3, weather 6, things 72, hobbies 14, nature 8.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2018 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/eo.md` |

Left for the owner: an Esperanto speaker's review of `docs/review-queue/eo.md`; BRO 5 to 9 (about 460 more words) for a later wave. Branch to delete after merge: `decks/eo-a1-wave1`.

Lesson: the kaikki dump carries the Wiktionary basic-word categories on each sense, and the category pages need no API call.

CI lessons (2026-12-11): a layer allows one deck per theme per native language, so a theme is one deck, never `-2`; every word of an example must be a taught card or have a `bases` entry; a card target of several words needs per-word bases.
