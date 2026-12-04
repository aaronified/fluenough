#!/usr/bin/env python3
"""Step 2 of the dictionary pipeline: convert the fetched extract to the
normalised entries (wiki/Plan-Dictionary.md, wiki/Dictionary-Pack-Format.md).

    python3 tools/dictionary_convert.py es --work /tmp/dict-work

Reads `<work>/<lang>/wiktionary.jsonl.gz` (from `dictionary_fetch.py`) and
writes `<work>/<lang>/entries.jsonl.gz` (one entry per line, sorted by nothing
yet) and `<work>/<lang>/convert-report.json`.

An **entry** is a base word and one part of speech. A record of the extract that
is only a form of another word (a plural, a conjugated form, an alternative
spelling) is never an entry: its form becomes a row of the base word's forms
table, which is also how the form becomes a search redirect. Several records
of one word and part of speech (Wiktionary's numbered etymologies) are merged
into one entry. Everything dropped is counted by reason in the report, with a
few examples, never silently.

No text is written or changed here: glosses, examples, etymology and forms are
the source's own, cut to the config's limits. Pronunciation is not read from
the source at all (`dictionary_normalise.py` fills it from the app's engines).

Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402

# Sense tags that say something the entry level already says, or nothing.
NOT_A_TAG = {"masculine", "feminine", "neuter", "form-of", "alt-of", "gloss-only"}
GENDER = {"masculine": "m", "feminine": "f", "neuter": "n"}
SKIP_EXAMPLES_PER_REASON = 12


class Skips:
    """Counts of what was dropped, by reason, with a few examples each."""

    def __init__(self) -> None:
        self.bare_pointers = 0   # kept senses that only point at another word
        self.counts: Counter[str] = Counter()
        self.examples: dict[str, list[str]] = defaultdict(list)

    def add(self, reason: str, what: str) -> None:
        self.counts[reason] += 1
        if len(self.examples[reason]) < SKIP_EXAMPLES_PER_REASON:
            self.examples[reason].append(what)

    def report(self) -> dict:
        return {r: {"count": n, "examples": self.examples[r]}
                for r, n in self.counts.most_common()}


_WIKI_LINK = re.compile(r"\[\[([^\[\]]*)\]\]")
_UNDERSCORE_PAREN = re.compile(r"_\(\(([^()]*)\)\)")
_LEFTOVER_MARKUP = ("[[", "]]", "{{", "}}")
_BARE_POINTER = re.compile(
    r"^[^:;]{0,80}\b(?:form|plural|singular|participle|tense|diminutive|"
    r"gerund|infinitive|person) of \S+$", re.IGNORECASE)


def clean_gloss(gloss: str) -> str | None:
    """A gloss without the source's wikitext residue, or None when markup is
    left after cleaning (the sense is then dropped). Language-neutral. A gloss
    with none of the residue is returned exactly as given."""
    if any(m in gloss for m in _LEFTOVER_MARKUP) or "_((" in gloss:
        prev = None
        while prev != gloss:     # innermost links first, so nesting resolves
            prev = gloss
            gloss = _WIKI_LINK.sub(lambda m: m.group(1).split("|")[-1], gloss)
        gloss = _UNDERSCORE_PAREN.sub(r" (\1)", gloss)
        gloss = re.sub(r" {2,}", " ", gloss).strip()
    if any(m in gloss for m in _LEFTOVER_MARKUP):
        return None
    return gloss


def is_bare_pointer(gloss: str) -> bool:
    """A gloss that is only a pointer such as "inflected form of -a"."""
    return bool(_BARE_POINTER.match(gloss))


def clean_etymology(text: str | None, word: str, lang_name: str, limit: int) -> str | None:
    """The etymology's own sentences. Wiktionary's extract starts many with an
    "Etymology tree" outline (one line per ancestor, ending with the word
    itself); that outline is removed, the sentences after it kept, cut at a
    sentence end under [limit] characters."""
    if not text:
        return None
    lines = [ln.strip() for ln in text.split("\n")]
    if lines and lines[0] == "Etymology tree":
        end = -1
        for i, ln in enumerate(lines[:60]):
            if ln == f"{lang_name} {word}":
                end = i
        if end >= 0:
            lines = lines[end + 1:]
        else:
            # No clear end of the outline: the text starts at the first line
            # that reads as a sentence.
            start = next((i for i, ln in enumerate(lines)
                          if len(ln.split()) >= 4 and ln.endswith(".")), len(lines))
            lines = lines[start:]
    out = " ".join(ln for ln in lines if ln)
    out = re.sub(r"\s+", " ", out).strip()
    if len(out) < 3:
        return None
    if len(out) > limit:
        cut = out[:limit]
        stop = max(cut.rfind(". "), cut.rfind("; "))
        out = cut[:stop + 1] if stop > limit // 3 else cut.rstrip() + "..."
    return out


def _form_tags(tags: object) -> list[str]:
    return sorted({t for t in tags if isinstance(t, str)}) if isinstance(tags, list) else []


def _script_rules(cfg: dict) -> list[tuple[str, tuple[str, ...]]]:
    """`filters.script_forms` as (lower-case tag, script prefixes) pairs."""
    return [(r["tag"].strip().lower(), tuple(r["scripts"]))
            for r in cfg["filters"].get("script_forms") or []]


def _in_scripts(text: str, scripts: tuple[str, ...]) -> bool:
    """Every letter of [text] is in one of [scripts]; at least one letter."""
    letters = 0
    for c in text:
        if unicodedata.category(c).startswith("L"):
            letters += 1
            name = unicodedata.name(c, "")
            if not any(name.startswith(x + " ") for x in scripts):
                return False
    return letters > 0


def convert_script_forms(rec: dict, cfg: dict, word: str, skips: "Skips | None" = None) -> list[str]:
    """The other-script spellings of one record's headword
    (`filters.script_forms`): the text of every form row that carries a
    configured tag and is written only in the listed scripts, NFC, in the
    source's order, without repeats. A row with the tag that fails the script
    test is dropped and counted. The source's own spelling is kept as given
    (with or without vowel marks); nothing is transliterated or generated."""
    rules = _script_rules(cfg)
    out: list[str] = []
    if not rules:
        return out
    for f in rec.get("forms") or []:
        tags = {t.lower() for t in f.get("tags") or [] if isinstance(t, str)}
        form = dl.nfc(f.get("form", "")).strip()
        for tag, scripts in rules:
            if tag not in tags:
                continue
            if form and _in_scripts(form, scripts):
                if form != word and form not in out:
                    out.append(form)
            elif skips is not None:
                skips.add(f"script form dropped: not in the scripts listed for tag {tag}", form or "?")
            break
    return out


def convert_forms(rec: dict, cfg: dict, word: str, skips: "Skips | None" = None) -> list[list]:
    """The forms table rows of one record: [form, [tags]]."""
    drop = set(cfg["filters"]["drop_form_tags"])
    # `filters.form_strip` (optional): patterns removed from a form's text, for
    # a source that writes a note after the form (Bengali's `মাসটি (maśṭa
    # (colloquial), maśṭi (formal))`).
    strip = [re.compile(p) for p in cfg["filters"].get("form_strip", [])]
    # `filters.forms_in_script` (optional, default false): a form with a letter
    # outside the config's scripts is dropped (table notes and romanisations a
    # source writes in the forms list).
    in_script = bool(cfg["filters"].get("forms_in_script"))
    routed = {tag for tag, _ in _script_rules(cfg)}
    rows: list[list] = []
    seen = set()
    for f in rec.get("forms") or []:
        # A row routed to the headword's other-script spellings is not a form.
        if routed and routed & {t.lower() for t in f.get("tags") or [] if isinstance(t, str)}:
            continue
        form = dl.nfc(f.get("form", ""))
        for pat in strip:
            form = pat.sub("", form)
        form = form.strip()
        if in_script and form and not dl.script_ok(form, cfg):
            if skips is not None:
                skips.add("form dropped: not in the language's script", form)
            continue
        tags = _form_tags(f.get("tags"))
        if not form or form == "-" or form == word and not tags:
            continue
        if drop & set(tags):
            continue
        key = (form, tuple(tags))
        if key in seen:
            continue
        seen.add(key)
        rows.append([form, tags])
    return rows


def convert_senses(rec: dict, cfg: dict, skips: Skips, word: str, blocker=None):
    """(senses, redirects, gender set, (senses seen, senses dropped for a
    sensitive tag)) of one record. A sense that is a form of another word is a
    redirect: (base word, kind, tags). An example the blocker refuses is dropped
    (see `dl.Blocker`); the sense stays."""
    flt = cfg["filters"]
    drop = flt["drop_sense_tags"]
    sensitive = (cfg.get("examples") or {}).get("sensitive_tags", [])
    n_seen = n_sensitive = 0
    senses: list[dict] = []
    redirects: list[tuple[str, str, list[str]]] = []
    genders: set[str] = set()
    for s in rec.get("senses") or []:
        tags = [t for t in s.get("tags") or [] if isinstance(t, str)]
        # Tags and the raw tags (the source's own words) are judged alike.
        all_tags = tags + [t for t in s.get("raw_tags") or [] if isinstance(t, str)]
        bad = dl.dropped_tags(all_tags, drop)
        if not (s.get("form_of") or s.get("alt_of")):
            n_seen += 1
        if bad:
            skips.add(f"sense dropped: tagged {bad[0]}", word)
            if dl.dropped_tags(all_tags, sensitive):
                n_sensitive += 1
            continue
        for key, kind in (("form_of", "form"), ("alt_of", "alt")):
            if s.get(key):
                for tgt in s[key]:
                    base = tgt.get("word") if isinstance(tgt, dict) else None
                    if isinstance(base, str) and base:
                        rtags = [t for t in tags if t not in NOT_A_TAG]
                        redirects.append((dl.nfc(base), kind, rtags))
                break
        else:
            glosses = [g.strip() for g in s.get("glosses") or [] if isinstance(g, str) and g.strip()]
            if not glosses:
                skips.add("sense dropped: no gloss", word)
                continue
            gloss = ": ".join(glosses[-2:]) if len(glosses) > 1 else glosses[0]
            gloss = clean_gloss(gloss)
            if not gloss:
                skips.add("gloss holds unparsed markup", word)
                continue
            if is_bare_pointer(gloss):
                skips.bare_pointers += 1
            sense = {"g": gloss[:300]}
            stags = [t for t in tags if t not in NOT_A_TAG]
            stags += [t for t in s.get("topics") or [] if isinstance(t, str) and t not in stags]
            if stags:
                sense["t"] = stags
            exs = []
            for e in s.get("examples") or []:
                text = (e.get("text") or "").strip()
                tr = (e.get("translation") or e.get("english") or "").strip()
                if e.get("type") not in (None, "example") or not text or not tr:
                    continue
                if len(text) > flt["example_max_chars"] or len(tr) > flt["example_max_chars"] * 1.3:
                    continue
                if blocker is not None:
                    why = blocker.reason(text, "t") or blocker.reason(tr, "tr")
                    if why:
                        skips.add("example dropped: a blocked word, link or number", word)
                        continue
                exs.append({"t": text, "tr": tr, "s": "w"})
            if exs:
                sense["ex"] = exs[:flt["max_examples_per_sense"]]
            syn = [w for w in s.get("synonyms") or [] if isinstance(w, str)][:5]
            if syn:
                sense["syn"] = syn
            senses.append(sense)
        for t in tags:
            if t in GENDER:
                genders.add(GENDER[t])
    return senses, redirects, genders, (n_seen, n_sensitive)


def convert(cfg: dict, records) -> tuple[list[dict], dict]:
    flt = cfg["filters"]
    lang_name = cfg["sources"]["wiktionary"]["dump"]
    skips = Skips()
    blocker = dl.Blocker(cfg)
    share = (cfg.get("examples") or {}).get("sensitive_share", 0.5)
    entries: dict[tuple[str, str], dict] = {}
    redirects: list[tuple[str, str, str, str, list[str]]] = []   # (form, pos, base, kind, tags)
    n_records = 0
    seen_n: dict[tuple[str, str], int] = {}
    sens_n: dict[tuple[str, str], int] = {}
    for rec in records:
        n_records += 1
        word = dl.nfc(rec.get("word", "")).strip()
        pos = flt["pos"].get(rec.get("pos"))
        if not word or pos is None:
            skips.add("record dropped: no word or part of speech not kept", word or "?")
            continue
        if not dl.script_ok(word, cfg):
            skips.add("record dropped: headword not in the language's script", word)
            continue
        senses, reds, genders, counts = convert_senses(rec, cfg, skips, word, blocker)
        seen_n[(word, pos)] = seen_n.get((word, pos), 0) + counts[0]
        sens_n[(word, pos)] = sens_n.get((word, pos), 0) + counts[1]
        for base, kind, tags in reds:
            redirects.append((word, pos, base, kind, tags))
        if not senses:
            if not reds:
                skips.add("record dropped: no usable sense", word)
            continue
        e = entries.setdefault((word, pos), {
            "id": f"{word}#{pos}", "h": word, "p": pos, "s": [], "fm": [], "ety": [],
            "_gender": set(), "_der": [], "_rel": [], "_ant": []})
        e["s"].extend(senses)
        e["_gender"] |= genders
        for hf in convert_script_forms(rec, cfg, word, skips):
            e.setdefault("_hf", [])
            if hf not in e["_hf"]:
                e["_hf"].append(hf)
        have = {(f[0], tuple(f[1])) for f in e["fm"]}
        for row in convert_forms(rec, cfg, word, skips):
            if (row[0], tuple(row[1])) not in have:
                e["fm"].append(row)
                have.add((row[0], tuple(row[1])))
        ety = clean_etymology(rec.get("etymology_text"), word, lang_name, flt["etymology_max_chars"])
        if ety and ety not in e["ety"]:
            e["ety"].append(ety)
        for src, dst in (("derived", "_der"), ("related", "_rel"), ("antonyms", "_ant")):
            for w in rec.get(src) or []:
                if w not in e[dst] and w != word:
                    e[dst].append(dl.nfc(w))
        for w in rec.get("synonyms") or []:
            if w not in e["_rel"] and w != word:
                e["_rel"].append(dl.nfc(w))
    # Redirects: each form becomes a row of its base word.
    by_word: dict[str, list[dict]] = defaultdict(list)
    for (w, _), e in entries.items():
        by_word[w].append(e)
    added = unresolved = already = 0
    for form, pos, base, kind, tags in redirects:
        targets = [e for e in by_word.get(base, []) if e["p"] == pos] or by_word.get(base, [])
        if not targets:
            unresolved += 1
            skips.add("form not kept: its base word is not an entry", f"{form} -> {base}")
            continue
        if form == base:
            continue
        e = targets[0]
        if any(f[0] == form for f in e["fm"]):
            already += 1
            continue
        row_tags = tags if kind == "form" else sorted(set(tags) | {"alternative"})
        e["fm"].append([form, row_tags])
        added += 1
    out: list[dict] = []
    n_hf_entries = n_hf = n_hf_marks = 0
    for key, e in entries.items():
        # Sensitive: mostly vulgar, slur or derogatory senses, or a headword the
        # blocker would refuse. It keeps its Wiktionary content, no Tatoeba.
        if (sens_n.get(key, 0) and sens_n[key] >= share * seen_n[key]) or blocker.reason(e["h"], "t"):
            e["sx"] = True
        e["s"] = e["s"][:flt["max_senses"]]
        if not e["s"]:
            skips.add("entry dropped: no sense left", e["h"])
            continue
        g = e.pop("_gender")
        if g:
            e["g"] = "".join(sorted(g, key="mfn".index))
        e["fm"] = e["fm"][:flt["max_forms"]]
        if not e["fm"]:
            del e["fm"]
        hf = e.pop("_hf", [])
        if hf:
            e["hf"] = hf
            n_hf_entries += 1
            n_hf += len(hf)
            n_hf_marks += sum(1 for x in hf if any(unicodedata.category(c) == "Mn" for c in x))
        ety = " ".join(e.pop("ety"))
        if ety:
            e["ety"] = ety[:flt["etymology_max_chars"] * 2]
        rel = {}
        for key, name in (("_rel", "rel"), ("_der", "der"), ("_ant", "ant")):
            vals = e.pop(key)[:flt["max_related"]]
            if vals:
                rel[name] = vals
        if rel:
            e["rel"] = rel
        # Examples: at most max_examples_per_entry across the senses.
        left = flt["max_examples_per_entry"]
        for s in e["s"]:
            if "ex" in s:
                s["ex"] = s["ex"][:left]
                left -= len(s["ex"])
                if not s["ex"]:
                    del s["ex"]
        out.append(e)
    stats = {"records_read": n_records, "entries": len(out),
             "form_rows_added_from_form_records": added,
             "form_records_already_in_table": already,
             "form_records_unresolved": unresolved,
             "senses_bare_form_pointer": skips.bare_pointers}
    if flt.get("script_forms"):
        # For native review: the source's spelling is kept as given, so some
        # other-script spellings carry vowel marks and some do not.
        stats["other_script_entries"] = n_hf_entries
        stats["other_script_spellings"] = n_hf
        stats["other_script_spellings_with_vowel_marks"] = n_hf_marks
    return out, {"stats": stats, "skipped": skips.report()}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("lang")
    ap.add_argument("--work", required=True)
    ap.add_argument("--config")
    ap.add_argument("--input", help="extract to read (default <work>/<lang>/wiktionary.jsonl.gz)")
    args = ap.parse_args(argv)
    m = dl.Measure()
    try:
        cfg = dl.load_config(args.config or args.lang)
    except dl.ConfigError as e:
        print(e, file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    src = Path(args.input) if args.input else work / "wiktionary.jsonl.gz"
    entries, report = convert(cfg, dl.read_jsonl_gz(src))
    dl.gz_write(work / "entries.jsonl.gz",
                "".join(dl.jdump(e) + "\n" for e in entries).encode("utf-8"))
    report["measure"] = m.done()
    (work / "convert-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"convert {cfg['language']}: {report['stats']}, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
