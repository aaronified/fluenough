# Choosing languages: notes and self-check

Companion to `language-selection.html` (owner, 2026-12-24: "I want the users to easily select languages (for UI, learning, and as medium) in one place."). No issue yet. It shows the present app and three new designs; the owner picks one.

**Move between designs** by swiping, with the four buttons at the top, or with the left and right arrow keys. On a wide screen they stand side by side. The small buttons above each phone jump to a screen. The button at the top right opens the mockup's options: whose phone it is (eight people), the app's language, theme and text size (1.4x by default).

## The owner's rules every design follows

1. Onboarding asks the app's language first.
2. It then asks whether that language also explains the lessons, or whether the learner knows other languages. Each known language has pills (understand it spoken, speak, read, write), each with a level the learner gives.
3. There is one usual explaining language. Any course can differ, and the change is on the course itself.
4. The four skills stay, one tap deeper than the list of languages.
5. Setup can be redone at any time without losing progress.

## The words used

| On screen | Meaning | In the code today |
|---|---|---|
| App language | Menus, buttons, messages | `app_locale` |
| Lessons explained in | The language that gives meanings, notes and rules | a deck's native language, `course_natives` |
| Languages I know | What the learner can do, by skill and level | `spoken_languages`, `language_skills` |
| Learning | The courses | `language_skills` with a Learn state |

"Learn Telugu from" and "Taught from" are replaced by "Explained in": "from" reads as a direction or a source.

## The three designs

| | A. One page | B. Sentences | C. Cards |
|---|---|---|---|
| The one place | Two rows (app language, lessons explained in), then Learning, then Languages I know | A short paragraph; every coloured word can be tapped | One list; each language is a card that says what it does: App, Explains, I know, Learning |
| Setup | Five questions, one a screen | The paragraph writes itself, one sentence at a time | Four prompts over the same cards |
| One language | Four skills with their levels; tap one to change it | "I speak it: a little"; tap the level | The card opens to a grid, skills by level |
| Change a course's explaining language | A button on the course card and on its row: "Explained in हिंदी" | The word "हिंदी" in the course's heading opens the choices in place | The choices are always visible on the course card; one tap |
| Finding a language | Search, three quick filters, all filters in a sheet with a live count | Search, and the filters as a sentence | Search, and groups the learner chooses (explained in, level, place, script, kind), with the filter sheet |
| Redo setup | Same five questions, filled in | The whole paragraph, "Still right" for each sentence | Same prompts, filled in |
| Strength | Each of the three choices has a name and a place; nothing to learn | Shows how the choices relate; pleasant with one or two courses | Everything about one language is together |
| Main cost | The least novel; the page grows with many courses | Long with four or more courses; each sentence needs careful wording in every app language | App and Explains can each belong to one language only, and cards do not show that |

**Recommendation: A**, taking two pieces from C: the grid for skills (all levels in view, one tap each) and, on the course card, direct choices when there are only two. A is the only one that answers "where do I change X?" at a glance, it holds up with ten courses, and its rows are ordinary settings rows, so it translates and reads aloud well.

## Every place a language is chosen today, and what becomes of it

The fate is the same in all three designs unless a letter is given.

| Today | New |
|---|---|
| First launch, language explanation and list | Replaced by the setup above. Welcome, tour and sound check follow the app-language question, so they are already in the right language; redoing setup skips them |
| Older first-run picker (`language_picker_page.dart`), with its "Taught from" chips | Removed; setup covers it |
| Settings, Look and language, App language | Moves to Languages. The old row stays for a release or two and opens Languages |
| Settings, Your languages (Languages page) | Becomes the one place, first row in Settings. Also opened from the languages button on Decks |
| "Phone language" as the app-language choice | Kept as the starting value. Choosing a language fixes it; the picker keeps "Phone language" as its first entry (not drawn) |
| Language sheet | Becomes the language's own page (C: the open card). Minutes a day, dialect, culture, placed words, details and Delete data stay there unchanged and are not drawn |
| "Learn X from" row, shown only if two known languages teach the course | Always shown, for every course, with the reason when there is only one choice |
| Today's "is now taught from more of the languages you know" card | Kept, reworded: Switch or Keep. Nothing changes until it is answered |
| Add a language | Same page, now with filters and what each course is explained in |
| Language bar's "Add a language" | Unchanged; opens the same page |
| "Taught from" in a course's details | Reads "Explained in", and opens the same choices |
| New profile page | Runs the same setup, for the new profile only |
| Fact languages | Stays with the daily fact (it is about facts, not lessons). Starts as every language the learner reads |
| Languages you review | Stays in Reviewing. It still needs both languages known Well, in all skills |
| Voices, dictionaries | Unchanged; each follows the languages being learned |

