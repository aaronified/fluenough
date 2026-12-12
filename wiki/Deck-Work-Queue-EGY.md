# Deck work queue: Egyptian A1 plan

Status (2026-12-12): owner order: Egyptian (`egy`, tracker #1204) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Owner decision on the headword script: hieroglyphs as Wiktionary lists them, with the Latin transliteration Wiktionary gives as the reading. Egyptian is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-SUX](Deck-Work-Queue-SUX.md): one deck PR to decks-live, no engine. Deck PR: #2056 (`decks/egy-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `egy`, script `egyptian_hieroglyphs`. No change |
| Font | `decks/fonts/egyptian_hieroglyphs/NotoSansEgyptianHieroglyphs.ttf` is bundled, `tools/deck_index.py` maps the script to it, the app's script check and font sample know it. No gap |
| Before | decks-live: `egy-first-words` (34 cards, `egy-0001` to `egy-0034`), its English layer, `egy-path.yaml` of 81 units with unit 1 built |
| Source | The kaikki.org Wiktionary Egyptian dump (17.6 MB, fetched 2026-12-12, 5,459 entries) |
| Engine | None for Egyptian in `tools/`; no `phonetic` written |

How a target is made (nothing composed): the dump stores each entry's headword as a code (Gardiner codes and Manuel de Codage sign names, such as `pr:Z1`). It is converted to Unicode with the table of the WikiHiero extension (`data/tables.php`, the table Wiktionary renders `<hiero>` with) and, for signs it omits (the Z strokes), the Unicode character names `EGYPTIAN HIEROGLYPH <code>`. A colon (stacked signs) becomes a plain row, as in the first words. 4,264 of 5,459 entries convert; the rest use markers or names the table does not hold (scaling such as `ss`, spaces, `&` ligatures, empty slots) and were left out, as were all entries whose code names a sign by an unlisted spelling.

Decisions made by the builder:

- **Which words:** each planned A1 unit got a hand-picked list of everyday concepts matched to Wiktionary's Egyptian entries (word, part of speech and the opening of the first sense). Not a graded A1 list.
- **Reading:** Wiktionary's transliteration (the entry title). A target or reading already used by a first-words card is skipped (so Horus `ḥr`, the town word `nwt`, and `ḫꜣ` young are left out).
- **IPA:** Wiktionary's Middle Egyptian reconstruction where the entry has one and it is plain IPA (75 of 149); entries with optional sounds in brackets or a placeholder vowel get none.
- **Gloss:** a sense Wiktionary gives for the entry; the later-sense cases are in `docs/review-queue/egy.md`.
- **Adjectives:** Wiktionary lists the participle of a stative verb as a form of the verb, so describing words are the verbs ("to be small").
- **Dropped:** alternative forms, inflected-form-only and participle entries, rare and name-only entries, suffix pronouns (dot entries), entries with a unit-less hyphenated name whose parts are not cards, homographs of a card already made.
- **Examples and phrasebook:** none. The validator wants a base word for every word of an example, and Wiktionary has no offering formula as a phrase; composing is not allowed.
- **Scripts:** not built. Wiktionary's sign entries are Translingual, not in the Egyptian dump, so no sign values were sourceable; recorded as a gap.
- **Not built:** transliteration, sign and grammar units, the phrasebook, and everything after the A1 mark.

## 2. Built

149 cards (`egy-0035` to `egy-0183`) in 11 word decks: gods 14, kingship 15 (theme `government`), family 10, numbers 7 (six to ten, twenty, one hundred), everyday verbs 26, describing 12, places 16, things 18, time 9, body 12, pronouns 10.

Where the source ran out against the plan: every unit is under its planned size, because many headwords use sign names the table does not hold or are participles, alternative forms or rare. Missing from the plan: Isis, Amun, Thoth, Hathor, Nephthys, Khnum, Memphis (codes that did not convert or hyphenated names), the sꜣ-rꜥ and nb tꜣwj titles, sꜣ son, sꜣt as such, jmj-rꜣ, ḥtp-dj-nswt.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2056 | decks-live | 11 word decks and English layers, the path, `docs/review-queue/egy.md` |

Left for the owner: an Egyptologist's review of `docs/review-queue/egy.md` (the sign conversion, glosses where a later sense was taken, Wiktionary's reconstruction). Branch to delete after merge: `decks/egy-a1-wave1`.
