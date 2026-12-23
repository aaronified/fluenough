# Tamil style sheet for the Fluenough interface

For whoever writes `app_ta.arb`. `terms.md` says what each English term means in this app; the glossary below is binding: one term, one word, everywhere. When you doubt a line, render it by this sheet and list the key in your report. Do not fork a term.

**Confidence: medium.** Register, grammar and sandhi are solid. How far to go with loanwords is a matter of taste on which Tamil speakers disagree; section 12 lists what to check first.

## 1. Register

Tamil is written one way and spoken another. **Chosen: plain modern written Tamil**, as in a young newspaper or a good app from Chennai: written verb endings, everyday vocabulary, short sentences.

| Rejected | Example | Why |
|---|---|---|
| Spoken Tamil in writing | பண்ணுங்க, தெரியாது போச்சு, இருக்கு | Reads as a chat message or an advert, varies by region, and is hard to read at length |
| Pure Tamil (தனித்தமிழ்) coinages | செருகி, ஒலிவாங்கி, கோப்புறை, பாடநெறி | The reader must decode them |
| Office and textbook Tamil | தங்கள், மேற்கண்ட, -ப்பட்டுள்ளது, செய்யவும், வழங்கப்படும் | Sounds like a circular |

- **நீங்கள், with the pronoun dropped.** In sentences the request ends in -ுங்கள்: பாருங்கள், தட்டுங்கள், முயலுங்கள். Never நீ, never தாங்கள்.
- **Buttons take the bare stem**, as Tamil apps do: சேமி, திற, நீக்கு, சேர், காட்டு. It is the button's name, not an order to a person, and it halves the width. Use the stem only on buttons, menu items and icon hints; never inside a sentence. The glossary gives the button form where a term is mostly a button.
- **Never -வும்** (செய்யவும், தட்டவும்). It is the voice of notices.
- **First person only for the reader's own answer**: புரிந்தது, தெரியும், கற்பேன், தெரியாது, ஆம். The maker says நான் only on the Support page.
- **காத்திருக்க is for people.** A card or deck is பாக்கி, மீதி or இன்னும் ஆகவில்லை.
- No please (தயவுசெய்து), no apology, no praise. An error says what happened, then what to do.

## 2. Orthography

| Write | Not |
|---|---|
| எழுத்துகள், கருத்துகள் | எழுத்துக்கள், கருத்துக்கள் |
| நாட்கள் | நாள்கள் |
| ஏற்கெனவே, இன்னும், மீண்டும் | ஏற்கனவே |
| ஃபோன், ஃபைல், ஃபான்ட், ஆஃப்லைன் | போன், பைல், ஆப்லைன் |
| செயலி | ஆப், ஆப்பு |
| டவுன்லோடு, இன்ஸ்டால், அப்டேட், பேக்கப் | பதிவிறக்கம், நிறுவல், புதுப்பிப்பு |
| விநாடி, நிமிடம், மணிநேரம் | செகண்ட், மினிட் |

- **App is செயலி.** ஆப் plus an ending gives ஆப்பில், ஆப்பு, a wedge and a slang joke. Only the phone's own menu item stays ஆப்ஸ்.
- Grantha letters ஜ ஷ ஸ ஹ and ஃப are normal in loans. Do not avoid them, and do not use ஸ்ரீ or க்ஷ.
- **Sandhi is written.** Double the க், ச், த், ப் after the endings -ஐ and -க்கு, after an -அ or -இ participle, and in fixed compounds: கார்டைத் திற, வார்த்தைகளைப் பாருங்கள், திருப்பிப் பாருங்கள், பேச்சுச் சேவை. Never double after a hole or a digit, and never on a word whose follower is a hole.
- Everyday and is -உம் … -உம், or a comma; மற்றும் only in a formal list. Or is அல்லது, or -ஓ … -ஓ.
- A number of two or more takes the plural for things (5 கார்டுகள், 5 வார்த்தைகள், 5 நாட்கள்). நிமிடம், முறை and மணிநேரம் stay singular. People: 5 பேர், one is ஒருவர்.

## 3. Sentences

1. The verb goes last, the condition first: To X, switch it on becomes X செய்ய, இதை ஆன் செய்யுங்கள்.
2. Drop the subject. இது or அது at the head of a line is usually a translated This or It; keep it only when the sentence falls apart.
3. Split a trailing English clause into its own sentence, joined by அதனால் or அப்போது.
4. Prefer the active voice. -ப்படும் is allowed once in a line where nobody acts (அனுப்பப்படாது); -ப்பட்டுள்ளது never.
5. Failure is முடியவில்லை or ஆகவில்லை: டவுன்லோடு ஆகவில்லை. Not தோல்வியடைந்தது.
6. In progress: டவுன்லோடு ஆகிறது…. Finished: சேமித்தாயிற்று or சேமிக்கப்பட்டது; on a chip சேமித்தது.
7. Possession is the bare oblique or -இன்: ஃபோனின் குரல். Never உடைய or -இனுடைய.
8. A destructive question names the act and the button repeats the verb: {name}: நீக்கலாமா? then நீக்கு.

**Holes.** `{language}` will usually arrive as an English name in Latin letters. Never join an ending to a hole that holds words: write {language} மொழியில், {language} மொழியை, {deck} டெக்கில், {script} எழுத்துமுறை. A number takes an ending with a hyphen: {total}-இல் {done}. Tamil sandhi makes a word before a changing word risky, so put changing phrases in brackets or after a colon: `languagesToastSkill` is கற்கிறீர்கள் ({skill}), and its phrases (`languagesToastPhrase…`) are the skill nouns பேசுதல், கேட்டல், படித்தல், எழுதுதல், joined by a comma.

