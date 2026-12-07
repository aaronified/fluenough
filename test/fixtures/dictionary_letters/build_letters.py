#!/usr/bin/env python3
"""Builds the many-small-letters test pack of this folder (26 letters of 3 to
14 entries, the es rules) and its index, with the real tools:

    python3 test/fixtures/dictionary_letters/build_letters.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))

import dictionary_build as db  # noqa: E402
import dictionary_index as di  # noqa: E402
import dictionary_lib as dl  # noqa: E402

SOURCES = {"sources": {"wiktionary": {"date": "2026-10-30"},
                       "tatoeba": {"date": "2026-11-28"}}}
LETTERS = "abcdefghijklmnopqrstuvwxyz"
COUNTS = [3, 12, 5, 14, 4, 12, 3, 9, 14, 4, 10, 3, 12, 5, 14, 4, 12, 3, 9, 14,
          4, 10, 3, 12, 5, 14]


def entries() -> list[dict]:
    out = []
    for letter, count in zip(LETTERS, COUNTS):
        for i in range(count):
            out.append({"h": f"{letter}{i:04d}", "p": "noun",
                        "s": [{"g": f"meaning {letter}{i}"}]})
    return out


if __name__ == "__main__":
    cfg = dl.load_config("es")
    manifest, report = db.build(cfg, entries(), SOURCES, HERE / "es")
    if report["problems"]:
        raise SystemExit(report["problems"])
    print(manifest["counts"])
    idx = di.build_index(HERE)
    (HERE / "index.json").write_text(
        json.dumps(idx, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
