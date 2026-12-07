#!/usr/bin/env python3
"""Builds the duplicate-headwords test pack of this folder (letters with entries that
share a headword, the es rules) and its index, with the real tools:

    python3 test/fixtures/dictionary_dupes/build_dupes.py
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
# Per letter: how many distinct headwords, and how many entries each has (a
# headword with two parts of speech is two entries and one card).
SHAPES = {
    "a": [2, 1],
    "b": [1, 1, 1],
    "c": [3, 1, 2, 1],
    "d": [1],
    "e": [2, 2, 2, 2, 1],
    "f": [1, 1],
}


def entries() -> list[dict]:
    out = []
    for letter, shape in SHAPES.items():
        for i, copies in enumerate(shape):
            for c in range(copies):
                out.append({"h": f"{letter}{i:04d}",
                            "p": ["noun", "verb", "adj"][c],
                            "s": [{"g": f"meaning {letter}{i} {c}"}]})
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
