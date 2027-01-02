#!/usr/bin/env python3
"""Step 6 of the dictionary pipeline: the index of the packs, the native
reviewer's spot-check sheet, and the "is a rebuild wanted" test
(wiki/Plan-Dictionary.md, wiki/Dictionary-Pack-Format.md).

    python3 tools/dictionary_index.py index --root dictionaries
    python3 tools/dictionary_index.py spotcheck es --pack dictionaries/es --out sheet.md
    python3 tools/dictionary_index.py stale es --root dictionaries      # exit 0: rebuild wanted
    python3 tools/dictionary_index.py report es --work W --pack dictionaries/es --out report.md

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


def _example(ex: dict) -> str:
    """The sentence, and its translation where the pack has one."""
    return f"{ex['t']} / {ex['tr']}" if ex.get("tr") else ex["t"]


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
                out.append(f"   - {_example(ex)}")
        for ex in e.get("ex", []):
            out.append(f"   - [Tatoeba #{ex['id']}, {ex.get('by', '')}] {_example(ex)}")
        if e.get("fm"):
            out.append(f"Forms ({len(e['fm'])}): " + "; ".join(f"{f} ({' '.join(t)})" for f, t in e["fm"][:6])
                       + (" ..." if len(e["fm"]) > 6 else ""))
        out.append("")
    return "\n".join(out)


def _load(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}


def build_report(work: Path, pack_dir: Path) -> str:
    """The build report as Markdown, from the reports the steps left in the
    work folder and the pack's manifest: what was built, what it cost, how much
    of each field is there, and everything that was skipped, by reason."""
    m = dp.Pack(pack_dir).manifest
    src = _load(work / "sources.json")
    conv = _load(work / "convert-report.json")
    norm = _load(work / "normalise-report.json")
    exr = _load(work / "examples-report.json")
    bld = _load(work / "build-report.json")
    val = _load(work / "validate-report.json").get("stats", {})
    w = src.get("sources", {}).get("wiktionary", {})
    e = m["counts"]["entries"]
    tsrc = src.get("sources", {}).get("tatoeba") or {}
    freq = src.get("sources", {}).get("frequency")
    word_choice = []
    if freq:
        word_choice = [f"* Word choice: {freq['words']} words ({freq['ranked']} by rank, the rest from "
                       f"`sources.frequency.also`), ranked by their counts in:"]
        word_choice += [f"  * {x['name']}, {x['date']}, licence {x['licence']} ({x['page_url']}), "
                        f"{len(x['files'])} file(s), first `{x['files'][0]['url']}` (sha256 "
                        f"`{x['files'][0]['sha256']}`)." for x in freq["lists"]]
    kept = (f"{tsrc['sentences_kept']} short enough and by a self-declared native speaker."
            if "sentences_kept" in tsrc else f"{tsrc.get('pairs_kept')} with a translation and short enough.")
    out = [f"# Build report: {m['name']} dictionary, version {m['version']}", "",
           f"Format {m['format']}, licence {m['licence']}, `min_app` {m['min_app']} (placeholder until the "
           f"Words tab ships), reviewed: {'yes' if m['reviewed'] else 'not yet'}.", "",
           "## Sources", "",
           f"* Wiktionary through kaikki.org: `{w.get('url')}`, {w.get('bytes')} bytes, Last-Modified "
           f"{w.get('last_modified')}, fetched {w.get('fetched')}; {w.get('lines_read')} lines read, "
           f"{w.get('lines_kept')} kept for their part of speech and language.",
           ] + ([f"* Tatoeba: `{src['sources']['tatoeba']['url']}` (per-language exports), dump "
                 f"{src['sources']['tatoeba'].get('date')}, licence {src['sources']['tatoeba']['licence']}; "
                 f"{src['sources']['tatoeba'].get('sentences_read')} sentences read, {kept}"]
                if "tatoeba" in src.get("sources", {}) else []) + (
               word_choice) + [
           ("* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); "
            "Wiktionary's own is not read." if "e" in m["sources"] else
            "* Pronunciation: none. No engine of the app's speaks this language, and Wiktionary's own is not read."),
           "", "## Measured", "",
           "| Step | Wall time | Peak memory |", "|---|---|---|"]
    counting = (src.get("measure_by_source") or {}).get("frequency")
    for name, rep in (("count the word lists", {"measure": counting}),
                      ("fetch (streams the dump)", src), ("convert", conv), ("link examples", exr), ("normalise", norm),
                      ("validate entries", val), ("build", bld)):
        ms = rep.get("measure")
        if ms:
            out.append(f"| {name} | {ms['wall_seconds']} s | {ms['peak_memory_mb']} MB |")
    out += ["", "## Counts", "",
            f"* Entries: {e}; forms rows: {m['counts']['forms']}; search keys: {m['counts']['index_keys']}; "
            f"English gloss words: {m['counts']['gloss_words']}.",
            f"* From the converter: {conv.get('stats')}", ""]
    out += ["## Size", "",
            f"* Pack: {bld.get('total_bytes')} bytes in {bld.get('files')} files; largest file "
            f"{bld.get('largest_file')}.",
            f"* By part (bytes): {bld.get('bytes_by_part')}.", "",
            "## Coverage (entries with the field)", "", "| Field | Entries | Share |", "|---|---|---|"]
    cov = bld.get("coverage_entries_with_field", {})
    for k in ("h", "p", "s", "g", "ipa", "ph", "rd", "fm", "ex", "ety", "rel"):
        if k in cov:
            out.append(f"| `{k}` | {cov[k]} | {cov[k] * 100 / e:.1f}% |")
    st = cov.get("sense_total", 0)
    for k, label in (("sense_with_example", "senses with an example"), ("sense_with_tags", "senses with tags"),
                     ("sense_with_synonyms", "senses with synonyms")):
        if k in cov and st:
            out.append(f"| {label} | {cov[k]} of {st} | {cov[k] * 100 / st:.1f}% |")
    if "entry_with_any_example" in cov:
        out.append(f"| entries with any example (sense or Tatoeba) | {cov['entry_with_any_example']} | "
                   f"{cov['entry_with_any_example'] * 100 / e:.1f}% |")
    if exr.get("stats"):
        out += ["", f"Examples: {exr['stats']}"]
    out += ["", f"Links to words the pack lacks, dropped: {bld.get('links_dropped_not_an_entry')}.", "",
            "## Skipped by the converter, by reason", ""]
    for reason, d in conv.get("skipped", {}).items():
        out.append(f"* {d['count']}: {reason} (e.g. {', '.join(map(str, d['examples'][:5]))})")
    out += ["", "## Not covered by the engines", ""]
    miss = norm.get("missing", {})
    if "no ipa engine configured" in miss or ("ipa" not in cov and not miss):
        out.append("* No IPA engine configured: no entry has `ipa`.")
    else:
        if not miss:
            out.append("* None: every entry has `ipa`.")
        for reason, d in miss.items():
            out.append(f"* {d['count']}: {reason} (e.g. {', '.join(d['examples'][:10])})")
    out += ["", "## Gates", "", f"* Entry gates: {val.get('errors', 'not run')} errors; share with a gloss "
            f"{val.get('share_with_gloss')}.", "* Pack gates and the test searches: run by "
            "`tools/dictionary_validate.py --all dictionaries` in the decks' CI.", ""]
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
    # A pack built again from one dump is `<date>-<revision>` (`pack.revision`).
    return 0 if (have or "")[:10] != info["date"] else 1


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
    r = sub.add_parser("report")
    r.add_argument("lang")
    r.add_argument("--work", required=True)
    r.add_argument("--pack", required=True)
    r.add_argument("--out", required=True)
    args = ap.parse_args(argv)
    if args.cmd == "report":
        Path(args.out).write_text(build_report(Path(args.work) / args.lang, Path(args.pack)),
                                  encoding="utf-8")
        print(f"report: {args.out}")
        return 0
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
