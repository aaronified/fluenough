# Gujarati style sheet for the Fluenough interface

For whoever writes `app_gu.arb`. `terms.md` says what each English term means in this app; the glossary below is binding: one term, one word, everywhere. When you doubt a line, render it by this sheet and list the key in your report. Do not fork a term.

**Confidence: medium.** The grammar, register and orthography are solid. The word choices were made without a native speaker; section 12 lists the ones to check first.

## 1. Register

The Gujarati of a good consumer app or a young newspaper: what one adult says to another, written down.

- **તમે, with the pronoun dropped.** Verb in -ઓ: કરો, જુઓ, શીખો. Not કરજો, કરશો જી, કૃપા કરીને. Never તું, never આપ. Keep તમે or તમારું only to contrast with someone else's, or where the line is unclear without it.
- **The app speaks to the reader.** English buttons in the reader's voice turn round: Adjust to me is તમને ફાવે એમ ગોઠવો.
- **First person only for the reader's own answer**: સમજાઈ ગયું, આવડે છે, ખબર નથી, હા. The maker says હું only on the Support page.
- **No gender for the reader.** ભૂલી ગયો / ગઈ forces a choice. Recast with a neuter or a noun: યાદ નથી, આવડ્યું, {answer} લખવું હતું?
- **રાહ જોવી is for people.** A card or a deck does not wait: say બાકી, or હજી નથી થયું.
- **No office Gujarati**: no ઉપલબ્ધ કરાવવામાં આવેલ, કરવામાં આવ્યું છે, પ્રદર્શિત કરો, પસંદગી કરો, વપરાશકર્તા, ઉપરોક્ત, નિષ્ફળ. And no Hindi in Gujarati dress: not હટાવો, જાનકારી, મતલબ, શુરૂ.
- No please, no apology, no praise. An error says what happened, then what to do.

## 2. Orthography

Standard (Sarth) spelling, and Android's candra vowels for English sounds.

| Write | Not |
|---|---|
| ઍપ, બૅકઅપ, બૅજ, ટૅપ, ટૅગ, પ્રૅક્ટિસ | એપ, બેકઅપ, બેજ, ટેપ |
| ઑફલાઇન, ઑનલાઇન, ફૉન્ટ, ઇન્સ્ટૉલ, ટૉપિક | ઓફલાઈન, ફોન્ટ, ઇન્સ્ટોલ |
| સેટિંગ | સેટિંગ્સ |
| નહીં, હજી, અને | નહિ, હજુ, ને |
| પહેલાં (before), પહેલા (first ones) | one for both |
| સાચું, ખોટું, જોડણી | સાચુ, ખોટુ |
| શબ્દકોશ | શબ્દકોષ |
| રિવિઝન | રીવિઝન, રિવીઝન |

- **Gender and the anusvara.** Neuter plural takes ં: નવાં કાર્ડ, ખોટાં પડેલાં કાર્ડ, બધાં ડેક. Masculine plural does not: નવા શબ્દો, બધા નિયમો.
- Fixed genders. Masculine: શબ્દ, અર્થ, નિયમ, પાઠ, જવાબ, પ્રશ્ન, અક્ષર, ઉચ્ચાર, ધ્વનિ, ફકરો, કોર્સ, ફોન, id. Feminine: ભાષા, લિપિ, આવડત, ઍપ, ફાઇલ, નોંધ, ટેસ્ટ, પ્રગતિ, મિનિટ, આવૃત્તિ. Neuter: કાર્ડ, ડેક, યુનિટ, વાક્ય, ચિત્ર, ઉદાહરણ, રૂપ, લેવલ, રેકોર્ડિંગ, રિવિઝન, સેશન, અપડેટ, પાનું.
- English nouns take no plural ending: 3 ડેક, 12 કાર્ડ, 5 યુનિટ. Gujarati nouns take -ઓ: શબ્દો, નિયમો, વાક્યો. Units of time stay bare after a number: 5 દિવસ, 10 મિનિટ, 3 વાર.
- And is અને; or is કે in speech-like lines, અથવા between two actions.

## 3. Sentences

1. The verb goes last, the condition first: To X, switch it on becomes X કરવા ચાલુ કરો.
2. Drop the subject. આ or તે at the head of a line is usually a translated This or It.
3. Split a trailing English clause into its own sentence.
4. One verb beats noun + કરવું: બદલો, not ફેરફાર કરો; જુઓ, not અવલોકન કરો.
5. Failure is ન થયું, શકાયું નહીં, ગરબડ થઈ: ડાઉનલોડ ન થયું. Not નિષ્ફળ.
6. In progress: ડાઉનલોડ થાય છે…. Finished: સેવ થયું, કૉપિ થયું.
7. Avoid the passive in -વામાં આવે છે. Use થાય છે, or -ાય: ગોઠવાય છે, મોકલાતું નથી.
8. A destructive question names the act and the button repeats the verb: {name} કાઢી નાખવું છે? then કાઢી નાખો.

