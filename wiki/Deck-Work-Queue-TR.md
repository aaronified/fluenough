# Deck work queue: Turkish A1 plan

Status (2026-12-12): owner order: Turkish (`tr`, tracker #369) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md) and [Deck-Work-Queue-FI](Deck-Work-Queue-FI.md): one deck PR to decks-live, no engine. Deck PR: #2035 (`decks/tr-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `tr`, Latin script, `tts` tr-TR. No change |
| Before | decks-live: `tr-phrasebook` (20 cards), `tr-first-words` (10 cards), English layers, `tr-path.yaml` of 84 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (463 MB, read whole) for glosses, head templates, declension and conjugation tables and IPA; Tatoeba `tur` sentences (750,554) for token counts only. The Turkish pack in `dictionaries/tr` carries no categories, so it was not used |
| Engine | None for Turkish in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** the dump's sense categories are not topical for Turkish, so each A1 unit up to the A1 mark (`tr-animals`) has a hand-named list of lemmas (a selection of which words to teach, nothing else); each was checked to exist in Wiktionary with a usable sense, deduplicated across units and ranked by Tatoeba token count. This is a frequency proxy, not a graded A1 list. Every word, gloss and IPA comes from Wiktionary; none was written by hand.
- **Dropped:** forms-of (onlar, bunlar, nereye, kime), multi-word entries (on bir, satın almak, her zaman), compounds Wiktionary does not list (kayınpeder, herhalde), archaic, rare and derogatory senses (karı), and words whose Wiktionary sense is a definition.
- **Gloss:** the first usable Wiktionary sense (parentheses removed, cut at a comma); for a word with a more everyday sense the second sense (saat: hour; clock; ay: month; moon; pazar: Sunday); alternatives separated by a semicolon.
- **No readings:** Turkish is written as read.
- **IPA** only where the entry gives one without brackets; brackets removed, syllable dots kept as Wiktionary gives them.
- **Stem notes (owner: say when a word changes its stem):** nouns carry plural, accusative and locative from Wiktionary's declension table, a "Changes its stem before endings" line where the accusative does not start with the dictionary form (kitap becomes kitab-, ağız becomes ağz-, şehir becomes şehr-), and the back- or front-vowel class read from the plural suffix (-lar, -ler). Verbs carry the aorist third person, and the present continuous and past I-forms from the conjugation table, and a stem-change line where the present form does not start with the stem (git- becomes gid-, ye- becomes yi-, kaybet- becomes kaybed-).
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

734 cards (`tr-0031` to `tr-0764`) in 25 word decks: questions 11, pronouns 31, family 28, numbers 1-20 20, about me 13, everyday verbs 42, adverbs 57, quantities 7, describing 63, time 36, location 23, more verbs 45, work 37, numbers big 12, food 72, groceries 11, market 12, directions 12, transport 19, body 34, places 37, things 34, home 16, clothes 28, animals 34.

Where the source ran out against the plan: questions 11 of 12, quantities 7 of 33 (determiners are few and mostly pronouns), numbers 1-20 (the teens are written as two words and are not Wiktionary lemmas), groceries 11 of 17 (kilo, gram and litre have no usable entry). Several units run over their plan (about me, everyday verbs, adverbs, describing, time, location, more verbs, work, transport) because the hand-named lists gave more usable words. The plan's about 690 words are exceeded (734 built).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2035 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/tr.md` |

Left for the owner: a Turkish speaker's review of `docs/review-queue/tr.md` (especially whether the frequency-ranked words are A1 level, the glosses of words with several everyday senses, and the stem notes); the quantities and teen numbers the sources did not give. Branch to delete after merge: `decks/tr-a1-wave1`.

## 4. Completion pass (2026-12-17)

Owner standing order: Complete is the Wiktionary and Tatoeba maximum, or B1 plus culture, whichever is smaller; nothing composed. Built on decks-live (PRs #2178, #2183, #2184, squash-merged with CI green):

- **Grammar, 15 path units to the B1 mark** as 20 grammar decks with English layers: sound differences, word order (29 Tatoeba sentences split into subject, object, verb), vowel harmony, suffix logic, present continuous, aorist, future, possessive, six cases, past, reported past, negation, imperatives, conditional (two decks), participles, clauses, passive, causative, reported speech. Every verb form is a cell of Wiktionary's conjugation table, every noun form of its declension table. The path units are written entries.
- **Culture** 72 of 72 (`tr-culture-1` to `-4`: Turkish Wikipedia titles with the first sentence of the English article), **proverbs** 59 (`tr-proverbs-1` to `-3`), **situations** 14 sheets, **facts** 32, **topics** 26.
- Card ids: culture tr-9000 to tr-9071, proverbs tr-9100 to tr-9158 (own ranges; `--next-id` now returns above 9158, so word builders must not take it blindly).
- **Word units, A2 to B1** (PRs #2179, #2180, #2181, #2182, squash-merged to decks-live): 42 word units from daily life to abstract words, B1 mark included, card ids tr-2000 to tr-4099. Every word, gloss, IPA and inflection note comes from the kaikki Wiktionary dump of 2026-10-30. Wordlists are hand-named lemmas plus members of Wiktionary `tr:` topic categories (the Wiktionary API stayed at 429, so HTML category pages were used). A Sonnet review found off-sense glosses and wrong parts of speech, fixed; about 28 off-theme or non-everyday cards removed. Branches left for the owner to delete: `decks/tr-c-grammar-1`, `decks/tr-c-culture`, `decks/tr-c-topics`, `decks/tr-c-a2-words-1` to `-4`.

Shortfalls, with reasons:

| What | Reason |
|---|---|
| Sentences decks for the grammar units | Tatoeba sentences carry no lemma data and the validator wants a base for every word of an example; composing bases is not allowed |
| IPA on grammar cells | Wiktionary tables give no IPA per form |
| Proverbs 59, not 60 | The kaikki dump holds 66 Turkish proverb entries: 3 alternative forms, 2 vulgar, 2 unusable; no other pos or category holds Turkish proverbs |
| No new creators for Yunus Emre, Nâzım Hikmet, Mimar Sinan | A Wikipedia-sourced card has an anonymous source, which the validator refuses beside a creator |
| Multi-word verbs, professional decks | Outside this pass; no Wiktionary category for Turkish multi-word verbs was found |
| Narrow IPA (`phonetic`) | No Turkish rules file or engine in `tools/` |
| `tr-phone` 45 of 46 planned | `e-posta` is hyphenated and the validator splits it |
| Word-unit plan 2,823 of 2,844 (99.3%) | Unit `words:` counts in `tr-path.yaml` were lowered to the card counts after removals, so the path reads 2,823 planned = 2,823 written |
| Sentences decks and examples for word units | Tatoeba sentences have no lemma bases, and the validator wants one for every word of an example; no examples on word cards |
