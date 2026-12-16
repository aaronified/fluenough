#!/usr/bin/env python3
"""Cut one language out of kaikki.org's raw wiktextract dump, for a language
that has no extract of its own on kaikki.org (a 404 at its name): the same
records the per-language extracts hold.

    python3 tools/dictionary_rawfilter.py mai --out /tmp/mai-raw.jsonl

Streams `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz` (all
languages, about 3 GB gzip, never kept) and writes the lines whose
`lang_code` is the code, plain JSONL; the file's modification time is set to
the dump's Last-Modified so `dictionary_fetch.py --input` records that date as
the pack's version. Then run `dictionary_run.py <lang> --input <file> ...`.
Stdlib only.
"""

from __future__ import annotations

import argparse
import calendar
import email.utils
import gzip
import os
import sys
import urllib.request

URL = "https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz"
USER_AGENT = "fluenough-dictionary-tools (open-source, wiktextract reader)"


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang_code")
    ap.add_argument("--out", required=True)
    ap.add_argument("--url", default=URL)
    args = ap.parse_args(argv)
    req = urllib.request.Request(args.url, headers={"User-Agent": USER_AGENT})
    needles = (f'"lang_code": "{args.lang_code}"'.encode(), f'"lang_code":"{args.lang_code}"'.encode())
    kept = 0
    tmp = args.out + ".part"
    with urllib.request.urlopen(req, timeout=120) as r, open(tmp, "wb") as out:
        modified = r.headers.get("Last-Modified")
        for line in gzip.GzipFile(fileobj=r):
            if any(n in line for n in needles):
                out.write(line)
                kept += 1
    if modified:
        t = calendar.timegm(email.utils.parsedate(modified))
        os.utime(tmp, (t, t))
    os.replace(tmp, args.out)       # a cut connection raises above and leaves no output file
    print(f"rawfilter {args.lang_code}: {kept} lines, dump of {modified}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
