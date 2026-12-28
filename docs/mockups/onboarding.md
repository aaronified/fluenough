# Onboarding: the present one and design C

Companion to `onboarding.html`. Awaiting approval (issue #2611). No app code is changed. The plan is `wiki/Plan-Onboarding.md`: the design screen by screen, the reviewing question, the two placement tests, the introduction schedule, the day-by-day walk, the numbers and the work packages.

Owner, 2026-12-27: "The review option is buried in and the onboarding (this needs to be tackled sooner than review) doesn't much talk about it. Plan a proper onboarding for the app. Survey all major language learning apps."

Owner, 2026-12-28: "C. But how will we get into reviewing? When people select their known languages, just get their intent then and there (if you want to participate in making fluenough better, you can review decks where you know both target and native languages. Do you want to do that) once they have selected at least 2 languages as known."

Owner, 2026-12-28, on the two placement tests: "And onboarding then will include the option to take placement for review as well as the learning languages". "If skipped, these cards can persist in the today page (dismissible, and upon dismissal, they will say how to take them from settings pages). And they will comeback after 5-10 days (twice only, no more after that) if the placements are not done for review but review intent is still there. The reviewer id will be assigned after they do the review placement." On the level test's guessable questions: "Its okay for now as we cannot do better".

Design A, drawn here before, is dropped: the owner chose C.

## Using it

Swipe, or tap a tab, to go between Present and C. The list under the tabs picks a step, and the arrows beside it go through them. It opens on C, at 1x, dark. Every step says when it happens: "First run", "Lesson 1", "After lesson 1", then "Day 1", "Day 3" and on (a day is a practice day), then moments that depend on the learner ("Lessons unfinished", "With two courses"), "No code yet" (after Yes, before a test is finished), "Updating", "Setup again", and other states of those screens ("State:"). The phone's own buttons work too; one that leads to a page this file does not draw says so. Under the gear: theme, text 1x or 1.4x, app language (English, Hindi, Bengali), the learner (also knows Telugu, or only the app's language), colours (Forest, or those of the owner's phone) and marking of changes. A dashed outline marks what is new or changed in C.

The reviewing question, in order:

- **Day 7: after the lesson, languages**, "Add a language you know", then **Day 7: on leaving, the question**, then **after Yes, one short test**.
- **Updating: a later day, after lesson**: the same question as a card, for someone who already knows both.
- **Setup again: after adding Telugu**, then **on a Save that gives the first course**. Gone through with nothing changed, its button is "Done" and nothing is asked.
- **State: adds Hindustani** (app in English only): someone who started Marathi without the script chip adds Hindustani, is asked about the letters and about explaining, then the reviewing question.
- **State: no course: nothing asked**: two known languages with no course to review between them.
- **State: said No, Review decks**: the way in stays.
- **State: a language with no script answer**: the page names it, with a button to its page.

Added from the Review decks page, a language is asked about over that page, and either answer leaves the person there.

The two tests, in order:

- **Level test, skipped:** **After lesson 1: find your level**, "Not now", then **Day 1: skipped, so the level test waits on Today**, the cross, then **where to take it**.
- **Review test, taken:** after Yes, "Take the test": **the decks download** (a button that leads here goes on by itself after a second, as the app would), **how well, no Beginner**, **up to 40 questions** (one is drawn), **finished, the code**.
- **Review test, put off:** "Later": **the card on Today**, the cross, **where, and the return**, then **Day 14** and **Day 21**, after which it does not return.
- **No code yet:** Settings, Review decks, the row on Decks, a unit's "Review" button, Telugu's page under Languages I know, and its skills sheet. **State: waiting, also knows a language with no test** adds a second course card that says why it has no test.
- **Several waiting:** one card on Today (**Day 7, level card still there**, and **State: more than three tests waiting**). The cross on the second leads to where to take them, one line for each kind.
- **With a code:** **State: has a code, turns it on again** is the turn-on dialog with no test and no promise of a code. **State: no course with a test** is the one case where the code comes without a test.

The learner who is drawn:

| App language | Learns | Can review (when they also know Telugu) |
|---|---|---|
| English | Spanish | Telugu, taught from English |
| Hindi | Bengali | Telugu, taught from Hindi |
| Bengali | Hindustani | Telugu, taught from Bengali |

Hindustani is written in two scripts, so picking it opens today's "Which script?" sheet. C does not ask what languages the learner knows on the first run, so the Telugu speaker adds Telugu from the card on day 7 and is asked about reviewing there. The review test is therefore offered from that question, not in the first run. With "App language only", the question never comes and the Review decks page says why.

## The designs

- **Present.** Today's first run as walked, then the screens to a first review question (Settings, Checking decks, turn on, the guide, languages you review, download, question).
- **C, start at once.** App language and course, then the lesson. Level and other languages are asked later, one card at a time. The reviewing question comes when what is saved first gives a course to review, and Yes leads to one short test before there is a reviewer code. A test that is skipped waits on one card on Today. **Main downside:** more cards in the first two weeks, and until the languages card the app does not know what the learner already reads.

At most one invitation a day, a day free between two, no checklist, and nothing about reviewing in the first run. The test card is a reminder, not an invitation: the review test returns 7 days after "Not now", twice; the level test does not return.

## Taps and screens, counted

Fresh install, app in the phone's language, one new language explained in it, no other known language, "start at the beginning".

| | Present | C |
|---|---|---|
| Screens before the first exercise | 14 | 6 |
| Taps to its answer | 17 | 8 |
| Questions before it | 7 | 2 |
| Invitations and the sound question, first 14 practice days | 0 | 6 |
| Test cards on Today in those days, everything declined | 0 | 1; 3 for someone who can review and puts the test off |
| The same for someone who can review, the reviewing question counted | 0 | 7 |
| Taps from first launch to a review question, came only to review | about 27 | 17, and the test |

Present is from the walk of the app (tour skipped). C is counted from the mockup: the phone's buttons, plus one tap to pick the course (drawn already picked) and one to answer. Where the app's language explains no course (Gujarati, Tamil, Telugu), today's explain step adds a screen and two taps. A course with a choice of script (Hindustani here) adds one tap for its sheet, today and in C. The "about 27" was not run as one path; section 13 of the plan says how both review counts are made up.

## What is drawn from the app, and what is approximate

- Strings the app has are read from `lib/l10n` (en, hi, bn; ta for the two Tamil states) as they are on `main`. New ones are drafts, listed below.
- Drawn after screens the app has today: the explain step, the question and line under a course, the "Explain ... in" sheet, the wait for the course list and its failure, the download screen's states, the level offer, "Languages I know", the script sheet, the line for a phone with no voice, the buttons for moving lessons, the turn-on dialog, the download question, the reason sheet on "No", "Reviews to send", and the speaker buttons under the language tiles and beside two headings. Sizes, dates and progress figures are made up.
- The reviewing question is drawn as the app's dialog, and as the app's header card on the summary.
- The review test's pages are drawn after the level test's: the "How well do you know" page, and one question in the drill frame. The question, its answers and the dates are made up. The test card, the end page, the rows "Test to review", the button on the skills sheet and the unit page's dialog are new. Under a dialog, the pages behind are only a title bar where this file does not draw them.
- Download sizes are counted from the deck index on `decks-live` at 4c6a7ff32 (Telugu 5.6 MB from English, 7.9 MB from Hindi, 7.8 MB from Bengali), fonts not counted.
- The two languages in the question, and the course reviewed, are picked for the drawing; the app would take them from the first course in its list the person can review.
- The course list is cut down: the app's rows also show the level and size and carry a report button, and the list has filters. "Languages you know" and "Languages I know" follow 0.19.0; adding a language there is drawn as a row, and its level knobs are not drawn, so the question is drawn one step after the adding. "Check your choices" leaves out the skill cards 0.19.0 draws on it.
- Today, Decks, the summary and the Settings list are cut down to what the plan touches. The logo, icons and situation tiles are stand-ins.
- The phone's own boxes (microphone, notifications, add widget, file picker, share) and the level test itself are not drawn; the button says what would open.
- Bhojpuri stands for the languages with no level test (it is taught from English, Hindi and Bengali on `decks-live`).
- Not drawn: a course page's "Find my level" row, which the app has, and the unit button's dialog for someone with a code and reviewing off, which is today's less one sentence.
- In the real app, choosing the app's language is a tap on a tile and then the button. In C the phone's language is already picked.

## Self-check

Run with Playwright in Chromium on 2026-12-28 at viewports 390 and 360 wide, with the same results at both.

| Check | Result |
|---|---|
| Renders: every step of both, x 3 app languages, x 1x and 1.4x, x both learners, x both themes, x both colour sets | 4600 at each width |
| Anything outside the phone's sides | None |
| Text or content cut off sideways | None |
| Body squeezed under 300 px, or a bottom bar below the phone | None |
| A string left unfilled or missing, or a new string not used | None |
| Buttons under 48 x 48 | None |
| Every step reached with the arrows, matching the list | English: Present 26, C 93. Hindi: 26, 91. Bengali: 27, 92. App language only: 24 and 50, 24 and 48, 25 and 49 |
| Paths walked with the phone's own buttons, each step landing where expected | 33 of 33: the first run to a skipped level test; the question, then the test taken, put off, or said No; the card's cross on each day; the card with two tests, and with more than three; each "No code yet" way into the test; an update; someone who already reviews, and turns it on again; nobody asked who has no course |
| After Yes or No on the update card, saving in setup again asks nothing, and Review decks shows that answer | Yes |
| Both answers of the question and of the test offer in view without scrolling (dialogs and cards; 1x and 1.4x, three languages) | Yes |
| The test card's cross, its first button or first row, and "Got it" (one, two and more than three tests), in view on Today without scrolling (360 wide, 1x and 1.4x, three languages) | Yes; with more than three, 12 px to spare in English and Bengali at 1.4x |
| The buttons on the skills sheet, the turn-on-again dialog and the Review decks page with a no-test course, in view without scrolling (360 wide, 1x and 1.4x, three languages) | Yes |
| Screen 1 at 1x and 1.4x, three languages: six tiles and their speakers in view without scrolling | Yes |
| The band on Today, and both buttons of "Make the day shorter?", at 1x and 1.4x, three languages | In view without scrolling |
| A swipe moves to the other design | Yes |
| Console errors or warnings | None |

Lowest contrast found (WCAG ratio; 4.5 is needed for text, 3 for icons). Text under a dialog's scrim is not counted. The lowest text in light is on a screen of Present.

| Theme | Colours | Text | Icons |
|---|---|---|---|
| Dark | Forest and phone | 7.2 | 7.2 |
| Light | Forest | 5.3 | 5.8 |
| Light | Phone | 5.3 | 5.8 |

What scrolls:

- At 1.4x screen 1 scrolls in all three languages: "I have a backup file" is below the edge (the "No account needed" line is in view). A fade shows there is more, and "Next" stays.
- Today with a card or a band scrolls, and so do the language bar hint and the Tamil explain step. With more than three tests waiting, "Show all" is below the edge at 1.4x, and in Bengali at 1x too. The card's dismiss button was first drawn under its rows and was then below the edge at 1.4x with two tests, so it is a cross at the top. The "where to take it" card for three or more tests first gave each kind its full path, and "Got it" was then below the edge in English at 1.4x; it now says "In Settings:" and one short line a kind.
- At 1.4x the Review decks page with a second course card scrolls, its "Take the test" in view.
- At 1.4x "What to learn" also scrolls a little in Hindi and Bengali, and the summary with the reviewing card scrolls a little in English and Bengali, both answers in view.

## Not checked

- A real phone or Android, TalkBack or any screen reader, keyboard order, Firefox and Safari.
- The fonts are the system's Roboto and Noto, not the app's downloaded fonts.
- The Hindi and Bengali drafts, by a reader. Gujarati, Tamil and Telugu are not drafted.
- The screenshots looked at were a sample; the rest rests on the automatic checks.

## New strings (drafts)

The keys are the mockup's, not the app's. Words in braces are filled in. The five starting `ask` are the reviewing question. `turnBody` replaces the app's `reviewTurnOnBody`, and `turnAgainBody` is what someone with a code reads instead; the other texts that promise a code are in section 7 of the plan.

| Key | English | Hindi | Bengali |
|---|---|---|---|
| `askTitle` | Help make Fluenough better? | Fluenough को बेहतर बनाने में मदद करेंगे? | Fluenough-কে আরও ভালো করতে সাহায্য করবেন? |
| `askBody` | You can review decks where you know both languages. You know {a} and {b}. Do you want to do that? | जिन डेक की दोनों भाषाएँ आपको आती हैं, उन्हें आप जाँच सकते हैं। आपको {a} और {b} आती हैं। क्या आप ऐसा करना चाहेंगे? | যে ডেকের দুটো ভাষাই আপনি জানেন, সেটা যাচাই করতে পারেন। আপনি {a} আর {b} জানেন। করবেন? |
| `askNote` | After one short test you get a reviewer code, which is public; your mail address is not. You send your reviews from your own mail, always from the same address. | एक छोटे टेस्ट के बाद आपको एक जाँच कोड मिलता है, जो सबको दिखता है; आपका मेल पता नहीं। जाँच आप अपने मेल से भेजते हैं, हर बार उसी पते से। | একটা ছোট টেস্টের পর আপনি একটা যাচাইকারী কোড পান, যা সবাই দেখতে পায়; আপনার মেল ঠিকানা নয়। যাচাইগুলো আপনি নিজের মেল থেকে পাঠান, সব সময় একই ঠিকানা থেকে। |
| `askOnTitle` | {review} is on | “{review}” चालू है | “{review}” চালু হয়েছে |
| `askWhere` | You find it in {settings}, and at the top of {decks}. | यह {settings} में और {decks} के सबसे ऊपर मिलेगा। | {settings} থেকে, আর {decks} পাতার একেবারে ওপরে পাবেন। |
| `backup` | I have a backup file | मेरे पास बैकअप फ़ाइल है | আমার কাছে ব্যাকআপ ফাইল আছে |
| `change` | Change | बदलें | বদলান |
| `swipe` | Swipe, or tap the arrow, to go on. | आगे बढ़ने के लिए स्वाइप करें या तीर पर टैप करें। | এগোতে সোয়াইপ করুন বা তীরে ট্যাপ করুন। |
| `hear` | Can you hear this? | क्या यह सुनाई देता है? | এটা শুনতে পাচ্ছেন? |
| `play` | Play | चलाएँ | চালান |
| `sayToo` | Say the words too? | शब्द बोलकर भी देखें? | শব্দগুলো বলেও দেখবেন? |
| `mic` | Fluenough needs the microphone to hear you say it. | आपको बोलते हुए सुनने के लिए Fluenough को माइक चाहिए। | আপনার বলা শুনতে Fluenough-এর মাইক্রোফোন লাগবে। |
| `remindMe` | Remind me | मुझे याद दिलाएँ | মনে করিয়ে দিন |
| `one` | Answer one question | एक सवाल का जवाब दें | একটা প্রশ্নের উত্তর দিন |
| `forCheck` | {language} decks, {size}, for reviewing only. You will not be learning it. | {language} के डेक, {size}, सिर्फ़ जाँचने के लिए। आप इसे सीखेंगे नहीं। | {language} ডেক, {size}, শুধু যাচাইয়ের জন্য। আপনি এটা শিখবেন না। |
| `saved` | Saved on this phone. Send your answers when you like, from your own mail. | इसी फ़ोन पर सेव हो गया। जब चाहें, अपने मेल से जवाब भेजें। | এই ফোনে সেভ হয়েছে। যখন খুশি নিজের মেল থেকে উত্তর পাঠান। |
| `more` | Another question | एक और सवाल | আর একটা প্রশ্ন |
| `hide` | Hide | हटाएँ | সরান |
| `todayN` | {language}: {n} questions today | {language}: आज {n} सवाल | {language}: আজ {n}টা প্রশ্ন |
| `none` | No courses you can review yet | अभी ऐसा कोई कोर्स नहीं जिसे आप जाँच सकें | এখনও যাচাই করার মতো কোনও কোর্স নেই |
| `noneWhy` | You can review a course when you know both its languages and read both scripts. | कोई कोर्स तभी जाँच सकते हैं जब उसकी दोनों भाषाएँ आती हों और दोनों लिपियाँ पढ़ लेते हों। | একটা কোর্সের দুটো ভাষাই জানলে আর দুটো লিপিই পড়তে পারলে সেটা যাচাই করা যায়। |
| `from` | from {language} | {language} से | {language} থেকে |
| `knowSome` | I already know some {language} | मुझे थोड़ी-बहुत {language} आती है | {language} আমি একটু-আধটু জানি |
| `readScript` | I already read and write {script} | मुझे {script} पढ़नी और लिखनी आती है | {script} আমি পড়তে ও লিখতে পারি |
| `rowSub` | Help review decks in languages you know | जो भाषाएँ आती हैं, उनके डेक जाँचने में मदद करें | যে ভাষা জানেন, তার ডেক যাচাইয়ে সাহায্য করুন |
| `langsTitle` | Do you know another language well? | क्या कोई और भाषा अच्छी तरह आती है? | আর কোনও ভাষা ভালো জানেন? |
| `langsBody` | Lessons can be explained in it, and you can skip the letters of a script you read. | पाठ उसमें समझाए जा सकते हैं, और जो लिपि आप पढ़ते हैं उसके अक्षर छोड़ सकते हैं। | পাঠ সেই ভাষায় বোঝানো যায়, আর যে লিপি আপনি পড়েন তার অক্ষর বাদ দিতে পারেন। |
| `noOther` | No other language | और कोई भाषा नहीं | আর কোনও ভাষা নেই |
| `checkVol` | Check the volume, then try again. | वॉल्यूम देखें, फिर से कोशिश करें। | ভলিউম দেখে আবার চেষ্টা করুন। |
| `turnOff` | Turn listening off | सुनना बंद करें | শোনা বন্ধ করুন |
| `turnedOff` | Listening is turned off. You can turn it on in Settings. | सुनना बंद कर दिया गया। इसे सेटिंग में चालू कर सकते हैं। | শোনার প্রশ্ন বন্ধ করা হলো। সেটিংস থেকে চালু করতে পারবেন। |
| `skipTitle` | Skip the {script} letters in {course}? | {course} में {script} के अक्षर छोड़ दें? | {course} কোর্সে {script} অক্ষরগুলো বাদ দেবেন? |
| `skipBody` | You read {script}. Words are still read and typed in it. | आप {script} पढ़ते हैं। शब्द फिर भी इसी लिपि में पढ़ने और लिखने होंगे। | আপনি {script} পড়তে পারেন। শব্দগুলো তবু এই লিপিতেই পড়তে আর লিখতে হবে। |
| `skipYes` | Skip the letters | अक्षर छोड़ें | অক্ষর বাদ দিন |
| `explTitle` | Explain {course} in {language}? | {course} को {language} में समझाया जाए? | {course} কি {language} ভাষায় বোঝানো হবে? |
| `widgetTitle` | Put today on your home screen? | आज का काम होम स्क्रीन पर रखें? | আজকের কাজ হোম স্ক্রিনে রাখবেন? |
| `widgetBody` | A widget shows what is due and opens your lesson. | विजेट बताता है कि क्या बाकी है, और पाठ खोलता है। | উইজেট দেখায় কী বাকি, আর পাঠ খুলে দেয়। |
| `addIt` | Add it | जोड़ें | যোগ করুন |
| `backupTitle` | Save a copy of your progress? | अपनी प्रगति की कॉपी रखें? | অগ্রগতির একটা কপি রাখবেন? |
| `backupBody` | A backup file can move it to another phone. | बैकअप फ़ाइल से इसे दूसरे फ़ोन पर ले जा सकते हैं। | ব্যাকআপ ফাইল দিয়ে অন্য ফোনে নিয়ে যাওয়া যায়। |
| `backUp` | Back up | बैकअप लें | ব্যাকআপ নিন |
| `hardTitle` | {n} cards you keep missing | {n} कार्ड बार-बार गलत हो रहे हैं | {n}টা কার্ড বারবার ভুল হচ্ছে |
| `hardBody` | See them together, to reset them or set them aside. | उन्हें एक साथ देखें, और दोबारा शुरू करें या अलग रख दें। | একসঙ্গে দেখে নতুন করে শুরু করুন বা সরিয়ে রাখুন। |
| `seeThem` | See them | देखें | দেখুন |
| `readTitle` | You can read {script} now | अब आप {script} पढ़ लेते हैं | এখন আপনি {script} পড়তে পারেন |
| `readBody` | Hide the Latin letters on reading cards? | पढ़ने वाले कार्डों पर लैटिन अक्षर छिपा दें? | পড়ার কার্ডে লাতিন অক্ষর লুকোবেন? |
| `hideThem` | Hide them | छिपाएँ | লুকোন |
| `keepThem` | Keep them | रहने दें | থাকুক |
| `shortTitle` | Make the day shorter? | दिन का समय घटाएँ? | দিনের সময় কমাবেন? |
| `shortBody` | The last days did not fit. Try {n} minutes? | पिछले दिन पूरे नहीं हो पाए। {n} मिनट आज़माएँ? | শেষ কয়েক দিন পুরো হয়নি। {n} মিনিট চেষ্টা করবেন? |
| `useMin` | Use {n} minutes | {n} मिनट रखें | {n} মিনিট করুন |
| `keepMin` | Keep {n} | {n} ही रहने दें | {n}-ই থাক |
| `barHint` | Tap the name, or swipe it, to change language. | भाषा बदलने के लिए नाम पर टैप या स्वाइप करें। | ভাষা বদলাতে নামে ট্যাপ বা সোয়াইপ করুন। |
| `toSend` | {n} answers to send | {n} जवाब भेजने बाकी | {n}টা উত্তর পাঠানো বাকি |
| `testTitle` | First, one short test | पहले एक छोटा टेस्ट | আগে একটা ছোট টেস্ট |
| `testBody` | Take a test in {language}, about five minutes. When you finish it you get your reviewer code, and the result goes with your reviews. | {language} का करीब पाँच मिनट का टेस्ट दें। पूरा करते ही आपका जाँच कोड मिलेगा, और नतीजा आपकी जाँच के साथ जाएगा। | {language} ভাষার মিনিট পাঁচেকের একটা টেস্ট দিন। শেষ করলেই যাচাইকারী কোড পাবেন, আর ফলাফল আপনার যাচাইয়ের সঙ্গে যাবে। |
| `takeTest` | Take the test | टेस्ट दें | টেস্ট দিন |
| `shortTest` | Short test: {language} | छोटा टेस्ट: {language} | ছোট টেস্ট: {language} |
| `shortTests` | Short tests waiting | छोटे टेस्ट बाकी हैं | ছোট টেস্ট বাকি |
| `cardBody` | About five minutes. When you finish it you get your reviewer code. {size} to download. | करीब पाँच मिनट। पूरा करते ही आपका जाँच कोड मिलेगा। {size} डाउनलोड होगा। | মিনিট পাঁচেক। শেষ করলেই যাচাইকারী কোড পাবেন। {size} ডাউনলোড হবে। |
| `forLessons` | Finds where your lessons start | पता चलेगा कि पाठ कहाँ से शुरू हों | পাঠ কোথা থেকে শুরু হবে, জানা যাবে |
| `forReview` | For reviewing, {size} to download | जाँचने के लिए, {size} डाउनलोड | যাচাইয়ের জন্য, {size} ডাউনলোড |
| `showAll` | Show all | सब दिखाएँ | সব দেখান |
| `laterOne` | You can take it later | इसे बाद में भी दे सकते हैं | পরেও দিতে পারবেন |
| `laterMany` | You can take them later | इन्हें बाद में भी दे सकते हैं | এগুলো পরেও দিতে পারবেন |
| `comesBack` | The review test will show here again in a week. | जाँच वाला टेस्ट एक हफ़्ते बाद यहाँ फिर दिखेगा। | যাচাইয়ের টেস্ট এক সপ্তাহ পরে এখানে আবার দেখাবে। |
| `waitRow` | One short test to go | एक छोटा टेस्ट बाकी है | একটা ছোট টেস্ট বাকি |
| `waitDecks` | {language}: one short test to go | {language}: एक छोटा टेस्ट बाकी | {language}: একটা ছোট টেস্ট বাকি |
| `codeAfter` | Your reviewer code comes after one short test | आपका जाँच कोड एक छोटे टेस्ट के बाद मिलेगा | একটা ছোট টেস্টের পর যাচাইকারী কোড পাবেন |
| `finished` | Test finished | टेस्ट पूरा हुआ | টেস্ট শেষ |
| `goesWith` | The result goes with your reviews. | नतीजा आपकी जाँच के साथ जाएगा। | ফলাফল আপনার যাচাইয়ের সঙ্গে যাবে। |
| `testRow` | Test to review {language} | {language} जाँचने का टेस्ट | {language} যাচাইয়ের টেস্ট |
| `notTaken` | Not taken | अभी नहीं दिया | দেওয়া হয়নি |
| `takenOn` | Taken {date} | {date} को दिया | {date} দিয়েছেন |
| `takeAgain` | Take again | फिर से दें | আবার দিন |
| `takeToReview` | Take the test to review | जाँचने के लिए टेस्ट दें | যাচাই করতে টেস্ট দিন |
| `rtGetting` | Downloading the decks, then the test starts. | डेक डाउनलोड हो रहे हैं, फिर टेस्ट शुरू होगा। | ডেকগুলো ডাউনলোড হচ্ছে, তারপর টেস্ট শুরু হবে। |
| `turnBody` | You get a reviewer code after one short test. Send your reviews to Fluenough from your own mail, always from the same mail address. | एक छोटे टेस्ट के बाद आपको एक जाँच कोड मिलेगा। अपनी जाँच Fluenough को अपने मेल से भेजें, हर बार उसी मेल पते से। | একটা ছোট টেস্টের পর একটা যাচাইকারী কোড পাবেন। যাচাইগুলো Fluenough-কে নিজের মেল থেকে পাঠাবেন, সব সময় একই ঠিকানা থেকে। |
| `noTest` | No test for {language} yet. A short test in another language gets you your code. | {language} का अभी कोई टेस्ट नहीं है। किसी और भाषा का छोटा टेस्ट देने पर आपको जाँच कोड मिलेगा। | {language} ভাষার এখনও কোনও টেস্ট নেই। অন্য ভাষার একটা ছোট টেস্ট দিলে যাচাইকারী কোড পাবেন। |
| `inSettings` | In Settings: | सेटिंग में: | সেটিংস-এ: |
| `whereLevels` | Level tests | लेवल टेस्ट | লেভেল টেস্ট |
| `whereReviews` | Review tests | जाँच वाले टेस्ट | যাচাইয়ের টেস্ট |
| `turnAgainBody` | Send your reviews to Fluenough from your own mail, always from the same mail address. | अपनी जाँच Fluenough को अपने मेल से भेजें, हर बार उसी मेल पते से। | যাচাইগুলো Fluenough-কে নিজের মেল থেকে পাঠাবেন, সব সময় একই ঠিকানা থেকে। |

## Questions for the owner

Approve C with the two tests as drawn? The choices taken as defaults are in section 16 of the plan. Three to look at first:

- One finished test gives the reviewer code. A test in a further language is offered on Review decks and the language's page, not on Today.
- The code comes without a test only where nothing the person can review has one. So someone who wants to review only Bhojpuri, and can also review Telugu, takes the Telugu test.
- The test result goes in the mailed files only, not in the public issue.
