# Deck work queue: Haryanvi A1 plan

Status (2026-12-10): owner order: Haryanvi (`bgc`, tracker #1186) to A1, thin, everything from Wiktionary, nothing composed. Shape follows [Deck-Work-Queue-HNE](Deck-Work-Queue-HNE.md): one deck PR to decks-live, no engine.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `bgc`, Devanagari. No change |
| Before | decks-live: `bgc-phrasebook` (19 phrases, doubtful), `bgc-first-words` (40 cards, Claude-written), English layers, `bgc-path.yaml` with unit 1 built |
| Sources | en.wiktionary Category:Haryanvi lemmas via the MediaWiki API: 215 entries (plus subcategories); wikitext of all read on 2026-12-10 |
| Engine | None. Two entries have an IPA line, three a `tr=` (one non-empty) |

Decisions made by the builder:

- **Reading**: letter-for-letter ISO 15919 reading from `tools/transcribe.py hi`, flagged in every card note and in `docs/review-queue/bgc.md`; भींत uses Wiktionary's own transcription (bhī̃t).
- **IPA** only on कलाँ (Wiktionary's, syllable dots removed).
- **Gender** only where Wiktionary gives `g=` (छोरा m, जीजी f, माट्टी f, हरियाणवी f).
- **Left out:** most of the 215 are rural, farm, dialect or rare terms (tools, crops, livestock stages, insects, ailments), vulgar or obscure senses, and entries with no clear gloss; Wiktionary also lists several synonyms for one meaning (neck, sister, thigh), of which one is taught. Left/right (ओळा, सौळा) are left for the directions unit.
- **No examples, no `bases`, no grammar.**

## 2. Built

| Unit | Cards |
|---|---|
| body | आंगळी, घेट्टी, हुड, हलक, सेल्ली, रान, एड्डी |
| family | छोरा, जीजी, बेबे, भाण, भरतार, मरद, कुणबा, टाबर, याड़ी, लुगाई |
| things | नूण, बरफ, भींत, माट्टी, सौड़, गींडी, दीवा, हरियाणवी |
| animals | बिलाई, लोबाँ, काबर, सेह, रोंझ, भिरड़, बळध |
| describing | कलाँ, बरगा, रिपटण, सीळा, तात्ता |
| weather | घाम, जाड्डा |
| everyday-verbs | रिपटना, सिलगाना, घुळणा |
| adverbs | खामखा, तावळी |
| questions | के |

45 cards (`bgc-1100` to `bgc-1144`). Not built: every other planned unit and all grammar, because Wiktionary has no more usable Haryanvi entries and gives no paradigm or rule (no pronouns, numbers, copula or postpositions).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2011 | decks-live | 9 word units, the path, `docs/review-queue/bgc.md` |

Left for the owner: a Haryanvi speaker's review of `docs/review-queue/bgc.md` and of the older first words and phrasebook; a published grammar or speaker for anything beyond this. Branch to delete after merge: `decks/bgc-a1-wave1`.

Lesson: the Wiktionary API rate-limited (429) the shared proxy IP several times; batches of 25 titles per request with 4 s gaps and a User-Agent finished the whole category.

## 4. Completion pass, 2026-12-23

| PR (decks-live) | Added | Sources |
|---|---|---|
| #2346 | 173 word cards (`bgc-1200` to `bgc-1375`, with gaps), planned word counts restored | English Wiktionary entries and translation tables; one card from the Incubator test Wiktionary (flagged) |
| #2348 (**open**: CI green, review applied, not merged) | 12 culture cards, 5 creators, 1 recommendation, 10 situation sheets | English Wikipedia; one name from the Incubator Wp/bgc |

| B1Progress for `bgc` | Before | After (computed) |
|---|---|---|
| Planned words written | 84 / 2552 (3.3%) | 253 / 2829 (8.9%) |
| Grammar topics | 0 / 20 | 0 / 20 |
| Path units written | 11 / 88 | 33 / 88 |
| Culture | 0 / 72 | 12 / 72 once #2348 merges |
| Stage | alpha | alpha |

Sources were read from the official dumps (dumps.wikimedia.org) after the API returned 429. Tatoeba and kaikki have no Haryanvi data.

| Gap | Reason |
|---|---|
| Words | Wiktionary is used up, except synonyms, spelling variants, one sexual term and three hyphenated words whose parts have no sourced gloss |
| Incubator Wt/Wp `bgc` | almost all in Perso-Arabic script, which the course does not teach. **Owner question:** add it, as Kaithi was added for Magahi? |
| Grammar, script decks, IPA | no paradigm or rule in any source read |
| Examples | only one Wiktionary example has an English translation, and its words are not glossed |
| Proverbs | none in Wiktionary with an English meaning. Maconachie's *Selected Agricultural Proverbs of the Panjab* (1890) was not looked for: it is not on Wikisource or in this session's allowed sources |
| Culture beyond 12 | English Wikipedia gives a Devanagari name for few Haryana subjects |
| Recommendations beyond one | other works have no creator with a sourced birth year |

Branches to delete: `decks/bgc-c-words`, and `decks/bgc-c-culture` after #2348 merges.

## Script and small Indic units (2026-12-25)

Built in PR #2563 (waiting to merge): Devanagari letters, conjuncts and accent marks. Letters and marks from English Wikipedia "Devanagari"; conjuncts and examples from the course's own cards. Left out: letters or sound values specific to this language (the Wikipedia article request was rate limited); visarga and avagraha (no attested word). Sound differences stays planned (not in the audit's list).
