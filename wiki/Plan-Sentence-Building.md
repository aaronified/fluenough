# Plan: building sentences by reasoning

Source of truth: this wiki page.


Written 2026-10-05.

**When a sentence is offered** is set by `words-rules-sentences.md`: only
once its words and rules are known, phrasebook cards aside. This plan is how
it is then built.

## What the owner asked

> Sentence-building by reasoning (Language Transfer): give an English
> sentence; learner builds it from known pieces.
>
> add this once user learns to build sentences

On where the sentences come from, the owner answered:

> for en native decks, a set of english sentences, of different types,
> active/passive voice, direct/indirect speech, conjugations, etc, include
> some hard ones. for other native language decks, same thing for them.

Then, on cloze:

> also, show cloze options. for sentence building. put the meaning on top,
> then leave out one word in the sentence and let users fill that. in
> script or in ISO transcription.

## What exists

- **Word order** (`Ask.rearrange`) puts a sentence card's own words in order.
  The learner never builds a sentence they have not seen.
- **Grammar** is taught in tables and in sentence cards, along the path.
- **Every deck today teaches from English,** so the English bank comes first.
  Bengali and Hindi speakers learn from English decks for now (owner's
  ruling in ADR-0037).

## What it takes

1. **A bank of sentences per native language**, starting with English:
   - each with a permanent id;
   - its type: statement, question, negative, command; present, past,
     future; continuous, perfect; active or passive; direct or indirect
     speech; conditional; relative clause; comparison;
   - the grammar steps it needs;
   - a difficulty, with some hard ones that combine types (a passive in
     reported speech).

   About 200–300 sentences to start.
2. **Each course answers the bank:** for each sentence, its translations
   into the language, every accepted order, with reading and IPA. These are
   in a file per course, keyed by the bank's ids.
   - The validator checks that every word in an answer is taught earlier on
     the path, so the learner builds from known pieces.
   - A sentence a course cannot yet answer is left out.
3. **When it appears:** once the learner has learnt to build sentences,
   after the path's first sentence-grammar unit. Each sentence comes once
   every grammar step it needs is taught.
4. **How it is asked:** the English sentence is shown; the learner writes the
   sentence:
   - typed, or with tiles from the known words, as the word-order plan
     makes them (`word-order-tiles.md`);
   - or by speaking, where the phone can hear the language.

   Graded against the accepted answers, with the mistake explained
   (`explain-mistakes.md`).
