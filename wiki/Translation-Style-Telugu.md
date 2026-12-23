# Telugu style sheet for the Fluenough interface

For whoever writes `app_te.arb`. `terms.md` says what each English term means in this app; the glossary below is binding: one term, one word, everywhere. When you doubt a line, render it by this sheet and list the key in your report. Do not fork a term.

**Confidence: medium.** Register, grammar and orthography are solid. The word choices were made without a native speaker; section 12 lists the ones to check first.

## 1. Register

Telugu is written one way and spoken another. **Chosen: శిష్ట వ్యావహారికం, modern standard Telugu**, as in newspapers and good apps today: clear written verb forms, everyday vocabulary, English words where people use them.

| Rejected | Example | Why |
|---|---|---|
| Literary Telugu (గ్రాంథికం) | చేయవలెను, కలదు, వ్రాయుము | Textbooks and old notices only |
| Office and translated Telugu | చేయబడింది, దయచేసి … చేయగలరు, యొక్క, ఎంచుకొనుము | Sounds like a machine or a circular |
| Dialect or chat Telugu | చేస్కోండి, ఏంటి, చెయ్, గిట్ల | Ties the app to one region, and tires over a long page |

Light contractions that newspapers use are welcome: చూడొచ్చు, చెప్పొచ్చు, మొదలవలేదు.

- **మీరు, with the pronoun dropped.** Requests end in -ండి: చేయండి, చూడండి, నొక్కండి. Never నువ్వు, never తమరు.
- **The app speaks to the reader.** Adjust to me is మీకు తగ్గట్టు మార్చండి, never నాకు.
- **First person only for the reader's own answer**: అర్థమైంది, వచ్చు, నేర్చుకుంటా, మర్చిపోయా, తెలియదు, అవును. These have no gender, unlike the third person. The maker says నేను only on the Support page.
- **వేచి ఉండటం is for people.** A card or deck is మిగిలింది, or ఇంకా కాలేదు.
- **వచ్చు and తెలుసు.** A language or a skill వచ్చు; a word or a fact తెలుసు. Keep them apart.
- No please (దయచేసి), no apology, no praise. An error says what happened, then what to do.

## 2. Orthography

| Write | Not |
|---|---|
| చేయండి, రాయండి | చెయ్యండి, వ్రాయండి |
| మళ్లీ, వాళ్లు, వెళ్లండి | మళ్ళీ, వాళ్ళు, వెళ్ళండి |
| నుంచి | నుండి |
| ఈరోజు, రోజూ | ఈ రోజు, ప్రతి దినము |
| మర్చిపోవడం, చూడటం, వినడం | మరచిపోవుట, చూచుట |
| యాప్, ఫోన్, కార్డు, కోర్సు | ఆప్, ఫోను, కార్డ్, కోర్స్ |
| ఇంగ్లీష్ | ఆంగ్లం |

- **Zero-width non-joiner (U+200C)** after a loan that ends in a virama, before its ending, and inside compound loans: యాప్‌లో, ఫోన్‌ను, డెక్‌లు, అప్‌డేట్, డౌన్‌లోడ్, ఆఫ్‌లైన్. Without it the letters fuse into a wrong conjunct. It is easy to lose in copying: check for it.
- Loans that already end in -ఉ take endings directly: కార్డులు, కార్డును, కోర్సులో.
- Things after a number of two or more take the plural: 5 కార్డులు, 5 పదాలు, 5 రోజులు, 5 నిమిషాలు. People: 5 మంది, one is ఒకరు.
- Everyday and is a comma, or lengthened vowels; మరియు only in a formal list, and better never. Or is లేదా.

## 3. Sentences

1. The verb goes last, the condition first: To X, switch it on becomes X కావాలంటే ఆన్ చేయండి.
2. Drop the subject. ఇది or అది at the head of a line is usually a translated This or It.
3. Split a trailing English clause into its own sentence, joined by అందుకే, అప్పుడు or కాబట్టి.
4. **No passive in -బడు.** Say who acts, or use an intransitive: సేవ్ అయింది, not సేవ్ చేయబడింది.
5. Failure is కాలేదు, చేయలేకపోయాం or రాలేదు: డౌన్‌లోడ్ కాలేదు. Not విఫలమైంది.
6. In progress: డౌన్‌లోడ్ అవుతోంది…. Finished: సేవ్ అయింది, కాపీ అయింది.
7. No యొక్క. The bare form is enough: మీ ఫోన్ వాయిస్.
8. Relative clauses go in front of the noun: మీరు నేర్చుకుంటున్న భాషలు. No ఏదైతే … అది.
9. A destructive question names the act and the button repeats the verb: {name}: తీసేయాలా? then తీసేయండి.

**Holes.** `{language}` will usually arrive as an English name in Latin letters. Never join an ending to a hole that holds words: write {language} భాషలో, {language} భాషను, {deck} డెక్‌లో, {script} లిపి. Numbers may take one: {total}లో {done}. The toast phrases (`languagesToastPhrase…`) are verbal nouns joined by a comma: మాట్లాడటం, వినడం; వినడం; చదవడం, రాయడం; చదవడం. They fit both … నేర్చుకుంటున్నారు and … వచ్చు.

## 4. Loanwords

**The test: would a Telugu speaker use the Telugu word in conversation? If yes, use it. If not, use the loan, in Telugu script.** Spoken Telugu takes English nouns freely, so the line falls further towards the loan than in Tamil.