**Holes.** `{language}` will usually arrive as an English name in Latin letters. Never join an ending to a hole that holds words: write {language} ભાષામાં, {language} ભાષાનો, {script} લિપિ, {deck} ડેકમાં. Numbers may take one: {total}માંથી {done}. The gender of `{name}` is unknown, so prefer a frame that does not agree with it. The toast phrases (`languagesToastPhrase…`) are adverbs in -તાં: બોલતાં અને સાંભળતાં, સાંભળતાં, વાંચતાં અને લખતાં, વાંચતાં; they fit both … શીખો છો and … આવડે છે.

## 4. Loanwords

**The test: would a Gujarati speaker use the Gujarati word in conversation? If yes, use it. If not, use the loan, in Gujarati script.**

- **Loan, in Gujarati script:** ડેક, કાર્ડ, કોર્સ, યુનિટ, સેશન, રિવિઝન, પ્રૅક્ટિસ, લેવલ, ટેસ્ટ, ટૉપિક, ટૅગ, સેટ, બૅજ, પ્રોફાઇલ, સેટિંગ, થીમ, ફૉન્ટ, માઇક્રોફોન, સાઉન્ડ, રેકોર્ડિંગ, ડાઉનલોડ, ઇન્સ્ટૉલ, અપડેટ, વર્ઝન, બૅકઅપ, રિસ્ટોર, ફાઇલ, લિંક, ઇમ્પોર્ટ, એક્સપોર્ટ, સેવ, કૉપિ, શેર, ડિલીટ, બ્રાઉઝર, ઇન્ટરનેટ, રિમાઇન્ડર, નોટિફિકેશન, લાઇસન્સ, પૅકેજ, ઍપ, ફોન.
- **Gujarati, never the loan:** શબ્દ, વાક્ય, અર્થ, નિયમ, વ્યાકરણ, લિપિ, અક્ષર, ઉચ્ચાર, ઉદાહરણ, પાઠ, અભ્યાસક્રમ, પ્રશ્ન, જવાબ, આવડત, પ્રગતિ, શોધો, ચિત્ર, શબ્દકોશ, સંસ્કૃતિ, કહેવત.
- **Stays in Latin script:** Fluenough, IPA, PIN, A1, A2, B1, AI, id, KB, MB, UPI, product, site and licence names, file extensions, search tokens (`kind:`), reviewer codes, addresses. An ending on these is written apart or with a hyphen: GitHub પર, B1-ના.
- Names of phone settings follow Android in Gujarati: ઍપ, પરવાનગીઓ.

## 5. Digits, dates, punctuation

- Western digits, 0-9, everywhere, never ૦-૯. As far as I know, `intl` prints Western digits for `gu`, so no code change is needed (not run here).
- `{percent}%` with no space. A range is 5થી 20 મિનિટ. BCE is ઈ.સ. પૂર્વે, circa is આશરે, both before the year.
- **A plain full stop (.) ends a sentence, never the danda (।).** No stop where English has none: labels, chips, hints, headings.
- `?` and `!` with no space before. Curly quotes “ ”, one-character ellipsis …, no em dash. Keep `·`, `›`, `→`, `+`, `•` and line breaks where English has them.
- A screen named in a sentence: “આજે” પાના પર. The words must be exactly those of that button's own key.

## 6. Plurals

- CLDR: `one` covers **0 and 1** (and fractions below 1); `other` the rest.
- **A literal 1, or the word એક, inside `one{}` or `=1{}` is a bug.** Flutter puts `=1` in the same slot as `one`, so without an `=0` branch a count of 0 falls into it and would read as 1. Always write `{count}`.
- The two branches are often the same for loans (`{count} કાર્ડ`), and differ for Gujarati nouns: `{count} શબ્દ` / `{count} શબ્દો`. Agreement may differ too: ચકાસવાનું / ચકાસવાનાં. 0 શબ્દ reads well, which is why this works.
- Keep every branch English has, including an empty `=0{}`; add none. Leave `select` codes in English.
- People are counted with જણ, or વ્યક્તિ where formal.

## 7. Length at 1.4x text

Gujarati runs about as long as English in visible letters, with marks above and below. Count clusters, not code points.

| Slot | Aim |
|---|---|
| Bottom tabs, rating buttons, chips, badges | one word, 5 clusters at most |
| Icon hints | one word, two at most |
| Buttons | one or two words |
| Row and tile titles | 3 words |
| Subtitles | one line, about 32 clusters |
| Sentences | no longer than the English |

To cut: drop તમારું, આ, એક; drop કરો on a button people say as a bare word (સેવ, રદ, શેર, ડાઉનલોડ, અપડેટ). Screen-reader strings are full phrases.

**Tabs:** Today આજે, Decks ડેક, Words શબ્દો, Progress પ્રગતિ, Settings સેટિંગ.

**Buttons:** Back પાછા, Cancel રદ, Close બંધ કરો, Continue આગળ વધો, Next આગળ, Done થઈ ગયું, Got it સમજાઈ ગયું, Keep રહેવા દો, Not now હમણાં નહીં, Later પછી, Undo પાછું લો, Try again ફરી પ્રયત્ન કરો, Save સેવ, Start શરૂ કરો, Skip છોડો, Add ઉમેરો, Edit એડિટ, Change બદલો, Choose પસંદ કરો, Clear સાફ કરો, Open ખોલો, Show બતાવો, Hide છુપાવો, Show fewer ઓછા બતાવો, More વધુ, Less ઓછું, Send મોકલો, Yes હા, No ના.

