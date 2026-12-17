# Deck work queue: Ukrainian A1 plan

Status (2026-12-03): owner orders: third list, "A1 only"; up to 3 language sessions at a time; every language must have something people can start with. Scope is Ukrainian (`uk`, tracker #1198) to the A1 mark of `uk-path.yaml` (unit 33, `uk-animals`), then stop. No A2/B1, no genre decks. Ukrainian is a separate language from Russian (owner, 2026-11-02): no Russian deck, word or form was reused; only the Cyrillic infrastructure and the file shapes of [Deck-Work-Queue-RU](Deck-Work-Queue-RU.md). The shape follows [Deck-Work-Queue-RU](Deck-Work-Queue-RU.md), [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md) and [Deck-Work-Queue-PS](Deck-Work-Queue-PS.md) (engine PR to main, deck PRs to decks-live).

## 1. Audit and decisions

| What | State |
|---|---|
| Before | `uk` entry in `assets/languages.yaml`, `uk-path.yaml` with unit 1 built, `uk-phrasebook` (25 cards), `uk-first-words` (61), English layers; hand-written `ipa` |
| Sources | kaikki.org Ukrainian dump (Ukrainian entries only, 60,297 lines) and en.wiktionary; en.wikipedia "Ukrainian phonology" and "Romanization of Ukrainian"; CC BY-SA 4.0; no NC source |
| Reading scheme | National 2010 romanisation, as the older cards use (ya, yu, ie, zgh; ь and the apostrophe silent) |
| IPA | Only by `ukrainian_ipa` in `tools/transcribe.py` (#1800), with a stress hint; narrow `phonetic` by `decks/uk/uk-phonetics.yaml` (11 rules) |

## 2. What was learned

- **First candidate list failed.** A list built by matching English targets missed common verbs, pronouns and family words and was full of archaic noise; a second list, written as target words and looked up in the dump, gave workable units. Units written from the first list came out at 8 to 20 cards and were topped up.
- **Validator trap met:** every Cyrillic word in an English layer needs its reading in parentheses (935 errors on the first CI run, all fixed by one guarded script); `pos` has no `prep`, prepositions are `other`.
- **Stress** is lexical; the dump gave it for almost every word, and the cards without it were left out or queue-rowed. Cards where the source gave several stresses use the first en.wiktionary form.
- **Review findings (repaired before merge):** a dated word (муж) for чоловік, plural-only nouns marked feminine, wrong articles in composed English examples ("This is a hair"), two wrong stress marks, builder wording in learner notes, and a phrasebook form (не має за що, now нема за що).

## 3. Final state, 2026-12-03

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review:

| PR | Base | What |
|---|---|---|
| #1800 | main | `ukrainian_ipa` and `ukrainian_reading` engine, validator keeps an apostrophe inside a Cyrillic word |
| #1838 | decks-live | 4 Cyrillic script decks, sound-differences and stress, 5 grammar units (gender, present, cases 1, be-verb) with words and sentences decks, 25 word units, the path to unit 33, `docs/review-queue/uk.md`; 965 core cards |
| #1842 | main | `uk` entry in `tools/phonetic_languages.yaml` (rules only; stale comments for ps and fa corrected) |
| #1843 | decks-live | `decks/uk/uk-phonetics.yaml` (11 rules) and `phonetic` on 963 cards (the 2 cards of `uk-cyrillic-signs` have no `ipa`); the review's one blocking defect (coda ʋ before a stress mark) fixed |

Left for the owner:
- A Ukrainian speaker's review of `docs/review-queue/uk.md`: composed example sentences, stress chosen where sources differ (подушка and others left out), glosses chosen where the dictionary gave two senses (кіт, вівця, нудно), aspect partners (delimitative ones are marked "for a while"), the be-verb and possession sentences, the engine's guessed stress on cards without a source stress.
- A phonetician's review of the 11 narrow rules; left out for lack of a symbol or source: ɔ raised towards u, free variants [β] and [ɣ ʕ ħ], devoicing exceptions (легко), voicing across word boundaries, sibilant assimilation.
- The engine over-palatalises before т in a few words (стіл, стіна); noted in the queue.
- Words left out for want of a sure entry: the pronoun forms (мене, мені, ...; to be taught in a later cases unit), the weekday п'ятниця in `uk-time` (carded in sound-differences only), піжама, посеред, вчити, and the items listed per unit in the queue; sentences decks for word units; units 34 to 88 and every genre deck are out of scope.
- Branches `decks/uk-a1-wave1`, `decks/uk-phonetics-wave1`, `tools/uk-transcribe` and `phonetics/uk-registry` are left to delete (and the worktree branches `worktree-agent-*`, if pushed).

Lessons: widen the candidate list before the first wave and check it against ten known basic words; every English layer note with Cyrillic needs a reading, so write the readings when the note is written; composed English examples for mass and plural nouns need a check for "a/an"; a Haiku worker can run the word units from a good candidate list, with a Sonnet doing the grammar tables and the fixes.

## 4. Completion pass, 2026-12-17

Owner order (2026-12-16): "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba." Method as for Indonesian ([Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), section 4) and Italian ([Deck-Work-Queue-IT](Deck-Work-Queue-IT.md), section 7): words and glosses only from the Ukrainian entries of English Wiktionary (kaikki dump), IPA and reading from the engine, examples only real Tatoeba pairs, culture only from public-domain English translations with translator, year and rights recorded. Ukrainian is a separate language from Russian: no Russian deck or word is reused. Branches `decks/uk-c-<topic>`, one PR per batch to decks-live.

### B1Progress before (computed from `origin/decks-live` `decks/index.json`, `B1Progress.of` logic; 89 path units, A1 mark unit 33, A2 unit 59, B1 unit 88)

| Measure | Value |
|---|---|
| Stage | Beta (A1 written; 55 units to B1 still planned) |
| Planned words to B1 | 2,922 |
| Written words (each unit capped at its plan) | 821 (28 percent) |
| Grammar topics written | 8 of 23 (missing: aspect-pairs, comparison, conditional, dative, future, genitive, imperative, instrumental, numerals-with-cases, participles, past-tense, relative-clauses, reported-speech, verbs-of-motion, vocative) |
| Culture cards (genre `culture`, core) | 0 of 72 |
| Situations file | none |
| Dictionary | pack on decks-live (`dictionaries/uk`); status on [Dictionary-Queue](Dictionary-Queue.md) |

Batches planned: `decks/uk-c-words` (A2/B1 word units), `decks/uk-c-grammar` (15 topics), `decks/uk-c-situations`, `decks/uk-c-culture`.
