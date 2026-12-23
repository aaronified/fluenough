# Deck work queue: Malayalam A1 plan

Status (2026-11-23): owner order: "Do malayalam A1 and then stop. Other languages will be left for next week." Scope is Malayalam (`ml`, tracker #355) to the A1 mark of `ml-path.yaml` only, then stop. No B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations, readings) unless already built. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions and validator traps of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply word for word (read Malayalam for Kannada, `ml` for `kn`, `iso639_3: "mal"`). The shape is that of [Deck-Work-Queue-TA](Deck-Work-Queue-TA.md).

State was read from `origin/decks-live` (371e50d67) with PyYAML over every `decks/ml/**` file and `ml-path.yaml`, and from the old draft PR #1062 (branch `decks/ml-a1`, 2026-11-07).

## 1. Audit

| What | State |
|---|---|
| decks-live | `ml-phrasebook` (20 cards), `ml-first-words` (10), their English layers, `ml-path.yaml` with 118 units, 1 built, rest planned. `alphabet: []`. No script decks, no grammar decks |
| A1 mark | unit 46 (`ml-grammar-future`, `milestone: A1`): 46 units, 686 planned words |
| Draft PR #1062 | "6,324 changed files" is a stale base, not content: the Malayalam part is 107 files (`decks/ml/**` only), card ids `ml-0001..ml-0738`, which extend decks-live's `ml-0001..0030` with the same content for those ids. 689 of 693 cards have a `reading` and broad `ipa` identical to `tools/transcribe.py ml` output (the other 4 are phrasebook cards, below) |
| Decision | Salvage: its `decks/ml/**` is checked out over a fresh branch `decks/ml-a1-wave1` from decks-live (not merged as is; PR #1062 stays a draft and is left for the owner to close). Its `ml-path.yaml` is not taken (old base): the planned-to-built edits are redone on decks-live's path |

### A1 gap, from the path (units 1 to 46)

| What | Units |
|---|---|
| Built on the branch (word units) | 1 to 6, 10 to 17, 24 to 27, 29, 34, 36 to 40, 44, 45 (557 of 686 planned words) |
| Built, grammar | be and have (21), present (22), demonstratives (23), needs (28), likes (32), continuous (35), future (46); their files are `ml-grammar-*` (the present deck is `ml-grammar-present`, the path says `ml-grammar-verb-present`) |
| Script decks built | vowels, consonants, vowel signs, chillu, conjuncts; the path's `alphabet` and units 7 to 9 are not yet edited |
| Grammar, not built | 18 noun forms, 19 conjunctions (8 words), 20 pronoun forms, 30 noun classes, 31 questions, 33 sentences, 41 differences (6), 42 postpositions (2), 43 gender-number (10) |
| Sentences decks built | pronouns, verbs, quantities, describing, more-verbs, food, body, places, things, clothes, animals, noun-forms |
| Sentences decks missing | questions, family, numbers-1-20, about-me, adverbs, time, location, work, numbers-big, groceries, market, directions, transport, home (those with too few earlier words are listed, not forced) |
| Words under plan | pronouns 17 of 33, verbs 15 of 33, adverbs 25 of 50, places 19 of 42, food 47 of 64, things 30 of 39, describing 31 of 40, time 12 of 18, quantities 23 of 30, family 18 of 25, sound-differences 8 of 12, and a few more by 1 to 6 |
| Narrow IPA | no `ml` entry in `tools/phonetic_languages.yaml`, no `ml-phonetics.yaml`, 0 `phonetic` |
| Engine | `malayalam()` in `tools/transcribe.py` exists |

Phrasebook readings to fix (shipped cards, ids unchanged): ml-0015, ml-0021, ml-0022 write `eṉikku` where the engine writes `enikk` (ṉ is wrong for ന്), and ml-0019 writes `śauccālayaṁ` where the engine writes `śaucālayaṁ` (ശൗചാലയം has one ച).

## 2. Task table

Ids reserved (never reused, ascending inside a task): grammar words `ml-0739..0999`, new vocab top-ups `ml-1000..1999`, sentences `ml-3000..3999`.

| Id | Model | Branch | Spec |
|---|---|---|---|
| ML-000 | Sonnet architect (this session) | `decks/ml-a1-wave1` | salvage commit, path edits, one PR to decks-live, CI reading |
| ML-110..118 | Haiku (Sonnet specs the tables) | `decks/ml-a1-wave1` | the 9 grammar units, with their layers; path entries move from `planned` to `decks` in the same commit |
| ML-130 | Haiku | `decks/ml-a1-wave1` | the missing sentences decks, 2 to 3 confusables per card |
| ML-140 | Haiku | `decks/ml-a1-wave1` | top up word units to their planned size; only words with a read dictionary page; shortfalls left are listed |
| ML-150 | Haiku | rides on the wave | review-queue rows (`docs/review-queue/ml.md`) for every uncertain card |
| ML-160 | Sonnet design, then tools | `tools/ml-phonetics` (main), `decks/ml-phonetics-wave1` | registry entry, `ml-phonetics.yaml`, `derive_phonetic.py ml --bracket-unchanged --write` after the content has merged |

## 3. Final state, 2026-11-23

Measured on `origin/decks-live` after #1734: all 46 path units to the A1 mark are built (none planned), 659 planned words in the path's `words:` for built units (planned size 686; shortfalls below), 952 cards in `decks/ml/`, `phonetic` on 947 of them, 164 files under `decks/ml/`. Merged, each with CI green (10 of 10 checks) and one Sonnet review whose blocking findings were fixed first: #1730 (units 1 to 46: the salvage of #1062, 9 new grammar units, 13 new sentences decks, word top-ups, path edits, review-queue rows) and #1734 (narrow IPA: `ml-phonetics.yaml` with 8 rules, `phonetic` on every card with a broad `ipa`); the registry entry is #1732 on main. The old draft #1062 is superseded and left for the owner to close; `decks/ml-a1` and `decks/ml-phonetics-wave1` are left for the owner to delete.

| Left | Why |
|---|---|
| Words under plan | pronouns 23 of 33, adverbs 44 of 50, describing 35 of 40, quantities 29 of 30, time 17 of 18, verbs 32 of 33; the others reached their planned size. Many candidates have no readable dictionary page: each is a row in `docs/review-queue/ml.md` |
| Review queue | rows await a Malayalam speaker (sandhi forms, noun-table exceptions `ml-0467`, `ml-1006`, the glosses written from standard meaning, `ml-3048` direction suffix) |
| Narrow IPA rules | open for a phonetician: voicing of single medial stops, ɐ for every short a, no rule for final ് and ന്റ (needs an engine change); see `ml-phonetics.yaml` |
| After A1 | not started, by the owner's order: A2 and B1, genre decks (culture, proverbs, situations, topics, facts, recommendations, readings), professional. Rerun `derive_phonetic.py ml --bracket-unchanged --write` after any later Malayalam card is added |

## 4. To B1, thin and sourced (2026-12-13)

Owner orders: second list to B1 (2026-12-13); "Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)" (2026-12-12). Method: words and meanings only from the Malayalam entries of English Wiktionary (kaikki dump of 2026-12-13); a word is ranked by its count in Malayalam Wikipedia (tools/wikipedia_frequency.py counts, dump of 2026-12), sent to the theme whose keywords match a whole word of its Wiktionary gloss, and the list of each theme was read and cut by hand (wrong sense, proper names, rare, vulgar, inflected forms, duplicates). Reading and broad IPA from `tools/transcribe.py ml`, `phonetic` from `derive_phonetic.py`. Notes only where Wiktionary gives one (past tense, plural, etymology with transliteration). No examples or sentences (no composed text). Each unit's `words:` is the number of sourced words (the path's planned sizes are below). Ids `ml-4000` up; grammar ids `ml-0774..0999` unused.

| PR | What | State |
|---|---|---|
| #2061 | 19 word units, units 47 to 79 (566 cards) | merged |
| #2062 | 23 word units, units 80 to 116 (569 cards) | CI green, one review fixed |
| #2063 | 10 grammar units (negative, sandhi, past, verb-classes, ordinals, past-more, irregular, imperatives, causative, honorifics) from English Wikipedia "Malayalam grammar" and Wiktionary | CI green, one review fixed |

### Words under plan (planned size, written)

weather 45/30, festivals 40/33, shopping 55/31, illness 50/28, cooking 50/30, school 55/42, hobbies 55/47, chores 45/7, appearance 55/40, phone 45/13, journey 60/32, nature 55/49, workplace 50/26, eating-out 9/1, daily-life 8/6 (A2); geography 50/27, health 60/38, feelings 60/54, news 60/26, opinions 55/23, travel 60/10, services 50/13, government 45/31, technology 55/16, careers 55/15, environment 55/16, agriculture 55/19, cinema 60/9, arts 50/8, history 50/21, weddings 50/14, sports 45/11, relationships 50/38, housing 45/33, emergencies 40/16, law 40/13, abstract-words 60/48. Why: Wiktionary has few Malayalam entries for these themes with an everyday gloss and a Wikipedia count; words with only a rare, literary or proper-name sense were left out.

### Round 2 (2026-12-13)

| PR | What | State |
|---|---|---|
| #2063, #2062 | grammar (10 units) and B1 words | merged |
| #2069 | 15 more grammar units (can-must, comparison, when, before-after, conditional, concessive, reported-speech, indefinites, emphasis, relative-participle, purpose, verbal-participle, compounds, compound-verbs, conjunct-verbs), sourced from the usage lines, suffix and particle entries and etymology lines of the Malayalam entries of English Wiktionary and the aspect table of English Wikipedia "Malayalam grammar" | validator green, one review fixed |
| #2071 | 2 proverb decks (26 cards) from Wiktionary's Malayalam proverb entries, filed as proverbs, not culture | merged |

Passive (unit 114) is written in #2075 from three Tatoeba sentences (720961, 759844, 759892) with their linked English. Units still planned: while (one usable entry in Wiktionary, and one Tatoeba sentence, 759849 "while playing"; fewer than the three entries a unit needs), registers (27 planned words; no source gives register pairs with a stated meaning), pitfalls (nothing sourceable).

### Culture: 0 of 72

The only passages with an English meaning in a source and a Wiktionary entry for every word were proverbs. Dropped: Irayimman Thampi's lullaby "Omanathinkal Kidavo" (Malayalam and A. H. Fox Strangways's public-domain English of 1914 read on en.wikipedia; every line has compounds with no Wiktionary entry), proverbs whose words have no entry or whose gloss is not a meaning. Not reached: Kumaran Asan, Vallathol, Kerala Varma, Swathi Thirunal, the Kerala anthem (Wikimedia rate limits); the Gundert Pazhancholmala (1845, Malayalam only) because archive.org download hosts are blocked. To finish culture the owner would have to allow either composed English renderings of sourced Malayalam verse, or glosses for words Wiktionary lacks.

