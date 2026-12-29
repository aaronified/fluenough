#!/usr/bin/env python3
"""Mirror the decks of aaronified/fluenough-decks onto this repository's decks-live.

Usage:
    python3 tools/decks_mirror.py mirror [--source URL] [--dest URL]
    python3 tools/decks_mirror.py report-failure

Installed apps older than the new address keep reading decks-live, so a
workflow (.github/workflows/decks-mirror.yml) copies the new repository's
decks there (wiki/Plan-Decks-Repo-Split.md, "The mirror"). `mirror` replaces
decks/, dictionaries/, review-answers/ and docs/review-queue/ on decks-live
with those of the new repository's main, in one commit that names the source
commit. It moves git trees, never checked-out files, so no line-ending rule
can change a byte, and it works in temporary repositories of its own.

It does nothing:
  - while MIRROR_UNTIL is empty: no repository is even read;
  - after MIRROR_UNTIL, once decks-live holds FROZEN.md;
  - when the newest mirror commit already names the source's main;
  - when a file does not match its index yet (the index is written after a
    merge), unless the new main has had unmirrored changes for 24 hours,
    which fails the run.

It fails, and changes nothing:
  - after MIRROR_UNTIL while decks-live has no FROZEN.md;
  - when one of the four folders on decks-live differs from what the last
    mirror commit wrote (before the first one: from MIRROR_SEED; a
    MIRROR_SEED later than the last mirror commit wins);
  - when either index is missing or of an unknown format;
  - when more files than the limit would be deleted;
  - when a git step fails, the push among them.

Environment of `mirror`:
    MIRROR_UNTIL          last day (UTC) the mirror runs, YYYY-MM-DD
    MIRROR_SEED           full id of a commit of decks-live (see above)
    MIRROR_MAX_DELETIONS  most files one run may delete (default 1500)
    MIRROR_TOKEN          token that may push to decks-live (ADMIN_TOKEN)
    GITHUB_REPOSITORY     the destination repository, unless --dest is given

`report-failure` opens an issue in GITHUB_REPOSITORY, with GITHUB_TOKEN,
unless one is already open.

Exit status: 0 mirrored or nothing to do, 1 failed, 2 bad arguments.

Requires only the Python standard library and git.
"""

from __future__ import annotations

import argparse
import base64
import datetime
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Iterator, Mapping

SOURCE_REPOSITORY = "aaronified/fluenough-decks"
SOURCE_URL = f"https://github.com/{SOURCE_REPOSITORY}.git"
DEST_BRANCH = "decks-live"
FOLDERS = ("decks", "dictionaries", "review-answers", "docs/review-queue")
SUBJECT = f"Mirror {SOURCE_REPOSITORY}@"
SUBJECT_PATTERN = re.compile(re.escape(SUBJECT) + r"([0-9a-f]{40})\Z")
COMMIT_ID = re.compile(r"[0-9a-f]{40}\Z")
DAY = re.compile(r"\d{4}-\d{2}-\d{2}\Z")
FROZEN = "FROZEN.md"
# Each index, the key that names its format (1 is the only one known), and
# what its entries' paths are relative to.
INDEXES = (
    ("decks/index.json", "version", ""),
    ("dictionaries/index.json", "format", "dictionaries/"),
)
# The largest language folder has 1,117 files (2026-12-27).
MAX_DELETIONS = 1500
STALE_SECONDS = 24 * 3600
ISSUE_TITLE = "The decks mirror is failing"
IDENTITY = {
    "GIT_AUTHOR_NAME": "github-actions[bot]",
    "GIT_AUTHOR_EMAIL": "41898282+github-actions[bot]@users.noreply.github.com",
    "GIT_COMMITTER_NAME": "github-actions[bot]",
    "GIT_COMMITTER_EMAIL": "41898282+github-actions[bot]@users.noreply.github.com",
}

# A tree entry: (mode, type, object id).
Entry = tuple[str, str, str]


class MirrorError(Exception):
    """The run failed; nothing was pushed."""


@dataclass
class Settings:
    until: str
    seed: str
    dest: str
    source: str = SOURCE_URL
    max_deletions: int = MAX_DELETIONS
    token: str = ""


def git_env(base: Mapping[str, str], dest: str, token: str) -> dict[str, str]:
    """The environment git runs in: the bot's identity, no prompts and, for an
    https destination, [token] as a header for that address only. The token
    reaches git through the environment, never its arguments."""
    env = dict(base)
    env.update(IDENTITY)
    env["GIT_TERMINAL_PROMPT"] = "0"
    if token and dest.startswith("https://"):
        number = int(env.get("GIT_CONFIG_COUNT") or "0")
        basic = base64.b64encode(f"x-access-token:{token}".encode()).decode()
        env[f"GIT_CONFIG_KEY_{number}"] = f"http.{dest}.extraheader"
        env[f"GIT_CONFIG_VALUE_{number}"] = f"AUTHORIZATION: basic {basic}"
        env["GIT_CONFIG_COUNT"] = str(number + 1)
    return env


