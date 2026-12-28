# Fluenough core terms

The 149 recurring terms of the interface that must be rendered the same way everywhere, and what each means **in this app**. Language-neutral: use it for any target language. Each language's style sheet gives its own words, in the same order. Keys are examples from `app_en.arb`, not the full list.

## Read this first

- **Review has four uses in English.** The learner meets a due card again (sense 1); one recorded answer in the log (sense 2); a volunteer checks a deck for mistakes (sense 3); and Revise, going over known words when nothing is due, which may share a word with sense 1. Senses 1 and 3 must never share a word: a learner's screen and a reviewer's screen would become indistinguishable.
- **Check** is also three things: submit a typed answer, look over a card as a reviewer, look for updates. A "short check" is the level test.
- **Reading** is a word's Latin spelling (jānā), or the skill of reading, or a reading passage.
- **Sound** is a speech sound, or the phone's audio.
- **Theme** is a deck's subject, or the app's colours. **Topic** is a third thing: a page that gathers cards.
- **Script** is always a writing system. **Known, learnt, learning, new** are statuses and appear beside each other; keep the four distinct.
- **Remove** takes something off the phone and keeps progress; **delete** destroys it. Keep two verbs.
- Do not translate: Fluenough, IPA, PIN, A1, A2, B1, id, product and licence names, file extensions, search tokens such as `kind:` and `status:`, and the codes before the braces in `select` messages.
- Names of buttons and screens quoted inside a sentence must match the word used on that button. Example: `deckDownloadsAutoOff` quotes `deckDownloadsCheck`.
- `{language}` and similar placeholders may be filled with an English name, so do not attach a case ending to them unless your script allows it.
- Plurals: in Hindi, Gujarati and Bengali the category `one` covers 0 as well as 1, so write the placeholder, never a literal 1, in `one{}` or `=1{}`. In Tamil and Telugu `one` is 1 only; the placeholder is still safe.


## The course and its parts

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **course** | Everything the app teaches of one language, taught from another language the learner knows. | Decks, Add a language, reviewing | `languagesNoCourse`, `decksCourseHeading`, `pickerSectionCourse` |
| **path** | The ordered list of a course's units that the learner moves along, with milestones. Not a file path and not a road. | Decks tab | `decksPathButton`, `pathCourseProgress`, `findLevelPercentRange` |
| **unit** | One numbered step of the path: a few decks on one theme. | Path, unit screen | `pathUnitNumber`, `unitDecks`, `pathUnitsToGo` |
| **deck** | One file of cards. The basic thing downloaded, opened, added and reviewed. | Everywhere | `navDecks`, `commonDecksFailed`, `unitDecks` |
| **card** | One item of a deck: a word, phrase, sentence or letter with its meaning. Also what is counted as due. | Everywhere | `commonCardCount`, `situationCardDetails`, `reviewCardOf` |
| **lesson** | The day's teaching of new cards. New words come only in lessons. | Today, summary | `summaryLesson`, `summaryAnotherLesson`, `achvFirstLesson` |
| **session** | One sitting of questions, from start to summary. | Drill screen, summary | `drillEndSession`, `summaryTitle`, `drillEndTitle` |
| **theme (of a deck)** | The subject a deck or unit teaches, such as Family or Food. A different word from the colour theme and, if possible, from topic. | Decks, search, reviewing | `deckMetaTheme`, `searchTokenThemeLine`, `reviewGuideRulesTheme` |
| **topic** | A page that gathers cards from many decks on one point, such as a verb form. | Search, topic pages | `searchKindTopics`, `topicDrill`, `topicRelated` |
| **section / kind of deck** | What sort of deck it is: vocabulary, grammar, script, reading. | Deck header, search | `deckKindVocabulary`, `deckKindGrammar`, `searchTokenKindLine` |
| **milestone (nothing is named so on screen)** | A point on the path such as First deck finished or Script learned; earned with a date. | Path | `pathFirstDeck`, `pathScriptLearned`, `pathEarnedOn` |
| **beyond the course** | Optional songs, films and books after the path ends. | End of the path | `pathBeyondTitle`, `pathBeyondBody` |
| **coming / upcoming** | Planned, not written yet. About a unit, a situation or a language. | Path, Today, Add a language | `pathComing`, `situationUpcoming`, `languagesComingSoon` |
| **feature incoming** | Built or planned, not switched on in this version. | Badges on disabled controls | `incomingBadge`, `incomingSnackBar` |
| **situation** | A real-life setting (taxi, doctor, bank) with one sheet of words and phrases for it. | Today, search | `todaySituationsTitle`, `situationsEditTitle`, `searchTagSituation` |
| **sheet (of a situation)** | The page of phrases and words for one situation. Elsewhere sheet is only a developer's word for a pop-up. | Situations | `situationPractise`, `situationEmpty`, `situationAlsoOn` |
| **phrasebook** | Short everyday phrases taught whole, before their grammar. | Unit screen | `unitPhrasebook`, `unitSectionPhrasebook` |

