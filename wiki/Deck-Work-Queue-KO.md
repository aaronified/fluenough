# Deck work queue: Korean A1 plan

Status (2026-11-26): owner order: "Resume the deck work". Scope is Korean (`ko`, tracker #379) to the A1 mark of `ko-path.yaml` only, then stop (second-list languages other than Classical Sanskrit and Tamil go to A1 only, owner 2026-11-20; one language session at a time, owner 2026-11-17). No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply to every task; the conventions and validator traps of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply word for word (read Korean for Kannada, `ko` for `kn`, `iso639_3: "kor"`). The shape is that of [Deck-Work-Queue-SAT](Deck-Work-Queue-SAT.md), [Deck-Work-Queue-ML](Deck-Work-Queue-ML.md) and [Deck-Work-Queue-TA](Deck-Work-Queue-TA.md).

State was read from `origin/decks-live` with PyYAML over every `decks/ko/**` file and `ko-path.yaml`, and from `origin/main`'s `tools/` and `assets/languages.yaml` (2026-11-26).

## 1. Audit

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ko`, `iso639_3: kor`, script `hangul`, tts `ko-KR`, icon 한 |
| decks-live | 28 files in `decks/ko/`: `ko-phrasebook` (19 cards), `ko-first-words` (12), `ko-sound-differences` (16), `ko-questions` (16), `ko-addressing` (20), the three Hangul script decks (vowels 10, consonants 18, compound vowels 11), sentences decks for sound-differences, questions, addressing (6 each), three reading decks (no cards of their own), `ko-sounds` (kind `sounds`, 0 cards), their English layers, `ko-path.yaml`. 140 card ids in `ko-0001..ko-0158` |
| Path | 136 units: 1 to 7 built (phrasebook and first words, sound differences, questions, addressing, the three Hangul decks), 8 to 136 planned; `alphabet` lists the three Hangul decks; no facts file, no `docs/review-queue/ko.md` |
| A1 mark | unit 45 (`ko-help`, `milestone: A1`): 45 units; 38 still to build: 23 word units (about 730 planned words), 14 grammar units, 1 script unit (`ko-hangul-batchim`, unit 8) |
| Units to A1 | 8 batchim (script), 9 pronouns, 10 family, 11 numbers-1-20, 12 about-me, 13 everyday-verbs, 14 adverbs, 15 quantities, 16 describing, 17 time, 18 location, 19 more-verbs, 20 grammar sound-changes-1 (liaison, nasalisation), 21 copula, 22 topic-subject (은/는, 이/가), 23 object-place (을/를, 에, 에서), 24 haeyo-present, 25 negation, 26 isseoyo (있어요, 없어요), 27 demonstratives, 28 more-particles, 29 work, 30 numbers-big, 31 counters, 32 loanwords, 33 market, 34 groceries, 35 food, 36 past, 37 transport, 38 directions, 39 want (-고 싶어요), 40 body, 41 places, 42 home, 43 requests (-(으)세요, -아/어 주세요), 44 future (-(으)ㄹ 거예요, -(으)ㄹ까요), 45 help (A1) |
| Engine | `korean()` in `tools/transcribe.py` gives the Revised-Romanization reading only (liaison, nasalisation, ㄹ and ㅎ changes; tensing not written); **it returns an empty `ipa`**. No Korean card has a broad `ipa` (the build-deck skill's "no ipa in the existing Korean cards" predates the owner's 2026-10-30 rule). No `ko` entry in `tools/phonetic_languages.yaml`, no `decks/ko/ko-phonetics.yaml`, 0 `phonetic` on any card. So the engine is incomplete: KO-110 (a main PR) comes first |
| Readings | the 140 existing cards write RR as the engine does (spot-checked: `hangugeo`, `jota`, `gwaenchanta` bases); an example sentence's `bases[].reading` is the engine's reading of the dictionary form |
| Review queue | `docs/review-queue/ko.md` does not exist; created by KO-150 |
| Sources reachable | kaikki.org Korean dump (answers 200); en.wiktionary pages; ko.wiktionary; Wikimedia sites need a polite client and back-off. Nothing from an NC source (owner) |
| Licence | Wiktionary text is CC BY-SA 4.0 (compatible, one item per source) |

## 2. Findings that shape the plan

- **IPA is an engine job.** `ipa` and (later) `phonetic` are written by tools only (CLAUDE.md, owner 2026-10-30). KO-110 extends `korean()` with a broad phonemic `ipa` (Seoul standard; sources named in its docstring: Wikipedia "Korean phonology", Wiktionary's Korean pronunciation pages) and adds the `ko` registry entry (measured on the kaikki Korean dump: rules-only unless its forms agree with the broad `ipa`). The Korean cards that exist then get `ipa` in the same wave (patch the field only, no other edit, rule 8 of AGENTS.md).
- **Hangul script units.** Three are built; unit 8 `ko-hangul-batchim` (the seven final sounds and linking) is the last A1 script unit. Hanja are not taught (#379).
- **Stem-changing verbs** (크다/커요, 쓰다/써요, ㅂ/ㄷ/ㅅ/르 irregulars): the validator warns of them; a card whose base changes its stem says so in its note and names the base. Avoid in early units; the planned verb units are checked by their builder against the guide.
- **Polite -요 only.** haeyo-che is used through A1; formal and casual are A2.
- **Source discipline.** Every card word is a headword of a read Wiktionary entry (kaikki Korean dump or the page). A gloss or reading written from memory is not allowed. A word with no readable source goes to `docs/review-queue/ko.md` as a shortfall, never invented. Example sentences use only taught words or the engine's bases, each word with a `bases` entry.
- **Grammar units** (particles, copula, -아/어요, negation, past, future, requests, counters): taught from sources read to the page (Wikipedia and Wiktionary appendices; the public-domain grammars of Ross and Underwood/Gale are not needed for A1). A table row that cannot be checked is left out and queued.

## 3. Task table

Ids (never reused, ascending inside a task; highest in use `ko-0158`): script `ko-1000..1299`, grammar words `ko-0400..0999`, new vocab `ko-1300..2999`, sentences `ko-3000..3999`.

| Id | Model | Branch | Spec |
|---|---|---|---|
| KO-110 | Sonnet | `tools/ko-transcribe` (main) | broad `ipa` in `korean()` with tests, the `ko` registry entry; check against the existing 140 cards; a disagreement is a review-queue row, never a silent edit |
| KO-050 | Haiku | none (a report) | candidate words per planned A1 theme from the kaikki Korean dump (gloss, part of speech, polite form); shortfalls named |
| KO-070 | Haiku | `decks/ko-a1-wave1` | `ko-hangul-batchim` script deck and layer; path `alphabet` and unit 8 edit |
| KO-100.. | Haiku (Sonnet specs the tables) | `decks/ko-a1-wave1` | the 14 grammar units and 22 word units, with layers; path entries move from `planned` to `decks` in the same commit |
| KO-130.. | Haiku | `decks/ko-a1-wave1` | sentences decks for word units with enough taught words |
| KO-140 | Haiku | `decks/ko-a1-wave1` | `ipa` patched onto the 140 existing cards (after KO-110 merges) |
| KO-150 | Haiku | rides on the wave | `docs/review-queue/ko.md` rows for every uncertain card |
| KO-160 | Sonnet | `decks/ko-phonetics-wave1` | `ko-phonetics.yaml`, `derive_phonetic.py ko --bracket-unchanged --write` after the content merges |

## 4. Progress

2026-11-26: audit done, this page written.

Merged, each with CI green and one Sonnet review: #1738 (KO-110: `korean()` returns a broad `ipa`, `ko` registered rules-only, on main); #1739 on decks-live (batchim script deck, 23 word units with sentences decks, 30 grammar decks for the 14 grammar units, broad `ipa` on the 140 existing cards with 6 reading typo fixes, `docs/review-queue/ko.md`, `loanwords` theme); #1749 on decks-live (`ko-phonetics.yaml`, 26 rules, `phonetic` on 993 cards).

## 5. Final state, 2026-11-27

A1 stops here by the owner's order: path units 1 to 45 are all written (45 of 45); 995 cards in `decks/ko`, about 790 of them word cards, 30 grammar decks, `ipa` and `phonetic` on 993. Word units are under their planned sizes where the Wiktionary extract, duplicate cards across units or untaught example words limited them (pronouns 10 of 20, work 24 of 35, loanwords 21 of 30, numbers-big 19 of 35); no card is written from memory.

Left for the owner and later work:

- Korean speaker review of `docs/review-queue/ko.md`; a Korean phonetician for the narrow rules (ㅎ allophones, aspirated initial ㅅ, ɐ for ㅏ).
- Engine gap in `tools/transcribe.py` (a main PR): a coda ㅅ ㅆ ㅈ ㅊ ㅌ ㅍ ㄲ ㅋ before ㅎ is written as plain k/t/p + h in the broad `ipa` (따뜻하다); 값 reads `gapt`, 색깔 `saekkkal`; ㄼ in 밟다. The narrow rule repairs the narrow form only.
- Built decks (`ko-first-words` and others) still use 좋다, 뜨겁다, 차갑다 and similar as plain bases though they are now cards; the Sino-Korean 이, 사, 오, 팔 are not taught as number cards (they collide with existing syllable cards), so 십오 and 십팔 lack their unit digits; 어제, 두세, 한두 and the Sino numerals 일 to 이십 have no examples (no counters or past tense taught yet); 112 and 119 emergency numbers need a read source.
- No facts file, no genre decks, no A2/B1 (not in scope).

## 6. B1 push, 2026-12-13

Owner orders: second list to B1 (2026-12-13); "Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)" (2026-12-12). Method: words and meanings only from English Wiktionary (kaikki Korean dump of 2026-10-30), chosen per theme from a curated headword list, each checked against the dump for a clean everyday gloss; reading and IPA from `tools/transcribe.py ko`; no examples, no composed sentences; narrow `phonetic` from `derive_phonetic.py`. Grammar decks copy every form from the Wiktionary conjugation table of the verb or adjective and gloss the ending from its Wiktionary entry.

Open pull requests to `decks-live`, each CI green and with one Sonnet review whose blocking findings were fixed:

| PR | What | Cards |
|---|---|---|
| #2065 | A2 word units 46 to 88 (24 units) | 916 |
| #2066 | A2 and B1 word units 89 to 134 (31 units, three new themes `religion`, `mimetic-words`, `sino-korean-words`) | 875 |
| #2067 | Grammar units 47, 52, 55, 59, 75, 84, 94, 98, 103 (17 decks, 15 lemmas each) | 255 table rows |

Card id ranges used: 5000 to 5999 (#2065), 6000 to 6999 (#2066).

### Shortfalls (not invented)

- Word units are under their planned sizes where fewer headwords had a clean Wiktionary gloss (for example emergencies, festivals, food-culture, money, sino-korean-words, shopping, geography). Homographs whose first Wiktionary sense is not the everyday sense were dropped.
- Grammar units still planned (28 of 37 between A2 and B1): their topics need rules or example sentences that are not a Wiktionary conjugation-table form (for example particles of direction, passive and causative, quotation, honorific words, irregular-verb rules, comparison, ability, obligation, experience, sound-change rules, auxiliary verbs). They need a read source per table; none was composed. Units 81 (conditional) and 86 (intention) are half table-able but their second topic is not, so they stay planned.
- Culture decks: not started; sourced material is needed (72 cards on the app measure).
- No example sentences on the new word cards (Wiktionary glosses only), so no sentences decks.
- Words are not checked by a Korean speaker.

### 6b. Second pass, 2026-12-13 (after #2065 to #2068 merged)

Sources used, all reachable and read: en.wikipedia.org 'Korean grammar', 'Korean verbs', 'Korean honorifics', 'Korean speech levels', 'Korean phonology'; en.wiktionary.org via the kaikki dump (conjugation tables, ending entries, "passive of"/"causative of" senses, pronunciation respelling `hangeul`); Tatoeba (downloads.tatoeba.org per-language exports, CC BY 2.0 FR). Method: a form is copied from a Wiktionary table, or an attested ending is attached to such a form; readings and IPA from `tools/transcribe.py ko`; nothing composed. Each PR got one Sonnet review and its blocking findings were fixed.

| PR | What |
|---|---|
| #2068 | Top-up of 22 thin word units (392 cards after review drops) |
| #2070 | Grammar units 50, 57, 62, 79, 87, 90, 92, 96, 106, 109, 114, 119, 122 and 135 (29 decks) |
| #2072 | 37 sentences decks, 485 Tatoeba sentences whose every word maps to a card |

Still planned, with the reason:

- Grammar units 63, 66, 67, 70, 72, 77, 81, 86, 101, 111, 117 and 125 (the remaining 12 grammar units): at least one topic has no reachable source for its rule or ending (for example `-(으)ㄹ 수 있다`, `-(으)ㄴ 적이 있다`, `-것 같다`, `-기 전에`, `-ㄴ 후에`, `-기 위해서`, `-을게요`, `-지요`, `-아 두다`, `-(으)면 안 돼요`, the comparison particles `보다` and `제일`): Wikipedia's grammar pages do not state them and the Wiktionary pages could not be fetched at the polite rate (rate limited). The unit is left planned rather than half-built.
- Passive and causative decks hold four pairs each, the only ones Wiktionary marks as "passive of" or "causative of" for taught verbs.
- Culture decks (72 cards): not built. A Korean culture card is a passage with its source revision, creator record, rights basis, an English rendering and a base for each word; no public-domain English rendering of a Korean passage was found, and composing one is not allowed.
- Sentences are only as many as Tatoeba has for taught words; no confusables were added.
- Words, glosses and sentences are not checked by a Korean speaker.

## 7. Completion pass (owner, 2026-12-16)

Definition (owner, 2026-12-16): "Complete = Wiktionary + Tatoeba maximum, or B1 + culture, whichever is smaller." No composed content, no own translations; planned `words:` counts unchanged.

### Audit, computed

Computed with the rules of `B1Progress.of` (`lib/core/decks/language_catalog.dart`) over `decks/index.json` and `ko-path.yaml` of decks-live (a9154e271, 2026-12-16); B1 is unit 135, A1 unit 45.

| Measure | Value |
|---|---|
| Units written | 124 of 136 (12 planned, all up to B1) |
| Planned words up to B1 | 2891 of 2909 written (99.4%); stage Beta |
| Units under their planned size | 10 (34 of 35), 12 (11 of 20), 13 (33 of 35), 15 (19 of 20), 17 (24 of 25), 34 (37 of 40), 38 (29 of 30): 18 words in all |
| Grammar topics up to B1 | 75 of 102 taught |
| Grammar units planned | 63, 66, 67, 70, 72, 77, 81, 86, 101, 111, 117, 125 |
| Culture | 0 of 72 (no `culture` shelf; `ko-food-culture` is a vocab deck) |
| Situations | no `ko-situations.yaml` |
| Creators, recommendations | none (`decks/creators/ko.yaml`, `decks/recommendations/ko.yaml` absent) |
| Dictionary pack | not this session's; a separate dictionary session handles packs |

### Plan for the pass

Sources: Wiktionary (kaikki dump and pages), Tatoeba, English and Korean Wikipedia, Wikibooks, Wikidata, Wikimedia Commons, Wikisource, Gutenberg (public-domain English translations with translator, year and rights basis). Batches `decks/ko-c-<topic>`, one PR to decks-live per batch, one Sonnet review per PR.

### Results (2026-12-16)

All PRs target decks-live, each with CI green and one Sonnet review whose blocking findings were fixed.

| PR | What |
|---|---|
| #2126 | Grammar units 63, 66, 67, 70, 72, 77, 81, 86, 101, 111, 117, 125 (27 decks); every form from a Wiktionary table, ending entry or Tatoeba sentence; review: none |
| #2124 | `ko-situations.yaml`, 14 sheets of existing card ids; review: none |
| #2127 | 72 culture cards (`ko-culture-1..4`, ids ko-9000 to ko-9071): Hangul names from English Wikipedia articles with each article's own first sentence (revision ids in `source`); review: none |
| #2125 | 33 proverbs (`ko-proverbs-1..3`, ko-8600 to ko-8633 less ko-8608, dropped: no sourced "bad move" sense of 악수) |
| #2128 | `decks/creators/ko.yaml` (32 creators, 4 eras), `decks/recommendations/ko.yaml` (11 works), 4 review-queue rows; review: none, but only 4 of 32 bios could be compared with Wikipedia before rate limits |

Computed on decks-live after the merges (same method as the audit): units written 136 of 136, planned words 2891 of 2909, grammar topics 102 of 102, culture 72 cards (target 72; the index shelf count was not re-read after its regeneration).

### Remaining gaps and why

| Gap | Reason |
|---|---|
| 18 words under plan (units 10, 12, 13, 15, 17, 34, 38) | Not re-searched in this pass; section 6 found no further clean Wiktionary glosses |
| Culture is names, not passages | Gale, Hulbert and Griffis folktales are free translations of Hanja originals, so no Korean passage aligns with a public-domain English text; Korean Wikipedia has no English counterpart that is the article's own text |
| Culture glosses not re-verified against Wiktionary | Wiktionary was unreachable in review; Wikipedia revisions were all checked |
| `-어 두다` deck holds 3 verbs | only Tatoeba attests it for taught verbs; no Wiktionary entry |
| 못 deck omits 하다 verbs | no read source gives their form |
| Portraits and posters | `fetch_culture_media.py --lang ko` stopped on Wikidata maxlag; rerun: `python3 tools/fetch_culture_media.py --lang ko --wait-rate-limit --api-interval 3 --download-interval 4` |
| Creators and works dropped | Im Kwon-taek (two birth years), Kim Hongdo, Peppermint Candy (year conflict), others without usable text |
| Proverbs | further Wiktionary proverb entries dropped (alternative forms, dialect, archaic, words without an entry) |
| Dictionary pack | handled by the dictionary session |
| Native-speaker review | not done |
