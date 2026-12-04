# Words tab, version 2: notes, rail rules, self-check and open questions

Companion to `words-tab.html`. It revises the Words (dictionary) tab, whose base is the approved `dictionary` mockup (PR #1826, branch `mockup/dictionary`, no longer in the tree). Words, counts, sizes and IPA are illustrative, not read from a pack. Nothing here changes `lib/`.

**Why.** The owner compared the built Words tab with the Decks tab and found them highly dissimilar: Decks has a language bar, a large filled search pill, a course card with progress, a level banner and a path of cards; Words had an outlined search box with an info icon, a separate "Not yet checked by a native speaker" strip, filter chips, a "Jump to a letter" link and a plain text list.

Controls on the page: theme, highlight (dashed outline on what changed), "Rail at rest" (edge handle, or the full rail always), and "Filter chips" (one scrolling row, or wrapped rows).

## 1. What changed, point by point

1. **Same look as Decks.** The language bar stays unchanged. The search is the Decks pill (`surfaceContainerHigh`, 56 px, fully rounded, search icon at the start, a clear button at the end), not an outlined box. Surfaces are `surfaceContainerLow` with radius 16, padding 16, 12 px between cards; text is the same scale (card title 22, body 14, small 12, all times 1.4); pills are the Decks pills.
2. **Summary card** (frame 1), like the course card: glyph tile, "Spanish dictionary" (title), the headword count, "N are in your decks", a progress bar of those deck words by standing, a legend with counts, and the native-speaker note as the card's last row with the **info button** at its end (whole row taps, 48 px). The old separate strip and the info icon beside the search are gone.
   - Bar: segments in the order Known (solid), Learning (diagonal stripes), New (empty track), sized by count. Shape differs, not only colour, and the legend gives each a word and a number.
   - Native note: "Not yet checked by a native speaker." until reviewed, then "Checked by a native speaker." (Hindustani frames). The info sheet (frame 8) carries the note, what the labels mean and the licence line.
   - The card scrolls away with the list, as the course card does. The search pill stays fixed.
3. **Filters** (frame 1, chips): one row under the card, Decks chip style (radius 8, 12 sp label, tick when selected): All words, In my decks, New, Learning, Known. Counts follow the label in regular weight, so they are quiet. One row does not fit at 1.4x on 360 dp, so the row scrolls sideways with a fade at the end and a half chip as the cue; a tweak shows the alternative, wrapping to rows. Open question 1.
4. **Alphabet fast-scroll rail**: section 2.
5. **Rows** are cards in the Decks style (frames 1 to 5): headword large, IPA small, a part-of-speech chip beside the IPA, a one-line gloss (cut with an ellipsis, the full gloss is in the entry), and at the top right a pill for the standing or the quiet "Not in any deck". **Homographs of the same headword are one card**: one headword, one IPA, then a numbered line per meaning, each with its part-of-speech chip (mañana, banco, কাল, कल). The standing pill belongs to the headword, as the join to cards is by headword (Plan-Dictionary). Open question 3.

## 2. The alphabet rail

Replaces the "Jump to a letter" link and its sheet. It uses the pack's existing `manifest.jump` list (letter and first entry index), so the letter sets below are pack data, not code.

- **Where and what.** A vertical rail on the right edge of the list, over the gutter the rows leave (rows get 38 px right padding while it shows). One letter per equal-height cell, in the language's own order. The active letter is a filled pill.
- **At rest (default).** A small edge handle (6 x 56 px, with a 36 x 64 px touch area) sits at the right edge. The full rail appears as soon as the list scrolls or the handle or the right edge is touched, and fades about two seconds after the last move. Reason: the summary card and chips are full width as on Decks; a rail always present would have to sit on top of them or squeeze them (tweak "Always the full rail" shows the squeezed card). Open question 2.
- **Dragging.** The rail is one control, not 27 buttons. A finger anywhere in its 48 px wide column picks the letter at that height (cell = height / letters). The list jumps to that letter's first entry as the finger moves, the rail gets a tonal track, and a **bubble** (rounded square, 64 px at 1x, 34 sp letter at 1.4x, primary colour) follows the finger vertically, 12 px left of the rail. Release: the bubble fades, the list stays. Haptic tick on each letter change (the app's existing tick).
- **Tap.** A tap on a position is the same as a drag that ends at once: jump to that letter.
- **Sticky headers.** In the list a letter header sticks to the top with the letter in the primary colour and a quiet word count ("Ñ  5 words"); the next header pushes it off.
- **Hit area.** The rail column is 48 px wide and as tall as the list. A single letter cell is shorter than 48 px (about 17 px for Spanish at 1.4x), so the control is a slider (continuous), not 27 targets: this is the Contacts pattern. Rows never sit under the rail, so no row tap is lost.
- **TalkBack.** The rail is one node: `Semantics` slider, label "Alphabet scroller", value "Ñ, letter 15 of 27", with increase and decrease actions (swipe up and down with TalkBack on) that move one letter and announce the new letter and its word count. Letters are `ExcludeSemantics`. Touch exploration over the rail speaks each letter as the finger crosses it; lifting the finger does not move the list; double tap and hold then drag does. The bubble is `ExcludeSemantics` (the announcement replaces it). The handle is excluded; the rail node is always in the tree, even while faded.
- **Thinning.** A cell shorter than 15 px (a short window, split screen) draws only every third letter and dots between (frame 15); the finger still picks any cell.
- **Reduced motion.** The fade and the bubble's move are instant when the system asks for no animation.
- **Letter sets.** Shown at 1.4x, 24 cells fit 476 px (about 19 px each).
  - **Spanish** (27): A B C D E F G H I J K L M N Ñ O P Q R S T U V W X Y Z. `ch` and `ll` are not letters (RAE 2010).
  - **Bengali**, the common grouped set (24): অ ই উ এ ও ক খ গ চ জ ট ড ত দ ন প ব ম য র ল শ স হ. A letter not shown groups under the nearest shown letter before it: আ under অ, ঈ under ই, ঊ ঋ under উ, ঐ under এ, ঔ under ও, ঘ ঙ under গ, ছ under চ, ঝ ঞ under জ, ঠ under ট, ঢ ণ under ড, থ under ত, ধ under দ, ফ under প, ভ under ব.
  - **Hindustani**, Devanagari grouped set (24): अ इ उ ए ओ क ख ग च ज ट ड त द न प ब म य र ल व श स ह; आ ई ऊ ऋ ऐ औ and घ छ झ ठ ढ थ ध फ भ ष group the same way. The full 42-letter order is in frame 15 (short screen).
  - **Hindustani in the Perso-Arabic script:** the rail shows the Urdu alphabet in its own order (ا ب پ ت ٹ ج چ ح خ د ڈ ر ڑ ز س ش ص ع ف ق ک گ ل م ن و ہ ی, grouped the same way). Not drawn; the rule is the same.
  - The packs' `jump` list decides the real sets; the tool's config states the grouping rule. Which letters to show is open question 4.

