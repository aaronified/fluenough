# Deck work queue: Swedish A1 plan

Status (2026-12-12): owner order: Swedish (`sv`, tracker #362) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md) and [Deck-Work-Queue-PT](Deck-Work-Queue-PT.md): one deck PR to decks-live, no engine. Deck PR: #2032 (`decks/sv-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `sv`, Latin script, `tts` sv-SE. No change |
| Before | decks-live: `sv-phrasebook` (20 cards), `sv-first-words` (10 cards), English layers, `sv-path.yaml` of 85 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (360 MB, read whole) for senses, head templates, forms and IPA |
| Engine | None for Swedish in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** Wiktionary has no basic-word category usable here. Words were named per planned A1 unit (up to `sv-animals`) from everyday Swedish, and each was kept only if the dump has a lemma entry with a usable gloss. Dropped: inflected-form-only entries, vulgar, archaic, rare, dialect and dated senses (herr, make, maka), words whose only gloss is a long definition, and hyphenated or multi-word items (the validator cannot split them: i morgon). A word repeated across units is one card.
- **Gloss:** a Wiktionary sense of the word, parenthetical notes dropped and cut at a comma or semicolon; for about 100 words another sense or a shortened form was chosen (listed in `docs/review-queue/sv.md`).
- **Gender, definite, plural, verb and adjective forms** from the entry's head template and tables (en = common, ett = neuter), written in the card note.
- **IPA** only where the entry gives a plain broad transcription (stress marks ¹ and ² written ˈ; pitch accent not marked); about 2 in 5 cards have none because Wiktionary Swedish IPA is sparse.
- **Examples:** none (the validator wants a `bases` entry for every word of an example, which needs a lemma source).
- **Not built:** grammar units, groceries, calendar, weather and later themes, sound and script decks, units after the A1 mark. Rare "i" (in) has no usable Wiktionary entry in the dump.

## 2. Built

745 cards (`sv-0031` to `sv-0779`, with gaps for dropped ones), word decks in 24 units: questions 9, pronouns 39, family 25, numbers 1 20 21, numbers big 16, about me 13, everyday verbs 49, more verbs 45, adverbs 46, quantities 26, describing 68, time 26, location 23, work 31, food 68, market 14, directions 18, transport 23, body 35, places 30, things 35, home 22, clothes 19, animals 44.

The planned count of about 690 was exceeded.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2032 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/sv.md` |

Left for the owner: a Swedish speaker's review of `docs/review-queue/sv.md`. Branch to delete after merge: `decks/sv-a1-wave1`.

Review (one Sonnet review): wrong or definition-like glosses (helg, före, nog, god, av, polis, gå and others) were fixed from other Wiktionary senses; make, maka, hurdan and glädja dropped as formal or rare; pos fixed for en and quantity words; four IPA strings fixed or dropped.

## Completion pass (2026-12-22)

Swedish meets the app's measure of Complete. Everything is from Wiktionary (kaikki dump), Tatoeba, Wikipedia or Wikidata; nothing composed. Each PR had one review.

| B1Progress (decks-live index) | Before | After |
|---|---|---|
| Planned words written | 754 of 2,871 | 2,872 of 2,872 |
| Grammar topics | 0 of 19 | 19 of 19 |
| Culture cards | 0 of 72 | 106 |
| Units unwritten up to B1 | not counted | 0 |
| Stage | Alpha | Complete |

| PR | What |
|---|---|
| #2290 | Word units groceries to geography, sentences |
| #2291 | All 19 grammar topics |
| #2293 | Word units health to abstract words, preposition `i` |
| #2295 | Culture cards, 14 creators |
| #2296 | 91 proverbs, 203 multi-word cards |
| #2297 | 14 situation sheets |

Gaps:

- Recommendations not extended: each needs a composed briefing and quiz.
- No sentence drill for sound differences, pitch accent, particle verbs, the clause topics and passive.
- Text-to-speech is unlikely to sound the two pitch accents (inference).
- Culture: translations into Swedish and passages with a named or evidently copyrighted English translation left out; other quote translations not fully verified as free.
- No Swedish speaker has reviewed any of it (`docs/review-queue/sv.md`).