### Round 1 gaps (superseded by round 2 above where the unit is now written)

| Units | Reason |
|---|---|
| comparison, conditional, concessive, can-must, purpose, reported-speech | the sources give only romanised suffixes, no Malayalam-script forms; Wiktionary has no entries for the spelled forms |
| passive | one romanised form, no Wiktionary entry |
| relative-participle | the article covers only the adjectival -a |
| verbal-participle, compound-verbs, pitfalls, conjunct-verbs, when, registers, before-after, while, indefinites, emphasis, compounds | no sourced Malayalam material found (compounds: four samasam names, no examples) |

The noun-forms table lists every new noun in `applies_to.except` (Wiktionary has a declension table for about 430 nouns only, so rows would have to be written by hand).

### Culture decision (owner rule via the parent, 2026-12-13)

Only published public-domain English renderings with their source and rights basis may be used; no renderings or glosses written by the builder. Thampi's "Omanathinkal Kidavo" (Fox Strangways, 1914) still cannot be built: every line has compounds with no Wiktionary entry, and a card's every word needs a base with a gloss. No other culture item has a published public-domain English rendering that was reachable, so culture stays 0 of 72 and the four units while, registers, pitfalls and the verse culture decks are the exact gap.

## 5. Completion pass (owner, 2026-12-16)

