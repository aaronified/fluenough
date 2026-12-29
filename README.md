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
  <a href="#courses"><img src="https://img.shields.io/badge/languages-92-C2621D" alt="92 languages"></a>
  <a href="https://github.com/aaronified/fluenough/issues"><img src="https://img.shields.io/github/issues/aaronified/fluenough" alt="Open issues"></a>
</p>

<p>
  <a href="https://github.com/aaronified/fluenough/releases/latest"><b>Download</b></a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Courses-and-Paths">Courses</a> ·
  <a href="https://github.com/aaronified/fluenough-decks">Decks</a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Contributing">Contribute</a> ·
  <a href="https://github.com/aaronified/fluenough/wiki/Roadmap">Roadmap</a>
</p>

</div>

> **Decks have their own repository:
> [aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks).**
> The courses and dictionaries are there, with
> [how to write a deck](https://github.com/aaronified/fluenough-decks#how-a-deck-is-made),
> [how reviewing works](https://github.com/aaronified/fluenough-decks#how-reviewing-works)
> and the
> [licences of everything in them](https://github.com/aaronified/fluenough-decks/tree/main/third-party-licences).
> This repository holds the app and the tools.

> **Status: in active development (v0.21.0).** The app runs on Android phones,
> with the drills, spaced repetition, placement, stats, culture, a dictionary,
> private decks and deck reviewing built, and progress is saved on the phone.
> Many courses are still being written, and a feature not built yet is shown
> disabled, marked "Feature incoming". See
> [wiki Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap).

## Screenshots

A Bengali learner from English, three and a half weeks in.

<p align="center">
  <img src="docs/screenshots/hero.png" width="100%" alt="Three phones: the Today tab with the day's lesson and the words due by skill, the Bengali course path, and Progress with the words known, the achievements and the week's streak">
</p>

A lesson: new words are shown and then asked, and a word counts as learned only
when both of its answers are right.

<p align="center"><img src="docs/screenshots/learning-session.gif" width="230" alt="A learning session on a phone: new Bengali words are shown and one is asked what it means, then new sentences are shown and put in order; one sentence is asked again by ear, and Learned appears when both its answers were right"></p>

<details>
<summary>More: scrolling through the screens, and reviewing a deck</summary>

<table align="center">
  <tr>
    <td align="center"><strong>Deck path</strong></td>
    <td align="center"><strong>Today</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/deck-path.gif" width="230" alt="The Bengali course path: the course card, the unit up next, then the units and milestones after it"></td>
    <td align="center"><img src="docs/screenshots/today.gif" width="230" alt="Today: the day's lesson, the words due by skill, the streak, the situations to come and the day's fact"></td>
  </tr>
  <tr>
    <td align="center"><strong>Progress</strong></td>
    <td align="center"><strong>Reviewing</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/progress.gif" width="230" alt="Progress: the words and rules known, the level, achievements, the week's streak, mastery by skill, the hours and the weakest tags"></td>
    <td align="center"><img src="docs/screenshots/review.gif" width="230" alt="Reviewing the Bengali Family unit: the reviewer code, cards marked right or with a suggestion, and cards still to check"></td>
  </tr>
</table>

</details>

The phone in these pictures is the Samsung Galaxy S25 Ultra 3D model by
mistJS (CC BY 4.0), rendered with appscreen:
[picture credits](docs/screenshots/CREDITS.md).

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
- **Detailed stats on your learning habits.** The Progress tab shows the words
  and rules you know against what you have been taught; your level (A1, A2 or
  B1) from the path's milestones; a 7-day calendar with your streak; a
  six-point mastery star (grammar, script, read, write, hear, say); the hours
  you have spent and the hours left to the end of B1; your weakest tags; the
  cards you keep missing; and your achievement badges.
  ([Progress and stats](https://github.com/aaronified/fluenough/wiki/Progress-and-Stats))
- **Several scripts.** Hindustani is one course in Devanagari or Perso-Arabic
  (Urdu), Chinese in simplified or traditional characters and Punjabi in
  Gurmukhi or Shahmukhi; you choose one, or learn both. The second script is
  not on every card yet: many sentences are in the first only, as are many
  Punjabi words and its first decks. Each Indic course teaches its script
  first, or lets you learn in Latin letters and come back to the script later.
  Toki Pona can be read in Latin letters, in sitelen pona or both. Text in
  Latin, Cyrillic and Greek is drawn in one downloaded font per script, and for
  the other scripts the app shows a sample line, asks whether you can read it,
  and fetches the script's font only if it shows boxes.
- **Culture and recommendations.** The Culture button on the Decks screen
  switches the course path to a list of culture decks, then the books, films,
  songs and other works the course recommends. Each language has its own
  Culture options, and everything is open whatever your level.
- **A word is learned when you answer it twice.** A new word is shown, asked
  at once, and asked again in a different way two questions later; only when
  both answers are right does it join your reviews.
- **A dictionary.** The Words tab is a dictionary for most languages, with
  meanings, examples and forms; words in your decks are marked New, Learning or
  Known. Dictionaries download one language at a time.
- **Your own decks.** Add a deck takes a `.yaml` deck from a file or a secure
  link, and Settings, Your decks adds a private language, or your own version
  of a course, from a `.fnzip` file. Each is checked before it is added.
- **Speaking, including on the device.** Say listens through your phone's
  recogniser. For Telugu, an on-device listener can be installed from the
  Voices page, so it works offline.
- **Hear, Say, Read, Write.** The app's own skill model: each word has a
  separate schedule for each of the four, because you can recognise a word
  long before you can write it, and grammar is scheduled on its own. It is
  how Fluenough organises practice, not an exam or an official standard.
  ([Drills and skills](https://github.com/aaronified/fluenough/wiki/Drills-and-Skills))
- **Community reviews.** Many decks were written without a native speaker. A
  reader who knows both languages of a course can check them in the app, and a
  change reaches learners once another reviewer accepts it
  ([how reviewing works](https://github.com/aaronified/fluenough-decks#how-reviewing-works)).
- **Report a mistake.** The bug icon on a card, deck, unit, topic or culture
  item opens a short list of what is wrong with that one thing; a general
  problem report is in the Settings menu.
  ([Reporting a problem](https://github.com/aaronified/fluenough/wiki/Reporting-a-Problem))
- **Your language, too.** The app speaks English, Hindi, Bengali, Gujarati,
  Tamil and Telugu. The courses for India's modern spoken languages, and
  English, are also explained in Hindi or Bengali; a unit not yet written in
  the one you chose is shown in English and marked.
- **Add a language.** One search covers every language, with filters for
  level, script, region and kind; each row says how far its course is written,
  its size and what explains it.
- **Situations.** Tiles on Today lead to phrases for the taxi, the shops,
  eating, the doctor and other everyday scenes, in the courses that have them.
- **A quick start, and a phone that keeps up.** Two screens and your first
  lesson opens; Find my level skips what you already know. Home-screen widgets
  show what is due, a daily reminder is yours to turn on, and your progress can
  be backed up to a file and restored.

## Why Fluenough is different

Most drilling apps are built around one language and then stretched to fit
others. Fluenough inverts that: **a language is just data.** A deck is a text
file, the card model is a superset that accommodates Latin, syllabic and
logographic scripts alike, and grammar is described by pattern tables rather
than hard-coded rules. Adding a language means adding files, never code.

## Courses

Courses are taught from English. India's modern spoken languages can also be
learnt from Hindi or Bengali, and English is taught from those two. A course's
path lists its units in teaching order, up to B1 at most, with those not yet
written shown as "Coming". The list below is written every night from the index
of the [decks repository](https://github.com/aaronified/fluenough-decks).

<!-- languages:start -->
**92 languages**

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
| Cantonese | Sino-Tibetan | Sinitic | Traditional Hanzi | B1 |
| Catalan | Indo-European | Romance | Latin | B1 |
| Chhattisgarhi | Indo-European | Indo-Aryan | Devanagari | in progress |
| Classical Greek | Indo-European | Hellenic | Greek | A1 |
| Classical Sanskrit | Indo-European | Indo-Aryan | Devanagari | B1 |
| Dogri | Indo-European | Indo-Aryan | Devanagari | in progress |
| Dutch | Indo-European | Germanic | Latin | B1 |
| Egyptian | Afro-Asiatic | Egyptian | Egyptian hieroglyphs | in progress |
| English | Indo-European | Germanic | Latin | A1 |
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
| Hungarian | Uralic | Ugric | Latin | B1 |
| Indian Sign Language | Sign language | — | SignWriting | in progress |
| Indonesian | Austronesian | Malayo-Polynesian | Latin | B1 |
| Interslavic | Constructed | Slavic | Latin, Cyrillic | B1 |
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
| Latin | Indo-European | Italic | Latin | A1 |
| Lojban | Constructed | None | Latin | in progress |
| Magahi | Indo-European | Indo-Aryan | Devanagari, Kaithi | in progress |
| Maithili | Indo-European | Indo-Aryan | Devanagari | A1 |
| Malay | Austronesian | Malayo-Polynesian | Latin | B1 |
| Malayalam | Dravidian | South | Malayalam | B1 |
| Mandarin Chinese | Sino-Tibetan | Sinitic | Simplified Hanzi, Traditional Hanzi | B1 |
| Manipuri | Sino-Tibetan | Tibeto-Burman | Meitei Mayek, Eastern Nagari | in progress |
| Marathi | Indo-European | Indo-Aryan | Devanagari | B1 |
| Middle English | Indo-European | Germanic | Latin | A1 |
| Mizo | Sino-Tibetan | Tibeto-Burman | Latin | in progress |
| Mycenaean Greek | Indo-European | Hellenic | Linear B | in progress |
| Nepali | Indo-European | Indo-Aryan | Devanagari | A2 |
| Norwegian (Bokmål) | Indo-European | Germanic | Latin | B1 |
| Odia | Indo-European | Indo-Aryan | Odia | A1 |
| Old English | Indo-European | Germanic | Latin | A1 |
| Pali | Indo-European | Indo-Aryan | Devanagari | in progress |
| Pashto | Indo-European | Iranian | Perso-Arabic | A1 |
| Persian | Indo-European | Iranian | Perso-Arabic | B1 |
| Polish | Indo-European | Slavic | Latin | A2 |
| Portuguese | Indo-European | Romance | Latin | B1 |
| Proto-Indo-European | Indo-European | — | Latin | in progress |
| Punjabi | Indo-European | Indo-Aryan | Gurmukhi, Shahmukhi | A1 |
| Quechua | Quechuan | — | Latin | A2 |
| Rajasthani | Indo-European | Indo-Aryan | Devanagari | in progress |
| Russian | Indo-European | Slavic | Cyrillic | B1 |
| Santali | Austroasiatic | Munda | Ol Chiki, Latin, Devanagari, Eastern Nagari | in progress |
| Serbo-Croatian | Indo-European | Slavic | Latin, Cyrillic | B1 |
| Sindhi | Indo-European | Indo-Aryan | Perso-Arabic, Devanagari | A1 |
| Somali | Afro-Asiatic | Cushitic | Latin | in progress |
| Spanish | Indo-European | Romance | Latin | B1 |
| Sumerian | Isolate | — | Cuneiform | A1 |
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

**Where the words come from.** Decks name the outside sources they use,
Wiktionary and Tatoeba among them, and much else is written for the decks. Many
cards are not yet checked by a native speaker. The
[decks repository](https://github.com/aaronified/fluenough-decks) says how a
deck is made, what reviewers still need to check, and what is licensed how.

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

The app comes with no decks. It downloads a language's decks from
[aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks)
when you choose it, and you can start once its first five are in; after that it
works offline. Fixed and new decks arrive without an app update: once a day at
most it asks whether to fetch them, and Deck updates on the Languages page
(Settings > Your languages) checks, updates and can turn the daily check off
([ADR-0037](https://github.com/aaronified/fluenough/wiki/ADR-0037-Decks-Download-From-Main)).

**On an older version?** Update to 0.21.0 or later to keep getting new and
improved courses. Releases before it get none after 2027-03-31.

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
- [Fluenough decks](https://github.com/aaronified/fluenough-decks): the courses and dictionaries, reviewing, and their licences.
- [Deck building guide](https://github.com/aaronified/fluenough/wiki/Deck-Building-Guide): how to write and check a deck.
- [Contributing](https://github.com/aaronified/fluenough/wiki/Contributing): ways to help, and how pull requests and review work.
- [Development setup](https://github.com/aaronified/fluenough/wiki/Development-Setup): building and testing the app.
- [Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap): what has shipped, and what comes next.
- [Licence](https://github.com/aaronified/fluenough/wiki/Licence) (the app is GPL-3.0; the decks are CC BY-SA 4.0, with [third-party licences](https://github.com/aaronified/fluenough-decks/tree/main/third-party-licences)) and [sources and attributions](https://github.com/aaronified/fluenough/wiki/Sources-and-Attributions).
