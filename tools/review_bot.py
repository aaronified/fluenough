#!/usr/bin/env python3
"""The review bot: reviews become proposals, and agreement merges them
(ADR-0038, docs/plans/deck-browser.md, #441).

Run by `tools/mail_to_issues.py`, in the mail workflow, once the
GitHub App that merges is set up. Three kinds of pull request, each on a
branch of its own under `review-bot/`, each started afresh from the decks'
branch (`main` of aaronified/fluenough-decks, which the workflows name; main's
`decks/` in the code repository is frozen):

- **A review's proposals** (`review-bot/review/<mail>`): each suggestion
  of one review mail becomes a proposal on its card, each acceptance
  is recorded on the proposal it accepts, and each card the reviewer
  marked "Looks right" gets their rater code in its `checked_by` (#449);
  a deck file whose every facet of every card then has the review quorum
  is tagged `reviewed` in place of `unreviewed` (ADR-0058, W9). A review
  mail may also answer a card facet by facet (`facets`, with `receipts` of
  the text seen): see `_facet_card`. Merged as soon as the required checks
  pass.
- **An agreement** (`review-bot/apply/<proposal>-<date>`): once
  enough rater codes other than the proposer's (REVIEW_QUORUM less the
  proposer's own) have accepted a proposal, its text is written into the field, and it and the
  other proposals on that field are removed. Merged the same way.
- **Outdated proposals** (`review-bot/outdated/<language>-<ids>`):
  proposals whose field has changed since are removed.

The answers to the daily questions (#519) come in the review mail too, and
make two more kinds: the answers' tally (`review-bot/questions/<mail>`, merged
as soon as the checks pass) and, for each data point a reviewer answered "no"
to, a flag PR (`review-bot/flag/...`) that stays open until the second answer:
the same answer merges it, a "yes" closes it for good
(`tools/question_answers.py`).

The branch name comes from the mail, or from the proposals and their
dates, so a rerun finds its own PR instead of opening another; a PR the
owner closed is never opened again. A proposal made again later, after its
field was changed back, has a new date and so a new branch. A PR whose
checks fail stays open for the owner. A PR whose branch does not hold all
of the decks' branch is built again from it and pushed over before it
merges, and an agreement or outdated PR that a run no longer asks for,
because the owner changed the decks' branch under it, is closed.

On one field, one agreement at a time: while one proposal's agreement PR
is open, no other proposal on that field is applied. When several reach
the agreement needed before any PR is open, the one proposed first goes:
proposals are written in the order they are made, so the first in the
file.

Every edit to a deck is made by `tools/proposals.py`, one line at a time;
the index is written by `tools/deck_index.py` and the language validated
by `tools/validate_decks.py` before anything is pushed.

What it logs and writes in PRs: rater codes, card ids, proposal ids,
counts and PR numbers. Never a mail address, and never a suggestion's
text, which reaches only the decks. The one exception is an agreement that
changes a card's word: the reading and IPA the bot works out for it are
listed with their source, for the owner to check (#468).

A word change sent with base, alternative, note, reading or IPA changes
on the same card makes those proposals tied to it (`with:`, #476): they
are never applied on their own, and the word's agreement PR applies them
with it, so the card is never half-changed. A tied proposal whose word
proposal is gone is closed as outdated. When one tied to an agreed word no
longer applies, no PR is opened: the word waits with it, logged, for the
owner.

A base proposal (#476) adds, changes or removes one of a card's `bases`,
written by tools/proposals.py line by line in the core and its layer; a
base form that is another card's word becomes a `ref` to it.

An agreed word change brings the reading and IPA with it (owner, #468):
an agreed proposal on the card's reading or IPA is applied in the same PR;
a field none changes is worked out, the reading by tools/transcribe.py
(not for a Latin-script language), the IPA from en.wiktionary.org or, if
it has none or cannot be reached, by tools/transcribe.py.

The decks may be in a repository of their own
(wiki/Plan-Decks-Repo-Split.md, "Bots"). Then the bot clones it, lays the
code checkout's tools over its worktrees with `tools/lay_tools.py`, opens
and merges its PRs there, and reads their checks with the App's token. An
issue number of this repository in a PR's text is then written with the
repository's name (`owner/name#468`): bare, it would name an issue of the
decks' repository.

Environment, through `mail_to_issues.py`:
    DECKS_REPOSITORY  `owner/name` of the repository the decks are in; unset,
        the workflow's own (GITHUB_REPOSITORY).
    DECKS_BRANCH  the branch of it they are on; unset, `decks-live`.
    FLUENOUGH_BOT_TOKEN  the App's installation token, made by the
        workflow from FLUENOUGH_BOT_APP_ID and FLUENOUGH_BOT_PRIVATE_KEY.
        Without it the bot does nothing and says so.
    REVIEW_AGREEMENTS_NEEDED  superseded (ADR-0058): ignored, and the
        number comes from the one constant REVIEW_QUORUM in
        tools/review_quorum.py, less the proposer's own review (the app's
        `Reviewing.agreementsNeeded`). Kept as a name so a workflow that
        still passes it does no harm.
    GITHUB_TOKEN  the workflow's own token, to read check runs.
"""

from __future__ import annotations

import base64
import datetime
import hashlib
import html as htmllib
import http.client
import json
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Protocol

sys.path.insert(0, str(Path(__file__).resolve().parent))

import lay_tools  # noqa: E402
import proposals as pr  # noqa: E402
import review_facets as rf  # noqa: E402
import review_quorum as rq  # noqa: E402
import question_answers as qa  # noqa: E402
import transcribe as tr  # noqa: E402
from rater_codes import rater_code  # noqa: E402
from review_quorum import REVIEW_QUORUM  # noqa: E402
from validate_synonyms import meaning_key  # noqa: E402

PREFIX = "review-bot/"
LABEL = "review-bot"
KIND_LABELS = {
    "review": "proposals",
    "apply": "agreement",
    "outdated": "proposal outdated",
    "questions": "daily questions",
    "flag": "flagged answer",
}
FAILED_LABEL = "review-bot: checks failed"
THRESHOLD = "REVIEW_AGREEMENTS_NEEDED"
# Whether the bot writes reviewers' facet answers into the cards' `facet_checks` is
# `pr.WRITE_FACET_CHECKS` (tools/proposals.py), off until an app that reads the key
# is released. While off the bot still reads facet answers: a stale one is dropped,
# a fix becomes a proposal (or the acceptance of one), and a reviewer who said
# right to every facet of a card signs it off in `checked_by`; the rest is only
# counted, and lost.
# The branch the bot reads, branches from, opens its PRs against and compares
# with when the DECKS_BRANCH setting names no other: `decks-live`, where the
# decks were from 2026-11-06 until they moved. The workflows set the decks
# repository's `main`. Main's own `decks/` is frozen.
DECKS_BRANCH = "decks-live"
# The checks the ruleset of the decks' branch requires: job names of its Deck CI
# (the same names exist in main's ci.yml). Other check runs on a commit do not
# gate a merge.
REQUIRED_CHECKS = ("Validate decks", "Released app reads the decks")
# How long a PR's head may go without any required check before the log
# says so.
CHECKS_LATE = datetime.timedelta(hours=1)
FOOTER = ("<sub>Opened by the review bot (ADR-0038). The owner overrides it "
          "with any later commit: a revert, an edit, or a deleted proposal."
          "</sub>")


# The record an agreement PR carries of who agreed (ADR-0058, W8): a hidden
# comment at the end of its body, as JSON, so that revoking a reviewer's key
# can tell which applied changes only met the quorum because of them. Rater
# codes, ids and a field name only: no text, no address. The visible lines of
# the same body ("Proposed by", "Accepted by") say the same for the main
# proposal, and are what `parse_applied` falls back to for a PR made before
# the record existed.
APPLIED_MARK = "<!-- fluenough-applied "
_APPLIED = re.compile(re.escape(APPLIED_MARK) + r"(\{.*?\}) -->", re.S)


def applied_trailer(p: "pr.Proposal", groups: list[dict]) -> str:
    """The hidden record of an agreement PR for [p]; [groups] are the other
    agreed proposals applied with it (`id`, `field`, `by`, `accepted`)."""
    record = {"id": p.id, "card": p.card, "field": p.field, "by": p.by,
              "accepted": list(p.accepted), "with": groups}
    return APPLIED_MARK + json.dumps(record, ensure_ascii=False, sort_keys=True) + " -->"


