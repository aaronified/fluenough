#!/usr/bin/env python3
"""Step 2b of the dictionary pipeline: example sentences from Tatoeba, linked
to entries by the words they hold (wiki/Dictionary-Pack-Format.md, stage 2).

    python3 tools/dictionary_examples.py es --work /tmp/dict-work

Reads `<work>/<lang>/entries.jsonl.gz` (from `dictionary_convert.py`) and
`<work>/<lang>/tatoeba.jsonl.gz` (from `dictionary_fetch.py --source tatoeba`);
writes `<work>/<lang>/entries-examples.jsonl.gz` and `examples-report.json`.

Sentences first. A pair whose sentence or translation holds a blocked word, an
e-mail address, a link or too many digits is dropped (`dictionary_lib.Blocker`,
the config's `examples.block_words`), and an entry marked `sx` (sensitive) is
never given a sentence.

How a sentence finds an entry. The sentence is cut into words. Each word, and
each run of up to `max_ngram` words, longest runs first, is looked up exactly
(lower case, accents kept) in two tables built from the entries: the
headwords, and the rows of the forms tables. Precision is chosen over recall,
because without a part-of-speech tagger a sentence cannot say which reading of
a word is meant:
  * a headword match wins over a form match (`casa` is the noun, not a form of
    `casar`) and blocks it; a form matches only when exactly one entry holds it
    (`pies`, of `pie` and `piar`, links to neither), and not when the word
    without its accents is a headword (`maquina`, máquina);
  * of several entries with one headword (`mayor`, noun and adjective) only the
    fullest is linked;
  * a word inside a longer run that matched (`a ciegas`) is not linked alone;
  * a lone word of a part of speech in `examples.tatoeba.skip_pos` is never
    linked by itself (the interjection `nombre`);
  * a word written with a capital (inside the sentence, or its first word: a
    name cannot be told from it) is not linked to a lower-case headword;
  * the English translation must say what the entry says (`require_gloss_match`):
    some content word of one of the entry's glosses is a word of the translation,
    up to a regular ending (talk, talking). `vaya`, "a joke", is not linked to
    "I hope you are all well"; a sentence is tied to the sense it is shown with;
  * of several sentences, one where the word appears once is preferred;
  * a word with no accents at all is also looked up by the search key, as a
    headword only; an accented word is never folded into another word.
A sentence says nothing about which sense it shows, so Tatoeba examples are an
entry-level list `ex`, after the examples Wiktionary gave the senses.

Which sentences. Short and common first: a sentence's score is its distance
from `ideal_words` words, plus two for every word that is rare in Tatoeba's own
sentences of the language; the best `max_per_entry` per entry are kept, ties by
sentence id, so the same input gives the same output. Only pairs with an English
translation are ever read. Each example keeps both sentences' ids and authors
(`id`, `by`, `tid`, `tby`): Tatoeba is CC BY 2.0 FR and the credit is part of
the licence.

Languages written without spaces (Chinese): `examples.tatoeba.segmenter:
"longest-match"` cuts each run of letters into the longest headwords and forms
of the pack, left to right (a character no entry holds is a token of its own,
a run of Latin letters one token); every rule above then applies to those
tokens unchanged. Off by default.

A monolingual language (`monolingual: true`, English) has sentences without
translations (`{id, t, by}`): each sentence alone is checked, there is no gloss
match, and an example keeps its id and author.

`examples.tatoeba.exact_case` (English) holds capitals to both sides: a word
in lower case is never linked to a capitalised headword (`rules` is a form of
`rule`, not `Rules`, the football code), and a sentence's first word is not
linked to a capitalised headword when the word also has a lower-case one
(`It`, `May`). Off by default.

`search.word_joiners` keeps a character between letters inside a word (`don't`,
`e-mail`), so a piece of a word is never linked to another headword; the
typographic apostrophe and hyphens are read as the plain ones.
`examples.tatoeba.tie_pos` (English: noun, then verb) decides between homographs
with as many senses (fewer than `filters.max_senses`) by part of speech instead
of by number of forms. Both off by default.

Nothing is written or translated here. Stdlib and PyYAML only.
"""

