# Plan: decks-live moves to a separate public repository

Source of truth: this wiki page.

Status: build-ready, waiting for the owner's approval. Next after release 0.19.0 (owner, 2026-12-27; on 2026-11-21 it was "soon" and unscheduled). Nothing here is built.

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
- The wiki, issues, releases and main's frozen `decks/` do not change.

Defaults, each the owner can change when approving:

| Choice | Default |
|---|---|
| Mirror period | Three months after the release that reads the new repository |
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
| A stale copy of the app: `lib/`, `test/`, `tools/`, `assets/`, `wiki/`, `fluenough-brand/`, the rest of `docs/`, `.claude/`, `pubspec.yaml` and other root files | about 1,470 | about 22 MB | Not carried forward: deleted in the new repo's first commit (they stay in history). `.claude/skills/build-deck` is replaced by main's current one |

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
| `tools/check_main_decks_guard.py`, `check_themes_in_sync.py`, `check_sample_contract.py`, `snapshot_sample_decks.py`, `lib/app/repository_decks.dart` | Name the branch in messages and comments only | Wording | 9 |

`roadmap.yml`, `wiki-sync.yml`, `readme-media.yml`, `asr-export.yml` and `tests-only.yml` read nothing from `decks-live`.

### Workflows on decks-live itself

| Workflow | What it writes | Change |
|---|---|---|
| `ci.yml` (Deck CI; required checks "Validate decks" and "Released app reads the decks") | nothing | Move (WP4) |
| `deck-index.yml`, `dictionary-index.yml`, `review-queue.yml` | Commit `decks/index.json`, `dictionaries/index.json`, `decks/review-queue.json` as `github-actions[bot]`, pushing with `ADMIN_TOKEN` | Move (WP4); stop their `push` triggers on `decks-live` (WP6) |

### Documents

`CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`, `README.md`, the PR template and many wiki pages name `decks-live` (189 files under `wiki/`, `docs/`, `.claude/`, `.github/` and the root, 94 of them deck work queue pages). Update the ones that give instructions (WP9): Contributing, Deck-Format, Deck-Building-Guide, Deck-Tools, Releasing, Review-Bot-Setup, Plan-Decks-Branch (a note), and an ADR that replaces the download address of [ADR-0037](ADR-0037-Decks-Download-From-Main). Queue pages and history stay as written.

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

- `fluenough-review-bot`: Contents and Pull requests read and write ([Review-Bot-Setup](Review-Bot-Setup)). Install it on `fluenough-decks`. Its token is made for one repository, so the workflows must ask for `owner: aaronified`, `repositories: fluenough-decks`. It reads check results with the workflow's own token; whether that token can read them in another public repository is untested (see Risks).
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
| `decks/es-hi-bn` | 2026-12-24 | 6 | 300 files not on `decks-live` (work in progress) |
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
2. Check out the calling repository into `_decks/`, with the input `token` (the default workflow token in CI, `ADMIN_TOKEN` in jobs that commit).
3. Remove `decks/`, `dictionaries/`, `review-answers/` and `docs/review-queue/` from the root, then copy the four from `_decks/`.

Each deck workflow then replaces its `checkout` and `main-tools` steps with `uses: aaronified/fluenough/.github/actions/compose-decks@main`; every other step stays. A job that commits copies the one generated file back into `_decks/` and commits there. Job names, and so the two required checks, do not change. A pull request's own `tools/` files are never copied, so a deck pull request cannot change the tools that judge it.

Rejected: a git submodule (every validator change needs a pin bump) and publishing the tools as a package (more to run).

### The mirror

A workflow in the code repo pulls, so it needs no new secret.

- `.github/workflows/decks-mirror.yml`: hourly and by hand. `MIRROR_UNTIL` in the file is a date; empty or past means "do nothing".
- It reads the new repo's `main` commit id. If the newest mirror commit on `decks-live` already names it, it stops without downloading anything.
- Otherwise `tools/decks_mirror.py` replaces `decks/`, `dictionaries/`, `review-answers/` and `docs/review-queue/` on `decks-live` with the new repo's, commits "Mirror aaronified/fluenough-decks@<id>" and pushes with `ADMIN_TOKEN`.
- It refuses, and the run fails, when either index is missing or has an unknown format (`decks/index.json` `version` 1, `dictionaries/index.json` `format` 1), or when more than 200 files would be deleted. A run by hand can raise that limit.
- It never touches `.github/`.