def parse_applied(body: str) -> dict | None:
    """What an agreement PR's [body] says of who agreed: `{id, card, field,
    by, accepted, with: [{id, field, by, accepted}], exact}`. `exact` is
    False for a PR without the hidden record, read from its visible lines:
    then an agreed reading or IPA applied with the word names only its
    proposer (`accepted` is None). None when the body is not an agreement's."""
    found = _APPLIED.search(body or "")
    if found:
        try:
            record = json.loads(found.group(1))
        except ValueError:
            record = None
        if isinstance(record, dict) and all(
                isinstance(record.get(k), str) for k in ("id", "card", "field", "by")) \
                and isinstance(record.get("accepted"), list):
            groups = [g for g in record.get("with", []) if isinstance(g, dict)
                      and isinstance(g.get("by"), str)]
            return {"id": record["id"], "card": record["card"],
                    "field": record["field"], "by": record["by"],
                    "accepted": [a for a in record["accepted"] if isinstance(a, str)],
                    "with": [{"id": str(g.get("id", "")), "field": str(g.get("field", "")),
                              "by": g["by"],
                              "accepted": [a for a in g.get("accepted", [])
                                           if isinstance(a, str)]} for g in groups],
                    "exact": True}
    head = re.match(r"Proposal `([^`]+)` on `([^`]+)` reached", body or "")
    by = re.search(r"^- Proposed by (\S+)\s*$", body or "", re.M)
    field_ = re.search(r"^- Field: (\S+)\s*$", body or "", re.M)
    accepted = re.search(r"^- Accepted by (.+?)\s*$", body or "", re.M)
    if not (head and by and field_):
        return None
    return {"id": head.group(1), "card": head.group(2), "field": field_.group(1),
            "by": by.group(1),
            "accepted": [a.strip() for a in accepted.group(1).split(",")
                         if a.strip()] if accepted else [],
            "with": [{"id": m.group(1), "field": m.group(2), "by": m.group(3),
                      "accepted": None}
                     for m in re.finditer(
                         r"^- Applied with it, agreed: `([^`]+)` on (\S+), by (\S+)\s*$",
                         body, re.M)],
            "exact": False}


def agreements_needed(env: dict[str, str]) -> int:
    """How many other reviewers must accept a proposal: the review quorum
    less the proposer's own review (ADR-0058), 1 with a quorum of 2. The
    variable of ADR-0038 is ignored; when it is set to something else, one
    line on stderr says so, so a stale setting is not mistaken for a live
    one."""
    needed = max(REVIEW_QUORUM - 1, 1)
    raw = (env.get(THRESHOLD) or "").strip()
    if raw and raw != str(needed):
        print(f"{THRESHOLD}={raw!r} is ignored: the quorum is a constant "
              f"now (ADR-0058); using {needed}.", file=sys.stderr)
    return needed


# --- What review files say -----------------------------------------------------

@dataclass
class Review:
    """What a mail's review files ask of the bot, by one rater code."""
    suggestions: list[pr.Suggestion] = field(default_factory=list)
    # (language, proposal id, text accepted)
    accepts: list[tuple[str, str, str]] = field(default_factory=list)
    # (language, proposal id, card)
    rejects: list[tuple[str, str, str]] = field(default_factory=list)
    # The cards signed off, marked "Looks right": (language, deck, card).
    checks: list[tuple[str, str, str]] = field(default_factory=list)
    # The cards a reviewer answered facet by facet (ADR-0058, W9).
    facet_cards: list["FacetCard"] = field(default_factory=list)
    edits: int = 0
    # Suggestions on a part the bot does not write: an example, a picture.
    left: int = 0
    # Review files dropped for a language that is not a language code.
    dropped: int = 0


@dataclass
class FacetCard:
    """One card's facet answers in a review file (ADR-0058, W9): the answers
    by facet, the hash of the text seen for each (the receipts), the day the
    review was made, and whether the card was also marked "Looks right"
    (right on every facet the answers do not name)."""
    lang: str
    deck: str
    card: str
    answers: dict[str, rf.Answer]
    receipts: dict[str, str]
    date: str
    right_all: bool = False


def _date(made: object) -> str:
    text = made[:10] if isinstance(made, str) else ""
    try:
        datetime.date.fromisoformat(text)
    except ValueError:
        return datetime.date.today().isoformat()
    return text


def card_suggestions(c: dict) -> list[dict]:
    """A card's suggestions in a review file: one under "suggestion", or
    since #468, several, one a part, under "suggestions". A card's
    `items_right` (#508), the items of a list field checked "Looks right",
    is read by nothing yet. A card's gender, register, `hears` and warning
    are suggestions like a reading's (owner, 2026-10-30, #508)."""
    many = c.get("suggestions") if isinstance(c.get("suggestions"), list) else []
    return [s for s in [c.get("suggestion"), *many] if isinstance(s, dict)]


# The parts a change to the card's word brings with it (#476): sent in one
# review with the word, they are proposed tied to it, and applied with it
# once it is agreed. The meaning is never one: it does not change with the
# word (docs/plans/reviewing-scope.md, rule 2).
TIED_PARTS = ("reading", "ipa", "notes", "base", "alt")

# The parts of a card that add one item to a list on its native side
# (ADR-0050), and the proposal field each becomes.
ADD_PARTS = {"alt_native": "alt_native_add", "not_synonyms": "not_synonyms_add"}


def _base_json(base: object, word: str) -> str | None:
    """A base of a review file's suggestion, `was` or `base`, as the JSON a
    proposal on it starts from: "" for none, None when it is not a base.
    `"link": false` is kept, for tools/proposals.py to read."""
    if base is None:
        return ""
    if not isinstance(base, dict):
        return None
    out = {k: base[k] for k in pr.BASE_ORDER if isinstance(base.get(k), str)}
    out["word"] = word
    if base.get("link") is False:
        out["link"] = False
    return json.dumps(out, ensure_ascii=False)


def suggestion_facts(s: dict) -> tuple[str, str, str] | None:
    """A review file's suggestion as the field a proposal changes, and its
    `now` and `text`; None for a part the bot does not write.

    A base (#476) carries `action` ("add", "edit" or "remove"), its `word`
    in the target, and the base as it was (`was`) and as suggested
    (`base`). One from before #476 has no `action`: its `now` and `text`
    are the meaning of the base for `word`, and tools/proposals.py fills in
    the rest from the deck. Also heard (`alt`) has the card's alternatives
    as they were and as suggested, one a line. A part `alt_native` or
    `not_synonyms` with `action` "add" and the item in `text` is one more
    accepted answer or one more refused synonym (ADR-0050): `now` is
    ignored, and a `not_synonyms` item is put in comparison form."""
    part, now, text = s.get("part"), s.get("now"), s.get("text")
    if not isinstance(now, str) or not isinstance(text, str):
        return None
    # A flag (#508) says a part is missing or wrong and offers no text: there
    # is nothing to propose, so it is left for the owner, as the items of the
    # list fields and the other parts the bot does not write are. A gender,
    # register, `hears` or warning (pr.FIXED_FIELDS) is proposed like a
    # reading, and tools/proposals.py refuses a value the field may not have.
    if s.get("flag") is True:
        return None
    if part == "base":
        word = s.get("word")
        if not isinstance(word, str) or not word.strip():
            return None
        action = s.get("action")
        if action is None:
            return (pr.BASES, json.dumps({"word": word, "meaning": now}, ensure_ascii=False),
                    json.dumps({"word": word, "meaning": text.strip()}, ensure_ascii=False))
        if action not in ("add", "edit", "remove"):
            return None
        was = _base_json(s.get("was") if action != "add" else None, word)
        to = _base_json(s.get("base") if action != "remove" else None, word)
        if was is None or to is None or (action != "add" and not was) \
                or (action != "remove" and not to):
            return None
        return pr.BASES, was, to
    if part in ADD_PARTS:
        # One more accepted English answer, or one more synonym to refuse
        # (ADR-0050, #924): the item named by `action: "add"`, never a
        # change or a removal, and no `now`: nothing is replaced.
        if s.get("action") != "add" or not text.strip():
            return None
        item = text.strip()
        if part == "not_synonyms":
            # The list holds comparison forms, so the reviewer's word is
            # put in that form here and the proposal is of the form.
            item = meaning_key(item)
            if not item:
                return None
        return ADD_PARTS[part], "", item
    if part == "alt":
        def lines(t: str) -> list[str]:
            return [l.strip() for l in t.split("\n") if l.strip()]
        return pr.ALT, pr.alt_text(lines(now)), pr.alt_text(lines(text))
    name = pr.FIELD_OF_PART.get(part)
    return None if name is None else (name, now, text.strip())


