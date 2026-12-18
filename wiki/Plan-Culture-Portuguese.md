# Plan: Portuguese culture decks

Status: built 2026-12-18 on branch `decks/pt-c-culture` (PR #2276 to `decks-live`). Rules: [Plan-Culture-In-Decks](Plan-Culture-In-Decks.md), [Deck-Format](Deck-Format.md) (culture cards), [Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics.md) (D4, D5). Queue page: [Deck-Work-Queue-PT](Deck-Work-Queue-PT.md).

## What was built

72 culture cards, 150 proverbs and 18 creators. Nothing in a card is written by the builder.

| Deck | Cards | Content (cards matched word for word on Portuguese Wikisource) |
|---|---|---|
| `pt-culture-1` | 20 (16) | Brazilian prose of the 1800s: Machado de Assis 9 (Dom Casmurro, Memórias Póstumas de Brás Cubas, Quincas Borba), José de Alencar 5, Aluísio Azevedo 3 (O Cortiço), Lima Barreto 3 |
| `pt-culture-2` | 20 (12) | Portuguese prose of the 1800s: Maria Amália Vaz de Carvalho 11 (Contos e Phantasias), Eça de Queirós 5, Júlio Dinis 2, Alexandre Herculano 1, Raul Brandão 1 |
| `pt-culture-3` | 14 (8) | Poems and legends: Fernando Pessoa 5 (one as Alberto Caeiro), Gonçalves Dias 4, Camões 1, Augusto dos Anjos 1, and the Headless Mule legend in Euclides da Cunha and Simões Lopes Neto, Mário de Andrade 1 |
| `pt-culture-4` | 18 (15) | Graciliano Ramos 17 (Vidas Secas 14, Caetés 2, São Bernardo 1), Monteiro Lobato 1 |
| `pt-proverbs-1..6` | 150 (25 each) | English Wiktionary's Portuguese proverb entries, basis `oral-tradition` |

Ids: culture `pt-12000` to `pt-12071`, proverbs `pt-13000` to `pt-13149`. Creators: 18 added to `decks/creators/pt.yaml` (the 13 recommendation creators were already there). The culture count is 72 of the 72 the app's measure plans.

## Sources and rights basis

- **Text:** passages quoted in English Wiktionary entries (kaikki.org extract of 2026-10-30, 2,526 distinct quotations with a translation) by writers who died before 1955 (the validator's 70-year floor; Brazil and Portugal both use life plus 70), so `public-domain` with `author_died`: Camões 1580, Herculano 1877, Alencar 1877, Eça 1900, Machado 1908, Euclides da Cunha 1909, Maria Amália Vaz de Carvalho 1921, Lima Barreto 1922, Pessoa 1935, Mário de Andrade 1945, Lobato 1948, Graciliano Ramos 1953 and others. Death years were read from Wikidata.
- **Check against Wikisource:** each passage was searched on Portuguese Wikisource (API, one request a second, 429 Retry-After honoured) and the Wikisource page compared word for word with accents and punctuation set aside. 51 of 72 matched (Vidas Secas, São Bernardo, Contos e Phantasias, Dom Casmurro, Memórias Póstumas, Quincas Borba, O Cortiço, Iracema, Os Maias and others) and the card's `url` is that page; the other 21 link to the Wiktionary entry.
- **English:** the translation given in the same Wiktionary quotation (CC BY-SA). Six spelling slips in it were corrected (affraid, sholder, ichtyosaurs, capitain, distiguished, smilling: `pt-12002`, `pt-12010`, `pt-12017`, `pt-12022`, `pt-12035`, `pt-12048`); nothing else was changed.
- **Variety:** the course is Brazilian Portuguese (tts pt-BR). Passages by Portuguese writers are European Portuguese and each card's note says which; all passages keep the spelling of the original edition (seccas, phantasias, estrellas).
- **Authors' details:** English Wikipedia leads (first sentences), years and Wikidata ids from Wikidata.
- **Proverbs:** the entry's own first gloss with parentheses removed. A word is linked to a course card (`bases`, 80 cards) only where the word is the card's exact spelling and the card is a noun, adjective, verb or adverb. IPA only where the entry has a Brazilian transcription (9 cards).

## Checks

Public-domain floor (death year plus 70 before 2026); the author named on each card equals a creator's name and the creator's `died` equals `author_died`; every English is one sentence or uses `;` (so no `MEANING_ALL_REQUIRED` entry, and no change to `tools/`, was needed: quotations with several sentences were replaced by single-sentence ones); card ids unique in `pt-12000` to `pt-13149`.

## Blocked or left out

- **Authors who died in 1955 or later** and living writers quoted in Wiktionary (Clarice Lispector, Saramago, Veríssimo, Chico Buarque, Caetano Veloso and others): not public domain under the floor; quoted lines would be `quotation` cards capped at five per deck, and none was built.
- **Translations of foreign works** (Machado de Assis's translations of Victor Hugo and Poe, Eça de Queirós's translation of Haggard, Monteiro Lobato's Peter Pan, Harry Potter in the Wyler translation): left out, the translators' texts are not the authors' own.
- **Quotations where Wiktionary's English is wrong or only a title:** `Apparentemente resignado` was glossed "Clearly frustrated" (dropped), several entries have the work's title in place of a translation (Camões, Eça, Lima Barreto, Euclides da Cunha, Júlio Ribeiro and others), and a few translations are loose ("dirts", "soully"); none was kept.
- **Quotations with the long s or Latin abbreviations** (Camões 1572 edition, Vieira, João de Barros, Gaspar da Cruz): left out, a learner could not read them.
- **Two cards replaced after the review:** Wiktionary's English for a Vidas Secas sentence read *novilha raposa* (a fox-coloured heifer) as a young fox, and for a Contos e Phantasias sentence it changed the subject and the possessives; both cards were replaced by single-sentence passages from the same authors.
- **Multi-sentence English meanings:** the validator rejects a sentence break without `;` unless the card id is listed in `MEANING_ALL_REQUIRED` (a PR to `tools/` on main, as Vietnamese needed); 16 otherwise good cards were replaced by single-sentence ones instead.
- **Proverbs from Wikisource:** English Wikisource has no Portuguese proverb collection; Portuguese Wikisource has Teófilo Braga's Contos Tradicionaes (riddles in sayings, no English); the only Portuguese-English proverb text found, Pedro Carolino's English As She Is Spoke (1855), is a famous mistranslation, so it was not used. No proverb is written by the builder.
- **Proverbs dropped:** alternative forms and synonyms of another entry, vulgar, derogatory and political ones, non-Portuguese phrases (carpe diem), glosses that do not match the saying (notícia ruim chega rápido as "no news is good news") and glosses that are long explanations; of 288 entries 183 were usable and the first 150 were built; 33 usable ones are left for a later deck.
- **IPA and bases on culture cards:** none; Wiktionary gives no IPA for a quotation and old spellings cannot be matched to a course card without a guess.
- **Not tried:** Project Gutenberg texts of Machado de Assis and Eça (the Wiktionary quotations were enough), Wikimedia Commons.

Review questions are in `docs/review-queue/pt.md` on `decks-live`.
