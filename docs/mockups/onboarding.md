# Onboarding: the present one and three designs

Companion to `onboarding.html`. Awaiting approval (issue #2611). No app code is changed. The plan is `wiki/Plan-Onboarding.md`: goals, survey, ranking, the flow screen by screen and the decisions for the owner.

Owner, 2026-12-27: "The review option is buried in and the onboarding (this needs to be tackled sooner than review) doesn't much talk about it. Plan a proper onboarding for the app. Survey all major language learning apps."

## Using it

Swipe, or tap a tab, to go between Present, A, B and C. The list under the tabs picks the screen, and the arrows beside it step through them. A lists its first run first, then the places found later ("Later:"), then other states of its screens ("State:"). The phone's own buttons work too; one that leads to a page this file does not draw says so. It opens on A, at 1x, dark. Under the gear: theme, text 1x or 1.4x, app language (English, Hindi, Bengali), the learner (also knows Telugu, or only the app's language), colours (Forest, or those of the owner's phone) and marking of changes. A dashed outline marks what is new or changed in A, B and C.

The learner who is drawn:

| App language | Learns | Can check (when they also know Telugu) |
|---|---|---|
| English | Spanish | Telugu, taught from English |
| Hindi | Bengali | Telugu, taught from Hindi |
| Bengali | Hindustani | Telugu, taught from Bengali |

With "App language only", every offer to check is gone, and the Check decks page and B's checker path say why.

## The designs

- **Present.** Today's first run as walked, then the eight screens to a first check question (Settings, Checking decks, turn on, the guide, languages you review, download, question).
- **A, lesson first (recommended).** Three questions, a lesson, then one offer after the first session and on Today, and fixed places on Decks and in Settings. **Main downside:** the offer waits for a lesson, so a person who only wants to check must still pick a course to learn and wait for its first decks; it also shortens the approved five-step setup.
- **B, two doors.** Everyone is asked "What brings you here?". **Main downside:** a role question for everyone, and a dead end for someone who cannot check.
- **C, start on Today.** Two questions, the rest as a list on Today. **Main downside:** the first lesson starts without knowing what the learner knows, and the list is easy to ignore.

## Taps and screens, counted

Fresh install, app in the phone's language, one new language explained in it, no other known language, "start at the beginning".

| | Present | A | B | C |
|---|---|---|---|---|
| Taps to the answer of the first exercise | 17 | 9 | 10 | 9 |
| Screens before it | 14 | 7 | 8 | 7 |

Present is from the walk of the app (tour skipped). A, B and C are counted from the mockup: the phone's buttons, plus one tap to pick the course (drawn already picked) and one to answer. In A, where the app's language explains no course (Gujarati, Tamil, Telugu), today's explain step adds a screen and two taps: 11 and 8. Where the picked course is not explained in the app's language and the teaching language was never answered about, today's question adds one tap.

## What is drawn from the app, and what is approximate

- Strings the app has are read from `lib/l10n` (en, hi, bn; ta for the two Tamil states) as they are on `main`. New ones are drafts, listed below.
- Drawn after screens the app has today: the explain step where no course is made in the app's language, the question and line under a course, the "Explain ... in" sheet, the wait for the course list and its failure, the download screen's states, the reason sheet on "No", "Reviews to send", and the speaker buttons under the language tiles and beside two headings (the app shows them where the phone has a voice). Sizes, dates and progress figures are made up.
- The course list is cut down: the app's rows also show the level and size and carry a report button, and the list has filters.
- "Languages you know" follows `main`. The open pull request #2609 changes its levels and locks the app's language; A would be built after it.
- The logo, the icons and the situation tiles are stand-ins. Today, the summary and the Settings list are cut down to what the plan touches.
- The course checked is picked for the drawing; the app would take the first eligible one in its list.
- In the real app, choosing the app's language is a tap on a tile and then the button. In A, B and C the phone's language is already picked.

## Self-check

Run with Playwright in Chromium on 2026-12-27, after the fixes from review, at viewports 390 and 360 wide, with the same results at both.

| Check | Result |
|---|---|
| Renders: every screen of all four, x 3 app languages, x 1x and 1.4x, x both learners, x both themes, x both colour sets | 4328 at each width |
| Anything outside the phone's sides | None |
| Text or content cut off sideways | None |
| Body squeezed under 300 px, or a bottom bar below the phone | None |
| A string left unfilled or missing | None |
| Buttons under 48 x 48 | None |
| Every screen reached with the arrows, matching the list | Present 26, A 42, B 18, C 17 |
| Paths walked with the phone's own buttons, each step landing where expected | 29 of 29: the first run of A, B and C; offer to sent; "No" and "Skip"; "No, I heard nothing"; "Cancel" from the summary, Today and Decks; "Not now" and "Hide"; restart; B's checker and both paths |
| A's screen 1 at 1x and 1.4x, three languages: six tiles and their speakers in view without scrolling | Yes |
| The band on Today at 1x and 1.4x, three languages, in view without scrolling | Yes |
| A swipe moves to the next design | Yes |
| Console errors or warnings | None |

Lowest contrast found (WCAG ratio; 4.5 is needed for text, 3 for icons). Text under a dialog's scrim is not counted.

| Theme | Colours | Text | Icons |
|---|---|---|---|
| Dark | Forest and phone | 7.2 | 7.2 |
| Light | Forest | 5.3 | 5.8 |
| Light | Phone | 5.3 | 5.8 |

What scrolls in A:

- At 1x: screen 1 and Today are in view but for their bottom padding. The Tamil explain step scrolls, as today's three cards do.
- At 1.4x: screen 1 scrolls in all three languages (the name, tagline and backup link are below; the "No account needed" line is in view). Today scrolls, with the band in view and Situations below. "Languages you know" scrolls in English and Hindi. A fade shows there is more, and the bottom button stays.

## Not checked

- A real phone or Android, TalkBack or any screen reader, keyboard order, Firefox and Safari.
- The fonts are the system's Roboto and Noto, not the app's downloaded fonts.
- The Hindi and Bengali drafts, by a reader. Gujarati, Tamil and Telugu are not drafted.
- The screenshots looked at were a sample; the rest rests on the automatic checks.

## New strings (drafts)

The keys are the mockup's, not the app's. `{language}` and `{size}` are filled in.

| Key | English | Hindi | Bengali |
|---|---|---|---|
| `line` | You can check the {language} decks. We will ask after your first lesson. | {language} के डेक आप जाँच सकते हैं। पहले पाठ के बाद पूछेंगे। | {language} ডেকগুলো আপনি যাচাই করতে পারেন। প্রথম পাঠের পরে জিজ্ঞেস করব। |
| `backup` | I have a backup file | मेरे पास बैकअप फ़ाइल है | আমার কাছে ব্যাকআপ ফাইল আছে |
| `change` | Change | बदलें | বদলান |
| `swipe` | Swipe, or tap the arrow, to go on. | आगे बढ़ने के लिए स्वाइप करें या तीर पर टैप करें। | এগোতে সোয়াইপ করুন বা তীরে ট্যাপ করুন। |
| `hear` | Can you hear this? | क्या यह सुनाई देता है? | এটা শুনতে পাচ্ছেন? |
| `play` | Play | चलाएँ | চালান |
| `mic` | Fluenough needs the microphone to hear you say it. | आपको बोलते हुए सुनने के लिए Fluenough को माइक चाहिए। | আপনার বলা শুনতে Fluenough-এর মাইক্রোফোন লাগবে। |
| `invite` | Check the {language} decks? | {language} के डेक जाँचेंगे? | {language} ডেকগুলো যাচাই করবেন? |
| `secs` | One question takes a few seconds. | एक सवाल में कुछ ही सेकंड लगते हैं। | একটা প্রশ্নে কয়েক সেকেন্ডই লাগে। |
| `one` | Answer one question | एक सवाल का जवाब दें | একটা প্রশ্নের উত্তর দিন |
| `turn` | Check decks? | डेक जाँचेंगे? | ডেক যাচাই করবেন? |
| `forCheck` | {language} decks, {size}, for checking only. You will not be learning it. | {language} के डेक, {size}, सिर्फ़ जाँचने के लिए। आप इसे सीखेंगे नहीं। | {language} ডেক, {size}, শুধু যাচাইয়ের জন্য। আপনি এটা শিখবেন না। |
| `saved` | Saved on this phone. Send your answers when you like, from your own mail. | इसी फ़ोन पर सेव हो गया। जब चाहें, अपने मेल से जवाब भेजें। | এই ফোনে সেভ হয়েছে। যখন খুশি নিজের মেল থেকে উত্তর পাঠান। |
| `more` | Another question | एक और सवाल | আর একটা প্রশ্ন |
| `hide` | Hide | हटाएँ | সরান |
| `check` | Check decks | डेक जाँचें | ডেক যাচাই |
| `todayN` | {language}: {n} questions today | {language}: आज {n} सवाल | {language}: আজ {n}টা প্রশ্ন |
| `none` | No courses you can check yet | अभी ऐसा कोई कोर्स नहीं जिसे आप जाँच सकें | এখনও যাচাই করার মতো কোনও কোর্স নেই |
| `noneWhy` | You can check a course when you know both its languages and read both scripts. | कोई कोर्स तभी जाँच सकते हैं जब उसकी दोनों भाषाएँ आती हों और दोनों लिपियाँ पढ़ लेते हों। | একটা কোর্সের দুটো ভাষাই জানলে আর দুটো লিপিই পড়তে পারলে সেটা যাচাই করা যায়। |
| `brings` | What brings you here? | आप क्या करना चाहते हैं? | আপনি কী করতে চান? |
| `learnD` | Learn a language | भाषा सीखना | ভাষা শেখা |
| `learnS` | Short lessons, a few minutes a day | छोटे पाठ, रोज़ कुछ मिनट | ছোট পাঠ, রোজ কয়েক মিনিট |
| `checkD` | Check a language I know | आती हुई भाषा के डेक जाँचना | জানা ভাষার ডেক যাচাই |
| `checkS` | Say what is right and wrong in its decks | बताएँ कि उसके डेक में क्या सही है, क्या गलत | তার ডেকে কোনটা ঠিক আর কোনটা ভুল, বলে দিন |
| `both` | Both | दोनों | দুটোই |
| `which` | Which course will you check? | कौन-सा कोर्स जाँचेंगे? | কোন কোর্স যাচাই করবেন? |
| `instead` | Learn instead | इसके बदले सीखें | বদলে শিখুন |
| `finish` | Finish setting up | सेटअप पूरा करें | সেটআপ শেষ করুন |
| `from` | from {language} | {language} से | {language} থেকে |
| `noCheck` | No one has checked it yet | अभी किसी ने नहीं जाँचा | এখনও কেউ যাচাই করেননি |
| `sayToo` | Say the words too? | शब्द बोलकर भी देखें? | শব্দগুলো বলেও দেখবেন? |
| `remindMe` | Remind me | मुझे याद दिलाएँ | মনে করিয়ে দিন |

## Questions for the owner

D1 to D5 of the plan:

1. May the approved five-step setup be shortened (A)? Recommended: yes.
2. May someone finish setup to check only? Recommended: not in the first build.
3. May "How reviewing works" wait until the first full card check? Recommended: yes.
4. May Today carry the "Check decks" band? Recommended: yes, dismissible.
5. May "Review decks" be renamed "Check decks", against the 2026-10-09 note that the switch is called "Review decks" everywhere? Recommended: yes. The mockup is drawn with "Check decks".
