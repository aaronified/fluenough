# Deck work queue: Norwegian Bokmål A1 plan

Status (2026-12-12): owner order: Norwegian Bokmål (`nb`, tracker #363) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-SV](Deck-Work-Queue-SV.md): one deck PR to decks-live, no engine. Deck PR: #2034 (`decks/nb-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `nb`, Latin script, `tts` nb-NO. No change |
| Before | decks-live: `nb-phrasebook` (20 cards), `nb-first-words` (10 cards), English layers, `nb-path.yaml` of 85 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (93 MB, read whole) for senses, head templates, forms and IPA |
| Engine | None for Bokmål in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** named per planned A1 unit (up to `nb-animals`) from everyday Bokmål and kept only if the dump has a lemma entry with a usable gloss. Dropped: inflected-form-only entries (hvilket, mitt, ett, syv, foreldre, ferje, votter), vulgar, archaic, rare and dialect senses, nouns with no gender on Wiktionary (country names, penger, klær, kontanter, pyjamas, fru), and words with no clean gloss. A word repeated across units is one card.
- **Gloss:** a Wiktionary sense of the word, parenthetical notes dropped, cut at a semicolon; about 300 were shortened or chosen from another sense (36 listed in `docs/review-queue/nb.md`).
- **Gender, definite, plural, verb and adjective forms** from the entry's head template and tables (m = en, f = ei, n = et; both genders listed where Wiktionary allows both, the first one taught), written in the card note.
- **IPA** only where the entry gives a plain broad transcription (stress marks ¹ and ² written ˈ; pitch accent not marked); about 2 in 3 cards have none.
- **Examples:** none (the validator wants a `bases` entry for every word of an example).
- **Not built:** grammar units, groceries, calendar, weather and later themes, sound and script decks, units after the A1 mark.

## 2. Built

987 cards (`nb-0031` to `nb-1019`, with gaps for dropped ones) in 24 word units, with English layers.

The planned count of about 690 was exceeded.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2034 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/nb.md` |

Left for the owner: a Norwegian speaker's review of `docs/review-queue/nb.md`. Branch to delete after merge: `decks/nb-a1-wave1`.

Review (one Sonnet review): no blocking defects; fixed svin ("pig, swine"), rydde, beklage, annen IPA; dropped rett and lakk. Left as Wiktionary gives them: some feminine-leaning words (søster, datter, hånd) taught with m first, the two-gender entries noted in the card.

## Completion pass (2026-12-22)

Sources: the kaikki.org Wiktionary Norwegian Bokmål dump, Tatoeba nob/eng, English Wiktionary quotations, English Wikiquote, English Wikipedia (enwiki dump). Nothing composed. One Sonnet review per PR; findings fixed before merge.

### B1Progress (from decks-live)

| Measure | Before | After |
|---|---|---|
| B1 planned words written | 997 of 3,114 (32%) | 3,114 of 3,114 (100%) |
| Grammar topics | 0 of 19 | 19 of 19 |
| Culture cards | 0 of 72 | 75 (bar full) |
| Planned units unwritten up to B1 | 59 | 0 |
| Stage | Alpha or Beta | Complete |

### PRs merged to decks-live

| PR | What |
|---|---|
| #2292 | 2,493 words, 422 sentences |
| #2294 | Grammar: table decks from Wiktionary forms, about 235 Tatoeba sentences, ids nb-12000 up |
| #2298 | 75 culture passages, 34 proverbs, 163 multi-word cards, 14 situation sheets, 44 situation phrases (own deck), 16 creators |

### Gaps and caveats

- Thin grammar: pitch accent 3 pairs, modals 4 (`burde` is not a course card), particle verbs 5 (only those with forms on Wiktionary), v2 split table 4 sentences.
- Grammar sentences were sorted by word forms, not parsed.
- No sentence decks for questions, pronouns, family, numbers, adverbs, quantities, location.
- No card for the preposition `i` (no dump entry). Proper names left out (no noun gender).
- Culture: no Wikipedia title items (the passages pass 72). Quotations are as Wiktionary gives them, not compared with printed editions.
- Wikimedia APIs returned 429 for about two hours; author bios and years came from the official enwiki dump on dumps.wikimedia.org, so those creators have no Wikidata id.
- Recommendations and the first creators were already built (2026-12-17).
- Left for the owner: a Norwegian speaker's review of `docs/review-queue/nb.md`. Branches to delete if still present: `decks/nb-c-words`, `decks/nb-c-grammar`, `decks/nb-c-extras`.
