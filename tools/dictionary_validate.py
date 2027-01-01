#!/usr/bin/env python3
"""Step 4 of the dictionary pipeline: the gates (wiki/Plan-Dictionary.md,
"CI gates"). Exit 0 when every gate passes, 1 when one fails, 2 on bad input.

    python3 tools/dictionary_validate.py es --work /tmp/dict-work     # the entries
    python3 tools/dictionary_validate.py es --pack dictionaries/es    # a built pack
    python3 tools/dictionary_validate.py --all dictionaries      # the decks' CI
    python3 tools/dictionary_validate.py --all dictionaries --index skip  # PR runs: packs only

The entry gates read `<work>/<lang>/entries-normalised.jsonl.gz`: schema
validity of every entry; every headword in the language's script; no duplicate
headword and part of speech; every entry with a gloss; every example's source
known to the pack's source table (so every field has its source and licence).

The pack gates read a built pack folder alone (no work folder): the manifest
and its source table; every file present with the size and sha256 the manifest
states; the pack and each file under the budget; entries in the language's
collation order; every entry valid; the index and the entries agree both ways
(every form row is a searchable redirect that resolves to its base entry, and
every index row points at a real entry holding that headword or form); the
jump letters and the gloss index in range; and the config's test searches,
answered by the reference reader. A fixed rule: a failing gate is fixed in the
config or the tool, never in an entry.

Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402
import dictionary_pack as dp  # noqa: E402

ENTRY_KEYS = {"h", "p", "g", "ipa", "ph", "rd", "hf", "s", "fm", "ex", "ety", "rel", "src", "sr"}
SENSE_KEYS = {"g", "t", "ex", "syn"}
EXAMPLE_KEYS = {"t", "tr", "s", "id", "by", "tid", "tby"}
REL_KEYS = {"rel", "der", "ant"}
MAX_PRINT = 30


class Errors:
    def __init__(self) -> None:
        self.items: list[str] = []
        self.total = 0
        self.warnings: list[str] = []
        self.warn_total = 0

    def add(self, msg: str) -> None:
        self.total += 1
        if len(self.items) < MAX_PRINT * 4:
            self.items.append(msg)

    def warn(self, msg: str) -> None:
        self.warn_total += 1
        if len(self.warnings) < MAX_PRINT * 4:
            self.warnings.append(msg)


# IPA written inside an example's English translation: [..] or /../ that holds a
# letter only IPA uses (IPA Extensions, Spacing Modifier Letters, Phonetic
# Extensions). `he/she`, `[laughs]` and `and/or` hold none and never match.
_IPA_LETTERS = "\u0250-\u02ff\u1d00-\u1dbf"
TR_IPA = re.compile(rf"\[[^\]\[]*[{_IPA_LETTERS}][^\]\[]*\]|/[^/\s][^/]*[{_IPA_LETTERS}][^/]*/")


def _strs(v: object) -> bool:
    return isinstance(v, list) and all(isinstance(x, str) and x for x in v)


_BLOCKERS: dict[int, dl.Blocker] = {}


def blocker_for(cfg: dict) -> dl.Blocker:
    """The config's Blocker, built once per config object."""
    if id(cfg) not in _BLOCKERS:
        _BLOCKERS.clear()
        _BLOCKERS[id(cfg)] = dl.Blocker(cfg)
    return _BLOCKERS[id(cfg)]


