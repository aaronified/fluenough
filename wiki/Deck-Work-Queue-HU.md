# Deck work queue: Hungarian A1 plan

Status (2026-12-11): owner order: Hungarian (`hu`, tracker #371) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-PT](Deck-Work-Queue-PT.md): one deck PR to decks-live, no engine. Deck PR: #2020 (`decks/hu-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `hu`, Latin script, `tts` hu-HU. No change |
| Before | decks-live: `hu-phrasebook` (20 cards), `hu-first-words` (10 cards), English layers, `hu-path.yaml` of 85 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (590 MB, read whole) for sense categories, head templates, declension and conjugation tables and IPA; Tatoeba `hun` sentences (2026-12-11, 444,927) for token counts only. The Hungarian pack on decks-live carries no forms or categories, so it was not used |
| Engine | None for Hungarian in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`hu-animals`), candidates were lemmas whose first acceptable sense carries a matching Wiktionary category (Family, Foods, Anatomy, Clothing, Occupations, Time, postpositions and so on) or, for verbs, adverbs and adjectives, a unique headword of that part of speech; a hand-named list of lemmas per unit (each checked to exist in Wiktionary with a usable first sense) fills what the categories miss. Candidates were ranked by Tatoeba token count (lemma plus the forms in its tables, forms that are another lemma left out; floor 15 to 60). This is a frequency proxy, not a graded A1 list. Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, nationality and language adjectives, forms-of, dated, rare, regional, vulgar and slang senses, headwords shared by several parts of speech where the frequency would belong to another entry, verbs that are a preverb plus a verb in the list, and words off the unit's theme (barát in work, gyár, jegy and the like).
- **Gloss:** the first acceptable Wiktionary sense (parentheses removed, cut at a comma); for hús, toll, levél, posta, póló and tér the sense the unit needs; alternatives separated by a semicolon.
- **No readings:** Hungarian is written as read.
- **IPA** only where the entry gives one, brackets removed (all 735 new cards have one).
- **Stem notes (owner: say when a word changes its stem):** nouns and adjectives carry plural, accusative and inessive from Wiktionary's declension table, a "Changes its stem before endings" line where the accusative does not start with the dictionary form (kéz becomes kez-, ruha becomes ruhá-, tó becomes tav-), and the back-/front-vowel class the table gives. Verbs carry the I-forms of the present and past from the conjugation table and a stem-change line where either does not start with the dictionary form (megy: ment-, van: volt-, jön: jöv-).
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** groceries (no clean category), grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

735 cards (`hu-0031` to `hu-0783`, 18 ids dropped after the review: pronoun forms such as neki and vele, sincs, innen, köcsög, bíz, valamennyi, földrész) in 24 word decks: questions 18, pronouns 31, family 34, numbers 1-20 23, about me 7, everyday verbs 36, adverbs 60, quantities 13, describing 50, time 32, location 19, more verbs 38, work 28, numbers big 11, food 75, market 11, directions 10, transport 14, body 32, places 51, things 47, home 26, clothes 30, animals 39.

Where the source ran out against the plan: quantities 13 of 33 (determiners are few and mostly pronouns), numbers-big 11 of 14 (no category and few numerals), about me 7 of 8, directions 10 of 13, groceries 0 of 17. Several units run over their plan (questions, family, adverbs, time, food, places, animals) because the hand-named lists and categories gave more usable words; the plan's 690 words are exceeded (735 built).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2020 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/hu.md` |

The one Sonnet review found 11 blocking defects (wrong-sense glosses, form-only pronouns, a vulgar word); all were fixed on the branch before the report, and glosses now use other Wiktionary senses where the first was not the everyday one (letter; leaf, carrot; beet, to put; to do).

Left for the owner: a Hungarian speaker's review of `docs/review-queue/hu.md` (especially whether the frequency-ranked words are A1 level, the pronoun glosses, and the stem notes); the quantities and groceries words the sources did not give. Branch to delete after merge: `decks/hu-a1-wave1`.

Lesson: Hungarian forms in the kaikki dump carry mis-aligned person tags in the conjugation tables, so the I-forms were taken by position and the first past form, and the third-person forms were left out; the gloss validator rejects "a? b?" as two sentences, so alternatives need a semicolon.
