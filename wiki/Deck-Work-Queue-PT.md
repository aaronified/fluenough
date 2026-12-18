# Deck work queue: Portuguese A1 plan

Status (2026-12-11): owner order: Portuguese (`pt`, tracker #357) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-EO](Deck-Work-Queue-EO.md): one deck PR to decks-live, no engine. Deck PR: #2019 (`decks/pt-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `pt`, Latin script, `tts` pt-BR. No change |
| Before | decks-live: `pt-phrasebook` (21 cards), `pt-first-words` (10 cards), English layers, `pt-path.yaml` of 87 units with unit 1 built. (The Plan-Language-Completeness row for `pt` had been copied from Italian and claimed an A1 build; corrected on 2026-12-11) |
| Sources | The Portuguese pack on decks-live (67,151 lemmas, Tatoeba-linked examples); the kaikki.org Wiktionary dump of 2026-10-30 (610 MB, read whole) for sense categories, head templates, forms and IPA; Tatoeba `por` sentences (2026-12-11) for token counts only |
| Engine | None for Portuguese in `tools/`; no `phonetic` written |
| Variety | Brazilian Portuguese (matches the existing `tts: pt-BR`); IPA is the transcription Wiktionary tags Brazil |

Decisions made by the builder:

- **Which words:** Wiktionary has no basic-word category for Portuguese. For each planned A1 unit up to the A1 mark (`pt-animals`), candidates were the lemmas whose first sense carries a matching Wiktionary category (Family, Foods, Fruits, Clothing, Anatomy, Time, Occupations and so on) or part of speech (verbs, adverbs, adjectives, pronouns, interrogatives), minus names, forms, obsolete, vulgar, dialect and Portugal-only entries. Candidates were ranked by Tatoeba token count (lemma plus forms, forms that are another lemma left out; floor 20 tokens, lemma 12 or 30 for verbs). This is a frequency proxy, not a graded A1 list. A hand-named list per unit (INCLUDE) was added first where categories were thin, and a short stop list removed misfits; every word is a Wiktionary lemma with a gloss, none was written by hand.
- **Gloss:** the first Wiktionary sense (or the sense a hint picks where the first is wrong for the unit, for example carro: car), parentheses removed, cut to about 45 characters at a comma or semicolon.
- **No readings:** Portuguese is written as read.
- **IPA** only where the entry gives a Brazil-tagged transcription (about 405 of 613 cards), with its syllable dots; none otherwise.
- **Gender** from the entry's head template (357 cards); omitted for words with two genders.
- **Examples:** none in the PR. A first build gave 584 cards up to two Tatoeba sentences each, but the validator wants a `bases` entry for every word of an example, which cannot be filled without composing lemma data; CI failed on 8,126 such errors and the examples were dropped (as for Tulu).
- **Not built:** grammar units (no table or rule source in Wiktionary's Portuguese entries beyond forms), the groceries unit (no clean category), sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

613 cards (`pt-0032` to `pt-0652`), 24 word decks in 24 units: about me 8, adverbs 51, animals 32, body 30, clothes 21, describing 43, directions 9, everyday verbs 36, family 25, food 66, home 21, location 6, market 8, more verbs 35, numbers 1 20 18, numbers big 12, places 46, pronouns 23, quantities 23, questions 10, things 41, time 19, transport 9, work 21.

Unfilled slots against the plan (source ran out): pronouns 23 of 36, numbers 1-20 18 of 22, quantities 23 of 33, location 6 of 15, numbers-big 12 of 14, food 66 of 69, directions 9 of 13, clothes 21 of 28, groceries 0 of 17. The 690 planned words were not reached (621 built): Wiktionary's categories are thin for these units and nothing was composed.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2019 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/pt.md` |

Left for the owner: a Portuguese speaker's review of `docs/review-queue/pt.md` (especially whether the frequency-ranked words are A1 level, and the pronoun glosses); the 69 planned words the sources did not give. Branch to delete after merge: `decks/pt-a1-wave1`.

Lesson: the kaikki dump's sense categories are sparse for Portuguese (Family has 58 entries), so a frequency rank plus a short hand-named list is needed; examples need a `bases` entry per word, so thin waves of Latin-script languages ship none unless a lemmatiser source exists.

## Completion pass 2026-12-18: culture

Built on `decks/pt-c-culture` (PR #2276, to decks-live): 72 culture cards in `pt-culture-1..4` (20, 20, 14, 18), 150 proverbs in `pt-proverbs-1..6` (25 each), 18 creators added to `decks/creators/pt.yaml`. Details, sources and rights basis: [Plan-Culture-Portuguese](Plan-Culture-Portuguese.md).

Culture count: 72 of 72. Quality gaps: 51 of the 72 passages were matched word for word on Portuguese Wikisource, 21 are only the Wiktionary quotation (Wikisource has the work but not these lines, or not the work: Os Lusíadas under another title, Pessoa's Mensagem, Herculano, Raul Brandão, Mário de Andrade, Euclides da Cunha, Simões Lopes Neto and others); the English is Wiktionary's translation and is loose in places; passages keep the original edition's spelling; European Portuguese passages sit in a Brazilian course and each note says which. Sources tried: English Wiktionary (kaikki dump of 2026-10-30), Portuguese Wikisource (API, one request a second, 429 Retry-After honoured; the shared proxy IP got 429 often, no host was blocked), English Wikipedia REST summaries, Wikidata. Not built: authors who died in 1955 or later, translations of foreign works, quotations with the long s, quotations whose English is wrong or only a title. English Wikisource has no Portuguese proverb collection and Portuguese Wikisource has none with English, so proverbs are from Wiktionary only (183 usable entries, 150 built). Lesson: the validator's `MEANING_ALL_REQUIRED` list needs a `tools/` PR for every culture card whose English has several sentences; choosing single-sentence quotations avoids it. The one Sonnet review (a separate session) caught two wrong Wiktionary translations (novilha raposa, a changed subject); both cards were replaced.

## Completion pass 2026-12-18: situations

Built on `decks/pt-c-situations` (PR #2277, to decks-live): `decks/pt/pt-situations.yaml`, 12 sheets (greeting, taxi, shops, eat, doctor, emergency, hotel, travel, rail, school, work, bank) of existing card ids only: the 21 phrasebook phrases (the course's only whole phrases, each attested 6 to 3,350 times in Tatoeba `por`) and A1 words chosen per scene from their units. No `traffic` or `post` sheet (no sourced phrases; `carta` alone is not a sheet). The A2 words PR (#2272) had not merged when the sheets were built, so no A2 card is on a sheet; a later pass can add them. Review row in `docs/review-queue/pt.md`.

## Completion pass 2026-12-18: words

Built on `decks/pt-c-words-a2` (PR #2272) and `decks/pt-c-words-b1` (PR #2273), both squash-merged to decks-live after one Sonnet review and green CI: all 43 planned word units from groceries to abstract-words, 2,235 cards (`pt-1000` to `pt-3236`, ids dropped after the reviews left gaps) with English layers. A2 batch: groceries, daily-life, weather, calendar, festivals, shopping, illness, eating-out, cooking, help, school, hobbies, chores, appearance, verbs-3, phone, journey, nature, adjectives-2, workplace, geography (975 cards). B1 batch: health, feelings, news, opinions, travel, services, government, technology, careers, environment, agriculture, cinema, arts, history, weddings, sports, relationships, housing, emergencies, law, verbs-4, abstract-words (1,260 cards). The 43 units moved from `planned:` to `decks:` in `pt-path.yaml`. The grammar units (`pt-grammar-*`, `pt-sound-differences`) were not touched and stay planned.

Sources: the English Wiktionary Portuguese dump (kaikki.org, downloaded 2026-12-18, 447,028 entries, read whole into a local index) for senses, head templates (plural, feminine, verb forms), Brazil-tagged IPA and categories; Tatoeba por/eng (2026-12-18) only to score which sense of a word occurs with an English translation that matches (a sense picker, never a source of content). Every word, gloss, IPA, gender and form note comes from Wiktionary; nothing was composed.

Method: a hand-named lemma list per unit (each checked to exist in Wiktionary with a usable sense), then an automatic sense choice (first usable top-level sense, replaced by the sense that best matches Tatoeba's English where that scores higher) and a hand check of every card, with overrides recorded for about 330 words where the first sense was wrong for the unit. Dropped: names, forms-of, alternative spellings, obsolete, dated, rare, vulgar and Portugal-only senses, hyphenated and multi-word entries (the validator cannot split them), repeats of an A1 card, and a masculine-feminine pair of one lemma when only one was needed (noivo kept, noiva dropped).

Notes: verbs carry Wiktionary's first-person present and preterite and past participle and say "Changes its stem" where the present or preterite stem differs from the infinitive (esfregar: esfreguei; aquecer: aqueço; polir: pulo); nouns carry the plural where irregular (quadril: quadris) and the feminine counterpart; adjectives carry irregular plurals (fácil: fáceis). IPA: only a Brazil-tagged transcription that the IPA field can hold; most infinitives have an optional final r in brackets, so about 40 percent of cards have none (as in the A1 wave). Gender is set only where Wiktionary gives one gender (m or f); nouns of both genders (cliente, colega) have none and the note says so.

Reviews: each PR got one Sonnet review. Blocking findings fixed before merge: about 70 wrong-sense glosses re-chosen (tábua: chopping board, guardar: to put away, marca: brand, aumento: pay raise, visão: view, tinta: paint, pensão: boarding house, colega: classmate, diretor: school principal), and about 60 rare, off-theme or pair-duplicate words dropped (espanar, lixar, istmo, atol, angra, veado, a slur in Brazil, freguês, aeromoça, senhorio, noiva, viúva). The reviewer's suggested glosses that Wiktionary does not have (for example "Christmas tree", "trousseau") were not used.

B1Progress (the app's measure, from `decks/index.json` of decks-live; calculator `b1progress.py`): before 623 of 2,740 words (22.7 percent), 61 units still planned to the B1 mark; after 2,858 of 2,858 (100 percent), 18 units still planned (all grammar topics). `words:` was raised, never lowered, for the units that ended above plan (each unit carries up to 3 extra words, a buffer against reviewer drops), so the plan total went from 2,740 to 2,858. Against the original plan the words are complete.

Gaps and reasons: none against the word plan. Left for a speaker: `docs/review-queue/pt.md` (course-wide rows for meaning, selection, IPA, notes and the missing examples; unit-level rows for weather, school, law, government and verbs-4). Examples are still none: the validator wants a base word for every word of an example sentence, which cannot be filled without composing lemma data. Some units carry words that overlap in meaning (processo and ação both gloss lawsuit; matéria and disciplina both subject).

Lessons: the dump's first sense is often not the everyday one (chuveiro: cloudburst, estoque: rapier, fogão: fire), so every sense was chosen by hand; the validator's IPA pattern rejects Wiktionary's bracketed optional r; the culture and situations passes edit `docs/review-queue/pt.md` in parallel, so a deck PR conflicts there and needs both sides kept.
