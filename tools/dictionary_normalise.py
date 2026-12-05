#!/usr/bin/env python3
"""Step 3 of the dictionary pipeline: the reading and the IPA of every entry,
from the app's own engines and from nowhere else (wiki/Plan-Dictionary.md,
owner decision 9).

    python3 tools/dictionary_normalise.py es --work /tmp/dict-work

Reads `<work>/<lang>/entries.jsonl.gz` (`entries-examples.jsonl.gz` when the
language has a Tatoeba source), writes
`<work>/<lang>/entries-normalised.jsonl.gz` and `normalise-report.json`.

* `ipa`: the broad IPA, from `tools/transcribe.py` (`transcribe(headword,
  language)`), the engine the decks' `ipa` fields are written with.
* `ph`: the narrow `[ ... ]` form, the language's rules file
  (`engines.phonetic_rules`, `decks/<lang>/<lang>-phonetics.yaml`) applied to
  the broad IPA exactly as `tools/derive_phonetic.py` does for a card.
* `rd`: the reading in Latin letters, only for a language whose
  `engines.reading` is true and only when it differs from the headword. With
  `engines.reading_source: "head_template"` (Japanese) it is instead the
  reading the source gives (the converter's `rs`: the head template's kana, or
  the headword's ruby), in any script, and the IPA is made from that reading.

Hints (optional, never shipped; the converter leaves them on the entry as `ih`
and `ht` and this step removes them): `engines.ipa_input: "stressed_form"` hands
the engine the headword's canonical form with marks (Russian stress);
`engines.ipa_hint: "head_template_tr"` hands it the source's romanisation.

Wiktionary's own pronunciation is not even fetched. An entry the engine gives
nothing for (or whose output is not IPA) ships without the field and is listed
in the report. No value is ever guessed or typed.

Stdlib and PyYAML only (the engines are this repo's own tools).
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

ROOT = dl.ROOT
# What the broad IPA may hold: letters, IPA marks, stress, length, spaces.
IPA_OK = re.compile(r"[^\W\d_]|[ʰ-˿̀-ͯ͜͡ ˈˌːˑ.\-]")


def _kana_fold(text: str) -> str:
    return "".join(chr(ord(c) - 0x60) if "\u30a1" <= c <= "\u30f6" else c for c in text)


def _all_kana(text: str) -> bool:
    return bool(text) and all("\u3041" <= c <= "\u309f" or "\u30a1" <= c <= "\u30fa"
                              or c in "\u30fc\u30fb" for c in text)


def _ipa_text(s: str) -> bool:
    return bool(s) and all(IPA_OK.fullmatch(c) for c in s)


class Engines:
    """The language's engines, loaded once."""

    def __init__(self, cfg: dict) -> None:
        self.cfg = cfg
        self.lang = cfg["language"]
        eng = cfg["engines"]
        self.transcribe = None
        if eng.get("ipa") == "transcribe":
            import transcribe  # noqa: PLC0415 (the repo's own tool)
            self.transcribe = transcribe.transcribe
        elif eng.get("ipa"):
            raise dl.ConfigError(f"engines.ipa {eng['ipa']!r} is not an engine")
        self.reading = bool(eng.get("reading"))
        self.reading_source = eng.get("reading_source") == "head_template"
        self.use_ih = eng.get("ipa_input") == "stressed_form"
        self.use_ht = eng.get("ipa_hint") == "head_template_tr"
        self.rules = None
        rules_path = eng.get("phonetic_rules")
        if rules_path:
            import derive_phonetic  # noqa: PLC0415
            self.derive = derive_phonetic.derive
            self.rules = derive_phonetic.load_rules(ROOT / rules_path).rules

    def one(self, word: str, hint: str | None = None,
            reading: str | None = None) -> tuple[dict, str | None]:
        """The fields the engines give [word], and why one is missing. [hint] is
        handed to the engine as its hint argument; [reading] (the source's, for
        `reading_source`) is what the engine transcribes instead of [word], and
        ships as `rd` when it differs from [word]."""
        out: dict = {}
        if self.transcribe is None:
            return out, "no ipa engine configured"
        if self.reading_source and not reading and not _all_kana(word):
            # No source reading and a headword with Latin letters, digits or Han:
            # transcribing it would give a wrong IPA (Tシャツ, 3Dプリンター).
            return out, "no source reading and the headword is not kana"
        try:
            if reading:
                t = self.transcribe(reading, self.lang)
            elif hint:
                t = self.transcribe(word, self.lang, hint)
            else:
                t = self.transcribe(word, self.lang)
        except Exception as e:  # noqa: BLE001 (an engine bug is reported, never fatal)
            return out, f"engine error: {type(e).__name__}"
        ipa = (t.ipa or "").strip()
        if not ipa:
            return out, "engine gave no IPA"
        if not _ipa_text(ipa):
            return out, "engine output is not IPA"
        out["ipa"] = ipa
        if reading:
            # A respelling of the headword (あか for アカ) adds nothing: no `rd`.
            if _kana_fold(reading) != _kana_fold(word):
                out["rd"] = reading
        elif self.reading and not self.reading_source and t.reading and t.reading != word:
            out["rd"] = t.reading
        if self.rules is not None:
            form, _outcome = self.derive(ipa, self.rules)
            if form:
                out["ph"] = form
        return out, None


def normalise(cfg: dict, entries):
    eng = Engines(cfg)
    stats: Counter[str] = Counter()
    missing: dict[str, list[str]] = {}
    out = []
    for e in entries:
        stats["entries"] += 1
        ih, ht, rs = e.pop("ih", None), e.pop("ht", None), e.pop("rs", None)
        hint = (ih if eng.use_ih and ih else None) or (ht if eng.use_ht and ht else None)
        fields, why = eng.one(e["h"], hint, rs if eng.reading_source else None)
        if why:
            stats["without ipa"] += 1
            missing.setdefault(why, []).append(e["h"])
        else:
            stats["with ipa"] += 1
            if "ph" in fields:
                stats["with phonetic"] += 1
            if "rd" in fields:
                stats["with reading"] += 1
        e.update(fields)
        out.append(e)
    report = {"stats": dict(stats),
              "missing": {w: {"count": len(v), "examples": v[:30]} for w, v in missing.items()}}
    return out, report


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--config")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    entries, report = normalise(cfg, dl.read_jsonl_gz(dl.entries_path(work, cfg)))
    dl.gz_write(work / "entries-normalised.jsonl.gz",
                "".join(dl.jdump(e) + "\n" for e in entries).encode("utf-8"))
    report["measure"] = m.done()
    (work / "normalise-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"normalise {cfg['language']}: {report['stats']}, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
