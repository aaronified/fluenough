# Bengali style sheet for the Fluenough interface

For whoever writes `app_bn.arb`. Its companion is `terms.md`, which says what each English term means in this app. The glossary below is binding: one term, one word, everywhere. When you doubt a line, render it by this sheet and list the key in your report; do not fork a term.

Sources of taste: Tippani's `Bengali-style.md`, ADR-0734 (the owner's own rulings, which win), and the lines of `bn.txt`. Tippani's product words are used only where the thing is the same here.

## 1. Register

Write what a Bengali speaker would say about this app to a friend, in the written Bengali of today. The app should read as if it had been written in Bengali first.

- **চলিত only.** করুন, হয়েছে, এখন. No সাধু, and above all no office Bengali: no অনুগ্রহ করে, প্রদত্ত, উক্ত, নিম্নলিখিত, সংরক্ষণ করা হচ্ছে, সম্পন্ন হয়েছে, নির্বাচন করুন, প্রদর্শন করুন, ব্যবহারকারী. If a line could hang on a municipal noticeboard, rewrite it.
- **আপনি, with the pronoun dropped.** Keep the verb (করুন, দেখেননি) and delete আপনি and আপনার, unless yours is being contrasted with someone else's (আপনার উত্তর beside ঠিক উত্তর). Never তুমি.
- **The app speaks to the reader.** English buttons often speak in the reader's voice: Find my level, Adjust to me, Add to my decks. Bengali turns these round: লেভেল জেনে নিন, নিজের মতো করে নিন, ডেকে যোগ করুন.
- **First person only for the reader's own answer**: বুঝেছি, পেরেছি, ভুলেছি, জানি, শিখব, জানি না, হ্যাঁ, শুনেছি. The maker says আমি only on the Support page.
- **অপেক্ষা is for living things.** A card, a deck, an update does not wait. Say বাকি (still to do), পড়ে আছে, or এখনও হয়নি. A person may wait: একটু অপেক্ষা করুন.
- **No please, no apology, no praise.** The owner's guideline for this app is direct sentences with nothing superfluous. An error says what happened, then what to do.

## 2. Orthography

Kolkata standard. Tippani's file still holds some older spellings (কোনো beside কোনও); follow this list, not a stray line.

| Write | Not |
|---|---|
| কোনও, এখনও, কখনও, আরও | কোনো, এখনো, কখনো, আরো |
| যে কোনও (spaced) | যেকোনো |
| একটা, এটা, সেটা, প্রতিটা, দুটো, তিনটে, কটা | একটি, এটি, সেটি, প্রতিটি, দুটি, ক'টা |
| বইগুলো (-গুলো) | -গুলি, -সমূহ |
| হয়নি, পারা যায়নি | হয় নি, হয়নাই |
| হল, গেল (verb, no ো) | হলো, গেলো |
| ভালো, মতো | ভাল, মত |
| হিসেব, ইচ্ছে, নিচে, ভিতরে, পুরনো | হিসাব, ইচ্ছা, নীচে, ভেতরে, পুরানো |
| রং, রঙের | রঙ |
| লিংক, সেটিংস, স্ক্রিন, আপডেট, ইনস্টল | লিঙ্ক, সেটিঙস, স্ক্রীন, ইন্সটল |

- Everyday "and" is **আর**; এবং only in a formal list. "Or" is বা.
- Classifier **টা** for things, **জন** for people. It joins the number: `{count}টা কার্ড`, `{count} জন`. No classifier before units of time: `{count} দিন`, `{count} মিনিট`, `{count} বার`.
- No plural marker after a number: 12টা কার্ড, never 12টা কার্ডগুলো.
- Type য়, ড়, ঢ় the same way throughout. The project may normalise text; do not mix composed and decomposed forms in one file.

## 3. Sentences

1. The verb goes last. Restructure; do not reorder the English.
2. Drop the subject. এটি or এটা at the head of a line is nearly always a translated It or This.
3. Break an English sentence with a trailing clause into two short ones. Put the condition first: "Switch it on to X" becomes X করতে চালু করুন.
4. Prefer one verb to noun + করা: বদলায়, not পরিবর্তন করে; সরান, not অপসারণ করুন.
5. Failure is গেল না / পারছে না: ডাউনলোড করা গেল না, খোলা গেল না. Not ব্যর্থ হয়েছে, not a passive with সম্ভব হয়নি.
6. In progress is হচ্ছে…: ডাউনলোড হচ্ছে…, দেখা হচ্ছে…. Finished is হয়েছে: সেভ হয়েছে, কপি হয়েছে.
7. Questions before a destructive act name it: {language} সরাবেন? Then the button repeats the verb: সরান.
8. A relative clause takes যে … সে at the front: যে শব্দগুলো জানেন, সেগুলো…

### Holes

A placeholder may hold a Latin string. Language names come from `assets/languages.yaml`, which today has only the English name and the language's own name, so `{language}` will most likely show as Hindustani inside a Bengali sentence. Never fix a case ending to a hole.

- Write `{language} ভাষায়`, `{language} ভাষার`, `{script} লিপি`, `{deck} ডেকে`. When the noun would be absurd, recast the sentence so the hole is bare: `{name} সরাবেন?`
- Only numbers and percentages may take a joined ending: `{count}টা`, `{total}-এর মধ্যে {done}`.
- `{first}, {rest}` and other joining strings keep their shape; the two-item join is `{first} আর {second}`.
- Fragments that drop into other strings (`languagesToastPhrase…`, `scriptName`, select branches) are bare nouns with no ending and no লিপি inside `scriptName`, because the frame already says it.

## 4. Loanwords

**The test: would a Bengali speaker say the Bengali word for this in conversation, away from a screen? If yes, use it. If not, use the loan, in Bengali script.** An unknown coinage is the worse failure.

