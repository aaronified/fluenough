# Hindi style sheet for the Fluenough interface

For whoever writes `app_hi.arb`. Its companion is `terms.md`, which says what each English term means in this app. The glossary below is binding: one term, one word, everywhere. When you doubt a line, render it by this sheet and list the key in your report; do not fork a term.

The aim is spoken standard Hindi: what a good Indian consumer app says, not what a government form says. The words come from judgement, not from a corpus or a native reader. The spelling follows the project's own Hindustani decks (`decks/hi`), which were counted: हाँ 211 against हां 4, यहाँ 86 against यहां 1, जाएँ 26 against जाएं 0, हिंदी 115 against हिन्दी 6, ज़्यादा 68.

## 1. Register

- **आप, with the pronoun mostly dropped.** The verb carries it: करें, चुनें, देखें. Keep आपका/आपकी only where yours is contrasted (आपका जवाब beside सही जवाब) or the line is unclear without it. Never तुम or तू.
- **Commands end in -एँ/-ें**: चुनें, सुनें, हटाएँ, आगे बढ़ें. Not चुनिए, not चुनो, not चुनना है, and never कृपया.
- **No office Hindi.** Banned unless quoted: कृपया, चयन करें, उपयोगकर्ता, उपयोग करें, प्रदर्शित, संपादित, सहेजें, रद्द किया गया है, उपलब्ध नहीं है, विफल, त्रुटि, पुनः, प्रयास, प्राप्त, हेतु, द्वारा, तथा, एवं, स्वचालित, पुनर्स्थापित, अद्यतन, अधिसूचना, अनुस्मारक. If a line could hang in a government office, rewrite it. In their place: चुनें, आप, इस्तेमाल करें, दिखता है, बदलें, सेव करें, रद्द करें, नहीं है, नहीं हो पाया, गड़बड़, फिर से, कोशिश, मिला, के लिए, ने, और, अपने-आप, रीस्टोर, अपडेट, नोटिफ़िकेशन, रिमाइंडर.
- **No street Hindi either.** No यार, no मस्त, no English word where Hindi has the plain everyday one (सवाल, जवाब, मतलब, शब्द, गलत).
- **The app speaks to the reader.** English buttons in the reader's voice turn round: Find my level is अपना लेवल जानें, Adjust to me is अपने हिसाब से सेट करें. मेरा/मुझे only in the reader's own answers.
- **No please, no apology, no praise.** An error says what happened, then what to do.

### Never guess the learner's gender

This is the commonest fault in Hindi apps. समझ गया, भूल गया, सीख रहे हैं, करना चाहते हैं all take a gender. Write round it:

| Instead of | Write | Why it works |
|---|---|---|
| समझ गया / समझ गई (Got it) | ठीक है | no verb |
| भूल गया / भूल गई (Again) | याद नहीं | no verb |
| मैं जानता हूँ (I know it) | मुझे आता है / पता है | agrees with the thing |
| आप सीख रहे हैं (Learning) | सीखना जारी है | verbal noun |
| आप सीखना चाहते हैं | क्या सीखना है? | -ना है |
| आप भूलने वाले होते हैं | भूलने से ठीक पहले | |
| आप कर सकते हैं | …किया जा सकता है, or just the command | |
| आप सीखेंगे | सीखने को मिलेगा, or a command | |
| आपने … दिया/दी/दिए | keep: the past with ने agrees with the object | already neutral |

Use the masculine-honorific plural (आप … सकते हैं) only when every neutral wording is clumsy, and list the key. For other people use the respectful plural: जाँचने वाले, बोलने वाले.

## 2. Orthography

| Rule | Write | Not |
|---|---|---|
| Chandrabindu where nothing stands above the headline | हाँ, यहाँ, पाँच, जाँच, आएँ, हटाएँ, भाषाएँ | हां, यहां, पांच, हटाएं |
| Anusvara where a sign stands above the headline | में, नहीं, हैं, करें, चुनें, क्यों | मेँ, नहीँ |
| Anusvara for a nasal before a consonant | हिंदी, संयुक्त, इंस्टॉल, रिमाइंडर, अंत | हिन्दी, इन्स्टॉल, रिमाइन्डर |
| Nukta on ज़ and फ़, always | फ़ोन, फ़ाइल, फ़ॉन्ट, ज़्यादा, सिर्फ़, आवाज़, रोज़ | फोन, ज्यादा, सिर्फ |
| No nukta on क, ख, ग | गलत, वक्त, खाली, खुद, बाकी, गाली | ग़लत, वक़्त, ख़ाली |
| ऑ in English loans | ऑफ़लाइन, ऑनलाइन, इंस्टॉल, टॉपिक | आफलाइन, टापिक |
| -ए, not -ये | गए, नए, चाहिए, लिए, आएगा | गये, नये, चाहिये |
| Postpositions apart from nouns, joined to pronouns | शब्द का, Fluenough में; आपका, इसमें, उसने | शब्दका, आप का |
| ऐप | ऐप | एप, ऐप्प, एप्लिकेशन |
| Fixed spellings | वर्शन, सेटिंग, लाइसेंस, बैकअप, लिपि, ठीक, छह | वर्ज़न, सेटिंग्स, लिपी, छः |

- `और` for and; `या` for or. Not तथा, एवं, अथवा.
- **ः is not a colon.** Use the ASCII `:`. The two look alike and a screen reader reads ः as a sound.
- **Save as NFC.** In NFC the nukta letters are two code points (ज + ़, फ + ़, ड + ़, ढ + ़). A keyboard may type the single code points U+095B, U+095E, U+095C, U+095D: normalise, or search and tests will not match.

## 3. Sentences

1. Verb last; restructure, do not reorder the English.
2. Condition first, with तो: `If …, then …` becomes `… हो, तो …`.
3. Two short sentences beat one long one. Avoid chains of जो कि and जिसके.
4. A plain verb beats noun + करना: बदलें, not परिवर्तन करें; हटाएँ; दिखाएँ.
5. Failure is **नहीं हो पाया / नहीं खुला / नहीं मिला**: डाउनलोड नहीं हो पाया. Not विफल रहा, not असफल.
6. In progress is **हो रहा है…**: डाउनलोड हो रहा है…, चेक हो रहा है…. Done is **हो गया**: सेव हो गया, कॉपी हो गया.
7. A destructive question names the act and the button repeats it: `{language} हटाएँ?`, button हटाएँ.
8. Use passive or जाता है sparingly: only when who does it does not matter (कहीं कुछ नहीं भेजा जाता).
9. A loan takes Hindi grammar: डेकों में, कार्डों का, फ़ाइलें, स्किलों में. Never an English plural (कार्ड्स, डेक्स, सेटिंग्स).

### Gender of the loanwords (agreement is where translations break)

