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
import itertools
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
_TRIPLE_LINK = re.compile(r"\[\[\[([^\[\]]*)\]\]\]")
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
        gloss = _TRIPLE_LINK.sub(lambda m: m.group(1).split("|")[-1], gloss)
        while prev != gloss:     # innermost links first, so nesting resolves
            prev = gloss
            gloss = _WIKI_LINK.sub(lambda m: m.group(1).split("|")[-1], gloss)
        gloss = _UNDERSCORE_PAREN.sub(r" (\1)", gloss)
        gloss = re.sub(r" {2,}", " ", gloss).strip()
    if any(m in gloss for m in _LEFTOVER_MARKUP):
        return None
    return gloss


_TEMPLATE_ARG = re.compile(r"\{\{\{[^{}]*\}\}\}")
_ALT_RUN = re.compile(r"\[Alt:[^\]]*(?:\]|$)")
_ANGLE_RUN = re.compile(r"<[^<>]*>")


_SYMBOL_NEIGHBOURS = set("-=([{)]}0123456789")


def strip_gloss_residue(gloss: str) -> str:
    """A gloss without the source's template and angle-bracket residue
    (`{{{name}}}` arguments, `[Alt: ...]` runs, `<region of the country ...>`
    notes and a stray `<` or `>` stuck to a word). A gloss with none of it is
    returned exactly as given. A `<` or `>` is a symbol, and kept, when it is
    next to a digit, `-`, `=` or a bracket (`I <3 you`, `if x<5`, `a <-> b`,
    `(<)`), stands apart, or has a letter on both sides (`x>y`); a run between
    them is never markup when it holds a bracket or starts or ends with a space."""
    if not any(m in gloss for m in ("{{{", "[Alt:", "<", ">")):
        return gloss
    out = _ALT_RUN.sub(" ", gloss)
    out = _TEMPLATE_ARG.sub(" ", out)
    prev = None
    while prev != out:
        prev = out
        out = _ANGLE_RUN.sub(lambda m: m.group(0) if _is_symbol_run(out, m) else "", out)
    out = _strip_stray_angles(out)
    if out == gloss:
        return gloss
    out = re.sub(r"\s{2,}", " ", out).strip()
    out = re.sub(r"\s+([,;:.])", r"\1", out)
    return out


def _symbol_at(text: str, i: int) -> bool:
    """Whether the `<` or `>` at [i] is a symbol rather than residue."""
    prev = text[i - 1] if i else " "
    nxt = text[i + 1] if i + 1 < len(text) else " "
    if prev in _SYMBOL_NEIGHBOURS or nxt in _SYMBOL_NEIGHBOURS or prev in "<>" or nxt in "<>":
        return True
    if (prev.isspace() or prev in "'\"") and (nxt.isspace() or nxt in "'\""):
        return True
    return prev.isalpha() and nxt.isalpha()


def _is_symbol_run(text: str, m: re.Match) -> bool:
    run = m.group(0)
    inner = run[1:-1]
    after = text[m.start() + 1:m.start() + 2]
    before = text[m.end() - 2:m.end() - 1]
    return (not inner or inner[0].isspace() or inner[-1].isspace()
            or any(c in inner for c in "()[]{}")
            or after in _SYMBOL_NEIGHBOURS or before in _SYMBOL_NEIGHBOURS)


def _strip_stray_angles(text: str) -> str:
    return "".join(c for i, c in enumerate(text) if c not in "<>" or _symbol_at(text, i))


def is_bare_pointer(gloss: str) -> bool:
    """A gloss that is only a pointer such as "inflected form of -a"."""
    return bool(_BARE_POINTER.match(gloss))


def clean_etymology(text: str | None, word: str, lang_name: str, limit: int,
                    skips: "Skips | None" = None, subs: list | None = None) -> str | None:
    """The etymology's own sentences. Wiktionary's extract starts many with an
    "Etymology tree" outline (one line per ancestor, ending with the word
    itself); that outline is removed, the sentences after it kept, cut at a
    sentence end under [limit] characters. [subs] (`filters.etymology_sub`:
    compiled (pattern, replacement) pairs, none by default) are applied after
    the cleaning above and before the cut; the spaces are then collapsed and
    a space before `, ; : .` removed."""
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
    if "{{{" in out or "[Alt:" in out:
        # Template remnants (`{{{square}}}`, `[Alt: ...]` runs): stripped; an
        # etymology that is mostly such remnants is dropped whole.
        remnant = sum(len(m.group(0)) for m in _ALT_RUN.finditer(out))
        rest = _ALT_RUN.sub(" ", out)
        remnant += sum(len(m.group(0)) for m in _TEMPLATE_ARG.finditer(rest))
        if remnant * 2 > len(out):
            if skips is not None:
                skips.add("etymology dropped: more than half of it is template remnants", word)
            return None
        out = re.sub(r"\s+", " ", _TEMPLATE_ARG.sub(" ", rest)).strip()
        out = re.sub(r"\s+([,;:.])", r"\1", out)
        if skips is not None:
            skips.add("etymology cleaned: template remnants removed", word)
    if "[[" in out or "]]" in out:
        # Wikipedia-style leftovers: `[[[here]]]`, `[[mountain|mountain's]]`:
        # the display text (after the `|`, else the inner text) stays.
        before = out
        out = _TRIPLE_LINK.sub(lambda m: m.group(1).split("|")[-1], out)
        out = _WIKI_LINK.sub(lambda m: m.group(1).split("|")[-1], out)
        out = re.sub(r"\s+", " ", out).strip()
        if out != before and skips is not None:
            skips.add("etymology cleaned: [[...]] links reduced to their text", word)
    if subs:
        before = out
        for rx, repl in subs:
            out = rx.sub(repl, out)
        if out != before:
            out = re.sub(r"\s+([,;:.])", r"\1", re.sub(r"\s+", " ", out)).strip()
            if skips is not None:
                skips.add("etymology cleaned: filters.etymology_sub", word)
    if len(out) < 3:
        return None
    if len(out) > limit:
        cut = out[:limit]
        stop = max(cut.rfind(". "), cut.rfind("; "))
        out = cut[:stop + 1] if stop > limit // 3 else cut.rstrip() + "..."
    return out


def word_list(items: object, skips: "Skips | None", where: str) -> list[str]:
    """The words of a `derived`, `related`, `synonyms` or `antonyms` list. The
    source gives strings or, in newer extracts, objects (`{"word": ..., "tags":
    ...}`): the object's `word`. An item with no usable word is dropped and
    counted."""
    out: list[str] = []
    for w in items if isinstance(items, list) else []:
        if isinstance(w, dict):
            w = w.get("word")
        if isinstance(w, str) and w.strip():
            out.append(w)
        elif skips is not None:
            skips.add("related word dropped: no usable word", where)
    return out