## 3. Entry page: "Cards with this word" (owner addition)

Frames 16, 16b, 17, 18, 19, 20. Under Meanings and "In your decks", the entry gets a section **Cards with this word**:

- A row per card, as a card (`surfaceContainerLow`, radius 16): the card's text with the word highlighted (tonal fill and bold, so not colour alone), a **kind chip** (Word, Phrase, Sentence), and the **deck name** below. The whole row taps and opens that card in its deck. Hindi and Bengali card text keeps its script (`lang` set).
- **Order:** whole-word cards first, then phrases, then sentences, under quiet group labels (Words, Phrases, Sentences).
- **Honest count** at the section's end: "12 cards", the number of cards in the learner's decks that contain the word, whatever is shown. **First 5 are shown**, then a tonal button **Show all 12** that opens the rest in the same order. Seven or fewer than six cards: no button (frame 17, 3 cards).
- **Empty state** (frame 20): "No card in your decks has this word yet." with a hint that the course may teach it later and a button "Open the Hindustani course". No count is shown beside the title.
- The count and rows read the same index that gives the list pills, so entry and list always agree. A word seen only in a sentence: see section 4.

## 4. Standing and "matched in decks" (owner addition)

- **A word seen only inside a sentence shows "In decks · New"** (outlined New pill with the words, frame 1 abrazo, frame 17 মেয়ে), **never Learning or Known**. Learning and Known are the standing of a word's own card; a sentence card says nothing reliable about one word in it. A phrase card also does not set the standing; only a whole-word card does.
- **"Matched in decks" means: the word appears in your decks, alone or inside a phrase or sentence.** It is the membership behind the "In my decks" chip and the "Cards with this word" count; it is not a standing. The info sheet (frame 8) says so in these words.
- Consequence for the bar: the deck bar and chip counts count New, Learning and Known words by whole-word cards. A word with no whole-word card appears in "In my decks" and in New (as In decks · New). This changes the earlier rule "New + Learning + Known = In my decks" only in that the New chip includes sentence-only words. Open question 5.

## 5. States shown

Default list at the top (1, 9, 12), scrolling with the rail (2, 11), dragging with the bubble (3, 10, 13), search results (4, 14), nothing found (5), not downloaded with the download offer (6), downloading (7), the info sheet (8), entries (16 to 20), and the short screen (15). Spanish, Bengali and Hindustani; light and dark by the theme switch; all at 1.4x.

