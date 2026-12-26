# Deck work queue: Lojban A1 plan

Status (2026-12-12): owner order: Lojban (`jbo`, tracker #1194) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Sentences from Tatoeba with attribution. Shape follows [Deck-Work-Queue-EO](Deck-Work-Queue-EO.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `jbo`, Latin script, constructed. No change |
| Before | decks-live: phrasebook (20), first words (10), English layers, `jbo-path.yaml` of 114 units with unit 1 built |
| Sources | en.wiktionary `Appendix:Lojban/<word>` pages (raw wikitext, read 2026-12-12: 1,342 gismu and 347 cmavo); the Tatoeba Lojban export (17,500 sentences, 12,815 with an English link). There is no kaikki extract and no dictionary pack for Lojban |
| Engine | None for Lojban in `tools/` |

Decisions made by the builder:

- **Which words:** Wiktionary has no basic-word category for Lojban, so the cut is a usage count: a gismu or cmavo that occurs in at least 6 Tatoeba sentences (counted once per sentence). That gives about 650 gismu and cmavo with a Wiktionary page, IPA and a gloss; cmavo with no Wiktionary IPA were kept only from a hand-picked list of 60 everyday particles (la, pu, ba, ca, na, ti, ta, vi, and so on). Letterals (by, cy, ...), chemical-style and attitudinal-scale words were left out, as were cards the validator cannot teach alone. Already taught: the 17 words of the first-words and phrasebook decks.
- **Units:** a word goes to the unit of its Wiktionary topic category (Anatomy, Family, Foods, Clothing, Time, Emotions, Occupations, Vehicles, ...), then of a keyword in its gloss, then of a catch-all unit by its guessed part of speech (everyday-verbs 45, more-verbs 70, verbs-3, describing, adjectives-2, things, abstract-words). Cmavo go by hand: pronouns, questions, quantities, time, location, feelings, opinions, addressing; the rest (le, la, nu, ka, se, te, fa, fe, ...) sit in abstract-words. Each unit replaced its planned entry in `jbo-path.yaml`.
- **Gloss:** the first of: the entry's own keyword before the first `;` of its first definition, a translation gloss Wiktionary gives for the word in another entry's list (`<t:...>` or `t=`; some of these are mis-keyed, so the entry's own keyword goes first), the first words of its place structure (a verb's changed to the infinitive); a handful were fixed by hand from the place structure; a cmavo takes its first definition up to `;`. Cut at three alternatives and at 80 characters; dropped when none is clean.
- **Part of speech:** Lojban has no noun/verb split; guessed from the first place structure ("x1 is a ..." noun, "x1 is ..." adjective, "x1 verbs ..." verb) and flagged in the review queue.
- **Place structure** goes in each gismu's English note, only as Wiktionary gives it (first definition, at most 240 characters).
- **IPA** from the Wiktionary entry (with its stress mark and syllable dots); none for the cmavo that have none.
- **Examples:** up to two Tatoeba sentences per card (shortest first, at most 70 characters, at most 9 words, no capitals or punctuation), each word either a card (`ref`) or a Wiktionary entry with a gloss (inline `base`); the card's own word takes an inline base. Sentences with a dotted word are left out (the validator reads `.ui` as `ui`). English translation from Tatoeba, with the Tatoeba id and author in `source`.
- **Not built:** sounds and grammar units, lujvo, names, the rest of the gismu (about 700 below the cut), and cmavo below the cut.

## 2. Built

690 cards (`jbo-0031` to `jbo-0720`), 33 decks in 33 units: questions 5, addressing 4, pronouns 9, family 13, numbers-1-20 8, everyday-verbs 45, quantities 9, describing 70, location 5, more-verbs 70, work 18, food 28, transport 15, body 13, places 7, home 15, time 26, clothes 16, animals 15, weather 8, things 71, school 18, hobbies 10, verbs-3 33, phone 3, nature 18, adjectives-2 21, geography 11, health 5, feelings 29, opinions 14, government 11, abstract-words 47. 645 cards have at least one example.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2040 | decks-live | 33 word decks and English layers, the path, `docs/review-queue/jbo.md` |

Left for the owner: a Lojban speaker's review of `docs/review-queue/jbo.md`; the gismu and cmavo below the usage cut (A2 plan). Branch to delete after merge: `decks/jbo-a1-wave1`.

Lessons (2026-12-12): Wiktionary's Lojban words live in the `Appendix:` namespace, so there is no category dump; `index.php?action=raw` works at about 4 seconds a page (about 40 minutes for the 1,342 gismu with two workers; five workers got throttled). A raw wikitext definition needs its nested templates (`non-gloss`, `l`, `gloss`, `sumti`) resolved before use. CI: the validator reads a leading `.` off a word, a base given by `ref` must not be listed in the layer, a card's own word in its example takes an inline base, and a meaning may not hold separate sentences.

Review (2026-12-12): one Sonnet review found wrong glosses (`to` + a noun), part-of-speech and theme misfits, mismatched examples and about 30 rare cards; all fixed or dropped. Left, as pre-existing or minor: the phrasebook and first-words IPA (written without the c=ʃ, j=ʒ mapping) is outside this PR.

## 4. Proverbs (#2369, 2026-12-23)

No proverbs deck. English Wiktionary (dump, 3,552 Lojban pages) labels no Lojban entry as a proverb; Wikisource, enwikiquote and Gutenberg gave none. Tatoeba has at least 19 Lojban sentences that translate an English sentence tagged `proverb` (for example 3855768, 2793946, 3028386, 4453466, 5300062), but none of the Lojban ones is CC0 and the validator takes only CC0, CC BY 4.0 or CC BY-SA 4.0 for a licensed proverb card, while these are CC BY 2.0 FR. They can be added if the owner allows that licence. Also left for a Lojban speaker: the phrasebook cards `jbo-0022` and `jbo-0025`, kept off the situation sheets (`docs/review-queue/jbo.md`).

## 5. Completion pass (2026-12-23)

Sources: the official en.wiktionary dump of 2026-12-01 (the API returned 429) and Tatoeba. No Wikimedia Incubator material.

| Measure | Before | After #2368 |
|---|---|---|
| Planned B1 words written | 700 of 1,872 (37%) | 1,525 of 1,872 (81%), from decks-live's index |
| Grammar topics | 0 of 91 | 0 of 91 |
| Culture cards | 0 of 72 | 0 (72 of 72 once #2369 merges) |
| Stage | alpha | alpha |

| PR | What | State |
|---|---|---|
| #2368 | 1,526 word cards (`jbo-0721` to `jbo-2248`) | merged by the orchestrator |
| #2369 | 72 culture cards, 14 situation sheets, 5 creators, 4 recommendations | reviewed, green, open |

Gaps:

- Words: every Wiktionary candidate with a gloss of its own is used; the rest are rafsi pages, pages with no definition, spelling variants. The shortfall to 1,872 is units whose themes have too few words (help 0 of 15, workplace 4 of 30, news 4 of 40, and others).
- Grammar units (including sound-differences) and Tatoeba sentence decks: not built, so the app shows alpha.
- Proverbs: section 4.
- Lojban authors Robin Lee Powell and selpa'i: not recommended, no sourced year or birth year.

## Gap fill, 2026-12-25 (deck audit group C)

#2582 (merged): 21 of 91 grammar topics. Planned still: sounds; topics with under 3 Tatoeba sentences using only taught words; dotted cmavo and cmevla (the validator reads the dots as errors); rules not in the English Wikipedia article (Wikibooks is refused by the proxy); rafsi and lujvo topics not attempted.