## Filters

| Filter | Decision | Why |
|---|---|---|
| Explained in: a language I read, हिंदी, বাংলা, English, any | New, first, on by default as "a language I read" | The one thing that decides whether a course is usable. What it hides is counted, with "Show them" |
| Ready up to: any, A1, A2, B1 | New | Courses run from first words to B1 |
| Script: any, one I read, new to me | New | The biggest difference in effort |
| Where it is from, and "close to one I know" | New | Easier than language families, which are used underneath |
| Kind: spoken, sign, ancient, invented, scripts and sounds | New | Replaces the separate "Scripts and sounds" list |
| Already on this phone | New | For learners offline or short of space |
| Order: popular, closest to mine, A to Z | New | Courses in the usual explaining language always come first under Popular |
| Learning, Know (own list) | Kept, as headings in A and B, as filters in C | They split the list in two |
| Hear, Speak, Read, Write, Gestures (own list) | Kept; Gestures only with a sign language | Useful with many languages |
| Download size | Shown on each row, not a filter | Nobody shops by size |
| Checked by native speakers | Not a filter yet | Every language is at "Not at all", so it would empty the list. Add it when three courses are checked |

Search takes the English name, the language's own name in its own script, its Hindi and Bengali names, other names (Urdu finds Hindustani) and common Latin spellings (nihongo, bangla). Search ignores the filters, so a language that exists is never "not found".

## Edge cases

Every row is decided. "Shown" says where to see it.

### Starting

| Case | Behaviour | Shown |
|---|---|---|
| Before any language is known | Six tiles, each in its own script, the phone's language first. The learner can choose with no other text. The heading follows the phone if it can | First launch |
| Cannot read any script on the screen | Each tile has a speaker button that says the language's name in that language, with the phone's voice; without a voice the button is hidden | First launch (the sound is a message) |
| Phone in a language the app has not got | That language is shown first, crossed out, so the learner sees it is missing and picks the next best | Phone in Odia |
| App language with no course explained in it (Gujarati, Tamil, Telugu) | Said plainly. The learner picks which of English, हिंदी and বাংলা they read | Phone in Tamil |
| Reads none of the three | Setup goes on. Lessons come in English with sound, and the course says so | Phone in Tamil |
| App language read with difficulty | Allowed to explain lessons whatever the reading level, as it is already how they use the app | Lower Read for the app language |
| Only one language known | Fine. The old demand for "a language besides English" goes | First launch |
| Chooses nothing to learn | The button says "Choose a language to learn". Someone who only reviews chooses a language they know and leaves it unpractised | First launch |
| App closed halfway | Answers so far are kept as a draft; setup reopens at that question | Not drawn |
| Back from any step | Keeps the answers. Changing the app language afterwards moves the explaining language too, unless it was chosen separately | First launch |

### Explaining language

| Case | Behaviour | Shown |
|---|---|---|
| Course not made in the usual language | Uses the best-read language that has it, and says "Explained in English: not made in हिंदी yet" on the row and the course | Japanese |
| The only language it has is one the learner has not claimed | Asked at once: "Can you read English?" with the levels, or No. Answering adds it to the known languages | First launch in Hindi, add Spanish after "Show them" |
| Answer is No | Can still be added; it says explanations will be in English | Same |
| The language arrives later | The course does not move by itself. One card: Switch or Keep | After the update |
| Course only partly made in it | The choice shows the count ("112 of 183 units"). Missing units come in another language the learner reads, each marked "in English"; if there is none, they stay hidden and counted. This differs from ADR-0036, see the questions below | Speaks Bengali: Course, Assamese |
| A single card or note missing in a layer | Same rule: shown in the other language with the mark, never dropped | Not drawn |
| A language only heard or spoken | Cannot explain lessons: "Reading is needed for lessons", with "I can read it" beside it | বাংলা, for Telugu |
| Reading level lowered below "I get by" | If it was the usual language, the best-read other language takes over, and the page shows it | Lower हिंदी |
| Same as the course (Bengali in Bengali) | Not offered. "A course can't explain a language in itself"; another language is used for that course only | Speaks Bengali |
| Hindi and the Hindustani course | One code today, two names on screen: हिंदी as the app or explaining language, हिन्दुस्तानी as the course | Add, or the known list |
| Reads Urdu script only | Hindi explanations are in Devanagari, so Hindi is not offered to explain lessons until Devanagari is read | Skill levels of हिंदी |
| Changing the usual language | Moves every course that follows it; courses changed one by one keep theirs. Undo for a few seconds | Lessons explained in |
| Changing one course | Only that course; the same sheet offers "Use for every course". Cards, levels and dates stay: card ids are the same, and placement already carries over (ADR-0036) | Course |
| Changing the app language later | Lessons follow only if the learner never chose an explaining language. Otherwise they stay, and the message says so | App language |
| Not on the phone | Size shown before choosing. Only the chosen language and the one that fills gaps are kept, not every known language as today | Course choices |
| No internet | The present language stays until the new one has downloaded; both are named. Downloads by themselves later | No internet |
| Download fails or space runs out | As no internet, with Try again | Not drawn |
| Lesson open during a change | The lesson ends in the language it began in | Not drawn |

