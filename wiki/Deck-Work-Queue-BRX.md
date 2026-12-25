# Deck work queue: Bodo A1 plan

Status (2026-12-06): owner order: Bodo (`brx`, tracker #1169) to the A1 mark of `brx-path.yaml` (`brx-animals`), complete as far as Wiktionary (or Tatoeba, Wikipedia) can fill it, nothing composed; then stop. No A2, B1 or genre decks. Shape follows [Deck-Work-Queue-MNI](Deck-Work-Queue-MNI.md): deck PR to decks-live, no engine.

## 1. Audit and decisions (2026-12-06)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `brx`, `iso639_3: brx`, scripts `["devanagari"]` only. Confirmed: Bodo is taught in Devanagari. No change |
| Before | decks-live: `brx-phrasebook` (20 cards), `brx-first-words` (24 cards), English layers, `brx-path.yaml` of 87 units with unit 1 built; no Bodo dictionary pack (no kaikki extract) |
| Sources | The en.wiktionary category "Bodo (India) lemmas" via the MediaWiki API: 71 lemma pages (77 members with subcategories), wikitext read on 2026-12-06. Tatoeba: unreachable from the session. en.wikipedia was rate limited (HTTP 429) and not read |
| Engine | None. Wiktionary has an IPA line on four entries only (दै, गं, दाव, बिमा) and those use tone marks, so no rules are citable; no `transcribe.py` function, no `phonetic` field, no IPA on the new cards |

Decisions made by the builder:

- **Reading is the entry's own romanisation** (`tr=`, or its Roman headword parameter, or one pronunciation line for गान्दु). A word with none of these is left out, not romanised.
- **One Wiktionary entry is one card**; extra senses and alternative spellings go in a second note. Entries glossed with two unrelated senses (मोसा tiger / dance) are dropped.
- **Cards the first words already teach** (से, बिमा, बिफा, दै, जि, थाम, आं, मुं, हिनजाव, मानसि, गथ, साहा, मायरं) are not repeated.
- **No examples, no `bases`**: Wiktionary has one usage example (मुं) and it is already a first word.

## 2. What was learned

- **The source is thin:** 71 lemma pages, of which about 30 are usable word cards after removing first-word duplicates, proper nouns (languages, peoples), forms of other entries and entries without a reading.
- **Built:** everyday verbs 4, describing 2, body 2, places 5, things 7, food 2, family 1, time 1, animals 7 (30 cards, brx-1100..1130).

Not built, with the reason:

| Unit | Why |
|---|---|
| sound differences, script letters, conjuncts, accent marks | no source for a Bodo-specific letter or sound list was read (Wikipedia was rate limited; Wiktionary has only the letter entry ʼ) |
| questions, pronouns, about-me, adverbs, quantities, location, work, market, directions, transport, home, clothes | no usable Wiktionary entries |
| numbers 1-20, numbers-big | only zero (लाथिख') is new; ten and three are already first words |
| weather and nature words (अखाफोर moon, अख्रां sky, अर fire, बार air) | belong to units after the A1 mark; left out |
| words without a romanisation (गाब colour, राव language, दावदै egg, हादोर country, हादरमा continent, जोमै cloud) | no reading in the source |
| grammar units | Wiktionary gives no paradigm or rule; every table cell would be composed |

## 3. Final state, 2026-12-06

| PR | Base | What |
|---|---|---|
| #1997 | decks-live | 9 word units (30 cards), the path to the A1 mark, `docs/review-queue/brx.md`. Open |

Left for the owner:

- A Bodo speaker's review of `docs/review-queue/brx.md`, of the 24 first words (their Devanagari spellings of two and four to nine are unconfirmed) and of the 20 doubtful phrasebook cards.
- A published grammar or a speaker for grammar units, examples, scripts and IPA; the Wikipedia articles on the Boro language and the Bodo script, and Tatoeba, if they become reachable.
- A phonetician for any engine.
- Branch to delete after merge: `decks/brx-a1-wave1`.

## 4. Completion pass, 2026-12-23

Goal: Wiktionary + Tatoeba maximum (smaller than B1 + culture), with culture, proverbs, creators, recommendations and situations where sourced. Both PRs merged to decks-live with one Sonnet review each.

| Measure (`B1Progress`) | Before | After |
|---|---|---|
| Planned words written | 55 / 2501 (2%) | 341 / 2814 (12%) |
| Grammar topics | 0 / 20 | 2 / 20 |
| Path units written | 11 / 87 | 49 / 88 |
| Culture cards | 0 / 72 | 72 / 72 |
| Stage | Alpha | Alpha |

The planned total rose because the A1 pass had lowered the word counts of filled units; they are restored.

| PR | What |
|---|---|
| #2332 | 289 word cards, two pronoun grammar decks |
| #2333 | 72 culture cards, 3 proverbs, 3 situation sheets, 2 more creators, 4 more recommendations |

Sources, replacing the "source is thin" finding of section 2: the Bodo Wiktionary test wiki on Wikimedia Incubator (mostly one contributor, unreviewed, CC BY-SA 4.0), the en.wiktionary, enwiki, Wikidata and Incubator dumps of 2026-12-01 from dumps.wikimedia.org (the APIs returned 429), and Tatoeba's Bodo export (11 sentences).

| Gap | Reason |
|---|---|
| Example sentences (523 held back, recoverable from commit `64c923f6c` of #2332) | brx has a B1 plan, so every word of an example needs a taught card or a `bases` entry, and no source gives the base words. A Bodo reader can supply them (review queue) |
| Words to B1 | the sources are used up; sexual or vulgar entries and entries with no English gloss or reading were left out |
| Grammar beyond pronouns and case markers | no sourced paradigms |
| Proverbs | only 3 have English; the Wikisource dump has no Bodo proverbs |
| Recommendations for films Jwlwi, Dau Huduni Methai and Sahitya Akademi books | no sourced birth or publication year |

No Bodo branches are left on the remote.

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Also in PR #2568 (waiting to merge): sound differences (8 aspiration pairs from the article "Boro language (India)"). Left out: the tone contrast (course readings mark no tone).
