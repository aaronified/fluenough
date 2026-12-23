# Deck work queue: Kashmiri A1 plan

Status (2026-12-06): owner order: Kashmiri (`ks`, tracker #1173) to the A1 mark of `ks-path.yaml` (`ks-animals`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks. Written in the Perso-Arabic script (the deck script); Devanagari is a sourced second spelling where the pack has one. Shape follows [Deck-Work-Queue-SD](Deck-Work-Queue-SD.md), [Deck-Work-Queue-PA](Deck-Work-Queue-PA.md), [Deck-Work-Queue-MAI](Deck-Work-Queue-MAI.md) and [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md): engine PR to main, deck PRs to decks-live, narrow IPA in two PRs.

## 1. Audit and decisions (2026-12-06)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ks`, `iso639_3: kas`, کٲشُر, scripts perso_arabic and devanagari. No new entry needed |
| Before | decks-live: `ks-phrasebook` (20 cards, mostly doubtful), `ks-first-words` (20 cards), English layers, `ks-path.yaml` of 91 units with unit 1 built; a Kashmiri dictionary pack (1,487 entries, `dictionaries/ks/`) |
| Sources | The dictionary pack (Wiktionary via kaikki.org, CC BY-SA 4.0: Perso-Arabic headwords, `hf` Devanagari spellings on 524 entries, `g` gender on 1,000, `fm` other forms), en.wikipedia "Kashmiri language" (alphabet table, phonology, grammar tables), Wiktionary example sentences in the pack. Wiktionary's Module:ks-IPA was not reachable (404). Sharada is out of scope |
| Engine | `kashmiri()` in `tools/transcribe.py` (PR #1987, merged, 30 tests). Perso-Arabic Kashmiri writes its vowels as marks, so readings come from the Perso-Arabic text (1,483 of 1,487 pack headwords read; 4 raise CannotRead). Unmarked loanwords (about 100 pack headwords, such as سلام) need a reading hint. A Devanagari spelling is read by letters (all 524). Reading is based on ISO 15919 with ụ for ɨ, ạ for ə, ọ for ɔ and ċ for ts |
| Registry | `ks` rules only: PR #1991 (main, merged). No Kashmiri letter or mark is Unicode category P/S/Z, so the validator's word splitter needed no change |

## 2. What was learned

- **The dictionary pack is thin.** 573 candidates for 690 planned words. It lacks where, how, which, give, come, drink, write, say, very, also, always, now, market, bus, shirt, trousers, onion, potato, head and most clothing words.
- **The copula was thin in the pack, the verbs were not.** Only the pack's copula forms چھُ, چھُکھ and چھُس were found at first. Nine course verbs carry full present and imperative paradigms in the pack's `fm` forms, and the grammar units use them.
- **Gender comes only from the pack's `g` field,** never from the tag on an `fm` form.
- **Examples are derived frames** (`یہِ چھُ X`, `سُہ چھُ X`) on masculine nouns, plus Wiktionary sentences with `source`. Feminine and genderless nouns often have 0 or 1 example.
- **Id collisions.** Wave 1 and wave 2a collided on ids and on two words (today, grey). Fixed by giving each builder its own id range (0100-1999, 2000-2999, 3000-3999, 4000-4999) and dropping the duplicates. Two near-collisions got `lookalike` notes (ks-2075 vs ks-1382, ks-2149 vs ks-1552).
- **Narrow IPA** rests on 7 rules from one sentence of en.wikipedia ("The short high vowels are near-high, and the low vowels apart from /aː/ are near-low"). The symbols ɪ, ʊ, ɪ̈ and ɐ are the builder's choice for those heights.
- **The tool skips grammar core table cells** (pattern entries), which therefore have no `phonetic`.
- **Sources disagree** on the feminine "we" and "you (pl)" copula. Both are listed.
- **Grammar topics renamed** to match deck ids: `present-tense` became `present` and `imperative` became `imperatives` (as Sindhi did).
- **Lessons:**
  - Build candidate lists from the pack's own fields, and check an entry by hand.
  - Give parallel builders separate id ranges and separate worktrees. A shared checkout was switched by one builder for a few minutes.
  - Merge decks-live into each stacked branch after every squash merge.

## 3. Final state, 2026-12-06

A1 stops here by the owner's order.

| PR | Base | What |
|---|---|---|
| #1987 | main | Engine `kashmiri()` in `tools/transcribe.py`, 30 tests. Merged |
| #1991 | main | Registry entry `ks` (rules only). Merged |
| #1988 | decks-live | Wave 1: sounds unit (17 words, 7 contrasts), `ks-script-letters` (41), `ks-script-letter-forms` (39), `ks-script-vowel-marks` (18), word units questions, pronouns, family, numbers-1-20, about-me, everyday-verbs, adverbs, quantities (ids ks-0100..1562). Merged |
| #1989 | decks-live | Wave 2a: describing, time, location, more-verbs, work, numbers-big, food, groceries, market (189 word cards, ids ks-2000..2193). Merged |
| #1990 | decks-live | Wave 2b: directions, transport, body, places, things, home, clothes, animals (160 word cards, ids ks-3000..3160). Merged |
| #1993 | decks-live | Narrow IPA wave 1: `decks/ks/ks-phonetics.yaml` (7 rules) and `phonetic` on 617 cards. Merged |
| #1994 | decks-live | Five grammar units (be-verb, postpositions, gender-agreement, present, imperatives) with sentences decks (ids ks-4000..4069). Merged |
| #1995 | decks-live | `phonetic` on 70 grammar sentence cards. CI green, awaiting merge |

Words written against planned: questions 8/12, pronouns 12/36, family 23/27, numbers 19/22, about-me 8/8, everyday-verbs 33/36, adverbs 23/54, quantities 13/33, describing 44/43, time 13/19, location 10/15, more-verbs 35/35, work 19/21, numbers-big 15/14, food 37/69, groceries 10/17, market 6/8, directions 6/13, transport 6/9, body 31/30, places 26/46, things 30/42, home 12/21, clothes 8/28, animals 41/32.

Totals on decks-live: 42 core deck files and 722 cards with ids. `phonetic` on 687 cards once #1995 merges (617 + 70). 27 cards (7 in first words, 20 in the phrasebook) have no broad `ipa` and so no `phonetic`. Grammar table cells (59 entries) have no `phonetic`, as the tool skips them. The review queue `docs/review-queue/ks.md` has 469 rows.

Left for the owner:
- A Kashmiri speaker's review of `docs/review-queue/ks.md` (469 rows): every glossed word, derived example sentence and reading. Words with no vowel marks take readings from hints, and marks and Devanagari spellings disagree on some cards. Nothing is checked by a speaker.
- The script decks: the letter facts rest on the Wikipedia table and are not checked against print.
- Grammar forms: the nine verbs' paradigms are from a Wiktionary template; the feminine copula variants; the derived present cells.
- A phonetician's review of the engine's choices (the unchecked rules: وٚ as o, َ+ی as ay, two ہ rules, ٛ on ن as nasal) and of the 7 narrow rules and their symbols.
- Older cards ks-0001..0020 and the phrasebook (ks-9001..9020: a different romanisation, 20 cards, no broad `ipa`) keep hand-written readings that the engine would change (ks-0005 as' vs ạs', ks-0009 IPA tre vs t̪re, ks-0011 pānċh vs pām̐ċh, ks-0018 ɑː vs aː).
- Thin units (see counts in section 3).
- `ks-facts.yaml` (30+ facts) was not written.
- Units after `ks-animals` (A2, B1) and every genre deck are out of scope.
- The Dart side splits on `\p{S}`, but no Kashmiri letter is a symbol, so nothing to fix.
- Branches to delete after merge: `tools/ks-transcribe`, `tools/ks-phonetic-registry`, `decks/ks-a1-wave1`, `decks/ks-a1-wave2a`, `decks/ks-a1-wave2b`, `decks/ks-a1-grammar`, `phonetics/ks-wave1`, `phonetics/ks-wave2`.

Lessons: build the candidate lists from the pack's own fields and check one entry by hand first; give parallel builders separate id ranges and separate worktrees; merge decks-live into each stacked branch after every squash merge.

## 4. Completion pass (2026-12-23)

Owner order, relayed by the orchestrator: complete `ks` to the Wiktionary + Tatoeba maximum or B1 + culture, whichever is smaller. This replaces the A1 stop above. The Wiktionary maximum is smaller.

| PR (to decks-live) | What | State |
|---|---|---|
| #2328 | B1 word units from Wiktionary (about 1,040 cards, ids ks-10000 up) | Reviewed, CI green, not merged |
| #2329 | Culture 72 cards, 10 proverbs, 21 creators, 2 films | Reviewed, CI green, not merged |
| #2331 | 5 grammar tables, 2 sentences, 11 situation sheets, 14 topics. Stacked on #2328 | Reviewed, not merged; merge after #2328 |

| Measure | Before | After all three merge |
|---|---|---|
| B1 planned words written | 522 of 2,839 (18.4%) | 1,387 of 2,839 (48.9%) |
| Culture cards | 0 of 72 | 72 of 72 |
| Grammar topics taught | 6 of 16 | 10 of 16 |

The "after" figures are computed from the branches, not from decks-live's index.

Gaps, with reasons:

- Words: the sources run out. `ks-phone`, `ks-travel` and `ks-cinema` have under 3 words each.
- Grammar: comparison, compound verbs, subjunctive, relative clauses, passive and reported speech have no sourced forms.
- Sentences: Tatoeba's Perso-Arabic Kashmiri sentences have no linked English.
- Proverbs: Kashmiri Wiktionary has about 216 more, explained only in Kashmiri; translating them would be composing.
- Recommendations: films only. Books, songs and plays lack a sourced printed title or year.
- Readings and tables are checked by no Kashmiri speaker (`docs/review-queue/ks.md`).
