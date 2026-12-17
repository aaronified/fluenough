# Deck work queue: Pashto A1 plan

Status (2026-12-01): owner orders: third list, "A1 only"; up to 3 language sessions at a time; every language must have something people can start with. Scope is Pashto (`ps`, tracker #1201) to the A1 mark of `ps-path.yaml` only (unit 34, `ps-animals`), then stop. No A2/B1, no genre decks. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply; the shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md) and [Deck-Work-Queue-EL](Deck-Work-Queue-EL.md) (engine PR to main, deck PRs to decks-live).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | Already present: `ps`, `iso639_3: pus`, پښتو, script `perso_arabic` (RTL, drawn in Noto Naskh Arabic), family `iranian`. No new entry or font was needed |
| Teaching variety | Southern (Kandahar) standard, as `assets/languages.yaml` records: ښ is [ʂ], ږ is [ʐ], څ ts, ځ dz. Reason: the dump's Kandahar-tagged forms and the entry already chosen for the course |
| Before | `ps-phrasebook` (20 cards), `ps-first-words` (9), English layers, `ps-path.yaml` with 1 unit built; hand-written readings without stress and hand-written `ipa` |
| A1 mark | unit 34 (`ps-animals`): 33 units to build |
| Sources | kaikki.org Pashto dump (1,646 entries, about 1,413 usable) and en.wiktionary (rate-limited most of the session), Wikipedia "Pashto grammar", "Pashto alphabet" and "Pashto phonology"; CC BY-SA 4.0; no NC source |

## 2. Findings that shaped the plan

- **Engine reads the `reading`.** Pashto script is unvowelled in practice, so the engine `pashto_ipa` (tools/transcribe.py) reads the hand-written Latin `reading`. Scheme: a ā ə e i o u; y w are consonants; retroflex ṭ ḍ ṛ ṇ; š ž č j; ś = ts, ź = dz; x̌ (ښ) = ʂ, ǵ (ږ) = ʐ, ġ (غ) = ɣ; n before k or g is ŋ; an acute marks the stressed vowel; every said vowel, including ə, is written. Wiktionary's ë ǝ â are accepted. Every `ipa` comes from the engine, never by hand.
- **Stress** cannot be derived (of 311 two-syllable words, 239 are final-stressed and 72 initial), so stress comes from the dump's accented romanisation or IPA, and the cards without one carry a queue row.
- **Thin source.** The dump has about 1,400 usable headwords and Wiktionary was rate-limited, so units are smaller than the plan's word counts. A word with no readable entry, an unclear sense, or a conflict between the head line and the declension was left out and not guessed.
- **Validator traps met:** the validator's Latin range lacks ə, so a note must not write a Pashto letter followed by a reading that starts with ə (the reading goes first, the letter in parentheses); `pos` is one of noun, verb, adj, adv, phrase, particle, other, pronoun (letter for script cards); a path grammar topic must equal a `ps-grammar-<topic>` deck.

## 3. Final state, 2026-12-01

A1 stops here by the owner's order. Merged, each with CI green and one Sonnet review:

| PR | Base | What |
|---|---|---|
| #1790 | main | `pashto_ipa` engine and tests |
| #1794 | decks-live | the older cards' readings corrected, 3 script decks, sound-differences and 4 grammar units (gender-number, oblique case, be-verb, present) with sentences decks, 23 word units, the path to the A1 mark, `docs/review-queue/ps.md`; 547 core cards |
| #1795 | main | `ps` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1797 | decks-live | `decks/ps/ps-phonetics.yaml` (3 rules) and `phonetic` on 535 cards |

Reviews: #1790 none blocking; #1794 found seven notes the validator rejected (a Pashto letter followed by a reading starting with ə), reworded; all `reading`/`ipa` pairs match the engine.

The word units are small against the plan: groceries and market hold 3 cards each, transport 5, work 5, about-me 8 (planned 8 to 69). The 800 card target was not met (547 core cards): the sources could not carry it without guessing.

Left for the owner:
- A Pashto speaker's review of `docs/review-queue/ps.md`: unstressed a against ə (salām, sahār, tašnāb), the copula day/dəy, Kandahar ś ź ǵ x̌, stress taken from the dump, composed example sentences, plural, oblique and feminine forms written by rule, ع read as ā, mass nouns taking the plural verb.
- A phonetician's review of the three narrow rules (dental t̪ d̪ everywhere; the ɾ rule reads vowel, stress, r as intervocalic; ä beyond the broad a). Aspiration, lax ɪ, unreleased finals and n to m were dropped for lack of a source.
- Words left out for want of a readable entry (nine and other items were recovered; groceries, market, transport, the colours and days of the week remain short), the 45 or so left-out words listed in the queue page, and the later units 35 to 87 and every genre deck, out of scope.
- Branches `decks/ps-a1-wave1`, `decks/ps-phonetics-wave1`, `tools/ps-transcribe` and `phonetics/ps-registry` are left to delete.

Lessons: a Haiku worker held to "no word without a perfect frame" produced 8 to 12 cards a unit, so thin units went to Sonnet builders with the accuracy rule kept; the notes' reading-before-letter rule is a validator trap for `ə`; Wiktionary's REST API rate-limits an IP quickly, so WebFetch one page at a time or use the dump first.

## 4. Completion pass, 2026-12-17

Owner order (2026-12-16): "Complete = Wiktionary+Tatoeba maximum, or B1+culture, whichever is smaller; add situations wherever possible; no made-up content, everything from Wiktionary/Tatoeba." Third list included. Method as for Indonesian ([Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), section 4): words and glosses only from the Pashto entries of English Wiktionary (kaikki dump, 1,646 entries), IPA from the engine, examples only real Tatoeba pairs, culture only from public-domain English translations with translator, year and rights recorded. Branches `decks/ps-c-<topic>`, one PR per batch to decks-live.

### B1Progress before (computed from `origin/decks-live` `decks/index.json`, `B1Progress.of` logic; 87 units, A1 mark unit 34, B1 mark unit 86)

| Measure | Value |
|---|---|
| Stage | Beta (A1 written; 52 units to B1 still planned) |
| Planned words to B1 | 2,578 |
| Written words (each unit capped at its plan) | 372 (14 percent) |
| Grammar topics written | 6 of 17 (missing: comparison, ergative-agreement, future, imperative, participles, passive, past-tense, postpositions, relative-clauses, reported-speech, subjunctive) |
| Culture cards (genre `culture`) | 0 of 72 |
| Situations file | none |
| Units short of plan inside A1 | 7 (questions 7/12, pronouns 15/36, family 11/27, describing 12/43, time 9/19, location 8/15, work 5/21) |

### Source ceiling (measured 2026-12-17)

- kaikki Pashto dump: 1,646 entries, about 1,413 usable, a large part already in the A1 decks, so the planned 2,578 words cannot be reached; the plan is never lowered.
- Tatoeba: 66 Pashto sentences, 59 linked to English. This caps real example sentences and grammar pairs.
