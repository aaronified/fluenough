# Deck work queue: Ashokan Prakrit A1 plan

Status (2026-12-12): owner order: Ashokan Prakrit (`qap`, tracker #1215) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Owner decision: the headword is in Devanagari where Wiktionary gives it, and only scripts Wiktionary itself gives are used. **Not built: Wiktionary has no Ashokan Prakrit lemmas, so no PR was opened.** Ancient-language rule (2026-11-27): A1 plus scripts only.

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `qap`, scripts devanagari and brahmi, no `tts`; the path generator note says Devanagari stands in until a Brahmi font is added |
| Before | decks-live: `qap-first-words`, `qap-phrasebook`, English layers, `qap-path.yaml` of 61 units with unit 1 built |
| Source read | kaikki.org Wiktionary "Prakrit" dump (`pra`, 16.6 MB, fetched 2026-12-12): 2,725 rows (1,437 nouns, 530 adjectives, 464 verbs, 126 names, 82 numerals, 44 adverbs, 25 pronouns). The Wiktionary API answered 429; category pages were not needed |
| Wiktionary Ashokan lemmas | None. Wiktionary has one language code for Prakrit (`pra`), and its lemma entries are the literary Prakrits: head lines say "attested in Māhārāṣṭrī, Śaurasenī" and the declension template is `pra-mah-decl-noun` (Māhārāṣṭrī). "Ashokan Prakrit" appears only inside etymology text |
| Scripts Wiktionary gives | 2,060 of the 2,725 headwords are Brahmi; 633 are Devanagari, of which 604 say "Devanagari script form of <Brahmi lemma>" and carry the sense only through the Brahmi lemma; Kannada and Gujarati forms sit in head lines |

## 2. Why nothing was built

- **Mislabelling.** Building the 2,725 `pra` rows as "Ashokan Prakrit" would teach Māhārāṣṭrī and Śaurasenī forms (puttō, hōi, with their medial-consonant loss) under the name of the language of Ashoka's edicts (eastern, Māgadhī-like: puta, hoti). These are different stages and dialects. Pali (PLI) had the same data shape but is a real Wiktionary language; here the language is not.
- **Ashokan forms exist only as etymology mentions.** 120 distinct Brahmi forms are named "Ashokan Prakrit" in etymology lines (aphe, eka, puta, hakaṃ, mata, asti, eti, bhavati, hoti, katavya, loka, ahaṃ and others). They have no entry of their own, so no sense of their own; the only gloss in reach belongs to the later Prakrit descendant they are listed under, and Wiktionary gives them in Brahmi only, never in Devanagari. Taking them would mean giving a descendant's gloss to an ancestor and, under the owner's rule, a Devanagari spelling Wiktionary does not give. That is under the aimed 60 clean words even before those two problems, once the pronouns, verbs and inflected forms are dropped, and the decision is the owner's, not the builder's.
- **No Ashokan-specific Devanagari.** Wiktionary lists the Devanagari form for the literary Prakrit only.
- **Brahmi has no font in the app.** `script_of.dart` recognises Brahmi, but there is no Brahmi font among the app's fonts, so a Brahmi headword would not draw. Gap recorded; no workaround invented.
- **Grammar.** Nothing claimed: Pāṇini's Aṣṭādhyāyī describes Sanskrit, not Prakrit, and no Prakrit grammar was composed.

## 3. Options for the owner

| Option | What it gives | Main downside |
|---|---|---|
| A. Leave `qap` at its first words and phrasebook | Nothing false | Language stays at 10 + 15 cards |
| B. Build the Wiktionary Prakrit (`pra`) under its own language entry (a new code, not `qap`), Devanagari headword with the Brahmi lemma in the note, about 600 words | Fully sourced, honestly named | A new language entry, path and plan; Māhārāṣṭrī is not Ashokan |
| C. Build Brahmi headwords after a Brahmi font is added | 2,000 plus sourced words | Needs the font first; the Ashokan label problem stays |
| D. Build the 120 Ashokan etymology forms | Truly Ashokan forms | No glosses of their own and Brahmi only; thin and needs the font |

Branch: none pushed. Nothing to delete.
