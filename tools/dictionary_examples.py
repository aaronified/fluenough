#!/usr/bin/env python3
"""Step 2b of the dictionary pipeline: example sentences from Tatoeba, linked
to entries by the words they hold (wiki/Dictionary-Pack-Format.md, stage 2).

    python3 tools/dictionary_examples.py es --work /tmp/dict-work

Reads `<work>/<lang>/entries.jsonl.gz` (from `dictionary_convert.py`) and
`<work>/<lang>/tatoeba.jsonl.gz` (from `dictionary_fetch.py --source tatoeba`);
writes `<work>/<lang>/entries-examples.jsonl.gz` and `examples-report.json`.

How a sentence finds an entry. The sentence is cut into lower-case words. Each
word, and each run of up to `max_ngram` words, is looked up exactly (lower
case, accents kept) in two tables built from the entries: the headwords, and
the rows of the forms tables. A headword match wins over a form match: `casa`
in a sentence is the noun `casa`, not a form of the verb `casar` (without a
part-of-speech tagger the other reading cannot be told apart, so precision is
chosen over recall). Only a word with no exact match at all is looked up again
by the search key (accents folded), for sentences written without accents.
A sentence says nothing about which sense it shows, so Tatoeba examples are an
entry-level list `ex`, after the examples Wiktionary gave the senses.

Which sentences. Short and common first: a sentence's score is its distance
from `ideal_words` words, plus two for every word that is rare in Tatoeba's own
sentences of the language; the best `max_per_entry` per entry are kept, ties by
sentence id, so the same input gives the same output. Only pairs with an English
translation are ever read. Each example keeps both sentences' ids and authors
(`id`, `by`, `tid`, `tby`): Tatoeba is CC BY 2.0 FR and the credit is part of
the licence.

Nothing is written or translated here. Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
import unicodedata
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

RARE_BELOW = 3


def words(text: str) -> list[str]:
    """The lower-case words of [text]: runs of letters and of the combining
    marks that belong to them. In the Indic scripts the vowel signs, the virama
    and the nukta are marks (categories Mc and Mn, which `\\w` does not match),
    so a letters-only pattern would cut a Bengali word at every sign; a mark
    with no letter before it ends nothing and starts nothing."""
    out: list[str] = []
    cur: list[str] = []
    for c in dl.nfc(text).lower():
        cat = unicodedata.category(c)
        if cat[0] == "L" or (cat[0] == "M" and cur):
            cur.append(c)
        elif cur:
            out.append("".join(cur))
            cur = []
    if cur:
        out.append("".join(cur))
    return out


class Linker:
    """The entries' words, in the two tables the sentences are looked up in."""

    def __init__(self, cfg: dict, entries: list[dict]) -> None:
        self.cfg = cfg
        self.max_ngram = cfg["examples"]["tatoeba"]["max_ngram"]
        self.head: dict[str, list[int]] = {}
        self.form: dict[str, list[int]] = {}
        self.head_f: dict[str, list[int]] = {}
        self.form_f: dict[str, list[int]] = {}
        for i, e in enumerate(entries):
            for text in [e["h"]] + list(e.get("hf", [])):
                self._add(self.head, self.head_f, text, i)
            for f, _ in e.get("fm", []):
                self._add(self.form, self.form_f, f, i)

    def _add(self, exact: dict, folded: dict, text: str, i: int) -> None:
        ws = words(text)
        if not ws or len(ws) > self.max_ngram:
            return
        key = " ".join(ws)
        lst = exact.setdefault(key, [])
        if i not in lst:
            lst.append(i)
        fkey = dl.fold(key, self.cfg)
        lst = folded.setdefault(fkey, [])
        if i not in lst:
            lst.append(i)

    def hits(self, ws: list[str]) -> dict[int, int]:
        """Entry index to how it matched (0 exact, 1 by the folded key) for
        every word and run of words of the sentence."""
        out: dict[int, int] = {}
        n = len(ws)
        for a in range(n):
            for b in range(a + 1, min(n, a + self.max_ngram) + 1):
                key = " ".join(ws[a:b])
                found = self.head.get(key)
                if found is None:
                    found = self.form.get(key)
                how = 0
                if found is None and b == a + 1:
                    fk = dl.fold(key, self.cfg)
                    found = self.head_f.get(fk)
                    if found is None:
                        found = self.form_f.get(fk)
                    how = 1
                for i in found or ():
                    if i not in out or how < out[i]:
                        out[i] = how
        return out


def link(cfg: dict, entries: list[dict], pairs) -> dict:
    ex = cfg["examples"]["tatoeba"]
    pairs = list(pairs)
    freq: Counter[str] = Counter()
    toks: list[list[str]] = []
    for p in pairs:
        ws = words(p["t"])
        toks.append(ws)
        freq.update(ws)
    linker = Linker(cfg, entries)
    cap = ex["max_per_entry"]
    best: dict[int, list[tuple]] = {}
    usable = linked = 0
    for p, ws in zip(pairs, toks):
        if not ex["min_words"] <= len(ws) <= ex["max_words"]:
            continue
        usable += 1
        rare = sum(1 for w in ws if freq[w] < RARE_BELOW)
        base = abs(len(ws) - ex["ideal_words"]) + 2 * rare
        found = linker.hits(ws)
        if found:
            linked += 1
        for i, how in found.items():
            score = base + 3 * how
            lst = best.setdefault(i, [])
            if any(x[2]["t"] == p["t"] for x in lst):
                continue
            lst.append((score, p["id"], p))
            lst.sort(key=lambda x: (x[0], x[1]))
            del lst[cap:]
    n_with = 0
    for i, lst in best.items():
        entries[i]["ex"] = []
        for _, _, p in lst:
            e = {"t": p["t"], "tr": p["tr"], "s": "t", "id": p["id"]}
            if "by" in p:
                e["by"] = p["by"]
            e["tid"] = p["tid"]
            if "tby" in p:
                e["tby"] = p["tby"]
            entries[i]["ex"].append(e)
        n_with += 1
    per = Counter(len(v) for v in best.values())
    sense_ex = sum(1 for e in entries if any("ex" in s for s in e["s"]))
    any_ex = sum(1 for e in entries if "ex" in e or any("ex" in s for s in e["s"]))
    return {"pairs_read": len(pairs), "pairs_in_length_range": usable,
            "pairs_linked_to_an_entry": linked,
            "entries": len(entries), "entries_with_tatoeba_examples": n_with,
            "entries_with_a_wiktionary_sense_example": sense_ex,
            "entries_with_any_example": any_ex,
            "share_entries_with_any_example": round(any_ex / len(entries), 4) if entries else 0,
            "entries_by_number_of_tatoeba_examples": dict(sorted(per.items())),
            "mean_log2_sentence_words": round(
                sum(math.log2(max(1, len(w))) for w in toks) / max(1, len(toks)), 2)}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--config")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    if "tatoeba" not in cfg["sources"]:
        print("this language's config has no tatoeba source", file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    entries = list(dl.read_jsonl_gz(work / "entries.jsonl.gz"))
    stats = link(cfg, entries, dl.read_jsonl_gz(work / "tatoeba.jsonl.gz"))
    dl.gz_write(work / "entries-examples.jsonl.gz",
                "".join(dl.jdump(e) + "\n" for e in entries).encode("utf-8"))
    report = {"stats": stats, "measure": m.done()}
    (work / "examples-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"examples {cfg['language']}: {stats}, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