- **Loan, in Telugu script:** డెక్, కార్డు, కోర్సు, యూనిట్, సిలబస్, సెషన్, రివిజన్, ప్రాక్టీస్, స్కిల్, లెవెల్, టెస్ట్, టాపిక్, ట్యాగ్, నోట్, సెట్, బ్యాడ్జ్, ప్రొఫైల్, సెట్టింగ్‌లు, థీమ్, ఫాంట్, మైక్రోఫోన్, సౌండ్, వాయిస్, రికార్డింగ్, డౌన్‌లోడ్, ఇన్‌స్టాల్, అప్‌డేట్, వెర్షన్, బ్యాకప్, రీస్టోర్, ఫైల్, లింక్, ఇంపోర్ట్, ఎక్స్‌పోర్ట్, సేవ్, కాపీ, షేర్, డిలీట్, బ్రౌజర్, ఇంటర్నెట్, రిమైండర్, నోటిఫికేషన్, లైసెన్స్, ప్యాకేజీ, డిక్షనరీ, పేరా, స్పెల్లింగ్, కరెక్ట్, యాప్, ఫోన్.
- **Telugu, never the loan:** పదం, వాక్యం, అర్థం, నియమం, వ్యాకరణం, లిపి, అక్షరం, ఉచ్చారణ, ఉదాహరణ, పాఠం, ప్రశ్న, జవాబు, వెతకండి, చిత్రం, పురోగతి, పట్టు, సంస్కృతి, సామెత.
- **Stays in Latin script:** Fluenough, IPA, PIN, A1, A2, B1, AI, id, KB, MB, UPI, product, site and licence names, file extensions, search tokens (`kind:`), reviewer codes, addresses. An ending takes a hyphen: GitHub-లో, id-ని.
- Names of phone settings follow Android in Telugu: యాప్‌లు, అనుమతులు.

## 5. Digits, dates, punctuation

- Western digits, 0-9, everywhere, never ౦-౯. As far as I know, `intl` prints Western digits for `te`, so no code change is needed (not run here).
- `{percent}%` with no space. A range is 5 నుంచి 20 నిమిషాలు. BCE is క్రీ.పూ. before the year, circa is సుమారు. For example is ఉదా.
- A plain full stop (.) ends a sentence. No stop where English has none: labels, chips, hints, headings.
- `?` and `!` with no space before. Curly quotes “ ”, one-character ellipsis …, no em dash. Keep `·`, `›`, `→`, `+`, `•` and line breaks where English has them.
- A screen named in a sentence: “ఈరోజు” పేజీలో. The words must be exactly those of that button's own key.

## 6. Plurals

- CLDR: `one` is **1 only**; 0 and the rest are `other`.
- So a literal 1, or ఒక, inside `one{}` or `=1{}` is not a bug in Telugu, as it is in Gujarati, Hindi and Bengali. **Still write `{count}`**, so that all five files read alike and one checker serves them. The exception is a person: ఒకరు, since 1 మంది is wrong.
- 0 falls into `other`, so `other` must read well with 0: 0 కార్డులు does.
- The case ending goes on the noun inside the branch: `{count} పదాన్ని` / `{count} పదాలను`, `{days} రోజులో` / `{days} రోజుల్లో`.
- Keep every branch English has, including an empty `=0{}`; add none. Leave `select` codes in English.

## 7. Length at 1.4x text

Telugu letters are round and wide, with conjuncts hanging below the line, so height matters as much as width: a control with a fixed line height clips them. Count clusters, not code points.

| Slot | Aim |
|---|---|
| Bottom tabs, rating buttons, chips, badges | one word, 5 clusters at most |
| Icon hints | one word, two at most |
| Buttons | one or two words |
| Row and tile titles | 3 words, about 15 clusters |
| Subtitles | one line, about 30 clusters |
| Sentences | about as long as the English |

To cut: drop మీ, ఈ, ఒక; drop చేయండి on a button people say as a bare word (సేవ్, రద్దు, షేర్, డౌన్‌లోడ్, అప్‌డేట్). Screen-reader strings are full phrases.

**Tabs:** Today ఈరోజు, Decks డెక్‌లు, Words పదాలు, Progress పురోగతి, Settings సెట్టింగ్‌లు.

**Buttons:** Back వెనక్కి, Cancel రద్దు, Close మూసేయండి, Continue కొనసాగించండి, Next ముందుకు, Done అయింది, Got it అర్థమైంది, Keep ఉంచండి, Not now ఇప్పుడు వద్దు, Later తర్వాత, Undo వెనక్కి తీసుకోండి, Try again మళ్లీ ప్రయత్నించండి, Save సేవ్, Start మొదలుపెట్టండి, Skip వదిలేయండి, Add చేర్చండి, Edit ఎడిట్, Change మార్చండి, Choose ఎంచుకోండి, Clear క్లియర్, Open తెరవండి, Show చూపించండి, Hide దాచండి, Show fewer తక్కువ చూపించండి, More మరిన్ని, Less తక్కువ, Send పంపండి, Yes అవును, No కాదు.

No is కాదు to Is it so?, లేదు to Is there? or Do you have?, and వద్దు to Do you want?. Look at the question before choosing.

## 8. Words English shares and Telugu must split

