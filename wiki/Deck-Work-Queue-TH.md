# Deck work queue: Thai A1 plan

Status (2026-12-12): owner order: Thai (`th`, tracker #381) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-YUE](Deck-Work-Queue-YUE.md): one deck PR to decks-live, no engine. Deck PR: #2031 (`decks/th-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `th`, script `thai`, `tts` th-TH. No change |
| Before | decks-live: `th-phrasebook` (20 cards), `th-first-words` (10 cards), English layers, `th-path.yaml` of 86 units with unit 1 built |
| Sources | The raw kaikki.org Thai Wiktionary dump of 2026-10-30 (51 MB): the entry's Paiboon romanisation, its IPA and its glosses. The `dictionaries/th` pack on decks-live was not used for readings: it ships no pronunciation |
| Engine | None for Thai in `tools/`; readings and IPA are Wiktionary's |

Decisions made by the builder:

- **Reading system:** Paiboon romanisation with tone marks, as the entry gives it. The older cards (th-0001 to th-0030) use an RTGS-like spelling (khòp khun, kafae); the two systems now sit side by side, flagged for the reviewer in `docs/review-queue/th.md`.
- **IPA:** the entry's broad IPA with tone letters; the tie bar dropped as in the older cards. Entries whose IPA had optional-sound brackets were dropped.
- **Which words:** a hand-named list per planned A1 unit (questions to animals), each word checked to exist in the dump with a Paiboon reading, an IPA and a usable sense. Words already on the course (yes, no, I, you, and, but, thank you, sorry and others) were skipped.
- **Dropped:** invented compounds Wiktionary lacks (a hundred or so, for example วันจันทร์ as a lemma, เลี้ยวซ้าย, นมสด), vulgar, rare, archaic and misspelling entries, words whose only sense was a definition or a different word (แฟน gave only "fan", ตอบ gave "to counter"), and place names without the everyday sense (กรุงเทพ).
- **Gloss:** a Wiktionary sense, chosen by hand where the first is rare (ตา, หมี, เงิน, กบ, สลัด, สบู่), parentheses removed. Pronouns and polite particles carry who says them. Numerals carry `adj`, as in Cantonese.
- **No spaces:** Thai has no word spaces, so every card is one unspaced lemma with `words` equal to the target. Examples were not composed: the validator needs a base for every word of a sentence.
- **Notes:** source line on every card, "not checked by a native speaker".
- **Not built:** grammar and script units (tones, consonants, vowels), sound decks, A2 and B1.

## 2. Built

937 cards (`th-0031` to `th-0967`) in 25 word decks: questions, pronouns, family, numbers 1-20, about me, everyday verbs, adverbs, quantities, describing, time, location, more verbs, work, numbers big, food, groceries, market, directions, transport, body, places, things, home, clothes, animals. The plan's 690 words are exceeded.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2031 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/th.md` |

Left for the owner: a Thai speaker's review of `docs/review-queue/th.md` (which reading system to keep, whether the frequency-agnostic word list is A1). Branch to delete after merge: `decks/th-a1-wave1`.

The one Sonnet review found a duplicate motorcycle card in the time unit, a wrong `pos` (สุนัข), and a few thin glosses; fixed on the branch.


## 4. Completion pass, 2026-12-17/18

Owner order: "Complete = Wiktionary+Tatoeba maximum, or B1 plan + culture (72 cards), whichever is smaller; add situations wherever possible; no made-up content". Method as for [Indonesian](Deck-Work-Queue-ID.md) and [Italian](Deck-Work-Queue-IT.md): words from the kaikki Thai dump (2026-10-30; Paiboon reading, IPA, gloss as one entry gives them), ordered with the hermitdave OpenSubtitles list; sentences only real Tatoeba tha-eng pairs (CC BY 2.0 FR) cut into Wiktionary words with a longest-match segmenter; nothing composed. Computed with the `B1Progress.of` logic from `decks/index.json` on decks-live.

### B1Progress before and after

| Measure | Before (2026-12-17) | After (2026-12-18) |
|---|---|---|
| Stage | Beta | Complete (every unit to B1 written; 14 units short of plan) |
| Planned words to B1 | 3,047 | 3,065 (the path plan was raised in units where cards exceed it; none lowered) |
| Written words (each unit capped at its plan) | 947 (31 percent) | 2,985 (97 percent) |
| Grammar topics written | 0 of 18 (index counted 18) | 16 of 16 (index) |
| Units written | 27 of 86 | 87 of 87 |
| Culture cards (genre `culture`) | 0 of 72 | 3 of 72 (plus 32 proverbs, not counted) |
| Situations | none | `th-situations.yaml`, 11 sheets, plus phrase cards from Tatoeba |

### Merged on decks-live (each with CI green and one Sonnet review whose blocking findings were fixed)

| PR | What |
|---|---|
| #2230 | 42 A2/B1 word units, th-5000 to th-6946 minus 80 removed (religious jargon, off-theme, wrong sense); review fixed wrong glosses and pos |
| #2232 | 17 grammar and script decks (consonants 44, vowels 25, tones, tone rules, vowel length, aspiration), 12 sentences decks from Tatoeba (th-8000 range) |
| #2234 | 11 situation sheets and Tatoeba phrase cards |
| #2235 | 32 proverbs from Wiktionary (`th-proverbs-1`) |
| #2238 | 173 more word cards (th-7000 to th-7172) |
| #2240 | 55 Tatoeba sentences decks for the word units, 405 cards (th-9100 range), sense checked |
| #2241 | `th-topics.yaml`, 17 topics over existing decks |
| #2239 | culture: 3 cards, lines by long-dead authors quoted on Wiktionary |

### Remaining gaps and exhausted sources

- **Culture is 3 of 72.** The reachable pool was about 41 Wiktionary quotations by Damrong, Vajiravudh, Chulalongkorn and Thiphakorawong. About 40 did not match the dump's romanisation exactly, and 17 more failed the rule that every Thai word in `source.work` carries a reading (titles such as นิทานโบรานคดี do not split into Wiktionary words and no reading may be composed). Thai Wikisource has Thai originals only; English Wikisource has no aligned text; Gutenberg has no Thai-English text; the Ramkhamhaeng inscription's Thai is a modern rendition that does not split. Authors with no verified death year (Bidyalongkorn, Khun Samahan, Phra Wichian Pricha) were not used. Needs: a source for title readings, or the owner relaxing the `work` reading rule for Thai. Gutendex and the Wikipedia action APIs were not usable (429).
- **Words:** 14 units are under plan, with the Wiktionary pool exhausted: weddings 36 of 51, travel 41 of 62, appearance 45 of 56, abstract-words 52 of 62, opinions 52 of 57, festivals 36 of 41, chores 42 of 46, environment 53 of 56, plus a few cards each in news, cinema, relationships, housing, emergencies and calendar. The remaining candidates were off-theme, wrong-sense, religious jargon or vulgar. Word cards carry no examples (Thai is not in `FILLED_LANGUAGES`); the sentences decks hold the real Tatoeba pairs.
- **Grammar:** polite-particles, register and classifiers are thin (few Tatoeba pairs with clear markers); about 9 markers had no usable sentence (เมื่อไหร่, เท่าไหร่ lack readings in the dump); the situation phrase for "how do I get there" was dropped because the dump has no "how" sense for ยังไง.
- **Readings:** the A1 cards mix Paiboon and RTGS-like spellings (th-0001 to th-0030 versus the rest); `docs/review-queue/th.md` lists this for a Thai reviewer. Nothing is checked by a Thai speaker. Five situation icons (hotel, post, bank, greeting, emergency) need app 0.10.3 or newer.
- Branches left for the owner to delete: `decks/th-c-words`, `decks/th-c-words2`, `decks/th-c-grammar`, `decks/th-c-situations`, `decks/th-c-culture`, `decks/th-c-culture2`, `decks/th-c-sentences`, `decks/th-c-topics`.

## 5. Culture pass (2026-12-23)

Culture cards 3 to 124 (bar: 72), PR #2378 to `decks-live`, one Sonnet review (findings fixed), CI green: `th-culture-2` to `-8` (literature; theatre, dance and music; festivals, beliefs and customs; places; history and kings; food and drink; sport, crafts, dress and language). Ids `th-11000` to `th-11122`; `th-11019` and `th-11105` were removed in review and stay unused. Source: thwiki article titles with the first sentence of the linked English Wikipedia article, from the official dumps of dumps.wikimedia.org; readings and IPA from the kaikki Thai dump. This replaces "Culture is 3 of 72" in section 4.

Not done:

- Creators, proverbs, recommendations: none added (12 creators, 32 proverbs and a recommendations file already exist).
- Skipped items: no English link or no Wiktionary reading (for example Krai Thong, Lilit Phra Lo, Menora, Yi Peng, Benjarong, most large temples and modern artists); ambiguous word splits (Krayasat, Bang Rachan, Sepak takraw); foreign-centred, generic or broken first sentences (for example Larb, Sang Sinxay, Foi thong, Vesak).
- Nothing is checked by a Thai speaker; doubts are in `docs/review-queue/th.md`.
- Branch `decks/th-c-culture3` is left if the merge did not delete it.
