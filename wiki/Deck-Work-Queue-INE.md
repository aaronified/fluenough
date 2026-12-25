# Deck work queue: Proto-Indo-European A1 plan

Status (2026-12-12): owner order: Proto-Indo-European (`ine`) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Ancient-language rule (owner, 2026-11-27): A1 plus scripts only, no genre decks, no A2 or B1. Shape follows [Deck-Work-Queue-ARC](Deck-Work-Queue-ARC.md): one deck PR to decks-live, no engine. Deck PR: #2046 (`decks/ine-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ine`, Latin script (the scholarly notation), no engine, no font entry. No change |
| Before | decks-live: `ine-first-words` (30 cards, with a broad IPA the first-words build wrote) and its English layer, `ine-path.yaml` (77 units, unit 1 built), a Wiktionary dictionary pack (1,675 entries) |
| Source | The dictionary pack's entries (kaikki.org Wiktionary dump of 2026-10-30, `Reconstruction:Proto-Indo-European/` namespace): headword, part of speech, gender, senses, etymology line. The live Wiktionary API was not used (429s) |
| Engine | None for `ine`. The reading is the reconstruction itself, as in `ine-first-words` |

Decisions made by the builder:

- **Which words:** about 330 headwords named by hand for each planned A1 unit up to the A1 mark (`ine-food`), each checked to be a lemma with an everyday sense; 278 kept. Every gloss is a shortened Wiktionary sense, checked by script to use only words found in the entry's own glosses.
- **Dropped:** roots (784 hyphenated entries, bound morphemes that duplicate the verb and noun cards), entries written with parentheses, `⁽ʷ⁾` or a space (the validator cannot split them), forms-of, adjective participles (given, seen, split), words whose sense duplicates a card already built (father, mother, water, fire, house, I, you, we, one to five), and near-duplicate senses (old, hill, honey, fish, tooth, head, god), keeping one.
- **Carding:** the asterisk and Wiktionary's own notation (laryngeal subscripts h₁ h₂ h₃ and H, palatovelars ḱ ǵ, syllabic resonants, the acute accent, macrons) are kept as the page name gives them, in NFC. Gender (m, f, n) is the `gender` field where Wiktionary gives one; where it gives mf, fn or mfn the card has no gender and the note says so.
- **Verbs:** Wiktionary files a verb under its third person singular (present, aorist or perfect-type form), not the root. The card is that form and the note says which; the English gloss drops the aspect wording (to be carrying becomes to carry).
- **IPA:** none. The path plan rejects an IPA for PIE (the values of the laryngeals and the aspirates are hypotheses), and the older first-words IPA is left as it was.
- **Notes:** on every card, "Reconstructed form ... not checked by a specialist", the source page, Wiktionary's own gloss list, the gender or aspect line, and Wiktionary's etymology line where it is short and in Latin script.
- **Daughter-language reflexes:** none. The pack carries no descendants, so none are given rather than composed.
- **Not built:** sentences (a reconstructed sentence is not attested), the notation units (asterisk, laryngeals, dorsals), grammar units, units after the A1 mark, genre decks.

## 2. Built

278 cards (`ine-0031` to `ine-0308`) in 13 word decks: pronouns 11, family 18, body 30, numbers (6 to 10, twenty, twice, three times, first, third to eighth) 15, animals 29, everyday verbs 38, describing 35, nature 29, time 11, things 25, gods 8, home 11, food 18.

Where the source ran out against the plan (385 estimated, 278 built): family 18 of 35, pronouns 11 of 15, numbers 15 of 15 (ordinals taken from the later big-numbers unit), time 11 of 20 (summer and week have no word beyond a root or nothing; month is only `*mḗh₁n̥s`, glossed moon, month), gods 8 of 25 (the namespace has deity words but few epithets), home 11 of 30 (roof, bread and milk exist only as roots, which were dropped; wall and table have no entry), food 18 of 30 (bread, milk and cheese have no non-root word; fruit only as roots). Many everyday concepts are not reconstructible for the whole family and have no entry.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2046 | decks-live | 13 word decks and English layers, the path, `docs/review-queue/ine.md` |

Left for the owner: an Indo-Europeanist's review of `docs/review-queue/ine.md` (whether each reconstruction is secure enough for A1, the notation against Fortson, the glosses); the notation units; a font check on a device for the subscript three and the acute-on-resonant forms (`ŕ̥ ĺ̥ ḿ̥`), which could not be checked here (CI only, no device). Branch to delete after merge: `decks/ine-a1-wave1`.

Lesson: the kaikki Reconstruction extract has 784 roots against 891 lexical entries, so a thin A1 is mostly nouns, adjectives and third-person verb lemmas; verb cards are lemma forms, not roots, which the notes must say.

## A1 completion pass (2026-12-25)

- Sentences unit left planned: PIE sentences are modern compositions with no course cards as bases.
