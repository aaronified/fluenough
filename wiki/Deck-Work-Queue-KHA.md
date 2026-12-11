# Deck work queue: Khasi A1 plan

Status (2026-12-11): owner order: Khasi (`kha`, tracker #1190) to A1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-GBM](Deck-Work-Queue-GBM.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `kha`, Latin script, Austroasiatic. No change |
| Before | decks-live: phrasebook, first words (29 cards), English layers, `kha-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Khasi lemmas: 212 members; wikitext of all 212 read on 2026-12-11 |
| Engine | None, and the Hindi transcription tables are not used for Khasi |

Decisions made by the builder:

- **No readings:** Khasi is written in the Latin script and Wiktionary gives no transliteration, so no `reading` field.
- **IPA** only on cards whose entry gives a broad /IPA/ (the first one listed); entries whose IPA has combining marks were left without.
- **Left out:** religious and rare words (blei, Kotbah, balang), bamboo species, prefixes (jing-, pyn-), entries without a gloss (khatduh, pyniap), words the first words already teach, and the numbers (nothing new to add).
- **No examples, no `bases`, no gender field, no grammar:** Wiktionary's example sentences use words these units do not teach, and nothing was composed. Wiktionary's gender label is quoted in each noun note.
- **Linking words** bad, hynrei, jong and ïa were built as a unit, but CI rejected the new theme `linking-words` (not in `decks/themes.yaml`), so the unit was dropped; add a theme to place them.

## 2. Built

| Unit | Cards |
|---|---|
| questions | 3 |
| pronouns | 2 |
| family | 5 |
| body | 10 |
| animals | 11 |
| nature | 15 |
| food | 5 |
| things | 12 |
| time | 3 |
| describing | 16 |
| everyday-verbs | 20 |

102 cards (`kha-0140` to `kha-0241`).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2016 | decks-live | 11 word units, the path, `docs/review-queue/kha.md` |

Left for the owner: a Khasi speaker's review of `docs/review-queue/kha.md`. Branch to delete after merge: `decks/kha-a1-wave1`.

Lesson: the MediaWiki API was not needed; the category page (two pages of 200) plus `index.php?action=raw` at 4 s gaps fetched all 212 entries in about 14 minutes.
