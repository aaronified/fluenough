# Working on Fluenough

The wiki is the source of truth for documentation: https://github.com/aaronified/fluenough/wiki

Guidance for contributors and the coding agents they work with.

Several people are building this at once, most of them with an agent. That
changes what good contribution looks like: work has to be claimable, diffs have
to stay small, and a confident wrong change has to be hard to make by accident.
This document exists to make those things true.

[CONTRIBUTING.md](CONTRIBUTING.md) covers licensing and how to submit a deck.
This file covers how to work in the repository without colliding with everyone
else. [CLAUDE.md](CLAUDE.md) adds what the owner has asked of agents working
for them: which model does what, and pushing to main directly. Where it
differs from this file, it wins for the owner's work.

---

## Start here

**What this is.** A language-agnostic drilling app for basic language skills —
vocabulary, production, listening and grammar — scheduled by spaced repetition,
running offline. Flutter, Android first. A language is *data*, never code:
adding one means adding deck files.

**What state it is in.** The domain layer, deck format, tooling and docs are
written. **The UI is built from the design** and progress is saved in a
database; what the backend lacks is shown disabled, marked "Feature incoming"
([ADR-0008](https://github.com/aaronified/fluenough/wiki/ADR-0008-Unbuilt-Features-Are-Shown-Disabled)). See
[wiki Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap).

**The Dart compiles, and the Python tooling is tested and working.**

The app has been built and run on Android phones for every release, which
closed #17. What this does **not** tell you: nobody has built
it on macOS or Windows, or generated the iOS folder.

---

## Commands

The decks are in
[aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks);
the tools are here. Lay the tools over a checkout of the decks, then run them
from it (the laid folders are never committed there).

```sh
# Decks — no Flutter toolchain needed, just Python 3.11+ and PyYAML
python3 tools/lay_tools.py ../fluenough-decks   # from this repository
cd ../fluenough-decks
python3 tools/validate_decks.py --next-id <lang>  # here only: see rule 1
python3 tools/deck_index.py                     # CI does this there; rarely by hand
python3 tools/validate_decks.py decks/          # 0 ok, 1 errors, 2 bad args
cd -                                            # back to this repository

# Code — needs the Flutter SDK (3.47+)
flutter analyze
flutter test
dart format lib test
```

First checkout, because `android/` and `ios/` are generated rather than
committed:

```sh
flutter create . --org app --project-name fluenough --platforms=android,ios
rm -f test/widget_test.dart   # generated boilerplate; references MyApp, not ours
python3 tools/brand_android.py   # icon, label, launch screen, permissions, updater, voice settings
flutter pub get
```

Full toolchain setup, including containers for immutable Linux distributions
and why Waydroid cannot test audio, is in
[the wiki's Development Setup page](https://github.com/aaronified/fluenough/wiki/Development-Setup).

---

## Repo map

| Path | What it is | Conflict risk |
|---|---|---|
| `lib/core/models/` | Card, Deck, DrillMode | medium |
| `lib/core/scheduling/` | FSRS. Pure functions | low |
| `lib/core/grading/` | Answer comparison | low |
| `lib/core/tts/` | `TtsEngine` + system implementation | low |
| `lib/core/speech/`, `lib/core/sound/` | `SpeechEngine`, `SoundCheckEngine` + system implementations | low |
| `lib/core/haptics/` | `HapticEngine`, the `Haptic` meanings (pure Dart) + the system engine (Flutter's `HapticFeedback`) | low |
| `lib/core/data/` | drift database, repositories | **high — coordinate** |
| `lib/features/` | UI, one directory per screen area | low if you stay in yours |
| `lib/l10n/` | Interface strings, one ARB file per locale | low |
| `decks/<lang>/` | Content, one YAML file per deck, or a core and its layers (`decks/<lang>/<native>/`); the language's path, `<lang>-path.yaml`, shared by every native language. They are changed in `aaronified/fluenough-decks`, which the app downloads them from (ADR-0037); releases 0.9.0 to 0.20.0 read its mirror, `decks-live` here, and older ones main's `decks/`, which is frozen | very low |
| `decks/index.json` | What the app downloads, written by `tools/deck_index.py`; regenerated in the decks repository after each merge (`deck-index.yml` there). The copy here is frozen | low — never hand-edit |
| `tools/` | Python deck validator and importer | low |
| `wiki/ADR-*.md` | Architecture decision records (the wiki's flat folder; ADR-0044) | low |
| `pubspec.yaml` | Dependencies | **high — coordinate** |

State reaches widgets through AppScope (ADR-0007). No state-management package.

---

## Ten rules

These are ordered by how much damage breaking them does.

### 1. Card ids are permanent. Never renumber, reuse or tidy them.

Every card id keys the review history of every user who has ever studied that
card. Change one and you orphan their progress. Reuse one and you silently
attach old history to new content.

Ids will look inconsistent — `bn-0012` then `bn-0040` in one deck, gaps
everywhere, a deck listing another deck's card by `ref`. **This is not a mess
to clean up.** Making them sequential is the single most destructive change anyone can
make to this repository, it will pass every test, and no reviewer will
necessarily catch it.

To retire a card, delete it. Never repurpose it.

There have been two exceptions, both made before anyone but the maintainer had
progress to lose. #51 renamed every deck and card id once so that an id names
the language a deck is taught from (`es-core-0001` became `es-en-core-0001`).
#143 renamed every card once more, so that an id names only the language
learned (`es-en-core-0001` became `es-0001`), and a word repeated across decks
or courses is one card (ADR-0018). Neither will be repeated. A new card takes
`python3 tools/validate_decks.py --next-id <language>`, run from a decks
checkout with the tools laid over it (*Commands*). Run in this repository it
reads the frozen `decks/` and hands out ids already used.

### 2. Quote YAML values that are not obviously prose.

A bare `true` or `false` is a boolean, and `007` or `1.0` a number, however
the field is meant. The validator and the app read plain values as YAML 1.2
does, so a bare `no`, `yes`, `on` or `off` is text to both (the table is
"YAML values" in [wiki/Deck-Format.md](wiki/Deck-Format.md)). Quote it all
the same: YAML 1.1, which PyYAML and many editors still read, makes those
four booleans. The hiragana `の` romanises to `no`, so this is not
hypothetical — it was a real bug in the first draft of the hiragana deck.

```yaml
native: true      # WRONG — the boolean true
native: no        # text here, but the boolean false to YAML 1.1 tools
native: "no"      # correct
```

`tools/validate_decks.py` refuses a boolean or a number where text is
wanted, and for a boolean names the cause. Run it.

### 3. `lib/core/models`, `core/scheduling` and `core/grading` import nothing
from Flutter.

That is what keeps them testable in milliseconds with no device or emulator.
`lib/core/tts`, `lib/core/speech` and `lib/core/sound` are exempt — they
wrap platform plugins by definition — and so is the one file
`lib/core/haptics/system_haptic_engine.dart`, which wraps Flutter's
`HapticFeedback`. The rest of `lib/core/haptics/` is pure Dart and stays
under the rule.

Haptics are named by meaning and go through `AppScope.read(context).haptics`
(`tap`, `select`, `toggle`, `confirm`, `danger`, `success`, `error`, ...):
never call `HapticFeedback`, `Feedback` or `SystemSound` anywhere but
`lib/core/haptics/system_haptic_engine.dart` (`test/haptics_test.dart` fails
for it), and never buzz for something the learner did not just do. See
[Plan-Haptics](https://github.com/aaronified/fluenough/wiki/Plan-Haptics).

If you find yourself wanting `BuildContext` in the scheduler, the logic belongs
in the feature layer instead.

### 4. Never commit `android/`, `ios/`, or anything they generate.

They are recreated by `flutter create`. CI does this on every run. Committing
them produces enormous diffs that conflict with everyone.

Never commit a keystore, `key.properties`, or any signing material. The release
workflow restores them from secrets and deletes them afterwards.

### 5. The application id is `app.fluenough`. Do not change it.

Changing it after release breaks upgrades for every existing installation, and
Android offers no recovery.

### 6. Do not add a dependency without agreement first.

Open an issue. Dependencies are a shared cost and this project deliberately has
few. The deck tools are stdlib + PyYAML **on purpose**, so that deck
contributors need no Flutter toolchain — do not add a Python package to them.

### 7. Do not touch the licence.

GPL-3.0 with an App Store Distribution Exception for the code, reasoned out
in [ADR-0003](https://github.com/aaronified/fluenough/wiki/ADR-0003-Licence); CC BY-SA 4.0 for the decks
([ADR-0040](https://github.com/aaronified/fluenough/wiki/ADR-0040-Decks-Are-Cc-By-Sa)). It cannot be changed now
without the agreement of every contributor. Do not remove the exception, "simplify" to MIT,
or add a CLA — there is deliberately no CLA.

### 8. Do not reformat or rewrite files you are not changing.

A whole-file reformat hides the three lines that matter and conflicts with
every open branch. Run `dart format lib test`, which is what CI checks, and
nothing more.

Equally: patch generated content, do not regenerate it. Rerunning the hiragana
generator to fix one card rewrites all 46 and produces an unreviewable diff.

### 9. Database migrations are additive, numbered, and coordinated.

`lib/core/data/` is the highest-contention area in the repository. Two agents
writing migration 3 at the same time is a bad afternoon. Claim it in an issue
before you start.

`reviews` is an **append-only log** — never update or delete a row in it. It is
the only table whose loss is irreparable; everything else can be rebuilt from
it. See [ADR-0005](https://github.com/aaronified/fluenough/wiki/ADR-0005-Scheduling). `leech_actions` is
append-only in the same way, and so is `placement_withdrawals` (migration 11,
placement credit the learner took back; the replay leaves out exactly the
reviews a withdrawal names, and no review is ever touched).

There are **three exceptions**, and only three. The first (owner, 2026-10-17:
"Logged exception"): a restore from a backup that the learner has confirmed,
after the app has kept a copy of what it replaces, empties `reviews`,
`leech_actions` and `placement_withdrawals` and writes the backup's in their
place. It goes only
through `AppDatabase.replaceLog`, in one transaction with the import, and
appends a row to the append-only `restores` table saying when, from which
backup, and where the kept copy is. Nothing else may call it.

The second (owner, 2026-10-26, 2026-11-07, #861): the learner deleted some of
one language's reviews from its sheet in Languages I'm learning, confirmed by
typing the language's name, after the app kept a backup of everything
(`BackupKind.delete`). It goes only through `AppDatabase.eraseReviews`
(`ReviewLog.eraseReviews`), in one transaction with the rebuild of the
language's card states and the drop of its fitted parameters; it removes only
that language's reviews selected by a `ReviewErasure` (answers, optionally
within a range of local days, and placement's credit) and the language's
leech actions left with no review.

The third (owner, 2026-11-13: option A, #1017): the learner removed a private
language package with "Remove and delete my progress", confirmed by typing the
package's name, after the app kept a backup of everything (`BackupKind.delete`)
and only once the package itself was removed. It goes only through the same
`AppDatabase.eraseReviews`, with `ReviewErasure.privatePackage(code)`: it
removes only the reviews of cards whose ids start `fnpd-<code>-` (and the
leech actions left with no review), never a built-in card's, and never
placement's credit. No other code path may delete from or update these
tables.

### 10. No user-visible string is a literal in a widget.

Every label, title, button, hint, error and piece of interface prose is a token
in `lib/l10n/app_en.arb`, reached through the generated `AppLocalizations`.
English is the base locale and ships built in — it is a translation like any
other, not a default hardcoded into the screens.

```dart
Text('Due today')                  // WRONG
Text(AppLocalizations.of(context)!.dueToday)   // correct
```

Deck content — `target`, `native`, `reading`, `notes` — is not interface text
and stays exactly as it is. So do log messages, exception text, and ids.

Readings are *based on* ISO 15919; never write that they strictly follow it.
Within deck content, a word in a script other than Latin is never left without
its reading: a note says లేదు (lēdu), not లేదు. The validator rejects it; see
"Script in prose" in [wiki/Deck-Format.md](wiki/Deck-Format.md).

The half that gets skipped is not the strings, it is the layout around them.
Use `EdgeInsetsDirectional`, `AlignmentDirectional` and `TextAlign.start`, never
`left` or `right`. Build sentences with placeholders rather than concatenation,
so a translator controls word order. Use ICU `plural`, not `if (n == 1)`. Do not
size a widget to the length of the English string.

Every icon-only button has a tooltip of one word, two at most; natural
English, no invented skill names (owner, 2026-11-01). Where the screen reader
needs more (which part a pencil edits), use `LabelledIconButton`: the long
words are its label, the hint stays short.

This is not anticipating a need. Four of the five starter languages are read by
people whose interface language is not English, and one of them — Urdu — is
right to left (#33). See [ADR-0006](https://github.com/aaronified/fluenough/wiki/ADR-0006-Interface-Text-Is-Tokens).

---

## Working alongside other agents

**Claim work before starting.** The open issues are the backlog — start there
rather than inventing scope. Comment on the issue saying what you are doing
*and which files you expect to touch*. That second half is what prevents the
collisions, and it is the part people skip.

**Read the plan before the issue.** Most issues are parts of a tracker
labelled `plan`, which links its plan, a wiki page listed in [Plans Index](https://github.com/aaronified/fluenough/wiki/Plans-Index). Read that plan on
`main`, and the plans it names: the issue is a summary, and where the two
differ, the plan is current. A plan that a later one changes says so at its
top. An issue waits for its own "Blocked by" links and for whatever its
tracker or parent waits for, and the milestones give the order
([wiki Roadmap](https://github.com/aaronified/fluenough/wiki/Roadmap)).

**Check for open PRs touching your files before you begin.** An agent that
reads only the main branch will cheerfully rewrite something already under
review.

**One concern per pull request.** A PR that adds the production drill *and*
refactors the scheduler *and* fixes some formatting cannot be reviewed, and
conflicts with three other branches instead of one.

**Prefer new files to edits in shared ones.** This is why decks are one file
each: two people adding decks never conflict. Apply the same instinct
elsewhere — a new widget file rather than a new method in a shared one.

**Rebase on `main` before opening a PR.** Do not merge `main` into your branch
repeatedly; the history becomes unreadable. Never force-push a branch someone
else is working on.

**If you are blocked on someone else's work, say so in the issue** rather than
implementing your own version of it in parallel. Two implementations of the
same repository interface is the most expensive outcome available here.

### How agents should run work

Two rules, both about where effort is spent.

**Fan out on the cheap tier.** Establishing what this repository already does —
its conventions, its layout, which files a rule reaches, what a document says on
page four — is searching, and searching is mechanical. It goes to a cheap-tier
subagent, every time. Reading the tree into a flagship model's context to answer
one question is the most expensive way to work here, and it is the default
people fall into under time pressure.

| Tier | Work | Model |
| --- | --- | --- |
| cheap | Searching, extraction, parsing, grouping, transcribing | Haiku |
| standard | Writing, synthesis and review with judgement | Sonnet |

For work done for the owner, the table in [CLAUDE.md](CLAUDE.md) decides
instead, along with how many agents may run at once. Opus is used only when
the owner asks (CLAUDE.md, owner, 2026-10-22).

**One review before calling it done** (owner, 2026-10-12: the independent
8/10 rating is dropped; "the review is enough"). A change gets one
independent Sonnet review, which reports only blocking defects it has
confirmed. Fix those, then finish. No rating, no extra verification pass; a
second review runs only if the first caught a breaking bug (CLAUDE.md, owner,
2026-10-22). The work-rating skill (`.claude/skills/work-rating/SKILL.md`) runs only
when the owner asks for a score.

**Tests run only in CI.** No agent runs the tests or the validator locally,
and none is launched just to run them. Push code and deck changes, then read
CI's result, ignoring checks irrelevant to the change (CLAUDE.md, "Git, PRs
and CI"). A docs-only push to main needs no CI check (owner, 2026-10-22:
"Doc pushes do not need CI.").

### Tests check behaviour

The owner, 2026-10-20: "there is no need for 4000+ tests. That can easily be
cut down to about 100-500. You are testing every code change. No point in
that at all. You should only check behaviour." A test says what a learner or
a deck author sees happen, not how the code does it. A change adds a test
only for a behaviour no test covers yet, never one per code change, and not
for coverage, for every branch or for every case of a loop. The suite is
already cut down ([Plan Test Cut](https://github.com/aaronified/fluenough/wiki/Plan-Test-Cut)). Other
documents point here.

### Files where you should expect contention

`pubspec.yaml`, `lib/core/data/*`, `lib/core/models/card.dart`,
`lib/l10n/app_en.arb`.
Touch them in their own small PR, merged quickly, rather than as part of a
large feature branch that sits open for a week.

---

## Branches, commits, pull requests

`main` is protected. As a contributor you cannot push to it directly: every
change goes through a pull request that needs one approving review, all four
CI jobs green, and every review conversation resolved. Force pushes and branch
deletion are refused. Work on a branch from the start. (An agent's work for
the owner goes through a pull request too, except a change to documentation
only, which the owner has pushed straight to main: see [CLAUDE.md](CLAUDE.md).
A deck pull request is opened in
[aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks),
against its `main` (owner, 2026-12-27: "yes, use aaronified/fluenough-decks"),
never against `decks-live` here, which is a read-only mirror of it.
A change to decks only needs "Validate decks" and "Released app reads the
decks" green. Deck work goes in larger pull requests, several units each: see
[CLAUDE.md](CLAUDE.md).)

Never create or push git tags; the owner tags releases.

**Changelog entries (owner, 2026-10-31).** Each pull request adds its own
`CHANGELOG.md` line under `## [Unreleased]`, and the line starts with a short,
plain, user-facing headline: what the learner notices, in a few words, bold,
ending in a full stop, then the detail and the issue number.

```
- **Situations on Today.** Six buttons open sheets of key phrases for everyday moments (#724).
```

The app lists the headlines, as bullets, in a sheet shown once on the first
launch after an update (#944), so the headline has to make sense on its own.
Entries written before this rule are read up to the first of ` (#123)`, a
colon, a full stop and space, or a spaced dash. An entry that starts with a
backtick (a tool, a file, a command) is for developers and is not listed. The
rule is `headlineOf` in `lib/core/updates/whats_new.dart`.

Branch names: `<area>/<short-description>` — `deck/fr-core-100`,
`feat/production-drill`, `fix/grader-article-stripping`, `docs/adr-tts-update`.

Commit subjects in the imperative, under ~70 characters. Explain **why** in the
body; the diff already shows what. If a commit is hard to summarise in one
line, it is probably two commits.

**Disclose agent assistance.** Where an agent wrote a substantial part of a
change, add a trailer:

```
Co-Authored-By: <Agent name> <noreply@example.com>
```

This is not a judgement on agent-written code — it is review context. A
reviewer reads uncompiled agent-written Dart differently from hand-tested code,
and should be told which one they have.

**Say what you actually verified.** "Validator passes, `flutter test` not run —
no SDK available" is a genuinely useful PR description. Claiming tests pass
when they were never run wastes a reviewer's afternoon and is the fastest way
to lose trust in this workflow.

---

## What an agent must not decide alone

Open an issue and get a human answer before:

- changing the licence, or anything in `LICENSE-EXCEPTION.md`
- adding, removing or major-version-bumping a dependency
- changing the deck format schema, or anything that alters card ids
- replacing the scheduling algorithm
- changing the database schema in a non-additive way
- changing the application id or anything about signing

Agents must not merge their own pull requests. Every contributor's change gets
human review.

Superseding an existing ADR is a decision, not a refactor. If your change
contradicts one, that is a conversation first — and if agreed, a **new** ADR
marking the old one `Superseded`. Do not edit the reasoning in an accepted ADR.

---

## Failure modes to watch for

Specific to this repository, roughly in order of likelihood:

| The tempting change | Why it is wrong |
|---|---|
| Making card ids sequential and tidy | Destroys every user's review history. Rule 1. |
| "Fixing" `native: "no"` to `native: no` | Text to the app and the validator, but the boolean false to any YAML 1.1 tool. Rule 2. |
| Adding a package for something small | Dependencies are a shared cost. Rule 6. |
| Regenerating a deck to change one card | 46-line diff for a 1-line fix. Rule 8. |
| Running `flutter create` and committing the result | Rule 4. |
| Putting scheduling logic in a widget | Makes it untestable without a device. Rule 3. |
| Treating a `flutter analyze` error as a broken design | It analysed clean on 3.47.1; an error means your change. Fix it. |
| Typing an English label straight into a widget | Every screen has to be re-laid-out later, not just re-strung. Rule 10. |
| Fanning out repository reading on a pricier model than Haiku | Searching is cheap-tier work. See *How agents should run work*. |
| Making the grader stricter so tests look cleaner | Typo tolerance is deliberate — see `wiki/Deck-Format.md`. |
| Bundling a neural TTS model | Covers ~10 languages against a language-agnostic goal. [ADR-0002](https://github.com/aaronified/fluenough/wiki/ADR-0002-System-Tts). |

When something in this codebase looks inconsistent, check the ADR pages in the
wiki ([ADR Index](https://github.com/aaronified/fluenough/wiki/ADR-Index)) before correcting it. Much of what looks accidental is decided.

---

## Adding an ADR

Architectural decisions are wiki pages: `wiki/ADR-NNNN-Title-With-Dashes.md` in
the flat `wiki/` folder, numbered sequentially. There is no `docs/adr` file
(ADR-0044). Add the page to `wiki/ADR-Index.md`. `wiki-sync.yml` publishes it to
the wiki. The file has this shape:

```markdown
# ADR-000N: <the decision, as a statement>

- **Status:** Accepted
- **Date:** YYYY-MM-DD

## Context
What made a decision necessary.

## Decision
What was decided.

## Consequences
What this costs, not only what it buys. Be honest about the downsides.

## Alternatives considered
What was rejected, and why.
```

The ADRs are worth reading before your first substantial change — they
explain most of what is otherwise surprising about this codebase.

---

## Definition of done

- [ ] `python3 tools/validate_decks.py decks/` passes, if decks changed
- [ ] `flutter analyze` and `flutter test` pass, if code changed — or the PR
      says plainly that they were not run
- [ ] `dart format lib test` applied, and nothing else reformatted
- [ ] No card id renumbered, reused, or removed-and-replaced
- [ ] Every card whose base changes its stem (రావడం (rāvaḍam) to వచ్చింది
      (vaccindi)) says so in its notes
- [ ] A new language has `iso639_3` on every language block, and a
      `<code>-facts.yaml` with 30+ facts or an issue for one
- [ ] A test added only if the change adds a behaviour no test covers yet (*Tests check behaviour*)
- [ ] An ADR added if an architectural decision was made
- [ ] No user-visible string is a literal in a widget; new tokens are in
      `lib/l10n/app_en.arb`
- [ ] One independent review found nothing blocking, or its findings are fixed
- [ ] The PR describes what was verified and what was not

## Compile traps (no Dart SDK here; CI is the only compiler)

These slipped past every local read and cost a CI cycle each. Check the diff for them before pushing:

- Type promotion only works on local `final` variables, not on fields, getters or method calls: `final s = source; if (s is DiskLocated) { s.locate(...) }`.
- Undefined names and missing imports; required versus optional parameters; a constructor that does not initialise a new `final` field.
- `unused_element_parameter` (an optional parameter nobody passes), `use_null_aware_elements` (`?x` instead of `if (x != null) x`), `prefer_single_quotes`, `prefer_const_constructors` and `unnecessary_const`, `unawaited_futures`, unused imports, duplicate local names.
- `dart format`: 80 columns, and wrapped arguments that fit on one line are collapsed.
- Doc comments: no bare angle brackets (use backticks).
- User-visible strings go through the ARB files (`python3 tools/check_ui_strings.py`).
- Validator output lines must not start with `info`.
