# Plan: onboarding

Source of truth: this wiki page.

Status: built (issue #2611): work packages 1 to 11 of section 15. Approved by
the owner, 2026-12-28: "Seems okay. Build this.", with the choices in section
16. Where the build differs from the text, section 18 says so.
Written 2026-12-27; rewritten
2026-12-28 for design C alone, against `main` at 02d6b5670 (release 0.19.0),
with the two placement tests (section 7) added the same day. The mockup was
removed once built; the strings in the six interface languages are in
`lib/l10n`.

The owner, 2026-12-27: "The review option is buried in and the onboarding (this
needs to be tackled sooner than review) doesn't much talk about it. Plan a
proper onboarding for the app. Survey all major language learning apps."

The owner, 2026-12-28, on the three designs: "B is needlessly complicated. A and
C looks fine. Refine them further. In C, it jump starts learning. And that is
fine. We may introduce reviews after a while actually. Not everything needs to be
dumped asap. Think on those lines, and flesh out the two options."

The owner, 2026-12-28, on A and C: "C. But how will we get into reviewing? When
people select their known languages, just get their intent then and there (if
you want to participate in making fluenough better, you can review decks where
you know both target and native languages. Do you want to do that) once they
have selected at least 2 languages as known."

**Design A (lesson first, with the languages question on the first run) is
dropped: the owner chose C.** B (two doors) was dropped before it.

"Reviews" here means reviewing decks, not spaced repetition. The feature keeps
its name, **Review decks**. This comes before #2610 (streamlining the review
itself): it changes when and how reviewing is found, not how a card is reviewed.

## 1. What is wrong today

Walked in a web build on 2026-12-27.

- 14 screens come before the first exercise, and it takes 17 taps to answer it
  with the tour skipped, 20 with the tour read.
- No setup step, level offer, Today card or prompt names deck reviewing. It is
  under Settings, "Checking decks", off by default.
- From Today, a person who can review needs about 10 taps to a first question,
  and about 21 if the language they know is not listed yet.
- A course added from Languages, "Add a language", gets no "Find my level"
  offer. One added by running setup again does.
- A language added after setup changes nothing in a course already started:
  its letters are still taught, and it is explained as before.
- The daily reminder, the home-screen widget, backup and hard cards are never
  mentioned. Setup offers no restore from a backup file.

## 2. What binds the design

Checked in the code.

| Claim | Evidence, and the limit |
|---|---|
| No account is needed, and lessons work offline once decks are downloaded | A first run needs the network for the course list and the decks. Some phones recognise speech only online |
| The interface is in six languages: en, bn, gu, hi, ta, te | Three of them explain no course: see the next row |
| Courses are taught only from English, Hindi and Bengali | `decks/index.json` on `decks-live` at 4c6a7ff32: 95 languages, 158 courses, 94 from English, 32 from Hindi, 32 from Bengali |
| Reviewing needs both of a course's languages and both their own scripts | `ReviewerLanguages.canReview` (`lib/core/review/review_pairs.dart`); the script checked is the first that `assets/languages.yaml` lists (`SpokenLanguage.readKey`) |
| "Knows" means understand, speak, and read and write one script, each at "I get by" or better | `_knowsFully` (`lib/app/language_skills.dart`). The app's language counts, unless a course practises it |
| One known language with no script answer blocks every course | `scriptsAnswered`. A language added from search's "Add to the languages you know" gets no answer (read in code, not tried) |
| Turning reviewing on ticks no course | `reviewPairsOf` (owner, 2026-11-05): nothing is asked until a course is ticked |
| English may be held as known though never listed | `ensureEnglishKnown`: at a migration of an older install, where the app is not in Hindi or Bengali. A new setup does not do this |
| Speaking starts off, listening starts on | `Skill.onByDefault` (`lib/app/skill.dart`) |
| Text is capped at 1.4x | `AppSizes.maxTextScale` |
| Setup can be run again without losing progress | `OnboardingFlow(redo: true)` writes nothing until Save |
| No install date or app-open count is stored | The clock is the review log: its days survive backup and restore |
| A script read through another language is skipped only as a course starts | `learnLanguage`; lessons then read that course's own skills |
| A course keeps the language it was recorded in | `newlyMade` skips a language the course was already made in then (`lib/app/course_explaining.dart`) |
| Letters are dropped only when both Read and Write of the script are known | `LessonRules.knowsLetters`; with Read alone they are still taught |
| A language only known is offered no level test | The "Find my level" row is on a course being learned only (`language_page.dart`) |
| Run unchanged, the test would write credit and placed units | `writePlacementV3`, called when the run ends (`find_level_flow.dart`) |
| Decks of a language with nothing left to learn are removed at the next open, unless a course of it is ticked for review | `removeUnneededDecks` goes by `reviewPairs` |
| Only turning reviewing on makes the code; review files and sources need it | `Reviewing.turnOn`; `review_source.dart`, `review_file.dart` |
| 34 of 95 languages have no level test: their path is not written to A1, or they are a notation | `decks/index.json` on `decks-live` at 4c6a7ff32 |

## 3. What the research supports

19 language apps and 7 community-checking projects were surveyed on 2026-12-27,
and platform guidance on pacing on 2026-12-28. No app was installed. "Read" means
the page or source file itself was opened; the rest rests on search summaries.

