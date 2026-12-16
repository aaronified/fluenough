#!/usr/bin/env python3
"""Optional step after fetch: words of a thin language that Wiktionary lists only
in the translation tables of English entries (a red link in the language's own
Wiktionary), as extra entries of the pack, each marked with its source `x`.

    python3 tools/dictionary_translations.py kn --work /tmp/dict-work
    python3 tools/dictionary_translations.py kn --work W --input raw-translations.jsonl

Reads the config's `sources.translations` block (`lang_code`, `url`, licence), the
extract `<work>/<lang>/wiktionary.jsonl.gz` (the headwords and forms that already
have their own entry), and either `--input` (a local raw-wiktextract file, plain
or .gz, or a file of `{"w","en","pos","sense","tags","src_lang"}` lines that this
tool wrote before) or the config's `url` (the raw wiktextract dump of
kaikki.org, streamed, never kept). Writes `<work>/<lang>/translations.jsonl.gz`,
kaikki-shaped records the converter reads: `word`, `pos` (the English entry's),
one sense per English headword with the translation's disambiguation as a tag,
and `src: "x"`; and `translations-report.json`.

Never typed or composed: a record exists only because an English Wiktionary entry
lists the word. A word is skipped when it already has its own entry (headword or
a form), is not wholly in the language's script, has a Latin letter, looks like a
sentence, carries a dropped tag, or its English gloss hits the English block
list. Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import gzip
import json
import re
import sys
import unicodedata
import urllib.request
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

USER_AGENT = "fluenough-dictionary-tools (open-source, wiktextract reader)"
# English parts of speech that can carry a translation into a headword.
POS_OK = {"noun", "verb", "adj", "adv", "pron", "prep", "conj", "intj", "num", "det",
          "particle", "phrase", "proverb", "postp"}
MAX_WORDS_IN_HEADWORD = 4
MAX_SENSES = 8
MAX_EN_WORDS = 2
MAX_SENSE_TAG = 48


def _lines(path_or_url: str):
    if path_or_url.startswith(("http://", "https://")):
        req = urllib.request.Request(path_or_url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            stream = gzip.GzipFile(fileobj=r) if path_or_url.endswith(".gz") else r
            yield from stream
        return
    p = Path(path_or_url)
    opener = gzip.open if p.suffix == ".gz" else open
    with opener(p, "rb") as f:
        yield from f


def read_translations(source: str, lang_code: str):
    """Yields {w, en, pos, sense, tags} for every translation into [lang_code] in
    an English-headword entry of the raw extract (or of a file this tool wrote)."""
    needle = f'"{lang_code}"'.encode()
    for line in _lines(source):
        ours = line.startswith(b'{"w"')     # a prefiltered file: one row per translation
        if not ours and (b'"translations"' not in line or needle not in line):
            continue
        try:
            r = json.loads(line)
        except ValueError:
            continue
        if ours:
            if r.get("src_lang", "en") == "en":
                yield r
            continue
        if r.get("lang_code") != "en":
            continue
        for t in r.get("translations") or []:
            if isinstance(t, dict) and t.get("lang_code") == lang_code and isinstance(t.get("word"), str):
                yield {"w": t["word"], "en": r.get("word"), "pos": r.get("pos"),
                       "sense": t.get("sense"), "tags": [*(t.get("tags") or []), *(t.get("raw_tags") or [])], "src_lang": "en"}


def own_words(extract: Path) -> set[str]:
    """Headwords and form spellings the language's own extract already has."""
    out: set[str] = set()
    for rec in dl.read_jsonl_gz(extract):
        out.add(dl.nfc(rec.get("word", "")))
        for f in rec.get("forms") or []:
            if isinstance(f, dict) and isinstance(f.get("form"), str):
                out.add(dl.nfc(f["form"]))
    return out


