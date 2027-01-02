#!/usr/bin/env python3
"""Shared parts of the dictionary pipeline (wiki/Plan-Dictionary.md and
wiki/Dictionary-Pack-Format.md): the per-language config, the search key and
the sort key of a headword, the measurements every tool reports.

The tools are `dictionary_fetch.py`, `dictionary_convert.py`,
`dictionary_normalise.py`, `dictionary_validate.py`, `dictionary_build.py` and
`dictionary_index.py`; `dictionary_run.py` runs them in order for one
language. No tool knows a language: everything a language needs is in its
config, `tools/dictionary_langs/<code>.yaml`. Stdlib and PyYAML only.
"""

from __future__ import annotations

import gzip
import hashlib
import json
import re
import resource
import sys
import time
import unicodedata
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
LANGS_DIR = Path(__file__).resolve().parent / "dictionary_langs"

# The pack format's version (Dictionary-Pack-Format.md). The app refuses a
# pack whose major number it does not know.
FORMAT_VERSION = 1

# Source codes inside a pack, and what each one is. The manifest repeats this
# table, so a reader needs nothing else to credit a field.
SOURCE_CODES = {
    "w": "wiktionary",     # Wiktionary, through kaikki.org's wiktextract extract
    "t": "tatoeba",        # Tatoeba sentences (stage 2)
    "d": "wikidata",       # Wikidata lexemes (stage 2)
    "e": "engine",         # the app's own IPA and reading engines
    "f": "frequency",      # the word counts that chose the headwords (`sources.frequency`);
    "f2": "frequency",     # one code per list
}


def monolingual(cfg: dict) -> bool:
    """Whether the meanings are in the language itself (`monolingual: true`,
    the English pack): nothing is translated, so examples have no `tr`."""
    return bool(cfg.get("monolingual"))


class ConfigError(Exception):
    pass


def config_path(lang: str) -> Path:
    return LANGS_DIR / f"{lang}.yaml"


def load_config(lang_or_path: str | Path) -> dict:
    """The config of a language by code (`es`) or by path, checked. Raises
    ConfigError saying what is wrong."""
    p = Path(lang_or_path)
    if not p.suffix:
        p = config_path(str(lang_or_path))
    try:
        cfg = yaml.safe_load(p.read_text(encoding="utf-8"))
    except (OSError, yaml.YAMLError) as e:
        raise ConfigError(f"{p}: {e}") from e
    check_config(cfg, p)
    lowercase_tags(cfg)
    return cfg


def lowercase_tags(cfg: dict) -> None:
    """The config's tag lists in lower case (tags are compared in lower case, so
    `Slang` in a config would never match): `filters.drop_sense_tags`,
    `filters.drop_form_tags`, `filters.keep_sense_tags`,
    `filters.forms_info_only_tags`, `examples.sensitive_tags`. Done once on
    load."""
    for block, key in (("filters", "drop_sense_tags"), ("filters", "drop_form_tags"),
                       ("filters", "keep_sense_tags"), ("filters", "forms_info_only_tags"),
                       ("examples", "sensitive_tags")):
        lst = (cfg.get(block) or {}).get(key)
        if isinstance(lst, list):
            cfg[block][key] = [t.lower() if isinstance(t, str) else t for t in lst]


