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

Built in two PRs to decks-live, both squash-merged after one Sonnet review each (reviews run as separate sessions) and green CI: #2277 (`decks/pt/pt-situations.yaml`, 12 sheets from the phrasebook and A1 cards) and #2278 (after the A2 words PR #2272 merged: A2 cards added from the journey, shopping, eating-out, illness, school and workplace decks, and a 13th sheet, `traffic`). The 13 sheets are greeting, taxi, traffic, shops, eat, doctor, emergency, hotel, travel, rail, school, work and bank, of existing card ids only: the 21 phrasebook phrases (the course's only whole phrases, each attested 6 to 3,350 times in Tatoeba `por`) and 9 to 16 widely used words per scene. The `traffic` and `work` sheets have words only. No `post` sheet (no sourced phrases; `carta` alone is not a sheet). Review row in `docs/review-queue/pt.md`. The B1 words PR (#2273) had not merged when the sheets were built, so no B1 card is on a sheet. Lesson: every PR of a language appends to `docs/review-queue/pt.md`, so a PR that appends at the end of the table conflicts with each merge before it; inserting rows at the top of the table avoids the conflict and the CI rerun it costs.

## Completion pass 2026-12-18: sentences

Built on `decks/pt-c-sentences` (PR #2280, to decks-live): 67 sentence decks `pt-<unit>-sentences` with English layers, one for every word unit of the path (A1 wave 1, A2 and B1), 801 Tatoeba `por` sentences with their Tatoeba English translations (`pt-9000` to `pt-9800`; 10 to 12 per deck; CC BY 2.0 FR, attribution in each deck's `source` and notes). Each deck is listed in its unit's `decks:` in `pt-path.yaml`. 65 decks have 12 sentences, pt-location 11 and pt-about-me 10. The sentence decks carry no `theme`, as for Malay, because the validator rejects two decks with the same language, native and theme.

Selection (no sentence, base or gloss was composed): the 446,301 `por` sentences with an English link were reduced to 3 to 11 words, no digits, hyphens or apostrophes, no capitalised word after the first (names), no offensive or violent word, no European word or form (tu and the other European second-person verb forms, teu/tua, autocarro, comboio, rapariga, European spellings). A word maps to a course card of its lemma through the forms in the kaikki Wiktionary dump (an inflected form is linked to its base card); the sense of every noun, verb, adjective and adverb card was chosen by a keyword test of the card's gloss on the English translation, and a form that is also a lemma of another part of speech (como, casa, modelo) is not read as the verb. A word with no course card (at most two per sentence, mostly articles and prepositions) has its Wiktionary lemma and a Wiktionary gloss as an inline base, the gloss chosen by the same test. A sentence goes to the unit whose cards it uses and covers, filling the units with the fewest candidates first; inside a unit, sentences were picked to cover as many of the unit's own cards as possible and to avoid repeating one card.

Units without a deck: none among the 67 word units (the corpus gave at least 10 qualifying sentences for each). `pt-phrasebook` and `pt-first-words` (unit 1) have no sentence deck: their phrases are whole sentences already. Units with fewer than 3 qualifying Tatoeba sentences: none.

Situations: 10 B1 cards (saúde, medicamento, emergência, perigo, ferido, saída, elevador, passaporte, voo) added to the doctor, emergency, hotel and travel sheets of `pt-situations`, each with 100 or more Tatoeba `por` tokens and on the scene's topic; the other sheets have no such B1 card.

Gaps and cautions:
- Tatoeba translations are loose in places and the sentences have typing slips; they are copied unchanged. The keyword test checks the course words only, so a pair can still be a free translation.
- The European filter is a word list: a European sentence without a listed word can remain. Noun plurals that equal a European verb form (for example falas) were dropped with the verb forms.
- Sentences have no IPA (no Portuguese phonetic engine) and no examples on the cards.
- The deck-per-unit sentences are the unit's theme only through shared cards; many sentences also use function words and cards of other units.
- Not checked by a Portuguese speaker; rows are at the top of `docs/review-queue/pt.md`.
