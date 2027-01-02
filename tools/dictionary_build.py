#!/usr/bin/env python3
"""Step 5 of the dictionary pipeline: build the pack (wiki/Dictionary-Pack-Format.md).

    python3 tools/dictionary_build.py es --work /tmp/dict-work [--out DIR]

Reads `<work>/<lang>/entries-normalised.jsonl.gz` (after the validator's entry
gates) and `sources.json`; writes the pack to `<out>/<lang>/` (default
`<work>/out/<lang>/`): `manifest.json`, the entry shards `e0000.jsonl.gz ...`,
the index shards `i0000.tsv.gz ...`, the gloss index shards `g0000.tsv.gz ...`,
`NOTICE.md` and `LICENSE.txt`. Fails (exit 1) when the pack or one file is above
the config's budget. The same input gives the same bytes.

Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

POS_ORDER = ["noun", "verb", "adj", "adv", "pron", "det", "art", "prep", "postp", "conj",
             "intj", "num", "part", "contr", "phrase", "proverb"]
# Words too common to find a meaning by.
STOP = dl.GLOSS_STOP
WORD = re.compile(r"[^\W\d_]+")
PAREN = re.compile(r"\([^)]*\)")


def gloss_words(gloss: str, min_len: int, cfg: dict) -> list[str]:
    out = []
    for w in WORD.findall(PAREN.sub(" ", gloss)):
        k = dl.fold(w, dl.english_fold_cfg(cfg))
        if len(k) >= min_len and k not in STOP and k not in out:
            out.append(k)
    return out


def shard_name(prefix: str, i: int, ext: str) -> str:
    return f"{prefix}{i:04d}.{ext}"


def write_shards(out: Path, prefix: str, ext: str, chunks: list[list[str]]) -> list[dict]:
    files = []
    for i, lines in enumerate(chunks):
        name = shard_name(prefix, i, ext)
        data = "".join(ln + "\n" for ln in lines).encode("utf-8")
        dl.gz_write(out / name, data)
        files.append({"f": name, "bytes": (out / name).stat().st_size,
                      "sha256": dl.sha256_file(out / name), "raw": len(data)})
    return files


def build(cfg: dict, entries: list[dict], sources: dict, out: Path) -> tuple[dict, dict]:
    """Writes the pack; returns (manifest, report)."""
    col = dl.Collator(cfg)
    pack_cfg = cfg["pack"]
    flt = cfg["filters"]
    pos_rank = {p: i for i, p in enumerate(POS_ORDER)}
    entries.sort(key=lambda e: (col.key(e["h"]), pos_rank.get(e["p"], 99), e["p"]))
    headwords = {e["h"] for e in entries}
    # Forms: one table of tag sets, rows refer to it.
    tagset_count: Counter[tuple] = Counter()
    for e in entries:
        for _, tags in e.get("fm", []):
            tagset_count[tuple(tags)] += 1
    tagsets = [list(t) for t, _ in sorted(tagset_count.items(), key=lambda kv: (-kv[1], kv[0]))]
    tagset_id = {tuple(t): i for i, t in enumerate(tagsets)}
    dropped_links = 0
    info_only = flt.get("forms_info_only_tags") or []
    lines: list[str] = []
    index: dict[str, tuple[list[int], list[int]]] = {}
    gloss_hits: dict[str, dict[int, tuple[int, int]]] = defaultdict(dict)
    jump: dict[str, int] = {}
    n_forms = 0
    coverage: Counter[str] = Counter()
    gl_senses = cfg["search"]["gloss_senses"]
    gl_min = cfg["search"]["gloss_min_len"]

    def key_rows(key: str) -> tuple[list[int], list[int]]:
        return index.setdefault(key, ([], []))

    for n, e in enumerate(entries):
        d = {k: e[k] for k in ("h", "p", "g", "ipa", "ph", "rd", "hf", "src", "sr") if k in e}
        senses = []
        for s in e["s"]:
            s = dict(s)
            if "syn" in s:
                kept = [w for w in s["syn"] if w in headwords]
                dropped_links += len(s["syn"]) - len(kept)
                if kept:
                    s["syn"] = kept
                else:
                    del s["syn"]
            senses.append(s)
        d["s"] = senses
        if "fm" in e:
            d["fm"] = [[f, tagset_id[tuple(t)]] for f, t in e["fm"]]
            n_forms += len(e["fm"])
        if "ex" in e:
            d["ex"] = e["ex"]
        if "ety" in e:
            d["ety"] = e["ety"]
        if "rel" in e:
            rel = {}
            for k, words in e["rel"].items():
                kept = [w for w in words if w in headwords]
                dropped_links += len(words) - len(kept)
                if kept:
                    rel[k] = kept
            if rel:
                d["rel"] = rel
        for k in d:
            coverage[k] += 1
        if "ex" in e:
            coverage["entry_tatoeba_examples"] += len(e["ex"])
        if "ex" in e or any("ex" in s for s in senses):
            coverage["entry_with_any_example"] += 1
        coverage["sense_total"] += len(senses)
        coverage["sense_with_example"] += sum(1 for s in senses if "ex" in s)
        coverage["sense_with_tags"] += sum(1 for s in senses if "t" in s)
        coverage["sense_with_synonyms"] += sum(1 for s in senses if "syn" in s)
        lines.append(dl.jdump(d))
        hk = dl.fold(e["h"], cfg)
        hkeys = [hk] + dl.other_script_keys(e.get("hf", []), cfg)
        if "rd" in e:
            hkeys.extend(dl.reading_keys(e["rd"], cfg))
        for k in dict.fromkeys(hkeys):
            if n not in key_rows(k)[0]:
                key_rows(k)[0].append(n)
        for form, ftags in e.get("fm", []):
            if info_only and dl.dropped_tags(ftags, info_only):
                continue        # shown in the entry, not a search key (filters.forms_info_only_tags)
            fk = dl.fold(form, cfg)
            if fk not in hkeys and n not in key_rows(fk)[1]:
                key_rows(fk)[1].append(n)
        letter = col.letter(e["h"])
        jump.setdefault(letter, n)
        for si, s in enumerate(e["s"][:gl_senses]):
            words = gloss_words(s["g"], gl_min, cfg)
            for w in words:
                # Best first: an earlier sense, a shorter gloss, a one-word headword.
                score = (si, len(words), " " in e["h"], len(e["h"]))
                old = gloss_hits[w].get(n)
                if old is None or score < old:
                    gloss_hits[w][n] = score
    # Entry shards.
    size = pack_cfg["shard_entries"]
    chunks = [lines[i:i + size] for i in range(0, len(lines), size)]
    out.mkdir(parents=True, exist_ok=True)
    for old in list(out.glob("*.gz")) + list(out.glob("manifest.json")):
        old.unlink()
    files = write_shards(out, "e", "jsonl.gz", chunks)
    entry_shards = []
    for i, f in enumerate(files):
        start = i * size
        entry_shards.append({"f": f["f"], "n": start, "count": len(chunks[i]),
                             "first": entries[start]["h"], "bytes": f["bytes"],
                             "sha256": f["sha256"]})
    # Index shards (keys sorted by UTF-16 code unit, `dl.ukey`; the reader does the same).
    keys = sorted(index, key=dl.ukey)
    per = pack_cfg["index_shard_keys"]
    idx_chunks, idx_first = [], []
    for i in range(0, len(keys), per):
        part = keys[i:i + per]
        idx_first.append(part[0])
        idx_chunks.append([f"{k}\t{','.join(map(str, index[k][0]))}\t{','.join(map(str, index[k][1]))}"
                           for k in part])
    idx_files = write_shards(out, "i", "tsv.gz", idx_chunks)
    index_shards = [{"f": f["f"], "first": idx_first[i], "keys": len(idx_chunks[i]),
                     "bytes": f["bytes"], "sha256": f["sha256"]} for i, f in enumerate(idx_files)]
    # Gloss index shards.
    cap = cfg["search"]["gloss_max_entries_per_word"]
    gwords = sorted(gloss_hits, key=dl.ukey)
    gl_lines, gl_first_keys = [], []
    for w in gwords:
        ranked = sorted(gloss_hits[w].items(), key=lambda kv: (kv[1], kv[0]))[:cap]
        gl_lines.append(f"{w}\t{','.join(str(n) for n, _ in ranked)}")
    gl_chunks = [gl_lines[i:i + per] for i in range(0, len(gl_lines), per)]
    gl_first_keys = [gwords[i] for i in range(0, len(gwords), per)]
    gl_files = write_shards(out, "g", "tsv.gz", gl_chunks)
    gloss_shards = [{"f": f["f"], "first": gl_first_keys[i], "keys": len(gl_chunks[i]),
                     "bytes": f["bytes"], "sha256": f["sha256"]} for i, f in enumerate(gl_files)]
    wk = cfg["sources"]["wiktionary"]
    wsrc = sources["sources"]["wiktionary"]
    table = {"w": {"name": "Wiktionary", "via": "kaikki.org (wiktextract)",
                   "licence": wk["licence"], "licence_url": wk["licence_url"],
                   "url": wk["url"], "page_url": wk["page_url"],
                   "dump": wsrc.get("date"), "adapted": True},
             "e": {"name": "Fluenough engines", "via": "tools/transcribe.py and the language's phonetic rules",
                   "licence": pack_cfg["licence"], "licence_url": pack_cfg["licence_url"],
                   "adapted": False, "variety": cfg["engines"].get("variety", "")}}
    tsrc = sources["sources"].get("tatoeba")
    field_sources = {"h": "w", "p": "w", "g": "w", "s": "w", "s.ex": "w", "fm": "w",
                     "ety": "w", "rel": "w", "ipa": "e", "ph": "e",
                     # The reading is Wiktionary's when the config takes it from the
                     # head template (`engines.reading_source`), else the engine's.
                     "rd": "w" if cfg["engines"].get("reading_source") else "e"}
    # A language with no engine configured and no engine field has nothing of
    # the engines to credit (the app says "pronunciations generated" for `e`).
    engine_pron = bool(coverage["ipa"] or coverage["ph"]
                       or (coverage["rd"] and field_sources["rd"] == "e"))
    if not engine_pron and not cfg["engines"].get("ipa"):
        del table["e"]
        field_sources = {k: v for k, v in field_sources.items() if v != "e"}
    for i, x in enumerate((cfg["sources"].get("frequency") or {}).get("lists", [])):
        table["f" if i == 0 else f"f{i + 1}"] = {
            "name": x["name"], "via": "its word counts helped choose the headwords",
            "licence": x["licence"], "licence_url": x["licence_url"],
            "url": x["files"][0]["url"], "page_url": x["page_url"], "dump": x["dump"],
            "adapted": False, "credit": x["credit"]}
    if "tatoeba" in cfg["sources"] and tsrc:
        tb = cfg["sources"]["tatoeba"]
        table["t"] = {"name": "Tatoeba", "via": "tatoeba.org exports (per language)",
                      "licence": tb["licence"], "licence_url": tb["licence_url"],
                      "url": tb["base_url"], "page_url": tb["page_url"],
                      "dump": tsrc.get("date"), "adapted": False}
        field_sources["ex"] = "t"
    xs = cfg["sources"].get("translations")
    if xs and any(e.get("src") == "x" for e in entries):
        table["x"] = {"name": "Wiktionary translation tables",
                      "via": "translations of English entries, raw wiktextract (kaikki.org)",
                      "licence": xs["licence"], "licence_url": xs["licence_url"],
                      "url": xs["url"], "page_url": xs["page_url"],
                      "dump": xs.get("dump_date") or wsrc.get("date"), "adapted": True}
    ls = cfg["sources"].get("lexemes")
    if ls and any(e.get("src") == "d" for e in entries):
        table["d"] = {"name": "Wikidata lexemes", "via": "Wikidata lexeme dump (wikidata.org)",
                      "licence": ls["licence"], "licence_url": ls["licence_url"],
                      "url": ls["url"], "page_url": ls["page_url"],
                      "dump": ls.get("dump_date") or wsrc.get("date"), "adapted": True}
    manifest = {
        "format": dl.FORMAT_VERSION, "language": cfg["language"], "name": cfg["name"],
        "version": pack_version(pack_cfg, wsrc.get("date")), "state": "complete", "reviewed": False,
        "licence": pack_cfg["licence"], "licence_url": pack_cfg["licence_url"],
        "min_app": pack_cfg["min_app"],
        "sources": table,
        "field_sources": field_sources,
        "search": {"strip_marks": cfg["search"]["strip_marks"],
                   "lowercase": cfg["search"]["lowercase"],
                   # Optional fold rules, in the manifest only when the config has them
                   # (Dictionary-Pack-Format.md, "Search keys"): the reader folds the same way.
                   **{k: cfg["search"][k] for k in ("kana_fold", "ignore_star", "lower_map", "fold_map", "drop_chars")
                      if cfg["search"].get(k)},
                   # Form rows with one of these tags are not search keys (the validator
                   # and readers expect no index row for them).
                   **({"forms_info_only_tags": info_only} if info_only else {})},
        "alphabet": cfg["collation"]["alphabet"],
        **({"sort": cfg["collation"]["sort"]}
           if cfg["collation"].get("sort", "alphabet") != "alphabet" else {}),
        "jump": [{"l": l, "n": jump[l]} for l in cfg["collation"]["alphabet"] + ["#"] if l in jump],
        "counts": {"entries": len(entries), "forms": n_forms, "index_keys": len(keys),
                   "gloss_words": len(gwords)},
        "tagsets": tagsets,
        "entries": entry_shards, "index": index_shards, "gloss": gloss_shards,
    }
    (out / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    (out / "NOTICE.md").write_text(notice(cfg, manifest, engine_pron), encoding="utf-8")
    (out / "LICENSE.txt").write_text(licence_text(cfg), encoding="utf-8")
    total = sum(p.stat().st_size for p in out.iterdir() if p.is_file())
    biggest = max((p.stat().st_size, p.name) for p in out.iterdir() if p.is_file())
    problems = []
    if total > pack_cfg["budget_pack_bytes"]:
        problems.append(f"pack is {total} bytes, above the budget {pack_cfg['budget_pack_bytes']}")
    if biggest[0] > pack_cfg["budget_file_bytes"]:
        problems.append(f"{biggest[1]} is {biggest[0]} bytes, above the file budget "
                        f"{pack_cfg['budget_file_bytes']}")
    sizes: dict[str, int] = defaultdict(int)
    for p in out.iterdir():
        if p.is_file():
            sizes[p.name[0] if p.name[0] in "eig" else p.name] += p.stat().st_size
    report = {"total_bytes": total, "largest_file": {"name": biggest[1], "bytes": biggest[0]},
              "bytes_by_part": dict(sizes), "files": len(list(out.iterdir())),
              "links_dropped_not_an_entry": dropped_links, "problems": problems,
              "coverage_entries_with_field": dict(sorted(coverage.items()))}
    return manifest, report


def pack_version(pack_cfg: dict, date: str | None) -> str | None:
    """The pack's version: its Wiktionary dump's date, and `-<pack.revision>`
    when the pack is built again from the same dump with something else
    changed, so that a phone holding the earlier pack is offered this one (the
    app takes the version that sorts later). No dot: the app's store splits
    its keys there."""
    rev = pack_cfg.get("revision")
    return f"{date}-{rev}" if date and rev else date


def notice(cfg: dict, m: dict, engine_pron: bool = True) -> str:
    """The pack's NOTICE.md. The pronunciation line says the rule engines made
    `ipa`/`ph`/`rd`; it is written only when the pack ships such a field
    ([engine_pron], from the build's coverage), else it is left out."""
    w = m["sources"]["w"]
    t = m["sources"].get("t")
    tatoeba = ""
    if t and dl.monolingual(cfg):
        natives = (" by contributors who say they are native speakers"
                   if cfg["sources"]["tatoeba"].get("native_speakers_url") else "")
        tatoeba = (f"* **Tatoeba** (https://tatoeba.org/), example sentences{natives}, "
                   f"licensed {t['licence']} ({t['licence_url']}), from its per-language exports of "
                   f"{t['dump']} ({t['url']}). Each example keeps the id of the sentence and the name "
                   f"of the contributor who wrote it (`id`, `by`); the sentence's page is "
                   f"`{t['page_url']}` with its id for `{{id}}`. The sentences are unchanged; they are "
                   f"chosen and linked to entries by the tools.\n")
    elif t:
        tatoeba = (f"* **Tatoeba** (https://tatoeba.org/), example sentences and their English translations, "
                   f"licensed {t['licence']} ({t['licence_url']}), from its per-language exports of "
                   f"{t['dump']} ({t['url']}). Each example keeps the id of the sentence and of its "
                   f"translation and the name of the contributor who wrote each (`id`, `by`, `tid`, `tby`); "
                   f"the sentence's page is `{t['page_url']}` with its id for `{{id}}`. The sentences are "
                   f"unchanged; they are chosen and linked to entries by the tools.\n")
    keep = ""
    if t:
        keep = (f"\nThe Tatoeba sentences (the `ex` lists) are included unmodified as separate items and "
                f"remain under {t['licence']}: this pack's {m['licence']} does not relicense them. "
                f"Anyone reusing them needs to credit their contributors as that licence requires.\n")
    sourced = m["field_sources"].get("rd") == "w"
    pron_fields = "`ipa`, `ph`" if sourced else "`ipa`, `ph`, `rd`"
    reading_note = ("\n* **Reading** (`rd`) is Wiktionary's own (the head template's kana or the "
                    "headword's ruby), adapted like the rest of Wiktionary's text; it is the input "
                    "the engines make `ipa` from.\n" if sourced else "")
    if engine_pron:
        pron = (f"* **Pronunciation** ({pron_fields}) is generated by Fluenough's own rule\n"
                f"  engines (`tools/transcribe.py` and the language's phonetic rules), not\n"
                f"  copied from Wiktionary, and is released under the same licence as the pack.\n"
                f"  Variety: {cfg['engines'].get('variety', '')}.{reading_note}")
    else:
        pron = ""
    x = m["sources"].get("x")
    xtext = ""
    if x:
        xtext = (f"* **Wiktionary translation tables.** Entries marked `src: \"x\"` are words that "
                 f"the English edition of Wiktionary lists only as translations in the entries of English "
                 f"words, with no page of their own in {cfg['name']}. Headword, part of speech and "
                 f"English meaning are taken from that table (licensed {x['licence']}, "
                 f"{x['licence_url']}; raw wiktextract data via kaikki.org, {x['url']}, dump of "
                 f"{x['dump']}); the first gloss of each sense is the title of the English page "
                 f"(`{x['page_url']}` with it for `{{title}}`). They carry no forms or examples from the "
                 f"source (Tatoeba sentences may be linked). Nothing was typed or composed.\n")
    d = m["sources"].get("d")
    if d:
        xtext += (f"* **Wikidata lexemes** (https://www.wikidata.org/), released under {d['licence']} "
                  f"({d['licence_url']}), from the lexeme dump ({d['url']}). Entries marked `src: \"d\"` "
                  f"take headword, part of speech, English glosses and (`rd`) the Latin-letter "
                  f"transliteration from a lexeme; its page is `{d['page_url']}` with the entry's `sr` "
                  f"(the lexeme id) for `{{id}}`. They carry no forms or examples from the source (Tatoeba sentences may be linked). "
                  f"Nothing was typed or composed.\n")
    lists = [m["sources"][c] for c in ("f", "f2") if c in m["sources"]]
    for f in lists:
        xtext += (f"* **{f['name']}** ({f['page_url']}), licensed {f['licence']} ({f['licence_url']}), "
                  f"version of {f['dump']}. {f['credit'].strip()}\n")
    if lists:
        xtext += (f"* **Which words are in this pack** was decided by ranking words by their counts in "
                  f"{' and '.join(f['name'] for f in lists)}"
                  f"{', taken together' if len(lists) > 1 else ''}; the tools count and rank, and no "
                  f"frequency figure is in the pack.\n")
    return f"""# {cfg['name']} dictionary pack: notice

This pack is published under **{m['licence']}** ({m['licence_url']}). It is a
separate work from the Fluenough app code and decks, whose licences are
unaffected. Sharing it again, adapted or not, requires the same licence and
the credits below.
{keep}
## Sources and credits

* **Wiktionary**, the English edition (https://en.wiktionary.org/), licensed
  {w['licence']} ({w['licence_url']}). Headwords, parts of speech, senses,
  examples, inflected forms, etymologies and related words are adapted from
  Wiktionary's pages as extracted by wiktextract and published by kaikki.org
  ({w['url']}), dump of {w['dump']}. The entries were shortened, filtered and
  re-arranged by the tools in `tools/dictionary_*.py` of the Fluenough
  repository; no entry was written or edited by hand. Each entry without `src` has its page at
  `{w['page_url']}` with the headword for `{{title}}`; the page history there
  lists its authors.
{xtext}{tatoeba}{pron}

Report an error in an entry's meaning to Wiktionary, where it is fixed at the
source, and to Fluenough through the app's Report a problem.
"""


def licence_text(cfg: dict) -> str:
    return f"""The {cfg['name']} dictionary pack is licensed under the
Creative Commons Attribution-ShareAlike 4.0 International licence (CC BY-SA 4.0).

Full legal code: https://creativecommons.org/licenses/by-sa/4.0/legalcode
Summary:         https://creativecommons.org/licenses/by-sa/4.0/

See NOTICE.md for the attribution each source requires.
"""


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--out", help="where the pack goes (default <work>/out); the pack is in <out>/<lang>/")
    ap.add_argument("--config")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    out = Path(args.out or Path(args.work) / "out") / cfg["language"]
    sources = json.loads((work / "sources.json").read_text(encoding="utf-8"))
    entries = list(dl.read_jsonl_gz(work / "entries-normalised.jsonl.gz"))
    manifest, report = build(cfg, entries, sources, out)
    report["counts"] = manifest["counts"]
    report["measure"] = m.done()
    (work / "build-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"build {cfg['language']}: {manifest['counts']}, {report['total_bytes']} bytes in "
          f"{report['files']} files, {m.done()}")
    for p in report["problems"]:
        print("FAIL:", p, file=sys.stderr)
    return 1 if report["problems"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
