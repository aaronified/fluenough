# Deck work queue: Santali A1 plan

Status (2026-11-26): owner order: "Resume the deck work". Scope is Santali (`sat`, tracker #1178) to the A1 mark of `sat-path.yaml` only, then stop (second-list languages other than Classical Sanskrit and Tamil go to A1 only, owner 2026-11-20; one language session at a time, owner 2026-11-17). No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions and validator traps of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply word for word (read Santali for Kannada, `sat` for `kn`, `iso639_3: "sat"`). The shape is that of [Deck-Work-Queue-ML](Deck-Work-Queue-ML.md) and [Deck-Work-Queue-TA](Deck-Work-Queue-TA.md).

State was read from `origin/decks-live` with PyYAML over every `decks/sat/**` file and `sat-path.yaml`, from main's `tools/` and `assets/languages.yaml`, and from the kaikki.org Santali dump (2026-11-26).

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `sat`, `iso639_3: sat`, own name ᱥᱟᱱᱛᱟᱲᱤ (Santāṛi), scripts `ol_chiki`, `latin`, `devanagari`, `bengali`, family `austroasiatic`; script question and answers marked `unchecked` |
| Script support | `ol_chiki` is in `tools/deck_index.py` (Noto Sans Ol Chiki, `NotoSansOlChiki.ttf`), `lib/core/decks/font_check.dart`, `script_of.dart`, `language_views.dart` and the `scriptName` token. No Ol Chiki font file is bundled under `assets/fonts` (the app downloads it, as for other scripts) |
| decks-live | `sat-phrasebook` (14 cards, ids `sat-9001..`), `sat-first-words` (36 cards `sat-0101..0136`), their English layers, `sat-path.yaml` with 87 units: unit 1 built (36 words), 86 planned, `alphabet: []`. No script decks, no grammar decks, no sentences decks, no `sat-romanisation.yaml`, no facts file, no `docs/review-queue/sat.md` |
| A1 mark | unit 34 (`sat-animals`, `milestone: A1`): 34 units; 26 theme units plus 8 grammar and script units; 690 planned words in the 25 planned theme units, plus the 36 of unit 1 |
| Units to A1 | 2 sound-differences (grammar), 3 questions, 4 pronouns, 5 family, 6 numbers-1-20, 7 to 9 script (letters, signs, other scripts), 10 about-me, 11 everyday-verbs, 12 adverbs, 13 quantities, 14 describing, 15 grammar pronouns-number (dual, inclusive/exclusive), 16 time, 17 location, 18 more-verbs, 19 work, 20 grammar word-order, 21 numbers-big, 22 food, 23 groceries, 24 market, 25 grammar verb-endings, 26 directions, 27 transport, 28 body, 29 places, 30 grammar postpositions, 31 things, 32 home, 33 clothes, 34 animals |
| Engine | none: no `santali()` in `tools/transcribe.py`; no `sat` entry in `tools/phonetic_languages.yaml`; no `sat-phonetics.yaml`; 0 `phonetic`. The 50 existing readings and broad `ipa` are hand-written, with `tags: ["doubtful"]` on `sat-0105`, `sat-0106` |
| Sources reachable | kaikki.org Santali dump: 989 headwords (534 nouns, 140 verbs, 75 adjectives, 52 numerals, 36 pronouns, 33 characters), 545 with a sound; en.wiktionary pages; Wikimedia sites answer 429 without a polite client (pace and back off). The dump is smaller than the 726 planned words: shortfalls are expected and are listed, never invented |
| Open PR #1650 | `decks/fw-source-gaps` (first-words completion for Santali, Manipuri, Bodo) is red (a non-Latin word without its reading in a note: `sat-0138` `চা` needs `(cā)`). It belongs to the first-words work: not merged and not pushed to here. A fix of the same note goes in this session's own PR |
| Licence | Wiktionary text is CC BY-SA 4.0 (compatible, one item per source). Nothing from an NC source (owner) |

## 2. Findings that shape the plan

- **Spellings.** The course teaches Ol Chiki. The readings are Latin, based on ISO 15919 as the repo defines it, with `'` for the glottal stop of a checked final consonant (`ac'`, `mit'`) as the existing cards write it. Latin, Devanagari and Bengali spellings used by the community are taught in unit 9 only, each from a read source.
- **Engine first.** New cards are never hand-written for reading or IPA (CLAUDE.md, Plan-Ipa-Revamp). SAT-110 builds `santali()` in `tools/transcribe.py` and a registry entry, verified against the 50 existing cards and Wiktionary's sounds; a disagreement is a review-queue row, never a silent edit.
- **Source discipline.** Every card word is a headword of a read Wiktionary entry (or another named source read on the page). A gloss written from memory is not allowed. A word with no readable source is listed as a shortfall in `docs/review-queue/sat.md` for a Santali speaker.
- **Grammar units** (sound differences, dual number and inclusive/exclusive pronouns, word order, verb endings, postpositions): taught only from sources read to the page (Campbell's Santal Grammar 1866 and Bodding's Santal Grammar are public domain; Wikipedia, Wiktionary appendices). A table row that cannot be checked is left out and queued.

## 3. Task table

Ids (never reused, ascending inside a task): script `sat-1000..1299`, grammar words `sat-0400..0999`, new vocab `sat-1300..2999`, sentences `sat-3000..3999`.

| Id | Model | Branch | Spec |
|---|---|---|---|
| SAT-110 | Sonnet | `tools/sat-transcribe` (main) | `santali()` engine, its tests, the `sat` registry entry; check against `sat-phrasebook` and `sat-first-words` |
| SAT-050 | Haiku | none (a report) | candidate words per planned A1 theme from the kaikki dump, with gloss, part of speech and sound; shortfalls named |
| SAT-070..075 | Haiku | `decks/sat-a1-wave1` | `sat-script-letters`, `-signs`, `-other-scripts`; `alphabet` in the path |
| SAT-100.. | Haiku (Sonnet specs the tables) | `decks/sat-a1-wave1` | the 5 grammar units, and 25 word units, with layers; path entries move from `planned` to `decks` in the same commit |
| SAT-130.. | Haiku | `decks/sat-a1-wave1` | sentences decks for word units with enough taught words |
| SAT-150 | Haiku | rides on the wave | `docs/review-queue/sat.md` rows for every uncertain card |
| SAT-160 | Sonnet | `decks/sat-phonetics-wave1` | `sat-phonetics.yaml`, `derive_phonetic.py sat --bracket-unchanged --write` after the content merges |

## 4. Progress

2026-11-26: audit done, this page written.

Merged, each with CI green and one Sonnet review: #1735 (SAT-110: `santali()` engine and registry entry, on main); #1736 on decks-live (`sat-script-letters`, 24 word units with 392 cards, 5 grammar units, path entries, `docs/review-queue/sat.md` with 47 rows).

| Unit | State |
|---|---|
| 1 to 7, 10 to 14, 16 to 32, 34 (except 33) | built; most word units are under their planned size because the Wiktionary Santali extract has about 460 usable words against 690 planned (pronouns 14 of 36, family 5 of 27, adverbs 3 of 54, quantities 9 of 33, food 26 of 69, things 21 of 42, home 11 of 21, places 29 of 46); no card is written from memory |
| 8 `sat-script-signs` | not built: the engine cannot read a lone mark and Wiktionary gives no digit names |
| 9 `sat-script-other-scripts` | not built: no read source for Devanagari, Bengali or Latin spellings |
| 33 `sat-clothes` | not built: the extract has no garment words |
| Narrow IPA (SAT-160) | merged, #1737: `sat-phonetics.yaml` with 7 rules, `phonetic` on 500 cards; open for a phonetician: checked-final stops (engine must mark them), ᱦ as h or ʔ, aspiration marks, o̠/ɛ in older broad `ipa`; rerun `derive_phonetic.py sat --bracket-unchanged --write` after any later card |

## 5. Final state, 2026-11-26

A1 stops here by the owner's order. Left for the owner: Santali speaker review (`docs/review-queue/sat.md`, 47 rows), sources for units 8, 9 and 33, more words (a read dictionary beyond the Wiktionary extract), `#1650` (not touched). Branches `decks/sat-a1-wave1` and `decks/sat-phonetics-wave1` are left for the owner to delete.

Lessons: a note's `source` naming Wiktionary must be that page only; an example's every word needs a `bases` entry (so Wiktionary example sentences were dropped from cards whose other words are not taught); a path `grammar` topic must equal a deck `sat-grammar-<topic>` (units 2 and 7 carry none).

## 6. B1 session, 2026-12-13 (owner: second list to B1; "Thin is fine ... nothing made up, everything from Wiktionary")

Merged or ready on decks-live, each with CI green and one Sonnet review: #2060 (9 word units: weather, illness, school, nature, geography, health, government, history, abstract-words; 85 cards `sat-2361..2445`, merged); #2064 (5 grammar units: tense-aspect, animacy, middle-voice, imperatives, clause-linking; 35 cards `sat-0620..0705`, ready to merge).

| Gap | Reason |
|---|---|
| Word units left planned: calendar, law, technology, agriculture, festivals, arts, environment, clothes (33), digits (8), other scripts (9) and the rest of units 35 to 86 | The kaikki Santali dump has 989 headwords; about 445 were unused after A1 and only about 130 were usable (the rest are names, alternative forms, element names, multi-word headwords, grammar terms, suffixes). Calendar 3, technology 4, agriculture 4 usable words; festivals, arts and environment none |
| Grammar units left planned: comparison, causatives, compounds, relative clauses, reported speech | No Ol Chiki spelling on a read page (Wikipedia gives these in Latin only, Wiktionary has no entry for the markers); Roman-to-Ol Chiki conversion is not done by hand |
| Sentences, reading decks, culture decks (72 cards), creators, proverbs, topics, situations | Not built: too few taught words for every example word to have a base; no sourced Ol Chiki texts read. Culture leads noticed (all Wikipedia / Wiktionary): dual pronoun as honorific, animacy of sun, moon and star, the Santal rebellion entry, the UDHR and "Stepmother" sample texts of Santali_language |
| Narrow IPA open items | `ᱟᱹ` is read ā by the engine where Wiktionary gives [ə]; ᱦ in ᱛᱟᱸᱦᱮᱱ is [ʔ] in Wiktionary; ᱵᱮᱡ gloss "to vomit; to be sick" (children's use); near-synonyms ᱵᱷᱟᱥᱟ, ᱵᱳᱞᱤ, ᱨᱚᱲ; duplicate targets ᱤᱯᱤᱞ, ᱥᱚᱨᱠᱟᱨ, ᱫᱟᱨᱮ, ᱵᱟᱦᱟ in animacy and nature or government (use a ref or drop) |

Final state: Santali stays Alpha/Beta on `B1Progress`: planned words to the B1 mark are about 2,500, written about 600. Complete is out of reach from Wiktionary alone; more words need a read Santali dictionary (a speaker or a public-domain one such as Bodding's Santal Dictionary) and a Santali speaker for the review-queue rows. This is the accepted end state under the owner's order.

## 7. Completion pass, 2026-12-16 (owner: "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content")

**B1Progress baseline** (computed with `B1Progress.of` logic from `decks-live` `decks/index.json`, native `en`, units up to the B1 mark, unit 86):

| Measure | Value |
|---|---|
| Planned words to B1 | 2,236 |
| Written words (Σ min(has, planned)) | 546 (24.4%) |
| Grammar topics written / planned | 9 / 16 |
| Units written / total | 45 / 87 |
| Culture cards | 0 / 72 |
| Stage | Alpha/Beta (A1 built; A2, B1 not) |

Batches this pass: `decks/sat-c-situations` (situations file from existing cards), `decks/sat-c-sentences` (Tatoeba Santali sentences whose every word has a base). Results and exhausted sources are added below as each PR merges.

**Sentences (2026-12-16, PR #2134 on decks-live, CI green):** `sat-everyday-verbs-sentences`, 39 cards `sat-3000..3038`, all from Tatoeba (CC BY 2.0 FR, per-sentence number, author and licence in each note; the deck `source` lists the ids). Tatoeba has 5,666 Santali sentences with an English link; only 138 are made entirely of words that are already cards. Dropped: 63 single words (they duplicate word cards); 36 because the card of a word has another sense (ᱦᱚᱭ wind vs "yes", ᱯᱮ three vs "you (pl)", ᱟ letter vs verb ending, ᱥᱟᱹᱜᱩᱱ omen vs "good", ᱩᱛᱟᱹᱨ north, ᱨᱚᱲ speech noun, ᱮᱢ "give" in "Find the cat"), or because the sentence is violent or odd (Die!, Beat it, Hit me, Consume earth!). About 5,500 more need a word with no card or an inflected form not on a read page: not guessed. Reading and IPA from `santali()`, narrow IPA from `derive_phonetic.py`. More sentences need more taught words (a read Santali dictionary).

### 7.1 Result of the 2026-12-16 pass

Merged on decks-live, each with CI green and one Sonnet review: #2133 (`sat-situations.yaml`: 9 sheets, about 140 existing card ids, no new text; family, time, weather and emergency skipped for too few fitting cards or no free icon) and #2134 (39 Tatoeba sentences `sat-3000..3038`, CC BY 2.0 FR, author and id in each note).

B1Progress after: words 546 of 2,236 (the sentences deck adds no words by the measure), grammar 9 of 16, culture 0 of 72. Unchanged by design: no source can raise them.

Exhausted sources, one line each:

| Gap | Reason |
|---|---|
| More word units (calendar, law, technology, agriculture, festivals, arts, environment, clothes, digits) | kaikki Santali dump already used down to about 130 unusable-or-unused headwords; no Wiktionary entry gives the rest |
| More sentences | Tatoeba has 5,666 Santali sentences with an English link; only 138 are made of taught words, 39 kept after sense and content checks; the rest need words that have no card |
| Culture (72 cards) | No public-domain English translation with recorded translator, year and rights has been found for a Santali text; none composed |
| Remaining grammar topics (comparison, causatives, compounds, relative clauses, reported speech) | No Ol Chiki spelling on a read page; no hand conversion from Latin |
| Dictionary | `dictionaries/sat` is built (Wiktionary / Tatoeba); no further source to add |
| Card-data note | `sat-9003` base gloss reads ᱡᱚᱦᱟᱨ as "hello" in a "good night" card; left for a Santali speaker (review queue) |

Open: Santali speaker review (`docs/review-queue/sat.md`), a public-domain Santali dictionary or grammar (Bodding, Campbell) read page by page for more words and grammar.

## 8. Culture pass, 2026-12-23

PR #2377 on decks-live (merged, CI green, one Sonnet review): 113 culture cards `sat-11000..11113` (not 11037) in `sat-culture-1..7`. Culture 0 → 113 of 72. Each target is a Santali Wikipedia article title, each meaning the first sentence of the linked English Wikipedia article (official dumps of 2026-12-01, CC BY-SA 4.0). No API was called for content. Creators and recommendations already existed.

| Gap | Reason |
|---|---|
| Proverbs | No sourced Santali proverb with an English source has been found |
| Ranchi, Majhi Ramdas Tudu, Austroasiatic languages | `santali()` or the title check cannot read the satwiki title |
| Titles and readings | Unchecked by a speaker (review queue row) |


## Script and small Indic units (2026-12-25)

PR #2568 (waiting to merge): other-script spellings as target_scripts on the Ol Chiki letters, from English Wikipedia "Ol Chiki script". Left out: the Latin spelling of ᱷ and of sat-1028, and the Devanagari and Bengali values of ᱝ (not letter spellings).