from __future__ import annotations

import argparse
import json
import sys
import unicodedata
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_lib as dl  # noqa: E402
from dictionary_convert import DEDUPE_MARKS_DEFAULT  # noqa: E402

RARE_BELOW = 3
HYPHENS = ("-", "\u2010", "\u2011")
# Typographic twins of a joiner: one spelling for the lookup.
TWINS = (("\u2019", "'"), ("\u2032", "'"), ("\u2010", "-"), ("\u2011", "-"))


def _spelling(text: str) -> str:
    """[text] as compared for `exact_accent`: NFC, lower case, one hyphen
    character, one apostrophe, single spaces."""
    t = dl.nfc(text.lower())
    for h in HYPHENS[1:]:
        t = t.replace(h, "-")
    return " ".join(t.replace("\u2019", "'").split())


def _wordy(c: str) -> bool:
    return c.isalnum() or unicodedata.category(c).startswith("M")


def _contains_spelling(low: str, spelling: str) -> bool:
    """Whether [spelling] is in [low] not inside a longer word."""
    start = low.find(spelling)
    while start >= 0:
        end = start + len(spelling)
        before = low[start - 1] if start else " "
        after = low[end] if end < len(low) else " "
        if not _wordy(before) and not _wordy(after):
            return True
        start = low.find(spelling, start + 1)
    return False


words = dl.words


