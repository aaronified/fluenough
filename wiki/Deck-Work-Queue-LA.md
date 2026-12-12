# Deck work queue: Latin A1 plan

Status (2026-12-12): owner order: Latin (`la`, tracker #1207) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Latin is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md) and [Deck-Work-Queue-TR](Deck-Work-Queue-TR.md): one deck PR to decks-live, no engine. Deck PR: #2036 (`decks/la-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `la`, Latin script, no `tts`. No change |
| Before | decks-live: `la-phrasebook` (20 cards), `la-first-words` (10 cards), English layers, `la-path.yaml` of 60 units with unit 1 built |
| Sources | The kaikki.org Wiktionary dump of 2026-10-30 (1,250 MB, read whole) for senses, head templates (genitive, gender, principal parts, comparatives), forms and IPA. The `dictionaries/la` pack carries no IPA or head lines, so it was not used |
| Engine | None for Latin in `tools/`; no `phonetic` written |
| Pronunciation | Classical Latin only: the transcription Wiktionary tags Classical-Latin (written there in [ ], narrow), first one given, shown here without brackets; the Italianate Ecclesiastical transcription is not used |

Decisions made by the builder:

- **Which words:** the dump has no basic-word category for Latin, so each planned A1 unit up to the A1 mark (`la-animals`) has a hand-named list of everyday classical lemmas (a selection of which words to teach, nothing else); each was kept only if the dump has a lemma entry with a usable sense. A word repeated across units is one card. This is not a graded A1 list.
- **Dropped:** inflected-form-only entries (nos, se, domi and the like; `nos` was kept as a pronoun with its Wiktionary gloss), participle entries whose first sense is the participle (mortuus, natus, latus), late, medieval and ecclesiastical senses, rare and vulgar senses, words whose first sense is a definition, and words whose only IPA has optional sounds in brackets (those cards have no IPA: cuius, Graece, postquam, nihil, patera).
- **Gloss:** the first usable Wiktionary sense (parentheses removed, cut at a comma, about 34 characters); for words whose first sense is rare or a definition (altus, lego, puer, pastor, rectus and others, listed in `docs/review-queue/la.md`) a shorter form of another Wiktionary sense for the same entry.
- **Spelling:** the card target is the Wiktionary page name (no macrons, `v` where Wiktionary writes it); the `reading` is Wiktionary's lemma with macrons, the variable-length mark removed (as the phrasebook and first words already do).
- **IPA** only where the entry gives a Classical transcription without optional sounds (710 of 704 cards).
- **Principal parts, genitive and gender (owner: say when a word changes its stem):** every card's note carries Wiktionary's head line (verbs: present infinitive, perfect active, supine; nouns: genitive and gender; adjectives: feminine, neuter and comparative), a "Changes its stem before endings" line where the genitive stem is not the nominative minus its ending (pater, patr-; rēx, rēg-; homō, homin-; ager, agr-), and "The perfect stem differs from the present stem" for verbs where the perfect does not start with the present stem (videō, vīdī; currō, cucurrī). The card's `gender` is set where Wiktionary gives one gender.
- **Examples:** none. The validator wants a `bases` entry for every word of an example, and composing lemma data is not allowed; the Tatoeba sentences in the pack come without bases.
- **Not built:** grammar units, the sound-differences unit, groceries and the other units after the A1 mark (A2 and B1 are outside the owner ceiling for an ancient language).

## 2. Built

704 cards (`la-0031` to `la-0734`) in 22 word decks: questions 14, pronouns 31, family 27, numbers 1 20 28, about me 11, everyday verbs 32, adverbs 79, quantities 17, describing 55, time 21, location 28, more verbs 55, work 30, numbers big 13, food 47, directions 11, body 43, places 44, things 43, home 17, clothes 13, animals 45.

Where the source ran out against the plan: quantities 17 of 29 (determiners are few and mostly pronouns), food 48 of 62, clothes 16 of 25 (toga, stola, calceus and the like gloss only as themselves), home 18 of 19, pronouns 31 of 32 (iste, ipse and se have no usable lemma entry). Several units run over their plan (adverbs, more verbs, location, body, animals) because the hand-named lists gave more usable words. The plan's about 590 words are exceeded.

The one Sonnet review found wrong or garbled glosses (tunc, statim, sic, huc, ergo, quod, ob), wrong parts of speech (illic) and duplicate meanings; fixed, and nonne, neque, plerumque, gemma, dextra, paenula, porcus, pomum, sagum, praetor and peristylium were dropped (no sourced gloss that fits, a duplicate, or obscure).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2036 | decks-live | 22 word decks and English layers, the path, `docs/review-queue/la.md` |

Left for the owner: a Latinist's review of `docs/review-queue/la.md` (especially whether the words are A1 reading level, the glosses where a shorter sense was taken, and the pronunciation choice). Branch to delete after merge: `decks/la-a1-wave1`.
