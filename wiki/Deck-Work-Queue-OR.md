# Deck work queue: Odia A1 plan

Status (2026-12-04): owner order: Odia (`or`, tracker #352) to the A1 mark of `or-path.yaml` (unit `or-grammar-future`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks; a facts file only if cheap. Shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md) and [Deck-Work-Queue-PA](Deck-Work-Queue-PA.md): engine PR to main, deck PRs to decks-live. Readings and IPA come from `tools/transcribe.py or`, never by hand.

## 1. Audit (2026-12-04)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `or`, `iso639_3: ory`, Odia script. No new entry needed |
| Before | decks-live: `or-phrasebook` (20 cards, or-0011..0030), `or-first-words` (10, or-0001..0010), English layers, `or-path.yaml` with unit 1 built |
| A1 mark | `or-grammar-future`: about 45 units to build, 3 of them script and sound units |
| Engine | none: `BLOCKS` in `tools/transcribe.py` has no 0x0B00 block; no `or` entry in `tools/phonetic_languages.yaml` |
| Sources | kaikki.org Odia dump (2,284 entries); en.wiktionary rate-limited (429), so only the dump was checked; CC BY-SA, no NC source |

## 2. Plan

1. Engine: `or` in `tools/transcribe.py`. PR to main.
2. Script decks and sound differences.
3. Word and grammar units, each with English layer; sentences decks for grammar units.
4. `or` entry in `tools/phonetic_languages.yaml`, `decks/or/or-phonetics.yaml`, `phonetic` on every card.
5. `docs/review-queue/or.md`.

Card id ranges: wave 1 or-0031..0999, wave 2 or-1000.., wave 3 (grammar) or-3000.., wave 4 or-4000.., wave 5 (A1 mark) or-5000..; or-2000..2999 held back.

## 3. Research notes

- The Odia dump is small: pronouns 24 of 30, and କିଏ, କଣ, କେମିତି, ପରିବା, ଡାଲି, ଦହି, କିନ୍ତୁ, ତେଣୁ, ତେବେ are not headwords.
- Several dump glosses are wrong (ଆସିବା, ସକାଳ, ଯୁବା, ଘାଟ, ଘଡ଼ି); its example sentences contain slips and are not copied.
- Traps: କଳା is banana, କଲା is black; ଡ଼ ଢ଼ are ଡ ଢ plus nukta U+0B3C; ୟ is ya, ଯ is ja.
- Caste-linked occupation names are left out of `or-work` on purpose.
- Grammar paradigms are mostly not source-verified: they need a native speaker.


## 4. Final state, 2026-12-04

A1 stops here by the owner's order (the A1 mark is `or-grammar-future`). Every PR had CI green and one Sonnet review, with its findings repaired; none is merged by this session (the orchestrator merges). Merge order: #1861 and #1873 to main first (CI overlays main's tools on decks-live), then #1867, #1869, #1870, #1871, #1872, #1874 to decks-live in that order (each is stacked on the one before).

| PR | Base | What |
|---|---|---|
| #1861 | main | `or` engine in `tools/transcribe.py` (Odia block 0x0B00, kept inherent vowel, hint-driven vowel dropping, nukta ଡ଼ ଢ଼, conjuncts, nasal marks) and `tools/test_transcribe_or.py` |
| #1873 | main | `or` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1867 | decks-live | wave 1, units 2 to 10: sound differences, questions, pronouns, family, numbers 1-20, about me, three script decks; the 30 older cards regenerated from the engine; ids or-0031..0611 |
| #1869 | decks-live | wave 2: verbs, adverbs, quantities, describing, time, location, more verbs (204 words); ids or-1000.. |
| #1870 | decks-live | wave 3: grammar units noun forms, postpositions, conjunctions, pronoun forms, be, present, demonstratives, adjectives, with sentences decks; ids or-3000.. |
| #1871 | decks-live | wave 4: work, big numbers, food, groceries, market, directions, and grammar needs, nouns, questions, likes, sentences, continuous; ids or-4000.. |
| #1872 | decks-live | wave 5: transport, body, places, things, home, clothes, animals, comparison, classifiers and the future tense (A1 mark); ids or-5000.. |
| #1874 | decks-live | `decks/or/or-phonetics.yaml` (5 rules: flaps and nasal assimilation) and `phonetic` on 1,076 cards with a broad `ipa` (every card bracketed; no rule changes a card today) |