class Linker:
    """The entries' words, in the tables the sentences are looked up in."""

    def __init__(self, cfg: dict, entries: list[dict]) -> None:
        self.cfg = cfg
        self.word_opts = dl.word_options(cfg)
        joiners = self.word_opts.get("joiners", "")
        self.twins = [(a, b) for a, b in TWINS if a in joiners and b in joiners]
        info_only = (cfg.get("filters") or {}).get("forms_info_only_tags") or []
        tb = cfg["examples"]["tatoeba"]
        self.max_ngram = tb["max_ngram"]
        self.skip_pos = set(tb.get("skip_pos", []))
        # `exact_accent` (optional): no folded-key lookup (a word typed without
        # its accents is not linked to an accented headword), and a headword or
        # form written with a hyphen needs the hyphen in the sentence.
        self.exact_accent = bool(tb.get("exact_accent"))
        # (key, entry) -> the spellings (NFC, lower case) the entry writes the key with,
        # or None once one of them has no hyphen (then the words apart are fine).
        self.hyphen: dict[tuple[str, int], list[str] | None] = {}
        self.pos = [e["p"] for e in entries]
        self.upper = [e["h"][:1].isupper() for e in entries]
        self.size = [(len(e["s"]), len(e.get("fm", []))) for e in entries]
        # `tie_pos` (optional): parts of speech in order of preference. Of two
        # listed ones with as many senses, the earlier wins whatever their forms.
        self.tie_pos = list(tb.get("tie_pos", []))
        self.sense_cap = cfg["filters"]["max_senses"]
        # A sensitive entry is in the tables (so it still makes a form
        # ambiguous) but is never given a sentence.
        self.sensitive = {i for i, e in enumerate(entries) if e.get("sx")}
        self.head: dict[str, list[int]] = {}
        self.form: dict[str, list[int]] = {}
        self.head_f: dict[str, list[int]] = {}
        self.form_f: dict[str, list[int]] = {}
        # `exact_case`: capitalised headwords have tables of their own.
        self.exact_case = bool(tb.get("exact_case"))
        self.cap_head: dict[str, list[int]] = {}
        self.cap_head_f: dict[str, list[int]] = {}
        for i, e in enumerate(entries):
            for text in [e["h"]] + list(e.get("hf", [])):
                if self.exact_case and text[:1].isupper():
                    self._add(self.cap_head, self.cap_head_f, text, i)
                else:
                    self._add(self.head, self.head_f, text, i)
            for f, ftags in e.get("fm", []):
                if info_only and dl.dropped_tags(ftags, info_only):
                    continue        # a classifier is shown, not a word a sentence is linked by
                self._add(self.form, self.form_f, f, i)
        self._add_unstressed_form_keys()
        self.segmenter = tb.get("segmenter")
        if self.segmenter:
            self.seg_max = max((len(k) for k in [*self.head, *self.form] if " " not in k), default=1)

    def tokens(self, text: str) -> tuple[list[str], list[bool]]:
        """The words of a sentence and which of them are written with a capital.
        Normally the runs of letters; with `segmenter: longest-match` each run is
        cut into the longest known headwords and forms, left to right. A
        character of `search.word_joiners` between letters is part of the word:
        `don't` is not `don` and `t`."""
        text = self._one_spelling(text)
        if not self.segmenter:
            ws = words(text, **self.word_opts)
            orig = dl.words(text, lower=False, **self.word_opts)
            return ws, ([w[:1].isupper() for w in orig] if len(orig) == len(ws) else [False] * len(ws))
        out: list[str] = []
        for run in words(text, **self.word_opts):
            i = 0
            while i < len(run):
                for n in range(min(self.seg_max, len(run) - i), 0, -1):
                    if run[i:i + n] in self.head or run[i:i + n] in self.form:
                        break
                else:
                    # Unknown: a run of Latin letters is one token, any other character its own.
                    n = 1
                    if run[i].isascii():
                        while i + n < len(run) and run[i + n].isascii():
                            n += 1
                out.append(run[i:i + n])
                i += n
        return out, [False] * len(out)

    def _add_unstressed_form_keys(self) -> None:
        """`filters.forms_dedupe_marks` keeps only the marked twin of a form row,
        so a form is also indexed without those marks (the default acute and
        grave, or the marks the setting names): a sentence word typed without
        the stress still finds it. Only a key no word already has, and only when
        one entry owns it, so no existing link can become ambiguous."""
        dd = (self.cfg.get("filters") or {}).get("forms_dedupe_marks")
        marks = (DEDUPE_MARKS_DEFAULT if dd is True else dd) if dd else None
        if not marks or not (self.cfg.get("search") or {}).get("strip_marks"):
            return
        drop = set(marks)
        extra: dict[str, set[int]] = {}
        for key, got in self.form.items():
            bare = unicodedata.normalize("NFC", "".join(
                c for c in unicodedata.normalize("NFD", key) if c not in drop))
            if bare != key and bare not in self.form:
                extra.setdefault(bare, set()).update(got)
        for bare, got in extra.items():
            if len(got) == 1:
                self.form[bare] = sorted(got)

    def _one_spelling(self, text: str) -> str:
        """[text] with the typographic twin of a joiner written as the joiner."""
        for a, b in self.twins:
            text = text.replace(a, b)
        return text

    def _add(self, exact: dict, folded: dict, text: str, i: int) -> None:
        ws = words(self._one_spelling(text), **self.word_opts)
        if not ws or len(ws) > self.max_ngram:
            return
        key = " ".join(ws)
        if self.exact_accent and len(ws) > 1:
            spelled = _spelling(text)
            if "-" not in spelled:
                self.hyphen[(key, i)] = None
            elif self.hyphen.get((key, i), []) is not None:
                self.hyphen.setdefault((key, i), []).append(spelled)
        lst = exact.setdefault(key, [])
        if i not in lst:
            lst.append(i)
        lst = folded.setdefault(dl.fold(key, self.cfg), [])
        if i not in lst:
            lst.append(i)

    def _primary(self, found: list[int]) -> list[int]:
        """Of homographs (one string, several parts of speech) the one with the
        most senses, then forms, then the earliest part of speech: a sentence
        does not say which, and the commonest reading is the likeliest. With
        `tie_pos`, forms do not decide between two listed parts of speech,
        unless both were cut at `max_senses` (go: neither is the smaller)."""
        if len(found) < 2:
            return found
        best = max(found, key=lambda i: (self.size[i], -i))
        if self.pos[best] in self.tie_pos and self.size[best][0] < self.sense_cap:
            tied = [i for i in found if self.size[i][0] == self.size[best][0] and self.pos[i] in self.tie_pos]
            best = min(tied, key=lambda i: (self.tie_pos.index(self.pos[i]), -self.size[i][1], i))
        return [best]

    def _pick(self, heads: dict, forms: dict, key: str, single: bool,
              exact: bool = True) -> list[int] | None:
        """The entries a key stands for, or None when it stands for none. A
        headword match is taken first (all its homographs, except a lone word
        of a part of speech in `skip_pos`); a headword blocks any form reading
        of the same word. A form match is taken only when exactly one entry
        holds that form: an ambiguous form (`pies`, of `pie` and `piar`) links
        to nobody."""
        found = heads.get(key)
        if found is not None:
            keep = [i for i in found if not (single and self.pos[i] in self.skip_pos)]
            return self._primary(keep) if keep else None
        found = forms.get(key)
        if found is not None and len(found) == 1:
            if exact and dl.fold(key, self.cfg) in self.head_f:
                return None       # also a headword once its accents are gone (`maquina`, máquina)
            i = found[0]
            return None if (single and self.pos[i] in self.skip_pos) else [i]
        return None

    def _hyphen_ok(self, key: str, got: list[int], text: str) -> list[int]:
        """[got] without the entries that write [key] only with a hyphen
        somewhere (`sud-est`, `est-ce que`) when the sentence [text] does not
        hold one of their spellings as written: each hyphen present, each space
        a space, on word boundaries."""
        low = None
        keep = []
        for i in got:
            spellings = self.hyphen.get((key, i))
            if not spellings:
                keep.append(i)
                continue
            if low is None:
                low = _spelling(text)
            if any(_contains_spelling(low, sp) for sp in spellings):
                keep.append(i)
        return keep

    def hits(self, ws: list[str], caps: list[bool] | None = None,
             text: str | None = None) -> dict[int, tuple[int, int]]:
        """Entry index to (how it matched: 0 exact, 1 by the folded key, and in how many places) for
        the words and runs of words of the sentence, longest runs first: a word
        inside a run that matched is not looked up on its own. [caps] says which
        words are written with a capital inside the sentence: such a word is a
        name (or a sentence's first word, which cannot be told from one), and is
        not linked to an entry whose headword is lower case."""
        out: dict[int, tuple[int, int]] = {}
        covered: set[int] = set()
        n = len(ws)
        for size in range(min(self.max_ngram, n), 0, -1):
            single = size == 1
            for a in range(0, n - size + 1):
                if single and a in covered:
                    continue
                key = " ".join(ws[a:a + size])
                heads = self.head
                if self.exact_case and single and caps and caps[a]:
                    if a == 0 and key in self.head:
                        continue        # only the sentence's start, as far as one can tell
                    heads = self.cap_head
                got = self._pick(heads, self.form, key, single)
                how = 0
                if got and not single and self.exact_accent and text is not None:
                    got = self._hyphen_ok(key, got, text)
                if (got is None and single and not self.exact_accent and key not in self.head and dl.fold(key, self.cfg) == key):
                    # A word written with no accents at all (a sentence typed
                    # without them) is looked up by the folded key, as a headword
                    # only, never as a form; an accented word (`alquiló`) is not
                    # folded into another word (`alquilo`).
                    got = self._pick(self.head_f, {}, dl.fold(key, self.cfg), single, False)
                    how = 1
                if got and single and caps and caps[a]:
                    got = [i for i in got if self.upper[i]]
                elif got and self.exact_case:
                    got = [i for i in got if not self.upper[i]]
                if not got:
                    continue
                if not single:
                    covered.update(range(a, a + size))
                for i in got:
                    if i in self.sensitive:
                        continue
                    old = out.get(i)
                    out[i] = (how if old is None else min(how, old[0]), 1 if old is None else old[1] + 1)
        return out


