# Plan: courses taught from Hindi and Bengali

Deck meanings, notes and titles in Hindi and Bengali, so a course can be learnt from either.

## Owner's brief (2026-12-24)

> "Next we need content translations. Telugu, kannada, marathi, tamil, and malayalam from Hindi and Bengali. Then all languages from Hindi and Bengali. After the fixes. Put one opus session for each (3 together)."

Later the same day, replacing the last sentence:

> "put one single agent on the content translations. and once the app translations are done, do a release"

### Reading decks (owner, 2026-12-25)

> "Also, decks are saying that bengali and hindi cover n-1 decks. Why? All english decks should be handled by every language of instruction"

So the reading decks are written in Hindi and Bengali too, for the courses that already have Hindi and Bengali layers. This replaces "left out" in finding 1 below.

| Question | Decision |
|---|---|
| Where | One single file per language of instruction, `decks/te/te-hi-reading-<name>.yaml` and `te-bn-reading-<name>.yaml` beside the English `te-en-reading-<name>.yaml`; reading decks stay single files (owner, 2026-10-14) |
| Shared | Passage and question ids, sentences, readings, IPA, glossary words and answers are the same in every file, and the validator holds them to it |
| Written in the language | Name, description, passage titles, and the `hi` or `bn` text of each question, option and gloss. The English text stays beside it, because the released app needs `en` |
| App change | None: `v0.16.0` already reads such a file, finds it on the path by the language of instruction, and shows a question in the learner's best known language that it has |
| Order | Telugu, Kannada, Marathi, Tamil, Bengali (from Hindi), Assamese, Gujarati, Hindustani (from Bengali), then any others; one pull request per course |
| Size | About 42,000 words of English in 514 decks |
| Status | Done 2026-12-26: 903 files on `decks-live`, every reading deck of these eight courses (#2588 to #2595, #2599). The validator allows it since #2572 and #2597. No native speaker has checked them: each is tagged `unreviewed` |
| Also found | 32 script and sound decks of 11 smaller courses had only English text; Hindi and Bengali added in #2600 (64 layers). Every English deck of the 32 courses taught from Hindi and Bengali now has both |
| Keep it so | A card or deck added to a course's English layer later needs its Hindi and Bengali text in the same pull request: #2567 added one Tamil word in English only (#2601) |

## Order

| Step | What |
|---|---|
| 1 | Telugu, Kannada, Marathi, Tamil, Malayalam from Hindi and Bengali |
| 2 | Every other Indic course that is not ancient, from Hindi and Bengali: Gujarati, Punjabi, Odia, Assamese, Maithili, Bhojpuri, Nepali, then Awadhi, Magahi, Chhattisgarhi, Rajasthani, Haryanvi, Kumaoni, Garhwali, Dogri, Kashmiri, Sindhi, Konkani, Goan Konkani, Tulu, Bodo, Manipuri, Santali, Khasi and Mizo |

Step 2 was narrowed by the owner (2026-12-24: "Only do the indic languages (not ancient ones)."). "Indic" is read as the languages of India and its neighbours, whatever their family. Left out: every other course, the ancient ones (Classical Sanskrit, Vedic Sanskrit, Pali, Ashokan Prakrit) and Indian Sign Language.

Three Opus sessions (owner, 2026-12-24: "Put more agents into it"; it was one) each take one course at a time and write both its languages. The courses left are split by size: A has Hindustani from Bengali, then gu, bho, mag, awa, hne; B has pa, or, mai, kok, gom, raj, bgc; C has as, ne, ks, sd, tcy, sat, lus, mni, brx, kha, doi, kfy, gbm. It does not wait for the app review's fixes to merge: layers are on `decks-live`.

The release the owner asked for is of the app, so it waits for the app's fixes, the translation ones included, and not for these layers: deck content is not part of a release.

## How

These are defaults, taken without asking; the owner can change any of them.

| Question | Default |
|---|---|
| Where | `decks/<language>/hi/` and `decks/<language>/bn/` layers on `decks-live`; cores do not change ([Core and layer files](Deck-Format#core-and-layer-files)) |
| Source | The English layer, read beside the word being taught. A card's meaning does not change |
| Pull requests | One per course, both languages, one Sonnet review |
| Partial courses | None. A card a layer does not translate is not taught, so a course is merged only when its layers are complete (reading decks aside, finding 1 below) |
| Checked | Tagged `unreviewed`; no native speaker |
| Merging | Into `decks-live` once checks pass and the Sonnet review's findings are fixed, without an approving review (owner, 2026-12-24, asked whether to merge them that way: "Yes"). The orchestrating session merges |
| Readings | Stay in Latin letters, as in the cores |
| `wiktionary: true` | Left out of the new layers: the meanings are not Wiktionary's text |
| Sounds and grammar | Compared with the learner's own language (Hindi or Bengali), not with English |
| Digits and loanwords | Western digits; everyday loanwords (phone, bus, SMS, UPI) are kept |
| Course words in notes | Keep a Latin reading beside them, in the course's own script |
| Politeness | Follows the taught form (Malayalam -ൂ commands count as polite; Gujarati તમે is आप and আপনি) |
| Wrong English | Where the English layer misreads the taught word, Hindi and Bengali follow the word; the errors are reported, not fixed in the same pull request |
| Creator names | Written in the learner's script with a generated Latin reading |
| Bengali and Hindustani | Bengali is taught only from Hindi, and Hindustani only from Bengali |

## What the audit found (2026-12-24)

Read from the code of `v0.15.6`, `main` and `decks-live`; nothing was run.

| # | Finding | What is done about it |
|---|---|---|
| 1 | Reading decks are single files with one `native`, so they cannot carry Hindi or Bengali (te 69, kn 54, mr 74, ta 67 decks) | Was left out. Since 2026-12-25 each is written as its own Hindi and Bengali file ([Reading decks](#reading-decks-owner-2026-12-25)) |
| 2 | `v0.15.6` shows topics, creators, recommendations, culture glosses and section names in English; they follow the interface language, which the next release adds | Written now anyway |
| 3 | Script guides and sound tips always come from the English layer (`deck_catalog.dart`), on `main` too | Layers written now; the app change comes later |
| 4 | Sentence fill-in from the sentence bank works only from English (Telugu only) | Left for later |
| 5 | CI only warns about a missing note, example translation or base meaning | Each layer is compared with the English layer by a script: card ids, note ids, example targets, base words, pattern entries, slots, rules |
| 6 | The first `hi` or `bn` layer of a course brings the course-wide rules (phrasebook, bases, pairs, refs) | One pull request per whole course |

No deck needs splitting for the five courses, and the released app offers a second
language once the layers and the index are on `decks-live`.

Outside the layers, in the same pull request: situation titles, topics, facts
(Tamil has no Hindi or Bengali yet), creators and recommendations.

## Size

Words of English to translate, for each of the two languages.

| Course | In layers | Outside layers, without reading decks |
|---|---|---|
| Tamil | 130,000 | 5,200 |
| Telugu | 105,000 | 2,800 |
| Marathi | 101,000 | 5,000 |
| Kannada | 69,000 | 4,700 |
| Malayalam | 44,000 | 3,400 |

The five come to about 940,000 words to write in the two languages. The layers of
all courses are about 12 times as large as those of the five.