def check_examples(exs: object, where: str, sources: set[str], err: Errors,
                   blocker: dl.Blocker | None = None, strict: bool = False,
                   mono: bool = False) -> None:
    """A list of examples (a sense's, or the entry's own): text and
    translation, a source in the table, and for Tatoeba the credit its licence
    needs (the sentence id and its translation's id). In a monolingual pack
    ([mono]) there is no translation and no translation's id or author."""
    if exs is None:
        return
    if not isinstance(exs, list) or not exs:
        err.add(f"{where}: ex must be a non-empty list")
        return
    for j, ex in enumerate(exs):
        w = f"{where} example {j}"
        if mono and (not isinstance(ex, dict) or set(ex) - (EXAMPLE_KEYS - {"tr", "tid", "tby"})
                     or not isinstance(ex.get("t"), str) or not ex["t"]):
            err.add(f"{w}: needs t text, no translation and nothing unknown")
        elif not mono and (not isinstance(ex, dict) or set(ex) - EXAMPLE_KEYS
                           or not isinstance(ex.get("t"), str) or not ex["t"]
                           or not isinstance(ex.get("tr"), str) or not ex["tr"]):
            err.add(f"{w}: needs t and tr text and nothing unknown")
        elif ex.get("s") not in sources:
            err.add(f"{w}: source {ex.get('s')!r} is not in the source table")
        elif ex["s"] == "t" and mono and not isinstance(ex.get("id"), int):
            err.add(f"{w}: a Tatoeba example needs the id of its sentence")
        elif ex["s"] == "t" and not mono and not (isinstance(ex.get("id"), int) and isinstance(ex.get("tid"), int)):
            err.add(f"{w}: a Tatoeba example needs the ids of the sentence and its translation")
        elif any(k in ex and not (isinstance(ex[k], str) and ex[k]) for k in ("by", "tby")):
            err.add(f"{w}: by and tby must be the contributor's name")
        elif blocker is not None:
            why = blocker.reason(ex["t"], "t") or (None if mono else blocker.reason(ex["tr"], "tr"))
            if why:
                err.add(f"{w}: holds {why}, which no example may (examples.block_words and the link and digit rules)")
        if isinstance(ex, dict) and isinstance(ex.get("tr"), str) and TR_IPA.search(ex["tr"]):
            # A translation is English: IPA in brackets or slashes is a source's
            # transcription that leaked in. A warning, an error with gates.strict_tr.
            msg = f"{w}: the translation holds IPA in brackets or slashes ({ex['tr'][:60]!r})"
            (err.add if strict else err.warn)(msg)


def strict_tr(cfg: dict) -> bool:
    return bool((cfg.get("gates") or {}).get("strict_tr"))


def check_entry(e: dict, cfg: dict, err: Errors, *, packed: bool, sources: set[str],
                where: str = "") -> None:
    """Schema of one entry. [packed] says the forms rows hold a tag-set number
    and the entry has no `id` (the pack's shape); otherwise tags and an id."""
    if not isinstance(e, dict):
        err.add(f"{where or 'entry'}: not an object")
        return
    h = e.get("h")
    where = where or f"entry {h!r}"
    extra = set(e) - ENTRY_KEYS - (set() if packed else {"id", "sx"})
    if extra:
        err.add(f"{where}: unknown fields {sorted(extra)}")
    if not isinstance(h, str) or not h or h != dl.nfc(h) or h != h.strip():
        err.add(f"{where}: headword must be NFC text without edge spaces")
        return
    if not dl.script_ok(h, cfg):
        err.add(f"{where}: headword is not in the language's script {cfg['scripts']}")
    if e.get("p") not in set(cfg["filters"]["pos"].values()):
        err.add(f"{where}: part of speech {e.get('p')!r} is not one of the config's")
    if not packed and e.get("id") != f"{h}#{e.get('p')}":
        err.add(f"{where}: id must be headword#pos")
    g = e.get("g")
    if g is not None and not (isinstance(g, str) and g and set(g) <= set("mfn")):
        err.add(f"{where}: g must be letters of m f n")
    for k in ("ipa", "rd"):
        if k in e and not (isinstance(e[k], str) and e[k]):
            err.add(f"{where}: {k} must be non-empty text")
    if "ph" in e and not (isinstance(e["ph"], str) and e["ph"].startswith("[") and e["ph"].endswith("]")):
        err.add(f"{where}: ph must be narrow IPA in square brackets")
    if "hf" in e and not _strs(e["hf"]):
        err.add(f"{where}: hf must be a list of text")
    if "sr" in e and not (isinstance(e["sr"], str) and e["sr"] and e.get("src") == "d"):
        err.add(f"{where}: sr must be a lexeme id on an entry with src d")
    if "src" in e and not (isinstance(e["src"], str) and e["src"] in {"x", "d"} & sources):
        err.add(f"{where}: src must be x or d and a source of this pack")
    if e.get("src") == "d" and "sr" not in e:
        err.add(f"{where}: src d needs sr (the lexeme id)")
    senses = e.get("s")
    if not isinstance(senses, list) or not senses:
        err.add(f"{where}: needs at least one sense with a gloss")
        senses = []
    for i, s in enumerate(senses):
        sw = f"{where} sense {i}"
        if not isinstance(s, dict) or set(s) - SENSE_KEYS:
            err.add(f"{sw}: not a sense object or has unknown fields")
            continue
        if not (isinstance(s.get("g"), str) and s["g"].strip()):
            err.add(f"{sw}: no gloss")
        for k in ("t", "syn"):
            if k in s and not _strs(s[k]):
                err.add(f"{sw}: {k} must be a list of text")
        leaked = dl.dropped_tags(s.get("t"), cfg["filters"]["drop_sense_tags"]) if s.get("t") else []
        if leaked:
            err.add(f"{sw}: tagged {leaked}, which the config drops (offensive, archaic or rare)")
        check_examples(s.get("ex"), sw, sources, err, blocker_for(cfg) if not packed else None, strict_tr(cfg),
                       dl.monolingual(cfg))
    check_examples(e.get("ex"), where, sources, err, blocker_for(cfg) if not packed else None, strict_tr(cfg),
                   dl.monolingual(cfg))
    if e.get("sx") and e.get("ex"):
        err.add(f"{where}: a sensitive entry carries Tatoeba examples")
    for j, row in enumerate(e.get("fm") or []):
        ok = (isinstance(row, list) and len(row) == 2 and isinstance(row[0], str) and row[0]
              and (isinstance(row[1], int) if packed else _strs(row[1])))
        if not ok:
            err.add(f"{where} form row {j}: must be [form, {'tag set number' if packed else 'tags'}]")
    if "ety" in e and not (isinstance(e["ety"], str) and e["ety"]):
        err.add(f"{where}: ety must be non-empty text")
    rel = e.get("rel")
    if rel is not None and not (isinstance(rel, dict) and set(rel) <= REL_KEYS
                                and all(_strs(v) and v for v in rel.values())):
        err.add(f"{where}: rel must map rel, der or ant to lists of words")


