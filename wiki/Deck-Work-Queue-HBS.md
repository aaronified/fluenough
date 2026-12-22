# Deck work queue: Serbo-Croatian A1 plan

Status (2026-12-11): owner order: Serbo-Croatian (`hbs`, tracker #367) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2025 (`decks/hbs-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `hbs`, scripts `latin` and `cyrillic`, `tts` sr-RS. No change |
| Before | decks-live: `hbs-phrasebook` (20 cards), `hbs-first-words` (10 cards), English layers, `hbs-path.yaml` of 90 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump for Serbo-Croatian (386 MB, fetched 2026-12-11, read whole) for senses, head templates, forms, Cyrillic spellings and IPA |
| Engine | None for Serbo-Croatian in `tools/`; no `phonetic` written |
| Variety | Latin headwords in the Ekavian spelling (the spelling of most of Serbia, matching `tts` sr-RS and the existing cards); Wiktionary lists each variant as its own lemma |

Decisions made by the builder:

- **Script:** the first script is the headword (Latin, [Plan-Dictionary](Plan-Dictionary.md) headword rule); the Cyrillic spelling from the entry's `Cyrillic` form is on every card as `target_scripts`, with the accent marks removed.
- **Which words:** Wiktionary has no basic-word category for Serbo-Croatian. Words were named per planned A1 unit (up to `animals`) from everyday vocabulary, and each was kept only if the dump has a lemma entry with a usable gloss. Dropped: inflected-form-only and alternative-form-only entries (for example sada, sa, mali; the lemmas sad, s, mal are taught), vulgar, archaic, rare, dialect and slang senses, and words whose only sense is a rare one (čorba: chowder, lisica: vixen). A word repeated across units is one card.
- **Gloss:** the first Wiktionary sense, long parentheticals dropped, cut to about 46 characters at a comma or semicolon; about 60 words were given another Wiktionary sense or a shortened form (listed in `docs/review-queue/hbs.md`, for example pečurka: mushroom, račun: bill, karta: ticket).
- **Variants:** the Ijekavian spelling (hleb, hljeb) is named in the note only where the dump has an Ijekavian-tagged lemma of the same sense; a Croatian word (kruh) only where the dump has that entry with the same sense.
- **Stem changes:** the note gives gender, plural and genitive singular for nouns, aspect and the present first person for verbs, and definite and comparative for adjectives, from the entry's tables; it says "Stem change" where the genitive or the first person is not built straight on the dictionary form (pas / psa, pisati / pišem).
- **IPA** only where the entry gives one, with Wiktionary's pitch-accent marks (about 90 percent of cards); none otherwise.
- **Examples:** none (the validator wants a `bases` entry for every word of an example, which needs a lemma source).
- **Not built:** grammar units, groceries, sound and script decks, units after the A1 mark.

## 2. Built

733 cards (`hbs-0031` to `hbs-0763`), 24 word decks in 24 units: questions 12, pronouns 44, about me 13, family 24, numbers 1 20 21, numbers big 17, everyday verbs 35, adverbs 45, quantities 21, describing 65, time 33, location 27, more verbs 51, work 35, food 71, market 14, directions 16, transport 15, body 29, places 32, home 26, things 22, clothes 29, animals 36.

The planned count of about 690 was exceeded. One Sonnet review: kamo, svekar, tast and dever (archaic or rare) and ja, ti, vrlo, dobar, voda (already in the first words) were dropped; eleven glosses were corrected (nijedan, zar, nositi, sat, težak, gotovo, zemlja, pismo, jelo, kartica).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2025 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/hbs.md` |

Left for the owner: a Serbo-Croatian speaker's review of `docs/review-queue/hbs.md` (especially the Ekavian headword choice, whether the words are A1 level, and the pronoun glosses). Branch to delete after merge: `decks/hbs-a1-wave1`.

## Completion pass (2026-12-22)

Sources: kaikki.org Wiktionary Serbo-Croatian dump, Tatoeba (srp, hrv, bos with English). One Sonnet review per PR; findings fixed before merge.

### B1Progress (from decks-live)

| Measure | Before | After |
|---|---|---|
| B1 planned words written | 743 of 2,860 | 2,860 of 2,860 |
| Grammar topics taught | 0 of 25 | 25 of 25 |
| Planned units left up to B1 | yes | 0 |
| Culture cards | 0 of 72 | 77 (bar full) |

### PRs merged to decks-live

| PR | What |
|---|---|
| #2301 | A2 word units |
| #2302 | B1 word units |
| #2304 | Grammar: all 25 topics |
| #2305 | 12 proverbs, 58 multi-word expressions, 14 situations |
| #2308 | 4 culture decks (77 cards), 12 new creators |

#2302 was merged while its "Decks: validate" job was still running; the job then passed.

### Gaps

- Recommendations: not built; the format needs a briefing and quiz questions, which would have to be composed.
- Culture: cards for Sarma, Slava, Gusle, Baška tablet, Đerdap, Lake Skadar, Zmijanje embroidery, Ivan Gundulić, prosciutto and articles with no Serbo-Croatian title were left out (article text did not strip cleanly, or no title).
- Creators: Gundulić and Nušić left out (truncated first sentence; no birth year in the lead).
- Word-sentence decks (outside grammar), script decks and IPA engine: not built.
- For a Serbo-Croatian speaker: `docs/review-queue/hbs.md`.

**Wikimedia dumps (owner, 2026-12-22: "Yes")** to "Do you want to allow sessions to use the official Wikimedia dumps when the API rate-limits them?" (relayed by the orchestrator session). The culture decks and creators were built from dumps.wikimedia.org (enwiki multistream of 2026-12-03 by byte range, shwiki `page` and `langlinks` of 2026-12-02); no mirrors.
