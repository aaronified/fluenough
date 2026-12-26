# Two-tone cards: the skill card, teaching and evaluation

Companion to `two-tone-cards.html`. Owner, 2026-12-26: "Update the \"tap a skill to practice\" card and teaching / evaluation cards based on the new two tone look." and then "Mockup first". No app code is changed. The two-tone look is the header card of `wiki/Design-Language.md` section 1 (`lib/ui/widgets/header_card.dart`).

Screens (the list under the tabs): Today's skill card; a new word; a rule; recognition question; recognition answer with ratings; multiple choice; multiple choice answered; typed answer with the keyboard open. Swipe, or tap a tab, to go between Present, A and B. A dashed outline marks what is new or changed (Mark changes); a struck-through "Rule" marks the line A drops.

## Options

### A: header band (recommended)

The card gets the header card's band: 48 px badge, the label, the deck name under it. It replaces the pill row above the card. The answer stays in the body with today's divider. It uses no new string.

**Main downside:** the band costs height where the pill row was short. On recognition the card ends 12 px lower than today at 1x and 23 px lower at 1.4x, so a long answer shows about one line less before it scrolls. The skill card grows by 14 to 15 px, and its sentence wraps to two lines even at 1x, with "that" alone on the second. Teaching, rule and typed cards end level or higher than today, because the pill row goes (and, on a rule, the second "Rule" line).

What A changes:

- **Card:** `surfaceContainerLow`, 1 px `outlineVariant`, radius 24, as every header card. Today it is `surfaceContainerHigh` with radius 40.
- **Band:** `secondaryContainer`, everything on it `onSecondaryContainer`, padding 14 and 12, at least 64 high, 12 between its parts. Title `titleMedium`, deck `bodySmall`.
- **Label:** "New word" (or "New phrase" and so on), "Rule", or the skill's name. A rule card's own "Rule" line is dropped.
- **Form rows on a rule card:** `surface` fill. Today's `surfaceContainerLow` would disappear into the new body.
- **What gives way, the slim band** (28 px badge, "Write · Home and neighbourhood" with the app's own `·` join, at least 40 high): with the keyboard open, and on a card with answer choices under it when text is large (the card's own tight threshold, `snug`, over 1.25x). Both the question and the answered state use it, so the band does not jump.
- **Today's skill card:** band with a badge, the sentence as its title and the info button at the end; the tiles in the body on `surface`, radius 16, padding 10 and 8, at least 60 high, 8 apart. Still three to a row, with the skill-colour icon, number, pace arrow and name, at today's text sizes, and the dimmed, no-voice and Script tiles as today.
- **The tiles' edges nearly vanish:** a tile against its card is 1.05:1 light and 1.08:1 dark, against 1.29:1 and 2.08:1 today. The other header cards' tiles are the same.

Without the badge the skill card's sentence would stay on one line at 1x; say if that is better.

### B: prompt and answer (teaching and evaluation only)

The two tones split the card: the question, word, reading, IPA and speaker on the band tone; meaning, notes, examples and the rule's explanation in the body. A question not yet answered is all band, with no empty body. The pill row stays. Today's skill card is the same as in A.

**Main downside:** it does not look like the other header cards (no badge, no title), and before the answer it is one solid tinted block, so there are not two tones to see. A new word or rule ends 24 px lower than today at 1x (12 px at 1.4x), and the large word has less contrast on the tint (7.25:1, against 13 to 16:1 in the body).

## Height, measured in the page at 390 x 844

