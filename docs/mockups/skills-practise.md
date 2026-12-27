# Skills: how well you know it, and whether you practise it

Companion to `skills-practise.html`. Awaiting approval. No app code is changed.

Owner, 2026-12-27: "Spanish says i read and write it. But i read and write latin script. Not spanish!"

Then, on the suggestions: "Yes, mock it up. I don't want to separate read and write from alphabet here. Just the wording in the card should make that clear. And no single level with optional skill bifurcation. A learner rarely will have equal skill in each, especially if they have been using duolingo to learn, for example. The other suggestions are worth looking into".

Swipe, or tap a tab, to go between Present, A and B. The list under the tabs picks the screen: the Spanish skills page (the screenshot), Bengali, Hindustani (two scripts), the skills sheet, the course cards, and setup's "What languages do you know?". A dashed outline marks what is new or changed, and a struck-through "Skip · Not learning" marks what goes. The knobs and switches work. Under the gear: theme, text 1x or 1.4x, card wording 1 or 2, the switch's word, a second learner ("From another app", with four different levels), the switches in Settings (as installed, where Spoken words are off; all on; all off), the one-time update note, the app's language, and the colours (those of the screenshot, or Forest).

## Why Spanish says you read and write it

Read and Write are kept per script, and a rule of 2026-10-31 sets them to "Know it" for the Latin script, for everyone who knows English. The sliders do not show a script for a language with one, so "Read it: you know it" reads as Spanish. A new course also starts them at "Know it", and so does a course in a script another of your languages reads. From reading the code, these sliders do not choose the drills a lesson runs: the switches in Settings do.

## What A and B share

- **Level and practise are apart.** The scale says how well you know a skill: New, A little, I get by, Know it. A switch beside each skill says whether lessons practise it. "Skip", the "Not learning" pills and the key under the cards go; a line above the cards replaces them.
- **Know it turns the switch off.** Moving down from Know it turns on again only a switch that Know it turned off; one set by hand stays as it was. The switch can be changed by hand at any time, including on at Know it.
- **At least one skill stays on**, as today. Putting the last one at Know it moves the knob and leaves its switch on, and a message says why. In A and B the message is the app's toast, under the app bar, so it is seen wherever the page is scrolled. Present keeps today's line under the sliders, which can be off screen.
- **A switch that is off in Settings says so.** See "What a switch does".
- **The pair rule stays:** Speak is never further along than Understand, nor Write than Read. So moving one knob can move its partner, and that can switch the partner.
- **Four level controls, no overall level.** Colours, icons, drag handles and the two-knob track are the app's.
- **Languages you only know** keep their four stops (Not yet to Well) and have no switches: nothing practises them.
- **"You already speak it, so lessons start with the script."** is the app's line under the sliders, shown when Speak is "I get by" or better and Read is below it (in B, the letters' Read). Present shows it where the app does ("From another app", Bengali). A and B leave it out for a script already read through another language, such as Latin for Spanish, since no letter decks come then. A also needs Read or Write switched on.

## Options

### A: Read and Write mean the language (recommended)

One Read and one Write control, letters and words together. The row names the language ("Read Spanish"; with two scripts, "Read Hindustani in Devanagari") and a line on the card says the letters are included. Knowing Latin letters no longer sets them: Spanish starts at New like any skill. On the course card the four level pills stay; a skill not practised is a dashed pill with no fill, and a skill at New with its switch off has no pill.

- **Wording 1 (recommended):** "Latin letters and Spanish words, together.", rows "Read Spanish" and "Write Spanish". The language is in the row itself, which is also what a screen reader says on the knob.
- **Wording 2:** a heading "Spanish, read and written" with "Latin letters included.", rows "Read it" and "Write it". Shorter rows, but "Read it" alone is what confused.

**Main downside:** one knob cannot say "I know the letters but few words", which is common for someone who learnt another script in another app. They set the level for the language, and which letter decks they get is the app's decision (see "Letter decks").

### B: Read and Write mean the letters

The scale under Read and Write is about the script, and says so ("Latin letters. You know them, from English."). Practising reading and writing the language is two switches under it, on. On the course card, Read and Write are plain pills (practised or not, no level) and each script has a letters pill with a level.

**Main downsides:**

- No level is left for reading or writing the language itself, which goes against "a learner rarely will have equal skill in each". Someone who reads Spanish well can only switch reading off. "Fit my level" still reports "Read", about the language, which the card then has no place for.
- Almost no Latin-script course has letter decks (on decks-live, only Hungarian and Old English do), so B's letter sliders change nothing for Spanish, French, Italian, Portuguese and most others. Below "Know it" the card says "Spanish has no letter lessons".
- For a language you only know, nothing says you read it, and "Only a language you read can explain lessons" needs that. Going by the letters is wrong: anyone who reads English would "read" French. Keeping today's sliders there instead would make Read mean two things on two screens.
- Two kinds of pill on one card, and Hindustani gets eight pills.

## What a switch does

