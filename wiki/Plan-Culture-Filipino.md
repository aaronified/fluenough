# Plan: Filipino culture decks

Status: built 2026-12-18 on branch `decks/fil-c-culture` (to `decks-live`). Rules: [Plan-Culture-In-Decks](Plan-Culture-In-Decks.md), [Deck-Format](Deck-Format.md) (culture cards), [Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics.md) (D4, D5). Template: [Plan-Culture-Vietnamese](Plan-Culture-Vietnamese.md).

## What was built

74 culture cards (target 72) and 28 proverbs (34 built, 6 removed in review because their gloss was an explanation, not a meaning).

| Deck | Cards | Content |
|---|---|---|
| `fil-culture-1` | 20 | 9 quotations in English Wiktionary entries (Balagtas, Rizal in the Tagalog translations of Pascual Poblete and Patricio Mariano, Jacinto, de Castro, Ricarte, Aguilar), 8 couplets of the lyrics of Bayan Ko (José Corazón de Jesús), 1 sentence of a Good Friday story, 2 couplets of the folk song Sitsiritsit |
| `fil-culture-2` | 18 | 3 Tagalog folk tales: the deer and the snail, the hunchback and the blindman, the king with horns |
| `fil-culture-3` | 18 | 2 tales: the seven dwarves, the pet monkey |
| `fil-culture-4` | 18 | 3 tales of belief and the afterlife: sorcerers, Maria the miser, three souls and Saint Peter |
| `fil-proverbs-1..2` | 28 (15, 13) | English Wiktionary's Tagalog proverb entries, basis `oral-tradition` |

Ids: culture `fil-12000` to `fil-12073` (12072 and 12073 are two couplets of Sitsiritsit; ids are never reused), proverbs `fil-13000` to `fil-13033` (gaps at 13003, 13012, 13021, 13023, 13027, 13029). Creators: 8 added to `decks/creators/fil.yaml`. Genre decks are not path units, so `fil-path.yaml` is unchanged.

## Sources and rights basis

- **Text and English, 55 cards (one in fil-culture-1, all of 2, 3 and 4):** Leonard Bloomfield, *Tagalog Texts with Grammatical Analysis* (University of Illinois, 1917), Project Gutenberg #50797: Tagalog stories told by Alfredo Viola Santiago and written down with an English translation by Bloomfield (died 1949, so `public-domain`, jurisdiction US). Tagalog and English were aligned mechanically: story by story, paragraph by paragraph, sentence by sentence, only where both sides had the same number of paragraphs and of sentences, the English was 0.5 to 1.3 times as long in words, and quotation marks were balanced; the Tagalog is the book's phonetic transcription with its accents and grave and glottal marks removed (a documented mechanical rule; the spelling and word division are Bloomfield's, not today's standard).
- **Sitsiritsit, 2 cards (`fil-12072`, `fil-12073`):** two couplets of the anonymous folk song, Tagalog and English from the verse translation table of the English Wikipedia article (CC BY-SA), basis `oral-tradition`, no creator; lines are joined with a space, unchanged.
- **Quotations, 9 cards:** English Wiktionary quotations (kaikki.org extract of 2026-12-18) of authors who died before 1956: Balagtas (1862), Rizal (1896), Jacinto (1899), de Castro (1864), Aguilar (1955), Ricarte (1945). The English is the translation the Wiktionary quotation gives (CC BY-SA).
- **Bayan Ko, 8 cards:** the Tagalog lyrics and the literal English translation in the lyrics table of the English Wikipedia article (CC BY-SA); the Tagalog version is attributed there to José Corazón de Jesús (died 1932).
- **Authors' details:** English Wikipedia leads; Wikidata for Modesto de Castro (no English article).
- **Proverbs:** the Wiktionary entry's own gloss and Standard Tagalog IPA; author `anonymous`, collection the Wiktionary entries.

## Checks

Public-domain floor (death year plus 70 before 2026), author name equals a creator name, ids unique and inside the ranges, every layer card has a core card, every base word is a word of its target, every inline base has a layer meaning, IPA characters. A base is written only where the word is a card of the course (a single card of that spelling, by `ref`) or its dictionary form has exactly one distinct, ordinary Wiktionary gloss and the word is also used in the Tatoeba Tagalog corpus (three or more times, so old spellings are not glossed); words with an accent in the source, and two homographs (`kang`, `nasira`) read against their sentences, carry no base.

## Blocked or left out

- **Tagalog without an English translation from a source:** Florante at Laura (tl.wikisource.org and Gutenberg #15845 are Tagalog only; Gutenberg #15531 gives a Spanish version), Bonifacio's Katapusang Hibik ng Pilipinas, Ang Dapat Mabatid ng mga Tagalog and Pag-ibig sa Tinubuang Lupa, Jacinto's Kartilya ng Katipunan and Liwanag at Dilim, Rizal's letter to the women of Malolos (Gutenberg #17116) and Mabini's writings: English Wikisource has no translation of these (searched 2026-12-18); no English was written by the builder, so no cards.
- **Translations of Spanish originals:** Rizal's Noli me tangere and El filibusterismo (Gutenberg #6737 and #10676 translate the Spanish, not Poblete's or Mariano's Tagalog), Mi último adiós and Bonifacio's Tagalog Pahimakas: an English translation of the Spanish is not a translation of the Tagalog text, so only the Wiktionary quotations that carry their own translation were used.
- **Marangal na Dalit ng Katagalugan** (1896 Katipunan hymn, Wikipedia gives Tagalog and English): the Wikipedia article credits the author as Julio Nakpil (died 1960), not public domain under the 70-year floor.
- **Lupang Hinirang:** the Tagalog lyrics are a 1956 government text with no author death year or pre-1900 date the validator accepts.
- **Folk songs** (Bahay Kubo, Sitsiritsit, Leron Leron Sinta, Magtanim ay 'Di Biro, Lubi-Lubi): the English Wikipedia articles give the Tagalog lyrics without an English translation, except Sitsiritsit, whose article has a verse translation; two couplets of it were built (see above) and the other couplets are the first source to add if a deck is extended. `fil-12000` and `fil-12007`, and the Tatoeba sentences `fil-11086`, `fil-11205`, `fil-11207`, `fil-11261` and `fil-11262`, were once removed because their English is two sentences; restored 2026-12-22 after the validator listed them as whole meanings (PR #2257).
- **Wiktionary quotations of later authors** (Bonifacio quoted in 2012 to 2013 articles, Mabini translated by Coroza 2015, Gatmaitan d. 1965, Sempio, Mendiola, Abadilla d. 1969, and all authors after 1955): not public domain, or no verifiable death year; as `quotation` cards they are capped at five a deck and none was built.
- **Friars' vocabularies and grammars** (San Buenaventura 1613, San José 1752, de los Santos 1835, Minguella 1878): example sentences, not literature, and no death year checked; left out. **Ang Dating Biblia (1905)** and other Bible quotations: anonymous works published after 1899 fail the validator's rule for anonymous works.
- **Wikisource** (rate limits): HTTP 429 with Retry-After was honoured; only search calls were needed.

Review questions are in `docs/review-queue/fil.md`.
