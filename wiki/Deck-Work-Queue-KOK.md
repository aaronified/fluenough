# Deck work queue: Konkani A1 plan

Status (2026-12-06): owner order: Konkani (`kok`, tracker #1174) to the A1 mark of `kok-path.yaml` (`kok-animals`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks. Written in Devanagari (the deck script); the pack's Kannada-script spellings are typed notes only. Shape follows [Deck-Work-Queue-SD](Deck-Work-Queue-SD.md) and [Deck-Work-Queue-PA](Deck-Work-Queue-PA.md): engine PR to main, deck PRs to decks-live, narrow IPA in its own PR.

## 1. Audit and decisions (2026-12-06)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `kok`, `iso639_3: kok`, scripts devanagari, kannada and malayalam. No new entry needed |
| Before | decks-live: `kok-phrasebook` (20 cards), `kok-first-words` (40 cards), English layers, `kok-path.yaml` of 121 units with unit 1 built; a Konkani dictionary pack (1,135 entries, `dictionaries/kok/`, Wiktionary via kaikki.org, 1,004 entries with a Kannada-script spelling) |
| Sources | The dictionary pack and en.wikipedia "Konkani language" (phonology and grammar). Wiktionary's Module:kok-IPA does not exist; Tatoeba has no Konkani export |
| Engine | `konkani()` in `tools/transcribe.py` (PR #1979), reading based on ISO 15919 |

## 2. What was learned

- **Engine conventions:** `ɵ` is the inherent vowel; च and ज are the palatal affricates t͡ɕ and d͡ʑ, as a convention (Wikipedia gives both a ts/dz series and a palatal series without saying which letter is which); nasal vowels are used instead of homorganic nasals; a medial schwa is deleted. The validator does not allow a tilde on reading letters, so ṁ and m̐ are used.
- **Gender:** neuter was added to the path's genders (the pack's `g` field has `n`). Gender comes only from the pack's `g`; a noun without it carries none.
- **The pack is thin for some units:** pronouns (no तुमी), adverbs 13 of 54, quantities 15 of 33, location 8 of 15, numbers-big 8 of 14, food 40 of 69, market 6 of 8, transport 3 of 9, places 33 of 46, things 39 of 42, clothes 13 of 28. Numbers 14, 15, 17 and 18 and the words for May and Saturday are missing from the pack.
- **Dropped words:** शेनवार is glossed Friday in the pack, so it was left out; सोंसप (kok-1019) was dropped for a doubtful "to stand" sense.
- **Examples are derived frames**, not sourced sentences.
- **Grammar is limited to what sources support.** Nine-column tables were not available: postpositions have -क, -ांक, -र, -नि, -त्ल्यान on eight nouns; there are no feminine or neuter plural cells; imperatives are only the sourced forms; of the present, only येव्चे is attested and the other rows are derived from Wikipedia's endings.
- **Sentence decks of the grammar units use some words taught in later units**, through `ref`.

## 3. Final state, 2026-12-06

A1 stops here by the owner's order. Every PR had CI green and one Sonnet review, and was merged by the orchestrator once it merged. State below was read from GitHub on 2026-12-06.

| PR | Base | What |
|---|---|---|
| #1979 | main | Engine `konkani()` in `tools/transcribe.py` and 22 tests. Merged |
| #1983 | main | `kok` entry in `tools/phonetic_languages.yaml` (rules only). Merged |
| #1980 | decks-live | Wave 1: sounds, three Devanagari script decks (letters 61, conjuncts 24, accent marks 7), units 2 to 10 (sound differences, questions, pronouns, family, numbers 11-20, about me). Merged |
| #1982 | decks-live | Wave 2: 10 word units, kok-1000..1291, 289 words and 3 sets. Merged |
| #1981 | decks-live | Wave 3: 10 word units, kok-2000..2216, 216 words and a compass set. Open |
| #1985 | decks-live | Wave 4: five grammar units (be-verb, postpositions, gender-agreement, present, imperatives) with sentences decks, kok-3000..3409. Open |
| #1986 | decks-live | Narrow IPA: `kok-phonetics.yaml` with one cited rule, `phonetic` on 762 cards, the older 58 cards' `ipa` regenerated from the engine. Open |

Left for the owner:
- A Konkani speaker's review of `docs/review-queue/kok.md`: every derived example and gloss, and the doubtful glosses मठ, आंग, कोप, पेटी, तोप, दिवो, मोल, गोड and काळंगी.
- A phonetician's review of the engine choices (ɵ, the palatal affricates, nasal vowels, schwa deletion, the open and close-mid vowel pairs) and of the single ɖ to ɽ rule.
- The stored readings of the older cards against the engine's convention (long and short e and o, nasal marks ẽ against ēṁ).
- Konkani in Kannada and Malayalam script: only typed notes of the pack's Kannada spellings exist; no Malayalam. Goan Konkani (`gom`) is not built.
- Sentence decks that use later-unit words, and the thin units (section 2). `kok-facts.yaml` was not written.
- A2, B1 and every genre deck are out of scope.
- Branches to delete after merge: `tools/kok-transcribe`, `phonetics/kok-registry`, `decks/kok-a1-wave1`, `decks/kok-a1-wave2`, `decks/kok-a1-wave3`, `decks/kok-a1-wave4`, `phonetics/kok-wave1`.

Lessons: the validator needs a path grammar topic equal to the deck name (`present` and `imperatives`, not `present-tense` and `imperative`); prose readings must sit straight after the phrase, before a danda; use a gloss frame for two-sense glosses (मोल "cost, value"); drop a card whose pack gloss lists several senses when the sense is uncertain; derive candidate lists from the pack's own fields.

## 4. Goan Konkani (`gom`) check, 2026-12-11

Owner asked for a thin Wiktionary-only A1 of Goan Konkani. Nothing built; the gap cannot be sourced.

- `gom` is its own entry (Latin script) with `gom-first-words` (27 cards), `gom-phrasebook` (19 cards, marked doubtful) and a path on decks-live, built before the `kok` work (#1538, #1646).
- Wiktionary has no Goan Konkani language: one code, `kok`, Devanagari and Kannada headwords. Its Latin-script headwords number 4 (kaikki extract, fetched 2026-12-04); the Roman spellings in `kok` form rows are Wiktionary's transliterations, not Goan Roman orthography, so writing them as `gom` words would be invention.
- Kannada-script Konkani is a script of `kok`, not `gom`: 1,004 pack entries carry a Kannada spelling, kept only as typed notes in the `kok` decks. A Kannada-script `kok` deck set would be a separate owner decision (needs a reading engine; none exists).
- No source gives Goan Roman sentences, so no sentence decks either.


## 5. Completion pass (2026-12-22)

Target: the Wiktionary and Tatoeba maximum (smaller than B1's 2,707 planned words), plus culture. Sources: kaikki.org Konkani dump, the Konkani Wikipedia, and the official Wikimedia dumps (the APIs returned 429; dumps approved by the owner, 2026-12-22). Nothing composed. One Sonnet review per PR; findings fixed before merge.

### B1Progress (from decks-live's index)

| Measure | Before | After |
|---|---|---|
| B1 planned words written | 607 of 2,707 | 1,092 of 2,707 |
| Grammar topics taught | 5 of 16 | 6 of 16 |
| Culture cards | 0 of 72 | 79 (bar full) |
| Stage | Beta | Beta |

### Merged to decks-live

| PR | What |
|---|---|
| #2322 | About 490 Wiktionary words in 41 planned units |
| #2323 | 4 culture decks (79 cards) |
| #2324 | 19 proverbs from the Konkani Wikipedia |
| #2327 | 13 situation sheets; oblique-case grammar unit |

### Gaps

| Gap | Reason |
|---|---|
| Planned words (1,615 short) | Every usable Wiktionary headword is carded; vulgar, slur and inflected-form entries left out |
| 10 grammar topics | Wiktionary has no verb conjugation tables; no other source found with the forms |
| Travel unit | No Wiktionary word left for it |
| Post office situation | No post words |
| Tatoeba | No `kok` export; `gom` has 10 sentences, not used |
| Facts | They are written prose, so they would be composed |
| Creators, recommendations | Already present; none added |
| Speaker review | `docs/review-queue/kok.md` |

Branches to delete: `decks/kok-c-words`, `decks/kok-c-culture`, `decks/kok-c-proverbs`, `decks/kok-c-grammar` (if merged branches were not deleted automatically).
