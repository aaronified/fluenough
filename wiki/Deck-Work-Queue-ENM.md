# Deck work queue: Middle English A1 plan

Status (2026-12-12): owner order: Middle English (`enm`, tracker #1209) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Middle English is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-ANG](Deck-Work-Queue-ANG.md): one deck PR to decks-live, no engine. Deck PR: #2045 (`decks/enm-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `enm`, Latin script, no `tts`. No change |
| Before | decks-live: `enm-phrasebook` (19 cards), `enm-first-words` (10 cards), English layers, `enm-path.yaml` of 57 units with unit 1 built. No script decks |
| Sources | The kaikki.org Wiktionary Middle English dump (72 MB, fetched 2026-12-12, 56,687 entries) for senses, head lines, other spellings, modern English descendants and IPA. The `dictionaries/enm` pack has no IPA or head lines, so it was not used |
| Engine | None for Middle English in `tools/`; no `phonetic` written |
| Pronunciation | The first transcription Wiktionary writes in / /, without the slashes; entries whose transcription has optional sounds or none get no IPA (about a third of the cards) |

Decisions made by the builder:

- **Which words:** the survey's estimate (+340) came from the Wiktionary category page, which has no ranking. Each planned A1 unit up to the A1 mark (`enm-animals`) got a hand-named list of everyday modern English concepts; each concept was matched to a Middle English lemma by Wiktionary's own gloss or its modern English descendant, and kept only if that gloss was not tagged rare, obsolete, dialectal, Northern, Kentish, late or early. This is not a graded A1 list. The 484 cards exceed the estimate because the concept lists gave more usable words.
- **Spelling:** the card target is Wiktionary's headword (it uses thorn, such as þou and þis, and one form per entry); Middle English spelling varied by dialect and period, so each note lists the other spellings Wiktionary gives and the modern English descendant.
- **Gloss:** the modern English concept, kept only when a Wiktionary sense of the entry (or the entry's English descendant) names it; homograph entries were searched for the sense that matches. Where the matching sense is not Wiktionary's first, the note says so and the card is in `docs/review-queue/enm.md`.
- **Dropped:** inflected-form and alternative-form entries; vulgar, rare and dialect-tagged entries; words whose only matching sense was past the third (sad, kynde); words with no lemma entry (why, whence, grandmother, girdle); homographs with the wrong sense (ferme, fermour, bowle, bulle, mone's lament sense).
- **Head lines (owner: say when a word changes its stem):** every note carries Wiktionary's head line, such as the plural of a noun, the plural and weak forms of an adjective, or the participle and past forms of a verb, as the entry's head template gives them.
- **Examples:** none. The validator wants a `bases` entry for every word of an example, and composing sentences is not allowed.
- **Scripts:** not built. Wiktionary has two everyday Middle English letter entries (thorn, yogh) and Ormulum-only signs; the path has no script unit.
- **Not built:** grammar units, the sound-differences unit, weather and the other units after the A1 mark (A2 and B1 are outside the owner ceiling for an ancient language).

## 2. Built

484 cards (`enm-0030` to `enm-0513`) in 22 word decks: questions 6, pronouns 30, family 14, numbers 1 20 18, about me 6, everyday verbs 22, adverbs 22, quantities 17, describing 47, time 11, location 14, more verbs 51, work 13, numbers big 11, food 34, directions 10, body 31, places 29, things 43, home 7, clothes 14, animals 34.

Where the source ran out against the plan: home (7 of 11 planned; dore, bed, table and chair sit in things) and questions (6 of 6, exact: wher, whanne, how, who, what, which). Words with no usable lemma were left out (why, autumn's usable entry is tagged late).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2045 | decks-live | 22 word decks and English layers, the path, `docs/review-queue/enm.md` |

Left for the owner: a medievalist's review of `docs/review-queue/enm.md` (especially whether the headword forms are the ones to teach and the glosses where a later sense was taken). Branch to delete after merge: `decks/enm-a1-wave1`.
