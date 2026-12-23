# Deck work queue: Swahili A1 plan

Status (2026-11-27): owner order: "A1 only, one at a time." Scope is Swahili (`sw`, tracker #384) to the A1 mark of `sw-path.yaml` only, then stop (second-list languages other than Classical Sanskrit and Tamil go to A1 only, owner 2026-11-20; one language session at a time, owner 2026-11-17; Swahili replaced Afrikaans, owner 2026-11-20). No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions and validator traps of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply word for word (read Swahili for Kannada, `sw` for `kn`, `iso639_3: "swh"`). The shape is that of [Deck-Work-Queue-SAT](Deck-Work-Queue-SAT.md), [Deck-Work-Queue-ML](Deck-Work-Queue-ML.md) and [Deck-Work-Queue-TA](Deck-Work-Queue-TA.md).

State was read from `origin/decks-live` (PyYAML over `decks/sw/**` and `sw-path.yaml`) and from main's `tools/` and `assets/languages.yaml` on 2026-11-27.

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `sw`, `iso639_3: swh`, name Swahili, own name Kiswahili, script `latin`, family `niger_congo`. No script decks (Latin) |
| decks-live | `sw-phrasebook` (20 cards `sw-0011..0030`), `sw-first-words` (10 cards `sw-0001..0010`), their English layers, `sw-path.yaml` with 84 units: unit 1 built (10 words), 83 planned, `alphabet: []` |
| A1 mark | unit 31 (`sw-animals`, `milestone: A1`): 31 units, 25 theme units (690 planned words) and 5 grammar units (sound-differences, noun-classes, class-agreement, verb-slots, present-tense), plus unit 1 |
| Units to A1 | 2 sound-differences (grammar), 3 questions, 4 pronouns, 5 family, 6 numbers-1-20, 7 about-me, 8 everyday-verbs, 9 adverbs, 10 quantities, 11 describing, 12 grammar noun-classes, 13 time, 14 location, 15 more-verbs, 16 work, 17 grammar class-agreement, 18 numbers-big, 19 food, 20 groceries, 21 market, 22 grammar verb-slots, 23 directions, 24 transport, 25 body, 26 places, 27 grammar present-tense, 28 things, 29 home, 30 clothes, 31 animals |
| Engine | none: no `sw` branch in `transcribe()`; no `sw` in `tools/phonetic_languages.yaml`; no `sw-phonetics.yaml`; 0 `phonetic`. The 30 existing broad `ipa` are hand-written and some are wrong by the engine's standard (for example `hii` written `hi`) |
| Sources | kaikki.org Swahili dump and en.wiktionary pages (CC BY-SA 4.0, one item per source); public-domain grammars (Steere, Madan) for grammar tables; no NC source (owner) |
| Facts file, review queue | no `sw-facts.yaml` (a genre deck, out of scope), no `docs/review-queue/sw.md` (created by SW-150) |

## 2. Findings that shape the plan

- **Engine first.** Every card's `ipa` is written by the repo's tools, never by hand (owner, 2026-10-30). SW-110 adds `swahili()` to `tools/transcribe.py` and the `sw` dispatch; the 30 existing cards are checked against it and a disagreement becomes a review-queue row, never a silent edit.
- **Noun classes.** Every noun carries its class pair in a note (m-wa, ki-vi, n-n, m-mi, ji-ma, u-n, pa/ku/mu) and the concord it takes. Grammar units are taught only from sources read to the page; a table row that cannot be checked is left out and queued.
- **Source discipline.** Every card word is a headword of a read Wiktionary entry (or another named source read on the page). A gloss written from memory is not allowed. A word with no readable source is a shortfall listed in `docs/review-queue/sw.md` for a Swahili speaker.
- **Stress.** Swahili stress is penultimate and not marked in writing; the broad `ipa` marks it only if the repo's convention for other languages does (decided in SW-110, recorded here).
- **Stress decision (SW-110, 2026-11-27).** `swahili_ipa` (PR #1750) follows the Spanish and Toki Pona convention: the broad `ipa` marks penultimate stress with ˈ on every word of two or more syllables. A word-initial m or n before a non-prenasalising consonant (mtu, nchi) counts as a syllable but is written as a plain m or n. The 30 existing hand-written cards all differ from the engine, almost only by the missing stress mark; other differences: sw-0007 `ʤ` ligature, sw-0017 dh is `ð`, sw-0021 `sjelewi` is `sieˈlewi`, sw-0022/0023/0029 carry a stray `ː`, sw-0025/0029 `ŋg` is `ŋɡ`, `ɛ` is `e`, `r` is `ɾ`, sw-0027 `tʃo` is `ˈtʃoo`. They are re-derived by the engine in the wave, never edited by hand; the full list is in the PR description.

## 3. Task table

Ids (never reused, ascending inside a task): grammar `sw-0400..0899` (noun-classes 0400, agreement 0500, verb-slots 0600, present 0700, sound-differences 0800, 100 each), word units `sw-1300..3049` (70 per unit in path order: questions 1300, pronouns 1370, family 1440, numbers-1-20 1510, about-me 1580, everyday-verbs 1650, adverbs 1720, quantities 1790, describing 1860, time 1930, location 2000, more-verbs 2070, work 2140, numbers-big 2210, food 2280, groceries 2350, market 2420, directions 2490, transport 2560, body 2630, places 2700, things 2770, home 2840, clothes 2910, animals 2980), sentences `sw-4000..4999`.

| Id | Model | Branch | Spec |
|---|---|---|---|
| SW-110 | Sonnet | `tools/sw-transcribe` (PR to main) | `swahili()` engine, its tests, the `sw` dispatch; check against the 30 existing cards |
| SW-050 | Haiku | none (a report in the scratchpad) | candidate words per planned A1 theme from the kaikki dump, with gloss, part of speech, class and sound; shortfalls named |
| SW-100.. | Haiku (Sonnet specs the grammar tables) | `decks/sw-a1-wave1` | the 5 grammar units and 25 word units with layers; path entries move from `planned` to `decks` in the same commit |
| SW-130.. | Haiku | `decks/sw-a1-wave1` | sentences decks for word units with enough taught words |
| SW-150 | Haiku | rides on the wave | `docs/review-queue/sw.md` rows for every uncertain card |
| SW-160 | Sonnet | `decks/sw-phonetics-wave1` | `sw-phonetics.yaml` and the `sw` entry of `tools/phonetic_languages.yaml`, `derive_phonetic.py sw --bracket-unchanged --write` after the content merges |

## 4. Progress

2026-11-27: audit done, this page written.

2026-11-27 (later): SW-110 merged, #1750 (`swahili_ipa` engine; penultimate stress marked, no syllabic-nasal mark). SW-050 and SW-060 (curated lists, 690 words, all 25 themes full; padded: adverbs, numbers-big, quantities; days of the week dropped as proper nouns) done. Shared branch `decks/sw-a1-wave1` created; workers SW-101 to SW-105 (Haiku, word units) and SW-100 (Sonnet, five grammar units) are building and pushing after every commit. Path edits (SW-120) come last, by the architect's task, so that workers never conflict on `sw-path.yaml`.

## 5. Final state, 2026-11-27

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review: #1750 (main, `swahili_ipa` engine), #1751 on decks-live (25 word units, 5 grammar units with their phrase decks, the path to unit 31, `docs/review-queue/sw.md`, the 30 older cards' `ipa` from the engine), #1753 (main, `sw` registry entry, rules only) and #1754 on decks-live (`decks/sw/sw-phonetics.yaml`, `phonetic` on 771 cards, review rows). The review of #1751 found Swahili time (hours count from 6), numeral agreement, class agreement and invented-gloss errors: all repaired before the merge.

Left for the owner: Swahili speaker review of `docs/review-queue/sw.md` (composed examples throughout, slot-rule verb forms, class and plural ambiguities, the animate agreement of kin nouns, the implosive and syllabic-nasal choices of the narrow IPA); the prenasal `ᵐ ᵑ` decision (the validator's `IPA_RE` rejects them, so prenasals stay as nasal plus stop); sentences decks for the word units (not built: no read source of Swahili sentences); `picture_ask` on question words (the released app rejects it); units 32 to 84 (A2 and B1) and every genre deck, out of scope. Branches `decks/sw-a1-wave1`, `decks/sw-phonetics-wave1`, `tools/sw-transcribe` and `tools/sw-phonetic-registry` are left for the owner to delete.

Lessons: push the shared branch after every worker commit; the dump has translated examples for only a few dozen words, so word-unit examples are composed from verified frames and every one is queued; days of the week are proper-noun entries in the Wiktionary extract; keyword-ranked candidate lists must be curated before building; a path `grammar` topic must equal the deck id suffix; table decks with several rows per verb need distinct lemma keys.

## 6. B1 push, 2026-12-13

Owner orders: second list to B1 (2026-12-13); "Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)" (2026-12-12). Method: words and meanings only from English Wiktionary (kaikki Swahili dump of 2026-12-13), chosen per theme from curated headword lists (plus words frequent in Tatoeba's Swahili sentences), each checked in the dump for a clean everyday first sense; reading and IPA from `tools/transcribe.py sw`, narrow `phonetic` from `tools/derive_phonetic.py`. Grammar tables are the subject or negative-subject concord plus the marker string of the verb's Wiktionary conjugation table (the negative present is copied whole); derived-verb pairs are the verbs Wiktionary marks as passive, applicative or causative of a verb on the path; comparison and reported speech use the Wiktionary entry for `kuliko` and phrases attested in Tatoeba sentences. Sentences are Tatoeba swh-eng pairs whose every word maps to a card. Each PR got one Sonnet review whose blocking findings were fixed.

| PR | What |
|---|---|
| #2073, #2074 | A2/B1 word units 32 to 83 (42 themes, about 1,270 cards) |
| #2076 | the ten A2/B1 grammar units (29 decks: tenses, negation, object markers, imperatives, relatives, comparison, passive, applicative and causative, if and when, reported speech) |
| #2080 | 224 Tatoeba sentences in 41 sentences decks |
| #2081 | top-up of thin units with about 180 common words (Tatoeba frequency) |
| #2082 | `sw-proverbs-1`, 11 proverbs from Wiktionary (genre proverbs, not counted in the culture bar) |

Card id ranges: 5000 to 6999 words, 7000 to 7999 sentences, 8000 to 8999 top-up, 9000 proverbs.

### Shortfalls (not invented)

- Words: 2,305 of the 2,816 planned words to B1 (82 percent; A1 100, A2 76, B1 75) (planned counts left unchanged so the app measure shows the gap). Where the first Wiktionary sense was not the everyday sense and no other sense fitted, the word was dropped (kutupa, kutua, kuhara and others); proper-noun entries (months, Krismasi) are not cards; plural-only and derived-verb entries without a gloss of their own were left out.
- Grammar: the object-marker, relative-forms and imperative decks cover the verbs whose Wiktionary table is complete; the relative forms before the stem (aliye-soma) and the negative relative are not built. Comparison has the four examples Wiktionary gives for `kuliko`.
- Sentences: only those whose every word maps to a card; the resolver was checked by the reviewer, and about 30 mis-mapped or unnatural ones were dropped.
- Culture (72 cards): not built. The only reachable Swahili passages with an English translation are Steere's public-domain "Swahili Tales" (1870), available here only as archive.org OCR text with errors that cannot be repaired from a second source; no page scan or other edition was reachable. Nothing was composed or repaired by guess. The Wiktionary proverbs (11 with a gloss that translates them) are in `sw-proverbs-1`.
- Nothing is checked by a Swahili speaker.

## 7. Completion pass, 2026-12-16

Owner order (2026-12-16): "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba." Computed with the `B1Progress.of` logic from `origin/decks-live` `decks/index.json` (84 path units; A1 mark unit 31, A2 56, B1 83).

### B1Progress before

| Measure | Value |
|---|---|
| Stage | Complete (every unit to B1 written) |
| Planned words to B1 | 2,816 |
| Written words (each unit capped at its plan) | 2,289 (81.3 percent) |
| Grammar topics written | 23 of 23 |
| Culture cards (genre `culture`) | 0 of 72 (0 percent); 11 proverbs in `sw-proverbs-1` are genre `proverbs` and do not count |
| Situations file | none |
| Units short of plan | 39 of 83 (largest gaps: hobbies 34/57, geography 26/51, travel 16/62, cinema 20/62, housing 13/46, verbs-4 29/72, numbers-1-20 13/23) |

### Source check

- Gutenberg search for Swahili returns only "Zanzibar Tales" (Bateman, 1901): English only, no Swahili text, so it cannot make a culture card. Steere's "Swahili Tales" (1870) is reachable only as OCR (see section 6). Culture stays unbuilt; nothing is composed.

### B1Progress after (index regenerated on decks-live, 2026-12-16)

| Measure | Before | After |
|---|---|---|
| Written words to B1 | 2,289 of 2,816 (81.3%) | 2,741 of 2,816 (97.3%) |
| Grammar topics | 23 of 23 | 23 of 23 |
| Culture cards | 0 of 72 | 0 of 72 |
| Situations | none | `sw-situations` (10 situations; Hotel and Doctor are word lists, no phrase cards exist) |

| PR | Base | What |
|---|---|---|
| #2129 | decks-live | `decks/sw/sw-situations.yaml`, ids of real sw cards only |
| #2130 | decks-live | 481 Wiktionary word cards (`sw-10000` to `sw-10480`) in 37 short units, with English layers, `ipa` from the engine and `phonetic` derived |

Each had one Sonnet review (no blocking findings) and green CI. Branches `decks/sw-c-words` and `decks/sw-c-situations` are left for the owner to delete.

### Remaining gaps and exhausted sources

- Words (75 short): travel 48/62, hobbies 48/57, journey 53/62, relationships 45/51, services 45/51, housing 40/46, phone 42/46, cinema 59/62, health 59/62, weddings 49/51, geography 50/51, numbers-1-20 16/23 and numbers-big 12/14 (the missing numerals are multi-word, which the word count does not take; Wiktionary adds only kenda, edashara, thenashara), pronouns 36/39, questions. The remaining Wiktionary headwords fit no theme, have a non-everyday first sense, are Sheng, rare or dated, or are inflected forms with no gloss. Tatoeba swh-eng has no per-word glosses, so it adds no words. Planned counts are unchanged.
- Culture 0/72: Gutenberg holds only English-only "Zanzibar Tales" (Bateman, 1901); Steere's "Swahili Tales" (1870) is reachable only as unrepairable OCR. Exhausted until a clean scan or edition is reachable.
- Dictionary: `dictionaries/sw` is built from Wiktionary; no gaps found in this pass.
- Situations: no phone, school, hotel or doctor phrase cards (no sourced phrases); titles English only.
- Review nits for a Swahili speaker: `sw-10002` rap has no stress mark; loose theme fits (10151 ajinabi, 10172 johari, 10225 kiki, 10433 stani); 10224 kusona and 10435 kuhalisi unverified; 10065 karai gloss repeats itself; weak situation fits sw-2849, sw-0027, sw-6167.

## Culture pass (2026-12-23)

Culture cards 0 to 135 (bar: 72), PR #2374 to `decks-live`, merged with one Sonnet review and green CI: `sw-culture-1` places (32), `-2` food and customs (30), `-3` literature (17), `-4` music (18), `-5` history and peoples (17), `-6` people (21); ids `sw-11000` to `sw-11134`; 12 creators added. Source: swwiki article titles with the first sentence of the linked English Wikipedia article, from the official dumps (the API returned 429). This replaces "Culture 0/72" above.

Not done:

- Proverbs: none added beyond the 11 in `sw-proverbs-1`.
- Recommendations: none added; `decks/recommendations/sw.yaml` already holds 6.
- Skipped items: no Swahili article linked (for example pilau, biryani, dhow, Ebrahim Hussein, Adam Shafi, Wangari Maathai); names the IPA tool cannot read or reads as nonsense (Grace Ogot, Ngũgĩ wa Thiong'o, Remmy Ongala, Diamond Platnumz); broken English first sentence (Fort Jesus, Ruins of Gedi).
- Some names are read by Swahili spelling rules; queued in `docs/review-queue/sw.md`.
- Branch `decks/sw-c-culture` is left if the merge did not delete it.
