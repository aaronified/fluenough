# Deck work queue: Afrikaans A1 plan

Status (2026-12-03): owner orders: third list, "A1 only" (2026-11-16, 2026-12-01; Afrikaans moved from the second list to the third on 2026-11-20); every language must have something people can start with. Scope is Afrikaans (`af`, tracker #1196) to the A1 mark of `af-path.yaml` only (unit 31, `af-animals`), then stop. No A2/B1, no genre decks. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply; the shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), [Deck-Work-Queue-PS](Deck-Work-Queue-PS.md) and [Deck-Work-Queue-DE](Deck-Work-Queue-DE.md) (engine PRs to main, deck PRs to decks-live). Afrikaans is a separate language from Dutch: no Dutch content was reused.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | Already present: `af`, `iso639_3: afr`, Latin script, TTS `af-ZA`; no new entry or font |
| Before | `af-phrasebook` (20 cards), `af-first-words` (29), English layers, `af-path.yaml` with 1 unit built, hand-written `ipa` |
| A1 mark | unit 31 (`af-animals`): 30 units to build, 25 word units and 5 grammar units |
| Sources | kaikki.org Afrikaans dump (9,921 entries, one Wiktionary reading per word) and Wikipedia "Afrikaans phonology" and "Afrikaans grammar"; CC BY-SA 4.0; no NC source |

## 2. Findings that shaped the plan

- **Engine first.** `afrikaans_ipa` in `tools/transcribe.py` (Latin script, no `reading` field): first-syllable stress, unstressed be- ge- ver- ont- her-, long vowels in open stressed syllables, final devoicing, g and ch as x, w as v, `ie` i, `oe` u, `ee` iə, `oo` uə, `ou/au` œu, `ui` œi, `ei/y` əi, `'n` as ə. A word table (`_AF_WORDS`, each entry read on its Wiktionary entry) covers loan words and compounds whose stress the rules cannot reach; it agrees with the dump on about 79% of single words with the rules alone. The dump's IPA cannot be passed as a hint (the engine refuses what does not fit its letters), so every `ipa` is plain engine output.
- **Thin source.** One reading per word and no frequency list: a Haiku worker held to "no word without a perfect frame" produced 3 to 24 cards a unit, so the word units went to Sonnet builders with the accuracy rule kept (Pashto's lesson). Words with a flagged, ambiguous, hyphenated or rude sense were left out.
- **Validator traps met:** a core note of kind `homograph` needs a `ref`; the Greek letter chi is read as non-Latin; `pos` is one of noun, verb, adj, adv, phrase, particle, other, pronoun; a path `grammar` topic must equal an `af-grammar-<topic>` suffix; a card target must be the plain Latin word (an IPA letter in a target fails).
- **Shared worktrees:** two workers on one local branch name committed each other's stale index; each worker needs its own local branch.

## 3. Final state, 2026-12-03

A1 stops here by the owner's order.

| PR | Base | What |
|---|---|---|
| #1802 | main | `afrikaans_ipa` engine and tests (review: blocking loan-word stress and contractions, repaired) |
| #1839 | main | engine round 2: 27 word entries and `-kamer` compounds (CI green; merge needed by the owner) |
| #1841 | decks-live | 25 word units, 5 grammar units with sentences and words decks, the path to the A1 mark, `docs/review-queue/af.md`; 798 core cards (review: 6 blocking, all repaired) |
| #1844 | main | `af` entry in `tools/phonetic_languages.yaml` (rules only; CI green; merge needed by the owner) |
| #1845 | decks-live | `decks/af/af-phonetics.yaml` (5 rules) and `phonetic` on all 798 cards |

Left for the owner:
- merge #1839 and #1844 (main); until #1839 lands, main's engine misses the round-2 words, and the decks' `ipa` was refreshed from the #1839 branch
- an Afrikaans speaker's review of `docs/review-queue/af.md`: composed examples, South African words in examples (rand, braai, stoep), the closing `nie` after niks, niemand and geen, five cards whose engine stress differs from Wiktionary (teater, moskee, universiteit, oseaan, salaris), `is besig om te` left out for want of a read example
- a phonetician's review of the 5 narrow rules (w after an obstruent also fires across the s|w of vandeesweek; ɫ in all positions follows Wikipedia while Wiktionary's own forms vary; the diphthong offglide mark is notation, not an allophone claim)
- units short against the plan: quantities (11 of 33: the dump has no lemmas for half, double, most, few, less, dozen), groceries (9 of 17), about-me (3 of 8), questions (9 of 12); months and seasons not built; units 32 and later and every genre deck are out of scope
- branches `decks/af-a1-wave1`, `decks/af-phonetics-wave1`, `tools/af-transcribe`, `tools/af-transcribe-2` and `phonetics/af-registry` are left to delete

Lessons: a bulk Haiku build is too thin on a one-reading source: use Sonnet builders with the full candidate file; give every worker its own local branch; strip IPA-letter and Greek-letter characters from card text; a squash-merge of a tools PR can be blocked by the permission classifier, so list it for the owner.

## 4. Completion pass, 2026-12-17

Owner standing order: Complete = "Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller". The B1 plan is 2,783 words over 83 units (A1 mark unit 31, A2 unit 56, B1 unit 83); the dictionary pack (5,169 entries) is already live under `dictionaries/af`, so there is no dictionary gap to build. Never composed content: every word, gloss and example is from Wiktionary (kaikki), Tatoeba or Wikipedia.

| PR | Base | What | State |
|---|---|---|---|
| #2171 | decks-live | path units 32 to 45 (3 grammar units: modal verbs, perfect tense, separable verbs) | merged by the owner's account |
| #2174 | decks-live | `af-situations.yaml`, all 14 sheets the app draws | merged by the owner's account |
| #2175 | decks-live | `af-culture-1` to `-4`, 72 of 72 cards, creators | CI green (11/11), one review done, not merged by this session |
| #2176 | decks-live | path units 46 to 60 (imperative and comparison grammar units) | CI green on 91be837, one review done, not merged by this session |

Approximate app measure (my estimate, the app's `B1Progress` was not run): planned words written about 24% (A1 only) before, about 45% after #2171 and #2176; 15 of the 52 planned units after A1 built; units 61 to 83 not built; culture 72 of 72.

Shortfalls, all because the kaikki dump has no lemma, or only an obscure, rude or ambiguous one, for the planned word (no filler composed, planned `words` never lowered, raised only where cards exceed it): daily-life 3 of 8, shopping 22 of 57, cooking 22 of 51, school 30 of 57, hobbies 40 of 57, illness 42 of 51, festivals 24 of 41; chores 12 of 46, appearance 8 of 56, phone 9 of 46, journey 15 of 62, workplace 6 of 51, health 9 of 62 and others after review pruning. Tatoeba has about 3,400 Afrikaans pairs, so most word cards have no example; chores and workplace have none.

Open items:
- Culture: decks 1 to 3 are Wikipedia first-sentence cards on dishes, landscapes and towns (13 targets equal the English name); only deck 4 is history and literature, and only 2 cards (Langenhoven's Die Stem) are public-domain text. Public-domain poems (Totius, Leipoldt, Celliers, Malherbe) have no public-domain English translation, so none were built. Five creators in `decks/creators/af.yaml` are cited by no card yet (validator warning only).
- Situations: 14 of 14 sheets, but only 7 list phrases because the phrasebook has 20 cards and none were composed; no layer file (siblings ship none).
- Review calls recorded in `docs/review-queue/af.md`: `gif` (poison versus gift) and `naai` (vulgar) cards were deleted; months are capitalised while the A1 days are lower case.
- Units 61 to 83 (A2 end and B1) are not built; the same dump limits will bind.
- Branches to delete after merge: `decks/af-c-path-1`, `decks/af-c-path-2`, `decks/af-c-situations`, `decks/af-c-culture`.

## Gap fill, 2026-12-25 (deck audit group C)

#2577 (merged): about 440 words in 18 units and 3 grammar units (subordinate clause order, passive, reported speech). Not built: relative and conditional clauses (no read source gives the rules). Units stay short where kaikki has no usable lemma.
