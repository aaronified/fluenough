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