| English | Senses | Telugu |
|---|---|---|
| review | a due card / a logged answer / checking a deck | రివిజన్ / జవాబు / పరిశీలన |
| check | submit an answer / look over a card / look for updates / short test | చెక్ చేయండి / పరిశీలించండి / ఉన్నాయేమో చూడండి / చిన్న టెస్ట్ |
| reading | Latin letters / the skill / a passage | ఇంగ్లీష్ అక్షరాల్లో / చదవడం / పేరా |
| sound | speech / audio | ధ్వని / సౌండ్ |
| theme | subject / colours | అంశం / థీమ్ |
| know | a language or skill / a word | వచ్చు / తెలుసు |
| remove, delete | off the phone / destroyed | తీసేయండి / డిలీట్ చేయండి |
| version, revision | app / package | వెర్షన్ / సవరణ |

## 9. IPA symbol names

About 180 `ipaSymbol…` keys. Compose from one fixed set, in the English order. **Low confidence: a linguist should look these over.**

- Vowels: close సంవృత, near-close దాదాపు సంవృత, close-mid అర్ధసంవృత, mid మధ్య, open-mid అర్ధవివృత, near-open దాదాపు వివృత, open వివృత; front అగ్ర, central కేంద్ర, back పశ్చ; rounded గుండ్రని, unrounded గుండ్రం కాని; vowel అచ్చు.
- Voice: voiced నాద, voiceless శ్వాస, aspirated మహాప్రాణ, nasalised అనునాసిక.
- Place: bilabial ఓష్ఠ్య, labiodental దంత్యోష్ఠ్య, dental దంత్య, alveolar దంతమూలీయ, postalveolar పశ్చ-దంతమూలీయ, retroflex మూర్ధన్య, palatal తాలవ్య, velar కంఠ్య, uvular అలిజిహ్వీయ, pharyngeal గ్రసనీయ, glottal కంఠమూలీయ.
- Manner: plosive స్పర్శం, nasal నాసిక్యం, trill కంపితం, tap or flap తాడితం, fricative ఊష్మం, lateral పార్శ్వికం, approximant అంతస్థం, click క్లిక్, implosive అంతఃస్ఫోటం, ejective బహిఃస్ఫోటం. Tone స్వరస్థాయి, stress ఊనిక, long దీర్ఘం.

## 10. Glossary

Every term of `terms.md`, in the same order. A slash separates forms or senses in the order of the English.

### The course and its parts

| English | Telugu | Why, and what is rejected |
|---|---|---|
| course | **కోర్సు** |  |
| path | **సిలబస్** | Every student's word. Not మార్గం, not పాఠ్యప్రణాళిక |
| unit | **యూనిట్** | Not విభాగం |
| deck | **డెక్** | Plural డెక్‌లు |
| card | **కార్డు** | Plural కార్డులు. Keep the final ఉ |
| lesson | **పాఠం** | Not లెసన్ |
| session | **సెషన్** |  |
| theme (of a deck) | **అంశం** | థీమ్ is kept for colours |
| topic | **టాపిక్** | అంశం is taken by theme |
| section / kind of deck | **రకం** |  |
| milestone (nothing is named so on screen) | **మైలురాయి** | Earned: వచ్చింది |
| beyond the course | **కోర్సు తర్వాత** |  |
| coming / upcoming | **త్వరలో** | Not రాబోయే |
| feature incoming | **త్వరలో వస్తుంది** |  |
| situation | **సందర్భం** | Plural సందర్భాలు. Not పరిస్థితి (a predicament) |
| sheet (of a situation) | **పేజీ** |  |
| phrasebook | **రోజువారీ మాటలు** | Not పదబంధాల పుస్తకం |

### What a card holds

| English | Telugu | Why, and what is rejected |
|---|---|---|
| word | **పదం, పదాలు** | Not మాట alone, which is also speech |
| phrase | **వాడుక మాట** | Not పదబంధం, which only grammar books use; keep that for wordsPosPhrase |
| sentence | **వాక్యం, వాక్యాలు** |  |
| meaning | **అర్థం** |  |
| meaning, other / sense | **మరో అర్థం** |  |
| reading (of a word) | **ఇంగ్లీష్ అక్షరాల్లో** | Used as a label: in English letters. Not పఠనం, not లిప్యంతరీకరణ |
| transliteration | **ఇంగ్లీష్ అక్షరాల్లో** | Same as reading |
| Latin letters | **ఇంగ్లీష్ అక్షరాలు** | What people say. రోమన్ only as a script's name (scriptName latin) |
| pronunciation | **ఉచ్చారణ** |  |
| IPA | **IPA** |  |
| sound (of speech) | **ధ్వని** |  |
| sound (audio) | **సౌండ్** | Not శబ్దం (noise) |
| minimal pair / phonemic contrast | **దగ్గరి ధ్వనులు** | Not కనిష్ఠ జంటలు |
| note | **నోట్** | Not గమనిక (a notice) |
| example | **ఉదాహరణ** |  |
| tag | **ట్యాగ్** |  |
| base word | **మూల పదం** |  |
| form (of a word) | **రూపం** |  |
| rule | **నియమం** |  |
| table (of forms), cell | **పట్టిక, గడి** | Not టేబుల్ (furniture) |
| picture | **చిత్రం** | బొమ్మ is warmer but also a doll |
| recording | **రికార్డింగ్** |  |
| fact | **విశేషం** | Today's fact: ఈరోజు విశేషం. Not వాస్తవం |
| set | **సెట్** |  |
| register | **మాట తీరు** |  |
| gender (grammar) | **లింగం** | పుంలింగం, స్త్రీలింగం, నపుంసకలింగం |

### Scripts