Review findings repaired before merge, by wave: a false "first month" claim, a nonsense example and a wrong word order (#1867, #1869); black is କଳା (the Wiktionary dump's glosses are swapped) and wrongly "unconfirmed" paradigm cells that exist (#1870); wrong guava, merchant, turmeric and cardamom words and table cells that made no sense (#1871); wall, sheep, broom and court spellings, "I have a fever" phrasing and the comparison table's missing comparand (#1872).

Left for the owner:
- A native Odia speaker's review of `docs/review-queue/or.md` (about 850 rows): every composed example sentence (all are composed from frames, none comes from a source), the paradigm cells built by rule (noun, pronoun, be, present, future, continuous, needs, likes, comparison, classifiers), words not in the Wiktionary dump that came from the architect's knowledge, spellings (ଅଳେଇଚି, କଚେରୀ, ଭେଡ଼ା, ଝାଡ଼ୁ, ଗାଧୋଇବା), the honorific verb levels, and loan spellings with a final halanta (ପୁଲିସ୍, ବ୍ୟାଙ୍କ୍, ଅଫିସ୍, ଚିକେନ୍).
- A phonetician's review of the engine's choices (ହ as ɦ, ଞ as dental n, ଶ ଷ ସ all s, nasal marks nasalise the vowel, initial କ୍ଷ, ଜ୍ଞ, the fixed inherent vowel) and of the 5 narrow rules.
- Script shape notes (generic descriptions of letter shapes) checked by an Odia reader.
- `or-facts.yaml` was not written (optional); `or-addressing` is not built (honorific levels are in the pronoun notes).
- Words left out for lack of a dictionary entry or a sure gloss, listed per unit in the review queue; the Wiktionary dump's glosses for କଳା/କଲା, ବାତ, ଘାଟ, ଘଡ଼ି, ସକାଳ, ଯୁବା were wrong and were not copied.
- Units after `or-grammar-future` (A2, B1) and every genre deck are out of scope.
- Branches `tools/or-transcribe`, `phonetics/or-registry`, `decks/or-a1-wave1` to `-wave5` and `decks/or-phonetics-wave1` are left to delete after their PRs merge.

Lessons: a researched candidate list per unit (JSON), built before the first wave, fed every builder; a Haiku builder correctly stopped when examples were missing, so a Sonnet builder composed them from frames and queued them all; the validator wants an ISO reading beside every Odia word in a note, `pos` limited to its list, no `bases` entry whose base is not inside the target, and no topic without a deck; builder doubt belongs in the review queue, never in learner notes; a script scan of every deck through the engine (`tools/transcribe_decks.py --check`) caught reading drift; stacked branches must be re-merged after each fix push.

## 5. Completion pass, 2026-12-22

Owner order (relayed by the orchestrator): Complete = the Wiktionary and Tatoeba maximum, or B1 plus culture, whichever is smaller, with situations, proverbs, creators and recommendations where sourced. This replaces the A1 stop of section 4. Each PR had one Sonnet review and green CI.

| B1Progress (decks-live index) | Before | After |
|---|---|---|
| Planned words written | 732 of 2,821 (25.9%) | 1,366 of 2,852 (47.9%) |
| Units written | 46 of 119 | 86 of 119 |
| Grammar topics | 17 of 48 | 19 of 48 |
| Culture cards | 0 of 72 | 72 of 72 |
| Stage | Beta | Beta |

Planned words rose because calendar, geography, conjunct verbs and imperatives got more cards than planned; none was lowered.

| PR | What |
|---|---|
| #2316 | 649 cards: A2 and B1 word units, conjunct verbs, imperatives, help phrases (ids or-6000..) |
| #2317 | 72 culture cards, 31 proverbs, 14 situation sheets, 8 topics, facts, 9 more creators (ids or-12000..) |

Gaps and reasons:

| Gap | Reason |
|---|---|
| Theme units daily-life, travel, services, cinema, weddings, sports, literature; many others short of plan | Too little sourced vocabulary (Odia and English Wiktionary, translation tables, Tatoeba) |
| 29 grammar topics | The kaikki Odia dump has no inflection tables or ordinals; Tatoeba has about 370 English-linked Odia sentences |
| Sentence decks, examples and notes for word themes | Not in the sources; nothing is composed |
| Creator images | No licences checked |
| Native review | None yet: `docs/review-queue/or.md` |

Sources were the kaikki dumps, Tatoeba and the official Wikimedia dumps of 2026-12-01. The Odia Wiktionary dump was used to check words, proverbs and the review, not as a general word source.