## 4. Loanwords

**The test: would a Tamil speaker use the Tamil word in conversation, or meet it every day on a phone? If yes, use it. If not, use the loan, in Tamil script.**

- **Loan, in Tamil script:** டெக், கார்டு, கோர்ஸ், யூனிட், செஷன், டாபிக், டேக், டெஸ்ட், பேட்ஜ், புரொஃபைல், தீம், ஃபான்ட், மைக்ரோஃபோன், ரெக்கார்டிங், டவுன்லோடு, இன்ஸ்டால், அப்டேட், வெர்ஷன், பேக்கப், ஃபைல், லிங்க், இம்போர்ட், எக்ஸ்போர்ட், டெலிட், பிரவுசர், இன்டர்நெட், ஆன்லைன், ஆஃப்லைன், பேக்கேஜ், லாக், ஃபோன், ஸ்வைப், ஆன், ஆஃப், ஸ்பெல்லிங்.
- **Tamil, never the loan:** வார்த்தை, வாக்கியம், அர்த்தம், விதி, இலக்கணம், எழுத்து, உச்சரிப்பு, உதாரணம், பாடம், பயிற்சி, கேள்வி, பதில், திறன், நிலை, முன்னேற்றம், தேடு, படம், அகராதி, பண்பாடு, பழமொழி, குரல், செயலி, அமைப்புகள், சேமி, பகிர், அறிவிப்பு, நினைவூட்டல். The last six are on every Tamil phone.
- **Stays in Latin script:** Fluenough, IPA, PIN, A1, A2, B1, AI, id, KB, MB, UPI, product, site and licence names, file extensions, search tokens (`kind:`), reviewer codes, addresses. An ending takes a hyphen: GitHub-இல், id-ஐ.
- Names of phone settings follow Android in Tamil: அமைப்புகள், ஆப்ஸ், அனுமதிகள்.

## 5. Digits, dates, punctuation

- Western digits, 0-9, everywhere, never ௧-௯. As far as I know, `intl` prints Western digits for `ta`, so no code change is needed (not run here).
- `{percent}%` with no space. A range is 5 முதல் 20 நிமிடம். BCE is கி.மு. before the year, circa is சுமார். For example is எ.கா.
- A plain full stop (.) ends a sentence. No stop where English has none: labels, chips, hints, headings.
- `?` and `!` with no space before. Curly quotes “ ”, one-character ellipsis …, no em dash. Keep `·`, `›`, `→`, `+`, `•` and line breaks where English has them.
- A screen named in a sentence: “இன்று” பக்கத்தில். The words must be exactly those of that button's own key.

## 6. Plurals

- CLDR: `one` is **1 only**; 0 and the rest are `other`.
- So a literal 1, or ஒரு, inside `one{}` or `=1{}` is not a bug in Tamil, as it is in Gujarati, Hindi and Bengali. **Still write `{count}`**, so that all five files read alike and one checker serves them. The exception is a person: ஒருவர், since 1 பேர் is wrong.
- 0 falls into `other`, so `other` must read well with 0: 0 கார்டுகள் does.
- The branches differ in the noun, and the case ending goes inside the branch: `{count} கார்டை` / `{count} கார்டுகளை`.
- Keep every branch English has, including an empty `=0{}`; add none. Leave `select` codes in English.

## 7. Length at 1.4x text

**Tamil is the widest of the five languages.** A word is often half as long again as the English, the letters are broad, and long words do not break. Test Tamil first on every narrow control. Count clusters, not code points.

| Slot | Aim |
|---|---|
| Bottom tabs, rating buttons, chips, badges | one word, 5 clusters; 6 at the very most |
| Icon hints | one word, two at most |
| Buttons | the bare stem, one or two words |
| Row and tile titles | 2 or 3 words, about 14 clusters |
| Subtitles | one line, about 28 clusters |
| Sentences | up to a fifth longer than the English is normal; cut words before accepting more |

To cut: use the stem; drop உங்கள், இந்த, ஒரு; use the bare noun for a loan (டவுன்லோடு, அப்டேட், பேக்கப்); use வேண்டாம் or இல்லை for a negative. Prefer two short words, which can wrap, to one long compound, which cannot. Screen-reader strings are full phrases.

**Tabs:** Today இன்று, Decks டெக்குகள், Words அகராதி, Progress முன்னேற்றம் (6 clusters: check the fit; வளர்ச்சி is the fallback), Settings அமைப்புகள்.

**Buttons:** Back பின்செல், Cancel ரத்து, Close மூடு, Continue தொடர், Next அடுத்து, Done முடிந்தது, Got it புரிந்தது, Keep இருக்கட்டும், Not now இப்போது வேண்டாம், Later பிறகு, Undo செயல்தவிர், Try again மீண்டும் முயல், Save சேமி, Start தொடங்கு, Skip தவிர், Add சேர், Edit திருத்து, Change மாற்று, Choose தேர்ந்தெடு, Clear அழி, Open திற, Show காட்டு, Hide மறை, Show fewer குறைவாகக் காட்டு, More மேலும், Less குறைவு, Send அனுப்பு, Yes ஆம், No இல்லை.

## 8. Words English shares and Tamil must split

| English | Senses | Tamil |
|---|---|---|
| review | a due card / a logged answer / checking a deck | திருப்புதல் / பதில் / சரிபார்ப்பு |
| check | submit an answer / look over a card / look for updates / short test | சரியா பார் / சரிபார் / உள்ளதா பார் / சிறு டெஸ்ட் |
| reading | Latin letters / the skill / a passage | ஆங்கில எழுத்தில் / படித்தல் / பத்தி |
| sound | speech / audio | ஒலி / சத்தம் |
| script, letter, font | writing system / letter / typeface | எழுத்துமுறை / எழுத்து / ஃபான்ட் |
| theme | subject / colours | தலைப்பு / தீம் |
| table, schedule | grid of forms / when it returns | அட்டவணை / திரும்ப வரும் |
| remove, delete | off the phone / destroyed | நீக்கு / டெலிட் செய் |
| version, revision | app / package | வெர்ஷன் / திருத்தம் |

