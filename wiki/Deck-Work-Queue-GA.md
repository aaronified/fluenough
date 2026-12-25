# Deck work queue: Irish A1 plan

Status (2026-12-12): owner order: Irish (`ga`, tracker #373) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-EU](Deck-Work-Queue-EU.md) and [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2038 (`decks/ga-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ga`, Latin script, `tts` ga-IE. No change |
| Before | decks-live: `ga-phrasebook` (20 cards), `ga-first-words` (10 cards), English layers, `ga-path.yaml` of 85 units with unit 1 built |
| Source | The kaikki.org Wiktionary dump of Irish, fetched 2026-12-12 (33,909 headwords); read for lemma entries, senses, head templates, genitive and plural forms, mutation tables and IPA |
| Engine | None for Irish in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`ga-animals`), a hand-named list of everyday Irish lemmas; each was kept only if Wiktionary has a lemma entry (not a form-of entry) with a usable sense. Not a graded A1 list and no frequency ranking: Tatoeba was not used.
- **Dropped:** inflected-form-only entries (verbal nouns, vocative or genitive forms such as Dé, Domhnaigh), the dated, rare and vulgar senses, multi-word and hyphenated entries (the validator cannot split them: a haon, aon déag, Dé Luain, ar ais and the like), names other than countries and languages, and entries whose first sense is not the everyday one when no better sense is listed (deas, post, dearmad, bain).
- **Gloss:** the first acceptable Wiktionary sense (parentheses removed, cut at a comma); for tóg, caith, tabhair, roinnt, leath, ríomhaire, bialann, gúna and a few others the sense a learner needs, taken from the entry's other listed senses.
- **IPA:** only where the entry gives one, broad, slashes removed, the Connacht transcription where Wiktionary lists it and otherwise the first listed; the note names the dialect. An entry whose only transcriptions have optional sounds in brackets, or none, has no `ipa` (649 of 739 cards have one).
- **Mutations and forms (owner: say when a headword changes its initial):** nouns carry gender (the `gender` field: 296 masculine, 143 feminine), genitive singular and nominative plural from Wiktionary's head line, and the lenition and eclipsis forms from its mutation table, said only where the initial really changes (bó: bhó, mbó). Adjectives carry the genitive, plural and comparative forms. Verbs carry Wiktionary's head line (present, future, verbal noun and past participle) and the conjugation where Wiktionary names it. Prepositions and numerals note the mutation Wiktionary says they trigger.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; composing lemma data is not allowed.
- **Not built:** grammar units (mutations, copula, prepositional pronouns), sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

739 cards (`ga-0032` to `ga-0772`) in 25 word decks: questions 9 of the plan's 12, pronouns 21 of 36, family 25 of 27, numbers 1-20 11 of 22, about me 31 of 8, everyday verbs 47 of 36, adverbs 45 of 54, quantities 17 of 33, describing 99 of 43, time 22 of 19, location 24 of 15, more verbs 35 of 35, work 30 of 21, numbers big 10 of 14, food 50 of 69, groceries 11 of 17, market 11 of 8, directions 23 of 13, transport 17 of 9, body 35 of 30, places 40 of 46, things 41 of 42, home 18 of 21, clothes 23 of 28, animals 44 of 32. Total over the plan's A1 words: 739 against about 690.