- **Loan, in Bengali script:** ডেক, কার্ড, কোর্স, ইউনিট, সেশন, লেভেল, টপিক, ট্যাগ, নোট, সেট, ব্যাজ, প্রোফাইল, সেটিংস, থিম, ফন্ট, মাইক্রোফোন, রেকর্ডিং, ডাউনলোড, ইনস্টল, আপডেট, ভার্সন, ব্যাকআপ, ফাইল, লিংক, ইমপোর্ট, এক্সপোর্ট, সেভ, কপি, পেস্ট, শেয়ার, ব্রাউজার, সার্ভার, ইন্টারনেট, অনলাইন, অফলাইন, রিমাইন্ডার, নোটিফিকেশন, লাইসেন্স, ট্যাপ, সোয়াইপ, টেস্ট, ফোন, অ্যাপ.
- **Bengali, never the loan:** শব্দ, বাক্য, মানে, নিয়ম, ব্যাকরণ, লিপি, অক্ষর, উচ্চারণ, উদাহরণ, পাঠ, পাঠক্রম, অনুশীলন, ঝালাই, দখল, খোঁজ, মুছুন, সরান, বাছুন, ছবি, সূত্র, অভিধান, সংস্কৃতি.
- **Stays in Latin script:** Fluenough, IPA, PIN, A1, A2, B1, AI, id, KB, MB, GitHub, Google Drive, Dropbox, Android, Wiktionary, Tatoeba, HeliBoard, F-Droid, UPI, licence names (CC BY-SA 4.0, GPL-3.0), file extensions (.yaml, .csv, .fnzip), `replaces` and `ref`, search tokens (`kind:`, `status:`, `theme:`, `creator:tagore`, `year:1950`), reviewer codes and any address. Case endings on these take a hyphen: GitHub-এ, B1-এর.
- A setting of the phone is named as Android shows it in Bengali: অ্যাপ, অনুমতি, টেক্সট-টু-স্পিচ. If you are not sure of the name, describe the place, do not invent one.
- An everyday school word beats a loan for grammar: বিশেষ্য, ক্রিয়া, অতীত কাল, কর্মবাচ্য. The reader met these in class.

## 5. Digits and formatting

- **Western digits, 0-9**, in every literal: 7 দিন, 18+, 10 MB, A1. This is Tippani's rule.
- This needs a change in the code, not in the ARB. Plain `int` placeholders print Western digits, but whatever goes through `NumberFormat` or `DateFormat` with the locale `bn` (percentages, `decimalPattern` counts, dates, clock times from `MaterialLocalizations`) should print ০-৯ by default. Without the change one screen would show both. Hindi, Gujarati, Tamil and Telugu default to Western digits and are not affected.
- Percent is `{percent}%`, no space. Ranges use থেকে in prose (5 থেকে 20 মিনিট).
- Short units: মিনিট for min, সপ্তাহ for wk where it fits. `{rate}×` and `{count}×` stay as symbols.
- BCE is খ্রি.পূ. and circa is আনু., both before the year.

## 6. Punctuation

- দাঁড়ি (।) ends every prose sentence that has a full stop in English. A line that has none in English gets none: labels, chips, hints, fields, headings, toasts written as fragments.
- `?` and `!` as in English, with no space before them. Quotes are curly: “ ”. The ellipsis is one character: …
- Keep `·`, `›`, `→`, `+`, `•` and line breaks exactly where the English has them.
- No em dash. Use a comma, a colon, or a new sentence.
- Names of screens and buttons inside a sentence take “ ” and, where it helps, পাতা: “আজ” পাতায়. The words inside must be exactly the words of that button's own key. When a sentence quotes a path of menus, look each name up.

## 7. Plurals

- CLDR gives Bengali two categories: `one` covers **0 and 1**, `other` the rest.
- **Never write a literal 1, or the word একটা, inside `one{}` or `=1{}`.** As far as I know, Flutter's generator turns `=1` into the same slot as `one`, so with no `=0` branch a count of 0 falls into it and reads "1টা কার্ড" for nothing. (Flutter is not installed here, so this is from knowledge of `gen_l10n` and `intl`, not from a run.) 139 of the 174 plural messages have no `=0` branch. Always write `{count}` in the branch.
- Hindi and Gujarati behave the same way as Bengali. Tamil and Telugu do not: there `one` is 1 only. Writing `{count}` is safe in all five.
- Keep the branches the English has, including an empty `=0{}`. The Bengali of `=1` and `other` is usually identical: write it twice.
- Do not add an `=0` branch the English lacks.
- Keep the `select` codes (`recognition`, `learn`, `other`) in English; translate only inside the braces. Every branch must fit the same frame.

## 8. Length at 1.4x text

The app draws text at up to 1.4 times its size on a phone, and Bengali letters are taller and joined. Good Bengali is usually shorter than the English in visible letters; a line that runs long is usually a calque. Count visible syllables (clusters), not code points.

