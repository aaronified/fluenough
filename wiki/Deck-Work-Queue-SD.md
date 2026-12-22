# Deck work queue: Sindhi A1 plan

Status (2026-12-06): owner order: Sindhi (`sd`, tracker #1179) to the A1 mark of `sd-path.yaml` (`sd-animals`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks. Written in the Perso-Arabic script (the deck script); Devanagari is a sourced second spelling in notes and the dictionary, as Punjabi offers Shahmukhi. Shape follows [Deck-Work-Queue-PA](Deck-Work-Queue-PA.md), [Deck-Work-Queue-MAI](Deck-Work-Queue-MAI.md) and [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md): engine PR to main, deck PRs to decks-live, narrow IPA in two PRs.

## 1. Audit and decisions (2026-12-06)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `sd`, `iso639_3: snd`, سنڌي, scripts perso_arabic and devanagari. No new entry needed |
| Before | decks-live: `sd-phrasebook` (19 cards), `sd-first-words` (29 cards), English layers, `sd-path.yaml` of 121 units with unit 1 built; a Sindhi dictionary pack (1,183 entries, `dictionaries/sd/`) |
| Sources | The dictionary pack (Wiktionary via kaikki.org, CC BY-SA 4.0: Perso-Arabic headwords, Devanagari spellings `hf`, vowelled forms `fm`), en.wikipedia "Sindhi language" (phonology and grammar), Tatoeba (7 sentences, none used). Wiktionary's Module:sd-IPA and Trumpp 1872 were not reachable. No NC source |
| Engine | `sindhi()` in `tools/transcribe.py` (PR #1966). Reading is based on ISO 15919 with Sindhi letters b̄ d̄ j̄ ḡ for the implosives ɓ ɗ ʄ ɠ. A Devanagari spelling is read by letters; a Perso-Arabic spelling needs a reading hint or full vowel marks, because print leaves short vowels out |

## 2. What was learned

- **Readings come from the Devanagari spelling.** Sindhi print omits short vowels, so the pack's Devanagari `hf` spelling is the source of every reading and IPA. Words with no Devanagari spelling in the pack (about 100 of the candidates) were left out.
- **Thin pack for some units.** Questions 3 of 12 planned words, pronouns 14 of 36, numbers 1 to 20 11 of 22, adverbs 20 of 54, quantities 12 of 33, location 5 of 15, groceries 5 of 17, market 3 of 8, transport 3 of 9. A second source would be needed to fill them.
- **Gender:** the pack's gender is correct. A first candidate script read the tag on the other-gender form as the headword's gender, so wave 2a and 2b went out without gender and 2c restored it from the pack's `g` field or the opposite of the other form's tag (feminine tagset 7, masculine tagset 8). Nouns with neither carry none (80 of 103 older cards).
- **Examples are derived frames** (`هي X آهي`, `هي منهنجو/منهنجي X آهي`), not sourced sentences; nouns without gender have one example, other parts of speech none.
- **Grammar is limited to what a source supports:** the copula, nine case markers and the genitive, the noun and adjective paradigms, intransitive present participles and imperatives. 24 gaps are listed in `docs/review-queue/sd.md` (copula negatives, feminine and plural present participles, transitive imperatives, the ٿو/ٿي present, feminine plurals).
- **Validator traps met:**
  - Every example word needs a `bases` entry, including the frame verb آهي; a multi-word target needs an explicit list (`bases: "self"` is not enough).
  - U+06FE (۾, the Sindhi postposition "in") was cut from words by the validator's punctuation rule: fixed in PR #1974.
  - The engine's ḡ needed adding to the validator's reading letters (PR #1966).
  - English layers: the frame "This is a X." is wrong for mass nouns, directions and comma-list glosses (192 lines fixed).
  - Confusables must not be correct answers: وٽ and سان both mean "with"; singular imperatives need "(to one person)".
- **The Dart side splits on `\p{S}`** (`lib/core/models/card.dart:918`, `lib/features/drill/say_result.dart:219`), so the app would split ۾ in Sindhi word tiles and heard-text comparison. Not fixed (not a deck or review bug); left for a contributor.

## 3. Final state, 2026-12-06

A1 stops here by the owner's order. Every PR had CI green and one Sonnet review; none was merged by this session (the orchestrator merges).

| PR | Base | What |
|---|---|---|
| #1966 | main | Engine `sindhi()`, 18 tests, `ḡ` in the validator's reading letters. Merged |
| #1969 | decks-live | Sounds (40 cards), three script decks (letters 56, letter forms 21, vowel marks 27), 25 word units (about 690 cards), path to the A1 mark, `docs/review-queue/sd.md`. Replaces #1967 and #1968 (closed). One review: article errors in the English layers, fixed. Merged |
| #1973 | main | `sd` entry in `tools/phonetic_languages.yaml` (rules only). Merged |
| #1974 | main | Validator keeps ۾ as a word character, one test. Merged |
| #1972 | decks-live | Five grammar units (be-verb, postpositions, gender-agreement, present, imperatives) with sentences decks (81 sentences). One review: confusables that were correct answers, fixed. Merged |
| #1975 | decks-live | `decks/sd/sd-phonetics.yaml` (one rule: the consonant between a short vowel and a vowel is half-long, ˑ, from en.wikipedia "Sindhi language") and `phonetic` on 679 cards. Merged |
| #1978 | decks-live | `phonetic` on the 81 grammar cards (`phonetics/sd-wave2`). Open |

State: 41 deck files, 814 cards; `phonetic` on 760 once #1978 merges; 48 cards (phrasebook, first words) have no broad `ipa` and so no `phonetic`.

Left for the owner:
- A Sindhi speaker's review of `docs/review-queue/sd.md` (about 1,000 rows): every glossed word and derived example sentence (nothing is checked by a speaker), the dictionary glosses flagged doubtful (for example زيتون, صوف, حجاب glossed "screen"), the words dropped for lacking a Devanagari spelling or a sure gloss, every grammar form flagged unverified.
- The script decks: letter sounds are from the Sindhi alphabet and Unicode names; the dot counts and marks of ٻ ڀ ٿ ٽ ٺ ڄ ڃ ڇ ڌ ڏ ڙ ڦ ڳ ڱ and the extra marks on ڍ and ڻ are not checked against Sindhi print; ٹ has no pack word.
- A phonetician's review: the engine's choices (ɑː for ā, æː for ai, ɪ and ʊ for short i and u, ʋ, ɲ, dental t̪ d̪) and the single narrow rule, which rests on one uncited Wikipedia sentence and is narrower than the page.
- Older cards: sd-0001 to sd-0036 and the phrasebook keep their hand-written readings (ḇ, different final vowels) against the engine's b̄ style; the course needs one spelling.
- Thin units (see section 2) and `sd-facts.yaml` (30+ facts) were not written.
- Units after `sd-animals` (A2, B1) and every genre deck are out of scope.
- Branches to delete after merge: `tools/sd-transcribe`, `phonetics/sd-registry`, `tools/words-keep-sindhi-men`, `decks/sd-a1-wave1`, `decks/sd-a1-wave2a`, `decks/sd-a1-wave2b`, `decks/sd-a1-wave2c`, `decks/sd-a1-all`, `decks/sd-a1-grammar`, `decks/sd-a1-grammar2`, `phonetics/sd-wave1`, `phonetics/sd-wave2`.

Lessons: build the candidate lists from the pack's own fields and check one entry by hand first (the gender tag misread cost a round); run a self-check that every example word is in `bases`, that multi-word targets have explicit bases and that no symbol-category character (U+06FE) sits in a target before pushing; write the English frame by part of speech, not one frame for all; a confusable is wrong only if the English contradicts it, so check each against the pack's glosses.

## 4. Completion pass, 2026-12-22

Goal: the smaller of the Wiktionary + Tatoeba maximum and B1 with culture, plus situations and sourced genre decks. This section replaces section 3's "out of scope" lines.

| PR (base `decks-live`) | What | State |
|---|---|---|
| #2325 | 625 word cards, `sd-grammar-oblique-case`, units to B1 | Reviewed, CI green, open |
| #2326 | 72 culture cards, 49 proverbs, 14 situation sheets, 16 creators, 1 recommendation | Reviewed, CI green, open |

| `B1Progress` | Before | With both PRs (computed from the branches) |
|---|---|---|
| Planned words written up to B1 | 598 / 2866 (20.9%) | 1235 / 3041 (40.6%) |
| Grammar topics | 5 / 16 | 6 / 16 |
| Culture | 0 / 72 | 72 / 72 |
| Stage | Beta | Beta |

Planned words rose on overfull units (build-deck step 5); none was lowered.

Gaps:

- **Words:** the sources are exhausted short of B1. Words with unvowelled or unreliable romanisations, incomplete vowelled spellings, or doubtful glosses were left out. Tatoeba has 7 Sindhi sentences and added nothing.
- **Grammar:** past tense and ergative agreement, future and subjunctive have romanised copula forms only. Compound verbs, comparison, passive, conditional clauses and reported speech have no forms in the sources. Relative clauses was dropped because جو and سو have no word card.
- **Readings:** most culture cards and all proverbs have none, because print omits short vowels.
- **Creators and recommendations:** films with no dated director or disagreeing sources were left out. Verse has no free English translation.
- **Speaker review:** nothing is checked by a Sindhi speaker.

Open tool bug: `sindhi()` in `tools/transcribe.py` reads ک as `k`; Wiktionary reads it as `kh`. It affects Perso-Arabic input with no reading hint. The new cards were corrected; a fix needs its own PR to main.

Branches to delete after merge: `decks/sd-c-words`, `decks/sd-c-culture`.