Where the source ran out: pronouns 21 of 36 (the emphatic and prepositional pronouns, possessives and reflexives are forms or multi-word), numbers 1-20 11 of 22 (counting forms and teens are multi-word), quantities 17 of 33, food 50 of 69, groceries 11 of 17, questions 9 of 12 (most question words are forms or phrases), clothes 23 of 28. Sé (six) is the pronoun card sé (he). Wiktionary has about 20,000 Irish lemmas; the words an A1 list needs but Wiktionary has only as forms, phrases or compounds were not built.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2038 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/ga.md` |

Left for the owner: an Irish speaker's review of `docs/review-queue/ga.md` (whether the hand-named words are A1 level, the glosses, the dialect of each IPA and the mutation notes). Branch to delete after merge: `decks/ga-a1-wave1`.


The one Sonnet review found gloss, part-of-speech and duplicate-sense defects; fixed on the branch (glosses of 30 cards, ceathrú, thiar and aduaidh parts of speech, pingin gender; beola and lastuas dropped).

## 4. Completion session, batch 1 (2026-12-17)

Baseline B1Progress (decks-live index before): planned words 2,849, written 749 (26.3%), grammar 0 of 18, culture 0 of 72, stage Alpha (unit 2 `ga-sound-differences` unwritten).

Merged: #2220 (`decks/ga-c-a2-words`): 12 A2 word units, 177 cards (`ga-0773` to `ga-1138`, with gaps), all from Wiktionary topic categories (kaikki dump), ranked by Tatoeba frequency, pronunciation required. Planned word counts unchanged.

| Unit | Cards | Plan | Gap and reason |
|---|---|---|---|
| daily-life | 6 | 8 | Wiktionary has few everyday-routine lemmas |
| weather | 26 | 46 | rare or wrong-sense picks dropped after review |
| calendar | 4 | 15 | month and weekday names are multi-word or already in `ga-time` |
| festivals | 20 | 41 | category is mostly rare religious and folklore terms |
| shopping | 15 | 57 | obsolete currencies and wrong senses dropped |
| illness | 19 | 51 | medical terms rare or wrong sense |
| eating-out | 3 | 9 | most entries are multi-word |
| cooking | 30 | 51 | wrong senses dropped |
| help | 4 | 6 | phrases are multi-word |
| school | 18 | 57 | rare or wrong senses dropped |
| hobbies | 16 | 57 | category matches too broad; wrong senses dropped |
| chores | 16 | 46 | category yields tools, not chores |

Method notes: the one Sonnet review found about 190 wrong-sense, rare or off-theme cards; all were dropped, not re-glossed (no composed glosses). Wiktionary IPA with several alternatives takes the first (validator rejects `/ ~ /`).

Not done yet (sources and effort): units 46 to 83 (A2 end to B1), the 18 grammar units, culture decks (0 of 72), situations, proverbs, topics, sentence decks (Tatoeba has only 3,042 Irish sentences, and the validator needs a base word for every word). The generator and kaikki dump live only in the session scratch folder.

## 5. Completion session, batch 2 (2026-12-17)

Merged #2221 (`decks/ga-c-a2b-words`): 25 more word units (appearance, phone, journey, nature, workplace, geography, health, feelings, news, opinions, travel, services, government, technology, careers, environment, agriculture, arts, history, weddings, sports, relationships, housing, emergencies, law), 242 cards (`ga-1139` to `ga-1716`, with gaps). The batch used only the first usable Wiktionary sense per entry; the one review still dropped 336 of 578 cards (wrong sense, rare, off theme), none re-glossed.

B1Progress after batch 2 (decks-live index): written words 1,168 of 2,849 (41.0%), units written 63 of 85, grammar 0 of 18, culture 0 of 72, stage Alpha.

Source exhausted, left planned: `ga-cinema` (62 words) and `ga-abstract-words` (62): Wiktionary's Irish categories (Film, Theater, Philosophy, Ethics) leave no entry with a usable first sense once duplicates are removed. Thin units (cards of plan): phone 6 of 46, careers 1 of 56, technology 4 of 56, law 3 of 41, news 11 of 62, opinions 6 of 57.

Still open, with the reason: the 18 grammar units (need Wiktionary conjugation and declension tables turned into grammar decks, one lemma once per deck, a separate tool); culture 0 of 72 (needs Wikipedia or Wikisource passages cut into cards; no tool built); situations, proverbs and topics (the app draws only 14 situation icons; Wiktionary's Irish proverb entries not yet extracted); sentence decks (Tatoeba has 3,042 Irish sentences and every word needs a base word).

## 6. Completion session, non-word deliverables (2026-12-17)

Merged to decks-live: #2222 grammar decks, #2223 proverbs, situations and topics, #2226 sentences. Everything comes from the kaikki.org Wiktionary dump (2026-12-12) or Tatoeba; nothing is composed. The converter and its scripts live only in the session scratch folder.

| Deliverable | Built | Plan |
|---|---|---|
| Grammar units | 12 decks for 11 of the 17 planned topics: past tense 92 verbs, present 94, future 94, conditional 94, imperative 94, verbal nouns 83, genitive case 120 nouns, comparison 98 adjectives, lenition 120, eclipsis 120, prepositional pronouns 13, bí 3 | 18 topics in the path (12 now taught in the index) |
| Proverbs | 29 of Wiktionary's 33 Irish proverb entries | 33 |
| Situations | 13 sheets | 14 icons |
| Topics | 12 grammar and 63 word topics | |
| Sentences | 48 Tatoeba sentences whose words are all taught | |
| Culture | 0 of 72 | 72 |

Why anything is short or left out:

- Grammar, not built: sound differences and broad/slender (Wiktionary has no table or pair list for Irish), VSO word order, relative clauses, subordinate clauses and reported speech (no table; Wiktionary gives none for these). Rows are only the verbs, nouns and adjectives the course already teaches; `ith`, `tabhair`, `faigh`, `déan` and `téigh` have no standard rows in some tenses (their Wiktionary tables list dialect or other-verb forms), mutations skip words that do not eclipse, and each cell is the first form Wiktionary lists.
- Proverbs: four entries dropped (one vulgar, one with a doubtful gloss, one whose English only says "synonym of", one duplicate gloss).
- Sentences: Tatoeba has 3,042 Irish sentences and 52 have every word as a taught lemma and an English translation; inflected words that are not cards keep the rest out. Two more were dropped for a wrong or multi-sentence English.
- Situations: 13 of the app's 14 icons (no `post`: no letter or stamp card).
- Culture: not built. English Wikipedia's API returned 429 for this container's shared address for over an hour, with backoff, on every endpoint (api, REST, Wikidata); only 24 food items (title, Irish title and first sentence) were fetched before the block. ga.wikipedia answers, but its first sentences are Irish, not the English the cards need. Method (as Basque): card = Irish Wikipedia title, English = first sentence of the English article, 4 decks of 18 (food, places, arts and sport, history and folklore). Retry when the limit lifts; item lists are in the session scratch folder.
- Thin word units (not re-glossed from further senses): phone 6 of 46, careers 1 of 56, technology 4 of 56, law 3 of 41, news 11 of 62, opinions 6 of 57; cinema and abstract words stay planned.

## 7. Culture (2026-12-22)

**Wikimedia dumps (owner, 2026-12-22: "Yes")** to "Do you want to allow sessions to use the official Wikimedia dumps when the API rate-limits them?" (relayed by the orchestrator session). Sources: enwiki multistream of 2026-12-03 (by byte range) and gawiki `page` and `langlinks` of 2026-12-01, from dumps.wikimedia.org; no mirrors.

Merged: #2310, 4 culture decks of 18 cards (`ga-6500` to `ga-6571`: food and drink, places, sport/music/crafts, history and folklore) and 9 creators. Card = Irish Wikipedia title; meaning = first sentence of the English article.

| Measure | Before | After |
|---|---|---|
| Culture cards | 0 of 72 | 72 of 72 |
| B1 planned words written | 1,168 of 2,849 | 1,168 of 2,849 |
| Grammar topics taught | 12 of 18 | 12 of 18 |

`B1Progress` does not count culture, so its figures do not change.

Left out: articles with no Irish title (Champ, white pudding, Irish whiskey, full breakfast, Burren, Beltane and others), sentences that did not strip cleanly from the markup (Newgrange, Skellig Michael, Aran Islands, Croagh Patrick, River Shannon, bodhrán and others), and the creator Tomás Ó Criomhthain (first sentence lost its subject). For an Irish speaker: `docs/review-queue/ga.md`.

## Gap fill, 2026-12-25 (deck audit group C)

#2579 (merged): 82 words (verbs-3 51/72, verbs-4 23/72, adjectives-2 8/62). The rest of those units are forms, rare senses or words already taught; the 37 other short units were not attempted.