- **Masculine:** डेक, कार्ड, कोर्स, सिलेबस, सेशन, लेवल, टॉपिक, टैग, नोट, सेट, बैज, टेस्ट, रिवीज़न, फ़ैक्ट, पैसेज, फ़ॉन्ट, फ़ोन, ऐप, माइक, डाउनलोड, अपडेट, वर्शन, बैकअप, लिंक, लॉग, लाइसेंस, रिमाइंडर, नोटिफ़िकेशन, इंटरनेट, साउंड, जवाब, सवाल, शब्द, वाक्य, वाक्यांश, नियम, रूप, अक्षर, मतलब.
- **Feminine:** यूनिट, स्किल, प्रैक्टिस, प्रोग्रेस, सिचुएशन, शीट, फ़ाइल, प्रोफ़ाइल, सेटिंग, थीम, डिक्शनरी, रिकॉर्डिंग, रिपोर्ट, एक्टिविटी, टेबल (of forms), आवाज़, भाषा, लिपि, ध्वनि, तस्वीर, जाँच, गलती, कहावत, स्पेलिंग, id.
- So नया डेक but नई यूनिट; आपका लेवल but आपकी प्रोग्रेस; {language} आती है (every language is feminine).

### Holes

Hindi postpositions are separate words, so `{language} का कोर्स`, `{language} में`, `{deck} से` are all safe even when the hole holds a Latin name such as Hindustani. Three traps remain:

- **`{skill}` holds an infinitive** (बोलना, पढ़ना). Before a postposition it would have to become बोलने, so never write `{skill} में` or `{skill} का`. Put it first with a colon, or make it the object: `{skill}: कुछ बाकी नहीं`; `{skill}: किस यूनिट से शुरू करें`; `{skill} सीखना है`.
- **`{name}`, `{deck}`, `{title}` have no known gender.** Do not hang an agreeing verb or adjective on a bare hole: not `{name} जुड़ गया`, but `{name} को जोड़ दिया गया` or `जोड़ दिया: {name}`. After को the verb is always masculine singular. `{language}` is always feminine and may agree: `{language} जुड़ गई`.
- **`{native}` and `{language}` swap order** in "X from Y": `{native} से {language}` (हिंदी से तेलुगु), the title pattern every Indian language book uses.

Text dropped into other strings (`scriptName`, `languagesToastPhrase…`, `select` branches) is a bare noun or infinitive, without लिपि and without a postposition; the frame supplies those. All branches of one `select` must share gender and number, or the frame must not agree with them.

## 4. Loanwords

**The test: what would an ordinary Hindi speaker say to a friend about their phone or their class?** If that is an English word, write the English word in Devanagari. If it is a plain Hindi or Urdu-origin word, write that. A pure Sanskrit coinage nobody says is the worst of the three. School words everyone met in class (व्याकरण, संज्ञा, पर्यायवाची, उच्चारण) are fine.

- **English, in Devanagari:** डेक, कार्ड, कोर्स, सिलेबस, यूनिट, सेशन, लेवल, टॉपिक, टैग, नोट, सेट, स्किल, बैज, टेस्ट, प्रैक्टिस, रिवीज़न, प्रोग्रेस, फ़ैक्ट, पैसेज, सिचुएशन, शीट, टेबल, डिक्शनरी, प्रोफ़ाइल, सेटिंग, थीम, फ़ॉन्ट, माइक, साउंड, रिकॉर्डिंग, डाउनलोड, इंस्टॉल, अपडेट, वर्शन, बैकअप, रीस्टोर, इंपोर्ट, एक्सपोर्ट, डिलीट, फ़ाइल, लिंक, सेव, कॉपी, पेस्ट, शेयर, ब्राउज़र, सर्वर, इंटरनेट, ऑनलाइन, ऑफ़लाइन, रिमाइंडर, नोटिफ़िकेशन, लाइसेंस, रिपोर्ट, प्राइवेट, टैप, स्वाइप, लॉक, चेक, फ़ोन, ऐप.
- **Hindi, never the loan:** शब्द, वाक्य, मतलब, सवाल, जवाब, नियम, व्याकरण, लिपि, अक्षर, उच्चारण, उदाहरण, तस्वीर, आवाज़, भाषा, बोली, याद, सही, गलत, नया, आसान, मुश्किल, कहावत, संस्कृति, गाना, फ़िल्म, किताब, रोज़, मिनट, घंटा, दिन.
- **Latin script:** Fluenough, IPA, PIN, A1, A2, B1, AI, id, KB, MB, GitHub, Google Drive, Dropbox, Android, Wiktionary, Tatoeba, HeliBoard, F-Droid, UPI, licence names, file extensions, search tokens (`kind:`, `status:`), reviewer codes, addresses. Postpositions follow after a space, no hyphen: GitHub पर, B1 तक.
- Phone settings are named as Android names them in Hindi. Where the name is not certain, give the English in brackets once, as for text-to-speech below.

## 5. Digits and formatting

- **Western digits, 0-9**, everywhere, never ०-९. CLDR's default for `hi` is already Western, so `NumberFormat` and `DateFormat` should agree without a code change (from knowledge, not from a run). Large numbers will group the Indian way: 1,62,043.
- `{percent}%`, no space. A range in prose is `5 से 20 मिनट`.
- Units: मिनट, घंटे, दिन, सेकंड; हफ़्ते for wk (`{weeks} हफ़्ते`). `{rate}×` and `{count}×` stay.
- BCE is ई.पू. and c. is लगभग, both before the year.

## 6. Punctuation

- **।** ends every sentence that has a full stop in English, with no space before it and one after. Labels, chips, headings and hints that have none in English get none.
- After a line that ends in Latin text or a hole, still ।: `{file} सेव हो गई।`
- `?` `!` `,` as in English. Curly quotes “ ”. One-character ellipsis `…`.
- Keep `·`, `›`, `→`, `+`, `•` and line breaks where the English has them.
- No em dash: a comma, a colon or a new sentence. A hyphen joins pairs: धीरे-धीरे, बार-बार, मिलता-जुलता.
- A button or screen named in a sentence stands in “ ” and must be exactly that key's own text: “आज” में, “डेक के अपडेट चेक करें” पर टैप करने से.

## 7. Plurals

