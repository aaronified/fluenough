<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="fluenough-brand/fluenough-lockup-dark.svg">
  <img src="fluenough-brand/fluenough-lockup.svg" alt="Fluenough" width="320">
</picture>

<br>

*Fluent enough.*

A language-agnostic drilling app for basic language skills — vocabulary,
production, listening and grammar — scheduled by spaced repetition, running
offline on your phone once a language's decks are downloaded.

<p>
  <a href="https://github.com/aaronified/fluenough/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/aaronified/fluenough/ci.yml?branch=main&amp;label=CI&amp;logo=github" alt="CI status"></a>
  <a href="https://github.com/aaronified/fluenough/releases/latest"><img src="https://img.shields.io/github/v/release/aaronified/fluenough?label=release" alt="Latest release"></a>
  <a href="https://github.com/aaronified/fluenough/releases"><img src="https://img.shields.io/github/downloads/aaronified/fluenough/total?label=APK%20downloads" alt="APK downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/aaronified/fluenough" alt="Licence: GPL-3.0"></a>
  <a href="https://github.com/aaronified/fluenough/releases/latest"><img src="https://img.shields.io/badge/platform-Android-3DDC84?logo=android&amp;logoColor=white" alt="Platform: Android"></a>
  <a href="wiki/Development-Setup.md"><img src="https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&amp;logoColor=white" alt="Flutter 3.47 or later"></a>
  <a href="#why-fluenough-is-different"><img src="https://img.shields.io/badge/works_offline-once_decks_are_in-2E7D32" alt="Works offline once decks are in"></a>
  <a href="#courses"><img src="https://img.shields.io/badge/languages-57-C2621D" alt="57 languages"></a>
  <a href="https://github.com/aaronified/fluenough/issues"><img src="https://img.shields.io/github/issues/aaronified/fluenough" alt="Open issues"></a>
</p>

<p>
  <a href="https://github.com/aaronified/fluenough/releases/latest"><b>Download</b></a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Courses-and-Paths">Courses</a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Deck-Building-Guide">Decks</a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Contributing">Contribute</a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Roadmap">Roadmap</a>
</p>

</div>

> **Status: in active development (v0.11.3).** The app runs on Android phones,
> with the drills, spaced repetition, placement, stats, culture and private
> decks built, and progress is saved on the phone. Many courses are still
> being written, and a feature not built yet is shown disabled, marked "Feature
> incoming". See
> [wiki Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap).

<p align="center">
  <video src="assets/promo.mp4" controls muted playsinline width="720"></video>
</p>

<p align="center"><a href="assets/promo.mp4">Watch the 8-second promo video</a></p>

## Screenshots

A Bengali learner from English, three and a half weeks in.

<table align="center">
  <tr>
    <td align="center"><strong>Home</strong></td>
    <td align="center"><strong>Decks</strong></td>
    <td align="center"><strong>Progress</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="210" alt="The Home screen on a phone: the day's lesson, the words due by skill, the streak and the day's fact"></td>
    <td align="center"><img src="docs/screenshots/decks.png" width="210" alt="The Decks screen on a phone: the Bengali course path, with the Culture button on the top card"></td>
    <td align="center"><img src="docs/screenshots/progress.png" width="210" alt="The Progress screen on a phone: reviews, what is remembered, the streak and how well each skill is going"></td>
  </tr>
</table>

A learning session: a new word is shown, then asked in different ways, and
it counts as learned only when both answers are right.

<p align="center"><img src="docs/screenshots/learning-session.gif" width="210" alt="A learning session on a phone: a Bengali word is shown, then asked in several types of question (choose the meaning, choose the word, put the words in order), and Learned appears when both answers were right"></p>

<details>
<summary>More: scrolling through the screens, and reviewing</summary>

<table align="center">
  <tr>
    <td align="center"><strong>Deck path</strong></td>
    <td align="center"><strong>Today</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/deck-path.gif" width="210" alt="The Bengali course path: done units, the unit up next, milestones, and the units still being written, shown as Coming"></td>
    <td align="center"><img src="docs/screenshots/today.gif" width="210" alt="Today: the day's lesson, the words due by skill, the streak, quick revision and the day's fact"></td>
  </tr>
  <tr>
    <td align="center"><strong>Progress</strong></td>
    <td align="center"><strong>Reviewing</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/progress.gif" width="210" alt="Progress: reviews, what is remembered, the streak, twelve weeks of reviews, and how well each skill and tag is going"></td>
    <td align="center"><img src="docs/screenshots/review.gif" width="210" alt="Reviewing the Bengali Family unit: the rater code, cards marked right, and cards still to check"></td>
  </tr>