## What a card holds

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **word** | A word of the language being learnt. Also the Words tab, which is the dictionary. | Everywhere | `navWords`, `unitSectionWords`, `reviewPartWord` |
| **phrase** | A few words that go together, not a full sentence. | Situations, dictionary, teach card | `situationPhrases`, `teachNewPhrase`, `wordsCardFitPhrase` |
| **sentence** | A full sentence. It opens once its words and rules are known. | Unit screen, Progress | `unitSectionSentences`, `progressSentencesTitle`, `drillClozePrompt` |
| **meaning** | What the word means, in the learner's language. | Questions, cards, reviewing | `reviewPartMeaning`, `drillChooseMeaning`, `drillMatchMeanings` |
| **meaning, other / sense** | Another meaning of the same word. | Word sheet, reviewing | `cardOtherMeaningsTitle`, `reviewPartSenses`, `reviewAddSense` |
| **reading (of a word)** | How the word is written in Latin letters, such as jānā. A property of a card. Never the act of reading. | Cards, settings, reviewing | `settingsRomanisation`, `reviewPartReading`, `contentReasonReading` |
| **transliteration** | The same thing as reading, under another English name. | Answer mode, IPA setting | `drillInputTranslit`, `settingsIpaReplaces` |
| **Latin letters** | The Roman alphabet, as something to type in or to learn with. | Drills, language sheet | `drillTypeLatin`, `pickerScriptOff`, `placementTransliterate` |
| **pronunciation** | How a word is said, shown in IPA. | Cards, dictionary, settings | `settingsIpa`, `teachPronunciationTitle`, `wordsEntrySound` |
| **IPA** | The International Phonetic Alphabet. Name of an alphabet and of a course. | Cards, keyboard, settings | `ipaKeyboard`, `reviewPartIpa`, `soundsOfWordOfferTitle` |
| **sound (of speech)** | A speech sound, such as a vowel; what minimal pairs and the IPA course are about. Not the phone's volume. | IPA course, minimal pairs | `pairCompareSounds`, `soundsOfWordLabel`, `ipaExampleSounds` |
| **sound (audio)** | Audio from the phone, on or off. | Settings, sound check | `settingsSound`, `speakerSoundOff`, `languagesCheckSoundOk` |
| **minimal pair / phonemic contrast** | Two words or letters that differ by one similar sound. | Drills, settings, reviewing | `skillPair`, `skillPairSettingsTitle`, `reviewPartPairs` |
| **note** | A short explanation on a card. Also the reviewer's comment field. | Cards, reports | `cardNoteTitle`, `reviewPartNotes`, `contentReportNote` |
| **example** | A sentence showing the word in use. | Cards, dictionary, reviewing | `drillExample`, `cardExamples`, `reviewPartExample` |
| **tag** | A label that groups cards across decks. | Progress, deck page | `statsWeakestTags`, `deckTagsLabel`, `cardTags` |
| **base word** | The dictionary word a form is built on. | Word sheet, reviewing | `cardBases`, `reviewPartBase`, `reviewSuggestBases` |
| **form (of a word)** | One inflected shape of a word: plural, past and so on. | Grammar drills, dictionary | `unitRuleShowTable`, `drillChooseForm`, `ruleFormsTitle` |
| **rule** | One grammar pattern, taught and counted as an item. | Unit screen, Progress | `unitSectionRules`, `progressRulesTitle`, `ruleCardKind` |
| **table (of forms), cell** | The grid of a rule's forms; each cell is a question. | Unit screen, drills | `unitRuleShowTable`, `unitRuleCells`, `achvGroupGrammarTables` |
| **picture** | The drawing or photo on a card. | Picture questions, reports | `drillChoosePicture`, `deckImages`, `reviewPartPicture` |
| **recording** | A person's recorded voice for a word; also the learner's own take. | Cards, speaking drill, credits | `deckRecordings`, `sayYourRecording`, `reviewPartRecording` |
| **fact** | One short true thing about a language, shown each day; also listed on cards. | Today, settings | `todayFactTitle`, `settingsFactLanguages`, `wordSheetFacts` |
| **set** | A small group of related words or forms taught together. | Lessons, badges | `setTitle`, `setFullList`, `achvTabSets` |
| **register** | How formal a word is. | Reviewing, topics | `reviewPartRegister`, `topicKindRegister`, `reviewTagWrongRegister` |
| **gender (grammar)** | Masculine, feminine, neuter. | Dictionary, reviewing | `reviewPartGender`, `wordsGenderM`, `teachFormFeminine` |

