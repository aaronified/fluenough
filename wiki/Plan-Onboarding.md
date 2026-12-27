# Plan: onboarding

Source of truth: this wiki page.

Status: proposed, nothing built (issue #2611). Written 2026-12-27 against `main`
at af2f5c72c, and revised the same day after review. Mockup:
`docs/mockups/onboarding.html`, notes in `onboarding.md`.

The owner, 2026-12-27: "The review option is buried in and the onboarding (this
needs to be tackled sooner than review) doesn't much talk about it. Plan a
proper onboarding for the app. Survey all major language learning apps."

This comes before #2610 (streamlining the review itself). It changes how
checking is found, not how a card is checked.

## 1. What is wrong today

Walked in a web build of the open pull request #2609 (it changes levels and
labels, not the steps), app in English, one new language, nothing else known.

- 14 screens come before the first exercise and it takes 17 taps to answer it
  with the tour skipped, 20 with the tour read.
- No setup step, level offer, Today card or first-run prompt names deck
  checking. It is under Settings, Checking decks, off by default.
- A person who can check needs about 10 taps from Today to a first question.
  One who must first add the language needs about 21.
- One feature has three names ("Checking decks", "Review decks", "Review"), and
  "review" on Today means spaced repetition.
- Setup offers no restore from a backup file.

## 2. What binds the design

Checked in the code.

| Claim | Holds | Evidence, and the limit |
|---|---|---|
| No account is needed | Yes | No sign-in code in `lib/`. Checking uses a code made on the phone and the reviewer's own mail |
| Works offline once decks are downloaded | Yes for lessons | A first run needs the network for the course list and the decks. Some phones recognise speech only online (`speech_online_card.dart`). Sending checks needs mail |
| The interface is in six languages: en, bn, gu, hi, ta, te | Yes | Six `.arb` files; every setup and review key is in each |
| Three of the six explain no course | Yes | `decks-live` index on 2026-12-27: of 95 courses, 94 are explained in English, 32 in Hindi, 32 in Bengali, none in Gujarati, Tamil or Telugu |
| Speaking starts off | Yes | `Skill.onByDefault` (`lib/app/skill.dart`). Only the sound check (`SetupAnswers._saveSound`) or Settings turns it on, and sessions draw only on skills that are on |
| Text is capped at 1.4x | Yes | `AppSizes.maxTextScale`, applied in `capTextScale` (`lib/app.dart`) |
| Setup can be restarted without losing progress | Yes | `OnboardingFlow(redo: true)` writes nothing until Save. A dropped course loses its decks, not its review log. A language taken off "known" loses its stated levels |

Who can check a course: someone who knows both its languages, the one taught
and the one it is taught from, and reads both scripts
(`ReviewerLanguages.canReview`, `lib/core/review/review_pairs.dart`). "Knows"
means Understand, Speak, and Read and Write in one script, each at "I get by"
or better (`_knowsFully`, `lib/app/language_skills.dart`). The app's language
counts. A learner who knows only English and learns Spanish cannot check
anything.

`AppState.reviewerLanguages()` reads the saved settings, and during a first run
the answers are only a draft, saved at Start. So the first work package makes
one pure function in `lib/core/review` that takes the known languages with
their skills, the scripts read and the app's language, and gives the courses
that can be checked. The draft and the saved settings both call it. Every
screen below uses it and no rule of its own.

It follows that people almost never learn a course they can check. A button on
a lesson card or on a learnt deck would almost never show, so none is planned;
the card's Report button stays for everyone.

## 3. Goals and metrics

The app sends nothing home, so completion, drop-off and time spent cannot be
measured. The metrics are counted from the screens, plus one from the decks.

| Goal | Metric and definition | Today | Target |
|---|---|---|---|
| A new learner practises sooner | **M1.** Taps from first launch to the answer of the first exercise. Fresh install, app in the phone's language, one new language explained in it, no other known language, "start at the beginning", tour skipped | 17 (20 with the tour read) | 9. 11 where the app's language explains no course |
| | **M2.** Screens before the first exercise, same walk | 14 | 7. 8 where it explains none |
| Everyone who can check hears of it, nobody else is asked | **M3.** Of test profiles that can check some course, the share shown an invitation in setup or by the second time they see Today. And the same share for profiles that cannot | 0% and 0% | 100% and 0% |
| Checking is near | **M4.** Taps from the offer, or from Today, to the first check question, for someone who added the language in setup | About 10 (counted from screens and code, not run as one path) | 2, plus the download |
| Checks arrive | **M5.** Distinct reviewer codes in `review-answers/` and in `checked_by` on `decks-live` | 1, the same code in both (`checked_by`: 20 lines in 4 files, two courses). `assets/languages.yaml` marks no course as checked | The owner's to set. Suggested: 5 codes three months after release |