</table>

</details>

## Features

- **FSRS scheduling.** Every word is scheduled with FSRS-6, aiming at 90%
  recall, in place of the older SM-2. The app fits FSRS's parameters to your
  own answers, separately for each language and skill, so words you find easy
  come back less often. Every answer goes to an append-only review log, and
  everything else is worked out from it.
  ([ADR-0033](https://github.com/aaronified/fluenough/wiki/ADR-0033-Fsrs),
  [ADR-0035](https://github.com/aaronified/fluenough/wiki/ADR-0035-Fsrs-Fitted-Per-Skill))
- **Indian languages first.** Courses for Telugu, Bengali, Marathi, Kannada,
  Assamese, Hindustani and Gujarati, each starting with script decks (digits
  included) and a script guide. Every word has a Latin-letter reading, based
  on ISO 15919, and you can switch it off to see only the script.
  ([Scripts and readings](https://github.com/aaronified/fluenough/wiki/Scripts-and-Readings))
- **Detailed stats on your learning habits.** The Progress tab shows the words,
  rules and sentences you know against what you have been taught; your level
  (A1, A2 or B1) from the path's milestones; a 7-day calendar with your
  streak; a six-point mastery star (grammar, script, read, write, hear, say);
  the hours you have spent and the hours left to the end of B1; your weakest
  topics; and the cards you keep missing.
  ([Progress and stats](https://github.com/aaronified/fluenough/wiki/Progress-and-Stats))
- **Several scripts.** Hindustani is one course in Devanagari or Perso-Arabic
  (Urdu), and Chinese in simplified or traditional characters; you choose, or
  learn both. Punjabi is set up for Gurmukhi or Shahmukhi, with a phrasebook and a
  first-words deck so far. Each Indic course teaches its script first, or lets you learn in Latin
  letters and come back to the script later. Toki Pona can be read in Latin
  letters, in sitelen pona or both. Text in Latin, Cyrillic and Greek is drawn
  in one downloaded font per script, and for the other scripts the app shows a
  sample line, asks whether you can read it, and fetches the script's font
  only if it shows boxes.
- **Culture and recommendations.** The Culture button on the Decks screen
  switches the course path to a list of culture decks, then the books, films,
  songs and other works the course recommends. Each language has its own
  Culture options, and everything is open whatever your level.
- **A word is learned when you answer it twice.** A new word is shown, asked
  at once, and asked again in a different way two questions later; only when
  both answers are right does it join your reviews.
- **Your own decks.** Settings, Your decks adds a private language, or your
  own version of a course, from a `.fnzip` file; it is checked before it is
  added, and nothing you add leaves your phone.
- **Speaking, including on the device.** Say listens through your phone's
  recogniser. For Telugu, an on-device listener can be installed from the
  Voices page, so it works offline.
- **Hear, Say, Read, Write.** The app's own skill model: each word has a
  separate schedule for each of the four, because you can recognise a word
  long before you can write it, and grammar is scheduled on its own. It is
  how Fluenough organises practice, not an exam or an official standard.
  ([Drills and skills](https://github.com/aaronified/fluenough/wiki/Drills-and-Skills))
- **Community reviews.** Many decks were written without a native speaker. In
  reviewer mode, a reader who knows both languages marks cards right or wrong,
  proposes a fix and says how rude a word sounds; a review bot turns the
  reviews into proposed changes to the decks, which reach learners once enough
  other reviewers accept them.
  ([Reviewing guide](https://github.com/aaronified/fluenough/wiki/Reviewing-Guide),
  [ADR-0038](https://github.com/aaronified/fluenough/wiki/ADR-0038-Review-Proposals))
- **Report a mistake.** The bug icon on a card, deck, unit, topic or culture
  item opens a short list of what is wrong with that one thing; a general
  problem report is in the Settings menu.
  ([Reporting a problem](https://github.com/aaronified/fluenough/wiki/Reporting-a-Problem))
- **Add a language.** The picker shows eight big tiles (Spanish, French,
  Telugu, Hindustani, Bengali, Marathi, Kannada and Japanese) with how far each
  course is written, keeps the full list one tap away, and folds languages with
  no course yet under Coming soon.

## Why Fluenough is different

Most drilling apps are built around one language and then stretched to fit
others. Fluenough inverts that: **a language is just data.** A deck is a text
file, the card model is a superset that accommodates Latin, syllabic and
logographic scripts alike, and grammar is described by pattern tables rather
than hard-coded rules. Adding a language means adding files, never code.

## Courses

Taught from English. Every course has a B1 plan in its path: the units up to
B1, in teaching order, those not yet written shown as "Coming". The list
below is written from `decks/index.json` each time the decks change.

<!-- languages:start -->
**91 languages**

| Language | Family | Subfamily | Scripts | Level reached |
|---|---|---|---|---|
| Afrikaans | Indo-European | Germanic | Latin | A2 |
| American Sign Language | Sign language | French Sign Language | SignWriting | in progress |
| Arabic | Afro-Asiatic | Semitic | Arabic | A1 |
| Aramaic (Imperial) | Afro-Asiatic | Semitic | Hebrew | in progress |
| Archaic Greek | Indo-European | Hellenic | Greek | in progress |
| Ashokan Prakrit | Indo-European | Indo-Aryan | Devanagari, Brahmi | in progress |
| Assamese | Indo-European | Indo-Aryan | Eastern Nagari | B1 |
| Awadhi | Indo-European | Indo-Aryan | Devanagari | in progress |
| Basque | Isolate | — | Latin | B1 |
| Bengali | Indo-European | Indo-Aryan | Eastern Nagari | B1 |
| Bhojpuri | Indo-European | Indo-Aryan | Devanagari | in progress |
| Bodo | Sino-Tibetan | Tibeto-Burman | Devanagari | in progress |
| Cantonese | Sino-Tibetan | Sinitic | Traditional Hanzi | A2 |
| Catalan | Indo-European | Romance | Latin | B1 |
| Chhattisgarhi | Indo-European | Indo-Aryan | Devanagari | in progress |
| Classical Greek | Indo-European | Hellenic | Greek | in progress |
| Classical Sanskrit | Indo-European | Indo-Aryan | Devanagari | B1 |
| Dogri | Indo-European | Indo-Aryan | Devanagari | in progress |
| Dutch | Indo-European | Germanic | Latin | B1 |
| Egyptian | Afro-Asiatic | Egyptian | Egyptian hieroglyphs | in progress |
| Esperanto | Constructed | Romance | Latin | B1 |
| Filipino | Austronesian | Malayo-Polynesian | Latin | B1 |
| Finnish | Uralic | Finnic | Latin | B1 |
| French | Indo-European | Romance | Latin | B1 |
| Garhwali | Indo-European | Indo-Aryan | Devanagari | in progress |
| German | Indo-European | Germanic | Latin | B1 |
| Goan Konkani | Indo-European | Indo-Aryan | Latin | in progress |
| Greek (Modern) | Indo-European | Hellenic | Greek | B1 |
| Gujarati | Indo-European | Indo-Aryan | Gujarati | B1 |
| Haryanvi | Indo-European | Indo-Aryan | Devanagari | in progress |
| Hausa | Afro-Asiatic | Chadic | Latin | in progress |
| Hebrew | Afro-Asiatic | Semitic | Hebrew | in progress |
| Hindustani | Indo-European | Indo-Aryan | Devanagari, Perso-Arabic | B1 |
| Hungarian | Uralic | Ugric | Latin | in progress |
| Indian Sign Language | Sign language | — | SignWriting | in progress |
| Indonesian | Austronesian | Malayo-Polynesian | Latin | B1 |
| Interslavic | Constructed | Slavic | Latin, Cyrillic | in progress |
| Irish | Indo-European | Celtic | Latin | in progress |
| Italian | Indo-European | Romance | Latin | B1 |
| Japanese | Japonic | — | Kana, Kanji | B1 |
| Kannada | Dravidian | South | Kannada | B1 |
| Kashmiri | Indo-European | Indo-Aryan | Perso-Arabic, Devanagari | A1 |
| Khasi | Austroasiatic | Khasian | Latin | in progress |
| Koine Greek | Indo-European | Hellenic | Greek | in progress |
| Konkani | Indo-European | Indo-Aryan | Devanagari, Kannada, Malayalam | A1 |
| Korean | Koreanic | — | Hangul | B1 |
| Kumaoni | Indo-European | Indo-Aryan | Devanagari | in progress |
| Latin | Indo-European | Italic | Latin | in progress |
| Lojban | Constructed | None | Latin | in progress |
| Magahi | Indo-European | Indo-Aryan | Devanagari, Kaithi | in progress |
| Maithili | Indo-European | Indo-Aryan | Devanagari | A1 |
| Malay | Austronesian | Malayo-Polynesian | Latin | B1 |
| Malayalam | Dravidian | South | Malayalam | B1 |
| Mandarin Chinese | Sino-Tibetan | Sinitic | Simplified Hanzi, Traditional Hanzi | B1 |
| Manipuri | Sino-Tibetan | Tibeto-Burman | Meitei Mayek, Eastern Nagari | in progress |
| Marathi | Indo-European | Indo-Aryan | Devanagari | B1 |
| Middle English | Indo-European | Germanic | Latin | in progress |
| Mizo | Sino-Tibetan | Tibeto-Burman | Latin | in progress |
| Mycenaean Greek | Indo-European | Hellenic | Linear B | in progress |
| Nepali | Indo-European | Indo-Aryan | Devanagari | A2 |
| Norwegian (Bokmål) | Indo-European | Germanic | Latin | B1 |
| Odia | Indo-European | Indo-Aryan | Odia | A1 |
| Old English | Indo-European | Germanic | Latin | in progress |
| Pali | Indo-European | Indo-Aryan | Devanagari | in progress |
| Pashto | Indo-European | Iranian | Perso-Arabic | A1 |
| Persian | Indo-European | Iranian | Perso-Arabic | B1 |
| Polish | Indo-European | Slavic | Latin | A2 |
| Portuguese | Indo-European | Romance | Latin | B1 |
| Proto-Indo-European | Indo-European | — | Latin | in progress |
| Punjabi | Indo-European | Indo-Aryan | Gurmukhi, Shahmukhi | A1 |
| Quechua | Quechuan | — | Latin | in progress |
| Rajasthani | Indo-European | Indo-Aryan | Devanagari | in progress |
| Russian | Indo-European | Slavic | Cyrillic | B1 |
| Santali | Austroasiatic | Munda | Ol Chiki, Latin, Devanagari, Eastern Nagari | in progress |
| Serbo-Croatian | Indo-European | Slavic | Latin, Cyrillic | B1 |
| Sindhi | Indo-European | Indo-Aryan | Perso-Arabic, Devanagari | A1 |
| Somali | Afro-Asiatic | Cushitic | Latin | in progress |
| Spanish | Indo-European | Romance | Latin | B1 |
| Sumerian | Isolate | — | Cuneiform | in progress |
| Swahili | Niger-Congo | Bantu | Latin | B1 |
| Swedish | Indo-European | Germanic | Latin | B1 |
| Tamil | Dravidian | South | Tamil | B1 |
| Telugu | Dravidian | South-Central | Telugu | B1 |
| Thai | Kra-Dai | Tai | Thai | B1 |
| Toki Pona | Constructed | None | Latin, Sitelen pona | B1 |
| Tulu | Dravidian | South | Kannada | in progress |
| Turkish | Turkic | Oghuz | Latin | B1 |
| Ukrainian | Indo-European | Slavic | Cyrillic | B1 |
| Vedic Sanskrit | Indo-European | Indo-Aryan | Devanagari | A1 |
| Vietnamese | Austroasiatic | Vietic | Latin | B1 |
| Yiddish | Indo-European | Germanic | Hebrew | B1 |
<!-- languages:end -->

**Levels are approximate.** They come from the vocabulary sizes and the units
of each course's path, and no exam stands behind them: "Level reached" means
every unit up to that level's milestone is written. How the levels relate to
CEFR and to national tests is in
[Proficiency levels](https://github.com/aaronified/fluenough/blob/main/wiki/Proficiency-Levels.md).

**Where the words come from.** Words in the courses built from 2026-11 onward come from Wiktionary (CC BY-SA), and example sentences from Tatoeba (CC BY), never from invented content. Every card's note names its source. These cards are sourced, not checked by a native speaker; the cards a reader still needs to check are listed in `docs/review-queue/`. Every language is at least at A1 except where Wiktionary has too little to go further: those courses are thin and say so in their notes, and a few (for example Ashokan Prakrit, whose Wiktionary entries are Māhārāṣṭrī and Śaurasenī Prakrit, not Ashokan) stay at their first words and phrasebook. Invented languages whose vocabulary is commercially owned (Klingon, Quenya, High Valyrian) are not included. The Level reached column in the table below shows how far each course goes.

**Why the courses stop at B1.** The aim is "a strong base, then real use": a
course gives you the base, and past B1 you move on to native media, books and
people. The Culture button on the Decks screen already lists the books, films
and songs each course recommends. Not built yet: books, films and songs you
bring yourself, with questions on them
([#215](https://github.com/aaronified/fluenough/issues/215)).

A course is tagged Alpha until its A1 units are written and Beta until its B1
units are. Two courses teach a notation rather than a language: the
International Phonetic Alphabet, and English Braille (uncontracted UEB, typed
on the app's own six-dot keyboard). Each is tagged Complete once its path is
written. See [wiki Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap).

The app comes with no decks. It downloads a language's decks from this
repository's `decks-live` branch when you choose it, and you can start once its
first five are in; after that it works offline. Fixed and new decks arrive
without an app update: once a day at most it asks whether to fetch them, and
Settings > Your languages > Languages lists each language, with an update
check and Remove in its sheet, and can turn the daily check off
([ADR-0037](https://github.com/aaronified/fluenough/wiki/ADR-0037-Decks-Download-From-Main)).

## Research and standards

The standards Fluenough follows and the research behind its design, as the
app's Settings > Research and standards page lists them. Research was read
from abstracts and summaries, and each line says whether it has been checked
against the publisher yet. This list is generated from
[`assets/citations.yaml`](assets/citations.yaml) by
`tools/readme_citations.py`.

<!-- citations:start -->

### Standards

- Council of Europe (2001). Common European Framework of Reference for Languages (CEFR). Levels A1 to B1, the B1 target and the themes of each level follow it. *(from abstracts, not yet checked)*
- International Organization for Standardization (2001). ISO 15919: Transliteration of Devanagari and related Indic scripts into Latin characters. Readings in Latin letters are based on its letters, with deliberate departures. *(from abstracts, not yet checked)*
- International Phonetic Association. International Phonetic Alphabet (IPA). How a word is said is written in the IPA. *(from abstracts, not yet checked)*
- International Organization for Standardization and the Internet Engineering Task Force. ISO 639 language codes and BCP 47 language tags. Languages are named by these codes, and so are the voices and recognisers the phone is asked for. *(from abstracts, not yet checked)*
- Unicode Consortium. The Unicode Standard. Every script is stored and drawn as Unicode text. *(from abstracts, not yet checked)*
- Open Spaced Repetition. Free Spaced Repetition Scheduler (FSRS). Reviews are scheduled with FSRS. *(from abstracts, not yet checked)*

### Research

**Spacing.** Reviews are spread out, further apart as you remember.

- Settles, B. & Meeder, B. (2016). [A trainable spaced repetition model for language learning](https://doi.org/10.18653/v1/P16-1174). ACL 2016, 1848-1858. *(from abstracts, not yet checked)*

**Testing.** You recall answers rather than reread them.

- Pan, S. C. & Rickard, T. C. (2018). [Transfer of test-enhanced learning: Meta-analytic review and synthesis](https://doi.org/10.1037/bul0000151). Psychological Bulletin 144(7), 710-756. *(from abstracts, not yet checked)*
- Carpenter, S. K. (2012). [Testing enhances the transfer of learning](https://doi.org/10.1177/0963721412452728). Current Directions in Psychological Science 21(5), 279-283. *(from abstracts, not yet checked)*
- Carpenter, S. K., Pashler, H. & Vul, E. (2006). What types of learning are enhanced by a cued recall test?. *(from abstracts, not yet checked)*
- Rizzuto, D. S. & Kahana, M. J. (2001). [An autoassociative neural network model of paired-associate learning](https://doi.org/10.1162/089976601750399317). Neural Computation 13, 2075-2092. *(from abstracts, not yet checked)*
- Kang, S. H. K., McDermott, K. B. & Roediger, H. L. (2007). Test format and corrective feedback modify the effect of testing on long-term retention. European Journal of Cognitive Psychology 19(4-5), 528-558. *(from abstracts, not yet checked)*
- Chan, J. C. K., McDermott, K. B. & Roediger, H. L. (2006). [Retrieval-induced facilitation: Initially nontested material can benefit from prior testing of related material](https://doi.org/10.1037/0096-3445.135.4.553). Journal of Experimental Psychology: General 135(4), 553-571. *(from abstracts, not yet checked)*
- Pyc, M. A. & Rawson, K. A. (2010). [Why testing improves memory: Mediator effectiveness hypothesis](https://doi.org/10.1126/science.1191465). Science 330(6002), 335. *(from abstracts, not yet checked)*
- Kang, S. H. K., Gollan, T. H. & Pashler, H. (2013). [Don't just repeat after me: Retrieval practice is better than imitation for foreign vocabulary learning](https://doi.org/10.3758/s13423-013-0450-z). Psychonomic Bulletin & Review 20(6), 1259-1265. *(from abstracts, not yet checked)*

**Skills.** Hear, Say and Write are kept apart, because practice in one way improves that way most.

- Laufer, B. & Goldstein, Z. (2004). [Testing vocabulary knowledge: Size, strength, and computer adaptiveness](https://doi.org/10.1111/j.0023-8333.2004.00260.x). Language Learning 54(3), 399-436. *(from abstracts, not yet checked)*
- González-Fernández, B. & Schmitt, N. (2020). [Word knowledge: Exploring the relationships and order of acquisition of vocabulary knowledge components](https://doi.org/10.1093/applin/amy057). Applied Linguistics 41(4), 481-505. *(from abstracts, not yet checked)*
- González-Fernández, B. (2025). [How is vocabulary learnt? An acquisitional sequence of L2 word knowledge](https://doi.org/10.1002/tesq.3342). TESOL Quarterly. *(from abstracts, not yet checked)*
- Webb, S. (2005). [Receptive and productive vocabulary learning: The effects of reading and writing on word knowledge](https://doi.org/10.1017/S0272263105050023). Studies in Second Language Acquisition 27(1), 33-52. *(from abstracts, not yet checked)*
- Webb, S. (2008). [Receptive and productive vocabulary sizes of L2 learners](https://doi.org/10.1017/S0272263108080042). Studies in Second Language Acquisition 30(1), 79-95. *(from abstracts, not yet checked)*
- Webb, S. (2009). [The effects of receptive and productive learning of word pairs on vocabulary knowledge](https://doi.org/10.1177/0033688209343854). RELC Journal 40(3), 360-376. *(from abstracts, not yet checked)*
- Laufer, B. & Paribakht, T. S. (1998). [The relationship between passive and active vocabularies: Effects of language learning context](https://doi.org/10.1111/0023-8333.00046). Language Learning 48(3), 365-391. *(from abstracts, not yet checked)*
- Mondria, J.-A. & Wiersma, B. (2004). [Receptive, productive, and receptive + productive L2 vocabulary learning: What difference does it make?](https://doi.org/10.1075/lllt.10.08mon). In Bogaards & Laufer (eds.), Vocabulary in a Second Language, John Benjamins, 79-100. *(from abstracts, not yet checked)*
- Steinel, M. P., Hulstijn, J. H. & Steinel, W. (2007). [Second language idiom learning in a paired-associate paradigm: Effects of direction of learning, direction of testing, idiom imageability, and idiom transparency](https://doi.org/10.1017/S0272263107070271). Studies in Second Language Acquisition 29(3), 449-484. *(from abstracts, not yet checked)*
- Griffin, G. & Harley, T. A. (1996). [List learning of second language vocabulary](https://doi.org/10.1017/S0142716400008195). Applied Psycholinguistics 17, 443-460. *(from abstracts, not yet checked)*
- Schneider, V. I., Healy, A. F. & Bourne, L. E., Jr. (2002). [What is learned under difficult conditions is hard to forget: Contextual interference effects in foreign vocabulary acquisition, retention, and transfer](https://doi.org/10.1006/jmla.2001.2813). Journal of Memory and Language 46, 419-440. *(from abstracts, not yet checked)*
- Terai, M., Yamashita, J. & Pasich, K. E. (2021). [Effects of learning direction in retrieval practice on EFL vocabulary learning](https://doi.org/10.1017/S0272263121000346). Studies in Second Language Acquisition 43(5). *(from abstracts, not yet checked)*
- Nakata, T. (2016). [Effects of retrieval formats on second language vocabulary learning](https://doi.org/10.1515/iral-2015-0022). International Review of Applied Linguistics in Language Teaching 54(3), 257-289. *(from abstracts, not yet checked)*
- Morris, C. D., Bransford, J. D. & Franks, J. J. (1977). [Levels of processing versus transfer appropriate processing](https://doi.org/10.1016/S0022-5371(77)80016-9). Journal of Verbal Learning and Verbal Behavior 16, 519-533. *(from abstracts, not yet checked)*
- Stewart, J., Gyllstad, H., Nicklin, C. & McLean, S. (2024). [Establishing meaning recall and meaning recognition vocabulary knowledge as distinct psychometric constructs in relation to reading proficiency](https://doi.org/10.1177/02655322231162853). Language Testing 41(1), 89-108. *(from abstracts, not yet checked)*
- Schmitt, N., Nation, P. & Kremmel, B. (2020). [Moving the field of vocabulary assessment forward: The need for more rigorous test development and validation](https://doi.org/10.1017/S0261444819000326). Language Teaching 53(1), 109-120. *(from abstracts, not yet checked)*
- Kremmel, B. & Schmitt, N. (2016). [Interpreting vocabulary test scores: What do various item formats tell us about learners' ability to employ words?](https://eric.ed.gov/?id=EJ1120126). Language Assessment Quarterly 13(4), 377-392. *(from abstracts, not yet checked)*
- Schmitt, N. (2014). [Size and depth of vocabulary knowledge: What the research shows](https://doi.org/10.1111/lang.12077). Language Learning 64(4), 913-951. *(from abstracts, not yet checked)*

**Listening for meaning.** Hear asks what a word means, not only how it sounds.

- Milton, J. & Hopkins, N. (2006). [Comparing phonological and orthographic vocabulary size: Do vocabulary tests underestimate the knowledge of some learners?](https://doi.org/10.1353/cml.2006.0048). Canadian Modern Language Review 63(1), 127-147. *(from abstracts, not yet checked)*
- Milton, J., Wade, J. & Hopkins, N. (2010). [Aural word recognition and oral competence in English as a foreign language](https://doi.org/10.21832/9781847692900-007). In Chacón-Beltrán et al. (eds.), Insights into Non-native Vocabulary Teaching and Learning, Multilingual Matters, 83-98. *(from abstracts, not yet checked)*
- Cheng, J. & Matthews, J. (2018). The relationship between three measures of L2 vocabulary knowledge and L2 listening and reading. *(from abstracts, not yet checked)*
- Zhang, S. & Zhang, X. (2022). [The relationship between vocabulary knowledge and L2 reading/listening comprehension: A meta-analysis](https://doi.org/10.1177/1362168820913998). Language Teaching Research 26(4), 696-725. *(from abstracts, not yet checked)*
- Uchihara, T., Saito, K., Kurokawa, S., Takizawa, K. & Suzukida, Y. (2025). [Declarative and automatized phonological vocabulary knowledge: Recognition, recall, lexicosemantic judgment, and listening-focused employability of second language words](https://doi.org/10.1111/lang.12668). Language Learning 75(2), 458-492. *(from abstracts, not yet checked)*
- Uchihara, T., Webb, S., Saito, K. & Trofimovich, P. (2022). [Does mode of input affect how second language learners create form-meaning connections and pronounce second language words?](https://doi.org/10.1111/modl.12775). The Modern Language Journal. *(from abstracts, not yet checked)*
- Sydorenko, T. (2010). [Modality of input and vocabulary acquisition](https://hdl.handle.net/10125/44214). Language Learning & Technology 14(2), 50-73. *(from abstracts, not yet checked)*
<!-- citations:end -->

## Documentation

The full documentation is in the [wiki](https://github.com/aaronified/fluenough/wiki). Start here:

- [Learner guide](https://github.com/aaronified/fluenough/wiki/Learner-Guide): what the app does and how each drill works.
- [Getting started](https://github.com/aaronified/fluenough/wiki/Getting-Started): install, first run, and the placement test.
- [Courses and paths](https://github.com/aaronified/fluenough/wiki/Courses-and-Paths): courses, paths, units and downloads.
- [Deck building guide](https://github.com/aaronified/fluenough/wiki/Deck-Building-Guide): how to write and check a deck.
- [Contributing](https://github.com/aaronified/fluenough/wiki/Contributing): ways to help, and how pull requests and review work.
- [Development setup](https://github.com/aaronified/fluenough/wiki/Development-Setup): building and testing the app.
- [Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap): what has shipped, and what comes next.
- [Licence](https://github.com/aaronified/fluenough/wiki/Licence) and [sources and attributions](https://github.com/aaronified/fluenough/wiki/Sources-and-Attributions).
