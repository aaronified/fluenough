#!/usr/bin/env python3
"""Fills the README's Research and standards section from assets/citations.yaml.

    python3 tools/readme_citations.py            # rewrite the section
    python3 tools/readme_citations.py --check    # exit 1 if it is stale

The section is the text between `<!-- citations:start -->` and
`<!-- citations:end -->` in README.md: the standards the app follows, then
the research behind its design, in the file's groups and order, each entry
saying whether it has been checked against the publisher. The app's Research
and standards page reads the same file, and tools/test_readme_citations.py
fails when the README and the file disagree (#288, #214).

A group that names a feature in `appliesWhen` is listed here too: the README
describes the project, while the app hides the group until the feature is
visible.

Stdlib and PyYAML only, like the other deck tools.
"""

from __future__ import annotations

import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
CITATIONS = ROOT / "assets" / "citations.yaml"
README = ROOT / "README.md"

START = "<!-- citations:start -->"
END = "<!-- citations:end -->"

CHECKED = "checked against the publisher"
UNCHECKED = "from abstracts, not yet checked"


def entry_line(entry: dict, kind: str) -> str:
    """One bullet: who and when, the title (a link when the file has one),
    where it appeared, and whether it has been checked."""
    title = entry["title"]
    if entry.get("url"):
        title = f"[{title}]({entry['url']})"
    who = entry.get("authors") or entry.get("issuer") or ""
    year = entry.get("year")
    if year:
        who = f"{who} ({year})" if who else f"({year})"
    parts = [part for part in (who, title, entry.get("venue")) if part]
    text = ". ".join(parts)
    state = CHECKED if entry.get("checked") else UNCHECKED
    if kind == "standard":
        return f"- {text}. {entry['line']} *({state})*"
    return f"- {text}. *({state})*"


def block(root: dict) -> str:
    """The Markdown between the markers for the citations file [root]."""
    lines: list[str] = []
    for kind, heading in (("standard", "Standards"), ("research", "Research")):
        groups = [g for g in root["groups"] if g["kind"] == kind]
        if not groups:
            continue
        lines += [f"### {heading}", ""]
        for group in groups:
            if kind == "research":
                lines += [f"**{group['title']}.** {group['line']}", ""]
            lines += [entry_line(e, kind) for e in group["entries"]]
            lines.append("")
    return "\n".join(lines).rstrip("\n")


def fill(readme: str, text: str) -> str:
    """[readme] with [text] between the markers. Raises ValueError when a
    marker is missing."""
    start = readme.find(START)
    end = readme.find(END)
    if start < 0 or end < start:
        raise ValueError(f"README.md needs {START} and {END}, in that order")
    return readme[:start + len(START)] + "\n\n" + text + "\n" + readme[end:]


def build(citations_path: Path = CITATIONS,
          readme_path: Path = README) -> str:
    """The README as it should be."""
    root = yaml.safe_load(citations_path.read_text(encoding="utf-8"))
    with readme_path.open(encoding="utf-8", newline="") as f:
        return fill(f.read(), block(root))


def main(argv: list[str]) -> int:
    args = argv[1:]
    if args not in ([], ["--check"]):
        print("usage: readme_citations.py [--check]", file=sys.stderr)
        return 2
    try:
        text = build()
    except (OSError, ValueError, yaml.YAMLError) as e:
        print(f"error: {e}", file=sys.stderr)
        return 1
    with README.open(encoding="utf-8", newline="") as f:
        current = f.read()
    if text == current:
        return 0
    if args:
        print("error: the README's Research and standards section is stale; "
              "run python3 tools/readme_citations.py", file=sys.stderr)
        return 1
    with README.open("w", encoding="utf-8", newline="") as f:
        f.write(text)
    print("updated the Research and standards section in README.md")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