| Finding | Source | Read |
|---|---|---|
| Teach by doing, prefer tips in context to one flow, postpone setup that is not essential | [Apple](https://developer.apple.com/design/human-interface-guidelines/onboarding), [Android](https://developer.android.com/design/ui/mobile/guides/patterns/onboarding) | Yes |
| Pace tips, "for example, once every 24 hours"; not to people who already used the feature; a dismissed tip stays dismissed | [Apple, help](https://developer.apple.com/design/human-interface-guidelines/offering-help), [TipKit](https://developer.apple.com/documentation/tipkit/highlightingappfeatureswithtipkit) | Yes |
| Ask for a favour (a rating) only after engagement, at a natural break, "at least a week or two" apart | [Apple, ratings](https://developer.apple.com/design/human-interface-guidelines/ratings-and-reviews) | Yes |
| Ask for a permission in context; for notifications, let people get familiar first | [Android](https://developer.android.com/develop/ui/views/notifications/notification-permission) | Yes |
| Ask to contribute after a person has shown they know or use the thing: Google Maps after a visit, Wikipedia two days after sign-up | [Google Maps](https://support.google.com/maps/answer/7421661), [Wikimedia](https://www.mediawiki.org/wiki/Growth/Constructive_activation_experimentation) | No |
| A tool can ask nothing at first run | [AnkiDroid](https://github.com/ankidroid/Anki-Android/blob/da0cc42cb818075a3f526e1a29aca5e0a85e9bfa/AnkiDroid/src/main/java/com/ichi2/anki/IntroductionActivity.kt) | Yes |
| Avoid: review switched off under experimental settings | [Tatoeba](https://github.com/Tatoeba/tatoeba2/blob/c9fca2c86a1a879f137d001a68ef917f627b47ae/templates/User/settings.php) | Yes |

No source gives a day-by-day schedule for a language app. The days and limits
below are my judgement. They cannot be measured: the app sends nothing home. When
to ask about reviewing is the owner's decision (section 6).

## 4. The design: start at once

Two questions, then the first lesson: the app's language and the course. The
level is offered on the way in and after lesson 1; other languages are asked
later, one card at a time. **When a person lists languages they know, and can
review a course with them, they are asked there and then whether they want to.**
Who says yes takes one short test, in a language they will review, before
getting a reviewer code.
A test of either kind that is skipped waits on one card on Today (section 7).
There is no checklist on Today, and nothing about reviewing in the first run.

## 5. First run, screen by screen

Copy the app had before this plan is in quotes. **Bold** copy is new, a draft;
the strings as built are in `lib/l10n`. Speaker buttons stay where the app has
them.

| Screen | What it holds |
|---|---|
| App language and welcome | "Choose the app's language", six tiles, the phone's one picked. "Fluenough", "Fluent enough.", "No account needed. Works offline once your language is downloaded." "Next". **I have a backup file** |
| Only where no course is explained in the app's language | Today's explain step: "No course is explained in {language} yet", "Which of these can you read?" |
| What to learn | "What do you want to learn?", the course finder, "Explained in ..." under the pick, **Change** where a course is made in more than one language, and today's question where it is explained in a language never asked about. For each chosen script that is neither Latin nor the app's own: a chip **I already read and write {script}**, off. "Start Español" |
| Which script, only for a course written in more than one | Today's sheet on picking it: "Which script for Hindustani?", each script or "Both" |
| Download | Today's download screen and its states. When the decks arrive: "Start Español", and under it a text button **I already know some Spanish** (the level test) |
| First teach card | The card, and **Swipe, or tap the arrow, to go on.** With no voice for the course on the phone, also the app's line "This phone has no voice for {language}, so the words can't be played." |
| Teach cards, first exercise | As today |
| First listening card | **Can you hear this?** "Yes, I heard it", "No, I heard nothing". On "No": **Check the volume, then try again.** "Try again", **Turn listening off**, which says **Listening is turned off. You can turn it on in Settings.** |
| End of lesson 1 | Today's summary plus one card: "Do you already know some Spanish?", "Find my level", "Not now". "Not now" moves it to the test card on Today (section 7) |

Notes.

- **Only what the first lesson cannot do without is asked.** The app language is
  kept although the phone usually knows it: a phone set to English may belong to
  someone who reads Hindi, and every later screen depends on it. The script chip
  is there because it decides what the first lesson is (letters or words). It
  costs no tap for someone who does not read the script.
- Ticking the chip marks Read and Write of that script as known, so no letter
  cards are taught; words are still read and typed in it. It names both
  because reading alone would still teach the letters. Japanese shows no
  script sheet, as today, and one chip, for kana: its kanji stay in lessons.
  The chip does not make the course's language a known one.
- The languages known are not asked here, so a first run never reaches the
  reviewing question. As today's setup does, it saves English as not known where
  English is assumed and nothing was said of it.
- The first screen still saves the app's language as known, its first script
  read, as today's does (`leaveApp`, `lib/app/setup.dart`). Without it, someone
  who starts in Hindi and later switches the app to English has Hindi listed with
  no script answer, which blocks every course.
- Not shown on a first run: the welcome as its own screen, the four tour slides,
  the sound check, "Should lessons be explained in ... too?" and "Check your
  choices". The sound check's two halves move to the first listening card and to
  the speaking offer. Minutes a day stay 15, skills their defaults.
- "Find my level" starts the existing test. No offer screen is queued after
  setup; each course is offered after its first lesson, and a skipped offer
  waits on Today.

## 6. The reviewing question

### The words

| Part | Copy |
|---|---|
| Title | **Help make Fluenough better?** |
| Body | **You can review decks where you know both languages. You know {a} and {b}. Do you want to do that?** |
| Small line under it | **After one short test you get a reviewer code, which is public; your mail address is not. You send your reviews from your own mail, always from the same address.** |
| Buttons | "No", "Yes" |
| After Yes | **First, one short test** / **Take a test in {language}, about five minutes. When you finish it you get your reviewer code, and the result goes with your reviews.** **{language} decks, {size}, for reviewing only. You will not be learning it.** "Later", **Take the test** |

{a} and {b} are the two languages of one course the person can review, by the
names the app uses: the first such course with the language just saved in it,
else the first in the list ("You know Telugu and English."). The Review decks
page lists them all. The small line is there because Yes takes the place of
today's turn-on dialog, which says both. Where no course the person can review
has a test, the small line keeps its old start, "Your reviewer code is public,
your mail address is not.", and Yes turns reviewing on at once: **Review decks
is on** / **You find it in Settings, and at the top of Decks.** "Got it".

### Who is asked

All three hold:

1. They have not been asked before.
2. Reviewing is off and was never turned on or wished for on this phone (no
   reviewer code, no reviewer key, no wish recorded, "How reviewing works" not
   seen).
3. At least one of Fluenough's own courses can be reviewed by them: `canReview`
   is true for a course in the deck index, downloaded or not, or of a deck that
   came with the app or was downloaded. So both languages known, the app's
   language counting, and both own scripts read.

Decks the learner added and private languages do not count. Today's
`offeredPairs` counts every pair on the phone, so an imported deck with a pair
Fluenough does not teach, such as Telugu from Tamil, would bring the question
with nothing of Fluenough's to check (read in code, not tried). The Decks row and
the page's course cards follow the same rule; today's "Languages you review" list
stays as it is.

**Two known languages do not make one.** For example:

| Knows | Why there is nothing to review |
|---|---|
| Telugu and Tamil | Neither is taught from the other |
| Hindi and Spanish | Spanish is taught from English only |
| English, and Hindustani read only in the Urdu script | The script checked is Devanagari |

### When

The trigger is one change: **the courses the person can review go from none to at
least one.** The app compares before and after wherever a language's page or its
sheet of skills closes (Stop learning closes the page too), and on a Save of
setup gone through again, and asks then. Someone who already had such a course
and was not asked gets the card after a lesson instead.

| How the languages became known | When the question appears |
|---|---|
| The card "Do you know another language well?" (section 8), then "Add a language you know" | On leaving that language's page |
| Settings, Your languages, Languages I know: a language added, or its levels or scripts raised | On leaving the language's page, or closing its sheet of skills |
| A language being learned, marked as known: the skills sheet on its course card, its course page, the Decks tab's sheet for a skipped script, or Stop learning, which leaves its levels in Languages I know | As that sheet or page closes |
| "Add a language you know" on the Review decks page | On leaving the language's page, back on Review decks |
| Going through setup again | After a Save that gives the first course. Done with nothing changed asks nothing |
| The app's language changed in Settings: the new one counts as known and the old one stays listed | No dialog, as that sheet has no save step: a card after a lesson, on a later day |
| Already had one, or nobody saved anything: an update, a restored backup, a course newly made | A card after a lesson, on a later day than the update or restore, under the pace rules (section 8) |

It is never asked in the first run, at app open or in a lesson. Taking a language
away asks nothing. Where a dialog is named above, the person is at their
languages right then, and no pace rule holds it back. Where the same save also
brings "skip these letters?" or "explain in this language?" (section 8), those
come first and this last, so three dialogs can follow one another.

The search's "Add to the languages you know" records no script answer, and one
known language without one blocks every course. So it asks nothing, and the
Review decks page says which language to answer for (below).

### The answers

- **Yes** records that the person wants to review, and offers one test (section
  7 says which). No code is made and nothing is ticked or downloaded until "Take
  the test"; the code comes when the test is finished (section 7). "Later", the
  back button or leaving puts the test on Today's card.
- **No** is kept and it is never asked again, a restore on the same phone
  included (section 8). It cannot follow someone to a new phone from a backup
  made before it. The back button counts as No; tapping outside does nothing.
  The row in Settings stays.
- **On the card after a lesson** the two answers sit side by side. After Yes the
  card holds the test offer. Leaving the summary without answering also counts
  as asked.

**Main downside:** a test now stands between Yes and the first review, and some
will put it off. The card on Today brings it back twice. After the code, nothing
reminds them to tick a further course.

### When there is none, and when one comes later

With no course to review nothing is shown and nothing is stored. Review decks is
still in Settings; its page says "No courses you can review yet", why, and "Add a
language you know". As soon as a later language, a newly read script or a newly
made course gives them one, they are asked, then or on a card after a lesson.
Where the deck list has not arrived yet, only the courses on the phone count,
and the card asks later.

Where a known language has no script answer, the general reason would be wrong:
nothing can be reviewed, whatever else is known. The page then shows today's
"Tell us which scripts you read" and a button named for that language, which
opens its page.

This replaces the invitation on the 9th practice day, its band on Today and its
repeats.

## 7. The two placement tests

The owner, 2026-12-28: "And onboarding then will include the option to take
placement for review as well as the learning languages". "If skipped, these
cards can persist in the today page (dismissible, and upon dismissal, they will
say how to take them from settings pages). And they will comeback after 5-10
days (twice only, no more after that) if the placements are not done for review
but review intent is still there. The reviewer id will be assigned after they do
the review placement." And on the normal level test having guessable questions:
"Its okay for now as we cannot do better".

| | Level test | Review test |
|---|---|---|
| For | a language being learned | a language to be reviewed (the course's taught language) |
| What runs | "Find my level" | the same run, recording only that it was taken |
| Writes | credit in the review log, placed units, verified marks | the date, the explaining language and the result, nothing else |
| Decides | where lessons start | nothing about lessons; the reviewer code follows it |
| "Beginner" answer | there | not there |
| 34 of 95 languages with no test | none offered | none offered (see "The reviewer code") |

Neither has a pass mark. The review test is the normal one, so it has the same
guessable questions; the owner accepts that for now. Its result is a note for
whoever reads the reviews, not proof.

### The review test

- **Records only.** No credit in the review log, no placed units, no verified
  marks, the language not added to lessons. No calibration outcome or profile
  version, no "you said more than this" note, and an earlier placement is not
  withdrawn. The review mode calls neither `refreshPlacementSignals` (which the
  level test runs before its questions for a language tested before) nor
  `keepOldLevel`, and shows no re-check of an unconfirmed placement.
- Its paused run has its own setting, `review_runs`, by language, so it never
  meets a level test of the same language. `placement_runs` cannot hold a
  second key: `restore()` keeps only keys of two or three letters there, and it
  runs at every app open (`settings.dart`, `stored_settings.dart`).
- Questions are explained in the language the reviewed course is taught from:
  Telugu from Hindi is asked in Hindi.
- "How well do you know Telugu?" has no "Beginner". Where a course is written
  only to A1, one answer is left and the screen is skipped.
- It ends on "Test finished", the code, "Answer one question" and "Done". It
  shows no unit to start at and no "Change".
- It can be taken again. The latest result replaces the one before. The course's
  card on Review decks says "Taken {date}", with "Take again"; where none is
  taken it has "Take the test".

### The reviewer code

- **It is made when a review test is finished, whatever the result.** Until then
  reviewing stays off, so nothing can be reviewed or sent.
- One finished test is enough. A further language's test is offered on its
  Review decks card and the language's page, not on Today, with no word of a
  code; its reviews can be sent without it, and their files say so.
- **No test is needed** by someone who already has a code or a good signed
  reviewer key. They get no test card, no "Take the test" at turn-on and no text
  that promises a code.
- **Without a test the code is made only where no course the person can review
  has a test:** Yes, or turning reviewing on, then makes it at once, as today.
  If that becomes true while someone waits, it is made then. It is never made
  this way before the deck list has arrived, and it is kept when a language with
  a test comes later. Someone waiting who can review no course at all, as after
  lowering a level, goes on waiting: that is no way past the test.
- Where they can review a course with a test, ticking a course without one does
  not make the code. Its card on Review decks says **No test for {language} yet.
  A short test in another language gets you your code.**
- The result goes with the reviews, as a new field `review_test` in each review
  and questions file. The mail bot does not read it, so the public issue does
  not show it.

### Where each is offered

| When | Level test | Review test |
|---|---|---|
| First run, download screen | "I already know some Spanish" | Not offered: the first run asks no second language |
| After lesson 1 | Card on the summary: "Find my level", "Not now" | |
| A course added | Offer screen: "Find my level", "Start at the beginning" | |
| Yes to the reviewing question, dialog or card | | "First, one short test": "Take the test", "Later" |
| Review decks turned on by hand, with no code or key | | The turn-on dialog, "Take the test" |
| Review decks, a course card whose language has a test | | "Take the test" |
| A unit's "Review" button, while waiting for the code | | "First, one short test": "Not now", "Take the test" |
| Setup again | A new course gets today's offer | As for Yes, after a Save that gives the first course |
| Today | The card below | The card below, while there is no code |
| Settings, any time | Your languages > the course > "Find my level" (there today) | Review decks > the course; Your languages > Languages I know > the language > "Test to review" (both new) |

A dialog offers one test: that of the course in question (the one the question
names, or the unit's) where they can review it and its language has a test; else
of the first course in the list they can review that has one. At turn-on by
hand, ticked courses come first. Others are picked on Review decks. Yes still
ticks no course. "Take the test" ticks that language's course under Languages
you review and downloads it.

### The card on Today

**One card holds every test waiting.** Today never has one card a language.

What is waiting:

- **A level test:** a course being learned that has a test, not taken and not
  placed, whose offer was skipped: "Not now" or leaving the summary, or "Start
  at the beginning". Not tapping the download screen's link is not a skip.
  A **Beginner** answer, wherever "Find my level" was opened, ends that
  course's offer and card for good (stored in `intros`): with nothing placed
  the app writes nothing then (`find_level_flow.dart`), so the course would
  still look untested.
- **A review test:** the person wants to review (said Yes, turned Review decks
  on, or tapped "Take the test"), has not turned it off, and has **no code and
  no good key**. The languages are those of the ticked courses that have a test,
  or where no ticked one has, of the courses they can review that have one.

A test dismissed is off the card until it returns.

| Waiting | Title | What it holds |
|---|---|---|
| One level test | Today's offer: **Do you already know some Spanish?** | Its text, "Find my level" |
| One review test | **Short test: Telugu** | About five minutes, the code, the download's size, "Take the test" |
| Two or more | **Short tests waiting** | A row a language, each with "Start": its name, then "Finds where your lessons start" or "For reviewing, 5.6 MB to download". At most three rows, then "Show all" |

The card has one dismiss button, a cross at the top read as "Not now". There it
is in view with the title at 1.4x, where a button under the rows was below the
fold.

**"Not now"** (the cross) turns the card into where to find the test, with
"Got it". Nothing goes on a timer, and leaving Today clears it too.

- Title: **You can take it later** (or **them**).
- Up to two tests, a line each: **Spanish: Settings › Your languages › Español ›
  Find my level**, **Telugu: Settings › Review decks**.
- Three or more: **In Settings:**, then one short line for each kind, **Level
  tests: Your languages**, **Review tests: Review decks**. Full paths pushed
  "Got it" off the screen at 1.4x.
- While a return is left: **The review test will show here again in a week.**

**Return.**

- A review test comes back 7 calendar days after "Not now", at most twice (the
  owner said 5 to 10 days, twice), so it shows three times in all. Only while
  there is no code and the person still wants to review. **The count is one for
  the person, not one for each language:** "Not now" dismisses the review tests
  as a whole, and a language added later brings nothing forward and starts no
  new count.
- A level test never comes back after "Not now". Settings keeps it.

**Pace.** The card is a reminder of an offer already made, not an invitation: it
is not counted and needs no gap. Today holds at most one card that can be
dismissed, in this order: the web install hint, "Make the day shorter?", the
test card, the review band. Rule 3 of section 8 holds for it (catching up, the
first day back, an open with What's New). Rule 5 does not: its returns are the
ones above. Invitations on the summary go on as before.

### Wants to review, with no code yet

| Where reviewing appears | What it shows |
|---|---|
| Settings row "Review decks" | "One short test to go" |
| Review decks page | The switch on, "Your reviewer code comes after one short test". Each course card: "Take the test", or the line for a language with no test. Languages you review and "How reviewing works" as today. No code, Reviews to send, Daily questions, Flagged or Waiting for review |
| Row at the top of Decks | "Telugu: one short test to go", naming the test that would be offered |
| A unit's "Review" button | "First, one short test" |
| "To review" marks, card review buttons, the review queue | Not shown, as with reviewing off |
| Today | The test card; no review band, no daily questions |
| A known language's skills sheet | "Fit your level to be able to review" becomes a button, "Take the test to review", with the size. Only for a language with a test, no record in `review_tests` and a course they can review; otherwise, and once there is a code, there is no line |
| A known language's page | The row "Test to review Telugu": "Not taken" and the size, or the date. Only for a language with a test and a course they can review. It stays after the code |
| Support page's "Review decks" button | Opens the page, as today |
| Deck downloads | Ticked courses are kept; the review queue is not fetched |
| Mail | Nothing to send; no send button is shown |

Turning Review decks off before there is a code ends the wish and unticks the
courses, so their decks go at the next app open. With a code, off keeps
everything, as today.

### Downloads

- **Level test:** nothing extra. The course is on the phone for its lessons.
- **Review test:** the whole course of the language, explained in the reviewed
  course's source language, with English, which fills its gaps. Telugu is
  5.6 MB from English, 7.9 MB from Hindi and 7.8 MB from Bengali (the index of
  `decks-live` at 4c6a7ff32; fonts not counted). Wherever the test can be
  started and the decks are not on the phone, the size is said there, with no
  second question: the dialogs (after Yes, at turn-on, from a unit's button),
  the card on Today, a course card, under the skills sheet's button and in the
  language page's row. Offline or a failed download shows the app's message, and
  the card stays.
- **Removed** as today's review decks are: once the course is unticked or
  removed, at the next app open (`removeUnneededDecks` goes by `reviewPairs`).
  The record of a test taken stays.

### Texts that promise a code at switch-on

| Where | Today | Becomes |
|---|---|---|
| `reviewTurnOnBody` | "You get a reviewer code, made on this phone." | **You get a reviewer code after one short test.** |
| `reviewFirstBody` | "Turn on “Review decks” in Settings and the app makes your reviewer code." | **Turn on “Review decks” in Settings and take a short test.** |
| `reviewGuideCodeBody` | "Turning on reviewing makes your reviewer code on this phone" | **Your reviewer code is made on this phone when you finish your first review test** |
| `languagesFitLevel` | "Fit your level to be able to review", no button | **Take the test to review**, a button |
| `wiki/Reviewing-Guide.md` and `docs/REVIEWING.md`, step 2 | The code at switch-on | The code after the test |
| `wiki/Profiles-and-Settings.md` | The sheet's line | The button |

The new words about the test and the code show only while there is no code and
no good key. With one, the turn-on dialog and the unit button's "Turn on
reviewing first" keep today's words less the sentence about the code. The
reviewer key's text ("makes your reviewer code for you") stays true. The
reviewing question's small line changes too (section 6). The new wording needs
all six interface languages.

### Stored, backed up and restored

| What | Where | In a backup |
|---|---|---|
| Wants to review | new `review_wish` | reviewer part |
| Review tests taken | new `review_tests`, by language: date, explaining language, result | reviewer part |
| The card | `intros`: `level_card:<code>` and `review_card`, the days each was dismissed | settings part |
| A paused review run | new `review_runs`, by language | settings part |
| The reviewer code | `rater_code`, as today | reviewer part |

A restore today sets whatever a backup lacks back to its default, so these are
merged instead. A test or a dismissal on the phone stays and the backup's are
added; where both have one for a language, the phone's stands. The wish is on if
the phone or the backup has it. A restore that leaves reviewing on with no code
counts as a wish: the card shows, or where no course they can review has a test,
the code is made.

## 8. After the first run: the introduction schedule

Two kinds, so the limits bite only where they should.

- A **hint** is one line or one question in place, about what the learner is
  doing right now. It is not counted.
- An **invitation** asks them to try something they did not just ask for. The
  rules below apply to it. The reviewing question at a save is not one; its card
  after a lesson is.

A **practice day** is a day with at least one answer in the review log, not
counting the credit the level test writes there (`placement_credit.dart` keeps
its moments). "Day 4" is the fourth such day, so time away never piles up asks.

### Pace

1. At most one invitation a day, and never two on one screen.
2. At least one practice day with none between two invitations. After the 14th
   practice day, at least 7 calendar days.
3. None after a lesson of a course that is catching up ("Catching up: no new
   words today"), and none on Today while it is shown; another course's backlog
   blocks nothing. None on the first practice day back after more than 14 days
   away. None in an app open in which the What's New sheet, the deck update
   question or the font check opened; the next open is not affected. None on
   the day the offers were filled, which is the day of an update or a restore
   (section 11).
4. Never a dialog at app open, never in the middle of a lesson, never a
   notification.
5. "Not now", or leaving the screen without answering, ends that offer. Where a
   second offer is allowed it comes no sooner than 30 days and 10 practice days
   later. There is never a third. The test card of section 7 keeps its own rule.
6. Using a feature cancels its invitation for good. Running setup again brings
   none back.

Someone who practises once a week or once a fortnight still gets the
invitations, more slowly. Someone who comes less often than that gets none.

**When two are due**, the first in this list wins and the others wait: find your
level, shorter days, hard cards, reading without Latin letters; speaking; the
reviewing card; daily reminder; languages you know; widget; backup. Learning help
comes before habit, and habit before keeping things.

### Invitations

| Invitation | When | Where | Copy | Not now | Offered again | Never shown when |
|---|---|---|---|---|---|---|
| Find your level | The first finished lesson of each course that the rules allow (day 1 for the first); the course has a test | Card on the summary | "Do you already know some Spanish?" "A short test, about five minutes, finds where you should start. You can also take it later from Settings." "Find my level", "Not now" | Moves it to the test card on Today (section 7) | No | Test taken, level placed or "Beginner" answered |
| Shorter days | Day 3 or later; per course, 2 of the last 3 days its daily session was opened ended neither finished nor with its minutes used; more than 5 minutes set | Card on Today, with that course shown | **Make the day shorter?** **The last days did not fit. Try {less} minutes?** **Use {less} minutes**, **Keep {minutes}** | Keeps the minutes | Once per course | Minutes changed by hand |
| Hard cards | The first time 3 cards are leeches | Card on the summary | **{count} cards you keep missing** **See them together, to reset them or set them aside.** **See them**, "Not now" | Ends it; Progress keeps the row | No | Already offered |
| Reading without Latin letters | "Script learned" is earned and the Latin reading is on | Card on the summary | **You can read {script} now** **Hide the Latin letters on reading cards?** **Hide them**, **Keep them** | Keeps them | No | Already hidden; course in Latin script |
| Speaking | Day 2, a word learnt, speaking off, the phone can recognise the language | One screen after "Start", before the lesson | **Say the words too?** **Fluenough needs the microphone to hear you say it.** "Continue" (the phone then asks), "Not now" | Lesson starts without speaking | Once | Speaking on, or used and switched off; no recogniser; microphone refused |
| The reviewing question, as a card | Section 6, last row | Card on the summary | Section 6 | ("No") Ends it | No | Already asked; reviewing on or once on; no course to review |
| Daily reminder | Day 4; off; not the web app | Card on the summary | "Daily reminder" "One reminder a day, only on days with cards due, at the time you pick." **Remind me**, "Not now" | Ends it; Settings keeps the switch | Once | On, or time changed; web |
| Languages you know | Day 6; no language but the app's has a level for Understand or Speak. A reading answer does not count | Card on the summary | **Do you know another language well?** **Lessons can be explained in it, and you can skip the letters of a script you read.** "Add a language you know", **No other language** | "No other language" is final; leaving the card ends this offer | Once, unless "No other language" | Another language has a level for Understand or Speak |
| Home-screen widget | Day 12; Android; the phone reports no widget and can add one | Card on the summary | **Put today on your home screen?** **A widget shows what is due and opens your lesson.** **Add it**, "Not now" | Ends it | No | A widget is there; web |
| Backup | Day 21 | Card on the summary | **Save a copy of your progress?** **A backup file can move it to another phone.** **Back up**, "Not now" | Ends it | No | "Back up now" has succeeded, or a file was restored |

"Remind me" turns the reminder on at 19:30, asks for the notification
permission, and shows the app's "Notifications are off" if refused. "Add it"
uses the phone's own "add widget" box.

### What the languages card leads to

Today a language added later changes nothing in a course already started
(section 2), which would make the card's two promises false. So when Languages I
know has saved a language while a course is started, leaving that language's page
asks, each only where it applies:

| Asked when | Copy | Yes does |
|---|---|---|
| The language's Read is "I get by" or better in a script whose letters a started course still teaches | **Skip the Devanagari letters in Marathi?** **You read Devanagari. Words are still read and typed in it.** **Skip the letters**, **Keep them** | Marks Read and Write of that script as known in those courses, so letter cards are no longer asked. The log is untouched |
| A started course with no explaining language chosen by hand is made in the language, which is read "I get by" or better | **Explain Marathi in Hindustani?** "You will not lose progress, whichever you choose." "Switch to Hindustani", "Keep English" | Moves the course's lessons and downloads that layer |

Then the reviewing question, where it is due. So someone who starts Marathi
without ticking the chip, and adds Hindustani on day 7, can drop the letters,
have it explain the lessons from then on, and is asked about reviewing it. The
letter lessons of the first six days stay done.

### Hints, shown in place and not counted

| Hint | When | Copy | Gone for good |
|---|---|---|---|
| Swipe | First teach card ever | **Swipe, or tap the arrow, to go on.** | After the first swipe |
| Sound | First listening card | **Can you hear this?** | After an answer |
| Level for an added course | A course added from Languages that has a test (today it gets none; one added by running setup again already gets the offer) | "Do you already know some {language}?" "Start at the beginning" moves it to the test card (section 7) | Once per course |
| Language bar | The first time Today has two courses | **Tap the name, or swipe it, to change language.** | After the first switch |
| Script chip | Under a picked course, as above | **I already read and write {script}** | With setup |
| No voice | First teach card of a course with no voice on the phone; no listening card comes then | "This phone has no voice for {language}, so the words can't be played." | Once per course |

The hints the app has stay as they are: the script guide, the HeliBoard line on
the first typed answer, "Long-press the speaker", the "no voice" tile, "Can't
speak or listen now", "Speech is recognised online only", "Catching up", the
info dot on the skill tiles and the unreviewed-deck notice.

### Never prompted, only found by looking

| What | Where it is found |
|---|---|
| Daily minutes, up or down | The buttons on Today's card; Your languages |
| Practising one skill, pace arrows, How you learn | Today's skill tiles, with the hint and info dot they have |
| Streak, progress, achievements | Today's card, Progress; "New badge" on the summary |
| Learn or relearn a unit, Keep going, another lesson | Unit and deck pages; the summary |
| Voices, autoplay, speech rate, pausing a skill, "Adjust to me" (on already) | Settings, Activities and memory; the buttons on a card |
| Romanisation and IPA settings, fonts, appearance, app language | Your languages; Look and language |
| A second language, stopping one, explained-in | The language bar's Add; Your languages. The app never pushes a second course |
| Path search, why a unit is closed, number practice, topics | Decks and unit pages |
| Culture, recommended works, situations, the daily fact | Their own cards on Today, which show themselves |
| Dictionary | The Words tab, and its download pane |
| Deck updates and offline, own decks, private languages | Your languages and Settings; the update question as today |
| Report a mistake, review a unit or a card | The notice on a deck; buttons that appear once reviewing is on |
| Adult content (18+) | Your languages. Never suggested |
| Run setup again, restore, export the review log | Your languages; Your data; the link on the first screen |
| App updates, app log, report a problem, support | Settings |
| Web only: install on the home screen | Today's card, as today |

Profiles, PIN, cloud backup and CSV import are marked incoming and are not
introduced. The reviewer key is hidden.

### What is stored

One new setting, `intros`: for each id the days it was offered and whether it is
done or refused. The ids are `level:<code>`, `shorter_days:<code>`,
`reading:<code>` (per course), `hard_cards`, `speaking`, `review_ask` (with the
answer), `reminder`, `languages`, `widget`, `backup`, and the hints (`swipe`,
`sound`, `language_bar`, `no_voice:<code>`), and `level_card:<code>` and
`review_card` for the test card (section 7), and `review_held`, the days the
reviewing question's card was held back after a change of the app's language
(section 6). They are permanent. With them go the
version of the offers it was filled for and the day it was filled (section 11).
It is written by `toStored()` and `restore()`, so backups carry it.

**Restoring a backup merges `intros`; it never replaces it.** Today a restore
replaces the settings, and a setting the backup lacks goes back to its default
(`Backups.restore`, `lib/app/backups.dart`). Done that way, a backup made before
an answer would empty `intros` and the person would be asked again. So would the
backup the old app keeps as an update downloads, which has no `intros` at all.
Filling it from history (section 11) cannot recover a No: there is no reviewer
code, key or guide to find. So a restore keeps every done or refused entry
already on the phone, adds the backup's (where both have one for an id, the
phone's stands) and joins the days offered. This covers the reviewing question,
"No other language" and every "Not now". None of them can follow someone to a new
phone from a backup made before it.

Shorter days needs a second record: the days a course's daily session was
opened, beside `finished_days`, which holds only the days it ran to its end.

Widget, microphone and notification permission are per phone and read from the
phone. Backup is marked done in `intros` when "Back up now" succeeds or a file
is restored: the kept backups are pruned to the five newest of any kind, so they
cannot say.

## 9. Review decks: where it is

**From the first day, with no badge or dot.**

| Entry | Who | What it does |
|---|---|---|
| Settings row **Review decks** (today "Checking decks"), with "Help review decks in languages you know" | Everyone | Opens the page |
| Row at the top of Decks, **Review decks** | Those who can review | Opens the page |
| Support page's "Review decks" button | Everyone, as today | Opens the page |

**The page.** Where a course qualifies: a card per course ("Telugu, from
English", "No native speaker has checked this course.", **Answer one
question**, or before there is a code the download's size and **Take the
test**, or the line for a language with no test, section 7), then today's
switch, today's rows that go with it, and "How reviewing works". Where none
does: "No courses you can review yet", why, and "Add a language you know",
which opens the add sheet over this page. Where a script answer is missing, it
names that language instead (section 6).

**One question.** "Answer one question" shows a daily question of that course.

- With a code and the course on the phone: at once, 1 tap.
- With a code and the course not on the phone: today's download question
  ("Download Telugu to review it?"), which also ticks the course. 2 taps.
- With no code: the button is "Take the test", and the test's end page leads to
  the question. Where no course they can review has a test, it is today's
  turn-on dialog with the download added (**{language} decks, {size}, for
  reviewing only. You will not be learning it.**), which makes the code. 2 taps.

"How reviewing works" waits for the first full card review instead of opening at
turn-on.

**Someone who came only to review** picks any course, closes the lesson, opens
Settings, Review decks, "Add a language you know", sets the levels, leaves the
page, says Yes, takes the test and answers one question: 17 taps and the test
from first launch (section 13). The reviewing guide in the repository should
name the path.

**After the code is made**, Today may show one quiet band for the learner's own
work ("Telugu: 10 questions today", or answers waiting to be sent from 3 up),
with a close button that hides the band for good. It needs a ticked course. It is
not an invitation.

## 10. The first two weeks, day by day

Assumed: Android, practises every day and finishes, no catching up, no update
prompts, declines every invitation. **New**: app in English, knows only English,
learns Spanish. **No English**: app in Hindi, knows only Hindi, learns Bengali.
**Reviewer**: app in English, also knows Telugu, learns Spanish, adds Telugu
when asked, says Yes; one **puts the test off** each time, one **takes it** at
once. A dash is a day with no prompt at all.

| Day | New | No English | Reviewer, puts it off | Reviewer, takes it |
|---|---|---|---|---|
| 1 | Setup: 2 questions. Swipe, sound. Level card: "Not now". Test card on Today: "Not now", where it is | The same, in Hindi | The same as New | The same as New |
| 2 | - | - | - | - |
| 3 | Speaking | Speaking | Speaking | Speaking |
| 4 | - | - | - | - |
| 5 | Reminder | Reminder | Reminder | Reminder |
| 6 | - | - | - | - |
| 7 | Another language? "No other language" | The same | Adds Telugu. **Yes.** "Later". Test card: "Not now" | Adds Telugu. **Yes.** **Takes the test**: the code |
| 8 | - | - | - | By their own choice: Decks, Review decks, one question |
| 9, 10, 11 | - | - | - | Own questions on Today |
| 12 | Widget | Widget | Widget | Widget |
| 13 | - | - | - | Own questions on Today |
| 14 | - | - | Test card returns: "Not now" | Own questions on Today |
| Invitations | 5 | 5 | 5, and the reviewing question | 5, and the reviewing question |
| Test cards on Today | 1 | 1 | 3 (days 1, 7, 14) | 1 |

Outside the table: day 21 brings the backup card, and for the reviewer who puts
it off the test card's last return (shown, then never again). A course in a script brings
"You can read ... now" when the script is learnt, and hard cards or shorter days
come when their condition is met; each takes that day's one place and pushes the
rest along. A reader of only Gujarati, Tamil or Telugu has no course explained in
their language: no onboarding fixes that.

## 11. Updating from 0.19.0 with history

- No setup, and nothing before Today changes.
- The update day shows What's New and nothing else from this plan. The Today
  band for someone already reviewing starts the next day.
- At once, and without prompting: the Settings row is named "Review decks", a
  Decks row appears for those who can review, and the page has its course cards.
- A fresh install stamps `intros` with the current version of the offers at
  first launch. Any other install has it filled from history when a version
  first brings an offer, for that offer, and again after restoring a backup, on
  top of the merge of section 8:

| Marked done | Evidence |
|---|---|
| Swipe, sound, language bar | Any answer in the log |
| Find your level (each course already started), languages you know | `learningChosen`: setup asked both |
| Speaking | `learningChosen`: setup had its sound check. The answer itself is not kept, only the two switches |
| The reviewing question | Reviewing on, a reviewer code or key, or the guide seen |
| Daily reminder | On, or the time changed |
| Hard cards, reading | Already true at the update: the learner has lived with them |
| Widget | The phone reports one |
| Backup | A backup made by hand or read from a file is among those kept. One pruned away means one more ask |

- **Someone who already knows two languages and never turned reviewing on** gets
  the question once, as a card after a lesson, from the day after the update and
  never on it. Saving a language does not bring it forward. Someone who had no
  course to review, and adds the language that makes one, is asked at that save.
- An older install may hold English as known though the learner never listed it
  (section 2). The rule counts it, so they may be asked. The question names both
  languages, and No is final.
- Then what else is left, at least 7 days apart: daily reminder, widget, backup.
  Shorter days only when its condition is met.
- Already reviewing, or with a code and reviewing off: code, ticked courses and
  unsent answers are untouched, nothing is asked and no card shows. No test is
  needed; Review decks offers one, and until it is taken their files say so.
- Reviewing on with no code, which a restore can leave: it counts as a wish, and
  the test card shows, or the code is made where no course they can review has a
  test.
- A reviewer key: no test.
- No level card for a course already started (marked done in the table above). A
  level offer that today's setup had queued shows as today, and skipped goes to
  the card.
- A backup holding a reminder, restored on a phone without the notification
  permission, has the reminder switched off with no word (seen in code, not
  tried). That is a fix of its own, not part of this plan.

## 12. Running setup again

"Go through onboarding again" opens "Check your choices", today's last step,
instead of walking from the first question. Each row opens its question and
comes back. Nothing changes until Save, with Undo, as today. A new course gets
today's level offer. No hint, invitation or dismissed test card comes back. The
reviewing question follows a Save that gives the first course to review, with
the test offer after Yes; an Undo of that Save does not undo the answer. With nothing changed, the button is today's "Done" and
nothing is asked, even of someone who could already review.

## 13. The numbers

Counted from the mockup and the schedule, not measured. "Today" is the walk of
2026-12-27. Taps are for one new language explained in the app's language, "start
at the beginning". A course with a choice of script adds one tap, its sheet,
today and in C. Where the app's language explains no course, C adds a screen and
two taps.

| Criterion | Today | C |
|---|---|---|
| Screens before the first exercise | 14 | 6 |
| Taps to answer it | 17 | 8 |
| Questions before it | 7 | 2 |
| Invitations and the sound question, first 14 practice days, new learner | 0 | 6 |
| The same, someone who can review, the reviewing question counted | 0 | 7 |
| Everything asked, setup and 14 days, new learner | 7 | 8 |
| Test cards shown on Today, first 14 days, everything declined | 0 | 1 for a new learner; 3 for someone who can review and puts the test off |
| When reviewing is first offered | Never | When the second language is saved (day 7 in section 10, sooner if they list it sooner) |
| Practice day of the Decks row, for someone who can review | Never | The same day |
| Taps from first launch to a review question, came only to review | About 27 | 17, and the test |
| Screens of the test between "Yes" and the first question | 0 | 4 and the questions: the offer, the download, "How well do you know Telugu?", "Test finished" |
| Scripts known through another language skipped from lesson 1 | Yes | Only if ticked on the course; else from the languages card, after a yes |

Today's 7 questions are app language, sound check, explained-in, languages
known, course, check your choices and level. "About 27" is 12 taps to Today, 5 to
list the language in setup and about 10 from Today; it was not run as one path.
The 17 are: Next, the course, "Start Español" twice, close the lesson, Settings,
Review decks, "Add a language you know", Telugu, four levels, back, "Yes",
"Take the test", "Answer one question". Two level taps may do, as a card's two
knobs move together (read in the code, not tried). The test itself is one tap
for "How well do you know Telugu?" and then at most 40 questions or five minutes
(`kRunMaxItems`, `kRunMaxSeconds`). "About 27" is today's path, which has no
test.

## 14. Accessibility and localisation

- Layout tests at 1.4x, in all six languages, for every new or changed screen.
  Screens scroll; buttons wrap between words.
- Touch targets 48 dp. Icon buttons carry a tooltip
  ([Design-Guidelines](Design-Guidelines)).
- The reviewing question takes focus as any dialog does, and both answers are in
  view without scrolling at 1.4x. A card on the summary is in the reading order
  and takes no focus. Nothing disappears on a timer. No state is shown by colour
  alone.
- "Can you hear this?" and the speaking offer have buttons for "no".
- The test card's rows are in reading order and each "Start" is named with its
  language. The card turns into its "where to find it" text in place, and a
  screen reader is told.
- About 80 new or reworded strings in six `.arb` files, counts through ICU
  plurals, language names through `languageNameOf`. The Settings row takes the switch's existing
  name. Hindi and Bengali drafts need a reader; Gujarati, Tamil and Telugu are
  not drafted.

## 15. Work packages

Each is one pull request with its tests (run in CI) and its changelog line.
Sizes are relative.

| # | Package | Size | Needs |
|---|---|---|---|
| 1 | Rules, pure Dart: which courses a person can review (from draft and saved settings, added and private decks left out); whether the reviewing question is due; which tests are waiting and when the card returns; pace and practice days; the `intros` setting with its per-course ids; filling it on update and restore; merging it, the wish and the test records on restore, tested with a backup from before an answer and one with no `intros` | Medium | |
| 2 | Review decks findable: the row's name, the Decks row, the page's course cards and empty states ("Add a language you know"; a language with no script answer), download from a card, turn on with its download, the guide moved to the first full review | Medium | 1 |
| 3 | The review test: "Find my level" in a mode that records only that it was taken, with no "Beginner", calibration or re-check; its paused run in `review_runs`, tested by reopening the settings; its end page; the download, its size and the tick; `review_tests` | Medium | 1 |
| 4 | The code after the test: the wish; the code on finishing, with a key, or where no course they can review has a test; the waiting state everywhere reviewing appears; the Review decks and known-language rows; the skills sheet's button; the reworded strings, guide and docs; backup | Large | 2, 3 |
| 5 | The test card on Today, review rows: one card, "Not now" and where to find it, the two returns, Today's order of cards | Medium | 4 |
| 6 | `review_test` in the review and questions files, with a tool test that the public issue does not show it | Small | 3 |
| 7 | The reviewing question: the dialog when a language page, a skills sheet or a setup Save gives the first course to review; the same as a card after a lesson, which brings the summary's invitation card; "Yes" records the wish and offers the test, without marking the guide as seen (`Reviewing.turnOn` marks it today) | Medium | 1, 2, 4, 5 |
| 8 | The daily reminder on that card | Small | 1, 7 |
| 9 | First run: welcome joined to app language; no languages step, tour, sound check or summary; explain step only where needed; the script chip; the level link on the download screen and no offer screen after setup; straight into the lesson; the speaking offer (it ships as the sound check leaves setup, so nobody is asked twice or loses speaking); swipe and sound hints, "Try again" before listening is turned off, the no-voice line; restart opens the summary; backup link | Large | 8 |
| 10 | Later learning offers: level card after lesson 1 and for an added course, its rows on the test card, both ended by "Beginner", the languages card, the confirms to skip shared letters and to move lessons, language bar hint | Medium | 5, 7, 9 |
| 11 | Shorter days with the record of days a daily session was opened, hard cards, reading, widget, backup | Medium | 8 |

Packages 1 to 7 make reviewing asked and findable without touching the approved
setup, so they can ship first. The question (7) must not ship before the test
(3, 4), or "Yes" would make a code with no test. Until 9 ships, today's setup
still lists the languages known on the first run: the question is not asked
inside it, and the card after a lesson asks instead. Widget tests for the rows of
section 13 go with the package that makes each true.

## 16. Defaults taken

The design is chosen (C) and the question's place is the owner's. These are mine;
say so to change one:

Already told to the owner for the review test: it is the normal test, recording
only that it was taken, with no "Beginner"; the code comes when it is finished,
pass or not, and the result goes with the reviews; nothing can be sent before
that; codes already made are kept; no test means the code at once (narrowed
below); a signed key needs none; the review card returns after 7 days, at most
twice; a dismissed level test does not return.

New here, to change if wrong:

- **One finished test is enough for the code.** A further language's test is
  offered on Review decks and the language's page, not required, and not put on
  Today.
- **The code comes without a test only where no course the person can review
  has one.** This narrows "a language with no level test gets the code without
  one": someone who wants to review only such a language, but can review a
  tested one, takes that test. Without this, ticking Bhojpuri would give a code
  that then reviews Telugu untested.
- The card's two returns are counted for the person, not for each language.
- A dialog offers one language's test; the others are picked on Review decks.
- **Reviewing stays off until the code exists.** Answers are not saved unsent,
  as today's code shows nothing to review without a code.
- "Take the test" ticks that language's course; Yes ticks nothing and downloads
  nothing. Turning reviewing off before there is a code unticks it.
- The result is in the mailed files only, not in the public issue.
- The card shows as soon as a test is skipped, and its "Not now" text says when
  the review test comes back.
- "Not now" and "Start at the beginning" count as skipping, also for a true
  beginner, who then sees the level card once on Today.
- The first run offers no review test, as it asks for no second language.

The rest of the design:

- Setup may be shortened, although the five steps were approved.
- The question names one course's two languages, and carries the line about mail
  and the reviewer code.
- Back counts as No, and a card left unanswered counts as asked.
- English that the app took as known counts, as the reviewing rule counts it.
- Changing the app's language brings no dialog, only the card after a lesson.
- Added and private decks never bring the question.
- The Settings row is renamed to "Review decks"; "How reviewing works" waits for
  the first full card review; the Decks row stays for those who can review.
- There is no setup that skips learning; the script chip and the skip-letters
  question set both reading and writing; someone who comes less than once a
  fortnight is not invited.

## 17. What was and was not checked

- Today's numbers come from a walk of a web build on 2026-12-27 (the branch of
  #2609, since merged; 390x844, light, English, 1x) and from the code. Android, a
  real phone, TalkBack and other interface languages were not walked.
- C's numbers were counted from the mockup and the schedule, before anything was
  built.
- The reviewing rule was read in the code and the courses counted in
  `decks-live`'s index, both on 2026-12-28. Triggers were checked against what
  the code stores, by reading it, as were what a restore replaces, what the
  app-language sheet and the first setup save, and where the skills sheets open.
  Not tried in a running app: that marking a script known on a started course
  drops its letter cards; that a language added from search blocks reviewing;
  that an added deck counts in `offeredPairs`; whether an older app keeps an
  unknown `intros` key when it saves again; what a restored "speaking on" does
  without the microphone permission; how many taps adding a known language takes
  on a real phone.
- The survey installed no app. It did not cover India-focused apps, translation
  review platforms or onboarding for readers of non-Latin scripts.
- How many users could review is unknown: the app reports nothing.
- For section 7, read in the code on 2026-12-28 and not run: what "Find my
  level" writes and downloads, who can open it, the skills it asks, deck
  removal, where the code is made and needed, the review files, what the mail
  bot reads from them, what a restore replaces and keeps of paused runs, what
  "Beginner" writes, and the unit page's and the switch's dialogs. Download
  sizes and the 34 languages were counted from the `decks-live` index; sizes
  were not measured on a phone.
- Not tried: the test on a language that is only known (its pages with no course
  in the profile), whether such a language's fonts download, a paused review
  run in a setting of its own, and the new field through the mail bot.
- No tests and no deck validator were run.

## 18. Where the build differs

Choices made while building work packages 10 and 11, each the smallest that
keeps the intent; say so to change one.

- **The level test is ended where it is taken**, so every way in counts (the
  summary, Today, a language's page, the offer after setup, the download
  screen), "Beginner" included. The summary offers it after a lesson or the
  day's session, not after practice.
- **The level offer does not wait for the day after the offers were filled**
  (pace rule 3). A new install is filled that day too, so it would never come
  after lesson 1. An update or a restore marks the courses already started as
  offered, so it brings none for them.
- **A course added from Languages** is offered it on a screen like the one
  after setup, over the page it was added on.
- **"Hide them" turns off the Latin reading** the app already has a switch for:
  there is none for reading cards alone, or for one language. So it is offered
  only when every other course learned can do without it: written in Latin
  letters, its letters learned in lessons, or its scripts read "I get by" or
  better.
- **"Changed by hand"** is a change in Settings, on a language's sheet or in
  setup; for history from before, any minutes other than 15.
- **"Make the day shorter?"** offers 5 minutes less and stays for the rest of
  the day it is first shown.
- **The widget** is asked about only where the phone said it can add one, which
  the app asks at launch and on each return. One seen on the home screen then
  marks the offer done, so it is not offered after being taken off.
- **Cards kept missing** are counted by card, not by card and skill.