def check_config(cfg: object, where: object = "config") -> None:
    def need(cond: bool, msg: str) -> None:
        if not cond:
            raise ConfigError(f"{where}: {msg}")

    need(isinstance(cfg, dict), "must be a mapping")
    need(cfg.get("schema") == 1, "schema must be 1")
    for key in ("language", "name"):
        need(isinstance(cfg.get(key), str) and cfg[key], f"{key} is required text")
    need(isinstance(cfg.get("scripts"), list) and cfg["scripts"]
         and all(isinstance(s, str) and s.isupper() for s in cfg["scripts"]),
         "scripts must be a list of upper-case Unicode script prefixes, like LATIN")
    pack = cfg.get("pack")
    need(isinstance(pack, dict), "pack is required")
    for key in ("licence", "licence_url", "min_app"):
        need(isinstance(pack.get(key), str) and pack[key], f"pack.{key} is required text")
    for key in ("shard_entries", "index_shard_keys", "budget_pack_bytes",
                "budget_file_bytes"):
        need(isinstance(pack.get(key), int) and pack[key] > 0,
             f"pack.{key} must be a positive number")
    rev = pack.get("revision")
    need(rev is None or (isinstance(rev, int) and 2 <= rev <= 9),
         "pack.revision is a number from 2 to 9")
    srcs = cfg.get("sources")
    need(isinstance(srcs, dict) and "wiktionary" in srcs,
         "sources must name wiktionary (the base)")
    for name, s in srcs.items():
        # Each frequency list has its own licence (checked below).
        if name != "frequency":
            need(isinstance(s, dict) and s.get("kind") and s.get("licence"),
                 f"sources.{name} needs kind and licence")
    wk = srcs["wiktionary"]
    for key in ("dump", "url", "lang_code", "page_url", "licence_url"):
        need(isinstance(wk.get(key), str) and wk[key], f"sources.wiktionary.{key} is required")
    need(isinstance(cfg.get("monolingual", False), bool), "monolingual must be true or false")
    tb = srcs.get("tatoeba")
    if tb is not None:
        keys = ["lang", "base_url", "licence_url", "page_url"]
        if not monolingual(cfg):
            keys.append("translation")
        for key in keys:
            need(isinstance(tb.get(key), str) and tb[key], f"sources.tatoeba.{key} is required")
        nsu = tb.get("native_speakers_url")
        need(nsu is None or (monolingual(cfg) and isinstance(nsu, str) and nsu),
             "sources.tatoeba.native_speakers_url is text, for a monolingual config")
        exs = (cfg.get("examples") or {}).get("tatoeba")
        need(isinstance(exs, dict), "sources.tatoeba needs an examples.tatoeba block")
        for key in ("max_per_entry", "max_chars", "min_words", "ideal_words", "max_words", "max_ngram"):
            need(isinstance(exs.get(key), int) and exs[key] > 0, f"examples.tatoeba.{key} must be a number")
        need(not (monolingual(cfg) and exs.get("require_gloss_match")),
             "examples.tatoeba.require_gloss_match needs translations, which a monolingual config has none of")
    fq = srcs.get("frequency")
    if fq is not None:
        need(isinstance(fq, dict), "sources.frequency must be a mapping")
        for key in ("words", "absent_rank"):
            need(isinstance(fq.get(key), int) and fq[key] > 0, f"sources.frequency.{key} must be a number")
        also = fq.get("also", [])
        need(isinstance(also, list) and all(isinstance(x, str) and x for x in also),
             "sources.frequency.also must be a list of words")
        lists = fq.get("lists")
        need(isinstance(lists, list) and 1 <= len(lists) <= 2, "sources.frequency.lists names one or two lists")
        for i, x in enumerate(lists):
            at = f"sources.frequency.lists[{i}]"
            need(isinstance(x, dict) and x.get("kind") in ("word_counts", "google_1gram"),
                 f"{at}.kind must be word_counts or google_1gram")
            for key in ("name", "licence", "licence_url", "page_url", "dump", "credit"):
                need(isinstance(x.get(key), str) and x[key], f"{at}.{key} is required text")
            files = x.get("files")
            need(isinstance(files, list) and files and all(
                isinstance(f, dict) and isinstance(f.get("url"), str) and f["url"]
                and isinstance(f.get("sha256"), str) and len(f["sha256"]) == 64 for f in files),
                f"{at}.files is a list of {{url, sha256}}")
            if x["kind"] == "google_1gram":
                years = x.get("years")
                need(isinstance(years, list) and len(years) == 2 and all(isinstance(y, int) for y in years)
                     and years[0] <= years[1], f"{at}.years is [from, to]")
    ex = cfg.get("examples")
    if ex is not None:
        need(isinstance(ex, dict), "examples must be a mapping")
        for key in ("block_words", "block_patterns", "block_phrases", "link_tlds", "sensitive_tags"):
            need(isinstance(ex.get(key, []), list) and all(isinstance(x, str) for x in ex.get(key, [])),
                 f"examples.{key} must be a list of text")
        for pat in [*ex.get("block_patterns", []), *ex.get("block_phrases", [])]:
            try:
                re.compile(pat)
            except re.error as e:
                raise ConfigError(f"{where}: examples block pattern {pat!r}: {e}") from e
        need(isinstance(ex.get("max_digits", 4), int), "examples.max_digits must be a number")
        need(isinstance(ex.get("sensitive_share", 0.5), (int, float)), "examples.sensitive_share must be a number")
        tbx = ex.get("tatoeba")
        if tbx is not None:
            need(isinstance(tbx.get("skip_pos", []), list), "examples.tatoeba.skip_pos must be a list")
            need(isinstance(tbx.get("exact_accent", False), bool),
                 "examples.tatoeba.exact_accent must be true or false")
            need(isinstance(tbx.get("exact_case", False), bool),
                 "examples.tatoeba.exact_case must be true or false")
            need(isinstance(tbx.get("tie_pos", []), list)
                 and all(isinstance(x, str) and x for x in tbx.get("tie_pos", [])),
                 "examples.tatoeba.tie_pos must be a list of part-of-speech codes")
            need(isinstance(tbx.get("require_gloss_match", False), bool),
                 "examples.tatoeba.require_gloss_match must be true or false")
    flt = cfg.get("filters")
    need(isinstance(flt, dict) and isinstance(flt.get("pos"), dict) and flt["pos"],
         "filters.pos must map kaikki's parts of speech to short codes")
    _check_filter_options(flt, where, need)
    for key in ("drop_sense_tags", "drop_form_tags"):
        need(isinstance(flt.get(key), list), f"filters.{key} must be a list")
    need(isinstance(flt.get("forms_in_script", False), bool), "filters.forms_in_script must be true or false")
    strip = flt.get("form_strip", [])
    need(isinstance(strip, list) and all(isinstance(x, str) for x in strip),
         "filters.form_strip must be a list of regular expressions")
    for pat in strip:
        try:
            re.compile(pat)
        except re.error as e:
            raise ConfigError(f"{where}: filters.form_strip {pat!r}: {e}") from e
    sf = flt.get("script_forms", [])
    need(isinstance(sf, list), "filters.script_forms must be a list")
    for i, item in enumerate(sf):
        need(isinstance(item, dict) and isinstance(item.get("tag"), str) and item["tag"].strip()
             and isinstance(item.get("scripts"), list) and item["scripts"]
             and all(isinstance(x, str) and x for x in item["scripts"]),
             f"filters.script_forms[{i}] must be {{tag: <text>, scripts: [<script name>, ...]}}")
        need(isinstance(item.get("exact_tags", False), bool),
             f"filters.script_forms[{i}].exact_tags must be true or false")
    for key in ("max_senses", "max_examples_per_sense", "max_examples_per_entry",
                "example_max_chars", "max_forms", "max_related",
                "etymology_max_chars"):
        need(isinstance(flt.get(key), int) and flt[key] >= 0, f"filters.{key} must be a number")
    eng = cfg.get("engines")
    need(isinstance(eng, dict), "engines is required")
    col = cfg.get("collation")
    need(isinstance(col, dict) and isinstance(col.get("alphabet"), list) and col["alphabet"]
         and all(isinstance(u, str) and u for u in col["alphabet"]),
         "collation.alphabet must be a list of letters in order")
    need(len(set(col["alphabet"])) == len(col["alphabet"]),
         "collation.alphabet has a repeated letter")
    need(col.get("sort", "alphabet") in SORT_MODES,
         f"collation.sort must be one of {', '.join(SORT_MODES)}")
    sr = cfg.get("search")
    need(isinstance(sr, dict) and isinstance(sr.get("strip_marks"), bool)
         and isinstance(sr.get("lowercase"), bool), "search.strip_marks and lowercase are required")
    for key in ("gloss_senses", "gloss_min_len", "gloss_max_entries_per_word"):
        need(isinstance(sr.get(key), int) and sr[key] > 0, f"search.{key} must be a number")
    fm = sr.get("fold_map")
    need(fm is None or (isinstance(fm, dict) and all(
        isinstance(k, str) and k and isinstance(v, str) for k, v in fm.items())),
         "search.fold_map must map text to text (a key is never empty)")
    dc = sr.get("drop_chars")
    need(dc is None or (isinstance(dc, list) and all(isinstance(x, str) and x for x in dc)),
         "search.drop_chars must be a list of text")
    need(isinstance(sr.get("kana_fold", False), bool), "search.kana_fold must be true or false")
    need(isinstance(sr.get("ignore_star", False), bool), "search.ignore_star must be true or false")
    lm = sr.get("lower_map")
    need(lm is None or (isinstance(lm, dict) and all(
        isinstance(k, str) and k and isinstance(v, str) for k, v in lm.items())),
         "search.lower_map must map text to text (a key is never empty)")
    wj = sr.get("word_joiners")
    need(wj is None or (isinstance(wj, list) and all(isinstance(x, str) and len(x) == 1 for x in wj)),
         "search.word_joiners must be a list of single characters")
    eng = cfg["engines"]
    need(eng.get("ipa_input") in (None, "stressed_form"),
         "engines.ipa_input must be stressed_form")
    need(eng.get("ipa_hint") in (None, "head_template_tr"),
         "engines.ipa_hint must be head_template_tr")
    need(eng.get("reading_source") in (None, "head_template"),
         "engines.reading_source must be head_template")
    seg = (cfg.get("examples") or {}).get("tatoeba") or {}
    need(seg.get("segmenter") in (None, "longest-match"),
         "examples.tatoeba.segmenter must be longest-match")
    gates = cfg.get("gates")
    need(gates is None or (isinstance(gates, dict) and isinstance(gates.get("strict_tr", False), bool)),
         "gates.strict_tr must be true or false")


