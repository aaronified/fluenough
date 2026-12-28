# Plan: onboarding

Source of truth: this wiki page.

Status: proposed, nothing built (issue #2611). Written 2026-12-27, rewritten
2026-12-28 against `main` at d81009730 (release 0.19.0). Mockup:
`docs/mockups/onboarding.html`, notes in `onboarding.md`.

The owner, 2026-12-27: "The review option is buried in and the onboarding (this
needs to be tackled sooner than review) doesn't much talk about it. Plan a
proper onboarding for the app. Survey all major language learning apps."

The owner, 2026-12-28, on the three designs: "B is needlessly complicated. A and
C looks fine. Refine them further. In C, it jump starts learning. And that is
fine. We may introduce reviews after a while actually. Not everything needs to be
dumped asap. Think on those lines, and flesh out the two options."

Design B (two doors) is dropped: "B is needlessly complicated."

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
| The interface is in six languages: en, bn, gu, hi, ta, te | Three of them explain no course: on 2026-12-27, of 95 courses 94 were explained in English, 32 in Hindi, 32 in Bengali, none in Gujarati, Tamil or Telugu |
| Speaking starts off, listening starts on | `Skill.onByDefault` (`lib/app/skill.dart`) |
| Text is capped at 1.4x | `AppSizes.maxTextScale` |
| Setup can be run again without losing progress | `OnboardingFlow(redo: true)` writes nothing until Save |
| No install date or app-open count is stored | The clock is the review log: its days survive backup and restore |
| A script read through another language is skipped only as a course starts | `learnLanguage` (`lib/app/language_skills.dart`); lessons then read that course's own skills |
| A course keeps the language it was recorded in | `newlyMade` skips a language the course was already made in then (`lib/app/course_explaining.dart`) |
| Letters are dropped only when both Read and Write of the script are known | `LessonRules.knowsLetters`; with Read alone they are still taught |

**Who can review a course:** someone who knows both its languages and reads both
scripts (`ReviewerLanguages.canReview`). "Knows" means understand, speak, and
read and write in one script, each at "I get by" or better
(`lib/app/language_skills.dart`). The app's language counts, and since 0.19.0
the letters of its script count as read and written. So somebody who knows only
English and learns Spanish can review nothing.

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

No source gives a day-by-day schedule for a language app, or says when to invite
a learner to review course content. The days and limits below are my judgement.
They cannot be measured: the app sends nothing home.

## 4. The two designs

Both share everything after the first run. They differ in what is asked before
the first lesson.

| | A. Lesson first | C. Start at once |
|---|---|---|
| Asked before the first lesson | App language, languages you know, course, level | App language, course |
| Languages you know | On the first run | A card after a lesson, around the 7th practice day |
| Level | On the download screen | A quiet link there, and a card after lesson 1 |
| Screens before the first exercise | 7 | 6 |
| Taps to answer it | 9 | 8 |
| Review decks entry without prompting | Settings from day 1; a row on Decks from day 1 for those who can review | Settings from day 1; the Decks row once the other language is listed |
| Review decks invitation | 7th practice day | 9th practice day |
| Main downside | Everyone answers "What languages do you know?" before seeing a word | More cards in the first two weeks, and until the question it teaches and explains as if you knew no other language |

Neither has a checklist on Today. Neither mentions reviewing during setup.

## 5. First run, screen by screen

Copy the app has today is in quotes. **Bold** copy is new, a draft. Hindi and
Bengali drafts are in `docs/mockups/onboarding.md`. Speaker buttons stay where
the app has them.