def read_review(files: list[dict], code: str) -> Review:
    """What [files], the review files of one mail, all by [code], ask: the
    suggestions as proposals to make, and the answers to proposals."""
    out = Review()
    for f in files:
        lang, deck = f.get("language"), f.get("deck")
        if not isinstance(lang, str) or not isinstance(deck, str) \
                or rater_code(f.get("rater_code")) != code:
            continue
        # The language names a folder of decks/: anything but a language
        # code ("", ".", "../x") could reach another language's decks.
        if not pr.vd.LANG_RE.fullmatch(lang):
            out.dropped += 1
            continue
        date = _date(f.get("made"))
        cards = f.get("cards") if isinstance(f.get("cards"), list) else []
        for c in cards:
            if not isinstance(c, dict) or not isinstance(c.get("card"), str):
                continue
            card = c["card"]
            looks_right = c.get("looks_right") is True and "suggestion" not in c \
                and not c.get("suggestions")
            # Facet answers (ADR-0058, W9) are additive: a card without them,
            # or whose are all unreadable, is read exactly as before.
            answers = rf.read_answers(code, c.get("facets"))
            if answers:
                out.facet_cards.append(FacetCard(
                    lang, deck, card, answers,
                    rf.read_receipts(c.get("receipts"), card), date, looks_right))
            elif looks_right:
                out.checks.append((lang, deck, card))
            found = [(s, suggestion_facts(s)) for s in card_suggestions(c)]
            # A change to the word goes first, and what it brings is tied to
            # it (#476).
            word = next((pr.Proposal(card, f[0], f[1], f[2], code, date)
                         for _, f in found if f is not None and f[0] == "target"), None)
            found.sort(key=lambda sf: sf[1] is None or sf[1][0] != "target")
            for s, facts in found:
                why = s.get("why", "")
                if facts is None:
                    out.left += 1
                    continue
                tied = word.id if word is not None and s.get("part") in TIED_PARTS else ""
                out.suggestions.append(pr.Suggestion(lang, deck, pr.Proposal(
                    card, *facts, code, date,
                    why.strip() if isinstance(why, str) else "", tied=tied)))
            answers = c.get("proposals") if isinstance(c.get("proposals"), list) else []
            for a in answers:
                if not isinstance(a, dict) or not isinstance(a.get("id"), str):
                    continue
                if a.get("answer") == "accept" and isinstance(a.get("text"), str):
                    out.accepts.append((lang, a["id"], a["text"]))
                elif a.get("answer") == "reject":
                    out.rejects.append((lang, a["id"], card))
                elif a.get("answer") == "edit":
                    out.edits += 1
    return out


# --- Where the decks are ---------------------------------------------------------

@dataclass(frozen=True)
class Decks:
    """The repository and branch the decks are in. [elsewhere] when that is
    not the workflow's own repository. Issues do not move with the decks:
    [issues_in] then names the repository they are in, for the PR texts
    written in the decks repository."""
    repository: str
    branch: str = DECKS_BRANCH
    elsewhere: bool = False
    issues_in: str = ""

    @property
    def url(self) -> str | None:
        """What [LocalGit] clones; None when the workflow's checkout has the
        decks."""
        return f"https://github.com/{self.repository}.git" if self.elsewhere else None

    def reader(self, app: str, workflow: str) -> str:
        """The token that reads the decks repository: the workflow's own, or
        elsewhere the App's, since the workflow's may not be let read another
        repository."""
        return app if self.elsewhere else workflow


def decks_of(env: dict[str, str]) -> Decks:
    """The DECKS_REPOSITORY and DECKS_BRANCH of [env]. Each, unset or empty,
    is the default: the workflow's own repository, and `decks-live`."""
    own = env.get("GITHUB_REPOSITORY", "")
    named = env.get("DECKS_REPOSITORY") or own
    # GitHub's names are the same in any case, but its answers are matched
    # with its own spelling, so for its own repository that one is kept.
    elsewhere = named.casefold() != own.casefold()
    return Decks(named if elsewhere else own,
                 env.get("DECKS_BRANCH") or DECKS_BRANCH, elsewhere,
                 own if elsewhere else "")


# --- Git and GitHub --------------------------------------------------------------

class Git(Protocol):
    def fresh(self, branch: str) -> Path: ...
    def push(self, root: Path, branch: str, message: str) -> bool: ...
    def reindex(self, root: Path) -> None: ...
    def valid(self, root: Path, langs: list[str]) -> bool: ...


class GitHub(Protocol):
    def find_pr(self, branch: str) -> dict | None: ...
    def open_prs(self, prefix: str) -> list[dict]: ...
    def open_pr(self, branch: str, title: str, body: str, labels: list[str]) -> dict: ...
    def checks(self, sha: str) -> str: ...
    def behind(self, sha: str) -> bool | None: ...
    def merge(self, pr: dict, sha: str) -> str: ...
    def label(self, number: int, labels: list[str]) -> None: ...
    def close(self, number: int, comment: str) -> None: ...
    def refresh(self, number: int) -> dict: ...


class LocalGit:
    """Branches in worktrees under [work], each from `origin/<branch>` with
    the code's tools and assets laid over it (as Deck CI does), pushed with
    the App's token. Only `decks/` and `review-answers/` are ever committed.

    [repo] is the workflow's checkout of the code. With no [url] it has the
    decks too: the worktrees are its own, with `origin/main`'s tools. With a
    [url] the decks are in another repository: it is cloned into [work] when
    first needed, the worktrees are made from that clone, and
    tools/lay_tools.py lays the checkout's tools over each, in place of any
    that repository holds."""

    NAME = "fluenough-review-bot"
    EMAIL = "fluenough-review-bot@users.noreply.github.com"

    def __init__(self, repo: Path, token: str, work: Path,
                 branch: str = DECKS_BRANCH, url: str | None = None) -> None:
        self.repo, self.work = repo, work
        self.branch, self.url = branch, url
        self._clone: Path | None = None
        basic = base64.b64encode(f"x-access-token:{token}".encode()).decode()
        self._auth = ["-c", f"http.https://github.com/.extraheader="
                            f"AUTHORIZATION: basic {basic}"]

    def home(self) -> Path:
        """The repository the worktrees are made from."""
        if self.url is None:
            return self.repo
        if self._clone is None:
            path = self.work / "decks-repo"
            shutil.rmtree(path, ignore_errors=True)
            self.work.mkdir(parents=True, exist_ok=True)
            self._git("clone", "--quiet", "--no-checkout", self.url, str(path),
                      cwd=self.work, auth=True)
            self._clone = path
        return self._clone

    def _git(self, *args: str, cwd: Path | None = None, auth: bool = False,
             check: bool = True) -> subprocess.CompletedProcess:
        """Runs git. A failure is raised without the command or its output:
        the command holds the token, and the job's log is public."""
        result = subprocess.run(
            ["git", *(self._auth if auth else []), *args],
            cwd=cwd or self.home(), capture_output=True, text=True, check=False)
        if check and result.returncode != 0:
            raise RuntimeError(f"git {args[0]} failed ({result.returncode})")
        return result

    def fresh(self, branch: str) -> Path:
        # In the code's own repository, main too: its tools are laid over.
        main = [] if self.url else ["main"]
        self._git("fetch", "--quiet", "origin", self.branch, *main, auth=True)
        path = self.work / hashlib.sha256(branch.encode()).hexdigest()[:12]
        if path.exists():
            self._git("worktree", "remove", "--force", str(path), check=False)
            shutil.rmtree(path, ignore_errors=True)
        self._git("worktree", "prune")
        self._git("worktree", "add", "--quiet", "--force", "-B", branch,
                  str(path), f"origin/{self.branch}")
        if self.url:
            # The job's secrets are in the environment of the tools run here,
            # so no file of the decks repository may be among them: laying
            # keeps what the code checkout does not have. Never committed.
            for name in lay_tools.FOLDERS:
                held = path / name
                if held.is_symlink() or held.is_file():
                    held.unlink()
                elif held.is_dir():
                    shutil.rmtree(held)
            lay_tools.lay(self.repo, path)
            return path
        # The validator and index tool are main's, the app's contract; the
        # branch holds decks only. In the working tree, never staged: a
        # commit holds only the decks (see push).
        self._git("checkout", "origin/main", "--", "tools", "assets", cwd=path)
        if self._git("cat-file", "-e", "origin/main:test/fixtures/sample-decks",
                     check=False).returncode == 0:
            self._git("checkout", "origin/main", "--", "test/fixtures/sample-decks",
                      cwd=path)
        self._git("reset", "--quiet", cwd=path)
        return path

    def push(self, root: Path, branch: str, message: str) -> bool:
        # The daily questions' answers are kept beside the decks (#519).
        kept = ["decks", *(["review-answers"] if (root / "review-answers").is_dir() else [])]
        self._git("add", "--all", *kept, cwd=root)
        if self._git("diff", "--cached", "--quiet", cwd=root, check=False).returncode == 0:
            return False
        self._git("-c", f"user.name={self.NAME}", "-c", f"user.email={self.EMAIL}",
                  "commit", "--quiet", "-m", message, cwd=root)
        self._git("push", "--quiet", "--force", "origin",
                  f"HEAD:refs/heads/{branch}", cwd=root, auth=True)
        return True

    def reindex(self, root: Path) -> None:
        subprocess.run([sys.executable, "tools/deck_index.py"], cwd=root,
                       capture_output=True, text=True, check=True)

    def valid(self, root: Path, langs: list[str]) -> bool:
        result = subprocess.run(
            # The themes file too: a language's decks are checked against it.
            [sys.executable, "tools/validate_decks.py", "decks/themes.yaml",
             *(f"decks/{lang}/" for lang in langs)],
            cwd=root, capture_output=True, text=True, check=False)
        return result.returncode == 0