| Slot | Aim |
|---|---|
| Bottom tabs (`nav…`) | one word, 5 clusters at most |
| Rating buttons, skill pills, chips, badges | one word, 5 clusters at most |
| Icon hints (`hint…`, `…Hint` tooltips) | one word, two at most (the owner's rule) |
| Buttons | one or two words; করুন counts with its noun |
| Tile titles, row titles | 3 words |
| Subtitles | one line, about 32 clusters |
| Sentences | no longer than the English in clusters |

To cut: drop আপনার, একটা, এই; replace noun + করুন with a verb; drop করুন where the noun is a button by itself (সেভ, বাতিল, কপি, আপডেট, ডাউনলোড). Screen-reader strings (labels, semantics) are not bound by these lengths and should be full phrases.

Verb or noun on a button: use the bare word when people say it alone (সেভ, বাতিল, কপি, শেয়ার, ডাউনলোড, আপডেট), and -উন where they do not (মুছুন, সরান, দেখুন, শুনুন, বাছুন, খুলুন). Row titles in Settings are noun phrases.

Common buttons: Back ফিরে যান, Cancel বাতিল, Close বন্ধ করুন, Continue এগিয়ে যান, Next পরের, Done হয়ে গেছে, Got it বুঝেছি, Keep থাক, Not now এখন নয়, Later পরে, Undo আনডু, Try again আবার চেষ্টা করুন, Save সেভ, Start শুরু করুন, Skip বাদ দিন, Add যোগ করুন, Edit এডিট, Change বদলান, Choose বাছুন, Clear মুছুন, Open খুলুন, Show দেখান, Hide লুকান, Show fewer কম দেখান, More আরও, Less কম, Yes হ্যাঁ, No না, Default সাধারণ.

## 9. Words English shares and Bengali must split

| English | Senses here | Bengali |
|---|---|---|
| review | meeting a due card again / a logged answer / checking a deck | ঝালাই / উত্তর / যাচাই |
| check | submit an answer / look over a card / look for updates / a short level test | মিলিয়ে দেখুন / দেখে দিন / আছে কি না দেখুন / ছোট টেস্ট |
| reading | the word in Latin letters / the skill / a passage | রোমান বানান / পড়া / অনুচ্ছেদ |
| sound | a speech sound / the phone's audio | ধ্বনি / আওয়াজ |
| theme | a deck's subject / colours | বিষয় / থিম |
| Reset | a leech to new / settings to defaults | গোড়া থেকে শুরু / আগের মতো করুন |
| remove, delete, clear | off the phone / destroyed / empty a field or log | সরান / মুছুন / মুছুন |
| Start | begin a session / a badge name | শুরু করুন / শুরু |
| known | the count of learnt words / I know this language | জানা / জানি |
| version, revision | the app / a package | ভার্সন / সংস্করণ |
| Script | a writing system, everywhere | লিপি |

One Bengali word also serves two English ones on purpose: বাকি for due, waiting and left; রোমান বানান for reading and transliteration; আপত্তিকর for offensive and rude; ছবি for picture and image. Where due and left meet on one screen, write ঝালাই বাকি in full.

## 10. Sound names for the IPA keyboard

About 180 keys (`ipaSymbol…`) are spoken by a screen reader or shown on a long press. Compose them from one fixed set, in the English order of features, so they stay regular.

- Vowels: close সংবৃত, near-close প্রায়-সংবৃত, close-mid উচ্চ-মধ্য, mid মধ্য, open-mid নিম্ন-মধ্য, near-open প্রায়-বিবৃত, open বিবৃত; front সম্মুখ, central কেন্দ্রীয়, back পশ্চাৎ; rounded গোলাকৃত, unrounded অগোলাকৃত; vowel স্বরধ্বনি.
- Voice and breath: voiced ঘোষ, voiceless অঘোষ, aspirated মহাপ্রাণ, creaky ঘর্ঘর, nasalised অনুনাসিক.
- Place: bilabial ওষ্ঠ্য, labiodental দন্তৌষ্ঠ্য, dental দন্ত্য, alveolar দন্তমূলীয়, postalveolar পশ্চাৎ-দন্তমূলীয়, retroflex মূর্ধন্য, palatal তালব্য, velar কণ্ঠ্য, uvular অলিজিহ্ব্য, pharyngeal গলবিলীয়, glottal কণ্ঠনালীয়.
- Manner: plosive স্পৃষ্ট, nasal নাসিক্য, trill কম্পিত, tap or flap তাড়িত, fricative উষ্ম, lateral পার্শ্বিক, approximant নৈকট্যধ্বনি, click ক্লিক, implosive অন্তঃস্ফোটী, ejective বহিঃস্ফোটী.
- Tone সুর, stress ঝোঁক, long দীর্ঘ, syllable অক্ষর-দল (not অক্ষর alone, which is a letter here).
- So ɖ is ঘোষ মূর্ধন্য স্পৃষ্ট, i is সংবৃত সম্মুখ অগোলাকৃত স্বরধ্বনি. These are the one place where technical words are right: the exact name is the point. They are for a linguist to look over.

Grammar names on badges and tables: past tense অতীত কাল, future tense ভবিষ্যৎ কাল, passive কর্মবাচ্য, causative প্রযোজক ক্রিয়া, compound verbs যৌগিক ক্রিয়া, commands অনুজ্ঞা, reported speech পরোক্ষ উক্তি, conditional যদি দিয়ে বাক্য, relative clause যে-সে দিয়ে বাক্য, concessive clause তবুও দিয়ে বাক্য, oblique তির্যক রূপ, plural বহুবচন, postposition অনুসর্গ.

## 11. Glossary

Every term of `terms.md`, in the same order. A slash separates forms or senses given in the same order as the English.

### The course and its parts

| English | Bengali | Why, and what is rejected |
|---|---|---|
| course | **কোর্স** |  |
| path | **পাঠক্রম** | Not পথ, which reads as a road or a parable. পাঠক্রম is the school word for exactly this |
| unit | **ইউনিট** | Not একক (a unit of measure), not অধ্যায় (a book's chapter) |
| deck | **ডেক** | Not তাস, not কার্ডের গোছা |
| card | **কার্ড** |  |
| lesson | **পাঠ** | Not লেসন, not ক্লাস |
| session | **সেশন** | Not অধিবেশন (a parliament's sitting) |
| theme (of a deck) | **বিষয়** | থিম is kept for colours |
| topic | **টপিক** | বিষয় is taken by theme. টপিক is what students say |
| section / kind of deck | **ধরন** |  |
| milestone (nothing is named so on screen) | **মাইলফলক** | Earned is অর্জন করেছেন; the badge line says {date}-এ পাওয়া |
| beyond the course | **কোর্সের বাইরে** |  |
| coming / upcoming | **আসছে** | Not আসন্ন (danger or an exam is আসন্ন) |
| feature incoming | **শিগগিরই আসছে** |  |
| situation | **পরিস্থিতি** | In a sentence prefer কোথায় কী বলবেন |
| sheet (of a situation) | **পাতা** | Not শিট |
| phrasebook | **চলতি কথা** | Not বাক্যাংশের বই |

### What a card holds

| English | Bengali | Why, and what is rejected |
|---|---|---|
| word | **শব্দ** |  |
| phrase | **কথা** | বাক্যাংশ only as a part of speech (wordsPosPhrase), where it is the grammar term |
| sentence | **বাক্য** |  |
| meaning | **মানে** | Not অর্থ (also money, and bookish) |
| meaning, other / sense | **অন্য মানে** |  |
| reading (of a word) | **রোমান বানান** | Not পাঠ (that is lesson), not উচ্চারণ (that is the IPA line) |
| transliteration | **রোমান বানান** | One word for both; not লিপ্যন্তর |
| Latin letters | **রোমান হরফ** | Not লাতিন অক্ষর |
| pronunciation | **উচ্চারণ** |  |
| IPA | **IPA** | Latin, always |
| sound (of speech) | **ধ্বনি** |  |
| sound (audio) | **আওয়াজ** | শব্দ would read as word |
| minimal pair / phonemic contrast | **কাছাকাছি ধ্বনি** | Not ন্যূনতম জোড় (a decoding exercise) |
| note | **নোট** | Not টীকা |
| example | **উদাহরণ** |  |
| tag | **ট্যাগ** |  |
| base word | **মূল শব্দ** | Not ভিত্তি শব্দ |
| form (of a word) | **রূপ** |  |
| rule | **নিয়ম** |  |
| table (of forms), cell | **ছক, ঘর** | Not টেবিল (furniture first), not সারণি |
| picture | **ছবি** | Image and picture are one word |
| recording | **রেকর্ডিং** |  |
| fact | **জানার কথা** | Not তথ্য on Today (data); তথ্য is fine for details of a deck |
| set | **সেট** |  |
| register | **বলার ভঙ্গি** | Not রেজিস্টার (a ledger) |
| gender (grammar) | **লিঙ্গ** | পুংলিঙ্গ, স্ত্রীলিঙ্গ, ক্লীবলিঙ্গ: school grammar |

### Scripts

| English | Bengali | Why, and what is rejected |
|---|---|---|
| script | **লিপি** | স্ক্রিপ্ট is code or a film's |
| letter | **অক্ষর** |  |
| joined letters / conjunct | **যুক্তাক্ষর** |  |
| font | **ফন্ট** |  |

### Skills and activities

| English | Bengali | Why, and what is rejected |
|---|---|---|
| skill | **দক্ষতা** |  |
| Read (skill) | **পড়া** |  |
| Write (skill) | **লেখা** |  |
| Hear (skill) | **শোনা** |  |
| Say / Speak (skill) | **বলা** |  |
| Grammar (skill) | **ব্যাকরণ** |  |
| Recognition | **চেনা** | Not স্বীকৃতি (recognition as honour) |
| seen / heard / spoken / written words | **দেখা / শোনা / বলা / লেখা শব্দ** |  |
| reading (skill), passage | **অনুচ্ছেদ পড়া; অনুচ্ছেদ** | Passage is the school word অনুচ্ছেদ |
| activity | **কী কী করাবে** | As a heading: অনুশীলনের ধরন. Not কার্যকলাপ (suspicious conduct) |

### Practice, review and memory

| English | Bengali | Why, and what is rejected |
|---|---|---|
| drill | **অনুশীলন** | Not ড্রিল (a parade or a tool) |
| practise, practice | **অনুশীলন, অনুশীলন করুন** | Not প্র্যাকটিস, which the owner retired in Tippani |
| question | **প্রশ্ন** |  |
| review (the learner's) | **ঝালাই; ঝালিয়ে নিন** | Tippani uses অনুশীলন for review and ঝালাই for practice. Here review is refreshing something already learnt, which is what ঝালাই means, and practice is general. Not রিভিশন, পুনরালোচনা, পর্যালোচনা |
| revise | **ঝালিয়ে নিন** | Same word as review |
| review (a line of the log) | **উত্তর** | Count answers, not ঝালাই |
| review log | **উত্তরের খাতা** | A record the learner builds is a খাতা; a machine's is a লগ |
| due | **বাকি** | Not দেয়, not প্রাপ্য, never অপেক্ষায় |
| pending | **সামনে** |  |
| waiting | **বাকি / এখনও হয়নি** | Objects do not অপেক্ষা (ADR-0734) |
| schedule, comes back | **ফেরে, ফিরবে** | Say the act; the noun, if needed, is দিনপঞ্জি |
| pace | **ছন্দ** |  |
| adjust to me | **নিজের মতো করে নিন** | The app speaks to the reader, so নিজের, never আমার |
| remember / forget | **মনে থাকা / ভোলা** |  |
| known | **জানা** |  |
| learnt / learned | **শেখা হয়েছে** | On a chip: শেখা |
| learning (state) | **শেখা চলছে** |  |
| new | **নতুন** |  |
| taught | **শেখানো হয়েছে** |  |
| open / not open (a sentence) | **খুলেছে / এখনও খোলেনি** |  |
| leech | **বারবার ভুল** | Never জোঁক |
| set aside / bring back | **সরিয়ে রাখুন / ফিরিয়ে আনুন** |  |
| reset (a card) | **গোড়া থেকে শুরু** |  |
| miss | **ভুল হওয়া** | Not মিস |
| Again / Hard / Okay / Easy | **ভুলেছি / কষ্টে / পেরেছি / সহজে** | First person: it is the learner's own answer. Not ভালো, উত্তম |
| right / not quite / almost | **ঠিক / ঠিক হল না / প্রায় ঠিক** | Not সঠিক, not ভুল as a banner |
| check (a typed answer) | **মিলিয়ে দেখুন** |  |
| streak | **টানা … দিন** | Not স্ট্রিক, not ধারা |
| daily minutes / quota | **দিনে কত মিনিট** | Quota met: লক্ষ্য পূরণ. Not কোটা (reservation) |
| catching up / keep going | **জমে থাকা ঝালাই / আরও চলুক** |  |
| summary | **সারাংশ** |  |

### Level and progress

| English | Bengali | Why, and what is rejected |
|---|---|---|
| level | **লেভেল** | Not স্তর; that reads as a layer |
| A1, A2, B1 | **A1, A2, B1** | Latin, always |
| find my level / placement | **লেভেল জেনে নিন; লেভেল টেস্ট** | Not স্থান নির্ধারণ, not পরীক্ষা (an exam) |
| placed (words, level) | **আগে থেকে জানা** | Not স্থাপিত |
| Beginner / Amateur / Fluent / Expert, Advanced | **একেবারে নতুন / অল্পস্বল্প / সাবলীল / ওস্তাদ, ভালোই পারি** | Amateur is not অপেশাদার |
| progress | **অগ্রগতি** | In a sentence often better as যতটা শিখেছেন. Not প্রোগ্রেস |
| mastery | **দখল** | ভাষায় দখল is the idiom |
| badge, achievement | **ব্যাজ, অর্জন** | Page title: অর্জন |
| Start / Master (badges) | **শুরু / দখল** |  |
| locked / unlocked | **এখনও খোলেনি / খুলল** |  |
| hours spent / left | **কত ঘণ্টা হল / আর কত ঘণ্টা** |  |

### Languages and people

| English | Bengali | Why, and what is rejected |
|---|---|---|
| language you know / learn | **জানা ভাষা / যে ভাষা শিখছেন** |  |
| Know / Learn / Leave | **জানি / শিখব / বাদ** | First person: the learner's own choice |
| taught from | **কোন ভাষায় শেখানো** | Not থেকে শেখানো, a calque |
| dialect | **উপভাষা** | Standard X: মান্য {language} |
| native speaker | **যাঁর মাতৃভাষা; মাতৃভাষী** | Not নেটিভ স্পিকার |
| profile | **প্রোফাইল** |  |
| culture, culture item | **সংস্কৃতি** | An item: name its kind, or একটা জিনিস |
| proverb | **প্রবাদ** |  |
| creator | **স্রষ্টা** |  |

### Voice

| English | Bengali | Why, and what is rejected |
|---|---|---|
| voice | **কণ্ঠ** |  |
| text-to-speech | **টেক্সট-টু-স্পিচ** |  |
| speech recogniser | **কথা বোঝার ব্যবস্থা** | Not বাক্ শনাক্তকারী |
| AI listener | **AI শ্রোতা** |  |
| microphone | **মাইক্রোফোন** |  |
| play | **শুনুন** | Name what the learner gets; not চালান |

### Reviewing decks (volunteers check decks)

| English | Bengali | Why, and what is rejected |
|---|---|---|
| review (of a deck), reviewing | **যাচাই, ডেক যাচাই** | Must never share a word with sense 1 |
| reviewer | **যাচাইকারী** |  |
| check (a card) | **দেখে দিন** |  |
| check for updates, short check | **আছে কি না দেখুন** |  |
| looks right | **ঠিক আছে** |  |
| suggest, suggestion | **প্রস্তাব দিন, প্রস্তাব** |  |
| proposal, proposed change | **প্রস্তাবিত বদল** |  |
| accept / reject | **মেনে নিন / নাকচ করুন** | Reject is not বাতিল (that is Cancel) |
| flag | **ভুল জানান** | Flagged: ভুল জানানো হয়েছে. Not পতাকা, not ফ্ল্যাগ |
| mark done / sign off | **যাচাই শেষ** |  |
| offensive word, rude word | **আপত্তিকর শব্দ** | One word for both; not অশ্লীল for all of them |
| sound-alike / look-alike | **শুনতে একরকম / দেখতে একরকম** |  |
| confusable | **গুলিয়ে যাওয়ার শব্দ** |  |
| unverified / verified | **যাচাই হয়নি / যাচাই হয়েছে** |  |
| report | **জানান** | Not রিপোর্ট করুন for a mistake; Report a problem: সমস্যা জানান |

### Dictionary

| English | Bengali | Why, and what is rejected |
|---|---|---|
| dictionary, entry | **অভিধান, শব্দ** |  |
| synonym / antonym | **সমার্থক / বিপরীত শব্দ** |  |
| etymology, origin | **শব্দের উৎস** | ব্যুৎপত্তি needs a gloss |
| part of speech | **পদ** | Use school grammar: বিশেষ্য, ক্রিয়া, বিশেষণ, সর্বনাম, অনুসর্গ |
| source, licence, credit | **সূত্র, লাইসেন্স, নাম** | Credit is নাম, never কৃতিত্ব (ADR-0734) |

### Files, app and phone

| English | Bengali | Why, and what is rejected |
|---|---|---|
| download / install / remove | **ডাউনলোড / ইনস্টল / সরান** |  |
| delete | **মুছুন** | Not ডিলিট |
| update | **আপডেট** | Not হালনাগাদ |
| version / revision | **ভার্সন / সংস্করণ** | Not রিভিশন, which means exam revision |
| backup / restore | **ব্যাকআপ / ফিরিয়ে আনুন** | Not পুনরুদ্ধার |
| import / export | **ইমপোর্ট / এক্সপোর্ট** | Not আমদানি / রপ্তানি |
| app log | **অ্যাপের লগ** |  |
| private language, package | **নিজস্ব ভাষা, প্যাকেজ** | Not ব্যক্তিগত |
| built-in | **অ্যাপের নিজের** | Not অন্তর্নির্মিত |
| retired id | **বাতিল id** |  |
| offline / online, connection | **অফলাইন / অনলাইন, ইন্টারনেট** |  |
| reminder, notification | **রিমাইন্ডার, নোটিফিকেশন** | Not অনুস্মারক. Tippani has one বিজ্ঞপ্তি; phones in Bengali say both |
| appearance: theme, contrast | **থিম, কনট্রাস্ট** | সিস্টেম যেমন / হালকা / গাঢ় |
| tap / long-press / swipe | **ট্যাপ করুন / চেপে ধরুন / সোয়াইপ করুন** | Not টিপুন, ছুঁয়ে দিন, টোকা দিন |
| switch on / off | **চালু / বন্ধ করুন** |  |

## 12. The standard: real strings

Imitate these. They follow the glossary above.

**1. `navProgress`**

- EN: Progress
- BN: অগ্রগতি
- Nav slot: one word

**2. `commonGotIt`**

- EN: Got it
- BN: বুঝেছি
- First person, the reader's own answer

**3. `commonCardCount`**

- EN: {count, plural, =0{No cards} =1{1 card} other{{count} cards}}
- BN: {count, plural, =0{কোনও কার্ড নেই} =1{{count}টা কার্ড} other{{count}টা কার্ড}}
- {count} in the =1 branch too

**4. `commonDueBadge`**

- EN: {count, plural, other{{count} due}}
- BN: {count, plural, other{{count}টা বাকি}}

**5. `commonDecksFailedBody`**

- EN: Something went wrong reading the decks that came with the app. Try again, and report it if it keeps happening.
- BN: অ্যাপের সঙ্গে আসা ডেকগুলো পড়তে গিয়ে কিছু একটা গোলমাল হয়েছে। আবার চেষ্টা করুন; বারবার হলে আমাদের জানান।

**6. `commonNotSavedBody`**

- EN: The app can’t save to its database right now, so your latest reviews are kept in memory only and are gone if it closes before saving works again.
- BN: অ্যাপ এখন ডেটাবেসে সেভ করতে পারছে না। তাই শেষ কয়েকটা উত্তর শুধু মেমরিতে আছে; আবার সেভ হওয়ার আগে অ্যাপ বন্ধ হলে সেগুলো মুছে যাবে।
- One long English sentence, two Bengali ones

**7. `todayStreak`**

- EN: {count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}
- BN: {count, plural, =0{এখনও টানা শুরু হয়নি} =1{টানা {count} দিন} other{টানা {count} দিন}}

**8. `todaySkillReviseBody`**

- EN: Revise {count, plural, =1{the 1 word} other{all {count} words}} you know in it? Every answer counts: a miss brings a word back sooner, a right one pushes it a little further out.
- BN: এতে জানা {count, plural, =1{{count}টা শব্দ} other{{count}টা শব্দ}} ঝালিয়ে নেবেন? প্রতিটা উত্তরই ধরা হবে: ভুল হলে শব্দটা তাড়াতাড়ি ফিরবে, ঠিক হলে একটু দেরিতে।
- আপনি dropped

**9. `todayDailyCatchingUpPlan`**

- EN: {reviews, plural, =1{1 review} other{{reviews} reviews}}, about {minutes} min. At {goal} min a day you will catch up in {days, plural, =1{1 day} other{{days} days}}.
- BN: ঝালাই বাকি {reviews, plural, =1{{reviews}টা} other{{reviews}টা}}, লাগবে মোটামুটি {minutes} মিনিট। দিনে {goal} মিনিট করলে {days, plural, =1{{days} দিনে} other{{days} দিনে}} সব মিটে যাবে।

**10. `minutesCards`**

- EN: About {cards} cards a day, at {seconds} seconds a card. Reviews come first; some new words always fit.
- BN: দিনে প্রায় {cards}টা কার্ড, কার্ডপিছু {seconds} সেকেন্ড ধরে। আগে ঝালাই, তবে কিছু নতুন শব্দও রোজ থাকবে।

**11. `pathHoursLeft`**

- EN: {hours, plural, =0{Nothing left to learn} =1{About 1 hour left} other{About {hours} hours left}}
- BN: {hours, plural, =0{শেখার আর কিছু বাকি নেই} =1{আর প্রায় {hours} ঘণ্টা} other{আর প্রায় {hours} ঘণ্টা}}

**12. `pathLevelA1`**

- EN: Introduce yourself, ask about people and places
- BN: নিজের পরিচয় দেওয়া, মানুষ আর জায়গার কথা জিজ্ঞেস করা
- A list of abilities, so verbal nouns, no দাঁড়ি

**13. `unitSentencesNote`**

- EN: A sentence opens when its words and rules are known. Reviews never wait.
- BN: শব্দ আর নিয়মগুলো জানা হয়ে গেলে বাক্যটা খোলে। ঝালাই কিন্তু এর জন্য আটকে থাকে না।

**14. `deckUnreviewed`**

- EN: No {language} speaker has checked this deck yet. If you speak {language}, please report any mistake you find.
- BN: {language} ভাষা জানেন এমন কেউ এখনও এই ডেক যাচাই করেননি। আপনি {language} জানলে, ভুল চোখে পড়লে জানান।
- ভাষা after the hole: no case ending on it

**15. `drillTypeLatin`**

- EN: Type it in Latin letters, e.g. {example}
- BN: রোমান হরফে লিখুন, যেমন {example}
- Field label: no দাঁড়ি

**16. `drillUnheardNoMatch`**

- EN: Didn’t catch that. Say it again.
- BN: বোঝা গেল না। আর একবার বলুন।

**17. `drillUnheardPermission`**

- EN: Fluenough can’t use the microphone. Allow it in your phone’s settings, under Apps, Fluenough, Permissions.
- BN: Fluenough মাইক্রোফোন ব্যবহার করতে পারছে না। ফোনের সেটিংসে গিয়ে অ্যাপ, Fluenough, অনুমতি: এখান থেকে চালু করুন।

**18. `feedbackTypo`**

- EN: Almost. Did you mean {answer}?
- BN: প্রায় ঠিক। {answer} লিখতে চেয়েছিলেন?

**19. `feedbackAccent`**

- EN: Right, but mind the accent
- BN: ঠিক, তবে অ্যাকসেন্টটা খেয়াল রাখবেন

**20. `rateInterval`**

- EN: {days, plural, =0{today} =1{1 day} other{{days} days}}
- BN: {days, plural, =0{আজ} =1{{days} দিন} other{{days} দিন}}
- Under a narrow button

**21. `summaryNextDue`**

- EN: {count, plural, =0{Nothing due tomorrow} =1{Next due: 1 card tomorrow} other{Next due: {count} cards tomorrow}}
- BN: {count, plural, =0{কাল কিছু বাকি নেই} =1{কাল ঝালাই: {count}টা কার্ড} other{কাল ঝালাই: {count}টা কার্ড}}

**22. `leechesIntro`**

- EN: {count, plural, =1{Cards missed once or more.} other{Cards missed {count} or more times.}} Drilling them harder rarely helps: read the note, then reset or set them aside.
- BN: {count, plural, =1{অন্তত {count} বার ভুল হওয়া কার্ড।} other{অন্তত {count} বার ভুল হওয়া কার্ড।}} বারবার একইভাবে করে গেলে বিশেষ লাভ হয় না: নোটটা পড়ুন, তারপর গোড়া থেকে শুরু করুন বা সরিয়ে রাখুন।

**23. `onboardingWelcomeBody`**

- EN: Learn the basics of a new language with drills that come back just before you’d forget them.
- BN: নতুন ভাষার গোড়ার জিনিসগুলো শিখুন। শব্দগুলো ঠিক ভুলতে বসার মুখেই আবার সামনে আসবে।

**24. `onboardingTourReviewsBody`**

- EN: Cards you know wait longer each time, cards you miss come back sooner, and Today shows what’s due.
- BN: জানা কার্ড ফেরে ক্রমশ দেরিতে, ভুল হওয়া কার্ড তাড়াতাড়ি। কী কী বাকি, “আজ” পাতায় দেখা যায়।
- A tab named inside a sentence takes “ ” and পাতা

**25. `nativeChoiceTitle`**

- EN: Learn {language} from
- BN: কোন ভাষায় {language} শিখবেন?
- Not থেকে

**26. `placedReviewSpotCheckBody`**

- EN: A few tested now and then. A miss brings more back.
- BN: মাঝে মাঝে কয়েকটা জিজ্ঞেস করা হবে। ভুল হলে আরও কিছু ফিরে আসবে।

**27. `settingsAdjustHelp`**

- EN: Fits your reviews to how well you remember each skill. Worked out on this phone from your answers. Nothing is sent anywhere.
- BN: কোন দক্ষতায় কতটা মনে থাকে, সেই মতো ঝালাইয়ের দিন ঠিক হয়। হিসেবটা এই ফোনেই হয়, আপনার উত্তর থেকে। কোথাও কিছু পাঠানো হয় না।

**28. `paceComesBack`**

- EN: A {mode, select, recognition{seen word} production{written word} listening{heard word} speaking{spoken word} grammarUnderstood{form's meaning} grammar{form} reading{passage question} readScript{letter you read} writeScript{letter you write} other{word}} you get right comes back in {days, plural, =1{1 day} other{{days} days}}, not {was}.
- BN: {mode, select, recognition{দেখা শব্দ} production{লেখা শব্দ} listening{শোনা শব্দ} speaking{বলা শব্দ} grammarUnderstood{রূপের মানে} grammar{রূপ} reading{অনুচ্ছেদের প্রশ্ন} readScript{পড়া অক্ষর} writeScript{লেখা অক্ষর} other{শব্দ}} ঠিক হলে ফেরে {days, plural, =1{{days} দিন} other{{days} দিন}} পরে, আগে ফিরত {was} দিন পরে।
- Select fragments are bare nouns

**29. `deckDownloadsRemoveBody`**

- EN: Its decks are deleted from this phone, and it leaves the languages you learn. Your progress is kept, and comes back if you download {language} again.
- BN: ডেকগুলো এই ফোন থেকে সরে যাবে, ভাষাটাও আপনার শেখার তালিকা থেকে বাদ যাবে। যতটা শিখেছেন তা থেকে যাবে; {language} আবার ডাউনলোড করলেই ফিরে পাবেন।

**30. `languagesToastSkill`**

- EN: {name}: {state, select, learn{you’re learning {skill}} know{you already know {skill}} other{not learning {skill} now}}
- BN: {name}: {state, select, learn{{skill} শিখছেন} know{{skill} জানেন} other{{skill} এখন শিখছেন না}}
- With languagesToastPhraseSpoken = বলা আর শোনা

**31. `settingsDataLogIntro`**

- EN: {count, plural, =0{Every answer you give will be listed here, newest first. Your progress is worked out from it.} =1{Every answer you gave, newest first: 1 in all. Your progress is worked out from it.} other{Every answer you gave, newest first: {count} in all. Your progress is worked out from it.}}
- BN: {count, plural, =0{যত উত্তর দেবেন, সব এখানে থাকবে, নতুনগুলো আগে। অগ্রগতির হিসেব এখান থেকেই হয়।} =1{এ পর্যন্ত দেওয়া {count}টা উত্তর, নতুনগুলো আগে। অগ্রগতির হিসেব এখান থেকেই হয়।} other{এ পর্যন্ত দেওয়া {count}টা উত্তর, নতুনগুলো আগে। অগ্রগতির হিসেব এখান থেকেই হয়।}}

**32. `reviewGuideRulesMeaning`**

- EN: The meaning never changes. You may say a card better: a more common word, another register, a correct spelling. You may not make it say something else: “Good morning” never becomes “goodbye”.
- BN: মানে কখনও বদলায় না। কথাটা আরও ভালো করে বলতে পারেন: বেশি চলতি শব্দ, বলার অন্য ভঙ্গি, ঠিক বানান। কিন্তু অন্য কথা বলতে পারেন না: “Good morning” কখনও “goodbye” হবে না।

**33. `reviewWaitingCardsLeft`**

- EN: {count, plural, =0{Every card checked: sign it off} =1{1 card left to check} other{{count} cards left to check}}
- BN: {count, plural, =0{সব কার্ড দেখা হয়েছে: এবার যাচাই শেষ করুন} =1{আর {count}টা কার্ড দেখা বাকি} other{আর {count}টা কার্ড দেখা বাকি}}

**34. `reviewThanksBy`**

- EN: {count, plural, =0{Checked by {code}} =1{Checked by {code} and 1 other} other{Checked by {code} and {count} others}}
- BN: {count, plural, =0{যাচাই করেছেন {code}} =1{যাচাই করেছেন {code} আর অন্য {count} জন} other{যাচাই করেছেন {code} আর অন্য {count} জন}}
- জন for people

**35. `reviewOffensiveWhyUnderstand`**

- EN: Fluenough teaches them so that learners understand abuse when they hear it, and never say a word without knowing what it means. Learners only ever recognise them: they are never asked to type or say one.
- BN: Fluenough এগুলো শেখায়, যাতে কেউ গালি দিলে শিক্ষার্থী বুঝতে পারেন, আর মানে না জেনে নিজে কখনও বলে না ফেলেন। এসব শব্দ শুধু চিনতে হয়: লিখতে বা বলতে কখনও বলা হয় না।

**36. `searchTaughtIn`**

- EN: In {deck} and {count, plural, one{1 more deck} other{{count} more decks}}
- BN: {deck} আর অন্য {count, plural, one{{count}টা ডেকে} other{{count}টা ডেকে}}
- The template's own literal 1 becomes {count}

**37. `achvHowDays`**

- EN: Review on {count} days in a row.
- BN: টানা {count} দিন ঝালিয়ে নিন।

**38. `privateRetiredBody`**

- EN: When an update drops a card, its id is retired: {now} now{earlier, plural, =0{} other{, {earlier} from earlier revisions}}. Your history on it stays. No later revision may give a retired id to a different card; the app refuses that file, so old progress never lands on the wrong card.
- BN: আপডেটে কোনও কার্ড বাদ পড়লে তার id বাতিল হয়: এখন {now}টা{earlier, plural, =0{} other{, আগের সংস্করণগুলো থেকে {earlier}টা}}। ওই কার্ডে আপনার আগের উত্তর থেকে যায়। পরের কোনও সংস্করণ বাতিল id অন্য কার্ডকে দিতে পারে না; দিলে অ্যাপ ফাইলটা নেয় না, তাই পুরনো অগ্রগতি কখনও ভুল কার্ডে গিয়ে পড়ে না।
- The empty =0 branch is kept

**39. `supportIntro`**

- EN: If you would like to, you can buy me a cup of tea. It is simply a show of support, and I am grateful for it.
- BN: ইচ্ছে হলে আমাকে এক কাপ চা খাওয়াতে পারেন। এটা নিছকই পাশে থাকা, আর তার জন্য আমি কৃতজ্ঞ।
- The maker speaks here, so আমি

**40. `speechOnlineAlertBody`**

- EN: Your phone can’t recognise {language} offline, so speaking questions are skipped. On the Voices page you can allow online recognition, which sends what you say to your phone’s speech service.
- BN: অফলাইনে ফোন {language} ভাষা শুনে বুঝতে পারে না, তাই বলার প্রশ্নগুলো বাদ যাচ্ছে। “কণ্ঠ” পাতা থেকে অনলাইনে বোঝার অনুমতি দিতে পারেন; তখন যা বলবেন, তা ফোনের স্পিচ সার্ভিসের কাছে যাবে।

## 13. Before handing in

1. Same keys as `app_en.arb`, `"@@locale": "bn"`, `appTitle` left as Fluenough, `localeOwnName` = বাংলা, `localeOwnIso639_3` = ben. `scriptName` for `bengali` is পূর্ব নাগরী, as `assets/languages.yaml` already writes it.
2. Same placeholders in every message, braces balanced, `select` codes untouched.
3. Search the file for ০-৯, কোনো, এখনো, একটি, এটি, গুলি, অপেক্ষা, অনুগ্রহ, দয়া করে, সংরক্ষণ, নির্বাচন, ব্যবহারকারী, রিভিশন, প্র্যাকটিস, a Latin full stop after a Bengali word, and a literal 1 inside `one{` or `=1{`. Each hit needs a reason or a fix.
4. Read ten random lines aloud. If one sounds like a form, rewrite it.