def _check_filter_options(flt: dict, where: object, need) -> None:
    """The optional `filters.*` keys of the batch of 2026-12 (all absent by default)."""
    for key in ("headword_drop", "drop_gloss_patterns", "script_form_drop"):
        pats = flt.get(key, [])
        need(isinstance(pats, list) and all(isinstance(x, str) for x in pats),
             f"filters.{key} must be a list of regular expressions")
        for i, pat in enumerate(pats):
            try:
                re.compile(pat)
            except re.error as e:
                raise ConfigError(f"{where}: filters.{key}[{i}] {pat!r}: {e}") from e
    for key in ("gloss_sub", "etymology_sub"):
        gsub = flt.get(key)
        if gsub is not None:
            need(isinstance(gsub, list), f"filters.{key} must be a list")
            for i, item in enumerate(gsub):
                need(isinstance(item, dict) and isinstance(item.get("pattern"), str)
                     and isinstance(item.get("repl"), str),
                     f"filters.{key}[{i}] must be {{pattern: <regular expression>, repl: <text>}}")
                try:
                    re.compile(item["pattern"])
                except re.error as e:
                    raise ConfigError(f"{where}: filters.{key}[{i}] {item['pattern']!r}: {e}") from e
    need(isinstance(flt.get("synonyms_script_only", False), bool),
         "filters.synonyms_script_only must be true or false")
    fdr = flt.get("form_drop_rows")
    if fdr is not None:
        need(isinstance(fdr, list), "filters.form_drop_rows must be a list")
        for i, item in enumerate(fdr):
            need(isinstance(item, dict) and isinstance(item.get("tags"), list) and item["tags"]
                 and all(isinstance(x, str) and x for x in item["tags"])
                 and isinstance(item.get("exact_tags", False), bool)
                 and isinstance(item.get("single_char", False), bool),
                 f"filters.form_drop_rows[{i}] must be {{tags: [<tag>, ...], exact_tags: <bool>, single_char: <bool>}}")
    need(isinstance(flt.get("target_hyphen", False), bool), "filters.target_hyphen must be true or false")
    need(isinstance(flt.get("drop_all_caps_homographs", False), bool),
         "filters.drop_all_caps_homographs must be true or false")
    need(isinstance(flt.get("keep_all_caps", []), list)
         and all(isinstance(x, str) and x for x in flt.get("keep_all_caps", [])),
         "filters.keep_all_caps must be a list of headwords")
    need(isinstance(flt.get("keep_names", []), list)
         and all(isinstance(x, str) and x for x in flt.get("keep_names", [])),
         "filters.keep_names must be a list of proper nouns")
    need(isinstance(flt.get("drop_words", []), list)
         and all(isinstance(x, str) and x for x in flt.get("drop_words", [])),
         "filters.drop_words must be a list of headwords")
    fdm = flt.get("forms_dedupe_marks", False)
    need(isinstance(fdm, bool) or (isinstance(fdm, list) and fdm and all(
        isinstance(x, str) and len(x) == 1 and unicodedata.combining(x) for x in fdm)),
         "filters.forms_dedupe_marks must be true, false or a list of single combining marks "
         "(like [\"\u0301\"])")
    need(isinstance(flt.get("no_forms_pos", []), list)
         and all(isinstance(x, str) for x in flt.get("no_forms_pos", [])),
         "filters.no_forms_pos must be a list of part-of-speech codes")
    dst = flt.get("drop_sense_topics", [])
    need(isinstance(dst, list) and all(isinstance(x, str) and x.strip() for x in dst),
         "filters.drop_sense_topics must be a list of topics, like [\"sexuality\"]")
    need(flt.get("target_fold") in (None, "search", "marks"),
         "filters.target_fold must be search or marks")
    eq = flt.get("target_equiv", [])
    need(isinstance(eq, list) and all(isinstance(g, list) and len(g) >= 2
                                      and all(isinstance(x, str) and x for x in g) for g in eq),
         "filters.target_equiv must be a list of lists of equivalent text, like [[\"a\", \"b\"]]")
    fs = flt.get("form_split")
    if fs is not None:
        sep = fs.get("separator") if isinstance(fs, dict) else None
        need(isinstance(sep, str) and sep or (isinstance(sep, list) and sep
                                              and all(isinstance(x, str) and x for x in sep)),
             "filters.form_split must be {separator: <text or list of text>}")
    need(not eq or flt.get("target_fold"), "filters.target_equiv needs filters.target_fold")
    tfa = flt.get("target_first_alternative")
    need(tfa is None or (isinstance(tfa, str) and tfa),
         "filters.target_first_alternative must be the separator text, like a backslash")
    mfp = flt.get("max_forms_by_pos")
    need(mfp is None or (isinstance(mfp, dict) and all(
        k in set(flt["pos"].values()) and isinstance(v, int) and not isinstance(v, bool) and v >= 0
        for k, v in mfp.items())),
         "filters.max_forms_by_pos must map part-of-speech codes (values of filters.pos) to numbers")
    for key in ("keep_sense_tags", "forms_info_only_tags"):
        need(isinstance(flt.get(key, []), list)
             and all(isinstance(x, str) and x.strip() for x in flt.get(key, [])),
             f"filters.{key} must be a list of tags")
    gfo = flt.get("gloss_form_of")
    if gfo is not None:
        need(isinstance(gfo, list), "filters.gloss_form_of must be a list")
        for i, item in enumerate(gfo):
            need(isinstance(item, dict) and isinstance(item.get("pattern"), str)
                 and isinstance(item.get("prefixes", []), list)
                 and all(isinstance(x, str) and x.strip() for x in item.get("prefixes", [])),
                 f"filters.gloss_form_of[{i}] must be {{pattern: <regular expression>, prefixes: [<text>, ...]}}")
            try:
                rx = re.compile(item["pattern"])
            except re.error as e:
                raise ConfigError(f"{where}: filters.gloss_form_of[{i}] {item['pattern']!r}: {e}") from e
            need(rx.groups >= 2, f"filters.gloss_form_of[{i}].pattern needs two groups: "
                                 "the description, then the base word (a group that does not "
                                 "take part in a match makes the sense stay as it is)")
    hf = flt.get("headword_form")
    if hf is not None:
        need(isinstance(hf, dict) and isinstance(hf.get("tag"), str) and hf["tag"].strip()
             and isinstance(hf.get("scripts"), list) and hf["scripts"]
             and all(isinstance(x, str) and x for x in hf["scripts"]),
             "filters.headword_form must be {tag: <text>, scripts: [<script name>, ...]}")


