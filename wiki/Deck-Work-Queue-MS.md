# Deck work queue: Malay A1 plan

Status (2026-12-11): owner order: Malay (`ms`, tracker #383) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md) and [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2026 (`decks/ms-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ms`, `iso639_3: zsm`, Latin script, `tts` ms-MY. No change |
| Before | decks-live: `ms-phrasebook` (20 cards), `ms-first-words` (10 cards), English layers, `ms-path.yaml` of 82 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of Malay (fetched 2026-12-11, 29 MB, read whole) for senses, head templates, forms, etymology templates, descendants and IPA; Tatoeba `zsm` sentences (2026-12-11) for token counts only. The Malay pack on decks-live carries no categories or forms, so it was not used |
| Engine | None for Malay in `tools/`; no `phonetic` written |
| Variety | Malaysian and Bruneian standard (matches the course's `tts: ms-MY`); IPA is the transcription Wiktionary tags Literary Standard, written there in / / and given here without the slashes |
| Indonesian | `id` is its own course. Malay cards say so only where Wiktionary does: an Indonesian descendant (shared word, or a different Indonesian form) and an Indonesian alternative spelling in the entry's forms |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`ms-animals`), a hand-named list of lemmas per unit (each checked to exist in Wiktionary with a usable sense; Wiktionary's Malay categories are thin) plus a few more from the Foods, Animals, Tools and Rooms categories. Candidates were ranked by Tatoeba token count (the Malay corpus is small, so this is a weak proxy, not a graded A1 list). Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, forms-of and alternative spellings (tiada, tapi, saja), dated, rare, regional-dialect, vulgar and slang senses, Indonesia-only senses, hyphenated words and phrases (the validator cannot split them), nouns Wiktionary lists without the verb sense a unit needs (faham, fikir, hidup, jawab), and words with no entry (sila, sup, majikan, tomato).
- **Gloss:** a Wiktionary sense, shortened (parentheses removed, alternatives joined with a semicolon). Where Wiktionary's first sense is rare or a grammar definition, the everyday sense is used (buku: book, surat: letter, dapur: kitchen, kali: time, sudah: already, oleh: by); these are listed on the review queue.
- **No readings:** Malay is written in Latin script (Jawi spellings are given in the note where Wiktionary has them).
- **IPA** only where the entry gives one (about two thirds of the cards); none otherwise.
- **Stem and affix notes (owner: say when a word changes its stem):** verbs carry Wiktionary's active (me-) and passive (di-) forms, nouns the plural by repetition, derived words the affix breakdown from the etymology template (ber- + jalan, per- + kerja).
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

786 cards (`ms-0031` to `ms-0816`, 72 ids dropped after the review) in 25 word decks: questions 14, pronouns 37, family 26, numbers 1-20 19, about me 16, everyday verbs 67, adverbs 82, quantities 29, describing 82, time 29, location 13, more verbs 28, work 34, numbers big 6, food 84, groceries 15, market 10, directions 7, transport 13, body 36, places 45, things 29, home 18, clothes 15, animals 32.

Where the source ran out against the plan: numbers-big 8 of 14 (no category and few numerals; ratusan, ribuan, jutaan have no entry), directions 8 of 13, groceries 16 of 17. Several units run over their plan (everyday verbs, adverbs, describing, food) because the hand-named lists gave more usable words; the plan's 690 words are exceeded.

The one Sonnet review found about 90 blocking defects (wrong-sense glosses, wrong pos, false register, plural and stem notes, inflected-form and synonym duplicates, rare and off-theme words); all were fixed on the branch: 72 cards dropped, glosses set to the everyday sense, the notes removed. CI green on the final head.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2026 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/ms.md` |

Left for the owner: a Malay speaker's review of `docs/review-queue/ms.md` (especially whether the frequency-ranked words are A1 level, the everyday-sense glosses, and the stem notes); the numbers-big, directions and groceries words the sources did not give. Branch to delete after merge: `decks/ms-a1-wave1`.

Lesson: the kaikki Malay dump has several entries for one spelling (buku: a lumpy joint, then a classifier, then book) and its first sense is often a rare one, so every card's sense was chosen by hand.
