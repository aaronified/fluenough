#!/usr/bin/env python3
"""Builds the big test pack of this folder (5,000 entries over ten letters,
the es rules) and its index, with the real tools:

    python3 test/fixtures/dictionary_big/build_big.py
"""
from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))

import dictionary_build as db  # noqa: E402
import dictionary_index as di  # noqa: E402
import dictionary_lib as dl  # noqa: E402

SOURCES = {"sources": {"wiktionary": {"date": "2026-10-30"},
                       "tatoeba": {"date": "2026-11-28"}}}
LETTERS = "abcdefghij"
PER_LETTER = [1400, 900, 700, 500, 400, 300, 300, 200, 150, 150]


def entries() -> list[dict]:
    out = []
    for letter, count in zip(LETTERS, PER_LETTER):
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
    import json
    idx = di.build_index(HERE)
    (HERE / "index.json").write_text(
        json.dumps(idx, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
