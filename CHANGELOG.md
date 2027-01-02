# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.22.0] - 2027-01-02

### Changed

- **Today opens faster.** When the app starts, Today works out what is waiting once instead of several times, so your reviews show sooner.
- **A smaller download.** The app is now about 129 MB to download instead of 206 MB, and takes that much less room on the phone.
- **Your language loads sooner.** When the app opens, it reads what it kept of your language's decks last time instead of opening every deck file again.

### Fixed

- **The note under "Placed words" is readable.** The sheet that sets how placed words are reviewed no longer runs under the phone's navigation buttons.
- **Long filter names are shown in full.** In the language list, a filter whose name needs three lines no longer loses its last line.
- **Deck pages fit large text.** The count on Learn stays clear of the screen's edge, and two-line button labels no longer touch the button's edge.
- **The "Explain in" sheet stays above the navigation buttons.** Its last row is no longer drawn under the phone's navigation bar.
- **Pronunciations stay in one piece.** A word's pronunciation is no longer split across two lines at its stress mark.
- **The culture timeline lines up with other pages.** Its text no longer starts at the very edge of the screen.
- **Search tabs keep your tap.** A result tab tapped straight after typing is no longer sent back to the first tab.
- **Answer buttons match in height.** In a typed drill, the two buttons under the answer are the same height when one label needs two lines.
- **The Pronunciation popup fits large text.** A long Practise label no longer runs past the popup's edge.
- **The card counter keeps clear of the screen's edge.** In a minimal pairs drill, the "1/2" at the top no longer touches the edge.
- **The "more below" arrow tells the truth.** Under a question, the arrow no longer shows when every answer is already on the screen.
- **More sheets stay above the navigation buttons.** The Unlock button of the reviewer key, and the last rows of the sheets for a language's skills, its script, a question's reason and a word's tags, are no longer drawn under the phone's navigation bar.
- **Empty pages fit large text.** The button on a page with nothing to show yet no longer has its two-line label touching the button's edge.
- **The speaking test's buttons keep their labels on one line.** "Say this word" and "Say anything" now sit one above the other when they do not fit side by side.
- **A paused activity is readable with large text.** In Activities and memory, Resume moves under "Paused until" instead of squeezing it into a narrow column.
- **Hours by language fits long words.** In Tamil and Telugu with large text, the hours spent and left no longer run past the popup's edge.
- **Badge names stay in one piece.** On Achievements, a long word under a badge is drawn a little smaller instead of being broken in the middle.
- **Text buttons under a paragraph keep their first letters.** A button whose label ran to two lines, such as "Open download page" in Tamil with large text, had the start of each line shaved off.
- **The app log's filters show their whole label.** A long one is drawn a little smaller instead of fading out at its end.
- **The download screen names the language.** It shows the language's name instead of its short code.
- **The "How you learn" popup keeps up.** It now follows a change of theme or app language while it is open.
- **Page titles and buttons are the size they were designed at.** A page's title and the words on buttons and rows are larger and easier to read, and a title too long for its line is set smaller to fit instead of being cut off.

## [0.21.0] - 2026-12-29

### Changed

- **Courses have a new home.** Update the app to keep getting new and improved courses.

## [0.20.0] - 2026-12-28

### Added

- **Review decks is easier to find.** If you know both languages of a course, a Review decks row now sits at the top of the Decks tab, and its page has a card for that course with a button that asks you one question.
- **A short test before you review.** Where a course has a test, you now get your reviewer code after taking it, and until then a card on Today and the language's page offer it.
- **The app asks whether you want to review decks.** It asks once, when you add a language that gives you a course to review, or in a card after a lesson.
- **The app offers a daily reminder.** From your fourth day of practice, a card after a lesson can turn on one reminder a day.
- **Skip the letters you already read.** When you add a course, you can say you read its script, and your lessons start with words.
- **The app asks if you want to say the words too.** From your second day of practice, it offers to turn on speaking before a lesson.
- **Restore a backup from the first screen.** A new phone can bring back your progress before you answer any setup question.
- **Find your level when you start a course.** A card after your first lesson, or the screen after you add a course, offers the level test, and if you leave it Today keeps it.
- **Suggestions after a lesson.** As you go, a card can show the cards you keep missing, hide the Latin letters, ask what languages you know, or offer the home-screen widget or a backup.
- **A shorter day when your days don't fit.** If you don't finish two of your last three days, Today offers 5 minutes less.
- **Skip letters you read in another language.** When you add a language you know, the app asks whether your courses should skip its letters or be explained in it.

### Changed

- **Reviewing is now called Review decks.** The guide to how reviewing works now opens at your first review of cards, not when you turn reviewing on.
- **Setting up is much shorter.** After two screens your first lesson opens, with help on the cards as you go instead of a tour and a sound check.
- **Running setup again starts from your answers.** It opens on a summary, where you change only what you want.

## [0.19.0] - 2026-12-27

### Added

- **Learn English from Hindi or Bengali.** With the app in Hindi or Bengali you can now learn English, starting with its alphabet, and the language your app is in, English included, is greyed out as already known.

### Changed

- **Choose what you practise.** Each skill keeps its own level and has a Practise switch in place of Skip, and the letters of each script have a level of their own.

### Fixed

- **Language names stay whole on the top bar.** The name at the top is no longer cut short when your phone uses bold text, or when you change your text size while the app is open.
- **Progress counts the Latin letters you learn.** If you chose to learn the alphabet for Hungarian or Old English, the letters you practise from now on count under Script in Progress.

## [0.18.0] - 2026-12-26

### Changed

- **Each level has its own colour and icon.** The skill pills on your course cards and the sliders now run from yellow to green, with a hat for New, one arrow for A little, two for I get by and a star for Know it.
- **Every script shows its own skills.** A course written in two scripts has separate Read and Write pills for each, marked with a letter of that script, a skill you know shows a star, and a skipped one has no pill.
- **The language bar stays put.** Moving between Today, Decks, Words and Progress no longer slides the bar at the top along with the page.
- **Situations make way as you drag.** In Choose situations, the other tiles now move aside while you drag one, so you see the new order before you let go.
- **Practice cards have a new look.** A coloured band now tops each card with the skill and the deck, and Today's skill card has one too.
- **The arrows line up with your result.** The back and next arrows beside an answer's result are now as tall as it is, and stay put while the card moves.

### Fixed

- **Slider markers are drawn as one shape.** The pointer and circle of each slider's knob are now a single smooth drop.

## [0.17.0] - 2026-12-26

### Added

- **Find a language more easily.** Adding one now has filters for level, script, region and kind, and search knows more spellings.

### Changed

- **Missing units are now shown in English.** A course explained in Hindi or Bengali includes the units written only in English, each marked, instead of leaving them out.
- **Smaller downloads.** Each course downloads only the language that explains it, plus English for anything not yet written in it.
- **A new look across the app.** Cards are now outlined and lists look alike, with a coloured header on the main cards, such as your course and your streak.
- **Say how well you know each language.** One slider per skill sets your level and what lessons practise, and each course says what explains it.
- **All your languages in one place.** The Languages page sets the app's language, what explains each lesson and the languages you know, and no change loses progress.
- **A clearer setup.** First launch asks five short questions about your languages, and you can go through them again from Languages without losing progress.

### Fixed

- **The Decks tab shows your course sooner.** Opening it no longer goes through every card you have yet to learn in the lessons you have started.
- **The bar of your words shows all its parts.** On the Words tab it now draws the words you know and the new ones, not only those you are learning.

## [0.16.0] - 2026-12-24

- **Five more app languages.** The app now speaks Hindi, Bengali, Gujarati, Tamil and Telugu, following your phone or the language you choose in Settings.
- **Questions no longer give the answer away.** Choosing the word for a phrase now shows its meaning, not the phrase itself, the example under the typing box is never the answer, and a letter's sound stays hidden until you have answered.
- **Two right answers are never marked wrong.** Choices no longer offer a second word with the same meaning, and typing another word of the course that means the same is accepted.
- **Long vowels and tones count.** In the lessons on sounds and tones, leaving out a long vowel or a tone is marked wrong; elsewhere the app accepts it and tells you to mind it.
- **More ways to type a reading.** A long vowel can be typed with a line over it or doubled, and for Mandarin ma3 is accepted for mǎ.
- **Clearer feedback on typed answers.** A wrong answer shows what you typed beside the right one, and an answer in the wrong letters lets you try again.
- **Putting words in order works without the script.** You can arrange a sentence in English letters where the reading has more than one word.
- **Learn on a unit page now teaches.** It starts a lesson on all of the unit's new words, with questions, instead of only showing the cards.
- **Sentences say what they are waiting for.** A sentence that is open but new says "Not learnt yet"; only one still locked says "Not open yet".
- **Every answer you give is kept.** Answers about words you have not learnt yet now count in Progress, in your day's minutes and in Your data, and Continue goes on with the time you had left.
- **Tab names fit on small phones.** With large text, Progress and Settings stay on one line at the bottom of the screen.
- **Your chosen script everywhere.** If you picked the Urdu script for Hindustani, or another script for a language written in several, words, choices and answers now show in it wherever a spelling exists.
- **A language you pick to learn is set to learn.** Its skills start at Learn, you are no longer asked which script you already read, and the button says what is checked before the language is added.
- **Knowing a script is not speaking the language.** Saying you read a script no longer lists you as a speaker of a language you are only learning.
- **Find languages by everyday spellings.** Searching for Hindi or Urdu finds Hindustani in every app language, and accents, dots and common spellings no longer matter.
- **Add a language is easier to reach.** Today and Decks offer it when you are learning nothing yet, and the language menu, now opening under the name you tapped, ends with it.
- **Go back while setting up.** The page that asks what you want to learn now has a Back button, and the line above Continue says truly whether a check comes next.
- **A clearer font check.** The app now asks whether the letters show properly, not whether you can read them.
- **Deleting a language is clearer.** Capitals no longer matter when you type its name, the box stays in view, and a line says what is still missing.
- **Setting up fits small phones.** With large text, the button that adds a language is in view at once, long button labels no longer touch the edges, and the button on a language's skills sheet is no longer hidden behind the phone's navigation bar.
- **Complete means complete.** A course is marked Complete only when all its bars are full, and a finished course no longer seems to miss one unit.
- **Words from Find my level no longer count as today's work.** They add no new words, no streak day and no milestone; only your own answers do.
- **The same number everywhere.** The skills on Today, the counts on Decks and the day's plan now agree on what is waiting, and "All caught up" shows only when nothing is.
- **Spot-checks stay small.** After a high level, at most ten of the words you already knew are checked in a day.
- **Hours left tells the truth.** It counts everything still to learn, instead of dropping to zero after Find my level.
- **One level check everywhere.** Find my level is now the same short check after setup, in Languages and in the language list, and after setup you can skip it and start at the beginning.
- **Find my level waits for your decks.** It is still offered after setup when the first words of a language take a moment to download.
- **You can start over.** Choosing Beginner, or getting a lower result, now makes the words an earlier check marked as known new again, after asking you first.
- **Your level names a unit you can find.** The result and the Languages page show the unit's number and name as on Decks, and changing it moves one unit at a time, with a way to cancel.
- **What was not tested is said.** The Languages page shows where each skill starts and lists the ones your phone could not check.
- **Questions in the script you chose.** If you learn only one of a language's scripts, such as Urdu's, Find my level now asks in that script.
- **A level check without the letters.** If you cannot read the script yet and only Read and Write are checked, the words come with their romanisation.
- **Digits are no longer asked as letters.** The letter questions in Find my level use letters only.
- **Decks you add stay in the web version.** A deck you add from a file is still there after you reload the page.
- **Backups show in the web version.** Back up now says it worked, and the backup is listed under Recent backups, also after a reload.
- **Reporting a problem works in the web version.** The report page opens, and when no mail app can take the report the app gives the address to write to.
- **See who wrote it.** The cards of a culture deck name the writer, the work and the year, and in the web version the people behind the works show too.
- **No more updates for fonts you turned down.** The app no longer offers a large font again as a deck update after you chose not to download it.
- **Backups show their time.** Recent backups gives the time beside the date, so two backups from one day can be told apart.
- **The deck check names missing cards.** When a deck you add lists a card the app cannot find, the check says which card will be left out and why.
- **The web version says what needs the Android app.** The dictionary popup and Your decks no longer point to dictionaries and packages the web version does not have.
- **A course that is still downloading says so.** Today, Decks and the badges show the download and offer Try again if it stops, and lessons that have not arrived are no longer called coming or learnt.
- **Reviews wait for you from the morning.** Cards promised for tomorrow are ready from the start of that day, whatever time you practised.
- **A finished day shows your real minutes.** When nothing is left to do, Today says you are done with the time you really spent, stays done after you reopen the app, and Progress shows the same minutes.
- **The day changes at midnight.** Today moves to the new day while the app is open, and a lesson that runs past midnight leaves you the next day's lesson.
- **The end screen says what you finished.** A situation, a culture item or a lesson no longer claims you have completed the language for today.
- **No lessons yet means no lessons yet.** A course with nothing to learn says so, instead of telling you the day is done.
- **Switching culture off no longer finishes units.** Units you switch off, or that can only be read, are marked as such on the path and are not counted as done.
- **Units you have started say so.** The path marks them In progress and shows how many of their words you have learnt.
- **One count for each unit.** The path and the unit's page now show the same number of words and sentences, with the phrasebook included.
- **Level badges you can reach.** A1, A2 and B1 now count each grammar table once instead of every form in it, so Japanese A1 no longer asks for tens of thousands of cards.
- **One figure for hours left.** Decks and Progress show the same hours to the end of B1, grammar tables no longer inflate it, and it waits while a course is downloading.
- **Word counts agree.** The word milestones on the path and the word badges count the same words you know, and Today counts new cards, since phrases are in it too.
- **See your new badge.** The end screen names the badges you earned, See on Progress opens the page at the new badge, and Done stays in reach.
- **After a break.** Today says how long your last streak was and your best one, and invites a fresh start.
- **A key for Mastery by skill.** One line says what the two percentages beside each skill are.
- **Cards you keep missing.** Tap one to read its note, its buttons stay clear after you use them, Undo takes back your last step, and cards already dealt with are listed apart.
- **Choosing situations.** Tapping a seventh says to remove one first, and Reset, Cancel and Done share one row.
- **Situations without a language.** With nothing to learn yet, Morse code or a sign language, the tiles say which languages to add, and the tick beside the heading says Works offline.
- **Read and Write badges say words.** In a course that teaches no letters, such as Spanish, the Start badges say your first 5 words.
- **Find my level for more learners.** It is offered before you add a language even if you speak none of the languages it is taught from.
- **Search Japanese in kanji.** Typing a word in kanji on Decks now finds it, also when the course teaches the word in kana.
- **Search the way you type.** Words are found by everyday spellings of their sound, such as sayonara, nihao, ni3hao3, neellu or lv.
- **Typing mistakes find the right word.** Search now offers the nearest word in the course, and only when nothing matches what you typed.
- **The word you search for comes first.** Search opens on Words when what you typed is a word of the course, and its suggestions are phrases the course really has.
- **Find by type works.** Tapping Topics, Situations, Culture or another type in search lists everything of that type, and typing then looks only there.
- **Search filters behave.** Enter applies a filter, you can type right after picking one, years find culture decks too, and Words lists words.
- **Topics show their units.** A topic now lists the units that teach it, and leaves the line out when there are none.
- **Reading decks can be started.** Learn, or a tap on a passage, starts its questions.
- **See what to learn first.** A topic you cannot drill yet names the words to learn first and links to their unit.
- **Only filters that find something.** Search no longer offers kinds the course has nothing of, and marks books, films and songs that are still to come.
- **Words are never broken in the middle.** A long word is drawn a little smaller instead of being split over two lines, on cards, in lists, on buttons and in headings.
- **Long questions fit.** A phrase or a sentence is set smaller than a word, so the question and its answers stay on the screen with large text.
- **See the right answer after a mistake.** The marked answers come back into view when you are wrong, and the arrows no longer cover the card.
- **Progress is easier to read with large text.** Titles, hours and dates wrap instead of shrinking, and chart dates no longer overlap.
- **Letters are taught as letters.** A new letter is the largest thing on its card, is called a letter, and Today counts letters apart from words.
- **Kana charts have the five vowel columns.** Each letter shows its sound under it, with gaps where a sound does not exist.
- **Examples keep their reading.** After you answer, an example shows how it is read for as long as the word does.
- **Other meanings only when they add something.** A card no longer repeats its own meaning in other words, and a tip about a similar word is shown whole.
- **Put the words in order more easily.** The app says when you will not need every tile, and keeps the tiles you have left in view.
- **Easier to read in dark and high contrast.** Chosen filters and buttons that are off now have labels you can read.
- **Checking decks is harder to get wrong.** Your latest answer on a card is the one that counts, a suggestion you are typing is not lost by a stray swipe, and grey buttons say what is missing.
- **Daily questions ask only what is new.** Cards you have already marked are not asked again, and a No asks what is wrong.
- **Checking decks has a clearer name.** The Reviewing setting is now called Checking decks, so it is not mistaken for reviewing your words.
- **Tags in your language.** The tags on Progress and the tabs in Search now have names in the app's language.
- **Voice apps explained in your language.** The Voices page describes each voice app in the app's language.
- **Pause and Languages say what they are for.** In Activities and memory they sit under the skill they belong to and name it.
- **Earned badges say what you did.** They no longer tell you how to earn what you already have.
- **Clearer words in the app's Indian languages.** Practice types, the daily goal, streaks, the wrong-answer message and several buttons read more naturally in Hindi, Bengali, Gujarati, Tamil and Telugu.

## [0.15.6] - 2026-12-13

- **Downloads keep going when you leave the app.** Decks, dictionaries and speech packs carry on in the background, and a dropped connection is retried for a few seconds before the download gives up.

## [0.15.5] - 2026-12-11

- **Words tab counts words, not entries.** A letter's heading now says how many words it holds, the same as the cards you see, so a word with two meanings counts once.

## [0.15.4] - 2026-12-07

- **The letter strip in Words can be dragged again.** Put a finger on the strip at the edge of the list and slide it: the list now follows letter by letter for as long as you hold on.

## [0.15.3] - 2026-12-07

- **Smoother Words tab.** Scrolling a big dictionary, such as Hindustani, no longer stutters: words you have already passed come back at once, and the rows stop changing height as they fill in.

## [0.15.2] - 2026-12-07

- **Words tab keeps working after you use the letter strip.** Dragging the strip to a far letter in a big dictionary, such as Hindustani, now takes you there and the list still scrolls and opens words afterwards.

## [0.15.1] - 2026-12-06

- **Achievements are easier to find.** Progress now has an "Achievements" heading with how many you have unlocked, and a streak you have stopped keeping up goes back to 0 instead of staying at 6 of 7.
- **Words tab hang fixed.** The Words tab no longer freezes when you open it or jump to a far letter.
- **The tab you are on is easier to see.** In the bottom bar every tab now swaps its outline icon for a filled one when selected, including Words and Decks, which barely changed before.

