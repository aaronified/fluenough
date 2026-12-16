#!/usr/bin/env python3
"""Optional step after fetch: entries from Wikidata lexemes (CC0), each marked
with its source `d` and the lexeme id, for a language whose own Wiktionary
extract is thin or absent.

    python3 tools/dictionary_lexemes.py sux --work /tmp/dict-work
    python3 tools/dictionary_lexemes.py sux --work W --input lexemes-sux.jsonl

Reads the config's `sources.lexemes` block, the language's extract
`<work>/<lang>/wiktionary.jsonl.gz` when there is one (words it already has are
skipped), and Wikidata's `latest-lexemes.json.bz2` (streamed, never kept) or
`--input` (a file of lexeme JSON lines, plain, .gz or .bz2). A lexeme is kept
when it has a lemma in `lemma_code` (the headword's script), a part of speech
the config keeps (a fixed table of Wikidata classes) and at least one English
gloss. Writes `<work>/<lang>/lexemes.jsonl.gz` (kaikki-shaped records with
`src: "d"`, `sr` the lexeme id, `rd` the lemma in `reading_code` when there is
one) and `lexemes-report.json`. Nothing is typed or composed. Stdlib and PyYAML.
"""

from __future__ import annotations

import argparse
import bz2
import gzip
import json
import sys
import urllib.request
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

USER_AGENT = "fluenough-dictionary-tools (open-source, wikidata lexeme reader)"
# Wikidata lexical categories this step takes, to kaikki's part-of-speech names.
CATEGORY = {"Q1084": "noun", "Q24905": "verb", "Q34698": "adj", "Q380057": "adv",
            "Q36224": "pron", "Q4833830": "prep", "Q36484": "conj", "Q83034": "intj",
            "Q63116": "num"}
MAX_SENSES = 8


def _lines(source: str):
    if source.startswith(("http://", "https://")):
        req = urllib.request.Request(source, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            yield from bz2.BZ2File(r)
        return
    p = Path(source)
    opener = {".gz": gzip.open, ".bz2": bz2.open}.get(p.suffix, open)
    with opener(p, "rb") as f:
        yield from f


def read_lexemes(source: str, lemma_code: str):
    needle = f'"{lemma_code}"'.encode()
    for line in _lines(source):
        line = line.strip().rstrip(b",")
        if not line.startswith(b"{") or needle not in line:
            continue
        try:
            d = json.loads(line)
        except ValueError:
            continue
        yield d


def own_words(extract: Path | None) -> set[str]:
    out: set[str] = set()
    # Also the words the translation step took (its file sits beside the extract).
    for f in (extract, extract.with_name("translations.jsonl.gz") if extract else None):
        if not (f and f.is_file()):
            continue
        for rec in dl.read_jsonl_gz(f):
            out.add(dl.nfc(rec.get("word", "")))
            for fm in rec.get("forms") or []:
                if isinstance(fm, dict) and isinstance(fm.get("form"), str):
                    out.add(dl.nfc(fm["form"]))
    return out


def build(cfg: dict, lexemes, have: set[str]) -> tuple[list[dict], dict]:
    lx = cfg["sources"]["lexemes"]
    pos_map = cfg["filters"]["pos"]
    blocker = dl.Blocker(cfg)
    skip: Counter = Counter()
    merged: dict[tuple[str, str], dict] = {}
    n = 0
    for d in lexemes:
        n += 1
        lemma = (d.get("lemmas") or {}).get(lx["lemma_code"], {}).get("value")
        pos = CATEGORY.get(d.get("lexicalCategory"))
        if not lemma or not pos or pos not in pos_map:
            skip["no lemma in the headword script, or class not kept"] += 1
            continue
        word = dl.nfc(lemma.strip())
        if not dl.script_ok(word, cfg) or len(word.split()) > 4:
            skip["headword not wholly in the script"] += 1
            continue
        if word in have:
            skip["already has its own entry or is a form"] += 1
            continue
        glosses = []
        for s in d.get("senses") or []:
            g = ((s.get("glosses") or {}).get("en") or {}).get("value")
            if g and "\u27e6" not in g and g.strip() and g.strip() not in glosses and not blocker.reason(g, "tr"):
                glosses.append(g.strip())
        if not glosses:
            skip["no English gloss (or on the block list)"] += 1
            continue
        key = (word, pos_map[pos])
        rec = merged.get(key)
        if rec is None:
            rec = merged[key] = {"word": word, "pos": pos, "lang_code": cfg["language"], "senses": [],
                                 "src": "d", "sr": d["id"]}
            rc = lx.get("reading_code")
            rd = (d.get("lemmas") or {}).get(rc, {}).get("value") if rc else None
            if rd and rd != word:
                rec["rd"] = rd
        for g in glosses:
            if len(rec["senses"]) < MAX_SENSES and all(g != s["glosses"][0] for s in rec["senses"]):
                rec["senses"].append({"glosses": [g]})
    out = sorted(merged.values(), key=lambda r: (r["word"], r["pos"]))
    return out, {"lexemes_read": n, "entries": len(out), "skipped": dict(skip.most_common())}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--config")
    ap.add_argument("--input", help="a local file of lexeme JSON lines (plain, .gz or .bz2)")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    lx = cfg["sources"].get("lexemes")
    if not lx:
        print(f"{cfg['language']}: the config has no sources.lexemes block", file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    have = own_words(work / "wiktionary.jsonl.gz")
    recs, rep = build(cfg, read_lexemes(args.input or lx["url"], lx["lemma_code"]), have)
    dl.gz_write(work / "lexemes.jsonl.gz", "".join(dl.jdump(r) + "\n" for r in recs).encode("utf-8"))
    rep["measure"] = m.done()
    rep["source"] = {"input": args.input or lx["url"], "lemma_code": lx["lemma_code"]}
    (work / "lexemes-report.json").write_text(json.dumps(rep, indent=1, ensure_ascii=False) + "\n",
                                              encoding="utf-8")
    print(f"lexemes {cfg['language']}: {rep['entries']} entries from {rep['lexemes_read']} lexemes, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
