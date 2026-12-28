# Mockups

The wiki is the source of truth for documentation: https://github.com/aaronified/fluenough/wiki

**Rule:** Share the mockup's HTML and .md files with the owner, not screenshots.

## Awaiting approval

- `today-chain.html`: the Today chain's screens still to build (owner,
  2026-10-23: "Do all the mockups needed for the today chain together, in one
  screen."): situation cheatsheets and their inspect view (#724, built in 0.7.0, so no longer awaiting), the decks
  page's Learn only... chooser for every course (#723) and the conversation
  screen (#722). Today with one button (#521, #680) and the minutes-a-day
  setting (#485) are built, so their screens are removed. Hindustani and
  Bengali, light and dark, 1.4x. Open choices are tweak controls and are
  listed in `today-chain.md`, with the self-check.


- `reviewer-ux.html` (`reviewer-ux.md`): the reviewer screens of `wiki/Plan-Reviewer-UX.md`, by exception (a card is fine unless flagged). Open questions are listed in `reviewer-ux.md`.

- `onboarding.html` (`onboarding.md`): first run and what is introduced after it,
  design C (start at once) beside today's screens, each step labelled with when
  it happens; includes the question asked when a second language is listed ("do
  you want to review decks?"), where "Review decks" is found, and the two
  placement tests (lessons and reviewing) with their card on Today
  (`wiki/Plan-Onboarding.md`, issue #2611). Waiting: approval.

## Current and approved

Each is the spec for its screen. Don't rewrite one without the owner's
approval.

- `settings.html`: Settings as a short list of section pages, with every
  planned change folded in: Sources in Your languages (#469); Look and
  language as the Look screen with an App language row, English only until
  #46; Your data as the backup page itself, with backup and restore
  (cloud, recent and cloud backups, the restore sheet) and the review log
  fully expanded on it, no page between (#473, #470; owner, 2026-10-12); Your
  decks with the custom deck check after an upload (#475, #495, 0.6.0);
  switches only for the activities a learner may skip (#243); Reminders for
  several languages (#90, 0.6.0); an App log screen; Profiles and privacy
  (PIN lock, profiles, Delete this profile) from the profile card (#204);
  and destructive actions in the error colour. Approved by the owner,
  2026-10-12, with the decisions the page marks Proposed (#496).

## Approved

Approved by the owner on 2026-11-12 (deck kinds, topics and recommendations,
`wiki/Plan-Deck-Kinds-And-Topics.md`, task T17). Build them exactly; the
self-checks and notes are in the Markdown file of the same name. Remove each
once its feature is built.

- `search-results-tabs.html` (`search-results-tabs.md`): search results as
  tabs by kind, with level marks and "Add to my courses" on a hidden result
  (#1140; tasks T16 and T18).
- `topic-page.html` (`topic-page.md`): a topic's page and its drill (#1137;
  tasks T14 and T19).
- `culture-in-course.html` (`culture-in-course.md`): culture woven through
  the course, the creator card, the timeline and the "Added from search"
  group (#1133, #1134; task T20).

## Built without waiting (owner, 2026-11-07)

- `progress-placement.html` (with `progress-placement.md`): the Progress star's hatched placed layer and legend, the Languages sheet's unit and range lines, and the Find my level result (#1063, Plan-Placement-V3). Remove it once the owner has seen it built.

## Deleted (owner, 2026-10-12)

These were fully built, so their mockups were deleted. Code comments still
name them. They are in git at 19d200b
(`git show 19d200b:docs/mockups/<name>.html`):

- `skills-practise.html` (with `skills-practise.md`): the skill sliders with
  how well you know a skill apart from whether you practise it. Design B,
  approved by the owner, 2026-12-27 ("B. But use the dual tone aesthetics.
  Build."), built with the cards in two tones and removed once built. It is in
  git history at `274538f95`:
  `git show 274538f95:docs/mockups/skills-practise.html`.
- `two-tone-cards.html`: the drill card, Today's skill card and the teaching
  and evaluation cards in the two-tone header card look (owner, 2026-12-26:
  "I will go with A. Looks cleaner. Build and then release once merged."),
  built and removed once built. It is in git history at `7bade7633`:
  `git show 7bade7633:docs/mockups/two-tone-cards.html`, with
  `two-tone-cards.md`.
- `private-your-decks.html`, `private-import-review.html` and `private-update-summary.html`: private language packages (#1017, `wiki/Plan-Private-Languages.md` tasks 8, 14 to 18), approved by the owner, 2026-11-13 ("mockup is fine"), built in the third slice and removed once built (owner, 2026-10-16: "Remove when built"). They are in git history at `432a51e`: `git show 432a51e:docs/mockups/private-your-decks.html`, with the `.md` notes of the same names.
- `reviewer-mode.html`: reviewer mode (#471, #476, #477, #508), approved by
  the owner, 2026-10-17 ("The reviewer mode mockup looks fine. Build it."),
  built and removed once built (owner, 2026-10-16: "Remove when built"; all
  four issues are in the CHANGELOG, removed 2026-11-04). It is in git history
  at `98be3004`: `git show 98be3004:docs/mockups/reviewer-mode.html`.
- `session-result-and-hours.html`: hours spent and hours left on Progress
  (#227) and the session result (#486), built and removed once built
  (CHANGELOG 0.6.x; the result is now a pill per skill, owner, 2026-10-30;
  removed 2026-11-04). It is in git history at `98be3004`:
  `git show 98be3004:docs/mockups/session-result-and-hours.html`.
- `adapted-to-you.html`, with its earlier versions `ambient.html`,
  `moment.html` and `story.html`: "Adjusted to you" (ADR-0035).
- `language-picker.html`: the language picker (#443).
- `language-bar.html`: the language bar on Today, Decks and Progress,
  built in #528 and removed once built (owner, 2026-10-16: "Remove when
  built"). It is in git history:
  `git show 25522ea:docs/mockups/language-bar.html`.
- `languages-learning.html` (second version): the bin on a language's sheet and the dialog
  that deletes its data (#861), built in 0.9.3 (PR #1064, CHANGELOG 0.9.3) and
  removed once built (owner, 2026-10-16: "Remove when built"; removed
  2026-11-07). It is in git history at `7c7a5fcb`:
  `git show 7c7a5fcb:docs/mockups/languages-learning.html`, with
  `languages-learning.md`.
- `languages-learning.html` (first version): Languages I'm learning (#626), built and
  removed once built (owner, 2026-10-16: "Remove when built"). It is in git
  history: `git show 4e094b9:docs/mockups/languages-learning.html`.
- `languages-you-know.html`: Languages you know, with the bottom-sheet
  script question (#490), built and removed once built (owner, 2026-10-16:
  "Remove when built"; tidied 2026-10-20). It is in git history at
  `c6925d6c`: `git show c6925d6c:docs/mockups/languages-you-know.html`.
- `set-cards.html`: a set card in a lesson (#515), built in 0.4.4 and
  removed once built (owner, 2026-10-20: "delete all obsolete ones"). It is
  in git history at `c6925d6c`:
  `git show c6925d6c:docs/mockups/set-cards.html`.
- `progress.html`: the Progress tab redesigned, one colour per skill (owner,
  2026-10-26), built and removed once built (CHANGELOG: "Progress is
  redrawn"). It is in git history at `3ceac77`:
  `git show 3ceac77:docs/mockups/progress.html`, with `progress.md`.
- `all-tags.html`: the All tags page (#499), beautified (owner, 2026-10-24),
  built and removed once built (CHANGELOG: "All tags is two lines and a thin
  bar a row"). It is in git history at `3ceac77`:
  `git show 3ceac77:docs/mockups/all-tags.html`, with `all-tags.md`.