## Scripts

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **script** | A writing system. Never code, never a play's script. | Everywhere | `skillScript`, `pickerSectionScripts`, `deckKindScript` |
| **letter** | One letter of a script. | Script units, placement | `pathUnitLetters`, `unitSectionLetters`, `findLevelScriptWhichLetter` |
| **joined letters / conjunct** | Two or more consonants written as one shape. | Placement results | `placementScriptJoined`, `placementScriptLetters` |
| **font** | The file that draws a script. | Look and language | `fontsRowTitle`, `fontCheckNoCost`, `sourcesFonts` |

## Skills and activities

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **skill** | One of the ways a word is practised and scheduled on its own: read, hear, say, write, grammar, script. | Today, Progress, Languages | `topicSkills`, `achvTabSkills`, `progressStarTitle` |
| **Read (skill)** | Seeing a word or text and understanding it. | Languages, Progress | `languagesSkillRead`, `progressSkillRead`, `findLevelSkillRead` |
| **Write (skill)** | Producing the word by typing it. | Today, Languages | `skillProduction`, `languagesSkillWrite`, `topicSkillWrite` |
| **Hear (skill)** | Hearing a word and understanding it. | Today, Languages | `skillListening`, `languagesSkillHear`, `topicSkillHear` |
| **Say / Speak (skill)** | Saying the word aloud. | Today, Languages | `skillSpeaking`, `languagesSkillSpeak`, `topicSkillSay` |
| **Grammar (skill)** | Understanding and producing the right form. | Today, settings | `skillGrammar`, `skillGrammarSettingsOn`, `paceSkillName` |
| **Recognition** | Seeing a word and choosing its meaning; the first step of a lesson. | Deck screen | `skillRecognition`, `skillRecognitionDeckDesc` |
| **seen / heard / spoken / written words** | Everyday names of the skills in Settings: words met by eye, by ear, by mouth, by hand. | Settings, How you learn | `skillRecognitionSettingsTitle`, `skillListeningSettingsTitle`, `adjustedSame` |
| **reading (skill), passage** | Reading a short text and answering about it. | Reading decks | `skillReading`, `readingPassage`, `deckPassages` |
| **activity** | A kind of question that can be switched on or off. | Settings | `settingsRowActivities`, `settingsSumActivitiesAllOn` |

