# Deck work queue: Classical Greek A1 plan

Status (2026-12-12): owner order: Classical Greek (`grc`, tracker #1210) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Classical Greek is an ancient language: the 2026-11-27 rule (A1 plus scripts only, no genre decks, no A2 or B1) holds. Shape follows [Deck-Work-Queue-LA](Deck-Work-Queue-LA.md): one deck PR to decks-live, no engine. Deck PR: #2042 (`decks/grc-a1-wave1` to `decks-live`). Archaic (`qgh`), Koine (`qgk`) and Mycenaean (`gmy`) Greek are separate languages and are not touched here.

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `grc`, Greek script. No change |
| Before | decks-live: `grc-phrasebook` (15 cards), `grc-first-words` (10 cards), English layers, `grc-path.yaml` of 63 units with unit 1 built |
| Sources | The kaikki.org Wiktionary Ancient Greek dump of 2026-10-30 (409 MB, read whole) for senses, head templates (genitive, gender), romanisation, IPA and the first-person forms of verbs. The `dictionaries/grc` pack carries no IPA or head lines, so it was not used |
| Engine | None for Classical Greek in `tools/`; no `phonetic` written |
| Pronunciation | Classical Attic of the 5th century BC only: the transcription Wiktionary tags "5th BCE Attic", kept as written there (it marks pitch with ´ ˆ ˇ and divides syllables with dots, unlike the unmarked IPA of the earlier phrasebook and first-words cards); the Koine and Modern Greek transcriptions are not used |

Decisions made by the builder:

- **Which words:** the dump has no basic-word category, so each planned A1 unit up to the A1 mark (`grc-animals`) has a hand-named list of everyday Attic lemmas (a selection of which words to teach, nothing else); each was kept only if the dump has a lemma entry with a usable sense. A word repeated across units is one card. This is not a graded A1 list.
- **Dropped:** inflected-form-only entries, entries marked vulgar, obscene, rare or poetic-only, words whose first sense is a definition, duplicates of a meaning already taught (for example μηδέποτε after οὐδέποτε), prepositions and particles with no plain gloss, and words with no usable lemma entry (ἄνθρωποι, φοβέομαι, ἀποκρίνομαι, φῶς and others).
- **Attic spellings:** where Wiktionary's lemma is the common (Koine-style) spelling and the Attic spelling is an "Attic form of" entry (πράττω, φυλάττω, τέτταρες, θάλαττα, γλῶττα, μέλιττα, μήν), the Attic page name is the target and the gloss comes from the lemma's entry.
- **Gloss:** a shortened Wiktionary sense (parentheses removed, cut at a comma, about 34 characters); every gloss word was checked against the sense text of the entry. For words whose first sense is rare or a definition (ἀριστερός, ἔαρ, θύω, τάφος, γεωργός and others, listed in `docs/review-queue/grc.md`) a shorter form of another Wiktionary sense for the same entry.
- **Spelling and reading:** the card target is the Wiktionary page name (polytonic, no length marks); the reading is Wiktionary's romanisation with accent and breve marks removed and length shown only on ē and ō (a circumflex on e or o is read as eta or omega).
- **IPA** only where the entry gives a 5th-century Attic transcription without optional sounds (7 cards have none).
- **Genitive, gender, article and verb forms:** each noun's note carries Wiktionary's head line (genitive and gender) and the article (ὁ, ἡ, τό); the card's `gender` is set where Wiktionary gives one gender. Wiktionary's Ancient Greek verb entries carry no principal parts, so each verb note lists the future, aorist and perfect first-person singular active indicative forms Wiktionary has pages for, dialect forms left out.
- **Examples:** none. The validator wants a `bases` entry for every word of an example, and composing sentences is not allowed; the Tatoeba sentences in the pack come without bases.
- **Not built:** grammar units, the sound-differences unit, script decks (letters, breathings and accents; the ancient-language rule is A1 plus scripts, left for a later wave), weather and the other units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

789 cards (`grc-0026` to `grc-0814`) in 22 word decks: questions 15, pronouns 41, family 32, numbers 1 20 28, about me 13, everyday verbs 40, adverbs 66, quantities 19, describing 85, time 23, location 20, more verbs 70, work 28, numbers big 20, food 45, directions 10, body 46, places 37, things 59, home 17, clothes 25, animals 50.

Where the source ran out against the plan: the plan's about 390 words are exceeded (789) because the hand-named lists gave more usable words; several words in the lists have no usable lemma entry on Wiktionary (about 70, for example the Attic spellings Wiktionary does not index).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2042 | decks-live | 22 word decks and English layers, the path, `docs/review-queue/grc.md` |

Left for the owner: a classicist's review of `docs/review-queue/grc.md` (especially whether the words are A1 reading level, the glosses where another sense was taken, whether the pitch marks in the IPA should stay, and the romanisation convention). Branch to delete after merge: `decks/grc-a1-wave1`.