def link(cfg: dict, entries: list[dict], pairs) -> dict:
    ex = cfg["examples"]["tatoeba"]
    blocker = dl.Blocker(cfg)
    pairs = list(pairs)
    blocked: Counter[str] = Counter()
    safe = []
    mono = dl.monolingual(cfg)
    for p in pairs:
        why = blocker.reason(p["t"], "t") or (None if mono else blocker.reason(p["tr"], "tr"))
        if why:
            blocked[why] += 1
        else:
            safe.append(p)
    pairs = safe
    freq: Counter[str] = Counter()
    toks: list[list[str]] = []
    caps_list: list[list[bool]] = []
    linker = Linker(cfg, entries)
    for p in pairs:
        ws, caps = linker.tokens(p["t"])
        toks.append(ws)
        freq.update(ws)
        caps_list.append(caps)
    cap = ex["max_per_entry"]
    need_gloss = bool(ex.get("require_gloss_match"))
    gloss_cache: dict[int, set[str]] = {}
    gloss_dropped = 0

    def gloss_of(i: int) -> set[str]:
        if i not in gloss_cache:
            ws: set[str] = set()
            for s in entries[i]["s"]:
                ws |= dl.gloss_content_words(s["g"])
            gloss_cache[i] = ws
        return gloss_cache[i]

    best: dict[int, list[tuple]] = {}
    usable = linked = 0
    for p, ws, caps in zip(pairs, toks, caps_list):
        if not ex["min_words"] <= len(ws) <= ex["max_words"]:
            continue
        usable += 1
        rare = sum(1 for w in ws if freq[w] < RARE_BELOW)
        base = abs(len(ws) - ex["ideal_words"]) + 2 * rare
        found = linker.hits(ws, caps, p["t"])
        if found and need_gloss:
            tw = set(words(p["tr"]))
            kept = {i: v for i, v in found.items() if dl.gloss_matches(gloss_of(i), tw)}
            gloss_dropped += len(found) - len(kept)
            found = kept
        if found:
            linked += 1
        for i, (how, count) in found.items():
            score = base + 3 * how + 2 * (count - 1)
            lst = best.setdefault(i, [])
            if any(x[2]["t"] == p["t"] for x in lst):
                continue
            lst.append((score, p["id"], p))
            lst.sort(key=lambda x: (x[0], x[1]))
            del lst[cap:]
    n_with = 0
    for i, lst in best.items():
        entries[i]["ex"] = []
        for _, _, p in lst:
            e = {"t": p["t"], "tr": p.get("tr"), "s": "t", "id": p["id"]}
            if "by" in p:
                e["by"] = p["by"]
            e["tid"] = p.get("tid")
            if "tby" in p:
                e["tby"] = p["tby"]
            entries[i]["ex"].append({k: v for k, v in e.items() if v is not None})
        n_with += 1
    per = Counter(len(v) for v in best.values())
    sense_ex = sum(1 for e in entries if any("ex" in s for s in e["s"]))
    any_ex = sum(1 for e in entries if "ex" in e or any("ex" in s for s in e["s"]))
    return {"pairs_read": len(pairs) + sum(blocked.values()),
            "pairs_blocked": sum(blocked.values()),
            "pairs_blocked_by_reason": dict(blocked.most_common(25)),
            "pairs_in_length_range": usable,
            "pairs_linked_to_an_entry": linked,
            "links_dropped_translation_does_not_say_the_gloss": gloss_dropped,
            "entries": len(entries),
            "entries_sensitive_without_tatoeba": sum(1 for e in entries if e.get("sx")),
            "entries_with_tatoeba_examples": n_with,
            "entries_with_a_wiktionary_sense_example": sense_ex,
            "entries_with_any_example": any_ex,
            "share_entries_with_any_example": round(any_ex / len(entries), 4) if entries else 0,
            "entries_by_number_of_tatoeba_examples": dict(sorted(per.items()))}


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
    if "tatoeba" not in cfg["sources"]:
        print("this language's config has no tatoeba source", file=sys.stderr)
        return 2
    work = dl.work_dir(args.work, cfg["language"])
    entries = list(dl.read_jsonl_gz(work / "entries.jsonl.gz"))
    stats = link(cfg, entries, dl.read_jsonl_gz(work / "tatoeba.jsonl.gz"))
    dl.gz_write(work / "entries-examples.jsonl.gz",
                "".join(dl.jdump(e) + "\n" for e in entries).encode("utf-8"))
    report = {"stats": stats, "measure": m.done()}
    (work / "examples-report.json").write_text(
        json.dumps(report, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"examples {cfg['language']}: {stats}, {m.done()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