| English | Telugu | Why, and what is rejected |
|---|---|---|
| script | **లిపి** | Not స్క్రిప్ట్ |
| letter | **అక్షరం, అక్షరాలు** |  |
| joined letters / conjunct | **ఒత్తక్షరం, ఒత్తక్షరాలు** | Not సంయుక్తాక్షరం |
| font | **ఫాంట్** |  |

### Skills and activities

| English | Telugu | Why, and what is rejected |
|---|---|---|
| skill | **స్కిల్** | నైపుణ్యం is right but heavy on a small tile |
| Read (skill) | **చదవడం** | Not పఠనం |
| Write (skill) | **రాయడం** | Not వ్రాయడం, not లేఖనం |
| Hear (skill) | **వినడం** | Not శ్రవణం |
| Say / Speak (skill) | **మాట్లాడటం** | Not భాషణం |
| Grammar (skill) | **వ్యాకరణం** |  |
| Recognition | **గుర్తుపట్టడం** | Not గుర్తింపు (recognition as honour) |
| seen / heard / spoken / written words | **చూసిన / విన్న / చెప్పిన / రాసిన పదాలు** |  |
| reading (skill), passage | **పేరా చదవడం; పేరా** |  |
| activity | **ప్రాక్టీస్ రకాలు** | Not కార్యకలాపం |

### Practice, review and memory

