#!/usr/bin/env python3
"""Rebuilds the tiny dictionary packs in this folder with the real pack
builder (tools/dictionary_build.py), from the hand-made entries below.

    python3 test/fixtures/dictionary/build_fixtures.py

`es` has a language that strips marks (niño and nino share a key), forms,
a form that is also a headword (casa), and a form two words share (pies).
`bn` has marks kept in the key, a Latin reading and a second headword
script. Shards are tiny so that a lookup has to choose among several.
"""

from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools"))

import dictionary_build as db  # noqa: E402
import dictionary_lib as dl  # noqa: E402

SOURCES = {"sources": {"wiktionary": {"date": "2026-10-30"},
                       "tatoeba": {"date": "2026-11-28"}}}


def w(h, p, gloss, **kw):
    e = {"h": h, "p": p, "s": [{"g": gloss}]}
    e.update(kw)
    return e


ES = [
    w("niño", "noun", "child; boy", g="m", ipa="niɲo", ph="[ˈni.ɲo]",
      fm=[["niños", ["plural"]], ["niña", ["feminine"]]],
      ety="From Latin ninnus.", rel={"rel": ["pie"]},
      ex=[{"t": "Los niños comen.", "tr": "The children eat.", "s": "t",
           "id": 1, "by": "ana", "tid": 2, "tby": "ben"}]),
    w("nino", "noun", "a made-up word that shares niño's search key"),
    w("pie", "noun", "foot", g="m", fm=[["pies", ["plural"]]]),
    w("piar", "verb", "to chirp; to tweet",
      fm=[["pío", ["first-person", "present", "singular"]],
          ["pies", ["second-person", "singular", "subjunctive"]]]),
    w("casa", "noun", "house; home", g="f", ipa="kasa",
      fm=[["casas", ["plural"]]]),
    w("casar", "verb", "to marry",
      fm=[["casa", ["present", "singular", "third-person"]]]),
    w("agua", "noun", "water", g="f"),
    w("a", "prep", "to; at"),
]
ES[0]["s"][0]["ex"] = [{"t": "El niño juega.", "tr": "The boy plays.",
                        "s": "w"}]
ES[0]["s"][0]["t"] = ["colloquial"]
ES[4]["s"].append({"g": "household", "syn": ["agua"]})

BN = [
    w("বই", "noun", "book", rd="boi", ipa="boi̯", ph="[bɔi̯]"),
    w("বইমেলা", "noun", "book fair", rd="boimela"),
    w("কিতাব", "noun", "book (a scripture)", rd="kitab", hf=["كتاب"]),
]


# Five headwords that start with "cat" and one whose English gloss is "cat":
# a search for cat must show the gloss match among its first hits. Built
# with the es rules into its own folder, which index.json does not list.
PREFIX = [w("cata" + c, "noun", "made-up " + c) for c in "abcde"] + [
    w("gato", "noun", "cat", g="m"),
]


def make(lang: str, entries: list[dict], folder: str | None = None) -> None:
    cfg = dl.load_config(lang)
    cfg["pack"]["shard_entries"] = 3
    cfg["pack"]["index_shard_keys"] = 8
    manifest, report = db.build(cfg, [dict(e) for e in entries], SOURCES,
                                HERE / (folder or lang))
    if report["problems"]:
        raise SystemExit(report["problems"])
    print(lang, manifest["counts"])


if __name__ == "__main__":
    make("es", ES)
    make("bn", BN)
    make("es", PREFIX, "prefix")