- **Search results** hide the rail (results run by relevance, not A to Z) and the summary card; chips count within the results; matched text in the headword is bold in the primary colour; a form or other-script match says why ("You typed کتاب, the same word in the Perso-Arabic script").
- **Not downloaded and downloading:** the card carries the offer and the progress, as the Decks card does. Search is shown disabled ("Download to search") and chips and rail are not drawn. The other pack states (stopped, newer pack, damaged, no pack for this language) keep the existing screens and are not redrawn.

## 6. Self-checks

Colours are the app's `ColorScheme.fromSeed` tokens the other mockups use, computed here (WCAG 2.1).

| Pair | Light | Dark | Needed |
|---|---|---|---|
| Body text on a word card | 15.5:1 | 13.3:1 | 4.5:1 |
| IPA, quiet counts, Not in any deck, part-of-speech chip text on a card | 8.4:1 | 10.1:1 | 4.5:1 |
| Rail letters on the screen | 8.9:1 | 10.9:1 | 4.5:1 |
| Active rail letter and bubble (onPrimary on primary) | 6.5:1 | 7.7:1 | 4.5:1 (large text 3:1) |
| Letter header (primary) on the screen | 6.2:1 | 10.9:1 | 4.5:1 |
| Selected chip text on its container | 7.2:1 | 7.2:1 | 4.5:1 |
| Highlighted word (onSecondaryContainer on its fill) | 7.2:1 | 7.2:1 | 4.5:1 |
| Known pill | 6.5:1 | 7.7:1 | 4.5:1 |
| Learning pill and kind chip | 7.2:1 | 7.2:1 | 4.5:1 |
| Search hint on the search pill | 7.6:1 | 8.5:1 | 4.5:1 |
| Bar Known segment on the card | 5.8:1 | 10.1:1 | 3:1 (graphic) |
| Edge handle on the screen | 4.3:1 | 5.8:1 | 3:1 (graphic) |
| New pill outline on a card | 4.1:1 | 5.4:1 | 3:1 (graphic) |

Not meeting 3:1, by intent: the empty bar track (1.5:1, 1.8:1) and the rail's tonal track (1.2:1, 1.3:1) are decoration, the legend and the letters carry the information; the highlight fill (1.2:1, 1.8:1) is backed by bold weight. The disabled search pill is dimmed (disabled controls are exempt).

No cue is colour alone: every standing is a word (New, Learning, Known, In decks · New, Not in any deck); the bar's Learning is striped; the selected chip has a tick; the highlighted word is bold; the active rail letter is also filled.

- **Text size:** every frame is drawn at 1.4x, the app's cap. Chromium at 360 dp, light and dark: no horizontal page scroll and no content past a phone's edge; headwords and glosses wrap or cut as described, the chip row scrolls inside itself.
- **Touch targets:** rail column 48 px wide (slider), handle area 36 x 64 px, info row 48 px, chips 32 px with a 48 px hit area, word and card rows 48 px or more, buttons 48 px or more.
- **Semantics:** search is a `search` landmark with a clear button; chips are a labelled group of toggle buttons ("All words, 105,533, selected"); the bar is an image with a text alternative that gives the three counts; the rail is one slider node (section 2); headers are headings; script text carries `lang`.
- Checked in Chromium (Playwright), light and dark; every frame was looked at; no screenshots are committed.

## 7. Open questions for the owner

1. **Chips: one scrolling row, or wrap?** One row at 1.4x does not fit five chips; the default scrolls (default chosen). Wrapping shows everything but takes two rows. Tweak on the page.
2. **Rail at rest:** an edge handle that expands to the rail when touched or scrolled (default), or the full rail always (then the summary card and chips lose 30 px of width at the top).
3. **Standing pill on a homograph card:** one pill for the whole headword (default, matches the join by headword), or one per meaning (needs the join to know which meaning a card teaches).
4. **Grouped letter sets** (Bengali 24, Hindustani 24): which letters to show is for a native reviewer to confirm; the grouping rule for the letters not shown (nearest shown letter before) is a default.
5. **Sentence-only words in the New count** (section 4): they count as New in the bar and the New chip (default), or only in "In my decks".
6. **Gloss on one line** is cut with an ellipsis at 1.4x (as asked); two lines would show more of long glosses.
7. **Entry rows open the card** in its deck. Opening a sentence's deck at that card is assumed to exist; if not, the row opens the deck.

Nothing else blocks the build. Wording on the info sheet reuses the app's existing label text where the build has it (`wordsInfoNew`, `wordsInfoLearning`); the new lines (In decks · New, Matched in decks, the card section texts) need strings.
