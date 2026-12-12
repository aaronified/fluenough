# Deck work queue: Koine Greek A1 plan

Status (2026-12-12): owner order: Koine Greek (`qgk`) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). An ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Deck PR: #2053 (`decks/qgk-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `qgk`, script `greek`. No change |
| Font | The Greek script is covered by the app's fonts; no gap found |
| Before | decks-live: `qgk-phrasebook` and `qgk-first-words` (`qgk-0001` to `qgk-0025`), their English layers, `qgk-path.yaml` of 64 units |
| Source | The kaikki.org Wiktionary Ancient Greek dump (409 MB, fetched 2026-12-12, 69,171 entries) |
| Engine | None for `qgk` in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** Wiktionary has no separate Koine lemma set. In the dump 957 entries carry a Koine tag, but on common words (anthropos, theos) it is one item in a dialect-attestation list, so those stay in the Classical Greek course. Taken: entries whose every sense is tagged Koine (819) and none of Attic, Ionic, Epic, Doric, Aeolic, Medieval, rare, obsolete, vulgar or poetic; minus names (99), inflected forms, multi-word entries, jargon-only and vulgar entries, and words already in `grc`, `qgh` or `qgk` (exact and accent-stripped). 84 words were hand-picked from the clean remainder (about 170 lemmas, many technical or Medieval). Not a graded A1 list.
- **Shortfall:** the target was about 100; 84 is what the clean pool gave. Recorded, not padded.
- **Reading:** a transliteration by the scheme of `qgk-first-words` (th ph ch ps x, ē ō, y, h for rough breathing, rh, ng for gamma before a velar, no accents).
- **IPA:** none. Wiktionary's pronunciation for these entries is Classical Attic, not Koine.
- **Gloss:** a sense Wiktionary gives, trimmed to the everyday sense.
- **Examples, phrasebook, scripts:** none new; nothing was composed, and the Greek letters are taught in the Classical Greek course.
- **Not built:** every other unit of the path, the sound and grammar units, everything after A1.

## 2. Built

84 cards (`qgk-0026` to `qgk-0109`) in 12 word decks: family 3, food 5, home 7, things 6, places 9, nature and animals 4, people and roles 7, divine words 6, everyday verbs 8, more verbs 3, describing 15, abstract words 11.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2053 | decks-live | 12 word decks and English layers, the path, `docs/review-queue/qgk.md` |

Left for the owner: a Koine specialist's review of `docs/review-queue/qgk.md`. Branch to delete after merge: `decks/qgk-a1-wave1`.
