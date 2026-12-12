# Deck work queue: Old English A1 plan

Status (2026-12-12): owner order: Old English (`ang`, tracker #1208) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Old English is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-LA](Deck-Work-Queue-LA.md): one deck PR to decks-live, no engine. Deck PR: #2043 (`decks/ang-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ang`, Latin script, no `tts`. No change |
| Before | decks-live: `ang-phrasebook` (20 cards), `ang-first-words` (10 cards), English layers, `ang-path.yaml` of 59 units with unit 1 built. No script decks |
| Sources | The kaikki.org Wiktionary Old English dump (140 MB, fetched 2026-12-12, 68,904 entries) for senses, head lines, genitives, verb classes (`<s3>`, `<w1>` and so on), past forms and IPA. The `dictionaries/ang` pack has no IPA or head lines, so it was not used |
| Engine | None for Old English in `tools/`; no `phonetic` written |
| Pronunciation | The first transcription Wiktionary writes in / /, without the slashes; entries whose transcription has optional sounds or none get no IPA |

Decisions made by the builder:

- **Which words:** the survey's estimate (+390) came from the Wiktionary category page, which has no ranking, so each planned A1 unit up to the A1 mark (`ang-animals`) has a hand-named list of everyday West Saxon lemmas (a selection of which words to teach, nothing else); each was kept only if the dump has a lemma entry with a usable sense. A word repeated across units is one card. This is not a graded A1 list. The 506 cards exceed the survey estimate because the hand-named lists gave more usable words.
- **Dropped:** inflected-form and alternative-form entries, senses Wiktionary tags poetic, rare, Anglian, Mercian, Northumbrian, Kentish or late (so ġē, in, ānes and the Kentish-tagged ċeald "cold" went, with no West Saxon replacement found), words whose first sense is a definition, and duplicates of meaning (growan beside weaxan, þwēan beside wascan, swefan beside slǣpan, snaca beside nǣdre, cnapa beside cniht, bearn beside cild).
- **Gloss:** the Wiktionary sense that matches the everyday meaning (parentheses removed, cut at a semicolon, about 30 characters); for a few words the first Wiktionary sense is rare or a definition (tūn, eorþe, ċeorl, ċēap, hwīl, listed in `docs/review-queue/ang.md`) and another Wiktionary sense for the same entry is taught.
- **Spelling:** the card target is the Wiktionary page name (West Saxon, no macrons and no dots over c and g); the `reading` is Wiktionary's head word with macrons and dots (ġ, ċ), as the first-words deck prints them.
- **Head lines and forms (owner: say when a word changes its stem):** every card's note carries Wiktionary's head line (nouns: gender and the genitive singular from its declension table; adjectives: comparative and superlative; verbs: Wiktionary's class, such as strong class 3 or weak class 1, and the past singular and plural for strong, preterite-present and irregular verbs, the past for weak verbs). The card's `gender` is set where Wiktionary gives one gender (not for "n or m").
- **Dialect:** a note says "Wiktionary marks it West Saxon" where its tag says so; no non-West-Saxon word was kept.
- **Examples:** none. The validator wants a `bases` entry for every word of an example, and composing sentences is not allowed.
- **Scripts:** not built in this wave. Wiktionary has letter entries for the Latin and futhorc letters (about 30 runes, þ, ð, ƿ and ǣ), so a script deck can follow. The `ang-script-letters` unit stays planned.
- **Not built:** grammar units, the sound-differences unit, weather and the other units after the A1 mark (A2 and B1 are outside the owner ceiling for an ancient language).

## 2. Built

506 cards (`ang-0031` to `ang-0536`) in 22 word decks: questions 7, pronouns 19, family 19, numbers 1 20 19, about me 10, everyday verbs 40, adverbs 32, quantities 7, describing 38, time 27, location 17, more verbs 40, work 25, numbers big 18, food 26, directions 11, body 35, places 26, things 27, home 12, clothes 17, animals 34.

Where the source ran out against the plan: the plan's word counts are small (animals 19, clothes 17) and every unit meets or beats its plan except quantities (7 of 19: determiners are few, and mǣst and fēawe have no usable lemma entry) and questions (7 of 7, exact). Words Wiktionary has only as a form of another entry (twā, þrēo, mǣst, fēawe) were left out.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2043 | decks-live | 22 word decks and English layers, the path, `docs/review-queue/ang.md` |

Left for the owner: an Anglo-Saxonist's review of `docs/review-queue/ang.md` (especially whether the words are A1 reading level, the glosses where a later sense was taken, and the Wiktionary IPA, which is a reconstruction). Branch to delete after merge: `decks/ang-a1-wave1`.
