#!/usr/bin/env python3
"""Run the dictionary pipeline for one language, step by step, and stop at the
first failing gate (wiki/Plan-Dictionary.md). The orchestrating agent's one
command:

    python3 tools/dictionary_run.py es --work /tmp/dict-work --out /tmp/dict-out

Steps: fetch, convert, normalise, validate (entries), build, validate (pack),
spot-check sheet. `--skip-fetch` reuses the extract already in the work folder.
Writes `<work>/<lang>/run-report.json` with each step's exit code and time. The
agent reads the reports, changes the config only, and runs it again; it never
edits an entry.

Stdlib only.
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import dictionary_lib as dl  # noqa: E402


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--out", required=True, help="the pack goes to <out>/<lang>/")
    ap.add_argument("--skip-fetch", action="store_true")
    ap.add_argument("--input", help="a local kaikki file instead of the URL (tests)")
    ap.add_argument("--tatoeba-dir", help="a local copy of Tatoeba's per_language folder (tests)")
    ap.add_argument("--translations-input", help="a local raw-wiktextract file for the translations step")
    ap.add_argument("--lexemes-input", help="a local file of Wikidata lexeme JSON lines for the lexemes step")
    args = ap.parse_args(argv)
    lang, work, out = args.lang, args.work, args.out
    pack = Path(out) / lang
    cfg = dl.load_config(lang)
    py = [sys.executable, "-I"]
    steps = []
    if not args.skip_fetch:
        fetch = [*py, str(HERE / "dictionary_fetch.py"), lang, "--work", work]
        if args.input:
            fetch += ["--input", args.input]
        if args.tatoeba_dir:
            fetch += ["--tatoeba-dir", args.tatoeba_dir]
        steps.append(("fetch", fetch))
    if "translations" in cfg["sources"]:
        tr = [*py, str(HERE / "dictionary_translations.py"), lang, "--work", work]
        if args.translations_input:
            tr += ["--input", args.translations_input]
        steps.append(("translations", tr))
    if "lexemes" in cfg["sources"]:
        lx = [*py, str(HERE / "dictionary_lexemes.py"), lang, "--work", work]
        if args.lexemes_input:
            lx += ["--input", args.lexemes_input]
        steps.append(("lexemes", lx))
    steps += [
        ("convert", [*py, str(HERE / "dictionary_convert.py"), lang, "--work", work]),
        *([("examples", [*py, str(HERE / "dictionary_examples.py"), lang, "--work", work])]
          if "tatoeba" in cfg["sources"] else []),
        ("normalise", [*py, str(HERE / "dictionary_normalise.py"), lang, "--work", work]),
        ("validate-entries", [*py, str(HERE / "dictionary_validate.py"), lang, "--work", work]),
        ("build", [*py, str(HERE / "dictionary_build.py"), lang, "--work", work, "--out", out]),
        ("validate-pack", [*py, str(HERE / "dictionary_validate.py"), lang, "--pack", str(pack)]),
        ("spotcheck", [*py, str(HERE / "dictionary_index.py"), "spotcheck", lang, "--pack",
                       str(pack), "--out", str(Path(work) / lang / "spotcheck.md")]),
    ]
    report = []
    for name, cmd in steps:
        t = time.time()
        r = subprocess.run(cmd)
        report.append({"step": name, "exit": r.returncode, "seconds": round(time.time() - t, 1)})
        if r.returncode:
            dl.say(f"dictionary_run: {name} failed ({r.returncode}); stopping")
            break
    d = dl.work_dir(work, lang)
    (d / "run-report.json").write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8")
    return 0 if all(s["exit"] == 0 for s in report) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