class Git:
    """One bare repository of the run."""

    def __init__(self, path: Path, env: dict[str, str]) -> None:
        self.path, self.env = path, env

    @classmethod
    def init(cls, path: Path, env: dict[str, str]) -> "Git":
        made = subprocess.run(["git", "init", "--bare", "--quiet", str(path)],
                              capture_output=True, env=env, check=False)
        if made.returncode != 0:
            raise MirrorError(f"git init failed: {made.stderr.decode(errors='replace').strip()}")
        return cls(path, env)

    def command(self, *args: str) -> list[str]:
        # No background clean-up: the repository is temporary.
        return ["git", "-c", "gc.auto=0", "-c", "maintenance.auto=false",
                "-C", str(self.path), *args]

    def run(self, *args: str, data: bytes | None = None) -> bytes:
        done = subprocess.run(self.command(*args), input=data,
                              capture_output=True, env=self.env, check=False)
        if done.returncode != 0:
            raise MirrorError(f"git {args[0]} failed: "
                              f"{done.stderr.decode(errors='replace').strip()}")
        return done.stdout

    def text(self, *args: str, data: bytes | None = None) -> str:
        return self.run(*args, data=data).decode("utf-8", "surrogateescape").strip()

    def is_ancestor(self, older: str, newer: str) -> bool:
        done = subprocess.run(self.command("merge-base", "--is-ancestor", older, newer),
                              capture_output=True, env=self.env, check=False)
        return done.returncode == 0

    def ls_tree(self, *args: str) -> list[tuple[list[str], str]]:
        """`git ls-tree -z` as (the fields before the tab, the path) pairs."""
        out = self.run("ls-tree", "-z", *args).decode("utf-8", "surrogateescape")
        rows = []
        for record in out.split("\0"):
            if record:
                meta, _, path = record.partition("\t")
                rows.append((meta.split(), path))
        return rows

    def entry(self, commit: str, path: str) -> Entry | None:
        """What [commit] holds at [path], or None. Reads trees only."""
        for meta, name in self.ls_tree(commit, "--", path):
            if name == path:
                return meta[0], meta[1], meta[2]
        return None


def parse_day(text: str) -> datetime.date:
    try:
        if not DAY.match(text):
            raise ValueError
        return datetime.date.fromisoformat(text)
    except ValueError:
        raise MirrorError(f"MIRROR_UNTIL must be a date, YYYY-MM-DD, or empty: {text!r}") from None


def fetch_dest(path: Path, dest: str, env: dict[str, str]) -> tuple[Git, str]:
    """decks-live with its history but no file contents, and its tip."""
    git = Git.init(path, env)
    git.run("remote", "add", "dest", dest)
    git.run("fetch", "--quiet", "--no-tags", "--filter=blob:none", "dest",
            f"+refs/heads/{DEST_BRANCH}:refs/mirror/dest")
    return git, git.text("rev-parse", "refs/mirror/dest")


def last_mirror(git: Git, tip: str) -> tuple[str, str] | None:
    """The newest mirror commit on decks-live and the source commit it names."""
    for line in git.text("log", "--first-parent", "--format=%H %s", tip).splitlines():
        commit, _, subject = line.partition(" ")
        found = SUBJECT_PATTERN.match(subject)
        if found:
            return commit, found.group(1)
    return None


def reference_commit(git: Git, tip: str, seed: str,
                     last: tuple[str, str] | None) -> str:
    """The commit whose four folders decks-live must still hold."""
    if seed:
        if not COMMIT_ID.match(seed):
            raise MirrorError(f"MIRROR_SEED must be a full 40-character commit id: {seed!r}")
        if not git.is_ancestor(seed, tip):
            raise MirrorError(f"MIRROR_SEED {seed} is not a commit of {DEST_BRANCH}")
    if last is None:
        if not seed:
            raise MirrorError(
                f"{DEST_BRANCH} has no mirror commit yet: MIRROR_SEED must name the "
                f"{DEST_BRANCH} commit the new repository was started from")
        return seed
    # A later seed wins, for a restart after going back.
    if seed and git.is_ancestor(last[0], seed):
        return seed
    return last[0]


