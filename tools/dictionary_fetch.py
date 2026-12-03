#!/usr/bin/env python3
"""Step 1 of the dictionary pipeline: fetch the sources a language's config
names, streaming, and keep only a lean extract (wiki/Plan-Dictionary.md).

    python3 tools/dictionary_fetch.py es --work /tmp/dict-work
    python3 tools/dictionary_fetch.py es --work W --input kaikki-sample.jsonl

Writes `<work>/<lang>/wiktionary.jsonl.gz` (the kaikki.org extract, one JSON
object per line, cut down to the fields the converter reads, only the parts of
speech the config keeps) and `<work>/<lang>/sources.json` (each source's URL,
version (the file's Last-Modified), size, licence, when it was fetched, and the
step's wall time and peak memory).

The whole dump is never stored: the response is read line by line and each
line is judged and cut on the fly, so memory stays constant (a download that
is cut off resumes from the last whole line with a Range request). The kaikki
extract is the base; Wikidata lexemes and Tatoeba (stage 2) have their own
`kind`s in the config and their own readers here once they are used.

Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import gzip
import json
import sys
import time
import urllib.error
import urllib.request
from email.utils import parsedate_to_datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

# What the converter reads of a kaikki line; everything else is dropped here.
KEEP_ENTRY = ("word", "pos", "lang_code", "forms", "etymology_text",
              "etymology_number", "senses", "derived", "related", "synonyms",
              "antonyms")
KEEP_SENSE = ("glosses", "tags", "raw_tags", "form_of", "alt_of", "examples",
              "synonyms", "antonyms", "topics", "id")
KEEP_EXAMPLE = ("text", "translation", "english", "type")
USER_AGENT = "fluenough-dictionary-tools (open-source, wiktextract reader)"


def _words(items: object) -> list[str]:
    """kaikki's `synonyms`, `derived` and so on are lists of {word, ...}."""
    out = []
    for it in items if isinstance(items, list) else []:
        w = it.get("word") if isinstance(it, dict) else None
        if isinstance(w, str) and w and w not in out:
            out.append(w)
    return out


def prune(rec: dict, cfg: dict) -> dict | None:
    """[rec] cut down to what the converter reads, or None when the line is
    not for this language or its part of speech is not kept."""
    wk = cfg["sources"]["wiktionary"]
    if rec.get("lang_code") != wk["lang_code"]:
        return None
    if rec.get("pos") not in cfg["filters"]["pos"]:
        return None
    out = {k: rec[k] for k in KEEP_ENTRY if k in rec}
    for key in ("derived", "related", "synonyms", "antonyms"):
        if key in out:
            out[key] = _words(out[key])
    forms = []
    for f in rec.get("forms") or []:
        if isinstance(f, dict) and isinstance(f.get("form"), str):
            forms.append({k: f[k] for k in ("form", "tags") if k in f})
    out["forms"] = forms
    senses = []
    for s in rec.get("senses") or []:
        if not isinstance(s, dict):
            continue
        ps = {k: s[k] for k in KEEP_SENSE if k in s}
        for key in ("synonyms", "antonyms"):
            if key in ps:
                ps[key] = _words(ps[key])
        ps["examples"] = [{k: e[k] for k in KEEP_EXAMPLE if k in e}
                          for e in s.get("examples") or [] if isinstance(e, dict)]
        senses.append(ps)
    out["senses"] = senses
    return out


def _open(url: str, offset: int):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    if offset:
        req.add_header("Range", f"bytes={offset}-")
    return urllib.request.urlopen(req, timeout=120)


def head(url: str) -> dict:
    req = urllib.request.Request(url, method="HEAD", headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=60) as r:
        lm = r.headers.get("Last-Modified")
        return {"last_modified": lm,
                "date": parsedate_to_datetime(lm).date().isoformat() if lm else None,
                "bytes": int(r.headers.get("Content-Length") or 0)}


def _expected_total(r, offset: int) -> int | None:
    """The whole file's size, from Content-Range (a resumed response) or
    Content-Length (a whole one), when the server says."""
    rng = r.headers.get("Content-Range")
    if rng and "/" in rng and rng.rsplit("/", 1)[1].isdigit():
        return int(rng.rsplit("/", 1)[1])
    n = r.headers.get("Content-Length")
    if n and n.isdigit() and not r.headers.get("Content-Encoding"):
        return offset + int(n)
    return None


def stream_lines(url: str, retries: int = 8):
    """The lines of [url] as bytes, resuming from the last whole line when the
    connection is cut. When the server states the file's size, a stream that
    ends before it is a cut connection too (resumed, and a failure after the
    retries), never a quietly short file."""
    offset = 0
    failures = 0
    while True:
        try:
            with _open(url, offset) as r:
                if offset and r.status != 206:
                    raise OSError(f"server ignored the Range request ({r.status})")
                total = _expected_total(r, offset)
                for line in r:
                    if not line.endswith(b"\n"):
                        raise OSError("cut off inside a line")
                    offset += len(line)
                    yield line
            if total is not None and offset != total:
                raise OSError(f"the stream ended at byte {offset} of {total}")
            return
        except (OSError, urllib.error.URLError) as e:
            failures += 1
            if failures > retries:
                raise
            dl.say(f"fetch: {e}; resuming at byte {offset} ({failures}/{retries})")
            time.sleep(min(30, 2 * failures))


def file_lines(path: Path):
    with open(path, "rb") as f:
        yield from f


def fetch_wiktionary(cfg: dict, out: Path, source: str | None) -> dict:
    wk = cfg["sources"]["wiktionary"]
    lines = file_lines(Path(source)) if source else stream_lines(wk["url"])
    seen = kept = bad = 0
    with open(out, "wb") as raw, gzip.GzipFile(
            filename="", mode="wb", fileobj=raw, compresslevel=6, mtime=0) as gz:
        for raw in lines:
            seen += 1
            try:
                rec = json.loads(raw)
            except ValueError:
                bad += 1
                continue
            lean = prune(rec, cfg)
            if lean is None:
                continue
            kept += 1
            gz.write((dl.jdump(lean) + "\n").encode("utf-8"))
            if seen % 100000 == 0:
                dl.say(f"fetch: {seen} lines read, {kept} kept")
    return {"lines_read": seen, "lines_kept": kept, "lines_unreadable": bad}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang", help="language code, like es")
    ap.add_argument("--work", required=True, help="working folder (never inside the repo)")
    ap.add_argument("--input", help="a local kaikki JSONL file to read instead of the URL")
    ap.add_argument("--config", help="a config file (default tools/dictionary_langs/<lang>.yaml)")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    wk = cfg["sources"]["wiktionary"]
    if args.input:
        st = Path(args.input).stat()
        info = {"last_modified": None, "date": time.strftime("%Y-%m-%d", time.gmtime(st.st_mtime)),
                "bytes": st.st_size}
    else:
        info = head(wk["url"])
    counts = fetch_wiktionary(cfg, work / "wiktionary.jsonl.gz", args.input)
    sources = {"wiktionary": {"url": wk["url"], "licence": wk["licence"],
                              "licence_url": wk["licence_url"],
                              "fetched": time.strftime("%Y-%m-%d", time.gmtime()),
                              "local_input": bool(args.input), **info, **counts}}
    (work / "sources.json").write_text(
        json.dumps({"language": cfg["language"], "sources": sources, "measure": m.done()},
                   indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"fetch {cfg['language']}: {counts['lines_read']} lines read, "
          f"{counts['lines_kept']} kept, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
