# Plan: decks-live moves to a separate public repository

Source of truth: this wiki page.

Status: cut over on 2026-12-29 (approved by the owner that day: "start. ask"), release 0.21.0: decks, dictionaries, the bots and the app use `aaronified/fluenough-decks`, and `decks-live` is mirrored until 2027-03-31. Left: the freeze after that date (WP11, [After the freeze](#after-the-freeze-on-a-released-app)) and the deck branches still in the code repository (WP10, [Open pull requests and branches](#open-pull-requests-and-branches)). The rest of this page is as it was planned.

Tracks #1677.

The facts on this page were re-checked on 2026-12-27 against `main` (`7ce135797`), `decks-live` (`4c6a7ff32`) and release v0.18.0. What could not be checked is listed under [What was checked](#what-was-checked-and-what-was-not).

## What the owner decided

- 2026-11-21: "Ok. Leave out nc for now. We will move decks-live to a separate public repo, fluenough decks, soon. The NC decks will be there as complete NC decks. Like this language is SA, this is NC."
- 2026-11-21, earlier that day: decks and fonts are never behind a payment ("Only payments will be about cosmetics and donations"), and NC content would be in downloads, not in the app. See [Owner-Decisions-History](Owner-Decisions-History#nc-content-is-out-for-now-and-decks-live-moves-to-its-own-repository-2026-11-21).
- 2026-12-27: "Next roadmap: 1. Separate repo for the decks 2. Streamlining in-app deck review process". The move is no longer parked.
- 2026-12-27: "yes, use aaronified/fluenough-decks".

So NC is out today, and the move is the way it may come back, as whole NC languages only. **NC support is a later step and does not block the move** ([Later: NC courses](#later-nc-courses)).

This reverses the 2026-11-06 choice of a branch over a second repository in [Plan-Decks-Branch](Plan-Decks-Branch). That page rejected a second repository as "more to run for one owner"; the licence question is the new reason.

## The move in one page

- New public repository `aaronified/fluenough-decks`, default branch `main`. It starts as a copy of `decks-live` with its history.
- Folder names do not change (`decks/`, `dictionaries/`). The app's one address changes from `.../aaronified/fluenough/decks-live/` to `.../aaronified/fluenough-decks/main/`.
- The tools (validator, index tool, bots) stay in the code repository. Deck CI puts them together with the decks at run time, as `decks-live` does today.
- `decks-live` stays in the code repository as a read-only mirror for installed apps, for three months after the release that reads the new address. Then it is frozen. It is never deleted.
- A frozen branch looks healthy to an old app, so the freeze leaves a notice behind ([After the freeze](#after-the-freeze-on-a-released-app)).
- The wiki, issues, releases and main's frozen `decks/` do not change.

Defaults, each the owner can change when approving:

| Choice | Default |
|---|---|
| Mirror period | Three months after the release that reads the new repository |
| Telling learners on older apps | A gated deck at the freeze, the release notes and the README |
| Where deck issues live | This tracker, the code repository's |
| History | Kept: `decks-live` is pushed as the new `main`, with the same commit ids |
| A "the decks moved again" field in the index | Not built. The name is chosen, and it would let a downloaded file redirect the app |
| NC courses | A later step, after the mirror stops |

## What is on decks-live, and where it goes

`decks-live` holds 33,229 files, 684.4 MB uncompressed, and 5,345 commits.

| On `decks-live` | Files | Size | After the move |
|---|---|---|---|
| `decks/<lang>/` (95 language folders) | 28,730 | 266.9 MB | New repo, same path |
| `decks/fonts/` (30 fonts, each with its licence text) | 60 | 70.4 MB | New repo |
| `decks/` top files: `index.json` (10.3 MB), `review-queue.json` (2.9 MB), `themes.yaml`, `sections.yaml`, `sentence-bank-en.yaml`, `min_app.json`, `README.md` | 7 | 13.3 MB | New repo |
| `decks/creators/`, `decks/recommendations/` | 153 | 2.9 MB | New repo |
| `dictionaries/` (78 packs, each with `LICENSE.txt`, and `index.json`) | 2,714 | 306.4 MB | New repo, same path |
| `docs/review-queue/` (read by `review-queue.yml`) | 89 | 2.6 MB | New repo |
| `review-answers/` (answers to the daily questions, one file today) | 1 | under 1 KB | New repo |
| `.gitattributes`, `.gitignore` | 2 | 2 KB | New repo. Keep the byte-exact rules, `dictionaries/** -text` among them |
| `.github/workflows/` `ci.yml`, `deck-index.yml`, `dictionary-index.yml`, `review-queue.yml` | 4 | 22 KB | New repo, adapted (WP4) |
| `.github/actions/main-tools/` | 1 | 1 KB | Replaced by a composite action in the code repo (WP1) |
| `.github/PULL_REQUEST_TEMPLATE.md`, `ISSUE_TEMPLATE/bug_report.md` | 2 | 2 KB | Rewritten in the new repo. The PR template licenses contributions under GPL-3.0, which is wrong for decks: it must say CC BY-SA 4.0 |
| A stale copy of the app: `lib/`, `test/`, `tools/`, `assets/`, `wiki/`, `fluenough-brand/`, the rest of `docs/`, `.claude/`, `pubspec.yaml` and other root files | about 1,470 | about 22 MB | Not carried forward: deleted in the new repo's first commit (they stay in history). CI and deck sessions lay the code repo's current tools over the decks instead ([Design](#design)). `.claude/skills/build-deck` is replaced by main's current one |

`main` has no `dictionaries/`. Its `decks/` is a frozen copy (4,193 files, 104.9 MB, 59 languages, index last changed 2026-11-06) and stays as it is.

## Everything that reads or writes decks-live

Found by searching `main` and `decks-live` for the branch name, the raw address and the constants that hold them.

### The app, web and release

| Piece | What it does | Change | WP |
|---|---|---|---|
| `GitHubDeckFetcher.defaultBase`, `lib/core/decks/deck_fetch.dart` | The one address. Used for decks and dictionaries (`lib/main.dart`, `lib/main_web.dart`), the web fetcher (`lib/app/web_deck_fetcher.dart`) and the network probe (`lib/core/network/network_probe.dart`) | New address | 8 |
| `lib/app/deck_downloads.dart`, `lib/core/dictionary/dictionary_packs.dart` | Fetch `decks/index.json`, `decks/review-queue.json`, `dictionaries/index.json` relative to that address | None: paths are unchanged. No address is stored on the device and files are compared by SHA-256, so nothing is downloaded again | none |
| `test/deck_downloads_test.dart` (the expected address) | Pins the old address | Update | 8 |
| Web deploy (`pages.yml`) and its smoke test (`tools/web_smoke.cjs`) | Deploys on **every push to main**; the smoke test downloads real decks | The web app moves as soon as the address change merges, before any release | order only |
| CI `App: live downloads` (`test/live/`), part of the required `Analyse and test` | Downloads through `defaultBase` | None, but from then on a code pull request depends on the new repo answering | order only |
| Release workflow | Runs the same live downloads test | None | none |

`lib/app/links.dart` opens the code repository's issues, releases and wiki. Those stay.

### Workflows and bots on main

| Piece | What it does with `decks-live` | Change | WP |
|---|---|---|---|
| `feedback-mail.yml`, `tools/mail_to_issues.py`, `tools/review_bot.py` (`DECKS_BRANCH`) | Every 15 minutes: files issues here, opens and merges `review-bot/*` pull requests into `decks-live`; also runs after "Deck CI" | Pull requests go to the new repo, issues stay here. Drop the `workflow_run` trigger: it cannot see another repository, and the schedule covers it | 3a, 3b, 7 |
| `tools/close_review_issues.py` | Closes a mail's issue here once its pull requests are done | Read the pull requests from the new repo | 3b |
| `reviewer-revocation.yml`, `tools/revoke_reviewers.py` | Every 6 hours: reverts a revoked reviewer's merged answers | Same retarget. It reads old commits by id, so history must keep its ids | 3b, 7 |
| `readme-languages.yml`, `tools/readme_languages.py` | Daily: reads `decks-live`'s index and updates the README on main | Read the new repo's index | 7 |
| `review-coverage.yml`, `placement-audit-live.yml` | Manual: check out `decks-live` | Check out `aaronified/fluenough-decks` | 7 |
| `tools/check_main_decks_guard.py`, `check_themes_in_sync.py`, `check_sample_contract.py`, `snapshot_sample_decks.py`, `lib/app/repository_decks.dart` | Name the branch in messages and comments only | Wording | 7, 9b |

`roadmap.yml`, `wiki-sync.yml`, `readme-media.yml`, `asr-export.yml` and `tests-only.yml` read nothing from `decks-live`.

### Workflows on decks-live itself

| Workflow | What it writes | Change |
|---|---|---|
| `ci.yml` (Deck CI; required checks "Validate decks" and "Released app reads the decks") | nothing | Move (WP4) |
| `deck-index.yml`, `dictionary-index.yml`, `review-queue.yml` | Commit `decks/index.json`, `dictionaries/index.json`, `decks/review-queue.json` as `github-actions[bot]`, pushing with `ADMIN_TOKEN` | Move (WP4); stop their `push` triggers on `decks-live` (WP6) |

### Documents

`CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`, `README.md`, the PR template and many wiki pages name `decks-live` (189 files under `wiki/`, `docs/`, `.claude/`, `.github/` and the root, 94 of them deck work queue pages). Update the ones that give instructions, before step 7 where they say where a deck pull request goes (WP9a) and after the release for the rest (WP9b): Contributing, Deck-Format, Deck-Building-Guide, Deck-Tools, Releasing, Review-Bot-Setup, Plan-Decks-Branch (a note), and an ADR that replaces the download address of [ADR-0037](ADR-0037-Decks-Download-From-Main). Queue pages and history stay as written.

## Released apps

Checked at all 70 `v*` tags: the address and the index parser in each.

| Versions | Read | After the move | What keeps them working |
|---|---|---|---|
| v0.1.0 to v0.3.4 | Nothing (decks bundled) | Unaffected | Nothing needed |
| v0.4.0 to v0.8.6 | `main`'s frozen `decks/` | Unaffected | Never change main's `decks/`; never rename the code repo |
| v0.9.0 to v0.18.0, and any release before the address change | `decks-live` (dictionaries from v0.14.0) | Current while the mirror runs, then whatever it held last | The mirror; never delete `decks-live` |
| The first release with the new address, and later | `fluenough-decks` `main` | Current | Never rename, delete or make private the new repo |

**Index keys.** Every released parser supports index `version` 1 and at the top level reads only `version`, `languages` and (from v0.10.0) `shared` and `shared_media`; below that, too, it looks entries up by name. A new optional key at version 1 is ignored by all of them. Raising the version would break them all. Up to v0.13.2 one unreadable language entry fails the whole index; from v0.13.3 only that language is dropped. Every release requires file paths that begin `decks/`, so the folder names must stay.

A field in the old index naming the new address would help nobody: released apps ignore it, and new apps do not read the old address. That is why it is not proposed any more.

### After the freeze, on a released app

Nothing in a released app says the decks moved. When the mirror stops, downloads still succeed against the frozen branch, so no error shows and courses just stop improving. The CHANGELOG line of the new release is seen only by someone who has updated, and the check for a new app release is off by default (`_autoUpdateCheck = false`, `lib/app/settings.dart`).

One thing a released app does say: a deck whose `min_app` is newer than the app is not downloaded and is counted in a notice ([ADR-0052](ADR-0052-Minimum-App-Version-In-The-Deck-Index)). The code is in every release that reads `decks-live` that was looked at (v0.9.0, v0.9.4, v0.9.5, v0.10.0, v0.18.0). So the freeze (WP11) adds to `decks-live`:

- one small new deck, listed in `decks/min_app.json` with `min_app` set to the first release with the new address. It must be a new file: `tools/deck_index.py` refuses to gate a file the released app already has;
- `FROZEN.md` at the root.

Older apps then show "1 new deck needs an app update", with an Update button, under the deck update button on the languages page (in v0.18.0, its Deck updates sheet), and "needs a newer version" on that language's row. It is no pop-up: a learner who never opens those screens sees nothing. It has not been tried. Try it on a v0.18.0 build against a staging index before relying on it. The release notes and the README also say that older versions get no new courses after the freeze date.

## Secrets, GitHub Apps and branch rules

### Secrets

The names come from the workflow files. Values, variables and token expiry dates cannot be read from a session.

| Secret | Used by | After the move |
|---|---|---|
| `ADMIN_TOKEN` (code repo) | `readme-languages`, `roadmap`, `wiki-sync`; the three index workflows on `decks-live` | Stays. The mirror pushes to `decks-live` with it |
| `ADMIN_TOKEN` (new, in `fluenough-decks`) | The three index workflows there | The owner creates it: secrets are per repository |
| `FLUENOUGH_BOT_APP_ID`, `FLUENOUGH_BOT_PRIVATE_KEY` | `feedback-mail`, `reviewer-revocation` | Stay; the App is installed on the new repo too |
| `FEEDBACK_GMAIL_ADDRESS`, `FEEDBACK_GMAIL_APP_PASSWORD` | `feedback-mail` | Stay |
| Keystore, key and `RELEASE_DEPLOY_KEY` secrets | `release` | Stay |

The new repo needs no other secret: the code repo is public, so its CI reads it without a token.

### GitHub Apps

- `fluenough-review-bot`: Contents and Pull requests read and write ([Review-Bot-Setup](Review-Bot-Setup)). Install it on `fluenough-decks`. Its token is made for one repository, so the workflows must ask for `owner: aaronified`, `repositories: fluenough-decks`. It reads check results with the workflow's own token (`mail_to_issues.py` passes `GITHUB_TOKEN` as the reader, `RestGitHub.checks()` uses it), and a refused read shows only as "pending", for ever. Whether that token can read another public repository is untested, so WP3a reads checks with the App's token when the decks are elsewhere, and the App gets **Checks: read** (owner step C).
- Claude GitHub App: needs access to the new repo before a session can push to it.

### Rulesets

Read with `gh api`; all active. The new repo gets the same three on its default branch. The three on `decks-live` stay, so the mirror keeps pushing as admin.

| Ruleset on `decks-live` | Rules | May bypass |
|---|---|---|
| `decks-live` (26697356) | No deletion, no force push; pull request with 1 approval, stale approvals dismissed, extra approval for unattributed changes, threads resolved | Deploy keys, admin role, App 5870201 |
| `decks-live-checks` (27825851) | Checks "Validate decks" and "Released app reads the decks"; branch need not be up to date | Admin role |
| `decks-live-no-delete` (26704492) | No deletion, no force push | Nobody |

Repository settings to match: public, head branches deleted on merge, merge, squash and rebase allowed.

## Open pull requests and branches

- No pull request is open against `decks-live`. One is open in the repository (#2609, against `main`).
- No review bot pull request and no open review or questions issue is waiting. No agreement pull request has ever existed, so revocation loses no record.
- These branches carry deck work with no open pull request. None moves by itself. All are far behind `decks-live`, which is ordinary here; the new repo keeps the commit ids, so any of them can be pushed there and merged.

| Branch in the code repo | Last commit | Commits ahead of `decks-live` | State of its files |
|---|---|---|---|
| `decks/es-hi-bn` | 2026-12-24 | 6 | 376 files not on `decks-live` (188 each in `decks/es/hi` and `decks/es/bn`; work in progress). Count commit by commit: the compare view stops at 300 |
| `decks/tlh-a1-wave1` | 2026-12-12 | 1 | 42 files not on `decks-live`; PR #2049 closed unmerged |
| `decks/el-b1-wave2` | 2026-12-13 | 15 | 13 files identical now, 66 differ |
| `decks/ml-phonetics-wave1` | 2026-11-23 | 29 | 84 identical, 80 differ |
| `decks/zh-phonetics-wave1` | 2026-11-15 | 5 | 212 differ |
| `decks/as-notes-wave1` | 2026-11-15 | 1 | 40 differ |
| `decks/kn-multiword-wave1` | 2026-11-15 | 2 | 4 differ |
| `decks/mr-phonetics` | 2026-11-15 | 1 | 1 differs |
| `decks/ja-resume-list` | 2026-11-17 | 1 | 1 differs |
| `claude/review-queue-mai-1797972167` | 2026-12-22 | 1 | 1 differs; PR #2321 closed |

"Differs" often means `decks-live` moved on after the branch; the content was not reviewed. Default: move `es-hi-bn` if it is still wanted when the freeze starts, and leave the rest for the owner to delete (agents cannot delete remote branches).

`main`'s `docs/review-queue/` is a stale copy with a few rows that `decks-live`'s does not have (in `README.md`, `ta.md`, `zh.md`). The new repo takes `decks-live`'s. Whoever does the cut-over reads those rows once first.

## Design

### Deck CI in the new repo

Today `decks-live` checks itself out and lays main's `tools/`, `assets/`, `test/`, `lib/` and the sample deck over it. Turn that round: check out the code repo and lay the decks over it. No tool changes, and `deck_index.py --strict-released` finds the release tags where it expects them.

A composite action in the code repo, `.github/actions/compose-decks/`, does it in this order (a checkout to the workspace root empties the workspace, so it must come first):

1. Check out `aaronified/fluenough` at the input `tools-ref` (default `main`) into the root. Input `fetch-depth` (0 for the index and release-reader jobs, with `filter: blob:none`).
2. Check out the calling repository into `_decks/`, with the inputs `token` (the default workflow token in CI, `ADMIN_TOKEN` in jobs that commit) and `ref` (empty by default, so CI gets the pull request). The three index jobs pass `ref: main`, as they pass `ref: decks-live` today: without it a run that waited in the queue builds from the commit that started it, without the earlier run's index commit, and its rebase can conflict.
3. Remove `decks/`, `dictionaries/`, `review-answers/` and `docs/review-queue/` from the root, then copy the four from `_decks/`.

Each deck workflow then replaces its `checkout` and `main-tools` steps with `uses: aaronified/fluenough/.github/actions/compose-decks@main`; every other step stays. A job that commits copies the one generated file back into `_decks/` and commits there. Job names, and so the two required checks, do not change. A pull request's own `tools/` files are never copied, so a deck pull request cannot change the tools that judge it.

Rejected: a git submodule (every validator change needs a pin bump) and publishing the tools as a package (more to run).

### Tools for deck sessions

The new repo holds no tools, and the tools read the decks beside them. `validate_decks.py --next-id <lang>`, step 2 of the deck skill, run in a code checkout would read main's frozen `decks/` and hand out ids already used. CI catches a clash with a card that exists, not the reuse of a deleted card's permanent id.

So a script in the code repo, `tools/lay_tools.py <decks checkout>` (WP1), lays `tools/`, `assets/`, `test/` and `lib/` over a decks checkout, the folders `main-tools` lays today. The new repo ignores them, so they are never committed. Builders run every tool from the decks checkout, and the deck skill and both repositories' agent rules say so (WP5, WP9a). The bot uses the same script (WP3a). The rule that no agent runs tests or the validator locally stands.

### The mirror

A workflow in the code repo pulls, so it needs no new secret.

- `.github/workflows/decks-mirror.yml`: hourly and by hand. `MIRROR_UNTIL` in the file is a date; empty means "do nothing", and after the date nothing more is mirrored.
- It reads the new repo's `main` commit id. If the newest mirror commit on `decks-live` already names it, it stops without downloading anything.
- Otherwise `tools/decks_mirror.py` replaces `decks/`, `dictionaries/`, `review-answers/` and `docs/review-queue/` on `decks-live` with the new repo's, commits "Mirror aaronified/fluenough-decks@<id>" and pushes with `ADMIN_TOKEN`. It moves git trees, not checked-out files, so no line-ending rule can change a byte.
- **It waits for the index.** Between a merge and the index commit the files are new and the index is old (the last 40 `Deck index` runs took up to 31 minutes). So every entry with a `path` and a `sha256` in either index, shared files, media, fonts and dictionary packs among them, must match the file's size and hash. On a mismatch the run does nothing. It fails when the new `main` has moved and nothing has been mirrored for 24 hours.
- **It refuses to overwrite.** The run fails when one of the four folders on `decks-live` differs from what the last mirror commit wrote. Before the first one, it compares with `MIRROR_SEED`, the commit of step 3; a later `MIRROR_SEED` wins, for a restart after going back.
- It fails when either index is missing or has an unknown format (`decks/index.json` `version` 1, `dictionaries/index.json` `format` 1), or when more than 1,500 files would be deleted: the largest language folder has 1,117, the Finnish pack 240. A run by hand can raise that limit.
- A date that has passed, with no `FROZEN.md` on `decks-live`, fails the run, so a late release does not stop old apps in silence.
- A failed run opens an issue in the code repo, unless one is open already (`issues: write`). That is what the owner and sessions watch.
- It never touches `.github/`.

**Keeps it going:** the schedule on `main`, a valid `ADMIN_TOKEN` whose owner can bypass `decks-live`'s rules, and the workflow left enabled.

**Stops it:** `MIRROR_UNTIL` passing, someone disabling the workflow, the token expiring or being revoked, a ruleset change, or GitHub switching schedules off in a repository with no activity (not verified; the code repo is busy).

From step 7, `decks-live` takes no deck change: its Deck CI fails a pull request that touches one of the four folders (`tools/check_decks_moved.py`, laid over by `main-tools`), with a message naming the new repository. NC languages are not added to the new repo until the mirror has stopped, so nothing needs filtering.

### Bots

Two settings, read by the tools, both defaulting to today's behaviour: `DECKS_REPOSITORY` (default: the workflow's own repository) and `DECKS_BRANCH` (default `decks-live`). Issues always go to `GITHUB_REPOSITORY`. When the two repositories differ, `LocalGit` in `tools/review_bot.py` clones the decks repo into its work folder, makes its worktrees from that clone, and lays the tools over each from the code checkout with the WP1 script; only `decks/` and `review-answers/` are ever committed. The cut-over sets the two values in the workflow files. Undoing it is not a lone revert while the mirror runs ([Going back](#going-back)).

When the two repositories differ, check runs are read with the App's token. `revoke_reviewers.py` gets a `--check` flag that reaches GitHub (finds the repository and the branch, lists the agreement pull requests, writes nothing), because with an empty denylist it exits before touching any repository.

### The app

`defaultBase` becomes `Uri.https('raw.githubusercontent.com', '/aaronified/fluenough-decks/main/')`. Nothing else in the app changes. CHANGELOG line, under `### Changed`: "**Courses have a new home.** Update the app to keep getting new and improved courses."

## Cut-over runbook

Steps 1 to 11 are in order. Each has a check and a way back. Ways back are taken in reverse order, from the latest step reached: each assumes the later steps are already undone. "Owner" steps are written out in [their own section](#what-only-the-owner-can-do).

**Before the day.** Release 0.19.0 is out, this plan is approved, and WP1, WP2, WP3a and WP3b are merged. They change nothing yet. Check: main's CI is green, and a manual mirror run says it has nothing to do. Roll back: revert.

| # | Step | Check | Roll back |
|---|---|---|---|
| 1 | Owner: create the empty repo, give Claude access, install the review bot and add its Checks permission, add `ADMIN_TOKEN` (A to D below). Push nothing: a test push could set the default branch or block step 3 | `gh api repos/aaronified/fluenough-decks --jq .visibility` says `public`; a session has the repo added with push access | Delete the new repo |
| 2 | Freeze. Start no deck session, merge nothing into `decks-live`. Owner: disable "Feedback mail to issues" and "Reviewer revocation" (E). Bug reports then wait in Gmail until step 9 | The [freeze checks](#freeze-checks) all pass; note `decks-live`'s commit id | Enable the two workflows |
| 3 | Push the history (commands in F). This is also the push test | New `main`'s commit id equals the noted one; `gh api repos/aaronified/fluenough-decks --jq .default_branch` says `main`; `gh api repos/aaronified/fluenough-decks/tags --jq length` is 0 | Delete and recreate the repo |
| 4 | WP4 and WP5 on the new `main` (before the rulesets): new workflows, front matter, stale app files deleted | Run "Deck CI" by hand: all jobs green. Run the three index workflows by hand: **none commits anything**, so the new set-up builds the same bytes. The `decks` and `dictionaries` tree ids equal those of step 3 | Revert the commit |
| 5 | Owner: add the three rulesets (G) | `gh api repos/aaronified/fluenough-decks/rulesets` lists three | Disable them |
| 6 | One small real deck pull request in the new repo | Both required checks report; after the merge "Deck index" commits (the token bypasses the rules); the raw `decks/index.json` shows the new hash | Revert the pull request |
| 7 | Close `decks-live` to deck work: push WP9a (the instructions) to main, then merge WP6 into `decks-live`: its four workflows lose their `push` triggers, and Deck CI refuses deck changes | WP6's own pull request is green; the merge starts no run on `decks-live` | Revert both |
| 8 | Start the mirror: set `MIRROR_SEED` to the step 3 commit and `MIRROR_UNTIL` to a date past the expected release plus three months, then run it by hand | The run says it mirrored; `decks-live`'s `decks` and `dictionaries` tree ids equal the new `main`'s | [Going back](#going-back) |
| 9 | Merge WP7 (bots and jobs); owner enables the two workflows | Mail run by hand: green, and the App token step succeeds. Revocation run by hand with `check`: it reaches the new repo. "README languages" run by hand changes nothing unexpected. The next real review mail opens its pull request in the new repo, and its checks go from pending to passed | [Going back](#going-back) |
| 10 | Merge WP8 (the app's address). The web app moves at once | "Web" smoke test and `App: live downloads` green; the web app's requests go to `fluenough-decks` | Revert WP8: the web app redeploys on the old address, which the mirror keeps current |
| 11 | Owner: run the Release workflow. Then set `MIRROR_UNTIL` to that day plus three months | The release's live downloads test passes; a phone on the new version downloads a course and a dictionary | **Point of no return.** Only another release could move installed apps again, with the mirror turned round |

Deck work restarts in the new repo after step 9. Then WP9b (documents) and WP10 (branches), and close #1677.

**When `MIRROR_UNTIL` passes** the mirror stops by itself. Then WP11: from a branch named `decks-freeze`, which the refusal in Deck CI lets through, open one pull request to `decks-live` with the gated deck and `FROZEN.md`, run `Deck index` there by hand, and check that the raw `decks/index.json` answers and lists the deck with its `min_app`. Leave the branch.

### Freeze checks

All on the code repository. On 2026-12-27 the first four held (the only two review bot pull requests ever opened are merged).

- No open pull request against `decks-live`: `gh api 'repos/aaronified/fluenough/pulls?state=open&base=decks-live' --jq length` is 0.
- No `Deck index`, `Dictionary index` or `Review queue` run queued or running: `gh api 'repos/aaronified/fluenough/actions/runs?branch=decks-live&per_page=30' --jq '[.workflow_runs[]|select(.status!="completed")]|length'` is 0.
- No open review or questions issue: `gh api 'repos/aaronified/fluenough/issues?state=open&labels=from-app,review' --jq length` and the same with `questions` are 0.
- No review bot pull request closed without merge, the agreement ones (`review-bot/apply/`) above all. The bot looks only in the new repo after the move, so it would open and merge again what the owner closed: `gh api --paginate 'repos/aaronified/fluenough/pulls?state=closed&base=decks-live' --jq '.[]|select((.head.ref|startswith("review-bot/")) and .merged_at==null)|.number'` prints nothing. If it prints one, `find_pr` must also look in the code repo before step 9.
- No applied or open agreement pull request on `decks-live`: after the move revocation reads them only from the new repository, so it would miss one. `gh api --paginate 'repos/aaronified/fluenough/pulls?state=all&base=decks-live' --jq '.[]|select((.head.ref|startswith("review-bot/apply/")) and (.state=="open" or .merged_at!=null))|.number'` prints nothing. If it prints any, `applied_prs` must also read the code repository (accepting base `decks-live` there) before step 9.
- Both disabled workflows show disabled, and no run of them is still going.

### Going back

**From step 8.** Emptying `MIRROR_UNTIL` alone is not enough: after step 7 nothing regenerates an index on `decks-live`, so a deck merged there would not be offered, and anyone downloading a changed course would be refused it. In this order:

1. Merge nothing more into the new repo; let its index runs finish. Run the mirror once more and compare the tree ids, so `decks-live` holds everything merged.
2. Empty `MIRROR_UNTIL`.
3. Revert WP6 and WP9a.
4. Run `Deck index`, `Dictionary index` and `Review queue` on `decks-live` by hand; each should commit nothing.

Only then does deck work restart on `decks-live`. To start the mirror again later, first carry into the new repo what was merged on `decks-live`, then set `MIRROR_SEED` to that commit.

**From step 9.** Disable both workflows. The default is to fix the fault and leave the bots on the new repo. Never point them back at `decks-live` while the mirror runs: what they merged there would not reach the new repo, the mirror would stop on it or overwrite it, and the mail, already labelled done, is never processed again. To go back altogether: go back from step 8 in full, then revert WP7, then enable.

Where tree ids are compared, `gh api repos/{owner}/{repo}/git/trees/{branch}` lists each folder's id.

## What only the owner can do

**A. Create the repository**

1. Open `https://github.com/new`.
2. Owner `aaronified`, name `fluenough-decks`, visibility **Public**.
3. Add no README, no `.gitignore`, no licence: anything here makes the history push fail.
4. Click **Create repository**.
5. In the new repo, **Settings > General > Features**: untick **Wikis**. Leave **Issues** on: revocation lists pull requests through the issues address (`revoke_reviewers.py`), and the issue template page that points to this tracker needs it.
6. **Settings > General > Pull Requests**: tick **Automatically delete head branches**.

**B. Give Claude access**

1. Open `https://claude.ai/connect-github` and follow it to the Claude GitHub App's installation (or GitHub **Settings > Applications > Installed GitHub Apps > Claude > Configure**).
2. Under **Repository access**, add `fluenough-decks`. Save.
3. Start the cut-over session with `fluenough-decks` added to it.

**C. Install the review bot**

1. GitHub **Settings > Developer settings > GitHub Apps > fluenough-review-bot > Edit > Install App**.
2. Click the gear beside `aaronified`, add `fluenough-decks` under **Repository access**, save.
3. Back in the App's **Permissions & events > Repository permissions**, set **Checks** to **Read-only**, save, and accept the new permission on the installation (GitHub asks by email and on the installations page).

**D. The token for the new repo**

1. Open `https://github.com/settings/personal-access-tokens/new`.
2. Name "fluenough-decks index", resource owner `aaronified`, note the expiry date you choose.
3. **Repository access > Only select repositories >** `fluenough-decks`.
4. **Permissions > Repository permissions > Contents: Read and write**. Generate and copy.
5. In `fluenough-decks`: **Settings > Secrets and variables > Actions > New repository secret**, name `ADMIN_TOKEN`, paste, **Add secret**.
6. At `https://github.com/settings/personal-access-tokens`, check when the code repo's `ADMIN_TOKEN` expires. The mirror needs it for three months after the release; if it expires sooner, regenerate it and update the secret in `fluenough`.

**E. Disable and enable a workflow** (steps 2 and 9)

In `fluenough`: **Actions**, pick the workflow in the left list, the **...** button at the top right, **Disable workflow** (later **Enable workflow**).

**F. If a session cannot push the history** (size, or workflow files refused), run on your computer:

```
git clone --single-branch --branch decks-live --no-tags https://github.com/aaronified/fluenough.git decks-seed
cd decks-seed
git push https://github.com/aaronified/fluenough-decks.git decks-live:main
```

**G. The rulesets** (step 5)

In `fluenough-decks`, **Settings > Rules > Rulesets > New ruleset > New branch ruleset**. Each is **Active** and targets **Include default branch**.

| Name | Bypass list | Rules |
|---|---|---|
| `main` | Repository admin, `fluenough-review-bot` (always) | Restrict deletions; Block force pushes; Require a pull request: 1 approval, dismiss stale approvals, require conversation resolution (and the extra approval for unattributed changes, if offered) |
| `main-checks` | Repository admin | Require status checks: `Validate decks`, `Released app reads the decks` |
| `main-no-delete` | none | Restrict deletions; Block force pushes |

Instead of typing them, each ruleset can be exported from `fluenough` (its **...** menu), imported into the new repo and retargeted. While in `fluenough`, look up which App is number 5870201 in the `decks-live` bypass list (compare with the review bot's App ID); if it is another App, install and allow it too.

**H.** Add to the new repo any collaborator who has access to the code repo today.

## Work packages

Size: S under 100 changed lines, M 100 to 300, L over 300 (estimates). Each pull request gets one review ([Which model does what](https://github.com/aaronified/fluenough/blob/main/CLAUDE.md)).

| WP | Repo | What | Files | Size | Coder | Needs |
|---|---|---|---|---|---|---|
| 1 | code | Composite action that puts code and decks together; the script that lays the tools over a decks checkout | `.github/actions/compose-decks/action.yml`, `tools/lay_tools.py` and its test (new) | S | Haiku | approval |
| 2 | code | The mirror, inert while `MIRROR_UNTIL` is empty; tests on temporary repositories: copies, deletes, waits on an index that does not match, refuses a changed `decks-live`, fails past the date without `FROZEN.md`. The guard that refuses deck changes on `decks-live`, with its test | `.github/workflows/decks-mirror.yml`, `tools/decks_mirror.py`, `tools/test_decks_mirror.py`, `tools/check_decks_moved.py`, `tools/test_check_decks_moved.py` (new) | M | Sonnet | approval |
| 3a | code | The bot takes `DECKS_REPOSITORY` and `DECKS_BRANCH`, clones the decks repo when it is another one, lays the tools with the WP1 script and then reads check runs with the App's token; defaults unchanged | `tools/review_bot.py`, `tools/test_review_bot.py` | M | Sonnet | WP1 |
| 3b | code | Mail, issue closing and revocation take the same two settings; issues stay here, pull requests are read and written there; any pull request number written into an issue also names its repository; revocation gets `--check` | `tools/mail_to_issues.py`, `close_review_issues.py`, `revoke_reviewers.py` and their tests | M | Sonnet | WP3a |
| 4 | decks | Workflows on the composite action, the index jobs with `ref: main`; branch filters `main`; third-party actions pinned by commit; delete the stale app copy and `main-tools` | `.github/workflows/{ci,deck-index,dictionary-index,review-queue}.yml`; deletions | M | Sonnet | WP1, step 3 |
| 5 | decks | Front matter: licences (below), README, templates (issue template points to this tracker), agent rules and deck skill (both name the WP1 script), `.gitignore` for the laid-over folders | `README.md`, `LICENSE`, `LICENCES.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.github/ISSUE_TEMPLATE/config.yml`, `CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`, `.gitignore` | M | Sonnet | step 3 |
| 6 | code (`decks-live`) | Remove the `push` triggers; the "Validate decks" job runs the WP2 guard on pull requests (`fetch-depth: 2`), except from `decks-freeze`; a README line saying where the decks went | `.github/workflows/{ci,deck-index,dictionary-index,review-queue}.yml`, `README.md` | S | Haiku | WP2, step 6 |
| 7 | code | Point bots and jobs at the new repo; App token with `owner` and `repositories`; drop `workflow_run`; a `check` input for revocation; the main decks guard names the new repo | `.github/workflows/{feedback-mail,reviewer-revocation,readme-languages,review-coverage,placement-audit-live}.yml`, `tools/check_main_decks_guard.py` | S | Sonnet | WP3b, step 8 |
| 8 | code | The app's address and its test; README sentence; CHANGELOG line | `lib/core/decks/deck_fetch.dart`, `test/deck_downloads_test.dart`, comments in `test/dictionary_packs_test.dart`, `test/support/dictionary_fixture.dart`, `pubspec.yaml`, `README.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `CHANGELOG.md` | S | Haiku | step 9 |
| 9a | code | The instructions that say where a deck pull request goes, pushed straight to main (documents only) | `CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`, `.github/PULL_REQUEST_TEMPLATE.md` | S | Sonnet | step 6 |
| 9b | code | Wiki, the new ADR, messages in the check tools | `wiki/` `Contributing`, `Deck-Format`, `Deck-Building-Guide`, `Deck-Tools`, `Releasing`, `Review-Bot-Setup`, `Plan-Decks-Branch`, the next free ADR; `tools/check_themes_in_sync.py`, `check_sample_contract.py`, `snapshot_sample_decks.py`, `lib/app/repository_decks.dart` | M | Sonnet | step 11 |
| 10 | decks | Carry over the wanted branches; list the rest for the owner | none (git) | S | Sonnet | step 6 |
| 11 | code (`decks-live`) | The freeze: the gated deck, its `min_app` entry, `FROZEN.md`; the notice tried on a v0.18.0 build first | `decks/<lang>/`, `decks/min_app.json`, `FROZEN.md` | S | Sonnet | `MIRROR_UNTIL` passed |

### Licences in the new repo (WP5)

- `LICENSE`: CC BY-SA 4.0, the deck licence of [ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa).
- `LICENCES.md`: what is not under it. Workflow files GPL-3.0; fonts under the OFL text beside each; dictionary packs as their `LICENSE.txt` says; pictures and recordings as each card credits. History from before the move keeps the licences it was made under.

## Risks

| Risk | What happens | What holds it |
|---|---|---|
| The address change merges too early | The web app and every code pull request (`App: live downloads`) depend on a repo that is not ready | It is step 10, after a trial merge and a running mirror |
| The mirror stops unnoticed (token expired, workflow disabled, date passed) | Old apps keep stale decks | Check the token's expiry at step D6; a failed run opens an issue. A disabled workflow raises nothing |
| The mirror copies an emptied or broken tree | Every old app gets it | The index, hash and deletion guards; a revert on the new repo mirrors back |
| Two places take deck changes during the move | Work is lost or overwritten | Freeze (step 2); the instructions and Deck CI move at step 7; the mirror refuses a changed `decks-live` |
| Old apps freeze without a word | Courses stop improving and the learner does not know why | The gated deck (WP11), release notes, README. Learners who do not open the Deck updates sheet still see nothing |
| The new repo is renamed or deleted later | Released apps lose their decks for good. Whether raw addresses follow a rename is not verified, so assume not | Treat the name as permanent |
| The bot cannot read check results across repositories | Bot pull requests stay "pending" and never merge | WP3a reads them with the App's token; owner step C3; checked at step 9 with the first mail |
| The history push is refused | Cut-over stalls at step 3 | Owner step F. The whole code repo is about 558 MB on GitHub, so this branch's history is smaller |
| A change to the tools or the composite action on main | Deck CI changes at once, as today | Try such changes with a manual Deck CI run |
| The composed workspace behaves differently from today's overlay | A deck check fails or passes wrongly | Step 4: all green and no index commit, before anything points at the new repo |
| Deck sessions now need both repositories (queue pages are in the wiki) | A session cannot update its queue | Start deck sessions with both added; write `aaronified/fluenough#N` in pull requests to point at an issue |
| The code repo does not get smaller | Clones still carry `decks-live` | Accepted: old apps need the branch |

## Decisions for the owner

None blocks the move: approve this plan, and change any default in [The move in one page](#the-move-in-one-page) if wanted. Approving it accepts that a learner on an older app learns of the freeze only from the quiet notice, the release notes or the README.

One has no sensible default, and belongs to the later NC step only: whether the Play build with paid cosmetics ([#1103](https://github.com/aaronified/fluenough/issues/1103)) may offer NC courses. NC forbids commercial use, and a paid app that offers NC content may count; this is a legal judgement.

## Later: NC courses

Not part of the move. Starts after the mirror stops.

**Why a separate repository helps.** The app (GPL-3.0) and the decks are already separate works: the app bundles no deck and downloads them, so NC data kept apart from the app is a weaker objection for F-Droid and forks. A repository licence can say "CC BY-SA 4.0, except the languages that declare CC BY-NC" without muddying the code repo's licence. The F-Droid policy pages could not be read from a session, so **nothing is claimed here about F-Droid anti-features**; someone must read them first.

**Rules.**

- A language is CC BY-SA or CC BY-NC as a whole: core, layers, path, audio and images. No mixed licences inside a language.
- Each NC language has `decks/<lang>/LICENCE` (SPDX identifier on the first line, then the attribution), and every deck file's `license` key matches it. The index carries it per language as an optional `license` key, which released apps ignore.
- Allowed: `CC-BY-NC-4.0` and `CC-BY-NC-SA-4.0`; never ND unless the owner says.
- The validator accepts NC only for a whole NC language. Today it refuses NC for card media everywhere. Shared files (themes, fonts, sections, creators) stay BY-SA.
- NC media carries `source`, `license` and `credit` as other media does.
- The app shows the licence per course (course page, Settings, Sources) and asks consent before downloading an NC course. NC courses are never bundled and never in the sample deck.
- A fork of the code repo gets no deck data; it points at the decks repo or its own.

The decision record to amend is then [ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa), which has superseded [ADR-0003](ADR-0003-Licence) (earlier notes say ADR-0003). It is amended only after the owner approves.

Packages, in order: validator rule and tests; index `license` key; app licence display and consent (tested with a fixture); `LICENCES.md`; the first NC language.

## What was checked, and what was not

Checked: the branch trees and sizes (`git ls-tree`); the workflows and tools on both branches (read, not run); the app address and index parser at every release tag (`gh api`); rulesets, open pull requests, branches, repository settings and the workflow list (`gh api`); the mail and revocation history; on `decks-live`, all 31,597 index entries with a `path` and a `sha256` match their files (hashed from git, 2026-12-27), so the mirror's index check passes on today's data; the run times of the index workflows; the gated-deck notice's code at v0.9.0, v0.9.4, v0.9.5, v0.10.0 and v0.18.0.

Not checked:

- Secrets, variables, deploy keys, Actions permissions, Pages settings, collaborators and App permissions: the session's proxy refuses those reads. Token expiry dates are unknown.
- Which App is 5870201.
- GitHub's own behaviour: when schedules are suspended, whether raw addresses follow a rename, push size limits, whether one repository's workflow token reads another's check results, how `create-github-app-token` scopes its token, and the exact names in the GitHub settings screens. `docs.github.com` is outside the session's allowed network.
- Nothing was run: no tests, validator, index tool or workflow. The composed workspace, the laid-over tools, the history push and the gated-deck notice on an old build are untested.
- The clone size of the new repo.

See also: [Plan-Decks-Branch](Plan-Decks-Branch) · [Plan-Deck-Owned-Data](Plan-Deck-Owned-Data) · [Licence](Licence) · [ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa) · [Deck-Licences-and-Quoted-Books](Deck-Licences-and-Quoted-Books) · [Owner-Decisions-History](Owner-Decisions-History) · [Plans Index](Plans-Index)
