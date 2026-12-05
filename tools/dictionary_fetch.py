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
import bz2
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
# Kept only when the config asks for them (`filters.headword_form`,
# `engines.ipa_hint`, `engines.reading_source`), so other languages' extracts
# do not change: a record's soft-redirect targets, the head templates' first
# arguments and `tr`, and a form's `ruby`.
HEAD_ARGS = ("1", "2", "tr", "head")
USER_AGENT = "fluenough-dictionary-tools (open-source, wiktextract reader)"


def _words(items: object) -> list[str]:
    """kaikki's `synonyms`, `derived` and so on are lists of {word, ...} (or of
    plain strings in some extracts)."""
    out = []
    for it in items if isinstance(items, list) else []:
        w = it.get("word") if isinstance(it, dict) else it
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
    eng = cfg.get("engines") or {}
    keep_head = eng.get("ipa_hint") == "head_template_tr" or eng.get("reading_source") == "head_template"
    keep_ruby = eng.get("reading_source") == "head_template"
    if cfg["filters"].get("headword_form") and isinstance(rec.get("redirects"), list):
        out["redirects"] = [t for t in rec["redirects"] if isinstance(t, str)]
    if keep_head:
        heads = []
        for t in rec.get("head_templates") or []:
            args = t.get("args") if isinstance(t, dict) else None
            if isinstance(args, dict):
                heads.append({"name": t.get("name", ""),
                              "args": {k: args[k] for k in HEAD_ARGS if isinstance(args.get(k), str)}})
        if heads:
            out["head_templates"] = heads
    for key in ("derived", "related", "synonyms", "antonyms"):
        if key in out:
            out[key] = _words(out[key])
    forms = []
    for f in rec.get("forms") or []:
        if isinstance(f, dict) and isinstance(f.get("form"), str):
            row = {k: f[k] for k in ("form", "tags") if k in f}
            if keep_ruby and isinstance(f.get("ruby"), list):
                row["ruby"] = f["ruby"]
            forms.append(row)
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


def stream_bz2_lines(url: str, retries: int = 4):
    """The lines of a .bz2 file at [url] (or a local path), decompressed as it
    arrives. Every stream of a multi-stream file is read (pbzip2 writes
    several), and the file must end exactly at the end of a stream and, when
    the server states its size, at that many bytes: a cut connection or a
    truncated file raises OSError. Before the first line has been given out the
    transfer starts over (up to [retries] times); after it, the error goes to
    the caller, so a short file is never taken for the whole one."""
    for attempt in range(retries + 1):
        n = 0
        try:
            src = open(url, "rb") if "://" not in url else _open(url, 0)
            with src as r:
                total = None
                if "://" in url:
                    cl = r.headers.get("Content-Length")
                    if cl and cl.isdigit() and not r.headers.get("Content-Encoding"):
                        total = int(cl)
                dec = bz2.BZ2Decompressor()
                fed = 0          # bytes given to the current stream's decompressor
                got = 0          # bytes read from the source
                buf = b""
                while True:
                    chunk = r.read(1 << 20)
                    if not chunk:
                        break
                    got += len(chunk)
                    data = chunk
                    while data:
                        fed += len(data)
                        buf += dec.decompress(data)
                        if dec.eof:
                            data = dec.unused_data
                            dec = bz2.BZ2Decompressor()
                            fed = 0
                        else:
                            data = b""
                    parts = buf.split(b"\n")
                    buf = parts.pop()
                    for line in parts:
                        n += 1
                        yield line.decode("utf-8")
                if fed:
                    raise OSError("the .bz2 stream is cut off before its end")
                if total is not None and got != total:
                    raise OSError(f"the transfer ended at byte {got} of {total}")
            if buf:
                yield buf.decode("utf-8")
            return
        except (OSError, urllib.error.URLError, EOFError, ValueError) as e:
            if n or attempt == retries:
                raise OSError(str(e)) from e
            dl.say(f"fetch: {e}; trying again ({attempt + 1}/{retries})")
            time.sleep(2 * (attempt + 1))


def tatoeba_urls(cfg: dict, local: str | None) -> dict:
    tb = cfg["sources"]["tatoeba"]
    base = local or tb["base_url"]
    a, b = tb["lang"], tb["translation"]
    return {"links": f"{base}/{a}/{a}-{b}_links.tsv.bz2",
            "sentences": f"{base}/{a}/{a}_sentences_detailed.tsv.bz2",
            "translations": f"{base}/{b}/{b}_sentences_detailed.tsv.bz2"}