**Keeps it going:** the schedule on `main`, a valid `ADMIN_TOKEN` whose owner can bypass `decks-live`'s rules, and the workflow left enabled.

**Stops it:** `MIRROR_UNTIL` passing, someone disabling the workflow, the token expiring or being revoked, a ruleset change, or GitHub switching schedules off in a repository with no activity (not verified; the code repo is busy).

After the first mirror commit, nothing is merged into `decks-live`'s data folders: the mirror would overwrite it. NC languages are not added to the new repo until the mirror has stopped, so nothing needs filtering.

### Bots

Two settings, read by the tools, both defaulting to today's behaviour: `DECKS_REPOSITORY` (default: the workflow's own repository) and `DECKS_BRANCH` (default `decks-live`). Issues always go to `GITHUB_REPOSITORY`. When the two repositories differ, `LocalGit` in `tools/review_bot.py` clones the decks repo into its work folder, makes its worktrees from that clone, and copies `tools/`, `assets/` and the sample deck in from the code checkout; only `decks/` and `review-answers/` are ever committed. The cut-over sets the two values in the workflow files, so undoing it is a single revert.

### The app

`defaultBase` becomes `Uri.https('raw.githubusercontent.com', '/aaronified/fluenough-decks/main/')`. Nothing else in the app changes. CHANGELOG line, under `### Changed`: "**Courses have a new home.** Update the app to keep getting new and improved courses."

## Cut-over runbook

Steps 1 to 11 are in order. Each has a check and a way back. "Owner" steps are written out in the next section.

**Before the day.** Release 0.19.0 is out, this plan is approved, and WP1, WP2, WP3a and WP3b are merged. They change nothing yet. Check: main's CI is green, and a manual mirror run says it has nothing to do. Roll back: revert.