class RestGitHub:
    """The REST API of the decks' repository ([repo]): PRs onto [branch] and
    merges with the App's token ([token]), check runs with [reader], which is
    the workflow's own, or the App's again when the decks are elsewhere
    (`Decks.reader`)."""

    def __init__(self, repo: str, token: str, reader: str,
                 branch: str = DECKS_BRANCH) -> None:
        self.repo, self.token, self.reader = repo, token, reader
        self.branch = branch
        self.owner = repo.split("/")[0]

    def _call(self, method: str, path: str, body: dict | None = None,
              token: str | None = None) -> tuple[int, object]:
        request = urllib.request.Request(
            f"https://api.github.com/repos/{self.repo}{path}",
            data=json.dumps(body).encode("utf-8") if body is not None else None,
            method=method,
            headers={
                "Authorization": f"Bearer {token or self.token}",
                "Accept": "application/vnd.github+json",
                "Content-Type": "application/json",
                "X-GitHub-Api-Version": "2022-11-28",
            })
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                raw = response.read()
                return response.status, json.loads(raw) if raw else None
        except urllib.error.HTTPError as error:
            raw = error.read()
            try:
                return error.code, json.loads(raw) if raw else None
            except ValueError:
                return error.code, None

    def find_pr(self, branch: str) -> dict | None:
        status, found = self._call(
            "GET", f"/pulls?head={self.owner}:{branch}&state=all&per_page=10")
        if status != 200 or not isinstance(found, list):
            # Never "no PR": a PR that exists would be opened a second time.
            raise RuntimeError(f"looking for the PR of {branch} failed: {status}")
        return found[0] if found else None

    def open_prs(self, prefix: str) -> list[dict]:
        """The open PRs from this repository's branches under [prefix]."""
        out: list[dict] = []
        for page in range(1, 11):
            status, found = self._call(
                "GET", f"/pulls?state=open&per_page=100&page={page}")
            if status != 200 or not isinstance(found, list):
                raise RuntimeError(f"listing open PRs failed: {status}")
            out += [p for p in found if isinstance(p, dict)
                    and str(p.get("head", {}).get("ref", "")).startswith(prefix)
                    and (p.get("head", {}).get("repo") or {}).get("full_name") == self.repo]
            if len(found) < 100:
                break
        return out

    def open_pr(self, branch: str, title: str, body: str, labels: list[str]) -> dict:
        status, made = self._call("POST", "/pulls", {
            "title": title, "head": branch, "base": self.branch, "body": body,
            "maintainer_can_modify": True})
        if status != 201 or not isinstance(made, dict):
            raise RuntimeError(f"opening the PR for {branch} failed: {status}")
        self.label(made["number"], labels)
        return made

    def refresh(self, number: int) -> dict:
        status, found = self._call("GET", f"/pulls/{number}")
        if status != 200 or not isinstance(found, dict):
            raise RuntimeError(f"reading PR #{number} failed: {status}")
        return found

    def checks(self, sha: str) -> str:
        """The required checks on [sha]: "passed", "failed", "pending", or
        "missing" when none has started."""
        status, found = self._call(
            "GET", f"/commits/{sha}/check-runs?per_page=100&filter=latest",
            token=self.reader)
        if status != 200 or not isinstance(found, dict):
            return "pending"
        return required_state(found.get("check_runs") or [])

    def behind(self, sha: str) -> bool | None:
        """Whether the decks' branch has commits [sha] does not; None when
        unknown."""
        status, found = self._call("GET", f"/compare/{self.branch}...{sha}")
        if status != 200 or not isinstance(found, dict) \
                or not isinstance(found.get("behind_by"), int):
            return None
        return found["behind_by"] > 0

    def merge(self, pr: dict, sha: str) -> str:
        """Merges [pr] at [sha], the head its checks passed on: a head
        that has moved since is not merged."""
        found = self.refresh(pr["number"])
        if found.get("merged"):
            return "merged"
        if found.get("mergeable_state") in ("behind", "dirty"):
            return "behind"
        if found.get("head", {}).get("sha") != sha:
            return "pending"
        for method in ("squash", "merge"):
            status, answer = self._call(
                "PUT", f"/pulls/{pr['number']}/merge",
                {"merge_method": method, "sha": sha})
            if status == 200:
                return "merged"
            message = str((answer or {}).get("message", "")) if isinstance(answer, dict) else ""
            if status == 405 and "method" in message.lower():
                continue
            return "pending"
        return "pending"

    def label(self, number: int, labels: list[str]) -> None:
        self._call("POST", f"/issues/{number}/labels", {"labels": labels})

    def close(self, number: int, comment: str) -> None:
        self._call("POST", f"/issues/{number}/comments", {"body": comment})
        self._call("PATCH", f"/pulls/{number}", {"state": "closed"})


def required_state(runs: list[dict]) -> str:
    """What [runs], a commit's latest check runs, say of REQUIRED_CHECKS:
    "failed" once one has failed, "passed" once all have passed,
    "missing" when none has started, else "pending"."""
    good = {"success", "neutral", "skipped"}
    named = {r.get("name"): r for r in runs
             if isinstance(r, dict) and r.get("name") in REQUIRED_CHECKS}
    if not named:
        return "missing"
    done = [r for r in named.values() if r.get("status") == "completed"]
    if any(r.get("conclusion") not in good for r in done):
        return "failed"
    return "passed" if len(done) == len(REQUIRED_CHECKS) else "pending"


def _since(stamp: object) -> datetime.timedelta | None:
    """How long ago [stamp], GitHub's ISO time, was; None if unreadable."""
    if not isinstance(stamp, str):
        return None
    try:
        then = datetime.datetime.fromisoformat(stamp.replace("Z", "+00:00"))
    except ValueError:
        return None
    if then.tzinfo is None:
        return None
    return datetime.datetime.now(datetime.timezone.utc) - then


def _dated(p: pr.Proposal) -> str:
    """[p]'s id and date, for a branch name: the same proposal made again
    on another day is another attempt."""
    date = p.date if re.fullmatch(r"\d{4}-\d{2}-\d{2}", p.date) \
        else hashlib.sha256(p.date.encode()).hexdigest()[:8]
    return f"{p.id}-{date}"


def apply_branch(p: pr.Proposal) -> str:
    return f"{PREFIX}apply/{_dated(p)}"


def outdated_branch(lang: str, stale: list[pr.Proposal]) -> str:
    key = hashlib.sha256(",".join(sorted(_dated(p) for p in stale)).encode())
    return f"{PREFIX}outdated/{lang}-{key.hexdigest()[:10]}"


# --- A changed word's reading and IPA (#468) -----------------------------------

# When an agreement changes a card's word and no agreed proposal changes its
# reading or IPA, the bot works them out (owner, #468): the reading by
# tools/transcribe.py, the IPA from Wiktionary or else by transcribe.py.
WIKTIONARY = "https://en.wiktionary.org/api/rest_v1/page/html/"
WIKTIONARY_TIMEOUT = 5.0
USER_AGENT = "fluenough-review-bot/1 (https://github.com/aaronified/fluenough)"
# A deck's script, to the language transcribe.py reads it as, for a
# language it has no table of its own for.
SCRIPT_LANG = {"devanagari": "hi", "bengali": "bn", "gujarati": "gu",
               "telugu": "te", "kannada": "kn"}
SOURCE_WIKTIONARY = "Wiktionary"
SOURCE_RULES = "transcribe rules"
AUTO_FIELDS = ("reading", "ipa")