Definition (owner, 2026-12-16): "Complete = Wiktionary + Tatoeba maximum, or B1 + culture, whichever is smaller." Measured on `decks/ml/ml-path.yaml` of decks-live before the pass: 3 of 118 path units unwritten up to B1 (pitfalls, registers, while), 1794 of 1821 planned words (98.5%), stage beta.

| PR | What | State |
|---|---|---|
| #2110 | Units while (2 Tatoeba sentences), registers (9 spoken/standard pairs, 13 word cards) and pitfalls (21 misspelling pairs); all three path units now written | merged, CI green, one review: no blocking findings |
| #2111 | `ml-situations.yaml`, 13 sheets, 17 new sourced cards in `ml-help` (7 Wiktionary greetings, 11 Tatoeba sentences; ml-6035 dropped from the emergency sheet in review) | merged, CI green, one review fixed |
| #2119 | `decks/creators/ml.yaml` (30 creators, 4 eras) and `decks/recommendations/ml.yaml` (17 works; Nirmalyam and Thoovanathumbikal dropped in review for unsuitable quiz questions), from English and Malayalam Wikipedia and Wikidata | merged, CI green, one review fixed |

### Remaining gaps and why they are exhausted

| Gap | Sources tried | Why exhausted |
|---|---|---|
| Registers words 13 of the planned 27 | Wiktionary Malayalam (kaikki dump 2026-12-16): every sense tagged colloquial, informal, formal, literary or worded "form of / pronunciation of / respectful" | Only about 30 such senses exist; the rest are dialect-only, rare, number variants or already cards elsewhere |
| While unit has 2 sentences | Tatoeba: all 884 Malayalam sentences (825 with English), searched for "while", ിനിടെ, ുമ്പോൾ, കൊണ്ടിരിക്ക; Wiktionary glosses | Only 716629 and 759849 have an English "while" |
| Culture shelf 0 of 72 text passages | Wiktionary (every word of a quoted passage needs a base), Wikisource Malayalam, Gutenberg, English Wikipedia (Thampi's lullaby with Fox Strangways 1914 was dropped: compounds without Wiktionary entries) | A passage card needs a gloss for every word and an English rendering that is published, not written here; none exists for the reachable texts. Non-text culture is built instead: creators and recommendations (#2119) |
| Portraits and posters | `tools/fetch_culture_media.py --lang ml --wait-rate-limit`, five runs | Wikidata maxlag and HTTP 429 stopped every run before the first image. Rerun later: `python3 tools/fetch_culture_media.py --lang ml --wait-rate-limit --api-interval 3 --download-interval 4` |
| Creators and works dropped for conflicting dates | English Wikipedia vs Wikidata | Cherusseri, M. S. Baburaj, G. Devarajan, Melpathur, Fazil, Hariharan; films Chemmeen, Elippathayam, Kodiyettam, Mathilukal, Piravi (year conflicts) |
| Situations sheets taxi, rail, traffic, bank, school and work have 2 phrases each | Tatoeba, Wiktionary phrase entries | No further sourced phrases |
| Dictionary | not in scope here | Handled by the dictionary session |
| Words under plan (section 4) | Wiktionary | Unchanged: no further everyday entries with a gloss |

## 6. Computed B1Progress (2026-12-17)

Computed with the logic of `B1Progress.of` (`lib/core/decks/language_catalog.dart`) over `decks/index.json` of decks-live (native `en`; units up to the B1 mark, unit 117 of 118; A1 mark unit 46, A2 unit 80).

| Measure | Before the 2026-12-16 pass (section 5) | Now |
|---|---|---|
| Stage | beta (3 units unwritten up to B1) | Complete (every unit up to B1 written) |
| Planned words up to B1 | 1794 of 1821 (98.5%) | 1804 of 1821 (99%, `percent` floors to 99) |
| Grammar topics taught | not recorded | 62 of 62 |
| Units written | 115 of 118 | 118 of 118 |
| Culture (genre `culture` cards, core shelves) | 0 of 72 | 0 of 72 (52 cards are genre `proverbs`, which the measure does not count) |
| Situations | none | 13 sheets, one file; `post` is the only icon unused (it shares a sheet with `bank`, which is used) |

Words under plan, unit by unit (written of planned): questions 11 of 12, pronouns 22 of 23, numbers-1-20 19 of 20, registers 13 of 27. No other unit is short. The planned sizes in the path are unchanged.

By the owner's 2026-12-16 definition ("Wiktionary + Tatoeba maximum, or B1 + culture, whichever is smaller") the course is at its sourced maximum: the only short measures are the 17 words above and culture. Stage Complete holds on the app's measure; the 99% word share and the 0 of 72 culture bar are the open shortfalls, both bounded by sources.

| Check on 2026-12-17 | Result |
|---|---|
| Wikisource Malayalam API | HTTP 429 (rate limited), as in section 4 and 5 runs |
| English Wiktionary API (title query) | HTTP 400 on the probe; kaikki.org reachable |
| Culture | no new public-domain English rendering with translator, year and rights found beyond Fox Strangways 1914 (Thampi), already dropped for compounds without Wiktionary entries |
| Dictionary | handled by the dictionary session; nothing new here |
| Rerun when limits lift | `python3 tools/fetch_culture_media.py --lang ml --wait-rate-limit --api-interval 3 --download-interval 4`; Wikisource Malayalam texts with published English translations, each with translator, year and rights recorded |

Retry 2026-12-17 (after a cross-session request to retry culture with throttling): three backoff attempts per host with a descriptive User-Agent. Wikisource (ml, en) answered 429 on all but one request, and the one 200 was followed by 429 on the next query; Wikimedia Commons answered 200; Gutenberg answered 200 but lists no Malayalam text with a published English translation reachable by search; gutendex.com is not allowed by the network policy. No public-domain Malayalam passage with a published English rendering (translator, year, rights) could be read, so culture stays 0 of 72. Retry when the Wikimedia limit lifts, starting with Wikisource Malayalam pages that link a published English translation.

## 7. Culture pass (2026-12-23)

Culture is now 107 cards (bar: 72), decks `ml-culture-1` to `ml-culture-6` (ids `ml-7000` to `ml-7106`), merged in #2373 with CI green and one review (no blocking findings). This replaces the "0 of 72" in sections 4 to 6.

| Item | Detail |
|---|---|
| Method | Each card is a Malayalam Wikipedia article title (mlwiki dump of 2026-12-01, `langlinks` and `page`); the English is the first sentence of the linked English article (enwiki multistream dump of 2026-12-03). Nothing written by the builder |
| Source host | dumps.wikimedia.org, after the Wikipedia API answered 429 (owner approval of the dumps, 2026-12-22) |
| Edits to source text | Initials are written without full stops, so the validator does not read them as sentence breaks |
| Already present | proverbs (#2071), creators and recommendations (#2119) |
| Left | 4 rows in `docs/review-queue/ml.md` (ml-7016, ml-7027, ml-7033, ml-7091) |
