#!/usr/bin/env python3
"""Reference reader of a dictionary pack (wiki/Dictionary-Pack-Format.md).

    python3 tools/dictionary_pack.py dictionaries/es casa
    python3 tools/dictionary_pack.py dictionaries/es pies --entry

It does exactly what the app's reader will do, in Python: read the small
manifest, find the index shard a key belongs to by binary search on the
shards' first keys, read that one shard, and read an entry's own shard. It
never loads the whole pack. The pack validator uses it to answer the config's
test searches, and the app side is written against this file and the format
page, not against the builder.

Stdlib only.
"""

from __future__ import annotations

import bisect
import gzip
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402


class PackError(Exception):
    pass


class Pack:
    def __init__(self, folder: str | Path) -> None:
        self.folder = Path(folder)
        try:
            self.manifest = json.loads((self.folder / "manifest.json").read_text(encoding="utf-8"))
        except (OSError, ValueError) as e:
            raise PackError(f"{self.folder}: no readable manifest.json ({e})") from e
        if self.manifest.get("format") != dl.FORMAT_VERSION:
            raise PackError(f"format {self.manifest.get('format')!r} is not {dl.FORMAT_VERSION}")
        self._cfg = {"search": self.manifest["search"]}
        self._entry_starts = [s["n"] for s in self.manifest["entries"]]
        self._idx_first = [dl.ukey(s["first"]) for s in self.manifest["index"]]
        self._gl_first = [dl.ukey(s["first"]) for s in self.manifest["gloss"]]
        self._cache: dict[str, list] = {}
        self.shards_read = 0

    # --- files ---

    def _lines(self, name: str) -> list[str]:
        if name not in self._cache:
            if len(self._cache) > 8:
                self._cache.clear()
            with gzip.open(self.folder / name, "rt", encoding="utf-8") as f:
                self._cache[name] = f.read().split("\n")[:-1]
            self.shards_read += 1
        return self._cache[name]

    # --- entries ---

    def entry(self, n: int) -> dict:
        i = bisect.bisect_right(self._entry_starts, n) - 1
        shard = self.manifest["entries"][i]
        if i < 0 or n >= shard["n"] + shard["count"]:
            raise PackError(f"no entry {n}")
        e = json.loads(self._lines(shard["f"])[n - shard["n"]])
        e["id"] = f"{e['h']}#{e['p']}"
        tagsets = self.manifest["tagsets"]
        if "fm" in e:
            e["fm"] = [[f, tagsets[t]] for f, t in e["fm"]]
        return e

    # --- keys ---

    def fold(self, text: str) -> str:
        return dl.fold(text, self._cfg)

    def _rows(self, shards: list[dict], firsts: list[str], key: str, prefix: bool):
        """Index rows whose key equals [key], or starts with it."""
        i = max(0, bisect.bisect_right(firsts, dl.ukey(key)) - 1)
        while i < len(shards):
            for line in self._lines(shards[i]["f"]):
                row = line.split("\t")
                if dl.ukey(row[0]) < dl.ukey(key):
                    continue
                if row[0] == key or (prefix and row[0].startswith(key)):
                    yield row
                else:
                    return
            i += 1

    @staticmethod
    def _ints(text: str) -> list[int]:
        return [int(x) for x in text.split(",")] if text else []

    def lookup(self, query: str) -> list[dict]:
        """Entries whose headword or a form folds to the query: [{n, via}],
        headwords first, then forms (via `f`)."""
        key = self.fold(query.strip())
        out = []
        for row in self._rows(self.manifest["index"], self._idx_first, key, False):
            if row[0] != key:
                break
            out += [{"n": n, "via": "h", "key": key} for n in self._ints(row[1])]
            out += [{"n": n, "via": "f", "key": key} for n in self._ints(row[2])]
        return sorted(out, key=lambda r: r["via"] != "h")

    def prefix(self, query: str, limit: int = 20) -> list[dict]:
        key = self.fold(query.strip())
        out = []
        for row in self._rows(self.manifest["index"], self._idx_first, key, True):
            for n in self._ints(row[1]):
                out.append({"n": n, "via": "h", "key": row[0]})
            if len(out) >= limit:
                break
        return out[:limit]

    def gloss(self, word: str) -> list[dict]:
        """Entries whose first senses' English glosses hold [word], best first."""
        key = dl.fold(word.strip(), dl.english_fold_cfg(self._cfg))
        for row in self._rows(self.manifest["gloss"], self._gl_first, key, False):
            if row[0] == key:
                return [{"n": n, "via": "g", "key": key} for n in self._ints(row[1])]
            break
        return []

    def search(self, query: str, limit: int = 20) -> list[dict]:
        seen: set[tuple] = set()
        out: list[dict] = []
        for group in (self.lookup(query), self.prefix(query, limit), self.gloss(query)):
            for r in group:
                if (r["n"], r["via"]) not in seen:
                    seen.add((r["n"], r["via"]))
                    out.append(r)
        return out[:limit]

    def form_row(self, e: dict, key: str) -> list | None:
        """The row of [e]'s forms table a form key lands on."""
        for form, tags in e.get("fm", []):
            if self.fold(form) == key:
                return [form, tags]
        return None


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__)
        return 2
    pack = Pack(argv[0])
    for r in pack.search(argv[1]):
        e = pack.entry(r["n"])
        line = f"{r['via']} {e['id']}  {e['s'][0]['g'][:70]}"
        if r["via"] == "f":
            line += f"   (form {pack.form_row(e, r['key'])})"
        print(line)
        if "--entry" in argv:
            print(json.dumps(e, ensure_ascii=False, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