## 9. IPA symbol names

About 180 `ipaSymbol…` keys. Tamil has its own phonetics vocabulary (ஒலியியல்); compose from one fixed set, in the English order. **Low confidence: a linguist should look these over.**

- Vowels: close மேல், near-close மேலண்மை, close-mid மேலிடை, mid இடை, open-mid கீழிடை, near-open கீழண்மை, open கீழ்; front முன், central நடு, back பின்; rounded இதழ்குவி, unrounded இதழ்விரி; vowel உயிரொலி.
- Voice: voiced ஒலிப்புள்ள, voiceless ஒலிப்பற்ற, aspirated மூச்சொலி சேர்ந்த, nasalised மூக்கின.
- Place: bilabial ஈரிதழ், labiodental பல்லிதழ், dental பல், alveolar நுனியண்ண, postalveolar பின்நுனியண்ண, retroflex நாவளை, palatal இடையண்ண, velar கடையண்ண, uvular உள்நாக்கு, pharyngeal தொண்டை, glottal குரல்வளை.
- Manner: plosive வெடிப்பொலி, nasal மூக்கொலி, trill ஆடொலி, tap or flap வருடொலி, fricative உரசொலி, lateral மருங்கொலி, approximant உயிர்ப்போலி, click கிளிக் ஒலி, implosive உள்வெடிப்பொலி, ejective வெளித்தள்ளொலி. Tone தொனி, stress அழுத்தம், long நெடில்.

## 10. Glossary

Every term of `terms.md`, in the same order. A slash separates forms or senses in the order of the English.

### The course and its parts