M1 to M4 can each be a widget test. Guard rails, pass or fail: no account,
lessons work offline, restart keeps progress, no overflow at 1.4x.

**What M5 does not say.** A one-question answer lands in `review-answers/`. It
does not mark a deck checked: `WRITE_VERIFIED` (`tools/question_answers.py`)
and `WRITE_FACET_CHECKS` (`tools/proposals.py`) are off, and a "yes" settles
only when a second code agrees. Marking decks depends on #2610 and on those
flags.

## 4. What the survey supports

19 language apps and 7 community-checking projects. No app was installed. The
claims below marked "read" come from the page or the source file itself; the
rest from search summaries, so weigh them less.

| Finding | Source | Read |
|---|---|---|
| Keep onboarding fast and optional, teach by doing, prefer tips in context to one flow | [Apple](https://developer.apple.com/design/human-interface-guidelines/onboarding) | Yes |
| Explain a thing when it is needed; collect only what is critical; a walkthrough must be skippable | [Android](https://developer.android.com/design/ui/mobile/guides/patterns/onboarding) | Yes |
| Ask for a permission in context | [Android](https://developer.android.com/training/permissions/requesting), [Apple](https://developer.apple.com/design/human-interface-guidelines/privacy) | Yes |
| For notifications, let people get familiar first, or ask from their own action | [Android](https://developer.android.com/develop/ui/views/notifications/notification-permission) | Yes |
| Slide tutorials did not improve task success in one usability study | [NN/g](https://www.nngroup.com/articles/mobile-tutorials/) | No |
| Placement is a choice beside "start from the beginning" | [Duolingo](https://blog.duolingo.com/duolingo-101-how-to-learn-a-language-on-duolingo/) | No |
| A tool can ask nothing at first run | [AnkiDroid](https://github.com/ankidroid/Anki-Android/blob/da0cc42cb818075a3f526e1a29aca5e0a85e9bfa/AnkiDroid/src/main/java/com/ichi2/anki/IntroductionActivity.kt) | Yes |
| Let people contribute first; ask for more after (three answers, then log in) | [StreetComplete](https://github.com/streetcomplete/StreetComplete/blob/8a61d028ac731db2ff1f44c9231292c2be8485ac/app/src/commonMain/kotlin/de/westnordost/streetcomplete/screens/main/MainViewModelImpl.kt) | Yes |
| Ask about the person after their first submission | [Common Voice](https://github.com/common-voice/common-voice/blob/9ea6a76f2475d2787395f7ec546224d0fbe15124/web/src/components/pages/contribution/speak/speak.tsx) | Yes |
| All suggested edits are held back until an English-language user has made 3 edits, with a message and a "Learn more" link | [Wikipedia Android](https://github.com/wikimedia/apps-android-wikipedia/blob/605cf785dcf36a1f429582e40fc72d99e2f35376/app/src/main/java/org/wikipedia/suggestededits/SuggestedEditsTasksFragment.kt) | Yes |
| You correct others after listing the languages you speak well | [Busuu](https://help.busuu.com/hc/en-us/articles/16721992566417-How-can-I-correct-other-learners-exercises) | No |
| Avoid: review switched off under experimental settings | [Tatoeba](https://github.com/Tatoeba/tatoeba2/blob/c9fca2c86a1a879f137d001a68ef917f627b47ae/templates/User/settings.php) | Yes |

My reading of these: ask only what the first lesson needs, explain at the
moment of use, and give checking a home that does not need hunting. Offering it
after a first lesson, and only to people who qualify, is my own judgement:
none of the sources says it. StreetComplete and Common Voice ask for more only
after a first contribution; A does not copy that. It asks before the first
question, because the questions are made from the course's decks, which are not
on the phone, so a download of several megabytes for a course the person is not
learning needs a yes, and switching checking on is where the app says there is
a reviewer code and that mail is sent. Both are in one dialog.

**Not surveyed:** India-focused or non-English-first language apps, translation
review platforms (Weblate, Pontoon, Crowdin), and onboarding for readers of
non-Latin scripts. Those are this app's hardest cases, so what this plan says
about them rests on the app's code, not on the survey.

## 5. Designs

Three designs, ranked. Each is in the mockup.

### A. Lesson first, ask later (recommended)

Three questions (app language, languages known, what to learn), then straight
into a lesson. A fourth, how well a teaching language is read, only where the
app's language explains no course. Someone who can check reads one line during
setup, then is offered one question after the first session and on Today, and
finds checking on Decks.

**Main downside:** the offer waits for a lesson. Someone who installs only to
check must pick a language to learn (the button is held until one is chosen),
unless decision D2 is yes, wait for its first decks, then finish or leave the
lesson before they are asked; the line in setup has nothing to tap. It also
removes steps of the approved five-step setup
([Plan-Language-Selection](Plan-Language-Selection)).

A "Check now" button on the setup line was considered. It would put the consent
and the download in the middle of setup, so it is not in the first build.

### B. Two doors

After the app language: "Learn a language", "Check a language I know", or both.
Checkers get their own short path: languages known, course, consent, first
question.

**Main downside:** everyone, mostly learners, is asked about a role that many
cannot take, and someone who picks "Check" without qualifying hits a dead end.
Two first-run paths to build and keep working.

### C. Start on Today

Two questions, then Today with a "Finish setting up" card: languages you know,
find your level, test the sound, check decks.

**Main downside:** the app does not know what you know when the first lesson
starts, so it cannot pick the explanation language well or tell who can check.
A checklist is easy to ignore, which buries checking again.

### Also considered, not drawn

- **Keep the five steps, add only the invitation and the new entries.** This is
  work packages 1 to 3 below, and it is the fallback if D1 is no. It leaves M1
  and M2 as they are.
- A slide about checking in the tour: tours are skipped, and it would be shown
  to people who cannot check.
- A sixth tab for checking: five is the navigation bar's limit, and many people
  would have an empty tab.

### Comparison

"Taps" is M1's walk. "Offer" is where an eligible person first hears of
checking.

| Criterion | Today | A | B | C |
|---|---|---|---|---|
| Taps to the first answered exercise | 17 | 9 | 10 | 9 |
| Screens before it | 14 | 7 | 8 | 7 |
| Offer | Never | One line in setup; then after lesson 1 and on Today | Second screen | When "Languages you know" is done on Today |
| Someone who cannot check is asked about it | No | No | Yes | No |
| Taps from the offer to a question | About 10 (from Today) | 2 | 6, including adding the language and picking the course | 2 |
| Languages known before the first lesson | Yes | Yes | Yes | No |
| Change to the approved setup | None | Removes steps | Adds a fork | Removes most |
| Build size (relative, my estimate) | None | Large | Large, two paths | Medium |

Ranking rule, in order: does not slow or confuse a new learner; an eligible
person reliably hears of checking; build size and distance from what is
approved. B hears of checking earliest but fails the first. C ties on speed and
fails the second.

## 6. Design A, screen by screen

Copy the app has today is in quotes. **Bold** copy is new, a draft. The speaker
buttons the app has today (under each language tile, beside the question
headings) stay.

| # | Screen and who | Copy | Actions |
|---|---|---|---|
| 1 | App language and welcome. Everyone | "Choose the app’s language", six tiles, the phone's one picked. Under them "Fluenough", "Fluent enough." and "No account needed. Works offline once your language is downloaded." | "Next". **I have a backup file** |
| 2 | Languages you know. Everyone | "What languages do you know?" "Check the levels, then add any other language you know, even a little." The app's language, then chips. If eligible: **You can check the {language} decks. We will ask after your first lesson.** (several: **You can check {count} courses.**) | "Next" |
| 2b | Only where no course is explained in the app's language (Gujarati, Tamil, Telugu today) | Today's explain step, unchanged: "No course is explained in {language} yet", "Which of these can you read?", "How well do you read it?", "I read none of these" | "Next" |
| 3 | What to learn. Everyone | "What do you want to learn?", the course finder. Each course's row already says "Explained in English". Under the picked one: today's question or line (below), and **Change** where the course is made in more than one language | "Start Español" |
| 4 | Download and level. Everyone | Today's download screen, with all its states, unchanged until the decks arrive. Then, where the course has a level test: "Do you already know some Spanish?" "A short test, about five minutes, finds where you should start. You can also take it later from Settings." | "Start at the beginning" and "Find my level"; without a test, "Start Español". With two or more courses, today's offer per language stays |
| 5 | First teach card. Once | The card, and **Swipe, or tap the arrow, to go on.** | Swipe or arrow |
| 6, 7 | Teach cards | As today | As today |
| 8 | First exercise | As today: "What does it mean?" | Tap an answer |
| 9 | First card that plays. Once | **Can you hear this?** with a play button. "No" turns listening off and says where to turn it on | "Yes, I heard it". "No, I heard nothing" |
| 9b | Speaking, asked before a session | **Say the words too?** **Fluenough needs the microphone to hear you say it.** | "Continue" (the phone then asks). "Can’t speak now" |
| 10 | Summary of the first finished session. Eligible | As today, plus a card: **Check the Telugu decks?** "No native speaker has checked this course." **One question takes a few seconds.** | **Answer one question**. "Not now" |
| 10b | Summary on a later day. Once | As today, plus a card: "Daily reminder" "One reminder a day, only on days with cards due, at the time you pick." | **Remind me**. "Not now" |
| 11 | Turn on | **Check decks?** "You get a reviewer code, made on this phone. Send your reviews to Fluenough from your own mail, always from the same mail address." "Reviewer codes are public, to thank you. Your mail address is not." **Telugu decks, 5.8 MB, for checking only. You will not be learning it.** Then "Downloading decks…", or "No connection. …" | "Cancel". "Turn on". On failure "Try again" |
| 12 | One question | "Is this the right meaning of {word}?" with the word and its meaning. "No" opens today's sheet, "What is wrong with it?" | "Yes". "No". "Skip this question" |
| 13 | After it | **Saved on this phone. Send your answers when you like, from your own mail.** | "Send 1 answer". **Another question**. "Done" |
| 14 | Today's "Reviews to send" page | The answers waiting, then "Sent" with the date | "Send 1 answer" |

**Explaining language (rows 2b and 3).** The rule stays the one in
[Plan-Language-Selection](Plan-Language-Selection) ("Which language explains a
course"). Where the app's language has courses, the standalone question "Should
lessons be explained in … too?" goes: yes is the default, and the course's row
says what explains it. Two things the app does today stay:

- Where no course at all is explained in the app's language, screen 2b asks
  which teaching language is read. It sits after screen 2 because the course
  list is needed there anyway.
- Under a picked course that is explained in another language never answered
  about, "It is explained in English. How well do you read English?" holds
  Start until answered (one more tap). Once answered, today's line says why
  where there is something to say, such as "Not made in Tamil yet. You don’t
  read English yet; words have sound."

"Change" is new on this screen, since the question before it goes. It shows
under the picked course only where the course is made in more than one
language, and opens today's "Explain {language} in" sheet.

**The course list.** Setup already asks for it as it begins
(`OnboardingFlow._begin`). Screen 2's line appears when the list is in and is
left out without one. Screens 2b and 3 need it and show today's wait and
failure ("Getting the list of courses…", "Couldn’t get the list of courses",
"Try again").

**Speaking (row 9b).** Without the sound check something else must ask, or a
new learner never gets a speaking card. It cannot be a card in a session,
because no speaking card is queued while speaking is off. So it is one screen
before a session: before the first session after a word has been learnt (in
practice the second), where speaking is off and has not been asked, and the
language can be drilled by speaking. "Continue" calls
`AppState.setSpeaking(true)`, which asks for the microphone: ready, and the
session is built with speaking on; refused, the app's "Speaking needs the
microphone, so it stays off. Allow the microphone to switch it on."; no
recogniser, "This phone has no speech recogniser, so speaking stays off."
"Can’t speak now" asks once more on a later day, then leaves it to Settings.
The count of asks is a new stored value. The same work package removes the
sound check and adds this, so no release has one without the other.

**Turn on (row 11).** It downloads the course, ticks the named course pair in
"Languages you review", then opens the question. Without the tick the question
page has nothing to ask.

Not shown on a first run any more: the welcome as its own screen, the four tour
slides, the sound check, "Should lessons be explained in…" and "Check your
choices". What they did:

- Some of the tour's points show where they happen (the next due cards on the
  summary, backup on Your data, facts on Today). The four ways to practise are
  met by doing them.
- The sound check's two halves are rows 9 and 9b.
- "Check your choices" stays as the home of restart (section 9).
- Minutes a day and skills keep their defaults and stay on Languages.

**Reminders.** Setup does not ask, and the first summary belongs to checking.
A new install is offered the reminder once (row 10b), on the summary of the
first finished session of a later day, where it is off, the platform supports
it (not a browser) and no checking card is on that summary; otherwise on the
next one. "Remind me" asks for the notification permission then, and a refusal
shows the app's "Notifications are off". "Not now" ends the offer; Settings
keeps the switch. Existing users are not asked.

## 7. How checking is introduced, and unburied

During setup: one line on screen 2, only for people who qualify, with no action
and no extra tap. After setup:

| Place | Who sees it | What it does | Can it go away |
|---|---|---|---|
| Card on the summary (screen 10) | New install, eligible, once | Screen 11 | "Not now" closes it |
| Band on Today, under the streak | Eligible. One compact band: invitation, then "{count} questions today", then "{count} answers to send" | Screen 11, the questions, or Reviews to send | Close button ("Hide"), for good |
| Row at the top of Decks, "Check decks" | Eligible, always | The Check decks page | No |
| Settings row, "Check decks" | Everyone, as today | The page. Where nothing qualifies it says why and offers "Add a language you know" | No |

**The invitation's state.** `check_invite` stores three things: whether the
summary card has been shown, the day it was shown, and whether "Hide" was used.
Whether checking is on is read from the settings.

| Who | Summary card | Today band | "Not now" on the card | "Hide" on the band | Checking turned on |
|---|---|---|---|---|---|
| New install, eligible at setup | Once, on the first finished session | Whenever Today shows, except on the day of the card | Closes the card; the band comes from the next day | Band gone for good | Band shows only while questions or unsent answers wait |
| Existing user, eligible, not checking | Never | From the first open after the update | Not shown to them | Gone for good | Same |
| Already checking | Never | Only while questions or unsent answers wait | Not shown to them | Gone for good | Already on |
| Not eligible | Never | Never | | | |
| Becomes eligible later | Never | From the next time Today shows | | Gone for good | Same |

So the band never depends on the summary: a session left early has no summary,
and the band is there when Today shows. There is one ask a day. "Hide" leaves
the Decks row and the Settings row.

Nothing interrupts a lesson. With several eligible courses, the invitation
names the first in the course list; the others are ticked on the page.

**What the reviewer hears after sending.** "Send 1 answer" on screen 13 opens
"Reviews to send". Sending opens the mail app and says "Your mail app is open.
Send the mail from there. Fluenough cannot tell if it went: Send again, in
Reviews to send, puts it back.", and the mail is listed under "Sent" with its
date. Nothing confirms receipt or says what became of an answer, and "Decks you
helped build" does not list the deck, since one-question answers write no
`checked_by`. The survey notes advise showing checkers what happened to what
they sent; that is not part of this plan and needs #2610.

One name, "Check decks", for the switch, the page, the buttons and the rows, if
D5 is yes. "Review" keeps meaning spaced repetition.

## 8. What existing users see

- No setup. Nothing before Today changes.
- The What's new sheet after the update, from the changelog.
- What section 7's table says: the Today band and the Decks row if eligible,
  and no summary card.
- Already checking: their code, ticked courses and unsent checks are untouched.
- Not eligible: nothing new, except the fuller text on the Settings page.
- Someone who knows a language they never listed is not asked. The Settings
  page tells them how to add it.
- No reminder offer and no speaking offer: setup has asked them about sound,
  and Settings holds both switches.

## 9. Restart

"Go through onboarding again" opens "Check your choices", the existing last
step, instead of walking from the first question. Each row, "Lessons explained
in" among them, opens its question and comes back. Nothing changes until Save,
with Undo after, as today. A newly added course gets the level offer, as today.
The swipe line, the sound card, the speaking and reminder offers and the
checking invitation do not come back; the Decks row is always there.

## 10. Accessibility

- Layout tests at 1.4x, in all six languages, for every new or changed screen.
  Screens scroll; buttons wrap between words. The six language tiles and the
  Today band must be in view without scrolling at 1.4x.
- Touch targets 48 dp. Icon buttons carry a tooltip, per
  [Design-Guidelines](Design-Guidelines).
- The speaker buttons stay, for people who read the app's language poorly.
- The line on screen 2 is read as part of the language card. The invitation is
  a card in the reading order, not a pop-up that takes focus.
- No state is shown by colour alone, and nothing advances or disappears on a
  timer. The swipe line stays until the first swipe.
- Animations stop when the phone asks.
- The sound card and the speaking offer have buttons for "no", so a learner who
  cannot hear or speak is never stuck.
- Still to check on a phone: TalkBack through screens 1 to 14.

## 11. Localisation

- About 20 new strings, in six `.arb` files. If D5 is yes, also a rename of
  "Review decks" and its neighbours, and of `docs/REVIEWING.md`: a test holds it
  in step with "How reviewing works".
- Language names through `languageNameOf`; counts through ICU plurals; never a
  sentence joined from parts.
- The mockup has Hindi and Bengali drafts. They need a reader's check, and
  Gujarati, Tamil and Telugu are not drafted.

## 12. Work packages

Each is one pull request, with its tests (run in CI) and its changelog line.
Sizes are relative.

| # | Package | Size | Needs |
|---|---|---|---|
| 1 | The pure "who can check what" function, used by the draft and the saved settings; Decks row; a helpful empty state; the rename | Medium | D5 for the rename |
| 2 | Invitation: summary card, Today band, one turn-on dialog with the download and its states, ticking the course, one question, "Send" after it; the stored `check_invite` state | Medium | 1; D3, D4 |
| 3 | The line on "Languages you know"; a test that it matches what is eligible after Start | Small | 1, and #2609 merged |
| 4 | First run: welcome joined to app language with preselection; tour and summary steps off; explain step only where no course is explained in the app's language; level choice on the download screen; straight into the lesson; restart opens the summary; sound check replaced by the listening card and the speaking offer; the swipe line | Large | D1, #2609 |
| 5 | Reminder offer on a later summary | Small | 4 |
| 6 | "I have a backup file" on screen 1, using the restore sheet | Small | Check that a restore ends setup |
| 7 | Widget tests for M1 to M4; wiki guides | Small | With 1 to 6 |

Packages 1 to 3 give checking its entries without touching the approved setup,
so they can ship first.

## 13. Decisions for the owner

| # | Question | Recommendation | Downside of it |
|---|---|---|---|
| D1 | May the approved five-step setup be shortened (no tour; no "Check your choices" on a first run; the explain step only where the app's language explains no course; sound check moved to first use)? | Yes | Fewer chances to notice a wrong choice before the first lesson. If no: packages 1 to 3, 6 and 7 only |
| D2 | May someone finish setup to check only, learning nothing? | Not in the first build | Pure checkers must pick a course to learn. Yes needs an empty Today designed |
| D3 | May "How reviewing works" stop opening by itself before the first one-tap question, and open at the first full card check instead? | Yes | A first answer is given before the five rules are read |
| D4 | May Today carry the "Check decks" band? | Yes, dismissible | One more item on a screen kept deliberately sparse. If no: Decks row and summary card only |
| D5 | May "Review decks" be renamed "Check decks"? On 2026-10-09 you said the switch is called "Review decks" everywhere ([Plan-Reviewing-Scope](Plan-Reviewing-Scope)) | Yes: Settings already says "Checking decks", and "review" on Today means spaced repetition | Setup already uses "check" ("Check the levels", "Check your choices"), and unless they are renamed too these keep "review": "Your reviewer code", "I have a reviewer key", "Reviews to send", "How reviewing works", "Languages you review", "Waiting for review", "Review cards", "Review this unit" and "card", "Send review", "Reviewed and sent", "To review". If no: the new entries say "Review decks" |

Defaults taken without asking (say so to change one): the first Start goes
straight into a lesson, not Today; the level test is a button on the download
screen when there is one course; "Not now" closes that day's card and "Hide"
is respected for good; the reminder is offered once, to new installs; the
download size is always shown before downloading; restart opens "Check your
choices".

## 14. What was and was not checked

- Today's numbers come from a walk of a web build of #2609 (390x844, light,
  English, 1x) and from the code. Android, a real phone, 1.4x, dark, other interface
  languages and TalkBack were not walked.
- The counts for A, B and C are counted from the mockup. Nothing is built.
- The survey installed no app, and left out what section 4 lists.
- How many users could check is unknown: the app reports nothing.
- No tests and no deck validator were run.
