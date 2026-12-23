# Deck work queue: Quechua A1 plan

Status (2026-12-12): owner order: Quechua (`qu`, tracker #387) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-SO](Deck-Work-Queue-SO.md) and [Deck-Work-Queue-HA](Deck-Work-Queue-HA.md): one deck PR to decks-live, no engine. Deck PR: #2041 (`decks/qu-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `qu`, Latin script, `tts` qu-PE. No change |
| Before | decks-live: `qu-phrasebook` (20 cards), `qu-first-words` (10 cards, Cusco spelling, with IPA and examples), English layers, `qu-path.yaml` of 82 units with unit 1 built, a Wiktionary dictionary pack (2,231 entries) |
| Source | The kaikki.org Wiktionary Quechua dump of 2026-10-30, read from `dictionaries/qu` on decks-live (2,231 lemmas: 1,027 nouns, 773 verbs, 257 adjectives, 71 numerals, 64 adverbs, 19 pronouns) |
| Engine | None for Quechua in `tools/`; no `phonetic` and no IPA written (the dump has none) |

Decisions made by the builder:

- **Variety (owner: say which, do not mix without saying):** Wiktionary's `qu` section is the macrolanguage and mixes Southern Quechua of Cusco-Collao and Ayacucho with Bolivian and other forms and several spellings (kimsa and kinsa, p'unchaw and p'unchay, ñuqa and noqa, uwiha and uwija, ninri and rinri). Each headword is spelled as its entry spells it; the first-words deck is Cusco in the Peruvian official spelling. Every note says the spelling may differ from Cusco or Ayacucho usage, and the layer descriptions and `docs/review-queue/qu.md` say the course mixes varieties. Where two spellings of one word exist in Wiktionary only one was taken (alqu not allqu, uwiha not uwija, misi not mishi, ninri not rinri, sunqu not songo).
- **Which words:** the words per planned A1 unit up to the A1 mark (`qu-animals`) were named by hand from a read of every short lemma and each was checked by script to be a lemma of that part of speech in the dump, with the gloss compared to its senses. Every word, gloss and form is Wiktionary's.
- **Dropped:** names, plants and tubers beyond the staples, ritual, Inca-era and historical terms, hyphenated and multi-word entries, inflected and derived-verb entries (the -chiy, -kuy, -ykuy and -pu- forms), vulgar and body-function words, rare and archaic words, entries whose glosses are definitions, spelling variants and duplicates of a meaning already built (qam for qan, pani for pana, antawa and awtu for karru, yaku for unu, kaya for paqarin, tura for turi, yaya for tayta), homographs (the adjective rumi, the pronoun kay: the verb kay "to be" is taught), and q'uñi, which Wiktionary spells with a typographic apostrophe.
- **Gloss:** Wiktionary's sense (a second sense after a semicolon where the word is everyday in both); verbs are written "to ...". The note lists Wiktionary's other senses of the same entry (up to two) and its synonyms.
- **IPA:** none; the Wiktionary Quechua entries give no pronunciation and none was written by hand.
- **Stems (owner: say when a word changes its stem):** the verb note quotes Wiktionary's first-person present (riy: rini; the dictionary-form -y drops and -ni is added) and says when the stem differs; a noun note flags a plural that is not simply +kuna. None of the 345 words flagged a stem change.
- **Examples:** none; the validator wants a `bases` entry for every word of an example, which cannot be filled without composing lemma data.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling); the planned unit "qu-sound-differences" (grammar) stays planned.

## 2. Built

345 cards (`qu-0031` to `qu-0375`) in 25 word decks: questions 9, pronouns 14, family 14, numbers 1-20 10, about me 4, everyday verbs 30, adverbs 20, quantities 9, describing 26, time 15, location 4, more verbs 30, work 7, numbers big 4, food 21, groceries 8, market 3, directions 7, transport 7, body 25, places 14, things 21, home 11, clothes 6, animals 26.

Shortfall against the plan (about 690 words, 345 built): the Quechua Wiktionary has 2,231 lemmas, but about two thirds are verb derivations (a stem with -chiy, -kuy, -pu-, -ysiy), plants, ritual, historical and regional terms, and the everyday vocabulary is thin: it has no single-word numbers 11 to 19, no month names, almost no household and clothes words, and few question words (pi, ima, may, hayk'a, hayk'aq, imahina; no "why" or "how are you"). Units well below plan: pronouns 14 of 36, adverbs 20 of 54, quantities 9 of 33, clothes 6 of 28, work 7 of 21, places 14 of 46, food 21 of 69, location 4 of 15, numbers big 4 of 14, numbers 10 of 22.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2041 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/qu.md` |

Left for the owner: a Quechua speaker's review of `docs/review-queue/qu.md` (variety and spelling, A1 level, the glosses); the many A1 words the source does not hold. Branch to delete after merge: `decks/qu-a1-wave1`.

Lesson: Quechua Wiktionary is a thin, mixed-variety source, so a thin wave stops about half way to the plan; the dictionary pack and the kaikki dump are one and the same source, so the deck can be built from `dictionaries/qu` on decks-live without a network fetch.

## 4. Completion pass (2026-12-23)

| B1Progress (from decks-live's index) | Before | After |
|---|---|---|
| Planned words to B1 | 355 / 2455 (14.5%) | 1631 / 2455 (66.4%) |
| A1 / A2 / B1 words | 355/355, 0/900, 0/1200 | 355/355, 622/900, 654/1200 |
| Grammar topics | 0 / 14 | 14 / 14 |
| Culture cards | 0 / 72 | 72 / 72 |
| Stage | Alpha | Beta (`qu-cinema` and `qu-weddings` unwritten) |

Merged into decks-live: #2361 (1,722 word cards), #2363 (grammar and Tatoeba sentence decks), #2365 (culture, 1 proverb, 12 situation sheets, 11 creators, 3 recommendations). Planned `words` numbers are unchanged. Incubator: nothing used.

Gaps:

- Words: Wiktionary has no more usable on-theme words (the maximum, per the Complete definition). Thinnest: journeys, hobbies, phone, workplace, news, travel, services, careers, illness. `qu-cinema` and `qu-weddings` have none.
- Variety: Wiktionary and Tatoeba do not reliably separate Quechua varieties. Doubtful words, most translation-table ones among them, are rows in `docs/review-queue/qu.md`.
- Proverbs: one with an English source. The Quechua Wikipedia page "Chanin yachaykuna" lists more, with Spanish meanings only.
- Situations: no post or bank sheet (not enough fitting cards).
- Recommendations: Retablo, Uchpa and Liberato Kani left out (no sourced birth year for the creator).
- Fixed (#2366): `qu-0025` glossed *Hayk'aq?* as "how much?"; Wiktionary gives "when". The card is retired; `qu-2218` is *Hayk'aq?* "when?" and `qu-2219` is *Hayk'a?* "how much?".