| Screen | A | C |
|---|---|---|
| App language and welcome | "Choose the app's language", six tiles, the phone's one picked. "Fluenough", "Fluent enough.", "No account needed. Works offline once your language is downloaded." "Next". **I have a backup file** | The same |
| Languages you know | "What languages do you know?" "Check the levels, then add any other language you know, even a little." "Next" | Not asked |
| Only where no course is explained in the app's language | Today's explain step: "No course is explained in {language} yet", "Which of these can you read?" | The same |
| What to learn | "What do you want to learn?", the course finder, "Explained in ..." under the pick, **Change** where a course is made in more than one language, and today's question where it is explained in a language never asked about. "Start Español" | The same, plus, for each chosen script that is neither Latin nor the app's own: a chip **I already read and write {script}**, off |
| Which script, only for a course written in more than one | Today's sheet on picking it: "Which script for Hindustani?", each script or "Both" | The same |
| Download | Today's download screen and its states. When the decks arrive, where the course has a test: "Do you already know some Spanish?" "A short test, about five minutes, finds where you should start. You can also take it later from Settings." "Start at the beginning", "Find my level" | When the decks arrive: "Start Español", and under it a text button **I already know some Spanish** (the level test) |
| First teach card | The card, and **Swipe, or tap the arrow, to go on.** With no voice for the course on the phone, also the app's line "This phone has no voice for {language}, so the words can't be played." | The same |
| Teach cards, first exercise | As today | As today |
| First listening card | **Can you hear this?** "Yes, I heard it", "No, I heard nothing". On "No": **Check the volume, then try again.** "Try again", **Turn listening off**, which says **Listening is turned off. You can turn it on in Settings.** | The same |
| End of lesson 1 | Today's summary, nothing added | Summary plus one card: "Do you already know some Spanish?", "Find my level", "Not now" |

Notes.

- **C asks only what the first lesson cannot do without.** The app language is
  kept although the phone usually knows it: a phone set to English may belong to
  someone who reads Hindi, and every later screen depends on it. The script chip
  is there because it decides what the first lesson is (letters or words). It
  costs no tap for someone who does not read the script.
- Ticking the chip marks Read and Write of that script as known, so no letter
  cards are taught; words are still read and typed in it. It names both
  because reading alone would still teach the letters. Japanese shows no
  script sheet, as today, and one chip, for kana: its kanji stay in lessons.
- Not shown on a first run in either: the welcome as its own screen, the four
  tour slides, the sound check, "Should lessons be explained in ... too?" and
  "Check your choices". The sound check's two halves move to the first listening
  card and to the speaking offer. Minutes a day stay 15, skills their defaults.
- "Find my level" starts the existing test. With two or more courses picked, A
  keeps today's offer per language; C queues no offer screen after setup and
  offers each course after its first lesson.

## 6. After the first run: the introduction schedule

Two kinds, so the limits bite only where they should.

- A **hint** is one line or one question in place, about what the learner is
  doing right now. It is not counted.
- An **invitation** asks them to try something they did not just ask for. The
  rules below apply to it.

A **practice day** is a day with at least one answer in the review log, not
counting the credit the level test writes there (`placement_credit.dart` keeps
its moments). "Day 4" is the fourth such day, so time away never piles up
asks.

### Pace

1. At most one invitation a day, and never two on one screen.
2. At least one practice day with none between two invitations. After the 14th
   practice day, at least 7 calendar days.