# --- Words ---------------------------------------------------------------------

def nfc(text: str) -> str:
    return unicodedata.normalize("NFC", text)


_FOLD_MAPS: dict[int, tuple] = {}


def _fold_map(fm: dict) -> tuple:
    """(the map's object, its (key, value) pairs longest key first), cached per
    map object: keys and values are NFKD, as the text they are matched in."""
    hit = _FOLD_MAPS.get(id(fm))
    if hit is None or hit[0] is not fm:
        pairs = sorted(((unicodedata.normalize("NFKD", k), unicodedata.normalize("NFKD", v))
                        for k, v in fm.items()), key=lambda kv: (-len(kv[0]), kv[0]))
        hit = _FOLD_MAPS[id(fm)] = (fm, pairs)
    return hit


def _apply_fold_map(s: str, pairs: list) -> str:
    out: list[str] = []
    i = 0
    while i < len(s):
        for k, v in pairs:
            if s.startswith(k, i):
                out.append(v)
                i += len(k)
                break
        else:
            out.append(s[i])
            i += 1
    return "".join(out)


def fold(text: str, cfg: dict) -> str:
    """The search key of [text]: what a learner's typing is reduced to, and
    what the index's keys are reduced to (Dictionary-Pack-Format.md,
    "Search keys"). The app must do the same. The steps, in this order:
    1. NFKD (and, with `search.ignore_star`, leading `*` characters removed);
    2. `search.lower_map` (like the fold map of step 5, but before
    lower case: Turkish `I` to `\u0131`, `\u0130` to `i`); 3. lower case
    (`search.lowercase`); 4. `search.kana_fold` (katakana U+30A1..U+30F6 to
    hiragana, code point minus 0x60); 5. `search.fold_map` (keys matched in the
    text from the left, longest key first, one pass, the replacement is not
    looked at again); 6. `search.drop_chars` removed; 7. combining marks
    (combining class not 0) removed (`search.strip_marks`); 8. NFC. Steps 2, 4,
    5 and 6 are skipped when the config has no such key, which is the behaviour
    before they existed."""
    sr = cfg["search"]
    s = unicodedata.normalize("NFKD", text)
    if sr.get("ignore_star"):
        # Step 1b: leading `*` (reconstructed words, `*h\u2082\u00e9ws-`) is optional on both sides.
        s = s.lstrip("*")
    lm = sr.get("lower_map")
    if lm:
        s = _apply_fold_map(s, _fold_map(lm)[1])
    if sr["lowercase"]:
        s = s.lower()
    if sr.get("kana_fold"):
        s = "".join(chr(ord(c) - 0x60) if "\u30a1" <= c <= "\u30f6" else c for c in s)
    fm = sr.get("fold_map")
    if fm:
        s = _apply_fold_map(s, _fold_map(fm)[1])
    dc = sr.get("drop_chars")
    if dc:
        for d in dc:
            s = s.replace(unicodedata.normalize("NFKD", d), "")
    if sr["strip_marks"]:
        s = "".join(c for c in s if not unicodedata.combining(c))
    return unicodedata.normalize("NFC", s)