def validate_entries(cfg: dict, entries) -> tuple[Errors, dict]:
    err = Errors()
    seen: set[str] = set()
    n = with_gloss = 0
    sources = {"w"} | ({"t"} if "tatoeba" in cfg["sources"] else set()) \
        | ({"x"} if "translations" in cfg["sources"] else set()) \
        | ({"d"} if "lexemes" in cfg["sources"] else set())
    for e in entries:
        n += 1
        check_entry(e, cfg, err, packed=False, sources=sources)
        if e.get("id") in seen:
            err.add(f"duplicate headword and part of speech: {e.get('id')}")
        seen.add(e.get("id"))
        if e.get("s") and all(isinstance(s, dict) and s.get("g") for s in e["s"]):
            with_gloss += 1
    if n == 0:
        err.add("no entries")
    return err, {"entries": n, "with_gloss": with_gloss,
                 "share_with_gloss": round(with_gloss / n, 4) if n else 0}


def validate_pack(cfg: dict | None, folder: Path) -> tuple[Errors, dict]:
    err = Errors()
    stats: dict = {}
    try:
        pack = dp.Pack(folder)
    except dp.PackError as e:
        err.add(str(e))
        return err, stats
    m = pack.manifest
    codes = set(m["sources"])
    for code, s in m["sources"].items():
        if not (s.get("licence") and s.get("licence_url") and s.get("name")):
            err.add(f"source {code}: needs name, licence and licence_url")
    for field, code in m["field_sources"].items():
        if code not in codes:
            err.add(f"field {field}: source {code!r} is not in the source table")
    for need in ("NOTICE.md", "LICENSE.txt"):
        if not (folder / need).is_file():
            err.add(f"{need} is missing from the pack")
    if not m.get("licence") or not m.get("min_app") or not m.get("version"):
        err.add("manifest needs licence, min_app and version")
    # Files, sizes, hashes, budget.
    total = (folder / "manifest.json").stat().st_size
    biggest = 0
    for part in ("entries", "index", "gloss"):
        for s in m[part]:
            p = folder / s["f"]
            if not p.is_file():
                err.add(f"{s['f']}: missing")
                continue
            size = p.stat().st_size
            total += size
            biggest = max(biggest, size)
            if size != s["bytes"] or dl.sha256_file(p) != s["sha256"]:
                err.add(f"{s['f']}: size or sha256 differs from the manifest")
    stats["total_bytes"], stats["largest_file_bytes"] = total, biggest
    if cfg:
        if total > cfg["pack"]["budget_pack_bytes"]:
            err.add(f"pack is {total} bytes, above the budget {cfg['pack']['budget_pack_bytes']}")
        if biggest > cfg["pack"]["budget_file_bytes"]:
            err.add(f"a file is {biggest} bytes, above the budget {cfg['pack']['budget_file_bytes']}")
    if err.total:
        return err, stats        # a missing or changed file: nothing more can be read
    # Entries.
    fcfg = {"search": m["search"]}
    col = dl.Collator({"collation": {"alphabet": m["alphabet"],
                                    "sort": m.get("sort", "alphabet")},
                       "search": {k: m["search"][k] for k in ("lower_map",) if k in m["search"]}})
    count = m["counts"]["entries"]
    info_only = m["search"].get("forms_info_only_tags") or []
    if cfg is None:
        cfg = {"scripts": [], "filters": {"pos": {}}}
        cfg_known = False
    else:
        cfg_known = True
    expected: set[tuple] = set()
    ids: set[str] = set()
    prev = None
    nforms = 0
    next_n = 0
    for shard in m["entries"]:
        if shard["n"] != next_n:
            err.add(f"{shard['f']}: starts at {shard['n']}, expected {next_n}")
        next_n = shard["n"] + shard["count"]
        lines = pack._lines(shard["f"])
        if len(lines) != shard["count"]:
            err.add(f"{shard['f']}: {len(lines)} entries, manifest says {shard['count']}")
        for i, line in enumerate(lines):
            n = shard["n"] + i
            e = json.loads(line)
            if cfg_known:
                check_entry(e, cfg, err, packed=True, sources=codes)
            if (e["h"] + "#" + e["p"]) in ids:
                err.add(f"duplicate headword and part of speech: {e['h']}#{e['p']}")
            ids.add(e["h"] + "#" + e["p"])
            key = col.key(e["h"])
            if prev is not None and key < prev:
                err.add(f"entry {n} {e['h']!r} is out of collation order")
            prev = key
            hk = [dl.fold(e["h"], fcfg)] + dl.other_script_keys(e.get("hf", []), fcfg)
            if "rd" in e:
                hk.extend(dl.reading_keys(e["rd"], fcfg))
            for k in dict.fromkeys(hk):
                expected.add((k, n, "h"))
            for form, t in e.get("fm", []):
                nforms += 1
                if not 0 <= t < len(m["tagsets"]):
                    err.add(f"entry {n}: tag set {t} out of range")
                    continue
                if info_only and dl.dropped_tags(m["tagsets"][t], info_only):
                    continue        # shown in the entry, not a search key
                fk = dl.fold(form, fcfg)
                if fk not in hk:
                    expected.add((fk, n, "f"))
        pack._cache.clear()
    if next_n != count:
        err.add(f"entries add up to {next_n}, manifest says {count}")
    if nforms != m["counts"]["forms"]:
        err.add(f"forms add up to {nforms}, manifest says {m['counts']['forms']}")
    # Index both ways.
    found: set[tuple] = set()
    prev_key = None
    for shard in m["index"]:
        for line in pack._lines(shard["f"]):
            key, hs, fs = line.split("\t")
            if prev_key is not None and dl.ukey(key) <= dl.ukey(prev_key):
                err.add(f"index key {key!r} is out of order")
            prev_key = key
            for kind, text in (("h", hs), ("f", fs)):
                for n in pack._ints(text):
                    if not 0 <= n < count:
                        err.add(f"index key {key!r} points at entry {n}, out of range")
                    else:
                        found.add((key, n, kind))
        pack._cache.clear()
    missing = expected - found
    extra = found - expected
    stats["index_rows"] = len(found)
    if missing:
        err.add(f"{len(missing)} headwords or forms are not searchable (first: {sorted(missing)[:3]})")
    if extra:
        err.add(f"{len(extra)} index rows point at an entry that does not hold them "
                f"(first: {sorted(extra)[:3]})")
    for item in m["jump"]:
        if not 0 <= item["n"] < count:
            err.add(f"jump letter {item['l']!r} points outside the entries")
    for shard in m["gloss"]:
        for line in pack._lines(shard["f"]):
            _, ns = line.split("\t")
            for n in pack._ints(ns):
                if not 0 <= n < count:
                    err.add(f"gloss index points at entry {n}, out of range")
        pack._cache.clear()
    # The test searches.
    checks = (cfg.get("checks") or []) if cfg_known else []
    for c in checks:
        res = pack.search(c["query"], limit=50)
        hit = None
        for r in res:
            if r["via"] == c["via"] and pack.entry(r["n"])["id"] == c["id"]:
                hit = r
                break
        if hit is None:
            err.add(f"test search {c['query']!r} did not find {c['id']} ({c['via']})")
    stats["test_searches"] = len(checks)
    return err, stats


