#!/usr/bin/env python3
"""Step 6 of the dictionary pipeline: the index of the packs, the native
reviewer's spot-check sheet, and the "is a rebuild wanted" test
(wiki/Plan-Dictionary.md, wiki/Dictionary-Pack-Format.md).

    python3 tools/dictionary_index.py index --root dictionaries
    python3 tools/dictionary_index.py spotcheck es --pack dictionaries/es --out sheet.md
    python3 tools/dictionary_index.py stale es --root dictionaries      # exit 0: rebuild wanted

`index` writes `<root>/index.json` from the manifests of the pack folders under
`<root>` (one folder per language). It lists, per language, the name, version
(the source dump's date), state, entry and form counts, licence, `min_app`, the
sources' dump dates, the size, and every file with its size and sha256, so a
downloader verifies each file. The same packs give the same bytes: nothing in
it is a build time.

`spotcheck` writes the sheet a native reviewer reads: a seeded random sample of
entries (default 50), each with its source page link, so the same pack gives
the same sample.

`stale` asks kaikki.org whether the source dump is newer than the pack's
version; an unchanged language is not rebuilt.

Stdlib only.
"""

from __future__ import annotations

import argparse
import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402
import dictionary_pack as dp  # noqa: E402


def pack_entry(folder: Path, rel: str) -> dict:
    m = json.loads((folder / "manifest.json").read_text(encoding="utf-8"))
    files = [{"path": f"{rel}/manifest.json", "bytes": (folder / "manifest.json").stat().st_size,
              "sha256": dl.sha256_file(folder / "manifest.json")}]
    for part in ("entries", "index", "gloss"):
        for s in m[part]:
            files.append({"path": f"{rel}/{s['f']}", "bytes": s["bytes"], "sha256": s["sha256"]})
    for extra in ("NOTICE.md", "LICENSE.txt"):
        p = folder / extra
        files.append({"path": f"{rel}/{extra}", "bytes": p.stat().st_size, "sha256": dl.sha256_file(p)})
    return {
        "name": m["name"], "version": m["version"], "state": m["state"], "reviewed": m["reviewed"],
        "words": m["counts"]["entries"], "forms": m["counts"]["forms"],
        "licence": m["licence"], "licence_url": m["licence_url"], "min_app": m["min_app"],
        "sources": {c: {"name": s["name"], "licence": s["licence"], "dump": s.get("dump")}
                    for c, s in m["sources"].items() if s.get("dump")},
        "format": m["format"], "bytes": sum(f["bytes"] for f in files), "files": files,
    }


def build_index(root: Path) -> dict:
    langs = {}
    for folder in sorted(p for p in root.iterdir() if (p / "manifest.json").is_file()):
        langs[folder.name] = pack_entry(folder, folder.name)
    return {"format": dl.FORMAT_VERSION, "languages": langs}


def spotcheck(pack_dir: Path, count: int, seed: int) -> str:
    pack = dp.Pack(pack_dir)
    m = pack.manifest
    n = m["counts"]["entries"]
    rng = random.Random(f"{m['language']}:{m['version']}:{seed}")
    picks = sorted(rng.sample(range(n), min(count, n)))
    page = m["sources"]["w"]["page_url"]
    out = [f"# Spot check: {m['name']} dictionary, version {m['version']}",
           "",
           f"{len(picks)} entries drawn at random (seed {seed}) from {n}. Read each as a native "
           "speaker: is the meaning right, is the pronunciation right, is the form table right? "
           "A problem is a config or tool change, never a hand edit. Reviewed: "
           f"{'yes' if m['reviewed'] else 'not yet'}.",
           ""]
    for i, k in enumerate(picks, 1):
        e = pack.entry(k)
        out.append(f"## {i}. {e['h']} ({e['p']}{', ' + e['g'] if e.get('g') else ''})")
        out.append(f"Source page: {page.replace('{title}', e['h'].replace(' ', '_'))}")
        if "ipa" in e:
            out.append(f"IPA /{e['ipa']}/ {e.get('ph', '')}")
        for j, s in enumerate(e["s"], 1):
            tags = f" ({', '.join(s['t'])})" if s.get("t") else ""
            out.append(f"{j}. {s['g']}{tags}")
            for ex in s.get("ex", []):
                out.append(f"   - {ex['t']} / {ex['tr']}")
        if e.get("fm"):
            out.append(f"Forms ({len(e['fm'])}): " + "; ".join(f"{f} ({' '.join(t)})" for f, t in e["fm"][:6])
                       + (" ..." if len(e["fm"]) > 6 else ""))
        out.append("")
    return "\n".join(out)


def stale(lang: str, root: Path) -> int:
    import dictionary_fetch as df  # noqa: PLC0415
    cfg = dl.load_config(lang)
    info = df.head(cfg["sources"]["wiktionary"]["url"])
    idx = root / "index.json"
    have = None
    if idx.is_file():
        have = json.loads(idx.read_text(encoding="utf-8")).get("languages", {}).get(lang, {}).get("version")
    print(f"{lang}: source dump {info['date']}, pack {have}")
    return 0 if have != info["date"] else 1


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("index")
    a.add_argument("--root", required=True)
    b = sub.add_parser("spotcheck")
    b.add_argument("lang")
    b.add_argument("--pack", required=True)
    b.add_argument("--out", required=True)
    b.add_argument("--count", type=int, default=50)
    b.add_argument("--seed", type=int, default=1)
    c = sub.add_parser("stale")
    c.add_argument("lang")
    c.add_argument("--root", required=True)
    args = ap.parse_args(argv)
    if args.cmd == "index":
        root = Path(args.root)
        idx = build_index(root)
        (root / "index.json").write_text(
            json.dumps(idx, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"index: {len(idx['languages'])} language(s) in {root / 'index.json'}")
        return 0
    if args.cmd == "spotcheck":
        Path(args.out).write_text(spotcheck(Path(args.pack), args.count, args.seed), encoding="utf-8")
        print(f"spotcheck: {args.out}")
        return 0
    return stale(args.lang, Path(args.root))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
