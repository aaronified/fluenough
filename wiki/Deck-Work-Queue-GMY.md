# Deck work queue: Mycenaean Greek A1 plan

Status (2026-12-12): owner order: Mycenaean Greek (`gmy`, tracker #1202) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Mycenaean Greek is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-SUX](Deck-Work-Queue-SUX.md): one deck PR to decks-live, no engine. Deck PR: #2048 (`decks/gmy-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `gmy`, script `linear_b`. No change |
| Font | `decks/fonts/linear_b/NotoSansLinearB.ttf` is bundled, so the Linear B targets draw; no gap here |
| Before | decks-live: `gmy-first-words` (33 cards, `gmy-0001` to `gmy-0033`), its English layer, `gmy-path.yaml` of 73 units with unit 1 built. No phrasebook, no script decks |
| Source | The kaikki.org Wiktionary Mycenaean Greek dump (775 KB, fetched 2026-12-12, 568 rows): words, and Wiktionary's sign entries (89 syllabograms, 17 characters, 48 numerals), which also carry the Linear B script |
| Engine | None for `gmy` in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the survey's estimate (+231) came from a category page with no ranking. The dump was read once and, for each planned A1 theme, everyday words were hand-picked with Wiktionary's own sense. This is not a graded A1 list.
- **Target and reading:** the target is the word's Linear B spelling; the reading is the transliteration Wiktionary gives (pa-te style).
- **IPA:** Wiktionary's normalised Greek form (the `/…/` of its head line), simplified: accents dropped, long vowels marked with ː, ɡ written g; 53 of 95 words have one. Forms with parentheses, a tie bar, a combining mark or a stray ʰ (koriʰadna) get none. No IPA was derived.
- **Gloss:** a sense Wiktionary gives for the entry. Where the entry is a form, the note says so (wi-de, an aorist, glossed "he or she saw"; pe-re, "to bring" with form pʰérei).
- **Dropped:** inflected forms and plurals (nominative plurals, datives, instrumentals), reconstructed forms (`*a-to` bread, `*di-do-e` to give), rare or uncertain entries ("the meaning of this term is uncertain"), place and person names that are also common nouns (re-wo as a name), a second entry for the same spelling and reading (ke-se-nu-wo adjective, te-i-ja adjective), logograms already covered as words.
- **Scripts:** built. Syllabary: 71 signs with a value Wiktionary states; numerals: units, tens, hundreds, thousands and ten thousand (37); logograms: 52 with a gloss Wiktionary gives and a Latin label. The syllabary and logogram units that the path split (3 and 2) were folded into one deck each.
- **Examples and phrasebook:** none. The validator wants a base word for every word of an example, and Wiktionary has no tablet formulae as phrases; composing them is not allowed.
- **Skipped for collision:** the sign values qe and dwo are already first-word cards with the same sign and reading, so the syllabary does not repeat them.
- **Not built:** weights-and-measures signs (Wiktionary gives only approximate values), the palace, quantities and time units, the sound and grammar units, and everything after the A1 mark.

## 2. Built

255 cards (`gmy-0034` to `gmy-0288`): words 95 (family 6, work 7, animals 7, food 14, nature 6, clothes 6, things 12, describing 11, everyday verbs 6, location 3, gods 8, names 9) and script cards 160 (syllabograms 71, numerals 37, logograms 52).

Where the source ran out against the plan: every word unit is under its planned size (work 7 of 40, gods 8 of 25, location 3 of 10, names 9 of 40), because the Mycenaean Wiktionary is small (568 rows) and most entries are forms, names, rare words or uncertain.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2048 | decks-live | 12 word decks, 3 script decks and English layers, the path (alphabet list), `docs/review-queue/gmy.md` |

Left for the owner: a Linear B specialist's review of `docs/review-queue/gmy.md` (the glosses, the form-versus-lemma cards, the sign values and Wiktionary's reconstructed IPA). Branch to delete after merge: `decks/gmy-a1-wave1`.

## A1 completion pass (2026-12-25)

- Numbers unit left planned: the Wiktionary extract has only dwo and mo-wo as number words.
- Places unit has 9 of 30: no further usable Wiktionary place-name entries.