| # | Step | Check | Roll back |
|---|---|---|---|
| 1 | Owner: create the empty repo, give Claude access, install the review bot, add `ADMIN_TOKEN` (A to D below) | `gh api repos/aaronified/fluenough-decks --jq .visibility` says `public`; a session with the repo added can push | Delete the new repo |
| 2 | Freeze. Start no deck session, merge nothing into `decks-live`. Owner: disable "Feedback mail to issues" and "Reviewer revocation" (E) | `gh api 'repos/aaronified/fluenough/pulls?state=open&base=decks-live' --jq length` is 0; both workflows show disabled; note `decks-live`'s commit id | Enable the two workflows |
| 3 | Push the history (commands in F) | New `main`'s commit id equals the noted one; `gh api repos/aaronified/fluenough-decks/tags --jq length` is 0 | Delete and recreate the repo |
| 4 | WP4 and WP5 on the new `main` (before the rulesets): new workflows, front matter, stale app files deleted | Run "Deck CI" by hand: all jobs green. Run the three index workflows by hand: **none commits anything**, so the new set-up builds the same bytes. The `decks` and `dictionaries` tree ids equal those of step 3 | Revert the commit |
| 5 | Owner: add the three rulesets (G) | `gh api repos/aaronified/fluenough-decks/rulesets` lists three | Disable them |
| 6 | One small real deck pull request in the new repo | Both required checks report; after the merge "Deck index" commits (the token bypasses the rules); the raw `decks/index.json` shows the new hash | Revert the pull request |
| 7 | Merge WP6 into `decks-live`: its four workflows lose their `push` triggers | The merge starts no run on `decks-live` | Revert (an ordinary pull request) |
| 8 | Start the mirror: set `MIRROR_UNTIL` to a date past the expected release plus three months, then run it by hand | `decks-live`'s `decks` and `dictionaries` tree ids equal the new `main`'s | Empty `MIRROR_UNTIL`. Deck work can go back to `decks-live`, which holds everything merged in the new repo so far |
| 9 | Merge WP7 (bots and jobs); owner enables the two workflows | Run both by hand: green, and the App token step succeeds. "README languages" run by hand changes nothing unexpected. The next real review mail opens its pull request in the new repo | Revert WP7 |
| 10 | Merge WP8 (the app's address). The web app moves at once | "Web" smoke test and `App: live downloads` green; the web app's requests go to `fluenough-decks` | Revert WP8: the web app redeploys on the old address, which the mirror keeps current |
| 11 | Owner: run the Release workflow. Then set `MIRROR_UNTIL` to that day plus three months | The release's live downloads test passes; a phone on the new version downloads a course and a dictionary | **Point of no return.** Only another release could move installed apps again, with the mirror turned round |

Deck work restarts in the new repo after step 9. Then WP9 (documents) and WP10 (branches), and close #1677.

**When `MIRROR_UNTIL` passes** the mirror stops by itself. Add one last commit to `decks-live` (a README note that it is frozen), leave the branch, and check that its raw `decks/index.json` still answers.

Where tree ids are compared, `gh api repos/{owner}/{repo}/git/trees/{branch}` lists each folder's id.

## What only the owner can do

**A. Create the repository**

1. Open `https://github.com/new`.
2. Owner `aaronified`, name `fluenough-decks`, visibility **Public**.
3. Add no README, no `.gitignore`, no licence: anything here makes the history push fail.
4. Click **Create repository**.
5. In the new repo, **Settings > General > Features**: untick **Issues** and **Wikis**.
6. **Settings > General > Pull Requests**: tick **Automatically delete head branches**.

**B. Give Claude access**

1. Open `https://claude.ai/connect-github` and follow it to the Claude GitHub App's installation (or GitHub **Settings > Applications > Installed GitHub Apps > Claude > Configure**).
2. Under **Repository access**, add `fluenough-decks`. Save.
3. Start the cut-over session with `fluenough-decks` added to it.

**C. Install the review bot**

1. GitHub **Settings > Developer settings > GitHub Apps > fluenough-review-bot > Edit > Install App**.
2. Click the gear beside `aaronified`, add `fluenough-decks` under **Repository access**, save.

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
| 1 | code | Composite action that puts code and decks together | `.github/actions/compose-decks/action.yml` (new) | S | Haiku | approval |
| 2 | code | The mirror, inert while `MIRROR_UNTIL` is empty; tests on two temporary repositories: copies, deletes, refuses | `.github/workflows/decks-mirror.yml`, `tools/decks_mirror.py`, `tools/test_decks_mirror.py` (new) | M | Sonnet | approval |
| 3a | code | The bot takes `DECKS_REPOSITORY` and `DECKS_BRANCH`, and clones the decks repo when it is another one; defaults unchanged | `tools/review_bot.py`, `tools/test_review_bot.py` | M | Sonnet | approval |
| 3b | code | Mail, issue closing and revocation take the same two settings; issues stay here, pull requests are read and written there; any pull request number written into an issue also names its repository | `tools/mail_to_issues.py`, `close_review_issues.py`, `revoke_reviewers.py` and their tests | M | Sonnet | WP3a |
| 4 | decks | Workflows on the composite action; branch filters `main`; third-party actions pinned by commit; delete the stale app copy and `main-tools` | `.github/workflows/{ci,deck-index,dictionary-index,review-queue}.yml`; deletions | M | Sonnet | WP1, step 3 |
| 5 | decks | Front matter: licences (below), README, templates (issue template points to this tracker), agent rules, deck skill | `README.md`, `LICENSE`, `LICENCES.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.github/ISSUE_TEMPLATE/config.yml`, `CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`, `.gitignore` | M | Sonnet | step 3 |
| 6 | code (`decks-live`) | Remove the `push` triggers; a README line saying where the decks went | `.github/workflows/{ci,deck-index,dictionary-index,review-queue}.yml`, `README.md` | S | Haiku | step 6 |
| 7 | code | Point bots and jobs at the new repo; App token with `owner` and `repositories`; drop `workflow_run` | `.github/workflows/{feedback-mail,reviewer-revocation,readme-languages,review-coverage,placement-audit-live}.yml` | S | Sonnet | WP3b, step 8 |
| 8 | code | The app's address and its test; README sentence; CHANGELOG line | `lib/core/decks/deck_fetch.dart`, `test/deck_downloads_test.dart`, comments in `test/dictionary_packs_test.dart`, `test/support/dictionary_fixture.dart`, `pubspec.yaml`, `README.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `CHANGELOG.md` | S | Haiku | step 9 |
| 9 | code | Rules, skill, wiki, the new ADR, messages in the check tools | `CLAUDE.md`, `AGENTS.md`, `.claude/skills/build-deck/SKILL.md`; `wiki/` `Contributing`, `Deck-Format`, `Deck-Building-Guide`, `Deck-Tools`, `Releasing`, `Review-Bot-Setup`, `Plan-Decks-Branch`, the next free ADR; `tools/check_main_decks_guard.py`, `check_themes_in_sync.py`, `check_sample_contract.py`, `snapshot_sample_decks.py`, `lib/app/repository_decks.dart` | M | Sonnet | step 11 |
| 10 | decks | Carry over the wanted branches; list the rest for the owner | none (git) | S | Sonnet | step 6 |

### Licences in the new repo (WP5)

- `LICENSE`: CC BY-SA 4.0, the deck licence of [ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa).
- `LICENCES.md`: what is not under it. Workflow files GPL-3.0; fonts under the OFL text beside each; dictionary packs as their `LICENSE.txt` says; pictures and recordings as each card credits. History from before the move keeps the licences it was made under.

## Risks

| Risk | What happens | What holds it |
|---|---|---|
| The address change merges too early | The web app and every code pull request (`App: live downloads`) depend on a repo that is not ready | It is step 10, after a trial merge and a running mirror |
| The mirror stops unnoticed (token expired, workflow disabled) | Old apps keep stale decks | Check the token's expiry at step D6; the run fails loudly when a push is refused |
| The mirror copies an emptied or broken tree | Every old app gets it | The index and deletion guards; a revert on the new repo mirrors back |
| Two places take deck changes during the move | Work is lost or overwritten | Freeze (step 2); after step 8 only the new repo is written to |
| The new repo is renamed or deleted later | Released apps lose their decks for good. Whether raw addresses follow a rename is not verified, so assume not | Treat the name as permanent |
| The bot cannot read check results across repositories | Bot pull requests stay "pending" and never merge | Seen at step 9 with the first mail; fix by giving the App "Checks: read" |
| The history push is refused | Cut-over stalls at step 3 | Owner step F. The whole code repo is about 558 MB on GitHub, so this branch's history is smaller |
| A change to the tools or the composite action on main | Deck CI changes at once, as today | Try such changes with a manual Deck CI run |
| The composed workspace behaves differently from today's overlay | A deck check fails or passes wrongly | Step 4: all green and no index commit, before anything points at the new repo |
| Deck sessions now need both repositories (queue pages are in the wiki) | A session cannot update its queue | Start deck sessions with both added; write `aaronified/fluenough#N` in pull requests to point at an issue |
| The code repo does not get smaller | Clones still carry `decks-live` | Accepted: old apps need the branch |

## Decisions for the owner

None blocks the move: approve this plan, and change any default in [The move in one page](#the-move-in-one-page) if wanted.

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

Checked: the branch trees and sizes (`git ls-tree`); the workflows and tools on both branches (read, not run); the app address and index parser at every release tag (`gh api`); rulesets, open pull requests, branches, repository settings and the workflow list (`gh api`); the mail and revocation history.

Not checked:

- Secrets, variables, deploy keys, Actions permissions, Pages settings, collaborators and App permissions: the session's proxy refuses those reads. Token expiry dates are unknown.
- Which App is 5870201.
- GitHub's own behaviour: when schedules are suspended, whether raw addresses follow a rename, push size limits, whether one repository's workflow token reads another's check results, how `create-github-app-token` scopes its token, and the exact names in the GitHub settings screens. `docs.github.com` is outside the session's allowed network.
- Nothing was run: no tests, validator, index tool or workflow. The composed workspace and the history push are untested.
- The clone size of the new repo.

See also: [Plan-Decks-Branch](Plan-Decks-Branch) · [Plan-Deck-Owned-Data](Plan-Deck-Owned-Data) · [Licence](Licence) · [ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa) · [Deck-Licences-and-Quoted-Books](Deck-Licences-and-Quoted-Books) · [Owner-Decisions-History](Owner-Decisions-History) · [Plans Index](Plans-Index)