def validate_all(root: Path, index: str = "check") -> int:
    """Every pack under [root] against its own config, and the index against
    the packs (the decks' CI step). Exit code like main's. With
    `index="skip"` (pull-request runs: the index is regenerated after a merge)
    every pack is still validated but index.json is not compared."""
    import dictionary_index as di  # noqa: PLC0415
    bad = 0
    packs = sorted(p for p in root.iterdir() if (p / "manifest.json").is_file())
    for folder in packs:
        try:
            cfg = dl.load_config(folder.name)
        except dl.ConfigError as e:
            print(f"error: {folder.name}: {e}")
            bad += 1
            continue
        err, stats = validate_pack(cfg, folder)
        for line in err.items[:MAX_PRINT]:
            print(f"error: {folder.name}: {line}")
        for line in err.warnings[:MAX_PRINT]:
            print(f"warning: {folder.name}: {line}")
        if err.warn_total:
            stats["warnings"] = err.warn_total
        print(f"validate {folder.name} pack: {'FAILED' if err.total else 'ok'}, {stats}")
        bad += err.total
    if index == "skip":
        return 1 if bad else 0
    idx = root / "index.json"
    want = json.dumps(di.build_index(root), ensure_ascii=False, indent=1) + "\n"
    if not idx.is_file() or idx.read_text(encoding="utf-8") != want:
        print(f"error: {idx} is missing or not what tools/dictionary_index.py index writes")
        bad += 1
    return 1 if bad else 0