def remote_head(git: Git, url: str) -> str:
    for line in git.text("ls-remote", url, "refs/heads/main").splitlines():
        commit, _, ref = line.partition("\t")
        if ref == "refs/heads/main":
            return commit
    raise MirrorError(f"{url} has no main branch")


def fetch_source(path: Path, url: str, env: dict[str, str]) -> tuple[Git, str]:
    """The new repository's main alone, without history, and its commit."""
    git = Git.init(path, env)
    git.run("fetch", "--quiet", "--no-tags", "--depth=1", url,
            "+refs/heads/main:refs/mirror/source")
    return git, git.text("rev-parse", "refs/mirror/source")


def read_index(source: Git, head: str, path: str, key: str) -> dict:
    if source.entry(head, path) is None:
        raise MirrorError(f"{path} is missing from the new repository")
    try:
        data = json.loads(source.run("cat-file", "blob", f"{head}:{path}"))
    except ValueError as error:
        raise MirrorError(f"{path} has an unknown format: not JSON ({error})") from error
    if not isinstance(data, dict) or type(data.get(key)) is not int or data[key] != 1:
        raise MirrorError(f"{path} has an unknown format: want \"{key}\": 1")
    return data


def listed_files(data: object, base: str, index: str) -> Iterator[tuple[str, int | None, str]]:
    """Every entry with a path and a sha256, wherever it sits in the index:
    decks, shared files, media, fonts and dictionary packs alike."""
    stack = [data]
    while stack:
        node = stack.pop()
        if isinstance(node, list):
            stack.extend(node)
        elif isinstance(node, dict):
            stack.extend(node.values())
            if "path" not in node or "sha256" not in node:
                continue
            path, sha = node["path"], node["sha256"]
            size = node.get("size", node.get("bytes"))
            if not isinstance(path, str) or not isinstance(sha, str) \
                    or (size is not None and type(size) is not int):
                raise MirrorError(f"{index} has an unknown format: a bad file entry {path!r}")
            yield base + path, size, sha.lower()