def latin_only(text: str) -> bool:
    """Whether [text] has a letter and every letter is Latin (a romanisation)."""
    letters = [c for c in text if unicodedata.category(c).startswith("L")]
    return bool(letters) and all(unicodedata.name(c, "").startswith("LATIN ") for c in letters)


def filter_synonyms(words: list[str], cfg: dict, skips: "Skips | None", where: str) -> list[str]:
    """`filters.synonyms_script_only` (default false): a synonym written only in
    Latin letters is dropped and counted when the config's `scripts` do not
    include LATIN (a romanisation of a Han or Indic word). Off, or a Latin-script
    language: [words] unchanged."""
    if not cfg["filters"].get("synonyms_script_only") or "LATIN" in cfg["scripts"]:
        return words
    out = []
    for w in words:
        if latin_only(w):
            if skips is not None:
                skips.add("synonym dropped: Latin-script romanisation (filters.synonyms_script_only)",
                          f"{where}: {w}")
        else:
            out.append(w)
    return out


def _form_tags(tags: object) -> list[str]:
    return sorted({t for t in tags if isinstance(t, str)}) if isinstance(tags, list) else []


def _script_rules(cfg: dict) -> list[tuple[str, tuple[str, ...], bool]]:
    """`filters.script_forms` as (lower-case tag, script prefixes, exact_tags)."""
    return [(r["tag"].strip().lower(), tuple(r["scripts"]), bool(r.get("exact_tags")))
            for r in cfg["filters"].get("script_forms") or []]


def _form_split(cfg: dict) -> list[str]:
    sep = (cfg["filters"].get("form_split") or {}).get("separator")
    return [sep] if isinstance(sep, str) else list(sep or [])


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


def clean_text(text: str) -> str:
    """NFC, without a leading byte-order mark U+FEFF (a source's stray one)."""
    return dl.nfc(text).lstrip("\ufeff")


def strip_all_marks(text: str) -> str:
    return dl.nfc("".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c)))


def _mark_after_space(text: str) -> bool:
    """A space followed by a combining mark: a notation fragment (`पुरुष ी`),
    never a form."""
    return any(text[i - 1] == " " and unicodedata.category(c)[0] == "M"
               for i, c in enumerate(text) if i)


def _is_kana(text: str) -> bool:
    return bool(text) and all("\u3041" <= c <= "\u309f" or "\u30a1" <= c <= "\u30fa"
                              or c == "\u30fc" for c in text)


class TargetFold:
    """How a form-of target is looked up when no headword is spelled like it
    (`filters.target_fold`, `filters.target_equiv`). `search`: the language's
    own search key (`dl.fold`). `marks`: that key with the combining marks
    removed as well, for a language whose search keeps them (Russian stress
    `вода\u0301`, Arabic harakat, Sanskrit accents); nukta and virama (combining
    classes 7 and 9) stay, they are letters. `target_equiv` lists groups of
    text a language writes either way (Nepali `\u0902` and `\u0901`): every
    member becomes the group's first. Used for the lookup only, never for a
    headword."""

    def __init__(self, cfg: dict) -> None:
        flt = cfg["filters"]
        self.cfg = cfg
        self.mode = flt.get("target_fold")
        self.equiv = [[dl.nfc(x) for x in g] for g in flt.get("target_equiv", [])]

    def key(self, text: str) -> str:
        k = dl.fold(text, self.cfg)
        if self.mode == "marks":
            k = dl.nfc("".join(c for c in unicodedata.normalize("NFD", k)
                               if not unicodedata.combining(c) or unicodedata.combining(c) in (7, 9)))
        for group in self.equiv:
            for member in group[1:]:
                k = k.replace(member, group[0])
        return k


def _tag_set(f: dict) -> set[str]:
    return {t.lower() for t in f.get("tags") or [] if isinstance(t, str)}


def headword_from_form(rec: dict, cfg: dict, title: str) -> tuple[str, list[str]] | None:
    """`filters.headword_form`: the form row of [rec] whose tags are exactly the
    configured tag (a row that also says `alternative`, `Second-Round-...`, a
    dialect or `obsolete` is a variant, not the standard spelling), written in
    the listed scripts, is the headword; returns (headword, [the page title]),
    or None when the record has no such row (the title stays)."""
    rule = cfg["filters"].get("headword_form")
    if not rule:
        return None
    tag, scripts = rule["tag"].strip().lower(), tuple(rule["scripts"])
    found: list[str] = []
    for f in rec.get("forms") or []:
        form = clean_text(f.get("form", "")).strip()
        if _tag_set(f) == {tag} and form and _in_scripts(form, scripts) and form not in found:
            found.append(form)
    if not found or found[0] == title:
        return None
    return found[0], [title]


def _rehead(entries: dict, e: dict, head: str, counters: tuple = ()) -> None:
    """Move entry [e] under [head]: its old headword becomes an `hf`, and it is
    merged into the entry already there, if any. The per-(word, pos) [counters]
    follow it."""
    del entries[(e["h"], e["p"])]
    for n in counters:
        n[(head, e["p"])] = n.get((head, e["p"]), 0) + n.pop((e["h"], e["p"]), 0)
    hf = e.setdefault("_hf", [])
    if e["h"] not in hf:
        hf.append(e["h"])
    e["h"], e["id"] = head, f"{head}#{e['p']}"
    tgt = entries.setdefault((head, e["p"]), e)
    if tgt is e:
        return
    tgt["s"].extend(e["s"])
    tgt["_gender"] |= e["_gender"]
    for k in ("_hf", "_der", "_rel", "_ant", "ety"):
        have_k = tgt.setdefault(k, [])
        have_k.extend(x for x in e.get(k, []) if x not in have_k)
    have = {(f[0], tuple(f[1])) for f in tgt["fm"]}
    tgt["fm"].extend(f for f in e["fm"] if (f[0], tuple(f[1])) not in have)


def stressed_form(rec: dict, word: str) -> str | None:
    """`engines.ipa_input: stressed_form`: the text of a canonical form row of
    [rec] that is the headword with marks added (the Russian stress mark)."""
    plain = strip_all_marks(word)
    for f in rec.get("forms") or []:
        form = clean_text(f.get("form", "")).strip()
        if "canonical" in _tag_set(f) and form and form != word and strip_all_marks(form) == plain:
            return form
    return None


def head_template_tr(rec: dict) -> str | None:
    """`engines.ipa_hint: head_template_tr`: the romanisation (`tr`) the
    source's head template gives, a hint for the IPA engine, never shipped."""
    for t in rec.get("head_templates") or []:
        tr = (t.get("args") or {}).get("tr") if isinstance(t, dict) else None
        if isinstance(tr, str) and tr.strip():
            return tr.strip()
    return None


def _kana_fold(text: str) -> str:
    """Katakana (U+30A1..U+30F6) to hiragana; the comparison key of two kana
    spellings, never stored."""
    return "".join(chr(ord(c) - 0x60) if "\u30a1" <= c <= "\u30f6" else c for c in text)


