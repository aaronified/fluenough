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
}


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
    return cfg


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
    srcs = cfg.get("sources")
    need(isinstance(srcs, dict) and "wiktionary" in srcs,
         "sources must name wiktionary (the base)")
    for name, s in srcs.items():
        need(isinstance(s, dict) and s.get("kind") and s.get("licence"),
             f"sources.{name} needs kind and licence")
    wk = srcs["wiktionary"]
    for key in ("dump", "url", "lang_code", "page_url", "licence_url"):
        need(isinstance(wk.get(key), str) and wk[key], f"sources.wiktionary.{key} is required")
    tb = srcs.get("tatoeba")
    if tb is not None:
        for key in ("lang", "translation", "base_url", "licence_url", "page_url"):
            need(isinstance(tb.get(key), str) and tb[key], f"sources.tatoeba.{key} is required")
        exs = (cfg.get("examples") or {}).get("tatoeba")
        need(isinstance(exs, dict), "sources.tatoeba needs an examples.tatoeba block")
        for key in ("max_per_entry", "max_chars", "min_words", "ideal_words", "max_words", "max_ngram"):
            need(isinstance(exs.get(key), int) and exs[key] > 0, f"examples.tatoeba.{key} must be a number")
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
            need(isinstance(tbx.get("require_gloss_match", False), bool),
                 "examples.tatoeba.require_gloss_match must be true or false")
    flt = cfg.get("filters")
    need(isinstance(flt, dict) and isinstance(flt.get("pos"), dict) and flt["pos"],
         "filters.pos must map kaikki's parts of speech to short codes")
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


# --- Words ---------------------------------------------------------------------

def nfc(text: str) -> str:
    return unicodedata.normalize("NFC", text)


def fold(text: str, cfg: dict) -> str:
    """The search key of [text]: what a learner's typing is reduced to, and
    what the index's keys are reduced to (Dictionary-Pack-Format.md,
    "Search keys"). The app must do the same, so it is three steps and no more."""
    s = unicodedata.normalize("NFKD", text)
    if cfg["search"]["strip_marks"]:
        s = "".join(c for c in s if not unicodedata.combining(c))
    if cfg["search"]["lowercase"]:
        s = s.lower()
    return unicodedata.normalize("NFC", s)


def reading_keys(reading: str, cfg: dict) -> list[str]:
    """The search keys of an entry's Latin reading: the reading as the language
    folds text, and the reading with its marks removed. `strip_marks` is for
    the headword's script (false for the Indic scripts, whose marks are
    letters), but a reading is Latin text with diacritics (`bhāt`, `pôṛe`) that
    a learner types without them (`bhat`, `pore`), so both keys are indexed."""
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


def words(text: str, lower: bool = True) -> list[str]:
    """The lower-case words of [text]: runs of letters and of the combining
    marks that belong to them. In the Indic scripts the vowel signs, the virama
    and the nukta are marks (categories Mc and Mn, which `\\w` does not match),
    so a letters-only pattern would cut a Bengali word at every sign; a mark
    with no letter before it ends nothing and starts nothing."""
    out: list[str] = []
    cur: list[str] = []
    for c in (nfc(text).lower() if lower else nfc(text)):
        cat = unicodedata.category(c)
        if cat[0] == "L" or (cat[0] == "M" and cur):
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
        self.link = link_regex(ex.get("link_tlds", []))
        self.max_digits = ex.get("max_digits", 4)

    def reason(self, text: str, side: str = "t") -> str | None:
        if EMAIL.search(text) or self.link.search(text):
            return "an e-mail address or a link"
        if sum(1 for c in text if c.isdigit()) > self.max_digits:
            return "too many digits"
        fcfg = self.cfg if side == "t" else self.en_cfg
        folded = [fold(w, fcfg) for w in words(text)]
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
    (`ethnic-slur` is dropped by `slur`). Used by the converter to drop a sense
    and by the validator to prove none is left."""
    return sorted(set(drop) & tag_words(tags))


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


SORT_MODES = ("alphabet", "codepoint-nfc", "nfd")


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
    The jump letters always come from `collation.alphabet`."""

    def __init__(self, cfg: dict) -> None:
        self.sort = cfg["collation"].get("sort", "alphabet")
        self.alphabet = list(cfg["collation"]["alphabet"])
        self.units = sorted(self.alphabet, key=len, reverse=True)
        self.index = {u: i for i, u in enumerate(self.alphabet)}

    def key(self, word: str) -> tuple:
        if self.sort == "alphabet":
            return self._alphabet_key(word)
        s = unicodedata.normalize("NFC", word.lower())
        form = s if self.sort == "codepoint-nfc" else unicodedata.normalize("NFD", s)
        return (tuple(ord(c) for c in form if unicodedata.category(c)[0] in "LMN"), (), s)

    def _alphabet_key(self, word: str) -> tuple:
        s = unicodedata.normalize("NFC", word.lower())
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