Distance in logical px from the top of the scrolling content to the bottom of the card (Hindi examples; skill card: the card's own height). Flutter will differ by a few px.

| Screen | 1x now / A / B | 1.4x now / A / B |
|---|---|---|
| Today's skill card | 234 / 248 / 248 | 277 / 292 / 292 |
| New word | 681 / 680 / 705 | 902 / 900 / 914 |
| Rule | 738 / 725 / 762 | 1133 / 1099 / 1145 |
| Recognition question | 402 / 414 / 394 | 434 / 457 / 426 |
| Recognition answer | 744 / 756 / 736 | 931 / 954 / 919 |
| Multiple choice | 434 / 446 / 426 | 470 / 452 / 462 (A slim) |
| Multiple choice answered | 700 / 712 / 724 | 846 / 828 / 862 (A slim) |
| Typed, keyboard open | 194 / 192 / 194 (A slim) | 232 / 213 / 232 (A slim) |

With the keyboard open, the field, "Don’t know" and "Check" are all in view in all three, at 1x and 1.4x. At 1.4x with the Hindi example (a two-letter word, drawn at 96 px before scaling) the bottom of the fourth choice is below the fold today (by 34 px), and still is in A (16 px) and B (26 px); the screen scrolls and shows the cue. With the Bengali example all four are in view.

"Multiple choice: answered" is answered wrong, so it opens scrolled to the two marked choices, as the app does (`DrillFrame`, #2455); scroll up for the band. Today opens at the top, so at 1.4x the skill card is partly below the navigation bar, in all three; scroll the phone to see the rest.

## Assumptions and choices made (change any)

1. **Teaching badge keeps the skill colour** (a word is Recognition, a rule Grammar; owner, 2026-10-31, doubt 4). The words "Recognition" and "Grammar" are no longer written on teaching cards. To keep them, the title can be today's "New word · Recognition".
2. **Badge control:** evaluation cards only. Skill colour keeps the skill's identity, but only its hue sets the badge off from the band (1.00 to 1.02:1 in both themes), and it is faint in light theme. Theme colour stands out (4.99:1 light, 5.51:1 dark) and matches every other header card, but drops the skill colour from the card. The page opens on skill colour. B has no badge, so the control changes nothing there.
3. **Today's card badge** is the `touch_app` icon in theme colour. It is a new icon, not a new string.
4. **Skill tiles keep today's content:** the skill pill, not the design language's 16 px primary icon, so the skill colours stay; and the number at 16 bold and the name at 12 semibold, not the design language's 14 and 11, because the numbers are what the card is read for.
5. **Present** is drawn from the code. The date, greeting, minutes, counts, pace arrows, intervals and streak are example values; the keyboard stands for the phone's own; chevrons that show only during a swipe are not drawn. The teach card's warning block, Compare button and forms table are not drawn.
6. **Words, notes and examples** are from the Hindi and Bengali decks on `decks-live`. The Hindi rule's name starts with a vowel sign after a hyphen, so it draws oddly; that is the deck's text.
7. Text scales linearly in the page, with Roboto and Noto Sans; the phone's own font scaling may differ slightly. The pictures are the machine's emoji, not the app's.

## What else would inherit the change

`DrillFrame` and `DrillCard` draw these, so A would reach them too:

- The other drills: cloze, grammar, picture choice, rearrange, speaking, match, minimal pairs, reading, and the set card of a lesson; hearing questions too. Match, minimal pairs, reading, rearrange, set and speaking have their own layouts, are not drawn here, and need a look before building.
- Reviews and practice, which are these same drills.
- The walkthrough (`walkthrough_page.dart`, and `TeachCard` and `RuleCard` outside a lesson).
- Find my level: its questions have a skill, so they get the band (the title alone where there is no deck name). Its one screen with neither skill nor deck name (`placement_page.dart`) would get no band, only the new fill and radius.
- Today while it loads, which draws the saved skill card.
- `wiki/Design-Language.md`: the drill card's radius 40 and fill would change.

## Self-checks

Run in Chromium with Playwright on the built page.

- 8 screens in all three designs, at 1x and 1.4x, Hindi and Bengali, light and dark, both badges: no text clipped, wider than its box or off the phone; no console errors; no network requests.
- The page opens on A, Dark, 1x, Hindi, skill colour, marks on. At 390 px wide, a touch swipe from the top, the middle and the foot of the phone changes the design on all 8 screens at 1x and 1.4x, and the tab follows; so does a sideways wheel. The controls work at that width.
- "Multiple choice: answered" shows both marked choices in full in all three, at 1x and 1.4x, Hindi and Bengali.
- Roboto, Noto Sans Devanagari and Noto Sans Bengali load from the machine; Devanagari and Bengali render.
- Not checked: right-to-left (Urdu, Shahmukhi), screen reader order, Flutter itself (no tests run) and a real device.

### Contrast (WCAG 2.1), computed by script from the colours drawn

Text needs 4.5:1 and icons 3:1. The table lists what A and B draw on the two-tone cards, apart from the dimmed tile; each cell is the lowest ratio found across the screens and both languages.

| Where | Drawn | Colour role | On | Needs | Light | Dark |
|---|---|---|---|---|---|---|
| band | icon | onGrammar | grammar | 3 | 13.60 | 7.40 |
| band | icon | onPrimary | primary | 3 | 6.46 | 7.68 |
| band | icon | onProduction | production | 3 | 13.30 | 7.24 |
| band | icon | onRecognition | recognition | 3 | 13.28 | 7.22 |
| band | icon | onSecondaryContainer | secondaryContainer | 3 | 7.25 | 7.25 |
| band | text | onSecondaryContainer | secondaryContainer | 4.5 | 7.25 | 7.25 |
| two-tone body | icon | onListening | listening | 3 | 13.32 | 7.23 |
| two-tone body | icon | onPrimary | primary | 3 | 6.46 | 7.68 |
| two-tone body | icon | onProduction | production | 3 | 13.30 | 7.24 |
| two-tone body | icon | onRecognition | recognition | 3 | 13.28 | 7.22 |
| two-tone body | icon | onSecondaryContainer | secondaryContainer | 3 | 7.25 | 7.25 |
| two-tone body | icon | onSurfaceVariant | dimmed tile fill (surface at 55%) | 3 | 8.69 | 10.53 |
| two-tone body | icon | onSurfaceVariant | surface | 3 | 8.90 | 10.88 |
| two-tone body | icon | onSurfaceVariant | surfaceContainerHighest | 3 | 7.24 | 7.25 |
| two-tone body | icon | onSurfaceVariant | surfaceContainerLow | 3 | 8.45 | 10.08 |
| two-tone body | icon | primary | surfaceContainerLow | 3 | 5.85 | 10.05 |
| two-tone body | text | onSurface | surface | 4.5 | 16.33 | 14.33 |
| two-tone body | text | onSurface | surfaceContainerLow | 4.5 | 15.50 | 13.28 |
| two-tone body | text | onSurface | surfaceContainerLowest | 4.5 | 17.13 | 14.98 |
| two-tone body | text | onSurfaceVariant | surface | 4.5 | 8.90 | 10.88 |
| two-tone body | text | onSurfaceVariant | surfaceContainerLow | 4.5 | 8.45 | 10.08 |
| two-tone body | text | onSurfaceVariant | surfaceContainerLowest | 4.5 | 9.33 | 11.37 |
| two-tone body | text | primary | surface | 4.5 | 6.16 | 10.86 |

Unchanged parts drawn in A and B (header, choice tiles, buttons, ratings, feedback, navigation): lowest text 5.03, lowest icon 5.90.

The dimmed tile (a skill with nothing due), with its fill and content at 55%:

| Part | Design | Colour role | Needs | Light | Dark |
|---|---|---|---|---|---|
| icon on its pill | Present | onGrammar on grammar, both at 55% | 3 | 3.53 | 3.61 |
| icon on its pill | A and B | onGrammar on grammar, both at 55% | 3 | 3.50 | 3.70 |
| number | Present | onSurface at 55% | 4.5 | 3.72 | 4.51 |
| number | A and B | onSurface at 55% | 4.5 | 3.77 | 4.98 |
| name | Present | onSurfaceVariant at 55% | 4.5 | 2.71 | 3.67 |
| name | A and B | onSurfaceVariant at 55% | 4.5 | 2.76 | 4.03 |

It is not a disabled control: where the skill has words to revise, a tap offers to revise them (`due_card.dart`). So its name, and in light theme its number, are below what text needs, today and still in A and B. The mockup keeps today's dimming; raising it is a separate choice.

The band against the body is 1.17:1 light and 1.83:1 dark; nothing is read from that edge alone.