| Switch | Off removes, for that language only | Today |
|---|---|---|
| Understand | heard words | the same setting as Settings, Activities, per language |
| Speak | spoken words | the same setting as Settings, Activities, per language |
| Read | seen words and passages, and in A reading the letters | no per-language control |
| Write | written words, and in A writing the letters | no per-language control |

- The switches in Settings for all languages still apply: both must be on. Where one is off, the card says so under the skill, with "Turn on", which turns it on for every language. Spoken words start off, so a new learner sees this under Speak. Turning on Spoken words asks for the microphone, as Settings does; the mockup only says that it would.
- A card switch whose skill is off in Settings is greyed and cannot be tapped. Read's stays live: Settings stops only passages there, and the switch still stops seen words.
- The course cards' pills do not show what is off in Settings (today's do not either).
- With two scripts, the language's reading drills stop when Read is off in every script. With one on, they use that script. Writing is the same.
- Grammar, matching pairs, choosing answers and sound contrasts stay, so a lesson always has questions.
- Settings says "Seen words ... are always asked" and "Seen words always on". Both lines must change.
- "Fit my level" checks only what is practised, as it says today.

## Letter decks (A)

Today "Read: Know it" is also what keeps letter decks out of lessons, for example the Devanagari letters for a Hindustani reader starting Marathi. In A, Read starts at New, so the app must decide this itself: **letter decks are skipped for a script you already read through another language (English for Latin)**, worked out as it is today, with no control and no question. Where Read and Write are both off, there are no letter decks, as today.

Not drawn: the card line for that case. A suggestion: "You know Devanagari from Hindustani. Read and Write are about Marathi."

## Stored "Know it" values

Level and practise are already stored apart (a level 0 to 3 per skill, and Learn, Know or Leave per skill), so levels and skills are stored as now. One list is new: the skills Know it switched off, so that only those come back when the knob moves down.

"Know it" with the switch on is not possible today, and the limit is enforced in several places, all to lift:

- `lib/core/languages/language_levels.dart`: `LanguageStanding.read` caps a practised skill at "I get by"; `atStop` and `withLevel` drop practice at "Well"; `learning` practises only skills below "Well"; `practising` caps at "I get by".
- `lib/app/language_skills.dart`: `_keepLevels` caps a Learn skill at "I get by"; `learnLanguage` leaves out a stopped skill that is at "Well".

The app cannot tell whether a learner chose "Know it" or the app filled it in. And lessons have practised Read and Write whatever the card said. Proposed, once, at the update:

| Stored | Becomes | Why |
|---|---|---|
| Read or Write "Know it" that the app could have set (Latin, or a script another of your languages reads), in a course being learned, not verified by Fit my level | New, switch on | it matches today's lessons, so no reading drill disappears |
| Any other "Know it", and Fit my level's verified ones | Know it, switch off | the learner said it, or showed it, and the card said "Not learning" |
| "Skip" | its level if one is kept, else New; switch off | the card said "Not learning" |
| New, A little, I get by | the same, switch on | |
| Understand or Speak already off in Settings for that language | switch off | it is the same setting |
| Languages only known, and English | unchanged | they decide what can explain lessons |

Where a language's Read and Write were reset, its page shows the note once (gear, "Update note"): what changed, and that the knobs can be moved. It is not shown to anyone else, so the gear's control is greyed for "From another app". A learner who did choose "Know it" for Latin reading sets it again.

**The other way:** keep "Know it" with the switch on and change nothing. Nobody's choice is lost, but Spanish would still say you read and write it, which is the complaint.

Rows two and three take away drills some people get today (the card already told them it would). The owner may prefer every switch to start on; that is an open question.

B needs no migration of levels: the Latin "Know it" then means letters, which is true. Every Read and Write switch starts on.

## The same control elsewhere

