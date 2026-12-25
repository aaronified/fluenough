# Deck work queue: Pali A1 plan

Status (2026-12-12): owner order: Pali (`pli`, tracker #1213) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Owner decision: the headword is in Devanagari (Wiktionary lists Pali in Devanagari among many scripts), with a Latin (IAST) reading. Pali is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-ANG](Deck-Work-Queue-ANG.md): one deck PR to decks-live, no engine. Deck PR: #2051 (`decks/pli-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `pli`, script `devanagari`, no `tts`. No change |
| Font | Devanagari already draws (the first-words deck uses it); no gap |
| Before | decks-live: `pli-first-words` (10 cards), `pli-phrasebook` (15 cards), English layers, `pli-path.yaml` of 61 units with unit 1 built. No script decks |
| Source | The kaikki.org Wiktionary Pali dump (36.8 MB, fetched 2026-12-12, 10,706 rows): 5,869 nouns, 2,625 adjectives, 1,079 verbs; about 4,800 rows are Latin (IAST), 1,473 Devanagari, the rest Thai, Khmer, Sinhala, Burmese and others |
| Engine | None for Pali in `tools/`; no `phonetic` written |

How the data is shaped: nearly every Devanagari row (1,410 of 1,473) reads "Devanagari script form of <IAST lemma>", and carries no sense of its own. The sense, head line, gender and declension or conjugation live on the Latin lemma. So a card is: target = the Devanagari page, reading = the IAST lemma it points to, gloss and note = the Latin lemma's entry. 1,222 of the 1,410 point to a lemma that exists in the dump.

Decisions made by the builder:

- **Which words:** a hand-named list per planned A1 unit, picked from the roughly 780 lemma-level Devanagari pages (many are grammar-text vocabulary: letter names, case names, roots) and kept only where the Latin lemma has the same part of speech and a usable sense. This is not a graded A1 list.
- **No transliteration into Devanagari:** common words whose Wiktionary page exists only in Latin (kadā when, kati how many, kasmā why, bhikkhu monk, manussa human, itthī, sata hundred, sahassa thousand, ekādasa eleven, terasa thirteen, vīsati twenty, tiṃsati thirty, mātar, pitar, bhātar and others) are left out rather than converted by rule. A rule-based Devanagari spelling would be derived, not sourced; the owner may lift this.
- **Reading:** the Wiktionary IAST lemma, with niggahīta ṃ written ṁ, as the existing first words and phrasebook write it.
- **IPA:** none. Wiktionary has an IPA line for only 3 of the 1,222 lemmas; none was derived.
- **Gloss:** a sense Wiktionary gives for the Latin lemma (parentheses removed, cut at a semicolon, about 30 characters). The cases where the taught sense is not Wiktionary's first are listed in `docs/review-queue/pli.md`.
- **Head lines and forms (owner: say when a word changes its stem):** every note carries Wiktionary's head line; nouns also the nominative singular (putta, nominative putto), adjectives the three genders' nominative singular, verbs the first person singular present and the root.
- **Dropped:** inflected-form entries, names, grammar-term and letter entries, near-synonyms (thī beside vanitā, janikā beside ammā, jala beside udaka, para beside añña, sukhin beside sukha), words whose reading collides with an existing card (sādhu), the first two numerals (eka, dvi: the first words already teach eko and dve), sense-first-definition entries, and a few rare verbs (yojeti, āpajjati, gūhati, nudati, rujati).
- **Sanskrit grammar:** none claimed. Pāṇini's Aṣṭādhyāyī describes Sanskrit, not Pali, so no card cites it and no Pali grammar was invented.
- **Examples:** none. The validator wants a base word for every word of an example, and composing sentences is not allowed.

## 2. Built

281 cards (`pli-0026` to `pli-0307`, `pli-0147` dropped in review) in 19 word decks: pronouns 22, family 12, numbers 1 20 13, everyday verbs 19, adverbs 18, quantities 9, describing 28, time 11, location 6, more verbs 14, work 12, food 17, directions 4, body 19, places 17, things 25, home 6, clothes 3, animals 26.

Where the source ran out against the plan: every unit is under or near its planned size except describing, things, animals and adverbs; the short ones are directions (4 of 8), clothes (3 of 17), home (6 of 12), location (6 of 9), family (12 of 16), because those words have no Devanagari page.

## 3. Not built, and why

| Unit | Reason |
|---|---|
| questions, about-me, numbers-big | the question words (kadā, kati, kasmā, kattha, kathaṃ) and the tens, sata and sahassa have no Devanagari page; ka "who, what" sits in the pronouns deck |
| script units (letters, conjuncts) | Wiktionary has no Devanagari Pali letter entries; its Pali letter entries are for Thai, Khmer, Mon and Chakma, which the app has no Pali font or path for. A Devanagari letters deck would be composed, not sourced |
| grammar units, sound differences, weather, calendar and the rest | outside the A1 mark for an ancient language, or grammar decks (tables), which need an owner-approved source |
| Buddhist vocabulary (dhamma, saṅgha, buddha, nibbāna, bodhi, kamma as doctrine) | the shared `dharma` theme is a genre deck, which the ancient-language rule leaves out; the words are on Wiktionary with Devanagari pages and can follow if the owner allows |

## 4. Final state

| PR | Base | What |
|---|---|---|
| #2051 | decks-live | 19 word decks and English layers, the path, `docs/review-queue/pli.md` |

Left for the owner: a Pali specialist's review of `docs/review-queue/pli.md`; the decision whether Devanagari spellings may be derived by rule for the common words Wiktionary lists only in IAST. Branch to delete after merge: `decks/pli-a1-wave1`.

## A1 completion pass (2026-12-25)

- Questions, about-me and numbers-big words wait for the owner's decision on deriving Devanagari.
- Script decks pair Wikipedia's Pali alphabet with its Devanagari letters; no one source was shown to state the pairing. Owner may drop them.