3. None after a lesson of a course that is catching up ("Catching up: no new
   words today"), and none on Today while it is shown; another course's
   backlog blocks nothing. None on the first practice day back after more than
   14 days away. None in an app open in which the What's New sheet, the deck
   update question or the font check opened; the next open is not affected.
4. Never a dialog at app open, never in the middle of a lesson, never a
   notification.
5. "Not now", or leaving the screen without answering, ends that offer. Review
   decks is the one exception: left unanswered, it stays as a band on Today for
   2 more practice days; "Not now" or the band's cross ends it. Where a second
   offer is allowed it comes no sooner than 30 days and 10 practice days later.
   There is never a third.
6. Using a feature cancels its invitation for good. Running setup again brings
   none back.

Someone who practises once a week or once a fortnight still gets the
invitations, more slowly. Someone who comes less often than that gets none;
Review decks is still in Settings, and on Decks where listed.

**When two are due**, the first in this list wins and the others wait: find your
level, shorter days, hard cards, reading without Latin letters; speaking; Review
decks; daily reminder; languages you know; widget; backup. Learning help comes
before habit, and habit before keeping things. Review decks sits high only so
that it is first for someone updating (section 9); for a new learner its day does
not collide.

### Invitations

| Invitation | When | Where | Copy | Not now | Offered again | Never shown when |
|---|---|---|---|---|---|---|
| Find your level (C only) | The first finished lesson of each course that the rules allow (day 1 for the first); the course has a test | Card on the summary | "Do you already know some Spanish?" "A short test, about five minutes, finds where you should start. You can also take it later from Settings." "Find my level", "Not now" | Ends it; Settings keeps the button | No | Test taken or level placed |
| Shorter days | Day 3 or later; per course, 2 of the last 3 days its daily session was opened ended neither finished nor with its minutes used; more than 5 minutes set | Card on Today, with that course shown | **Make the day shorter?** **The last days did not fit. Try {less} minutes?** **Use {less} minutes**, **Keep {minutes}** | Keeps the minutes | Once per course | Minutes changed by hand |
| Hard cards | The first time 3 cards are leeches | Card on the summary | **{count} cards you keep missing** **See them together, to reset them or set them aside.** **See them**, "Not now" | Ends it; Progress keeps the row | No | Already offered |
| Reading without Latin letters | "Script learned" is earned and the Latin reading is on | Card on the summary | **You can read {script} now** **Hide the Latin letters on reading cards?** **Hide them**, **Keep them** | Keeps them | No | Already hidden; course in Latin script |
| Speaking | Day 2, a word learnt, speaking off, the phone can recognise the language | One screen after "Start", before the lesson | **Say the words too?** **Fluenough needs the microphone to hear you say it.** "Continue" (the phone then asks), "Not now" | Lesson starts without speaking | Once | Speaking on, or used and switched off; no recogniser; microphone refused |
| Review decks | Day 7; can review a course; reviewing off | Card on the summary; if left unanswered, a band on Today on the next 2 practice days | **Review the Telugu decks?** "No native speaker has checked this course." **You know Telugu and English. One question takes a few seconds.** **Answer one question**, "Not now" | Ends it; the Decks row and Settings stay | Once | Reviewing on; cannot review; two refusals |
| Daily reminder | Day 4; off; not the web app | Card on the summary | "Daily reminder" "One reminder a day, only on days with cards due, at the time you pick." **Remind me**, "Not now" | Ends it; Settings keeps the switch | Once | On, or time changed; web |
| Languages you know (C only) | Day 6; no language but the app's has a level for Understand or Speak, so the question was never asked. A reading answer does not count | Card on the summary | **Do you know another language well?** **Lessons can be explained in it, and you can skip the letters of a script you read.** "Add a language you know", **No other language** | "No other language" is final; leaving the card ends this offer | Once, unless "No other language" | Another language has a level for Understand or Speak |
| Home-screen widget | Day 12; Android; the phone reports no widget and can add one | Card on the summary | **Put today on your home screen?** **A widget shows what is due and opens your lesson.** **Add it**, "Not now" | Ends it | No | A widget is there; web |
| Backup | Day 21 | Card on the summary | **Save a copy of your progress?** **A backup file can move it to another phone.** **Back up**, "Not now" | Ends it | No | "Back up now" has succeeded, or a file was restored |

"Remind me" turns the reminder on at 19:30, asks for the notification
permission, and shows the app's "Notifications are off" if refused. "Add it"
uses the phone's own "add widget" box.

### What the languages card leads to (C)

Today a language added later changes nothing in a course already started
(section 2), which would make the card's two promises false. So when Languages
I know has saved a language while a course is started, leaving that language's
page asks, each only where it applies:

| Asked when | Copy | Yes does |
|---|---|---|
| The language's Read is "I get by" or better in a script whose letters a started course still teaches | **Skip the Devanagari letters in Marathi?** **You read Devanagari. Words are still read and typed in it.** **Skip the letters**, **Keep them** | Marks Read and Write of that script as known in those courses, so letter cards are no longer asked. The log is untouched |
| A started course with no explaining language chosen by hand is made in the language, which is read "I get by" or better | **Explain Marathi in Hindi?** "You will not lose progress, whichever you choose." "Switch to Hindi", "Keep English" | Moves the course's lessons and downloads that layer |

So a Hindi reader who starts Marathi without ticking the chip, and adds Hindi
on day 7, can drop the letters and have Hindi explanations from then on. The
letter lessons of the first six days stay done.

### Hints, shown in place and not counted

| Hint | When | Copy | Gone for good |
|---|---|---|---|
| Swipe | First teach card ever | **Swipe, or tap the arrow, to go on.** | After the first swipe |
| Sound | First listening card | **Can you hear this?** | After an answer |
| Level for an added course | A course added from Languages that has a test, in both designs (today it gets none; one added by running setup again already gets the offer) | "Do you already know some {language}?" | Once per course |
| Language bar | The first time Today has two courses | **Tap the name, or swipe it, to change language.** | After the first switch |
| Script chip (C) | Under a picked course, as above | **I already read and write {script}** | With setup |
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

One new setting, `intros`: for each id the days it was offered and whether it
is done or refused. The ids are `level:<code>`, `shorter_days:<code>`,
`reading:<code>` (per course), `hard_cards`, `speaking`, `review`, `reminder`,
`languages`, `widget`, `backup`, and the hints (`swipe`, `sound`,
`language_bar`, `no_voice:<code>`). They are permanent. With them goes the
version of the offers it was filled for (section 9). It is written by
`toStored()` and `restore()`, so backups carry it.

Shorter days needs a second record: the days a course's daily session was
opened, beside `finished_days`, which holds only the days it ran to its end.

Widget, microphone and notification permission are per phone and read from the
phone. Backup is marked done in `intros` when "Back up now" succeeds or a file
is restored: the kept backups are pruned to the five newest of any kind, so
they cannot say.

## 7. Review decks: always there, asked later

**Entry, from the first day, with no badge or dot.**

| Entry | Who | What it does |
|---|---|---|
| Settings row **Review decks** (today "Checking decks"), with "Help review decks in languages you know" | Everyone | Opens the page |
| Row at the top of Decks, **Review decks** | Those who can review | Opens the page |
| Support page's "Review decks" button | Everyone, as today | Opens the page |

**The page.** Where a course qualifies: a card per course ("Telugu, taught from
English", "No native speaker has checked this course.", **Answer one
question**), then today's switch and "How reviewing works". Where none does: "No
courses you can review yet", why, and "Add a language you know".

**One question.** "Answer one question" opens today's turn-on dialog with the
download added (**Telugu decks, 5.8 MB, for reviewing only. You will not be
learning it.**), ticks the course, downloads and shows a daily question. So 2
taps from the invitation to a question. "How reviewing works" waits for the
first full card review instead of opening before this question.

**Why the 7th practice day.** It is a week of use: long enough to have answered
many cards and to know what a wrong one looks like, after speaking and the
reminder, which serve the learner, and at the near end of "at least a week or
two" that Apple gives for asking a favour. Later than two weeks would leave it
buried. It is one number to change. Someone who practises every other day gets
it after about two weeks.

**Someone who came only to review** opens Settings, then Review decks: 2 taps
from Today, from the first minute. There is no door for them in setup (that was
B), so they pick any course first and close the lesson. In A the Decks row is
there already (Decks, Review decks, "Answer one question", "Turn on"): the
question is 15 taps from first launch. In C the page first sends them to "Add a
language you know": 16 taps. Both counts assume the language is one tap away
among the chips and each of four levels is one tap; two taps may do, as a card's
two knobs move together (read in the code, not tried). The reviewing guide in
the repository should name the path.

**After reviewing is on**, Today may show one quiet band for the learner's own
work ("Telugu: 10 questions today", or answers waiting to be sent from 3 up),
with a close button that hides the band for good. It is not an invitation.

## 8. The first two weeks, day by day

Assumed: Android, practises every day and finishes, no catching up, no update
prompts, declines every invitation except the one noted. **New**: app in
English, knows only English, learns Spanish. **No English**: app in Hindi, knows
only Hindi, learns Bengali. **Reviewer**: app in English, also knows Telugu,
learns Spanish, and says yes to reviewing. A dash is a day with no prompt at all.

| Day | A New | A No English | A Reviewer | C New | C No English | C Reviewer |
|---|---|---|---|---|---|---|
| 1 | Setup: 4 questions. Swipe, sound | The same, in Hindi | The same. Decks row and Settings row | Setup: 2 questions. Swipe, sound. Level card | The same, in Hindi | The same as New. Settings row only |
| 2 | Speaking | Speaking | Speaking | - | - | - |
| 3 | - | - | - | Speaking | Speaking | Speaking |
| 4 | Reminder | Reminder | Reminder | - | - | - |
| 5 | - | - | - | Reminder | Reminder | Reminder |
| 6 | - | - | - | - | - | - |
| 7 | - | - | Review decks card: yes, one question | Another language? "No other language" | Another language? "No other language" | Another language? Adds Telugu. Decks row appears |
| 8 | - | - | Own questions on Today | - | - | - |
| 9 | - | - | Own questions on Today | - | - | Review decks card: yes, one question |
| 10, 11 | - | - | Own questions on Today | - | - | Own questions on Today |
| 12 | Widget | Widget | Widget | Widget | Widget | Widget |
| 13, 14 | - | - | Own questions on Today | - | - | Own questions on Today |
| Invitations | 3 | 3 | 4 | 5 | 5 | 6 |

Outside the table: day 21 brings the backup card. A course in a script brings
"You can read ... now" when the script is learnt, and hard cards or shorter days
come when their condition is met; each takes that day's one place and pushes the
rest along. A reader of only Gujarati, Tamil or Telugu has no course explained in
their language: no onboarding fixes that.

## 9. Updating from 0.19.0 with history

Both designs do the same, since setup has already run.

- No setup, and nothing before Today changes.
- The update day shows What's New and nothing else from this plan. The Today
  band for someone already reviewing starts the next day.
- At once, and without prompting: the Settings row is named "Review decks", a
  Decks row appears for those who can review, and the page has its course cards.
- A fresh install stamps `intros` with the current version of the offers at
  first launch. Any other install has it filled from history when a version
  first brings an offer, for that offer, and again after restoring a backup:

| Marked done | Evidence |
|---|---|
| Swipe, sound, language bar | Any answer in the log |
| Find your level (each course already started), languages you know | `learningChosen`: setup asked both |
| Speaking | `learningChosen`: setup had its sound check. The answer itself is not kept, only the two switches |
| Daily reminder | On, or the time changed |
| Review decks | Reviewing on, a reviewer code, or the guide seen |
| Hard cards, reading | Already true at the update: the learner has lived with them |
| Widget | The phone reports one |
| Backup | A backup made by hand or read from a file is among those kept. One pruned away means one more ask |

- Then what is left, at least 7 days apart, from the first finished lesson after
  the update day: Review decks (if they can review), daily reminder, widget,
  backup. Shorter days only when its condition is met.
- Already reviewing: code, ticked courses and unsent answers are untouched.
- A backup holding a reminder, restored on a phone without the notification
  permission, has the reminder switched off with no word (seen in code, not
  tried). That is a fix of its own, not part of this plan.

## 10. Running setup again

"Go through onboarding again" opens "Check your choices", today's last step,
instead of walking from the first question. Each row opens its question and
comes back. Nothing changes until Save, with Undo, as today. A new course gets
today's level offer. No hint or invitation comes back.

## 11. Comparison and recommendation

Counted from the mockup and the schedule, not measured. "Today" is the walk of
2026-12-27. Taps are for one new language explained in the app's language, "start
at the beginning". A course with a choice of script adds one tap, its sheet,
today and in both designs.

| Criterion | Today | A | C |
|---|---|---|---|
| Screens before the first exercise | 14 | 7 | 6 |
| Taps to answer it | 17 | 9 | 8 |
| Questions before it | 7 | 4 | 2 |
| Invitations and sound question in the first 14 practice days, new learner | 0 | 4 | 6 |
| The same, someone who can review | 0 | 5 | 7 |
| Everything asked, setup and 14 days, new learner | 7 | 8 | 8 |
| Practice day of the Review decks invitation | Never | 7 | 9 |
| Practice day of the Decks row, for someone who can review | Never | 1 | 7 |
| Taps from first launch to a review question, came only to review | About 27 | 15 | 16 |
| Scripts known through another language skipped from lesson 1 | Yes | Yes | Only if ticked on the course; else from the day 7 card, after a yes |

Today's 7 questions are app language, sound check, explained-in, languages
known, course, check your choices and level. "About 27" is 12 taps to Today, 5 to list the language in setup and about 10
from Today; it was not run as one path. Where the app's language explains no
course, A and C each add a screen and two taps.

**Recommended: A.** Both ask the same number of things; C only asks them later.
For one screen and one tap, A knows from the first lesson what you read and what
explains it, shows reviewers their row from day one, offers reviewing two
practice days earlier and interrupts two times fewer. It is also the smaller
build: C needs the two confirms of section 6 to keep its card's promise.

**Its main downside:** every new learner answers "What languages do you know?"
before the first word, including those who know only the app's language, for
whom the screen gives nothing. If starting at once matters more than the points
above, take C: everything shared is built first either way.

## 12. Accessibility and localisation

- Layout tests at 1.4x, in all six languages, for every new or changed screen.
  Screens scroll; buttons wrap between words.
- Touch targets 48 dp. Icon buttons carry a tooltip
  ([Design-Guidelines](Design-Guidelines)).
- A card on the summary is in the reading order and takes no focus. Nothing
  disappears on a timer. No state is shown by colour alone.
- "Can you hear this?" and the speaking offer have buttons for "no".
- About 35 new strings in six `.arb` files, counts through ICU plurals, language
  names through `languageNameOf`. The Settings row takes the switch's existing
  name. Hindi and Bengali drafts need a reader; Gujarati, Tamil and Telugu are
  not drafted.

## 13. Work packages

Each is one pull request with its tests (run in CI) and its changelog line.
Sizes are relative. 1 to 6 are shared by both designs, so the choice between A
and C can wait until 7.

| # | Package | Size | Needs |
|---|---|---|---|
| 1 | The pure "who can review" function for draft and saved settings; the pace rules as pure Dart, practice days without level-test credit; the `intros` setting with its per-course ids; filling it on update and restore | Medium | |
| 2 | Review decks findable: the row's name, the Decks row, the page's course cards and empty state, turn on with its download, the guide moved to the first full review | Medium | 1 |
| 3 | Invitation card on the summary and band on Today; Review decks, reminder | Medium | 1, 2 |
| 4 | First run: welcome joined to app language; no tour, sound check or summary step; explain step only where needed; straight into the lesson; the speaking offer (it ships as the sound check leaves setup, so nobody is asked twice or loses speaking); swipe and sound hints, "Try again" before listening is turned off, the no-voice line; restart opens the summary; backup link | Large | 3 |
| 5 | Level offer for a course added from Languages; language bar hint | Small | 1 |
| 6 | Shorter days with the record of days a daily session was opened, hard cards, reading, widget, backup | Medium | 3 |
| 7A | A: level choice on the download screen | Small | 4 |
| 7C | C: no languages step on a first run; script chip; level link and card, no offer screen after setup; languages card; after a language is saved, the confirms to skip shared letters and to move lessons | Medium to large | 4 |

Packages 1 to 3 make reviewing findable without touching the approved setup, so
they can ship first. Widget tests for the counted rows of section 11 go with the
package that makes each true.

## 14. Decision for the owner

| Question | Recommendation | Downside of it |
|---|---|---|
| A or C? | A (section 11) | One more screen before the first lesson |

Taken as defaults, say so to change one: setup may be shortened (I read "A and C
looks fine" as yes, both shorten the approved five steps); Review decks is
offered on the 7th practice day, at most twice; Today may carry its band for 2
more days; the Settings row is renamed to "Review decks"; "How reviewing works" waits
for the first full card review; there is no setup that skips learning; the
script chip and the skip-letters question set both reading and writing; someone
who comes less than once a fortnight is not invited.

## 15. What was and was not checked

- Today's numbers come from a walk of a web build on 2026-12-27 (the branch of
  #2609, since merged; 390x844, light, English, 1x) and from the code. Android, a real phone, TalkBack and other
  interface languages were not walked.
- The numbers for A and C are counted from the mockup and the schedule. Nothing
  is built, and no app code changed.
- Triggers were checked against what the code stores, by reading it. The rules
  for known scripts, explaining languages, the sound check, the level offer,
  finished days and kept backups were read again after a review of this page.
  Not checked: that marking a script known on a started course drops its
  letter cards in the running app (read in `lesson_rules.dart`, not tried);
  whether an older app keeps an unknown `intros` key when it saves again; what a
  restored "speaking on" does without the microphone permission; how many taps
  adding a known language takes on a real phone.
- The survey installed no app. It did not cover India-focused apps, translation
  review platforms or onboarding for readers of non-Latin scripts.
- How many users could review is unknown: the app reports nothing.
- No tests and no deck validator were run.
