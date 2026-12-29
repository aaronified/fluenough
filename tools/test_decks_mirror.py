"""Tests for tools/decks_mirror.py, on temporary repositories.

The destination (decks-live) and the source (the new repository's main) are
bare repositories on disk, set up as the cut-over leaves them: the source
starts as a copy of decks-live, with the same commit ids.
"""

import base64
import contextlib
import datetime
import hashlib
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import decks_mirror as dm  # noqa: E402

TODAY = datetime.date(2027, 1, 10)
NOW = datetime.datetime(2027, 1, 10, 12, tzinfo=datetime.timezone.utc).timestamp()
HOUR = 3600
LONG_AGO = NOW - 30 * 24 * HOUR

SEED_FILES = {
    "decks/aa/one.yaml": b"card: one\n",
    "decks/aa/two.yaml": b"card: two\n",
    "decks/aa/three.yaml": b"card: three\n",
    "decks/themes.yaml": b"themes: []\n",
    "decks/creators/images/c.webp": b"RIFF picture\n",
    "dictionaries/aa/e0000.jsonl.gz": b"\x1f\x8b pack\n",
    "review-answers/answers.md": b"answers\n",
    "docs/review-queue/aa.md": b"queue\n",
    "docs/other.md": b"kept\n",
    ".github/workflows/ci.yml": b"deck ci\n",
    "README.md": b"decks-live\n",
    "tools/stale.py": b"stale\n",
}


def write(root: Path, name: str, data: bytes) -> None:
    path = root / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def reindex(root: Path) -> None:
    """Both indexes, in the shapes the real ones have."""
    def entry(base: str, name: str, size_key: str) -> dict:
        data = (root / base / name).read_bytes()
        return {"path": name, size_key: len(data),
                "sha256": hashlib.sha256(data).hexdigest()}

    def listed(folder: str) -> list[str]:
        return sorted(p.relative_to(root).as_posix()
                      for p in (root / folder).rglob("*")
                      if p.is_file() and p.name != "index.json")

    decks = listed("decks")
    shared = [p for p in decks if p == "decks/themes.yaml"]
    media = [p for p in decks if p.startswith("decks/creators/")]
    write(root, "decks/index.json", json.dumps({
        "version": 1,
        "shared": [entry("", p, "size") for p in shared],
        "shared_media": [entry("", p, "size") for p in media],
        "languages": [{"code": "aa", "path": "decks/aa", "files": [
            entry("", p, "size") for p in decks if p not in shared + media]}],
    }).encode())
    write(root, "dictionaries/index.json", json.dumps({
        "format": 1,
        "languages": {"aa": {"files": [
            entry("dictionaries", p.removeprefix("dictionaries/"), "bytes")
            for p in listed("dictionaries")]}},
    }).encode())


