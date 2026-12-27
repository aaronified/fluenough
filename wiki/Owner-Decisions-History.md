# Owner decisions history

Source of truth: this wiki page.

Owner decisions that no longer govern, or that applied for one week, moved
out of `CLAUDE.md` on 2026-11-02 so that the file agents read every session
holds only the rules in force. Nothing was dropped: each rule and each owner
quote is kept here as it was written, with the rule that replaced it. The
rules in force are in `CLAUDE.md` ([Agentic-Coding](Agentic-Coding) copies
it).

The restructure was decided by the owner on 2026-11-02 ("Wiki is the main
home for all docs. other docs are obsolete"; `CLAUDE.md` restructured: rules
summary at the top, rules grouped under five headings, history moved to a
wiki page, every quote kept).

The old heading "How the owner works (owner, 2026-10-11)" held most of the
bullets. They are now grouped in `CLAUDE.md` under five headings (Agents and
models; Git, PRs and CI; Releases and milestones; Content and decks;
Mockups, issues and dependencies), each bullet with its own date and quote.

## 0.6.0 (owner, 2026-10-23)

Both weeks have shipped, so this is history.

The 2026-10-18 hold on 0.6.0 is lifted (owner, 2026-10-23: "We are working on
0.6.0 anyway"). Deck work and 0.6.0 work go on side by side.

Milestones by week (owner, 2026-10-23: "This week is 0.6.x, next week is
0.7.x"). This week's work, and deck content for existing courses, goes in
0.6.0; next week's (focus tracks #723, cheatsheets #724, the reviewer-mode
overhaul with its onboarding) goes in 0.7.0.

## Rules that were replaced

Each entry gives the sentence that stood in `CLAUDE.md`, then the earlier
rule it replaced, as it was written (from the file's git history).

### The agent limit (owner, 2026-10-22)

2026-10-22 limit: at most three agents at once, never more than two Sonnet; replaced 2026-11-11 by: at most two agents at once, even if both are Haiku.

### The deck builder limit (owner, 2026-11-06, 2026-11-14)

2026-11-06 slots: "one Haiku deck builder", and the queue's 2026-11-14 order "Up to three Haiku deck builders work in parallel"; replaced for deck workers 2026-11-14 by rule 17 in [Deck-Work-Queue](Deck-Work-Queue.md): as many Haiku deck workers as the work needs, all committing to one shared branch per language level, one pull request and one Sonnet review for that branch. When the reviews will run, drop 2 deck workers for each sonnet review (owner, 2026-11-14: "When the reviews will run, drop 2 deck workers for each sonnet reviews."). While a Sonnet review runs, the architect runs two fewer deck workers for each review running, so the total number of agents stays about the same; no new deck worker starts in the freed slots until that review has finished, and deck workers already running are never stopped.

### The agent slot split (owner, 2026-10-22, 2026-10-23)

Replaced by the 2026-11-06 rule in `CLAUDE.md`, under "Which model does what":
"one Haiku deck builder, one Sonnet coder, and an extra Sonnet only while a
review runs, for a deck or a code PR". The three-agent cap, with no more than
two Sonnet, is kept.

In `CLAUDE.md`, under "Which model does what (owner, 2026-10-22)", as it
stood on 2026-11-02:

> At most **three agents run at the same time, and never more than two
> Sonnet** (owner, 2026-10-22).
>
> **Slots** (owner, 2026-10-23: "1 haiku and 1 sonnet (reviews and associated
> bug fixes) keep on decks. 1 sonnet on the today chain."): one Haiku and one
> Sonnet keep on decks, and the Sonnet takes reviews and their associated bug
> fixes. One Sonnet runs the Today chain (#722, #723, #724; their mockups are
> done together on one page).

### The Opus rules (2026-10-09, 2026-10-12, 2026-10-16, 2026-10-17)

In `CLAUDE.md`, under "Which model does what (owner, 2026-10-22)": "At most
three agents run at the same time, and never more than two Sonnet (owner,
2026-10-22). This replaces the earlier Opus rules (2026-10-09, 2026-10-12,
2026-10-16, 2026-10-17)."

The earlier rules, as they stood on 2026-10-17 under "Which model does what
(owner, 2026-10-09)":

> When work is handed to subagents or workflows, pick the model by the job:
>
> | Job | Model |
> |---|---|
> | Docs, reviews and audits | Sonnet |
> | Writing decks | Haiku at low effort, reviewed by Sonnet at medium effort (owner, 2026-10-17) |
> | Fan-outs and large reads | Haiku |
> | Small coding jobs and bug fixes | Sonnet, reviewed by Opus (owner, 2026-10-16) |
> | Complex coding that touches several files | Opus |
> | UI mockups | Opus (Sonnet was not enough, owner, 2026-10-12) |
>
> "All small coding jobs will be by sonnet from now on. Only complex ones that
> touch multiple files will be via opus." (owner, 2026-10-16)
>
> At most **two Opus agents run at the same time** (owner, 2026-10-09). The
> quota is shared: each Opus slot left unused buys 1.5 Sonnet agents, and each
> Sonnet slot 1.5 Haiku agents (so one Opus slot = 1.5 Sonnet = 2.25 Haiku).
> Pause and queue Opus work rather than run a third; prefer the cheaper model
> wherever the table above allows it.

Before that, on 2026-10-09: docs, reviews and audits Sonnet; writing decks
Sonnet; fan-outs and large reads Haiku; fixing and coding Opus; at most two
Opus agents at once, with the same quota exchange.

For a day the replacement also read: "One Sonnet slot is kept for coding
(owner, 2026-10-23); reviews and other Sonnet work share the other." The slot
rules below replaced that sentence.

### The slot rules

In `CLAUDE.md`, under "Slots": "This replaces the earlier slot rules (2 Haiku
deck agents; reviews only in the coder's gaps)." The earlier rules were the
sentence above, "One Sonnet slot is kept for coding (owner, 2026-10-23);
reviews and other Sonnet work share the other.", and two Haiku deck agents,
with reviews run only in the coder's gaps.

### Only Telugu and Bengali are built here (owner, 2026-10-17)

In `CLAUDE.md`, under "Every language's path and decks are built here": "This
replaces the 2026-10-17 rule that only Telugu and Bengali were built here; the
other courses' decks (#420) and the new courses' paths are no longer left to
contributors." (`CLAUDE.md` keeps the part after the semicolon.)

The earlier rule: "Only the Telugu and Bengali decks are built here in full
(owner, 2026-10-17: "You will only build the telugu and bengali decks in
full. Other decks will then be marked as direct-code"; on when: "Now"). The
other courses' decks (#420) are `direct-code`, for contributors."

### The B1 target of the deck priority (owner, 2026-10-18)

In `CLAUDE.md`, under "Deck priority": "This replaces the 2026-10-18 target of
B1. The owner's earlier "Once these decks are done till B1 and we have added
the movies songs books parts, we can finally start advertising the app." is
superseded for the B1 part."

The earlier rule, as it stood on 2026-10-22: "**Deck priority** (owner,
2026-10-18). Decks are built to B1 in this order: 1. Telugu, 2. Bengali, 3.
Spanish, 4. Marathi, 5. Kannada, 6. Assamese, 7. Chinese, 8. Hindustani, 9.
Japanese, 10. Korean, 11. Toki Pona (owner, 2026-10-20: "Make it high priority
(11th language)"; built next week). "Once these decks are done till B1 and we
have added the movies songs books parts, we can finally start advertising the
app." Other languages' paths and decks follow."

### The second list to B1 (owner, 2026-11-06, replaced the same day)

The first correction of 2026-11-06 made the second list a B1 target: "Complete the placement fix, then carry on with the decks. On the 1st list of languages, get the situations cards before the all A1. Both will come after the 2nd list gets B1." The owner then replaced it the same day: "Ok, sorry. 2nd list A1 and all languages first deck only. Only classical sanskrit to B1." The second list therefore stays at A1 as set on 2026-11-02 ("the second list to A1"), and only Classical Sanskrit goes to B1. See "Deck order after the placement fix" in `CLAUDE.md`. Nothing about A1 was superseded.

### The second list A1-only rule (owner, 2026-11-06, replaced 2026-11-17)

A1-only for the second list (2026-11-06) is superseded by 2026-11-17: second list to Complete, one language at a time, after the first list. See "Order: first list, then second list, each to Complete" in `CLAUDE.md`.

### Order after the first list (owner, 2026-11-20)

Owner, 2026-11-20: "After classical sanskrit, complete tamil. Then do A1 for all list 2 languages including vedic sanskrit."

The order is now: (1) Classical Sanskrit to Complete (running), (2) Tamil to Complete on the app measure, (3) then A1 only for every other second-list language, Vedic Sanskrit included (Malayalam, Santali, Korean, Afrikaans, Italian, German, Russian, Greek, Polish, Vedic Sanskrit), one session at a time. This replaces "each to Complete" for the second list except Classical Sanskrit and Tamil. The 2026-11-17 rule "each second-list language to Complete" is superseded for every language except Classical Sanskrit and Tamil. See "Order after the first list" in `CLAUDE.md`.

### Swahili replaces Afrikaans on the second list (owner, 2026-11-20)

Owner, 2026-11-20: "Remove africaans in list 2 and replace it with the most spoken african language."

Decision made by the orchestrator: Swahili (Kiswahili, `sw`), the most spoken African language by total speakers (about 200 million, mostly as a second language), takes Afrikaans's place on the second list, in the same position. Afrikaans moves to the third list (first words only). Swahili already has a language entry and a path (84 units, 1 built), so only its phonology plan is checked before its A1 build. See "Swahili replaces Afrikaans on the second list" in `CLAUDE.md`.

### Dictionaries before deck work (owner, 2026-12-04, replaced 2026-12-06)

Owner, 2026-12-04: "Stop deck work after the current ones complete. Instead do the dictionaries of all first list languages first. And remember, even when script is not learnt, the dictionary will be in the language's script only. All meanings in english. If a language has two scripts, the dictionary will be in the first script (like devnagari for Hindustani)." The own-script half is still in force (CLAUDE.md, "Content and decks"). The first half held CLAUDE.md's line "First-list dictionary packs come before deck work" and the pause of deck work it set.

Replaced on 2026-12-06 by the owner's "Whatever could be built is built. Now archive the dictionary sessions then" (the dictionary sessions finished and were archived) and "Restart the deck works. 2 at a time." (deck work restarted, two language sessions at a time).

### Three language sessions at once (owner, 2026-12-01, replaced for the present 2026-12-06)

Owner, 2026-12-01: "you can run 3 languages at once." This replaced the one-session-at-a-time limit of 2026-11-17: up to three language sessions at the same time, each a Sonnet architect session with its own agents. Replaced for the present on 2026-12-06 by "Restart the deck works. 2 at a time." (two language sessions; Punjabi A1 and Maithili A1).

### Push straight to main (owner, 2026-10-11)

`CLAUDE.md` still says, in "Pull requests for everything else": "(owner,
2026-10-16: "Do use PRs for everything", replacing "Push straight to main" of
2026-10-11)". The 2026-10-11 rule, under "How the owner works (owner,
2026-10-11)":

> **Push straight to main.** Documentation, plans and the 0.5.0 work go
> directly to main, with no pull request. Push only after the checks pass:
> analyze, the full test suite (read its "All tests passed" line, not just
> the last line of output), the deck validator and the tools' tests, and
> after one Sonnet review finds nothing blocking.

### Merge after the owner approves (owner, 2026-10-16, replaced 2026-12-26)

Under "Pull requests for everything else": "The owner approves it in review; then merge it once CI is green (owner, 2026-10-16, on #529: "I have approved it in review. So you should be able to merge")." Replaced on 2026-12-26 by "Always merge after CI pass, for our PRs. For others' PRs, always review them yourself".

## Contributor DhyanendraSinghSikarwar (2026-10-13)

These rules apply only to the contributor session named here. `CLAUDE.md`
keeps one sentence that points to this section.

When the session's GitHub user is `DhyanendraSinghSikarwar`, these rules
replace "Push straight to main" above:

- **Author.** Before the first commit, run:
  `git config user.name "DhyanendraSinghSikarwar"` and
  `git config user.email "87273551+DhyanendraSinghSikarwar@users.noreply.github.com"`.
- **Trailer.** End each commit message with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. No
  `Claude-Session` line.
- **Branches and PRs.** One branch and one PR per issue, named
  `issue-<n>-<slug>`. Work without an issue uses a branch name without a
  number. Never push to main.
- **Commits.** One commit per fix, even within a PR. Push each one as soon
  as it is made.
- **Skills.** Use the repo's skills in `.claude/skills/`.
- **Decisions.** Ask whenever in doubt. Never decide alone.

## CC BY-NC sources (2026-11-20)

Owner asked: "Why can we not use cc by nc?" Then: "Record this and move on for now".

**Answer recorded.** The code is GPL-3.0 and deck content is CC BY-SA 4.0. CC BY-NC adds a NonCommercial restriction that neither BY-SA nor GPL allows, so NC data (SignBank, SignBank Plus) cannot be redistributed under the project's licence. NC would also bar commercial use of the decks (a paid app, ads, sold forks). [ADR-0003](ADR-0003-Licence) weighed non-commercial licences and chose not to use one.

**Options laid out:**

1. Keep the ban and ask SignBank's owners for a permissive licence on a subset. This is the orchestrator's recommendation. Main downside: it depends on a reply, and a one-off grant is not a licence change.
2. Ship sign decks as a separate NC-licensed pack outside the CC BY-SA decks. Main downside: decks are no longer uniformly BY-SA, and the app and forks need a licence carve-out. It needs an ADR-0003 amendment first.
3. The ASL options already listed: allow the hosts the build proxy blocks, get written permission from Sutton, or have a Deaf ASL reviewer write original signs.

**Status:** no decision (resolved for now on 2026-11-21: out; see [NC content is out for now](#nc-content-is-out-for-now-and-decks-live-moves-to-its-own-repository-2026-11-21) below). The owner said to move on for now. ASL and ISL stay unbuilt until the owner decides.

See also: [ADR-0003](ADR-0003-Licence) · [Deck-Work-Queue-FirstWords](Deck-Work-Queue-FirstWords)

## NC content is out for now, and decks-live moves to its own repository (2026-11-21)

Earlier the same day the owner argued that decks and fonts are never behind a payment ("Only payments will be about cosmetics and donations") and that NC content would sit in downloads, not in the app. Then decided: "Ok. Leave out nc for now. We will move decks-live to a separate public repo, fluenough decks, soon. The NC decks will be there as complete NC decks. Like this language is SA, this is NC."

**Decision 1: NC content is out for now.** No CC BY-NC data (SignBank, SignBank Plus, NC recordings) enters any deck today. ASL and ISL stay unbuilt. This resolves the 2026-11-20 entry above.

**Decision 2 (plan, "soon", not scheduled):** `decks-live` moves to a separate public repository named "fluenough decks" (exact name and owner still to confirm). NC decks go there only as COMPLETE decks: the licence is per language or deck set, never mixed inside one deck. A language is either CC BY-SA 4.0 or CC BY-NC as a whole.

**Reasons discussed.**
- F-Droid and forks are weaker objections when NC content is downloaded data kept apart from the app (the app stays GPL-3.0, the decks are separate works, as the decks already are under CC BY-SA).
- The real constraints that remain: no mixed licences inside a deck file; the Play build with paid cosmetics (#1103) is a grey area; the validator must allow NC only on whole NC decks; forks of the code repository no longer inherit deck data.
- The F-Droid policy pages could not be read (f-droid.org was not reachable from the agent session), so nothing is claimed here about F-Droid anti-features.

**Status:** no longer parked (owner, 2026-12-27): the move comes next after release 0.19.0, and the new repository is `aaronified/fluenough-decks` (owner: "yes, use aaronified/fluenough-decks"). The plan is [Plan-Decks-Repo-Split](Plan-Decks-Repo-Split), tracked in the issue linked from it. ADR-0003 is amended only after the owner approves that plan.

## Marathi final anusvara and schwa (2026-11-21, #1476)

Asked "whether Marathi's word-final anusvara follows `ṁ` (as Telugu does) or
stays `m̐`", the owner answered "1. Standardize": Marathi readings write a
word-final anusvara as `ṁ`, the same as Telugu (2026-10-19 rule, course-wide).
Asked about the Marathi schwa rule over-deleting in long words, for example
स्वजनजनधनाचा and गजवदन, the owner answered "2. Fix". Both are built in
`tools/transcribe.py`; the reasoning and what is still the owner's to confirm
are in [Plan-Ipa-Revamp-And-Language-Phonology](Plan-Ipa-Revamp-And-Language-Phonology)
("Marathi readings: final anusvara and schwa").

See also: [Agentic-Coding](Agentic-Coding) · [ADR-0044](ADR-0044-Documentation-Lives-In-The-Wiki) · [Home](Home)
