# Deck work queue: Dutch A1 plan

Status (2026-12-03): owner orders: third list, "A1 only"; one language session at a time; every language must have something people can start with. Scope is Dutch (`nl`, tracker #1197) to the A1 mark of `nl-path.yaml` only, then stop. No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply; the conventions of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply (read Dutch for Kannada, `nl` for `kn`, `iso639_3: "nld"`). The shape is that of [Deck-Work-Queue-DE](Deck-Work-Queue-DE.md) (a close relative: reuse its traps) and [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md): engine PR to main, deck PRs to decks-live.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `nl`, `iso639_3: nld`, Dutch, own name Nederlands, script `latin`, family `germanic`, TTS `nl-NL`. No new entry, font or script deck. Card ids `nl-NNNN` are permanent |
| Before | decks-live: `nl-phrasebook` (20 cards), `nl-first-words` (9 cards), English layers, `nl-path.yaml` with 1 unit built |
| A1 mark | unit `nl-animals` (`milestone: A1`) |
| Engine | none at the start; hand-written broad `ipa` on the 29 old cards |
| Standard | Netherlands standard (h ɦ, g ɣ, w ʋ, plain r); Belgian differences only in notes, and only where a read source says so |
| Sources | kaikki.org Dutch dump and en.wiktionary (CC BY-SA 4.0), Wikipedia "Dutch phonology"; no NC source |

## 2. Findings that shaped the plan

- **Engine first.** `dutch_ipa()` in `tools/transcribe.py` (syllabifier over spelling tokens; vowel length from open and closed syllables; final devoicing; schwa in unstressed -e, -en, -el, -er, -ig, -lijk; stress by hint, a small word table, endings, unstressed prefixes be-/ge-/ver-/ont-/er-/her-, then the first syllable). The review of the first engine found numbers 21 to 99 stressed wrongly; the review of the decks found about 45 loan words, prefixed adverbs and `-zelf` words with first-syllable stress, and `ophalen` read with a `ph` digraph across a prefix. Both rounds are fixed by rules where possible and by a table of one-offs otherwise.
- **No reading field** (Latin script). Every `ipa` comes from the engine, and a deck-wide regeneration pass makes every stored `ipa` equal the engine output (zero drift).
- **Genders** are the path's `common` (de-words) and `n` (het-words); every noun carries its plural, and the note teaches de/het, plural, diminutive (-je makes het), irregular and separable verbs.
- **Grammar units** are sentence-form cells (German's shape): sound differences, articles and gender, word order (V2, verb-final after omdat/dat), negation (niet, geen), present tense, separable verbs, zijn and hebben, plus `nl-grammar-core-words` (function words: de, en, maar, of, omdat, in, naar, van, voor, het, mijn, je, dit, dat, niet, met, waar, zijn, hebben, thuis, komen, gaan), placed right after the first-words unit.
- **Validator traps met** (all in CI, all fixed): a homograph or lookalike note needs a `ref` to another card (else make it a plain note); a Wiktionary `source` is the page only, no `#Dutch`; a unit that ends in `*` needs a theme deck; a base word appears once per example, case-insensitively; a phonetics rule id must be ASCII; `pos` is one of noun, verb, adj, adv, phrase, particle, other, pronoun.

## 3. Final state, 2026-12-03

A1 stops here by the owner's order. Merged, each with CI green:

| PR | Base | What |
|---|---|---|
| #1792 | main | `dutch_ipa` engine, tests, `nl` registry entry (rules only). One Sonnet review: no blockers; word-level findings (tens numbers, vergelijken, goedemiddag, dankjewel, -igheid) fixed |
| #1801 | main | engine fixes from the deck review (-zelf, prefix+h, loan endings, -sje, separable-verb stem e, one-off table). Read by the architect, CI green |
| #1799 | decks-live | 25 word units, the core-words deck, 7 grammar units with sentences decks, set cards, English layers, the path to the A1 mark, `docs/review-queue/nl.md`; every `ipa` regenerated from the engine (3,126 strings checked) |
| #1840 | decks-live | `decks/nl/nl-phonetics.yaml` (18 rules, each with a read source) and `phonetic` on 988 cards. One Sonnet review: one blocker (two non-ASCII rule ids), fixed |

Numbers (decks-live, 2026-12-03): 42 core decks, 1,002 cards plus 85 grammar entries, 34 path units written to the A1 mark; the 988 cards with a card-level `ipa` all carry `phonetic`.

Reviews: #1799's review found duplicate base words, hand-edited first-words `ipa`, wrong stress and vowels in about 45 loan and prefixed words, early use of zijn, hebben, het, mijn, niet (a design call: the early function words were added as cards in the core-words deck), `enkele euro`, and about a dozen unnatural examples; all repaired. CI then found nine homograph notes without a `ref`, 30 Wiktionary sources with `#Dutch`, and the core-words unit ending in `*`.

Left for the owner:
- A Dutch speaker's review of `docs/review-queue/nl.md` (about 60 rows: haar, zoon plural, gram, hoop, dik, moe, juist, hard, steeds, the NL/BE gender of about 60 nouns the dump does not check, composed examples written from senses rather than quoted, `bij` as preposition and bee, the lengte/grootte/hoogte plurals).
- A phonetician's review of the narrow rules: the sources are Wikipedia's "Dutch phonology" (the Wiktionary appendix has only a broad chart); the k to g, cross-word devoicing and nasal assimilation rules are "often", not always; the northern standard eɪ øʏ oʊ diphthongisation, not the wider Randstad type; ɑu to ɑʊ keeps the broad ɑ; mixed narrow and broad forms inside a word because only stressed-marked syllables are rewritten.
- Engine limits that remain: secondary stress only where a table entry has it; compounds ending in -aal, -ent, -ant outside the exclusion list; uitgeven (g after a separable prefix); -eren stems; ketjap and sjabloon; the stress of some loan compounds (vaneer, parkeerplaats, zoveel, hoeveelheid).
- Words dropped for lack of a readable gloss (tiende, schoon, buiten, sturen, olie, kroket, boer) and unnamed words used as bases in examples (zijn, hebben, het and the like are now cards; `sturen` is not).
- Units 35 to 86 (A2 and B1) and every genre deck: out of scope. The planned `nl-grammar-particle-verbs` unit was dropped because `nl-grammar-separable-verbs` covers it.
- Branches left to delete: `tools/nl-transcribe`, `tools/nl-transcribe-2`, `decks/nl-a1-wave1`, `decks/nl-phonetics-wave1`.

Lessons: a Haiku worker given a bulk audit gives up, so give it to Sonnet; the shared integration branch plus one worktree per worker worked cleanly with two agents at a time; the validator catches homograph refs, source URL form and rule id characters, none of which a worker's own scan covered (read the validator source for each field a worker adds); a merge of main into an engine branch can drop an unrelated line (the registry's `untagged: false`), so read the conflict resolution; the review's claim about one reading (`ˈzɪxsɛlf`) was wrong against Wiktionary, so check reviewer claims against the dump before changing the engine.