## 8. Words English shares and Gujarati must split

| English | Senses | Gujarati |
|---|---|---|
| review | a due card / a logged answer / checking a deck | રિવિઝન / જવાબ / ચકાસણી |
| check | submit an answer / look over a card / look for updates / short test | જવાબ તપાસો / ચકાસો / છે કે નહીં જુઓ / નાની ટેસ્ટ |
| reading | Latin letters / the skill / a passage | અંગ્રેજી અક્ષરોમાં / વાંચવું / ફકરો |
| sound | speech / audio | ધ્વનિ / સાઉન્ડ |
| theme | subject / colours | વિષય / થીમ |
| remove, delete | off the phone / destroyed | કાઢી નાખો / ડિલીટ કરો |
| version, revision | app / package | વર્ઝન / આવૃત્તિ |
| set / settings | group / options | સેટ / સેટિંગ |

## 9. IPA symbol names

About 180 `ipaSymbol…` keys. Compose from one fixed set, in the English order. **Low confidence: a linguist should look these over.**

- Vowels: close સંવૃત, near-close લગભગ સંવૃત, close-mid અર્ધસંવૃત, mid મધ્ય, open-mid અર્ધવિવૃત, near-open લગભગ વિવૃત, open વિવૃત; front અગ્ર, central કેન્દ્રીય, back પશ્ચ; rounded ગોળાકાર, unrounded અગોળાકાર; vowel સ્વર.
- Voice: voiced ઘોષ, voiceless અઘોષ, aspirated મહાપ્રાણ, nasalised અનુનાસિક.
- Place: bilabial ઓષ્ઠ્ય, labiodental દંત્યોષ્ઠ્ય, dental દંત્ય, alveolar વર્ત્સ્ય, postalveolar પશ્ચ-વર્ત્સ્ય, retroflex મૂર્ધન્ય, palatal તાલવ્ય, velar કંઠ્ય, uvular અલિજિહ્વીય, pharyngeal ગ્રસનીય, glottal કાકલ્ય.
- Manner: plosive સ્પર્શ, nasal નાસિક્ય, trill પ્રકંપી, tap or flap થડકારવાળો, fricative સંઘર્ષી, lateral પાર્શ્વિક, approximant અર્ધસ્વર, click ક્લિક, implosive અંતઃસ્ફોટક, ejective બહિઃસ્ફોટક. Tone સૂર, stress ભાર, long દીર્ઘ.

## 10. Glossary

Every term of `terms.md`, in the same order. A slash separates forms or senses in the order of the English.

### The course and its parts

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| course | **કોર્સ** |  |
| path | **અભ્યાસક્રમ** | The school word for a syllabus. Not માર્ગ, not પાથ |
| unit | **યુનિટ** | Not એકમ (a unit of measure, a factory) |
| deck | **ડેક** | Neuter, no plural ending: 3 ડેક, આ ડેક |
| card | **કાર્ડ** | Neuter, no plural ending: નવાં કાર્ડ |
| lesson | **પાઠ** |  |
| session | **સેશન** | Not સત્ર |
| theme (of a deck) | **વિષય** | થીમ is kept for colours |
| topic | **ટૉપિક** |  |
| section / kind of deck | **પ્રકાર** |  |
| milestone (nothing is named so on screen) | **સીમાચિહ્ન** | Earned: {date}ના રોજ મળ્યું |
| beyond the course | **કોર્સ પછી** | Not કોર્સની પેલે પાર |
| coming / upcoming | **આવી રહ્યું છે** | Not આગામી |
| feature incoming | **ટૂંક સમયમાં આવશે** |  |
| situation | **પ્રસંગ** | Plural પ્રસંગો. Not પરિસ્થિતિ (a predicament) |
| sheet (of a situation) | **પાનું** |  |
| phrasebook | **રોજની વાતચીત** | Not વાક્યપોથી |

### What a card holds

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| word | **શબ્દ, શબ્દો** |  |
| phrase | **શબ્દપ્રયોગ** | Not શબ્દસમૂહ |
| sentence | **વાક્ય, વાક્યો** |  |
| meaning | **અર્થ** | Not મતલબ (Hindi, and rude in some lines) |
| meaning, other / sense | **બીજો અર્થ** |  |
| reading (of a word) | **અંગ્રેજી અક્ષરોમાં** | Used as a label: in English letters. Not વાંચન, not રોમનીકરણ |
| transliteration | **અંગ્રેજી અક્ષરોમાં** | Same as reading. Not લિપ્યંતરણ |
| Latin letters | **અંગ્રેજી અક્ષરો** | What people say. રોમન only as a script's name (scriptName latin) |
| pronunciation | **ઉચ્ચાર** | Not ઉચ્ચારણ |
| IPA | **IPA** |  |
| sound (of speech) | **ધ્વનિ** |  |
| sound (audio) | **સાઉન્ડ** | અવાજ is kept for voice |
| minimal pair / phonemic contrast | **મળતા ધ્વનિ** | Not લઘુતમ યુગ્મ |
| note | **નોંધ** |  |
| example | **ઉદાહરણ** |  |
| tag | **ટૅગ** |  |
| base word | **મૂળ શબ્દ** |  |
| form (of a word) | **રૂપ** | Not સ્વરૂપ |
| rule | **નિયમ** |  |
| table (of forms), cell | **કોઠો, ખાનું** | Not ટેબલ (furniture), not કોષ્ટક |
| picture | **ચિત્ર** | Image and picture are one word |
| recording | **રેકોર્ડિંગ** |  |
| fact | **જાણવા જેવું** | Today's fact: આજનું જાણવા જેવું. Not તથ્ય |
| set | **સેટ** |  |
| register | **બોલવાની ઢબ** | Not રજિસ્ટર |
| gender (grammar) | **લિંગ** | પુંલ્લિંગ, સ્ત્રીલિંગ, નપુંસકલિંગ |

