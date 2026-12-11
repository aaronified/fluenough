# Deck work queue: Garhwali A1 plan

Status (2026-12-11): owner order: Garhwali (`gbm`, tracker #1188) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-AWA](Deck-Work-Queue-AWA.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `gbm`, Devanagari. No change |
| Before | decks-live: phrasebook, first words, English layers, `gbm-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Garhwali lemmas: 54 members; wikitext of all 54 read on 2026-12-11 |
| Engine | None |

Decisions made by the builder:

- **Reading** is a letter-for-letter ISO 15919 reading from `tools/transcribe.py hi`, flagged in every card note and in `docs/review-queue/gbm.md`. Only कज्यांण uses Wiktionary's own transliteration.
- **IPA** only on the 11 cards whose entry gives a phonemic IPA (किताब, गाड़ि, चल, चलौ, छुट, जा, तु, तुम, पान, बाच, सक); थान has only a narrow transcription, which is not copied.
- **Left out:** words the older first-words cards already teach (मि, तू, वु, हम, बुबा, पाणी, खाणु, कख) the alternative form गर्रु, and the three multi-word कथुगा entries (the format needs a gloss per word and Wiktionary gives none; ids `gbm-0180` to `gbm-0182` stay unused).
- **No examples, no `bases`, no gender field, no grammar:** Wiktionary's example sentences use words these units do not teach, and nothing was composed.

## 2. Built

| Unit | Cards |
|---|---|
| pronouns | 5 |
| family | 2 |
| body | 8 |
| things | 6 |
| nature | 4 |
| everyday-verbs | 7 |
| describing | 2 |
| time | 3 |
| location | 3 |
| numbers-1-20 | 2 |

42 cards (`gbm-0140` to `gbm-0184`; `gbm-0180` to `gbm-0182` unused).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2014 | decks-live | 10 word units, the path, `docs/review-queue/gbm.md` |

Left for the owner: a Garhwali speaker's review of `docs/review-queue/gbm.md`. Branch to delete after merge: `decks/gbm-a1-wave1`.

Lesson: the validator needs a reading in parentheses beside every Devanagari word in a card note; the MediaWiki API answered 429 from the first request; the plain category page and `index.php?action=raw` worked at 4 s gaps (about 4 minutes for 54 pages). Wiktionary has too few Garhwali entries to fill the A1 plan: it supplies 42 of the roughly 300 words the path plans.
