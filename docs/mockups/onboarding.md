# Onboarding: the present one and two designs

Companion to `onboarding.html`. Awaiting approval (issue #2611). No app code is changed. The plan is `wiki/Plan-Onboarding.md`: the two designs screen by screen, the introduction schedule, the day-by-day walk, the comparison and the work packages.

Owner, 2026-12-27: "The review option is buried in and the onboarding (this needs to be tackled sooner than review) doesn't much talk about it. Plan a proper onboarding for the app. Survey all major language learning apps."

Owner, 2026-12-28: "B is needlessly complicated. A and C looks fine. Refine them further. In C, it jump starts learning. And that is fine. We may introduce reviews after a while actually. Not everything needs to be dumped asap. Think on those lines, and flesh out the two options."

## Using it

Swipe, or tap a tab, to go between Present, A and C. The list under the tabs picks a step, and the arrows beside it go through them. A and C run in the order a learner meets them: "First run", "Lesson 1", "After lesson 1", then "Day 1", "Day 2" and on, then moments that depend on the learner ("When ..."), then other states of those screens ("State:"). A day is a practice day. The phone's own buttons work too; one that leads to a page this file does not draw says so. It opens on A, at 1x, dark. Under the gear: theme, text 1x or 1.4x, app language (English, Hindi, Bengali), the learner (also knows Telugu, or only the app's language), colours (Forest, or those of the owner's phone) and marking of changes. A dashed outline marks what is new or changed in A and C. With the app in English, C ends with a second example: someone who started Marathi without the script chip adds Hindi, and is asked the two questions that follow.

The learner who is drawn:

| App language | Learns | Can review (when they also know Telugu) |
|---|---|---|
| English | Spanish | Telugu, taught from English |
| Hindi | Bengali | Telugu, taught from Hindi |
| Bengali | Hindustani | Telugu, taught from Bengali |

Hindustani is written in two scripts, so picking it opens today's "Which script?" sheet, drawn in all three.

A asks what languages the learner knows on the first run. C does not, so there the Telugu speaker adds Telugu from the card on day 7, and reviewing is offered on day 9. With "App language only", every offer to review is gone and the Review decks page says why.

## The designs

- **Present.** Today's first run as walked, then the screens to a first review question (Settings, Checking decks, turn on, the guide, languages you review, download, question).
- **A, lesson first (recommended).** App language, languages you know, course, level, then the lesson. **Main downside:** everyone answers "What languages do you know?" before seeing a word.
- **C, start at once.** App language and course, then the lesson. Level and other languages are asked later, one card at a time. **Main downside:** more cards in the first two weeks, and until the languages question the app does not know what the learner already reads.

Both share the rest: at most one card a day, a day free between two, no checklist, and nothing about reviewing during setup.

## Taps and screens, counted

Fresh install, app in the phone's language, one new language explained in it, no other known language, "start at the beginning".

| | Present | A | C |
|---|---|---|---|
| Screens before the first exercise | 14 | 7 | 6 |
| Taps to its answer | 17 | 9 | 8 |
| Invitations and the sound question, first 14 practice days | 0 | 4 | 6 |

Present is from the walk of the app (tour skipped). A and C are counted from the mockup: the phone's buttons, plus one tap to pick the course (drawn already picked) and one to answer. Where the app's language explains no course (Gujarati, Tamil, Telugu), today's explain step adds a screen and two taps. A course with a choice of script (Hindustani here) adds one tap for its sheet, today and in A and C.

## What is drawn from the app, and what is approximate

- Strings the app has are read from `lib/l10n` (en, hi, bn; ta for the two Tamil states) as they are on `main`. New ones are drafts, listed below.
- Drawn after screens the app has today: the explain step, the question and line under a course, the "Explain ... in" sheet, the wait for the course list and its failure, the download screen's states, the level offer, "Languages I know", the script sheet, the line for a phone with no voice, the buttons for moving lessons, the turn-on dialog, the reason sheet on "No", "Reviews to send", and the speaker buttons under the language tiles and beside two headings. Sizes, dates and progress figures are made up.
- The course list is cut down: the app's rows also show the level and size and carry a report button, and the list has filters. "Languages you know" and "Languages I know" follow 0.19.0; adding a language there is drawn as a chip or a row, and its level knobs are not drawn. "Check your choices" leaves out the skill cards 0.19.0 draws on it.
- Today, Decks, the summary and the Settings list are cut down to what the plan touches. The logo, icons and situation tiles are stand-ins.
- The phone's own boxes (microphone, notifications, add widget, file picker, share) and the level test are not drawn; the button says what would open.
- The course reviewed is picked for the drawing; the app would take the first eligible one in its list.
- In the real app, choosing the app's language is a tap on a tile and then the button. In A and C the phone's language is already picked.

## Self-check

Run with Playwright in Chromium on 2026-12-28 at viewports 390 and 360 wide, with the same results at both.

| Check | Result |
|---|---|
| Renders: every step of all three, x 3 app languages, x 1x and 1.4x, x both learners, x both themes, x both colour sets | 5840 at each width |
| Anything outside the phone's sides | None |
| Text or content cut off sideways | None |
| Body squeezed under 300 px, or a bottom bar below the phone | None |
| A string left unfilled or missing | None |
| Buttons under 48 x 48 | None |
| Every step reached with the arrows, matching the list | English: Present 26, A 52, C 57. Hindi: 26, 54, 56. Bengali: 27, 55, 57 |
| Paths walked with the phone's own buttons, each step landing where expected | 35 of 35: both first runs to the end of lesson 1, also with the script sheet; "nothing heard", both ways; review from the card, the Today band, Decks and Settings; C's languages card and the Marathi example; "Not now", "Cancel", "No", "Skip"; restart |
| Screen 1 at 1x and 1.4x, three languages: six tiles and their speakers in view without scrolling | Yes |
| The band on Today at 1x and 1.4x, three languages, in view without scrolling | Yes |
| A swipe moves to the next design | Yes |
| Console errors or warnings | None |

Lowest contrast found (WCAG ratio; 4.5 is needed for text, 3 for icons). Text under a dialog's scrim is not counted.

| Theme | Colours | Text | Icons |
|---|---|---|---|
| Dark | Forest and phone | 7.2 | 7.2 |
| Light | Forest | 5.3 | 5.8 |
| Light | Phone | 5.3 | 5.8 |

What scrolls:

- At 1.4x screen 1 scrolls in all three languages: "I have a backup file" is below the edge (the "No account needed" line is in view). A fade shows there is more, and "Next" stays.
- The "Make the day shorter?" card on Today scrolls with Today. At 1x both its buttons are in view.
- Today with a band or card, the language bar hint and the Tamil explain step scroll.

## Not checked

- A real phone or Android, TalkBack or any screen reader, keyboard order, Firefox and Safari.
- The fonts are the system's Roboto and Noto, not the app's downloaded fonts.
- The Hindi and Bengali drafts, by a reader. Gujarati, Tamil and Telugu are not drafted.
- The screenshots looked at were a sample; the rest rests on the automatic checks.

## New strings (drafts)

The keys are the mockup's, not the app's. Words in braces are filled in.

| Key | English | Hindi | Bengali |
|---|---|---|---|
| `backup` | I have a backup file | मेरे पास बैकअप फ़ाइल है | আমার কাছে ব্যাকআপ ফাইল আছে |
| `change` | Change | बदलें | বদলান |
| `swipe` | Swipe, or tap the arrow, to go on. | आगे बढ़ने के लिए स्वाइप करें या तीर पर टैप करें। | এগোতে সোয়াইপ করুন বা তীরে ট্যাপ করুন। |
| `hear` | Can you hear this? | क्या यह सुनाई देता है? | এটা শুনতে পাচ্ছেন? |
| `play` | Play | चलाएँ | চালান |
| `sayToo` | Say the words too? | शब्द बोलकर भी देखें? | শব্দগুলো বলেও দেখবেন? |
| `mic` | Fluenough needs the microphone to hear you say it. | आपको बोलते हुए सुनने के लिए Fluenough को माइक चाहिए। | আপনার বলা শুনতে Fluenough-এর মাইক্রোফোন লাগবে। |
| `remindMe` | Remind me | मुझे याद दिलाएँ | মনে করিয়ে দিন |
| `invite` | Review the {language} decks? | {language} के डेक जाँचेंगे? | {language} ডেকগুলো যাচাই করবেন? |
| `youKnow` | You know {a} and {b}. | आपको {a} और {b} आती हैं। | আপনি {a} আর {b} জানেন। |
| `secs` | One question takes a few seconds. | एक सवाल में कुछ ही सेकंड लगते हैं। | একটা প্রশ্নে কয়েক সেকেন্ডই লাগে। |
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

## Question for the owner

A or C? Recommended: A (section 11 of the plan). Its downside is one more screen before the first lesson. The other choices are taken as defaults and listed in section 14.
