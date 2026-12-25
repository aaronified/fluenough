# ADR-0064: One rule picks the language that explains a course, and a unit not made in it is taught from another, marked

Source of truth: this wiki page.

- **Status:** Accepted (owner, 2026-12-25). The plan is [Plan-Language-Selection](Plan-Language-Selection); this records its slice 1.
- **Date:** 2026-12-25
- **Amends:** [ADR-0036](ADR-0036-B1-Deck-Format): a unit with no deck in the learner's language is no longer "Coming".

## Context

A course can be taught from several languages (ADR-0036), and few of them cover all of it. A Hindi or Bengali learner saw every unit written only in English as "Coming", although the lesson exists. The language was also chosen course by course, by coverage, with nothing to say what the learner usually reads.

## Decision

- **One pure rule** (`lib/core/languages/explaining.dart`) names the language that explains a course: the learner's own choice for it; else their usual language, if the course is made in it; else the best-read language that has it, at "I get by" or better; else one read "a little"; else English. It never names the course's own language. A language they know, or a script they read, is read well; a script they said they do not read is not; English is known.
- **A course takes its decks from a chain** of languages, one deck at a time: the language it is explained in; then another the learner reads at "I get by" or better that has more units than it, else English; then English. A unit with a deck in none of them stays "Coming", as a planned unit does.
- **A borrowed deck is marked** "in English" (or the language it is in) on its tile, and a unit with no deck of its own language is marked on its row. Card ids are the same in every language (ADR-0036), so progress and placement carry over.
- **One method answers "this course's decks"** (`AppState.courseDecksOf`, with `coursePathOf`): the decks of its language, and those its path borrows. No screen filters by the native language itself. The review queue is the exception: a reviewer reviews one pair, so it lists that pair's own decks.
- **The options** of a course, and how many units each covers, come from the deck index; from the phone's decks only where there is no index.
- **What is stored:** `explaining_language` (the usual one), `course_explaining` (what each course is shown in, with the languages already seen), `course_natives` (the learner's own choice, kept) and `language_model` (which migration has run). The rule decides for a course newly added and after the learner's own change; nothing else moves it.
- **Migration to model 1** runs after the catalog and the kept index are read, and after a restore, before the restored languages download. Each learned course keeps the language it is shown in today, the most common of them becomes the usual one, and nothing else changes. It is guarded, logged and safe to run twice. A new install only records the model.
- **Downloads** add the language a course is shown in, what fills in for it, and English to what was downloaded before. Cutting what is not used is slice 2.

## Consequences

- Courses taught from Hindi or Bengali show the whole path as far as any of the learner's languages or English has it, and their B1 bars count the borrowed units' words.
- A downloaded course is a little larger until slice 2.
- Find my level asks a borrowed deck too, but takes the meanings of one question from decks of one language.
- Choosing a language whose files are not on the phone downloads them; the course is shown as before until they are in.
- "Learn X from" stays until slices 3 and 4; choosing there sets the learner's own choice and what the course is shown in.

## Alternatives considered

- **Keep "Coming"** (ADR-0036). Hides lessons that exist from anyone not learning from English.
- **Borrow card by card inside a deck.** One deck would then explain some cards in one language and some in another, and a layer's notes and passages are written as a whole. A card a layer leaves out stays left out.
- **Always fall back to English.** Passes over a language the learner reads better that has more of the course.