def build(cfg: dict, rows, have: set[str]) -> tuple[list[dict], dict]:
    flt = cfg["filters"]
    pos_map = flt["pos"]
    blocker = dl.Blocker(cfg)
    latin = any(sc.upper().startswith("LATIN") for sc in cfg["scripts"])
    drop = set(flt.get("drop_sense_tags", []))
    skip: Counter = Counter()
    per: dict[tuple[str, str], list[tuple[str, str | None]]] = defaultdict(list)
    seen_rows = 0
    for r in rows:
        seen_rows += 1
        w = dl.nfc((r.get("w") or "").strip())
        en = (r.get("en") or "").strip()
        pos = r.get("pos")
        if pos not in POS_OK or pos not in pos_map:
            skip["part of speech not kept"] += 1
            continue
        if not w or not en:
            skip["no word or English headword"] += 1
            continue
        if re.search(r"[:()\u2014]", en):
            skip["English headword is a page of another namespace or has markup"] += 1
            continue
        if pos in ("phrase", "proverb") or len(en.split()) > MAX_EN_WORDS:
            # Idioms and sayings are translated by paraphrase in these tables.
            skip["English headword is an idiom, saying or long phrase"] += 1
            continue
        if w in have:
            skip["already has its own entry or is a form"] += 1
            continue
        if re.search(r"[0-9()\[\]{}<>/\\@#,;:!?=+*_|~^$%&\"]", w) or w.startswith("-") or w.endswith("-") \
                or (not latin and re.search(r"[A-Za-z]", w)):
            skip["headword has a digit, punctuation or a Latin letter outside a Latin-script language"] += 1
            continue
        if "..." in w or "\u2026" in w or any(unicodedata.category(c) == "Nd" for c in w):
            skip["headword has a placeholder or a digit (a homonym number)"] += 1
            continue
        if len(w.split()) > MAX_WORDS_IN_HEADWORD or not dl.script_ok(w, cfg):
            skip["headword not wholly in the script, or too long"] += 1
            continue
        if dl.dropped_tags([*(r.get("tags") or []), r.get("sense") or ""], drop):
            skip["translation tagged with a dropped tag"] += 1
            continue
        if blocker.reason(en, "tr"):
            skip["English gloss on the block list"] += 1
            continue
        sense = (r.get("sense") or "").strip()
        sense = re.sub(r"\s+", " ", sense)
        if sense and (len(sense) > MAX_SENSE_TAG or blocker.reason(sense, "tr")
                      or sense.lower() in en.lower() or en.lower() in sense.lower()):
            sense = ""
        per[(w, pos_map[pos])].append((en, sense or None))
    out = []
    for (w, p), items in per.items():
        seen: set[str] = set()
        senses = []
        for en, sense in items:
            if en in seen or len(senses) >= MAX_SENSES:
                continue
            seen.add(en)
            s = {"glosses": [en]}
            if sense:
                s["tags"] = [sense]
            senses.append(s)
        # `pos` is kept in kaikki's own name so the converter maps it as for any record.
        kpos = next(k for k, v in pos_map.items() if v == p)
        out.append({"word": w, "pos": kpos, "lang_code": cfg["sources"]["translations"]["lang_code"],
                    "senses": senses, "src": "x"})
    out.sort(key=lambda x: (x["word"], x["pos"]))
    return out, {"rows_read": seen_rows, "entries": len(out), "skipped": dict(skip.most_common())}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--config")
    ap.add_argument("--input", help="a local raw-wiktextract file (or one this tool wrote), plain or .gz")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    tr = cfg["sources"].get("translations")
    if not tr:
        print(f"{cfg['language']}: the config has no sources.translations block", file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    extract = work / "wiktionary.jsonl.gz"
    if not extract.is_file():
        print(f"{extract} is missing: run dictionary_fetch.py first", file=sys.stderr)
        return 2
    have = own_words(extract)
    recs, rep = build(cfg, read_translations(args.input or tr["url"], tr["lang_code"]), have)
    dl.gz_write(work / "translations.jsonl.gz", "".join(dl.jdump(r) + "\n" for r in recs).encode("utf-8"))
    rep["measure"] = m.done()
    rep["source"] = {"input": args.input or tr["url"], "lang_code": tr["lang_code"]}
    (work / "translations-report.json").write_text(json.dumps(rep, indent=1, ensure_ascii=False) + "\n",
                                                   encoding="utf-8")
    print(f"translations {cfg['language']}: {rep['entries']} entries from {rep['rows_read']} rows, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