def _is_subsequence(small: str, big: str) -> bool:
    it = iter(big)
    return all(c in it for c in small)


_PROLONGED = set("ああいうえおー")
# Readings that differ from the written kana: ヶ/ヵ read か (ヶ also け, が, げ),
# ヴ reads ぶ or う in loan readings, and the particles は/へ/を are spoken わ/え/お.
_KANA_ALT = {"ゖ": "かけがげゖゕ", "ゕ": "かがゕゖ", "ゔ": "ばびぶべぼうゔ"}
_PARTICLE_ALT = {"は": "はわ", "へ": "へえ", "を": "をお"}


def _kana_in_order(want: str, rd: str, particles: bool = True) -> bool:
    """Whether the kana of [want] (already folded) occur in order in the
    folded reading [rd], under the alternatives above; ー matches a prolonged
    vowel. Everything else must match exactly."""
    it = iter(_kana_fold(rd))
    # a loan `ヴァ` is read as one syllable (ば): its small vowel is not needed
    want = re.sub("ゔ[ぁぃぅぇぉ]", "ゔ", want)
    for w in want:
        ok = _PROLONGED if w == "ー" else set(_KANA_ALT.get(w, w) + (_PARTICLE_ALT.get(w, "") if particles else ""))
        if not any(c in ok for c in it):
            return False
    return True


def _ruby_covers_kana(base: str, rd: str) -> bool:
    """A ruby pair whose base holds kana is sound only when its reading holds
    those kana, in order (see `_kana_in_order`). A pair like `[アッシー君,
    くん]` (base the whole headword, reading only the kanji part) fails. A
    particle spelling (は/へ/を) is relaxed only for a one-kana base."""
    want = "".join(c for c in _kana_fold(base) if _is_kana(c))
    return _kana_in_order(want, rd, particles=len(base) == 1) if want else True


def ruby_reading(word: str, ruby: object) -> str | None:
    """The FULL kana reading of [word] from a form row's `ruby` pairs
    (`[segment, reading]`, a segment with no reading is written as it is):
    the readings of the segments that have one, and the headword's own kana
    (katakana kept as written) between and after them, in headword order. None
    when a pair is not found in the headword in order, or when anything in the
    headword that no pair covers is not kana (a kanji the ruby leaves out, a
    digit or Latin letter): no reading is better than a truncated one."""
    if not isinstance(ruby, list) or not ruby:
        return None
    pos = 0
    out: list[str] = []
    for r in ruby:
        if not (isinstance(r, (list, tuple)) and r and isinstance(r[0], str) and r[0]):
            return None
        base = r[0]
        rd = r[1] if len(r) > 1 and isinstance(r[1], str) else ""
        i = word.find(base, pos)
        if i < 0:
            return None
        if rd and not _ruby_covers_kana(base, rd):
            return None
        gap = word[pos:i]
        if gap and not _is_kana(gap):
            return None
        out.append(gap)
        if rd:
            out.append(rd)
        elif _is_kana(base):
            out.append(base)
        else:
            return None
        pos = i + len(base)
    tail = word[pos:]
    if tail and not _is_kana(tail):
        return None
    out.append(tail)
    text = "".join(out)
    return text if _is_kana(text) else None


def source_reading(rec: dict, word: str) -> str | None:
    """`engines.reading_source: head_template` (Japanese): the full kana
    reading of the headword. First the canonical form row that is the headword:
    its `ruby` pairs give the kanji segments' readings and the headword's own
    kana stay as written (`ruby_reading`). Else the head template's first
    argument when it is pure kana and holds the headword's own kana in order
    (so a reading that dropped the headword's `の` or katakana is refused).
    Else None: an entry with no reading ships none, and no IPA."""
    for f in rec.get("forms") or []:
        if clean_text(f.get("form", "")) == word and f.get("ruby"):
            got = ruby_reading(word, f.get("ruby"))
            if got:
                return got
    own = _kana_fold("".join(c for c in word if _is_kana(c)))
    for t in rec.get("head_templates") or []:
        a = ((t.get("args") or {}).get("1") if isinstance(t, dict) else None)
        if isinstance(a, str) and _is_kana(a.strip()) and _kana_in_order(own, a.strip()):
            return a.strip()
    return None


def _has_japanese(text: str) -> bool:
    return any("\u3041" <= c <= "\u30ff" or "\u3400" <= c <= "\u9fff" or c == "\u3005" for c in text)


def japanese_example(text: str, tr: str) -> tuple[str, str, str | None]:
    """`engines.reading_source: head_template` (Japanese): Wiktionary examples
    whose text holds newlines carry romaji and English lines inside the
    Japanese. Keep only the first line of [text]; the translation is kept only
    when it is one line. (text, tr, why dropped or None). A text with no
    Japanese letter left, or a translation that is empty or holds a newline, is
    dropped, also when there is no newline (an English sentence with a
    romanisation). A text with Japanese and no newline in either comes back
    unchanged."""
    if "\n" not in text and "\n" not in tr:
        if not _has_japanese(text):
            return text, tr, "example dropped: no Japanese text on its first line"
        return text, tr, None
    first = next((ln.strip() for ln in text.split("\n") if ln.strip()), "")
    if not _has_japanese(first):
        return first, tr, "example dropped: no Japanese text on its first line"
    if "\n" in tr or "\r" in tr or not tr.strip():
        return first, tr, "example dropped: translation holds a newline (romaji or English lines)"
    return first, tr, None


def convert_script_forms(rec: dict, cfg: dict, word: str, skips: "Skips | None" = None) -> list[str]:
    """The other-script spellings of one record's headword
    (`filters.script_forms`): the text of every form row that carries a
    configured tag (only that tag, with `exact_tags`) and is written only in the listed scripts, NFC, in the
    source's order, without repeats. A row with the tag that fails the script
    test is dropped and counted. The source's own spelling is kept as given
    (with or without vowel marks); nothing is transliterated or generated."""
    rules = _script_rules(cfg)
    out: list[str] = []
    if not rules:
        return out
    drop = [re.compile(p) for p in cfg["filters"].get("script_form_drop") or []]
    for f in rec.get("forms") or []:
        tags = {t.lower() for t in f.get("tags") or [] if isinstance(t, str)}
        form = dl.nfc(f.get("form", "")).strip()
        for tag, scripts, exact in rules:
            if tag not in tags:
                continue
            if exact and tags != {tag}:
                # `exact_tags`: a row with other tags too (alternative, a dialect)
                # is a variant, as for `headword_form`; it is neither used nor counted.
                break
            if form and drop and any(p.search(form) for p in drop):
                # `filters.script_form_drop`: this spelling is not shipped; the entry stays.
                if skips is not None:
                    skips.add("script form dropped: matches filters.script_form_drop", f"{word}: {form}")
            elif form and _in_scripts(form, scripts):
                if form != word and form not in out:
                    out.append(form)
            elif skips is not None:
                skips.add(f"script form dropped: not in the scripts listed for tag {tag}", form or "?")
            break
    return out


