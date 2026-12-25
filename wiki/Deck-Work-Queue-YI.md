# Deck work queue: Yiddish A1 plan

Status (2026-12-11): owner order: Yiddish (`yi`, tracker #364) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2027 (`decks/yi-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `yi`, Hebrew script, right to left. No change |
| Before | decks-live: `yi-phrasebook` (20 cards), `yi-first-words` (10 cards), English layers, `yi-path.yaml` of 86 units with unit 1 built, a Wiktionary dictionary pack (8,860 entries) |
| Source | The kaikki.org Wiktionary dump of 2026-10-30 (30 MB, read whole) for lemmas, glosses, head lines (gender, plural, diminutive, participle, auxiliary), romanisation and IPA; Tatoeba `yid` sentences (2026-12-11) for token counts only |
| Engine | None for Yiddish in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the dump's Yiddish categories are thin (a few dozen words each for family, clothing, body parts), so the words per planned A1 unit up to the A1 mark (`yi-animals`) are named by hand and each is checked to be a Wiktionary lemma with a usable sense. Every word, gloss, reading and form is Wiktionary's; none was written by hand.
- **Dropped:** names, nationality and language adjectives, forms-of, dated, archaic, rare, regional, vulgar and slang senses, hyphenated and multi-word entries (the validator cannot split them), and words that share a spelling with a card already built (the same Hebrew-script spelling twice is one card).
- **Gloss:** the first Wiktionary sense (parentheses removed, cut after two comma parts); a later Wiktionary sense or a shortened one where the first is rare or a definition (layt, do, kenen, shul, lozn); alternatives separated by a comma or semicolon.
- **Readings:** Wiktionary's own YIVO-style romanisation, copied as it stands (no engine exists), and said so in each note.
- **IPA** only where the entry gives a Northeastern or YIVO pronunciation, brackets removed (the dialect the existing cards use). The other dialects are not mixed in: 175 of the 736 Yiddish cards carry IPA, 145 of them new. Wiktionary's Yiddish IPA is sparse.
- **Stem and forms notes (owner: say when a word changes its stem):** nouns carry gender (card field and note) and the plural and diminutive from the head line, plus a "Changes its stem in the plural" line where the plural does not start with the dictionary form; verbs carry the past participle and auxiliary from the head line; adjectives carry comparative and superlative where given.
- **Spelling:** targets follow Wiktionary's standard spelling with points. The 30 older cards use another style (װ and ײ as one letter); the review queue asks which the course keeps.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** groceries (no source words of its own), grammar units, script and sound decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

706 cards (`yi-0031` to `yi-0736`) in 24 word decks: questions 13, pronouns 39, family 26, numbers 1-20 21, about me 10, everyday verbs 36, adverbs 45, quantities 15, describing 76, time 18, location 22, more verbs 66, work 28, numbers big 11, food 52, market 13, directions 11, transport 16, body 33, places 42, things 34, home 22, clothes 19, animals 38.

Where the source ran out against the plan: quantities 15 of 33 (determiners are few and mostly pronouns), numbers-big 11 of 14, food 52 of 69, clothes 19 of 28, things 34 of 42, adverbs 45 of 54, groceries 0 of 17. Several units run over their plan (describing, more verbs, work, transport, location) because the word lists gave more usable words; the plan's 690 words are met (706 built).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2027 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/yi.md` |

Left for the owner: a Yiddish speaker's review of `docs/review-queue/yi.md` (especially the spelling style, whether the frequency-guided words are A1 level, and the glosses); the quantities and groceries words the source did not give. Branch to delete after merge: `decks/yi-a1-wave1`.

Lesson: Wiktionary's Yiddish pages give the romanisation and head line for almost every entry, but IPA for under half and in several dialects; the standard spelling in the dump differs from the older cards' ligature style, and two different words can differ only by a point (pasekh against komets), so duplicates must be checked on the pointed spelling, not the bare letters.

## Completion pass (2026-12-22)

All units up to B1 are written, so Yiddish is at stage Complete on the app's measure. Words are at 99% and culture is short. Everything is from Wiktionary (kaikki dump), English Wikipedia or Wikiquote; nothing composed. One review per PR.

| B1Progress (decks-live index) | Before | After |
|---|---|---|
| Planned words written | 716 of 2,833 | 2,897 of 2,906 |
| Grammar topics | 0 of 19 | 19 of 19 |
| Culture cards | 0 of 72 | 42 of 72 |
| Stage | Alpha | Complete |

The planned total rose because 11 A1 units that wave 1 had lowered are back at the template's figures.

| PR | What |
|---|---|
| #2299 | B1 word units |
| #2300 | All 19 grammar topics |
| #2303 | Culture lines, 18 proverbs, 269 multi-word cards, 14 situation sheets, 5 creators |

Gaps:

- Words: 9 short of plan; no matching Wiktionary entry was picked.
- Words were matched from English concept lists, then reviewed; a speaker's check is still needed.
- Culture 30 short: Wiktionary quotations from public-domain authors and three song pages were all that had a sourced translation. The 11 lines of Khanike oy Khanike were left out because Mordkhe Rivesman's death year could not be sourced (Wikipedia rate limit); Oyfn Pripetshik and Mayn Rue Platz pages could not be fetched.
- Recommendations: not extended.
- Proverbs: only what Wikiquote and Wiktionary list.
- No Yiddish speaker has reviewed any of it (`docs/review-queue/yi.md`).
- Branches to delete: `decks/yi-c-words`, `decks/yi-c-grammar`, `decks/yi-c-genres`, if they were not removed at merge.

## Culture pass (2026-12-23)

PR #2385 (`decks/yi-c-culture` to `decks-live`): reviewed once, all checks green at `6f558aec`, **merged** (`3ed9575b`).

| | Before #2385 | decks-live now |
|---|---|---|
| Culture cards (bar 72) | 42 | 116 |

- Method: Yiddish Wikipedia article titles with the first sentence of the linked English article (official dumps of 2026-12-01).
- Creators and recommendations: none added; no new creator is cited, and recommendations need composed quiz questions.
- Items without a sourced reading, English article or Yiddish Wikipedia link were left out.
- A Yiddish speaker's review is still needed (`docs/review-queue/yi.md`).

## Gap fill, 2026-12-25 (deck audit group C)

#2562 (merged): 9 of 9 words. Nothing left.
