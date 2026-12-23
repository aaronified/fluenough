# Deck work queue: Hausa A1 plan

Status (2026-12-12): owner order: Hausa (`ha`, tracker #385) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md) and [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2028 (`decks/ha-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ha`, Latin script, `tts` ha-NG. No change |
| Before | decks-live: `ha-phrasebook` (20 cards), `ha-first-words` (10 cards), English layers, `ha-path.yaml` of 83 units with unit 1 built, a Wiktionary dictionary pack (1,686 entries) |
| Source | The kaikki.org Wiktionary Hausa dump of 2026-10-30 (2,193 entries, 2.9 MB, read whole) for lemmas, glosses, head lines (gender, plural, feminine, possessed form, verb grade, tone-marked headword) and IPA |
| Engine | None for Hausa in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the source is small and thin in categories, so the words per planned A1 unit up to the A1 mark (`ha-animals`) were named by hand from a read of every usable lemma, and each was checked to be a Wiktionary lemma with a usable sense. Every word, gloss, IPA and form is Wiktionary's; none was written by hand. A script checks that each gloss word occurs in the entry's Wiktionary senses.
- **Dropped:** names, letters, forms-of, spelling variants, ideophones, hyphenated and multi-word entries, headwords written with a combining tilde (r̃), words whose only sense is a definition or religious term, vulgar or rare words, and duplicates of a meaning already built (uba/baba, uwa/mama, takalmi/sandal and the like).
- **Gloss:** the Wiktionary sense (parentheses removed, cut at a comma); a second sense after a semicolon where the word is everyday in both (kai "you; head", gari "town; flour").
- **No readings:** Hausa is written in Latin letters.
- **IPA** only where the entry gives one: the first, broad pronunciation with its tone marks, slashes removed (all new cards have one).
- **Tone and vowel length:** Boko spelling leaves them out. The card keeps the everyday spelling and the note gives Wiktionary's marked headword (ruwā, gidā).
- **Stem notes (owner: say when a word changes its stem):** gender, plural, feminine and possessed form from the head line, a "different stem" line where the unmarked plural does not start with the singular (uwa becomes iyaye), and the verb grade.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; composing lemma data is not allowed.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

409 cards (`ha-0031` to `ha-0439`) in 25 word decks: questions 6, pronouns 15, family 13, numbers 1-20 11, about me 6, everyday verbs 19, adverbs 21, quantities 3, describing 26, time 11, location 8, more verbs 10, work 19, numbers big 9, food 41, groceries 4, market 8, directions 10, transport 9, body 29, places 25, things 35, home 17, clothes 23, animals 31.

Where the source ran out against the plan: the plan asks for about 690 words and the source gave 409. Quantities have 3 of 33 (determiners are few), groceries 4 of 17, about me 6 of 8, questions 6 of 12; the Hausa Wiktionary has about 2,000 lemmas and many are ideophones, Arabic letters, titles and religious terms. Several units run over their plan (describing, food, body, places, things) because the lists gave more usable words.

The one Sonnet review found blockers (rare or specialist words, meanings already on older cards, two parts of speech, a gloss that was a definition); 43 cards were dropped and the rest fixed on the branch. CI also rejected Wiktionary's optional (d) and (t) IPA segments, which were left out.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2028 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/ha.md` |

Left for the owner: a Hausa speaker's review of `docs/review-queue/ha.md` (especially whether the words are A1 level, the glosses, the tone-marked forms); the many A1 words the source does not hold. Branch to delete after merge: `decks/ha-a1-wave1`.

Lesson: Hausa Wiktionary is only a few thousand entries, so a thin wave stops well below the plan; its head lines carry tone-marked forms, gender, plural and a possessed form for nearly every noun, and some headwords use a combining tilde (r̃) the validator should not be given.

## 4. Completion pass (2026-12-23)

B1Progress computed from decks-live's index:

| Measure | Before | After (#2355, #2356) |
|---|---|---|
| Words toward B1 | 419 / 2519 (16.6%) | 1527 / 2860 (53.4%) |
| Grammar topics | 0 / 14 | 8 / 14 |
| Culture cards | 0 / 72 | 72 / 72 |
| Stage | Alpha | Alpha |

The plan total rose because `words` was raised on units whose decks exceed it. None was lowered.

| PR | What | State (2026-12-23) |
|---|---|---|
| #2355 | 1,109 word cards, 8 grammar tables, 11 sentences | merged |
| #2356 | 72 culture cards, 55 proverbs, 35 facts, 8 creators, 3 recommendations, 14 situation sheets, 5 phrasebook cards | merged |
| #2360 | negative possessive table ("not having"); counts no grammar topic | reviewed, to be merged by the orchestrator |

Gaps:

| Gap | Reason |
|---|---|
| Words | Wiktionary (entries and translation tables) is used up apart from names, letters, forms-of, vulgar, hyphenated, definition-only glosses, multi-word headwords with an untaught part, and words the review dropped. Cinema and eating out have no cards |
| Sentences | Very few Tatoeba sentences use only taught words |
| Grammar: be-and-have, imperative, comparison, relative clauses, subordinate clauses, reported speech | No sourced forms in the Wikipedia article, Wikibooks Hausa, the Wiktionary function-word pages and Swadesh list, or the Wiktionary extract |
| Situations | 14 sheets, but post, school, work, bank, traffic and shops have few or no true phrases |
| Recommendations | Gandoki, So Aljannar Duniya and Dan Maraya's songs have no stated year in what was read; Wikidata was not queried |
| Native check | Nothing checked by a Hausa speaker (`docs/review-queue/ha.md`); proverbs keep their books' pre-Boko spelling |

Sources: the en.wikipedia and en.wiktionary APIs returned 429 once each, so Wikimedia data after that came from the dumps of 2026-12-01. Nothing from Incubator. Branches to delete: `decks/ha-c-words`, `decks/ha-c-culture`, `decks/ha-c-grammar` (after merge).