def _form_row_dropped(rules: list, form: str, word: str, tags: list[str]) -> bool:
    """`filters.form_drop_rows`: a row is dropped when, for some rule, its tags
    hold every rule tag (exactly the rule's tags with `exact_tags`, as for
    `script_forms`) and, with `single_char`, its text is one character that is
    not the headword."""
    have = {t.lower() for t in tags}
    for want, exact, single in rules:
        if (have == want if exact else want <= have) and (not single or (len(form) == 1 and form != word)):
            return True
    return False


def convert_forms(rec: dict, cfg: dict, word: str, skips: "Skips | None" = None) -> list[list]:
    """The forms table rows of one record: [form, [tags]]."""
    drop = {t.lower() for t in cfg["filters"]["drop_form_tags"]}
    # `filters.form_strip` (optional): patterns removed from a form's text, for
    # a source that writes a note after the form (Bengali's `মাসটি (maśṭa
    # (colloquial), maśṭi (formal))`).
    strip = [re.compile(p) for p in cfg["filters"].get("form_strip", [])]
    # `filters.forms_in_script` (optional, default false): a form with a letter
    # outside the config's scripts is dropped (table notes and romanisations a
    # source writes in the forms list).
    in_script = bool(cfg["filters"].get("forms_in_script"))
    # `filters.form_split` (optional): a row that joins alternates (`a - b`,
    # `a، b`) is several rows with the same tags.
    seps = _form_split(cfg)
    # `filters.form_drop_rows` (optional): [{tags, exact_tags, single_char}] rules.
    drop_rows = [(frozenset(t.lower() for t in r["tags"]), bool(r.get("exact_tags")),
                  bool(r.get("single_char"))) for r in cfg["filters"].get("form_drop_rows") or []]
    routed = {tag for tag, _, _ in _script_rules(cfg)}
    if cfg["filters"].get("headword_form"):
        routed.add(cfg["filters"]["headword_form"]["tag"].strip().lower())
    rows: list[list] = []
    seen = set()
    for f in rec.get("forms") or []:
        # A row routed to the headword's other-script spellings is not a form.
        if routed and routed & _tag_set(f):
            continue
        form = clean_text(f.get("form", ""))
        for pat in strip:
            form = pat.sub("", form)
        tags = _form_tags(f.get("tags"))
        if any(t.lower().startswith("error-") for t in tags):
            if skips is not None:
                skips.add("form dropped: the source marked it with an error- tag", form.strip() or "?")
            continue
        pieces = [form]
        for sep in seps:
            pieces = [q for piece in pieces for q in piece.split(sep)]
        for piece in pieces:
            piece = piece.strip().lstrip("\ufeff")
            if "{{" in piece or "}}" in piece:
                if skips is not None:
                    skips.add("form dropped: a template leak ({{ or }} in its text)", piece)
                continue
            if _mark_after_space(piece):
                if skips is not None:
                    skips.add("form dropped: a combining mark after a space (notation fragment)", piece)
                continue
            if in_script and piece and not dl.script_ok(piece, cfg):
                if skips is not None:
                    skips.add("form dropped: not in the language's script", piece)
                continue
            if not piece or piece == "-" or piece == word and not tags:
                continue
            if drop & {t.lower() for t in tags}:
                continue
            if drop_rows and _form_row_dropped(drop_rows, piece, word, tags):
                if skips is not None:
                    skips.add("form dropped: matches filters.form_drop_rows", f"{word}: {piece}")
                continue
            key = (piece, tuple(tags))
            if key in seen:
                continue
            seen.add(key)
            rows.append([piece, tags])
    return rows


DEDUPE_MARKS_DEFAULT = ("\u0301", "\u0300")     # acute and grave: Russian stress, accents


def dedupe_form_marks(rows: list[list], marks) -> tuple[list[list], int]:
    """`filters.forms_dedupe_marks`: a row whose text differs from another's only
    by the [marks] (an iterable of combining characters) is merged into the row
    that has the marks (the first such one), which takes the position of the
    group's first row; the tag sets are united (sorted). Rows with no marked twin stay as they are. Returns
    (rows, number of rows dropped). Any other mark (ё, й) is never ignored."""
    drop = set(marks)

    def key(text: str) -> str:
        return unicodedata.normalize("NFC", "".join(
            c for c in unicodedata.normalize("NFD", text) if c not in drop))

    groups: dict[str, list[int]] = {}
    for i, (text, _) in enumerate(rows):
        groups.setdefault(key(text), []).append(i)

    def marked(text: str) -> bool:
        return any(c in drop for c in unicodedata.normalize("NFD", text))

    gone: set[int] = set()                # rows merged into another or moved
    placed: dict[int, list] = {}          # first index of a group -> its merged row
    n_dropped = 0
    for idxs in groups.values():
        keep = next((i for i in idxs if marked(rows[i][0])), None)
        if len(idxs) < 2 or keep is None:
            continue
        tags: set = set(rows[keep][1])
        gone.add(keep)
        for i in idxs:
            if not marked(rows[i][0]):
                tags |= set(rows[i][1])
                gone.add(i)
                n_dropped += 1
        # The marked row takes the group's first position; other marked rows stay.
        first = idxs[0]
        gone.discard(first)
        placed[first] = [rows[keep][0], sorted(tags)]
    out = []
    for i, (t, tg) in enumerate(rows):
        if i in placed:
            out.append(placed[i])
        elif i not in gone:
            out.append([t, tg])
    return out, n_dropped


def first_alternative(base: str, cfg: dict) -> str:
    """`filters.target_first_alternative`: a form-of target that lists
    alternatives (`a\\b`) is its first alternative; no key, no change."""
    sep = cfg["filters"].get("target_first_alternative")
    if sep and sep in base:
        first = base.split(sep)[0].strip()
        return first or base
    return base


def has_kept_tag(rec: dict, cfg: dict) -> bool:
    """`filters.keep_sense_tags`: whether some sense of [rec] carries one of
    the tags (always true when the config has none)."""
    keep = cfg["filters"].get("keep_sense_tags")
    return not keep or any(sense_has_kept_tag(s, keep) for s in rec.get("senses") or [])


def sense_has_kept_tag(s: dict, keep: list) -> bool:
    tags = [t for key in ("tags", "raw_tags") for t in s.get(key) or [] if isinstance(t, str)]
    return bool(dl.dropped_tags(tags, keep))     # the same lower-case, word-wise comparison


