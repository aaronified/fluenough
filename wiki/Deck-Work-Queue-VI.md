# Deck work queue: Vietnamese A1 plan

Status (2026-12-11): owner order: Vietnamese (`vi`, tracker #380) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2023 (`decks/vi-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `vi`, Latin script, `tts` vi-VN. No change |
| Before | decks-live: `vi-phrasebook` (21 cards), `vi-first-words` (10 cards), English layers, `vi-path.yaml` of 83 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (83 MB, read whole) for senses, head templates (classifiers) and IPA; Tatoeba `vie` sentences (2026-12-11, 33,328) for a frequency check only. The Vietnamese pack on decks-live carries no IPA or categories, so it was not used |
| Engine | None for Vietnamese tones in `tools/`; no `phonetic` written. The existing first-words deck already uses Hà Nội tone letters, so new cards match it |
| Variety | Hà Nội. Wiktionary gives Hà Nội, Huế and Saigon readings; only the Hà Nội one is shown (about 94% of entries have it) |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`vi-animals`), a hand-named list of lemmas (isolating language, so multi-syllable headwords such as `bánh mì` are lemmas), each checked to exist in the dump with a usable sense. Wiktionary's category pages are too thin for Vietnamese to select by category (Family has 39 entries). A word that does not occur once in Tatoeba `vie` was dropped. This is a frequency check, not a graded A1 list. Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, Han and Nôm characters, forms-of, dated, rare, vulgar, slang and rude pronouns (tao, mày), headwords whose only senses are alternative spellings with no lemma, and glosses that are long definitions (xe máy, tàu, quán, xã, huyện and the like).
- **Gloss:** the first acceptable Wiktionary sense (parentheses removed, cut at a comma or semicolon), or, for about 150 words whose first sense is not the everyday one (báo: newspaper, đường: sugar, vải: cloth, ô: umbrella), a phrase copied verbatim from another sense of the same entry. Where the entry is a spelling variant (khỏe, công ty), the gloss comes from its main entry.
- **Pronouns:** Wiktionary's pronoun senses are one long definition per relationship ("I/me, your big sister"), so kinship words are glossed with the kinship noun sense (anh: elder brother).
- **No readings:** Vietnamese is written in the Latin alphabet with tone marks.
- **IPA** only where the entry gives a Hà Nội transcription, brackets removed, tones as tone letters.
- **Classifier and register notes:** nouns carry the classifiers Wiktionary lists; a sense marked Northern, Southern, Central, colloquial or formal says so.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** groceries (no clean category), grammar units (tones, classifiers, tense markers), sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

1,108 cards (`vi-0032` to `vi-1139`) in 24 word decks: questions 14, pronouns 35, family 42, numbers 1 20 22, about me 16, everyday verbs 53, adverbs 69, quantities 28, describing 105, time 49, location 26, more verbs 96, work 54, numbers big 8, food 98, market 20, directions 14, transport 29, body 61, places 60, things 77, home 31, clothes 36, animals 65.

