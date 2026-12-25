# Deck work queue: Hebrew A1 plan

Status (2026-12-12): owner order: Hebrew (`he`, tracker #375) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-YI](Deck-Work-Queue-YI.md): one deck PR to decks-live, no engine. Deck PR: #2037 (`decks/he-a1-wave1` to `decks-live`). Modern Hebrew only.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `he`, Hebrew script, right to left. No change |
| Before | decks-live: `he-phrasebook` (20 cards), `he-first-words` (10 cards), English layers, `he-path.yaml` of 90 units with unit 1 built, a Wiktionary dictionary pack (11,757 entries) |
| Source | The kaikki.org Wiktionary dump of 2026-10-30 (60 MB, read whole) for lemmas, pointed spelling (`wv`), romanisation (`tr`), gender, plural, binyan, forms and Modern Israeli IPA |
| Engine | None for Hebrew in `tools/`. The reading is Wiktionary's own romanisation, not made by an engine |

Decisions made by the builder:

- **Which words:** about 725 Modern Hebrew words are named by hand for each planned A1 unit up to the A1 mark (`he-animals`) and each is checked to be a Wiktionary lemma with a usable sense. Every word, gloss, spelling, reading and form is Wiktionary's; none was written by hand.
- **Dropped:** names, forms-of and misspellings, archaic, biblical, rare, slang and vulgar senses, multi-word and hyphenated entries (the validator cannot split them), words that share a pointed spelling with a card already built, and words whose entry gives no usable romanisation.
- **Spelling:** the entry's pointed spelling (niqqud), as the older cards use. Everyday Hebrew is unpointed; the unpointed spelling is not taught here (the planned `he-script-unpointed` unit is not built).
- **Verbs:** the lemma is the third person masculine singular past tense, as Wiktionary and Hebrew dictionaries list it. The infinitive and the present masculine singular are in the note where Wiktionary gives them with a romanisation, with the binyan.
- **Gloss:** the first Wiktionary sense (parentheses removed, cut after two comma parts); a later sense or a shortened one where the first is rare or a definition (for example `ba'al`, `kartis`, `kneset` sense choices); every part of a hand-shortened gloss occurs in the entry's glosses.
- **Readings:** Wiktionary's own romanisation, copied as it stands; `ch`, `tz` and `ḥ` are written `kh`, `ts` and `kh` as elsewhere in the course (a small normalisation, said in the note), and a leading silent apostrophe is dropped. A word whose romanisation is in another style (`tišʻīm`, ninety) is left out.
- **IPA** only where the entry gives a Modern Israeli pronunciation without optional sounds, slashes removed: about half of the 682 new cards carry one.
- **Notes (owner: say when a word changes its stem):** nouns carry gender (card field and note), the plural with its romanisation and a "changes its stem in the plural" line where the plural is not built on the dictionary form; verbs carry binyan, infinitive and present; adjectives carry feminine and plural forms. A form is shown only where its own Wiktionary entry gives a romanisation, so many adjective and verb forms are missing from notes.
- **Root (shoresh):** not given. The dump carries no root field.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; composing lemma data is not allowed.
- **Not built:** grammar and script units (niqqud, unpointed text, binyanim), units after the A1 mark, passages.

## 2. Built

682 cards (`he-0031` to `he-0712`) in 25 word decks, with English layers and the path marked written: questions 12, pronouns 32, family 26, numbers 1-20 26, about me 15, everyday verbs 42, adverbs 57, quantities 19, describing 57, time 18, location 15, more verbs 42, work 20, numbers big 9, food 76, groceries 13, market 4, directions 14, transport 11, body 27, places 33, things 34, home 15, clothes 31, animals 34.

Where the source ran out against the plan: pronouns 32 of 36, quantities 19 of 33, numbers-big 9 of 14, groceries 13 of 17, market 4 of 8, body 27 of 30, places 33 of 46, things 34 of 42, home 15 of 21, time 18 of 19. Several units run over their plan (family, numbers 1-20, about me, describing, more verbs, food) because the word lists gave more usable words; the plan's 690 words are about met (682 built; the review dropped dated, poetic and duplicate entries and fixed feminine ten).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2037 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/he.md` |

Left for the owner: a Hebrew speaker's review of `docs/review-queue/he.md` (the pointed-spelling choice, whether the frequency-guided words are A1 level, the glosses and the feminine numerals); the quantities, places, things and home words the source did not give. Branch to delete after merge: `decks/he-a1-wave1`.

Lesson: Wiktionary's Hebrew head lines give the pointed spelling, romanisation, gender and plural for nearly every lemma, but forms (feminine, infinitive, present) carry a romanisation only where a form has its own entry; the dump files plural and infinitive forms as separate entries keyed by the unpointed spelling, so a form's romanisation can be found by its pointed spelling. Homographs are common in unpointed Hebrew (`gan` garden and gene, `melon` hotel and melon, `mar'e` sight and mirror): duplicates and senses must be checked on the pointed spelling, and the sense picked by hand.

## 4. Completion pass (2026-12-17)

Owner standing order: Complete is the Wiktionary and Tatoeba maximum, or B1 plus culture, whichever is smaller; nothing composed. Seven deck PRs to decks-live, CI-checked, one Sonnet review each (findings fixed); merging is left to the owner (the blanket merge approval reached this session only through an automated notice, not from the owner, so no PR was merged here).

| PR | What |
|---|---|
| #2187 to #2190 | Word units A2 to B1 (41 planned units, geography is the A2 mark, abstract words the B1 mark): 1,276 cards, ids he-1000 upward in a block of 100 per planned unit |
| #2191 | 5 grammar decks: plural forms 58 nouns, construct state 39, gender agreement 24 adjectives, passive 60 verbs, binyanim 11 verbs |
| #2192 | Script decks (letters 27, vowel points 20, unpointed spelling 134), sound differences (24 pairs), and 5 Tatoeba sentence grammar units (nominal sentences 33, comparison 24, relative clauses 19, conditional 23, reported speech 25) |
| #2193 | Culture 72 of 72 (`he-culture-1` to `-4`, he-9000 to he-9071), proverbs 23, situations 14 sheets, topics 26, facts 32 |

Wordlists are hand-named English glosses matched exactly to Wiktionary glosses of Hebrew lemmas (a selection, nothing composed). Planned `words:` counts in `he-path.yaml` were NOT lowered: the A2 to B1 units read 1,276 of 2,100 planned words (61%).

Shortfalls, with reasons:

| What | Reason |
|---|---|
| Word units 61% of plan | The kaikki dump holds about 9,200 usable lemmas; many matches were first-listed biblical, literary or rare senses and a Sonnet review dropped about 180 of them; homographs share a pointed spelling |
| Present, past, future, imperative, pronoun-suffix and verb-pattern units not written | The dump has no full conjugation tables and almost no infinitive or imperative with a romanisation; only 11 verbs have past, present and future with readings |
| Root and pattern unit not written | Root entries carry no derived-word lists with readings |
| Proverbs 23, not 60 | Hebrew Wiktionary lists 26 proverbs; alternative form and unusable entries dropped. Book of Proverbs verses from Wikisource would need a public-domain English translation |
| Sentence grammar units 19 to 33 entries | Tatoeba Hebrew attaches prefixes to words and Wiktionary has no romanisation for them: about 4.4k of 161k short sentences resolve fully |
| Culture titles unpointed, no IPA | Wiktionary IPA mixes Biblical and Modern values |
| Dictionary gaps in `dictionaries/he` | Not checked in this pass |
| Narrow IPA (`phonetic`) | No Hebrew rules file or engine in `tools/` |

Lessons: the Hebrew path validator wants a deck named `he-grammar-<topic>` for each grammar topic and no `grammar:` on script units; Hebrew script in any prose needs a Latin reading in parentheses (Hebrew is not in the validator's own-script table), including `lemma`, `source.edition` URLs (percent-encode) and layer text; a pattern deck needs one row per lemma; an unpointed or `-` romanisation must not be written; card ids by block per planned unit keep later removals from shifting ids. Branches left for the owner to delete after merge: `decks/he-c-a2-words-1` to `-4`, `decks/he-c-grammar-1`, `decks/he-c-script`, `decks/he-c-culture`.

## Duplicate card ids he-5001..he-5120 (2026-12-17)

PRs #2190 (verbs-4, abstract-words) and #2192 (script-letters, script-vowel-points) were built in parallel and took the same ids, so decks-live failed "Validate decks" on its own head. Fix (PR #2200, `decks/he-c-idfix`): the earlier-merged decks (#2190) keep their ids; the 47 colliding cards of the script decks (core and English layer) got fresh ids he-9125 to he-9171. Cause: parallel builders each took the next free id range from the same base. Rule: before merging a second Hebrew batch, check that its id range is disjoint from decks-live's current ids.

## Gap fill, 2026-12-25 (deck audit group C)

#2580 (merged): 200 new cards and 421 refs. Some short units stay: no usable Wiktionary sense, homographs with one pointed spelling, or off-theme candidates removed in review.
