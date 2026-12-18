# Plan: Esperanto culture decks

Status: built 2026-12-18 on branch `decks/eo-c-culture` (PR to `decks-live`). Rules: [Plan-Culture-In-Decks](Plan-Culture-In-Decks.md), [Deck-Format](Deck-Format.md) (culture cards), [Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics.md) (D4, D5). Model: [Plan-Culture-Vietnamese](Plan-Culture-Vietnamese.md).

## What was built

73 culture cards (the app's `cultureCardTarget` is 72, counted over core decks of genre `culture`), 38 proverbs and 6 creators.

| Deck | Cards | Level | Content |
|---|---|---|---|
| `eo-culture-1` | 19 | B1 | La Espero (four stanzas), the Fundamento preface, letters, articles and congress speeches of L. L. Zamenhof |
| `eo-culture-2` | 18 | A2 | The first textbooks and reader (Dua Libro 1888, Ekzercaro 1893 and 1905, Fundamenta Krestomatio 1903) and four lines of Zamenhof's Bible translation |
| `eo-culture-3` | 17 | B1 | Zamenhof's translations of Shakespeare, Goethe, Schiller, Gogol, Dickens, Orzeszkowa and Andersen |
| `eo-culture-4` | 19 | B1 | Original prose before 1955: Henri Vallienne (7), Heinrich August Luyken (5), Vladimir Varankin (2), Vasilij Eroŝenko (2), Eugène Lanti (3) |
| `eo-proverbs-1`, `eo-proverbs-2` | 19 + 19 | B1 | 33 sayings of Zamenhof's Proverbaro Esperanta (1910) and 5 of English Wiktionary's Esperanto proverb entries |

Ids: culture `eo-12000` to `eo-12075` (eo-12037, eo-12045 and eo-12049 dropped in review), proverbs `eo-12500` to `eo-12537`. Creators: 6 added to `decks/creators/eo.yaml` (`eo-zamenhof`, `eo-lanti`, `eo-vallienne`, `eo-luyken`, `eo-varankin`, `eo-erosenko`) beside the three recommendation creators already there.

## Sources and rights basis

- **Text:** a sentence, couplet or stanza quoted in an English Wiktionary entry (kaikki.org extract of 2026-10-30) of a work whose author died before 1955 (70-year floor of the validator, so `public-domain` with `author_died`). Zamenhof died in 1917 (jurisdiction PL), Lanti 1947 (FR), Vallienne 1908 (FR), Luyken 1947 (GB), Varankin 1938 (RU), Eroŝenko 1952 (RU). Where a work is a translation, the Esperanto words are the translator's (Zamenhof, died 1917) and the original author (Shakespeare, Goethe, Schiller, Gogol, Dickens, Orzeszkowa, Andersen) also died long before 1955; the card's `author` is the translator, its `work` names the original. Verse line breaks are written " / ".
- **Checked on Esperanto Wikisource:** 59 of the 73 culture cards and 32 of the 38 proverbs were found there (a phrase search on eo.wikisource.org for the first words of the passage, the snippet compared with the words; the page is the card's `url` and is named in its note). The others are marked as quoted by Wiktionary only.
- **English:** the translation English Wiktionary gives for the quotation or the entry's own gloss (CC BY-SA); never written by the builder.
- **Authors' details:** English Wikipedia leads (CC BY-SA), and Wikidata for Henri Vallienne (no English article); years from Wikidata.
- **Proverbs:** Zamenhof's Proverbaro Esperanta (1910), public domain (`author_died` 1917), as Wiktionary quotes it under the entry of a word of the saying; the five Wiktionary entries are `oral-tradition`, anonymous, with Wiktionary's IPA.

## Word meanings and IPA

Every card has `bases` where a word's meaning is certain: a course card by `ref` when its word has one Wiktionary sense (or is one of a short list of function words: la, kaj, sed, ne, the pronouns, esti, havi, al, en, sur, kun, por), otherwise the one Wiktionary sense of the dictionary form (a layer meaning, verbatim). A word with several senses and no course card has no entry, so some words show no meaning. This run: 496 words point to course cards, 238 carry an inline Wiktionary meaning, over 1333 running words. IPA is the join of Wiktionary's own IPA (stress mark kept, slashes dropped) of each word of the line, given only when every word has an entry with IPA (inflected forms often have none): 14 culture cards and 19 proverbs carry it. Esperanto has no readings.

## Checks

Public-domain floor (death year plus 70 before 2026), `author` equals a creator name, creator ids unique and `eo-` prefixed, `date` not before the creator's birth, card ids unique in the range 12000 to 12999, layer meanings for every inline base, no `;`-less meaning with separate sentences unless listed (below).

## Needs a change on main (not made here)

Nothing. Every culture meaning is one sentence or its parts are separated by `;`, so no card id needs adding to `MEANING_ALL_REQUIRED` in `tools/validate_decks.py` (six candidate cards whose Wiktionary translation ran two or three sentences were swapped for single-sentence passages for this reason).

## Blocked or left out

- **Authors who died after 1955** (Kabe/Kazimierz Bein d. 1959, Edmond Privat d. 1962, Kálmán Kalocsay d. 1976, Raymond Schwartz d. 1973, František Omelka d. 1960, William Auld and Claude Piron): not public domain; their works stay in the recommendations file (`decks/recommendations/eo.yaml`).
- **Translations by living or recent translators** (Plato 2012, and others): left out.
- **Translators whose death year was not established** (Ivan Krestanoff's Stamatov stories, Maria Posenaer's Rikke-tikke-tak, Adolf Krafft's Robinsono Kruso, Kearney's Alice): left out rather than guessed; Cezaro Rossetti (d. 1950) is eligible but his quotations were left out as unsuitable for a general course.
- **Quotations with Wiktionary's own translations of foreign verse** (an Anna Swanwick, KJV or WEB English given instead of a translation of the Esperanto): left out.
- **Proverbaro Esperanta**: the full text is on Esperanto Wikisource, but only the sayings Wiktionary quotes have an English meaning; no meaning is composed, so 33 of its sayings are used. English Wiktionary has five Esperanto proverb entries (category `Esperanto proverbs`), all used.
- **Wikimedia Commons images** (ADR-0060): none; no portrait or title page was added to the creators.

Review questions are in `docs/review-queue/eo.md`.