def english_fold_cfg(cfg: dict) -> dict:
    """[cfg] for folding English (the gloss index's keys and queries): the
    language's fold without `search.lower_map`, which maps the language's own
    letters (Turkish `I`) and would break English words (`Island`)."""
    sr = cfg["search"]
    if not sr.get("lower_map"):
        return cfg
    return {**cfg, "search": {k: v for k, v in sr.items() if k != "lower_map"}}


def has_latin(text: str) -> bool:
    return any(unicodedata.name(c, "").startswith("LATIN ") for c in text)


def reading_keys(reading: str, cfg: dict) -> list[str]:
    """The search keys of an entry's Latin reading: the reading as the language
    folds text, and the reading with its marks removed. `strip_marks` is for
    the headword's script (false for the Indic scripts, whose marks are
    letters), but a reading is Latin text with diacritics (`bhāt`, `pôṛe`) that
    a learner types without them (`bhat`, `pore`), so both keys are indexed.

    A reading with letters but none of them Latin (Japanese kana) gets one key
    only: the reading as written, folded with the marks kept (stripping them
    would turn が into か); hiragana and katakana are one key by the config's
    `search.kana_fold`."""
    if not has_latin(reading) and any(unicodedata.category(c)[0] == "L" for c in reading):
        return [fold(reading, {"search": {**cfg["search"], "strip_marks": False}})]
    plain = fold(reading, {"search": {**cfg["search"], "strip_marks": True}})
    return list(dict.fromkeys([fold(reading, cfg), plain]))


def other_script_keys(spellings: list[str], cfg: dict) -> list[str]:
    """The search keys of an entry's other-script spellings `hf`: each spelling
    as the language folds text, and with its combining marks removed (NFD, drop
    combining characters, NFC), so the unpointed `\u067e\u0627\u0646\u06cc` finds the entry whose
    spelling is pointed `\u067e\u064e\u0627\u0646\u0650\u06cc`. Where marks are stripped anyway the two
    are one key. Marks are dropped by combining class, as `fold` does, so an Indic vowel sign
    (class 0) is never stripped (\u092a\u0941\u0932 stays), while Arabic points are.
    Headword keys are not touched: an Indic matra is a letter."""
    out: list[str] = []
    for x in spellings:
        k = fold(x, cfg)
        plain = unicodedata.normalize("NFC", "".join(
            c for c in unicodedata.normalize("NFD", k) if not unicodedata.combining(c)))
        out.extend([k, plain])
    return list(dict.fromkeys(out))


ZWNJ = "\u200c"


def word_options(cfg: dict) -> dict:
    """The keyword arguments of `words` for the language of [cfg]: `zwnj`
    (`search.drop_chars` lists U+200C), `joiners` (`search.word_joiners`) and
    `lower_map` (`search.lower_map`). Empty options when the config has none,
    so `words(text, **word_options(cfg))` is `words(text)` for such a language."""
    sr = cfg.get("search") or {}
    opts: dict = {}
    if keeps_zwnj(cfg):
        opts["zwnj"] = True
    if sr.get("word_joiners"):
        opts["joiners"] = "".join(sr["word_joiners"])
    if sr.get("lower_map"):
        opts["lower_map"] = sr["lower_map"]
    return opts


def keeps_zwnj(cfg: dict) -> bool:
    """Whether the language treats U+200C as part of a word (its
    `search.drop_chars` lists it: Persian)."""
    return ZWNJ in ((cfg.get("search") or {}).get("drop_chars") or [])


