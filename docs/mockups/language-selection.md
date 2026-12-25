# Choosing languages: notes and self-check

Companion to `language-selection.html`. The owner asked for "one place" to choose the languages for the app, for learning and for explaining lessons (2026-12-24), then chose design A (2026-12-25: "We will go with A. But i need you to work more on that. Strip the rest out of the mockup. Only keep present and A."). No issue yet.

**Moving around.** Swipe between the present app and the new design, or use the two buttons or the left and right arrow keys; on a wide screen they stand side by side. Above the new design, the list opens any screen or state, and ‹ › step through all of them. Everything in the phone also works by tapping; what is not drawn says so. The button at the top right has the app's language, theme, text size, and the two open questions.

## Words used

| On screen | Meaning | In the code today |
|---|---|---|
| App language | Menus, buttons, messages | `app_locale` |
| Lessons explained in | The usual language for meanings, notes and rules | `course_natives` holds it per course; the usual one is new |
| Explained in X | The language one course uses | a deck's native language |
| Languages I know | What the learner can do, by skill and level | `spoken_languages`, `language_skills` |
| Learning | The courses | `language_skills` with a Learn state |

"Learn Telugu from" and "Taught from" go: "from" reads as a direction. The course is हिन्दुस्तानी; the app or explaining language is हिंदी.

## Which language explains a course

The first line that applies wins.

| | Rule | Said on the row |
|---|---|---|
| 1 | The learner's own choice for this course | "Your choice for this course" |
| 2 | The usual language, if the course is made in it | nothing |
| 3 | The best-read other language that has it, read at "I get by" or better | "Not made in हिंदी yet." |
| 4 | One read "A little" | The same, and "You read English a little; words have sound." |
| 5 | English | The same, and "You don't read English yet; words have sound." |

- The app's own language counts as read while the app is in it. Nothing is stored for that.
- "Not yet" is an answer. A language never answered is asked about once, when a course needs it.
- A language never explains its own course: "A course can't explain a language in itself."
- Changing the usual language moves only the courses that follow it. A course's own choice stays until "Same as every course" is chosen.
- Nothing moves by itself, and changing the app language never changes lessons: a card offers to move them. When a course arrives in a better language, one card offers Switch or Keep.
- Cards, levels and dates stay with any change: card ids are the same (ADR-0036).

## Setup

| Step | Asks | Next is held until |
|---|---|---|
| 1 | App language: six tiles in their own scripts, the phone's first, each with a speaker. A phone language the app lacks is shown crossed out | a tile is chosen |
| 2 | "Should lessons be explained in X too?" Yes is chosen. "In another language I read" opens a reading level for each, then which one explains; one read "A little" can be chosen and says so. If no course is made in X, it says so and adds "I read none of these" | Yes, or a language read at least "A little" is chosen. With none read, the button says to choose Yes; where Yes is not offered, "none" passes |
| 3 | Languages known. The app language's card is open at "I get by", to check. Others start empty | every added language has a level, or is removed |
| 4 | What to learn: search and filters. If a course's language was never answered, the question opens under it. "Not yet" and "None of these" are answers. The question stays through Back and Next | one course is chosen and the question is answered |
| 5 | Every choice, with levels, what explains each course, and the total download. A row opens its step and comes back here | |
| Then | First lessons download; Start opens the course as soon as they are here | the first lessons are here |

- Shortest way: seven taps with the app in Hindi, eight in Tamil.
- Welcome, tour and sound check come after step 1, in the chosen language. Find my level follows Start. All as today, so not drawn.
- Levels are written on Next, never on the tap: trying two tiles leaves no trace of the first.
- Answers are kept as a draft if the app closes, and go back to the same step.
- **Redo** starts from the foot of Languages ("Go through onboarding again. You will not lose progress."), with the answers filled in and a way straight to the last step, or to an open question first. Lessons in a language other than the app's stay so, unless step 2 is answered anew. That step marks what is new, changed ("Was: हिंदी") or removed ("Put back"). Nothing is written before Save. × asks only if something was edited.

## The Languages page