Against the plan (about +690 words) the build is well over, because the hand-named lists were generous; several units run over plan. Where the source ran out: numbers-big 8 of 14 (Wiktionary has no entries for ba mươi, bốn mươi and the like, which are compositions), groceries 0 of 17, directions 14 of 13 (met).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2023 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/vi.md` |

The one Sonnet review found blocking defects (wrong-sense and definition glosses, duplicates of first-words cards); glosses were replaced by other verbatim Wiktionary senses where one existed and the card dropped where none did (bút, thước, bận, khóa, hết and others). Two IPA values the reviewer doubted (cừu, cà rốt) are Wiktionary's own and left as given.

Left for the owner: a Vietnamese speaker's review of `docs/review-queue/vi.md` (especially whether the words are A1 level, the kinship-pronoun glosses, regional tags, and the sense picked for polysemous words). Branch to delete after merge: `decks/vi-a1-wave1`.

Lesson: for an isolating language, Wiktionary's compound lemmas make hand-named lists workable but the glosses of the commonest words (pronouns, tense markers, báo, đường) are long or not the everyday sense, so a verbatim-substring override per word is needed.

## Completion pass 2026-12-17: culture

Built on `decks/vi-c-culture` (PR #2244): 72 culture cards in `vi-culture-1..4`, 57 proverbs in `vi-proverbs-1..3`, 16 creators. Details, sources and rights basis: [Plan-Culture-Vietnamese](Plan-Culture-Vietnamese.md).

Gaps against the target of 72 culture cards: none in count. Gaps in quality: 50 of the 72 are not matched on Vietnamese Wikisource (the work is not there or the pages could not be fetched in the rate limit), and syllable meanings are defaults that can be the wrong sense in context. Sources tried: English Wiktionary (kaikki dump), Vietnamese Wikisource (api, one request per second, 429 honoured), English Wikipedia REST summaries, Wikidata. No host was blocked. Not built: cards by authors who died after 1955 (rights), translations of foreign works, lines whose words have no Wiktionary sense.

## Completion pass 2026-12-17: grammar

Built on `decks/vi-c-grammar` (PR #2246, to decks-live): all 14 grammar topics of the path (sound-differences, tones, word-order, kinship-pronouns, classifiers, negation, tense-markers, question-particles, comparison, imperative, register, subordinate-clauses, passive, reported-speech). 26 cores with English layers: 14 grammar decks `vi-grammar-<topic>` (189 entries: a marker word with its Wiktionary gloss, Hà Nội IPA and an example sentence; for tones ten six-tone sets, for sound-differences eighteen small sets) and 12 sentence decks `vi-grammar-<topic>-sentences` (449 cards, `vi-11000` to `vi-11979`, from Tatoeba pairs). The 14 path units moved from `planned:` to `decks:`, so grammar topics go from 0/14 to 14/14.

Sources: English Wiktionary (kaikki dump of 2026-10-30) for glosses, Hà Nội IPA and usage examples (verbatim); Tatoeba `vie` sentences with their English translations (downloads.tatoeba.org, 2026-12-17), kept only when every word maps to a card of the course or is the topic word; English Wikipedia (Vietnamese grammar, phonology, pronouns) for the notes. A sentence's IPA is the Hà Nội IPA of its words joined; there is no Vietnamese phonetic engine.

Decisions: the validator requires a unit's `grammar` topic to be taught by a deck `vi-grammar-<topic>` that the unit lists, so the planned ids `vi-sound-differences`, `vi-tones` and `vi-grammar-imperatives` became `vi-grammar-sound-differences`, `vi-grammar-tones` and `vi-grammar-imperative`; `words: 0` for the grammar units. The sense of a topic word in a Tatoeba sentence was chosen by a keyword test on its English translation (for example a `đi` command sentence must end in `đi`), since no tagging exists; the review queue says so.

Gaps (each with its reason):
- No sentence decks for tones and sound-differences: those topics are sets of single syllables from Wiktionary entries, and no sourced sentence shows a tone or spelling contrast.
- Marker words left out for lack of a gloss, an IPA or a segmentable example: classifiers quyển (Wiktionary: synonym of cuốn), đôi, bộ, chai, ly, cuộc, chuyến, bữa, câu, tòa, khu (no classifier sense); negation không phải, không có, chưa bao giờ, không còn (no entry); comparison so với, không bằng, bằng nhau, cũng như, tương tự; register dạ, thưa, ừ, cảm ơn; subordinate-clauses bởi vì, cho nên, mặc dù, nếu không, do đó, cho đến khi; reported-speech nói rằng, bảo rằng, nghĩ rằng, biết rằng, tin rằng, cho biết; kinship cháu; passive do. Composed examples are not allowed, so none was written.
- Passive has three entries (bị, được, bởi) and negation six: Wiktionary has no other function words for them in the course's vocabulary.
- Wiktionary `Appendix:Vietnamese pronouns` and `Appendix:Vietnamese classifiers` do not exist (checked with the action API); Wikipedia's grammar and pronoun pages were used instead. api.wikipedia and en.wiktionary.org answered 429 for a short while; Retry-After was honoured and nothing was blocked.
- Tatoeba translations are loose in places; they are copied unchanged. Review rows are in `docs/review-queue/vi.md`.

## Completion pass 2026-12-17: sentences and situations

Built on three branches, none merged yet:
- `decks/vi-c-sentences` (PR #2250, to decks-live): 33 Tatoeba sentence decks (`vi-<unit>-sentences`, 411 sentences, ids vi-8000 to vi-8410) beside the A1 and A2 word decks, listed in each unit's `decks:` in `vi-path.yaml`. Their `words:` counts are unchanged.
- `decks/vi-c-sentences-b1` (PR #2252, stacked on the B1 words PR #2243 and including #2250): 12 sentence decks for B1 units (73 sentences, ids vi-8411 to vi-8483). Retarget to decks-live once #2243 and #2250 have merged.
- `decks/vi-c-situations` (PR #2251, to decks-live): `decks/vi/vi-situations.yaml`, 12 situations (greeting, taxi, rail, travel, hotel, shops, eat, doctor, emergency, post, work, school) of existing card ids only; `traffic` was left out (no sourced phrases) and post and bank share the `post` key.

Method: Tatoeba `vie` sentences with an English translation (downloads.tatoeba.org, 2026-12-17). A sentence qualifies only if longest-match segmentation maps every word to a card of the course and the card's English gloss shares a keyword (stem match, with a small hand list of equivalents for function words such as một, này, rất) with the Tatoeba translation; markers with no English counterpart (đã, sẽ, đang, những, các, cái, ...) are accepted when the course has one card for them. A sentence is placed in the latest unit among its words, skipped if the grammar sentence decks already use it, capped at 25 per unit, preferring short, capitalised, punctuated sentences. Text and translation are copied unchanged. Each card's IPA is the Hà Nội IPA of its words joined by spaces; multi-word cards give their other tokens as inline `base` entries.

Gaps and reasons:
- Of 22,190 Tatoeba pairs only about 5,300 segment onto course cards (the rest use words, names or numbers the course does not teach), and only about 800 of those pass the gloss check; function words with abstract Wiktionary glosses (cái as classifier, bị as passive, có as question marker) cannot be checked by keyword, so such sentences were dropped as doubtful.
- Units with fewer than 3 qualifying sentences have no sentence deck: A1 first-words, questions, family, about-me, calendar, festivals, help, nature, health, and numbers 1 to 20; B1 government, environment, agriculture, cinema, emergencies. Tatoeba has too few Vietnamese sentences for these themes.
- The A1/A2 sentences use only cards on decks-live at the time; sentences that need the B1 top-up decks (`-more`) are not built.
- Situations: no `traffic` or `bank` sheet (no sourced phrases; a bank word list is inside `post`); phrases are the phrasebook's, since the course has few whole phrases.

Review rows are in `docs/review-queue/vi.md`.

## Completion pass 2026-12-17: result (architect)

B1Progress (the app's own measure, computed from `decks/index.json` of decks-live, 83 path units, A1 mark unit 32, A2 56, B1 82):

| Measure | Before | After |
|---|---|---|
| Stage | Beta | Complete (every unit to B1 written) |
| Planned words to B1 | 3,235 | 3,235 |
| Written words (each unit capped at plan) | 1,103 (34.1 percent) | 3,216 (99.4 percent) |
| Grammar topics written | 0 of 14 | 14 of 14 |
| Culture cards | 0 of 72 | 71 of 72 once #2244 merges (the 72nd, vi-12026, was dropped: its English is a published translation) |
| Units short of plan | 46 | 4 (chores 37/46, services 47/51, environment 51/56, festivals 40/41) |
| Situations | none | `vi-situations` (12 sheets) |

PRs (all squash-merged to decks-live after one Sonnet review and green CI): #2242 A2 words (21 decks), #2243 B1 words (22 decks plus 3 top-ups), #2246 grammar (14 topics, 12 sentence decks), #2250 and #2252 Tatoeba sentence decks (33 plus 12), #2251 situations. #2244 (culture 71 cards, proverbs 55, creators) is the last open PR; it waits on #2248 (13 ids added to `MEANING_ALL_REQUIRED` on main, for culture meanings that are Wiktionary's translation of a multi-sentence quotation).

Gaps and reasons: see the sections of this page for words, culture, grammar, sentences and situations. In short: the four short units ran out of clean everyday Wiktionary lemmas; only about 800 of 22,190 Tatoeba vie-eng pairs map to course cards with fitting senses; passive and negation grammar decks are thin because Wiktionary lists few markers; no Wiktionary appendix exists for Vietnamese pronouns or classifiers; culture stops at authors who died before 1955 with Wiktionary-given translations. Nothing is checked by a Vietnamese speaker. Known A1 follow-up: the Hà Nội IPA of tôi, một, không, bạn, xin, ơn, tốt, lỗi, vâng, và, hoặc, nước, tạm, biệt on the first-words and phrasebook cards differs from the current Wiktionary entry (needs its own fix PR).

## Culture top-up 2026-12-23

PR #2383 (`decks/vi-c-culture-5` to `decks-live`): 13 cards in `vi-culture-5` (`vi-12072` to `vi-12084`), taking culture from 71 to 84 once merged. **Open**: one Sonnet review with no blocking findings and green CI, but the session's permission system denied the merge.

Source: viwiki article titles with the first sentence of the linked English Wikipedia article, from the official dumps of 2026-12-01 (the API answered 429; owner approval of dumps, 2026-12-22). Cải lương was dropped: the source sentence has an unmatched bracket.
