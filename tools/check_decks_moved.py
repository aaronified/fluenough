#!/usr/bin/env python3
"""Fail a pull request to decks-live that changes the decks: they have moved.

    git -c core.quotepath=false diff --name-only --no-renames HEAD^1 HEAD \\
        | python3 tools/check_decks_moved.py

Once decks-live takes no more deck changes (wiki/Plan-Decks-Repo-Split.md,
step 7), decks are changed in aaronified/fluenough-decks and mirrored here; a
change made here would stop the mirror. Refused: any change under decks/,
dictionaries/, review-answers/ or docs/review-queue/, the folders the mirror
writes (tools/decks_mirror.py). The freeze pull request, from a branch named
decks-freeze (GITHUB_HEAD_REF, which Actions sets on a pull request), is let
through.

Reads changed paths, one per line, from stdin or a file argument. Exit 0 ok,
1 refused (or no path was given, so that a failed diff never passes), 2 bad
arguments.
"""

from __future__ import annotations

import os
import sys
from pathlib import Path
from typing import Mapping

sys.path.insert(0, str(Path(__file__).resolve().parent))

from decks_mirror import FOLDERS, SOURCE_REPOSITORY  # noqa: E402

FREEZE_BRANCH = "decks-freeze"


def refused(paths: list[str]) -> list[str]:
    """Changed paths that are, or are under, a folder the mirror writes."""
    out = []
    for raw in paths:
        p = raw.strip()
        if len(p) > 1 and p[0] == '"':
            # git quotes odd paths ("decks/\303\251.yaml") unless
            # core.quotepath=false; never let a quote hide a deck path.
            p = p[1:].removesuffix('"')
        if any(p == folder or p.startswith(folder + "/") for folder in FOLDERS):
            out.append(p)
    return out


def main(argv: list[str], env: Mapping[str, str] = os.environ) -> int:
    if len(argv) > 2:
        print(__doc__)
        return 2
    if env.get("GITHUB_HEAD_REF") == FREEZE_BRANCH:
        print(f"The freeze pull request ({FREEZE_BRANCH}): deck changes are allowed.")
        return 0
    try:
        if len(argv) == 2:
            text = Path(argv[1]).read_text(encoding="utf-8")
        else:
            text = sys.stdin.read()
    except OSError as e:
        print(f"cannot read: {e}")
        return 2
    paths = [line for line in text.splitlines() if line.strip()]
    if not paths:
        print("::error::No changed path was given, so nothing was checked; "
              "did the diff fail?")
        return 1
    bad = refused(paths)
    if not bad:
        return 0
    print(f"::error::The decks moved to {SOURCE_REPOSITORY}. Open this pull request "
          f"there: https://github.com/{SOURCE_REPOSITORY}")
    print("A deck change made on decks-live would be overwritten by, or stop, the "
          "mirror. Offending files:")
    for p in bad[:20]:
        print(f"  {p}")
    if len(bad) > 20:
        print(f"  ... and {len(bad) - 20} more")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