### English-only content

| Content | Behaviour |
|---|---|
| Dictionary meanings | English, marked "in English" for a learner whose lessons are not in English |
| Reading passages | English, marked, as above; hidden if English is not read |
| Release notes, error details | English |
| Daily fact | The languages the learner reads; English if the fact has nothing else |
| Script guides, sound tips | Marked "in English" until translated |

Setup ends by saying this in one sentence.

### Kinds of course

| Case | Behaviour |
|---|---|
| Two scripts (Hindustani, Punjabi, Kashmiri, Santali) | One Read and one Write per script. Adding the course practises the first script; the other is one tap |
| Speaks it, cannot read it | Speaking and hearing are left out, reading and writing are practised, and the page says lessons start with the script (shown when Read is below "I get by") |
| Sign language | One skill, "Sign it" |
| Braille, Morse | Read and Write only |
| IPA | Read only |
| Ancient, invented | Same skills. "Speak it" stays; the app does not judge |
| My own (private) courses | Listed under Learning and explained in whatever language their maker wrote. With one language there is nothing to change, and the row says so. A "My own courses" kind joins the filter when the learner has one (not drawn) |
| No course yet | Can be known, never learned; marked "Coming soon" in the list |

### Changing and redoing

| Case | Behaviour | Shown |
|---|---|---|
| Redo setup | From the foot of Languages. Every answer is filled in | Redo setup |
| Cancelled at any step, phone's Back included | Nothing changed, and a message says so | × |
| Saving | The last screen lists only what will change. Nothing is written before that | Change something, go to the end |
| The app language during a redo | The setup screens switch at once so the learner can read them; the app itself changes on Save | Redo setup |
| Learning language removed | Decks leave the phone, progress stays; adding it again continues. Undo for a few seconds | Stop learning |
| Known language removed while it explains a course | The app language takes over, or English | Languages I know |
| App language removed from known | Not possible; change the app language first | No × on it |
| Several profiles | Learning, explaining language and levels belong to the profile. The app language does too. Redo setup touches only the open profile | Not drawn |

## Levels, skills and Find my level

The learner answers two things for each skill: how well they know it now, and, for a course, whether to practise it.

| Level | Counts as known | Can explain lessons (Read) | Where Find my level starts |
|---|---|---|---|
| Not yet | no | no | Beginner |
| A little | no | no | Amateur |
| I get by | yes | yes | Advanced |
| Well | yes | yes | Expert |

- Stored beside today's skill states, which are worked out from it: practised is Learn; not practised and "I get by" or better is Know; the rest is Leave. Older backups keep working.
- Practise starts on for every skill below "Well".
- Speaking raises understanding to the same level, and writing raises reading. Lowering understanding or reading lowers the other.
- The starting point uses the better of understanding and speaking, and never exceeds what the course has built.
- **What is checked:** only the practised skills of a course, when the learner runs Find my level. A language that is just known is never tested for learning. Reviewing decks keeps its own check.
- **When the check disagrees:** the page shows both, "You said" and "The check found", with Use the check and Keep mine. Until answered, lessons follow the lower of the two. Progress never changes. Setting the level by hand also answers it. A result equal to or above the learner's own is taken without asking.

## People who already use the app