### Scripts

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| script | **લિપિ** | Not સ્ક્રિપ્ટ |
| letter | **અક્ષર, અક્ષરો** |  |
| joined letters / conjunct | **જોડાક્ષર** |  |
| font | **ફૉન્ટ** |  |

### Skills and activities

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| skill | **આવડત** | Not કૌશલ્ય |
| Read (skill) | **વાંચવું** |  |
| Write (skill) | **લખવું** |  |
| Hear (skill) | **સાંભળવું** |  |
| Say / Speak (skill) | **બોલવું** |  |
| Grammar (skill) | **વ્યાકરણ** |  |
| Recognition | **ઓળખવું** | Not માન્યતા |
| seen / heard / spoken / written words | **જોયેલા / સાંભળેલા / બોલેલા / લખેલા શબ્દો** |  |
| reading (skill), passage | **ફકરો વાંચવો; ફકરો** |  |
| activity | **પ્રૅક્ટિસના પ્રકાર** | Not પ્રવૃત્તિ |

### Practice, review and memory

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| drill | **પ્રૅક્ટિસ** | Not ડ્રિલ, not કવાયત |
| practise, practice | **પ્રૅક્ટિસ, પ્રૅક્ટિસ કરો** | મહાવરો is in textbooks, not in speech; અભ્યાસ is study |
| question | **પ્રશ્ન** |  |
| review (the learner's) | **રિવિઝન; રિવિઝન કરો** | What students say. પુનરાવર્તન is the school word, long for a tile. Not સમીક્ષા |
| revise | **રિવિઝન કરો** | Same word as review |
| review (a line of the log) | **જવાબ** | Count answers, not રિવિઝન |
| review log | **જવાબોનો રેકોર્ડ** |  |
| due | **બાકી** | In full: રિવિઝન બાકી. Not નિયત |
| pending | **હવે પછી** |  |
| waiting | **બાકી / હજી નથી થયું** | Things do not રાહ જુએ |
| schedule, comes back | **ફરી આવે છે, ફરી આવશે** | Not શેડ્યૂલ |
| pace | **ઝડપ** | Not ગતિ |
| adjust to me | **તમને ફાવે એમ ગોઠવો** | Not મને અનુકૂળ કરો |
| remember / forget | **યાદ રહેવું / ભૂલવું** |  |
| known | **આવડે છે; આવડતા** | આવડવું is exactly to know in this sense. Not જાણીતું (famous) |
| learnt / learned | **શીખી લીધું; chip: શીખ્યા** |  |
| learning (state) | **શીખવાનું ચાલુ** | Chip: ચાલુ |
| new | **નવું; નવા શબ્દો** |  |
| taught | **શીખવેલું** |  |
| open / not open (a sentence) | **ખૂલ્યું / હજી ખૂલ્યું નથી** |  |
| leech | **વારંવાર ખોટા પડતા** | Never જળો |
| set aside / bring back | **બાજુ પર રાખો / પાછું લાવો** |  |
| reset (a card) | **પહેલેથી શરૂ કરો** | Not રીસેટ, which reads as a phone reset |
| miss | **ખોટું પડવું** | Not ચૂકી જવું |
| Again / Hard / Okay / Easy | **યાદ નથી / અઘરું / આવડ્યું / સહેલું** | All neuter, so no ભૂલી ગયો / ગઈ choice. Not સારું |
| right / not quite / almost | **સાચું / બરાબર નથી / લગભગ સાચું** | Not યોગ્ય |
| check (a typed answer) | **જવાબ તપાસો** |  |
| streak | **સળંગ … દિવસ** | Not સ્ટ્રીક, not સિલસિલો |
| daily minutes / quota | **રોજની મિનિટ** | Quota met: લક્ષ્ય પૂરું. Not ક્વોટા |
| catching up / keep going | **બાકી રહેલું રિવિઝન / હજી આગળ** |  |
| summary | **સારાંશ** |  |

### Level and progress

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| level | **લેવલ** | Not સ્તર |
| A1, A2, B1 | **A1, A2, B1** |  |
| find my level / placement | **તમારું લેવલ જાણો; લેવલ ટેસ્ટ** | Not સ્થાન નિર્ધારણ, not પરીક્ષા |
| placed (words, level) | **પહેલેથી આવડતા** | Not મૂકેલા |
| Beginner / Amateur / Fluent / Expert, Advanced | **સાવ નવું / થોડું આવડે છે / કડકડાટ / ઉસ્તાદ, સારું આવડે છે** | કડકડાટ is how Gujarati says fluent. Not અસ્ખલિત, not કલાપ્રેમી |
| progress | **પ્રગતિ** |  |
| mastery | **પકડ** | ભાષા પર પકડ is the idiom. Not નિપુણતા |
| badge, achievement | **બૅજ, સિદ્ધિ** | Page title: સિદ્ધિઓ |
| Start / Master (badges) | **શરૂઆત / પકડ** |  |
| locked / unlocked | **હજી નથી મળ્યું / મળ્યું** | Not તાળું |
| hours spent / left | **કેટલા કલાક થયા / કેટલા બાકી** |  |

### Languages and people

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| language you know / learn | **આવડતી ભાષાઓ / શીખો છો એ ભાષાઓ** |  |
| Know / Learn / Leave | **આવડે છે / શીખવું છે / રહેવા દો** |  |
| taught from | **શીખવવાની ભાષા** | Not …માંથી શીખવેલું |
| dialect | **બોલી** |  |
| native speaker | **માતૃભાષા તરીકે બોલનાર** | Not મૂળ વક્તા |
| profile | **પ્રોફાઇલ** |  |
| culture, culture item | **સંસ્કૃતિ** | An item: name its kind |
| proverb | **કહેવત** |  |
| creator | **સર્જક** |  |

### Voice

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| voice | **અવાજ** |  |
| text-to-speech | **ટેક્સ્ટ-ટૂ-સ્પીચ** |  |
| speech recogniser | **બોલેલું ઓળખવાની સુવિધા** | Not વાણી ઓળખકર્તા |
| AI listener | **AI શ્રોતા** |  |
| microphone | **માઇક્રોફોન** |  |
| play | **સાંભળો** | Name what the learner gets; not વગાડો |

### Reviewing decks (volunteers check decks)

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| review (of a deck), reviewing | **ચકાસણી, ડેકની ચકાસણી** | Must never share a word with રિવિઝન |
| reviewer | **ચકાસનાર** |  |
| check (a card) | **ચકાસો** |  |
| check for updates, short check | **અપડેટ છે કે નહીં જુઓ; નાની ટેસ્ટ** |  |
| looks right | **બરાબર છે** |  |
| suggest, suggestion | **સૂચવો, સૂચન** |  |
| proposal, proposed change | **સૂચવેલો ફેરફાર** | Not પ્રસ્તાવ (also a marriage offer) |
| accept / reject | **સ્વીકારો / નકારો** | Reject is not રદ (that is Cancel) |
| flag | **ભૂલ બતાવો** | Flagged: ભૂલ બતાવી. Not ફ્લૅગ |
| mark done / sign off | **ચકાસણી પૂરી** |  |
| offensive word, rude word | **વાંધાજનક શબ્દ** | One word for both. Not અશ્લીલ for all of them |
| sound-alike / look-alike | **સાંભળવામાં સરખા / દેખાવમાં સરખા** |  |
| confusable | **ગૂંચવતા શબ્દો** |  |
| unverified / verified | **હજી ચકાસ્યું નથી / ચકાસેલું** |  |
| report | **જાણ કરો** | Report a problem: સમસ્યા જણાવો |

### Dictionary

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| dictionary, entry | **શબ્દકોશ, શબ્દ** |  |
| synonym / antonym | **સમાનાર્થી / વિરુદ્ધાર્થી શબ્દ** |  |
| etymology, origin | **શબ્દનું મૂળ** | Not વ્યુત્પત્તિ |
| part of speech | **શબ્દનો પ્રકાર** | School grammar: સંજ્ઞા, ક્રિયાપદ, વિશેષણ, સર્વનામ, અનુગ |
| source, licence, credit | **સ્રોત, લાઇસન્સ, નામ** | Credit is the name, never શ્રેય |

### Files, app and phone

| English | Gujarati | Why, and what is rejected |
|---|---|---|
| download / install / remove | **ડાઉનલોડ / ઇન્સ્ટૉલ / કાઢી નાખો** | Not હટાવો (Hindi) |
| delete | **ડિલીટ કરો** | Keeps it apart from કાઢી નાખો |
| update | **અપડેટ** | Not અદ્યતન |
| version / revision | **વર્ઝન / આવૃત્તિ** |  |
| backup / restore | **બૅકઅપ / રિસ્ટોર** |  |
| import / export | **ઇમ્પોર્ટ / એક્સપોર્ટ** | Not આયાત / નિકાસ (trade) |
| app log | **ઍપ લૉગ** |  |
| private language, package | **પ્રાઇવેટ ભાષા, પૅકેજ** | Not પોતાની ભાષા (one's mother tongue) |
| built-in | **ઍપ સાથે આવેલું** | Not અંતર્નિર્મિત |
| retired id | **રદ થયેલો id** | Not નિવૃત્ત (a pensioner) |
| offline / online, connection | **ઑફલાઇન / ઑનલાઇન, ઇન્ટરનેટ** | No connection: ઇન્ટરનેટ નથી |
| reminder, notification | **રિમાઇન્ડર, નોટિફિકેશન** |  |
| appearance: theme, contrast | **થીમ, કૉન્ટ્રાસ્ટ** | સિસ્ટમ મુજબ / લાઇટ / ડાર્ક |
| tap / long-press / swipe | **ટૅપ કરો / દબાવી રાખો / સ્વાઇપ કરો** |  |
| switch on / off | **ચાલુ કરો / બંધ કરો** |  |

## 11. The standard: 30 real strings

Imitate these. They follow the glossary above.

**1. `commonCardCount`**

- EN: {count, plural, =0{No cards} =1{1 card} other{{count} cards}}
- GU: {count, plural, =0{કોઈ કાર્ડ નથી} =1{{count} કાર્ડ} other{{count} કાર્ડ}}
- {count} in the =1 branch, never a literal 1

**2. `commonDecksFailedBody`**

- EN: Something went wrong reading the decks that came with the app. Try again, and report it if it keeps happening.
- GU: ઍપ સાથે આવેલાં ડેક વાંચવામાં કંઈક ગરબડ થઈ. ફરી પ્રયત્ન કરો; વારંવાર આવું થાય તો અમને જાણ કરો.
- Say what happened, then what to do. No apology

**3. `commonNotSavedBody`**

- EN: The app can’t save to its database right now, so your latest reviews are kept in memory only and are gone if it closes before saving works again.
- GU: ઍપ અત્યારે ડેટાબેઝમાં સેવ કરી શકતી નથી, એટલે તમારા છેલ્લા જવાબો ફક્ત મેમરીમાં છે. ફરી સેવ થવા માંડે એ પહેલાં ઍપ બંધ થશે તો એ જવાબો જતા રહેશે.
- One long English sentence becomes two or three. Review here is a logged answer

**4. `todayStreak`**

- EN: {count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}
- GU: {count, plural, =0{હજી સળંગ દિવસ શરૂ થયા નથી} =1{સળંગ {count} દિવસ} other{સળંગ {count} દિવસ}}
- In a row comes first

**5. `todaySkillReviseBody`**

- EN: Revise {count, plural, =1{the 1 word} other{all {count} words}} you know in it? Every answer counts: a miss brings a word back sooner, a right one pushes it a little further out.
- GU: આમાં આવડતા {count, plural, =1{{count} શબ્દનું} other{{count} શબ્દોનું}} રિવિઝન કરવું છે? દરેક જવાબ ગણાય છે: ખોટો પડે તો શબ્દ વહેલો પાછો આવે છે, સાચો પડે તો થોડો મોડો.
- The case ending goes on the noun inside the branch

**6. `todayDailyCatchingUpPlan`**

- EN: {reviews, plural, =1{1 review} other{{reviews} reviews}}, about {minutes} min. At {goal} min a day you will catch up in {days, plural, =1{1 day} other{{days} days}}.
- GU: {reviews, plural, =1{{reviews} કાર્ડનું} other{{reviews} કાર્ડનું}} રિવિઝન બાકી, આશરે {minutes} મિનિટ લાગશે. રોજ {goal} મિનિટ કરશો તો {days, plural, =1{{days} દિવસમાં} other{{days} દિવસમાં}} બધું પતી જશે.
- Two sentences, each short

**7. `minutesCards`**

- EN: About {cards} cards a day, at {seconds} seconds a card. Reviews come first; some new words always fit.
- GU: કાર્ડ દીઠ {seconds} સેકન્ડ ગણીએ તો રોજ આશરે {cards} કાર્ડ. પહેલાં રિવિઝન આવે છે, પણ થોડા નવા શબ્દો રોજ હોય જ છે.
- The condition moves to the front

**8. `pathLevelA1`**

- EN: Introduce yourself, ask about people and places
- GU: પોતાનો પરિચય આપવો, લોકો અને જગ્યાઓ વિશે પૂછવું
- A list of abilities: verbal nouns, no full stop

**9. `unitSentencesNote`**

- EN: A sentence opens when its words and rules are known. Reviews never wait.
- GU: વાક્યના શબ્દો અને નિયમો આવડી જાય ત્યારે એ ખૂલે છે. રિવિઝન એના માટે અટકતું નથી.
- Reviews do not wait: recast, because a thing cannot wait

**10. `deckUnreviewed`**

- EN: No {language} speaker has checked this deck yet. If you speak {language}, please report any mistake you find.
- GU: {language} ભાષા જાણતી કોઈ વ્યક્તિએ હજી આ ડેક ચકાસ્યું નથી. તમને {language} આવડતી હોય તો ભૂલ દેખાય ત્યારે જાણ કરો.
- The word for language stands after the hole and takes the ending

**11. `drillTypeLatin`**

- EN: Type it in Latin letters, e.g. {example}
- GU: અંગ્રેજી અક્ષરોમાં લખો, જેમ કે {example}
- Field label, no full stop

**12. `drillUnheardNoMatch`**

- EN: Didn’t catch that. Say it again.
- GU: સમજાયું નહીં. ફરી એક વાર બોલો.
- Spoken and short

**13. `drillUnheardPermission`**

- EN: Fluenough can’t use the microphone. Allow it in your phone’s settings, under Apps, Fluenough, Permissions.
- GU: Fluenough માઇક્રોફોન વાપરી શકતી નથી. ફોનના સેટિંગમાં ઍપ, Fluenough, પરવાનગીઓ ખોલીને માઇક્રોફોન ચાલુ કરો.
- The phone's own menu names; check them on a phone

**14. `feedbackTypo`**

- EN: Almost. Did you mean {answer}?
- GU: લગભગ સાચું. {answer} લખવું હતું?
- The hole stands bare

**15. `rateInterval`**

- EN: {days, plural, =0{today} =1{1 day} other{{days} days}}
- GU: {days, plural, =0{આજે} =1{{days} દિવસ} other{{days} દિવસ}}
- Under a narrow button

**16. `leechesIntro`**

- EN: {count, plural, =1{Cards missed once or more.} other{Cards missed {count} or more times.}} Drilling them harder rarely helps: read the note, then reset or set them aside.
- GU: {count, plural, =1{ઓછામાં ઓછાં {count} વાર ખોટાં પડેલાં કાર્ડ.} other{ઓછામાં ઓછાં {count} વાર ખોટાં પડેલાં કાર્ડ.}} એ જ રીતે વારંવાર કરવાથી ખાસ ફાયદો થતો નથી: નોંધ વાંચો, પછી પહેલેથી શરૂ કરો અથવા બાજુ પર રાખો.
- The names of the two actions match their buttons

**17. `onboardingWelcomeBody`**

- EN: Learn the basics of a new language with drills that come back just before you’d forget them.
- GU: નવી ભાષાની પાયાની વાતો શીખો. શબ્દો બરાબર ભૂલવાની અણીએ ફરી સામે આવે છે.
- First line a new user reads: keep it plain

**18. `onboardingTourReviewsBody`**

- EN: Cards you know wait longer each time, cards you miss come back sooner, and Today shows what’s due.
- GU: આવડતાં કાર્ડ દર વખતે મોડાં પાછાં આવે છે, ખોટાં પડેલાં કાર્ડ વહેલાં. શું બાકી છે એ “આજે” પાના પર દેખાય છે.
- The tab's name in quotes, exactly as on the tab

**19. `settingsAdjustHelp`**

- EN: Fits your reviews to how well you remember each skill. Worked out on this phone from your answers. Nothing is sent anywhere.
- GU: દરેક આવડતમાં તમને કેટલું યાદ રહે છે એ પ્રમાણે રિવિઝનના દિવસો ગોઠવાય છે. આ ગણતરી તમારા જવાબો પરથી આ ફોનમાં જ થાય છે. ક્યાંય કશું મોકલાતું નથી.
- Three plain facts, in order

**20. `paceComesBack`**

- EN: A {mode, select, recognition{seen word} production{written word} listening{heard word} speaking{spoken word} grammarUnderstood{form's meaning} grammar{form} reading{passage question} readScript{letter you read} writeScript{letter you write} other{word}} you get right comes back in {days, plural, =1{1 day} other{{days} days}}, not {was}.
- GU: {mode, select, recognition{જોયેલો શબ્દ} production{લખેલો શબ્દ} listening{સાંભળેલો શબ્દ} speaking{બોલેલો શબ્દ} grammarUnderstood{રૂપનો અર્થ} grammar{રૂપ} reading{ફકરાનો પ્રશ્ન} readScript{વાંચેલો અક્ષર} writeScript{લખેલો અક્ષર} other{શબ્દ}} બરાબર આવડે તો હવે {was} નહીં, {days, plural, =1{{days} દિવસ} other{{days} દિવસ}} પછી ફરી આવે છે.
- Select fragments are bare nouns; the frame must agree with every one of them

**21. `deckDownloadsRemoveBody`**

- EN: Its decks are deleted from this phone, and it leaves the languages you learn. Your progress is kept, and comes back if you download {language} again.
- GU: એનાં ડેક આ ફોનમાંથી નીકળી જશે અને એ ભાષા તમારી શીખવાની ભાષાઓમાં નહીં રહે. તમારી પ્રગતિ સચવાઈ રહેશે; {language} ફરી ડાઉનલોડ કરશો તો પાછી મળી જશે.
- Uses remove, not delete: progress is kept

**22. `languagesToastSkill`**

- EN: {name}: {state, select, learn{you’re learning {skill}} know{you already know {skill}} other{not learning {skill} now}}
- GU: {name}: {state, select, learn{{skill} શીખો છો} know{{skill} આવડે છે} other{{skill} હમણાં નથી શીખતા}}
- The phrase keys must fit this frame: see section 3

**23. `reviewGuideRulesMeaning`**

- EN: The meaning never changes. You may say a card better: a more common word, another register, a correct spelling. You may not make it say something else: “Good morning” never becomes “goodbye”.
- GU: અર્થ ક્યારેય બદલાતો નથી. વાત વધુ સારી રીતે કહી શકો: વધુ પ્રચલિત શબ્દ, બોલવાની બીજી ઢબ, સાચી જોડણી. પણ અર્થ બદલાઈ જાય એવું ન લખી શકો: “Good morning” ક્યારેય “goodbye” ન બને.
- English examples stay in English

**24. `reviewWaitingCardsLeft`**

- EN: {count, plural, =0{Every card checked: sign it off} =1{1 card left to check} other{{count} cards left to check}}
- GU: {count, plural, =0{બધાં કાર્ડ ચકાસાઈ ગયાં: હવે ચકાસણી પૂરી કરો} =1{{count} કાર્ડ ચકાસવાનું બાકી} other{{count} કાર્ડ ચકાસવાનાં બાકી}}
- Reviewer's words, never the learner's

**25. `reviewThanksBy`**

- EN: {count, plural, =0{Checked by {code}} =1{Checked by {code} and 1 other} other{Checked by {code} and {count} others}}
- GU: {count, plural, =0{ચકાસનાર: {code}} =1{ચકાસનાર: {code} અને બીજી {count} વ્યક્તિ} other{ચકાસનાર: {code} અને બીજા {count} જણ}}
- People are counted with their own word

**26. `reviewOffensiveWhyUnderstand`**

- EN: Fluenough teaches them so that learners understand abuse when they hear it, and never say a word without knowing what it means. Learners only ever recognise them: they are never asked to type or say one.
- GU: Fluenough આ શબ્દો એટલા માટે શીખવે છે કે કોઈ ગાળ આપે તો શીખનારને સમજાય, અને અર્થ જાણ્યા વગર એ પોતે ક્યારેય ન બોલી બેસે. આ શબ્દો ફક્ત ઓળખવાના હોય છે: લખવાનું કે બોલવાનું ક્યારેય કહેવાતું નથી.
- The reason first, then what the app does

**27. `privateRetiredBody`**

- EN: When an update drops a card, its id is retired: {now} now{earlier, plural, =0{} other{, {earlier} from earlier revisions}}. Your history on it stays. No later revision may give a retired id to a different card; the app refuses that file, so old progress never lands on the wrong card.
- GU: અપડેટમાં કોઈ કાર્ડ નીકળી જાય ત્યારે એનો id રદ થાય છે: હમણાં {now}{earlier, plural, =0{} other{, અગાઉની આવૃત્તિઓમાંથી {earlier}}}. એ કાર્ડ પરના તમારા જવાબો રહે છે. પછીની કોઈ આવૃત્તિ રદ થયેલો id બીજા કાર્ડને આપી શકતી નથી; આપે તો ઍપ એ ફાઇલ લેતી નથી, એટલે જૂની પ્રગતિ ક્યારેય ખોટા કાર્ડ પર જતી નથી.
- The empty =0 branch is kept

**28. `speechOnlineAlertBody`**

- EN: Your phone can’t recognise {language} offline, so speaking questions are skipped. On the Voices page you can allow online recognition, which sends what you say to your phone’s speech service.
- GU: તમારો ફોન {language} ભાષા ઑફલાઇન ઓળખી શકતો નથી, એટલે બોલવાના પ્રશ્નો છોડી દેવાય છે. “અવાજ” પાના પર તમે ઑનલાઇન ઓળખવાની પરવાનગી આપી શકો; ત્યારે તમે જે બોલો એ તમારા ફોનની સ્પીચ સર્વિસને મોકલાય છે.
- The page name is the settingsVoices label

**29. `searchTaughtIn`**

- EN: In {deck} and {count, plural, one{1 more deck} other{{count} more decks}}
- GU: {deck} અને {count, plural, one{બીજા {count} ડેકમાં} other{બીજાં {count} ડેકમાં}}
- The English literal 1 becomes {count}

**30. `nativeChoiceTitle`**

- EN: Learn {language} from
- GU: {language} કઈ ભાષામાં શીખવી છે?
- A question, not a calque of from

## 12. For a native speaker to check, most important first

1. **રિવિઝન** for review, against પુનરાવર્તન. Chosen because it is said, and is shorter.
2. **અંગ્રેજી અક્ષરોમાં** for reading, transliteration and Latin letters. Everyone understands it, but it is loose: jānā is not English, and it could puzzle in a French or Spanish course.
3. **યાદ નથી / અઘરું / આવડ્યું / સહેલું** as the four rating buttons.
4. **આવડત** for skill, and **આવડે છે** for known, side by side. They share a root; is that clear or confusing?
5. **ડેક** as a neuter noun with no plural.
6. **જાણવા જેવું** for a fact, and **પ્રસંગ** for a situation (it also means a wedding or function).
7. **કડકડાટ** for Fluent, **ઉસ્તાદ** for Expert: warm, or too playful?
8. **પકડ** for mastery as a page title.
9. Android's own Gujarati for text-to-speech, permissions and speech recognition.
10. **AI શ્રોતા**, a coined name.

## 13. Before handing in

1. Same keys as `app_en.arb`; `"@@locale": "gu"`, `appTitle` Fluenough, `localeOwnName` ગુજરાતી, `localeOwnIso639_3` guj.
2. Same placeholders in every message, braces balanced, `select` codes untouched.
3. Search for ૦-૯, ।, એપ, ઓફલાઇન, કૃપા, વપરાશકર્તા, નિષ્ફળ, હટાવો, પુનરાવર્તન, કરવામાં આવ, and a literal 1 inside `one{` or `=1{`. Each hit needs a reason or a fix.
4. Read ten random lines aloud. If one sounds like a form, rewrite it.