def audit_blocklist(root: Path, out=print) -> int:
    """Non-failing audit: every pack's example sentences (the language's and
    the translation) against the language config's block lists and
    `dictionary_block_en.yaml`. The block lists apply when entries are built;
    the pack gate does not re-check shipped packs against them, so a list that
    grew later never fails `--all`. Prints, per language, the hit count and up
    to 5 (entry id, text). Always returns 0."""
    for folder in sorted(p for p in root.iterdir() if (p / "manifest.json").is_file()):
        try:
            cfg = dl.load_config(folder.name)
            pack = dp.Pack(folder)
        except (dl.ConfigError, dp.PackError) as e:
            out(f"audit {folder.name}: skipped ({e})")
            continue
        blocker = dl.Blocker(cfg)
        hits: list[str] = []
        total = 0
        for shard in pack.manifest["entries"]:
            for line in pack._lines(shard["f"]):
                e = json.loads(line)
                exs = list(e.get("ex") or []) + [x for s in e.get("s", []) for x in s.get("ex") or []]
                for x in exs:
                    why = blocker.reason(x.get("t", ""), "t") or blocker.reason(x.get("tr", ""), "tr")
                    if why:
                        total += 1
                        if len(hits) < 5:
                            hits.append(f"{e['h']}#{e['p']}: {x.get('t', '')} / {x.get('tr', '')} ({why})")
            pack._cache.clear()
        out(f"audit {folder.name}: {total} example(s) hit the block lists")
        for h in hits:
            out(f"  {h}")
    return 0


def main(argv: list[str]) -> int:
    if len(argv) == 2 and argv[0] == "--audit-blocklist":
        return audit_blocklist(Path(argv[1]))
    if argv and argv[0] == "--all":
        rest = argv[1:]
        index = "check"
        if len(rest) == 3 and rest[1] == "--index":
            rest, index = rest[:1], rest[2]
        elif len(rest) == 2 and rest[1].startswith("--index="):
            rest, index = rest[:1], rest[1].split("=", 1)[1]
        if len(rest) != 1 or index not in ("check", "skip"):
            print("usage: dictionary_validate.py --all ROOT [--index {check,skip}]")
            return 2
        return validate_all(Path(rest[0]), index)
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", help="the work folder: validate the entries")
    ap.add_argument("--pack", help="a built pack folder: validate the pack")
    ap.add_argument("--config")
    ap.add_argument("--report", help="write the report here (default: in the work folder)")
    args = ap.parse_args(argv)
    if bool(args.work) == bool(args.pack):
        print("give exactly one of --work and --pack", file=sys.stderr)
        return 2
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    if args.work:
        work = dl.work_dir(args.work, cfg["language"])
        err, stats = validate_entries(cfg, dl.read_jsonl_gz(work / "entries-normalised.jsonl.gz"))
        name, report_path = "entries", Path(args.report or work / "validate-report.json")
    else:
        err, stats = validate_pack(cfg, Path(args.pack))
        name, report_path = "pack", Path(args.report) if args.report else None
    stats["errors"] = err.total
    if err.warn_total:
        stats["warnings"] = err.warn_total
    stats["measure"] = m.done()
    if report_path:
        report_path.write_text(json.dumps({"stats": stats, "errors": err.items,
                                           "warnings": err.warnings}, indent=1,
                                          ensure_ascii=False) + "\n", encoding="utf-8")
    for line in err.items[:MAX_PRINT]:
        print("error:", line)
    for line in err.warnings[:MAX_PRINT]:
        print("warning:", line)
    print(f"validate {cfg['language']} {name}: {'FAILED' if err.total else 'ok'}, {stats}")
    return 1 if err.total else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