## Practice, review and memory

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **drill** | To be asked questions on something; a run of such questions. Same family as practise. | Topics, empty screens | `topicDrill`, `drillEmptyTitle`, `voicesIntro` |
| **practise, practice** | To work on something now, by choice. | Unit, tag and deck buttons | `deckPractice`, `situationPractise`, `culturePractise` |
| **question** | One thing asked. | Drills, placement | `findLevelSkipQuestion`, `readingToQuestions`, `scriptTestProgress` |
| **review (the learner's)** | Meeting a known card again on the day it is due. SENSE 1 of four uses of review. | Today, Progress, How you learn | `todayDailyReviewMinutes`, `paceReviews`, `whyClosedReviewsNeverWait` |
| **revise** | To go over known words again though nothing is due. | Skill tiles, situations | `todaySkillRevise`, `situationRevise` |
| **review (a line of the log)** | One recorded answer. SENSE 2: every answer is logged as a review, new words included. | Your data, import, restore | `settingsImported`, `settingsBackupReviews`, `settingsSumData` |
| **review log** | The stored list of every answer; progress is worked out from it. | Your data | `settingsExport`, `settingsDataLog`, `settingsDeleteWarning` |
| **due** | Its day has come: the card should be reviewed now. | Badges, Today, reminder | `commonDueBadge`, `todayDueSection`, `reminderNotificationBody` |
| **pending** | A deck that is next to be taught, with nothing due. | Deck badge | `commonPendingBadge` |
| **waiting** | Not done yet. Of things, not of people. | Downloads, reviews to send | `downloadsWaiting`, `reviewSentWaiting`, `deckDownloadsWaiting` |
| **schedule, comes back** | When a card returns. Mostly said as comes back. | How you learn, ratings | `paceComesBack`, `rateButtonSemantics`, `onboardingTourReviewsBody` |
| **pace** | How fast cards return for this learner. | How you learn | `howYouLearnCardMore`, `paceNotYet`, `howYouLearnWorking` |
| **adjust to me** | Fit the return of cards to how well this learner remembers. | Settings | `settingsAdjust`, `adjustedTitle`, `settingsAdjustHelp` |
| **remember / forget** | To have or lose a word from memory. | How you learn, ratings | `adjustedFewer`, `searchStatusForgetting`, `rateAgain` |
| **known** | Counted as learnt: last answer right and likely to be remembered. | Unit, Progress, dictionary | `unitKnown`, `progressKnown`, `wordsBarLabel` |
| **learnt / learned** | Taken in fully, by a stricter or looser rule on different screens. | Lesson notice, search, path | `learnLearned`, `searchStatusLearnt`, `pathWordsLearned` |
| **learning (state)** | Started, not yet known. | Unit, search, dictionary | `unitLearning`, `searchStatusLearning`, `achvLearning` |
| **new** | Never answered yet. | Lessons, unit, dictionary | `unitNew`, `todayNewWords`, `teachNewWord` |
| **taught** | Shown in a lesson, whether or not it stuck. | Progress | `progressOfTaught`, `statsTagNothingTaughtYet` |
| **open / not open (a sentence)** | A sentence whose words and rules are all known, so it can be asked. | Unit screen, Progress | `progressOpen`, `unitNotOpen`, `whyClosedTitle` |
| **leech** | A card missed again and again. | Progress | `leechesTitle`, `statsLeeches`, `statsLeechesSubtitle` |
| **set aside / bring back** | Stop asking a card for now / start asking again. | Leeches, search | `leechesSetAside`, `leechesBringBack`, `searchStatusSetAside` |
| **reset (a card)** | Forget its history and start it as new. | Leeches | `leechesReset`, `leechesMetaReset` |
| **miss** | To answer wrongly. | Leeches, placement | `leechesLapsesSemantics`, `placementWordsMissed` |
| **Again / Hard / Okay / Easy** | The learner's own rating of how well they remembered; four narrow buttons in a row. | Rating row | `rateAgain`, `rateHard`, `rateGood`, `rateEasy` |
| **right / not quite / almost** | The verdict on an answer. | Feedback | `feedbackCorrect`, `feedbackWrong`, `feedbackTypo` |
| **check (a typed answer)** | Submit the answer. SENSE 1 of check. | Typing drills | `drillCheck`, `placementCheck` |
| **streak** | Days in a row with a review. | Today, widget, badges | `todayStreak`, `homeWidgetStreak`, `summaryStreak` |
| **daily minutes / quota** | How many minutes a day the learner chose. | Today, Languages | `minutesTitle`, `progressDayMet`, `languagesMinutesLabel` |
| **catching up / keep going** | Clearing piled-up reviews / going on after the day's minutes. | Today, summary | `todayDailyCatchingUp`, `summaryKeepGoing` |
| **summary** | The screen after a session. | Drills | `summaryTitle`, `todayDailyDoneOpens` |

## Level and progress

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **level** | How far a skill or the learner has come: A1, A2, B1, or Beginner to Expert. | Progress, placement | `progressLevelTitle`, `pickerSectionLevel`, `pathLevelReached` |
| **A1, A2, B1** | The CEFR level codes. | Everywhere | `progressLevelA1`, `pathAchievement`, `languagesTileStatusA1` |
| **find my level / placement** | The short test that decides where to start. | Languages, first launch | `placementFind`, `languagesFindLevel`, `languagesDeletePlacement` |
| **placed (words, level)** | Credited by that test, not taught here. | Progress, Languages | `placedReviewRow`, `progressLevelPlaced`, `progressOfTaughtPlaced` |
| **Beginner / Amateur / Fluent / Expert, Advanced** | Self-chosen or found level names. | Find my level | `findLevelBeginner`, `findLevelLevelFluent`, `findLevelExpert` |
| **progress** | How much has been learnt; also the Progress tab. | Tab, Settings, restore | `navProgress`, `webStorageKeptDesc`, `deckDownloadsRemoveBody` |
| **mastery** | How well a skill is held, as a share of the course to B1. | Progress star | `progressStarTitle`, `progressMasteryChart`, `progressStarOverall` |
| **badge, achievement** | A reward shown with an icon and a date. | Achievements page | `achvTitle`, `achvNewBadge`, `pathAchievement` |
| **Start / Master (badges)** | First step / high bar of a skill. | Achievements | `achvStart`, `achvMaster`, `achvSkillFull` |
| **locked / unlocked** | Cannot be earned yet / newly gained. | Achievements, summary | `achvLocked`, `achvEntryCount`, `summaryUnlockedTitle` |
| **hours spent / left** | Study time so far / estimated time to B1. | Progress | `progressHoursSpentTitle`, `progressHoursLeftTitle` |

## Languages and people

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **language you know / learn** | Languages already spoken / being learnt. | Languages | `settingsSpoken`, `settingsLearn`, `languagesStateKnow` |
| **Know / Learn / Leave** | The three states of a skill pill. | Languages | `languagesStateKnow`, `languagesStateLearn`, `languagesStateLeave` |
| **taught from** | The language the explanations are written in. | Language cards | `pickerTaughtFrom`, `nativeChoiceTitle`, `downloadsTaughtFrom` |
| **explained in** | The language a course's lessons are explained in. The same idea as "taught from", on the screens of the language page. | Language page, course cards | `explainedIn`, `explainedInBorrowedLabel`, `explainSheetTitle` |
| **Not yet / A little / I get by / Well** | The four levels of a skill, from none to fluent. "I get by" must fit a stop on a slider: ठीक (Hindi), মোটামুটি (Bengali). | Language page | `levelNotYet`, `levelLittle`, `levelGetBy`, `levelWell` |
| **dialect** | The one variety the course teaches. | Language details | `languagesDialectLabel`, `languagesInfoDialect` |
| **native speaker** | Someone who grew up with the language. | Reviewing, verification | `languagesVerifiedHeading`, `reviewReasonNotNative` |
| **profile** | One person's separate progress on the phone. | Settings, picker | `profilesAdd`, `settingsRowProfiles` |
| **culture, culture item** | Proverbs, songs, verse and works of a language; one of them. | Decks, Today, Languages | `decksCultureButton`, `languagesCulture`, `cultureAllItems` |
| **proverb** | A folk saying. | Culture, search | `cultureKindProverb`, `searchKindProverbs` |
| **creator** | Who made a work. | Culture | `cultureSettingCreators`, `cultureCreatorOpens` |

## Voice

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **voice** | The phone's text-to-speech voice for a language. | Voices page, decks | `settingsVoices`, `commonNoVoice`, `voicesInstallOne` |
| **text-to-speech** | The phone feature behind the voices; use the name Android shows in your language. | Voices page | `voicesIntro`, `voicesInstallSteps` |
| **speech recogniser** | The phone feature that turns speech into text. | Speaking drills | `drillUnheardNoRecogniser`, `settingsSpeakingNoRecogniser` |
| **AI listener** | A downloaded model that recognises speech offline. | Voices page | `voicesAiTitle`, `voicesAiInstall` |
| **microphone** | The phone's microphone. | Sound check, speaking | `onboardingSoundTitle`, `drillUnheardPermission` |
| **play** | To sound a word or recording. | Speaker buttons | `drillPlay`, `hintPlay`, `voicesPlay` |

## Reviewing decks (volunteers check decks)

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **review (of a deck), reviewing** | A speaker checks that cards are right. SENSE 3. Never the learner's review. | Settings, Review decks | `reviewSettingsSwitch`, `unitReview`, `reviewGuideWhatTitle` |
| **reviewer** | The volunteer who checks. | Reviewing | `reviewSettingsCode`, `reviewKeyTitle` |
| **check (a card)** | Confirm a card is right. SENSE 2 of check. | Reviewing | `reviewCheck`, `reviewWaitingCardsLeft` |
| **check for updates, short check** | Ask whether something is new / a short test. SENSE 3 of check. | Settings, Languages | `settingsUpdateCheck`, `deckDownloadsCheck` |
| **looks right** | The reviewer's mark on a correct card. | Reviewing | `reviewLooksRight`, `reviewStateRight` |
| **suggest, suggestion** | Offer a different text for part of a card. | Reviewing | `reviewSuggest`, `reviewSuggestYours`, `reviewStateSuggested` |
| **proposal, proposed change** | A suggestion as other reviewers see it. | Reviewing | `reviewProposalTitle`, `reviewProposalNew` |
| **accept / reject** | Agree or disagree with a proposal. | Reviewing | `reviewProposalAccept`, `reviewSecondReject` |
| **flag** | Mark a part as wrong without fixing it. | Reviewing | `hintFlag`, `reviewFlagMissing`, `reviewFlaggedTitle` |
| **mark done / sign off** | Vouch that every card of a unit is checked. | Reviewing | `reviewSignOffReady`, `reviewSignedOff`, `reviewUnsentSignedOff` |
| **offensive word, rude word** | A word that insults or is vulgar. | Reviewing, warnings | `reviewOffensiveTitle`, `alikeSpeakingRude`, `settingsAdultOn` |
| **sound-alike / look-alike** | A word that sounds or looks like another, often a rude one. | Warnings, reviewing | `wordSheetSoundsLikeTitle`, `cardLooksLikeTitle`, `reviewAlikeCheck` |
| **confusable** | A word learners may mix up with this one. | Reviewing | `reviewPartConfusables`, `reviewQuestionConfusable` |
| **unverified / verified** | Whether native speakers have checked the course. | Languages | `languagesVerifiedHeading`, `languagesVerifiedNone` |
| **report** | Tell the makers about a mistake or problem. | Everywhere | `settingsReportProblem`, `cardReport`, `reportSend` |

## Dictionary

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **dictionary, entry** | The downloadable word list; one word in it. | Words tab | `settingsRowDictionaries`, `wordsEntryTitle`, `wordsSummaryHeadwords` |
| **synonym / antonym** | Same meaning / opposite meaning. | Dictionary, reviewing | `reviewPartSynonyms`, `reviewPartAntonyms`, `wordsEntryOpposites` |
| **etymology, origin** | Where the word comes from. | Dictionary | `cardDictionaryEtymology`, `wordsEntryOrigin` |
| **part of speech** | Noun, verb and so on. | Dictionary | `wordsPosNoun`, `wordsPosVerb`, `wordsPosPostp` |
| **source, licence, credit** | Where content comes from, its terms, whom to name. | Sources, decks | `settingsSources`, `deckLicence`, `wordsEntryNotice` |

## Files, app and phone

| Term | Meaning in this app | Where | Example keys |
|---|---|---|---|
| **download / install / remove** | Get onto the phone / put in place / take off the phone. Remove keeps progress. | Languages, updates | `deckDownloadsRemove`, `reviewDownload`, `settingsUpdateInstall` |
| **delete** | Destroy data for good. Must differ from remove. | Your data, languages | `commonDelete`, `languagesDeleteTitle` |
| **update** | A newer app, deck or dictionary; to fetch it. | Settings, Languages | `deckDownloadsUpdate`, `settingsUpdateAvailable` |
| **version / revision** | Version is of the app; revision is the number of a private package. | Updates, private decks | `whatsNewVersion`, `privateRevisionValue` |
| **backup / restore** | A saved copy of everything / bring it back. | Your data | `settingsDataBackupNow`, `settingsDataRestore`, `settingsRestoreConfirm` |
| **import / export** | Read in / save out a file. | Your data, private decks | `settingsImport`, `settingsExport`, `privateExport` |
| **app log** | The app's technical record of what it did. | Settings | `settingsRowLog`, `appLogTitle`, `reportLog` |
| **private language, package** | A language or changed course the learner brings as a .fnzip file. | Your decks | `privateAdd`, `privateLabelPackage`, `privateEmptyTitle` |
| **built-in** | Shipped by the app, as against private. | Private decks | `privateRemoveCourse`, `privateKindChangedValue`, `deckSourceBundled` |
| **retired id** | An id no longer in use that may never be given to another card. | Private decks | `privateRetiredTitle`, `privateTileRetired` |
| **offline / online, connection** | Without / with the internet. | Everywhere | `situationsOffline`, `voicesOnlineSwitch`, `pickerNoConnection` |
| **reminder, notification** | The daily nudge, and the phone's notification. | Settings | `settingsReminder`, `reminderRefusedTitle` |
| **appearance: theme, contrast** | Colours of the app: System, Light, Dark. | Look and language | `appearanceTheme`, `appearanceThemeDark`, `settingsRowLook` |
| **tap / long-press / swipe** | Touch gestures. | Hints everywhere | `drillPlayHint`, `speakerAutoplayTip`, `drillAlreadyAnsweredBody` |
| **switch on / off** | To turn a setting on or off. | Settings | `reviewTurnOn`, `privateCapTurnOff`, `voicesSpeechTurnOn` |
