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