def mismatches(source: Git, head: str,
               expected: list[tuple[str, int | None, str]]) -> list[str]:
    """The listed files the source does not hold with that size and hash."""
    held = {}
    for meta, path in source.ls_tree("-r", "-l", head, "--", "decks", "dictionaries"):
        if meta[1] == "blob":
            held[path] = (meta[2], int(meta[3]))
    problems = []
    hashes: dict[str, str] = {}
    reader = subprocess.Popen(source.command("cat-file", "--batch"), env=source.env,
                              stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    try:
        for path, size, sha in expected:
            if path not in held:
                problems.append(f"{path}: missing")
                continue
            blob, length = held[path]
            if size is not None and size != length:
                problems.append(f"{path}: {length} bytes, the index says {size}")
                continue
            if blob not in hashes:
                reader.stdin.write(f"{blob}\n".encode())
                reader.stdin.flush()
                header = reader.stdout.readline().split()
                if len(header) != 3:
                    raise MirrorError(f"git cat-file could not read {path}")
                content = reader.stdout.read(int(header[2]) + 1)[:-1]
                hashes[blob] = hashlib.sha256(content).hexdigest()
            if hashes[blob] != sha:
                problems.append(f"{path}: the hash differs")
    finally:
        reader.stdin.close()
        reader.stdout.close()
        reader.wait()
    return sorted(problems)


def unmirrored_seconds(path: Path, url: str, env: dict[str, str], mirrored: str,
                       head: str, now: float) -> float:
    """How long the source's main has held a commit after [mirrored], in
    seconds; 0 if it holds none. Fetches commits only."""
    made = subprocess.run(
        ["git", "clone", "--quiet", "--bare", "--single-branch", "--branch", "main",
         "--filter=tree:0", "--no-tags", url, str(path)],
        capture_output=True, env=env, check=False)
    if made.returncode != 0:
        raise MirrorError(f"git clone failed: {made.stderr.decode(errors='replace').strip()}")
    times = []
    for line in Git(path, env).text("log", "--first-parent", "--format=%H %ct", head).splitlines():
        commit, _, committed = line.partition(" ")
        if commit == mirrored:
            return now - min(times) if times else 0
        times.append(int(committed))
    raise MirrorError(f"the new repository's main no longer holds {mirrored} (the commit "
                      f"last mirrored, or MIRROR_SEED): its history was rewritten")


def file_names(git: Git, commit: str) -> set[str]:
    return {path for _, path in git.ls_tree("-r", commit, "--", *FOLDERS)}


def make_tree(git: Git, entries: dict[str, Entry]) -> str:
    data = b"".join(
        f"{mode} {kind} {oid}\t{name}\0".encode("utf-8", "surrogateescape")
        for name, (mode, kind, oid) in entries.items())
    # --missing: decks-live's file contents are not fetched, only named.
    return git.text("mktree", "--missing", "-z", data=data)


def with_entry(git: Git, tree: str | None, parts: list[str], entry: Entry | None) -> str:
    """[tree] with [entry] at [parts]; None removes it, and a folder left empty."""
    entries = {} if tree is None else {
        name: (meta[0], meta[1], meta[2]) for meta, name in git.ls_tree(tree)}
    name = parts[0]
    if len(parts) > 1:
        child = entries.get(name)
        if child is not None and child[1] != "tree":
            raise MirrorError(f"{name} on {DEST_BRANCH} is not a folder")
        sub = with_entry(git, None if child is None else child[2], parts[1:], entry)
        entry = ("040000", "tree", sub) if git.ls_tree(sub) else None
    if entry is None:
        entries.pop(name, None)
    else:
        entries[name] = entry
    return make_tree(git, entries)


def mirror(settings: Settings, today: datetime.date, now: float) -> str:
    """One run. Returns what happened; raises [MirrorError] on a failure,
    with nothing pushed."""
    until = settings.until.strip()
    if not until:
        return "Nothing to do: MIRROR_UNTIL is empty."
    last_day = parse_day(until)
    env = git_env(os.environ, settings.dest, settings.token)
    with tempfile.TemporaryDirectory() as scratch:
        work = Path(scratch)
        dest, tip = fetch_dest(work / "dest.git", settings.dest, env)
        if today > last_day:
            if dest.entry(tip, FROZEN) is not None:
                return (f"Nothing to do: MIRROR_UNTIL ({until}) has passed and "
                        f"{DEST_BRANCH} is frozen.")
            raise MirrorError(
                f"MIRROR_UNTIL ({until}) has passed and {DEST_BRANCH} has no {FROZEN}: "
                f"apps on the old address would stop getting decks with no notice. "
                f"Freeze it, or move MIRROR_UNTIL.")

        last = last_mirror(dest, tip)
        seed = settings.seed.strip()
        reference = reference_commit(dest, tip, seed, last)
        changed = [folder for folder in FOLDERS
                   if dest.entry(tip, folder) != dest.entry(reference, folder)]
        if changed:
            raise MirrorError(
                f"{DEST_BRANCH} differs from {reference} in {', '.join(changed)}: "
                f"the mirror would overwrite that change. Carry it into "
                f"{SOURCE_REPOSITORY}, then set MIRROR_SEED to the {DEST_BRANCH} "
                f"commit that was carried over.")

        head = remote_head(dest, settings.source)
        if last is not None and last[1] == head:
            return f"Nothing to do: {DEST_BRANCH} already mirrors {head}."
        source, head = fetch_source(work / "source.git", settings.source, env)

        expected = []
        for path, key, base in INDEXES:
            expected += listed_files(read_index(source, head, path, key), base, path)
        entries = {folder: source.entry(head, folder) for folder in FOLDERS}
        for folder, entry in entries.items():
            if entry is not None and entry[1] != "tree":
                raise MirrorError(f"{folder} in the new repository is not a folder")

        deleted = len(file_names(dest, tip) - file_names(source, head))
        if deleted > settings.max_deletions:
            raise MirrorError(
                f"this run would delete {deleted} files, more than the limit of "
                f"{settings.max_deletions}. If that is right, run the mirror by hand "
                f"with a higher limit.")

        problems = mismatches(source, head, expected)
        if problems:
            summary = (f"{len(problems)} files do not match their index at {head}: "
                       f"{'; '.join(problems[:5])}")
            mirrored = last[1] if last is not None else seed
            waited = unmirrored_seconds(work / "history.git", settings.source, env,
                                        mirrored, head, now)
            if waited > STALE_SECONDS:
                raise MirrorError(
                    f"{summary}. The new repository's main has had changes for "
                    f"{waited / 3600:.0f} hours that could not be mirrored.")
            return f"Waiting for the index, nothing mirrored: {summary}"

        # The source's objects, for the new commit and the push.
        (dest.path / "objects" / "info" / "alternates").write_text(
            f"{source.path / 'objects'}\n", encoding="utf-8")
        tree = dest.text("rev-parse", f"{tip}^{{tree}}")
        for folder in FOLDERS:
            tree = with_entry(dest, tree, folder.split("/"), entries[folder])
        commit = dest.text("commit-tree", tree, "-p", tip, "-m", f"{SUBJECT}{head}")
        # Never forced: refused if decks-live moved since it was read.
        dest.run("push", "--quiet", "dest", f"{commit}:refs/heads/{DEST_BRANCH}")
        return f"Mirrored {head} to {DEST_BRANCH} as {commit} ({deleted} files deleted)."


# A GitHub REST call: (method, path, body) to (status, parsed JSON).
Call = Callable[[str, str, "dict | None"], tuple[int, object]]


def rest_call(token: str) -> Call:
    def call(method: str, path: str, body: dict | None) -> tuple[int, object]:
        request = urllib.request.Request(
            f"https://api.github.com{path}",
            data=None if body is None else json.dumps(body).encode("utf-8"),
            method=method,
            headers={
                "Authorization": f"Bearer {token}",
                "Accept": "application/vnd.github+json",
                "Content-Type": "application/json",
                "X-GitHub-Api-Version": "2022-11-28",
            })
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return response.status, json.loads(response.read() or b"null")
        except urllib.error.HTTPError as error:
            return error.code, None
    return call


def report_failure(call: Call, repository: str, run_url: str) -> str:
    """Opens the failure issue in [repository] unless one is open already."""
    page = 1
    while True:
        status, found = call(
            "GET", f"/repos/{repository}/issues?state=open&per_page=100&page={page}", None)
        if status != 200 or not isinstance(found, list):
            raise MirrorError(f"listing the open issues failed: {status}")
        for issue in found:
            # The issues address lists pull requests too.
            if "pull_request" not in issue and issue.get("title") == ISSUE_TITLE:
                return f"An issue is already open: #{issue.get('number')}."
        if len(found) < 100:
            break
        page += 1
    status, made = call("POST", f"/repos/{repository}/issues", {
        "title": ISSUE_TITLE,
        "body": (
            f"A run of the decks mirror failed: {run_url}\n\n"
            f"Until a run succeeds, apps that still read `{DEST_BRANCH}` get no new "
            f"decks. The run's log says why; what each refusal means is in "
            f"[Plan-Decks-Repo-Split](https://github.com/{repository}/wiki/"
            f"Plan-Decks-Repo-Split#the-mirror).\n\n"
            f"No second issue is opened while this one is open: close it once a run "
            f"succeeds."),
    })
    if status != 201 or not isinstance(made, dict):
        raise MirrorError(f"opening the issue failed: {status}")
    return f"Opened issue #{made.get('number')}."


def settings_from(env: Mapping[str, str], source: str | None, dest: str | None) -> Settings:
    limit = env.get("MIRROR_MAX_DELETIONS", "").strip()
    if limit and not limit.isdigit():
        raise MirrorError(f"MIRROR_MAX_DELETIONS must be a whole number: {limit!r}")
    if dest is None:
        repository = env.get("GITHUB_REPOSITORY", "")
        dest = f"https://github.com/{repository}.git" if repository else ""
    return Settings(
        until=env.get("MIRROR_UNTIL", ""),
        seed=env.get("MIRROR_SEED", ""),
        dest=dest,
        source=source or SOURCE_URL,
        max_deletions=int(limit) if limit else MAX_DELETIONS,
        token=env.get("MIRROR_TOKEN", ""),
    )


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Mirror the decks to decks-live.")
    commands = parser.add_subparsers(dest="command", required=True)
    run = commands.add_parser("mirror")
    run.add_argument("--source", help=f"default: {SOURCE_URL}")
    run.add_argument("--dest", help="default: GITHUB_REPOSITORY on github.com")
    commands.add_parser("report-failure")
    try:
        args = parser.parse_args(argv[1:])
    except SystemExit as stop:
        return 0 if stop.code == 0 else 2
    try:
        if args.command == "report-failure":
            repository = os.environ.get("GITHUB_REPOSITORY", "")
            token = os.environ.get("GITHUB_TOKEN", "")
            if not repository or not token:
                raise MirrorError("GITHUB_REPOSITORY and GITHUB_TOKEN are needed")
            run_url = (f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/"
                       f"{repository}/actions/runs/{os.environ.get('GITHUB_RUN_ID', '')}")
            outcome = report_failure(rest_call(token), repository, run_url)
        else:
            settings = settings_from(os.environ, args.source, args.dest)
            if settings.until.strip() and not settings.dest:
                raise MirrorError("GITHUB_REPOSITORY or --dest is needed")
            today = datetime.datetime.now(datetime.timezone.utc).date()
            outcome = mirror(settings, today, time.time())
    except (MirrorError, OSError) as error:
        message = str(error).replace("\n", " ")
        print(f"::error::decks_mirror: {message}")
        return 1
    print(f"decks_mirror: {outcome}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
