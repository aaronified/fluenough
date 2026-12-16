# Deck work queue: Russian A1 plan

Status (2026-11-28): owner orders: "A1 only, one at a time." and "Do all of them one by one." (Italian and German done; Russian next, then Greek, Polish). Scope is Russian (`ru`, tracker #365) to the A1 mark of `ru-path.yaml` only, then stop (second-list languages other than Classical Sanskrit and Tamil go to A1 only, owner 2026-11-20; one language session at a time, owner 2026-11-17). No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language (Ukrainian is a separate language: not reused, not started). Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions and validator traps of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply word for word (read Russian for Kannada, `ru` for `kn`, `iso639_3: "rus"`). The shape is that of [Deck-Work-Queue-DE](Deck-Work-Queue-DE.md) and [Deck-Work-Queue-IT](Deck-Work-Queue-IT.md), with the script units of [Deck-Work-Queue-KO](Deck-Work-Queue-KO.md).

State was read from `origin/decks-live` (PyYAML over `decks/ru/**` and `decks/ru/ru-path.yaml`) and from main's `tools/` and `assets/languages.yaml` on 2026-11-28.

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ru`, `iso639_3: rus`, Русский, script `cyrillic`, family `slavic`, TTS `ru-RU`, icon Ру |
| decks-live | `ru-phrasebook` (cards `ru-0011..`), `ru-first-words` (10 cards `ru-0001..0010`), their English layers, `decks/ru/ru-path.yaml` with 88 units: unit 1 built (10 words), 87 planned, `alphabet: []`, genders `m f n`; no script decks, no facts file, no `docs/review-queue/ru.md` |
| A1 mark | unit 33 (`ru-animals`, `milestone: A1`): 32 units still to build (2 to 33): 25 theme units and 7 grammar or script units |
| Units to A1 | 2 grammar sound-differences (and stress), 3 questions, 4 pronouns, 5 family, 6 numbers-1-20, 7 script letters (`cyrillic-letters`), 8 script reading-and-spelling, 9 about-me, 10 everyday-verbs, 11 adverbs, 12 quantities, 13 describing, 14 grammar gender, 15 time, 16 location, 17 more-verbs, 18 work, 19 grammar present-tense, 20 numbers-big, 21 food, 22 groceries, 23 market, 24 grammar cases-1 (nominative, accusative, prepositional), 25 directions, 26 transport, 27 body, 28 places, 29 grammar be-verb, 30 things, 31 home, 32 clothes, 33 animals |
| Engine | none: no `ru` branch in `tools/transcribe.py`, no `ru` in `tools/phonetic_languages.yaml`, no `ru-phonetics.yaml`, 0 `phonetic`. Existing `ipa` and `reading` (BGN/PCGN style, soft sign `'`, `ya`, `yu`) are hand-written; stress is not marked in `target` |
| Sources | kaikki.org Russian dump and en.wiktionary pages (CC BY-SA 4.0, one item per source); no NC source (owner) |

## 2. Findings that shape the plan

- **Engine first.** Every card's `ipa` is written by the repo's tools, never by hand (owner, 2026-10-30). RU-110 adds `russian_ipa()` (and the reading transliteration, keeping the repo's existing scheme unchanged) to `tools/transcribe.py` with the `ru` dispatch; the existing cards are checked against it and a disagreement becomes a review-queue row, never a silent edit. Russian stress is lexical: the engine takes a stressed-form hint (as German and Italian) and a Wiktionary hint pass runs over every card; vowel reduction (akanye, ikanye), palatalisation and final devoicing are rules.
- **Script units.** Unit 7 (the letters) and unit 8 (reading and spelling) are script units: the path's `alphabet:` list names the script decks, as Korean's.
- **Nouns** carry gender (`m`, `f`, `n`) and, where the stem changes, a note; **verbs** give the aspect partner where a read source gives it. Stress is shown from a read source on every word.
- **Source discipline.** Every card word is a headword of a read Wiktionary entry. A gloss written from memory is not allowed. Unverifiable rows go to `docs/review-queue/ru.md`.
- **Sentences.** Build them only from taught words and frames that can be cited; state the source of every grammar table row. Grammar units use only words earlier on the path teach.

## 3. Task table

Ids (never reused, ascending inside a task; highest in use `ru-0031` at the start): script `ru-0300..0399`, grammar units `ru-0400..0999` (60 per unit in path order), word units `ru-1300..3049` (70 per unit in path order), sentences `ru-4000..4999`.

| Id | Model | Branch | Spec |
|---|---|---|---|
| RU-110 | Sonnet | `tools/ru-transcribe` (PR to main) | `russian_ipa()` engine with stress hint, tests, the `ru` dispatch; check against the existing cards; registry entry |
| RU-050 | Haiku | none (a report in the scratchpad) | candidate words per planned A1 theme from the kaikki dump: gloss, pos, gender, stressed form, aspect partner; shortfalls named |
| RU-070 | Haiku | `decks/ru-a1-wave1` | script decks (letters, reading-and-spelling) and layers; path `alphabet` |
| RU-100.. | Haiku (Sonnet specs the grammar tables) | `decks/ru-a1-wave1` | the grammar units and 25 word units with layers; path entries move from `planned` to `decks` in the same commit |
| RU-150 | Haiku | rides on the wave | `docs/review-queue/ru.md` rows for every uncertain card |
| RU-160 | Sonnet | `decks/ru-phonetics-wave1` | `ru-phonetics.yaml`, the `ru` entry of `tools/phonetic_languages.yaml`, `derive_phonetic.py ru --bracket-unchanged --write` after the content merges |

## 4. Progress

2026-11-28: audit done, this page written; RU-110 and RU-050 launching.

2026-11-28: RU-110 merged, #1764 (`russian_ipa` engine with stress hint; reading scheme of the existing cards kept; the review found no blocker, five nits fixed). RU-050 done (724 candidates, 25 themes). Shared branch `decks/ru-a1-wave1`: the Sonnet builder RU-100 wrote the 2 script and 5 grammar units; Haiku workers ru1 to ru5 wrote the 25 word units (five each). Five units were lost to stale-index pushes by concurrent workers and restored from history; the architect did the path edits and the review queue last.

## 5. Final state, 2026-11-28

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review: #1764 (main, engine), #1766 (main, validator: Cyrillic is a Russian core's own script, and a combining acute inside a Cyrillic word keeps the word in one run, so stress-marked words in notes with a reading pass), #1765 on decks-live (4 Cyrillic script decks, 5 grammar units with word and sentences decks, 25 word units, the path to unit 33 with `alphabet` and the A1 milestone, `docs/review-queue/ru.md`) and #1767 (decks-live, `decks/ru/ru-phonetics.yaml`, 15 rules, `phonetic` on 876 cards). 878 cards in 48 core files. The review of #1765 found wrong glosses (закрыть, платье, ручка, раковина and about 16 more), composed examples with wrong English (mass nouns, comma-joined glosses), ten nouns without gender, wrong aspect partners (сидеть, лежать, носить, класть and others), a wrong IPA in a script note and a doubled Cyrillic word; all repaired before the merge. The review of #1767 found nothing blocking.

Left for the owner: Russian speaker review of `docs/review-queue/ru.md` (composed `Это <noun>` examples throughout, stress where the source gave none, glosses added by the builders, the engine's reduction and the narrow rules); main's comment in `tools/phonetic_languages.yaml` still says the rules file is not yet written (a one-line follow-up); the 30 older phrasebook and first-words cards still carry hand-written `ipa` (12 differ from the engine: стоит, здравствуйте, не, или and others; listed in #1764); sentences decks for word units; units 34 to 88 (A2 and B1) and every genre deck, out of scope. Word units are under their planned sizes in pronouns, adverbs, quantities, food, places, things and clothes where the Wiktionary extract limited them. Branches `decks/ru-a1-wave1`, `decks/ru-phonetics-wave1`, `tools/ru-transcribe` and `tools/validate-cyrillic` are left for the owner to delete.

Lessons: several Haiku workers sharing one branch each committed from a stale index and deleted other workers' files; five units had to be restored from history (a worker should commit on a private index and push a one-parent commit, as two did, or the architect should check the tree after every push); the validator did not know Cyrillic as a Russian core's own script nor a combining acute in a word, so any language with stress marks needs that checked before the first wave; the candidate report's `stressed` fields had truncated or doubled forms (колено, заяц, компьютер) and some glosses were of the wrong sense (a fifth of the review's blocking findings): the builders must read the entry's learner sense; a rerun of Deck CI re-reads main's tools, so rerun after a tools PR merges.

## 6. To B1, thin and sourced (2026-12-13)

Owner orders: second list to B1 (2026-12-13); "Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)" (2026-12-12). Method as for Italian ([Deck-Work-Queue-IT](Deck-Work-Queue-IT.md), section 6): lemmas and glosses only from the Russian entries of English Wiktionary (kaikki dump of 2026-12-13), ranked by OpenSubtitles 2018 frequency, assigned to a theme by Wiktionary category or head-gloss keyword, curated by a Sonnet pass (selection only, glosses copied from the entry), then reviewed once. Stress, gender, genitive and plural and the aspect partner are Wiktionary's; `ipa` is the course engine (`russian_ipa`) given Wiktionary's stressed form; `phonetic` is derived by the `ru` rules. No examples. Grammar forms are Wiktionary's conjugation and declension tables; rules are paraphrased from the English Wikipedia page "Russian grammar".

| PR (decks-live) | What | State |
|---|---|---|
| #2087 | 40 A2/B1 word units (34 to 87), 1,377 cards, ids ru-5000 up | merged; CI green, one review, fixes applied (wrong senses, plural-only nouns, slang, duplicates dropped) |
| #2090 | 11 grammar units: cases 2, past, aspect, imperatives, future, comparison, verbs of motion, numerals, participles, conditional, relative words | merged; CI green, one review, fixes applied |
| #2091 | 82 proverbs in 3 decks (ids ru-8500 up) from Wiktionary's Russian proverb entries | merged; CI green, one review, fixes applied (function-word meanings, wrong-sense bases, vulgar and misglossed cards dropped) |
| #2093 | `daily-life` word unit, 11 words, plus a grammar fix to every verb note ("Its perfective is ...") | merged; CI green, one review, fixes applied |

### Shortfalls (not invented)

- Words: 37 of 41 built units are under their planned size (1,377 of 2,092 planned words). Smallest: careers 8 of 56, environment 12 of 56, festivals 13 of 41, weddings 15 of 51, travel 17 of 62, services 18 of 51, shopping 19 of 57, cinema 21 of 62. Wiktionary's first-sense glosses rarely carry the theme and most core words are A1 cards. `daily-life` has 11 words (#2093).
- Grammar still planned: `ru-grammar-reported-speech` (no source read that states the rules and gives forms).
- Plural-only nouns (усы, штаны, шахматы and others) dropped: the format needs a gender and a singular. Slang, archaic and ambiguous words dropped on review.
- Proverbs: 82 of the 140 Wiktionary Russian proverb entries (58 left out: a word with no Wiktionary entry or stress, hyphenated words, vulgar, synonym-only or doubtful glosses). Per-word meanings are the first usable Wiktionary sense of the dictionary form; a few homograph senses may still be loose.
- Culture: 0 of 72 (the app measure's culture bar). Needs a public-domain English translation aligned to the Russian original with translator, year and rights basis; none was reached and aligned in this session (Wikisource and Gutenberg texts of Pushkin, Chekhov, Gogol, Tolstoy would be the sources). Creators, recommendations and situations not built.
- Not checked by a Russian speaker. Known reading inconsistencies for vowel plus е (приезд vs поездка, переезд) and `-ее` (будущее); the engine writes non-Russian diphthongs in some loanwords (соус, шоу, раунд, аудио), which were dropped rather than hand-edited: engine follow-up.

### State at the end of round 1 (2026-12-13)

88 path units; 87 written, 1 planned (`ru-grammar-reported-speech`, no source). 1,388 words in 41 word units to the B1 mark against 2,092 planned (37 units under their planned size; the path's `words:` keeps the planned counts so B1Progress shows the gap, restored in #2094), 11 grammar units, 82 proverbs. Culture shelf 0 of 72. Open for the owner or a later round: Russian-speaker review; a reachable, aligned public-domain English translation for culture; engine fixes (чш cluster, geminate зж, diphthongs in loanwords); branches `decks/ru-b1-words`, `decks/ru-b1-grammar`, `decks/ru-b1-culture`, `decks/ru-b1-daily` to delete.

### Culture round (2026-12-13)

| PR (decks-live) | What | State |
|---|---|---|
| #2096, #2098 | 5 culture cards: Anna Karenina part 1 ch. 1 and The Lady with the Dog ch. 1 (Russian from Russian Wikisource, English from Constance Garnett as on Project Gutenberg #1399 and #13415, cut as published), creators for Tolstoy and Chekhov | merged; one review, fixes applied. #2096 was merged with validate red (a word twice in bases by case); #2098 fixed it, CI green |

Culture total: 5 of 72. Sentence-level yield from prose is low (about 6 of 16 aligned sentences): Wiktionary's dump lacks entries for many inflected forms and for names, and every word of a card needs a lemma and a sourced meaning. Not yet tried: Krylov fables (Russian from ru.wikisource, English from an existing translation), Pushkin and Lermontov with Wikisource translations, Gogol, Turgenev, Dostoevsky (Garnett), and non-text culture (films, music, art, architecture, cuisine, festivals) from Wikipedia and Wikidata.

## 7. Completion pass (2026-12-16)

Owner definition (2026-12-16): "Complete = Wiktionary + Tatoeba maximum, or B1 + culture, whichever is smaller." Only existing sourced material; never composed content or own translations. The planned `words:` counts in `ru-path.yaml` stay unchanged.

### Audit against the app measure (`B1Progress`, decks-live, 2026-12-16)

| Part | State | Gap |
|---|---|---|
| Words to B1 | 1,388 of 2,092 planned (about 66 percent) | 704; 37 of 41 word units under plan (careers 8/56, environment 12/56, festivals 13/41, weddings 15/51, travel 17/62, services 18/51, shopping 19/57, cinema 21/62, emergencies 17/41 and others) |
| Grammar topics | 87 of 88 units written | `ru-grammar-reported-speech` (no source read that states the rules with forms) |
| Culture | 5 of 72 cards | 67; Krylov, Pushkin, Lermontov, Gogol, Turgenev, more Tolstoy and Chekhov not yet tried |
| Stage | beta (the reported-speech unit is before the B1 mark) | |

### Rounds and sources tried

All PRs target decks-live, each with CI green and one Sonnet review (blocking findings fixed on the branch).

| PR | What |
|---|---|
| #2112 | 354 top-up words (ids ru-8700 up, ru-7000..7056; three cards dropped on review: рак, глава, пример) |
| #2113, #2114, #2118 | 71 culture cards: Chekhov and Anna Karenina (Garnett, Gutenberg), Turgenev, Dostoevsky, Pushkin (Keane 1894), 14 Wikipedia name cards with revision ids (CC BY-SA); culture is 76 of 72 |
| #2122 | 274 top-up words from Wiktionary topic labels and Tatoeba counts (ids ru-7100..7377) |
| #2123 | `ru-grammar-reported-speech` (rules from Wikipedia "Indirect speech" and Wiktionary что, чтобы, ли; 14 sentences, 13 Tatoeba CC BY 2.0 FR and one Wiktionary example) |
| #2120 | `ru-situations.yaml`, 10 sheets from existing cards (English titles only; a Cyrillic title was rejected without a transliteration) |

### State after the pass (2026-12-16, own script, not the app)

Words to B1: about 2,004 of 2,092 planned (about 96 percent; the path's `words:` are unchanged). Grammar: 88 of 88 units written, none planned. Culture: 76 cards (bar 72, full). Situations: 10 sheets.

### Remaining gaps and why

- Words short of plan: travel 18, weddings 16, environment 15, festivals 14, cinema 10, shopping 8, hobbies 4, phone, services and agriculture 1 each. Sources tried: OpenSubtitles frequency (round 1), Wiktionary topic and category labels plus gloss keywords ranked by Tatoeba counts (round 2). Exhausted: remaining senses are off-theme, have no stress in the entry, or are plural-only; names and glosses are not composed.
- Culture beyond 76: not needed for the bar. Krylov (Ralston's verse does not align by sentence), Gogol and Lermontov (Gutenberg translations found, not aligned), Notes from Underground, Bezhin Meadow, Mumu (found, not aligned): left, bar met. Wikipedia and Wikidata APIs rate-limited (429); raw pages used.
- Reported speech: no ли or чтобы examples (neither is a lemma on the path before the unit and every Wiktionary example has off-path words); rules given in prose.
- Situations: doctor, traffic, rail, hotel, post-bank and emergency have no real phrase cards (generic phrasebook phrases plus words); needs sourced phrase cards.
- Dictionary: a separate session handles dictionary packs; no gap noted here.
- Open for the owner: Pushkin cards cite Keane 1894 with no translator death year; the что cards of the reported-speech unit ref the "what" pronoun card; no Russian speaker has checked anything.
