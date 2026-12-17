# Deck work queue: Indonesian A1 plan

Status (2026-12-01): owner orders: third list, "A1 only, one language session at a time"; every language must have something people can start with. Scope is Indonesian (`id`, tracker #1199) to the A1 mark of `id-path.yaml` only, then stop. No A2/B1, no genre decks (culture, proverbs, situations, topics, facts, recommendations), no other language. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply; the conventions of section 2 of [Deck-Work-Queue-KN](Deck-Work-Queue-KN.md) apply (read Indonesian for Kannada, `id` for `kn`, `iso639_3: "ind"`). The shape is that of [Deck-Work-Queue-SW](Deck-Work-Queue-SW.md) (Latin script, no script decks) and [Deck-Work-Queue-EL](Deck-Work-Queue-EL.md) (engine PR to main, deck PRs to decks-live).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `id`, `iso639_3: ind`, Indonesian, own name Bahasa Indonesia, script `latin`, family `austronesian`, TTS `id-ID`. Decided and recorded: Indonesian is its own course, not an alias of Malay (`ms` teaches the Malaysian and Bruneian standard only). No new entry, font or script deck was needed. Card ids `id-NNNN` are permanent |
| Before | decks-live: `id-phrasebook` (20 cards), `id-first-words` (9 cards), English layers, `id-path.yaml` with 1 unit built |
| A1 mark | unit 30 (`id-animals`, `milestone: A1`): 29 units to build, 25 word units and 4 grammar units |
| Engine | none at the start; hand-written broad `ipa` on the 29 old cards |
| Sources | kaikki.org Indonesian dump and en.wiktionary (CC BY-SA 4.0), Wikipedia "Indonesian phonology" and "Indonesian grammar"; no NC source |

## 2. Findings that shaped the plan

- **Engine first.** `indonesian_ipa` in `tools/transcribe.py`: c tʃ, j dʒ, y j, ny ɲ, ng ŋ, ngg ŋɡ, sy ʃ, kh x; stress on the penult, moving to the last syllable when the penult vowel is a schwa (as Wiktionary's entries show: sebelum, mengerti); a leading ber-, per-, ter-, me-, pe- is stripped before the host of -nya, -ku, -mu, -lah, -kah, -pun is counted, and an enclitic is never stressed. The letter e is ə unless a word is in the engine's `_ID_VOWELS` table (about 77 words, each read on its Wiktionary entry) or the hint accent says otherwise; loanwords outside the table default to ə.
- **No reading field** (Latin script). Every `ipa` comes from the engine, never by hand.
- **Grammar units** are sentence-form cells (German's shape), not paradigms: Indonesian has no inflection to tabulate.
- **Validator traps met:** `pos` is one of noun, verb, adj, adv, phrase, particle, other, pronoun (not pron, num, conj, prep); a hyphenated word (masing-masing, kira-kira) is split at the hyphen, so its bases are the tokens with the full form as `base`; grammar entries need distinct lemmas; a path `grammar` topic must equal a deck's `id-grammar-<topic>` suffix or be left off; a deck `theme` must exist in `decks/themes.yaml`.

## 3. Final state, 2026-12-01

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review:

| PR | Base | What |
|---|---|---|
| #1785 | main | `indonesian_ipa` engine, tests |
| #1787 | decks-live | 25 word units (about 680 cards), 4 grammar units with sentences decks (sound-differences, word-order, negation, questions), `id-grammar-core-words`, English layers, the path to the A1 mark (units 1 to 30), `docs/review-queue/id.md` |
| #1788 | main | `id` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1789 | decks-live | `decks/id/id-phonetics.yaml` (12 rules), `phonetic` on 796 cards |

Reviews: #1785 found two blockers (the enclitic rule split bertemu and bersalah; loanwords with e or o read as schwa), #1787 found six (invalid `pos` values, path grammar topics, unknown theme, a duplicate card, a false spelling note, sentences using later words) and CI found hyphenated words, `belas` and duplicate lemmas, #1789 found a rule-order bug (the lax u rule fired on a first-syllable u once a final i became ɪ) and the `air` hiatus; all repaired before merge. A mechanical Haiku audit of glosses stopped after about 20 cards, so a Sonnet audit corrected about 150 glosses, notes and examples and filled the gaps.

Left for the owner: an Indonesian speaker's review of `docs/review-queue/id.md` (composed examples from fixed frames, register claims, the e/ɛ choices, `gue`, `daku`/`dikau`/`engkau` as A1 cards); a phonetician's review of the narrow rules (final k as ʔ is the least certain, 67 cards; lax ɪ ʊ in closed final syllables, about 155 cards; dental t d not written); `bila` ("Bila ibu makan?" is not natural); the unverified `e` words outside the engine's table; the 29 older phrasebook and first-words cards still carry hand-written `ipa` that differs from the engine (stress after a schwa penult: empat, enam, lebih, pelan, mengerti; tolong; maaf; air; the ASCII g); units 31 to 82 (A2 and B1) and every genre deck, out of scope. Branches `decks/id-a1-wave1`, `decks/id-phonetics-wave1`, `tools/id-transcribe` and `phonetics/id-registry` are left for the owner to delete.

Lessons: a Haiku worker given a bulk audit gave up after a few dozen cards, so give a mechanical audit to a Sonnet worker; the shared checkout accumulated stale staged state from a merged branch, so workers should use scratchpad worktrees only; the candidate list had to be curated by gloss (the dump's first sense is often wrong) and words dropped for lack of a gloss (sudah, akan, pernah) were added by hand from the entries.

## 4. Completion pass, 2026-12-17

Owner order (2026-12-16): "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba." Method as for Italian ([Deck-Work-Queue-IT](Deck-Work-Queue-IT.md), section 6 and 7): words and glosses only from the Indonesian entries of English Wiktionary (kaikki dump), IPA from the engine, examples only real Tatoeba pairs, culture only from public-domain English translations with translator, year and rights recorded. Branches `decks/id-c-<topic>`, one PR per batch to decks-live.

### B1Progress before (computed from `origin/decks-live` path and decks, `B1Progress.of` logic; 82 units, A1 mark unit 30, A2 55, B1 81)

| Measure | Value |
|---|---|
| Stage | Beta (A1 written; 51 units to B1 still planned) |
| Planned words to B1 | 2,832 |
| Written words (each unit capped at its plan) | 732 (26 percent) |
| Grammar topics written | 3 of 12 (missing: affixes, comparison, imperative, passive, reduplication, register, reported-speech, subordinate-clauses, time-markers) |
| Culture cards (genre `culture`, core) | 0 of 72 |
| Situations file | none |
| Dictionary | pack status on [Dictionary-Queue](Dictionary-Queue.md) |
