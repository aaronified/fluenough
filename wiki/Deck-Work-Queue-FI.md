# Deck work queue: Finnish A1 plan

Status (2026-12-12): owner order: Finnish (`fi`, tracker #370) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2033 (`decks/fi-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `fi`, Latin script, `tts` fi-FI. No change |
| Before | decks-live: `fi-phrasebook` (20 cards), `fi-first-words` (10 cards), English layers, `fi-path.yaml` of 85 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (4.6 GB, read whole) for senses, head templates, declension and conjugation tables and IPA; Tatoeba `fin` sentences (2026-12-12, 155,036) for token counts only. The Finnish pack on decks-live was not used: the dump gives the tables directly |
| Engine | None for Finnish in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** a hand-named list of lemmas per planned A1 unit up to the A1 mark (`fi-animals`), each checked to exist in the dump as a lemma (not a form-of entry) with a usable sense and a Wiktionary IPA; the Tatoeba token count was used as a floor of one occurrence, so no word with no use at all got in. The lists came from the unit themes, not from a graded A1 list. Every word, gloss, IPA and table form is Wiktionary's; none was written by hand.
- **Dropped:** names, nationality and language adjectives, forms-of, dated, rare, regional, colloquial, vulgar and slang senses, hyphenated words (the validator cannot split them), words whose entry has no IPA (sekunti, appelsiini, maailma, delfiini), words missing from the dump or without a lemma entry (isovanhempi, vanhemmat, lapset, varvas, hylly, parveke, wc and the like), and duplicates of the first-words deck (hyvä, vesi).
- **Gloss:** the first acceptable Wiktionary sense (parentheses and brackets removed, cut at the first semicolon, at most three comma alternatives), or another Wiktionary sense where the first is not the everyday one (liha: meat, lakki: cap, apina: monkey, kieli: language, aika: time, kello: clock, watch), with alternatives separated by a semicolon.
- **No readings:** Finnish is written as read.
- **IPA** is the broad transcription between slashes in the entry, slashes removed, with the optional-sound mark `(ˣ)` and the contextual gemination mark `ˣ` deleted, so that no optional mark remains.
- **Stem notes (owner: say when a word changes its stem):** nouns and adjectives carry genitive singular, partitive singular and nominative plural from Wiktionary's declension table, the consonant gradation class (for example nk-ng in kaupunki, t-d in äiti) and, where the genitive stem is not the dictionary form, a "Changes its stem before endings" line (nainen becomes naise-, mies becomes mieh-, lapsi becomes laps-/las-). Adjectives add comparative and superlative from the entry. Verbs carry the I-forms of the present and past, the third person present, the gradation and a stem-change line where the I-form does not start with the infinitive stem (mennä: mene-, tehdä: tee-). Vowel harmony is not stated per card: Wiktionary's Finnish tables do not tag it, and the unit's vowel-harmony grammar unit is planned.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** groceries (no clean category), grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

707 cards (`fi-0031` to `fi-0737`) in 24 word decks: questions 13, pronouns 28, family 26, numbers 1-20 23, about me 9, everyday verbs 40, adverbs 64, quantities 11, describing 69, time 28, location 24, more verbs 47, work 26, numbers big 11, food 63, market 16, directions 15, transport 17, body 29, places 28, things 28, home 24, clothes 34, animals 34.

Where the source ran out against the plan: questions 13 of 12 (over), quantities 11 of 33 (determiners are few and mostly pronouns; comparatives enemmän, vähemmän are form entries), numbers-big 11 of 14, about me 9 of 8, directions 15 of 13, market 16 of 8, groceries 0 of 17. The plan's 690 words are met (707 built).

The one Sonnet review found 2 blocking defects (plural-only nouns carrying possessive forms in their notes; the optional-sound mark `ˣ` in 120 IPA values) and a few theme and gloss fits; all were fixed on the branch (kuski dropped, pöytä and tuoli moved to home, joskus to adverbs, toinen and pitää glosses widened).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2033 | decks-live | 24 word decks and English layers, the path, `docs/review-queue/fi.md` |

Left for the owner: a Finnish speaker's review of `docs/review-queue/fi.md` (especially whether the words are A1 level, the pronoun glosses, and the stem notes); the quantities and groceries words the sources did not give. Branch to delete after merge: `decks/fi-a1-wave1`.

Lesson: the kaikki Finnish dump is 4.6 GB, as it holds every inflected form as its own entry; the form-of senses must be filtered by gloss text as well as by the `form_of` key (some forms such as voit and sano carry neither). Wiktionary marks optional sounds with `ˣ` in the IPA; they were deleted. Plural-only nouns (kasvot, housut) have no singular table, so their possessive forms must not be read as the genitive.

## 4. Completion pass (2026-12-17)

Owner standing order: Complete = "Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller". All content is from Wiktionary, Tatoeba and Wikipedia; nothing composed. Original planned word counts are kept in `fi-path.yaml` (2800 to B1); gaps are listed, not hidden. No PR is merged yet; each is CI green and has had one Sonnet review with findings fixed.

| PR | Branch | What |
|---|---|---|
| #2201 | `decks/fi-c-a2-words` | units 33-57: 20 word decks (900 of 900 cards), 19 sentences decks (361) |
| #2202 | `decks/fi-c-b1-words` | units 58-84: 22 word decks (1,192 of 1,200), 22 sentences decks (338) |
| #2204 | `decks/fi-c-a1-topups` | 47 words added to 7 A1 decks, `fi-groceries` unit (17 refs) |
| #2195 | `decks/fi-c-grammar-a1` | 7 grammar decks |
| #2196 | `decks/fi-c-grammar-a2` | 5 grammar decks |
| #2197 | `decks/fi-c-grammar-b1` | 5 grammar decks |
| #2198 | `decks/fi-c-situations` | 13 situations |
| #2199 | `decks/fi-c-topics` | 16 grammar and 16 word topics |
| #2203 | `decks/fi-c-proverbs` | 60 proverbs (ids fi-5000..5059) |
| #2212 | `decks/fi-c-culture` | 72 culture cards (fi-5100..5171) |
| #2213 | `decks/fi-c-facts` | 30 facts |

Gaps against the plan (cards / plan): cinema 61/62, weddings 45/51, relationships 50/51; A1 top-ups: pronouns 34/36, quantities 30/33, numbers-big 13/14, food 66/69, places 36/46, things 36/42, family 26/27; help unit has no sentences deck (3 matches). Not built: grammar sentences decks (Tatoeba has no base words), narrow IPA (no Finnish engine in `tools/`), proverbs beyond 60 of 513 qualifying entries, Kalevala and Seven Brothers texts from Wikisource/Gutenberg, multiword verbs, professional situations. The live dictionary pack and the Wiktionary API were not used for the word gaps; try them next.

Merge notes: #2201, #2202, #2204 all append to `docs/review-queue/fi.md` (keep both sets of rows); `fi-path.yaml` header still says "24 word units"; B1 sentences write A2-taught words as `base:` entries, convertible to refs after both merge; topic id `fi-shopping-words-words` (#2199) is awkward and permanent once shipped. Branches to delete after merge: all eleven above. Residual risk: sentence bases in #2201 and #2202 had their last fixes unreviewed.

## Gap fill, 2026-12-25 (deck audit group C)

#2569 (merged): all 34 words. Some IPA from kaikki; a Finnish speaker's check is still wanted.
