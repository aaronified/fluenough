# Deck work queue: Sumerian A1 plan

Status (2026-12-12): owner order: Sumerian (`sux`, tracker #1203) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Sumerian is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-ENM](Deck-Work-Queue-ENM.md): one deck PR to decks-live, no engine. Deck PR: #2047 (`decks/sux-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `sux`, script `cuneiform`, own name written in cuneiform. No change |
| Font | `decks/fonts/cuneiform/NotoSansCuneiform.ttf` is bundled, so the cuneiform targets draw; no gap here |
| Before | decks-live: `sux-first-words` (34 cards, `sux-0001` to `sux-0034`), its English layer, `sux-path.yaml` of 78 units with unit 1 built. No phrasebook (`sux` is in `PHRASEBOOK_PENDING`), no script decks |
| Source | The kaikki.org Wiktionary Sumerian dump (2.3 MB, fetched 2026-12-12, 2,503 entries): senses, transliteration head lines, Wiktionary's phonemic transcription (`ts`), other entries written with the same sign, compound etymologies. The `dictionaries/sux` pack has no IPA, so it was not used |
| Engine | None for Sumerian in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the survey's estimate (+412) came from a category page with no ranking. The whole dump was read once (1,002 lemmas left after dropping alternative forms, rare forms and "a kind of" entries) and each planned A1 unit got a hand-picked list of everyday concepts matched to entries, taking Wiktionary's own senses. Proper-noun entries (gods, cities, lands, rulers, temples) went into gods and names. This is not a graded A1 list.
- **Target and reading:** the target is the sign or signs of the entry; the reading is the transliteration Wiktionary gives (the first lowercase value where it lists several, `g̃` written `ĝ` as in the existing first words, determinatives kept as small raised letters). One sign writes many words, so cards share a sign and differ in reading, which the notes say ("The same sign also writes ..." lists the other Wiktionary entries of the sign).
- **IPA:** Wiktionary's phonemic transcription of the entry (its `ts` field), with š as ʃ, ĝ as ŋ, ḫ as x and y as j, hyphens removed; 165 of 264 cards have one, the rest have none because Wiktionary gives none. No IPA was derived.
- **Gloss:** a sense Wiktionary gives for the entry, in its order; four cards take a later sense and are in `docs/review-queue/sux.md`.
- **Dropped:** alternative-form, rare-form and "a kind of" entries; inflected forms and verb stem forms (perfective of du, and similar); vulgar entries; determinative-bearing entries whose transliteration cannot be written plainly (for example the Euphrates and Tigris, the cedar, the bow); entries with a second card on the same sign and reading (the second dingir, the suffixes zu and me, bi "its", še "that", the year word mu); a second Wiktionary entry for the same word (šita and šud₃ prayer, saĝ-du head).
- **Examples and phrasebook:** none. The validator wants a base word for every word of an example, and Wiktionary has no royal-dedication formulae as phrases; composing them is not allowed.
- **Scripts:** not built. Wiktionary's cuneiform sign entries are Translingual, not in the Sumerian dump, so no sign values were sourceable; recorded as a gap, nothing invented.
- **Not built:** the transliteration unit, the sign units (`sux-signs-1` to `-8`), the grammar units, and everything after the A1 mark (A2 and B1 are outside the owner ceiling for an ancient language). The sentence units of the A1 themes were left out for the example reason.

## 2. Built

264 cards (`sux-0035` to `sux-0298`) in 14 word decks: gods 18, kingship 23, family 16, numbers 6 (six to ten, twenty; one to five are in the first words), everyday verbs 42, describing 25, places 24, things 24, time 8, body 26, pronouns 7, building 10, offerings 15, names 20.

Where the source ran out against the plan: every unit is under its planned size (kingship 23 of 40, family 16 of 30, numbers 6 of 20, time 8 of 25, pronouns 7 of 10, names 20 of 30), because Sumerian's Wiktionary coverage is thin and many entries are rare, an alternative form or a verb stem. Planned words whose only dump entries are determinative-bearing or alternative forms are missing.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2047 | decks-live | 14 word decks and English layers, the path, `docs/review-queue/sux.md` |

Left for the owner: an Assyriologist's review of `docs/review-queue/sux.md` (especially the reading chosen where Wiktionary lists several values, the glosses where a later sense was taken, and Wiktionary's phonemic transcription, which is a reconstruction). Branch to delete after merge: `decks/sux-a1-wave1`.
