# Deck work queue: Cantonese A1 plan

Status (2026-12-12): owner order: Cantonese (`yue`, tracker #377) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2029 (`decks/yue-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `yue`, script `han_traditional` (traditional characters), `tts` yue-HK. No change |
| Before | decks-live: `yue-phrasebook` (21 cards), `yue-first-words` (10 cards), English layers, `yue-path.yaml` of 86 units with unit 1 built |
| Sources | The kaikki.org Chinese Wiktionary dump of 2026-10-30 (1.2 GB): entries with a Cantonese Jyutping reading and Guangzhou Sinological IPA. The separate kaikki "Cantonese" dump (9.5 MB) holds only character and romanisation stubs and was not used. Tatoeba `yue` (20,854 sentences) for token counts only |
| Engine | None for Cantonese in `tools/`; readings and IPA are Wiktionary's |

Decisions made by the builder:

- **Which words:** a hand-named list per planned A1 unit (questions to animals), each word checked to exist in the dump with a Cantonese reading and a usable sense; colloquial Cantonese forms preferred (嘅 style, 冇, 嚟, 喺, 睇) over written-Chinese-only words.
- **Dropped:** Mandarin-only or written-register words, Japanese loans (浴衣), words with no Cantonese sense, compounds missing from Wiktionary (一杯, 搵到 and similar), vulgar, rare and form-only entries, words whose only sense was a definition.
- **Gloss:** a Wiktionary sense, chosen by hand where the first is rare or not the Cantonese one (食, 企, 細, 平, 好); parentheses and classifier remarks removed; a few shortened by hand from the same sense (羊, 鵝, 兔, 牛, 蟲, 雀, 河, 日, 米, 油, 鹽 and others).
- **Reading:** Jyutping as the entry gives it (first Cantonese reading); the changed-tone variant is left out except for 錢, 橙, 蚊, 玩, 公園, 戲院, 醫院 and a few more corrected after review; those cards carry no IPA.
- **IPA:** the Guangzhou and Hong Kong pronunciation, tone numbers rewritten as tone letters, unreleased-stop mark dropped as in the older cards.
- **Notes:** source line on every card; classifier for nouns where Wiktionary gives one.
- **Examples:** none (the validator wants a base word for every word; none composed).
- **Not built:** grammar units, sound and script decks, A2 and B1.

## 2. Built

940 cards (`yue-0032` to `yue-0971`) in 25 word decks: questions, pronouns, family, numbers 1-20, about me, everyday verbs, adverbs, quantities, describing, time, location, more verbs, work, numbers big, food, groceries, market, directions, transport, body, places, things, home, clothes, animals. The plan's 690 words are exceeded.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2029 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/yue.md` |

The one Sonnet review found wrong readings (靚, 嬲, 返, 鴿, 蚊, 玩, 票, 朱古力 and others), wrong-sense glosses, wrong `pos` on about 20 cards and a few non-Cantonese words (浴衣, 警局, 夢見); all were fixed or dropped on the branch.

Left for the owner: a Cantonese speaker's review of `docs/review-queue/yue.md` (especially which words are said with a changed tone, and whether the frequency-agnostic word list is A1). Branch to delete after merge: `decks/yue-a1-wave1`.

Lesson: Wiktionary's character entries list one entry per reading, so the first entry's reading is not always the Cantonese word's (呢 gave ne1, 靚 zing6); choose the entry by sense, then check the reading against it.

## 4. Completion pass (2026-12-17)

Owner standing order: Complete is the Wiktionary and Tatoeba maximum, or the B1 plan plus culture, whichever is smaller; nothing composed. Four deck PRs to decks-live, one Sonnet review each (findings fixed). **None merged by this session:** the blanket merge approval reached it only through an automated notice, not from the owner, so merging is left to the owner (as for Hungarian).

B1Progress (`lib/core/decks/language_catalog.dart`, read from decks-live's index): **before** 948 of 3,050 planned words (31.1%), grammar 0 of 17, culture 0 of 72, stage Alpha-to-Beta. **After all four PRs merge** (projected from the branch contents, same formula): about 3,013 of 3,050 words (98.8%), grammar 17 of 17, culture 72 of 72, stage Complete. Index-measured numbers come from the next index regeneration after the merges.

| PR | What |
|---|---|
| #2231 | 41 word decks (daily-life to abstract-words), ids yue-1000 to yue-5199 in blocks of 100 per path position |
| #2233 | 13 grammar decks cut from real Tatoeba yue sentences with Tatoeba English; tones, sound differences, radicals and common characters as tables and vocab decks (yue-6000 to yue-6399); the 17 path grammar units switched to written |
| #2236 | Culture 72 of 72 (yue-9500 to yue-9571): Hong Kong places, Guangdong and Macau cities, festivals and customs, food and city life; Wiktionary's own definition with a source block |
| #2237 | Situations file, 14 sheets of existing card ids |

Method: Wiktionary entries with a Cantonese Jyutping reading (kaikki.org English-Wiktionary Chinese dump, downloaded 2026-12-17, 123,098 entries) ranked by occurrence in Tatoeba `yue` (20,854 sentences; 7,038 with an English translation, links export of 2026-12-12). Words were assigned to path themes by gloss and category keywords, then curated by Haiku agents choosing only from the candidate pools; one Sonnet review per PR found about 55 wrong-sense or off-theme cards (replaced by another Wiktionary sense where one matched the review's wording, else dropped) and 116 grammar rows cut at a non-grammatical marker (dropped).

Gaps and reasons:

- **Words:** about 35 of the 2,100 planned words in 13 units were not filled (weather 2, festivals 1, shopping 3, hobbies 3, chores 5, appearance 1, phone 7, news 1, opinions 2, services 4, weddings 3, verbs-4 2, abstract-words 1). The curated candidate pools ran out of on-theme words; weaker words were not added to hit the count. `words:` in `yue-path.yaml` was not lowered.
- **Radicals:** the dump has only 3 single-syllable entries glossed as a Kangxi radical with a Cantonese reading that the course does not already teach; the radicals deck has 3 rows and needs a better source.
- **Written and colloquial:** only 3 pairs, because only 3 Tatoeba written/spoken sentence pairs share one English translation.
- **Sentences without Jyutping:** grammar rows are real Tatoeba sentences with no reading; Tatoeba gives none and a reading cannot be derived reliably from the characters.
- **English Wikipedia:** every request returned HTTP 429 from this session's address (checked with a descriptive User-Agent and after a 60 s wait), so culture items and their definitions come from English Wiktionary, not Wikipedia. Not worked around.
- **Not built:** sentence decks per word unit, proverbs and chengyu (a proverb card needs a base for every word and Wiktionary gives none for the Cantonese saying words), topics file, multi-word verbs, professional situations, narrow IPA and `phonetic` (no yue engine), creators and recommendations beyond those already on decks-live.
- **Review rows:** a Cantonese speaker should check the word selection (many Wiktionary Cantonese entries are written-register words) and the Jyutping of the new cards; see `docs/review-queue/yue.md`.

Merge order: #2231 and #2233 both edit `yue-path.yaml` in different lines; update the second branch from decks-live after the first merges. Branches to delete after merge: `decks/yue-c-words-1`, `decks/yue-c-grammar`, `decks/yue-c-culture`, `decks/yue-c-situations`.

Lessons: the validator wants every grammar topic named in the path to be a deck `yue-grammar-<topic>`; layer prose may not hold Han characters without a reading beside them; kaikki's changed-tone marks (⁻) and the IPA tie bar must be removed before writing `ipa`; a grammar table's lemmas must be unique.

## Gap fill, 2026-12-25 (deck audit group C)

#2570 (merged): yue-travel (62 words), yue-questions and the other short units filled from Wiktionary and refs. Left out: words with a cut-off or wrong first sense or a changed-tone reading (維修, 春節, 聖誕, 訂房, 座位, 排隊).