def match_gloss_form_of(rules: list, gloss: str) -> tuple[str, str] | None:
    """`filters.gloss_form_of`: (description, base word) when [gloss] matches a
    rule's pattern and the description (lower case) is one of the rule's
    prefixes or starts with one at a word boundary; a rule with no prefixes
    takes any description. The description is returned in lower case, the
    base word without trailing punctuation. A description holding " of " is
    refused (the pattern split at the wrong "of")."""
    for rx, prefixes in rules:
        m = rx.search(gloss)
        if not m:
            continue
        # A group that did not take part (an optional one) is None: no match.
        desc = (m.group(1) or "").strip()
        base = (m.group(2) or "").strip().rstrip(".,;:)").strip()
        low = desc.lower()
        if " of " in f" {low} ":
            continue          # "plural of a piece of cake": the description swallowed an "of"
        if desc and base and (not prefixes or any(low == p or low.startswith(p + " ") for p in prefixes)):
            return low, base
    return None


_GLOSS_SUB_MAX = 1000


def apply_gloss_sub(rules: list, gloss: str) -> str:
    """`filters.gloss_sub`: each (compiled pattern, replacement) in order. The
    text is cut to 1000 characters first so that a pattern cannot run long on
    a huge gloss; the result is stripped and its spaces collapsed."""
    out = gloss[:_GLOSS_SUB_MAX]
    for rx, repl in rules:
        out = rx.sub(repl, out)
    return re.sub(r" {2,}", " ", out).strip() if out != gloss else gloss


def translation_key(tr: str) -> str:
    """`examples.dedupe_by_translation`: a translation as NFC, stripped, lower
    case and with its white space collapsed."""
    return re.sub(r"\s+", " ", unicodedata.normalize("NFC", tr).strip().lower())


def has_headword(text: str, head: str) -> bool:
    """Whether [text] contains [head] (exact, both NFC)."""
    return bool(head) and unicodedata.normalize("NFC", head) in unicodedata.normalize("NFC", text)


def _replace_by_identity(lst: list, old: dict, new: dict) -> None:
    for i, x in enumerate(lst):
        if x is old:
            lst[i] = new
            return


def convert_senses(rec: dict, cfg: dict, skips: Skips, word: str, blocker=None):
    """(senses, redirects, gender set, (senses seen, senses dropped for a
    sensitive tag)) of one record. A sense that is a form of another word is a
    redirect: (base word, kind, tags). An example the blocker refuses is dropped
    (see `dl.Blocker`); the sense stays."""
    flt = cfg["filters"]
    drop = flt["drop_sense_tags"]
    sensitive = (cfg.get("examples") or {}).get("sensitive_tags", [])
    gloss_drop = [re.compile(p) for p in flt.get("drop_gloss_patterns", [])]
    keep = flt.get("keep_sense_tags")
    drop_topics = {t.lower() for t in flt.get("drop_sense_topics") or []}
    gloss_fo = [(re.compile(r["pattern"]), [p.strip().lower() for p in r.get("prefixes", [])])
                for r in flt.get("gloss_form_of") or []]
    gloss_sub = [(re.compile(r["pattern"]), r.get("repl", "")) for r in flt.get("gloss_sub") or []]
    dedupe = bool((cfg.get("examples") or {}).get("dedupe_by_translation"))
    mono = dl.monolingual(cfg)
    # translations of the examples kept so far in this record: the kept example
    # and the lists it is in (`dedupe_by_translation` prefers the copy that
    # contains the headword)
    kept_tr: dict[str, tuple[dict, list, dict]] = {}
    multi_line = (cfg.get("engines") or {}).get("reading_source") == "head_template"
    n_seen = n_sensitive = 0
    senses: list[dict] = []
    redirects: list[tuple[str, str, list[str]]] = []
    genders: set[str] = set()
    for s in rec.get("senses") or []:
        tags = [t for t in s.get("tags") or [] if isinstance(t, str)]
        raw = [t for t in s.get("raw_tags") or [] if isinstance(t, str)]
        # A tag the source's parser could not read (`error-unknown-tag`) is no
        # tag: it is removed, the sense stays.
        errs = [t for t in tags + raw if t.lower().startswith("error-")]
        if errs:
            skips.add("sense tag removed: an error- tag", f"{word}: {errs[0]}")
            tags = [t for t in tags if t not in errs]
            raw = [t for t in raw if t not in errs]
        # Tags and the raw tags (the source's own words) are judged alike.
        all_tags = tags + raw
        if keep and not dl.dropped_tags(all_tags, keep):
            skips.add("sense dropped: no tag of filters.keep_sense_tags", word)
            continue
        bad = dl.dropped_tags(all_tags, drop)
        if not (s.get("form_of") or s.get("alt_of")):
            n_seen += 1
        if bad:
            skips.add(f"sense dropped: tagged {bad[0]}", word)
            if dl.dropped_tags(all_tags, sensitive):
                n_sensitive += 1
            continue
        if drop_topics:
            hit = next((t for t in s.get("topics") or []
                        if isinstance(t, str) and t.lower() in drop_topics), None)
            if hit:
                skips.add(f"sense dropped: topic {hit.lower()} (filters.drop_sense_topics)", word)
                continue
        for key, kind in (("form_of", "form"), ("alt_of", "alt")):
            if s.get(key):
                for tgt in s[key]:
                    base = tgt.get("word") if isinstance(tgt, dict) else None
                    if isinstance(base, str) and base:
                        rtags = [t for t in tags if t not in NOT_A_TAG]
                        target = clean_text(base)
                        alt = first_alternative(target, cfg)
                        if alt != target:
                            skips.add("form-of target had alternatives: the first taken (filters.target_first_alternative)",
                                      f"{word} -> {target}")
                        redirects.append((alt, kind, rtags))
                break
        else:
            glosses = [g.strip() for g in s.get("glosses") or [] if isinstance(g, str) and g.strip()]
            if not glosses:
                skips.add("sense dropped: no gloss", word)
                continue
            bad_gloss = next((p.pattern for p in gloss_drop if p.search(glosses[0])), None)
            if bad_gloss:
                skips.add("sense dropped: its gloss matches filters.drop_gloss_patterns", f"{word}: {glosses[0][:60]}")
                continue
            gloss = ": ".join(glosses[-2:]) if len(glosses) > 1 else glosses[0]
            if mono and len(glosses) > 1:
                # English Wiktionary nests deeply and its group headings end in
                # `:` or `.`: one colon between the two, and the sub-sense alone
                # when both would be cut off.
                gloss = f"{glosses[-2].rstrip(' .:;,')}: {glosses[-1]}"
                if len(gloss) > 300:
                    gloss = glosses[-1]
            tidy = strip_gloss_residue(gloss)
            if tidy != gloss:
                skips.add("gloss cleaned: template remnants, <...> notes or stray < > removed", f"{word}: {gloss[:60]}")
                if not tidy:
                    skips.add("sense dropped: nothing left of its gloss after cleaning", word)
                    continue
                gloss = tidy
            gloss = clean_gloss(gloss)
            if not gloss:
                skips.add("gloss holds unparsed markup", word)
                continue
            if gloss_sub:
                subbed = apply_gloss_sub(gloss_sub, gloss)
                if subbed != gloss:
                    skips.add("gloss cleaned: filters.gloss_sub", f"{word}: {gloss[:60]}")
                    if not subbed:
                        skips.add("sense dropped: nothing left of its gloss after cleaning", word)
                        continue
                    gloss = subbed
            if gloss_fo:
                # A sense with no form_of that only says "<description> of <word>":
                # a form row of that word (what a form_of sense becomes), the
                # description its tag. Needs the word to be an entry, like any form.
                hit = match_gloss_form_of(gloss_fo, clean_gloss(glosses[0]) or "")
                if hit:
                    desc, base = hit
                    rtags = sorted({t for t in tags if t not in NOT_A_TAG} | {desc})
                    redirects.append((first_alternative(clean_text(base), cfg), "form", rtags))
                    skips.add("sense turned into a form row of its base word (filters.gloss_form_of; "
                              "dropped later if the base word is not an entry)", f"{word}: {glosses[0][:60]}")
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
                if mono:
                    # No translation to hold it to: only the usage examples
                    # Wiktionary's editors wrote, never a quotation (untyped
                    # ones are quotations too).
                    if (e.get("type") != "example" or not text or "\n" in text
                            or len(text) > flt["example_max_chars"]):
                        continue
                    if blocker is not None and blocker.reason(text, "t"):
                        skips.add("example dropped: a blocked word, link or number", word)
                        continue
                    exs.append({"t": text, "s": "w"})
                    continue
                if e.get("type") not in (None, "example") or not text or not tr:
                    continue
                cut = False
                if multi_line:
                    text, tr, why = japanese_example(text, tr)
                    if why:
                        skips.add(why, word)
                        continue
                    cut = text != (e.get("text") or "").strip()
                if len(text) > flt["example_max_chars"] or len(tr) > flt["example_max_chars"] * 1.3:
                    continue
                if blocker is not None:
                    why = blocker.reason(text, "t") or blocker.reason(tr, "tr")
                    if why:
                        skips.add("example dropped: a blocked word, link or number", word)
                        continue
                if dedupe:
                    key = translation_key(tr)
                    if key in kept_tr:
                        old, old_sense, old_exs = kept_tr[key]
                        if not has_headword(old["t"], word) and has_headword(text, word):
                            new = {"t": text, "tr": tr, "s": "w"}
                            _replace_by_identity(old_exs, old, new)
                            _replace_by_identity(old_sense.get("ex") or [], old, new)
                            kept_tr[key] = (new, old_sense, old_exs)
                        skips.add("example dropped: same translation as a kept example "
                                  "(examples.dedupe_by_translation)", word)
                        continue
                new_ex = {"t": text, "tr": tr, "s": "w"}
                if dedupe:
                    kept_tr[key] = (new_ex, sense, exs)
                exs.append(new_ex)
                if cut:
                    skips.add("example text cut to its first line (romaji and English lines dropped)", word)
            if exs:
                sense["ex"] = exs[:flt["max_examples_per_sense"]]
            syn = filter_synonyms(word_list(s.get("synonyms"), skips, word), cfg, skips, word)[:5]
            if syn:
                sense["syn"] = syn
            senses.append(sense)
        for t in tags:
            if t in GENDER:
                genders.add(GENDER[t])
    return senses, redirects, genders, (n_seen, n_sensitive)


