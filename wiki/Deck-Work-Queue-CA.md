# Deck work queue: Catalan A1 plan

Status (2026-12-11): owner order: Catalan (`ca`, tracker #360) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-PT](Deck-Work-Queue-PT.md): one deck PR to decks-live, no engine. Deck PR: #2022 (`decks/ca-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ca`, Latin script, `tts` ca-ES. No change |
| Before | decks-live: `ca-phrasebook` (21 cards), `ca-first-words` (10 cards), English layers, `ca-path.yaml` of 88 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (247 MB, read whole) for senses, head templates, forms and IPA |
| Engine | None for Catalan in `tools/`; no `phonetic` written |
| Variety | Central Catalan (matches `tts: ca-ES`); IPA is the transcription Wiktionary tags Central, written there in [ ] and given here without brackets |

Decisions made by the builder:

- **Which words:** Wiktionary has no basic-word category for Catalan. Words were named per planned A1 unit (up to `ca-animals`) from everyday Catalan, and each was kept only if the dump has a lemma entry with a usable gloss. Dropped: inflected-form-only entries (feminine and plural nouns such as nena, amiga), vulgar, archaic, rare and dialect-only senses, castells jargon senses. A word repeated across units is one card.
- **Gloss:** the first Wiktionary sense, short qualifiers in brackets kept, cut to about 46 characters at a comma or semicolon; for about 45 words another Wiktionary sense or a shortened form was chosen (listed in `docs/review-queue/ca.md`).
- **No readings:** Catalan is written as read.
- **IPA** only where the entry gives a Central transcription (about 750 of 760 cards); none otherwise.
- **Gender, feminine and plural** from the entry's head template and forms (noted on the card).
- **Examples:** none (the validator wants a `bases` entry for every word of an example, which needs a lemma source).
- **Not built:** grammar units, groceries (no clean category), sound and script decks, units after the A1 mark.

## 2. Built

760 cards (`ca-0032` to `ca-0791`), 24 word decks in 24 units: about me 21, adverbs 45, animals 45, body 37, clothes 24, describing 61, directions 19, everyday verbs 45, family 30, food 68, home 21, location 16, market 17, more verbs 53, numbers 1 20 20, numbers big 11, places 39, pronouns 37, quantities 23, questions 9, things 39, time 16, transport 25, work 39.

The planned count of about 690 was exceeded; where a unit is below its plan (location 16 of 15 is on plan, time 16 of 19, numbers-big 11 of 14, questions 9 of 12) the dump had no further lemma that fits.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2022 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/ca.md` |

Left for the owner: a Catalan speaker's review of `docs/review-queue/ca.md` (especially whether the words are A1 level, and the pronoun glosses). Branch to delete after merge: `decks/ca-a1-wave1`.

Review (one Sonnet review): wrong senses taken as first gloss (cargol, front, barba, estació, porta, cotxe, mòbil and others) and adjective senses for job and object nouns were fixed by choosing the noun sense, or dropping the word (treballar, fam, cargol).

## Completion pass (2026-12-18)

Owner order: take Catalan to Complete (Wiktionary + Tatoeba maximum, or B1 + culture, whichever is smaller; owner blanket approval for merging, 2026-12-16). Everything sourced, nothing composed. Sources: kaikki.org Wiktionary Catalan dump, Wiktionary frequency list, Tatoeba cat/eng (sentences, links, authors), English Wikipedia (grammar rules, article leads), English Wikiquote (proverbs), Wikidata (author dates, labels). Each PR had one Sonnet review; findings were fixed before merge.

### B1Progress (from decks-live)

| Measure | Before | After |
|---|---|---|
| B1 planned words written | 770 of 2,887 (26.7%) | 2,778 of 2,887 (96.2%), counted from the words decks of the path units; the index at its last regeneration showed 2,564 (88.8%) before the top-up |
| Grammar topics taught | 0 of 23 | 23 of 23 |
| Culture cards | 0 of 72 | 76 (bar full) |
| Planned units still unwritten up to B1 | 62 | 0 |

### PRs merged to decks-live

| PR | What |
|---|---|
| #2279 | A1 gaps: groceries, daily-life, weather, calendar (86 words, 53 sentences) |
| #2283 | A2 word units, festivals to geography (17 units) |
| #2284, #2285 | B1 word units, health to abstract-words (22 units) |
| #2288 | Top-up: 214 more words, 6 sentences |
| #2289 | Fix: 400 wrong sentence bases (articles and weak pronouns pointed at `ell`), 50 ambiguous sentences dropped |
| #2282 | Grammar: all 23 topics (table decks from Wiktionary forms, Tatoeba sentence decks, split-slot decks, 12 common sound pairs) |
| #2286 | Culture: 4 decks, 76 cards, 14 creators (27 public-domain passages quoted from Wiktionary, 49 Wikipedia title and first sentence) |
| #2287 | 47 proverbs, 71 multi-word cards, 13 situations sheets |

Ids: words ca-1000..1916, 6000..7199, 11000..11334; grammar sentences ca-2000..2251; culture, proverbs and multi-word ca-4000..4423; word sentences ca-8000..10559, 11200..11206.

### Gaps and reasons

- 109 planned words still unbuilt (planned `words` never lowered). Per unit: festivals 10, shopping 9, illness 4, eating-out 2, cooking 1, school 3, hobbies 3, chores 8, appearance 7, verbs-3 1, journey 9, workplace 1, health 1, feelings 2, news 2, travel 15, government 1, technology 4, cinema 4, arts 6, weddings 9, emergencies 6. Tried: Wiktionary sense categories at a looser bar, Wikidata Catalan labels by class, Catalan Wikipedia categories, the frequency list, all Tatoeba forms. The rest are obscure or without a usable gloss. Wikisource and Gutenberg frequency lists add no new glossed lemma.
- Recommendations not extended: the format needs a briefing and 3 to 8 quiz questions per entry; the questions could only be generated mechanically from Wikidata facts and Wikimedia was rate-limiting (429). Retry when the limit eases.
- Passive (7 sentences) and conditional-clauses (17) are thin: the Tatoeba cat-eng pool is about 2,900 usable pairs. Wikisource and Gutenberg texts have no English translation, so a card cannot be made without composing one.
- No grammar deck for articles-in-sentences or gender-in-sentences: agreement cannot be detected from sources by form matching.
- Culture: Correfoc, Sant Jordi, Montserrat, Cava and three folklore titles left out (no usable English page); five authors who died 1946 to 1955 left out by the plan's 1945 floor; eight creator bios are built from Wikidata descriptions, not Wikipedia.
- Left for the owner: a Catalan speaker's review of `docs/review-queue/ca.md`; the Spanish 80-year term for authors who died before 1987 should be confirmed before the culture decks ship. Branches left to delete: none known (merged PRs delete their head).
- Lessons: Wiktionary's pronoun table lists all weak pronouns under one lemma, so resolve articles and clitics by hand-checked map; a phrasebook card is not a taught word for the `bases` check; Wikimedia hosts rate-limit hard (429), request sequentially.
