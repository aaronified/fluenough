# Plan: choosing languages (design A)

One place to choose the app's language, what you learn and what explains it.
The spec was the approved mockup `language-selection.html` with its notes
`language-selection.md` (67 states), removed once built (git history).
This page says how to build it. Written 2026-12-25 against `main` at 98ee199db
and `decks-live` at ffff4f804. All six slices are built (pull requests #2573, #2583, #2584, #2585, #2586 and the setup pull request after it). The mockup changed
twice while this was written: read its notes again before each slice.

## Owner decisions

| Date | Owner's words | Meaning |
|---|---|---|
| 2026-12-24 | "The language selections need to be revamped, now that we have multiple UI language and also decks in multiple languages. It needs to be intuitive. Onboarding will have to change to accomodate these changes as well (and user can restart onboarding at any time, without losing progress)... I want the users to easily select languages (for UI, learning, and as medium) in one place." | The brief |
| 2026-12-25 | "We will go with A." | Design A of the mockup |
| 2026-12-25 | "Your recommendations are fine. Complete everything and release." | The two recommendations below, then build and release |
| 2026-12-25 | "Make it like 'Go through onboarding again, you will not lose progress'." | The redo row |
| 2026-12-25 | "This part needs to show what all skills the user has chosen, clicking on it will bring about only the skill sliders (make them sliders (not swipers) and fix the headers, not two rows). Like the explained in settings." | A skills line on each course row; sliders; one line of headers |
| 2026-12-25 | "If i do not read it, what is the slider for? Integrate the two in one single intuitive control." | No practise tick: the slider says both |
| 2026-12-25 | "the name of the language should also be in the script of instruction (choose the script after the language if the language has multiple)" | Names in both scripts; a script question when adding |

| 2026-12-25 | "Some of these are interdependent. And there should be some indication that skip and know it both mean not learning. And the headers are weirdly placed. Skip should also change the colours more drastically..." | Paired tracks; both ends marked "Not learning"; headers over their stops; Skip in solid red |
| 2026-12-25 | "The interdependence should be intuitive" | The control shows it: one knob pushes and pulls the other while dragged |
| 2026-12-25 | "Add minutes a day in the card. And the cards need a little bit of beautification. In the slider, the column headers should be in the sliders themselves. The separation feels weird. Default mockup view: proposed, 1x, dark mode." | Course cards with a Minutes a day tile; stop names inside the track |

All but the first four are as recorded in the mockup's notes and commits.

A later round, on the mockup `skills-practise` (removed once built, git
history):

| Date | Owner's words | Meaning |
|---|---|---|
| 2026-12-27 | "B. But use the dual tone aesthetics. Build." | Design B: each skill keeps its level and gets its own Practise switch in place of Skip, and each script's letters get a card of their own. The cards are drawn in two tones (a coloured band over the body), which the mockup did not draw |

Accepted recommendations:

1. A unit not made in the explaining language is shown in English and marked,
   not "Coming". This amends [ADR-0036](ADR-0036-B1-Deck-Format.md) ("never
   taught from another language's decks"), so slice 1 adds ADR-0064.
2. New learners are asked how well they know English. This reverses the
   2026-10-31 decision that everyone knows it. Existing learners keep "Well".

Also told to the owner and not objected to: the skill pills become skills by
level (a grid then, sliders now), and changing the app language never moves
lessons (a card offers it).

The redo row reads **Go through onboarding again** with **You will not lose
progress.** under it, as the mockup draws it.

## 1. Today and new

| Today | New | Slice |
|---|---|---|
| Unit not written in the course's language: left out, "Coming" | Another language's deck, marked | 1 |
| Explaining language: chosen per course, else best covered | A usual language, a choice per course, one rule | 1, 3 |
| Every known language's text is downloaded | The explaining language, plus missing decks | 2 |
| Skills sheet | A page per language: one slider per skill; minutes, dialect, details, Delete data behind one row | 3 |
| Language names | Own name, then in the lessons' script, then in the app language if different | 3 |
| "Which scripts" step in the old picker sheet | "Which script?" when adding, with Both (not asked for Japanese) | 3 |
| "Learn X from", "Taught from" | "Explained in", on every course, with the reason | 3 |
| English fixed as known | Editable | 3 |
| Languages page: skill pills, legend, filter row, Know section | **Languages**: App language, Lessons explained in, Languages I know, Learning, Deck updates, redo. The ⋮ menu stays | 4 |
| Today's "Learn X from" card | A Switch or Keep card on Languages | 4 |
| Course row on Languages | Adds "Skills: …", which opens only the sliders | 4 |
| App language on Look and language | On Languages; the old row opens it | 4 |
| Language bar menu | Adds "Languages" | 4 |
| Settings, Your languages | The same page, first in Settings | 4 |
| Add a language | One finder with search, filters and orders | 5 |
| First launch: welcome, tour, sound check, Know/Learn explainer, languages list | Setup in five steps; welcome, tour and sound check follow step 1 | 6 |
| Older first-run picker | Removed | 6 |

Deleted:

| Slice | Code | Strings |
|---|---|---|
| 4 | `features/placement/native_choice.dart`, its route and Today's card; the pills, legend and filter row in `features/languages/` | `nativeChoice*`, pill and key strings left unused |
| 6 | `placement/language_picker_page.dart`, `language_sheet.dart`, `language_card.dart`, `language_download.dart`, `picker_fixtures.dart`, `script_test_page.dart` and their gallery entries (`features/downloads/gallery_entries.dart` opens the picker too); `onboarding/languages_intro_step.dart`, `languages_step.dart` | `picker*`, script test and old onboarding language strings |

`language_row.dart` stays if the new language page still uses it. Fact
languages, review languages, voices and dictionaries do not change.

## 2. Data model

### What is stored

All in the settings table, which lives in the profile's database (only the
default profile's is opened today).

| Key | Value | Meaning | Slice |
|---|---|---|---|
| `explaining_language` | code, `''` unset | The usual "Lessons explained in" | 1 |
| `course_natives` (kept) | `{course: {native, offered}}` | The learner's own choice for a course | today |
| `course_explaining` | `{course: {use, next?, offered}}` | What it is shown in now; a change waiting for its download; languages already seen | 1 (`next`: 2) |
| `explaining_app_asked` | code | App language whose Move or Keep card was answered | 4 |
| `language_levels` | `{lang: {skill: 0..3}}` | Not yet, A little, I get by, Well. No entry: never asked. For Read and Write it is how well the script's letters are read and formed | 3 |
| `language_skills` (kept) | `know` or `learn` | For Read and Write, the Practise switch: `learn` on, `know` off. Older apps still read it | 3 |
| `off_for` (kept) | `{activity: [lang]}` | Understand's and Speak's Practise switch: Settings' per-language setting and the card's switch are this one value | today |
| `auto_off` | `{lang: [skill]}` | The Understand and Speak that "Know it" switched off, so that saying less switches them on again | 2026-12-27 |
| `spoken_languages`, `scripts_read` (kept) | as today | Worked out from the levels, by today's rules | 3 |
| `stopped_courses` | `{course: [skills]}` | Practice to restore if learnt again | 3 |
| `level_clash` | `{course: {skill, said, found}}` | A check below what the learner said | 3 |
| `language_model` | `'1'`, `'2'`, `'3'` | Which migration has run | 1, 3, 2026-12-27 |
| `setup_draft` | JSON | Unfinished setup and its step. Written beside `today_summary` in `stored_settings.dart`, so it is never in a backup | 6 |

### Which language explains a course

Pure function in `lib/core/languages/explaining.dart`. It never returns the
course's own language. The first line that applies wins.

| | Rule | Row says |
|---|---|---|
| 1 | The learner's own choice | "Your choice for this course" |
| 2 | The usual language (unset: the app's), if the course is made in it | nothing; in setup and Add, if it is not read at "I get by": "You read X a little; words have sound." or "You don't read X yet; words have sound." |
| 3 | The best-read language that has it, at "I get by" or better | "Not made in X yet." |
| 4 | One read "A little" | and "You read X a little; words have sound." |
| 5 | English | and "You don't read English yet" (answered) or "You haven't said how well you read English." |

- When the usual language is the course's own, the row says "A course can't
  explain a language in itself."
- "Read" means the Read level of that language's first script (Devanagari for
  Hindi explanations).
- The app's language counts as read while the app is in it: above "I get by",
  below "Well". Ties go by the learner's order.
- A private course is explained in what its maker wrote.
- Before slice 3 has levels: `know` or a script read is "I get by" or better,
  a script answered no is "Not yet", English is known.
- The rule decides for a course newly added and after the learner's own change.
  Nothing else moves `use`. A language newly offered, or a new app language,
  only raises a card.
- Changing the usual language moves only courses without their own choice.

A question is asked once, when the language the rule reaches was never
answered. "Not yet" and "None of these" are stored as level 0.

### Options, and what is shown

- The languages a course can be explained in, and how many units each covers,
  come from the index (`IndexLanguage.natives` and `units`); only without an
  index from the phone's decks. Today `nativeOptions` reads the phone's
  summaries, so once other layers are gone the choice would vanish.
- What a course shows (`courseNative`) is always a language whose decks are on
  the phone: `use` once they are, else the rule over those that are.
  `courseUnits` reads `course.first` and throws on an empty list.

### The fallback and its mark

For each core deck id of the course's path:

1. The deck in `use`, if there is one.
2. Else the deck in the fallback: the other language read "I get by" or better
   that covers the most units, if more than `use` does; else English.
3. Else the deck is coming, as today.

A unit with no deck of its own language is tagged "in English" on its row. A
borrowed deck is tagged on its tile, so a partly covered unit (68 of Telugu's
121 in Hindi, all for a reading passage) is not tagged whole. Card ids are the
same across languages, so progress and placement carry over. B1 bars count a
unit's words from the deck that is used. A borrowed deck belongs to the course,
not to "other decks" (`path_model.dart` compares natives there). Decks the path
does not name do not join the path.

### Downloads (slice 2)

A course wants: shared and language files, cores, media and fonts; every layer
of `use` (and of `next` while it waits); for **every** deck `use` lacks, on the
path or not, the fallback's layer, else English (culture, situations and topics
are read from any language today: `culture.dart`, `culture_list.dart`,
`situations.dart`); layers of courses ticked for review; each hidden deck added
from search, in the layer it was fetched in.

- Public signatures `(language, spoken)` stay. `DeckDownloads` asks a callback
  (like `wantsFont`) for a course's languages in place of
  `entry.nativesFor(spoken)`; with no `use` yet, today's rule. Test fakes and
  `picker_fixtures.dart` override these signatures.
  `course_download.decksToDownload` passes one native: give it the wanted set.
- The old language stays until every file of the new one is on the phone. Then
  `use = next` and unwanted layers are deleted, by path.
- Nothing is deleted unless the kept index lists the language, the course has a
  `use`, every wanted file is on the phone and no drill or lesson page is open
  (a lesson ends in the language it began in).
- Offline or failed: `next` stays, the row says so with **Keep X**, and it is
  tried again at launch, on return to the app and on Try again.

### Skill sliders, levels and switches

Built 2026-12-27, design B. It replaces the slice-3 control, in which one knob
said both the level and whether lessons practised the skill, with a Skip stop
(git history).

A skill has a level and, apart from it, a Practise switch. Skills still come in
pairs that share a track: Understand (knob above) with Speak (knob below), and
a script's Read with its Write. A skill with no partner has one knob.

| Stop on a course | Stop on a language only known | Level |
|---|---|---|
| New | Not yet | 0 |
| A little | A little | 1 |
| I get by | I get by | 2 |
| Know it | Well | 3 |

**One card per track** (`SkillSliders`), each a `HeaderCard`, 12 between:

- **Understand · Speak**: the two knobs, each skill's name with its switch,
  captioned "Practise" (a course only).
- **{script} letters**, one per script: a line about the letters in the band,
  "Read the letters" and "Write the letters" on the track, and on a course a
  **Practise** block with "Read {language}" and "Write {language}" switches,
  "in {script}" added where the language has two. The knobs are the letters;
  the switches are the lessons.
- **Sign**: the same pattern.

Each level has a colour and an icon (owner, 2026-12-26), from yellow to green:
New a hat, A little one chevron up, I get by two, Know it a star. "Not yet" on
a language only known is neutral.

**The pair rule stays**: Speak or Write is never further along the track than
Understand or Read, and the partner moves while the finger is still down.

**Switches and levels**

- Moving Understand or Speak to "Know it" switches it off and notes it in
  `auto_off`; lowering it again switches it on. A switch set by hand stays.
- Read and Write levels never change what is practised.
- Lessons keep at least one skill: the last switch stays on ("Lessons need at
  least one skill."), and "Know it" on it leaves it on ("Lessons need at least
  one skill, so this one stays on.").
- Where an activity is off in Settings, its switch is drawn faint with "…are
  off in Settings." and **Turn on**, which turns the activity on for every
  language and says so in a toast. Settings has no new switches, and no longer
  says that seen words are always asked.
- English learnt from another language keeps **Read English** on while the
  Latin letters are below "Know it", as its cards have no reading for a learner
  without the alphabet ([Plan-English-Course](Plan-English-Course.md)).

**What lessons ask** (`LessonRules`, `lib/core/scheduling/lesson_rules.dart`)

- Understand and Speak off: no heard or spoken words.
- Read off in a script: no seen words or passages. Write off: no written words.
  A language with two scripts uses the one that is on.
- A script's letter decks are taught while Read or Write is on for it and its
  letters are below "Know it". Read letters at "Know it" drops the
  reading-the-letter drills, Write letters the writing ones.
- A passage deck listed under the path's `alphabet` is not a letter deck: it
  needs the script, Read governs it, and it stays when the letters are known.
  Its questions are no new letter and no script left to teach, the script is
  learned once its letter decks are, and one the lessons can ask in no mode
  counts as finished.
- Grammar, matching pairs, choosing and sound contrasts are asked whatever is
  switched.
- Lessons, due counts, unit completion, placement credit, reminders and the
  home widget follow the same rules, so no due count is left that cannot be
  cleared.

**Locked**: the app's own language in its own script is known and not
practised. In every other course, the letters of the app's script are locked
at "Know it" (the Read and Write switches are not). A locked card keeps its
band and greys its body, and the levels saved are not written over.

**Course cards** (the Skills tile): Understand and Speak are pills in their
level's colour, drawn dashed where switched off (no pill where also "New").
Read and Write are pills with no level, dashed where off. Each script's letters
have a pill with their level, or a lock. Screen readers say "not practised" for
a dashed pill. What Settings has off changes no pill.

**Elsewhere**

- A check (Find my level) never writes the letters' level from Read or Write,
  and raises no level-clash card for them.
- A language only known can explain lessons only if its Read letters are at
  least "A little" and its Understand at least "A little" (the app's language
  always can).
- A course added starts its letters at "Know it" for the app's script and a
  script already read through another language, else "New", with the switches
  on for the scripts chosen (a language with several asks which, or Both; not
  Japanese).
- Lowering Read, or removing a language, that explains lessons asks Keep or
  Move first and names the courses that change and those that stay.
- "I get by" is "ठीक" in Hindi and "মোটামুটি" in Bengali on the track, to fit a
  stop; the owner has been asked to check the two words.

### Existing learners and backups

They do not see setup. The migration runs in `AppState._load` after the catalog
and the kept index are read and before the status is ready, so nothing is drawn
or removed first; and after a restore, before the restored languages download.
It is guarded, logged and safe to run twice.

- A new install (no language saved, nothing chosen to learn) only records the
  model: English is **not** set to "Well".
- Read skills through `skillsOf`, so a spoken language with no stored skills
  counts as Know.
- Options come from the index, so a restored phone with no decks still works.
  With neither index nor decks a course keeps today's rule, nothing of it is
  deleted, and it is tried again next launch.

| Saved today | Becomes | Model |
|---|---|---|
| App language, or the phone's | The same | 1 |
| Each learned course's language today (chosen, else best covered) | Its `use`, so nothing changes | 1 |
| The most common of those (tie: app language, else English) | The usual language | 1 |
| A course chosen by hand | Stays the learner's own choice | 1 |
| A course never chosen, not in the usual language | Becomes its own choice | 1 |
| Know | "Well", not practised | 2 |
| Learn | Practised; level from the course's placed decks (all of A1: "I get by"; some: "A little"; none or unknown: "New") | 2 |
| Leave on a listed language; Hear only or Read only | "Not yet" for the skill left out; "Skip" on a course | 2 |
| A language never listed | Never asked | 2 |
| English | "Well" in every skill, now editable | 2 |
| Progress, checked levels, minutes | The same | - |

**Model 3** (2026-12-27, once, safe to run again, and after restoring an older
backup) brings stored skills to the switches, with no notice to the learner:

| Saved before | Becomes |
|---|---|
| A level | Stays as stored; a Read or Write level now means the letters |
| Skip | Switched off, the level kept (else "New") |
| Understand or Speak at "Know it" | Switched off, and listed in `auto_off` |
| Understand or Speak switched off in Settings for that language | Stays off |
| Read, Write or Gesture at "Know it" | Switched on |
| Everything else | Switched on |

A course is never left with nothing practised, and the app's own language in
its script is left as it is.

One departure from "stays as stored": no letters were taught of a script with
neither Read nor Write in lessons, so where one of its two letter levels is
"Know it", the other is set to "Know it" too. Else the switch now on would
bring the letter decks back.

A course learned in no script by a learner who never saved the Languages page
has no stored skills. It is given them from the older lists, by the same
table, so that lessons ask what its card shows: without a script read already,
no seen or written words. A course with none that is learned in its scripts
stores nothing and practises those scripts. Storing for it too would mark its
Understand and Speak as being learned, and a language also listed as spoken
would no longer count as known for reviewing.

An old backup has no `language_model`, so restoring it sets `''` from the
defaults and the migration runs. A new backup on an old app keeps working from
`language_skills` and `course_natives`.

## 3. Feasibility

| Part of the mockup | Supported? | Plan |
|---|---|---|
| Size per course and explaining language | Yes: the index gives each file's size, native and deck | Add fonts to totals |
| "X of Y units; the rest in Z" | Yes: `units[].decks` and each language's layers | A unit counts with any deck in that language (Assamese in Hindi: 112 of 183). On a course page, said only when more than three units are missing |
| "Popular" order | Yes: `popular` in `assets/languages.yaml` is es, fr, te, hi, bn, mr, kn, ja | As drawn |
| "Closest to mine", "Close to one I know" | Yes: `family` | As drawn |
| "Where it is from" | No such field | Add `region`, values as the mockup's `REG` |
| Kind: ancient | No such field | Add `ancient: true`. Sign, invented and scripts come from `family` and the notation codes |
| Ready up to A1, A2, B1 | Yes: unit milestones | As drawn |
| Script: one I read, new to me | Yes | Latin letters count as read by everyone (#926) |
| Search by other names and Latin spellings | Mostly: `NameSearch`, `aliases`, ARB names | Add the missing aliases |
| Verification flags, "needs app X", private languages in the finder | In today's picker, not drawn | Keep them on the row |
| Last studied first | Yes: `progress.parameters.lastStudied` | As drawn |
| Speaker on headings and tiles | Yes: phone voices | Needs a voice check for app language tags; hidden without one |
| Phone's language first, crossed out if missing | Yes: platform locales | As drawn |
| Setup in the chosen language before anything is saved | Yes, with a locale held in `AppState`, not stored | As drawn |
| Draft resumes at its step | Yes: `setup_draft` | As drawn |
| No internet, stopped, no space | Yes: `offline`, `badFile`, `storage` | Offline after some files reads as "stopped" |
| "Starts by itself when you are back online" | No connectivity plugin; no new dependency | A timer retries while the screen is open, and on return to the app. Elsewhere, on next open |
| Only the explaining language kept | Yes: needs removal by path | See Downloads |
| Undo for 10 s or until the next tap | The toast has no action and ignores taps | Add an action to `AppToast` |
| Check found a lower level | The check returns a place on the path, not one of four words | Nothing passed: Not yet. Below A1: A little. A1 passed: I get by. All written passed: Well |
| "Keep mine", lessons follow | Credit only comes from the check | It keeps the word on the page; lessons stay where the check put them |
| Check starts from your level | Partly: `declarationOptionsFor` offers Advanced from A2, Expert from B1, no check below A1 | Highest practised level preselects Amateur, Advanced or (a known language at Well) Expert, capped to what is offered. All "New": today's question is asked |
| Two knobs that push each other on one track | No built-in control (`RangeSlider` draws both thumbs on the track line) | Custom widget with drag, tap, arrow keys and two semantics nodes |
| Stop names inside the track | Only checked in English, Hindi and Bengali. Five labels in Tamil or Telugu at 1.4x on 360 dp may not fit | Scale that one row down to fit; never wrap |
| Names in the lessons' script | Yes: the app ships en, hi and bn, so `lookupAppLocalizations` gives the name | As drawn; a private language shows its own name |
| Own name per script (script question, names) | `assets/languages.yaml` has one own name per language; Kashmiri, Konkani, Manipuri, Santali, Sindhi, Magahi, Chinese, Toki Pona, Ashokan Prakrit and Punjabi lack one per script | Add `own_names` where a source gives it; else show the script's name |
| English not read, unit missing in Hindi | The mockup draws "Coming" | Show English, marked: the owner's words, and what a whole course does |
| The rest of today's skills sheet: placed words, culture, pictures, update check, sound and font checks | Not drawn | Keep them behind the details row; the checks run when a slider turns practice on |
| "Where else to learn" (#832) | Only in the old picker's sheet | Move it to the language page, under details |
| Script test (#554) | Only in the old picker | Delete: Read at "Know it" leaves the script lessons out |
| "Its decks leave the phone" on Stop | At the next open (#907) | As today |
| New profile runs setup | Profiles are switched off | Leave the page; do it with #204 |

## 4. Slices

Six pull requests, in order. Each leaves a working app; release after the last.
Every new string goes in `app_en`, `app_hi`, `app_bn`, `app_gu`, `app_ta` and
`app_te`: Hindi and Bengali drafts are in the mockup's `COPY` object; write the
rest by the [Translation-Style](Translation-Guide.md) sheets and
[Translation-Terms](Translation-Terms.md), and add "explained in" and the four
levels to the terms. Onboarding uses `LanguageSkillsSheet` (draft, `onSet`),
`LanguagePickList`, `LanguageRow` and `LanguageSection` until slice 6: keep
them working.

### Slice 1: the rule and the fallback (nothing is deleted)

| Area | Files |
|---|---|
| Core | new `languages/explaining.dart`; `data/course_path.dart` (course with a fallback, borrowed ids); `decks/deck_index.dart`; `decks/language_catalog.dart` (options, B1 units from two languages) |
| State | new `app/course_explaining.dart`, `app/language_migration.dart`; `settings.dart`, `app_state.dart`, `deck_catalog.dart`, `language_unit_job.dart`, `backups.dart`, `deck_downloads.dart` (today's languages plus `use` and English) |
| Callers that filter by `native.code` | `item_search`, `culture`, `culture_list`, `situations`, `unlocks`, `recommendation_questions`, `topics`, `language_offer`, `achievements_holder`, `card_sets`, `placement_run_setup`, `progress_mastery`, `words_page`, `unit_search`, `unit_labels`, `topic_page` |
| Screens | `ui/widgets/deck_tile.dart`, `decks_page.dart`, `path_model.dart`, `path_view.dart`, `course_card.dart`, `unit_page.dart`, `deck_detail_page.dart` |
| Docs | new `wiki/ADR-0064-*.md`, `ADR-Index.md`, status line on ADR-0036, `Deck-Format.md` |

Behaviour: the rule, options, fallback, mark and migration model 1 above. One
method answers "this course's decks"; no caller filters by language itself.
"Learn X from" stays until slices 3 and 4; choosing there sets the own choice
and `use`.

Keys: `explainedInBorrowed`, `explainedInBorrowedLabel`. Reword
`nativeChoiceBody` in all six files: it says a missing part is left out.

Tests: own choice, usual, best read, a little, English; never a course in
itself; a unit missing in Bengali teaches the English deck, marked; a planned
unit stays coming; progress and placement carry over; a chosen language not on
the phone does not crash; a learner from today sees the same decks after
migrating, twice is the same, an old backup migrates. Rewrite the "Coming"
groups in `deck_format_cards_test` and `languages_and_scripts_bar_test`; check
`language_directory_test`, `deck_search_test`, `catalog_snapshot_test` and
`backup_and_restore_test`.

CHANGELOG, Changed: `- **Missing units are now shown in English.** A course
explained in Hindi or Bengali includes the units written only in English, each
marked, instead of leaving them out.`

### Slice 2: download only what is used

Files: `deck_downloads.dart`, `core/decks/deck_index.dart`,
`app/course_explaining.dart`, `app_state.dart`, `app/course_download.dart`,
`features/downloads/*`, `features/review/review_languages_page.dart`,
`features/placement/find_level_entry.dart`, `app.dart`,
`features/drill/drill_page.dart` (holds the swap), the skills sheet (waiting
line and Keep).

Behaviour: section "Downloads" above. A newly wanted language must unmark a
finished download (`resume` skips those) and must not read as "update waiting".

Keys: `explainWaiting`, `explainKeep`.

Tests: the old language stays until the new one has arrived, then goes;
offline keeps it; a reviewed course keeps its layers; a culture deck written
only in English and an added hidden deck survive; nothing is deleted without
`use` or an index, or during a lesson. Update `deck_downloads_test`,
`min_app_test`, `hidden_decks_test`, `onboarding_test` (sizes).

CHANGELOG, Changed: `- **Smaller downloads.** Each course downloads only the
language that explains it, plus English for anything not yet written in it.`

### Slice 3: the levels and the language page

Its Skip stop, its single knob for level and practice, and the string keys that
went with them were replaced on 2026-12-27 ("Skill sliders, levels and
switches", above).

Files: new `core/languages/language_levels.dart`,
`core/languages/language_skills.dart`, `settings.dart`,
`app/language_skills.dart`, `language_migration.dart`,
`language_skills_sheet.dart` (its content becomes the language page),
new explaining sheet, `skill_widgets.dart`, `language_views.dart`,
`add_language_page.dart` (script question), `skipped_script_section.dart`,
`decks_page.dart`, `course_card.dart`, `find_level_flow.dart`,
`ui/widgets/snack.dart`, `assets/languages.yaml` (`own_names`),
`core/data/spoken_languages.dart`.

Behaviour: the mockup's language page and sliders, names in both scripts, the
script question, "Explained in" with its reasons and sheet (on Decks, two read
languages are both on the card, else a button opens the sheet), Move or Keep,
Undo, the check's lower result. English is no longer locked: `skillsOf('en')`,
`applySkills` and `ensureEnglishKnown` read levels, and `ensureEnglishKnown`
runs only as migration. `applySkills` also writes levels by the migration's
table, so today's onboarding stays right until slice 6. Latin letters stay
known.

Keys:

| Group | Keys |
|---|---|
| Explaining | `explainedIn`, `explainYourChoice`, `explainNotMade`, `explainLittle`, `explainNoEnglish`, `explainNotSaid`, `explainSelf`, `explainSheetTitle`, `explainNoLoss`, `explainSameAll`, `explainEvery`, `explainAllUnits`, `explainSomeUnits`, `explainCardUnits`, `explainNotMadeYet`, `explainCourseItself`, `explainOnPhone`, `explainToDownload`, `explainFollow`, `explainOwnStay`, `explainUnsupported`, `toastExplained`, `toastStays` |
| Levels | `levelNotYet`, `levelLittle`, `levelGetBy`, `levelWell`, `levelSkip`, `levelNew`, `levelKnowIt`, `levelOffHint`, `skillsRow`, `skillsSheetTitle`, `skillsHeading`, `skillsNeedOne`, `skillsNone`, `scriptAsk`, `scriptBoth`, `scriptLater`, `skillUnderstand`, `skillSpeak`, `skillRead`, `skillWrite`, `skillSign`, `skillUnderstandSpoken`, `skillSpeakIt`, `skillSignIt`, `skillReadIt`, `skillWriteIt`, `skillReadScript`, `skillWriteScript`, `levelHow`, `levelLinked`, `levelReadHint`, `levelAskRead`, `levelReadLittle`, `levelReadNot`, `levelTapToSay`, `notSaved` |
| Course page | `startsWithScript`, `checkSub`, `clashBody`, `clashUse`, `clashKeep`, `moreDetails`, `stopBody`, `stoppedToast`, `stoppedKept`, `forgetRow`, `forgotToast`, `learnNamed` |
| Move dialog | `moveTitle`, `moveBodyLevel`, `moveBodyRemoved`, `moveChanges`, `moveStays`, `moveTo` |

Reuse `commonUndo` and existing strings where they say the same. Counts are ICU
plurals.

Tests: each slider stop saves its level and practice; levels raise and lower
each other; the last practised skill stays; the script question practises only
the chosen script; Know becomes "Well"; English "Not yet" stays after a
relaunch; each row gives its reason; Move names the courses that change; Undo
restores; stop and learn again restores practice; the check's lower result
offers both. Every test that drives the skills sheet: `languages_page_test`,
`settings_test`, `languages_notations_test`, `min_app_test`,
`languages_menu_test`, `path_skipped_script_test`, `find_level_no_switch_test`,
`sitelen_pona_font_flow_test`, `haptics_test`, `language_selection_test`,
`languages_and_scripts_bar_test`, `english_latin_default_test`,
`language_skills_profiles_test`, `onboarding_test`, and the accessibility and
tooltip tests at 1.4x.

CHANGELOG, Changed: `- **Say how well you know each language.** One slider per
skill sets your level and what lessons practise, and each course says what
explains it.`

### Slice 4: the Languages page

Files: `languages_page.dart`, new known-languages page, `languages_menu.dart`,
`features/downloads/deck_update_controls.dart`, `ui/widgets/language_bar.dart`,
`settings_page.dart`, `appearance_page.dart`, `app/routes.dart`,
`today_page.dart`, `native_choice.dart` (deleted), `settings.dart`.

Behaviour: the mockup's page. App language and usual language sheets; Languages
I know; Learning (a card per course with tiles for Explained in, Minutes a day
and Skills, each opening its sheet; minutes reuse `daily_minutes.dart` and its
`minutes*` strings; download status, last
studied first, five then "Show all", skill chips above five); the Switch or
Keep and Move or Keep cards; the Deck updates row (Check for deck updates,
Check automatically, Your decks); offline lines. The redo row waits for slice
6. Pills, legend and filter row go.

Keys:

| Group | Keys |
|---|---|
| Page | `explainTitle`, `explainTitleSub`, `knownTitle`, `knownAdd`, `knownAddSub`, `learningCount`, `learningRecent`, `learningShowAll`, `learningShowFewer`, `learningNone`, `deckUpdatesRow`, `explainPhoneLanguage` |
| Cards and lines | `cardAppMoved`, `cardAppMove`, `cardUpdate`, `cardSwitch`, `cardKeep`, `offlineNote`, `downloadingNamed`, `downloadStillIn`, `coursePartHere`, `courseNotHere`, `toastUsual`, `toastApp`, `toastAppAndLessons` |

Tests: a card never moves lessons by itself; changing the app language moves
nothing. Update `languages_page_test`, `languages_menu_test` (opens
`NativeChoicePage`), `languages_and_scripts_bar_test`, `settings_test` (the App
language dropdown on Look and language), `language_bar_dot_test`,
`fact_languages_settings_test`, `button_tooltips_test`, accessibility tests.

CHANGELOG, Changed: `- **All your languages in one place.** The Languages page
sets the app's language, what explains each lesson and the languages you know,
and no change loses progress.`

### Slice 5: finding a language

Files: `assets/languages.yaml` (`region`, `ancient`, aliases),
`core/data/spoken_languages.dart`, new `core/languages/language_finder.dart`,
`add_language_page.dart`, `language_pick_list.dart`,
`tools/test_languages_list.py`.

Behaviour: the mockup's finder. Active filters are removable chips and reset on
leaving. Search ignores filters. "A language I read" is on by default and what
it hides is counted. Languages without a course are listed with "Coming soon",
not folded.

Keys: `finderFilters`, `finderClear`, `finderCount`, `finderShow`, `finderNone`,
`finderWithout`, `finderNoName`, `finderTryOther`, `finderHidden`,
`finderShowHidden`, `filterExplained`, `filterReady`, `filterScript`,
`filterRegion`, `filterKind`, `filterOrder`, `filterOnPhone`, `filterAny`,
`filterMine`, `filterScriptRead`, `filterScriptNew`, `filterNear`,
`filterPractised`, `filterCan`, `regionSouthAsia`, `regionEastAsia`,
`regionWestAsiaAfrica`, `regionEurope`, `regionAmericas`, `regionNone`,
`kindSpoken`, `kindSign`, `kindAncient`, `kindInvented`, `kindScripts`,
`orderPopular`, `orderAz`, `orderNear`, `readyFirstWords`, `readyA1`,
`readyA2`, `readyB1`.

Tests: each filter and order; search by English, Hindi, Bengali and own-script
names, "Urdu" and "tamizh"; hidden count and Show them; every entry's `region`
is a known value. Update `language_selection_test` (folded Coming soon),
`interface_translations_test` (`LanguagePickList` keys), `languages_page_test`,
`private_slice4_test`, `button_tooltips_test`, accessibility tests.

CHANGELOG, Added: `- **Find a language more easily.** Adding one now has filters
for level, script, region and kind, and search knows more spellings.`

### Slice 6: setup and redo

Files: `features/onboarding/` (flow, five steps, first-download screen, gallery
entries), `app.dart` (routing, held locale), `settings.dart`,
`stored_settings.dart`, `app_state.dart` (voice for headings, held locale),
`languages_page.dart` (redo row), the language page ("Where else to learn"),
the deletions of section 1, `test/support/picker.dart`,
`test/shard_weights.json`, `docs/mockups/README.md` and removal of the two
mockup files ("Remove when built").

Behaviour: the mockup's steps and the table of holds in its notes. Steps 3 and
4 reuse the sliders, names, script question and finder.

- Home shows setup while `learningChosen` is false, filled from what is saved
  and resuming the draft. An empty Learning list is not that: it is a state of
  the Languages page.
- Nothing but the draft and the held locale is stored before Start, so routing
  cannot switch halfway ("written on Next" means into the draft).
- Welcome, tour and sound check follow step 1; the sound check's result and
  the placement offers are saved as today. Find my level follows Start.
- Redo skips welcome, tour and sound check, fills the answers, offers the last
  step, marks New, Changed ("Was: X") and Put back, writes nothing before Save,
  and × asks only after an edit. Only a newly added course is offered Find my
  level.
- First launch without the course list keeps answers and offers Try again.

Keys:

| Group | Keys |
|---|---|
| Redo row | `restartSetup`, `restartSetupSub` |
| Steps | `setupStep`, `setupAppLanguage`, `setupNoApp`, `setupExplain`, `setupExplainSub`, `setupYes`, `setupOther`, `setupSomeCourses`, `setupAllCourses`, `setupPartCourses`, `setupNoCourses`, `setupPickRead`, `setupReadNone`, `setupNoneRead`, `setupWhichExplains`, `setupNeedRead`, `setupNeedYes`, `setupNeedAnswer`, `setupKnown`, `setupKnownSub`, `setupStartAt`, `setupNeedLevel`, `setupOthers`, `setupAnother`, `setupLearn`, `setupNeedLearn`, `setupAskOne`, `setupAskMany`, `setupAskNone`, `setupCheck`, `setupCheckSub`, `setupSize`, `setupAlsoLater`, `setupStart`, `setupStartNamed`, `setupListen` |
| Redo | `setupSafe`, `setupStraight`, `setupWas`, `setupChanged`, `setupNew`, `setupStopped`, `setupPutBack`, `setupSave`, `setupSaved`, `setupNothingChanged`, `discardTitle`, `discardBody`, `discard`, `keepEditing` |
| First download | `listGetting`, `listFailed`, `listFailedSub`, `firstGetting`, `firstGettingSub`, `firstReady`, `firstReadySub`, `firstSize`, `firstWaiting`, `firstOffline`, `firstOfflineSub`, `firstStopped`, `firstStoppedSub`, `firstNoSpace`, `firstNoSpaceSub`, `firstChange` |

Tests: seven taps to Start with the app in Hindi, eight in Tamil; Next is held
as listed and the open question survives Back; a killed app resumes its step;
an existing learner sees no setup; redo saves nothing until Save and discards
cleanly; each download failure keeps the answers. Port what the picker tests
still protect: `onboarding_test`, `support/picker.dart` (many files import it;
keep `pickerSpokenList`), `deck_downloads_test`, `languages_and_scripts_*`,
`language_resources_test`, `accessibility_launch_and_reviewing_test`,
`interface_translations_test`.

CHANGELOG, Changed: `- **A clearer setup.** First launch asks five short
questions about your languages, and you can go through them again from
Languages without losing progress.`

Release after slice 6: run the Release workflow from main with 0.17.0 (owner,
2026-12-25: "Complete everything and release"). No agent creates a tag by hand.

## 5. Traps

| Trap | Watch for |
|---|---|
| `tools/check_arb.py` | Placeholders and cases must match. In hi, bn, gu a plural writing 1 needs `=0`. A missing key is only printed, and shows English: check all six files by hand |
| `tools/check_ui_strings.py` | No literal user-visible strings |
| `dart format`, analyze | No SDK locally: take the `format-patch` artifact. See AGENTS.md compile traps |
| Heavy placement suites | Any change under `lib/app/placement*` or `lib/features/placement/`, or to `test/shard_weights.json`, runs them: longer CI |
| `test/shard_weights.json` | A deleted or renamed test file left in it fails the tools' tests |
| `core_no_flutter_test` | The rule, levels and finder stay pure Dart |
| Accessibility, tooltips, haptics | New screens need contrast, 48 px targets, tooltips on icon buttons, 1.4x, light and dark |
| Goldens | `language_summary_golden_test`: work out borrowed decks at run time, do not change the summary. `asks_pinned.txt` must not move |
| `changesFor` | Removes only a replaced file of the same role, and a layer's role holds its language: old layers need their own removal |
| Launch order | Migrate before `removeUnneededDecks`, `resume` and `checkForUpdates`; `ensureEnglishKnown` must not undo an answer |
| Lazy catalog (ADR-0062) | Only languages on the phone have summaries; use the index for the rest, and the bundled catalog where nothing downloads (web, tests) |
| `AppState.test` | Sets English spoken and learning chosen: the migration must leave it as today's tests expect |
| Gallery and README GIFs | `tools/readme_gifs` and gallery entries must still compile after the deletions |
| `decks/` on main | Frozen. No deck format change is needed |
| Layer-only cards | A card only the English layer adds leaves reviews when that layer is removed; its log stays |

Tests run only in CI (about 35 minutes). One red loop: rerun only the failing
files with **Tests only**.
