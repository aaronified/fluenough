# Deck work queue: Imperial Aramaic A1 plan

Status (2026-12-12): owner order: Imperial Aramaic (`arc`) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Ancient-language rule (owner, 2026-11-27): A1 plus scripts only, no genre decks, no A2 or B1. Shape follows [Deck-Work-Queue-HE](Deck-Work-Queue-HE.md): one deck PR to decks-live, no engine. Deck PR: #2044 (`decks/arc-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `arc`, Hebrew script, right to left (the cores carry `rtl: true`). No change |
| Before | decks-live: `arc-phrasebook` (18 cards), `arc-first-words` (30 cards, unpointed), English layers, `arc-path.yaml` of 134 units with unit 1 built, a Wiktionary dictionary pack (1,874 entries) |
| Source | The kaikki.org Wiktionary dump of 2026-12-05 (2,396 entries, read whole): lemmas, pointed spelling, romanisation, gender, plural |
| Engine | None for `arc` in `tools/`. The reading is Wiktionary's own romanisation |

Decisions made by the builder:

- **Which words:** about 380 words named by hand for each planned A1 unit up to the A1 mark (`arc-animals`), each checked to be a Wiktionary lemma with a romanisation and a usable sense; 316 kept.
- **Dropped:** names, forms-of, entries with no romanisation (about 1,360 of the 2,396), odd romanisation styles (`sh`, `kh`, apostrophe inside a word), hyphenated and multi-word entries, Imperial-Aramaic-block headwords (the course writes the square Hebrew letters), and words sharing an unpointed spelling with a card already built.
- **Spelling:** the card target is the unpointed page name, as the older cards and the papyri have it; the pointed spelling is in the note where the entry gives one.
- **Readings:** Wiktionary's own transliteration, with ʕ ˁ unified to ʿ, ħ to ḥ and ʔ ˀ and a final apostrophe to ʾ. The transliteration reflects pointed (Targumic) Aramaic, not Imperial pronunciation.
- **IPA:** none. Wiktionary's Aramaic IPA is sparse and mixes traditions.
- **Notes:** gender and the plural (with its romanisation) only where a Wiktionary entry gives the form with a romanisation; a stem-change line where the plural is not built on the singular.
- **Glosses:** one hand-chosen Wiktionary sense per word, every part occurring in the entry's glosses.
- **Dropped after review:** entries that duplicate a first-words card (mother, father, son, daughter), near-duplicate glosses (door, garden, stone, but, because, then) and entries Wiktionary tags only Jewish-Babylonian, Jewish-Literary or Syriac.
- **Not built:** directions (only one usable word), quantities is thin (2), examples, script and grammar units, units after the A1 mark.

## 2. Built

316 cards (`arc-0031` to `arc-0346`) in 21 word decks: questions 4, pronouns 9, family 12, numbers 6 to 20 15, bigger numbers 17, about me 4, everyday verbs 22, adverbs 21, quantities 2, describing 26, time 11, location 2, work 12, more verbs 37, food 25, body 21, places 17, things 21, home 8, clothes 3, animals 27.

Where the source ran out against the plan (390 estimated, 316 built): directions 0 of 8, quantities 2 of 19, location 2 of 9, clothes 3 of 17, home 8 of 12; the dump lacks words for left, right, above, below, sister, month, and most clothing and household items.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2044 | decks-live | 21 word decks and English layers, the path, `docs/review-queue/arc.md` |

Left for the owner: an Aramaicist's review of `docs/review-queue/arc.md` (whether each word is Imperial and not only Targumic or Talmudic, the glosses, A1 level); a script deck. Branch to delete after merge: `decks/arc-a1-wave1`.

Lesson: only about 40% of the Aramaic entries carry a romanisation, and the dump's head forms are sometimes another word's (a plural or a variant), so a pointed spelling is trusted only when it matches the page name once the vowel marks are stripped.

## A1 completion pass (2026-12-25)

- `arc-directions` stays planned: Wiktionary gives no romanisation for east, west or south.
- The present-tense table keeps two verbs (ktb, qtl) from Wiktionary's later-Aramaic tables; the other verbs' forms were later Eastern ones.