| English | Tamil | Why, and what is rejected |
|---|---|---|
| course | **கோர்ஸ்** | Not பாடநெறி (nobody says it) |
| path | **பாடத்திட்டம்** | The school word for a syllabus. Not பாதை |
| unit | **யூனிட்** | Not அலகு; not இயல் |
| deck | **டெக்** | Plural டெக்குகள் |
| card | **கார்டு** | Plural கார்டுகள். Not அட்டை |
| lesson | **பாடம்** |  |
| session | **செஷன்** | Not அமர்வு (a parliament's sitting) |
| theme (of a deck) | **தலைப்பு** | தீம் is kept for colours. Not கருப்பொருள் |
| topic | **டாபிக்** | தலைப்பு is taken by theme |
| section / kind of deck | **வகை** |  |
| milestone (nothing is named so on screen) | **மைல்கல்** | Earned: கிடைத்தது |
| beyond the course | **கோர்ஸுக்குப் பிறகு** |  |
| coming / upcoming | **விரைவில்** | Not வரவிருக்கும் |
| feature incoming | **விரைவில் வரும்** |  |
| situation | **சூழ்நிலை** | Plural சூழ்நிலைகள் |
| sheet (of a situation) | **பக்கம்** |  |
| phrasebook | **அன்றாடப் பேச்சு** | Not சொற்றொடர் நூல் |

### What a card holds

| English | Tamil | Why, and what is rejected |
|---|---|---|
| word | **வார்த்தை, வார்த்தைகள்** | Not சொல், which is right but bookish on its own. Fixed grammar names keep சொல்: எதிர்ச்சொல், பெயர்ச்சொல். The bottom tab (navWords) is அகராதி, because the tab is the dictionary and வார்த்தைகள் is too wide |
| phrase | **சொற்றொடர்** | The school word; there is no lighter one |
| sentence | **வாக்கியம்** | Not சொற்றொடர் |
| meaning | **அர்த்தம்** | Not பொருள் (also a thing) |
| meaning, other / sense | **வேறு அர்த்தம்** |  |
| reading (of a word) | **ஆங்கில எழுத்தில்** | Used as a label: in English letters. Not வாசிப்பு, not ஒலிபெயர்ப்பு |
| transliteration | **ஆங்கில எழுத்தில்** | Same as reading |
| Latin letters | **ஆங்கில எழுத்துகள்** | What people say. ரோமன் only as a script's name (scriptName latin) |
| pronunciation | **உச்சரிப்பு** |  |
| IPA | **IPA** |  |
| sound (of speech) | **ஒலி** |  |
| sound (audio) | **சத்தம்** | ஒலி is kept for speech sounds |
| minimal pair / phonemic contrast | **ஒத்த ஒலிகள்** | Not குறைந்தபட்ச இணை |
| note | **குறிப்பு** |  |
| example | **உதாரணம்** | Not எடுத்துக்காட்டு (textbook) |
| tag | **டேக்** |  |
| base word | **மூல வார்த்தை** | Not வேர்ச்சொல் (a root, another thing) |
| form (of a word) | **வடிவம்** |  |
| rule | **விதி** |  |
| table (of forms), cell | **அட்டவணை, கட்டம்** |  |
| picture | **படம்** | Not உருவப்படம், பிம்பம் |
| recording | **ரெக்கார்டிங்** | Not பதிவு (kept for the log) |
| fact | **தகவல்** | Today's fact: இன்றைய தகவல். Not உண்மை |
| set | **தொகுப்பு** | Not செட் |
| register | **பேசும் விதம்** |  |
| gender (grammar) | **பால்** | ஆண்பால், பெண்பால், நடுப்பால். Never அலிப்பால், an old grammar term that is now an insult |

### Scripts

| English | Tamil | Why, and what is rejected |
|---|---|---|
| script | **எழுத்துமுறை** | Not எழுத்துரு (that is a font), not ஸ்கிரிப்ட் |
| letter | **எழுத்து, எழுத்துகள்** |  |
| joined letters / conjunct | **கூட்டெழுத்து** |  |
| font | **ஃபான்ட்** | எழுத்துரு is correct but looks like the word for script |

### Skills and activities

| English | Tamil | Why, and what is rejected |
|---|---|---|
| skill | **திறன்** |  |
| Read (skill) | **படித்தல்** | The four school skills: கேட்டல், பேசுதல், படித்தல், எழுதுதல் |
| Write (skill) | **எழுதுதல்** |  |
| Hear (skill) | **கேட்டல்** |  |
| Say / Speak (skill) | **பேசுதல்** |  |
| Grammar (skill) | **இலக்கணம்** |  |
| Recognition | **அடையாளம் காணுதல்** | Not அங்கீகாரம் (recognition as approval) |
| seen / heard / spoken / written words | **பார்த்த / கேட்ட / பேசிய / எழுதிய வார்த்தைகள்** |  |
| reading (skill), passage | **பத்தி படித்தல்; பத்தி** |  |
| activity | **பயிற்சி வகைகள்** | Not செயல்பாடு |

### Practice, review and memory

| English | Tamil | Why, and what is rejected |
|---|---|---|
| drill | **பயிற்சி** | Not டிரில் |
| practise, practice | **பயிற்சி, பயிற்சி செய்யுங்கள்** |  |
| question | **கேள்வி** | Not வினா |
| review (the learner's) | **திருப்புதல்; திருப்பிப் பாருங்கள்** | The school word for revision (திருப்புதல் தேர்வு). Not மதிப்பாய்வு, மறுஆய்வு |
| revise | **திருப்பிப் பாருங்கள்** | Same word as review |
| review (a line of the log) | **பதில்** | Count answers, not திருப்புதல் |
| review log | **பதில் பதிவு** |  |
| due | **பாக்கி** | In full: திருப்புதல் பாக்கி. Not நிலுவை (arrears) |
| pending | **அடுத்தது** |  |
| waiting | **மீதி / இன்னும் ஆகவில்லை** | Things do not காத்திருக்கும் |
| schedule, comes back | **திரும்ப வரும்** | Not அட்டவணை (that is the table) |
| pace | **வேகம்** |  |
| adjust to me | **உங்களுக்கு ஏற்ப மாற்று** | The app speaks to the reader, so never எனக்கு |
| remember / forget | **நினைவிருத்தல் / மறத்தல்** | In lines: நினைவிருக்கிறது, மறந்துவிட்டது |
| known | **தெரிந்தது; தெரிந்த** | Not அறியப்பட்ட |
| learnt / learned | **கற்றது** | In a line: கற்றுவிட்டீர்கள் |
| learning (state) | **கற்பவை** | In a line: கற்கிறீர்கள் |
| new | **புதியவை; புதிய** |  |
| taught | **கற்றுத்தந்தவை** |  |
| open / not open (a sentence) | **திறந்தது / இன்னும் திறக்கவில்லை** |  |
| leech | **அடிக்கடி தவறுபவை** | Never அட்டை (leech, and also card) |
| set aside / bring back | **ஒதுக்கி வை / திரும்பக் கொண்டுவா** |  |
| reset (a card) | **முதலிலிருந்து தொடங்கு** |  |
| miss | **தவறுதல்** | தவறிய கார்டுகள். Not தவறவிட்ட (missed a bus) |
| Again / Hard / Okay / Easy | **மறந்தேன் / கஷ்டம் / தெரிந்தது / சுலபம்** | Not மீண்டும், not நல்லது |
| right / not quite / almost | **சரி / சரியாக இல்லை / கிட்டத்தட்ட சரி** | Not சரியானது |
| check (a typed answer) | **சரியா பார்** | Not சரிபார் (that is the reviewer's word) |
| streak | **தொடர்ந்து … நாட்கள்** | Not ஸ்ட்ரீக் |
| daily minutes / quota | **தினசரி நிமிடங்கள்** | Quota met: இலக்கு முடிந்தது. Not ஒதுக்கீடு (reservation) |
| catching up / keep going | **சேர்ந்துபோன திருப்புதல் / தொடருங்கள்** |  |
| summary | **சுருக்கம்** |  |

### Level and progress

| English | Tamil | Why, and what is rejected |
|---|---|---|
| level | **நிலை** | Shorter than லெவல் and just as natural |
| A1, A2, B1 | **A1, A2, B1** |  |
| find my level / placement | **உங்கள் நிலையை அறி; நிலை டெஸ்ட்** | Not தேர்வு (an exam, or a choice) |
| placed (words, level) | **ஏற்கெனவே தெரிந்தவை** |  |
| Beginner / Amateur / Fluent / Expert, Advanced | **புதிது / ஓரளவு தெரியும் / சரளம் / நிபுணர், நன்றாகத் தெரியும்** | Not அமெச்சூர், not கற்றுக்குட்டி |
| progress | **முன்னேற்றம்** |  |
| mastery | **புலமை** | மொழிப் புலமை is the idiom. Not தேர்ச்சி (a pass mark) |
| badge, achievement | **பேட்ஜ், சாதனை** | Page title: சாதனைகள் |
| Start / Master (badges) | **தொடக்கம் / புலமை** |  |
| locked / unlocked | **இன்னும் கிடைக்கவில்லை / கிடைத்தது** | Not பூட்டியது |
| hours spent / left | **செலவிட்ட மணிநேரம் / இன்னும் தேவை** |  |

### Languages and people

| English | Tamil | Why, and what is rejected |
|---|---|---|
| language you know / learn | **தெரிந்த மொழிகள் / கற்கும் மொழிகள்** |  |
| Know / Learn / Leave | **தெரியும் / கற்பேன் / வேண்டாம்** | First person, the learner's own choice |
| taught from | **… மொழி வழி** | As in தமிழ் வழிக் கல்வி (Tamil medium). Not …இலிருந்து |
| dialect | **வட்டார வழக்கு** | Standard X: பொது {language} |
| native speaker | **தாய்மொழியாகப் பேசுபவர்** | Not பூர்வீக |
| profile | **புரொஃபைல்** | Not சுயவிவரம் |
| culture, culture item | **பண்பாடு** | கலாச்சாரம் is just as common, and longer |
| proverb | **பழமொழி** |  |
| creator | **படைப்பாளர்** | Not உருவாக்கியவர் |

### Voice

| English | Tamil | Why, and what is rejected |
|---|---|---|
| voice | **குரல்** |  |
| text-to-speech | **டெக்ஸ்ட்-டு-ஸ்பீச்** | Android may show எழுத்திலிருந்து பேச்சு: check on a phone |
| speech recogniser | **பேச்சை அறியும் வசதி** | Not பேச்சு அறிவான் |
| AI listener | **AI கேட்பவர்** |  |
| microphone | **மைக்ரோஃபோன்** | Not ஒலிவாங்கி |
| play | **கேள்** | Not இயக்கு |

### Reviewing decks (volunteers check decks)

| English | Tamil | Why, and what is rejected |
|---|---|---|
| review (of a deck), reviewing | **சரிபார்ப்பு, டெக் சரிபார்ப்பு** | Must never share a word with திருப்புதல் |
| reviewer | **சரிபார்ப்பவர்** |  |
| check (a card) | **சரிபாருங்கள்** |  |
| check for updates, short check | **அப்டேட் உள்ளதா பார்; சிறு டெஸ்ட்** |  |
| looks right | **சரியாக உள்ளது** |  |
| suggest, suggestion | **பரிந்துரை செய்யுங்கள், பரிந்துரை** |  |
| proposal, proposed change | **பரிந்துரைத்த மாற்றம்** | Not முன்மொழிவு |
| accept / reject | **ஏற்றுக்கொள் / நிராகரி** | Reject is not ரத்து (that is Cancel) |
| flag | **தவறு எனக் குறி** | Flagged: தவறு எனக் குறித்தது. Not கொடி |
| mark done / sign off | **சரிபார்ப்பு முடிந்தது** |  |
| offensive word, rude word | **கெட்ட வார்த்தை** | One word for both, and what everyone says. Not புண்படுத்தும், not ஆபாசம் for all of them |
| sound-alike / look-alike | **ஒரே மாதிரி ஒலிப்பவை / ஒரே மாதிரி தெரிபவை** |  |
| confusable | **குழப்பும் வார்த்தைகள்** |  |
| unverified / verified | **இன்னும் சரிபார்க்கவில்லை / சரிபார்த்தது** |  |
| report | **தெரிவியுங்கள்** | Report a problem: பிரச்சினையைத் தெரிவி. Not புகார் (a complaint) |

### Dictionary

| English | Tamil | Why, and what is rejected |
|---|---|---|
| dictionary, entry | **அகராதி, வார்த்தை** |  |
| synonym / antonym | **ஒத்த சொல் / எதிர்ச்சொல்** | Fixed school terms, so சொல் stays |
| etymology, origin | **வார்த்தையின் தோற்றம்** | Not சொற்பிறப்பியல் |
| part of speech | **வார்த்தை வகை** | School grammar: பெயர்ச்சொல், வினைச்சொல், பெயரடை, வினையடை, பிரதிப்பெயர், பின்னுருபு |
| source, licence, credit | **ஆதாரம், உரிமம், பெயர்** | Credit is the name |

### Files, app and phone

| English | Tamil | Why, and what is rejected |
|---|---|---|
| download / install / remove | **டவுன்லோடு / இன்ஸ்டால் / நீக்கு** | பதிவிறக்கம் is well known too; see the check list |
| delete | **டெலிட் செய்** | Keeps it apart from நீக்கு. Not அழி, which here only clears a field or a log |
| update | **அப்டேட்** | Not புதுப்பிப்பு |
| version / revision | **வெர்ஷன் / திருத்தம்** |  |
| backup / restore | **பேக்கப் / மீட்டெடு** | Not காப்புப்பிரதி |
| import / export | **இம்போர்ட் / எக்ஸ்போர்ட்** | Not இறக்குமதி / ஏற்றுமதி (trade) |
| app log | **செயலி லாக்** |  |
| private language, package | **தனிப்பட்ட மொழி, பேக்கேஜ்** | Not சொந்த மொழி (one's mother tongue) |
| built-in | **செயலியுடன் வருவது** | Not உள்ளமைந்த |
| retired id | **கைவிட்ட id** | Not ஓய்வுபெற்ற (a pensioner) |
| offline / online, connection | **ஆஃப்லைன் / ஆன்லைன், இன்டர்நெட்** | No connection: இன்டர்நெட் இல்லை. Not இணைப்பு (also a link) |
| reminder, notification | **நினைவூட்டல், அறிவிப்பு** | அறிவிப்புகள் is Android's own word |
| appearance: theme, contrast | **தீம், கான்ட்ராஸ்ட்** | ஃபோனில் உள்ளபடி / லைட் / டார்க் |
| tap / long-press / swipe | **தட்டுங்கள் / அழுத்திப் பிடியுங்கள் / ஸ்வைப் செய்யுங்கள்** | Not தொடுங்கள், கிளிக் |
| switch on / off | **ஆன் செய்யுங்கள் / ஆஃப் செய்யுங்கள்** | Not இயக்கு / முடக்கு |

## 11. The standard: 30 real strings

Imitate these. They follow the glossary above.

**1. `commonCardCount`**

- EN: {count, plural, =0{No cards} =1{1 card} other{{count} cards}}
- TA: {count, plural, =0{கார்டுகள் இல்லை} =1{{count} கார்டு} other{{count} கார்டுகள்}}
- {count} in the =1 branch, never a literal 1

**2. `commonDecksFailedBody`**

- EN: Something went wrong reading the decks that came with the app. Try again, and report it if it keeps happening.
- TA: செயலியுடன் வந்த டெக்குகளைப் படிப்பதில் ஏதோ சிக்கல். மீண்டும் முயலுங்கள்; தொடர்ந்து இப்படி நடந்தால் எங்களுக்குத் தெரிவியுங்கள்.
- Say what happened, then what to do. No apology

**3. `commonNotSavedBody`**

- EN: The app can’t save to its database right now, so your latest reviews are kept in memory only and are gone if it closes before saving works again.
- TA: செயலியால் இப்போது டேட்டாபேஸில் சேமிக்க முடியவில்லை. அதனால் உங்கள் கடைசி பதில்கள் தற்காலிகமாக மெமரியில் மட்டுமே உள்ளன. மீண்டும் சேமிக்கத் தொடங்கும் முன் செயலி மூடப்பட்டால் அவை போய்விடும்.
- One long English sentence becomes two or three. Review here is a logged answer

**4. `todayStreak`**

- EN: {count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}
- TA: {count, plural, =0{தொடர் நாட்கள் இன்னும் தொடங்கவில்லை} =1{தொடர்ந்து {count} நாள்} other{தொடர்ந்து {count} நாட்கள்}}
- In a row comes first

**5. `todaySkillReviseBody`**

- EN: Revise {count, plural, =1{the 1 word} other{all {count} words}} you know in it? Every answer counts: a miss brings a word back sooner, a right one pushes it a little further out.
- TA: இதில் உங்களுக்குத் தெரிந்த {count, plural, =1{{count} வார்த்தையைத்} other{{count} வார்த்தைகளையும்}} திருப்பிப் பார்க்கலாமா? ஒவ்வொரு பதிலும் கணக்கில் வரும்: தவறினால் வார்த்தை சீக்கிரம் திரும்ப வரும், சரியென்றால் கொஞ்சம் தாமதமாக வரும்.
- The case ending goes on the noun inside the branch

**6. `todayDailyCatchingUpPlan`**

- EN: {reviews, plural, =1{1 review} other{{reviews} reviews}}, about {minutes} min. At {goal} min a day you will catch up in {days, plural, =1{1 day} other{{days} days}}.
- TA: திருப்புதல் பாக்கி: {reviews, plural, =1{{reviews} கார்டு} other{{reviews} கார்டுகள்}}, சுமார் {minutes} நிமிடம் ஆகும். தினமும் {goal} நிமிடம் செய்தால் {days, plural, =1{{days} நாளில்} other{{days} நாட்களில்}} எல்லாம் முடிந்துவிடும்.
- Two sentences, each short

**7. `minutesCards`**

- EN: About {cards} cards a day, at {seconds} seconds a card. Reviews come first; some new words always fit.
- TA: ஒரு கார்டுக்கு {seconds} விநாடி என்றால், தினமும் சுமார் {cards} கார்டுகள். முதலில் திருப்புதல்; ஆனாலும் சில புதிய வார்த்தைகள் தினமும் இருக்கும்.
- The condition moves to the front

**8. `pathLevelA1`**

- EN: Introduce yourself, ask about people and places
- TA: உங்களை அறிமுகப்படுத்துவது, மனிதர்கள், இடங்கள் பற்றிக் கேட்பது
- A list of abilities: verbal nouns, no full stop

**9. `unitSentencesNote`**

- EN: A sentence opens when its words and rules are known. Reviews never wait.
- TA: ஒரு வாக்கியத்தின் வார்த்தைகளும் விதிகளும் தெரிந்த பிறகு அது திறக்கும். திருப்புதல் அதற்காக நிற்காது.
- Reviews do not wait: recast, because a thing cannot wait

**10. `deckUnreviewed`**

- EN: No {language} speaker has checked this deck yet. If you speak {language}, please report any mistake you find.
- TA: {language} மொழி தெரிந்த யாரும் இந்த டெக்கை இன்னும் சரிபார்க்கவில்லை. உங்களுக்கு {language} தெரிந்தால், தவறைக் கண்டதும் தெரிவியுங்கள்.
- The word for language stands after the hole and takes the ending

**11. `drillTypeLatin`**

- EN: Type it in Latin letters, e.g. {example}
- TA: ஆங்கில எழுத்தில் எழுதுங்கள், எ.கா. {example}
- Field label, no full stop

**12. `drillUnheardNoMatch`**

- EN: Didn’t catch that. Say it again.
- TA: புரியவில்லை. இன்னொரு முறை சொல்லுங்கள்.
- Spoken and short

**13. `drillUnheardPermission`**

- EN: Fluenough can’t use the microphone. Allow it in your phone’s settings, under Apps, Fluenough, Permissions.
- TA: Fluenough செயலியால் மைக்ரோஃபோனைப் பயன்படுத்த முடியவில்லை. ஃபோன் அமைப்புகளில் ஆப்ஸ், Fluenough, அனுமதிகள் என்று சென்று மைக்ரோஃபோனை அனுமதியுங்கள்.
- The phone's own menu names; check them on a phone

**14. `feedbackTypo`**

- EN: Almost. Did you mean {answer}?
- TA: கிட்டத்தட்ட சரி. {answer} என்று எழுத நினைத்தீர்களா?
- The hole stands bare

**15. `rateInterval`**

- EN: {days, plural, =0{today} =1{1 day} other{{days} days}}
- TA: {days, plural, =0{இன்று} =1{{days} நாள்} other{{days} நாட்கள்}}
- Under a narrow button

**16. `leechesIntro`**

- EN: {count, plural, =1{Cards missed once or more.} other{Cards missed {count} or more times.}} Drilling them harder rarely helps: read the note, then reset or set them aside.
- TA: {count, plural, =1{குறைந்தது {count} முறை தவறிய கார்டுகள்.} other{குறைந்தது {count} முறை தவறிய கார்டுகள்.}} அதையே திரும்பத் திரும்பச் செய்வதால் பெரிய பலன் இல்லை: குறிப்பைப் படியுங்கள், பிறகு முதலிலிருந்து தொடங்குங்கள் அல்லது ஒதுக்கி வையுங்கள்.
- The names of the two actions match their buttons

**17. `onboardingWelcomeBody`**

- EN: Learn the basics of a new language with drills that come back just before you’d forget them.
- TA: புதிய மொழியின் அடிப்படைகளைக் கற்றுக்கொள்ளுங்கள். வார்த்தைகள் மறந்துபோகும் நேரம் பார்த்து மீண்டும் வரும்.
- First line a new user reads: keep it plain

**18. `onboardingTourReviewsBody`**

- EN: Cards you know wait longer each time, cards you miss come back sooner, and Today shows what’s due.
- TA: தெரிந்த கார்டுகள் ஒவ்வொரு முறையும் தாமதமாகத் திரும்ப வரும்; தவறியவை சீக்கிரம் வரும். எவை பாக்கி என்பதை “இன்று” பக்கத்தில் பார்க்கலாம்.
- The tab's name in quotes, exactly as on the tab

**19. `settingsAdjustHelp`**

- EN: Fits your reviews to how well you remember each skill. Worked out on this phone from your answers. Nothing is sent anywhere.
- TA: ஒவ்வொரு திறனிலும் உங்களுக்கு எவ்வளவு நினைவிருக்கிறது என்பதைப் பொறுத்துத் திருப்புதல் நாட்கள் அமையும். இந்தக் கணக்கு உங்கள் பதில்களை வைத்து இந்த ஃபோனிலேயே நடக்கிறது. எதுவும் எங்கும் அனுப்பப்படாது.
- Three plain facts, in order

**20. `paceComesBack`**

- EN: A {mode, select, recognition{seen word} production{written word} listening{heard word} speaking{spoken word} grammarUnderstood{form's meaning} grammar{form} reading{passage question} readScript{letter you read} writeScript{letter you write} other{word}} you get right comes back in {days, plural, =1{1 day} other{{days} days}}, not {was}.
- TA: {mode, select, recognition{பார்த்த வார்த்தை} production{எழுதிய வார்த்தை} listening{கேட்ட வார்த்தை} speaking{பேசிய வார்த்தை} grammarUnderstood{வடிவத்தின் அர்த்தம்} grammar{வடிவம்} reading{பத்திக் கேள்வி} readScript{படித்த எழுத்து} writeScript{எழுதிய எழுத்து} other{வார்த்தை}} சரியாக இருந்தால், இனி {days, plural, =1{{days} நாளில்} other{{days} நாட்களில்}} திரும்ப வரும், {was} அல்ல.
- Select fragments are bare nouns; the frame must agree with every one of them

**21. `deckDownloadsRemoveBody`**

- EN: Its decks are deleted from this phone, and it leaves the languages you learn. Your progress is kept, and comes back if you download {language} again.
- TA: இதன் டெக்குகள் இந்த ஃபோனிலிருந்து போய்விடும், நீங்கள் கற்கும் மொழிகளிலும் இது இருக்காது. உங்கள் முன்னேற்றம் அப்படியே இருக்கும்; {language} மொழியை மீண்டும் டவுன்லோடு செய்தால் திரும்பக் கிடைக்கும்.
- Uses remove, not delete: progress is kept

**22. `languagesToastSkill`**

- EN: {name}: {state, select, learn{you’re learning {skill}} know{you already know {skill}} other{not learning {skill} now}}
- TA: {name}: {state, select, learn{கற்கிறீர்கள் ({skill})} know{ஏற்கெனவே தெரியும் ({skill})} other{இப்போது கற்கவில்லை ({skill})}}
- The phrase keys must fit this frame: see section 3

**23. `reviewGuideRulesMeaning`**

- EN: The meaning never changes. You may say a card better: a more common word, another register, a correct spelling. You may not make it say something else: “Good morning” never becomes “goodbye”.
- TA: அர்த்தம் ஒருபோதும் மாறாது. அதையே இன்னும் நன்றாகச் சொல்லலாம்: அதிகம் புழங்கும் வார்த்தை, வேறு பேசும் விதம், சரியான ஸ்பெல்லிங். ஆனால் அர்த்தம் மாறும்படி எழுதக் கூடாது: “Good morning” ஒருபோதும் “goodbye” ஆகாது.
- English examples stay in English

**24. `reviewWaitingCardsLeft`**

- EN: {count, plural, =0{Every card checked: sign it off} =1{1 card left to check} other{{count} cards left to check}}
- TA: {count, plural, =0{எல்லா கார்டுகளும் பார்த்தாயிற்று: சரிபார்ப்பை முடியுங்கள்} =1{இன்னும் {count} கார்டைச் சரிபார்க்க வேண்டும்} other{இன்னும் {count} கார்டுகளைச் சரிபார்க்க வேண்டும்}}
- Reviewer's words, never the learner's

**25. `reviewThanksBy`**

- EN: {count, plural, =0{Checked by {code}} =1{Checked by {code} and 1 other} other{Checked by {code} and {count} others}}
- TA: {count, plural, =0{சரிபார்த்தவர்: {code}} =1{சரிபார்த்தவர்கள்: {code}, இன்னும் ஒருவர்} other{சரிபார்த்தவர்கள்: {code}, இன்னும் {count} பேர்}}
- People are counted with their own word

**26. `reviewOffensiveWhyUnderstand`**

- EN: Fluenough teaches them so that learners understand abuse when they hear it, and never say a word without knowing what it means. Learners only ever recognise them: they are never asked to type or say one.
- TA: யாராவது திட்டினால் கற்பவருக்குப் புரிய வேண்டும், அர்த்தம் தெரியாமல் அவரே சொல்லிவிடவும் கூடாது: அதற்காகத்தான் Fluenough இவற்றைக் கற்றுத்தருகிறது. இந்த வார்த்தைகளை அடையாளம் கண்டால் போதும்: எழுதவோ சொல்லவோ ஒருபோதும் கேட்காது.
- The reason first, then what the app does

**27. `privateRetiredBody`**

- EN: When an update drops a card, its id is retired: {now} now{earlier, plural, =0{} other{, {earlier} from earlier revisions}}. Your history on it stays. No later revision may give a retired id to a different card; the app refuses that file, so old progress never lands on the wrong card.
- TA: அப்டேட்டில் ஒரு கார்டு நீங்கினால் அதன் id கைவிடப்படும்: இப்போது {now}{earlier, plural, =0{} other{, முந்தைய திருத்தங்களில் {earlier}}}. அந்தக் கார்டுக்கு நீங்கள் தந்த பதில்கள் அப்படியே இருக்கும். கைவிட்ட id-ஐ அடுத்து வரும் எந்தத் திருத்தமும் வேறு கார்டுக்குத் தர முடியாது; தந்தால் செயலி அந்த ஃபைலை ஏற்காது. அதனால் பழைய முன்னேற்றம் ஒருபோதும் தவறான கார்டுக்குப் போகாது.
- The empty =0 branch is kept

**28. `speechOnlineAlertBody`**

- EN: Your phone can’t recognise {language} offline, so speaking questions are skipped. On the Voices page you can allow online recognition, which sends what you say to your phone’s speech service.
- TA: உங்கள் ஃபோனால் {language} மொழியை ஆஃப்லைனில் புரிந்துகொள்ள முடியாது. அதனால் பேசும் கேள்விகள் வராது. “குரல்கள்” பக்கத்தில் ஆன்லைனில் புரிந்துகொள்ள அனுமதிக்கலாம்; அப்போது நீங்கள் பேசுவது உங்கள் ஃபோனின் ஸ்பீச் சர்வீஸுக்குப் போகும்.
- The page name is the settingsVoices label

**29. `searchTaughtIn`**

- EN: In {deck} and {count, plural, one{1 more deck} other{{count} more decks}}
- TA: {deck} டெக்கிலும் வேறு {count, plural, one{{count} டெக்கிலும்} other{{count} டெக்குகளிலும்}}
- The English literal 1 becomes {count}

**30. `nativeChoiceTitle`**

- EN: Learn {language} from
- TA: எந்த மொழி வழியாக {language} கற்கிறீர்கள்?
- A question, not a calque of from

## 12. For a native speaker to check, most important first

1. **டவுன்லோடு, அப்டேட், டெலிட்** against பதிவிறக்கம், புதுப்பிப்பு, அழி. The Tamil words are on many phones and nobody would misread them; the loans follow the owner's brief. If the loans feel cheap, change these three everywhere.
2. **வார்த்தை** against சொல் for word. சொல் is shorter and many editors prefer it.
3. **Bare stems on buttons, -ுங்கள் in sentences.** Standard in Tamil apps, but the mix should feel polite.
4. **பாக்கி** for due: natural in speech; does it look careless in writing, or like money owed?
5. **திருப்புதல் / திருப்பிப் பாருங்கள்** for review. School Tamil of Tamil Nadu; Sri Lankan readers say மீட்டல்.
6. **ஆங்கில எழுத்தில்** for reading and Latin letters. Loose, since jānā is not English.
7. **கெட்ட வார்த்தை** for offensive word: clear, but is it childish on the reviewer's rating page?
8. **மறந்தேன் / கஷ்டம் / தெரிந்தது / சுலபம்** as the four rating buttons, and whether they fit.
9. **எழுத்துமுறை** for script, long for a tile.
10. **நடுப்பால்** for neuter: Tamil grammar has no such gender, and the usual old term is offensive.
11. Android's own Tamil for text-to-speech, permissions and speech recognition; **AI கேட்பவர்**, a coined name.

## 13. Before handing in

1. Same keys as `app_en.arb`; `"@@locale": "ta"`, `appTitle` Fluenough, `localeOwnName` தமிழ், `localeOwnIso639_3` tam.
2. Same placeholders in every message, braces balanced, `select` codes untouched.
3. Search for ௦-௯, தயவுசெய்து, தங்கள், a word ending in வும் used as a request, உடைய, ப்பட்டுள்ளது, ஆப்பி, எழுத்துக்கள், and a literal 1 inside `one{` or `=1{`. Each hit needs a reason or a fix.
4. Look at every -ஐ and -க்கு ending: is the next consonant doubled, and is it not doubled before a hole?
5. Read ten random lines aloud. If one sounds like a government notice, rewrite it.
