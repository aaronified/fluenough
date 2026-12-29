#!/usr/bin/env python3
"""Tests for readme_citations.py: the README's Research and standards section
is the one assets/citations.yaml makes (#288)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))

import readme_citations as rc  # noqa: E402

SAMPLE = yaml.safe_load("""
groups:
  - id: standards
    kind: standard
    title: Standards
    entries:
      - {id: cefr, title: CEFR, issuer: Council of Europe, year: "2001",
         line: Levels., checked: false}
  - id: spacing
    kind: research
    title: Spacing
    line: Spread out.
    entries:
      - {id: a-2006, title: Distributed, authors: "A, B.", year: "2006",
         venue: Journal 1, url: "https://example.org/x", checked: true}
""")


class Block(unittest.TestCase):
    def test_standards_then_research_with_what_was_checked(self) -> None:
        text = rc.block(SAMPLE)
        self.assertEqual(text.split("\n"), [
            "### Standards",
            "",
            "- Council of Europe (2001). CEFR. Levels. "
            "*(from abstracts, not yet checked)*",
            "",
            "### Research",
            "",
            "**Spacing.** Spread out.",
            "",
            "- A, B. (2006). [Distributed](https://example.org/x). Journal 1. "
            "*(checked against the publisher)*",
        ])

    def test_a_missing_marker_is_refused(self) -> None:
        with self.assertRaises(ValueError):
            rc.fill("no markers", "x")


def readme_has_markers(text: str) -> bool:
    """True when [text] carries the citations markers, in order."""
    start = text.find(rc.START)
    return start >= 0 and text.find(rc.END) > start


class Markers(unittest.TestCase):
    def test_markers_are_detected_in_order_only(self) -> None:
        self.assertTrue(readme_has_markers(f"a {rc.START} b {rc.END} c"))
        self.assertFalse(readme_has_markers("no markers"))
        self.assertFalse(readme_has_markers(f"{rc.END} {rc.START}"))


class ReadmeMatchesFile(unittest.TestCase):
    def test_the_readme_lists_what_the_file_does(self) -> None:
        # A decks checkout has its own README without the markers, when the
        # tools are laid over it; the check is for the code repository's README.
        readme = rc.README.read_text(encoding="utf-8")
        if not readme_has_markers(readme):
            self.skipTest("README.md has no citations markers (a decks checkout)")
        self.assertEqual(
            rc.build(), rc.README.read_text(encoding="utf-8"),
            "README.md is stale: run python3 tools/readme_citations.py")


if __name__ == "__main__":
    unittest.main()
