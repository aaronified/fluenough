# Plans index

Source of truth: this wiki page.

Every live plan in the wiki, one line each. Each plan has its own wiki page. Finished plans are under Retired.

- [Achievements](Plan-Achievements): achievements, quietly
- [Achievements Pacing](Plan-Achievements-Pacing): the approved decisions, categories, pacing rule and plots for achievements
- [Ai Conversation](Plan-Ai-Conversation): an AI conversation partner, within what the learner knows
- [App Bug Audit](Plan-App-Bug-Audit): the whole-app bug audit of 2026-12-01, its findings and the plan to fix them (nothing fixed yet)
- [Audio Drills](Plan-Audio-Drills): hands-free audio drills
- [B1 Plans](Plan-B1-Plans): a B1 plan in every path
- [Books Films Songs](Plan-Books-Films-Songs): books, films and songs you bring, with questions on them
- [Culture In Decks](Plan-Culture-In-Decks): culture on the Decks screen, and the culture settings per language (built in PR #1525)
- [Decks Repo Split](Plan-Decks-Repo-Split): decks-live moved to a separate public repository, aaronified/fluenough-decks (cut over 2026-12-29; the freeze of decks-live is left; whole-language NC support is a later step; #1677)
- [Deck Browser](Plan-Deck-Browser): reviewing decks in the app, sent by mail
- [Decks Branch](Plan-Decks-Branch): decks in a branch of their own, audit and migration plan
- [Dictionary](Plan-Dictionary): a per-language dictionary as its own tab and download, built by an orchestration-only, code-based pipeline (proposed, mockup PR #1826)
- [Fsrs Recent Fit](Plan-Fsrs-Recent-Fit): a recent fit for FSRS, with the window chosen from the learner's own reviews
- [Explain Mistakes](Plan-Explain-Mistakes): explain the mistake on a wrong grammar answer
- [Handwriting](Plan-Handwriting): handwriting the script, stroke by stroke
- [Haptics](Plan-Haptics): haptic feedback, one vocabulary for the whole app (built in 0.9.0)
- [Import Text](Plan-Import-Text): import any text, and make cards from its words
- [In App Readings](Plan-In-App-Readings): readings made in the app, for sentences the learner adds
- [Ipa Revamp And Language Phonology](Plan-Ipa-Revamp-And-Language-Phonology): the IPA course revamp, and a phonology deck for every language
- [Sounds Decks](Plan-Sounds-Decks): a sounds deck for every language, with fetched Ogg Opus audio (#734; proposed, nothing built)
- [Culture Media](Plan-Culture-Media): posters, portraits and other information for the culture decks, fetched from Wikimedia Commons
- [Iso 15919 Deck](Plan-Iso-15919-Deck): a deck that teaches ISO 15919, in each language
- [Japanese B1 Wordlists](Plan-Japanese-B1-Wordlists): fresh candidate words for every planned Japanese unit, and top-ups for the short ones
- [Japanese Resume List](Japanese-Resume-List): what is merged, what is left for Japanese, in what order, and the owner-only items
- [Language Paths](Plan-Language-Paths): language paths, pacing by difficulty, and every language in the scheme
- [Language Paths Scheme](Plan-Language-Paths-Scheme): Language Learning Paths (English Base, 30 min/day)
- [Language Themes](Plan-Language-Themes): a look for each language (colour, icon, background image)
- [Lazy Language Loading](Plan-Lazy-Language-Loading): load only the selected language at startup, the others when selected, never on the UI thread (ADR-0062, accepted; lazy is the default)
- [Refactor](Plan-Refactor): a leaner and faster app with no change in behaviour, measured on the 0.21.0 release (2027-01-01; started)
- [Today's backlog after placement](Plan-Today-Backlog): only due pairs are a backlog; unasked skills of taught words are paced; script lessons are never blocked by catching up (ADR-0063)
- [Learned Rule](Plan-Learned-Rule): an item is learned only after two different questions, both right, in one sitting (built in PR #1515)
- [Listening In Context](Plan-Listening-In-Context): a listening tier in context
- [Offensive Words](Plan-Offensive-Words): offensive words, their level, and warnings on words like them
- [Onboarding](Plan-Onboarding): a first run that reaches a lesson sooner, what is introduced later and when, and the question that brings people who can review into reviewing decks, asked when they list a second language, and the placement tests for lessons and for reviewing (approved 2026-12-28 and built, #2611)
- [Script Fonts Inventory](Script-Fonts-Inventory): the font of every script, its licence, size and coverage (2026-11-16)
- [Placement V3](Plan-Placement-V3): find my level, mixed skills first, then drill into the skill that fails (approved 2026-11-07)
- [Private Languages](Plan-Private-Languages): build entire languages as private decks, through Your decks (Priority 1 after the placement release (owner 2026-11-07); not built in the placement-release session)
- [Profiles](Plan-Profiles): profiles, a PIN lock, and parental supervision
- [Question Engine](Plan-Question-Engine): the question engine, derived from card data
- [Question Engine 2 And Exams](Plan-Question-Engine-2-And-Exams): question engine revamp and milestone exams
- [Release Signing](Plan-Release-Signing): sign and publish the first release
- [Research And Standards](Plan-Research-And-Standards): a Research and standards page, with the sources
- [Review Staging](Plan-Review-Staging): a decks-staging branch where review mails land, confirmed, then applied to decks-live (brainstorm)
- [Reviewing Scope](Plan-Reviewing-Scope): what reviewing covers, and how reviewers change cards
- [Reviewer UX](Plan-Reviewer-UX): the reviewer check in placement, signed codes and tiers, pointer tags, blind pass (built, not yet released: W1 to W9, #1662 to #1670)
- [Builder Questions V2](Plan-Builder-Questions-V2): a builder's doubt is a facet of a card, asked as one fixed question (queue v2, checker, feed, answers built; app screens not)
- [Sentence Building](Plan-Sentence-Building): building sentences by reasoning
- [Settings Wording](Plan-Settings-Wording): settings that say what they do, on and off
- [Speech Offline Alert](Plan-Speech-Offline-Alert): say when speech can't be recognised offline (part 1, the on-device Telugu AI listener, #1004, shipped in 0.10.0; whether the offline alert of part 2 is built was not checked)
- [Synonym Dictionary](Plan-Synonym-Dictionary): synonym sets for typed English meanings
- [Test Cut](Plan-Test-Cut): cut the tests down to behaviour
- [Web Pwa](Plan-Web-Pwa): Fluenough on the web, as a PWA on GitHub Pages
- [Word Order Tiles](Plan-Word-Order-Tiles): word-order tiles without giveaways, and with extra tiles
- [Words Rules Sentences](Plan-Words-Rules-Sentences): a phrasebook, then words, then rules, then sentences

## Deck and language plans

Sourcing lists and design pages for the deck work. Each is a dated plan or audit: its own status line says what was built. The queues that carry them out are the Deck-Work-Queue pages ([Deck-Work-Queue](Deck-Work-Queue)).

- [Language Completeness](Plan-Language-Completeness): everything the app plans for a language, in full, and the status grid
- [Deck Kinds And Topics](Plan-Deck-Kinds-And-Topics): deck kinds, levels, hidden decks, sources, creators, recommendations, topics and search kinds as data
- [Deck Owned Data](Plan-Deck-Owned-Data): deck-owned data on decks-live
- [Hindustani Grammar Tables](Plan-Hindustani-Grammar-Tables): Hindustani grammar tables as rules decks
- [Culture Assamese](Plan-Culture-Assamese): Assamese genre decks, sourcing list
- [Culture Bengali](Plan-Culture-Bengali): Bengali genre decks, sourcing list
- [Culture Chinese](Plan-Culture-Chinese): Mandarin Chinese genre decks, sourcing list
- [Culture French](Plan-Culture-French): French genre decks, sourcing list
- [Culture Gujarati](Plan-Culture-Gujarati): Gujarati genre decks, sourcing list
- [Culture Hindustani](Plan-Culture-Hindustani): Hindustani genre decks, sourcing list
- [Culture Japanese](Plan-Culture-Japanese): Japanese genre decks, sourcing list
- [Culture Kannada](Plan-Culture-Kannada): Kannada genre decks, sourcing list
- [Culture Marathi](Plan-Culture-Marathi): Marathi genre decks, sourcing list
- [Culture Sanskrit](Plan-Culture-Sanskrit): Classical Sanskrit genre decks, sourcing list
- [Culture Spanish](Plan-Culture-Spanish): Spanish genre decks, sourcing list
- [Culture Tamil](Plan-Culture-Tamil): Tamil genre decks, sourcing list
- [Culture Telugu](Plan-Culture-Telugu): Telugu genre decks, sourcing list
- [Culture Vedic](Plan-Culture-Vedic): Vedic Sanskrit genre decks, sourcing list
- [Culture Marathi Addendum 1](Plan-Culture-Marathi-Addendum-1): Marathi sourcing, addendum 1
- [Culture Marathi Addendum 2](Plan-Culture-Marathi-Addendum-2): Marathi sourcing, addendum 2
- [Culture Marathi Addendum 3](Plan-Culture-Marathi-Addendum-3): Marathi sourcing, addendum 3
- [Culture Marathi Addendum 4](Plan-Culture-Marathi-Addendum-4): Marathi sourcing, addendum 4
- [Vedic Engine](Plan-Vedic-Engine): Vedic accent marks, and one Devanagari engine for Vedic and Classical Sanskrit
- [Vedic Path](Plan-Vedic-Path): the Vedic Sanskrit reading path
- [Vedic Words](Plan-Vedic-Words): Vedic Sanskrit A1 word lists, sourced

## Retired

Fully built, or dropped: see [Plans Retired](Plans-Retired) for each one's status and pull requests (2026-11-04). Their pages are two-line pointers.

- [Ipa Course](Plan-Ipa-Course): the IPA, taught like a language (done)
- [Placement V2](Plan-Placement-V2): placement, script first, then a three-skill check (done)
- [Progress Revamp](Plan-Progress-Revamp): progress screen revamp, mastery across all skills (done)

See also: [Roadmap](Roadmap) · [Plans Retired](Plans-Retired) · [Home](Home)