- CLDR gives Hindi two cardinal categories: `one` covers **0 and 1** (and fractions between them), `other` the rest.
- **A literal 1, or the word एक, inside `one{}` or `=1{}` is a bug.** Flutter's generator folds `=1` into the `one` slot, so with no `=0` branch a count of 0 would read "1 कार्ड" (from knowledge of `gen_l10n` and `intl`, not from a run). Always write `{count}`.
- Keep the branches the English has, an empty `=0{}` too; do not add an `=0` the English lacks.
- Masculine words ending in a consonant do not change after a number: 1 कार्ड, 5 कार्ड; the same for शब्द, वाक्य, नियम, अक्षर, जवाब, सवाल, दिन, मिनट, डेक, टॉपिक, बैज. यूनिट, स्किल and सिचुएशन also stay unchanged. These do change: घंटा/घंटे, हफ़्ता/हफ़्ते, भाषा/भाषाएँ, तस्वीर/तस्वीरें, फ़ाइल/फ़ाइलें, लिपि/लिपियाँ, गलती/गलतियाँ, आवाज़/आवाज़ें. रिकॉर्डिंग stays as it is.
- **Even when the noun is the same, the verb and adjective are not:** 1 कार्ड बाकी है, 5 कार्ड बाकी हैं; 1 कार्ड दोहराना है, 5 कार्ड दोहराने हैं; 1 नया शब्द, 5 नए शब्द. Put the whole agreeing stretch inside the branch.
- After a number and before a postposition use the plain form: 3 दिन में, 5 कार्ड में. Not 3 दिनों में.
- `select` codes stay in English.

## 8. Length at 1.4x text

Devanagari needs extra height for signs above and below, and matras add little width. Count visible clusters (अक्षर), not code points: प्रैक्टिस is 3, सिचुएशन is 5. Hindi grows mainly through करें, और and postpositions.

| Slot | Aim |
|---|---|
| Bottom tabs | one word, 4 clusters: आज, डेक, शब्द, प्रोग्रेस, सेटिंग |
| Rating buttons (four in a row) | 4 or 5 clusters: याद नहीं, मुश्किल, ठीक, आसान |
| Skill pills, chips, badges | one word, two at most, 6 clusters |
| Icon hints | one word: सुनें, रोकें, जोड़ें, हटाएँ |
| Buttons | one or two words, 8 clusters |
| Row titles | 3 words |
| Subtitles | one line, about 32 clusters |
| Sentences | no longer than the English |

To cut: drop आपका, अपना, यह, है at the end of a status; drop करें where people say the bare noun (सेव, कॉपी, शेयर, डाउनलोड, अपडेट, इंस्टॉल). Do not abbreviate: Hindi abbreviations are unreadable. Screen-reader strings are full phrases and not bound by this.

**Buttons:** Back वापस, Cancel रद्द करें, Close बंद करें, Continue आगे बढ़ें, Next आगे, Done हो गया, Got it ठीक है, Keep रहने दें, Keep going और करें, Not now अभी नहीं, Later बाद में, Undo वापस लें, Try again फिर से कोशिश करें, Save सेव करें, Start शुरू करें, Skip छोड़ें, Add जोड़ें, Edit बदलें, Change बदलें, Choose चुनें, Clear साफ़ करें, Open खोलें, Show दिखाएँ, Hide छिपाएँ, Show fewer कम दिखाएँ, More और, Less कम, Yes हाँ, No नहीं, Default सामान्य, Info जानकारी, Send भेजें.

**Tabs:** Today आज, Decks डेक, Words शब्द, Progress प्रोग्रेस, Settings सेटिंग.

## 9. Words English shares and Hindi must split

| English | Senses here | Hindi |
|---|---|---|
| review | meeting a due card again / one logged answer / a volunteer checking a deck | रिवीज़न, दोहराएँ / जवाब / जाँच |
| check | submit an answer / look over a card / look for updates / short level test | चेक करें / जाँचें / अपडेट चेक करें / छोटा टेस्ट |
| reading | the word in Latin letters / the skill / a passage | रोमन स्पेलिंग / पढ़ना / पैसेज |
| sound | a speech sound / the phone's audio | ध्वनि / साउंड |
| voice | the phone's voice for a language | आवाज़ |
| theme | a deck's subject / colours | विषय / थीम |
| reset | a card to new / settings to defaults | शुरू से सीखें / पहले जैसा करें |
| remove, delete, clear | off the phone / destroyed / empty a field or log | हटाएँ / डिलीट करें / साफ़ करें |
| Start | a button / a badge name | शुरू करें / शुरुआत |
| known | this word is in memory / I know this language or skill | याद / आता है, आती है |
| version, revision | the app / a private package | वर्शन / संस्करण. Never रिवीज़न for a package |
| right | an answer / a direction | सही / दायाँ |
| script | a writing system, always | लिपि |

On purpose, one Hindi word serves two English ones: बाकी for due, waiting and left; रोमन स्पेलिंग for reading and transliteration; बैज for badge and achievement; प्रैक्टिस for practice and drill; तस्वीर for picture and image. Where due and left meet on one screen, say दोहराना बाकी in full.

**रिवीज़न or दोहराना?** One term, two shapes. The noun, and "review" with no object, is रिवीज़न (आज का रिवीज़न, रिवीज़न करें). With an object, or alone on a button, it is दोहराएँ (3 कार्ड दोहराने हैं; button दोहराएँ). Never पुनरावृत्ति, समीक्षा or रिव्यू.

**कौन-सा याद, कौन-सा आता?** A word, letter, rule or card is याद. A language or a skill आती/आता है. The four card states side by side: नया, सीखना जारी, याद, सीख लिया.

## 10. Technical names

Sound names for the IPA keyboard (about 180 keys, `ipaSymbol…`) are composed from one fixed set in the English order of features. Here exact terms are right.

- Vowels: close संवृत, near-close लगभग संवृत, close-mid अर्धसंवृत, mid मध्य-ऊँचाई, open-mid अर्धविवृत, near-open लगभग विवृत, open विवृत; front अग्र, central केंद्रीय, back पश्च; rounded गोलित, unrounded अगोलित; vowel स्वर.
- Voice and breath: voiced सघोष, voiceless अघोष, aspirated महाप्राण, breathy श्वासयुक्त, creaky काकलरंजित, nasalised अनुनासिक.
- Place: bilabial द्वयोष्ठ्य, labiodental दंतोष्ठ्य, dental दंत्य, alveolar वर्त्स्य, postalveolar पश्चवर्त्स्य, retroflex मूर्धन्य, palatal तालव्य, velar कंठ्य, uvular अलिजिह्वीय, pharyngeal ग्रसनीय, epiglottal कंठच्छदीय, glottal काकल्य.
- Manner: plosive स्पर्श, nasal नासिक्य, trill लुंठित, tap or flap उत्क्षिप्त, fricative संघर्षी, lateral पार्श्विक, approximant अंतस्थ, click क्लिक, implosive अंतःस्फोटी, ejective बहिःस्फोटी.
- Tone सुर, stress बलाघात, long दीर्घ, syllable शब्दांश (not अक्षर, which is a letter here).
- ɖ is सघोष मूर्धन्य स्पर्श; i is संवृत अग्र अगोलित स्वर.

