#!/usr/bin/env python3
"""Lay the code checkout's tools over a decks checkout.

Usage:
    python3 tools/lay_tools.py path/to/decks-checkout

Copies tools/, assets/, test/ and lib/ from the code checkout this script
belongs to (the parent of its tools/ folder) over the given decks checkout,
the folders the `main-tools` action lays today. Files are overwritten; files
already in the target that the code checkout does not have are left alone.
__pycache__ folders and .pyc files are not copied.

Refused, with nothing copied, when the target is not a directory, is the code
checkout itself, has a pubspec.yaml (another code checkout) or has no decks/
folder (not a decks checkout): the copy would overwrite what is there. A
missing source folder, or any copy error, also fails.

Exit status: 0 when everything was laid, 1 otherwise (a message on stderr
says what failed), 2 if the arguments are wrong.

Requires only the Python standard library.
"""

import shutil
import sys
from pathlib import Path

FOLDERS = ("tools", "assets", "test", "lib")
IGNORED = shutil.ignore_patterns("__pycache__", "*.pyc")


def lay(source: Path, target: Path) -> None:
    """Copy FOLDERS from source over target. Raises ValueError or OSError."""
    source = source.resolve()
    target = target.resolve()
    if not target.is_dir():
        raise ValueError(f"the target is not a directory: {target}")
    if target == source:
        raise ValueError(f"the target is the code checkout itself: {target}")
    if (target / "pubspec.yaml").exists():
        raise ValueError(
            f"the target has a pubspec.yaml, so it is a code checkout: {target}"
        )
    if not (target / "decks").is_dir():
        raise ValueError(f"the target has no decks/ folder: {target}")
    for name in FOLDERS:
        if not (source / name).is_dir():
            raise ValueError(f"the code checkout has no {name}/ folder: {source}")
    for name in FOLDERS:
        shutil.copytree(
            source / name,
            target / name,
            ignore=IGNORED,
            dirs_exist_ok=True,
        )


def run(source: Path, target: str) -> int:
    """Lay the tools and report. Returns the exit status."""
    try:
        lay(source, Path(target))
    except (ValueError, OSError) as error:
        print(f"lay_tools: failed: {error}", file=sys.stderr)
        return 1
    print(f"lay_tools: laid {', '.join(FOLDERS)} from {source} over {target}")
    return 0


def main(argv: list[str]) -> int:
    if len(argv) != 2 or argv[1] in ("-h", "--help"):
        print(__doc__, file=sys.stderr)
        return 2
    source = Path(__file__).resolve().parent.parent
    return run(source, argv[1])


if __name__ == "__main__":
    sys.exit(main(sys.argv))
