# Deck work queue: Modern Greek A1 and B1 plan

Status (2026-11-28): owner orders: "A1 only, one at a time." and "Do all of them one by one." (Italian, German and Russian done; Greek next, then Polish). Scope is Modern Greek (`el`, tracker #368) to the A1 mark of `el-path.yaml` only, then stop (second-list languages other than Classical Sanskrit and Tamil go to A1 only, owner 2026-11-20; one language session at a time, owner 2026-11-17). No A2/B1, no genre decks, no other language. The ancient Greek varieties (Classical, Koine, Archaic, Mycenaean) are separate ancient languages (owner, 2026-11-27) and are not touched. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply (read Greek for Kannada, `el` for `kn`, `iso639_3: "ell"`). The shape is that of [Deck-Work-Queue-RU](Deck-Work-Queue-RU.md) (non-Latin script plus lexical stress), with the script units of [Deck-Work-Queue-KO](Deck-Work-Queue-KO.md).

State read from `origin/decks-live` and main's `tools/` on 2026-11-28.

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `el`, `iso639_3: ell`, Ελληνικά, script `greek`, family `hellenic`, TTS `el-GR` |
| decks-live | `el-phrasebook` (41 cards), `el-first-words`, English layers, `decks/el/el-path.yaml` with 87 units: unit 1 built (10 words), 86 planned, `alphabet: []`, genders `m f n`; no script decks, no facts file, no `docs/review-queue/el.md` |
| A1 mark | unit 32 (`el-animals`, `milestone: A1`): 31 units to build (2 to 32): 24 theme units and 7 grammar or script units |
| Units to A1 | 2 sound-differences, 3 questions, 4 pronouns, 5 family, 6 numbers-1-20, 7 script letters, 8 script stress-marks, 9 about-me, 10 everyday-verbs, 11 adverbs, 12 quantities, 13 describing, 14 grammar articles-gender, 15 time, 16 location, 17 more-verbs, 18 work, 19 grammar present, 20 numbers-big, 21 food, 22 groceries, 23 market, 24 grammar cases-1 (nominative, accusative), 25 directions, 26 transport, 27 body, 28 places, 29 grammar be-verb, 30 things, 31 home, 32 clothes, 33 animals (the A1 milestone is on `el-animals`; count by id, not by this list) |
| Engine | none: no `el` branch in `tools/transcribe.py`, no `el` in `tools/phonetic_languages.yaml`, no `el-phonetics.yaml`; existing `ipa` and `reading` are hand-written. Reading scheme of the existing cards: Latin with the acute for the stress (naí, óchi, efcharistó, ya for γεια, ch for χ), kept unchanged |
| Validator | `greek` is in `NO_READING` and the script list, but not in `_SCRIPT_BLOCK`; a Greek core's own script and Greek's two blocks (U+0370..U+03FF) need the check Cyrillic got in #1766 |
| Sources | kaikki.org Greek dump and en.wiktionary pages (CC BY-SA 4.0); no NC source (owner) |

## 2. Findings that shape the plan

- **Engine first** (owner, 2026-10-30: every card's IPA is written by the tools). EL-110 adds `greek_ipa()` to `tools/transcribe.py` with the `el` dispatch; stress comes from the written tonos, so no hint is needed. Rules to check: velars palatalised before front vowels (κ γ χ ɣ before e i), γ/ν/μπ/ντ/γκ variants, voicing before voiced consonants (σ before μ β γ δ ζ ν ρ), digraphs αι ει οι ου υι αυ ευ, diaeresis, ΐ ΰ.
- **Script units** (7 and 8) go in the path's `alphabet:` list, as Korean's and Russian's.
- **Nouns** carry gender and article; **verbs** their conjugation class; stress is on every polysyllabic word from a read source.
- **Source discipline.** Every card word is a headword of a read Wiktionary entry. Unverifiable rows go to `docs/review-queue/el.md`.
- **Sentences** only from taught words and frames that can be cited; the source of every grammar table row is stated.

## 3. Task table

Ids (never reused): script `el-0300..0399`, grammar units `el-0400..0999`, word units `el-1300..3049`, sentences `el-4000..4999`; highest in use at the start: read from decks-live.

| Id | Model | Branch | Spec |
|---|---|---|---|
| EL-110 | Sonnet | `tools/el-transcribe` (PR to main) | `greek_ipa()` engine, tests, `el` dispatch; check against existing cards; validator: Greek own script |
| EL-050 | Haiku | none (scratchpad report) | candidate words per planned A1 theme from the kaikki dump |
| EL-070 | Haiku | `decks/el-a1-wave1` | script decks and layers; path `alphabet` |
| EL-100.. | Haiku (Sonnet specs the grammar tables) | `decks/el-a1-wave1` | grammar units and word units with layers; path entries move from `planned` to `decks` in the same commit |
| EL-150 | Haiku | rides on the wave | `docs/review-queue/el.md` |
| EL-160 | Sonnet | `decks/el-phonetics-wave1` | `el-phonetics.yaml`, the `el` entry of `tools/phonetic_languages.yaml`, `derive_phonetic.py el --bracket-unchanged --write` |

## 4. Progress

2026-11-28: audit done, this page written; EL-110 and EL-050 launching.

2026-11-28: EL-110 merged: #1768 (main, `greek_ipa` engine; stress from the written tonos; κ and χ are not palatalised in the broad form, as the existing cards) and #1769 (main, validator: Greek is a Greek core's own script, U+0370..U+03FF is one block). EL-050 done (861 candidates, 25 themes). Shared branch `decks/el-a1-wave1`: Haiku workers el1 to el5 wrote the 25 word units, el6 added the words the dump's first entry had under the wrong part of speech (έχω, πάντα, σήμερα, αύριο, αριστερά, δεξιά and others), the Sonnet builder EL-100 wrote the 4 script decks and 5 grammar units. No file was lost to stale indexes this time (workers merged before each push; the tree was checked after every push).

## 5. Final state, 2026-11-28

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review: #1768 and #1769 (main), #1770 (decks-live: 4 Greek script decks, 5 grammar units with sentences decks, 25 word units, the path to the A1 mark with `alphabet`, `docs/review-queue/el.md`) and #1771 (decks-live: `decks/el/el-phonetics.yaml`, 12 rules, `phonetic` on 950 cards). The review of #1770 found wrong readings (about 80: nt/mp/ng, ou, ει/οι, -ομαι), wrong or noisy glosses (about 60: χέρι as arm, μακαρόνια, ωραίος, days of the week and trousers with "the"), nonsense adjective examples (15), two duplicate words and missing gender notes; all repaired before the merge. Its finding that 243 readings said `íne` was false (the string was in the IPA only). Validator errors in the first CI run (pos values `pron`, `num`, `conj`; `alt_target` as a list; `ipas` as text, so a slot with two forms shows the first) were fixed in the same PR. The review of #1771 found nothing blocking.

Left for the owner: Greek speaker review of `docs/review-queue/el.md` (readings are hand-written ELOT-style; composed frame examples; gloss senses; common-gender nouns written masculine without examples; plural-only nouns without examples; ποιος and χθες unstressed monosyllables; the narrow rules are the builder's from Wikipedia); the 30 older phrasebook and first-words cards keep their hand-written `ipa` where it disagrees with the engine (ρ written r, καταλαβαίνω stress, για, βοήθεια, πιο, κουρασμένος, συγχωρείτε, σημαίνει, όρεξη: listed in #1768); sentences decks for the word units; units 34 to 87 (A2 and B1) and every genre deck, out of scope. Branches `decks/el-a1-wave1`, `decks/el-phonetics-wave1`, `tools/el-transcribe` and `tools/validate-greek` are left for the owner to delete.

Lessons: the shared branch carried decks-live's old copy of `tools/`, so workers had no Greek engine until told to run main's checkout; the dump's first entry for a word is often the wrong part of speech (adverbs listed as nouns), so a second pass over the second entry was needed; a Greek ipas slot cannot hold two forms (validator wants one text); a reviewer reading IPA beside readings can mistake the one for the other, so check a claim of a systematic error before ordering a mass edit.

## 6. B1 push (2026-12-13)

Owner order: take Greek to B1 on the app's own measure (`B1Progress`: B1 plan words, grammar written, culture decks). Standing rule: thin is fine, nothing made up, everything sourced; planned `words:` counts in `el-path.yaml` are never lowered to match built cards.

Pull requests to `decks-live`: #2099 (units 34 to 56, merged), #2102 (units 58 to 86: word units and the grammar units 49, 53, 57, 64, 69, 73, 78, 83; CI green, one Sonnet review done), #2105 (culture and proverbs; one Sonnet review). All units of the path up to the B1 mark (unit 86) are written, so the stage reads Complete; the plan's words are 48.6% written (1,428 of 2,941, counted from the path as `B1Progress` does).

Method: words are Wiktionary headwords (kaikki dump); every example is a Tatoeba sentence; a word card is kept only when at least two Tatoeba sentences consist of words already on the path (or in the same unit). No sentence is composed. That rule, not the lack of effort, is why units are far under plan: Tatoeba has few Greek sentences made only of path words. Function words (articles, και, να, θα, δεν, από, σε, με, αλλά) have no cards yet; the grammar sentences decks write them as full `bases`.

Culture: 72 of 72 cards (Solomos's Hymn to Liberty in Kipling's 1918 English, J. C. Lawson 1910 folk sayings from Gutenberg 66116, 44 Wikipedia leads on food, music, places and customs) and 44 proverbs from Wiktionary. Gaps, with reasons: no reachable public-domain English version with a named translator for Cavafy, Palamas, Kalvos, Papadiamantis or Vizyenos; Kazantzakis and Seferis are protected; Wikimedia returned HTTP 429 to the Wikipedia and Wikidata APIs, so the HTML pages and the kaikki dump were used; about 27 Wikipedia food and place leads had no usable Greek name; 32 of 76 candidate proverbs were vulgar, variants, not proverbs or had no Wiktionary entry for a word.

Grammar: aorist, imperfect, aspect, genitive and vocative tables (wave 1) and future, imperatives, comparison, subjunctive, passive, relative clauses, conditional clauses and reported speech (wave 3). Forms come from en.wiktionary tables via the kaikki dump and en.wikipedia "Modern Greek grammar", cited in each file header. The reviewers could not re-fetch Wiktionary (HTTP 429), so they checked forms from their own knowledge. Subjunctive, comparison and conditional cells assemble sourced pieces by the rules Wikipedia states. The relative-clauses deck has two rows because no Tatoeba sentence with οποίος meets the coverage rule. Path topics `imperative`, `subjunctive-particle` and `passive-voice` became `imperatives`, `subjunctive` and `passive` to match the deck names.

Validator lessons from this push: a sentences deck takes a deck-level `source` string, never a card-level one; the same base word twice in one example (also by case) is an error; Greek in layer notes and bases needs a reading in parentheses, including endings like -ομαι; base words with an apostrophe are written without it; a path unit that is built keeps its planned `words:`; a wave branch must be merged with the previous one before CI so card ids and lemmas do not collide.

Open for later: `phonetic` (a tool pass, `el-phonetics.yaml` exists); a Greek speaker's review of `docs/review-queue/el.md`; more words if more Tatoeba sentences appear or if the owner lets proper names (Τομ, Μαίρη) count as known; cards for the function words, which would let many more sentences qualify; sentences decks for the word units. Branches `decks/el-b1-wave1`, `decks/el-b1-wave2`, `decks/el-b1-wave3` and `decks/el-b1-culture` are left for the owner to delete after merge.

## 7. Top-up batches (2026-12-13)

Owner instruction (relayed): do not change how the measure counts (no proper names as known words, planned `words:` unchanged); add sourced cards for the missing planned lemmas, function words included, from Wiktionary lemma pages and frequency lists, real everyday sense only; several batches until sources run dry. A sentences deck does not raise the word count, so none was written for this.

| Batch | PR | New cards | Ids | Written B1 plan words after (of 2,941) |
|---|---|---|---|---|
| 1 | #2107 (merged) | 214: article, clitics, και, να, θα, δεν, prepositions, conjunctions, particles, then frequent lemmas | el-8000..8213 | 1,642 (55.8%) |
| 2 | #2108 (merged) | 409 (el-8404 μακεδονικός removed before publication as politically sensitive) | el-8300..8709 | 2,051 (69.7%) |
| 3 | #2109 | 26 (δεκατέσσερις dropped in review: duplicates the numbers unit) | el-8800..8826 | 2,077 (70.6%) |

Before the top-ups: 1,428 (48.6%). Counted as `B1Progress` does, summed over the units up to the B1 mark: min(cards in the unit's first deck, planned words). Each card has 2 to 3 Tatoeba examples whose words are all cards on the path; each batch had one Sonnet review. Culture stays at 72/72.

The pool is dry: after batch 2's 409 cards, only 27 further lemmas had two qualifying Tatoeba sentences, and 863 planned slots stay empty. More words need either new Tatoeba sentences or another sourced example source; the Wiktionary 5K frequency list (Wiktionary:Frequency lists/Modern Greek/5K Wordlist) was reached and confirmed the limit is sentence coverage, not lemmas. Mistakes the reviews caught, for the next language: medial γκ is `ng`, a variant headword must be the standard form the examples use, `pos` must match the gloss and examples, an example must show the card's sense and its Tatoeba English must match, a glottonym or ideology word is not a card, and a squash merge of an earlier batch makes the next branch conflict in every file that both touched (the squash side equals the earlier branch, so keep the later branch's side).

Left for the owner: `κομμουνισμός` (el-8422) is borderline; `πλάκα` (el-8814) has collocation-only examples; Greek speaker review of `docs/review-queue/el.md`; `phonetic` for the new cards; branches `decks/el-b1-topup1`, `decks/el-b1-topup2`, `decks/el-b1-topup3` for deletion after merge.