| Part | Behaviour |
|---|---|
| App language | Own-script list; first entry is the phone's language. Lessons stay as they are. If they could also come in the new language, a card offers Move or Keep, even when the usual language was only the default |
| Lessons explained in | Its sheet says how many courses follow it and which keep their own |
| Languages I know | Its own page, so the main page stays short |
| Learning | Last studied first. Five, then "Show all 10" |
| Course card | The name (tap: the language's page), then three tiles, each opening its own sheet: Explained in, Minutes a day, Skills (the ones lessons practise, as chips) |
| Minutes a day | The app's own choices: 5, 10, 15, 20, 30 or Custom (5 to 60), with the cards a day it buys. 15 until changed (owner, 2026-12-25: "Add minutes a day in the card") |
| Deck updates | Holds today's Check for deck updates and Check automatically, and opens Your decks |

**On the course (Decks).** With exactly two languages the learner reads, both are on the card: one tap. Otherwise a button opens the sheet. Changing course is today's language bar: swipe it, or tap for the menu.

**Skills.** Speaking rides with listening, writing with reading (owner, 2026-12-25: "Some of these are interdependent" and "The interdependence should be intuitive"). Each pair shares one track: the first skill's knob sits above it, the second's below. The second can never be further along than the first: dragging it forward pushes the first, and dragging the first back pulls it, seen while the finger is still moving.

| Where | Stops | In lessons |
|---|---|---|
| A course being learned | Skip, New, A little, I get by, Know it | New, A little, I get by |
| A language only known | Not yet, A little, I get by, Well | (no lessons) |

| State | Look |
|---|---|
| In lessons | App colour; the three middle stops are one shaded zone |
| Skip | Solid red name band and knob, "Not learning" |
| Know it | Gold knob, "Not learning: you know it" |

The stop names are written inside the track, with the knobs above and below them (owner, 2026-12-25: "the column headers should be in the sliders themselves"). The two end stops are dashed boxes set apart from the lesson zone, with a key underneath ("In lessons", "Not learning"). At least one skill stays in lessons. The same control is on the language's page, in setup step 3 and behind the course row.

**Names** (owner, 2026-12-25: "the name of the language should also be in the script of instruction (choose the script after the language if the language has multiple)"). A language shows its own name, then its name in the script its lessons are explained in, then in the app language if different: "తెలుగు / तेलुगु · Telugu".

**Script.** Adding a language written more than one way (Punjabi, Hindustani, Konkani and others) asks "Which script?" with each script or "Both". The choice sets which script Read and Write practise, and the name and round badge follow it. Japanese is not asked: kana and kanji are both part of it.

**One language.** If a course's explaining language was never answered, its page asks. Speak raises Understand and Write raises Read; lowering works the other way. The page says what changed along with it.

**Lowering Read, or removing a language, when it explains lessons** asks first: Keep or Move. It names the courses that would change, and those that stay because they are not made in the other language.

**Undo** is offered for 10 seconds or until the next tap.

## Filters

| Filter | Where | Note |
|---|---|---|
| Explained in: a language I read, हिंदी, বাংলা, English, any | Add | On by default. What it hides is counted, with "Show them" |
| Ready up to: A1, A2, B1 | Add | |
| Script: one I read, new to me | Add | |
| Where it is from, or close to one I know | Add | |
| Kind: spoken, sign, ancient, invented, scripts and sounds | Add | |
| Already on this phone | Add | |
| Order: popular, closest to mine, A to Z | Add | Courses in the usual language come first under Popular |
| Learning, Know (today) | | Now the two lists |
| Understand, Speak, Read, Write, Sign | Learning, after "Show all"; Languages I know | Only with more than five entries, with a label |

- Each active filter is a chip that can be removed. Filters reset on leaving the page.
- Search ignores filters. It takes the English, Hindi and Bengali names, the own-script name, other names (Urdu finds Hindustani) and common Latin spellings.

## Internet and downloads

One rule: **the old language stays until the new one is on the phone.**

| Case | Behaviour |
|---|---|
| Changing the usual or one course's language, offline | The choice is saved. The row says "Changes to English when it has downloaded · 1.8 MB", with Keep हिंदी to cancel |
| Adding a course, offline | It is listed: "Waiting for internet · 3.2 MB" |
| Download failed | Says what is missing and what is still in use; Try again |
| First launch, no list of courses | The answers so far stay; Try again. The list is not in the app package |
| First download: no internet, stopped, no space | Each says why, keeps the answers, and offers Try again and Change my answers |
| Loading | A spinner with a line of text |

Only the explaining language in use is kept, plus the missing units in another. Today every known language's text is kept.

## Every place a language is chosen today

| Today | New |
|---|---|
| First launch: language explanation and list | Setup |
| Older first-run picker (`language_picker_page.dart`) | Removed |
| Settings, App language | Moves to Languages. The old row opens it for a release or two |
| Settings, Your languages | The one page, first in Settings |
| Language sheet | The language's page. Minutes, dialect, details and Delete data unchanged, behind one row |
| "Learn X from", shown only with two known languages | On every course, with the reason when there is no choice |
| "Taught from" in a course's details | "Explained in", same sheet |
| Language bar's menu | As today, plus "Languages" |
| New profile | The same setup, for that profile only |
| Fact languages, languages you review, voices, dictionaries | Unchanged |

## Edge cases

| Case | Behaviour |
|---|---|
| Two scripts (Hindustani, Punjabi) | One Read and one Write for each. Hindi explanations need Devanagari |
| Speaks it, cannot read it | Lessons start with the script |
| Sign language; Braille, Morse; IPA | Sign only; Read and Write; Read only |
| Stopped, then learned again | Levels, practice, own choice and progress return |
| Learned course tapped in Add | Opens its page. The row in Add does not stop it; Stop is on its page |
| Stopped language known at "I get by" or better | Moves to Languages I know, and the message says so |
| Lesson open during a change | Ends in the language it began in |
| My own (private) course | Explained in what its maker wrote; the sheet has one entry |
| Dictionary, daily fact | English where nothing else exists; step 5 says so |

## Find my level

| Level | Known | Read can explain lessons | Check starts at |
|---|---|---|---|
| Not yet | no | no | Beginner |
| A little | no | only if nothing better, or chosen | Amateur |
| I get by | yes | yes | Advanced |
| Well | yes | yes | Expert |

It checks only what is practised. If it finds a lower level, the language's page shows both, with Use the check and Keep mine; lessons follow the lower one until answered. A level set by hand also answers it.

## People who already use the app

They do not see setup again.

| Saved today | Becomes |
|---|---|
| App language, or the phone's | The same |
| Explaining language chosen for a course | The same, as the learner's own choice |
| Never chosen | The usual language is the one most courses use. A course in another keeps it as its own choice, so none changes |
| Know; Learn; Leave | "Well", not practised; practised, level from the check or "Not yet"; "Not yet", not practised |
| Hear only, or Read only | That skill "Well", its partner "Not yet" |
| English, always known | "Well", now editable (open question 2) |
| Progress, checked levels, minutes | The same |

If courses are now made in a language they read, Languages opens with one card.

## Accessibility

- Radio buttons, check boxes, buttons, headings, native sliders that say their level, and dialogs, so a screen reader names the role and state. A course's button reads "Telugu: Explained in हिंदी".
- State is never colour alone: a tick, a filled dot or bars go with it. No flags.
- Setup headings can be heard. Without a voice for the language, the speaker is hidden.
- Names are isolated for direction, so اردو does not reorder its line.

## Drawn for illustration

- The learners, their progress and the check's result are made up. Courses, levels, sizes and unit counts are from `decks-live`'s index on 2026-12-24: 94 courses, all in English, 31 each in Hindi and Bengali.
- The app is drawn in English, Hindi and Bengali. With ગુજરાતી, தமிழ் or తెలుగు the text follows "App in", and a line under the phone says so. New Hindi and Bengali lines are drafts.
- A few states need an app in Hindi or Bengali and open in one; a line says so.
- In the present app, the Course screen now has the real language bar instead of a "Decks" title. The tour, sound check and ⋮ menu are left out.
- Nothing is highlighted as changed, because every new screen is new.

## Contrast (WCAG 2.1)

| Pair | Light | Dark | Needed |
|---|---|---|---|
| Text on the page | 16.3:1 | 14.3:1 | 4.5:1 |
| Text on a card | 15.5:1 | 13.3:1 | 4.5:1 |
| Small text on a card | 8.4:1 | 10.1:1 | 4.5:1 |
| Disabled button, search hint | 7.6:1 | 8.5:1 | 4.5:1 |
| Tappable word on the page | 6.2:1 | 10.9:1 | 4.5:1 |
| Tappable word on a card | 5.8:1 | 10.1:1 | 4.5:1 |
| Main button | 6.5:1 | 7.7:1 | 4.5:1 |
| Selected chip, note | 7.2:1 | 7.2:1 | 4.5:1 |
| Chosen level | 10.3:1 | 9.8:1 | 4.5:1 |
| Warning, download line | 11.9:1 | 8.1:1 | 4.5:1 |
| Outline on a card | 4.1:1 | 5.4:1 | 3:1 |

The faded neighbours in the language bar are at 64%, as in the app.

## Checked in Chromium

Playwright's Chromium, 2026-12-25, with the app's Roboto and Noto fonts installed for the test only. The page uses the device's fonts, so a computer without Indian fonts shows boxes.

- [x] All 63 screens and states that were there before the sliders, at 390 x 844 and 360 x 740, at 1.4x and 1.0x, in English, Hindi and Bengali, light and dark, with both answers to the open questions (1,512 drawings at each text size): no sideways scroll, nothing outside the phone, no missing text, every button at least 44 px each way and named.
- [x] By tapping, at both sizes: setup from first launch to the course in all three languages, with a Tamil phone, and reading none of the three; the question that holds Next; redo unchanged, edited, discarded and saved; both ways of changing what explains a course; Undo; lowering Read; offline cancel and Try again; filters and search; every way back from a failed first download.
- [x] 4,800 random taps from random states: no script error and no dead end.
- [x] After the last fixes, by tapping at both sizes: "See it"; the held question through Back, Next, "Go straight" and a course's own page; lowering Read with a course that stays; redo by someone whose lessons are not in the app's language; reading the others only "A little" or not at all; the app language with lessons staying; a language without decks in the present app.
- [x] A finger swipe and the arrow keys move between the two designs; Escape closes a sheet.
- [x] Text contrast measured on every state in both themes: none under 4.5:1.
- [x] No network request.
- [x] Looked at by eye: every state in English light, and the main ones in Hindi dark and Bengali light.

After the first sliders (64 states): every state draws with no script error; by touch at 390 px: tap, drag (the two designs do not swipe) and arrow keys on a slider, ticking and unticking, redo noticing a changed skill, and the lowering-Read dialog. Headers checked by eye on one line at 360 and 390 px in English, Hindi and Bengali.

After the one-control sliders, the two-script names and the script question (67 states): every state draws in English, Hindi and Bengali with no script error; by touch: Skip, Know it, the reading and writing link, the last-skill guard, the redo mark, and adding Punjabi from setup; contrast, 44,338 texts, none under 4.5:1.

After the paired tracks: every one of the 67 states draws in English, Hindi and Bengali at 360 px with no script error, no header wider than its column and every header centred on its stop; by mouse, touch and keys: push, pull, both ends, the last-skill guard and the redo mark; contrast, 44,406 texts, none under 4.5:1.

After the course cards, minutes and names inside the track: the page opens on the new design, text 1.0x, dark; 67 states in English, Hindi and Bengali at 360 px and 1.4x with no script error, no stop name wider than its stop and no card overflow; each knob centred on its stop; contrast, 49,042 texts, none under 4.5:1. "I get by" in Bengali is now "মোটামুটি": it read the same as "Well".

**For the build.** The two-knob track is a custom Flutter widget with two slider semantics nodes, one per skill, each naming its stop and whether it is learned. `assets/languages.yaml` has one own name per language. Hindustani, Serbo-Croatian and Interslavic list both scripts in it; Kashmiri, Konkani, Manipuri, Santali, Sindhi, Magahi, Chinese, Toki Pona and Ashokan Prakrit need a sourced own name per script, or the script question shows only the script's name for the second one.

Not checked: a real phone, Safari, Firefox, a screen reader.

## Questions still open

Both are controls in the mockup's options, with "See it". The recommended answer is the default.

1. **A unit not made in the explaining language.** In English, marked (recommended), or "Coming", as today? ADR-0036 says a unit is "never taught from another language's decks", so the first needs that record changed. In Hindi, 71 of Assamese's 183 units depend on it.
2. **English.** New learners say how well they know it (recommended), or it stays always known in every skill (owner, 2026-10-31)? Existing learners keep "Well" either way.