| English | Telugu | Why, and what is rejected |
|---|---|---|
| drill | **ప్రాక్టీస్** | Not డ్రిల్ |
| practise, practice | **ప్రాక్టీస్, ప్రాక్టీస్ చేయండి** | Not అభ్యాసం, సాధన |
| question | **ప్రశ్న** |  |
| review (the learner's) | **రివిజన్; రివిజన్ చేయండి** | What students say. Not సమీక్ష, not పునశ్చరణ |
| revise | **రివిజన్ చేయండి** | Same word as review |
| review (a line of the log) | **జవాబు** | Count answers, not రివిజన్ |
| review log | **జవాబుల రికార్డు** |  |
| due | **రివిజన్‌కు** | {count} రివిజన్‌కు. Not గడువు, not బాకీ (reads as a debt) |
| pending | **తర్వాతది** |  |
| waiting | **మిగిలినవి / ఇంకా కాలేదు** | Things do not వేచి ఉంటాయి |
| schedule, comes back | **మళ్లీ వస్తుంది** | Not షెడ్యూల్ |
| pace | **వేగం** |  |
| adjust to me | **మీకు తగ్గట్టు మార్చండి** | The app speaks to the reader, so never నాకు |
| remember / forget | **గుర్తుండటం / మర్చిపోవడం** |  |
| known | **తెలిసినవి; తెలిసిన** | Not తెలిసిన వారు; not ప్రసిద్ధ |
| learnt / learned | **నేర్చుకున్నవి** |  |
| learning (state) | **నేర్చుకుంటున్నవి** |  |
| new | **కొత్తవి; కొత్త** |  |
| taught | **నేర్పినవి** |  |
| open / not open (a sentence) | **తెరుచుకుంది / ఇంకా తెరుచుకోలేదు** |  |
| leech | **తరచూ తప్పేవి** | Never జలగ |
| set aside / bring back | **పక్కన పెట్టండి / తిరిగి తీసుకురండి** |  |
| reset (a card) | **మొదటి నుంచి మొదలుపెట్టండి** |  |
| miss | **తప్పడం** | తప్పిన కార్డులు. Not మిస్ అవడం |
| Again / Hard / Okay / Easy | **మర్చిపోయా / కష్టం / గుర్తుంది / తేలిక** | Not మళ్లీ, not మంచిది |
| right / not quite / almost | **కరెక్ట్ / కరెక్ట్ కాదు / దాదాపు కరెక్ట్** | సరైనది is right but stiff as a banner |
| check (a typed answer) | **చెక్ చేయండి** |  |
| streak | **వరుసగా … రోజులు** | Not స్ట్రీక్ |
| daily minutes / quota | **రోజుకు నిమిషాలు** | Quota met: టార్గెట్ పూర్తి. Not కోటా (reservation) |
| catching up / keep going | **పేరుకున్న రివిజన్ / ఇంకా చేద్దాం** |  |
| summary | **సారాంశం** |  |

### Level and progress

| English | Telugu | Why, and what is rejected |
|---|---|---|
| level | **లెవెల్** | Not స్థాయి |
| A1, A2, B1 | **A1, A2, B1** |  |
| find my level / placement | **మీ లెవెల్ తెలుసుకోండి; లెవెల్ టెస్ట్** | Not పరీక్ష |
| placed (words, level) | **ముందే తెలిసినవి** |  |
| Beginner / Amateur / Fluent / Expert, Advanced | **కొత్త / కొంచెం వచ్చు / ధారాళం / నిపుణులు, బాగా వచ్చు** | Not అనర్గళం, not ఔత్సాహికులు |
| progress | **పురోగతి** | ప్రోగ్రెస్ is what people say; పురోగతి is short, known and already in apps |
| mastery | **పట్టు** | భాషపై పట్టు is the idiom. Not ప్రావీణ్యం |
| badge, achievement | **బ్యాడ్జ్, విజయం** | Page title: విజయాలు |
| Start / Master (badges) | **ఆరంభం / పట్టు** |  |
| locked / unlocked | **ఇంకా రాలేదు / వచ్చింది** | Not లాక్ అయింది |
| hours spent / left | **గడిపిన గంటలు / మిగిలిన గంటలు** |  |

### Languages and people

| English | Telugu | Why, and what is rejected |
|---|---|---|
| language you know / learn | **వచ్చిన భాషలు / నేర్చుకుంటున్న భాషలు** |  |
| Know / Learn / Leave | **వచ్చు / నేర్చుకుంటా / వద్దు** | First person, the learner's own choice |
| taught from | **నేర్పే భాష** | Not … నుంచి నేర్పినది |
| dialect | **మాండలికం** | Not యాస (an accent) |
| native speaker | **మాతృభాషగా మాట్లాడేవారు** | Not స్థానిక వక్త |
| profile | **ప్రొఫైల్** |  |
| culture, culture item | **సంస్కృతి** | An item: name its kind |
| proverb | **సామెత** |  |
| creator | **రూపకర్త** | Never సృష్టికర్త, which is God |

### Voice

| English | Telugu | Why, and what is rejected |
|---|---|---|
| voice | **వాయిస్** | Not స్వరం (a vowel, a tune) |
| text-to-speech | **టెక్స్ట్-టు-స్పీచ్** | Android may show వచనం నుండి ప్రసంగం: check on a phone |
| speech recogniser | **మాటను గుర్తించే సదుపాయం** | Not వాక్ గుర్తింపుదారు |
| AI listener | **AI శ్రోత** |  |
| microphone | **మైక్రోఫోన్** |  |
| play | **వినండి** | Not ప్లే చేయండి |

### Reviewing decks (volunteers check decks)

| English | Telugu | Why, and what is rejected |
|---|---|---|
| review (of a deck), reviewing | **పరిశీలన, డెక్ పరిశీలన** | Must never share a word with రివిజన్ |
| reviewer | **పరిశీలకులు** |  |
| check (a card) | **పరిశీలించండి** |  |
| check for updates, short check | **అప్‌డేట్లు ఉన్నాయేమో చూడండి; చిన్న టెస్ట్** |  |
| looks right | **సరిగ్గా ఉంది** |  |
| suggest, suggestion | **సూచించండి, సూచన** |  |
| proposal, proposed change | **సూచించిన మార్పు** | Not ప్రతిపాదన |
| accept / reject | **అంగీకరించండి / తిరస్కరించండి** | Reject is not రద్దు (that is Cancel) |
| flag | **తప్పని గుర్తు పెట్టండి** | Flagged: తప్పని గుర్తు పెట్టినవి. Not ఫ్లాగ్ |
| mark done / sign off | **పరిశీలన పూర్తి** |  |
| offensive word, rude word | **అభ్యంతరకర పదం** | One word for both. బూతు మాట is livelier but means obscene only |
| sound-alike / look-alike | **వినడానికి ఒకేలా / చూడటానికి ఒకేలా** |  |
| confusable | **తికమక పెట్టే పదాలు** |  |
| unverified / verified | **ఇంకా పరిశీలించలేదు / పరిశీలించినది** |  |
| report | **తెలియజేయండి** | Report a problem: సమస్యను తెలపండి. Not ఫిర్యాదు (a complaint) |

### Dictionary

| English | Telugu | Why, and what is rejected |
|---|---|---|
| dictionary, entry | **డిక్షనరీ, పదం** | Not నిఘంటువు, known but bookish |
| synonym / antonym | **సమానార్థక పదం / వ్యతిరేక పదం** | Not పర్యాయపదం |
| etymology, origin | **పదం పుట్టుక** | Not వ్యుత్పత్తి |
| part of speech | **పదం రకం** | School grammar: నామవాచకం, క్రియ, విశేషణం, సర్వనామం, విభక్తి. Not భాషాభాగం |
| source, licence, credit | **ఆధారం, లైసెన్స్, పేరు** | Credit is the name, never ఘనత |

### Files, app and phone

| English | Telugu | Why, and what is rejected |
|---|---|---|
| download / install / remove | **డౌన్‌లోడ్ / ఇన్‌స్టాల్ / తీసేయండి** | Not తొలగించండి |
| delete | **డిలీట్ చేయండి** | Keeps it apart from తీసేయండి |
| update | **అప్‌డేట్** | Not నవీకరణ |
| version / revision | **వెర్షన్ / సవరణ** | Never రివిజన్ for revision: that is review here |
| backup / restore | **బ్యాకప్ / రీస్టోర్** | Not పునరుద్ధరణ |
| import / export | **ఇంపోర్ట్ / ఎక్స్‌పోర్ట్** | Not దిగుమతి / ఎగుమతి (trade) |
| app log | **యాప్ లాగ్** |  |
| private language, package | **ప్రైవేట్ భాష, ప్యాకేజీ** | Not సొంత భాష (one's mother tongue) |
| built-in | **యాప్‌తో వచ్చినది** | Not అంతర్నిర్మిత |
| retired id | **రద్దైన id** | Not రిటైర్ అయిన (a pensioner) |
| offline / online, connection | **ఆఫ్‌లైన్ / ఆన్‌లైన్, ఇంటర్నెట్** | No connection: ఇంటర్నెట్ లేదు |
| reminder, notification | **రిమైండర్, నోటిఫికేషన్** |  |
| appearance: theme, contrast | **థీమ్, కాంట్రాస్ట్** | సిస్టమ్ ప్రకారం / లైట్ / డార్క్ |
| tap / long-press / swipe | **నొక్కండి / నొక్కి పట్టుకోండి / స్వైప్ చేయండి** | Not తాకండి, క్లిక్ |
| switch on / off | **ఆన్ చేయండి / ఆఫ్ చేయండి** | Not ప్రారంభించు / నిలిపివేయి |

## 11. The standard: 30 real strings

Imitate these. They follow the glossary above.

**1. `commonCardCount`**

- EN: {count, plural, =0{No cards} =1{1 card} other{{count} cards}}
- TE: {count, plural, =0{కార్డులు లేవు} =1{{count} కార్డు} other{{count} కార్డులు}}
- {count} in the =1 branch, never a literal 1

**2. `commonDecksFailedBody`**

- EN: Something went wrong reading the decks that came with the app. Try again, and report it if it keeps happening.
- TE: యాప్‌తో వచ్చిన డెక్‌లను చదవడంలో ఏదో సమస్య వచ్చింది. మళ్లీ ప్రయత్నించండి; ఇలాగే జరుగుతుంటే మాకు తెలియజేయండి.
- Say what happened, then what to do. No apology

**3. `commonNotSavedBody`**

- EN: The app can’t save to its database right now, so your latest reviews are kept in memory only and are gone if it closes before saving works again.
- TE: యాప్ ఇప్పుడు డేటాబేస్‌లో సేవ్ చేయలేకపోతోంది. అందుకే మీ చివరి జవాబులు తాత్కాలికంగా మెమరీలోనే ఉన్నాయి. మళ్లీ సేవ్ అవడం మొదలయ్యేలోపు యాప్ మూసుకుపోతే అవి పోతాయి.
- One long English sentence becomes two or three. Review here is a logged answer

**4. `todayStreak`**

- EN: {count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}
- TE: {count, plural, =0{వరుస రోజులు ఇంకా మొదలవలేదు} =1{వరుసగా {count} రోజు} other{వరుసగా {count} రోజులు}}
- In a row comes first

**5. `todaySkillReviseBody`**

- EN: Revise {count, plural, =1{the 1 word} other{all {count} words}} you know in it? Every answer counts: a miss brings a word back sooner, a right one pushes it a little further out.
- TE: ఇందులో మీకు తెలిసిన {count, plural, =1{{count} పదాన్ని} other{{count} పదాలను}} రివిజన్ చేస్తారా? ప్రతి జవాబూ లెక్కలోకి వస్తుంది: తప్పితే పదం త్వరగా మళ్లీ వస్తుంది, కరెక్ట్ అయితే కాస్త ఆలస్యంగా వస్తుంది.
- The case ending goes on the noun inside the branch

**6. `todayDailyCatchingUpPlan`**

- EN: {reviews, plural, =1{1 review} other{{reviews} reviews}}, about {minutes} min. At {goal} min a day you will catch up in {days, plural, =1{1 day} other{{days} days}}.
- TE: రివిజన్‌కు {reviews, plural, =1{{reviews} కార్డు} other{{reviews} కార్డులు}}, సుమారు {minutes} నిమిషాలు పడుతుంది. రోజుకు {goal} నిమిషాలు చేస్తే {days, plural, =1{{days} రోజులో} other{{days} రోజుల్లో}} అన్నీ పూర్తవుతాయి.
- Two sentences, each short

**7. `minutesCards`**

- EN: About {cards} cards a day, at {seconds} seconds a card. Reviews come first; some new words always fit.
- TE: కార్డుకు {seconds} సెకన్ల చొప్పున, రోజుకు సుమారు {cards} కార్డులు. ముందు రివిజన్ వస్తుంది; అయినా రోజూ కొన్ని కొత్త పదాలు ఉంటాయి.
- The condition moves to the front

**8. `pathLevelA1`**

- EN: Introduce yourself, ask about people and places
- TE: మిమ్మల్ని పరిచయం చేసుకోవడం, మనుషుల గురించి, ప్రదేశాల గురించి అడగడం
- A list of abilities: verbal nouns, no full stop

**9. `unitSentencesNote`**

- EN: A sentence opens when its words and rules are known. Reviews never wait.
- TE: వాక్యంలోని పదాలు, నియమాలు తెలిశాక అది తెరుచుకుంటుంది. రివిజన్ మాత్రం దీని కోసం ఆగదు.
- Reviews do not wait: recast, because a thing cannot wait

**10. `deckUnreviewed`**

- EN: No {language} speaker has checked this deck yet. If you speak {language}, please report any mistake you find.
- TE: {language} భాష తెలిసినవారు ఎవరూ ఈ డెక్‌ను ఇంకా పరిశీలించలేదు. మీకు {language} వస్తే, తప్పు కనిపించినప్పుడు తెలియజేయండి.
- The word for language stands after the hole and takes the ending

**11. `drillTypeLatin`**

- EN: Type it in Latin letters, e.g. {example}
- TE: ఇంగ్లీష్ అక్షరాల్లో రాయండి, ఉదా. {example}
- Field label, no full stop

**12. `drillUnheardNoMatch`**

- EN: Didn’t catch that. Say it again.
- TE: అర్థం కాలేదు. ఇంకోసారి చెప్పండి.
- Spoken and short

**13. `drillUnheardPermission`**

- EN: Fluenough can’t use the microphone. Allow it in your phone’s settings, under Apps, Fluenough, Permissions.
- TE: Fluenough మైక్రోఫోన్‌ను వాడలేకపోతోంది. ఫోన్ సెట్టింగ్‌లలో యాప్‌లు, Fluenough, అనుమతులు తెరిచి మైక్రోఫోన్‌ను అనుమతించండి.
- The phone's own menu names; check them on a phone

**14. `feedbackTypo`**

- EN: Almost. Did you mean {answer}?
- TE: దాదాపు కరెక్ట్. {answer} అని రాయాలనుకున్నారా?
- The hole stands bare

**15. `rateInterval`**

- EN: {days, plural, =0{today} =1{1 day} other{{days} days}}
- TE: {days, plural, =0{ఈరోజు} =1{{days} రోజు} other{{days} రోజులు}}
- Under a narrow button

**16. `leechesIntro`**

- EN: {count, plural, =1{Cards missed once or more.} other{Cards missed {count} or more times.}} Drilling them harder rarely helps: read the note, then reset or set them aside.
- TE: {count, plural, =1{కనీసం {count} సారి తప్పిన కార్డులు.} other{కనీసం {count} సార్లు తప్పిన కార్డులు.}} వాటినే పదే పదే చేయడం వల్ల పెద్దగా లాభం ఉండదు: నోట్ చదవండి, తర్వాత మొదటి నుంచి మొదలుపెట్టండి లేదా పక్కన పెట్టండి.
- The names of the two actions match their buttons

**17. `onboardingWelcomeBody`**

- EN: Learn the basics of a new language with drills that come back just before you’d forget them.
- TE: కొత్త భాషలో ముఖ్యమైన విషయాలు నేర్చుకోండి. సరిగ్గా మర్చిపోయే ముందు పదాలు మళ్లీ మీ ముందుకు వస్తాయి.
- First line a new user reads: keep it plain

**18. `onboardingTourReviewsBody`**

- EN: Cards you know wait longer each time, cards you miss come back sooner, and Today shows what’s due.
- TE: తెలిసిన కార్డులు ప్రతిసారీ ఇంకాస్త ఆలస్యంగా, తప్పినవి త్వరగా మళ్లీ వస్తాయి. రివిజన్‌కు ఏవి ఉన్నాయో “ఈరోజు” పేజీలో చూడొచ్చు.
- The tab's name in quotes, exactly as on the tab

**19. `settingsAdjustHelp`**

- EN: Fits your reviews to how well you remember each skill. Worked out on this phone from your answers. Nothing is sent anywhere.
- TE: ఒక్కో స్కిల్‌లో మీకు ఎంత గుర్తుంటుందో దాన్ని బట్టి రివిజన్ రోజులు మారతాయి. ఈ లెక్క మీ జవాబుల నుంచి ఈ ఫోన్‌లోనే జరుగుతుంది. ఎక్కడికీ ఏమీ వెళ్లదు.
- Three plain facts, in order

**20. `paceComesBack`**

- EN: A {mode, select, recognition{seen word} production{written word} listening{heard word} speaking{spoken word} grammarUnderstood{form's meaning} grammar{form} reading{passage question} readScript{letter you read} writeScript{letter you write} other{word}} you get right comes back in {days, plural, =1{1 day} other{{days} days}}, not {was}.
- TE: {mode, select, recognition{చూసిన పదం} production{రాసిన పదం} listening{విన్న పదం} speaking{చెప్పిన పదం} grammarUnderstood{రూపం అర్థం} grammar{రూపం} reading{పేరా ప్రశ్న} readScript{చదివిన అక్షరం} writeScript{రాసిన అక్షరం} other{పదం}} కరెక్ట్ అయితే, ఇకపై {was} కాదు, {days, plural, =1{{days} రోజు} other{{days} రోజుల}} తర్వాత మళ్లీ వస్తుంది.
- Select fragments are bare nouns; the frame must agree with every one of them

**21. `deckDownloadsRemoveBody`**

- EN: Its decks are deleted from this phone, and it leaves the languages you learn. Your progress is kept, and comes back if you download {language} again.
- TE: దీని డెక్‌లు ఈ ఫోన్ నుంచి పోతాయి, మీరు నేర్చుకునే భాషల్లోనూ ఇది ఉండదు. మీ పురోగతి అలాగే ఉంటుంది; {language} భాషను మళ్లీ డౌన్‌లోడ్ చేస్తే తిరిగి వస్తుంది.
- Uses remove, not delete: progress is kept

**22. `languagesToastSkill`**

- EN: {name}: {state, select, learn{you’re learning {skill}} know{you already know {skill}} other{not learning {skill} now}}
- TE: {name}: {state, select, learn{{skill} నేర్చుకుంటున్నారు} know{{skill} ముందే వచ్చు} other{{skill} ఇప్పుడు నేర్చుకోవడం లేదు}}
- The phrase keys must fit this frame: see section 3

**23. `reviewGuideRulesMeaning`**

- EN: The meaning never changes. You may say a card better: a more common word, another register, a correct spelling. You may not make it say something else: “Good morning” never becomes “goodbye”.
- TE: అర్థం ఎప్పుడూ మారదు. అదే విషయాన్ని ఇంకా బాగా చెప్పొచ్చు: ఎక్కువగా వాడే పదం, వేరే మాట తీరు, సరైన స్పెల్లింగ్. కానీ అర్థం మారేలా రాయకూడదు: “Good morning” ఎప్పటికీ “goodbye” కాదు.
- English examples stay in English

**24. `reviewWaitingCardsLeft`**

- EN: {count, plural, =0{Every card checked: sign it off} =1{1 card left to check} other{{count} cards left to check}}
- TE: {count, plural, =0{అన్ని కార్డులూ చూశారు: ఇక పరిశీలన పూర్తి చేయండి} =1{ఇంకా {count} కార్డును పరిశీలించాలి} other{ఇంకా {count} కార్డులను పరిశీలించాలి}}
- Reviewer's words, never the learner's

**25. `reviewThanksBy`**

- EN: {count, plural, =0{Checked by {code}} =1{Checked by {code} and 1 other} other{Checked by {code} and {count} others}}
- TE: {count, plural, =0{పరిశీలించినవారు: {code}} =1{పరిశీలించినవారు: {code}, ఇంకొకరు} other{పరిశీలించినవారు: {code}, ఇంకో {count} మంది}}
- People are counted with their own word

**26. `reviewOffensiveWhyUnderstand`**

- EN: Fluenough teaches them so that learners understand abuse when they hear it, and never say a word without knowing what it means. Learners only ever recognise them: they are never asked to type or say one.
- TE: ఎవరైనా తిడితే నేర్చుకునేవారికి అర్థం కావాలి, అర్థం తెలియకుండా వాళ్లే ఆ మాట అనేయకూడదు: అందుకే Fluenough వీటిని నేర్పుతుంది. ఈ పదాలను గుర్తుపడితే చాలు: రాయమని గానీ చెప్పమని గానీ ఎప్పుడూ అడగదు.
- The reason first, then what the app does

**27. `privateRetiredBody`**

- EN: When an update drops a card, its id is retired: {now} now{earlier, plural, =0{} other{, {earlier} from earlier revisions}}. Your history on it stays. No later revision may give a retired id to a different card; the app refuses that file, so old progress never lands on the wrong card.
- TE: అప్‌డేట్‌లో ఏదైనా కార్డు పోతే దాని id రద్దవుతుంది: ఇప్పుడు {now}{earlier, plural, =0{} other{, పాత సవరణల నుంచి {earlier}}}. ఆ కార్డుకు మీరిచ్చిన జవాబులు అలాగే ఉంటాయి. రద్దైన id-ని తర్వాతి ఏ సవరణా వేరే కార్డుకు ఇవ్వకూడదు; ఇస్తే యాప్ ఆ ఫైల్‌ను తీసుకోదు, కాబట్టి పాత పురోగతి ఎప్పుడూ తప్పు కార్డుకు చేరదు.
- The empty =0 branch is kept

**28. `speechOnlineAlertBody`**

- EN: Your phone can’t recognise {language} offline, so speaking questions are skipped. On the Voices page you can allow online recognition, which sends what you say to your phone’s speech service.
- TE: మీ ఫోన్ {language} భాషను ఆఫ్‌లైన్‌లో గుర్తించలేదు, అందుకే మాట్లాడే ప్రశ్నలు రావు. “వాయిస్‌లు” పేజీలో ఆన్‌లైన్‌లో గుర్తించడానికి అనుమతి ఇవ్వొచ్చు; అప్పుడు మీరు చెప్పేది మీ ఫోన్‌లోని స్పీచ్ సర్వీస్‌కు వెళ్తుంది.
- The page name is the settingsVoices label

**29. `searchTaughtIn`**

- EN: In {deck} and {count, plural, one{1 more deck} other{{count} more decks}}
- TE: {deck} డెక్‌లో, ఇంకా {count, plural, one{{count} డెక్‌లో} other{{count} డెక్‌లలో}}
- The English literal 1 becomes {count}

**30. `nativeChoiceTitle`**

- EN: Learn {language} from
- TE: {language} ఏ భాషలో నేర్చుకుంటారు?
- A question, not a calque of from

## 12. For a native speaker to check, most important first

1. **{count} రివిజన్‌కు** for due. It names the act and is short; is it clear alone on a badge?
2. **How many loans.** రివిజన్, ప్రాక్టీస్, స్కిల్, కరెక్ట్ and డిక్షనరీ are what people say. An older or bookish reader may want పునశ్చరణ, సాధన, నైపుణ్యం, సరైనది, నిఘంటువు.
3. **సిలబస్** for the path: it may suggest an exam.
4. **మర్చిపోయా / కష్టం / గుర్తుంది / తేలిక** as the four rating buttons.
5. **ఇంగ్లీష్ అక్షరాల్లో** for reading and Latin letters. Loose, since jānā is not English.
6. **వాడుక మాట** for phrase, beside పదం for word.
7. **రూపకర్త** for the creator of a song, film or book. సృష్టికర్త is wrong; is there a better one?
8. **అభ్యంతరకర పదం** for offensive word: stiff, but బూతు is narrower.
9. **విశేషం** for the day's fact.
10. **పరిశీలన / పరిశీలకులు** for reviewing decks; an election also has పరిశీలకులు.
11. Android's own Telugu for text-to-speech, permissions and speech recognition; **AI శ్రోత**, a coined name.

## 13. Before handing in

1. Same keys as `app_en.arb`; `"@@locale": "te"`, `appTitle` Fluenough, `localeOwnName` తెలుగు, `localeOwnIso639_3` tel.
2. Same placeholders in every message, braces balanced, `select` codes untouched.
3. Search for ౦-౯, దయచేసి, యొక్క, మరియు, బడింది, నుండి, మళ్ళీ, వ్రా, విఫల, and a literal 1 inside `one{` or `=1{`. Each hit needs a reason or a fix.
4. Check that the zero-width non-joiners survived: యాప్‌లో must not show a fused conjunct.
5. Read ten random lines aloud. If one sounds translated, rewrite it.