def convert(cfg: dict, records) -> tuple[list[dict], dict]:
    flt = cfg["filters"]
    eng = cfg["engines"]
    lang_name = cfg["sources"]["wiktionary"]["dump"]
    skips = Skips()
    blocker = dl.Blocker(cfg)
    share = (cfg.get("examples") or {}).get("sensitive_share", 0.5)
    hw_drop = [re.compile(p) for p in flt.get("headword_drop", [])]
    ety_sub = [(re.compile(r["pattern"]), r.get("repl", "")) for r in flt.get("etymology_sub") or []]
    dedupe_tr = bool((cfg.get("examples") or {}).get("dedupe_by_translation"))
    no_forms = set(flt.get("no_forms_pos", []))
    hform = flt.get("headword_form")
    tf = TargetFold(cfg) if flt.get("target_fold") else None
    strips = [re.compile(p) for p in flt.get("form_strip", [])]
    # Headwords left out whole (`filters.drop_words`), whatever their senses say.
    dropped = {w.casefold() for w in flt.get("drop_words", [])}
    entries: dict[tuple[str, str], dict] = {}
    redirects: list[tuple[str, str, str, str, list[str]]] = []   # (form, pos, base, kind, tags)
    soft: list[tuple[str, str, list[str]]] = []                  # (page, pos, targets)
    align: Counter = Counter()   # (Traditional char, Simplified char) -> words aligning them
    n_records = n_swapped = 0
    seen_n: dict[tuple[str, str], int] = {}
    sens_n: dict[tuple[str, str], int] = {}
    for rec in records:
        n_records += 1
        title = clean_text(rec.get("word", "")).strip()
        word = title
        pos = flt["pos"].get(rec.get("pos"))
        if not word or pos is None:
            skips.add("record dropped: no word or part of speech not kept", word or "?")
            continue
        extra_hf: list[str] = []
        swapped = headword_from_form(rec, cfg, title) if hform else None
        if swapped:
            word, extra_hf = swapped
            n_swapped += 1
            if len(word) == len(title) > 1:
                for a, b in zip(title, word):
                    if a != b:
                        align[(a, b)] += 1
        if word.casefold() in dropped:
            skips.add("record dropped: on filters.drop_words", word)
            continue
        if hw_drop and any(p.search(word) for p in hw_drop):
            skips.add("record dropped: headword matches filters.headword_drop", word)
            continue
        if not dl.script_ok(word, cfg):
            skips.add("record dropped: headword not in the language's script", word)
            continue
        if not has_kept_tag(rec, cfg):
            skips.add("record dropped: no sense with a kept tag", word)
            continue
        senses, reds, genders, counts = convert_senses(rec, cfg, skips, word, blocker)
        seen_n[(word, pos)] = seen_n.get((word, pos), 0) + counts[0]
        sens_n[(word, pos)] = sens_n.get((word, pos), 0) + counts[1]
        for base, kind, tags in reds:
            redirects.append((word, pos, base, kind, tags))
        if not senses:
            if hform and not reds and isinstance(rec.get("redirects"), list) and rec["redirects"] \
                    and not any(s.get("glosses") for s in rec.get("senses") or []) \
                    and _in_scripts(word, tuple(hform["scripts"])):
                # A soft-redirect page (Simplified Chinese `简`, "see 簡"): it
                # becomes an other-script spelling of the entry it points at.
                soft.append((word, pos, [clean_text(t) for t in rec["redirects"] if isinstance(t, str)]))
            elif not reds:
                skips.add("record dropped: no usable sense", word)
            continue
        e = entries.setdefault((word, pos), {
            "id": f"{word}#{pos}", "h": word, "p": pos, "s": [], "fm": [], "ety": [],
            "_gender": set(), "_der": [], "_rel": [], "_ant": [], "_title": title})
        if rec.get("src") and "src" not in e:
            # A record from a source other than Wiktionary's own pages: its source
            # code, its id in that source, and a Latin-letter reading it carries.
            e["src"] = rec["src"]
            for k in ("sr", "rd"):
                if isinstance(rec.get(k), str) and rec[k]:
                    e[k] = rec[k]
        e["s"].extend(senses)
        e["_gender"] |= genders
        for hf in [*extra_hf, *convert_script_forms(rec, cfg, word, skips)]:
            e.setdefault("_hf", [])
            if hf not in e["_hf"]:
                e["_hf"].append(hf)
        # Hints for the engines (never shipped; `dictionary_normalise.py` reads and removes them).
        if eng.get("ipa_input") == "stressed_form" and "ih" not in e:
            ih = stressed_form(rec, word)
            if ih:
                e["ih"] = ih
        if eng.get("ipa_hint") == "head_template_tr" and "ht" not in e:
            ht = head_template_tr(rec)
            if ht:
                e["ht"] = ht
        if eng.get("reading_source") == "head_template" and "rs" not in e:
            rs = source_reading(rec, word)
            if rs:
                e["rs"] = rs
        have = {(f[0], tuple(f[1])) for f in e["fm"]}
        for row in ([] if pos in no_forms else convert_forms(rec, cfg, word, skips)):
            if (row[0], tuple(row[1])) not in have:
                e["fm"].append(row)
                have.add((row[0], tuple(row[1])))
        ety = clean_etymology(rec.get("etymology_text"), word, lang_name, flt["etymology_max_chars"], skips,
                              ety_sub)
        if ety and ety not in e["ety"]:
            e["ety"].append(ety)
        for src, dst in (("derived", "_der"), ("related", "_rel"), ("antonyms", "_ant")):
            for w in word_list(rec.get(src), skips, word):
                if w not in e[dst] and w != word:
                    e[dst].append(dl.nfc(w))
        for w in filter_synonyms(word_list(rec.get("synonyms"), skips, word), cfg, skips, word):
            if w not in e["_rel"] and w != word:
                e["_rel"].append(dl.nfc(w))
    used: set[str] = set()
    if hform:
        scripts = tuple(hform["scripts"])
        # A soft-redirect page (`马`, "see 馬") heads the entry of the page it points at;
        # the Traditional title becomes an hf. Only a pair that Wiktionary's own aligned
        # Simplified rows confirm (`align`) counts, so `关` -> `笑`, Japanese `悪` -> `惡`
        # and variant pages (国 囯 囻 圀 䆐 -> 國: the most aligned words win) are not used.
        # Ties go to the lower code point, and entries are visited in title order, so
        # the output does not depend on the order of the input records.
        chosen: dict[str, str] = {}
        for sword, _, targets in sorted(soft):
            for t in targets:
                if align[(t, sword)] > align[(t, chosen.get(t, ""))]:
                    chosen[t] = sword
        used = set(chosen.values())
        for t, sword in sorted(chosen.items()):
            for e in [x for x in entries.values() if x["h"] == x["_title"] == t]:
                _rehead(entries, e, sword, (seen_n, sens_n))
        # A single hanzi still headed by its title (the extract has no soft page for
        # 間 來 萬 ...) takes the Simplified character that the aligned rows give for
        # it, when one character has at least 3 such words and 80% of them.
        best: dict[str, tuple[int, str]] = {}
        total: Counter = Counter()
        for (a, b), c in align.items():
            total[a] += c
            best[a] = max(best.get(a, (0, "")), (c, b))
        singles = [x for x in entries.values() if len(x["h"]) == 1 and x["h"] == x["_title"]]
        for e in sorted(singles, key=lambda x: (x["h"], x["p"])):
            count, simp = best.get(e["h"], (0, ""))
            if count >= 3 and count >= 0.8 * total[e["h"]] and _in_scripts(simp, scripts):
                _rehead(entries, e, simp, (seen_n, sens_n))
    # Redirects: each form becomes a row of its base word.
    by_word: dict[str, list[dict]] = defaultdict(list)
    for (w, _), e in entries.items():
        by_word[w].append(e)
    if hform:
        # A page title that is no longer a headword (Traditional `簡`, whose
        # entry is headed `简`) still finds its entry.
        for e in list(entries.values()):
            for t in e.get("_hf", []):
                if not any(x is e for x in by_word[t]):
                    by_word[t].append(e)
    by_key: dict[str, dict[str, list[dict]]] = {}
    if tf:
        for w, lst in by_word.items():
            by_key.setdefault(tf.key(w), {})[w] = lst
    by_fold = 0

    by_hyphen = 0

    def find(base: str, pos: str | None = None) -> list[dict]:
        """The entries a base word names: exactly as written, then with the
        source's own notes cut (`filters.form_strip`), then, when the config
        asks (`filters.target_fold`), by the folded key, taken only when that
        key is one headword's."""
        nonlocal by_fold, by_hyphen
        cands = [base]
        cut = base
        for pat in strips:
            cut = pat.sub("", cut)
        cut = cut.strip()
        if cut and cut != base:
            cands.append(cut)
        for b in cands:
            if by_word.get(b):
                return by_word[b]
        if tf:
            for b in cands:
                heads = by_key.get(tf.key(b))
                if heads and len(heads) == 1:
                    by_fold += 1
                    return next(iter(heads.values()))
        if pos is not None and flt.get("target_hyphen"):
            # `filters.target_hyphen`: a bound stem (`-taka`) names the headword
            # without the hyphen, taken only when its part of speech is the
            # form record's.
            for b in cands:
                bare = b.lstrip("-")
                if bare != b and bare:
                    same = [e for e in by_word.get(bare, []) if e["p"] == pos]
                    if same:
                        by_hyphen += 1
                        return same
        return []

    n_soft = 0
    for sword, spos, targets in soft:
        hit = False
        if hform:
            targets = [t for t in targets if chosen.get(t) == sword]
            if not targets:
                skips.add("soft redirect not kept: Wiktionary's Simplified rows do not confirm it", sword)
                continue
        for t in targets:
            found = find(t)
            ents = [e for e in found if e["p"] == spos] or found
            if ents:
                hit = True
                e = ents[0]
                lst = e.setdefault("_hf", [])
                if sword != e["h"] and sword not in lst:
                    lst.append(sword)
                    n_soft += 1
        if not hit:
            skips.add("soft redirect not kept: its target is not an entry", f"{sword} -> {', '.join(targets[:3])}")
    added = unresolved = already = 0
    for form, pos, base, kind, tags in redirects:
        found = find(base, pos)
        targets = [e for e in found if e["p"] == pos] or found
        if not targets:
            unresolved += 1
            skips.add("form not kept: its base word is not an entry", f"{form} -> {base}")
            continue
        e = targets[0]
        if form == e["h"] or form == base:
            continue
        if "{{" in form or "}}" in form:
            skips.add("form dropped: a template leak ({{ or }} in its text)", f"{form} -> {base}")
            continue
        if e["p"] in no_forms:
            skips.add("form not kept: its base word's part of speech takes no forms (filters.no_forms_pos)",
                      f"{form} -> {base}")
            continue
        # A redirect row is a forms row: the config's drop_form_tags and the
        # always-on error- rule judge its tags too (abbreviation, misspelling).
        bad = dl.dropped_tags(tags, flt["drop_form_tags"]) or [
            t for t in tags if t.lower().startswith("error-")]
        if bad:
            skips.add(f"form not kept: its sense is tagged {bad[0]} (filters.drop_form_tags)", f"{form} -> {base}")
            continue
        if any(f[0] == form for f in e["fm"]):
            already += 1
            continue
        row_tags = tags if kind == "form" else sorted(set(tags) | {"alternative"})
        e["fm"].append([form, row_tags])
        added += 1
    # `filters.drop_all_caps_homographs`: a word list without capitals lets
    # `IT` in with `it`; an all-capitals entry goes when its lower-case spelling
    # is an entry too, or an inflected form of one (`AM`, `am` of `be`). `TV`,
    # whose `tv` is neither, stays, as does a word of `filters.keep_all_caps`
    # (`AI`, whose `ai` is a sloth).
    if flt.get("drop_all_caps_homographs"):
        keep_caps = set(flt.get("keep_all_caps", []))
        lower = {w for w, _ in entries if w == w.lower()}
        # Another spelling or an abbreviation is not an inflected form.
        inflected: dict[str, set[str]] = defaultdict(set)
        for (w, _), e in entries.items():
            for f, tags in e["fm"]:
                if not {"alternative", "abbreviation"} & set(tags):
                    inflected[f].add(w)
        for key in [k for k in entries
                    if len(k[0]) > 1 and k[0] == k[0].upper() != k[0].lower() and k[0] not in keep_caps
                    and (k[0].lower() in lower or inflected.get(k[0].lower(), set()) - {k[0]})]:
            skips.add("entry dropped: all capitals, and the word itself is an entry or a form "
                      "(filters.drop_all_caps_homographs)", key[0])
            del entries[key]
    # A pack of the common words only (`sources.frequency`) can link to few of
    # a word's derived terms: those it can are taken first, before the cap.
    linkable = {w for w, _ in entries} if "frequency" in cfg["sources"] else None
    out: list[dict] = []
    n_hf_entries = n_hf = n_hf_marks = 0
    dd = flt.get("forms_dedupe_marks")
    dd_marks = (DEDUPE_MARKS_DEFAULT if dd is True else dd) if dd else None
    dd_entries = dd_rows = 0
    for key, e in entries.items():
        # Sensitive: mostly vulgar, slur or derogatory senses, or a headword the
        # blocker would refuse. It keeps its Wiktionary content, no Tatoeba.
        if (sens_n.get(key, 0) and sens_n[key] >= share * seen_n[key]) or blocker.reason(e["h"], "t"):
            e["sx"] = True
        e["s"] = e["s"][:flt["max_senses"]]
        # A proper noun kept by `filters.keep_names` keeps its first meaning
        # only: the rest are places and people of the same name.
        if e["p"] == "noun" and e["h"] in (flt.get("keep_names") or []):
            e["s"] = e["s"][:1]
        if not e["s"]:
            skips.add("entry dropped: no sense left", e["h"])
            continue
        e.pop("_title", None)
        g = e.pop("_gender")
        if g:
            e["g"] = "".join(sorted(g, key="mfn".index))
        if dd_marks:
            e["fm"], n_dd = dedupe_form_marks(e["fm"], dd_marks)
            dd_entries += 1 if n_dd else 0
            dd_rows += n_dd
        e["fm"] = e["fm"][:(flt.get("max_forms_by_pos") or {}).get(e["p"], flt["max_forms"])]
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
            vals = e.pop(key)
            if linkable is not None:
                vals = [w for w in vals if w in linkable]
            vals = vals[:flt["max_related"]]
            if vals:
                rel[name] = vals
        if rel:
            e["rel"] = rel
        # Examples: at most max_examples_per_entry across the senses.
        left = flt["max_examples_per_entry"]
        seen_tr: dict[str, tuple[dict, dict, list]] = {}
        for s in e["s"]:
            if dedupe_tr and "ex" in s:
                # Homograph records merged into one entry: the same rule across them.
                kept = []
                for x in s["ex"]:
                    k = translation_key(x["tr"])
                    if k in seen_tr:
                        old, old_sense, old_list = seen_tr[k]
                        if not has_headword(old["t"], e["h"]) and has_headword(x["t"], e["h"]):
                            _replace_by_identity(old_list, old, x)
                            _replace_by_identity(old_sense.get("ex") or [], old, x)
                            seen_tr[k] = (x, old_sense, old_list)
                        skips.add("example dropped: same translation as a kept example "
                                  "(examples.dedupe_by_translation)", e["h"])
                        continue
                    seen_tr[k] = (x, s, kept)
                    kept.append(x)
                s["ex"] = kept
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
    if tf:
        stats["form_records_resolved_by_folded_key"] = by_fold
    if flt.get("target_hyphen"):
        stats["form_records_resolved_by_hyphen_stripped_target"] = by_hyphen
    if dd_marks:
        stats["form_rows_merged_by_marks"] = dd_rows
        stats["entries_with_form_rows_merged_by_marks"] = dd_entries
    if hform:
        stats["headwords_replaced_by_the_tagged_form"] = n_swapped
        stats["soft_redirect_spellings_added"] = n_soft
        stats["soft_redirect_pages_not_confirmed"] = sum(1 for w, _, _ in soft if w not in used)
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
    records = dl.read_jsonl_gz(src)
    if not args.input:
        # Words from other sources (dictionary_translations.py, dictionary_lexemes.py):
        # read after the language's own pages.
        for name in ("translations.jsonl.gz", "lexemes.jsonl.gz"):
            if (work / name).is_file():
                records = itertools.chain(records, dl.read_jsonl_gz(work / name))
    entries, report = convert(cfg, records)
    dl.gz_write(work / "entries.jsonl.gz",
                "".join(dl.jdump(e) + "\n" for e in entries).encode("utf-8"))
    report["measure"] = m.done()
    (work / "convert-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"convert {cfg['language']}: {report['stats']}, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
