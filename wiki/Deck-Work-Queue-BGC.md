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