- **Skills sheet** (from a course card, and setup's last step): the same cards and line.
- **Course cards** (Languages, and setup's last step): pills as described under A and B.
- **Setup, "What languages do you know?":** A changes the row names and adds the letters line; levels still start at Not yet. B shows the letters scale there too, with the problem listed above.
- **A new course:** Latin letters and scripts you know no longer set Read and Write to Know it (A). They only keep the letter decks out.
- **The list of languages you know** ("Understand, Speak, Read, Write: Well"): no change.

## Height of the skills block

Logical px at 384 wide, English, from the intro line to the end of the cards. Flutter will differ by a few px.

As installed (Spoken words off in Settings, so A and B carry that line under Speak):

| Screen | 1x now / A / B | 1.4x now / A / B |
|---|---|---|
| Spanish | 430 / 615 / 721 | 444 / 735 / 823 |
| Bengali | 430 / 615 / 721 | 444 / 735 / 846 |
| Hindustani | 628 / 883 / 1095 | 671 / 1051 / 1314 |

With every switch in Settings on:

| Screen | 1x now / A / B | 1.4x now / A / B |
|---|---|---|
| Spanish | 430 / 568 / 674 | 444 / 666 / 754 |
| Bengali | 430 / 568 / 674 | 444 / 666 / 776 |
| Hindustani | 628 / 836 / 1048 | 671 / 982 / 1244 |

**Both cost height:** in A, about 185 px more for Spanish at 1x as installed (140 px with Spoken words on), mostly the switches and the lines on the cards. "Fit my level", which is on screen in the screenshot, is then below the fold.

## New strings (drafts)

English: "Practise" (or "In lessons"); "Set how well you know each skill. Switch off what you don't want to practise."; "Lessons need at least one skill, so this one stays on."; "{script} letters and {language} words, together."; "Read {language}", "Write {language}", "Read {language} in {script}", "Write {language} in {script}"; "Heard words are off in Settings." (and the same for Spoken words, Passages and Written words), "Turn on", and what is said once it is on; the update note. B's strings ("{language} has no letter lessons." among them) and wording 2 are in the page.

The Hindi and Bengali versions in the page are drafts by the mockup builder and need a reader's check.

## Open questions

1. A or B, which wording, and "Practise" or "In lessons" on the switch?
2. Is the migration table right, or should every switch start on?
3. Should a learner be able to ask for the letter decks of a script the app thinks they read?
4. With Read off, grammar, matching pairs and choosing answers still show Spanish text; with Understand off, sound contrasts are still heard. Is that all right, or should the switches drop those too?
5. Keep the pair rule (Speak not above Understand, Write not above Read)?
6. Should Settings, Activities gain the per-language Read and Write switches too?
7. Where a skill is off in Settings, should the card turn it on for every language ("Turn on", as drawn), or only send the learner to Settings? And does such a skill count as the one that stays on? As drawn, it does.

## Assumptions

- Present follows the screenshot of 2026-12-27 and the code at release 0.18.0. The colours are the app's scheme from a wallpaper seed (#6E7F00, pure black) matched to the screenshot. The level colours are the app's own.
- The screenshot draws the language page's title at about 14 px, while the theme at 0.18.0 says 22 px. The page follows the screenshot; the reason was not found.
- The names, levels and minutes on the screens are examples. "Fit my level"'s line is the screenshot's.
- Which courses have letter decks is as on decks-live on 2026-12-27. The switches in Settings start as the app installs them; the owner's own were not known.

## Self-checks

Checked in Chromium with Playwright:

- Every design, screen, text size, app language, wording, switch word, learner, note and Settings setting (5184 renders), at phone widths 384 and 360: nothing outside the phone or its card, no sideways overflow, no clipped stop name, no word broken across lines, no knob over a label, switch or line.
- No console errors and no network requests.
- Taps, a drag and arrow keys on the knobs, and the switches: Know it switches off; moving down switches on only what Know it switched off; the last switch stays on and the message is on screen at 1x and 1.4x; "Turn on" clears the line.
- With touch at 390 wide, an upward swipe that starts on a slider scrolls the page and leaves the knobs where they were.

Not checked: the Flutter app, a real device, a screen reader. Fonts are the machine's Roboto and Noto, not embedded.

Contrast (WCAG ratios, computed from the page's colours):

| Pair | Needs | Screenshot's dark | Screenshot's light | Forest dark | Forest light |
|---|---|---|---|---|---|
| Skill names and titles | 4.5 | 13.29 | 15.54 | 13.28 | 15.50 |
| Intro line, card line, switch word | 4.5 | 10.04 | 8.45 | 10.08 | 8.45 |
| Stop name under a knob | 4.5 | 7.19 | 7.95 | 7.19 | 7.95 |
| Other stop names (colour at 30%) | 4.5 | 6.31 | 13.43 | 6.32 | 13.41 |
| "Not yet" stop | 4.5 | 7.22 | 6.42 | 7.25 | 6.46 |
| Level and letters pills | 4.5 | 7.19 | 7.95 | 7.19 | 7.95 |
| B's "practised" pill, the update note | 4.5 | 7.22 | 7.22 | 7.25 | 7.25 |
| Dashed "not practised" pill, text | 4.5 | 16.26 | 16.35 | 14.33 | 16.33 |
| Dashed pill border | 3 | 6.64 | 4.27 | 5.84 | 4.28 |
| "At least one skill" message, today's (Present) | 4.5 | 10.11 | 5.85 | 10.09 | 5.85 |
| Toast text (A and B's messages) | 4.5 | 10.17 | 11.58 | 10.17 | 11.55 |
| "Turn on" | 4.5 | 10.13 | 5.82 | 10.05 | 5.85 |
| Switch on: track against card | 3 | 10.13 | 5.82 | 10.05 | 5.85 |
| Switch on: thumb on track | 3 | 7.75 | 6.42 | 7.68 | 6.46 |
| Switch off: thumb on track | 3 | 3.91 | 3.47 | 3.89 | 3.48 |
| Switch off: outline against card | 3 | 5.43 | 4.06 | 5.40 | 4.06 |
| Knob fill against card | 3 | 7.18 | **1.15** | 7.17 | **1.15** |

The one failure is today's: in light, the yellow "New" knob barely stands out from the card. Its shadow and dark icon help. It is not changed here. A greyed (disabled) switch is left out of the table; the line under it says the same in text.