def words(text: str, lower: bool = True, zwnj: bool = False, joiners: str = "",
          lower_map: dict | None = None) -> list[str]:
    """The lower-case words of [text]: runs of letters and of the combining
    marks that belong to them. In the Indic scripts the vowel signs, the virama
    and the nukta are marks (categories Mc and Mn, which `\\w` does not match),
    so a letters-only pattern would cut a Bengali word at every sign; a mark
    with no letter before it ends nothing and starts nothing. With [zwnj] a
    zero-width non-joiner with a letter on both sides stays inside the word
    (Persian `\u0645\u06cc\u200c\u062e\u0648\u0627\u0647\u0645`); anywhere else it is a separator as before.
    [joiners] (`search.word_joiners`) are characters kept inside a word in the
    same way, when a letter (or a mark that follows one) is before them and a
    letter after them: Hebrew geresh and gershayim, maqaf, apostrophes (`\u05d2'\u05d9\u05e0\u05e1`,
    `\u05e6\u05d4\"\u05dc` are one word each). [lower_map] (`search.lower_map`) is applied
    before lower case, as `fold` does, so `ISPARTA` is `\u0131sparta`."""
    out: list[str] = []
    cur: list[str] = []
    text = nfc(text)
    if lower and lower_map:
        text = nfc(_apply_fold_map(unicodedata.normalize("NFKD", text), _fold_map(lower_map)[1]))
    if lower:
        text = text.lower()
    for i, c in enumerate(text):
        cat = unicodedata.category(c)
        if cat[0] == "L" or (cat[0] == "M" and cur):
            cur.append(c)
        elif (((zwnj and c == ZWNJ) or (joiners and c in joiners)) and cur and i + 1 < len(text)
              and unicodedata.category(text[i + 1])[0] == "L"):
            cur.append(c)
        elif cur:
            out.append("".join(cur))
            cur = []
    if cur:
        out.append("".join(cur))
    return out


GLOSS_STOP = set("""a an the of to in on at for and or with by from as is are be been being was were it its
this that these those one who whom whose which what any some not no used use uses using
into onto over under up down out off than then there their they them he she his her we you
your i me my our can may might will would shall should do does did done has have had having
such very more most also other another each either neither both about among between per via
etc eg ie something someone somebody thing things way kind sort type""".split())
PAREN = re.compile(r"\([^)]*\)")
SUFFIXES = ("s", "es", "ed", "d", "ing", "er", "ers", "ly", "ies", "ied")


def gloss_content_words(gloss: str, min_len: int = 2) -> set[str]:
    """The meaning-bearing English words of a gloss: lower case, without the
    parenthesised explanation and without stop words."""
    return {w for w in words(PAREN.sub(" ", gloss)) if len(w) >= min_len and w not in GLOSS_STOP}


def _variants(w: str) -> set[str]:
    out = {w}
    out.update(w + x for x in SUFFIXES)
    if w.endswith("e"):
        out.update({w[:-1] + "ing", w[:-1] + "er", w[:-1] + "ers"})
    if w.endswith("y"):
        out.update({w[:-1] + "ies", w[:-1] + "ied"})
    out.update({w + w[-1] + "ing", w + w[-1] + "ed", w + w[-1] + "er"})
    return out


def gloss_matches(gloss_words: set[str], translation_words: set[str]) -> bool:
    """Whether the English translation of a sentence says what a gloss of the
    entry says: some content word of the gloss is a word of the translation, or
    differs from it by a regular ending (talk, talking; house, houses). The
    check ties a linked sentence to the sense of the entry it is shown with."""
    for g in gloss_words:
        v = _variants(g)
        for t in translation_words:
            if t == g or t in v or g in _variants(t):
                return True
    return False

BLOCK_EN = Path(__file__).resolve().parent / "dictionary_block_en.yaml"
EMAIL = re.compile(r"[^\s@]+@[^\s@]+\.[^\s@]+")
GENERIC_TLDS = ("com", "org", "net", "edu", "gov", "info", "io", "co")


def link_regex(extra_tlds=()) -> re.Pattern:
    """A link: a scheme or www form, or a bare domain under a generic top-level
    domain or one the language config adds (`examples.link_tlds`)."""
    tlds = "|".join(re.escape(t) for t in (*GENERIC_TLDS, *extra_tlds))
    return re.compile(r"(?:https?://|www\.)\S+|\b[\w-]+\.(?:" + tlds + r")\b", re.IGNORECASE)


