# Deck work queue: Archaic Greek A1 plan

Status (2026-12-12): owner order: Archaic Greek (`qgh`, tracker #1211) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). An ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Deck PR: #2050 (`decks/qgh-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `qgh`, script `greek`. No change |
| Font | The Greek script is covered by the app's fonts; no gap found |
| Before | decks-live: `qgh-phrasebook` and `qgh-first-words` (`qgh-0001` to `qgh-0025`), their English layers, `qgh-path.yaml` of 60 units |
| Source | The kaikki.org Wiktionary Ancient Greek dump (409 MB, fetched 2026-12-12, 69,171 entries) |
| Engine | None for `qgh` in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** Wiktionary has no separate Archaic Greek lemma set. In the dump the Epic tag on a common word such as hippos is a dialect-attestation list (Attic, Doric, Epic, Ionic, Koine), not an Archaic-only label, so those words stay in the Classical Greek course. Taken: entries whose every sense is tagged Epic and none of Attic, Ionic, Koine, Doric, Aeolic, rare, obsolete, alternative-form or form-of (461 candidates, many of them one verb's inflected forms), minus words already in `grc` or `qgh`, minus inflected forms, names, vulgar, rare and uncertain entries. 103 everyday-sense words were hand-picked. Not a graded A1 list.
- **Reading:** a transliteration written by the scheme of `qgh-first-words` (th ph ch ps x, ē ō, y, h for rough breathing, no accents).
- **IPA:** none. Wiktionary's pronunciation for these entries is Classical Attic (5th century BC), not Epic, so none was copied or derived.
- **Gloss:** a sense Wiktionary gives, trimmed to the everyday sense.
- **Dropped:** inflected forms, epithets whose gloss is only a definition (aegis-bearing and similar), reconstructed or uncertain entries, entries whose gloss Wiktionary leaves as a template or synonym, words with a second entry of another part of speech that would confuse a beginner (λίς, ἤϊα).
- **Examples, phrasebook, scripts:** none new. The validator wants a base word for every word of an example and nothing was composed; the Greek letters are taught in the Classical Greek course.
- **Not built:** every other unit of the path, the sound and grammar units, everything after the A1 mark.

## 2. Built

103 cards (`qgh-0026` to `qgh-0128`) in 11 word decks: family 4, food 4, nature 8, war 10, people 7, things 3, everyday verbs 12, more verbs 15, describing 20, adverbs 14, location 6. Every word unit is far under its planned size because only a small part of Wiktionary's Epic-only entries is both everyday and a clean lemma.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2050 | decks-live | 11 word decks and English layers, the path, `docs/review-queue/qgh.md` |

Left for the owner: a Homeric Greek specialist's review of `docs/review-queue/qgh.md`. Branch to delete after merge: `decks/qgh-a1-wave1`.