5. **Cloze, a step before the whole sentence:**
   - the meaning, the sentence in the learner's language, on top;
   - under it the sentence in the language learned, with one word left
     out;
   - the learner fills the gap, in the script or in ISO Latin letters, by
     the Script / Latin letters switch, as typed answers do;
   - graded as a typed answer for that one word;
   - the gap is any word the learner has learnt (owner's choice), so the
     sentence is an item of its own, asked again with another gap.

   It needs no bank: every sentence card and every example sentence a deck
   already has can be asked this way.
6. **Scheduled** as a production pair of its own, so it is reviewed. Under
   the skill model (done: ADR-0034), a sentence is produced in Write.
7. **Tests** for the bank, the validator's known-words check, unlocking by
   grammar step, grading with free word order, and cloze: one word left
   out, the gap filled in the script or in Latin letters, and graded as
   that word.

## Built: slice 1, cloze from existing cards (#321)

Owner, 2026-11-27: sentence building is answered **by tiles only** (no typed
answers, no speech), so cloze is **chosen** only; ADR-0034's typed grade is
not built. A sentence card, and an example of any card, is asked as a cloze
(`Ask.cloze`) on its turn, in Write: a sentence card on every second review
after the first, a word card on its third and then every fourth review, and
never in a lesson, as a new pair or just after a miss. The gap is a word the
learner knows by `Unlocks.isWordKnown`, in a sentence with at least three
known words; the wrong tiles are other known words of its part of speech,
nearest in length. A right tile records Hard (3), as every right choice in
Write does, a wrong one 1. Placement never asks it. Not built: the bank, a
typed grade, and a schedule of its own per sentence (a cloze is a review of
the card's Write pair).

## Built: slice 2, the file format (bank, answers, parser, validator)

Format part of #317; the format is option A of the brief (one English bank
and one answers file per course, keyed by bank id). Only the format, the
parser (`lib/core/data/sentence_bank.dart`) and the validator rules
(`check_sentence_bank_file`, `check_sentence_answers_file` in
`tools/validate_decks.py`) are built; no English bank content, no drill, no
scheduling. Where the brief was silent the simplest choice was taken, below.

**`decks/sentence-bank-<language>.yaml`** (`sentence-bank-en.yaml`; `kind:
"sentence-bank"`, `schema: 1`, `language`, `license`, `sentences`). Each
sentence has:

| Field | Meaning |
|---|---|
| `id` | `sb-` and four or more digits (`sb-0001`). Permanent, like a card id. |
| `text` | The sentence, in the bank's language. |
| `types` | One or more tags of: statement, question, negative, command, present, past, future, continuous, perfect, active, passive, direct, indirect, conditional, relative, comparison. |
| `steps` | One or more grammar-step ids (lowercase words and hyphens). The list of valid step ids is not pinned yet (see the open points). |
| `difficulty` | 1, 2 or 3; 3 combines types. |

**`decks/<lang>/<lang>-sentence-answers.yaml`** (`kind: "sentence-answers"`,
`schema: 1`, `language`, `bank` (the bank's language, default `en`),
`license`, `answers`). Each answer has:

| Field | Meaning |
|---|---|
| `id` | A bank id. Each id once; an id the bank lacks is an error. |
| `target` | The sentence in the language learned. |
| `reading` | Its reading, required. |
| `ipa` | Optional. |
| `tiles` | The tiles, in the order of `target`. At most 20. Joined, and with spaces and punctuation left out, they equal `target` left the same way (case and letters exact). |
| `orders` | Optional. Other accepted orders, each written out and each a rearranging of exactly `tiles`; never generated, and none repeats `tiles`'s own order. The first accepted order is always `tiles`. |

Answers are tiles only: no typed or spoken answer is stored (owner,
2026-11-27). Every scalar is quoted text. The app reads both files tolerantly
(an entry that cannot be read costs itself); the validator is strict.

Open points, not decided by the brief: the list of grammar-step ids (settled
since: the bank pins them, see below); the known-words check of answers against
the path's order (a later slice, it needs the path). Settled by slice 3: both
files are listed in `decks/index.json` under `shared` with `min_app` 0.15.0 (a
released app never sees them), and `wiki/Deck-Format.md` names the two kinds.

## Built: the English bank and Telugu answers (decks-live)

`decks/sentence-bank-en.yaml` (276 sentences over 41 grammar steps, #1781) and
`decks/te/te-sentence-answers.yaml` are on `decks-live`. The step ids are
therefore pinned by the bank: they are the grammar-step ids of the Telugu path
(`decks/te/te-path.yaml`), and another course maps its own grammar units onto
them when it writes its answers.

## Built: slice 3, the bank-driven cloze, Telugu (PR #1943)

Shipped in 0.15.0 (2026-12-05), for Telugu only.

Decisions (coordinator, 2026-12-05):

- **Delivery:** the bank and a course's answers are listed in
  `decks/index.json` under `shared`, each with `min_app` 0.15.0, so a released
  app never downloads them (`SHARED`, `MIN_APP_KINDS` in `tools/deck_index.py`;
  the index regenerates on decks-live).
- **Unlocking:** a bank sentence is eligible when every one of its words
  resolves to a card that passes `Unlocks.isWordKnown`; no step-to-unit
  mapping yet. A word spelled in a form no card has makes the sentence
  ineligible.
- **Scheduling:** no new schedule. A word card is also asked as a cloze on a
  bank sentence, on the cloze turn slice 1 already sets, with the card's own
  word as the gap, as for an example.
- **Native language:** bank sentences are offered only to a course taught from
  English (`courseNative` is `en`): the bank's meanings are English, and no
  bank exists in another native language yet.
- **The drill is cloze:** the meaning is the bank's English, the gap a word of
  the answer's tiles. Telugu only, as it is the only course with answers.
- **Distractors:** other known words of the gap's part of speech, as in slice
  1, not the sentence's other tiles: the cloze view drops any option already
  in the sentence, and a visible word is no choice.

## To decide

Settled (owner, 2026-11-27: sentence building is tiles only; cloze is the
chosen-answer grade; the typed grade is dropped):

- **How a sentence is answered:** tiles only, as the word-order plan makes
  them (`word-order-tiles.md`). No typed and no spoken answer.
- **Cloze:** chosen from tiles only, as its own step before the whole
  sentence is built; ADR-0034's typed grade is not built. The typed-only
  versus chosen question (owner, 2026-10-08, #235) is closed the same way.
- **The format of the bank and of a course's answers:** slice 2 above.

Still open:

- Whether cloze comes before the bank's sentences, from the first sentence
  cards, or with them. Slice 1 already asks it from existing cards.
- How many bank sentences per grammar step (the bank has 6 to 16).
- How a bank sentence is scheduled and unlocked in the app (see the drill
  question in #222).

## Estimate

| Part | Hours |
|---|---|
| The app: the bank, unlocking, the drill, grading | 4–6 |
| The English bank, 200–300 sentences | 4–6 |
| Answers for the eight courses, about 1–2 hours per 50 sentences | 32–96 |

Banks in other native languages come once decks are taught from them.
Confidence: medium for the app, low for the content.

See also: [Roadmap](Roadmap) · [Plans-Index](Plans-Index) · [Home](Home)