class Blocker:
    """Which example sentences may not ship (wiki/Dictionary-Pack-Format.md,
    "Examples are filtered"): a word of the sentence (or of its English
    translation) on the config's `examples.block_words` or matching one of its
    `block_patterns` (the translation side uses `tools/dictionary_block_en.yaml`),
    an e-mail address, a link, or more than `examples.max_digits` digits. Words
    are compared after the language's own folding (lower case, accents removed
    where the config removes them). `reason(text, side)` is None for a text that
    may ship, else why not; side is `t` for the language, `tr` for English."""

    def __init__(self, cfg: dict) -> None:
        ex = cfg.get("examples") or {}
        self.cfg = cfg
        self.en_cfg = {"search": {"strip_marks": True, "lowercase": True}}
        en = yaml.safe_load(BLOCK_EN.read_text(encoding="utf-8"))
        self.words = {"t": {fold(w, cfg) for w in ex.get("block_words", [])},
                      "tr": {fold(w, self.en_cfg) for w in en["words"]}}
        self.patterns = {"t": [re.compile(p) for p in ex.get("block_patterns", [])],
                         "tr": [re.compile(p) for p in en["patterns"]]}
        # Phrases: regular expressions searched in the whole text, folded and
        # with single spaces, for what a word list cannot say (a self-harm
        # phrase whose words are all ordinary: "quitarse la vida").
        self.phrases = {"t": [re.compile(p) for p in ex.get("block_phrases", [])],
                        "tr": [re.compile(p) for p in en.get("phrases", [])]}
        if monolingual(cfg):
            # The language is English: its own text is held to the English lists too.
            self.words["t"] |= {fold(w, cfg) for w in en["words"]}
            self.patterns["t"] += self.patterns["tr"]
            self.phrases["t"] += self.phrases["tr"]
        self.link = link_regex(ex.get("link_tlds", []))
        self.max_digits = ex.get("max_digits", 4)
        self.zwnj = keeps_zwnj(cfg)
        self.word_opts = word_options(cfg)
        if monolingual(cfg):
            # Here the joiners are for linking only: every part of a word is
            # held to the lists, so `ass's` is still `ass`.
            self.word_opts.pop("joiners", None)

    def reason(self, text: str, side: str = "t") -> str | None:
        if EMAIL.search(text) or self.link.search(text):
            return "an e-mail address or a link"
        if sum(1 for c in text if c.isdigit()) > self.max_digits:
            return "too many digits"
        fcfg = self.cfg if side == "t" else self.en_cfg
        folded = [fold(w, fcfg) for w in words(text, **(self.word_opts if side == "t" else {}))]
        for fw in folded:
            if fw in self.words[side] or any(p.search(fw) for p in self.patterns[side]):
                return f"the word {fw!r}"
        joined = " ".join(folded)
        for p in self.phrases[side]:
            if p.search(joined):
                return f"the phrase {p.pattern!r}"
        return None


def ukey(text: str) -> bytes:
    """The sort key of an index key: its UTF-16 code units, big-endian. This is
    the order of Dart's `String.compareTo` and JavaScript's `<`, so a reader in
    either reproduces the shards' order (Python's own `str` order is by code
    point and differs only above U+FFFF)."""
    return text.encode("utf-16-be", "surrogatepass")


def tag_words(tags: object) -> set[str]:
    """[tags] as lower-case words: each tag, with spaces and commas turned into
    hyphens, and the hyphen-separated words of it."""
    out: set[str] = set()
    for t in tags if isinstance(tags, list) else []:
        if not isinstance(t, str):
            continue
        for part in t.split(","):
            norm = "-".join(part.lower().split())
            if norm:
                out.add(norm)
                out.update(w for w in norm.split("-") if w)
    return out


def dropped_tags(tags: object, drop: object) -> list[str]:
    """The members of [drop] that [tags] hold, as a tag or as one of its words
    (`ethnic-slur` is dropped by `slur`), compared in lower case. Used by the
    converter to drop a sense and by the validator to prove none is left."""
    return sorted({d.lower() for d in drop} & tag_words(tags))


def script_ok(word: str, cfg: dict) -> bool:
    """Every letter of [word] is in one of the config's scripts. Marks, digits,
    spaces and punctuation are free; a word with no letter is not a headword."""
    letters = 0
    for c in word:
        if unicodedata.category(c).startswith("L"):
            letters += 1
            name = unicodedata.name(c, "")
            if not any(name.startswith(s + " ") for s in cfg["scripts"]):
                return False
    return letters > 0


SORT_MODES = ("alphabet", "codepoint-nfc", "nfd", "vi")

# Table-driven sort modes (`collation.sort`): the letters in order (a letter may
# be a base letter plus marks that make it another letter, like Vietnamese
# `\u0103 \u00e2 \u00ea \u00f4 \u01a1 \u01b0`; `\u0111` is its own code point), and the tone marks, in
# order, that only break ties. A table has no other language knowledge.
SORT_TABLES = {
    "vi": {
        "letters": list("a\u0103\u00e2bcd\u0111e\u00eafghijklmno\u00f4\u01a1pqrstu\u01b0vwxyz"),
        # ngang (no mark), huy\u1ec1n, h\u1ecfi, ng\u00e3, s\u1eafc, n\u1eb7ng: a \u00e0 \u1ea3 \u00e3 \u00e1 \u1ea1
        "tones": ["\u0300", "\u0309", "\u0303", "\u0301", "\u0323"],
    },
}