## [0.15.0] - 2026-12-05

- **A bigger home-screen widget.** On Android you can add a 2 by 2 widget that lists the languages with the most cards due and has a Start button that opens Today.
- **A new Words tab.** The dictionary now looks like Decks: a summary of your words with a bar of what you know, one row of filters, a card for each word, and a letter strip on the edge that you can drag to jump to any letter.
- **Words tab counts the words in your decks properly.** The "In my decks" filter is now "Matched in decks" and also counts words that appear inside your phrases and sentences, a word that only appears there stays New, and a word's page lists every card that has it.
- **Telugu sentence fill-in from a bigger set of sentences.** Telugu words you know can now also be asked as a missing word in everyday sentences, with the English meaning above and a few words to choose from.

## [0.14.0] - 2026-12-04

- **Look up any word.** A new Words tab holds a dictionary for the language you are learning, with meanings, examples and forms, and tells you which words are New, Learning or Known; download each dictionary from the tab or from Settings, Dictionaries.

## [0.13.4] - 2026-12-03

- `Release rebuild after the 0.13.3 Android build failure (backup rules lint fix); no change for learners.`

## [0.13.3] - 2026-12-03

- **A damaged backup is refused instead of restoring an empty history.** A backup file that has lost part of itself is now reported as damaged before anything changes, so your reviews and settings stay as they are.
- **German nouns keep their capital letter in fill-in-the-word sentences.** The choices and the finished sentence now spell a noun the way German writes it, such as Hund, not hund.
- **Decks opens faster.** The Decks tab no longer works out every unit of your course each time it opens, and the app no longer builds it behind your taps.
- **Updating no longer makes the next start slow.** Your decks are not read again from scratch after an app update unless the update changes how they are read.
- **Right-to-left sentences build right to left.** In Persian, Pashto and Yiddish drills the word tiles now start on the right, and a quoted word keeps its punctuation on the correct side.
- **Speaking no longer marks a right sentence wrong for its comma.** A sentence you say is checked without its punctuation, typed answers may leave off any closing mark such as ؟ or …, and a Greek accent or the Russian ё left off counts as right but flagged.
- **Today no longer fails to open in a rare case.** If the only words you had reviewed in a course were forms of a word, such as its endings, Today could not build your session; now it does.
- **Your answers are no longer lost silently when saving fails.** If your phone cannot save your reviews, for example when its storage is full, Today says so, and the app saves them as soon as it can again.
- **A language that did not load now says so and offers to try again.** Pages such as a language's culture, topics and script guides no longer look empty when its decks could not be read; they show Try again.
- **Badges count only your own answers.** After you merge a backup from another phone, words that phone placed no longer count as answers, days of a streak or words known for your badges.
- **Installing an update backs up your latest reviews first.** If you downloaded an update earlier and install it later, the app takes a fresh backup right before installing, so reviews done in between are kept.
- **Placed words count toward your badges.** Words that Find my level placed now count toward the level, set and Master badges, so a level you tested out of can be earned without reviewing it again.
- **Your added decks are in your backups.** Decks you added from a file or a link are now saved in the app's backups and come back when you restore one.

## [0.13.2] - 2026-12-01

- **Settings opens smoothly right after launch.** The app no longer checks voices, updates and fonts for languages you do not learn while it starts, so tabs respond at once.

## [0.13.1] - 2026-11-29

- **Research and standards.** Settings now has a Research and standards page, in place of Sources, listing the standards the app follows, the research behind how it teaches and where the decks' words come from, and saying which lines have been checked against the publisher.
- **Smoother first moments after an update.** Switching tabs, Settings included, right after the app starts no longer stutters while it tidies its language data in the background.
- **Achievement badges.** The ring that shows how far a badge has got now follows the badge's rounded shape instead of a circle.

## [0.13.0] - 2026-11-27

- **Home-screen widget.** On Android you can add a small widget to your home screen that shows the cards due in your language and your streak, and opens the app when you tap it.
- **Fill in the missing word.** Sentence reviews sometimes show the meaning and the sentence with one word you know left out, and you tap the missing word from a few.
- **Grammar mistakes explained.** When a wrong grammar answer is another form of the same word, such as the "we" form for "you all", or the dictionary form, the feedback now says which form you gave.
- **Add a deck from a link.** On Add a deck, From a link downloads a deck file from a secure https link, checks it as it checks a file from your phone, and asks before it replaces a deck you added before.
- **Achievements.** Progress now shows your latest badge, and a page of badges in four tabs (levels and word counts, a Start and Master for each skill, sets of words and grammar tables, and days in a row), each with how far you have got and how to earn it; a new badge is mentioned once, quietly, at the end of a session.

## [0.12.2] - 2026-11-23

- **Faster start.** The app opens straight to your language and loads the others when you pick them.

## [0.12.1] - 2026-11-22

- **No blank Decks list after search.** The Decks list no longer goes blank after closing search.
- **Placement no longer queues thousands of reviews.** After Find my level, Today counts only reviews that are really due, adds the other skills of the words you know a few at a time, and keeps teaching a script you cannot read yet even while you catch up.
- **A picture on works and people.** Books, films and other works show a poster or cover when a free one exists, people show their portrait, each with its credit and a link to its licence, and a tap opens it full screen; a Show pictures switch and a Download pictures row sit in each language's Culture settings.
- **Placement checks each script on its own.** When you learn a language written in two scripts, such as Hindustani, Find my level asks about each script separately, so knowing one is never taken for knowing the other.
- **One place to send your reviews.** Reviews to send in Settings, Reviewing lists every deck and daily answer waiting, lets you open a deck to see each item before it goes, shows the mails you sent with Send again, and the unit review and Daily questions buttons now open it.
- **Every script you know or learn shows on a card.** A word shows in the script you are learning, with its spelling in each other script you can already read in smaller type beneath it.
- **The app starts and updates decks faster.** Opening the app and downloading deck updates no longer make it stutter for several seconds.
- **Builder questions ask about one detail of a card.** Reviewers now see the same plain question, such as "Is the IPA on this card correct?", with that detail marked on the card, and answer Yes or Needs a change and pick what is wrong from a short list.

## [0.12.0] - 2026-11-22

- **Thank you page.** Settings, Sources now starts by thanking everyone whose work Fluenough stands on, from the Wikimedia volunteers to the reviewers and learners.
- **Review a card one detail at a time.** Reviewers check each part of a card on its own screen, work through a session of 20 cards and then the whole course, review a unit or a card from its page in the deck view, and go through only the flagged cards.

## [0.11.3] - 2026-11-20

- **A Morse code course.** Learn the letters, digits and signs of International Morse code by sight and by ear: every sign shows its dots and dashes and plays its tones when you tap the speaker.
- **No empty culture bar.** A language with no culture deck, such as Toki Pona, no longer shows a culture bar on Languages, and its other bars are unchanged.

## [0.11.2] - 2026-11-18

- **American and Indian Sign Language start with how SignWriting works.** A short guide teaches the symbols that write signs, and the app offers a font to download so they show properly.

## [0.11.1] - 2026-11-17

- **Sitelen pona no longer shows boxes, and its font is offered.** Opening a sitelen pona deck or card now asks to download the font, shows the Latin word instead of boxes until it arrives, and a failed sound test on Languages no longer stops the font check.

## [0.11.0] - 2026-11-16

- **No more boxes on script buttons, and no typing in sitelen pona.** The script buttons on Languages draw their glyph in the script's downloaded font, or the first letter of its name until it arrives, and a Toki Pona learner who reads sitelen pona answers in Latin letters, since no keyboard types it.
- **Toki Pona in sitelen pona.** Toki Pona now asks whether you read it in Latin letters, in sitelen pona or both, and shows every word and example of its vocabulary decks in the glyphs you choose, drawn in a font that downloads with the course.
- **Words quoted in a sentence use the script's font too.** A Telugu, Hindi, Japanese or other deck word quoted in feedback, a warning or a review sheet is now drawn in the downloaded font of its script, not your phone's.
- **Deck text no longer falls back to your phone's font.** Text in Latin, Cyrillic and Greek, with its readings and IPA, is drawn in one downloaded font per script that comes with every course, and Thai, Meitei Mayek and Brahmi have fonts to download too.
- **A word is learned only when you answer it twice.** A new word is shown, asked at once, and asked again in a different way two questions later; only when both answers are right does it join your reviews, so nothing you only glanced at is scheduled for you.
- **Everything is open, whatever your level.** Decks, topics, culture items and recommended works are no longer hidden or locked because they are above your level, and the "Hide what is above my level" and culture "Items above my level" settings are gone.
- **Words you only swiped past are no longer counted as learned.** They go through the two questions like any new word.
- **Looking at a card in the walkthrough no longer schedules it.** Swiping through a deck only shows it; Learn on a deck page now starts a real lesson on the words in view.
- **Report a mistake in what you are learning.** The bug icon now appears only on cards, decks, units, topics and culture items, and opens a short list of what is wrong with that one thing; a general problem report is in the Settings menu.
- **Adding a language starts with eight big tiles.** Add a language now asks what you want to learn, shows Spanish, French, Telugu, Hindustani, Bengali, Marathi, Kannada and Japanese with how far each course is written, and keeps the full list one tap away, with languages that have no course yet folded under Coming soon, where they cannot be added until they have a course.
- **Each language has its own culture options.** In a language's details, one Culture switch opens to whether culture counts toward your path and whether the creator shows, and the old Settings page for culture is gone.
- **Culture items fill your path as the course needs.** The path now spreads all the culture items of your level across its units, so the "How many" choice is gone.
- **Search always shows everything.** The "Hide what is above my level" choice is removed; results above your level stay in the list, marked with their level.
- **Culture is on the Decks screen.** A Culture button on the course card switches the screen from your deck path to a culture list (culture decks, then books, films, songs and the rest the course recommends), the Decks search searches whichever list shows, and the separate recommendations page is gone.
- **Your languages opens the list of languages at once.** The reading and content switches, Fact languages and Sources moved into a three-dot menu at the top right of Languages, and Your decks is a row under the list.
- **"Learn from" is in each language's own sheet.** Choosing which language a course is taught from now sits with that language, in the Languages list.
- **A wider language wheel, and no All button on Progress.** The bug icon left the top bar, so the wheel takes the whole bar; Progress no longer has an All button for counting every language together.
- **Opening the search on Decks brings its bar into view.** If the course path was scrolled, the search bar's Clear and Close buttons are no longer half out of sight.
- **Choosing situations is clearer.** The picker now has "On Today" (up to six, in your order, with a counter) and "More situations", so you can see what is shown and what is not, and long names such as Emergency and Doctor and pharmacy fit their tiles on the picker and on Today.
- **The info button on Today now sits before its sentence.** In the skills card, the small info button is now on the left of "Tap a skill to practise only that" instead of the far right.

## [0.10.6] - 2026-11-15

- **The Culture bar now fills.** In Add a language, the Culture bar under a language shows how much of its culture decks is written, instead of always being empty.

## [0.10.5] - 2026-11-15

- **Notations are no longer measured like languages.** In Add a language, the IPA and English Braille no longer show the A1, A2, B1 and Culture bars, and Telugu now appears under Popular.

## [0.10.4] - 2026-11-15

### Fixed

- **Decks no longer fail to download right after new decks are published.** The app now tries a deck that arrived incomplete again before telling you something went wrong.

## [0.10.3] - 2026-11-15

### Added

- **A language can have up to 14 situation sheets, not six.** New icons: hotel, post, bank, greetings, emergency, school, work and travel. Apps older than 0.10.3 keep the sheets they already have.