def fetch_tatoeba(cfg: dict, out: Path, local: str | None = None) -> dict:
    """Tatoeba's sentences of the language that have a translation, as pairs.
    Three streams, none stored: the links (sentence id to translation id), the
    language's sentences (id, text, author), the translation language's
    sentences (only the ids the links name). A sentence is kept when it is
    short enough and has a translation; its translation is the oldest linked
    one. Each pair keeps the sentence id and author of both sides (CC BY 2.0 FR
    needs the credit)."""
    ex = cfg["examples"]["tatoeba"]
    urls = tatoeba_urls(cfg, local)
    link: dict[int, int] = {}
    for line in stream_bz2_lines(urls["links"]):
        a, _, b = line.partition("\t")
        if a.isdigit() and b.isdigit():
            ia, ib = int(a), int(b)
            if ia not in link or ib < link[ia]:
                link[ia] = ib
    sentences: dict[int, tuple[str, str]] = {}
    read = 0
    for line in stream_bz2_lines(urls["sentences"]):
        f = line.split("\t")
        if len(f) < 4 or not f[0].isdigit():
            continue
        read += 1
        sid = int(f[0])
        text = dl.nfc(f[2]).strip()
        if sid in link and 0 < len(text) <= ex["max_chars"]:
            sentences[sid] = (text, "" if f[3] == "\\N" else f[3])
    want = {link[i] for i in sentences}
    trans: dict[int, tuple[str, str]] = {}
    for line in stream_bz2_lines(urls["translations"]):
        f = line.split("\t")
        if len(f) >= 4 and f[0].isdigit() and int(f[0]) in want:
            trans[int(f[0])] = (dl.nfc(f[2]).strip(), "" if f[3] == "\\N" else f[3])
    n = 0
    with open(out, "wb") as raw, gzip.GzipFile(
            filename="", mode="wb", fileobj=raw, compresslevel=6, mtime=0) as gz:
        for sid in sorted(sentences):
            tid = link[sid]
            if tid not in trans or not trans[tid][0]:
                continue
            rec = {"id": sid, "t": sentences[sid][0], "tid": tid, "tr": trans[tid][0]}
            if sentences[sid][1]:
                rec["by"] = sentences[sid][1]
            if trans[tid][1]:
                rec["tby"] = trans[tid][1]
            gz.write((dl.jdump(rec) + "\n").encode("utf-8"))
            n += 1
    return {"sentences_read": read, "linked": len(link), "short_enough": len(sentences),
            "pairs_kept": n}


def _source_info(url: str, local: str | None) -> dict:
    if local or "://" not in url:
        st = Path(url).stat()
        return {"last_modified": None, "date": time.strftime("%Y-%m-%d", time.gmtime(st.st_mtime)),
                "bytes": st.st_size}
    return head(url)


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang", help="language code, like es")
    ap.add_argument("--work", required=True, help="working folder (never inside the repo)")
    ap.add_argument("--input", help="a local kaikki JSONL file to read instead of the URL")
    ap.add_argument("--tatoeba-dir", help="a local copy of Tatoeba's per_language folder (tests)")
    ap.add_argument("--source", choices=["all", "wiktionary", "tatoeba"], default="all",
                    help="which source to fetch (default: every one the config names)")
    ap.add_argument("--config", help="a config file (default tools/dictionary_langs/<lang>.yaml)")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    path = work / "sources.json"
    prev = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}
    sources = dict(prev.get("sources", {}))
    measure = dict(prev.get("measure_by_source", {}))
    fetched = time.strftime("%Y-%m-%d", time.gmtime())
    if args.source in ("all", "wiktionary"):
        t = dl.Measure()
        wk = cfg["sources"]["wiktionary"]
        info = _source_info(args.input or wk["url"], bool(args.input))
        counts = fetch_wiktionary(cfg, work / "wiktionary.jsonl.gz", args.input)
        sources["wiktionary"] = {"url": wk["url"], "licence": wk["licence"],
                                 "licence_url": wk["licence_url"], "fetched": fetched,
                                 "local_input": bool(args.input), **info, **counts}
        measure["wiktionary"] = t.done()
        print(f"fetch {cfg['language']} wiktionary: {counts}, {measure['wiktionary']}")
    if args.source in ("all", "tatoeba") and "tatoeba" in cfg["sources"]:
        t = dl.Measure()
        tb = cfg["sources"]["tatoeba"]
        urls = tatoeba_urls(cfg, args.tatoeba_dir)
        info = _source_info(urls["sentences"], bool(args.tatoeba_dir))
        counts = fetch_tatoeba(cfg, work / "tatoeba.jsonl.gz", args.tatoeba_dir)
        sources["tatoeba"] = {"url": tb["base_url"], "files": urls, "licence": tb["licence"],
                              "licence_url": tb["licence_url"], "fetched": fetched,
                              "local_input": bool(args.tatoeba_dir), **info, **counts}
        measure["tatoeba"] = t.done()
        print(f"fetch {cfg['language']} tatoeba: {counts}, {measure['tatoeba']}")
    path.write_text(json.dumps({"language": cfg["language"], "sources": sources,
                                "measure_by_source": measure, "measure": m.done()},
                               indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