class World(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        env = {k: os.environ[k] for k in ("PATH", "HOME", "TMPDIR") if k in os.environ}
        env.update({
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "test", "GIT_AUTHOR_EMAIL": "test@example.invalid",
            "GIT_COMMITTER_NAME": "test", "GIT_COMMITTER_EMAIL": "test@example.invalid",
        })
        patch = mock.patch.dict(os.environ, env, clear=True)
        patch.start()
        self.addCleanup(patch.stop)

        start = self.base / "start"
        self.git(self.base, "init", "--quiet", "-b", "decks-live", str(start))
        for name, data in SEED_FILES.items():
            write(start, name, data)
        reindex(start)
        self.commit(start, "seed", push=False)
        self.dest = self.base / "dest.git"
        self.source = self.base / "source.git"
        for bare in (self.dest, self.source):
            self.git(self.base, "clone", "--quiet", "--bare", str(start), str(bare))
            self.git(bare, "config", "uploadpack.allowFilter", "true")
            self.git(bare, "config", "uploadpack.allowAnySHA1InWant", "true")
        self.git(self.source, "branch", "-m", "decks-live", "main")
        # Working copies: the new repository, and someone working on decks-live.
        self.new = self.base / "new"
        self.live = self.base / "live"
        self.git(self.base, "clone", "--quiet", str(self.source), str(self.new))
        self.git(self.base, "clone", "--quiet", str(self.dest), str(self.live))
        self.seed = self.tip()

    # -- helpers -----------------------------------------------------------

    def git(self, repo: Path, *args: str, env: dict | None = None) -> str:
        done = subprocess.run(["git", "-C", str(repo), *args], capture_output=True,
                              text=True, check=False, env={**os.environ, **(env or {})})
        self.assertEqual(done.returncode, 0, f"git {args}: {done.stderr}")
        return done.stdout.strip()

    def commit(self, repo: Path, message: str, when: float = LONG_AGO,
               push: bool = True) -> str:
        date = f"{int(when)} +0000"
        self.git(repo, "add", "-A")
        self.git(repo, "commit", "--quiet", "-m", message,
                 env={"GIT_AUTHOR_DATE": date, "GIT_COMMITTER_DATE": date})
        if push:
            self.git(repo, "push", "--quiet", "origin", "HEAD")
        return self.git(repo, "rev-parse", "HEAD")

    def change(self, files: dict[str, bytes | None], when: float = NOW - HOUR,
               index: bool = True, repo: Path | None = None) -> str:
        """A commit in the new repository (or [repo]); None deletes a file."""
        repo = repo or self.new
        self.git(repo, "pull", "--quiet", "--ff-only")
        for name, data in files.items():
            if data is None:
                (repo / name).unlink()
            else:
                write(repo, name, data)
        if index:
            reindex(repo)
        return self.commit(repo, "change", when)

    def tip(self) -> str:
        return self.git(self.dest, "rev-parse", "decks-live")

    def reset_dest(self, commit: str) -> None:
        self.git(self.dest, "update-ref", "refs/heads/decks-live", commit)
        self.git(self.live, "fetch", "--quiet", "origin")
        self.git(self.live, "reset", "--quiet", "--hard", commit)

    def held(self, repo: Path, commit: str, path: str) -> str:
        """The entry at [path] of [commit]: empty when there is none."""
        return self.git(repo, "ls-tree", commit, "--", path)

    def names(self, commit: str) -> set[str]:
        return set(self.git(self.dest, "ls-tree", "-r", "--name-only", commit).splitlines())

    def settings(self, **changes) -> dm.Settings:
        values = {"until": "2027-06-30", "seed": self.seed,
                  "dest": f"file://{self.dest}", "source": f"file://{self.source}"}
        values.update(changes)
        return dm.Settings(**values)

    def run_mirror(self, **changes) -> str:
        return dm.mirror(self.settings(**changes), TODAY, NOW)

    def assert_mirrored(self, head: str) -> None:
        tip = self.tip()
        self.assertEqual(self.git(self.dest, "log", "-1", "--format=%s", tip),
                         f"Mirror aaronified/fluenough-decks@{head}")
        for folder in dm.FOLDERS:
            self.assertEqual(self.held(self.dest, tip, folder),
                             self.held(self.source, head, folder), folder)

    def assert_fails(self, pattern: str, **changes) -> None:
        before = self.tip()
        with self.assertRaisesRegex(dm.MirrorError, pattern):
            self.run_mirror(**changes)
        self.assertEqual(self.tip(), before)

    def assert_waits(self, pattern: str) -> None:
        before = self.tip()
        outcome = self.run_mirror()
        self.assertRegex(outcome, "Waiting for the index")
        self.assertRegex(outcome, pattern)
        self.assertEqual(self.tip(), before)


class Inert(World):
    def test_while_the_date_is_empty_no_git_command_is_run(self):
        for until in ("", "   "):
            with mock.patch.object(subprocess, "run", side_effect=AssertionError), \
                    mock.patch.object(subprocess, "Popen", side_effect=AssertionError):
                outcome = dm.mirror(dm.Settings(until=until, seed="", dest="", source=""),
                                    TODAY, NOW)
            self.assertEqual(outcome, "Nothing to do: MIRROR_UNTIL is empty.")

    def test_a_run_by_hand_with_an_empty_date_says_so_and_changes_nothing(self):
        self.change({"decks/aa/one.yaml": b"card: changed\n"})
        os.environ.update({"MIRROR_UNTIL": "", "MIRROR_SEED": self.seed,
                           "MIRROR_TOKEN": "secret"})
        before = self.tip()
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = dm.main(["decks_mirror.py", "mirror", "--dest", f"file://{self.dest}",
                              "--source", f"file://{self.source}"])
        self.assertEqual(status, 0)
        self.assertIn("Nothing to do: MIRROR_UNTIL is empty.", out.getvalue())
        self.assertEqual(self.tip(), before)


class Mirrors(World):
    def test_the_four_folders_become_the_new_repositorys_and_nothing_else_changes(self):
        head = self.change({
            "decks/aa/one.yaml": b"card: one, fixed\r\n",
            "decks/aa/two.yaml": None,
            "decks/bb/new.yaml": b"card: new\n",
            "dictionaries/aa/e0000.jsonl.gz": b"\x1f\x8b another pack\n",
            "review-answers/more.md": b"more\n",
            "docs/review-queue/aa.md": None,
            "docs/review-queue/bb.md": b"queue bb\n",
            ".github/workflows/ci.yml": b"the new repository's ci\n",
            "README.md": b"fluenough-decks\n",
            "tools/stale.py": None,
        })
        before = self.tip()
        self.assertRegex(self.run_mirror(), f"Mirrored {head}")
        self.assert_mirrored(head)
        tip = self.tip()
        self.assertEqual(self.git(self.dest, "log", "-1", "--format=%P", tip), before)
        for path in (".github", "README.md", "tools", "docs/other.md"):
            self.assertEqual(self.held(self.dest, tip, path),
                             self.held(self.dest, before, path), path)
        self.assertNotIn("decks/aa/two.yaml", self.names(tip))
        self.assertNotIn("docs/review-queue/aa.md", self.names(tip))
        self.assertIn("decks/bb/new.yaml", self.names(tip))

    def test_a_folder_the_new_repository_no_longer_has_is_removed(self):
        head = self.change({"review-answers/answers.md": None,
                            "docs/review-queue/aa.md": None})
        self.run_mirror()
        self.assert_mirrored(head)
        names = self.names(self.tip())
        self.assertFalse([n for n in names
                          if n.startswith(("review-answers/", "docs/review-queue/"))])
        self.assertIn("docs/other.md", names)

    def test_the_next_change_goes_on_top_of_the_last_mirror(self):
        self.change({"decks/aa/one.yaml": b"card: first\n"})
        self.run_mirror()
        first = self.tip()
        head = self.change({"decks/aa/one.yaml": b"card: second\n"})
        self.run_mirror()
        self.assert_mirrored(head)
        self.assertEqual(self.git(self.dest, "log", "-1", "--format=%P", "decks-live"), first)

    def test_an_already_mirrored_head_is_not_downloaded_again(self):
        self.change({"decks/aa/one.yaml": b"card: changed\n"})
        self.run_mirror()
        before = self.tip()
        with mock.patch.object(dm, "fetch_source", side_effect=AssertionError):
            self.assertRegex(self.run_mirror(), "already mirrors")
        self.assertEqual(self.tip(), before)

    def test_a_change_outside_the_folders_is_recorded_so_it_is_read_once(self):
        head = self.change({"README.md": b"only the readme\n"}, index=False)
        self.run_mirror()
        self.assert_mirrored(head)
        with mock.patch.object(dm, "fetch_source", side_effect=AssertionError):
            self.assertRegex(self.run_mirror(), "already mirrors")


class Waits(World):
    def stale(self, files: dict[str, bytes | None], when: float = NOW - HOUR) -> str:
        """A change whose index has not been regenerated yet."""
        return self.change(files, when, index=False)

    def test_a_file_that_does_not_match_its_index(self):
        cases = (
            ("decks/aa/one.yaml", b"card: uno\n", "the hash differs"),
            ("decks/aa/one.yaml", b"card: one and more\n", "19 bytes, the index says 10"),
            ("decks/aa/one.yaml", None, "missing"),
            ("dictionaries/aa/e0000.jsonl.gz", b"\x1f\x8b PACK\n", "the hash differs"),
            ("decks/themes.yaml", b"themes: {}\n", "the hash differs"),
            ("decks/creators/images/c.webp", b"RIFF PICTURE\n", "the hash differs"),
        )
        for name, data, why in cases:
            with self.subTest(name=name, why=why):
                self.stale({name: data})
                self.assert_waits(f"{name}: {why}")
                self.change({name: SEED_FILES[name]})

    def test_a_fresh_change_after_a_quiet_month_only_waits(self):
        self.change({"decks/aa/one.yaml": b"card: first\n"}, when=LONG_AGO)
        self.run_mirror()
        self.stale({"decks/aa/one.yaml": b"card: second\n"}, when=NOW - HOUR)
        self.assert_waits("one.yaml")

    def test_a_change_unmirrored_for_a_day_fails_the_run(self):
        self.change({"decks/aa/one.yaml": b"card: first\n"}, when=LONG_AGO)
        self.run_mirror()
        self.stale({"decks/aa/one.yaml": b"card: second\n"}, when=NOW - 25 * HOUR)
        self.assert_fails("for 25 hours")

    def test_the_day_counts_from_the_oldest_unmirrored_change(self):
        self.stale({"decks/aa/one.yaml": b"card: first\n"}, when=NOW - 30 * HOUR)
        self.stale({"decks/aa/one.yaml": b"card: second\n"}, when=NOW - HOUR)
        self.assert_fails("for 30 hours")

    def test_a_new_repository_whose_history_was_rewritten_fails(self):
        self.change({"decks/aa/one.yaml": b"card: first\n"})
        self.run_mirror()
        self.git(self.new, "checkout", "--quiet", "--orphan", "rewritten")
        write(self.new, "decks/aa/one.yaml", b"card: rewritten\n")
        self.commit(self.new, "rewritten", NOW - HOUR, push=False)
        self.git(self.new, "push", "--quiet", "--force", "origin", "HEAD:main")
        self.assert_fails("history was rewritten")


class RefusesToOverwrite(World):
    def test_a_deck_change_made_on_decks_live_after_a_mirror(self):
        self.change({"decks/aa/one.yaml": b"card: mirrored\n"})
        self.run_mirror()
        mirrored = self.tip()
        self.change({"decks/aa/two.yaml": b"card: next\n"})
        for folder in dm.FOLDERS:
            with self.subTest(folder):
                self.change({f"{folder}/added.md": b"made on decks-live\n"},
                            index=False, repo=self.live)
                self.assert_fails(f"differs from {mirrored} in {folder}:")
                self.reset_dest(mirrored)

    def test_a_change_outside_the_folders_on_decks_live_is_kept(self):
        self.change({"decks/aa/one.yaml": b"card: mirrored\n"})
        self.run_mirror()
        self.change({"README.md": b"the decks moved\n", "docs/other.md": b"note\n"},
                    index=False, repo=self.live)
        head = self.change({"decks/aa/one.yaml": b"card: next\n"})
        self.run_mirror()
        self.assert_mirrored(head)
        self.assertEqual(self.git(self.dest, "show", "decks-live:README.md"), "the decks moved")

    def test_before_the_first_mirror_decks_live_must_match_the_seed(self):
        self.change({"decks/aa/one.yaml": b"card: merged after the freeze\n"},
                    repo=self.live)
        self.change({"decks/aa/two.yaml": b"card: new\n"})
        self.assert_fails(f"differs from {self.seed} in decks:")

    def test_before_the_first_mirror_a_seed_is_needed(self):
        self.assert_fails("MIRROR_SEED must name", seed="")

    def test_a_seed_that_is_not_a_decks_live_commit(self):
        elsewhere = self.change({"decks/aa/one.yaml": b"card: new\n"})
        for seed, pattern in ((elsewhere, "not a commit of decks-live"),
                              ("0" * 40, "not a commit of decks-live"),
                              (self.seed[:12], "full 40-character"),
                              ("decks-live", "full 40-character")):
            with self.subTest(seed):
                self.assert_fails(pattern, seed=seed)

    def test_a_later_seed_wins_for_a_restart_after_going_back(self):
        self.change({"decks/aa/one.yaml": b"card: mirrored\n"})
        self.run_mirror()
        # Going back: deck work on decks-live, then carried into the new repository.
        work = {"decks/aa/three.yaml": b"card: made on decks-live\n"}
        carried = self.change(work, repo=self.live)
        head = self.change(work)
        self.assert_fails("differs from")
        self.run_mirror(seed=carried)
        self.assert_mirrored(head)
        # And the mirror commit is what the next run compares with.
        head = self.change({"decks/aa/three.yaml": b"card: after\n"})
        self.run_mirror(seed=carried)
        self.assert_mirrored(head)


class Fails(World):
    def test_a_missing_index(self):
        for name in ("decks/index.json", "dictionaries/index.json"):
            with self.subTest(name):
                self.change({name: None}, index=False)
                self.assert_fails(f"{name} is missing")
                self.change({})

    def test_an_index_of_an_unknown_format(self):
        cases = (
            ("decks/index.json", b'{"version": 2, "languages": []}'),
            ("decks/index.json", b"<<<<<<< not json"),
            ("decks/index.json", b'{"version": 1, "x": [{"path": 5, "sha256": "ab"}]}'),
            ("dictionaries/index.json", b'{"format": 2, "languages": {}}'),
        )
        for name, data in cases:
            with self.subTest(data=data):
                self.change({name: data}, index=False)
                self.assert_fails(f"{name} has an unknown format")
                self.change({})

    def test_more_deletions_than_the_limit(self):
        head = self.change({"decks/aa/one.yaml": None, "decks/aa/two.yaml": None,
                            "docs/review-queue/aa.md": None})
        self.assert_fails("delete 3 files, more than the limit of 2", max_deletions=2)
        # A run by hand raises the limit.
        self.run_mirror(max_deletions=3)
        self.assert_mirrored(head)

    def test_the_last_day_still_mirrors(self):
        head = self.change({"decks/aa/one.yaml": b"card: last day\n"})
        self.run_mirror(until=TODAY.isoformat())
        self.assert_mirrored(head)

    def test_a_passed_date_without_frozen_md_fails(self):
        self.change({"decks/aa/one.yaml": b"card: too late\n"})
        self.assert_fails("has passed and decks-live has no FROZEN.md", until="2027-01-09")

    def test_a_passed_date_with_frozen_md_mirrors_nothing(self):
        self.change({"decks/aa/one.yaml": b"card: too late\n"})
        # The freeze pull request: the notice deck and FROZEN.md.
        self.change({"FROZEN.md": b"frozen\n", "decks/aa/gated.yaml": b"card: update\n"},
                    repo=self.live)
        before = self.tip()
        self.assertRegex(self.run_mirror(until="2027-01-09"), "Nothing to do")
        self.assertEqual(self.tip(), before)

    def test_a_date_that_is_not_one(self):
        for until in ("soon", "2027-13-01", "20270630", "30/06/2027"):
            with self.subTest(until):
                self.assert_fails("MIRROR_UNTIL must be a date", until=until)

    def test_a_new_repository_without_a_main_branch(self):
        self.git(self.source, "branch", "-m", "main", "trunk")
        self.assert_fails("has no main branch")

    def test_a_repository_that_cannot_be_read(self):
        missing = f"file://{self.base}/missing.git"
        self.assert_fails("git ls-remote failed", source=missing)
        self.assert_fails("git fetch failed", dest=missing)

    def test_a_refused_push(self):
        self.change({"decks/aa/one.yaml": b"card: changed\n"})
        hook = self.dest / "hooks" / "pre-receive"
        hook.parent.mkdir(exist_ok=True)
        hook.write_text("#!/bin/sh\necho 'protected branch' >&2\nexit 1\n", encoding="utf-8")
        hook.chmod(0o755)
        self.assert_fails("git push failed")


class Token(unittest.TestCase):
    DEST = "https://github.com/aaronified/fluenough.git"

    def header_for(self, env: dict, url: str) -> str:
        """What git itself would send to [url] under [env]."""
        with tempfile.TemporaryDirectory() as empty:
            done = subprocess.run(
                ["git", "-C", empty, "config", "--get-urlmatch", "http.extraheader", url],
                capture_output=True, text=True, check=False,
                env={**env, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1"})
        return done.stdout.strip()

    def test_the_token_is_sent_to_the_destination_only(self):
        env = dm.git_env({"PATH": os.environ["PATH"]}, self.DEST, "t0ken")
        expected = base64.b64encode(b"x-access-token:t0ken").decode()
        self.assertEqual(self.header_for(env, self.DEST), f"AUTHORIZATION: basic {expected}")
        self.assertEqual(self.header_for(env, dm.SOURCE_URL), "")


class FakeIssues:
    def __init__(self, *open_issues: dict, status: int = 200):
        self.issues, self.status = list(open_issues), status
        self.made: list[dict] = []

    def __call__(self, method: str, path: str, body: dict | None):
        if method == "GET":
            page = int(path.rsplit("page=", 1)[1])
            return self.status, self.issues[(page - 1) * 100:page * 100]
        self.made.append(body)
        return 201, {"number": 900}


class ReportsAFailure(unittest.TestCase):
    def report(self, api: FakeIssues) -> str:
        return dm.report_failure(api, "owner/repo", "https://example.invalid/run/1")

    def test_opens_an_issue_naming_the_run(self):
        # A pull request with the same title is not an issue.
        api = FakeIssues({"number": 1, "title": "Another issue"},
                         {"number": 2, "title": dm.ISSUE_TITLE, "pull_request": {}})
        self.assertEqual(self.report(api), "Opened issue #900.")
        self.assertEqual([i["title"] for i in api.made], [dm.ISSUE_TITLE])
        self.assertIn("https://example.invalid/run/1", api.made[0]["body"])

    def test_opens_none_while_one_is_open_even_on_a_later_page(self):
        others = [{"number": n, "title": f"issue {n}"} for n in range(100)]
        api = FakeIssues(*others, {"number": 101, "title": dm.ISSUE_TITLE})
        self.assertEqual(self.report(api), "An issue is already open: #101.")
        self.assertEqual(api.made, [])

    def test_a_refused_call_fails(self):
        with self.assertRaisesRegex(dm.MirrorError, "403"):
            self.report(FakeIssues(status=403))


class CommandLine(World):
    def main(self, *args: str) -> tuple[int, str]:
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            status = dm.main(["decks_mirror.py", *args])
        return status, out.getvalue() + err.getvalue()

    def mirror_command(self) -> tuple[int, str]:
        return self.main("mirror", "--dest", f"file://{self.dest}",
                         "--source", f"file://{self.source}")

    def test_mirrors_with_the_values_of_the_environment(self):
        head = self.change({"decks/aa/one.yaml": b"card: from the workflow\n"})
        os.environ.update({"MIRROR_UNTIL": "2999-01-01", "MIRROR_SEED": self.seed,
                           "MIRROR_MAX_DELETIONS": ""})
        status, text = self.mirror_command()
        self.assertEqual(status, 0, text)
        self.assert_mirrored(head)

    def test_a_failure_is_an_error_annotation_and_exit_1(self):
        os.environ.update({"MIRROR_UNTIL": "2999-01-01", "MIRROR_SEED": ""})
        status, text = self.mirror_command()
        self.assertEqual(status, 1)
        self.assertIn("::error::decks_mirror:", text)

    def test_a_run_by_hand_raises_the_limit(self):
        head = self.change({"decks/aa/one.yaml": None, "decks/aa/two.yaml": None})
        os.environ.update({"MIRROR_UNTIL": "2999-01-01", "MIRROR_SEED": self.seed,
                           "MIRROR_MAX_DELETIONS": "1"})
        status, text = self.mirror_command()
        self.assertEqual(status, 1)
        self.assertIn("more than the limit of 1", text)
        os.environ["MIRROR_MAX_DELETIONS"] = "4000"
        status, text = self.mirror_command()
        self.assertEqual(status, 0, text)
        self.assert_mirrored(head)

    def test_in_the_workflow_it_pushes_to_this_repository_with_1500_as_the_limit(self):
        settings = dm.settings_from({"GITHUB_REPOSITORY": "owner/repo",
                                     "MIRROR_MAX_DELETIONS": ""}, None, None)
        self.assertEqual(settings.dest, "https://github.com/owner/repo.git")
        self.assertEqual(settings.source,
                         "https://github.com/aaronified/fluenough-decks.git")
        self.assertEqual(settings.max_deletions, 1500)

    def test_the_failure_issue_links_to_the_run(self):
        api = FakeIssues()
        os.environ.update({"GITHUB_REPOSITORY": "owner/repo", "GITHUB_TOKEN": "t",
                           "GITHUB_RUN_ID": "77"})
        with mock.patch.object(dm, "rest_call", return_value=api):
            status, _ = self.main("report-failure")
        self.assertEqual(status, 0)
        self.assertIn("https://github.com/owner/repo/actions/runs/77", api.made[0]["body"])


if __name__ == "__main__":
    unittest.main()