- `tools/transcribe.py`, `tools/test_transcribe.py`: the Telugu transcription writes a word-final anusvara as `ṁ` (annaṁ, IPA `m`), keeps it before s and v (māṁsaṁ); other languages are unchanged (#1292).

## [0.10.2] - 2026-11-14

- `lib/core/models/character.dart`, `lib/core/data/deck_character.dart`, `tools/validate_decks.py`, `tools/deck_index.py`: a script deck's cards may carry a structured `character` block (readings by kind, level, strokes, radical) read against the deck's `character_scheme`; the validator checks it, and a deck file that uses it is put behind app 0.10.2 in the index (#1226).
- `tools/validate_decks.py`, `tools/deck_index.py`: a language's `decks/<lang>/<lang>-gating.yaml` names the scripts its path gates, and the validator reports a card, example or `target_scripts` spelling that writes a character of a gated script the path has not taught yet, as a warning or an error; the file is the validator's alone and is not listed in the index (#1227).
- **Deck builder questions are asked on their own.** A question from the deck builder now has a screen of its own in Daily questions, with the whole card and every example shown and its own Yes and No, and notes that are not yes-or-no questions are no longer asked.
- `tools/validate_decks.py`, `tools/topic_chars.py`, `tools/test_topic_chars.py`: a script topic's `chars` must be targets of the cards of its `decks` (or letters of its `script_units`), a one-character card left out of `chars` is a warning, and `tools/topic_chars.py` writes `chars` from the decks (#1228).
- **Find my level sentence questions make sense.** Sentences you hear or read now always come with their own English meaning among four sentences of the same kind, and the question asks what the sentence means.

## [0.10.1] - 2026-11-13

- **Extra tiles in word order.** When a sentence has look-alike wrong words or marks, they now sit among its tiles, and an answer that uses one is not right.
- **Today says when speaking works only online.** If your phone can recognise a language only online, Today tells you once and keeps a line with an Open settings button that takes you to that language on the Voices page.
- **Choose which situations Today shows.** A pencil at the top right of the Situations card opens a grid of every situation, where you tap to add or remove one, hold and drag to reorder, and the first six are the ones on the card, remembered for each language.
- **A dot on languages with something to do.** A language in the language bar shows a small dot when it has a review due or a new card waiting, and the IPA's symbol is drawn as tall as the other languages' letters.
- **Good is now Okay.** The four self-rating buttons after a word you judge yourself read Again, Hard, Okay and Easy, and Okay records the same score Good did.
- `tools/build_sample_pack.py`, `.github/workflows/release.yml`: the Release workflow attaches `fluenough-sample-decks.zip` to each release, one deck of every kind the fixtures cover plus the Spanish and Telugu sample course, linked from the Deck format and Courses and paths pages (#92).
- `tools/transcribe.py`, `tools/test_transcribe.py`: the three no-hint fixes for readings made without a typed hint (#315): a word's last vowel is said after a cluster ending in r, y, v, n, ṇ, m or l (Hindi, Marathi, Gujarati: मित्र mitra), Bengali drops an inherent vowel inside a word as Hindi does (আপনার āpnār), and Bengali and Assamese sibilants follow the language's table (ś, x) except before a dental or a stop, where they are s. Readings made with a hint do not change.
- `tools/prepare_release.py`, `tools/test_prepare_release.py`: the Release workflow refuses to prepare a release when an Unreleased line would show a bad bullet in the app's "What's new" sheet (a bullet that starts with neither a backtick nor a bold headline, or a repeated `### ` heading), before any file is written.
- `lib/core/placement/item_generators.dart`: Find my level's Spanish sentence fill-in (English sentence, the Spanish one with a gap, four words of one kind) now chooses options no audit solver can use, so it is asked in Spanish.
- `tools/validate_decks.py`, `tools/test_validate_decks.py`: a creator named by the language's recommendations file counts as cited, so a creator only a recommended work names no longer warns "no card cites this creator yet"; the index test's temp tree gets `tools/pirate_hosts.txt`, which the recommendations check needs.
- **Add a private language from a file.** Settings, Your decks adds a private language, or your own version of a course, from a `.fnzip` file: the app checks it and shows what it holds and what it found (errors, warnings and notes, by file and line) before anything is added, refuses an older revision, a file over 10 MB or one that is not safe to open, and shows what a newer file changes before it updates. Each package has a group with its size, revision, an Active switch (three at most; a fourth asks which to turn off), Update, and Remove, which can also delete your progress on its cards. A language with no voice on your phone has its speaking and sound drills hidden, and a changed course shows a Privately modified tag. Private languages appear in the language lists like any other (#1017).
- **Export, download and back up private languages.** You can save a private language as a file, download a course already on your phone to change it, and your private languages now come back with a restore.
- **Restore tells you about private languages it could not add.** After a restore, a notice names any private language that was left out.
- **Your decks no longer offers to send a deck to us.** Nothing you add leaves your phone.
- `tools/test_validate_decks.py`, `tools/test_deck_index.py`: the tests copy `decks/creators` and `decks/recommendations` into their temp tree when present and no longer count them as languages, so a deck that names creators does not fail them.
- **Private language packages.** Install a whole private language from a package folder; it uses the same deck kinds, levels and hidden decks as a public course (first slice, #1017).
- `lib/core/private/private_check.dart`, `lib/app/private_import.dart`, `lib/app/private_store.dart`: private language packages, second slice (core, no screens): a `.fnzip` is opened with safe zip limits (no unsafe name, symbolic link, bomb or oversized file) and checked at levels 0 to 2 with findings that carry a file, line, token and params; a package that modifies a language the app teaches (such as Telugu) replaces its path while active, marked privately modified; an update records the card ids it drops and a later revision cannot reuse them; at most three packages are active, and a fourth asks for one to be deactivated (#1017).

## [0.10.0] - 2026-11-13

### Added

- **Search results by type, and topic pages.** The Decks tab's search shows a tab for each kind of result that has any (situations, topics, decks, grammar concepts, words, units, culture and proverbs), the best match first, with a row of its own for each kind, and a typo put right with a way to search exactly what you typed. A professional situation is found only here, marked Professional, with "Add to my courses". What is above your level is listed marked with its level and cannot be started, or left out with the new setting "Hide what is above my level". A topic has its own page with its units, decks and cards, how much of it you know, and "Drill this topic" with a chooser for how many cards and which skills; a unit lists its topics as chips, and a script topic lists its characters. Creators' images download only when shown (#1137, #1139, #1140).
- **Culture in the course, and recommended works.** A proverb, a line of verse or a passage at your level is woven into the path's units and offered on Today (one a unit by default, a bonus, never above your level), with its source line (author, work, date and why it may be quoted), the person behind it as a card (picture with its credit and licence, or a placeholder; a bio at your level; "Still alive today") and a timeline to today; the whole culture deck lists its items and its people, and Settings gets a Culture page (the switch, items above your level, how many a unit gets, counting toward progress, creator and legacy). Culture recommendations list popular books, films, series, songs, plays and podcasts to find elsewhere, with a briefing, the legal ways to get them and "I've completed this"; the works you completed are on Today, and their questions join your lessons and reviews as reading items while the mark is there, and ride in your backups. Books show only to learners who learn scripts (#1133, #1134, #1135, #1140).
- `tools/validate_decks.py`: deck tools for deck kinds, levels, hidden decks, sources, creators, topics and recommendations (data only, no app change yet): `tools/validate_decks.py` checks the new deck header fields (`genre`, `level`, `hidden`, `professional`, `section`, `weave`), a card's `source` block with a public-domain floor, and the creators, topics, sections and recommendations files; `tools/deck_index.py` writes `shelves`, per-language `topics`, `shared_media` and the new `shared` files with their `min_app`; `decks/sections.yaml` is the starter list of genres, sections and search kinds (#1133, #1135, #1136, #1137, #1139, #1140).
- `lib/core/decks/levels.dart`: app core for deck kinds, levels and hidden decks (data side only, no screens yet): a level model (`A1` to `C2`, a learner's level from the furthest path unit they have studied or been placed past), the deck header fields `genre`, `level`, `hidden`, `professional`, `section`, `weave` and `pattern_family` and a card's `level`, `creator`, `source` block and `legacy`, read tolerantly (a bad value is left out and logged, never a broken deck); `decks/sections.yaml` read from the decks-live download with the bundled copy as the fallback; the index's `shelves`, `topics` and `shared_media` read, and a hidden deck downloaded on demand and removed again; a hidden deck is kept out of the Decks tab, Today's new words, the path, placement and the counts, and a learner is never given a deck or card above their level (#1133, #1135, #1136, #1137, #1139, #1140).
- `lib/core/decks/topic_resolver.dart`: app core for topics, creators, recommendations, search kinds and completed works (data side only, no screens yet): a language's topics file downloads with the language and is read, including script topics with their script units and character lists, and each topic's references (decks, units, cards, grammar concepts, situation sheets, related topics) are resolved, with a drill list that keeps to the learner's level; the shared per-language creators and recommendations files are read (names with readings and IPA, dates, era, bio, legacy, picture credit; briefing, questions, legal route), the timeline is derived from them and runs to today, and a book is recommended only to a learner who learns scripts; the Decks search index finds situations, topics, decks, grammar concepts, units, words, culture, proverbs and multi-word verbs under search kinds that come from `decks/sections.yaml`, marking what is above the learner's level; the recommended works a learner marks completed are kept in the progress database (schema 12) and the backup log (#1133, #1135, #1136, #1137, #1139, #1140).
- The Telugu on-device AI listener can be installed from the Voices page (not installed, downloading with Cancel, installed with Remove, failed with Try again), downloaded from the `models` release with its SHA-256 checked and resumable; `tools/asr/publish_manifest.py` writes the manifest. The Sources screen credits ONNX Runtime (MIT), AI4Bharat IndicConformer (MIT) and IndicVoices (CC BY 4.0). Telugu only for now (#1004).
- Find my level has a new cheap question for Hearing and Reading: hear or read a word and pick its meaning among six look-alike options (same length band, same word class, similar form), so a lucky guess is about one in six and a slip is rare; the isolating checks that follow a miss use it (#1097).
- Find my level asks the reverse too: the English is spoken and shown, and you choose, type or arrange the answer in the language (#1106).
- On-device listener: engine and preferred-engine wiring (#1004).
- On-device listener: Kotlin ONNX Runtime channel and Dart runtime interface (#1004).
- tools/asr: Telugu on-device listener reference tools (#1004).
- tools/asr: Wiktionary Telugu audio accuracy test (#1004).
- .github/workflows/asr-export.yml: manual workflow that exports one language's on-device listener pack on a GitHub runner (#1004).
- On-device listener: end-of-speech detector and PCM recorder (#1004).
- On-device listener: pure-Dart CTC head and decoder (#1004).
- On-device listener: pure-Dart log-mel front end (#1004).
- Find my level asks gap spelling with two or three letters left out as well as one, for most words (#1098).
- Find my level asks a sentence fill-in: the English sentence, the sentence with a blank, and four words of the same word class; languages without part-of-speech data are left out of it (#1099).

### Changed

- Find my level and reviews make look-alike options: the wrong options of a sentence pick share the right one's length band and about as many words, and a review's wrong options come from the cards that look most like the right one (one length band, same word class, shared tags, nearest spelling), so no surface cue gives the answer away (#1097).
- In Find my level, hearing a word and picking its meaning now counts for Reading as well as Hearing (#1105).
- Find my level asks harder questions: more typed letters and same-class sentence fill-ins in place of easy picks, with no threshold loosened (#1100).
- **Find my level shows its result card at once, and the result is simpler.** The "See my result" pause is gone: the card shows when the check ends (with Keep going on it while a sharper answer is possible). Each skill has a level name (Beginner, Amateur, Fluent or Expert) and the part of the whole language path it covers, drawn as a bar. Refs #1097.
- Find my level no longer asks "what you heard" (arrange what was said); Hear questions always ask the meaning (#1105).
- Deck-owned data (the theme list first) now lives on decks-live and updates with the decks, so a new theme needs no app release (owner request). The copy bundled in the app is the fallback for an offline first start and an app that cannot read the new file.
- CI: test shard weights refreshed so the 8 shards finish together.
- CI: the heavy placement suites run only when placement changes and nightly (#1004 owner request). `test/heavy_tests.json` lists them; `tools/test_shard.py --exclude-heavy` leaves them out before the 8 shards are balanced.

### Fixed

- Say works again: recording no longer runs at the same time as online recognition; #1107. The recogniser has the microphone alone, as before 0.9.4, and Hear yourself records a take after the attempt.
- CI: the web smoke test no longer fails when the runner cannot reach the apt mirror (#1102).

### Fixed

- Say works again: recording no longer runs at the same time as online recognition; #1107. The recogniser has the microphone alone, as before 0.9.4, and Hear yourself records a take after the attempt.
- CI: the web smoke test no longer fails when the runner cannot reach the apt mirror (#1102).

## [0.9.5] - 2026-11-10

### Fixed

- Today no longer shows a Script tile, or counts and practises script decks, for a language whose script learning is switched off (#1104).
- **Say no longer answers "no match" to every attempt (0.9.4 regression).** Since 0.9.4 Say fed the speech recogniser the app's own microphone stream, and on some phones (Telugu, Android) the recogniser answered no match to that stream every time, and the app showed it as final. A no match, or any other failure, of that listen is no longer final: the same attempt listens again the plain way, as in 0.9.3, and that result is the one you see. Fixes #1107.

## [0.9.4] - 2026-11-08

### Added

- **Find my level records how placements compare with your later reviews, so a maintainer can re-fit.** After a placement, the first reviews of the words it credited are compared with where it started you, on your phone; nothing changes automatically. Settings, Your data, "Share placement data" writes the per-skill records (start, range, how sure, profile version; no answers or words) to a file you choose to send. Refs #1063.

### Changed

- **Find my level accepts another correct word order.** When you build a sentence from tiles, an order the course itself gives to a sentence with the same translation is right too, so a sentence the course words two ways is no longer marked wrong for the other way. The constants Find my level reads (how much your declaration counts, how guessable each question is, how long it takes) now come from a profile per language and level that can be changed without a new version, and each placement records which one it used. Refs #1063.

- **Find my level's questions are ready in seconds.** Making a language's questions from its decks took about 40 seconds on a computer and minutes on a phone. It now takes about 5 seconds on a computer, and the first questions are ready in under a second there (about 2 to 3 seconds on a phone), so a first Find my level starts at once and the rest of the questions follow while you answer. Refs #1063.
- **The star shows what placement credited, hatched, and the Languages sheet shows where each skill starts.** Under the star's solid fill, a hatched layer reaches as far as the words placement credited and you have not answered yourself, with a legend ("Placed and earned 31%"); the outline still counts only what you earned, and a real answer to a placed word makes it earned. Under each skill on a language's sheet, the last check reads like "Read: unit 14, likely 11 to 17 · Fairly sure". A level found by the earlier check (the one that stopped at 95%) or by the first versions is now offered again with "Check again" (about three minutes), and a skill an earlier version marked Verified reads "Earlier check (not verified)". Refs #1063.

- **Find my level asks questions that cannot be guessed, and says where you start with a range.** The check now spends at most five minutes (about 22 questions, with "Keep going" or "See my result" at that point): word and sentence picks, building a word or a sentence from tiles, typing a word or the letters missing from it, saying a word (scored when your phone can listen), and "do you know this word?" with "I don't know". Each skill ends with a start unit and the range we are 80% sure of ("start at unit 14, likely between unit 11 and unit 17") and a word for how sure we are (Sure, Fairly sure, Not sure yet), never "Verified" or a chance of "none". You start at the low edge of the range, never above what your answers proved, and you can change any start. Say with nothing to hear you is "self-rated, not placed", Hear without a voice and Say without a microphone are "not tested", and Read and Write wait for the script when the letter check shows you do not read it yet, with a way to say "I do read it" and check again. A paused check from an earlier version is dropped, not misread. The questions are made once for each language, in the background from the moment you open Find my level, and kept on the phone; if you reach the first question before they are ready you see how far along they are, and you can leave and come back. After the sound fails twice in a row you are offered to carry on without it, and passing the letter check places the script's decks as read. Refs #1063.

- **Placed words are counted apart from the ones you answered.** Words, forms and letters that Find my level credited and you have not answered since are now "placed": the Words and Rules counts of taught no longer include them, the star's outline (known of taught) is earned only, and placed words no longer hold back new lessons or count as in progress. They are not known, so sentences that wait for them stay closed. The Words and Rules tiles now say "of 540 taught (+90 placed)", and the Level tile carries a "Placed" mark until a unit of that level has a review you answered yourself; the star's hatched placed layer is drawn with the new placement screens. A right answer is never recorded in the shape of placement credit, so an Easy answer can no longer be mistaken for placement. Credit you took back is not placed. Refs #1063.

### Fixed

- **Say records your voice at the same moment it is recognised.** On the Say drill, "Your recording" said "No recording yet. Replay records one." until you tapped Replay, because the phone's recogniser takes the microphone and the app could not also record it. On Android 13 and later the app now captures the microphone itself and gives the recogniser that same stream, so the attempt that was graded is already there to replay and compare, with no second recording. In a browser, a recorder starts with the recogniser and stops with it. If the phone's recogniser cannot share the microphone and hears nothing, the same attempt is listened to again the plain way instead of showing "no match". On older Android, or where the phone's recogniser does not take the stream, Say behaves as before (Replay records a take). Nothing is recorded when a listen is cancelled or fails, the take stays in memory only and is dropped when you leave the card. Refs #881.

## [0.9.3] - 2026-11-07

### Added

- **Delete a language's data from its sheet.** In Languages I'm learning, the round red bin next to the sheet's bottom button (Delete data) opens a dialog where you tick what to delete: that language's reviews (all dates, or only a range of days, both included, such as a period when someone else tested the app), its placement (the course asks for placement again), its language settings and its deck data. Delete stays off until you type the language's name. A backup is kept first in Settings, Your data, Recent backups, and nothing is deleted if it cannot be kept; afterwards progress, streaks, hours and card schedules for that language are worked out again from the reviews that remain, and no other language is touched. Refs #861.

### Fixed

- **The older placement test's credit is no longer treated like a Find my level credit.** Credit written by the placement test at setup or in the language picker is now stamped as its own kind, so it is never offered "Check your level again"; only credit written by Find my level in 0.9.0 and 0.9.1 is. Credit already stored keeps its meaning. Refs #1063.

### Changed

- **Placement credit no longer teaches "Adjust to me".** Words placement counted as known are no longer read as your first answers when the app fits its schedule to you, and they no longer count towards the 10% of new answers that trigger a refit. They are still scheduled as before, and your own answers are read as always. Refs #1063.

## [0.9.2] - 2026-11-07

### Fixed

- **Placements made by earlier versions can be checked again.** If Find my level (0.9.0 or 0.9.1) placed you too far into a course, the language's sheet now says "Check your level again". It runs the same check on the skills it credited, then shows "Your level, before and now" with "Use the new level" and "Keep the old level"; nothing changes until you choose. Using the new level takes back only the credit placement wrote above it (words you have reviewed keep their reviews, and nothing is deleted from your history), and Keep the old level changes nothing but the choice. Backups carry the choice; a backup restored into an older version brings the credit back, flagged again. Refs #1063.

### Changed

- **Letters known from English no longer count as knowing the language.** A script you know from another language (Latin from English for Spanish, Devanagari from Hindi for Marathi) now counts for the script lessons and the script check only, so Find my level offers "Find my level" instead of "Verify what you know" for a course whose words you have not claimed. Nothing you set on the Languages page changes.

## [0.9.1] - 2026-11-07

### Changed

- **Find my level: questions are harder to guess, and a weak result is never shown as your level.** A word's wrong meanings now look as much like the word, in letters, as the right one does; verb-table cells ("dormir (to sleep) — yo") are no longer asked as words; and a question whose options give the answer away counts for nothing. What a skill is placed at is now the highest unit the answers prove with 99% confidence, never the most likely unit: the result and the checkpoint read "Read: at least unit N" while a higher unit is more likely, and "from the start" when nothing is proven yet, and Stop here places exactly there. A run asks more questions to prove a level (a learner who answers by guessing is placed at the start). Verified still needs 95% and a path complete to B1.

## [0.9.0] - 2026-11-06

### Added

- **Reviewers see the deck builder's questions.** When a deck builder was unsure of a card (a gender, a tone, a part of speech), the card is asked first in the daily questions, and a note, Question from the deck builder, shows on the daily question and on the card's review. It is a hint, not part of your answer. The questions come from a small file beside the decks that the app downloads when the daily questions open and keeps for offline; learners see nothing, and apps without this change never ask for it.
- **Add a language lists Popular first, then everything in one alphabetical list, and marks each language's level and verification.** The eight popular languages (Bengali, French, Hindustani, Japanese, Kannada, Mandarin Chinese, Marathi, Spanish) come first, then all languages by name instead of by family; search covers both. Each row has the A1, A2, B1 line (empty for a language with no decks) and a flag that says, in an icon and a word, whether native speakers have checked the course: Not at all, Somewhat or Completely (every language is Not at all for now), and the language's details say it in words. The pill rows on the Languages page now scroll with an edge fade and the Learning, Know, Speak row lines up with the rows below it.
- **Your phone buzzes a little as you use the app.** Settings > Look and language > Vibrate on touch (on by default, saved per profile and in backups, not shown on the web or desktop) turns it off. Each kind of touch has its own feel: a tick for a pick (the language wheel, tabs, segments, sliders), a tap for a row, a firmer press for a rating or a switch turned on, a heavy thud for deleting or restoring, a quick rising double for success (a finished session, a backup, a restore) and a slow level double for a wrong answer or a failure; the four skill pills each feel different (Leave a tick, Learn a tap, Know a press, Learnt a rise). With a screen reader on, only the ones that carry a meaning stay.
- **Wallpaper colours work on Android 12 and later.** Settings > Look and language > Wallpaper colours (off by default, saved per profile and in backups) makes the app's colours follow the phone's wallpaper; the Colour row says it is following your wallpaper, Contrast and Pure black still apply. The row is not drawn on the web, iOS, desktop or Android below 12, and a phone that gives no palette keeps the chosen colour. No new dependency: a small channel call reads the system accent colour.
- **The web app opens with no network after one visit, and can say how to install it.** A small hand-written service worker keeps the page, script, engine and fonts (Flutter 3.47's own caches nothing; the newest copy is used whenever the network answers, and deck downloads are never touched). A quiet card on Today, web only, offers Install in Chrome or says "Tap Share, then Add to Home Screen" on an iPhone, hides for good on Got it or for a week on Later, and never shows in the apps or once installed. Your data has a Storage group, web only: whether the browser keeps your progress, a button to ask it to, and that clearing the site's data deletes it. Refs #1012.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Decks, new and corrected, now reach apps only through this release: until you update, the app keeps the decks it already has. Nothing changes in what you see or in your progress.
- **The web app speaks and listens, and draws nothing a browser cannot do.** Saying a word uses the browser's speech recogniser where it has one (Chrome, Edge, Safari) and says so where it has not (Firefox); a browser listens online only, so it asks first, in Find my level and placement too, and declining leaves Say not tested. Settings no longer shows Reminders or Updates in a browser, reports open your mail app, and the microphone words name the browser, not the phone.
- **Find my level asks how well you know the language, then checks you.** It first asks "How well do you know the language?" with only the answers the course supports (Expert, Advanced, Amateur, Beginner; a course with only A1 written offers Beginner and Amateur, and a course below A1 offers no check). Back cancels it and writes nothing; Beginner starts from the beginning with nothing asked. The questions come from the course's own decks and run as long as they need, with a pause every 25 questions where you see where you stand and choose Keep going or Stop here; leaving part-way keeps the run for 7 days. At the end each skill is credited up to the level it was placed at, and a course written to B1 can mark a skill Verified. A skill marked Know is verified first ("Verify what you know"), then "Fit my level" checks the rest; a check never changes a skill's Leave, Know or Learn.
- **Find my level shows how sure it is.** The result lists each skill with where you start in plain words, a name (Not sure yet, Fairly sure, Sure, Very sure, Verified), a calm note when it is low, and the percentage one tap away; a skill that could not be tested says why. The Languages sheet shows the same names under the skill rows once a level check has been done (placement plan step 5).

### Fixed

- **A dimmed Colour choice is no longer read as choices.** While Wallpaper colours is on, a screen reader hears the Colour heading as disabled and the line that says why, not four colours it cannot pick.
- **Find my level is steadier.** With only Hear to check and no voice on the phone it now says nothing could be checked instead of reporting a level; a paused run is dropped if its voice or microphone is gone; two listens in a row that heard nothing give the microphone up across questions, not only within one; a heard question whose sound will not play can be skipped without counting as a miss; a course with no A2 mark but written to B1 offers Expert; and a run that cannot be written keeps its paused run.
- **A paused Find my level run this phone cannot carry on says so, and a result that cannot be saved no longer spins.** The paused run is deleted only when the new run starts, and a failed save shows a message with Try again and keeps the run.
- Find my level no longer switches Speak and Hear to Learn: it downloads the language's decks if they are missing, then opens placement, and changes no skill.
- **Ticking a course in Languages you review is what keeps its decks; a Know language keeps none.** With no course ticked (including a learner who never opened Languages you review), nothing is reviewed and the decks of a language you only know are removed at the next app open, as the note on the Languages page already says. Existing learners who have decks of a Know-only language and no tick will see them removed once. Tick the course to download them again and keep them; unticking releases them for removal. A language now counts as known for review only when its Hear, Speak and Read and Write in at least one script are all Know.
- **A language you review no longer says its decks will be removed.** The Languages page and a language's skills sheet marked a Know language for removal, and the app removed its decks at the next open, even when a course taught in it was ticked in Languages you review. Ticked courses you can review now keep their decks.
- **Languages you review lists only the courses you can review.** Courses whose languages you do not know, or whose scripts you do not read, are hidden instead of greyed, and an info button explains that only decks for languages you know are shown and that the app verifies this. A ticked course that no longer qualifies stays listed so it can be unticked.

## [0.8.6] - 2026-11-05

### Fixed

- **"Your recording" is there right after a Say drill's first attempt.** The microphone is now also read while the phone's speech recogniser listens, in memory only and handled exactly as a replay take, so the first spoken answer can be replayed without saying it again. It starts only after the recogniser has the microphone, and switches itself off if listens start failing to match while it runs, so a phone that cannot share the microphone behaves as before and "Replay" still records a take there.
- **Find my level starts the language.** Tapping it on a language whose decks are not on the phone now starts learning it and downloads the decks, with progress and the usual errors, then opens the level check when they arrive, instead of a message asking to start learning first. The "Tap a skill to practise only that" card on Today has even padding all round.

## [0.8.5] - 2026-11-04

### Added

- **The web app installs to an iPhone's home screen.** The page now carries the iOS home-screen icon, standalone-mode and theme-colour tags (light and dark), a viewport that covers the notch with the notch and home bar kept clear, a relative manifest `id`, `scope` and `start_url` that follow the Pages sub-path, and no double-tap zoom, rubber-band scroll or text inflation. The web build asks the browser to keep its storage, and words wait for a first tap on a speaker before they play by themselves, as iOS Safari speaks nothing otherwise. A test checks the branded page and manifest (#1012).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **The web app keeps its decks and script fonts across reloads.** Downloaded decks and the Indic and Naskh fonts are now saved in the browser's own storage (IndexedDB), so a reload opens with them, with or without a connection, instead of downloading them again. The app checks the index at most once a day, as on the phone, and downloads only the files whose hash changed. A browser that denies or fills its storage (a private window) keeps them in memory for the visit, as before; what is stored is versioned, checked against the index's hashes, and bounded at 64 MB, oldest first (#1012).
- **The How you learn popover is flat and full width, and the old Adjusted to you card is gone from Today.** The popover opened by the info dot above the skill tiles is titled with the language ("How you learn Telugu") and lays each skill out as a plain section across the whole width, with thin dividers instead of cards. The "Adjusted to you" card at the top of Today is removed; each skill's arrow stays, and the full page is still reached from Settings and Progress.

## [0.8.4] - 2026-11-04

### Fixed

- **The IPA switch now reaches the rest of the screens.** With "IPA replaces transliteration" on, the rules tables (the unit page's and the drill's), the rule card, the minimal-pair popup and its feedback, the "looks like" and "sounds like" partner lines, grammar search results and the pair drill's feedback show the IPA in the transliteration's place. The grammar drill does it for languages written in Latin letters too, with the IPA moved up as the main line. A line that does not show a reading (the passage list with readings off) no longer shows the IPA in its place (#697).
- **"IPA replaces transliteration" now applies everywhere.** The grammar drill (its prompt and its table), the unit page's word rows, the set and match drills, the Hear and choose-the-word options, placement's words, the situation sheets, the passage list and the "why is it closed" sheet still drew the transliteration of their own, whatever the switch said. They now go through the shared reading lines, so with IPA on and the switch on the IPA takes the transliteration's place, drawn left to right in the IPA fonts, and typed answers are unchanged (#697).
- **Today no longer offers work the session does not have.** After the daily drill, the ring read "Continue", "14 of 15 min" and "1 review", and a tap found nothing. Today counted cards already reviewed that day as reviews still to fill the time, which the session never asks twice. Both now read one pool, a session ends only when no round is left, and the day that has ended shows a greyed ring at "15 of 15 min" with no pending chips; tapping it opens the summary (#1007).
- **Today's numbers match what you can do, and the day ends on the summary.** Each skill tile shows every card waiting in that skill, even when the day's minutes cannot hold them all, and the number is exactly what tapping it starts; a skill that cannot run now (no voice or recogniser yet, sound off, no microphone) shows 0. Under the ring, the "N review" and "N new" card counts become the minutes left for each, such as "5 min review" and "2 min new". A hint above the tiles, "Tap a skill to practise only that", ends in an info dot that opens a short popover of how skills are fitted to the language shown. Quick revision is removed from Today. The finished-day ring is darker, shows the day's total ("23 min today") once Keep going time exists, and opens the summary, which now carries Keep going (a Keep going stretch shows the time taken counting up, with a full bar); the blank "Nothing to drill" and "No cards answered" end screens give way to it (#1009).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **Keep going serves the closest-to-due cards and new words, and says so when there is nothing worth doing.** After the day's minutes are done it reviews cards due soon (never more than two days early, nor while still too fresh to be worth it, by your own fitted memory) and teaches new words within the day's 15 plus 5 for the stretch (fewer while reviews pile up, none while catching up), reviews first while a backlog waits. When neither is worth doing, the summary says "All caught up" instead of offering Keep going (#1010).

## [0.8.2] - 2026-11-04

### Fixed

- **Say no longer marks a short or long vowel as wrong.** A speech recogniser cannot reliably hear a vowel's length and returns the dictionary spelling, so a word heard that differs from the answer only in vowel length (అక్క for అక్కా) is now "Close, mind the vowel length" instead of "Not quite", with the contrast shown as a hint and no red. Typed answers are unchanged (#1001).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **Learn and Relearn use the shared screen.** The card-by-card walk now has the same header, skill pill and single card as every review screen, with the swipe and the chevrons going on and back (#509).
- **One look for every question.** Teach cards, sets, every review question, the reading passages and the level check now share one screen: the same header, a pill in the skill's colour ("New word · Recognition"), one card, and one place for the buttons. The drills and the level check have no Continue button any more (Continue stays on the setup screens): swipe, or tap the arrow on the edge, to go on, and swipe back in a review to look at an earlier card, which you can see but not change. A wrong choice or picture shows the right answer and the one you chose; a wrong word order shows the right order and yours. The Say result shows what the phone heard (in script, with its reading or IPA) and a Your recording row that replays your own voice, or records the word again where the phone cannot keep the audio of your answer (#509).
- `tools/validate_decks.py` is much faster, about 30 to 40 times on the whole of `decks/`, and prints exactly what it printed: each YAML file is read once, by libyaml where PyYAML has it, and the files are checked by several worker processes (`--jobs N`; `--jobs 1` is one process).

## [0.8.1] - 2026-11-02

### Added

- **Six more languages on Add a language.** Afrikaans, Dutch, Ukrainian, Indonesian, Persian and Pashto are listed with no course yet, as Portuguese and Catalan are, and Persian and Pashto sit in a new Iranian family and are drawn in Noto Naskh Arabic, which they offer to download. Indonesian is now a language of its own, no longer found as an alias of Malay, and Malay teaches Malaysian only. Classical Sanskrit is the name of the Sanskrit course. Hebrew and Yiddish offer the Hebrew font to download; Santali's Ol Chiki font waits for its course (owner, 2026-11-02).
- **The first launch places each language you chose to Learn.** Before the app opens, each such language goes straight to its level check once its first decks are on the phone. Under the first question, "Start at the beginning" places nothing for that language and goes on; the close button instead stops the check and keeps what it found so far. Each result is saved as it is done (owner, 2026-11-02: "It should be offered, and skippable to start at the beginning.").

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **Placement uses sentences, not writing.** The level check's closing questions are now the review's tile question for a deck of sentences or phrases, a word is written only when it is a single word with one valid spelling, and any other deck is a choice; the whole check, its result and its feedback with Continue now run in the same screen as the daily review, and it no longer asks whether you know the language, whether you read a script, which language to learn from or whether to learn the alphabet, which your skills already say (owner, 2026-11-02: "There should be no write questions unless the answer is very specific. Use sentence formation questions." and "Language choice itself is now unified. Use the new paradigm.").
- **Japanese cards can be written in kanji.** From the first kanji unit on, a card's target is in kanji with its kana reading shown under it, as Chinese shows pinyin; example sentences get a kana line too; kana-only learners see kana, and earlier cards are unchanged. The deck checker now requires a kana reading on every kanji target and example and refuses a reading with a kanji in it; no Japanese decks use it yet (owner, 2026-11-02, ADR-0053).
- **Language rows show the skill icons and script letters.** On the Languages page a Learn chip shows its skills' icons beside the cap, and each script chip starts with the first letter of the script's sample word, so a language in two scripts shows two chips told apart; the skills sheet is unchanged (owner, 2026-11-02).

### Fixed

- **The IPA's script is read only.** The details of the IPA on the Languages page no longer say you can write it.
- `assets/languages.yaml` gives English Braille the `iso639_3` its decks carry, `eng`, as the file says its field does.
- **The IPA reads out as the IPA.** With IPA replacing transliteration, a screen reader says "In the IPA" and the sound, not the slashes, and it is always drawn left to right.
- **The PIN delete button has a full name.** A screen reader says "Delete last digit" for it; the tooltip stays "Backspace".
- **The IPA and English Braille show on the Languages page.** Courses you learn or know in either now appear in Learning or Know, and in Add a language and the first launch's list, with only the pills that mean something: the IPA has Spoken and a read-only script pill, braille has the script pill alone; older lists read as skills with no change to your data.
- **No more "write the word" for a sound description.** The level check no longer asks you to write the Bengali, Hindi or Telugu for a description such as "clusters at the start of a word, in Sanskrit words and loans"; cards that the drills never ask you to write, such as the sounds, spelling and register cards, are only chosen among, never typed.

## [0.8.0] - 2026-11-01

### Added

- **Skill pills by colour and icon.** The skill pills on Languages and its sheet are now icons only, coloured by level (red block icon for Leave, pale yellow with a cap in a ring for Learn, yellow with one small tick in a circle for Know, dark green with a bold double tick for Learnt) and show only the icons of the levels reached (eye, eye and keyboard, ear, ear and microphone); a touch and hold names the level in a word or two, and a screen reader reads the plain phrase (owner, 2026-11-01: "Skill pills: perfect. Just differentiate between double tick and single tick.") (#977).
- **First launch asks what you know and what you want to learn.** After the sound check an explanation screen says what Learn, Know and the pills mean, then the Languages page's own list and skills sheet let you add languages and set each skill, with a Know sheet in the language's own script first for a language in several scripts (English under the question only; Hindustani's Perso-Arabic answer is written in Perso-Arabic script, right to left, marked as an unchecked draft); answers are saved as skills with the older lists in step, and a language set to Learn downloads at once (owner, 2026-11-01: "During onboarding, show the language screen and explain the options, and then let the users choose what they know and what they want to learn.") (#979).
- **Tooltips on every button.** Every icon-only button now shows a one-word label on a long press or hover, two words at most, and a screen reader reads it: Back, Close, Edit, Remove, Locate, Symbols, Backspace and so on, in place of phrases such as "Save every change" or "Where I am". The big speaker, the backup cloud button at large text and the matching drill's hear toggle had none or a sentence (owner, 2026-11-01: "All buttons in the UI must have toast. That explains in natural english, but extremely concise. If one word can do it, never ever use 2").
- **Decks of a script you skip get their own box.** Learning only one script of a language, such as Hindustani in Perso-Arabic only, now marks the first unit of your script "Your script" and lists the decks of the script you skipped in a box named for it ("Devanagari · not in your scripts", with its deck and card counts and a line saying why), with an Add it button that opens the language's skills sheet, instead of under Other decks (owner, 2026-11-01, screen 4 of the skill-pills mockup, options C and D).
- **IPA in place of the transliteration.** A new switch under IPA pronunciations, IPA replaces transliteration (off by default, saved in backups), shows a word's IPA where its transliteration was, on the word sheet, the deck's word list, the recognition, choice, picture and pair drills, reading passages, and example sentences (the teach card keeps its underlined IPA button and shows the IPA once); it only applies while IPA is on and is greyed out otherwise (#697).
- **Language family tag.** The i panel on a language's sheet on the Languages page now shows its family, such as Romance, Indo-Aryan or Dravidian, as a small tag beside the course badge; a language with no family shows none (#698).
- **Typing answers in more scripts.** Answers are now read as written for Lojban (`ui` for `.ui`, `lonu` for `lo nu`, `h` for the apostrophe), Urdu and other Arabic-script text (Arabic keyboard letters and digits, vowel marks left out or put in) and Sumerian determinatives (`nanna` and `dnanna` are both right for ᵈnanna); Egyptian ḥ can be kept apart from h in its romanisation file (#616).
- **A splash screen with a loading bar.** Every cold start now opens on the app's mark and name over a thin bar that fills as the review history, the courses and Today's first numbers are ready, for at least two seconds and until all three are, then fades out (not at all with animations off); a line under the bar says which is under way (owner, 2026-11-01: "The performance is still not instantaneous. Leave it. Better add a splash screen with a loading bar (min 2 s, max till all calc ends)"). It does not return when the app is reopened from the background.
- **Reviewers can add an accepted answer or refuse a synonym.** Suggest a change has two new boxes under Meaning, Another accepted answer and Not a synonym (English meanings only), each adding one word a suggestion (ADR-0050, #924). The app stops an empty word, one the card has already, one of the card's own answers, several answers split by `;` and an accepted answer the card refuses, says why, and sends the rest in the review mail as `alt_native` and `not_synonyms`. Another reviewer's proposal of either shows with Accept, Edit and Reject, and a sent word reads accepted once the card has it.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **Plain toasts.** Changing a skill on Languages now says what it means ("Hindustani: you’re learning speaking and listening", "you already know reading and writing Devanagari", "not learning sign language now") instead of the level names Know, Learn and Leave; removing a language, finding your level, copying the reviewer code, marking a unit done and a word with no sound symbols are in plain words too, as are the lines beside them on Languages (owner, 2026-11-01: "make the toasts sound natural, do not depend on our invented skill names. People do not know what those are").

## [0.7.1] - 2026-11-01

### Added

- **Generator for the planned languages' paths.** `tools/gen_planned_paths.py` writes the path file of each planned language with its whole plan to B1, the first-words unit written and the rest planned (#959).
- **Decks that need a newer app say so.** The deck index can now name the app version a language or deck needs (`min_app`, ADR-0052). An app older than that does not download it: Add a language and the language picker grey the language with Needs app and Update, which opens the newest release's page; a language on the phone shows the same Update beside its line; and Languages says how many new decks need an app update. Phones before this version ignore the field, so keep a new language hidden until most have updated.
- **Planned languages are listed.** Add a language now lists 47 more languages that have no decks yet, so the scope is clear: Portuguese, Italian, Arabic, Thai, Swahili, Quechua and the rest of the language-paths scheme, the ancient and reconstructed Mycenaean Greek, Sumerian, Egyptian, Proto-Indo-European, Vedic Sanskrit, Latin, Old English and Middle English, the Archaic, Classical Attic and Koine stages of Ancient Greek, Pali, Imperial Aramaic and Ashokan Prakrit (the last in Devanagari until a Brahmi font is added), Indian and American Sign Language (one skill, Gestures, in place of Speak, Hear, Read and Write: recognising a sign and making one, with one state for both and its own icon, a raised hand, and a Gestures filter that shows only while a sign language is listed; owner, 2026-11-01: "It is one skill, tested both ways. One cannot write a script without being able to read it."), and Klingon, Sindarin, Quenya, Dothraki and High Valyrian. Each shows as having no course yet, under new families such as Slavic, Hellenic and Afroasiatic. Arabic now has its own script name, apart from the Perso-Arabic of Kashmiri and Sindhi, and a search typed in Arabic, Odia, Linear B, cuneiform or hieroglyphs is told apart correctly (#959).
- **Fact languages in Settings.** Settings, under Your languages, has a Fact languages row that opens the same choice as the button on Today's fact card, so the two stay in sync. Its second line names the languages the fact is shown in, or says All known languages while nothing was chosen. It is there even when only one language is known.
- **A "What's new" sheet after an update.** The first launch after an update shows the headline of each change in the new version as a bullet, once per version and never on a fresh install; Settings > Updates > What's new keeps the full notes (#944). From now on each CHANGELOG line starts with a bold headline, as this one does (AGENTS.md, "Changelog entries"); `CHANGELOG.md` is bundled in the app so the sheet reads it offline.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- **One pill for speaking, one for each script.** On Languages, Speak and Hear are now one Spoken pill that cycles Leave, Learn, Hear, Hear and Speak, and a script's Read and Write are one pill that cycles Leave, Learn, Read, Read and Write. The two Know levels are marked with a tick and the extra skill's icon (microphone or keyboard). Stored skills, backups and Today's tiles are unchanged.
- **Cards swipe, and IPA sits behind a dot.** A situation sheet's cards (the info mark on a sheet's card) now swipe from one to the next, with the numbered chips showing where you are; the Previous and Next chevron buttons are gone. Wherever a card shows its IPA (the word sheet, the teach card and the recognition, choice and picture drills), a small info dot beside it opens the sounds of the IPA with their examples and Practise, instead of listing them under the card.
- **Compact skill pills, fixed English, Latin known.** On Languages, each language's skill chips are as wide as their icons and share a line, instead of one full-width bar each; Know is a little darker so it differs from Learn; English is always Know with the double tick and cannot be changed; and the Latin script's Read and Write are Know in every language written in it (a saved Learn of it becomes Know once). The second Review switch under Your languages is gone: the fit-your-level lines show for a learner signed up as a reviewer, under Review decks.
- **Where I am is an icon.** On Decks, Where I am is now a small icon button on the right of the path, named by its tooltip and read aloud as "Where I am", and the Add deck button is gone from Decks: adding a deck from a file stays in Settings, under Your decks (#475).
- **App log range.** The App log has three choices above its lines: Last 10 minutes, Since the app started (everything after the latest start) and All, as before. Copy and Export take only the chosen lines, so a bug report carries just those (#713). A Since the profile was opened choice follows with profiles (#204).
- **Deck search opens the course.** Tapping Add the course in a deck search now opens Add a language with the course's name already in its search, instead of the plain Languages list (#918).
- Natural Bengali and Hindi daily facts: the daily fact now reads naturally in the fact language you choose, with the Bengali and Hindi fact texts re-translated.
- **Faster start (#857).** The app shows its first screen without waiting for your review history to be read: it is read while the decks load, and Today waits for both. Listening and Say stay in Today's counts while the phone's voices are still being asked, so the tiles no longer appear late or jump, and the voices are asked all at once. Opening also rewrites only the saved card states that changed. Timing marks for the start go to the app log.
- **Today's tiles show at once.** On launch Today draws its skill tiles from the numbers it showed last time, kept in a small saved summary, instead of a spinner while the decks load; a tap on them waits until the live numbers replace them a moment later. The summary is ignored after an update, when your languages or skills change, or on a new day (#857, #875).
- **Less rework at start (#857).** Checking the phone's voices or the speech recogniser when it finds nothing new no longer throws away the session queues and kept values worked out for every language; the path and placement are still worked out again. The Decks and Progress tabs are no longer built for the first frame: they are built one per frame right after it, so the first swipe finds them ready.
- **Start without freezing on a long history (#857).** Opening the app now sorts and replays your whole review history on a background isolate instead of the screen's own, then writes the saved schedule and builds the progress aggregates from that one result; the numbers are the same, and if the background isolate cannot run it replays in place as before. Progress still waits for it, and nothing is written until it is read. Mastery and the Progress numbers still walk the log on the screen's isolate (#857 item 1 remains).
- **Progress no longer stutters on a long history (#857).** The words mastered, the star and its charts over time, and the weakest tags are now worked out on a background isolate, one job for each language at a time, instead of on the screen's own. The tab shows a spinner the first time it opens, then the numbers it had last while newer ones are worked out; the numbers themselves are the same, and if the isolate cannot run they are worked out in place as before. The unused `practisedLanguages` is gone.
- **Start without replaying your history.** The app keeps the result of replaying your review history in a new table (`replay_snapshots`, migration 10) and opens from it while the history, the leech actions, the fitted parameters and the app version are exactly what it was made from; after any change, a restore or an update it replays as before and keeps a new one, in the background once you pause. The numbers are identical, a damaged copy is ignored, and the app log's startup marks say `snapshot loaded` or `review log replayed` (#857).

## [0.7.0] - 2026-10-31

### Added

- A minimal-pair button on cards (#423): a word with a pair note shows Compare with its partner in its "Sounds like another word" block, on the teach card and, once a question is answered, under the answer. It opens a popup over the whole screen, in a rounded border with a cross at its top right, with the two words side by side (stacked only when a script, reading or meaning would wrap), each with Play and Slow; Say one, which shows what the phone heard and which of the two it matched, never right or wrong; and Which did you hear, which plays one at random for you to tap. Practice only: nothing is recorded
- Picture choice (#91): a word that has a picture is asked, on alternate Recognition reviews of a card, unless the card is taken into a match-pairs group, as the word shown (or played, where the phone has a voice) and its picture to pick from four of the same deck's, two by two, in place of the meaning choice. It is a form of Recognition: recorded as Recognition, no schedule of its own. The pictures are never twins, near-twins or words that mean the same, a deck with fewer than four pictures never asks it, and a screen reader hears "Picture 1 of 4" until the answer is in.
- Typed notes show one at a time (#421): the teach card and the answer reveal show one of a card's notes, chosen at random, and every note of the card shows once before any repeats (a new round never opens with the last note shown); the word sheet still lists them all. A card with one note, or the old text, shows as before. `tools/propose_pairs.py` lists proposed `pair` notes, words whose IPA differs by one segment between very close sounds (length, aspiration, dental and retroflex); it changes no file.
- A Wiktionary link on a word's sheet (#422), for the word and its base words where the deck marks that Wiktionary has an entry; it opens in the browser and nothing is fetched until it is tapped
- Situations on Today (#724): six buttons, each in a colour of its own, open sheets of key phrases and words for everyday moments, with unlearned cards marked, Practise this sheet, and an inspect view of each card. A situations file per language lists real card ids (`kind: situations`, checked by the validator); Telugu has a first taxi sheet, and courses without sheets show the buttons dimmed with an Upcoming pill. A sheet's session teaches at most nine new cards at once, and Practise is off, with the reason beneath it, when nothing on the sheet can be taught or revised. The index lists the file under its own `situations` key, so the released app never sees it.
- `not_synonyms` (ADR-0050, #924): a card's native side (a single-file card, a ref or a layer's entry) may list typed English answers the synonym sets must not accept for it, the escape for a set partner of the wrong sense; the card's own answers and `alt_native` are never blocked. The validator checks its shape and `tools/validate_synonyms.py` checks it against the sets. Released apps reject the key, so no deck uses it until a release after this one.
- Reviewer proposals `alt_native_add` and `not_synonyms_add` (ADR-0050, #924): a proposal can add one accepted English answer or one refused synonym to a card's native side. The validator checks their shape, the review bot appends an agreed one to the card's list (leaving for the owner a refused word that is one of the card's own answers or that no set would accept), and `tools/synonym_candidates.py` lists the pairs several cards share as candidate sets. The app's reviewer mode does not offer them yet.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Deck and unit pages learn by a card-by-card walkthrough (#694, ADR-0024): Learn, or Relearn once every card is taught, walks every card on the teach card in place of the drilled lesson, taught or not (the deck page's cards in view; the unit page's every deck in order, each card showing its deck), and a sentence still waiting is walked and logged too. The unit page's Continue bar is now this one control, with "N new · M due" under it. The first view of an untaught card appends one review-log row (graded 0, in recognition, `asked: teach`) so FSRS starts it at the lowest window; a repeat view writes nothing, and accuracy, lapses, the FSRS fit, study hours and streaks skip the row. Today's lesson is unchanged.
- Validator: an English card meaning with a sentence break and no `;` is an error, since the typed-meaning grader accepts alternatives only across `;` (#924). Four cards whose sentences must all be said are listed in `MEANING_ALL_REQUIRED`.
- English is known by default, in Speak, Hear, Read and Write, for every learner, and the Latin script is known for everyone (#926): an existing install gets it at the next app open, a new one after setup; a choice made on the Languages page is kept. Learn stays Learn, so the diacritics of Spanish or French are still taught.
- Today's fact card has a small button at its top left that opens the languages the fact is shown in (#926): a box for each language you know, at least one always checked, kept for each profile; a fact missing a text in a checked language leaves it out, and English stands in when nothing else is left.
- Languages is one page for the languages you know and the ones you learn (#907): each language has four skills, Speak, Hear, Read and Write (Read and Write per script), and one pill per skill cycles Leave, Know, Learn. One Learn skill downloads the language's full decks; a skill changed to Learn is checked (a sound test, or the script showing on the phone) from the sheet's Check button; a language with every skill Leave goes back to the pool and its decks go at the next app open. The list shows icon chips, filter pills and the minutes a day for each language (a stepper, 5 to 60); Find my level, Placed words, a deck update check and a details panel are on the sheet, and a Review switch in Settings (off by default) turns on the fit-your-level prompts. Settings has one Languages row in place of Languages I know and Languages I'm learning; current learners' lists read as skills until they edit.
- Languages: a language's decks are kept while any profile still learns it, a profile whose own list disagrees reads its own, an unreadable stored entry is no longer taken for Leave, and the search field uses the field corner radius (#907).

- The day's session runs on a clock, not on a fixed set of cards (#886): the time is the minutes a day, the header shows a ticking countdown of the time left in place of the card count, and the clock pauses while one screen has been showing for more than 30 seconds. It builds a round at a time, reviews and new words in the ratio the time left asks for; with nothing due it teaches up to 15 new words, asks each twice with older reviews mixed in, and fills the rest of the time with the cards closest to due. Teach cards now record their time, which counts toward the day's minutes and the hours.

### Added

- Reviewer daily questions (#519): a reviewer can answer a few short questions a day that the app writes from the cards, about the weakest data first (a meaning, an example, a confusable, a recording; unverified data before Wiktionary's). Yes or No with fixed reasons and an optional line for the mail; a recording can only be flagged. The number a day is chosen in a new step of How reviewing works and in Settings > Reviewing (default 10; what is not answered waits). The answers go in the same mail as the reviews that wait: one mail, a file for each deck and each language of answers, sent from either Send answers or Send review. The mail job files one issue with counts only, and the review bot tallies the answers in `review-answers/`: two agreeing Yes settle a data point right, and a new optional card field `verified` lists the settled points so the app stops asking (validator, parser and `content_sha256` know it; the bot writes it only once a released app reads it, `WRITE_VERIFIED`). The first No opens a pull request for the data point and the next answer decides it: the same answer merges it, a Yes closes it for good; a flagged recording that is merged is taken off its card (and its file), which then uses text-to-speech, and any other point is a flag note for the owner. Picture proposals have a question type and a pinned-file answer, waiting for a source that keeps them; the open contribution form comes later.
- Typed English meanings accept a word that means the same as the card's answer (#924, ADR-0050): the app reads sets of absolute synonyms from a bundled file (`assets/synonyms/en.yaml`, CC BY-SA 4.0, empty until the first sets are added), and a typed word of the card's set is right, with a hint under the answer ("Also: take care", or "Also right" for a longer one). It takes an optional article (and "to" on a verb card) before the word and nothing after it, finds regular endings by rule (-s, -ed, -ing, -er, -est; -elled and -eled are one spelling), and forgives a typo of a synonym as it does of the answer itself. A missing or broken file means no synonyms. The Sources screen credits Wiktionary and Open English WordNet for the sets, and CI checks the file with `tools/validate_synonyms.py`.
- English synonym sets: batch 0, 201 regional spelling variants (#924)
- Reviewers see and correct every card field (#508): Suggest a change is grouped (the word, meaning, examples, base words, related words, notes, picture and sound, facts and sets, place) and shows every field a card carries, with a pencil on each item of a list (other senses, examples, synonyms, antonyms, confusables, minimal pairs, forms, collocations, facts), **Add** at the end and **Flag as missing** on a field with no data. Each item has **Looks right**, with a count of what is left to check beside the field's name, and a checked item moves below the rest; Wiktionary's items are marked semi-verified and come last. The narrow IPA, the frequency, the image, the recording and the set card are flag-only, and a **Teach-card warning** box opens a picker of the card's own warnings (no automatic choice). The review file carries the new suggestions (`flag`, an item's `word` and `action`) and `items_right`; the review bot leaves the list items, the facts and the flags for the owner, as it does an example or a picture, but applies a gender, a register, a `hears` mark and a teach-card warning like a reading, each only with a value the field may have: other reviewers see them with Accept, Edit and Reject.
- A long press on a button without text shows a small hint, one word where one word is enough (#913): the icon buttons, the skill pills, the practise and microphone buttons. It is one themed `Tooltip` behind a shared `Hint` widget, and a test fails for a new `IconButton` without `tooltip:` or an icon-only control without a hint.
- The hints follow-up (#913): the Languages page and sheet icons (Add, Update, Info, Delete) and the bug icon on every screen show one word on a long press, and a skill pill shows only its skill and state ("Read: Know"); the pills still cycle on a tap.
- The Sources screen credits Wiktionary for the narrow IPA: "Pronunciations in [ ] adapted from Wiktionary, licensed CC BY-SA 4.0." Tapping it opens Wiktionary, and the decks' licence row opens the CC BY-SA 4.0 text. The deck docs carry the same line.

- The app removes its own junk, at most once a day a few seconds after it starts and again after an update (#493): update APKs other than the one waiting to install, half-written `.part` download files and copies of a backup made for a restore older than a day, and report attachments older than three days. Your backups, decks, progress and settings are never touched, and each run that removes something says so in the app log.
- The Decks search forgives typos and takes tokens (#527): "travl" finds Travel and "numbrs" the numbers units, looked for only when nothing matches exactly and then marked "Close matches for ..."; `kind:` (words, grammar, script, reading), `status:` (not learnt, learning, learnt, forgetting, struggling, set aside) and `theme:` (this course's themes) become chips inside the bar, with a menu of their values; each result shows its kind as a chip that narrows the search when tapped; the tokens are offered when the search is opened, with the path dimmed behind it, and the first tap on ✕ clears while the next closes; a theme may carry search tags (`travel` on transport); a query in a script the course does not read offers to switch course, add a course or add the language to the ones you know; the card list has no cap and is built as it scrolls. Finishing it: it searches through a SQLite FTS5 trigram index (a pure-Dart matcher stands in on the web or where SQLite lacks FTS5, ADR-0049); the chips share the bar's lines with the text; a tap on the dimmed path closes the search; a swipe on the bar runs the same search in the next course; "Add the course" opens the language picker at that course; a grammar table's rows are found as words by lemma, reading and gloss; and a word taught in several decks is one row that says "In Family and 1 more deck".
- The daily reminder (#90): Settings > Reminders has a switch and a time. It shows one notification a day, at the time you pick, on days with cards due, saying only how many are due; tapping it opens Today. Android 13 and later ask to allow notifications when you switch it on, never at launch, and a refusal leaves it off and says how to allow them. It never fires while the app is open, and is scheduled inexactly, so it needs no exact-alarm permission. It adds the `flutter_local_notifications` plugin (agreed with the owner, 2026-10-30).
- `tools/import_phonetic.py` writes each card's narrow `[ ]` IPA from Wiktionary (the language's kaikki.org dump, downloaded once into the git-ignored `.cache/phonetic/`) into `phonetic`, with `phonetic_source: "wiktionary"`, and `tools/derive_phonetic.py` derives it by the rules in `decks/<lang>/<lang>-phonetics.yaml` (Bengali, Hindustani, Spanish; kind `phonetics`, checked by the validator, not in the index) for the cards Wiktionary lacks, with `phonetic_source: "rules"`; both patch the deck text and report coverage per deck. No deck has been changed yet.

- Suggest a change has a Place box, last among the boxes: its pencil opens Move this card, which offers only the units of the course's B1 plan that have a deck (a planned one is shown greyed), never free text, and says that a new theme or unit goes by pull request. The review bot applies an agreed move by moving the card, with its layers' entries, to the end of the other deck's files with its id kept, and refuses a unit the path does not list. Editing the Meaning shows the rule that it never changes, and How reviewing works gains a step with the five reviewer rules, in `docs/REVIEWING.md` too (#477).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Opening the app is faster after the first launch: the decks' YAML is kept as one compact JSON file and read again only for a deck file that changed, so a cold start no longer parses every downloaded deck's YAML (#875, ADR-0048). Nothing a learner sees changes but the wait.
- Corners are consistent across the app: one radius scale (4, 8, 12, 16, 24, 32, 40 and a stadium for shapes that follow their size) with a token for each role, every hand-written radius in the interface is now a token, and the theme's buttons, chips, text fields, dialogs, bottom sheets, snack bars, cards and list tiles take their shape from the same tokens (#878). Corners move by 2 to 4 px at most.

### Fixed

- An app update whose install was cancelled is no longer downloaded again (#487): the row says "{version} is downloaded" with Install, which opens Android's installer on the kept file with no download and no second backup, and Delete download. The kept file is reused only if its size (and the release's SHA-256, when GitHub gives one) still matches; otherwise it is deleted and downloaded again. The junk cleanup still deletes it after a day with nothing waiting on it.
- The session result shows how each skill did, one pill per skill answered in its icon and colour with "3 right of 4" beside it (#486); a session with no graded answer shows no pills and says so. The minutes, card count and percentage are gone, since the countdown already tells the time.
- Opening the app replays the review log once, not twice, and reads it from the database once, not three times, so it opens sooner for a learner with a long history (#857). The numbers shown do not change.
- Opening the app no longer freezes the first screens while every downloaded deck's YAML is read: the decks are parsed on a background isolate (#875). Nothing a learner sees changes but the wait.

## [0.6.8] - 2026-10-30

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- The teach card is redrawn like the review's answer screen: a New word or New phrase pill beside the deck name, one card as tall as its content with the word, its speaker and IPA on one row, the meaning with a dictionary icon and part of speech, the picture, every note in full, up to three examples and a short table of forms, scrolling when it is long. Review's answer page shows Again, Hard, Good and Easy in one row at every text size, and a swipe on the card (or the chevron) records Good.

### Added

- `wiki/Roadmap.md` is now generated by `tools/generate_roadmap.py` and the Roadmap workflow, from the GitHub releases, milestones, approved issues and the plans (#484).
- When the speaking drill fails for want of a network, the app now says why: it asks `raw.githubusercontent.com` and `connectivitycheck.gstatic.com` once, with no body, cookies or headers of ours, and tells offline, GitHub blocked, Google unreachable and a failed recognition service apart.

### Fixed

- The deck validator no longer asks for a transliteration beside the Greek-script letters (β, θ, χ) that IPA uses in a card's `phonetic` field.
- The teach card's swipe chevrons no longer flicker on every touch: a tap, a scroll or the speaker button shows nothing, and they show for 1 s when the card first appears, then only when a swipe begins, and go 1 s after it ends.
- Reports mailed from the app are filed as issues within about 15 minutes, not hours (GitHub may still delay scheduled runs; the workflow can be run by hand), and the public issue no longer carries the sender's mail address or signature.

## [0.6.7] - 2026-10-26

### Fixed

- A Today skill tile that showed 1 due no longer opens "Nothing due": a skill's own review now samples a deck's known cards by what the deck had today in every skill, as Today's does.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Layout follow-ups from the 1.4x screenshot review: the script guide puts a letter tile above its text at large text; each source on Sources is its own line; the onboarding languages list has a divider above its button; the speaking test buttons are two equal halves; trailing controls in Settings rows share one right edge; Today's skill tile names share a baseline; the mastery star keeps 16 px above and below instead of about 60.
- Progress is redrawn: two count tiles on top (words and rules) with an icon and a bar, the level tile filled before A1, icons on the hours tiles, a check when there are no leeches, and a larger mastery star whose skill names are each always in their own colour, the same in light and dark and on every theme.
- All tags is two lines and a thin bar a row, with a round play button inline, "Nothing taught yet" for a tag with no taught word, and a sort menu (weakest first, A to Z, most words).
- A wrong spoken answer now shows what was heard and, when the word is in a deck, its IPA on a second line; it no longer repeats the answer shown on the card.
- Today's skill tiles put the number on the icon row with the pace arrow, in two lines; the arrow is hidden above 99 cards.
- The course card on Decks has a sync button that looks for deck updates and downloads them, with the download shown on the bar and a toast when there is nothing to download; the hours left are one line under the bar.
- Your decks moved from the Settings list into Your languages.

## [0.6.6] - 2026-10-26

### Added

- The app runs in a browser, at https://aaronified.github.io/fluenough/ once Pages is on: progress stays in the browser, and decks download on each visit (wiki: Plan-Web-Pwa).
- In the browser the app is drawn phone-shaped and centred, not across the whole window.

### Fixed

- The app's text looked wide, with large gaps between words, on phones whose system answers the request for Roboto with another font: Roboto is now bundled and used for all interface text.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Decks may carry a narrow IPA form for a word, with its source (`phonetic` and `phonetic_source`, from Wiktionary or from rules). The app reads them and does not show them yet; the decks will use them from the release after this one.
- A release's notes, which "What's new" shows, are now this changelog's section for that version and nothing else: GitHub's list of merged pull requests, which named every deck pull request, is no longer added.

## [0.6.5] - 2026-10-26

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- A language's sheet names the scripts being learnt in one line, such as "Devanagari (1/2)", above the Change scripts button, and no longer has a button for each script (#859).

### Fixed

- Set in stone did not stop reviews of words you had already reviewed before placing their deck: a placed deck now follows the course's placed-review choice for every card in it, whatever its history (#860).

## [0.6.4] - 2026-10-26

### Fixed

- The app froze for about a second after answers and taps: hidden tabs no longer rebuild, and sessions, progress and themes are kept per language and worked out once per change, so one language's answer leaves the others alone, even with dozens of languages and years of reviews.

## [0.6.3] - 2026-10-25

### Fixed

- Speaking Hindustani on a Samsung phone always said "Didn't catch that": the recogniser's final result came after Android's done signal, and the app had already given up. The app now waits a moment for the final result and uses the last partial one if none comes, and the app log says whether the listen ended with done before a result or with an empty result.
- Fixed alignment and spacing across the app at large text: one large-text check (the old checks read a 1 px probe or thresholds above the 1.4x cap), one text inset, even chip rows, cards of one width on deck and unit pages, and steady columns in unit, leech and review rows.
- The placement match question centres its labels, fits three-line labels in a rounded box, and lines the two columns up row by row.

### Added

- The script test's read-aloud question has "Can't speak now": it skips the question without counting it as a miss, and asks a word to write in Latin letters instead.

## [0.6.2] - 2026-10-25

### Added

- Braille is drawn with shadow dots: every cell shows all six positions, raised dots solid and unraised ones as thin rings, so that a lone dot's column and row can be read on a phone. The app carries its own small braille font (OFL, built by `tools/make_braille_font.py`), used for braille on cards, notes, the typed answer and the braille keyboard, never the phone's font (#835).
- Settings has a "Support with a cup of tea" row, which opens a page saying that a tip is simply a show of support, brings no preferential treatment or access to anything extra, and that reviewing decks and sending bug reports help just as much, if not more. "Open my UPI app" opens a `upi://pay` link to das.arani@pingpay with no amount, and says so if no app can open it; "Copy UPI ID" copies the ID for a phone with no UPI app. The release's manifest gets a query for `upi` links.
- A language's sheet, seen when the language is picked and on Languages I'm learning, can suggest up to three other ways to learn it, in a card above the course with a short line and a "Visit" button that opens the site in the browser; the learner can hide a suggestion for good on Languages I'm learning. A language's suggestions are its `decks/<lang>/<lang>-resources.yaml`, listed in the index apart from the decks so the released app is unaffected, and Japanese suggests the game Wagotabi (#832).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Today's skill tiles are thinner, three to a row, each showing only the skill's icon, an arrow up or down when its pace is adjusted, and the number due, with the skill's name in small type under them; the words "More reviews" and "Fewer reviews" are gone, the arrow keeping them for a screen reader. A new Script tile, in a course with script decks, holds script reading and writing together (the script decks' Recognition and Write), and tapping it drills those; they no longer count in Recognition's and Write's tiles or pace.

- Japanese's Chinese-character script is named "Kanji", and Mandarin's two are "Simplified Hanzi" and "Traditional Hanzi", wherever the app and the README name a script; they were "Han", "Simplified Han" and "Traditional Han". Only the names shown change, never the script codes.

## [0.6.1] - 2026-10-24

### Added

- `tools/deck_similarity.py` lists, for a reviewer, the words of a language that sound alike (IPA one segment apart, only between very close sounds: short and long, unaspirated and aspirated, dental and retroflex), the same spelling with another sound, and spellings a nukta, or a chandrabindu and an anusvara, apart, marking each pair a `pair`, `homograph` or `lookalike` note already explains; it only warns and changes no deck (#692).
- A deck of offensive words no native speaker has rated is reviewer-only: tagged `offensive` and not yet `rated`, it is in no learner's lessons, Today, review or deck list, with Adult content on or off, and only the language's Offensive words review lists it, where its words are rated; once its raters' median has set each band the deck gains the tag `rated` and follows the adult gate. The tag is an ordinary deck tag, so no app needs to be updated to read decks that use it, and the validator rejects `rated` on a deck not tagged `offensive` (#630).
- The Offensive words review lists a deck of offensive words no native speaker has rated only when Adult content is on, as it lists a rated one; with it off, the unrated deck is not there either (#630).
- `tools/offensive_alikes.py` lists the words of a language that sound (IPA, at most one segment apart) or look (script or ISO 15919-based reading, at most one letter or mark apart) like one of its offensive words, for a reviewer to keep or reject; the deck validator warns of a close pair no `pair` note (sound) or `lookalike` or `homograph` note (writing) explains (#629).
- A reviewer who rejects a sound-alike or look-alike pair of an offensive word records it on the card with the new core-card keys `not_sounds_like` and `not_looks_like`, a list of the offensive words' ids; the app reads the keys, `tools/offensive_alikes.py` lists the pair as explained and the validator no longer warns of it. Released apps reject a card key they do not know, so no deck uses the keys until a release carrying this one is out (#808).
- The README states the app's main features (FSRS scheduling, the Indian courses, the Progress stats, several scripts, Hear, Say, Read and Write, community reviews), and its list of languages, with their scripts and the highest level written, is filled from `decks/index.json` by `tools/readme_languages.py` each time the decks change.
- The font check (#611): a course asks, once for each script it is read in, whether you can read a sample line, and downloads the script's font only if you say it shows boxes, then shows the sample again in it; Settings, Look and language, Script fonts, lists each script with where it stands and checks again. Fonts a course brought before stay. Noto Sans SC (Chinese), JP (Japanese kana and kanji) and KR (Korean) join the fonts a course can download, 17.8, 9.6 and 10.4 MB.
- Noto Sans TC (Traditional Chinese, 11.9 MB) joins the fonts a course can download, and Japanese's kanji (`han`) draw in Noto Sans JP, 9.6 MB, as its kana do; the font check asks about each script with a sample line (#611).
- The transcriber reads Japanese kana (Hepburn and IPA), Korean Hangul (Revised Romanization with its sound changes between syllables), Mandarin (Wiktionary's pinyin as the hint) and Toki Pona (IPA); the Wiktionary importer uses them, takes only a Mandarin IPA for Chinese, and leaves Maithili and the other Devanagari languages with their own rules unread instead of reading them by Hindi's (#612). Tamil, Malayalam, Odia, Gurmukhi, Urdu and the sign tables are not done.
- The deck validator rejects a unit whose planned theme comes with a grammar list beside `planned`, as the app already does, and a planned grammar unit may give its grammar beside `planned` (#622).
- A path may set its own words per level with `levels:` (for example `{ A1: 120, A2: 60, B1: 80 }`), which the deck validator and the app both read; a planned theme unit may plan 0 words, and phrases count toward no level's words (#615).
- Progress shows hours spent (each answer at most a minute) and about how many hours are left to the end of B1, in a tile row under the mastery star; tapping it opens a popup with each language's hours (#227).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- A grammar pattern's `prompt` is optional and retired: without one, the app asks a cell as the lemma, its meaning and the slot, "hablar (to speak) — nosotros", and a deck that gives one is read as written; the deck validator accepts a pattern or a layer without one and warns of one given. Shipped decks keep theirs until the apps that require it are out of use (#522, ADR-0039).
- A word or rule is known as Progress counts known, in the unit page and the unlock gate too: your last review in each skill was right and the app gave you at least 85% recall then, in place of 9 of your last 10 answers right; a word reviewed once is not known yet (#416).
- Progress shows three tiles, Words, Rules and Sentences, in place of the Words tile, counted against what is taught so far with words counted by base word; the Level tile sits alone below them. The end of a lesson says how many words and rules it made known and how many sentences it opened (#418).
- A rule is taught on its own card before its first question: its name, what it means and its forms on words you know. A grammar question asks you to choose among the forms of one word first, then to type; after an answer the word's forms in the rule are shown with the one asked marked. A rule's table on the unit page shows only words you know or have been asked, each form marked known, learning or not asked yet (#417).
- A lesson takes the next items in the path's order instead of three of each difficulty, fewer new ones while the words and rules you were taught are not yet known, and a sentence waits until every word and rule in it is known. A rules table's cell is taught only for a word you know. The unit page counts sentences open by that rule, lists the phrasebook on its own, and greys a closed sentence with what it waits for; a tap says why (#416).
- The IPA course is one entry in the list of languages, the whole chart: "IPA: my languages" is gone, with its setting, and the card tags that picked the symbols of your languages stay for focusing. Progress is shared by card, so nothing is lost; "The sounds of this word" is unchanged (#735).
- Languages you know lists the living and constructed languages the course paths teach: French, Spanish, German, Mandarin Chinese, Japanese, Korean, Esperanto, Toki Pona, Lojban and Interslavic, in new families (Romance, Sinitic, Koreanic, Japonic, Constructed) with names for the Han (simplified and traditional), Kana, Hangul and Cyrillic scripts. Ancient languages nobody speaks (Sumerian, Egyptian, Mycenaean Greek, Proto-Indo-European) stay off the list (#613).
- The word-order drill lays its tiles out in the deck's direction: an Urdu sentence is built from the right in an English app. Where the interface quotes right-to-left deck text, as in "Answer: …", the quote is isolated from the words around it (#619). Checking an Urdu deck on a device, and the interface itself laid out right to left, are not done.
- With Adult content off (the default), a deck of offensive words and any rude card (tagged or registered `offensive`) are hidden everywhere: not listed, not taught in lessons, and not in Today, reviews or practice; they come back when Adult content is turned on. The warning on a word that sounds like a rude one still shows, without the rude word (#628).

### Fixed

- The deck validator reads an apostrophe inside an Assamese word in a note, as in ক'লা or ম'হ, as part of the word, so one reading beside it is enough; a quote around a word still ends it.
- A typed answer no longer loses transliteration letters: pinyin's caron vowels (ǎ ǐ ǒ ǔ ǚ), Egyptian ꜣ ꜥ ḫ ẖ ṯ ḏ ḳ (typed 3, a, kh, ch, th, dh, q, so that ḫrw and hrw stay different words), Proto-Indo-European ḱ ǵ ḗ ṓ, subscript digits (du₃, h₂) and ʰ ʷ are folded to what a keyboard types, so `lu` is right for lǔ and `h2owis` for h₂ówis (#616). Arabic-script, Lojban and Mycenaean typing are not done.
- The language bar is expanded at launch, not only after the first drag; its glyphs sit evenly a detent apart on both sides of the expanded name; the further a glyph is from the centre the smaller and fainter it is, at rest as well as while dragged; and nothing is drawn under the bug button (#774).

## [0.6.0] - 2026-10-23

### Added

- After placement, choose per course how the placed words are reviewed: Set in stone (kept out of Today and counted as known; from a deck page the words can still be revised or practised, without writing reviews), Spot-check (the default: sampled, a miss widens coverage) or Keep reviewing; changeable from a Placed words row in Languages I'm learning, and switching away from Set in stone returns the words to reviews. A placement taken before this release has no saved placement time, so the choice does not apply to it (#761).
- Progress shows the words mastered, the course's level (bronze, silver or gold) with its start date, a 7-day calendar with the streak as a line, and a six-skill mastery star that opens charts over time, in place of the stat tiles and the 12-week grid (#678).
- Today has one button for the day (#521, #485): a ring that fills toward your minutes a day, with "12 of 15 min" under it and the split of reviews and new words, which mixes both in one session, the reviews you are most likely to have forgotten first; when the minutes are done it reads "Done for today", with a smaller "Keep going" for five more. When reviews have piled up beyond three days of your minutes, Today says so with how long they take and how soon you will catch up, and a "+ 5 min" button adds five minutes each tap (a long press takes five away). Quick revision is now a separate minus, start and plus: 5 minutes to begin with, in steps of 5, reviewing only. Each language you are learning has a Minutes a day setting in Languages I'm learning, 15 to begin with, from 5 to 60. A Situations card for cheatsheets of everyday phrases (#724) waits below, marked as incoming.
- A lesson asks each skill as the first question type the card's data allows (the registry, not a switch on difficulty), and reads a card's single-base siblings, so a card with sibling forms, or a pattern cell with siblings, is also asked its grammar skills (form questions); lessons of cards without siblings are unchanged (#522).
- `letter` and `digit` are parts of speech of a card, and a card may be marked `hears: form`; Hear asks for the form of such a card, and of a generated number, by the card's own data, not by whether its deck is on the alphabet list (#522, step 7).
- `modes` on a card is now an opt-out: the skills it is excluded from, so a card with none is asked every skill its data allows, including the grammar skills where it has single-base siblings; `tools/convert_modes.py` converts the shipped lists, merged with the release that reads them this way (#522, step 6).
- A generated number is an ordinary card whose data says it is practice only (never logged) and heard as its form, no longer a special class; reading passages are unchanged (#522, step 9a).
- Rearranging is eligible by the card's data (three or more words in the target, or two in a phrase) through the question-type registry, which never rearranges a reading question, with the same questions as before (#522, step 5).
- The two grammar question types are now eligible by whether the card's word has other forms (`Card.hasOtherForms`) or has sibling cards (`formSiblings`: each has exactly one base, the same card), and a rules cell's lesson questions come from the registry, with the same questions as before (#522, step 4).
- Wrong options in a choice question are now taken first from cards that share the answer's word family, part of speech or tags (`lib/core/scheduling/distractors.dart`), with the same pool as before (#522, step 3).
- A question-type registry in `lib/core/scheduling/question_type.dart`: how a review asks each item is now chosen by one list of types, each with its skill and when it is eligible, with the same questions as before (#522, step 2).
- Progress: Weakest tags has an "All tags ›" button to a page of every tag with its bar and share remembered in the chosen range, and a Practise button on each: a random set of up to 20 taught words with that tag, in the language chosen at the top, with every answer recorded (#499).
- The `wiki/` folder is published to the GitHub wiki by a workflow whenever it changes on main.
- A card can set `picture_ask: true`: its `picture` is drawn with a small "?" badge, for question words (#707).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Progress: Weakest tags and All tags rank by what you know now, not by the share of right answers all time: a tag's weakness is the share of its taught words and forms that are not known now (the star's rule), ties going to the lower recall now, then the name; the bars show the share known. The Over time page ends with a How you learn entry that opens that page (#678).
- The language bar is a centred, looping wheel with the selection fixed at the centre (All moves to the left on Progress): it follows the finger 1:1, ticks at each language, coasts to a detent on a fling and settles on a spring, a touch stops it, and the pill then grows over 0.3 s to the language's name (#703, #682).
- The four tabs slide: the pages follow the finger and settle on a tab with a spring (stiffness 400, damping ratio 0.75, no bounce on a slow release), a tap on the bar slides in 0.3 s, a touch catches the pages mid-way, and the pages rubber-band at Today and Settings (#683).
- The deck validator ends a failing run with an `Errors:` section repeating every error (cross-file ones, and each file's with its file), so CI's log shows them at its tail; a passing run is unchanged.
- A word is taught on one screen with no scrolling (#691): the word large with its reading, speaker and IPA, the picture beside it, the meaning across the full width, a note and one warning. Tap the IPA for each sound of the word, from the IPA course, with its practice; tap the meaning for the dictionary, with its etymology and examples. There is no Continue button: swipe the card, which follows your finger and settles on a spring, or tap the chevron that shows while you touch the screen.
- A deck's card can say which warning its teach card shows, with a `warning` key (#691): the id of one of its sound-alike, homograph or look-alike notes, "senses" for its other meanings, or "none". Without it the teach card keeps the order it had; the word sheet still shows every warning. The validator checks the key, and `tools/pick_warning.py` picks it for existing decks (a rude word only when it is very close and very rude).
- A deck's page lists every word with its meaning and where you stand with it, and its tag chips filter the words as you tap them. At the foot, Practice asks which skills and drills the words in view in them, due or not, and + Learn, with a badge counting the words in view not taught yet, teaches them; once every word of the deck is taught it becomes Relearn, which walks through the words in view (all of them with no filter, only the filtered ones with one) on the teach card, swiping or with the chevrons, and writes nothing (#694). The per-skill buttons and Inspect are gone: a word's sheet now shows everything its card has, unfolded, including how it is said symbol by symbol, its dictionary entry, every example and warning with its title, and how hard you have found it in each skill (#693).
- Words you know come up a few at a time (#680). A word is known when FSRS gave it an 85% or better chance of being remembered at its last review. When a deck's known words come due, Today asks two of them a day, the ones you reviewed longest ago; once they are right, the deck's other due known words wait for another day, so each has its turn within a few days and none is left out. If one is wrong, three to five more are asked, and if those go wrong too, all of the deck's due known words come up.
- A finished deck's Revise now records its answers and moves the schedule, like quick revision; only number practice is unrecorded (#499, ADR-0033).

### Fixed

- Perso-Arabic letters, such as the three dots of پ, no longer overlap the reading under them in the word sheet and sit centred in their rows: a script that runs right to left (Hindustani's Perso-Arabic as well as Urdu) gets the tall line height with its extra space shared evenly above and below, wherever it is drawn (#762).
- CI: the deck tools' tests no longer fail on every deck pull request for a stale `decks/index.json`; the test that validates the real decks skips the index check, which is regenerated on main after merge and still tested on its own.
- A read-aloud question in the placement check no longer ends the moment the phone's recogniser hears nothing: it says it did not hear, and lets the learner speak again or say they don't know, as the speaking drill does.
- A one-word label on a number tile, such as "Remembered" on Progress, shrinks to fit at large text instead of breaking mid-word (#492).
- The session result counts the time spent answering, each answer capped at 60 seconds, instead of the time the app was open, so a short lesson no longer reads 31 minutes (#486, minutes only; the card count is still open).

## [0.5.4] - 2026-10-21

0.5.3 was never published: its build failed, so its changes ship here.

### Added

- The Decks tab search finds cards (#527): a word, its spelling in another script, its reading or its meaning, ignoring case and accents, one row for each card, listed after the units and decks. Tapping a row opens the word.
- The deck reader accepts the `homograph` and `lookalike` note kinds and a layer's `dictionary` entry (#692). Nothing shows them yet.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- A sideways swipe on Home, Decks, Progress or Settings moves to the next or previous tab, stopping at the ends (#683). An upright drag still scrolls the page, and the language bar keeps its own swipe.
- The language bar scrolls with momentum (#682): a drag or fling across its width passes at least five languages, each highlighted with a light tick as it goes by, and it settles on the nearest one, switching the screen once, at the end. A short flick still moves one, and it stops at the ends.
- Find my level is shorter and checks each script (#481). It asks "Do you read Devanagari?" for each of a course's scripts, saying so when you read it through a language you know; No starts its script decks from the first letters with no questions, and Yes asks up to five questions, from a letter to a word read aloud, with one more try at each. Then it walks the word decks one question each, skipping ahead and jumping to the end while you know them, says where you start and why, and lets you try again from there.
- Find my level credits what it found (#677). A script you read is credited Read and Write on Progress; one it stopped part-way in is credited Read for its letters and joined letters only. The cards of the decks it placed are recorded as Easy answers today, as if mastered, so they come up rarely. A card you have already reviewed keeps its own.

### Fixed

- Find my level shows each word as drills do: in the scripts you learn, such as Perso-Arabic for Hindustani, with the other beneath when you learn both, and never the reading first when you already read one of the language's scripts through a language you know. A question about a word's form names the word once and offers only its forms, of which one alone is right.
- The Inspect screen no longer cuts off a row at large text (#671).

## [0.5.2] - 2026-10-20

The app's database moves to version 9: each answer now records the script it was shown or typed in, and how it was asked. A backup made by this version can still be restored by 0.5.1, which passes the two new fields by. Going back to an older version after updating is not supported. Your progress is kept by card id, and no card id changed.

### Added

- Read and Write are tracked for each script a course is learned in, such as Devanagari and Perso-Arabic for Hindustani, and Progress shows each (#656). Script decks count in full; outside them, reading a word shown in the script, choosing among options written in it, or typing a Write answer in it counts as half a review. Past script practice counts for the course's main script.
- Learn a language in the scripts you choose (#650): Hindustani in Devanagari, Perso-Arabic or both. Cards show your script first, with the other beneath when you learn both, and a typed answer counts in either script you learn.
- Each script has its own guide: the Perso-Arabic decks show the Perso-Arabic guide, not the Devanagari one (#645).
- Script fonts download with each course, and the app says while a font is downloading (#652).
- Voices lists every voice a course uses, such as Hindi and Urdu for Hindustani. When one is missing, the other says the card in its own script. The page also links voice apps you can install instead (#648).
- The IPA quiz offers hand-picked wrong options for every symbol (#649).
- English Braille can be learned as a course of its own, like the IPA: chosen only when you add it, with no level to find and no voice, and Complete once its path is written. Its answers are typed on the app's own braille keyboard, six dots in the Perkins layout with Enter cell, Space and Backspace, in place of the phone's keyboard (ADR-0043).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Hindustani's Perso-Arabic script is drawn in Nastaliq (#646).
- Meaning answers are graded by rule (#654): case, punctuation, contractions, text in brackets, a leading "to", "please", and ok, okay or o.k. no longer make a right answer wrong, and any one of a card's meanings is accepted.
- A long drag or a hard fling on the language bar passes several languages (#647).
- The IPA course is tagged Complete once its path is written, instead of Alpha: it has no CEFR levels to measure it by (#658).

### Fixed

- A deck download no longer stops at the first dropped connection: a file that fails as offline is tried again up to three more times, after 1, 3 and 9 seconds, and a course's files share one connection. Files also download in parallel, six at a time shared fairly between the languages downloading together, instead of one after another. The log names the cause, such as SocketException.
- A notation's course, the IPA's or braille's, shows Complete in the language list before its decks are downloaded too, not Alpha.

## [0.5.1] - 2026-10-19

### Added

- Languages I'm learning, redone in line with Languages I know (#626): short rows grouped as Learning, Popular and by language family, with search pinned at the top; each row shows your progress and the course's Alpha, Beta or Complete tag, with Update only when an update is waiting and Remove as a red ×. One button checks for deck updates and then becomes Update all. Tapping a language opens its sheet with the course's A1–A2–B1–culture line, what it is taught from, its size and units, Find my level (also on Progress) and Change scripts; Learn this language asks, on screens of their own with Back, which of its scripts to learn and where to start.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Hindi and Urdu are one course, Hindustani (#623): the `hi` course and its card ids stay, and it is named Hindustani wherever the app shows a language. Languages I know offers its two scripts, Devanagari and Perso-Arabic, as it does for Punjabi; knowing Hindustani never hides it from Languages I'm learning, so you can learn it for a script you don't read.
- Languages I know asks about a language's script in that language's own script, with the English under it, for every language that has the sentences, checked by a speaker or not (#621). Those not yet checked have a bug icon to report a mistake.

### Fixed

- A language whose course has a path but no deck yet is no longer listed as an empty course (#620, #624).

## [0.5.0] - 2026-10-18

The app's database moves to version 8 (a log of restores). A backup made by 0.5.0 that holds a fitted script skill cannot be restored by 0.4.4 or older, and going back to an older version after updating is not supported. Your progress is kept by card id, and no card id changed.

### Added

- Backup and restore (#470): Your data → Back up now saves a backup file where you choose and keeps a copy; Recent backups lists the copies, each with Download and Restore; Restore from a file reads a backup, shows what it holds, and replaces your progress only after you confirm. A copy of what is replaced is always kept first, and each restore is logged. A backup from a newer Fluenough is refused, naming its version.
- Read script and Write script (#556): two skills of their own for each language with its own script, from your answers to the script lessons, each with its own schedule, a row on Progress and a line in How you learn. Past answers count: the skills are worked out from your review log.
- Facts on cards (#546): a word's sheet, and its card in a unit, ends with the facts that name it. The daily fact prefers one about a word you are studying.
- Waiting for review (#471): your reviews first, those not sent and those sent with their state, then each language folded with its unreviewed counts.
- Suggest a change (#476): change, add and remove a card's base words; a new word goes as one review.
- Telugu: the adverbs unit, 50 words (how well, how often, when, how much, where), with a listening and a reading passage.
- Your data: the review log shows the last 10 answers, and up to 50.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Every course's path is rebuilt (#562): a phrasebook, the first words, the script after the first units, a core of about 200 common words, then rules, then sentences.
- Scripts have their own names (#551, #559): Eastern Nagari, not "Bengali script", and a language can have several. Languages I know asks whether you read a script in that script (#552, #563) and names the language it is about (#553, #560); Languages I'm learning has a switch to learn each language's script, by its name (#555, #561). A script you read for one language counts for every language written in it, and a short test skips the script lessons (#554).
- The language bar's selection follows your swipe, with rounded glyphs and a one-line label (#550).

### Fixed

- Today: the skill tiles stack when a name will not fit, so "Recognition" is no longer cut (#478, #564).

## [0.4.4] - 2026-10-17

The decks on GitHub are now split further, their script guides and sounds files included, and carry new card data, which 0.4.3 cannot read, so 0.4.3 gets no more deck updates: update to 0.4.4. Your progress is kept by card id, and no card id changed.

### Added

- The language bar on Today, Decks and Progress (#528): one top bar holding the languages you learn and the bug report button. The language shown is a chip; every other language is its own glyph. Swipe sideways on the bar to change language, or tap it for the menu of every language. Progress alone has All, fixed beside the bug button, so the bar does not shift between the three screens.
- Set cards (#515): a closed group, such as a verb's forms or the pronouns, is shown whole once before its members, with the ones you know marked. Then only the new members are taught and asked, in cards of at most four. The Full list is a button on these cards, during lessons and in reviews once you have answered.
- Card data in the decks, from decks-next: gender classes, root words, synonyms and antonyms, confusables, frequency, register and senses where a deck has them, and the tools that check them (#512, #513, #514, #516, #517, #518, #523; partly done).
- IPA pronunciations (#533): each word's IPA under it on drill cards, the teach card, passages, Inspect, grammar questions and the pair drill. A switch in Settings, "IPA pronunciations", turns it off; it is on by default. A word's own sheet always shows its IPA.
- The IPA course (#534): one card for each IPA symbol and diacritic, 179 in all, with examples from real languages, both what a symbol sounds like and what it does not, and confusable symbols side by side. It is asked by choosing, never by typing. The language picker offers it twice, as the whole chart or only the sounds of your languages, and the two share one progress. "The sounds of this word", on a word's card, practises the symbols in that word's IPA. A learner not learning the IPA is first asked whether to add it. The decks are CC BY-SA 4.0.
- Languages I know (#490): a screen of its own with 35 languages, searchable, with top picks and language families folded until opened. Choosing a language asks whether you read its script, in that script where a speaker has written the question.
- Settings is redrawn (#496): the tab is your profile card and one row per section, each saying what is set, and each section is a page of its own. The sections are Your languages, Activities and memory, Look and language, Reviewing, Your decks, Reminders, Your data, App log and Updates. Your data holds backup and restore with the review log, fully expanded. Profiles and privacy opens from the profile card. What the app does not do yet (reminders, the app's language, local and cloud backup, profiles, the PIN lock, deck templates, sending a deck) is drawn and marked "Feature incoming".

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Activities that are always asked have no switch any more: Seen words, Grammar, Matching pairs, Choosing answers and Phonemic contrasts. A learner who had switched any of them off finds it on again. The Sound switch is gone. The phone's volume mutes the app, and Heard words off skips listening; a learner who had Sound off finds Heard words off.
- Review is offered for a course only when you speak both its language and the language it is taught from (#525).
- A deck's page, a unit's page and Inspect have no language switcher, as each belongs to one deck (#526).
- Lesson and review cards fit the screen without scrolling (#482).
- The review bot writes Wiktionary's IPA in each deck's own style, Hindi first (#479).

### Fixed

- Progress: "No leeches" is a plain card, no longer in the error colour (#500).
- Progress's range control, and the drill's choice between the script and Latin letters, are 48 dp tap targets at every text size (#491).

## [0.4.0] to [0.4.3] - 2026-10-10 to 2026-10-11

### Added

- The README shows the app: four short GIFs, each a slow scroll through one screen of a Bengali learner's phone (the deck path, Today, Progress, and reviewing a unit), in `docs/screenshots/`. `test/tools/readme_gifs_test.dart`, skipped unless `README_GIFS=1`, captures them with real fonts, and `tools/make_gif.py` assembles them; `tools/README.md` has the commands.
- Inspect shows how hard a card has been for you in each skill you have answered it in (#208, #253): open a card and "How hard, for you" lists, for example, "Hear: 7 of 10, harder" and "Write: 2 of 10, easier", grammar understood and produced apart. The value is FSRS's difficulty for that card and skill, learned from your own answers, so a miss by ear raises Hear and leaves the others as they were, and a right answer in Hear, Say or Write, which counts in part for another skill, leaves that skill's difficulty alone. A skill you have not answered shows nothing. Reviews stay in due order, quick revision stays random, and new words are still chosen by length (docs/plans/difficulty-by-skill.md).
- A guide for people invited to review decks, `docs/REVIEWING.md`: what reviewing is, how to start, what is public and what is private, and how changes reach learners. The README links to it.
- The reviewer guide is now the reviewer onboarding in the app (#409). Turning on Review decks walks you through it once, one step per screen, with Back, Next, Skip and progress dots: what reviewing is, your code and languages, "To review", checking and signing off, suggesting and answering proposals, offensive words, which have their own review that explains first and asks whether you are 18 or over each time, and sound-alikes, which are checked there, sending several decks in one mail without changing its subject or files, what is public and private, how agreement reaches learners, and thanks. How reviewing works in Settings shows the same steps at any time. `docs/REVIEWING.md` has one section per step, and a test keeps the two in step.
- Languages I'm learning is redesigned, on first launch and in Settings. Search by a language's English name, its own name or its code, accents ignored. Languages you learn are under Learning, the rest under Available, those taught from a language you speak first. Each card shows both names, how much of the course is written toward B1, with its grammar topics, your own progress where you learn it, the languages it is taught from, yours highlighted, and whether it is on the phone. A course is tagged Alpha until its A1 units are written and Beta until its B1 units are. Choosing a new language opens its card: Learn the script, on to start with, which placement then no longer asks; which of your languages to learn it from, when more than one teaches it, side by side up to three and a list beyond; and its download, which starts as you choose it, with a bar, its decks counted, and Continue as soon as the first five are in. Cancel keeps what arrived, and Settings > Deck downloads fetches the rest. Taking off a language you learn asks first; its progress is kept. A language you already learn needs no placement (#211).
- Decks download from GitHub instead of coming with the app. Choosing a language downloads its decks from the repository's `main` branch, starting with its path's first five, and you can begin as soon as those are in; the rest follow while you learn. The list of languages comes from GitHub too, so a language added there appears without an app update. Where a language has no decks for a language you speak, its English ones are offered, and the list says "Taught from English". With no connection, or when GitHub limits requests, the app says so and offers Try again. Once the decks are on the phone the app works offline as before (#210, #265, #266, #267).
- Deck updates. Once a day at most, the app compares its decks with GitHub's and asks whether to fetch what changed (Check automatically, in Settings > Deck downloads, turns this off); "Not now" leaves the update in Settings > Deck downloads, which lists each language with its size and state, Update and Remove. Your progress is kept by card, so updating a deck keeps it, and so does removing a language: download it again and its progress is back. A deck removed from GitHub stays on your phone (#268, #269, #270).
- Every downloaded file is checked against the SHA-256 in `decks/index.json`, and must read as a deck, before it replaces anything; a download cut short, or a file that fails, leaves your decks as they were (#266).
- For deck writers: `tools/deck_index.py` writes `decks/index.json`, the list the app downloads decks by. Run it after changing a deck and commit it; `tools/validate_decks.py decks/` fails while it is out of date (#265).
- An app log, in Settings > Logs, for reports. It records what went wrong, errors and warnings, and key events: screens opened, decks loaded, fits run, imports and exports. It never records your answers or the cards. It is kept on the phone, so it survives a crash, for 7 days and at most 2,000 lines, whichever is fewer. You can view it, copy it, export it as a file, or clear it (#162).
- A report can carry the app log, as a file. Tick "Attach the app log", beside "Include device information" and unticked like it, which shows what the log holds and its newest lines. It goes with support mails too, and stays in the Fluenough inbox, never in a public issue. The mail goes through Android's share, as a mail link cannot carry a file; if the phone cannot share it, your mail app opens without the log and the app says so. No new dependency: `tools/brand_android.py` writes the share, and the FileProvider that lends the file, into the generated Android project (#160, #162).
- Reviewing decks, for native speakers who check cards before they ship. Turn on Review decks in Settings: the phone makes your rater code, FL-XXXX-XXXX-C, and How reviewing works explains the rest, once by itself and from Settings at any time. On a unit, Review lists its cards: mark each one right, or suggest a change to one part and say why. Rude words are rated 1 to 9, for how offensive they are to native speakers in general, by tapping one of nine numbers, with where you speak the language; a word that sounds like a rude one is confirmed or rejected, with a care note of at most 40 letters. Reviews stay on the phone until you send them. Send review sends every deck you have reviewed in one mail, a file for each, through your own mail app; each file carries your code, the language, the deck, the app version and the time. The phone cannot tell whether you then send the mail, so if it does not go, Send the last mail again in Settings puts its decks back to send. Your code is public, so send from the same mail address each time: the first review mail with a code ties it to the address it came from, in a private record in the Fluenough Gmail, and a later review from another address is filed marked "sender does not match", for the team to decide. Gmail addresses match with their dots and anything from "+" ignored. The address is never written to the issue or the workflow's log. A unit whose deck lists your code thanks you, and Settings lists the decks you helped build. The hourly mail workflow files each review mail as a public issue naming only the code and the languages.
- Offensive words are reviewed apart, and only on purpose (#428). They no longer appear in a unit's or deck's review, adult content on or off, nor count toward its sign-off; the review says how many it leaves out. Each language you review has its own Offensive words row in Waiting for review, with how many wait for a rating. Opened, it first says why the words are in the app: some are deeply offensive and unprintable, some mild, some fine between friends; learners should understand abuse rather than use it unknowingly; and a word's strength differs from one language and culture to another. Then it asks whether you are 18 or over, every time, and only then lists the words, each rated 1 to 9 with where you speak the language, as before. Ratings go in the deck's review file and mail as before, and a deck of offensive words only is signed off there.
- A word that sounds like an offensive one no longer names it in a unit's review, even with adult content on: the card shows the warning learners see, and its pair no longer holds up the unit's sign-off. The pair is confirmed or rejected in the language's Offensive words review instead, after the words, past the same explanation and 18+ question, and Waiting for review counts it under the Offensive words row (#428).
- Reviewers change the decks together, with no wait (ADR-0038, #441). Once the review bot is set up, what you suggest in a review goes into the decks as a proposed change as soon as your mail arrives, for the other reviewers of the language to see on that card, with Accept, Edit and Reject; learners never see it. When enough reviewers other than you accept a change exactly as written (one, to begin with; the owner sets the number), it goes to learners within the hour. Edit makes the change your own proposal, and the first change to a part of a card to be agreed wins. A rejection is passed to the team. Because suggestions now go into the public decks with your code, How reviewing works no longer says what you write stays private; your mail address still does.
- For deck writers: a card may carry `proposed` lines, written and removed by the review bot; the validator checks them and ignores their text, and `index.json` counts them. For the owner: `docs/review-bot-setup.md` sets up the GitHub App that merges the bot's PRs, and the repository variable `REVIEW_AGREEMENTS_NEEDED`. Until then reviews are filed as issues, as before.
- Each card records who checked it (#449). When a reviewer marks a card "Looks right" and sends the review, the review bot adds their rater code to the card's `checked_by`, never twice, and once every card of a deck is checked tags it `reviewed` in place of `unreviewed`; a core and its layer are each tagged on their own, and the deck reads as reviewed once both are. A word's card, and its row and card in review, say "Checked by 2 speakers", and the thanks on a unit come from `checked_by`. A sign-off alone offers learners no deck update: `content_sha256` leaves `checked_by` out. A deck becoming reviewed does. For deck writers: the validator checks `checked_by` as a list of rater codes, written where the bot writes it; ADR-0038 is amended.
- What waits for review, for reviewers: choose the languages you review in Settings, under Review decks (at first, those you speak that the app teaches), and Waiting for review lists, per language, the units and decks no native speaker has signed off with the cards each has left, the offensive words not yet rated, the sound-alike pairs not yet confirmed, and what you reviewed but have not sent. Each unit of the path waiting for review is marked "To review". The regions a rating offers, and a rude word's region note, come from the language's path.
- The Decks tab is now a path (#436). Chips pick the course; each unit is a node marked done, up next, not started or Coming; the path shows its levels (A1, A2, B1) and milestones (words learned, rules known, first passage read, script learned); Where I am, + Add deck, and a search across every course you learn sit on the same screen. Units still to come, planned or not yet written in your language, show greyed as "Coming", with about how many words, and cannot be started; lessons skip them.
- A unit has a screen of its own (#436): its level, number and description, a notice while no speaker has checked its deck, tiles for words, rules and sentences, each word marked Known, Learning n% or New, a rules deck drawn as its table, Continue, and Review for reviewers. Tapping a word opens its card sheet: the word with its reading, meaning and notes, a speaker, and the warning on a word that sounds like a rude one. The rude word itself stays hidden unless adult content (18+) is on.
- Telugu and Bengali are the first courses in the B1 format (#438). Each has a plan to B1 in its path, 97 units for Telugu and 103 for Bengali, with A1, A2 and B1 marks, and every A1 unit written: 30 units, about 630 words for Telugu and 750 for Bengali, 27 and 28 new decks with an English layer each, a 20-phrase phrasebook, and rule tables for noun forms, pronouns and present-tense verbs. The A2 and B1 units are planned and show as "Coming". All the new decks are marked unreviewed. A rules deck now counts as rules, not as words, so Telugu's A1 no longer reads 3,318 words.
- Hindi, Marathi, Gujarati, Kannada, Assamese and Spanish are arranged in the B1 format too (#445), with no new content and no card id changed. Each deck is a core and an English layer, each language has a phrasebook gathered from its cards and a B1 plan in its path with A1, A2 and B1 marks, and derived words name their dictionary form, such as गया → जाना. The units up to B1 that are not written yet show as "Coming". The words and notes learners see are unchanged.
- A word's base words show on its card (#410): on its card in a unit, on a drill card once the word is taught or answered, and on a card in review, one line such as "Base: जाना (jānā) · to go", the base's reading following Latin-letter readings. A base taken from another card shows that card's word and meaning. In review, Suggest a change offers each base written in full on the card, named by its word too where two words share a base, so a native speaker can correct the meanings agents wrote in #445; the review file names the base by its word (`"part": "base"`, `"word"`), and the review bot leaves these suggestions for the owner.
- A word that sounds like a rude word now says so on its drill card once it is answered, and on its card in the unit: "Careful when speaking". The rude word itself stays hidden unless adult content (18+) is on (#96).
- A word's card in a unit now has a top line with its id, part of speech and where you stand with it. That card, and a card in review, has a speaker that says the word. The path no longer counts an alphabet's letters as words learned.
- FSRS is fitted to you on the phone, per language and skill, from your own answers: from "Adjust to me" in Settings, or by itself after 10% more answers. "How you learn" on Progress, and the marks on Today's skill tiles, show how fast you forget each skill against the start. Nothing is sent anywhere (#432).
- Pictures on 330 cards, from Noto Emoji, shown when you type a word and beside each meaning when you listen.
- Words are now scheduled by FSRS-6, in place of SM-2, and in four skills each: seen, heard, spoken and written words, plus two grammar schedules, understood and produced. Listening now asks what a word means, so a near homophone such as కలం (kalam, pen) and కాలం (kālam, time) is told apart by its meaning. A right answer also counts in part for the skills it implies. Your whole history is replayed once, so due dates move on the first launch (#113, #207).
- Grammar understood and produced are two schedules of their own, fitted separately, under the one Grammar switch. Understood shows you a form of a word and you choose what it means. Produced has you choose among forms of the same word, then type it (#434).
- Which language teaches a course. When more than one language you speak teaches a course you learn, the app asks which to learn from, showing how much of the course each covers; change it for a course in Settings, "Learn Telugu from". Every bundled course is taught from English, so nobody is asked yet (#434).
- Regions in the Telugu and Bengali paths: Telangana, Coastal Andhra and Rayalaseema for Telugu, six dialect groups for Bengali, which a native reviewer is still to check. This is data for now; no screen shows them yet (#434).
- For deck writers: the B1 deck format. A deck can be a core and a layer per native language, one path per language learnt (`decks/<lang>/<lang>-path.yaml`), and the format has phrasebooks, rule decks, base words, typed notes and Wiktionary links, and planned units with their sizes. `docs/DECK-FORMAT.md` and ADR-0036 describe it; no existing card or deck id changed (#434).
- Install voices in phone settings, in Settings > Voices, now opens the phone's text-to-speech settings, where a voice is installed, instead of only saying how to find them. On a phone without that page it opens the voice engine's own page for installing voices; where neither opens, it explains the way there as before. No new dependency: the app asks Android through a small channel of its own, which `tools/brand_android.py` writes into the generated Android project.
- Adult content (18+), in Settings, off by default. Switching it on asks once whether you are 18 or over. With it on, a warning on a word that sounds like a rude one names the rude word, and Off again hides it at once (#96). Reviewers rate offensive words in their own Offensive words review, which asks for 18+ each time whatever this switch says (#428).
- Settings > Voices has one card per language, the languages you learn first, for hearing it and for speaking it. Choose which of the phone's voices speaks it, where it has several, marked where one needs a connection, and Play it. Say something tests the phone's speech recognition: say a word from the course, shown with its reading, or anything, and see what the phone heard and whether it is the word. A failed test says why, with the recogniser's own error code in small print, and every speech and voice error goes to the app log by its type and code, never what you said. Where a language is heard only online, the card holds its switch, and the test asks first, as a drill does (#123).
- Try a pronunciation again (#231). In a speaking drill, after a wrong or almost-right answer, or Don't know, Try again lets you say the word again, as often as you like: each try is heard and graded as the first was, naming the sound where one changed the word, but only your first answer is recorded: after a wrong first answer the word comes back sooner, and the banner says so only then, and "Almost" for a try that is almost right. Hear yourself, on any answered speaking card, records you saying the word for three seconds, plays it back, then plays the voice. The recording stays in memory and is never saved, and Continue cuts it short, as it stops a Try again still listening.

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- A change reviewers propose to a deck no longer offers learners a deck update, as they never see proposals: `decks/index.json` gives each file a `content_sha256`, its hash with the proposals left out, and the phone, which keeps it beside each file, asks only when that changes. Files whose proposals alone changed come along with the next real update. With Review decks on, a proposal is an update, as before. Every file is still checked against its size and SHA-256 (#444).
- The app no longer bundles the language folders, only the theme list and the spoken languages. Updating from an earlier version downloads the languages you learn before the app opens; your progress is kept. Tests read the repository's `decks/` through its index (#271, ADR-0037).
- The app goes online to download decks too, and once a day to look for deck updates unless you turn that off. Like the update check, this tells GitHub the phone's IP address and which files it asked for, and nothing else. The welcome screen and the Settings footer now say the app works offline once its decks are downloaded (#272).
- Every switch in Settings now says what happens in its state, and its line changes the moment you flip it: "Nothing is spoken; listening questions are skipped", "Words play only when you tap the speaker". The skills are named as you meet them: Seen words, Written words, Heard words and Spoken words, with Grammar covering forms understood and used. Show romanisation is now Latin-letter readings. Rows that open a page show what is set, and Languages I speak lists your languages.
- The app now reads an unquoted value in a deck as the validator does, by YAML 1.2, so a bare `no` is the text "no" in both. Quote it all the same, for other YAML tools (#434).
- The bug icon on every screen now offers three things: Get support, Report a bug and Give feedback, in place of Bug, Feature and Suggestion. Feature requests are feedback. You still write a title and details first; then your mail app opens to fluenough@gmail.com with a subject and questions of the kind's own filled in, which you can change before you send. Bug reports and feedback become public GitHub issues, without your email address. Support mails stay private in the Fluenough inbox, and are never made issues (#160).
- The Telugu grammar notes on gender now describe grammar classes, a masculine ending (-డు, -ḍu) and a non-masculine one (-ది, -di) shared by "she" and "it", in place of saying a woman "takes the same form as a thing"; they add the respectful ఆవిడ వచ్చారు (āviḍa vaccāru). The same framing is fixed in the Kannada differences note and the Marathi present-tense rule. Prose only: no card id, reading or tag changed (#456).
- Progress no longer has "Your strengths"; "Correct, by skill" and "How you learn" say the same, better.
- ख़ is now written k͟h in the Latin readings, as ISO 15919 writes it, in place of ḵ: the decks' readings, the romanisation files, the README table, the transcriber and the validator. Typing kh is still right, with its mark flagged (#339).
- The release workflow now fails in its first steps, before building anything, when the pushed tag `vX.Y.Z` differs from `pubspec.yaml`'s version (without its `+build`), and says to bump `pubspec.yaml` and `AppInfo.version` first. Before, such a tag published an APK that reported the older version and kept offering itself as an update. The comparison is `tools/check_release_version.py`, with tests (#141).
- Putting a sentence's words in order no longer gives the answer away: the tiles have no capitals, and each mark (। . ? , ! …) is a tile of its own, placed like a word. The card shown afterwards is unchanged (#347).

## [0.3.4] - 2026-10-06

### Added

- What's new, in Settings > Updates: each release's notes, newest first, fetched from GitHub when you open the page, with the version you have marked Installed. "See all releases on GitHub" opens the rest in your browser. Nothing is asked of GitHub until you open it (#198).
- A speaker button on match pairs that switches tap to hear: with it on, tapping a word says it, whether or not Play words automatically is on. It is on to begin with, and stays as you leave it. A meaning never speaks, and with sound off in Settings the button is greyed out. Early learners could not tell similar words apart by script or ISO letters alone, so a match was silent unless Play words automatically was on (#201).
- After you answer a review question about one word or phrase, the card shows what its lesson showed: the word with its reading, its meaning, its note and its first example, laid out as on the lesson's card. Typed, listening, multiple-choice, speaking and rearrange questions now do, as recognition already did; the reading follows Show romanisation. Match pairs, which asks several words at once, does not (#202).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- In Settings, "Languages I speak" moves up to the top of the Learning section, above "Languages I’m learning", from Look and language (#195).
- Settings now calls the minimal-pairs switch Phonemic contrasts, and says what it lets you practise: the sounds the languages you speak don't have. It is still marked as incoming, and the skill is still Minimal pairs on decks and cards (#196).
- Where the decks' texts come from has a page of its own: Settings shows one Sources row that opens it, in place of the whole list, so Settings is less crowded. With no sources to show, there is no row (#197).
- Messages that pop up now show at the top, just under the title bar, instead of at the bottom, where they covered the buttons you press next. A tap goes through one to whatever is under it, and it goes by itself after four seconds (#199).
- Today now says how many words are due, not cards. Its review asks each word in one skill, so a word due in recognition and in speaking counts once. A skill's tile still reviews every word due in that skill, so it can hold more than the number on the tile (#200).
- Every word in a script that a note, a meaning, a description, a grammar label or a fact quotes now has its reading beside it: "లేదు (lēdu) is 'there is not', the opposite of ఉంది (undi)." A learner who could not read the script yet could not read those either. New decks must do the same: the deck validator rejects a word left without its reading (#402).

### Removed

- Add a deck no longer offers From Anki, which was shown as coming. Decks now carry paths, readings, IPA and grammar that an Anki deck has no place for, so it is not planned (#402).

## [0.3.3] - 2026-10-05

### Added

- Review by skill on Today. Tap a skill's tile to review what is due in it, in every language you learn. With nothing due, it offers to revise every word you know in that skill; as in quick revision, only the misses are recorded (#191).
- A Speaking tile on Today, while speaking is on (#191).
- Quick revision can take one skill, or Spoken (listening and speaking together), as well as all of them (#191).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- While you type an answer in a language's own script, the "No keyboard? Try HeliBoard." line hides too, giving the card more room; it comes back when the keyboard closes (#185).

### Fixed

- Speaking cards no longer stop listening 3 seconds after you tap the microphone, whatever you are saying. They listen for up to 8 seconds, and stop once you stop talking. Being cut off mid-word, or before you had begun, gave "Didn't catch that" (#193).
- When a speaking card hears nothing, "Didn't catch that. Say it again." now shows in place of "Tap and say it", under the microphone, instead of below it, where the "Can't speak now" button covered it (#190).

## [0.3.2] - 2026-10-04

### Added

- Quick revision on Today: revise 5, 10, 15 or 20 words you know, picked at random from every language you learn. A word you get wrong comes back sooner; one you get right keeps its date. The fact of the day follows it (#183).
- A speaker on every card, reviews included; match pairs has none. Long-press it to play words automatically, also in Settings > Sound; words don't play by themselves until you turn that on (#182).
- A Sound switch in Settings. With sound off, every speaker is greyed out, and lessons and reviews skip the questions that need sound until it is back on; turning it off says so. With the phone's volume at zero, a listening card is greyed out and asks you to raise the volume (#182).
- Every word now carries how it is said in the IPA (/paːlu/), ready for the screens to show (#180).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Readings now use the letters of ISO 15919, written as the word is said, so words that differ only by a long vowel or a curled-back consonant read differently: పాలు, milk, is *pālu* and పలు, many, is *palu*. The README has the table. Typed answers don't need the marks: *palu*, *paalu* and *pālu* are all right (#180).
- While you type an answer, the Script / Latin letters switch hides and the card gets smaller, so it stays in view above the keyboard (#178).
- Today no longer lists your decks; the Decks tab does (#183).
- Each language's chip shows the first letter of its own name, so they no longer all show न, ন or న: हि Hindi, বা Bengali, తె Telugu, and so on (#179).

## [0.3.1] - 2026-10-04

### Fixed

- No sound played on Android 11 and later, in lessons, listening cards or anywhere else: the app could not find the phone's text-to-speech engine (#176).

## [0.3.0] - 2026-10-04

### Added

- A daily lesson for each language you learn: nine new words, three easy, three medium and three hard. Each word is taught, then checked at once, then asked again in another skill, so you hear and say words from the first lesson. Once today's lesson is done, Today offers another (#174).
- New kinds of question: choose a word's meaning, choose the word, or choose the word you heard; match four words with their meanings by dragging or tapping; and put a sentence's words in order. Reviews use them instead of rating yourself, and phrases are now practised by putting their words in order (#173).
- Assamese, taught from English: a full course like Telugu's, with its script, 18 themes, 24 grammar decks, a reading deck written for it, facts and number rules. No Assamese speaker has checked it yet, and every deck says so (#165).
- Marathi, Kannada and Gujarati, taught from English, each a full course like Telugu's. No speaker has checked them yet (#155).
- Learn a language without its alphabet: asked for each language as you choose it, and switchable in Settings > Alphabets. Its script, spelling and reading decks are left out, words show their romanisation first, and you answer in Latin letters for full credit (#167).
- Answer in Latin letters: production, listening and grammar drills offer Script or Latin letters. Common spellings such as `ee` for `i` count as the same answer (#47, #166).
- Report a bug, a feature or a suggestion from the bug icon on every screen, from Report a mistake on unchecked decks, or from a card in Inspect. Reports are text only, and your device's details are added only if you tick the box. Until mail reports are set up, reports open GitHub's new-issue form (#157).
- Inspect a deck: every card in one scrolling list, two or three lines each with its id, opening in place to show the rest (#159).
- A Pure black switch in Appearance, for OLED screens: black backgrounds whenever the app is dark (#163).
- Add your own deck from a file, placed in its course by the path's wildcards (#156).
- Search decks word by word, by language, theme and kind (#154).
- Review several languages one at a time, with a break between (#153).
- Settings shows a Logs section, marked "Feature incoming" (#162).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- Every course now opens with a few words and basic sentences, then the sounds English lacks and how the grammar differs, then five more themes; the script comes after those six themes. Until you reach it, typed answers start in Latin letters and count in full; after it, a right answer in Latin letters counts as a hard recall (#168).
- New words come only in lessons. Start review is your due reviews and the other skills of words you have been taught, and the new-cards-per-day setting is gone. A deck with nothing due offers a lesson of its words (#174).
- Every reading now follows one scheme per language, the way it is typed in chat: lowercase, with no length or retroflex marks, spelled as said (`pani`, not `paanii`). Hindi writes ड़ as `r` (`larka`) (#164).
- Japanese is no longer in the app; for foreign languages there is Spanish for now. Its decks stay in the repository (#171).
- The keyboard tip under a typed answer is now one line: "No Hindi keyboard? Try HeliBoard." (#158).
- Telugu and Kannada answers accept `f` for `ph` (#172).

### Fixed

- The colour swatches in Appearance were invisible except for the one chosen (#161).
- In Inspect, a card's Report button sits beside its id, and a deck that can't be found still has the bug icon (#172).
- A report from placement didn't name its screen (#172).

## [0.2.0] - 2026-10-03

### Added

- Reading comprehension, a new drill with short passages and questions (multiple choice or true/false), a glossary of older words, and a chip to show or hide romanisation on the passage. Bengali reads Tagore's *Sahaj Path*, Hindi reads Premchand's *Panch Parmeshwar*, Telugu reads Gurajada's *Diddubatu*, each credited in Settings > Sources (#147, #149, #150).
- Bengali, Hindi and Telugu now cover the same ground: family, work, home and daily-life themes; a shared set of grammar; every number from 21 to 99 for Bengali and Hindi (Telugu already builds numbers from parts); a primer of formal and everyday words side by side; and a slang deck with an advanced spelling deck (#145, #146, #149, #150).
- Every course now opens with a script run-through, sounds to tell apart, and a short tour of how the grammar differs from English, before its first theme (#132, #133, #135).
- A script guide for Bengali, Hindi and Telugu, shown once before that script's first letters or any time from Tips, each with a short "first words to read" deck (#136, #137, #138, #140).
- Speaking: say an answer aloud and have your phone's own speech recognition grade it, with pause and per-language/global off switches, a first-launch microphone and speaker check, and sound-difference feedback on a close wrong answer (#127, #128, #129, #134).
- Course paths: Today teaches new cards unit by unit along each course's path, giving every language an equal share of the day; first launch opens with a welcome tour and asks what to learn, offering a level check or a fresh start per language (#122, #124, #125, #126).
- Progress now shows one language at a time, with a chip to switch between them (#121).
- Appearance: the four colour seeds, high-contrast drill colours, and the card text-size slider now work (#116).
- Settings can check GitHub for a newer Fluenough, download it and start the install, with a cloud-backup section marked "Feature incoming" (#142).

### Changed

- **Decks now come from a branch of their own.** The app downloads decks from the repository's `decks-live` branch instead of `main`, so a deck can be fixed or added without an app release and an app change never waits on a deck check. Update to this version to keep getting new and corrected decks: an older app keeps the decks it already has (the copy on `main` is frozen) and shows no error. Nothing changes in what you see or in your progress.
- A word's id now names only its language, not the deck or course it's taught in, so the same word taught in two decks shares one schedule; progress recorded by 0.1.0 does not carry over to 0.2.0 (#145).

### Fixed

- Every deck used to read "Done" after its first session and couldn't be studied again; decks now read "Not done" until something in them is learned, with separate "Learn anyway" and "Revise" buttons once they are (#120).
- On a day with reviews due, a deck could count as finished while one of its skills was still new, so Today moved on to the next unit of the path too early (#151).
- A typed answer of one or two letters allowed a typo, so any single wrong letter was treated as a near miss; a short answer now has to match exactly (#151).
- A near miss that was word for word another card's correct answer (such as the wrong person of a verb in a grammar drill) was offered as a slip to accept; it's now marked wrong (#151).
- A spoken or typed sentence ending in । or ॥ was marked wrong because the mark wasn't dropped before grading (#131).
- Leech actions (Reset, Set aside, Bring back) could double up or lose track of a card's state; Undo now only undoes the latest reset (#151).
- The "next due tomorrow" count on a session summary didn't follow the same rules as Today itself (#151).
- Importing a backup with a bad line crashed instead of showing an error (#151).

## [0.1.0] - 2026-10-02

Initial release. For changes before this point, see the commit history.

[Unreleased]: https://github.com/aaronified/fluenough/compare/v0.3.4...HEAD
[0.3.4]: https://github.com/aaronified/fluenough/compare/v0.3.3...v0.3.4
[0.3.3]: https://github.com/aaronified/fluenough/compare/v0.3.2...v0.3.3
[0.3.2]: https://github.com/aaronified/fluenough/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/aaronified/fluenough/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/aaronified/fluenough/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/aaronified/fluenough/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/aaronified/fluenough/releases/tag/v0.1.0