| Saved today | Becomes |
|---|---|
| App language set, or following the phone | The same |
| Explaining language chosen for a course | The same, for that course |
| Never chosen | Fixed to the one in use on the day of the update, so no course changes language |
| Usual explaining language | The one most courses use; on a tie, the app language if it is one of them, else English |
| Know | "Well", not practised |
| Learn | Practised. Level from Find my level if it ran (A1 A little, A2 I get by, B1 Well), else "Not yet" |
| Leave | "Not yet", not practised |
| Hear only, or Read only | That skill at "Well", its partner at "Not yet" |
| English always known | Kept as "Well", now editable |
| Checked level (two ticks), placed words, minutes, culture, fact languages | The same |

They do not see setup again. Languages opens with one line if something new is available, and nothing otherwise.

## Text size, screen readers and direction

- Drawn at 1.4x. Rows grow and chips wrap; nothing is cut or shrunk.
- Each language's name is isolated for direction, so اردو or עברית does not reorder the line around it.
- Levels are radio groups with the skill's name; the explaining-language button reads "Telugu: Explained in हिंदी". State is never colour alone: a tick, a filled dot or the word goes with it.
- No flags.

## Drawn for illustration

- The people, the unit names, "22 of 183 units done" and the check's result are made up. Course names, levels, sizes and which language explains which course come from `decks-live`'s index on 2026-12-24 (100 languages, 94 with a course; Hindi and Bengali explain eleven each).
- Units are counted as the index lists them for each explaining language; the app may leave out a few.
- Text is written in English, Hindi and Bengali. Choosing ગુજરાતી, தமிழ் or తెలుగు shows English, and a line under the phone says so. New Hindi and Bengali lines are drafts for the style sheets' owners to check.
- The present app always shows the same learner; it leaves out the welcome tour, the sound check, the ⋮ menu's contents and part of the language sheet.
- What changed is not highlighted, as every new screen is new.

## Contrast (WCAG 2.1)

| Pair | Light | Dark | Needed |
|---|---|---|---|
| Text on the page | 16.3:1 | 14.3:1 | 4.5:1 |
| Text on a card | 15.5:1 | 13.3:1 | 4.5:1 |
| Small text on a card | 8.4:1 | 10.1:1 | 4.5:1 |
| Small text on a disabled button or search field | 7.6:1 | 8.5:1 | 4.5:1 |
| Tappable word or value on the page | 6.2:1 | 10.9:1 | 4.5:1 |
| Tappable word on a card | 5.8:1 | 10.1:1 | 4.5:1 |
| Main button | 6.5:1 | 7.7:1 | 4.5:1 |
| Selected chip, note, open word | 7.2:1 | 7.2:1 | 4.5:1 |
| Chosen level | 10.3:1 | 9.8:1 | 4.5:1 |
| Practised skill, warning note | 11.9:1 | 8.1:1 | 4.5:1 |
| Not learning pill (present) | 7.2:1 | 7.2:1 | 4.5:1 |
| Chip and radio outline on a card | 4.1:1 | 5.4:1 | 3:1 |
| Chip outline on the page | 4.3:1 | 5.8:1 | 3:1 |

## Checked in Chromium

Playwright's Chromium, 2026-12-24, with the app's Roboto and Noto fonts loaded for the test only. The page itself uses the device's fonts, so a computer without Indian fonts shows boxes.

- [x] 390 x 844 and 360 x 740: no sideways scroll of the page, nothing outside a phone's edge, in about 10,800 random taps over all four designs, all eight people, in English, Hindi and Bengali, at 1.4x. No script error, no blank text, no unlabelled button.
- [x] Every button in the new designs is at least 44 px each way, except words inside sentences (B).
- [x] A finger swipe (sent as touch events) moves one design at a time and back; the arrow keys do the same.
- [x] In each new design: setup from first launch to Start; Next is off until a language is chosen to learn; the English question for Spanish; redo and cancel leaves everything as it was; a course's explaining language changes and Undo restores it; no internet keeps the old language and names the new one; the usual language stays when the app language changes after a separate choice, and follows when there was none.
- [x] Search: telugu, తెలు, तेलुगू, তেলুগু, urdu, اردو, nihongo, bangla, عرب, espan and oriya each find their language.
- [x] The page asks the network for nothing.
- [x] Light and dark looked at by eye on the main screens at 1.4x.

Not checked: a real phone, Safari or Firefox, a screen reader, and 1.0x by eye.

## Questions for the owner

1. Which design, or which mix? The recommendation is A with C's grid.
2. Units missing in the explaining language: may they come in English, marked? ADR-0036 says a unit is "never taught from another language's decks" and shows it as Coming. The mockup shows them marked.
3. May English stop being always known? New learners would then say so themselves; existing learners keep it.