Grammar names (school Hindi first): noun संज्ञा, verb क्रिया, adjective विशेषण, adverb क्रियाविशेषण, pronoun सर्वनाम, postposition परसर्ग, preposition पूर्वसर्ग, conjunction समुच्चयबोधक, interjection विस्मयादिबोधक, numeral संख्या, particle निपात, article आर्टिकल; masculine पुल्लिंग, feminine स्त्रीलिंग, neuter नपुंसकलिंग; plural बहुवचन, oblique तिर्यक रूप; past tense भूतकाल, future tense भविष्यकाल, passive कर्मवाच्य, causative प्रेरणार्थक क्रिया, compound verbs संयुक्त क्रियाएँ, commands आज्ञा वाले वाक्य, if clauses अगर वाले वाक्य, relative clauses जो-वह वाले वाक्य, even if फिर भी वाले वाक्य, reported speech किसी की कही बात.

## 11. Glossary

Every term of `terms.md`, in the same order. A slash separates forms or senses in the order of the English.

### The course and its parts

| English | Hindi | Why, and what is rejected |
|---|---|---|
| course | **कोर्स** | Not पाठ्यक्रम |
| path | **सिलेबस** | What a student calls the ordered list of what is to be covered: सिलेबस का 30%, सिलेबस में A1 तक. Not पथ (bookish), not रास्ता (a road), not पाथ |
| unit | **यूनिट** | Feminine. Not इकाई |
| deck | **डेक** | Not गड्डी (playing cards) |
| card | **कार्ड** | Plural कार्ड, oblique कार्डों |
| lesson | **पाठ** | आज का पाठ. The school word; लेसन is equally common, but do not mix |
| session | **सेशन** | Not सत्र |
| theme (of a deck) | **विषय** | थीम is kept for colours |
| topic | **टॉपिक** | विषय is taken by theme |
| section / kind of deck | **तरह; label: टाइप** | दूसरी तरह के नतीजे. Not प्रकार, not श्रेणी |
| milestone (nothing is named so on screen) | **पड़ाव** | Earned is मिला: {date} को मिला |
| beyond the course | **कोर्स के आगे** |  |
| coming / upcoming | **आने वाला / आने वाली** | Agrees: आने वाली यूनिट. Not आगामी |
| feature incoming | **जल्द आ रहा है** | Badge: जल्द आएगा |
| situation | **सिचुएशन** | Title and noun. In running text, where it fits, कहाँ क्या बोलें. Not परिस्थिति or स्थिति (state of affairs) |
| sheet (of a situation) | **शीट** | Feminine |
| phrasebook | **काम की बातें** | Useful things to say. Not वाक्यांश-पुस्तिका |

### What a card holds