class Collator:
    """The sort key of a headword, from the config's alphabet. Primary: the
    letters in order (a longer unit like `ch` beats its letters, if the
    alphabet lists it); secondary: the accents; last: the text itself. Spaces
    and punctuation do not count at the first level. A character the alphabet
    does not list sorts after it, by code point.

    `collation.sort` (default `alphabet`, the behaviour above) can change the
    primary key of the sort only: `codepoint-nfc` orders by the code points of
    the NFC headword (right for precomposed Hangul), `nfd` by those of the NFD
    headword; both skip spaces and punctuation, then break ties by the text.
    The jump letters always come from `collation.alphabet`.

    `vi` (Vietnamese, the table `SORT_TABLES["vi"]`): the primary key is the
    letters in the table's order, where a base letter with a breve, circumflex
    or horn is its own letter (a < \u0103 < \u00e2 < b ... d < \u0111 < e < \u00ea ... o < \u00f4 < \u01a1
    ... u < \u01b0); the secondary key is the tone marks of the letters, left to
    right, in the table's order (none, grave, hook above, tilde, acute, dot
    below: a \u00e0 \u1ea3 \u00e3 \u00e1 \u1ea1). A letter of the table that the config's alphabet
    lacks (`f j w z`) has the jump letter `#`. Spaces and punctuation are
    skipped; the text itself breaks the last ties. With `search.lower_map` in the
    config (a `search` block next to `collation`), the headword is mapped before
    lower case, as the search key is."""

    def __init__(self, cfg: dict) -> None:
        self.lower_map = (cfg.get("search") or {}).get("lower_map")
        self.sort = cfg["collation"].get("sort", "alphabet")
        self.table = SORT_TABLES.get(self.sort)
        if self.table:
            self.t_index = {u: i for i, u in enumerate(self.table["letters"])}
            self.t_tone = {m: i + 1 for i, m in enumerate(self.table["tones"])}
        self.alphabet = list(cfg["collation"]["alphabet"])
        self.units = sorted(self.alphabet, key=len, reverse=True)
        self.index = {u: i for i, u in enumerate(self.alphabet)}

    def _lower(self, word: str) -> str:
        if self.lower_map:
            word = unicodedata.normalize("NFC", _apply_fold_map(
                unicodedata.normalize("NFKD", word), _fold_map(self.lower_map)[1]))
        return word.lower()

    def key(self, word: str) -> tuple:
        if self.sort == "alphabet":
            return self._alphabet_key(word)
        if self.table:
            return self._table_key(word)
        s = unicodedata.normalize("NFC", self._lower(word))
        form = s if self.sort == "codepoint-nfc" else unicodedata.normalize("NFD", s)
        return (tuple(ord(c) for c in form if unicodedata.category(c)[0] in "LMN"), (), s)

    def _table_key(self, word: str) -> tuple:
        s = unicodedata.normalize("NFC", self._lower(word))
        d = unicodedata.normalize("NFD", s)
        primary: list[int] = []
        tones: list[tuple] = []
        n = len(self.t_index)
        i = 0
        while i < len(d):
            base = d[i]
            i += 1
            marks: list[str] = []
            while i < len(d) and unicodedata.combining(d[i]):
                marks.append(d[i])
                i += 1
            if not marks and unicodedata.category(base)[0] not in "LN":
                continue          # spaces and punctuation do not count
            unit = base
            rest: list[str] = []
            for m in marks:
                joined = unicodedata.normalize("NFC", unit + m)
                if joined in self.t_index and unit in self.t_index:
                    unit = joined
                else:
                    rest.append(m)
            primary.append(self.t_index.get(unit, n + ord(base)))
            tones.append(tuple(sorted(self.t_tone.get(m, len(self.t_tone) + 1 + ord(m)) for m in rest)))
        return (tuple(primary), tuple(tones), s)

    def _alphabet_key(self, word: str) -> tuple:
        s = unicodedata.normalize("NFC", self._lower(word))
        primary: list[int] = []
        secondary: list[str] = []
        i = 0
        while i < len(s):
            for u in self.units:
                if s.startswith(u, i):
                    primary.append(self.index[u])
                    secondary.append("")
                    i += len(u)
                    break
            else:
                c = s[i]
                i += 1
                d = unicodedata.normalize("NFD", c)
                base, marks = d[0], d[1:]
                if base in self.index and marks:
                    primary.append(self.index[base])
                    secondary.append(marks)
                elif unicodedata.category(c)[0] in "LMN":
                    primary.append(len(self.alphabet) + ord(c))
                    secondary.append("")
        return (tuple(primary), tuple(secondary), s)

    def letter(self, word: str) -> str:
        """The jump letter of a headword: its first primary unit, or `#`."""
        if self.table:
            p = self._table_key(word)[0]
            first = self.table["letters"][p[0]] if p and p[0] < len(self.t_index) else None
            return first if first in self.index else "#"
        p = self._alphabet_key(word)[0]
        if p and p[0] < len(self.alphabet):
            return self.alphabet[p[0]]
        return "#"


# --- Files and measurements -------------------------------------------------------

def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def gz_write(path: Path, data: bytes) -> None:
    """A gzip file that is the same bytes every run (no name, no time), so an
    unchanged pack has unchanged hashes and git sees no change."""
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "wb") as raw:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw,
                           compresslevel=9, mtime=0) as gz:
            gz.write(data)


def jdump(obj: object) -> str:
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))


def read_jsonl_gz(path: Path):
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                yield json.loads(line)


class Measure:
    """Wall time and peak memory of one tool run, written to its report."""

    def __init__(self) -> None:
        self.t0 = time.time()

    def done(self) -> dict:
        ru = resource.getrusage(resource.RUSAGE_SELF)
        return {"wall_seconds": round(time.time() - self.t0, 1),
                # Linux reports kilobytes.
                "peak_memory_mb": round(ru.ru_maxrss / 1024, 1),
                "cpu_seconds": round(ru.ru_utime + ru.ru_stime, 1)}


def entries_path(work: Path, cfg: dict) -> Path:
    """The entries the next step reads: the converter's, or, when the language
    has a Tatoeba source, the ones `dictionary_examples.py` added examples to."""
    p = work / "entries-examples.jsonl.gz"
    return p if "tatoeba" in cfg["sources"] else work / "entries.jsonl.gz"


def work_dir(base: str | Path, lang: str) -> Path:
    d = Path(base) / lang
    d.mkdir(parents=True, exist_ok=True)
    return d


def say(msg: str) -> None:
    print(msg, file=sys.stderr, flush=True)
