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

- **Which words:** Wiktionary's own basic-word categories, in the pack: `Category:Esperanto BRO1` to `BRO4` (Baza Radikaro Oficiala, groups 1 to 4) and the NEAB GCSE topic lists `GCSE0` to `GCSE16`. Together 705 headwords, 692 usable after dropping the letter-name entries, `la` (its first entry is the solfège note) and words the first deck already teaches. A frequency count (Wiktionary's Wikipedia and Tekstaro 2023 lists) was tried first and set aside: it ranks encyclopedia words (army, government) above beginner words.
- **Units:** a GCSE topic maps to a planned unit of the path (Personal identification to about-me, House and Home to home, Education and Career to work, Holidays and Travel to transport, Food and Drink to food, Places and Services to places, Shopping and Money to market, Health to body, Weather to weather, and so on); BRO words without a topic go to a hand-made grouping (days, months, body, family, animals) or by part of speech. Each unit replaced its planned entry in `eo-path.yaml`.
- **Gloss:** the first Wiktionary sense, cut at the first full stop, colon or, if over 70 characters, comma or bracket.
- **No readings:** Esperanto is written as read.
- **IPA** only where the Wiktionary entry gives a /IPA/ (688 of 692), with its stress mark.
- **Examples:** up to two Tatoeba sentences per card (shortest first, at most 70 characters, English translation from Tatoeba), each with its Tatoeba id and author in `source` and in the card's note (CC BY 2.0 FR); only sentences whose every word the pack could resolve, with `bases` from its inflection tables (CI rejects an example word with no base).
- **Not built:** sounds and script guide, the grammar units, the rest of BRO 5 to 9 (the A2 plan); no source text for grammar.

## 2. Built

692 cards (`eo-0031` to `eo-0722`), 24 decks in 24 units: pronouns 28, family 12, numbers 11, about-me 45, everyday-verbs 45, adverbs 63, describing 59, location 33, more-verbs 80, work 34, market 24, food 20, transport 51, body 14, places 16, home 12, time 18, daily-life 10, calendar 17, animals 3, weather 6, things 72, hobbies 14, nature 8.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2018 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/eo.md` |

Left for the owner: an Esperanto speaker's review of `docs/review-queue/eo.md`; BRO 5 to 9 (about 460 more words) for a later wave. Branch to delete after merge: `decks/eo-a1-wave1`.

Lesson: the kaikki dump carries the Wiktionary basic-word categories on each sense, and the category pages need no API call.

CI lessons (2026-12-11): a layer allows one deck per theme per native language, so a theme is one deck, never `-2`; every word of an example must be a taught card or have a `bases` entry; a card target of several words needs per-word bases.

## Completion pass 2026-12-18

Owner order: take Esperanto to Complete (Wiktionary + Tatoeba maximum, or the B1 plan plus 72 culture cards). Everything sourced from the kaikki.org Wiktionary dump (2026-10-30), Tatoeba (epo, eng, links, detailed export for authors; downloaded 2026-12-18), English Wikipedia (grammar notes, creators), English and Esperanto Wikisource (provenance), Wikidata. Nothing composed. Each PR had one Sonnet review; blocking findings were fixed before merge.

| PR | What |
|---|---|
| #2267 | A1-gap and A2 word units: 21 decks, 823 cards (`eo-1000` to `eo-1822`) |
| #2268 | Culture: 73 cards (`eo-culture-1..4`, `eo-12000`..), 38 proverbs (`eo-proverbs-1..2`), 6 creators, [Plan-Culture-Esperanto](Plan-Culture-Esperanto.md) |
| #2269 | B1 word units: 25 decks (`eo-2000` to `eo-3268`, after review drops and refills) |
| #2270, #2275 | Tatoeba sentence decks beside the word decks: A1 and A2 (about 1,100) and B1 (about 600) sentences, `eo-8000` to `eo-9743` |
| #2271 | `eo-situations`: 14 sheets (all 14 icons), existing card ids only |
| #2274 | Grammar: all 83 topics (`eo-grammar-<topic>`, 1,091 entries), 80 grammar sentence decks (`eo-11000` to `eo-11949`), and `eo-sound-differences-words` (16 cards, `eo-5000` to `eo-5015`; the unit's planned words raised 12 to 16) |

### B1Progress (the app's own measure, computed from `decks/index.json` of decks-live and `eo-path.yaml`)

| Measure | Before | After |
|---|---|---|
| Stage | Alpha | Complete (no planned unit left up to the B1 mark) |
| Planned words to B1 | 2,619 | 2,623 (one unit raised 12 to 16, nothing lowered) |
| Written words (each unit capped at plan) | 702 (26.8 percent) | every unit at or above plan; 2,607 of 2,619 in the index before the grammar PR (99.5 percent), the remaining 12 are the sound-differences unit, closed by #2274 |
| Grammar topics written | 0 of 83 | 83 of 83 |
| Culture cards | 0 of 72 | 73 of 72 |
| Situations | none | 14 sheets |

The index after #2274 had not been regenerated by decks-live's bot when this was written; the "after" for words and grammar is derived from the merged path file (no `planned:` left, 83 topics, all units at plan) and the last index.

### Gaps and reasons

- Words: derived words by regular affixes are not cards (the path teaches them as rules); lemmas with no Wiktionary entry were dropped (helpanto, averto, kreditkarto, lernanto, horaro and others); sense overrides need an Esperanto speaker's check; some B1 units (money, law, cinema, language-community) needed topic-category filler, and a few refills fit their unit loosely (kopirajto, kontrabando, efekto); abstract-words holds time-of-day words; 105 cards have no example because Tatoeba has none.
- Culture: authors who died after 1955 (Kabe, Privat, Kalocsay, Schwartz, Omelka, Auld, Piron) excluded for rights; translators without a known death year left out; foreign-verse English that is not a translation of the Esperanto left out; Zamenhof's own text supplies most cards; proverbs stop at 38 because only 33 Proverbaro sayings have a Wiktionary translation, plus 5 Wiktionary proverb entries. Anonymous proverbs carry jurisdiction US, which a reviewer should confirm.
- Grammar: Wiktionary lists few items for esti (6), reflexive-si (2), possessive-sia (4), reported-speech (6), prefix-eks (2); no sentence deck for penultimate-stress, foreign-words and elision (nothing selects them); `Appendix:Esperanto correlatives` returned empty text through the API, so Wikipedia's vocabulary page was used; non-Latin glosses dropped.
- Sentences: only sentences whose every word maps to a course card or a Wiktionary lemma were used; violent, hateful, sexual, religious-slur and politically loaded ones were dropped; units with too few sentences have none (phrasebook, first words).
- Situations: the `post` sheet has no phrases (no sourced phrase fits); other sheets hold 1 to 4 phrases because the course has few whole phrases.
- Topics (`eo-topics.yaml`, kind topics): not built; names and summaries would need composed text. Candidates for later: correlatives, affixes and word building, accusative, tenses and participles, the six marked letters.
- Rate limits: Wikimedia answered slowly through the shared proxy IP; 429 was honoured and no host was blocked.
- Nothing is checked by an Esperanto speaker; review rows are in `docs/review-queue/eo.md`.

CI lessons: no `theme` on sentence decks; card-level `source` must be a mapping, so the Tatoeba attribution is in the note's source string; a layer `native` with two sentences is rejected; Cyrillic or Greek text needs a transliteration; one base per distinct word in a sentence; `docs/review-queue/eo.md` conflicts on every merge (keep both sides). Follow-up outside this pass: the Esperanto speaker's review, and a `topics` deck.
