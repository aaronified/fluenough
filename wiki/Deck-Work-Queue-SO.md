# Deck work queue: Somali A1 plan

Status (2026-12-12): owner order: Somali (`so`, tracker #386) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HA](Deck-Work-Queue-HA.md): one deck PR to decks-live, no engine. Deck PR: #2039 (`decks/so-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `so`, Latin script, `tts` so-SO. No change |
| Before | decks-live: `so-phrasebook` (20 cards), `so-first-words` (10 cards), English layers, `so-path.yaml` of 82 units with unit 1 built, a Wiktionary dictionary pack (966 entries) |
| Source | The kaikki.org Wiktionary Somali dump of 2026-10-30 (1,136 entries, 1.7 MB, read whole): 979 non-name, non-character, non-suffix lemma entries, 283 with any IPA |
| Engine | None for Somali in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the words per planned A1 unit up to the A1 mark (`so-animals`) were named by hand from a read of every usable lemma and each was checked by script to be a Wiktionary lemma whose senses contain the gloss. Every word, gloss, IPA and form is Wiktionary's.
- **Dropped:** names, letters, suffixes, forms-of, hyphenated and multi-word entries, vulgar words (the Wiktionary Somali dump has several), rare, political and clan terms, tumaal (caste-loaded), definite-form lemmas (jidka, qoorta, maqsinka and the like), entries whose glosses look wrong or are definitions (cawl "beige", gadh "buy", dugsi "warm", fog "far"), spelling variants and duplicates of a meaning already built (maxaa for maxa, marka for kadib, kitaab for buug, hal and awr for geel, aqal for guri, oo for iyo, ilmo for ciyaal, aar for libaax, jilb for jilib).
- **Gloss:** Wiktionary's sense (parentheses removed, a second sense after a semicolon where the word is everyday in both); verbs are written "to ...".
- **IPA** only where the entry gives a broad one in slashes (about one card in three). Entries that give only a narrow `[...]` transcription have none, and none was written by hand.
- **Tone, gender, stems (owner: say when a word changes its stem):** the note quotes Wiktionary's tone-marked headword, gender, and the head line's plural, causative, passive and middle forms, and flags a plural that does not start with the singular.
- **Examples:** none; the validator wants a `bases` entry for every word of an example, which cannot be filled without composing lemma data.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling); the days of the week were put in `so-time` and the months left out (the calendar unit is after the A1 mark).

## 2. Built

368 cards (`so-0031` to `so-0398`) in 25 word decks: questions 3, pronouns 18, family 15, numbers 1-20 9, about me 3, everyday verbs 29, adverbs 10, quantities 4, describing 50, time 14, location 5, more verbs 36, work 6, numbers big 11, food 25, groceries 8, market 3, directions 9, transport 3, body 27, places 14, things 29, home 11, clothes 4, animals 22.

Shortfall against the plan (about 690 words, 368 built): the Somali Wiktionary has about 1,000 usable-looking lemmas, a large share names, forms, rare or regional political terms, and many glosses are unreliable; numbers 11 to 19, most household and clothes words, the question words ma and sidee, and the verb "to be" forms are not in it. Units well below plan: questions 3 of 12, about me 3 of 8, groceries 8 of 17, clothes 4 of 28, transport 3 of 9, market 3 of 8, quantities 4 of 33, numbers 1-20 9 of 22.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2039 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/so.md` |

Left for the owner: a Somali speaker's review of `docs/review-queue/so.md` (A1 level, the glosses, the tone-marked forms); the many A1 words the source does not hold. Branch to delete after merge: `decks/so-a1-wave1`.

Lesson: Somali Wiktionary is a thin and noisy source (the dump has wrong glosses and clan-political entries), so a thin wave stops well below the plan; head lines carry tone-marked headwords, gender, plural and verb forms.

## 4. Completion pass (2026-12-23)

Target: the Wiktionary and Tatoeba maximum (smaller than B1 plus culture).

| PR | Base | What | State |
|---|---|---|---|
| #2358 | decks-live | 837 word cards (`so-0401` to `so-1254`, ids dropped in review left unused), 5 grammar decks, planned words restored to the pre-#2039 plan | Reviewed; merge first |
| #2359 | decks-live | 72 culture cards, 2 proverbs, 1 situations sheet | Reviewed; merge second |

The merges were left to the owner: the session's permission system denied them.

B1Progress (words): 378/2478 (15%) in the index before, 370/2808 (13%) against the original plan; about 1215/2835 (42%) with #2358. Culture 0/72 to 72/72 with #2359.

Gaps:

- Words: the source is used up. `so-cinema` has none, and many units are short.
- Grammar: only gender, present tense, tenses, imperative and tone have source forms.
- Proverbs: two with English meanings (English Wikiquote). Kirk's 1905 grammar was not read: the download redirected to a host the network blocks.
- Situations: one sheet; no other is supported by existing cards and Wikivoyage.
- Creators (3) and recommendations (6) already exist.
- Wikimedia APIs returned 429 and were not called again; the genre sources are official dumps. No Incubator source.