# Wiktionary writes some IPA differently from the decks (#479). Per language
# code, the Wiktionary symbols to the deck style, applied before the IPA is
# written. Hindi: Wiktionary's open back ɑ(ː) is the decks' a(ː), so महीना
# (mahīnā) is məɦiːnɑː there and məɦiːnaː in the decks. A language not listed
# has no known difference yet; any symbol outside its deck's inventory is
# listed in the PR body instead (see unknown_symbols).
IPA_STYLE: dict[str, dict[str, str]] = {
    "hi": {"ɑ": "a"},
}


def deck_style(ipa: str, lang: str) -> str:
    """[ipa] from Wiktionary, written the way [lang]'s decks write it."""
    for wiki, deck in IPA_STYLE.get(lang, {}).items():
        ipa = ipa.replace(wiki, deck)
    return ipa


def deck_ipa_symbols(root: Path, lang: str) -> set[str]:
    """Every character [lang]'s decks write in an `ipa` or `ipas` field."""
    found: set[str] = set()

    def walk(node: object) -> None:
        if isinstance(node, dict):
            for key, value in node.items():
                if key in ("ipa", "ipas"):
                    for item in value if isinstance(value, list) else [value]:
                        if isinstance(item, str):
                            found.update(item)
                else:
                    walk(value)
        elif isinstance(node, list):
            for item in node:
                walk(item)
    for path in pr.language_files(root, lang):
        walk(pr._load(path))
    found.discard(" ")
    return found


def unknown_symbols(ipa: str, inventory: set[str]) -> list[str]:
    """The symbols of [ipa] the deck's [inventory] does not have, in order.
    An empty inventory (a deck with no IPA yet) says nothing."""
    if not inventory:
        return []
    out: list[str] = []
    for ch in ipa:
        if ch != " " and ch not in inventory and ch not in out:
            out.append(ch)
    return out


class LookupFailed(Exception):
    """Wiktionary could not be reached: not the same as no IPA there."""


Lookup = Callable[[str, str], "str | None"]


def ipa_in_html(page: str, language: str) -> str | None:
    """The first IPA, in /.../ or [...], in [language]'s section of a
    Wiktionary page's HTML, without its delimiters."""
    anchor = re.search(r'<h2[^>]*\bid="' + re.escape(language.replace(" ", "_"))
                       + r'"', page)
    if anchor is None:
        return None
    section = page[anchor.end():]
    following = section.find("<h2")
    if following >= 0:
        section = section[:following]
    for raw in re.findall(r'<span[^>]*class="[^"]*\bIPA\b[^"]*"[^>]*>(.*?)</span>',
                          section, re.S):
        text = htmllib.unescape(re.sub(r"<[^>]+>", "", raw)).strip()
        if len(text) > 2 and (text[0], text[-1]) in (("/", "/"), ("[", "]")):
            return normalise_ipa(text)
    return None


def normalise_ipa(text: str) -> str:
    """IPA as the decks write it: no slashes or brackets, no syllable dots."""
    text = text.strip().strip("/[]").replace(".", "")
    return " ".join(text.split())


def wiktionary_ipa(word: str, language: str) -> str | None:
    """[word]'s IPA from en.wiktionary.org's [language] section, None when
    there is none. LookupFailed when Wiktionary cannot be reached."""
    url = WIKTIONARY + urllib.parse.quote(word.replace(" ", "_"), safe="")
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=WIKTIONARY_TIMEOUT) as r:
            page = r.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise LookupFailed(f"HTTP {e.code}") from e
    except (OSError, ValueError, http.client.HTTPException) as e:
        # http.client's errors (a cut-off body, a bad status line) are not
        # OSErrors; none of them may fail the run.
        raise LookupFailed(type(e).__name__) from e
    return ipa_in_html(page, language)


def language_of(root: Path, lang: str) -> tuple[str, str]:
    """[lang]'s name and script, as its deck files say."""
    for path in pr.language_files(root, lang):
        raw = pr._load(path)
        found = raw.get("language") if isinstance(raw, dict) else None
        if isinstance(found, dict) and isinstance(found.get("name"), str):
            return found["name"], str(found.get("script", ""))
    return "", ""


@dataclass
class Filled:
    """What was worked out for a changed word: each field to its text and
    source, and what could not be."""
    values: dict[str, tuple[str, str]] = field(default_factory=dict)
    notes: list[str] = field(default_factory=list)


def work_out(word: str, lang: str, name: str, script: str, wanted: list[str],
             lookup: Lookup, inventory: set[str] | None = None) -> Filled:
    """The reading and IPA ([wanted] of them) of [word]."""
    out = Filled()
    rules_lang = lang if lang in tr.BLOCKS or lang == "es" else SCRIPT_LANG.get(script)
    rules = None
    if rules_lang:
        try:
            rules = tr.transcribe(word, rules_lang)
        except Exception:  # noqa: BLE001 - a word it cannot read
            rules = None
    if "reading" in wanted and script != "latin":
        if rules is not None and rules_lang in tr.BLOCKS and rules.reading:
            out.values["reading"] = (rules.reading, SOURCE_RULES)
        else:
            out.notes.append("No reading could be worked out; the old one is "
                             "left for the owner to change.")
    if "ipa" in wanted:
        ipa, failed = None, False
        if name and not any(c.isspace() for c in word.strip()):
            try:
                ipa = lookup(word.strip(), name)
            except LookupFailed as e:
                failed = True
                out.notes.append(f"Wiktionary could not be reached ({e}); "
                                 "the IPA falls back on transcribe rules.")
        if ipa:
            ipa = deck_style(ipa, lang)
            out.values["ipa"] = (ipa, SOURCE_WIKTIONARY)
            odd = unknown_symbols(ipa, inventory or set())
            if odd:
                out.notes.append(
                    "The IPA has symbols the deck's IPA does not use: "
                    + ", ".join(f"`{c}`" for c in odd) + ".")
        elif rules is not None and rules.ipa:
            out.values["ipa"] = (rules.ipa, SOURCE_RULES)
            if not failed:
                out.notes.append("No IPA on Wiktionary; transcribe rules used.")
        else:
            out.notes.append("No IPA could be worked out; the old one is left "
                             "for the owner to change.")
    return out


# --- The bot ----------------------------------------------------------------------

@dataclass
class Built:
    """What a branch's edit made: its PR's title, body and labels, and the
    languages to validate."""
    title: str
    body: str
    labels: list[str]
    langs: list[str]


Build = Callable[[Path], Built | None]


class _NotWhole(Exception):
    """A word change cannot go in with everything it brought (#476)."""


