# Deck work queue: Vietnamese A1 plan

Status (2026-12-11): owner order: Vietnamese (`vi`, tracker #380) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2023 (`decks/vi-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `vi`, Latin script, `tts` vi-VN. No change |
| Before | decks-live: `vi-phrasebook` (21 cards), `vi-first-words` (10 cards), English layers, `vi-path.yaml` of 83 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (83 MB, read whole) for senses, head templates (classifiers) and IPA; Tatoeba `vie` sentences (2026-12-11, 33,328) for a frequency check only. The Vietnamese pack on decks-live carries no IPA or categories, so it was not used |
| Engine | None for Vietnamese tones in `tools/`; no `phonetic` written. The existing first-words deck already uses Hà Nội tone letters, so new cards match it |
| Variety | Hà Nội. Wiktionary gives Hà Nội, Huế and Saigon readings; only the Hà Nội one is shown (about 94% of entries have it) |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`vi-animals`), a hand-named list of lemmas (isolating language, so multi-syllable headwords such as `bánh mì` are lemmas), each checked to exist in the dump with a usable sense. Wiktionary's category pages are too thin for Vietnamese to select by category (Family has 39 entries). A word that does not occur once in Tatoeba `vie` was dropped. This is a frequency check, not a graded A1 list. Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, Han and Nôm characters, forms-of, dated, rare, vulgar, slang and rude pronouns (tao, mày), headwords whose only senses are alternative spellings with no lemma, and glosses that are long definitions (xe máy, tàu, quán, xã, huyện and the like).
- **Gloss:** the first acceptable Wiktionary sense (parentheses removed, cut at a comma or semicolon), or, for about 150 words whose first sense is not the everyday one (báo: newspaper, đường: sugar, vải: cloth, ô: umbrella), a phrase copied verbatim from another sense of the same entry. Where the entry is a spelling variant (khỏe, công ty), the gloss comes from its main entry.
- **Pronouns:** Wiktionary's pronoun senses are one long definition per relationship ("I/me, your big sister"), so kinship words are glossed with the kinship noun sense (anh: elder brother).
- **No readings:** Vietnamese is written in the Latin alphabet with tone marks.
- **IPA** only where the entry gives a Hà Nội transcription, brackets removed, tones as tone letters.
- **Classifier and register notes:** nouns carry the classifiers Wiktionary lists; a sense marked Northern, Southern, Central, colloquial or formal says so.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** groceries (no clean category), grammar units (tones, classifiers, tense markers), sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

1,108 cards (`vi-0032` to `vi-1139`) in 24 word decks: questions 14, pronouns 35, family 42, numbers 1 20 22, about me 16, everyday verbs 53, adverbs 69, quantities 28, describing 105, time 49, location 26, more verbs 96, work 54, numbers big 8, food 98, market 20, directions 14, transport 29, body 61, places 60, things 77, home 31, clothes 36, animals 65.

Against the plan (about +690 words) the build is well over, because the hand-named lists were generous; several units run over plan. Where the source ran out: numbers-big 8 of 14 (Wiktionary has no entries for ba mươi, bốn mươi and the like, which are compositions), groceries 0 of 17, directions 14 of 13 (met).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2023 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/vi.md` |

The one Sonnet review found blocking defects (wrong-sense and definition glosses, duplicates of first-words cards); glosses were replaced by other verbatim Wiktionary senses where one existed and the card dropped where none did (bút, thước, bận, khóa, hết and others). Two IPA values the reviewer doubted (cừu, cà rốt) are Wiktionary's own and left as given.

Left for the owner: a Vietnamese speaker's review of `docs/review-queue/vi.md` (especially whether the words are A1 level, the kinship-pronoun glosses, regional tags, and the sense picked for polysemous words). Branch to delete after merge: `decks/vi-a1-wave1`.

Lesson: for an isolating language, Wiktionary's compound lemmas make hand-named lists workable but the glosses of the commonest words (pronouns, tense markers, báo, đường) are long or not the everyday sense, so a verbatim-substring override per word is needed.

## Completion pass 2026-12-17: culture

Built on `decks/vi-c-culture` (PR #2244): 72 culture cards in `vi-culture-1..4`, 57 proverbs in `vi-proverbs-1..3`, 16 creators. Details, sources and rights basis: [Plan-Culture-Vietnamese](Plan-Culture-Vietnamese.md).

Gaps against the target of 72 culture cards: none in count. Gaps in quality: 50 of the 72 are not matched on Vietnamese Wikisource (the work is not there or the pages could not be fetched in the rate limit), and syllable meanings are defaults that can be the wrong sense in context. Sources tried: English Wiktionary (kaikki dump), Vietnamese Wikisource (api, one request per second, 429 honoured), English Wikipedia REST summaries, Wikidata. No host was blocked. Not built: cards by authors who died after 1955 (rights), translations of foreign works, lines whose words have no Wiktionary sense.
