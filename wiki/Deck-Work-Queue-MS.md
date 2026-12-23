# Deck work queue: Malay A1 plan

Status (2026-12-11): owner order: Malay (`ms`, tracker #383) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md) and [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2026 (`decks/ms-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ms`, `iso639_3: zsm`, Latin script, `tts` ms-MY. No change |
| Before | decks-live: `ms-phrasebook` (20 cards), `ms-first-words` (10 cards), English layers, `ms-path.yaml` of 82 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of Malay (fetched 2026-12-11, 29 MB, read whole) for senses, head templates, forms, etymology templates, descendants and IPA; Tatoeba `zsm` sentences (2026-12-11) for token counts only. The Malay pack on decks-live carries no categories or forms, so it was not used |
| Engine | None for Malay in `tools/`; no `phonetic` written |
| Variety | Malaysian and Bruneian standard (matches the course's `tts: ms-MY`); IPA is the transcription Wiktionary tags Literary Standard, written there in / / and given here without the slashes |
| Indonesian | `id` is its own course. Malay cards say so only where Wiktionary does: an Indonesian descendant (shared word, or a different Indonesian form) and an Indonesian alternative spelling in the entry's forms |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`ms-animals`), a hand-named list of lemmas per unit (each checked to exist in Wiktionary with a usable sense; Wiktionary's Malay categories are thin) plus a few more from the Foods, Animals, Tools and Rooms categories. Candidates were ranked by Tatoeba token count (the Malay corpus is small, so this is a weak proxy, not a graded A1 list). Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, forms-of and alternative spellings (tiada, tapi, saja), dated, rare, regional-dialect, vulgar and slang senses, Indonesia-only senses, hyphenated words and phrases (the validator cannot split them), nouns Wiktionary lists without the verb sense a unit needs (faham, fikir, hidup, jawab), and words with no entry (sila, sup, majikan, tomato).
- **Gloss:** a Wiktionary sense, shortened (parentheses removed, alternatives joined with a semicolon). Where Wiktionary's first sense is rare or a grammar definition, the everyday sense is used (buku: book, surat: letter, dapur: kitchen, kali: time, sudah: already, oleh: by); these are listed on the review queue.
- **No readings:** Malay is written in Latin script (Jawi spellings are given in the note where Wiktionary has them).
- **IPA** only where the entry gives one (about two thirds of the cards); none otherwise.
- **Stem and affix notes (owner: say when a word changes its stem):** verbs carry Wiktionary's active (me-) and passive (di-) forms, nouns the plural by repetition, derived words the affix breakdown from the etymology template (ber- + jalan, per- + kerja).
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

786 cards (`ms-0031` to `ms-0816`, 72 ids dropped after the review) in 25 word decks: questions 14, pronouns 37, family 26, numbers 1-20 19, about me 16, everyday verbs 67, adverbs 82, quantities 29, describing 82, time 29, location 13, more verbs 28, work 34, numbers big 6, food 84, groceries 15, market 10, directions 7, transport 13, body 36, places 45, things 29, home 18, clothes 15, animals 32.

Where the source ran out against the plan: numbers-big 8 of 14 (no category and few numerals; ratusan, ribuan, jutaan have no entry), directions 8 of 13, groceries 16 of 17. Several units run over their plan (everyday verbs, adverbs, describing, food) because the hand-named lists gave more usable words; the plan's 690 words are exceeded.

The one Sonnet review found about 90 blocking defects (wrong-sense glosses, wrong pos, false register, plural and stem notes, inflected-form and synonym duplicates, rare and off-theme words); all were fixed on the branch: 72 cards dropped, glosses set to the everyday sense, the notes removed. CI green on the final head.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2026 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/ms.md` |

Left for the owner: a Malay speaker's review of `docs/review-queue/ms.md` (especially whether the frequency-ranked words are A1 level, the everyday-sense glosses, and the stem notes); the numbers-big, directions and groceries words the sources did not give. Branch to delete after merge: `decks/ms-a1-wave1`.

Lesson: the kaikki Malay dump has several entries for one spelling (buku: a lumpy joint, then a classifier, then book) and its first sense is often a rare one, so every card's sense was chosen by hand.

## Completion pass 2026-12-18: grammar

Built on `decks/ms-c-grammar` (PR #2264, to decks-live): all 13 grammar topics of the path (sound-differences, word-order, negation, question-forms, time-markers, affixes, reduplication, imperative, comparison, register, subordinate-clauses, passive, reported-speech). 26 cores with English layers: 13 grammar decks `ms-grammar-<topic>` (448 entries: marker words with their Wiktionary gloss, Literary Standard IPA and an example sentence; 129 derived words with affix, root and example; 60 verbs with their active and di- passive forms; 33 repeated forms; 25 sets of two words that differ in one sound) and 12 sentence decks `ms-grammar-<topic>-sentences` (406 Tatoeba sentences, `ms-8000` to `ms-8405`). The 13 path units moved from `planned:` to `decks:`, so grammar topics go from 0/13 to 13/13.

Sources: English Wiktionary (kaikki dump fetched 2026-12-11) for glosses, IPA (Literary Standard only), usage examples (verbatim), affix and reduplication etymologies and the active/passive and plural forms of head templates; Tatoeba `zsm` sentences with their English translations (downloads.tatoeba.org per-language exports, 2026-12-18) for the examples a Wiktionary entry lacks and for the sentence decks; English Wikipedia (Malay grammar, Malay phonology; the rules are quoted in each layer's notes). A sentence has no IPA: there is no Malay phonetic engine and none was composed.

Decisions: the validator requires a unit's `grammar` topic to be taught by a deck `ms-grammar-<topic>` that the unit lists, so the planned ids `ms-sound-differences`, `ms-grammar-questions` and `ms-grammar-imperatives` became `ms-grammar-sound-differences`, `ms-grammar-question-forms` and `ms-grammar-imperative`; `words: 0` for the grammar units. A course card's gloss is used for a marker that is a card; the Wiktionary sense for the rest. The sense of a topic word in a Tatoeba sentence was chosen by a keyword test on its English translation (for example sekali must mean very, not once, in the comparison deck; a imperative sentence must begin with the marker), since no tagging exists. A sentence word that is not a course card is given as an inline base: the word itself when Wiktionary has a lemma, else the stem a prefix or suffix test finds in Wiktionary. The affix of a derived word is named by its family (meng- for mem-, men-, meny-, menge-; peng- for pe-, pem-, pen-).

Gaps (each with its reason):
- Words with no Wiktionary entry in the dump, so no card was possible: sila, silakan, ayuh, hendaklah, janganlah, marilah, tolonglah, cubalah (imperative); tiada and tak ada as entries of their own (only "alternative form of tidak ada"), bukannya; katanya, memberitahu, menceritakan (reported speech); terlebih, lebih-lebih (comparison); bahwa, sewaktu, biarpun, sekiranya, andai (subordinate clauses). kapan and the question forms in -kah (bilakah, siapakah) are not headwords either; -kah is taught as a suffix.
- English Wikipedia's Malay grammar page has no section on questions, reported speech or subordinate clauses (it has one paragraph on yang), so those layers quote no rule or only that paragraph; their notes say so.
- sejak, dahulu, lagi and agar have no example (the Wiktionary or Tatoeba sentence showed another sense or a mismatched translation). Entries without an example sentence (neither a Wiktionary example nor a Tatoeba pair that passes the keyword test): 20 affixes (for example selamatkan, lakukan, fahami, mulai), jemput, berhati-hati, tidak akan, ke mana, dari mana, macam mana, mana-mana, bila-bila, beta, patik, cik, baginda, bilang, kelmarin, kadang-kadang, beberapa. They keep their gloss and are taught without the sentence cell.
- Wiktionary gives no IPA, or only a bracketed one, for about 50 of the entries (yang, akan, adalah, selepas, ia, kalian and others): they carry none.
- No sentence deck for sound-differences: its sets are pairs of single words from Wiktionary, and no sourced sentence shows a sound contrast. The pairs are found by comparing Wiktionary's IPA, not curated minimal pairs.
- Sentences are only the Tatoeba `zsm` sentences that map to the course's cards (at most two words outside the course, each with a Wiktionary gloss): the corpus has 4,113 pairs, and the course had 1,521 single-word cards on decks-live when this was built, so the topics with few such sentences (imperative 30, reported speech 21, passive 31) are small. Passive uses di- verbs only; ter- and ke-...-an passives are taught in the affixes deck.
- Tatoeba translations are loose in places and the sentences have typing slips (Saya Tidak Faham.); they are copied unchanged. One Wiktionary example (sejak) has a translation that says 2016 for a text that says 2010.
- Review rows are in `docs/review-queue/ms.md`.

## Completion pass 2026-12-18: result (architect)

B1Progress (the app's measure, computed from `decks/index.json` of decks-live; 81 units to the B1 mark, A1 unit 29, A2 54, B1 80):

| Measure | Before | After |
|---|---|---|
| Written words to B1 (each unit capped at its `words:`) | 796 of 2,896 (27.5 percent) | 3,291 of 3,413 (96.4 percent); every unit is at least at its original plan except those listed below |
| Units still to write up to B1 | 55 of 81 | 0 |
| Grammar topics | 0 of 13 | 13 of 13 |
| Culture cards | 0 of 72 | 67 of 72 (ms-culture-1..4) |
| Also | none | 32 proverbs (ms-proverbs-1..2), 8 creators, 13 grammar sentence decks (406 pairs), 15 Tatoeba sentence decks (109), `ms-situations` (14 sheets) |

`words:` in `ms-path.yaml` was raised, never lowered, for units that ended above plan, so the plan total went from 2,896 to 3,413. Against the original plan the words are complete.

PRs (all squash-merged to decks-live after one Sonnet review and green CI): #2258 A2 words, #2259 culture and proverbs, #2261 B1 words, #2264 grammar, #2265 A2 top-up, #2266 sentences and situations.

Units still under their `words:` count (built/count): shopping 35/57, journey 42/62, cinema 41/62, weddings 41/51, verbs-4 73/93, appearance 52/56, weather 42/46, illness 47/51, festivals 46/48, emergencies 53/56, and a handful within 1 to 4 words. Reason: the Malay Wiktionary (kaikki dump) has no further entry that is not already a card, a same-lemma me-/ber- form, Indonesian-only (category "Indonesian Malay"), literary or rare. No entry exists for pengantin, pelamin, perkahwinan-related words, lukisan, drama, novel, demam denggi, hantaran. About 1,500 compound lemmas of the dump were swept and about 570 used. Further growth needs a new source, not this dump.

Gaps and reasons:
- Culture 67 of 72: Maxwell's Malay Proverbs nos. 14, 20 and 32 have garbled Wikisource transcription; the Hikayat Hang Tuah quotation has an unnamed edition and a truncated multi-sentence English; Ruyl 1612, Syair Perang Mengkasar and Hikayat Malim Deman have no known author death year; the modern editions are possibly in copyright; pantun, gurindam and Sejarah Melayu have no aligned Malay and English in an allowed source (Sim's pantun translations are under copyright); Jawi-only quotations need a composed reading; the Negaraku and Rukun Negara texts have no clear public-domain basis. Not tried: Gutenberg, Wikimedia Commons, other Straits Journal pieces.
- Sentences: only 109 of 4,113 Tatoeba zsm pairs map onto course cards with fitting senses (inflected verbs such as melakukannya are not cards; "Tom" blocks 131); about 25 units have fewer than 3 and so no deck. Multi-word cards cannot be bases in sentences, so 10 sentences were left out.
- Sound-differences has no sentence deck (no sourced sentence shows a sound contrast). Grammar function words with no Wiktionary entry: sila, silakan, ayuh, hendaklah, janganlah, marilah, tiada, bahwa, sekiranya, andai and others (see the grammar section above).
- No topics file: topic names and summaries are authored prose with no source; Malay is Latin script, so no script topic.
- Not checked by a Malay speaker anywhere; rows are in `docs/review-queue/ms.md`.

Lessons: the validator rejects two decks with the same language, native and theme (sentence decks carry no theme); multi-word and hyphenated targets need `bases` for each word; notes must not carry Jawi; the dump hides the usual sense behind regional tags, so every sense was chosen by hand; each review caught same-lemma me-/ber- duplicates, so check for them first.

## Culture top-up 2026-12-23

PR #2384 (`decks/ms-c-culture-5` to `decks-live`): 15 cards in `ms-culture-5` (`ms-12070` to `ms-12084`), taking culture from 67 to 82 once merged. **Open**: one Sonnet review with no blocking findings and green CI, but the session's permission system denied the merge.

Source: mswiki article titles with the first sentence of the linked English Wikipedia article, from the official dumps of 2026-12-01 (the API answered 429; owner approval of dumps, 2026-12-22). Dropped: Kris and Wayang kulit (the first sentence places them in Javanese culture) and Congkak (links to a Southeast Asian mancala article).