| English | Hindi | Why, and what is rejected |
|---|---|---|
| word | **शब्द** |  |
| phrase | **वाक्यांश** | Every Hindi pupil met it (वाक्यांश के लिए एक शब्द). Not जुमला (now an empty promise) |
| sentence | **वाक्य** |  |
| meaning | **मतलब** | Not अर्थ (bookish). Fits कार्ड का मतलब as well as मतलब चुनें |
| meaning, other / sense | **दूसरा मतलब / दूसरे मतलब** |  |
| reading (of a word) | **रोमन स्पेलिंग** | Not पठन, not उच्चारण (that is the IPA line) |
| transliteration | **रोमन स्पेलिंग** | One word for both. Not लिप्यंतरण |
| Latin letters | **रोमन अक्षर** | रोमन अक्षरों में लिखें. Not लैटिन |
| pronunciation | **उच्चारण** |  |
| IPA | **IPA** | Latin, always |
| sound (of speech) | **ध्वनि** | School grammar. Not आवाज़, which is voice |
| sound (audio) | **साउंड** | साउंड चालू, साउंड बंद. Not ध्वनि, not आवाज़ |
| minimal pair / phonemic contrast | **मिलती-जुलती ध्वनियाँ** | Not न्यूनतम युग्म |
| note | **नोट** | Not टिप्पणी |
| example | **उदाहरण** |  |
| tag | **टैग** |  |
| base word | **मूल शब्द** |  |
| form (of a word) | **रूप** | शब्द का रूप |
| rule | **नियम** |  |
| table (of forms), cell | **टेबल, बॉक्स** | Not तालिका. A cell is never खाना, which beside टेबल reads as dinner |
| picture | **तस्वीर** | Not चित्र, not छवि |
| recording | **रिकॉर्डिंग** | Your take: आपकी रिकॉर्डिंग |
| fact | **फ़ैक्ट** | आज का फ़ैक्ट. Not तथ्य (a court's word) |
| set | **सेट** |  |
| register | **लहजा** | Not रजिस्टर (a notebook) |
| gender (grammar) | **लिंग** | पुल्लिंग, स्त्रीलिंग, नपुंसकलिंग |

### Scripts

| English | Hindi | Why, and what is rejected |
|---|---|---|
| script | **लिपि** | Not स्क्रिप्ट (a film's or code) |
| letter | **अक्षर** | Not वर्ण |
| joined letters / conjunct | **जुड़े हुए अक्षर** | संयुक्ताक्षर only where the exact term matters |
| font | **फ़ॉन्ट** |  |

### Skills and activities

| English | Hindi | Why, and what is rejected |
|---|---|---|
| skill | **स्किल** | Feminine: हर स्किल, नई स्किल. Not कौशल |
| Read (skill) | **पढ़ना** |  |
| Write (skill) | **लिखना** |  |
| Hear (skill) | **सुनना** |  |
| Say / Speak (skill) | **बोलना** |  |
| Grammar (skill) | **व्याकरण** | ग्रामर mostly means English grammar at school |
| Recognition | **पहचानना** | Not मान्यता, not पहचान (identity) |
| seen / heard / spoken / written words | **देखे हुए / सुने हुए / बोले हुए / लिखे हुए शब्द** |  |
| reading (skill), passage | **पैसेज पढ़ना; पैसेज** | Not गद्यांश, not अनुच्छेद |
| activity | **एक्टिविटी** | In a sentence: किस तरह के सवाल. Not गतिविधि (suspicious activity) |

### Practice, review and memory

| English | Hindi | Why, and what is rejected |
|---|---|---|
| drill | **प्रैक्टिस** | Not ड्रिल (PT class) |
| practise, practice | **प्रैक्टिस, प्रैक्टिस करें** | अभ्यास is understood but textbook |
| question | **सवाल** | Not प्रश्न |
| review (the learner's) | **रिवीज़न; दोहराएँ** | Every student's word. See section 9 |
| revise | **दोहराएँ** | Same word as review |
| review (a line of the log) | **जवाब** | Count answers, not रिवीज़न |
| review log | **जवाबों का रिकॉर्ड** | Not समीक्षा लॉग |
| due | **बाकी** | {count} बाकी; in full दोहराना बाकी. Not देय |
| pending | **आगे है** | Badge for the deck taught next. Not लंबित (a court case) |
| waiting | **बाकी / अभी नहीं हुआ** | प्रतीक्षा and इंतज़ार only of people |
| schedule, comes back | **वापस आता है, लौटता है** | Say the act. Not शेड्यूल |
| pace | **रफ़्तार** | Not गति |
| adjust to me | **अपने हिसाब से सेट करें** | State: आपके हिसाब से सेट. Not समायोजित, not एडजस्ट |
| remember / forget | **याद रहना / भूलना** |  |
| known | **याद** | {count} शब्द याद. Needs no agreement. Not ज्ञात |
| learnt / learned | **सीख लिया** | After ने or alone it does not mark the learner's gender. Under a count: सीखे |
| learning (state) | **सीखना जारी** | Narrow: जारी. Not सीख रहे हैं (marks gender) |
| new | **नया / नई / नए** |  |
| taught | **सिखाया गया / सिखाए गए** |  |
| open / not open (a sentence) | **खुला / अभी नहीं खुला** |  |
| leech | **अटकने वाला कार्ड** | The card one always stumbles on: अटकना is said of speech. Never जोंक, not लीच |
| set aside / bring back | **अलग रखें / वापस लाएँ** |  |
| reset (a card) | **शुरू से सीखें** | Not रीसेट for a card |
| miss | **गलत होना** | {count} बार गलत. Not चूक, not मिस |
| Again / Hard / Okay / Easy | **याद नहीं / मुश्किल / ठीक / आसान** | All without gender. Again as फिर से would read as a repeat button; Okay as अच्छा would read as praise |
| right / not quite / almost | **सही / सही नहीं / लगभग सही** | ठीक is kept for the rating |
| check (a typed answer) | **चेक करें** |  |
| streak | **लगातार … दिन** | Heading: लगातार दिन. स्ट्रीक is known only to Duolingo and Snapchat users |
| daily minutes / quota | **रोज़ के मिनट / रोज़ का लक्ष्य** | Quota met: लक्ष्य पूरा. Not कोटा (reservation) |
| catching up / keep going | **बचा हुआ रिवीज़न / और करें** |  |
| summary | **सारांश** |  |

### Level and progress

| English | Hindi | Why, and what is rejected |
|---|---|---|
| level | **लेवल** | Not स्तर |
| A1, A2, B1 | **A1, A2, B1** | Latin, always |
| find my level / placement | **अपना लेवल जानें; लेवल टेस्ट** | Not प्लेसमेंट (a job), not परीक्षा |
| placed (words, level) | **पहले से याद** | Of a level: टेस्ट से तय |
| Beginner / Amateur / Fluent / Expert, Advanced | **शुरुआती / थोड़ी-बहुत / फ़र्राटेदार / माहिर, अच्छी** | Answers to {language} कितनी आती है? शौकिया is wrong for Amateur |
| progress | **प्रोग्रेस** | Feminine. प्रगति is a report card or a ministry. In a sentence often जितना सीखा है |
| mastery | **पकड़** | भाषा पर पकड़ is the idiom. Not महारत for the measure |
| badge, achievement | **बैज** | One word for both; the page is बैज. Not उपलब्धि |
| Start / Master (badges) | **शुरुआत / महारत** |  |
| locked / unlocked | **लॉक है / अनलॉक हुआ** |  |
| hours spent / left | **कितने घंटे लगे / कितने घंटे बाकी** |  |

### Languages and people

| English | Hindi | Why, and what is rejected |
|---|---|---|
| language you know / learn | **जो भाषाएँ आती हैं / जो सीखनी हैं** | जो भाषाएँ आप जानते हैं marks gender |
| Know / Learn / Leave | **आता है / सीखना है / छोड़ें** | After the infinitive in {skill}: बोलना आता है, पढ़ना सीखना है. Alone: the same |
| taught from | **सिखाने की भाषा** | {native} से सिखाया जाता है. In titles {native} से {language} |
| dialect | **बोली** | Standard X: मानक {language} |
| native speaker | **जिनकी मातृभाषा है** | {language} जिनकी मातृभाषा है. Not मूल वक्ता, not नेटिव स्पीकर |
| profile | **प्रोफ़ाइल** | Feminine |
| culture, culture item | **संस्कृति** | An item: name its kind, or संस्कृति का कार्ड. Not कल्चर |
| proverb | **कहावत** |  |
| creator | **रचनाकार** |  |

### Voice

| English | Hindi | Why, and what is rejected |
|---|---|---|
| voice | **आवाज़** |  |
| text-to-speech | **टेक्स्ट-टू-स्पीच** | In the install steps add (Text-to-speech) once, because the phone's own Hindi name was not checked |
| speech recogniser | **आवाज़ पहचानने की सुविधा** | Not वाक् पहचानकर्ता |
| AI listener | **सुनने वाला AI** | Not AI श्रोता |
| microphone | **माइक** |  |
| play | **सुनें** | For a word. A recording or video: चलाएँ |

### Reviewing decks (volunteers check decks)

| English | Hindi | Why, and what is rejected |
|---|---|---|
| review (of a deck), reviewing | **जाँच, डेक की जाँच** | As a teacher checks copies. Must never share a word with sense 1, so never रिव्यू or समीक्षा |
| reviewer | **जाँचने वाले** | Code: आपका जाँच कोड. Key: जाँच की चाबी. Not समीक्षक, not जाँचकर्ता (an investigator) |
| check (a card) | **जाँचें** | Done: जाँच लिया |
| check for updates, short check | **अपडेट चेक करें, छोटा टेस्ट** |  |
| looks right | **सही है** |  |
| suggest, suggestion | **सुझाव दें, सुझाव** | Suggest a change: बदलाव सुझाएँ |
| proposal, proposed change | **सुझाया गया बदलाव** | Not प्रस्ताव |
| accept / reject | **मंज़ूर करें / नामंज़ूर करें** | Not अस्वीकार. Must differ from Cancel (रद्द करें) |
| flag | **गलत बताएँ** | Flagged: गलत बताया गया. Not फ़्लैग, not झंडा |
| mark done / sign off | **जाँच पूरी करें** | Done: जाँच पूरी |
| offensive word, rude word | **आपत्तिजनक शब्द; भद्दा शब्द** | आपत्तिजनक in reviewing and on scales; भद्दा शब्द in the short warnings to learners. गाली only for real abuse |
| sound-alike / look-alike | **सुनने में मिलता-जुलता / देखने में मिलता-जुलता** |  |
| confusable | **मिलता-जुलता शब्द जिससे गड़बड़ हो** | Label: गड़बड़ वाले शब्द. Not भ्रामक (misleading) |
| unverified / verified | **जाँचा नहीं गया / जाँचा हुआ** | Not सत्यापित |
| report | **रिपोर्ट करें** | As in every social app. Report a problem: गड़बड़ी रिपोर्ट करें |

### Dictionary

| English | Hindi | Why, and what is rejected |
|---|---|---|
| dictionary, entry | **डिक्शनरी, शब्द** | शब्दकोश is a printed book |
| synonym / antonym | **पर्यायवाची / विलोम** | School words everyone knows |
| etymology, origin | **शब्द कहाँ से आया** | Not व्युत्पत्ति |
| part of speech | **शब्द का प्रकार** | Names in section 10 |
| source, licence, credit | **स्रोत, लाइसेंस, क्रेडिट** | Credit is never श्रेय |

### Files, app and phone

| English | Hindi | Why, and what is rejected |
|---|---|---|
| download / install / remove | **डाउनलोड / इंस्टॉल / हटाएँ** |  |
| delete | **डिलीट करें** | मिटाएँ is for a line of writing |
| update | **अपडेट** |  |
| version / revision | **वर्शन / संस्करण** |  |
| backup / restore | **बैकअप / रीस्टोर करें** | Not पुनर्स्थापित |
| import / export | **इंपोर्ट / एक्सपोर्ट** | Not आयात, निर्यात (trade) |
| app log | **ऐप लॉग** |  |
| private language, package | **प्राइवेट भाषा, पैकेज** | निजी is close, but प्राइवेट is what phones and people say. Not अपनी भाषा (mother tongue) |
| built-in | **ऐप का अपना** | Not अंतर्निहित |
| retired id | **बंद की गई id** |  |
| offline / online, connection | **ऑफ़लाइन / ऑनलाइन, इंटरनेट** | No connection: इंटरनेट नहीं है |
| reminder, notification | **रिमाइंडर, नोटिफ़िकेशन** |  |
| appearance: theme, contrast | **थीम, कंट्रास्ट** | सिस्टम / लाइट / डार्क. Row: दिखावट would be odd; use रंग-रूप और भाषा |
| tap / long-press / swipe | **टैप करें / दबाकर रखें / स्वाइप करें** | Not स्पर्श करें, not छुएँ |
| switch on / off | **चालू करें / बंद करें** | Not सक्षम, अक्षम |

## 12. The standard: real strings

Imitate these. They follow the glossary above.

**1. `navProgress`**

- EN: Progress
- HI: प्रोग्रेस
- Tab: one word

**2. `commonGotIt`**

- EN: Got it
- HI: ठीक है
- Not समझ गया: it would mark gender

**3. `commonCardCount`**

- EN: {count, plural, =0{No cards} =1{1 card} other{{count} cards}}
- HI: {count, plural, =0{कोई कार्ड नहीं} =1{{count} कार्ड} other{{count} कार्ड}}
- {count} in the =1 branch too

**4. `commonDueBadge`**

- EN: {count, plural, other{{count} due}}
- HI: {count, plural, other{{count} बाकी}}

**5. `commonDecksFailedBody`**

- EN: Something went wrong reading the decks that came with the app. Try again, and report it if it keeps happening.
- HI: ऐप के साथ आए डेक पढ़ने में कुछ गड़बड़ हो गई। फिर से कोशिश करें। बार-बार ऐसा हो, तो रिपोर्ट करें।

**6. `commonNotSavedBody`**

- EN: The app can’t save to its database right now, so your latest reviews are kept in memory only and are gone if it closes before saving works again.
- HI: ऐप अभी अपने डेटाबेस में सेव नहीं कर पा रहा, इसलिए आपके पिछले कुछ जवाब सिर्फ़ मेमरी में हैं। सेव होना फिर शुरू होने से पहले ऐप बंद हुआ, तो वे मिट जाएँगे।
- Two sentences; logged reviews are जवाब

**7. `todayStreak`**

- EN: {count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}
- HI: {count, plural, =0{गिनती अभी शुरू नहीं हुई} =1{लगातार {count} दिन} other{लगातार {count} दिन}}
- Under the heading लगातार दिन

**8. `todaySkillReviseBody`**

- EN: Revise {count, plural, =1{the 1 word} other{all {count} words}} you know in it? Every answer counts: a miss brings a word back sooner, a right one pushes it a little further out.
- HI: इसमें याद {count, plural, =1{{count} शब्द} other{सभी {count} शब्द}} दोहराएँ? हर जवाब गिना जाता है: गलत हुआ तो शब्द जल्दी वापस आता है, सही हुआ तो थोड़े और दिन बाद।

**9. `todayDailyCatchingUpPlan`**

- EN: {reviews, plural, =1{1 review} other{{reviews} reviews}}, about {minutes} min. At {goal} min a day you will catch up in {days, plural, =1{1 day} other{{days} days}}.
- HI: {reviews, plural, =1{{reviews} कार्ड दोहराना है} other{{reviews} कार्ड दोहराने हैं}}, करीब {minutes} मिनट लगेंगे। रोज़ {goal} मिनट दें, तो {days, plural, =1{{days} दिन} other{{days} दिन}} में सब पूरा हो जाएगा।
- The agreeing verb sits inside the branch

**10. `minutesCards`**

- EN: About {cards} cards a day, at {seconds} seconds a card. Reviews come first; some new words always fit.
- HI: रोज़ करीब {cards} कार्ड, हर कार्ड पर {seconds} सेकंड के हिसाब से। पहले रिवीज़न होता है, पर कुछ नए शब्दों की जगह हमेशा रहती है।

**11. `pathHoursLeft`**

- EN: {hours, plural, =0{Nothing left to learn} =1{About 1 hour left} other{About {hours} hours left}}
- HI: {hours, plural, =0{अब सीखने को कुछ बाकी नहीं} =1{करीब {hours} घंटा बाकी} other{करीब {hours} घंटे बाकी}}
- घंटा/घंटे does change

**12. `pathLevelA1`**

- EN: Introduce yourself, ask about people and places
- HI: अपना परिचय देना, लोगों और जगहों के बारे में पूछना
- Abilities: infinitives, no ।

**13. `unitSentencesNote`**

- EN: A sentence opens when its words and rules are known. Reviews never wait.
- HI: वाक्य तब खुलता है, जब उसके शब्द और नियम याद हो जाएँ। रिवीज़न इसके लिए नहीं रुकता।

**14. `deckUnreviewed`**

- EN: No {language} speaker has checked this deck yet. If you speak {language}, please report any mistake you find.
- HI: {language} बोलने वाले किसी व्यक्ति ने यह डेक अभी तक नहीं जाँचा है। आपको {language} आती है, तो जो भी गलती दिखे, रिपोर्ट करें।
- आपको … आती है marks no gender; “please” is dropped

**15. `decksCourseHeading`**

- EN: {language} from {native}
- HI: {native} से {language}
- Order swapped

**16. `drillTypeLatin`**

- EN: Type it in Latin letters, e.g. {example}
- HI: रोमन अक्षरों में लिखें, जैसे {example}
- Label: no ।

**17. `drillUnheardNoMatch`**

- EN: Didn’t catch that. Say it again.
- HI: समझ नहीं आया। फिर से बोलें।

**18. `drillUnheardPermission`**

- EN: Fluenough can’t use the microphone. Allow it in your phone’s settings, under Apps, Fluenough, Permissions.
- HI: Fluenough माइक इस्तेमाल नहीं कर पा रहा। फ़ोन की सेटिंग में “ऐप्लिकेशन”, फिर Fluenough, फिर “अनुमतियाँ” में जाकर माइक चालू करें।
- Android’s own words are quoted, even where the app itself says ऐप

**19. `feedbackTypo`**

- EN: Almost. Did you mean {answer}?
- HI: लगभग सही। क्या {answer} लिखना था?

**20. `feedbackAccent`**

- EN: Right, but mind the accent
- HI: सही, पर एक्सेंट के निशान का ध्यान रखें

**21. `rateInterval`**

- EN: {days, plural, =0{today} =1{1 day} other{{days} days}}
- HI: {days, plural, =0{आज} =1{{days} दिन} other{{days} दिन}}
- Under a narrow button

**22. `summaryNextDue`**

- EN: {count, plural, =0{Nothing due tomorrow} =1{Next due: 1 card tomorrow} other{Next due: {count} cards tomorrow}}
- HI: {count, plural, =0{कल कुछ बाकी नहीं} =1{कल दोहराना है: {count} कार्ड} other{कल दोहराने हैं: {count} कार्ड}}

**23. `leechesIntro`**

- EN: {count, plural, =1{Cards missed once or more.} other{Cards missed {count} or more times.}} Drilling them harder rarely helps: read the note, then reset or set them aside.
- HI: {count, plural, =1{कम से कम {count} बार गलत हुए कार्ड।} other{कम से कम {count} बार गलत हुए कार्ड।}} इन्हें और रटने से अक्सर फ़ायदा नहीं होता: नोट पढ़ें, फिर शुरू से सीखें या अलग रख दें।

**24. `onboardingWelcomeBody`**

- EN: Learn the basics of a new language with drills that come back just before you’d forget them.
- HI: नई भाषा की बुनियादी बातें सीखें। हर शब्द भूलने से ठीक पहले फिर सामने आता है।
- No आप भूलने वाले

**25. `onboardingTourReviewsBody`**

- EN: Cards you know wait longer each time, cards you miss come back sooner, and Today shows what’s due.
- HI: याद कार्ड हर बार और देर से लौटते हैं, गलत हुए कार्ड जल्दी। क्या-क्या बाकी है, यह “आज” में दिखता है।
- Tab name in “ ”

**26. `nativeChoiceTitle`**

- EN: Learn {language} from
- HI: {language} किस भाषा में सीखनी है?
- A question, not a fragment

**27. `placedReviewSpotCheckBody`**

- EN: A few tested now and then. A miss brings more back.
- HI: कभी-कभी इनमें से कुछ शब्द पूछे जाएँगे। कोई गलत हुआ, तो कुछ और लौट आएँगे।

**28. `settingsAdjustHelp`**

- EN: Fits your reviews to how well you remember each skill. Worked out on this phone from your answers. Nothing is sent anywhere.
- HI: हर स्किल में आपको कितना याद रहता है, रिवीज़न उसी हिसाब से तय होता है। यह हिसाब आपके जवाबों से इसी फ़ोन पर लगता है। कहीं कुछ नहीं भेजा जाता।

**29. `adjustedFewer`**

- EN: You remember {mode, select, recognition{seen words} production{written words} listening{heard words} speaking{spoken words} grammarUnderstood{grammar you understand} grammar{grammar you use} reading{passages} readScript{letters you read} writeScript{letters you write} other{words}} well: fewer reviews
- HI: आपको {mode, select, recognition{देखे हुए शब्द} production{लिखे हुए शब्द} listening{सुने हुए शब्द} speaking{बोले हुए शब्द} grammarUnderstood{समझे हुए रूप} grammar{इस्तेमाल किए रूप} reading{पैसेज} readScript{पढ़े हुए अक्षर} writeScript{लिखे हुए अक्षर} other{शब्द}} अच्छी तरह याद रहते हैं: अब रिवीज़न कम
- Every branch is masculine plural, so रहते हैं fits all

**30. `paceComesBack`**

- EN: A {mode, select, recognition{seen word} production{written word} listening{heard word} speaking{spoken word} grammarUnderstood{form's meaning} grammar{form} reading{passage question} readScript{letter you read} writeScript{letter you write} other{word}} you get right comes back in {days, plural, =1{1 day} other{{days} days}}, not {was}.
- HI: {mode, select, recognition{देखा हुआ शब्द} production{लिखा हुआ शब्द} listening{सुना हुआ शब्द} speaking{बोला हुआ शब्द} grammarUnderstood{रूप का मतलब} grammar{शब्द का रूप} reading{पैसेज का सवाल} readScript{पढ़ा हुआ अक्षर} writeScript{लिखा हुआ अक्षर} other{शब्द}} सही होने पर {days, plural, =1{{days} दिन} other{{days} दिन}} बाद लौटता है, पहले {was} दिन बाद लौटता था।
- Every branch is masculine singular

**31. `deckDownloadsAutoOff`**

- EN: Only when you tap Check for deck updates
- HI: सिर्फ़ “डेक के अपडेट चेक करें” पर टैप करने से
- The quoted words are the text of deckDownloadsCheck

**32. `deckDownloadsRemoveBody`**

- EN: Its decks are deleted from this phone, and it leaves the languages you learn. Your progress is kept, and comes back if you download {language} again.
- HI: इसके डेक इस फ़ोन से हट जाएँगे, और यह भाषा सीखने वाली भाषाओं से निकल जाएगी। आपकी प्रोग्रेस बनी रहेगी; {language} फिर से डाउनलोड करने पर वापस मिल जाएगी।
- Remove is हटना, not डिलीट

**33. `languagesToastSkill`**

- EN: {name}: {state, select, learn{you’re learning {skill}} know{you already know {skill}} other{not learning {skill} now}}
- HI: {name}: {state, select, learn{{skill} सीखना है} know{{skill} आता है} other{{skill} अभी नहीं सीखना}}
- With languagesToastPhraseSpoken = बोलना और सुनना. Every phrase must be an infinitive, so sign language is इशारों में बात करना

**34. `settingsDataLogIntro`**

- EN: {count, plural, =0{Every answer you give will be listed here, newest first. Your progress is worked out from it.} =1{Every answer you gave, newest first: 1 in all. Your progress is worked out from it.} other{Every answer you gave, newest first: {count} in all. Your progress is worked out from it.}}
- HI: {count, plural, =0{आपका हर जवाब यहाँ दिखेगा, सबसे नया सबसे ऊपर। आपकी प्रोग्रेस इन्हीं से निकाली जाती है।} =1{अब तक कुल {count} जवाब, सबसे नया सबसे ऊपर। आपकी प्रोग्रेस इन्हीं से निकाली जाती है।} other{अब तक कुल {count} जवाब, सबसे नया सबसे ऊपर। आपकी प्रोग्रेस इन्हीं से निकाली जाती है।}}

**35. `reviewGuideRulesMeaning`**

- EN: The meaning never changes. You may say a card better: a more common word, another register, a correct spelling. You may not make it say something else: “Good morning” never becomes “goodbye”.
- HI: मतलब कभी नहीं बदलता। बात को बेहतर ढंग से कहना ठीक है: ज़्यादा चलने वाला शब्द, दूसरा लहजा, सही स्पेलिंग। उससे कुछ और कहलवाना ठीक नहीं: “Good morning” कभी “goodbye” नहीं बनता।
- ठीक है / ठीक नहीं in place of आप … सकते हैं

**36. `reviewWaitingCardsLeft`**

- EN: {count, plural, =0{Every card checked: sign it off} =1{1 card left to check} other{{count} cards left to check}}
- HI: {count, plural, =0{सारे कार्ड जाँच लिए: अब जाँच पूरी करें} =1{{count} कार्ड जाँचना बाकी} other{{count} कार्ड जाँचने बाकी}}

**37. `reviewProposalBy`**

- EN: Proposed by {code}. {count, plural, =0{No one has accepted it yet.} =1{Accepted by 1 reviewer.} other{Accepted by {count} reviewers.}}
- HI: {code} का सुझाव। {count, plural, =0{अभी किसी ने मंज़ूर नहीं किया।} =1{{count} जाँचने वाले ने मंज़ूर किया।} other{{count} जाँचने वालों ने मंज़ूर किया।}}

**38. `reviewThanksBy`**

- EN: {count, plural, =0{Checked by {code}} =1{Checked by {code} and 1 other} other{Checked by {code} and {count} others}}
- HI: {count, plural, =0{{code} ने जाँचा} =1{{code} और {count} अन्य ने जाँचा} other{{code} और {count} अन्य लोगों ने जाँचा}}

**39. `reviewOffensiveWhyUnderstand`**

- EN: Fluenough teaches them so that learners understand abuse when they hear it, and never say a word without knowing what it means. Learners only ever recognise them: they are never asked to type or say one.
- HI: Fluenough ये शब्द इसलिए सिखाता है कि कोई गाली दे, तो सीखने वाले समझ सकें, और मतलब जाने बिना ऐसा शब्द खुद न बोल दें। इन्हें सिर्फ़ पहचानना होता है: लिखने या बोलने को कभी नहीं कहा जाता।

**40. `searchTaughtIn`**

- EN: In {deck} and {count, plural, one{1 more deck} other{{count} more decks}}
- HI: {deck} और {count, plural, one{{count} दूसरे डेक में} other{{count} दूसरे डेक में}}
- The literal 1 of the English becomes {count}

**41. `achvHowDays`**

- EN: Review on {count} days in a row.
- HI: लगातार {count} दिन रिवीज़न करें।
- No object, so रिवीज़न करें

**42. `privateRetiredBody`**

- EN: When an update drops a card, its id is retired: {now} now{earlier, plural, =0{} other{, {earlier} from earlier revisions}}. Your history on it stays. No later revision may give a retired id to a different card; the app refuses that file, so old progress never lands on the wrong card.
- HI: अपडेट में कोई कार्ड हटता है, तो उसकी id बंद कर दी जाती है: अभी {now}{earlier, plural, =0{} other{, पिछले संस्करणों से {earlier}}}। उस कार्ड पर आपके जवाब बने रहते हैं। बंद की गई id बाद के किसी संस्करण में दूसरे कार्ड को नहीं दी जा सकती; ऐसी फ़ाइल ऐप नहीं लेता, ताकि पुरानी प्रोग्रेस कभी गलत कार्ड पर न जाए।
- संस्करण, never रिवीज़न

## 13. Before handing in

1. Same keys as `app_en.arb`, `"@@locale": "hi"`, `appTitle` left as Fluenough, `localeOwnName` = हिंदी, `localeOwnIso639_3` = hin. The course in the app is called Hindustani (हिंदुस्तानी); the interface language is हिंदी.
2. Same placeholders in every message, braces balanced, `select` codes untouched, text in NFC.
3. Search the file for each of these; every hit needs a reason or a fix: ०-९, कृपया, चयन, उपयोग, त्रुटि, विफल, उपलब्ध, प्रगति, अभ्यास, समीक्षा, रिव्यू, अर्थ, a Latin full stop after a Hindi word, ः used as a colon, हां, यहां, एं, फोन, ज्यादा, a literal 1 or एक inside `one{` or `=1{`, `{skill} में`, `{skill} का`.
4. Search for गया हूँ, गई, रहे हैं, सकते हैं, चाहते हैं, करेंगे with आप as the subject, and make each gender-neutral if it can be done naturally.
5. Read ten random lines aloud. If one sounds like a railway announcement, rewrite it.

## 14. Confidence, and what a native speaker should check

**Confidence: high** on grammar, plurals, spelling, the everyday words and the loan policy. **Medium** on the product words marked below, which are choices of taste. **Low** on phone menu names and on the IPA sound names. No native speaker has read this sheet, and nothing was drawn on a device.

In order of how much it matters:

1. **सिलेबस** for path. Natural for students, but it carries a smell of exams. Fallback: कोर्स का रास्ता.
2. **रिवीज़न / दोहराएँ** as a pair for review. Fallback: दोहराना everywhere.
3. **याद** for known, on every counter and chip, and the fine line between याद and सीख लिया.
4. **The ratings** याद नहीं / मुश्किल / ठीक / आसान.
5. **अटकने वाला कार्ड** for leech.
6. **प्रैक्टिस and प्रोग्रेस** against अभ्यास and प्रगति. Taken as spoken Hindi; a reader who likes purer Hindi will object.
7. **सिचुएशन, फ़ैक्ट, पैसेज, स्किल**: clear in cities; are they clear to a learner schooled only in Hindi?
8. **जाँच** for volunteer reviewing, and जाँच की चाबी for the reviewer key.
9. **Gender-neutral wording**: whether any line reads stiffly because of it.
10. **यूनिट and स्किल as feminine.** Usage varies.
11. **Chandrabindu and the two nuktas.** They match the decks; many apps drop both. The decks also write क़, ख़, ग़, which this sheet leaves out of the interface.
12. **आपत्तिजनक शब्द / भद्दा शब्द** as the split between offensive and rude.
13. **Android's Hindi names** for Apps, Permissions and Text-to-speech, to be read off a phone set to Hindi.
14. **The IPA names** in section 10, for a linguist, above all अंतस्थ, काकल्य, मध्य-ऊँचाई and गोलित.
