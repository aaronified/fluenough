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