class Bot:
    def __init__(self, git: Git, github: GitHub, threshold: int,
                 log: Callable[[str], None] = print,
                 lookup: Lookup = wiktionary_ipa,
                 branch: str = DECKS_BRANCH, issues_in: str = "") -> None:
        self.git, self.github, self.threshold, self.log = git, github, threshold, log
        self.lookup = lookup
        # The decks' branch, as messages name it.
        self.branch = branch
        # `Decks.issues_in`: empty when the PRs are in the issues' repository.
        self.issues_in = issues_in
        # Rater codes of revoked keys (ADR-0058, W8), from the private
        # bindings: nothing counts toward an agreement or the quorum through
        # them, and their review mails are not made into PRs, while their
        # work is still in the decks. `revocation_unknown` is True when the
        # denylist is not empty and the bindings could not be read: then
        # nothing is applied or tagged, rather than guessing.
        self.revoked: frozenset[str] = frozenset()
        self.revocation_unknown = False

    def set_revoked(self, codes: frozenset[str] | None) -> None:
        """Sets the revoked codes (None: unknown, fail safe)."""
        self.revocation_unknown = codes is None
        self.revoked = frozenset(codes or ())
        rq.set_revoked(self.revoked)

    def is_revoked(self, code: str) -> bool:
        return (code or "").strip().upper() in self.revoked

    def issue(self, number: int) -> str:
        """Issue [number] of the workflow's repository, as a PR text names
        it."""
        return f"{self.issues_in}#{number}"

    def agreed(self, p: pr.Proposal) -> bool:
        """Whether [p] has the agreement needed from codes that are not
        revoked: its proposer must not be, and enough of those who accepted it
        must not be."""
        if self.revocation_unknown or self.is_revoked(p.by):
            return False
        return sum(1 for a in p.accepted if not self.is_revoked(a)) >= self.threshold

    def job(self, branch: str, build: Build) -> str:
        """Brings [branch]'s PR one step on, opening it first if need be.
        Returns "merged", "closed" (by the owner, or with nothing left to
        change), "nothing" (nothing to change, no PR), "invalid" (the
        change does not validate, no PR), "pending" or "failed" (its
        checks failed; left open for the owner)."""
        found = self.github.find_pr(branch)
        if found is not None:
            if found.get("merged_at"):
                return "merged"
            if found.get("state") == "closed":
                return "closed"
            return self._advance(found, branch, build)
        built = self._build(branch, build)
        if isinstance(built, str):
            return built
        made = self.github.open_pr(branch, built.title, built.body, built.labels)
        self.log(f"Opened PR #{made['number']} ({branch}).")
        return self._advance(made, branch, build)

    def _build(self, branch: str, build: Build) -> Built | str:
        """Builds [branch] afresh from the decks' branch and pushes it over
        whatever it held. The outcome instead when there is nothing to push."""
        root = self.git.fresh(branch)
        built = build(root)
        if built is None:
            return "nothing"
        self.git.reindex(root)
        if not self.git.valid(root, built.langs):
            self.log(f"::warning::{branch} does not validate; left for the owner.")
            return "invalid"
        if not self.git.push(root, branch, built.title):
            return "nothing"
        return built

    def _advance(self, found: dict, branch: str, build: Build) -> str:
        number = found["number"]
        sha = found["head"]["sha"]
        state = self.github.checks(sha)
        if state == "missing":
            late = _since(found.get("updated_at"))
            if late is not None and late > CHECKS_LATE:
                self.log(f"::warning::PR #{number}: none of the required "
                         f"checks has started on its head after "
                         f"{int(late.total_seconds() // 3600)} hour(s).")
            return "pending"
        if state == "pending":
            return "pending"
        if state == "failed":
            labels = [lb.get("name") for lb in found.get("labels", []) if isinstance(lb, dict)]
            if FAILED_LABEL not in labels:
                self.github.label(number, [FAILED_LABEL])
                self.log(f"::warning::PR #{number}'s checks failed; left open "
                         f"for the owner.")
            return "failed"
        # Built on an older decks' branch, it is built again: the owner may have
        # changed the card or deleted the proposal since, and git would
        # merge the old edit over that cleanly.
        behind = self.github.behind(sha)
        if behind is None:
            return "pending"
        result = "behind" if behind else self.github.merge(found, sha)
        if result == "merged":
            self.log(f"Merged PR #{number}.")
            return "merged"
        if result == "behind":
            if isinstance(self._build(branch, build), str):
                self.github.close(number, "Nothing is left to change: "
                                          f"`{self.branch}` already has it, or "
                                          "it is outdated.")
                return "closed"
            self.log(f"Rebuilt PR #{number} from {self.branch}.")
        return "pending"

    # The three kinds of PR.

    def review(self, key: str, code: str, review: Review) -> str:
        """The PR of one review mail, by [code]: its proposals and
        acceptances. What is left out is logged, as counts."""
        if self.revocation_unknown or self.is_revoked(code):
            return self._hold_revoked(f"{PREFIX}review/{key}")
        made: list[pr.Proposed] = []
        checked: list[pr.Checks] = []

        def build(root: Path) -> Built | None:
            result = pr.Proposed()
            made.append(result)
            checks = pr.Checks()
            checked.append(checks)
            for s in review.suggestions:
                pr.propose(root, s, result)
            for lang, pid, text in review.accepts:
                pr.accept(root, lang, pid, code, text, result)
            for lang, deck, card in review.checks:
                pr.check(root, lang, deck, card, code, checks)
            for facet_card in review.facet_cards:
                self._facet_card(root, code, facet_card, result, checks)
            pr.review_done(checks)
            if not result.changed and not checks.changed:
                return None
            langs = sorted({s.lang for s in review.suggestions}
                           | {lang for lang, _, _ in review.accepts}
                           | {lang for lang, _, _ in review.checks}
                           | {f.lang for f in review.facet_cards})
            lines = [f"Review by **{code}**, from the review mail (ADR-0038).", ""]
            if result.added:
                lines.append(f"- New proposals: {len(result.added)}, on "
                             + ", ".join(f"`{p.card}` {p.field} (`{p.id}`)"
                                         for p in result.added))
            if result.accepted:
                lines.append(f"- {code} accepts: "
                             + ", ".join(f"`{pid}`" for pid, _ in result.accepted))
            if result.outdated:
                lines.append(f"- Left out as outdated: {len(result.outdated)}")
            if result.unsupported:
                lines.append(f"- Left for the owner: {len(result.unsupported)}")
            if checks.checked:
                cards = sorted({card for card, _ in checks.checked})
                lines.append(f"- Checked by {code}: {len(cards)} card(s), "
                             + ", ".join(f"`{c}`" for c in cards))
            if checks.facets:
                lines.append(f"- Facet answers by {code}: {len(checks.facets)} "
                             f"on {len({c for c, _ in checks.facets})} card(s)")
            if checks.stale:
                lines.append(f"- Facet answers left out as stale, the text "
                             f"changed since: {len(checks.stale)}")
            if checks.unsupported:
                lines.append(f"- Sign-offs left for the owner: "
                             f"{len(checks.unsupported)}")
            if checks.reviewed:
                lines.append("- Every facet of every card has its checks, now "
                             "tagged reviewed: "
                             + ", ".join(f"`{d}`" for d in checks.reviewed))
            lines += ["", "Learners do not see proposals. Reviewers of the "
                          "language see them once this merges.", "", FOOTER]
            return Built(
                title=(f"Review proposals by {code}"
                       if result.changed else f"Review sign-offs by {code}"),
                body="\n".join(lines),
                labels=[LABEL, KIND_LABELS["review"]],
                langs=langs)
        outcome = self.job(f"{PREFIX}review/{key}", build)
        left = review.left + (len(made[-1].unsupported) if made else 0)
        outdated = len(made[-1].outdated) if made else 0
        if left or outdated or review.dropped:
            self.log(f"Review by {code}: {left} suggestion(s) left for the "
                     f"owner, {outdated} outdated, {review.dropped} file(s) "
                     f"with no good language; the PR: {outcome}.")
        if checked and (checked[-1].facets_left or checked[-1].stale):
            self.log(f"Review by {code}: {len(checked[-1].facets_left)} facet "
                     f"answer(s) not written (the facet_checks key is "
                     f"{'on' if pr.WRITE_FACET_CHECKS else 'off'}), "
                     f"{len(checked[-1].stale)} stale.")
        if checked and (checked[-1].missing or checked[-1].unsupported):
            self.log(f"Review by {code}: sign-offs of "
                     f"{len(checked[-1].missing)} card(s) not in their deck, "
                     f"{len(checked[-1].unsupported)} left for the owner.")
        return outcome

    def _hold_revoked(self, branch: str) -> str:
        """A mail from a revoked code (or, with the bindings unreadable, from
        any): no PR is made, and one already open is closed so it cannot merge
        their work. Counts only in the log."""
        found = self.github.find_pr(branch)
        if found is not None and not found.get("merged_at") \
                and found.get("state") != "closed":
            self.github.close(found["number"], "Closed: the reviewer's key was "
                              "revoked, or revocation could not be checked.")
        self.log("A review mail was held: its reviewer is revoked or "
                 "revocation is unknown.")
        return "held"

    def _facet_card(self, root: Path, code: str, fc: FacetCard,
                    result: pr.Proposed, checks: pr.Checks) -> None:
        """One card's facet answers (ADR-0058, W9). An answer to text the
        card no longer says is dropped (the receipt's hash is not the hash of
        the text now). A fix sent with a flag is a proposal on the facet's
        field, or, when the same fix (after normalisation) is proposed
        already by another reviewer, that reviewer's proposal accepted:
        ADR-0038's rule, and so nothing is applied until the agreement. The
        answers themselves go to the card's `facet_checks` (pr.WRITE_FACET_CHECKS)
        and give the facet its status: a flagged or contested facet is not
        settled, whatever the rest say."""
        answers = dict(fc.answers)
        dropped = False
        # Every facet with a receipt is compared with the text now, those a
        # card-level "Looks right" covers without naming them too: it cannot
        # sign off text that has changed since it was seen.
        for facet in rf.FACETS:
            if facet not in answers and not (fc.right_all and facet in fc.receipts):
                continue
            texts = pr.facet_texts(root, fc.lang, fc.deck, fc.card, facet)
            if pr.facet_stale(texts, fc.receipts.get(facet)):
                answers.pop(facet, None)
                checks.stale.append((fc.card, facet))
                dropped = True
        word: pr.Proposal | None = None
        for facet in rf.FACETS:
            answer = answers.get(facet)
            field_name = rf.FIELD_OF_FACET.get(facet)
            if answer is None or answer.right or not answer.fix.strip() \
                    or field_name is None:
                continue
            made = self._facet_fix(root, fc, code, facet, field_name,
                                   answer.fix.strip(), word, result)
            if field_name == "target" and made is not None:
                word = made
        pr.check_facets(root, fc.lang, fc.deck, fc.card, code, answers, checks,
                        right_all=fc.right_all and not dropped)

    def _facet_fix(self, root: Path, fc: FacetCard, code: str, facet: str,
                   field_name: str, fix: str, word: pr.Proposal | None,
                   result: pr.Proposed) -> pr.Proposal | None:
        """[code]'s [fix] to a facet as a proposal, or as the acceptance of
        the proposal another reviewer made of it. The proposal made when it
        is the card's word, so that what comes with it can be tied to it
        (#476)."""
        texts = pr.facet_texts(root, fc.lang, fc.deck, fc.card, facet)
        seen = fc.receipts.get(facet)
        now = next((t for t in texts if seen and rf.hash_of_seen(t) == seen),
                   texts[0] if texts else None)
        if now is None:
            return None
        for p in pr.proposals_on(root, fc.lang, fc.card, field_name):
            if p.now == now and rf.same_fix_in(p.text, fix, pr.fix_language(fc.lang, fc.deck, facet)):
                if p.by != code:
                    pr.accept(root, fc.lang, p.id, code, fix, result)
                return None
        tied = word.id if word is not None and field_name in ("reading", "ipa", "notes") else ""
        proposal = pr.Proposal(fc.card, field_name, now, fix, code, fc.date, tied=tied)
        pr.propose(root, pr.Suggestion(fc.lang, fc.deck, proposal), result)
        return proposal if field_name == "target" else None

    def questions(self, key: str, code: str, batch: qa.Batch) -> str:
        """The PR of one mail's daily-question answers, by [code] (#519):
        its answers are counted in `review-answers/`; two agreeing "yes"
        settle a point, and (once WRITE_VERIFIED) it is listed in the card's
        `verified`. A first "no" is only marked here: its own PR is opened
        by [sweep_flags]. Counts only in the log: no text, no mail address."""
        if self.revocation_unknown or self.is_revoked(code):
            return self._hold_revoked(f"{PREFIX}questions/{key}")
        made: list[qa.Counted] = []

        def build(root: Path) -> Built | None:
            result = qa.record(root, batch, code, self.threshold)
            made.append(result)
            if not result.changed:
                return None
            lines = [f"Answers to the daily questions by **{code}**, from the "
                     f"mail ({self.issue(519)}).", "",
                     f"- Answers counted: {len(result.recorded)}"]
            if result.settled:
                lines.append(
                    f"- Settled right by {self.threshold + 1} agreeing answers: "
                    + ", ".join(f"`{c}` {p}" for _, c, p in result.settled))
            if result.verified:
                lines.append("- Listed in `verified`: "
                             + ", ".join(f"`{c}`" for c in result.verified))
            if result.unsupported:
                lines.append("- Settled points that could not be listed in "
                             "`verified` (the card is not written a line at a "
                             "time): " + ", ".join(f"`{c}`" for c in result.unsupported))
            if result.flagged:
                lines.append("- Flagged, each in a pull request of its own that "
                             "waits for a second answer: "
                             + ", ".join(f"`{c}` {p}" for _, c, p in result.flagged))
            if result.closed:
                lines.append("- A second reviewer disagreed, so the flag is "
                             "closed for good: "
                             + ", ".join(f"`{c}` {p}" for _, c, p in result.closed))
            lines += ["", FOOTER]
            return Built(
                title=f"Daily question answers by {code}",
                body="\n".join(lines),
                labels=[LABEL, KIND_LABELS["questions"]],
                # Decks change only when `verified` is written.
                langs=(sorted({lang for lang, _, _ in result.settled})
                       if result.verified else []))
        outcome = self.job(f"{PREFIX}questions/{key}", build)
        if made and (made[-1].missing or made[-1].ignored or batch.dropped):
            self.log(f"Answers by {code}: {made[-1].missing} about a card "
                     f"the language does not have, {made[-1].ignored} already "
                     f"counted or settled, {batch.dropped} that do not read as "
                     f"answers; the PR: {outcome}.")
        return outcome

    def sweep_flags(self) -> dict[str, int]:
        """On the decks' branch: opens the pull request of each flagged data
        point and keeps it open until the second answer decides it (#519, owner,
        2026-10-30: "1st review opens PR. Second review either merges or
        closes it."). Merged once the same "no" has come from
        REVIEW_AGREEMENTS_NEEDED other codes; closed when another code
        said "yes" (the point is then settled, for good) or the flag was
        taken back."""
        counts = {"open": 0, "merged": 0, "closed": 0}
        root = self.git.fresh(f"{PREFIX}read-decks")
        wanted: set[str] = set()
        for lang, key, point in qa.flagged_points(root):
            branch = qa.flag_branch(lang, key)
            state = qa.flag_state(point, self.threshold)
            if state == "close":
                continue
            wanted.add(branch)
            build = self._flag_build(lang, key, point)
            # A flag a revoked code took part in is never merged (W8).
            if state == "merge" and (self.revocation_unknown or any(
                    self.is_revoked(c) for c in (point.get("answers") or {}))):
                state = "open"
            if state == "merge":
                outcome = self.job(branch, build)
                counts["merged" if outcome == "merged" else "open"] += 1
            else:
                self._hold(branch, build)
                counts["open"] += 1
        for left in self.github.open_prs(f"{PREFIX}flag/"):
            if left["head"]["ref"] not in wanted:
                self.github.close(
                    left["number"],
                    "Closed: the second reviewer disagreed, or the flag was "
                    "taken back. Nothing is changed.")
                self.log(f"Closed PR #{left['number']}: its flag is gone.")
                counts["closed"] += 1
        return counts

    def _flag_build(self, lang: str, key: str, point: dict) -> Build:
        card, _, name = key.partition("|")
        first = qa.flagger(point)
        reason = (point.get("answers", {}).get(first) or {}).get("reason", "")

        def build(root: Path) -> Built | None:
            outcome = qa.settle_no(root, lang, key)
            if not outcome:
                return None
            lines = [f"A reviewer (**{first}**) answered \"no\" or flagged "
                     f"the data point `{name}` of `{card}` in the daily "
                     f"questions ({self.issue(519)}).", ""]
            if reason:
                lines.append(f"- Reason: {reason}")
            if outcome == "removed":
                lines.append("- Merging takes the recording off the card "
                             "(`audio`, `audio_credit` and the file), so it "
                             "uses text-to-speech until a new one exists.")
            else:
                lines.append("- **A flag note for the owner:** the answer "
                             "carries no replacement text, so there is "
                             "nothing to write into the card. Merging only "
                             "records that two reviewers agreed the point is "
                             "wrong (`review-answers/`); the owner changes "
                             "the card.")
                if outcome == "unsupported":
                    lines.append("- The recording could not be taken off: the "
                                 "card is not written a line at a time.")
            lines += ["", "The second reviewer's answer decides: the same "
                      "answer merges this pull request, a \"yes\" closes it "
                      "for good.", "", FOOTER]
            return Built(
                title=f"Flagged by a reviewer: {card} {name}",
                body="\n".join(lines),
                labels=[LABEL, KIND_LABELS["flag"]],
                langs=[lang] if outcome == "removed" else [])
        return build

    def _hold(self, branch: str, build: Build) -> str:
        """Opens [branch]'s PR when it has none and leaves it open: the
        flag's second answer is not in yet, so nothing merges."""
        found = self.github.find_pr(branch)
        if found is not None:
            if found.get("merged_at"):
                return "merged"
            return "closed" if found.get("state") == "closed" else "pending"
        built = self._build(branch, build)
        if isinstance(built, str):
            return built
        made = self.github.open_pr(branch, built.title, built.body, built.labels)
        self.log(f"Opened PR #{made['number']} ({branch}), waiting for a "
                 f"second answer.")
        return "pending"

    def apply(self, lang: str, proposal: pr.Proposal) -> str:
        """The agreement PR of [proposal], as it is on the decks' branch now."""
        pid = proposal.id

        def build(root: Path) -> Built | None:
            found = pr.find(root, lang, pid)
            # Still there, the same attempt, and still agreed enough.
            if found is None or found[1].date != proposal.date \
                    or not self.agreed(found[1]):
                return None
            # A contested facet is not settled by a fix: reviewers disagree
            # (ADR-0058, W9), and it waits for the next answer.
            if pr.facet_contested(root, lang, found[1].card, found[1].field):
                return None
            if found[1].field == "target":
                broken = self._tied_broken(root, lang, found[1])
                if broken:
                    self.log(f"{found[1].card}: the agreed word `{pid}` waits: "
                             f"what it brought no longer applies ("
                             + ", ".join(f"`{o.id}` on {o.field}" for o in broken)
                             + "); left for the owner (#476).")
                    return None
            applied = pr.apply(root, lang, pid)
            if applied.outcome != "applied":
                return None
            p = applied.proposal
            lines = [f"Proposal `{pid}` on `{p.card}` reached the agreement "
                     f"needed ({self.threshold}) and goes to learners.", "",
                     f"- Field: {p.field}",
                     f"- Proposed by {p.by}",
                     f"- Accepted by {', '.join(p.accepted)}"]
            if applied.closed:
                lines.append("- Closed as outdated with it: " + ", ".join(
                    f"`{o.id}` by {o.by}" for o in applied.closed))
            agreed_with: list[dict] = []
            if p.field == "target" and applied.entry is not None:
                try:
                    lines += self._with_word(root, lang, applied.entry, p,
                                             agreed_with)
                except _NotWhole as failed:
                    # The checkout is thrown away: no PR, and the word waits.
                    self.log(f"{p.card}: the agreed word `{pid}` waits: "
                             f"{failed}; left for the owner (#476).")
                    return None
            lines += ["", applied_trailer(p, agreed_with), FOOTER]
            return Built(
                title=f"Apply the agreed change to {p.card} ({p.field})",
                body="\n".join(lines),
                labels=[LABEL, KIND_LABELS["apply"]],
                langs=[lang])
        return self.job(apply_branch(proposal), build)

    @staticmethod
    def _tied_broken(root: Path, lang: str, word: pr.Proposal) -> list[pr.Proposal]:
        """The proposals tied to [word] (#476) that no longer apply as
        proposed: the card would change only in part."""
        return [o for e in pr.entries(root, lang, word.card)
                for o in e.proposals()
                if o.tied == word.id and not pr.holds(root, lang, e, o)]

    def _agreed_with(self, entry: pr.Entry, name: str) -> pr.Proposal | None:
        """The agreed proposal on [entry]'s field [name] that goes first,
        if any: it goes in with an agreed change to the word."""
        agreed = [o for o in entry.proposals() if o.field == name
                  and self.agreed(o)
                  and entry.value(name) == o.now]
        return min(agreed, key=lambda o: (o.date, o.id)) if agreed else None

    def _with_word(self, root: Path, lang: str, entry: pr.Entry,
                   p: pr.Proposal, agreed_with: list[dict] | None = None) -> list[str]:
        """After [p] changed [entry]'s word: applies the agreed proposals on
        its reading and IPA with it, and works out the fields none of them
        changes (owner, #468). The PR body's lines saying what was done."""
        lines: list[str] = []
        # What the word's own review brought with it (#476), agreed with it.
        tied = [o for e in pr.entries(root, lang, entry.card)
                for o in e.proposals() if o.tied == p.id]
        brought: set[str] = set()
        for o in tied:
            done = pr.apply(root, lang, o.id)
            if done.outcome != "applied":
                # All or nothing: never the word without what it brought.
                raise _NotWhole(f"`{o.id}` on {o.field} could not be applied "
                                f"({done.outcome})")
            lines.append(f"- Applied with it, from the same review: `{o.id}` "
                         f"on {o.field}")
            brought.add(o.field)
        fresh = next((e for e in pr.entries(root, lang, entry.card)
                      if e.path == entry.path and e.form == entry.form), None)
        if fresh is None:
            return lines
        wanted = []
        for name in AUTO_FIELDS:
            if not fresh.may_change(name) or name in brought:
                continue
            agreed = self._agreed_with(fresh, name)
            if agreed is not None:
                done = pr.apply(root, lang, agreed.id)
                if done.outcome == "applied":
                    lines.append(f"- Applied with it, agreed: `{agreed.id}` on "
                                 f"{name}, by {agreed.by}")
                    if agreed_with is not None:
                        agreed_with.append({"id": agreed.id, "field": name,
                                            "by": agreed.by,
                                            "accepted": list(agreed.accepted)})
                    fresh = done.entry or fresh
                    continue
            wanted.append(name)
        if not wanted:
            return lines
        fresh = next((e for e in pr.entries(root, lang, entry.card)
                      if e.path == entry.path and e.form == entry.form), None)
        if fresh is None:
            return lines
        name, script = language_of(root, lang)
        worked = work_out(p.text, lang, name, script, wanted, self.lookup,
                          deck_ipa_symbols(root, lang))
        values = {k: v for k, (v, _) in worked.values.items()
                  if fresh.value(k) != v}
        if values and not pr.fill(fresh, values):
            return lines + ["- The reading and IPA could not be written here; "
                            "they are left for the owner."]
        if worked.values or worked.notes:
            lines += ["", "Worked out for the new word, for the owner to check "
                          f"({self.issue(468)}):", ""]
            lines += [f"- {k}: `{v}` ({source})"
                      for k, (v, source) in worked.values.items()]
            lines += [f"- {note}" for note in worked.notes]
        for note in worked.notes:
            self.log(f"{p.card}: {note}")
        return lines

    def close_outdated(self, lang: str, stale: list[pr.Proposal]) -> str:
        pids = sorted(p.id for p in stale)

        def build(root: Path) -> Built | None:
            closed = pr.close(root, lang, pids)
            if not closed:
                return None
            lines = ["These proposals' fields have changed since they were "
                     "proposed, so they are closed as outdated (ADR-0038):", ""]
            lines += [f"- `{p.id}` on `{p.card}` {p.field}, by {p.by}" for p in closed]
            lines += ["", FOOTER]
            return Built(
                title=f"Close {len(closed)} outdated proposal(s) in {lang}",
                body="\n".join(lines),
                labels=[LABEL, KIND_LABELS["outdated"]],
                langs=[lang])
        return self.job(outdated_branch(lang, stale), build)

    def _open(self, branch: str) -> dict | None:
        """[branch]'s PR, if it is open."""
        found = self.github.find_pr(branch)
        if found is None or found.get("merged_at") or found.get("state") == "closed":
            return None
        return found

    def sweep(self) -> dict[str, int]:
        """On the decks' branch: applies each proposal with enough agreement,
        one per field, and closes the outdated ones. Then closes the agreement
        and outdated PRs that the decks' branch no longer asks for."""
        counts = {"applied": 0, "waiting": 0, "outdated": 0}
        root = self.git.fresh(f"{PREFIX}read-decks")
        wanted: set[str] = set()
        for lang in pr.languages(root):
            found = pr.all_proposals(root, lang)
            present = {p.id for _, p in found}
            # One tied to a word still waiting is not closed: the word waits
            # with it, for the owner, rather than going in without it.
            stale = {p.id: p for _, p in pr.outdated(root, lang)
                     if not (p.tied and p.tied in present)}
            groups: dict[tuple, list[pr.Proposal]] = {}
            for e, p in found:
                # One tied to a change to the word goes in with that word.
                if p.tied:
                    continue
                if p.id not in stale and self.agreed(p) \
                        and not pr.facet_contested(root, lang, p.card, p.field):
                    groups.setdefault((str(e.path), p.card, p.field), []).append(p)
            # Words first: an agreed reading or IPA goes in with an agreed
            # word on its card, unless the owner closed every word's PR.
            words: set[tuple] = set()
            for key in sorted(groups, key=lambda k: k[2] != "target"):
                ready = groups[key]
                if key[2] in AUTO_FIELDS and key[:2] in words:
                    continue
                # The first to reach the agreement wins: the one whose PR
                # was opened first goes on, and the rest wait behind it.
                opened = {p.id: self._open(apply_branch(p)) for p in ready}
                started = sorted((p for p in ready if opened[p.id]),
                                 key=lambda p: opened[p.id]["number"])
                for p in started[:1] or ready:
                    wanted.add(apply_branch(p))
                    outcome = self.apply(lang, p)
                    if outcome == "closed":
                        continue
                    counts["applied" if outcome == "merged" else "waiting"] += 1
                    if key[2] == "target":
                        words.add(key[:2])
                    break
            if stale:
                counts["outdated"] += len(stale)
                gone = sorted(stale.values(), key=lambda p: p.id)
                wanted.add(outdated_branch(lang, gone))
                self.close_outdated(lang, gone)
        for kind in ("apply", "outdated"):
            for left in self.github.open_prs(f"{PREFIX}{kind}/"):
                if left["head"]["ref"] not in wanted:
                    self.github.close(left["number"], "No longer needed: "
                                      f"`{self.branch}` has changed since this "
                                      "was opened.")
                    self.log(f"Closed PR #{left['number']}: {self.branch} no longer "
                             f"asks for it.")
        return counts
