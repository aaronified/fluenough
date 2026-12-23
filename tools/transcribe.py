#!/usr/bin/env python3
"""A word's reading in ISO 15919 letters, as it is said, and its broad IPA
(ADR-0025).

    python3 tools/transcribe.py hi "कितना" kitna      # reading and IPA
    python3 tools/transcribe.py es "la casa"          # IPA
    python3 tools/transcribe.py fr "les enfants"      # IPA
    python3 tools/transcribe.py ml "ഞാൻ വരുന്നു"       # reading and IPA
    python3 tools/transcribe.py pa "ਪਾਣੀ" paani        # Gurmukhi, with tone
    python3 tools/transcribe.py or "ଘର" ghara           # Odia script
    python3 tools/transcribe.py sa "संस्कृतम्"          # IAST reading and IPA
    python3 tools/transcribe.py ur "کتنا" kitna       # Urdu script (also `hi`)
    python3 tools/transcribe.py ar "شكراً" shukran    # Arabic, from the reading
    python3 tools/transcribe.py ks "کٲشُر"             # Kashmiri, read from its marks

ISO 15919 writes letters, not sounds: कितना is `kitanā` letter for letter.
The decks write the word as it is said, in ISO 15919's letters: `kitnā`.
How a word is said is not in its letters alone. Hindi drops some inherent
vowels and keeps others, Bengali says one as [ɔ] or [o] or not at all, and
the anusvara is whichever nasal comes next. So the transcription takes a
hint: the word as people type it (`kitna`), which shows what is said. It
reads the hint against the letters, keeps the vowels the hint keeps, and
writes ISO letters and IPA for what is said. Without a hint, or with one
that does not fit the letters, it falls back on rules, and says so.

The tables below are each language's sounds. They are a contributor's aid
for writing a card's `reading` and `ipa`; the app reads neither from here.
Standard library only, like the other deck tools.
"""

from __future__ import annotations

import difflib
import re
import sys
import unicodedata
from dataclasses import dataclass, field
from pathlib import Path

# --- Scripts -----------------------------------------------------------------

# The Indic blocks share one layout: a letter's offset from its block's
# start is the same in each script (ISCII order).
BLOCKS = {"hi": 0x0900, "mr": 0x0900, "sa": 0x0900, "vsn": 0x0900, "bn": 0x0980, "as": 0x0980,
          "gu": 0x0A80, "pa": 0x0A00, "or": 0x0B00, "ta": 0x0B80, "te": 0x0C00, "kn": 0x0C80,
          "ml": 0x0D00}

# Offsets of the independent vowels, and the vowel signs, to a vowel name.
VOWELS = {0x05: "a", 0x06: "aa", 0x07: "i", 0x08: "ii", 0x09: "u", 0x0A: "uu",
          0x0B: "r", 0x0D: "ce", 0x0E: "se", 0x0F: "e", 0x10: "ai",
          0x11: "co", 0x12: "so", 0x13: "o", 0x14: "au", 0x60: "rr",
          0x72: "ce", 0x73: "a", 0x74: "co"}
SIGNS = {0x3E: "aa", 0x3F: "i", 0x40: "ii", 0x41: "u", 0x42: "uu", 0x43: "r",
         0x44: "rr", 0x45: "ce", 0x46: "se", 0x47: "e", 0x48: "ai",
         0x49: "co", 0x4A: "so", 0x4B: "o", 0x4C: "au", 0x56: "ai",
         0x57: "au"}
# Offsets of the consonants, to an ISO 15919 letter.
CONSONANTS = {
    0x15: "k", 0x16: "kh", 0x17: "g", 0x18: "gh", 0x19: "ṅ",
    0x1A: "c", 0x1B: "ch", 0x1C: "j", 0x1D: "jh", 0x1E: "ñ",
    0x1F: "ṭ", 0x20: "ṭh", 0x21: "ḍ", 0x22: "ḍh", 0x23: "ṇ",
    0x24: "t", 0x25: "th", 0x26: "d", 0x27: "dh", 0x28: "n", 0x29: "ṉ",
    0x2A: "p", 0x2B: "ph", 0x2C: "b", 0x2D: "bh", 0x2E: "m",
    0x2F: "y", 0x30: "r", 0x31: "ṟ", 0x32: "l", 0x33: "ḷ", 0x34: "ḻ",
    0x35: "v", 0x36: "ś", 0x37: "ṣ", 0x38: "s", 0x39: "h",
}
# A consonant with a nukta, to the letter it makes.
NUKTA = {"k": "q", "kh": "k͟h", "g": "ġ", "j": "z", "ḍ": "ṛ", "ḍh": "ṛh",
         "ph": "f", "y": "ẏ", "n": "ṉ", "r": "ṟ", "ḷ": "ḻ"}
# Devanagari's composed nukta letters, and Bengali's.
COMPOSED = {0x0958: "q", 0x0959: "k͟h", 0x095A: "ġ", 0x095B: "z", 0x095C: "ṛ",
            0x095D: "ṛh", 0x095E: "f", 0x095F: "ẏ",
            0x09DC: "ṛ", 0x09DD: "ṛh", 0x09DF: "ẏ",
            0x09F0: "r",   # Assamese ৰ
            0x09F1: "v",   # Assamese ৱ
            0x0A5E: "f",
            0x0CDE: "ḻ",   # Kannada ೞ
            0x0C58: "ts",  # Telugu ౘ, the archaic ts (not in ISO 15919)
            0x0C59: "dz"}  # Telugu ౙ, the archaic dz (not in ISO 15919)
# Telugu's vocalic l: ఌ ౡ, and the signs ౢ ౣ, by offset.
TE_VOWELS = {0x0C: "l", 0x61: "ll"}
TE_SIGNS = {0x62: "l", 0x63: "ll"}
KHANDA_TA = 0x09CE        # Bengali ৎ: a t with no vowel
# Malayalam's chillu letters, a consonant with no vowel, by offset: ൺ ൻ ർ ൽ
# ൾ ൿ. ൻ is written ṉ, as the decks write it, where ന is n.
CHILLU = {0x7A: "ṇ", 0x7B: "ṉ", 0x7C: "r", 0x7D: "l", 0x7E: "ḷ", 0x7F: "k"}
VIRAMA, NUKTA_SIGN, ANUSVARA, CANDRABINDU, VISARGA, AVAGRAHA = (
    0x4D, 0x3C, 0x02, 0x01, 0x03, 0x3D)
TELUGU_ARDHA = 0x0C01     # ఁ, the half nasal: also CANDRABINDU's offset
DIGITS = range(0x66, 0x70)
DANDA = {"।": ".", "॥": ".", "…": "...", "—": " - ", "–": " - "}
QUOTES = {"“": "'", "”": "'", "‘": "'", "’": "'", '"': "'"}
ZW = {"‌", "‍"}


@dataclass
class Unit:
    """One sound-bearing piece of the written word: a consonant, a vowel, a
    nasal or a mark, or a break between words."""
    kind: str             # C, V (written vowel), I (inherent vowel), N
                          # (anusvara), M (candrabindu), H (visarga),
                          # VIR (a virama ending a word), SP, P (punctuation)
    letter: str = ""      # ISO letter or vowel name; punctuation itself
    yaphala: bool = False  # Bengali ্য after this consonant
    vaphala: bool = False  # Bengali ্ব after this consonant
    # A conjunct said otherwise than its letters (ज्ञ gy): the ISO letters,
    # IPA and typed spellings this consonant is said with instead.
    fixed: tuple[str, str, list[str]] | None = None
    # Filled by alignment: the ISO letters and IPA for what is said.
    iso: str = ""
    ipa: str = ""
    said: str = ""        # the hint's letters this unit took


def parse(text: str, lang: str) -> list[Unit]:
    """[text] as units, in order. A consonant that carries no vowel sign and
    no virama is followed by its inherent vowel."""
    base = BLOCKS[lang]
    text = unicodedata.normalize("NFC", text)
    units: list[Unit] = []
    i = 0
    chars = [c for c in text if c not in ZW]

    def off(c: str) -> int | None:
        o = ord(c) - base
        return o if 0 <= o < 0x80 else None

    while i < len(chars):
        c = chars[i]
        o = off(c)
        cp = ord(c)
        if c.isspace():
            units.append(Unit("SP", " "))
            i += 1
            continue
        if cp in COMPOSED or (o is not None and o in CONSONANTS):
            letter = COMPOSED.get(cp) or CONSONANTS[o]
            if lang == "as" and cp == 0x09F1:
                letter = "w"
            i += 1
            if i < len(chars) and off(chars[i]) == NUKTA_SIGN:
                letter = NUKTA.get(letter, letter)
                i += 1
            if lang in ("bn", "as") and letter == "y" and units and \
                    units[-1].kind == "VIR" and False:
                pass
            unit = Unit("C", letter)
            units.append(unit)
            # What follows: a sign, a virama, or the inherent vowel.
            if i < len(chars) and off(chars[i]) == VIRAMA:
                i += 1
                # Bengali য-ফলা and ব-ফলা are marks on the consonant before.
                if lang in ("bn", "as") and i < len(chars):
                    nxt = off(chars[i])
                    # র্য is r and j, not a য-ফলা.
                    if nxt == 0x2F and ord(chars[i]) != 0x09DF and \
                            unit.letter != "r":
                        unit.yaphala = True
                        i += 1
                        i = _vowel_after(chars, i, off, units, lang)
                        continue
                    # র্ব is r and b, not a ব-ফলা: পূর্ব purbo.
                    if nxt == 0x2C and unit.letter not in ("m", "b", "r"):
                        unit.vaphala = True
                        i += 1
                        i = _vowel_after(chars, i, off, units, lang)
                        continue
                if i >= len(chars) or not _is_consonant(chars[i], off):
                    units.append(Unit("VIR"))
                continue
            i = _vowel_after(chars, i, off, units, lang)
            continue
        if lang == "ml" and o in CHILLU:
            units.append(Unit("C", CHILLU[o]))
            units.append(Unit("VIR"))
            i += 1
            continue
        if cp == KHANDA_TA:
            units.append(Unit("C", "t"))
            units.append(Unit("VIR"))
            i += 1
            continue
        if o is not None and o in VOWELS:
            units.append(Unit("V", VOWELS[o]))
            i += 1
            continue
        if lang == "te" and o is not None and o in TE_VOWELS:
            units.append(Unit("V", TE_VOWELS[o]))
            i += 1
            continue
        # A Telugu dependent vowel sign with no consonant before it (a
        # suffix written -ిన, or a bare ending ాం) is read as the vowel
        # it stands for, with no consonant and no inherent a (#1357).
        if lang == "te" and o is not None and (o in SIGNS or o in TE_SIGNS):
            units.append(Unit("V", SIGNS.get(o) or TE_SIGNS[o]))
            i += 1
            continue
        if o is not None and o in (ANUSVARA, CANDRABINDU, VISARGA) or \
                (lang == "te" and ord(c) == 0x0C00):
            kind = {ANUSVARA: "N", CANDRABINDU: "M", VISARGA: "H"}.get(o, "M")
            units.append(Unit(kind))
            i += 1
            continue
        if o is not None and o in DIGITS:
            units.append(Unit("P", str(o - 0x66)))
            i += 1
            continue
        if o == AVAGRAHA:
            i += 1
            continue
        if c in DANDA:
            units.append(Unit("P", DANDA[c]))
        elif c in QUOTES:
            units.append(Unit("P", QUOTES[c]))
        else:
            units.append(Unit("P", c))
        i += 1
    if lang == "as":
        units = _apostrophes(units)
    return _clusters(units, lang)


def _apostrophes(units: list[Unit]) -> list[Unit]:
    """Assamese marks an inherent vowel said [o], not [ɔ], with an
    apostrophe after its consonant: ল'ৰা lorā."""
    out: list[Unit] = []
    for u in units:
        if u.kind == "P" and u.letter == "'" and out and out[-1].kind == "I":
            out[-1].letter = "o"
            continue
        out.append(u)
    return out


# Conjuncts said otherwise than their letters, by language: the two
# consonants' ISO letters, IPA and typed spellings, as said.
CLUSTERS = {
    "hi": {("j", "ñ"): [("g", "ɡ", ["g", "j", "d"]),
                        ("y", "j", ["y", "n", "ny", ""])],
           ("k", "ṣ"): [("k", "k", ["k"]),
                        ("ś", "ʃ", ["sh", "s", "ch", "x", "h"])]},
    "mr": {("j", "ñ"): [("d", "d̪", ["d", "g", "j"]),
                        ("ny", "ɲ", ["ny", "n", "y", ""])],
           ("k", "ṣ"): [("k", "k", ["k"]),
                        ("ṣ", "ʂ", ["sh", "s", "ch", "x", "h"])]},
    "gu": {("j", "ñ"): [("g", "ɡ", ["g", "j", "d"]),
                        ("n", "n", ["n", "ny", "y", ""])],
           ("k", "ṣ"): [("k", "k", ["k"]),
                        ("ś", "ʃ", ["sh", "s", "ch", "x", "h"])]},
    "bn": {("j", "ñ"): [("g", "ɡ", ["g"]), ("g", "ɡ", ["g", ""])],
           ("k", "ṣ"): [("k", "k", ["k", ""]), ("kh", "kʰ", ["kh", "k"])]},
    "as": {("j", "ñ"): [("g", "ɡ", ["g"]), ("y", "j", ["y", ""])],
           ("k", "ṣ"): [("k", "k", ["k", ""]), ("kh", "kʰ", ["kh", "k"])]},
}


def _clusters(units: list[Unit], lang: str) -> list[Unit]:
    table = CLUSTERS.get(lang, {})
    for k in range(len(units) - 1):
        a, b = units[k], units[k + 1]
        if a.kind == "C" and b.kind == "C" and (a.letter, b.letter) in table:
            first, second = table[(a.letter, b.letter)]
            a.fixed, b.fixed = first, second
    return units


def _is_consonant(c: str, off) -> bool:
    o = off(c)
    return ord(c) in COMPOSED or (o is not None and o in CONSONANTS)


def _vowel_after(chars, i, off, units, lang) -> int:
    if lang == "te" and i < len(chars) and off(chars[i]) in TE_SIGNS:
        units.append(Unit("S", TE_SIGNS[off(chars[i])]))
        return i + 1
    if i < len(chars) and off(chars[i]) in SIGNS:
        units.append(Unit("V", SIGNS[off(chars[i])], ))
        units[-1].kind = "S"
        return i + 1
    if i < len(chars) and off(chars[i]) == VIRAMA:
        units.append(Unit("VIR"))
        return i + 1
    units.append(Unit("I", "a"))
    return i


# --- Languages ---------------------------------------------------------------

# How each vowel is written and said, by language: (ISO letters, IPA).
_VOWELS_TE = {"a": ("a", "a"), "aa": ("ā", "aː"), "i": ("i", "i"),
              "ii": ("ī", "iː"), "u": ("u", "u"), "uu": ("ū", "uː"),
              "r": ("ru", "ru"), "rr": ("rū", "ruː"), "se": ("e", "e"),
              "l": ("l\u0325", "lu"), "ll": ("l\u0325\u0304", "luː"),
              "e": ("ē", "eː"), "ai": ("ai", "ai"), "so": ("o", "o"),
              "o": ("ō", "oː"), "au": ("au", "au"), "ce": ("ê", "æ"),
              "co": ("ô", "ɔ")}
VOWEL_TABLES = {
    "hi": {"a": ("a", "ə"), "aa": ("ā", "aː"), "i": ("i", "ɪ"),
           "ii": ("ī", "iː"), "u": ("u", "ʊ"), "uu": ("ū", "uː"),
           "r": ("ri", "rɪ"), "rr": ("rī", "riː"), "e": ("ē", "eː"),
           "se": ("e", "e"), "ai": ("ai", "ɛː"), "o": ("ō", "oː"),
           "so": ("o", "o"), "au": ("au", "ɔː"), "ce": ("ê", "ɛ"),
           "co": ("ô", "ɔ")},
    "mr": {"a": ("a", "ə"), "aa": ("ā", "a"), "i": ("i", "i"),
           "ii": ("i", "i"), "u": ("u", "u"), "uu": ("u", "u"),
           "r": ("ru", "ru"), "rr": ("ru", "ru"), "e": ("e", "e"),
           "se": ("e", "e"), "ai": ("ai", "əi"), "o": ("o", "o"),
           "so": ("o", "o"), "au": ("au", "əu"), "ce": ("ê", "æ"),
           "co": ("ô", "ɔ")},
    "gu": {"a": ("a", "ə"), "aa": ("ā", "a"), "i": ("i", "i"),
           "ii": ("i", "i"), "u": ("u", "u"), "uu": ("u", "u"),
           "r": ("ru", "ru"), "rr": ("ru", "ru"), "e": ("e", "e"),
           "se": ("e", "e"), "ai": ("ai", "əi"), "o": ("o", "o"),
           "so": ("o", "o"), "au": ("au", "əu"), "ce": ("ê", "ɛ"),
           "co": ("ô", "ɔ")},
    "bn": {"a": ("ô", "ɔ"), "aa": ("ā", "a"), "i": ("i", "i"),
           "ii": ("i", "i"), "u": ("u", "u"), "uu": ("u", "u"),
           "r": ("ri", "ri"), "rr": ("ri", "ri"), "e": ("e", "e"),
           "se": ("e", "e"), "ai": ("oi", "oi"), "o": ("o", "o"),
           "so": ("o", "o"), "au": ("ou", "ou"), "ce": ("ê", "æ"),
           "co": ("ô", "ɔ")},
    "as": {"a": ("ô", "ɔ"), "aa": ("ā", "a"), "i": ("i", "i"),
           "ii": ("i", "i"), "u": ("u", "u"), "uu": ("u", "u"),
           "r": ("ri", "ri"), "rr": ("ri", "ri"), "e": ("e", "e"),
           "se": ("e", "e"), "ai": ("ôi", "ɔi"), "o": ("u", "ʊ"),
           "so": ("u", "ʊ"), "au": ("ôu", "ɔu"), "ce": ("ê", "ɛ"),
           "co": ("ô", "ɔ")},
    # Punjabi (punjabi() below): no short e or o, so ਏ and ਓ are written e and
    # o, as the decks write them; the short vowels are ɪ ʊ and the schwa.
    "pa": {"a": ("a", "ə"), "aa": ("ā", "aː"), "i": ("i", "ɪ"),
           "ii": ("ī", "iː"), "u": ("u", "ʊ"), "uu": ("ū", "uː"),
           "e": ("e", "eː"), "ai": ("ai", "ɛː"), "o": ("o", "oː"),
           "au": ("au", "ɔː")},
    "te": _VOWELS_TE,
    "kn": _VOWELS_TE,
    # Tamil: five short and five long vowels and two diphthongs; the decks
    # say the short ones as they are written (no schwa), ஐ ai and ஔ au.
    "ta": {"a": ("a", "a"), "aa": ("ā", "aː"), "i": ("i", "i"),
           "ii": ("ī", "iː"), "u": ("u", "u"), "uu": ("ū", "uː"),
           "se": ("e", "e"), "e": ("ē", "eː"), "ai": ("ai", "ai"),
           "so": ("o", "o"), "o": ("ō", "oː"), "au": ("au", "au")},
    # Malayalam: ഋ is said ru. The inherent a is said [ə] unless it is the
    # word's last vowel (malayalam() below).
    "ml": {"a": ("a", "ə"), "aa": ("ā", "aː"), "i": ("i", "i"),
           "ii": ("ī", "iː"), "u": ("u", "u"), "uu": ("ū", "uː"),
           "r": ("ṛ", "ɾɯ"), "rr": ("ṝ", "ɾɯː"), "se": ("e", "e"),
           "e": ("ē", "eː"), "ai": ("ai", "ai"), "so": ("o", "o"),
           "o": ("ō", "oː"), "au": ("au", "au")},
}

# How each consonant is written and said, where a language departs from the
# ISO letter and the common IPA below.
_IPA = {"k": "k", "kh": "kʰ", "g": "ɡ", "gh": "ɡʱ", "ṅ": "ŋ",
        "c": "tʃ", "ch": "tʃʰ", "j": "dʒ", "jh": "dʒʱ", "ñ": "ɲ",
        "ṭ": "ʈ", "ṭh": "ʈʰ", "ḍ": "ɖ", "ḍh": "ɖʱ", "ṇ": "ɳ",
        "t": "t̪", "th": "t̪ʰ", "d": "d̪", "dh": "d̪ʱ", "n": "n", "ṉ": "n",
        "p": "p", "ph": "pʰ", "b": "b", "bh": "bʱ", "m": "m",
        "y": "j", "r": "r", "ṟ": "r", "l": "l", "ḷ": "ɭ", "ḻ": "ɻ",
        "v": "ʋ", "w": "w", "ś": "ʃ", "ṣ": "ʂ", "s": "s", "h": "ɦ",
        "q": "q", "k͟h": "x", "ġ": "ɣ", "z": "z", "f": "f",
        "ṛ": "ɽ", "ṛh": "ɽʱ", "ẏ": "j", "x": "x",
        "ts": "ts", "dz": "dz"}
CONSONANT_TABLES: dict[str, dict[str, tuple[str, str]]] = {
    "hi": {"ṣ": ("ś", "ʃ"), "ṟ": ("r", "r"), "ẏ": ("y", "j")},
    "mr": {"ṟ": ("r", "r")},
    "gu": {"ṣ": ("ś", "ʃ")},
    # Punjabi: ਰ is the tap [ɾ] (the decks write it so), ਵ is [ʋ].
    "pa": {"r": ("r", "ɾ"), "v": ("v", "ʋ")},
    "bn": {"ṇ": ("n", "n"), "ñ": ("n", "n"), "y": ("j", "dʒ"),
           "ẏ": ("y", "j"), "v": ("b", "b"), "ṣ": ("ś", "ʃ"),
           "ś": ("ś", "ʃ"), "s": ("ś", "ʃ"), "h": ("h", "ɦ"),
           "ṛh": ("ṛ", "ɽ")},
    "as": {"c": ("s", "s"), "ch": ("s", "s"), "j": ("z", "z"),
           "jh": ("z", "z"), "y": ("z", "z"), "ẏ": ("y", "j"),
           "ṭ": ("t", "t"), "ṭh": ("th", "tʰ"), "ḍ": ("d", "d"),
           "ḍh": ("dh", "dʱ"), "t": ("t", "t"), "th": ("th", "tʰ"),
           "d": ("d", "d"), "dh": ("dh", "dʱ"), "ṇ": ("n", "n"),
           "ñ": ("n", "n"), "r": ("r", "ɹ"), "ṛ": ("r", "ɹ"),
           "ṛh": ("rh", "ɹ"), "ś": ("x", "x"), "ṣ": ("x", "x"),
           "s": ("x", "x"), "h": ("h", "h"), "v": ("b", "b"),
           "w": ("w", "w")},
    # Tamil's stops are one letter each: the decks write and say them
    # voiceless (the voicing between vowels is the narrow IPA's job,
    # tools/derive_phonetic.py). ச is s, but tʃ doubled or after ஞ
    # (tamil() below). ற is [r], ர the tap [ɾ].
    "ta": {"c": ("c", "s"), "r": ("r", "ɾ"), "ṟ": ("ṟ", "r"),
           "h": ("h", "h")},
    "te": {"ṟ": ("ṟ", "r"), "h": ("h", "h")},
    "kn": {"ṟ": ("r", "r"), "ḻ": ("ḷ", "ɭ"), "h": ("h", "h")},
    # Malayalam's ര and റ are both a tap; ḻ (ഴ) is kept apart from ḷ (ള).
    "ml": {"r": ("r", "ɾ"), "ṟ": ("ṟ", "ɾ"), "h": ("h", "h")},
}


def consonant(letter: str, lang: str) -> tuple[str, str]:
    table = CONSONANT_TABLES[lang]
    if letter in table:
        return table[letter]
    return letter, _IPA[letter]


# How people type each ISO letter in chat: the spellings a hint may use.
TYPED = {
    "k": ["k", "c", "q"], "kh": ["kh", "k"], "g": ["g"], "gh": ["gh", "g"],
    "ṅ": ["ng", "n"], "c": ["ch", "c", "s"], "ch": ["chh", "ch", "c", "s"],
    "j": ["j", "z"], "jh": ["jh", "j", "z"], "ñ": ["ny", "n"],
    "ṭ": ["t"], "ṭh": ["th", "t"], "ḍ": ["d", "r"], "ḍh": ["dh", "d", "rh"],
    "ṇ": ["n"], "t": ["t", "th"], "th": ["th", "t"], "d": ["d", "dh"],
    "dh": ["dh", "d"], "n": ["n"], "ṉ": ["n"], "p": ["p"],
    "ph": ["ph", "f", "p"], "b": ["b", "v"], "bh": ["bh", "b", "v"],
    "m": ["m"], "y": ["y", "j", "z", "i", "e"], "r": ["r"], "ṟ": ["r"],
    "l": ["l"], "ḷ": ["l", "zh"], "ḻ": ["l", "zh"],
    "v": ["v", "w", "b", "o", "u"], "w": ["w", "v", "o", "u"],
    "ś": ["sh", "s", "x"], "ṣ": ["sh", "s", "x", "kh"], "s": ["s", "sh", "x"],
    "h": ["h"], "ts": ["ts", "ch", "c", "s"], "dz": ["dz", "j", "z"],
    "q": ["q", "k"], "k͟h": ["kh", "k"], "ġ": ["gh", "g"],
    "z": ["z", "j"], "f": ["f", "ph"], "ṛ": ["r", "d", "rr"],
    "ṛh": ["rh", "r", "dh", "d"], "ẏ": ["y", "e", "i"], "x": ["x"],
}
TYPED_VOWELS = {
    "a": ["a", "o", "u"], "aa": ["aa", "a"], "i": ["i", "e", "ee"],
    "ii": ["ee", "ii", "i"], "u": ["u", "o", "oo"], "uu": ["oo", "uu", "u"],
    "r": ["ri", "ru", "r", "rri"], "rr": ["ri", "ru"],
    "l": ["lu", "li", "l"], "ll": ["lu", "li", "l"],
    "e": ["e", "ae", "ee", "a", "ay", "ai", "ya", "i"],
    "se": ["e", "a", "ae"], "ai": ["ai", "ae", "ei", "oi", "e", "ay", "ay"],
    "o": ["o", "oo", "u"], "so": ["o", "u"],
    "au": ["au", "ou", "o", "ow", "ao", "aw"], "ce": ["e", "a", "ae"],
    "co": ["o", "aw", "au"],
}


# --- Alignment ---------------------------------------------------------------

@dataclass
class Choice:
    iso: str
    ipa: str
    typed: list[str]
    cost: int = 0
    tag: str = ""


def _lower(hint: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFC", hint.lower()))


def choices(units: list[Unit], k: int, lang: str) -> list[Choice]:
    """The ways unit [k] may be said, each with how it is typed."""
    u = units[k]
    if u.kind == "C" and u.fixed:
        iso, ipa, typed = u.fixed
        out = [Choice(iso, ipa, [t for t in typed if t])]
        if "" in typed:
            out.append(Choice("", "", [""], 1, "silent"))
        return out
    if u.kind == "C":
        iso, ipa = consonant(u.letter, lang)
        typed = TYPED[u.letter]
        if u.yaphala or u.vaphala:
            glide = ("y",) if u.yaphala else ("w", "b", "o")
            typed = [d + x for t in typed for d in (t, _doubled(t))
                     for x in ("",) + glide]
        out = [Choice(iso, ipa, typed)]
        # A vowel said between two consonants written together: ख़त्म
        # khatam. It is typed, but not written.
        if k + 1 < len(units) and units[k + 1].kind == "C":
            out.append(Choice(iso, ipa, [t + "a" for t in typed], 2))
        # A doubled consonant is often typed once: సిక్కాపట్టె sikkapatte,
        # but అమ్మ amma.
        nxt = _next_consonant(units, k)
        if nxt is not None and nxt.letter in (u.letter, u.letter + "h"):
            out.append(Choice(iso, ipa, [""], 1, "single"))
        if u.letter in ("y", "ẏ", "v", "w", "h") or lang in ("bn", "as"):
            out.append(Choice("", "", [""], 3, "silent"))
        return out
    if u.kind in ("V", "S"):
        iso, ipa = VOWEL_TABLES[lang][u.letter]
        typed = TYPED_VOWELS[u.letter]
        # A vowel after a vowel is often typed with a glide: सुनिए suniye.
        if u.kind == "V" and k > 0 and units[k - 1].kind in ("S", "V", "I"):
            typed = typed + ["y" + t for t in typed] + ["w" + t for t in typed]
        out = [Choice(iso, ipa, typed)]
        if lang == "bn" and u.letter in ("e", "se"):
            out.append(Choice("ê", "æ", ["a", "ya", "ae"], 1, "ae"))
        if lang == "as" and u.letter in ("e", "se"):
            out.append(Choice("ê", "ɛ", ["e", "a", "ae"], 1, "ae"))
        if lang == "as" and u.letter in ("o", "so"):
            # ও is [ʊ], typed u; in words from English it is [o], typed o.
            out = [Choice(iso, ipa, ["u", "oo"]),
                   Choice("o", "o", ["o"], 0, "o")]
        return out
    if u.kind == "I" and u.letter == "o":
        return [Choice("o", "o", ["o", "u"])]
    if u.kind == "I":
        if lang in ("bn", "as"):
            return [Choice("ô", "ɔ", ["o", "a", "ô", "aw"]),
                    Choice("", "", [""], 0, "drop")]
        if lang in ("te", "kn"):
            return [Choice("a", "a", ["a", "u", "o", "e"]),
                    Choice("", "", [""], 4, "drop")]
        return [Choice("a", "ə", ["a", "u", "e", "o"]),
                Choice("", "", [""], 0, "drop")]
    if u.kind == "N":
        typed = ["n", "m", "ng", "nn", "mm", "nh", ""]
        if lang == "pa":
            # a stored reading writes the tippi as its stop's nasal
            typed += ["ṅ", "ñ", "ṇ", "ṁ"]
        return [Choice("ṁ", "", typed),
                Choice("", "", [""], 2, "silent")]
    if u.kind == "M":
        # Telugu's half nasal ఁ is no longer said.
        if lang == "te":
            return [Choice("", "", ["", "n", "m"])]
        return [Choice("m̐", "̃", ["n", "m", "ng", "nn", ""])]
    if u.kind == "H":
        out = [Choice("ḥ", "h", ["h", "ha"]), Choice("", "", [""], 1)]
        # দুঃখ dukkho: before a consonant it doubles it.
        if k + 1 < len(units) and units[k + 1].kind == "C":
            iso, ipa = consonant(units[k + 1].letter, lang)
            first = iso[0] if iso else ""
            out.append(Choice(first, ipa.rstrip("ʰʱ"), [first], 0))
        return out
    if u.kind == "VIR":
        return [Choice("", "", ["", "u", "a", "o"])]
    if u.kind == "SP":
        return [Choice(" ", " ", [" ", "-", "", "  "])]
    return [Choice(u.letter, "", [u.letter, ""])]


def _doubled(typed: str) -> str:
    """A typed consonant held long: kk, and ddh for a held dh."""
    if len(typed) > 1 and typed.endswith("h"):
        return typed[:-1] + typed
    return typed + typed[-1:]


def _next_consonant(units: list[Unit], k: int) -> Unit | None:
    j = k + 1
    while j < len(units) and units[j].kind == "VIR":
        j += 1
    if j < len(units) and units[j].kind == "C" and k + 1 < len(units) and \
            units[k + 1].kind != "I" and units[k + 1].kind != "S":
        return units[j]
    return None


_LONG_TYPED = {"ii": "ī", "uu": "ū", "e": "ē", "o": "ō", "se": "ē",
               "so": "ō", "aa": "ā"}


def _iso_typed(ch: Choice, u: Unit) -> set[str]:
    """Spellings in ISO 15919's own letters that also fit a choice."""
    out = {ch.iso} if ch.iso else set()
    if u.kind in ("V", "S") and u.letter in _LONG_TYPED:
        out.add(_LONG_TYPED[u.letter])
    return out


def align(units: list[Unit], hint: str, lang: str) -> list[Choice] | None:
    """The cheapest way to read [hint] as [units], one choice per unit, or
    None when it does not fit."""
    hint = _lower(hint)
    # Punctuation in the hint is not matched letter for letter: it is
    # dropped, and the script's own punctuation is written.
    # A combining mark (ISO 15919's m̐, r̥) is part of the letter before it.
    hint = "".join(c for c in hint if c.isalnum() or c in " -" or
                   unicodedata.category(c).startswith("M"))
    hint = " ".join(hint.split())
    n = len(units)
    INF = 10 ** 9
    # best[k][p]: cost of reading units[:k] as hint[:p].
    best = [[INF] * (len(hint) + 1) for _ in range(n + 1)]
    back: list[list[tuple[int, int] | None]] = [
        [None] * (len(hint) + 1) for _ in range(n + 1)]
    back_skip: list[list[int | None]] = [
        [None] * (len(hint) + 1) for _ in range(n + 1)]
    best[0][0] = 0
    opts = [choices(units, k, lang) for k in range(n)]
    for k in range(n):
        for p in range(len(hint) + 1):
            if best[k][p] >= INF:
                continue
            # A space or hyphen the letters do not have: ik-hattar.
            if p < len(hint) and hint[p] in " -" and \
                    best[k][p] + 1 < best[k][p + 1]:
                best[k][p + 1] = best[k][p] + 1
                back_skip[k][p + 1] = p
            for ci, ch in enumerate(opts[k]):
                # A stored reading is passed as the hint (transcribe_decks):
                # the choice's own ISO letters fit it, and so do the long
                # vowels ī ū ē ō where the reading writes them, so a hint
                # in the course's own letters is no longer dropped.
                for t in set(ch.typed) | _iso_typed(ch, units[k]):
                    if hint.startswith(t, p):
                        q = p + len(t)
                        # A consonant may be typed twice: అమ్మ amma is one
                        # m doubled, and a hint may double a single one.
                        c = best[k][p] + ch.cost + (1 if t == "" and
                                                    units[k].kind == "C" else 0)
                        if c < best[k + 1][q]:
                            best[k + 1][q] = c
                            back[k + 1][q] = (ci, p)
                        if units[k].kind == "C" and t and \
                                hint.startswith(t[-1], q):
                            q2 = q + 1
                            if best[k][p] + ch.cost + 1 < best[k + 1][q2]:
                                best[k + 1][q2] = best[k][p] + ch.cost + 1
                                back[k + 1][q2] = (ci, p)
    if best[n][len(hint)] >= INF:
        return None
    picked: list[Choice] = []
    p = len(hint)
    for k in range(n, 0, -1):
        while back[k][p] is None or (back_skip[k][p] is not None and
                                     _skip_better(best, back, k, p)):
            p = back_skip[k][p]
        ci, prev = back[k][p]
        ch = opts[k - 1][ci]
        picked.append(Choice(ch.iso, ch.ipa, [hint[prev:p]], ch.cost, ch.tag))
        p = prev
    picked.reverse()
    return picked


def _word_by_word(units: list[Unit], hint: str, lang: str
                  ) -> list[Choice] | None:
    """Each word of [units] read against its word of [hint], those that
    do not fit by the rules: so that one word typed oddly spoils only
    itself. None when the words do not pair up."""
    words: list[list[Unit]] = [[]]
    for u in units:
        if u.kind == "SP":
            words.append([])
        else:
            words[-1].append(u)
    hints = _lower(hint).split()
    if len(hints) != len(words):
        return None
    picked: list[Choice] = []
    for i, (word, h) in enumerate(zip(words, hints)):
        if i:
            picked.append(Choice(" ", " ", [" "]))
        got = align(word, h, lang) or default_choices(word, lang)
        picked.extend(got)
    return picked


def _skip_better(best, back, k, p) -> bool:
    return False


def default_choices(units: list[Unit], lang: str) -> list[Choice]:
    """Without a hint that fits: the first way of each unit, with the
    inherent vowel dropped where the language's rules drop it."""
    picked = [choices(units, k, lang)[0] for k in range(len(units))]
    marathi_medial = _marathi_medial_drops(units) if lang == "mr" else set()
    for k, u in enumerate(units):
        if u.kind != "I":
            continue
        drop = False
        if lang in ("hi", "mr", "gu", "bn", "as"):
            end = k + 1 >= len(units) or units[k + 1].kind in ("SP", "P")
            # Bengali says a word's last vowel after a ব-ফলা: বিশ্ব biśśo.
            # After a য-ফলা too: সত্য śotto. And after র্ব, which is r and b,
            # not a ফলা: পূর্ব purbo.
            # Assamese keeps the vowel of a conjunct shown on a card of its
            # own, ক্ত ktô (all 23 such cards of the course), and drops it
            # after a ব-ফলা or র্ব, which Bengali says: ভ্ৰাতৃত্ব bhrātritt,
            # গৰ্ব gôrb (every such word of the course). After a য-ফলা the
            # course is mixed (নৃত্য nritj, but ৰাজ্য rāzjô), so Assamese
            # keeps Bengali's rule there.
            if end and lang == "as" and _bare_conjunct_word(units, k):
                continue
            if end and lang in ("bn", "as") and k > 0 and \
                    units[k - 1].kind == "C" and \
                    (units[k - 1].yaphala or
                     (lang == "bn" and (units[k - 1].vaphala or
                                        _rba_cluster(units, k - 1)))):
                continue
            # A word's last inherent vowel is not said, unless the word is a
            # single letter.
            first = k == 1 or (k >= 2 and units[k - 2].kind == "SP")
            if end and not first:
                drop = not _said_after_cluster(units, k, lang)
            elif lang == "mr":
                drop = k in marathi_medial
            elif lang in ("hi", "gu", "bn") and _schwa_drops(units, k):
                drop = True
        if drop:
            picked[k] = Choice("", "", [""], 0, "drop")
    return picked


# Letters after which a word's last vowel is said when a cluster ends in
# them (Hindi, Marathi, Gujarati; no-hint fix 1, #315): मित्र mitra.
_CLUSTER_END_SAID = {"r", "y", "v", "n", "ṇ", "m", "l"}


def _said_after_cluster(units: list[Unit], k: int, lang: str) -> bool:
    """Whether the inherent vowel ending a word is said, because the word
    ends in a cluster whose last consonant is r, y, v, n, ṇ, m or l."""
    if lang not in ("hi", "mr", "gu") or k < 2:
        return False
    last, before = units[k - 1], units[k - 2]
    return (last.kind == "C" and last.letter in _CLUSTER_END_SAID
            and not last.fixed and before.kind == "C")


# Consonants a Bengali or Assamese sibilant stays s before (no-hint fix 3):
# the stops and the dentals n and l.
_SIBILANT_STAYS_S = {"k", "kh", "g", "gh", "ṭ", "ṭh", "ḍ", "ḍh", "t", "th",
                     "d", "dh", "p", "ph", "b", "bh", "n", "l"}


def _sibilant_by_rule(units: list[Unit], k: int, lang: str
                      ) -> tuple[str, str]:
    """A Bengali or Assamese sibilant with no hint: the language's table
    (ś in Bengali, x in Assamese), but s before a dental or a stop."""
    nxt = units[k + 1] if k + 1 < len(units) else None
    if nxt is not None and nxt.kind == "C" and \
            nxt.letter in _SIBILANT_STAYS_S:
        return "s", "s"
    return consonant(units[k].letter, lang)


def _schwa_drops(units: list[Unit], k: int) -> bool:
    """Hindi's rule, roughly: a schwa between a vowel and a consonant that
    is followed by a vowel is not said (VC_CV)."""
    if k < 2 or k + 2 >= len(units):
        return False
    before = units[k - 2]
    after_c, after_v = units[k + 1], units[k + 2]
    # The vowel after must be said: an inherent one ending the word is not.
    said_after = after_v.kind == "S" or (
        after_v.kind == "I" and k + 3 < len(units)
        and units[k + 3].kind not in ("SP", "P"))
    return (before.kind in ("V", "S", "I") and after_c.kind == "C"
            and said_after)


_OBSTRUENT = {"k", "kh", "g", "gh", "c", "ch", "j", "jh", "ṭ", "ṭh", "ḍ",
              "ḍh", "t", "th", "d", "dh", "p", "ph", "b", "bh", "s", "ś", "ṣ"}


def _marathi_medial_drops(units: list[Unit]) -> set[int]:
    """The inherent vowels Marathi does not say inside a word (#1476, owner
    2026-11-21: "2. Fix"). Hindi's VC_CV rule (`_schwa_drops`) stays, because
    the course's hand-typed readings follow it, side-by-side drops included
    (निवडणे nivḍṇe, नवरदेव navrdev, साखरपुडा sākhrpuḍā, सहनशीलता sahnśiltā).
    It over-deleted in two cases the course has no word for, so only these are
    cut back, to every other schwa counted from the right:
    a chain of three or more side-by-side drops (स्वजनजनधनाचा
    svajnjndhnācā, सकलमति saklmti), and a pair that would leave an
    obstruent, v or y, and an obstruent in a row (गजवदन gajvdan: no card of
    the course has such a run). A chain that ends before ṇ (the -णे and -णूक
    endings) is kept whole, as the course types it. A word's last vowel is
    not said and is never a drop here: `_schwa_drops` counts it as not said,
    so it is not a neighbour either."""
    drops = {k for k, u in enumerate(units)
             if u.kind == "I" and _schwa_drops(units, k)}
    for k in sorted(drops):
        if k not in drops or k - 2 in drops:
            continue
        chain = [k]
        while chain[-1] + 2 in drops:
            chain.append(chain[-1] + 2)
        if len(chain) < 2 or units[chain[-1] + 1].letter == "ṇ":
            continue
        a, b = units[chain[0] - 1], units[chain[0] + 1]
        c = units[chain[1] + 1]
        glide_run = (len(chain) == 2 and a.letter in _OBSTRUENT
                     and b.letter in ("v", "y") and c.letter in _OBSTRUENT)
        if len(chain) >= 3 or glide_run:
            for j in range(len(chain) - 2, -1, -2):
                drops.discard(chain[j])
    return drops


# --- Writing -----------------------------------------------------------------

@dataclass
class Transcription:
    reading: str
    ipa: str
    fitted: bool          # whether the hint fitted the letters
    notes: list[str] = field(default_factory=list)


HOMORGANIC = {"k": "ṅ", "kh": "ṅ", "g": "ṅ", "gh": "ṅ", "ṅ": "ṅ",
              "c": "ñ", "ch": "ñ", "j": "ñ", "jh": "ñ", "ñ": "ñ",
              "ṭ": "ṇ", "ṭh": "ṇ", "ḍ": "ṇ", "ḍh": "ṇ", "ṇ": "ṇ",
              "t": "n", "th": "n", "d": "n", "dh": "n", "n": "n",
              "p": "m", "ph": "m", "b": "m", "bh": "m", "m": "m"}
TE_ANUSVARA_BEFORE = {"s", "v", "l"}
HOMORGANIC_IPA = {"ṅ": "ŋ", "ñ": "ɲ", "ṇ": "ɳ", "n": "n", "m": "m"}
FRONT = {"i", "ii", "e", "se", "ai", "ce"}


# Words said in a way neither their letters nor a typed hint can show:
# (language, word) to the reading and IPA.
WORDS = {
    ("bn", "পঁয়ত্রিশ"): ("pôm̐ytriś", "pɔ̃jt̪riʃ"),
    ("bn", "সাঁইত্রিশ"): ("śām̐itriś", "ʃãit̪riʃ"),
    ("bn", "পঁয়তাল্লিশ"): ("pôm̐ytālliś", "pɔ̃jt̪alliʃ"),
    ("bn", "পঁয়ষট্টি"): ("pôm̐yśôṭṭi", "pɔ̃jʃɔʈʈi"),
    ("bn", "ওয়ালাইকুম"): ("wālāikum", "walaikum"),
    ("bn", "জ্ঞ"): ("ggô", "ɡɡɔ"),
    # ঞ on its own, as a letter card names it, so that it differs from ন.
    ("bn", "ঞ"): ("ñô", "ɲɔ"),
    ("as", "ঞ"): ("ñô", "ɲɔ"),
    # Assamese digits, read as the course reads them on its number cards.
    ("as", "০"): ("xūnyô", "xunjɔ"),
    ("as", "১"): ("ek", "ek"),
    ("as", "২"): ("dui", "dui"),
    ("as", "৩"): ("tini", "tini"),
    ("as", "৪"): ("sāri", "saɹi"),
    ("as", "৫"): ("pām̐s", "pãs"),
    ("as", "৬"): ("sôy", "sɔj"),
    ("as", "৭"): ("xāt", "xat"),
    ("as", "৮"): ("āth", "atʰ"),
    ("as", "৯"): ("nô", "nɔ"),
    ("gu", "કંઈ"): ("kaim̐", "kə̃i"),
}


def transcribe(text: str, lang: str, hint: str | None = None
               ) -> Transcription:
    """[text]'s reading in ISO 15919 letters as said, and its broad IPA."""
    if lang in PERSO_ARABIC and (lang in PERSO_ARABIC_ONLY or
                                 _perso_arabic(text)):
        return urdu(text, hint)
    if lang == "es":
        return Transcription(text, spanish_ipa(text), True)
    if lang == "fr":
        return Transcription(text, french_ipa(text), True)
    if lang == "sw":
        return Transcription(text, swahili_ipa(text), True)
    if lang == "id":
        return _indonesian(text, hint)
    if lang == "af":
        return _afrikaans(text, hint)
    if lang == "ps":
        return _pashto(text, hint)
    if lang == "it":
        return _italian(text, hint)
    if lang == "de":
        return _german(text, hint)
    if lang == "nl":
        return _dutch(text, hint)
    if lang == "ru":
        return _russian(text, hint)
    if lang == "uk":
        return _ukrainian(text, hint)
    if lang == "el":
        return _greek(text, hint)
    if lang == "pl":
        return _polish(text, hint)
    if lang == "fa":
        return _persian(text, hint)
    if lang == "ar":
        return _arabic(text, hint)
    if lang == "ja":
        return japanese(text)
    if lang == "ko":
        return korean(text)
    if lang == "zh":
        return mandarin(text, hint)
    if lang == "tok":
        return toki_pona(text)
    if lang == "ml":
        return malayalam(text, hint)
    if lang == "ta":
        return tamil(text)
    if lang == "sat":
        return santali(text)
    if lang == "pa":
        return punjabi(text, hint)
    if lang in ("sa", "vsn"):
        return sanskrit(text, lang)
    if lang == "ne":
        return nepali(text, hint)
    if lang == "mai":
        return maithili(text, hint)
    if lang == "kok":
        return konkani(text, hint)
    if lang == "sd":
        return sindhi(text, hint)
    if lang == "ks":
        return kashmiri(text, hint)
    if lang == "or":
        return odia(text, hint)
    if (lang, text) in WORDS:
        reading, ipa = WORDS[(lang, text)]
        return Transcription(reading, ipa, True)
    words = text.split(" ")
    if len(words) > 1 and any((lang, _bare(w)) in WORDS for w in words):
        hints = hint.split(" ") if hint else []
        if len(hints) != len(words):
            hints = [None] * len(words)
        parts = []
        for w, h in zip(words, hints):
            bare = _bare(w)
            if (lang, bare) in WORDS:
                r, i = WORDS[(lang, bare)]
                parts.append(Transcription(w.replace(bare, r), i, True))
            else:
                parts.append(transcribe(w, lang, h))
        return Transcription(" ".join(p.reading for p in parts),
                             " ".join(p.ipa for p in parts if p.ipa),
                             all(p.fitted for p in parts))
    return _transcribe(text, lang, hint)


def _perso_arabic(text: str) -> bool:
    """Whether [text] is Perso-Arabic: it has an Arabic-block letter and no
    Devanagari letter (an Arabic comma or digit does not make it Urdu)."""
    arabic = any(c.isalpha() and (0x0600 <= ord(c) <= 0x06FF or
                                  0x0750 <= ord(c) <= 0x077F) for c in text)
    deva = any(c.isalpha() and 0x0900 <= ord(c) <= 0x097F for c in text)
    return arabic and not deva


def _bare(word: str) -> str:
    return "".join(c for c in word if c.isalpha() or
                   unicodedata.category(c).startswith("M"))


def _transcribe(text: str, lang: str, hint: str | None) -> Transcription:
    units = parse(text, lang)
    picked = align(units, hint, lang) if hint else None
    fitted = picked is not None
    if picked is None and hint:
        picked = _word_by_word(units, hint, lang)
    by_rule = picked is None
    if picked is None:
        picked = default_choices(units, lang)
    iso: list[str] = []
    ipa: list[str] = []
    for k, (u, ch) in enumerate(zip(units, picked)):
        i_iso, i_ipa = ch.iso, ch.ipa
        typed = ch.typed[0] if ch.typed else ""
        if u.kind == "C":
            if ch.tag == "silent":
                i_iso, i_ipa = "", ""
            # Bengali and Assamese say a sibilant as s where it is typed s.
            # With no hint nothing is typed: the language's table decides.
            if lang in ("bn", "as") and u.letter in ("ś", "ṣ", "s") and \
                    by_rule and not u.fixed and ch.tag != "silent":
                i_iso, i_ipa = _sibilant_by_rule(units, k, lang)
            elif lang in ("bn", "as") and u.letter in ("ś", "ṣ", "s") and \
                    typed.startswith("s") and not typed.startswith("sh"):
                i_iso, i_ipa = "s", "s"
            # ফ, ಫ in a word from English is f, typed f: ಫ್ಲಾಟ್ flat.
            if u.letter == "ph" and typed.startswith("f"):
                i_iso, i_ipa = "f", "f"
            # য় after a vowel is said as the vowel it is typed as.
            if u.letter == "ẏ" and typed in ("i", "e"):
                i_iso, i_ipa = typed, typed
            # A ম-ফলা not said holds the consonant before it: আত্মীয়
            # āttiyo.
            if lang in ("bn", "as") and k + 1 < len(units) and \
                    units[k + 1].kind == "C" and units[k + 1].letter == "m" \
                    and picked[k + 1].tag == "silent" and i_iso:
                i_iso, i_ipa = _held(i_iso, i_ipa)
            # ठ्ठ, a held ṭh, is said ṭṭh.
            nxt = _next_consonant(units, k)
            if nxt is not None and nxt.letter == u.letter and \
                    u.letter.endswith("h") and len(i_iso) > 1:
                i_iso, i_ipa = i_iso[:-1], i_ipa.rstrip("ʰʱ")
            # Marathi says च and ज as ts and dz before a back vowel.
            if lang == "mr" and u.letter in ("c", "j", "jh") and not u.fixed:
                v = _vowel_of(units, k)
                if v is not None and v not in FRONT and v != "y":
                    i_ipa = {"c": "ts", "j": "dz", "jh": "dzʱ"}[u.letter]
            if u.yaphala and lang == "as":
                # Assamese says a য-ফলা as a y glide: ব্যস্ত byôsto.
                i_iso, i_ipa = i_iso + "y", i_ipa + "j"
            elif (u.yaphala or u.vaphala) and i_iso and \
                    (not _cluster_initial(units, k) or
                     (u.vaphala and _bare_conjunct(units, k))) and \
                    not _already_held(units, k):
                i_iso, i_ipa = _held(i_iso, i_ipa)
        elif u.kind == "N":
            if lang == "mr" and _word_final_nasal(units, k):
                # Marathi writes a word-final anusvara ṁ, as Telugu does
                # (#1476, owner 2026-11-21: "1. Standardize"); the IPA is
                # the nasal vowel, as before.
                i_iso, i_ipa = "ṁ", "̃"
            elif ch.tag == "silent" or typed == "":
                i_iso, i_ipa = _nasal_vowel(lang)
            elif lang in ("bn", "as"):
                # Bengali and Assamese say ং as ng whatever follows.
                i_iso, i_ipa = "ṅ", "ŋ"
            else:
                nxt = _next_letter(units, k)
                if lang == "te":
                    # Telugu (Plan-Ipa-Revamp-And-Language-Phonology,
                    # "Telugu medial anusvara"): before a stop or a nasal
                    # the anusvara is written as that letter's nasal, as the
                    # course's cards do: uṇḍi, saṅgītaṁ, mañci. Word-final
                    # and before s, v or l it is ṁ, ISO 15919's letter for
                    # it: annaṁ, māṁsaṁ, annaṁlō. Before any other letter
                    # (ś, ṣ, h, y, r, ḷ, ṟ) it is m: samyōgaṁ (a deliberate
                    # departure from ISO 15919, kept to match the cards). A
                    # hint that types an m or n does not change this.
                    # Before a vowel it is the consonant m, as in a letter
                    # name: ఎస్‌ఎంఎస్ esemes.
                    if k + 1 < len(units) and units[k + 1].kind == "V":
                        i_iso, i_ipa = "m", "m"
                    elif nxt in HOMORGANIC:
                        n = HOMORGANIC[nxt]
                        i_iso, i_ipa = n, HOMORGANIC_IPA[n]
                    elif nxt is None or nxt in TE_ANUSVARA_BEFORE:
                        i_iso, i_ipa = "ṁ", "m"
                    else:
                        i_iso, i_ipa = "m", "m"
                elif typed.startswith("m") and (nxt is None or
                                              nxt not in HOMORGANIC or
                                              HOMORGANIC[nxt] == "m"):
                    i_iso, i_ipa = "m", "m"
                elif nxt in HOMORGANIC:
                    n = HOMORGANIC[nxt]
                    if lang in ("bn", "as") and n in ("ñ", "ṇ"):
                        n = "n"
                    i_iso, i_ipa = n, HOMORGANIC_IPA[n]
                elif lang in ("bn", "as"):
                    i_iso, i_ipa = "ṅ", "ŋ"
                elif nxt is not None and lang in ("hi", "mr", "gu"):
                    # Before y, r, l, v, a sibilant or h it nasalises the
                    # vowel, and is written as the anusvara: saṁsār.
                    i_iso, i_ipa = "ṁ", "̃"
                elif nxt is None and lang in ("hi", "mr", "gu"):
                    i_iso, i_ipa = _nasal_vowel(lang)
                else:
                    i_iso, i_ipa = "m", "m"
        elif u.kind == "I" and i_iso and lang in ("bn", "as") and \
                u.letter != "o":
            i_iso, i_ipa = _bengali_inherent(units, k, lang, typed)
        elif u.kind in ("V", "S") and lang == "bn" and k > 0 and \
                units[k - 1].kind == "C" and units[k - 1].yaphala and \
                _cluster_initial(units, k - 1) and u.letter == "aa":
            i_iso, i_ipa = "ê", "æ"
        if u.kind == "I" and lang == "bn" and i_iso and k > 0 and \
                units[k - 1].kind == "C" and units[k - 1].yaphala and \
                _cluster_initial(units, k - 1):
            i_iso, i_ipa = "ê", "æ"
        if (u.kind == "M" and i_iso) or (u.kind == "N" and i_ipa == "̃"):
            _nasalise(ipa)
            iso.append(i_iso)
            continue
        if u.kind == "P":
            iso.append(u.letter if u.letter not in "'\"" else "'")
            continue
        iso.append(i_iso)
        ipa.append(i_ipa)
    reading = _tidy("".join(iso))
    out_ipa = unicodedata.normalize("NFC", " ".join("".join(ipa).split()))
    return Transcription(reading, out_ipa, fitted)


def _held(iso: str, ipa: str) -> tuple[str, str]:
    """A consonant held long, as a য-ফলা makes it: dd, and ddh for dh."""
    if len(iso) > 1 and iso.endswith("h"):
        return iso[:-1] + iso, ipa.rstrip("ʰʱ") + ipa
    return iso + iso, ipa + ipa


def _word_final_nasal(units: list[Unit], k: int) -> bool:
    """Whether the anusvara at [k] ends its word: a space, punctuation or
    the end of the text comes next (the same place Telugu's rule calls
    word-final, so a clitic written apart or a mark after it still counts)."""
    return k + 1 >= len(units) or units[k + 1].kind in ("SP", "P")


def _nasal_vowel(lang: str) -> tuple[str, str]:
    return "m̐", "̃"


def _nasalise(ipa: list[str]) -> None:
    """Put a nasal tilde on the vowel just written."""
    for j in range(len(ipa) - 1, -1, -1):
        s = ipa[j]
        if not s or s == " ":
            continue
        if s.endswith("ː"):
            ipa[j] = s[:-1] + "̃ː"
        elif s[-1] in "aeiouəɛɔæɪʊ":
            ipa[j] = s + "̃"
        return


def _vowel_of(units: list[Unit], k: int) -> str | None:
    if k + 1 >= len(units):
        return None
    nxt = units[k + 1]
    if nxt.kind in ("S", "V"):
        return nxt.letter
    if nxt.kind == "I":
        return "a"
    if nxt.kind == "C":
        return nxt.letter
    return None


def _next_letter(units: list[Unit], k: int) -> str | None:
    for j in range(k + 1, len(units)):
        if units[j].kind == "C":
            return units[j].letter
        if units[j].kind in ("SP", "P", "V"):
            return None
    return None


def _cluster_initial(units: list[Unit], k: int) -> bool:
    """Whether unit [k] is in its word's first cluster: only consonants
    come before it in the word, as ফ and ল do in ফ্ল্যাট."""
    j = k - 1
    while j >= 0 and units[j].kind == "C":
        j -= 1
    return j < 0 or units[j].kind in ("SP", "P")


def _rba_cluster(units: list[Unit], k: int) -> bool:
    """Whether unit [k] is a ব written after a র with a virama (র্ব): the
    two consonants are said r and b, not as a ব-ফলা."""
    return k > 0 and units[k].kind == "C" and units[k].letter == "b" and \
        units[k - 1].kind == "C" and units[k - 1].letter == "r"


def _already_held(units: list[Unit], k: int) -> bool:
    """Whether the consonant before unit [k] is the same letter, written
    as a conjunct with it: the doubling is already said, so a ফলা on the
    second does not hold it a third time (উজ্জ্বল ujjôl)."""
    return k > 0 and units[k - 1].kind == "C" and \
        units[k - 1].letter == units[k].letter


def _bare_conjunct(units: list[Unit], k: int) -> bool:
    """Whether unit [k] with its ফলা is the whole word, as a conjunct is
    shown on a card of its own: জ্ব is said jjô. Inside a word a ফলা at the
    start says nothing (স্বামী śāmi)."""
    return (k == 0 or units[k - 1].kind in ("SP", "P")) and \
        k + 1 < len(units) and units[k + 1].kind == "I" and \
        (k + 2 >= len(units) or units[k + 2].kind in ("SP", "P"))


def _bare_conjunct_word(units: list[Unit], k: int) -> bool:
    """Whether the inherent vowel at [k] ends a word made only of two or
    more consonants joined by viramas: a conjunct on a card of its own."""
    j = k - 1
    while j >= 0 and units[j].kind == "C":
        j -= 1
    return k - 1 - j >= 2 and (j < 0 or units[j].kind in ("SP", "P"))


def _word_initial(units: list[Unit], k: int) -> bool:
    return k == 0 or units[k - 1].kind in ("SP", "P")


def _bengali_inherent(units: list[Unit], k: int, lang: str, typed: str
                      ) -> tuple[str, str]:
    """Bengali's and Assamese's inherent vowel, when said: [ɔ] in a word's
    first syllable unless an i or u follows in the next, and [o] after
    the first syllable and before an i or u (ADR-0025; the common rules,
    which have exceptions)."""
    # Is this the first syllable of its word?
    j = k - 1
    first = True
    while j >= 0 and units[j].kind not in ("SP", "P"):
        if units[j].kind in ("V", "S", "I"):
            first = False
            break
        j -= 1
    nxt = None
    for j in range(k + 1, len(units)):
        if units[j].kind in ("SP", "P"):
            break
        if units[j].kind in ("V", "S", "I"):
            nxt = units[j]
            break
    harmony = nxt is not None and nxt.letter in ("i", "ii", "u", "uu", "r")
    if lang == "as":
        return ("o", "o") if harmony else ("ô", "ɔ")
    # The vowel before ক্ষ or a য-ফলা is [o] too.
    follows_cluster = k + 1 < len(units) and units[k + 1].kind == "C" and \
        units[k + 1].yaphala
    if first and not harmony and not follows_cluster:
        return "ô", "ɔ"
    return "o", "o"


def _tidy(reading: str) -> str:
    reading = " ".join(reading.split())
    for mark in ".,?!;:":
        reading = reading.replace(" " + mark, mark)
    return unicodedata.normalize("NFC", reading)


# --- Spanish -----------------------------------------------------------------

_ES_ACCENT = {"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u"}
_ES_VOWELS = set("aeiouáéíóúü")
_ES_ONSETS = {"pl", "pr", "bl", "br", "fl", "fr", "kl", "kr", "gl", "gr",
              "tr", "dr", "tl"}
_ES_CLITICS = {"el", "la", "los", "las", "lo", "le", "les", "de", "del",
               "que", "y", "e", "en", "a", "al", "un", "una", "con", "por",
               "mi", "tu", "su", "me", "te", "se", "nos", "o", "u", "sin"}


def spanish_ipa(text: str) -> str:
    """Castilian Spanish, as the decks' es-ES voice says it, broad: b d ɡ
    for β ð ɣ, θ for c and z, ʝ for ll and y, and the stress marked on
    words of two syllables or more (ADR-0025)."""
    words = []
    for raw in text.lower().split():
        word = "".join(c for c in raw if c.isalpha())
        if word:
            words.append(_es_word(word))
    return " ".join(w for w in words if w)


def _es_word(word: str) -> str:
    # Letters to phonemes, with each vowel's written accent kept aside.
    out: list[tuple[str, bool]] = []    # (phoneme, stressed by accent)
    i = 0
    w = word
    while i < len(w):
        c = w[i]
        nxt = w[i + 1] if i + 1 < len(w) else ""
        if c in "aeiouáéíóú":
            out.append((_ES_ACCENT.get(c, c), c in _ES_ACCENT))
        elif c == "ü":
            out.append(("w", False))
        elif c == "b" or c == "v":
            out.append(("b", False))
        elif c == "c":
            if nxt == "h":
                out.append(("tʃ", False))
                i += 1
            elif nxt in ("e", "i", "é", "í"):
                out.append(("θ", False))
            elif nxt == "q":
                # `cq` (Bécquer, Jacquelin) is one /k/, said by the q:
                # the c adds no sound of its own.
                pass
            else:
                out.append(("k", False))
        elif c == "g":
            if nxt in ("e", "i", "é", "í"):
                out.append(("x", False))
            elif nxt == "u" and i + 2 < len(w) and w[i + 2] in "eiéí":
                out.append(("ɡ", False))
                i += 1
            else:
                out.append(("ɡ", False))
        elif c == "q":
            out.append(("k", False))
            if nxt == "u":
                i += 1
        elif c == "h":
            pass
        elif c == "j":
            out.append(("x", False))
        elif c == "l" and nxt == "l":
            out.append(("ʝ", False))
            i += 1
        elif c == "ñ":
            out.append(("ɲ", False))
        elif c == "r":
            if nxt == "r":
                out.append(("r", False))
                i += 1
            elif i == 0 or w[i - 1] in "nls":
                out.append(("r", False))
            else:
                out.append(("ɾ", False))
        elif c == "y":
            if i == len(w) - 1 or nxt not in _ES_VOWELS:
                out.append(("i", False))
            else:
                out.append(("ʝ", False))
        elif c == "z":
            out.append(("θ", False))
        elif c == "x":
            out.extend([("k", False), ("s", False)])
        else:
            out.append((c, False))
        i += 1
    # Unstressed i and u beside another vowel are glides.
    phon = [p for p, _ in out]
    acc = [a for _, a in out]
    vowels = set("aeiou")
    for k, p in enumerate(phon):
        if p in ("i", "u") and not acc[k]:
            before = k > 0 and phon[k - 1] in vowels
            after = k + 1 < len(phon) and phon[k + 1] in vowels
            if after or (before and not (k + 1 < len(phon)
                                         and phon[k + 1] in vowels)):
                if after or before:
                    # i between vowels, or i/u before or after one
                    if after and before and phon[k - 1] in "iu":
                        continue
                    phon[k] = "j" if p == "i" else "w"
    # Syllables: each vowel a nucleus; consonants between go to the next
    # syllable, but for a cluster that cannot begin one.
    nuclei = [k for k, p in enumerate(phon) if p in vowels]
    if not nuclei:
        return "".join(phon)
    starts = [0]
    for a, b in zip(nuclei, nuclei[1:]):
        between = list(range(a + 1, b))
        cons = [k for k in between if phon[k] not in ("j", "w")]
        glides_after = [k for k in between if phon[k] in ("j", "w")]
        if not between:
            starts.append(b)
            continue
        # glides belong with the following vowel when before it
        core = [k for k in between]
        # consonants (not glides) in the gap
        c_only = [k for k in core if phon[k] not in ("j", "w")]
        if len(c_only) <= 1:
            start = c_only[0] if c_only else (glides_after[0] if
                                               glides_after and
                                               glides_after[0] > a + 0
                                               else b)
            # a glide right after the first vowel stays with it
            if not c_only:
                g = [k for k in core if k > a]
                start = b if all(k == a + 1 for k in g) and len(g) == 1 \
                    and phon[a + 1] in ("j", "w") and False else \
                    (g[-1] if g and phon[g[-1]] in ("j", "w") and
                     g[-1] == b - 1 and len(g) > 1 else b)
            starts.append(start)
            continue
        last_two = "".join(_es_letter(phon[k]) for k in c_only[-2:])
        if last_two in _ES_ONSETS:
            starts.append(c_only[-2])
        else:
            starts.append(c_only[-1])
    syllables = []
    bounds = starts + [len(phon)]
    for a, b in zip(bounds, bounds[1:]):
        syllables.append(phon[a:b])
    # Stress: the accented syllable, else the second to last if the word
    # ends in a vowel, n or s, else the last.
    stressed = None
    for si, syl in enumerate(syllables):
        idx = bounds[si]
        if any(acc[idx + j] for j in range(len(syl))):
            stressed = si
    if stressed is None:
        end = word[-1]
        if len(syllables) == 1:
            stressed = 0
        elif end in "aeiouns":
            stressed = len(syllables) - 2
        else:
            stressed = len(syllables) - 1
    text = ""
    for si, syl in enumerate(syllables):
        if si == stressed and len(syllables) > 1:
            text += "ˈ"
        text += "".join(syl)
    return text


def _es_letter(p: str) -> str:
    return {"ɡ": "g", "ɾ": "r", "θ": "z"}.get(p, p)


# --- French ------------------------------------------------------------------

# Standard Parisian French, broad, in the notation of the French decks: no
# stress mark and no length mark, `ʁ` for r, the nasal vowels ɛ̃ ɑ̃ ɔ̃ œ̃, the
# semivowels j w ɥ, the schwa written inside a word (`pəti`), a silent final
# letter and a final mute e not written. Letter-to-sound rules for common
# spelling plus a short list of whole words that rules cannot reach.
#
# What is NOT guessed (a contributor or a source decides):
#   * liaison, except the obligatory kind listed in _FR_LIAISON_Z and
#     _FR_LIAISON_N below (determiners and pronouns before a vowel);
#   * the dropped e inside a word. The decks drop the medial schwa after a
#     vowel and a single consonant (`samdi`, `tɛlmɑ̃`, `mɛ̃tnɑ̃`, `aple`) and
#     keep it in the first syllable (`pətit`, `səmɛn`, `dəmɛ̃`). This tool
#     does NOT drop it (`samədi`): a known limit, left to a follow-up;
#   * the plural/verb ending -ent: a word ending in -ent (not -ment) with a
#     vowel before it is read as a verb ending and left silent (`parlent`
#     `paʁl`); nouns and adjectives in _FR_ENT_WORDS are read as -ent said
#     ɑ̃; `-ment` is always said ɑ̃ (`aiment` is a listed exception);
#   * the open and closed o in unusual words, and foreign words.

_FR_LETTERS = set("abcdefghijklmnopqrstuvwxyzàâäçéèêëîïôöùûüÿœæ")
_FR_VOWELS = set("aeiouyàâäéèêëîïôöùûüÿœæ")
_FR_OBSTRUENT = set("bcdfgkpv")

# Words that begin with an aspirated h (no elision, no liaison).
_FR_H_ASPIRE = {
    "haricot", "haricots", "hasard", "héros", "honte", "hibou", "haut",
    "haute", "hauts", "hautes", "hauteur", "hockey", "hollandais", "hongrois",
    "hanche", "hangar", "hamster", "hache", "handicap", "hérisson", "houx",
    "housse", "hurler", "huit", "huitième", "onze", "onzième", "oui",
    "harceler", "hâte", "hanter",
}

# An elided clitic, said joined to the next word (l'arrivée laʁive).
_FR_ELISION = {
    "l": "l", "d": "d", "j": "ʒ", "m": "m", "t": "t", "s": "s", "n": "n",
    "c": "s", "ç": "s", "qu": "k", "jusqu": "ʒysk", "lorsqu": "lɔʁsk",
    "puisqu": "pɥisk", "quoiqu": "kwak", "presqu": "pʁɛsk", "quelqu": "kɛlk",
}

# Whole words the rules do not reach: irregular, or short and frequent.
_FR_WORDS = {
    "femme": "fam", "monsieur": "məsjø", "fils": "fis", "et": "e",
    "est": "ɛ", "es": "ɛ", "tous": "tu", "plus": "ply", "ville": "vil",
    "mille": "mil", "tranquille": "tʁɑ̃kil", "village": "vilaʒ",
    "villa": "vila", "million": "miljɔ̃", "milliard": "miljaʁ",
    "les": "le", "des": "de", "mes": "me", "tes": "te", "ses": "se",
    "ces": "se", "ai": "e", "as": "a", "a": "a", "à": "a", "eu": "y",
    "où": "u", "oignon": "ɔɲɔ̃", "aujourd'hui": "oʒuʁdɥi", "huit": "ɥit",
    "sept": "sɛt", "dix": "dis", "six": "sis", "cent": "sɑ̃",
    "souvent": "suvɑ̃", "ennemi": "ɛnmi", "ennui": "ɑ̃nɥi", "donc": "dɔ̃k",
    "porc": "pɔʁ", "tabac": "taba", "estomac": "ɛstɔma", "corps": "kɔʁ",
    "doigt": "dwa", "sud": "syd", "ouest": "wɛst", "pays": "pei",
    "gentil": "ʒɑ̃ti", "outil": "uti", "faisons": "fəzɔ̃",
    "faisais": "fəzɛ", "faisait": "fəzɛ", "faisant": "fəzɑ̃", "vrai": "vʁɛ",
    "aiment": "ɛm", "soixante": "swasɑ̃t", "wagon": "vaɡɔ̃", "clef": "kle",
    "est-ce": "ɛs", "peut-être": "pøtɛtʁ", "dix-huit": "dizɥit",
    "dix-sept": "disɛt", "dix-neuf": "diznœf", "c'est-à-dire": "sɛtadiʁ",
    "deuxième": "døzjɛm", "sixième": "sizjɛm", "dixième": "dizjɛm",
    "tout": "tu", "toute": "tut", "cet": "sɛt", "dessert": "desɛʁ",
    "dessous": "dəsu", "dessus": "dəsy", "dessin": "desɛ̃",
    "dossier": "dosje", "football": "futbol", "longtemps": "lɔ̃tɑ̃",
    "restaurant": "ʁɛstɔʁɑ̃", "août": "u", "déjeuner": "deʒøne",
    "examen": "ɛɡzamɛ̃", "eue": "y", "eues": "y", "eus": "y", "eut": "y",
}
# Singulars whose plural (+ s) is said the same way.
# Verbs in -ment (3rd person plural) whose ending is silent.
_FR_MENT_VERBS = {"dorment", "ferment", "forment", "nomment", "estiment",
                  "animent", "arment"}
_FR_PLURAL_OK = {"femme", "ville", "villa", "village", "oignon", "doigt",
                 "gentil", "outil", "dossier"}

# Nouns and adjectives in -ent said ɑ̃ (a verb's -ent is silent).
_FR_ENT_WORDS = {
    "argent", "parent", "content", "présent", "différent", "évident",
    "patient", "client", "accident", "président", "ingrédient", "orient",
    "agent", "talent", "excellent", "intelligent", "récent", "absent",
    "urgent", "innocent", "violent", "prudent", "fréquent", "apparent",
    "accent", "incident", "résident", "serpent", "vent", "dent", "lent",
    "sent", "souvent", "moment",
}
# 3rd person singular verbs in -ient: the e is said, ɛ̃.
_FR_IENT_VERBS = {
    "vient": "vjɛ̃", "tient": "tjɛ̃", "devient": "dəvjɛ̃",
    "revient": "ʁəvjɛ̃", "convient": "kɔ̃vjɛ̃", "retient": "ʁətjɛ̃",
    "obtient": "ɔptjɛ̃", "contient": "kɔ̃tjɛ̃", "appartient": "apaʁtjɛ̃",
}
# Polysyllables in -er said ɛʁ, not e.
_FR_ER_WORDS = {"hiver": "ivɛʁ", "enfer": "ɑ̃fɛʁ", "amer": "amɛʁ",
                "hier": "jɛʁ", "fier": "fjɛʁ", "super": "sypɛʁ",
                "cancer": "kɑ̃sɛʁ", "laser": "lazɛʁ"}
# Final -s, -t, -x, -z, -p said, unlike the usual silent ending.
_FR_PRONOUNCED_END = {
    "bus": "bys", "virus": "viʁys", "cactus": "kaktys", "campus": "kɑ̃pys",
    "autobus": "otobys", "ours": "uʁs", "sens": "sɑ̃s", "os": "ɔs",
    "tennis": "tenis", "maïs": "mais", "jadis": "ʒadis", "hélas": "elas",
    "mars": "maʁs", "lys": "lis", "net": "nɛt", "but": "byt",
    "contact": "kɔ̃takt", "direct": "diʁɛkt", "correct": "kɔʁɛkt",
    "exact": "ɛɡzakt", "test": "tɛst", "gaz": "ɡɑz", "index": "ɛ̃dɛks",
    "lynx": "lɛ̃ks", "stop": "stɔp", "cap": "kap", "top": "tɔp",
    "club": "klœb", "album": "albɔm",
}
_FR_SILENT_P = {"trop", "sirop", "galop", "drap", "coup", "beaucoup", "loup"}

# Obligatory liaison, in the way the decks write it: a z before a vowel is
# joined to the next word (`le zɑ̃fɑ̃`, `vu zɛme`), an n or t is joined to the
# first word (`mɔ̃n ami`, `diz œʁ`).
_FR_LIAISON_Z = {"les", "des", "ces", "mes", "tes", "ses", "nos", "vos",
                 "leurs", "nous", "vous", "ils", "elles", "aux", "chez",
                 "très", "quels", "quelles"}
_FR_LIAISON_N = {"un": "n", "mon": "n", "ton": "n", "son": "n", "en": "n",
                 "on": "n", "aucun": "n"}
_FR_LIAISON_END = {"deux": "z", "trois": "z", "six": "z", "dix": "z",
                   "grand": "t", "petit": "t", "c'est": "t", "vingt": "t",
                   "cent": "t"}


def french_ipa(text: str) -> str:
    """Standard French of France, broad (see the notes above). The liaison
    of the obligatory kind is written; every other liaison is left out."""
    text = unicodedata.normalize("NFC", text.lower()).replace("’", "'")
    toks: list[list] = []     # [ipa, written word, a pause follows]
    for raw in text.split():
        pause = bool(re.search(r"[.,;:!?…»)\"]$", raw))
        word = re.sub(r"^[^\w']+|[^\w']+$", "", raw).strip("'")
        if not word:
            if toks and pause:
                toks[-1][2] = True
            continue
        toks.append([_fr_token(word), word, pause])
    out: list[str] = []
    for k, (ipa, word, pause) in enumerate(toks):
        nxt = toks[k + 1] if k + 1 < len(toks) and not pause else None
        vowel_next = (nxt is not None and nxt[1] not in ("et", "ou")
                      and _fr_vowel_initial(nxt[1]))
        if word in ("six", "dix"):
            # Said alone sis, dis; before a vowel siz, diz; before a
            # consonant si, di.
            if nxt is not None:
                ipa = ipa[:-1] + ("z" if vowel_next else "")
        elif vowel_next and word in _FR_LIAISON_END:
            ipa += _FR_LIAISON_END[word]
        elif vowel_next and word in _FR_LIAISON_N:
            ipa += _FR_LIAISON_N[word]
        elif vowel_next and word in _FR_LIAISON_Z:
            nxt[0] = "z" + nxt[0]
        out.append(ipa)
    return " ".join(p for p in out if p)


def _fr_vowel_initial(word: str) -> bool:
    """Whether a following liaison consonant is said: the word starts with a
    vowel or a mute h."""
    if not word or word in _FR_H_ASPIRE:
        return False
    return word[0] in _FR_VOWELS or word[0] == "h"


def _fr_token(word: str) -> str:
    """One written word, hyphens and elisions included."""
    if word in _FR_WORDS:
        return _FR_WORDS[word]
    pieces = word.split("-")
    out: list[str] = []
    for n, piece in enumerate(pieces):
        ipa = _fr_piece(piece)
        if piece == "t" and 0 < n < len(pieces) - 1:
            ipa = "t"                       # a-t-il
        nxt = pieces[n + 1] if n + 1 < len(pieces) else ""
        if piece == "vingt" and n == 0 and nxt:
            ipa = "vɛ̃t"                    # vingt-deux, vingt-et-un
        elif piece == "quatre" and nxt in ("vingt", "vingts"):
            ipa = "katʁə"                   # quatre-vingts
        elif piece == "dix" and nxt == "neuf":
            ipa = "diz"
        if nxt and _fr_vowel_initial(nxt) and n + 1 == len(pieces) - 1 \
                and piece not in ("t", "et"):
            # inverted subject: the said consonant of est-il, dit-il, vas-y
            if piece.endswith(("t", "d")) and not ipa.endswith("t"):
                ipa += "t"
            elif piece.endswith("s") and nxt in ("y", "en"):
                ipa += "z"
            elif piece.endswith("ez") and nxt in ("y", "en"):
                ipa += "z"
        out.append(ipa)
    return "".join(out)


def _fr_piece(piece: str) -> str:
    """A hyphen-free piece: elided clitics joined to the word after them."""
    if piece in _FR_WORDS:
        return _FR_WORDS[piece]
    if piece in ("t", ""):
        return "t" if piece else ""
    parts = piece.split("'")
    out = ""
    for k, part in enumerate(parts):
        if k < len(parts) - 1 and part in _FR_ELISION:
            out += _FR_ELISION[part]
        else:
            out += _fr_word(part)
    return out


def _fr_has_vowel(stem: str) -> bool:
    return any(c in _FR_VOWELS for c in stem.replace("qu", "q"))


def _fr_word(w: str) -> str:
    if w in _FR_WORDS:
        return _FR_WORDS[w]
    if w in _FR_PRONOUNCED_END:
        return _FR_PRONOUNCED_END[w]
    if w in _FR_IENT_VERBS:
        return _FR_IENT_VERBS[w]
    if w in _FR_ER_WORDS:
        return _FR_ER_WORDS[w]
    if w.endswith("s") and w[:-1] in _FR_PLURAL_OK:
        return _FR_WORDS[w[:-1]]
    if any(c not in _FR_LETTERS for c in w):
        raise CannotRead(f"cannot read {w!r} as French")
    core, mute = _fr_split_end(w)
    return _fr_scan(w, core, mute)


def _fr_split_end(w: str) -> tuple[str, bool]:
    """The letters that are said, and whether a mute e (or es, ent) was cut
    off the end. A silent consonant is cut by the same call."""
    # -er, -ez said é: the é is written back into the core.
    if len(w) > 2 and w.endswith(("er", "ez", "ed")) and w[-3] not in "eé" \
            and (w.endswith("ez") or _fr_has_vowel(w[:-2])):
        return w[:-2] + "é", False
    if len(w) > 3 and w.endswith("ers") and w[-4] not in "eé" \
            and _fr_has_vowel(w[:-3]) and w[:-1] not in _FR_ER_WORDS \
            and w not in _FR_ER_WORDS:
        return w[:-3] + "é", False
    # -ent of a verb is silent; a noun's or adjective's is said.
    if w in _FR_MENT_VERBS:
        return w[:-3], True
    if w.endswith("ent") and not w.endswith("ment") \
            and w not in _FR_ENT_WORDS and _fr_has_vowel(w[:-3]):
        return w[:-3], True
    if w.endswith("es") and _fr_has_vowel(w[:-2]):
        return w[:-2], True
    if w.endswith("e") and _fr_has_vowel(w[:-1]) and w != "e":
        return w[:-1], True
    core = w
    while len(core) > 1:
        last, before = core[-1], core[-2]
        if last == "s":
            core = core[:-1]
        elif last == "x":
            core = core[:-1]
        elif last == "t" and before not in "cps":
            core = core[:-1]
        elif last == "d":
            core = core[:-1]
        elif last == "p" and (before == "m" or core in _FR_SILENT_P
                              or core.endswith("oup")):
            core = core[:-1]
        elif last == "g" and before in "nr":
            core = core[:-1]
        elif last == "c" and before == "n":
            core = core[:-1]
        elif last == "z" and before in "ei":
            core = core[:-1]
        else:
            break
    return core, False


def _fr_scan(full: str, core: str, mute: bool) -> str:
    """Letters to sounds. [full] is the whole word, [core] its said part (a
    prefix of [full], except that a final er/ez is written back as é)."""
    if core != full[:len(core)]:
        full = core          # a final er/ez/ed was rewritten as é
    L = len(core)
    V = _FR_VOWELS

    def at(j: int) -> str:
        return full[j] if 0 <= j < len(full) else "\0"

    def pron_vowel(j: int) -> bool:
        return j < L and at(j) in V

    def units(j: int) -> tuple[list[str], int]:
        """The consonant units (a digraph or a doubled letter is one) from
        [j] up to a vowel or the end of the core."""
        found: list[str] = []
        while j < L and at(j) not in V:
            two = full[j:j + 2]
            if at(j) == "h":
                j += 1
            elif two in ("ch", "ph", "th", "gn", "sh", "qu", "ck") \
                    or (len(two) == 2 and two[0] == two[1]):
                found.append(two)
                j += 2
            else:
                found.append(at(j))
                j += 1
        return found, j

    def nasal(j: int) -> bool:
        """The n or m at [j] makes the vowel before it nasal."""
        if at(j) not in ("n", "m") or j >= L:
            return False
        k = j + 1
        if k >= L:
            return not mute
        return at(k) not in V and at(k) != at(j) and at(k) != "h"

    def eu(j: int) -> str:
        """eu or œu ending just before [j]: ø in an open syllable, else œ."""
        if j >= L:
            return "ø"
        found, k = units(j)
        if not found:
            return "œ"
        u = found[0]
        if u == "z":
            return "ø"
        if u == "s":
            return "ø" if at(j + 1) in V else "œ"
        if u == "r":
            return "ø" if k < L and len(found) == 1 else "œ"
        if u == "t":
            if len(found) == 2 and found[1] == "r":
                return "ø"
            return "ø" if len(found) == 1 and (k < L or mute) else "œ"
        if u == "d":
            return "ø" if len(found) == 1 and k < L else "œ"
        return "œ"

    def plain_e(i: int) -> str:
        """An e that is not nasal and part of no digraph."""
        if not any(c in V for c in
                   core[:i].replace("qu", "q") + core[i + 1:]):
            tail = full[L:]
            if i + 1 >= L:
                if tail == "":
                    return "ə"
                return "e" if tail == "s" else "ɛ"
        if i + 1 >= L:
            return "ɛ"
        if full[i + 1:i + 3] == "sc" and at(i + 3) in "eiéè":
            return "e"                  # descendre
        found, k = units(i + 1)
        n = len(found) + (1 if "x" in found else 0)
        if not found:
            return "ə"
        if len(found[0]) == 2 and found[0][0] == found[0][1]:
            return "ɛ"
        if n == 1:
            if k >= L:
                return "ɛ"
            return "ə"
        if n == 2 and found[0][0] in _FR_OBSTRUENT and found[1] in ("r", "l") \
                and len(found[0]) == 1:
            return "ə"
        return "ɛ"

    out: list[str] = []
    i = 0
    while i < L:
        c = at(i)
        nx, n2 = at(i + 1), at(i + 2)
        prev = at(i - 1)
        rest = full[i:L]

        # Vowel + il / ill: a j.
        m = None
        for pat, ipa, tail_only in (
                ("euill", "œj", False), ("ouill", "uj", False),
                ("aill", "aj", False), ("eill", "ɛj", False),
                ("uill", "ɥij", False), ("ueill", "œj", False), ("euil", "œj", True),
                ("ouil", "uj", True), ("œil", "œj", True),
                ("ueil", "œj", True), ("ail", "aj", True),
                ("eil", "ɛj", True)):
            if rest.startswith(pat) and (not tail_only or len(rest) == len(pat)):
                m = (ipa, len(pat))
                break
        if m:
            out.append(m[0])
            i += m[1]
            continue
        if rest.startswith("ill") and c == "i":
            if i == 0:
                out.append("il")
            elif prev in V:
                out.append("j")
            else:
                out.append("ij")
            i += 3
            continue

        # Vowels.
        if c in V:
            if full[i:i + 3] == "eau":
                out.append("o")
                i += 3
            elif full[i:i + 2] in ("ay", "oy", "uy", "ey") and pron_vowel(i + 2):
                out.append({"a": "ɛj", "o": "waj", "u": "ɥij", "e": "ɛj"}[c])
                i += 2
            elif c == "a" and nx == "u":
                out.append("ɔ" if n2 == "r" else "o")     # aurai, aurore
                i += 2
            elif c == "o" and nx == "û":
                out.append("u")           # coûter, goûter
                i += 2
            elif c == "o" and nx == "u":
                out.append("w" if pron_vowel(i + 2) else "u")
                i += 2
            elif c == "o" and nx in ("i", "î"):
                if nasal(i + 2):
                    out.append("wɛ̃")
                    i += 3
                else:
                    out.append("wa")
                    i += 2
            elif c == "œ" and nx == "u":
                out.append(eu(i + 2))
                i += 2
            elif c == "e" and nx == "u":
                out.append(eu(i + 2))
                i += 2
            elif c == "œ":
                out.append("œ")
                i += 1
            elif c in ("a", "e") and nx in ("i", "î"):
                if nasal(i + 2):
                    out.append("ɛ̃")
                    i += 3
                elif c == "a" and i + 2 == L and prev == "r" \
                        and full[L:] == "":
                    out.append("e")      # parlerai
                    i += 2
                else:
                    out.append("ɛ")
                    i += 2
            elif c in ("a", "â") and nasal(i + 1):
                out.append("ɑ̃")
                i += 2
            elif c == "e" and nasal(i + 1):
                k = i + 2
                if prev in ("i", "y", "é"):
                    if at(k) == "c" or (at(k) == "t" and full[k + 1:] in
                                        ("", "e", "es", "s")):
                        out.append("ɑ̃")
                    else:
                        out.append("ɛ̃")
                else:
                    out.append("ɑ̃")
                i += 2
            elif c in ("i", "î", "y") and nasal(i + 1) and not pron_vowel(i + 1):
                out.append("ɛ̃")
                i += 2
            elif c == "o" and nasal(i + 1):
                out.append("ɔ̃")
                i += 2
            elif c == "u" and nasal(i + 1):
                out.append("œ̃")
                i += 2
            elif c == "u":
                out.append(_fr_u(full, i, pron_vowel))
                i += 1
            elif c in ("i", "ï", "î"):
                if c != "ï" and pron_vowel(i + 1):
                    ij = i >= 2 and at(i - 2) in _FR_OBSTRUENT \
                        and prev in ("r", "l")
                    out.append("ij" if ij else "j")
                else:
                    out.append("i")
                i += 1
            elif c == "y":
                out.append("j" if i == 0 and pron_vowel(1) else "i")
                i += 1
            elif c == "e":
                out.append(plain_e(i))
                i += 1
            elif c == "o":
                if nx == "s" and at(i + 2) in V:
                    out.append("o")
                elif i + 1 >= L:
                    out.append("o")
                else:
                    out.append("ɔ")
                i += 1
            else:
                out.append({"a": "a", "à": "a", "ä": "a", "â": "ɑ", "é": "e",
                            "è": "ɛ", "ê": "ɛ", "ë": "ɛ", "ô": "o", "ö": "o",
                            "ù": "y", "û": "y", "ü": "y", "ÿ": "i",
                            "æ": "e", "ï": "i"}.get(c, c))
                i += 1
            continue

        # Consonants.
        if c == "c":
            if nx == "c":
                out.append("ks" if n2 in "eiyéèêëîï" else "k")
                i += 2
            elif nx == "h":
                out.append("k" if n2 in ("r", "l") else "ʃ")
                i += 2
            elif nx == "q":
                i += 1
            elif nx == "k":
                out.append("k")
                i += 2
            elif nx in "eiyéèêëîï":
                out.append("s")
                i += 1
            else:
                out.append("k")
                i += 1
        elif c == "ç":
            out.append("s")
            i += 1
        elif c == "g":
            if nx == "n":
                out.append("ɲ")
                i += 2
            elif nx == "u" and n2 in "eiyéèêëï":
                out.append("ɡ")
                i += 2
            elif nx == "e" and n2 in "aouâôù":
                out.append("ʒ")
                i += 2
            elif nx in "eiyéèêëî":
                out.append("ʒ")
                i += 1
            elif nx == "g":
                out.append("ɡ")
                i += 2
            else:
                out.append("ɡ")
                i += 1
        elif c == "h":
            i += 1
        elif c == "p":
            if nx == "h":
                out.append("f")
                i += 2
            elif nx == "p":
                out.append("p")
                i += 2
            elif prev == "m" and nx == "t":
                i += 1
            else:
                out.append("p")
                i += 1
        elif c == "q":
            out.append("k")
            i += 2 if nx == "u" else 1
        elif c == "s":
            if nx == "s":
                out.append("s")
                i += 2
            elif nx == "c" and n2 in "eiyéèêë":
                out.append("s")
                i += 2
            elif nx == "c" and n2 == "h":
                out.append("ʃ")
                i += 3
            elif nx == "h":
                out.append("ʃ")
                i += 2
            elif prev in V and nx in V:
                out.append("z")
                i += 1
            else:
                out.append("s")
                i += 1
        elif c == "t":
            if nx == "i" and n2 == "o" and at(i + 3) == "n" and prev not in "sx":
                out.append("s")
            elif nx == "t":
                out.append("t")
                i += 1
            else:
                out.append("t")
            i += 1
        elif c == "x":
            if i == 1 and full[0] == "e" and (nx in V or nx == "h"):
                out.append("ɡz")
            elif nx == "c" and n2 in "eiyéèêë":
                out.append("ks")
                i += 1
            else:
                out.append("ks")
            i += 1
        elif c == "w":
            out.append("w")
            i += 1
        elif c in ("r", "l", "m", "n", "b", "d", "f", "j", "k", "v", "z"):
            out.append({"r": "ʁ", "j": "ʒ"}.get(c, c))
            i += 2 if nx == c else 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _fr_u(full: str, i: int, pron_vowel) -> str:
    """A plain u: y, or the semivowel ɥ before a said vowel."""
    nx = full[i + 1] if i + 1 < len(full) else ""
    if nx in ("i", "î"):
        return "ɥ"
    if pron_vowel(i + 1):
        cluster = i >= 2 and full[i - 2] in _FR_OBSTRUENT \
            and full[i - 1] in ("r", "l")
        return "y" if cluster else "ɥ"
    return "y"



# --- Swahili -----------------------------------------------------------------

# Standard Swahili (Kiswahili sanifu) is written as it is said, so its broad
# IPA is read from the spelling. Five vowels, none long (a doubled vowel is
# two vowels, `hii`), stress on the second to last syllable of a word of two
# or more, marked with ˈ as for Spanish. A syllable is a vowel or a syllabic
# nasal at the start of a word (`m` in `mtu`, `n` in `nchi`), which counts for stress but is written
# as a plain m or n, as the repo's other engines do not mark syllabic nasals.
_SW_DIGRAPHS = {"ch": "tʃ", "sh": "ʃ", "ny": "ɲ", "dh": "ð", "th": "θ",
                "gh": "ɣ", "kh": "x"}
_SW_SINGLE = {"j": "dʒ", "r": "ɾ", "y": "j", "g": "ɡ"}
_SW_PLAIN = set("bdfhklmnpstvwz")
_SW_PUNCT = set(".,?!;:\"“”()…")
# Letters after which a written m or n is part of a prenasalised consonant
# or a glide rather than a syllable of its own.
_SW_PRENASAL = {"m": "bvw", "n": "dgjzy"}


def swahili_ipa(text: str) -> str:
    """Standard Swahili, broad, with the stress marked on words of two
    syllables or more. Raises CannotRead for a letter, digit or sign that
    Swahili spelling does not use."""
    for c in text:
        if c.isspace() or c in _SW_PUNCT or c in "'’-":
            continue
        if not ("a" <= c.lower() <= "z") or c.lower() in "qx":
            raise CannotRead(f"not a Swahili letter: {c!r}")
    words = []
    for raw in re.split(r"[\s-]+", text.lower()):
        raw = "".join(c for c in raw if c not in _SW_PUNCT)
        if raw.strip("'’"):
            words.append(_sw_word(raw))
    return " ".join(w for w in words if w)


def _sw_word(w: str) -> str:
    ph: list[str] = []          # phonemes
    nuc: list[int] = []         # indexes of syllable nuclei
    i = 0
    while i < len(w):
        c = w[i]
        two = w[i:i + 2]
        nxt = w[i + 1] if i + 1 < len(w) else ""
        if c in "aeiou":
            nuc.append(len(ph))
            ph.append(c)
        elif c in "'’":
            pass                # only ever the tail of ng', read below
        elif c == "n" and nxt == "g":
            if w[i + 2:i + 3] in ("'", "’"):
                ph.append("ŋ")
                i += 2
            else:
                ph.append("ŋɡ")
                i += 1
        elif two in _SW_DIGRAPHS:
            ph.append(_SW_DIGRAPHS[two])
            i += 1
        elif c == "n" and nxt == "j":
            ph.append("ndʒ")
            i += 1
        elif c == "c":
            raise CannotRead("c is only written in ch")
        elif c in _SW_SINGLE or c in _SW_PLAIN:
            if c in "mn" and i == 0 and nxt and nxt not in "aeiou'’" and \
                    nxt not in _SW_PRENASAL[c] and \
                    not (c == "n" and w[i + 1:i + 3] in ("g'", "g’")):
                nuc.append(len(ph))     # syllabic nasal: mtu, nchi
            ph.append(_SW_SINGLE.get(c, c))
        else:
            raise CannotRead(f"not a Swahili letter: {c!r}")
        i += 1
    if len(nuc) < 2:
        return "".join(ph)
    start = nuc[-3] + 1 if len(nuc) > 2 else 0
    return "".join(ph[:start]) + "ˈ" + "".join(ph[start:])


# --- Indonesian --------------------------------------------------------------

# Standard Indonesian (Latin script), broad, read from the spelling, as the
# decks write it: ˈ before the stressed syllable of a word of two syllables
# or more, no length, y read j, ə for the e of most words.
#
# Letters (Wikipedia "Indonesian phonology", orthography; Wiktionary
# "Appendix:Indonesian pronunciation"): c tʃ, j dʒ, y j, ny ɲ, ng ŋ, ngg ŋɡ
# (ng before g is the one spelling `ngg`), sy ʃ, kh x, gh ɣ, g ɡ, r r
# (a trill, as the repo's other engines), h kept, a final k is k (the glottal
# stop of `tidak` is the later narrow `phonetic` layer's, and Wiktionary's own
# entries are broad /ˈtidak/ in the same way). A doubled vowel is two vowels
# with no ʔ (Wiktionary: /ˈmaaf/, /ˈsaat/). q is k and x is ks (loans); v is
# kept as v (Wiktionary says speakers say f, which is a narrow matter).
#
# Diphthongs: ai, au, oi are one syllable only in an open final syllable of a
# word with a syllable before it (`sampai`, `kerbau`, `amboi`); before a
# consonant (`baik`, `kain`), in a one-syllable word (`bau`) and in `ia`, `ua`
# the vowels are separate syllables (Wikipedia, Diphthongs; Wiktionary
# Appendix). Both are written ai au oi.
#
# Stress: the second to last syllable; when its vowel is a schwa it moves to
# the last syllable (Wiktionary: /pəˈlan/, /əˈnam/, /əmˈpat/, /dəˈŋan/,
# /səbəˈlum/, /məŋərˈti/). Wikipedia's "Indonesian phonology" says the stress
# of a longer word then goes to the antepenult; the Wiktionary entries of
# sebelum and mengerti show the last syllable, so the engine follows the
# entries. A word of one syllable has no mark.
#
# The letter e: spelling does not tell ə from e or ɛ (both are written e).
# The engine reads ə, except for the words of _ID_VOWELS, each read from its
# Wiktionary entry (read 2026-12-01; the A1 words from a dump of its
# Indonesian entries, checked one by one, the vowels and the stress taken from
# the entry's broad form, lax ɪ ʊ and the glottal stop left out as narrow); a *hint* respells e as ê (ə), é (e) or
# è (ɛ), and o as ò (ɔ) or ó (o), and wins over the table. A hint is used only
# if, with its accents removed, it is the text. Any other word with an e that
# is not ə is read wrong until it is added or hinted.
_ID_VOWELS = {
    # each character is the vowel of the next e or o of the word, in order
    "amerika": "e", "apotek": "oe", "bebek": "eɛ", "becak": "ɛ",
    "beda": "ɛ", "belok": "eo", "bengkel": "ɛɛ", "boneka": "oɛ",
    "capek": "e", "cokelat": "ɔə", "desa": "ɛ", "diskon": "ɔ", "domba": "ɔ",
    "dompet": "oe", "dong": "ɔ", "ekor": "eo", "ember": "ɛɛ", "enak": "ɛ",
    "es": "ɛ", "hotel": "oɛ", "indonesia": "oɛ", "internet": "əɛ",
    "jahe": "ɛ", "jaket": "ɛ", "jelek": "əɛ", "jendela": "əɛ",
    "jerman": "ɛ", "kafe": "e", "kakek": "ɛ", "kamera": "ɛ", "kecap": "e",
    "keju": "ɛ", "kemeja": "əɛ", "kereta": "əɛ", "kios": "ɔ",
    "komputer": "ɔə", "korea": "oe", "kotak": "ɔ", "kue": "e", "lebar": "e",
    "leher": "ee", "lempar": "ɛ", "lewat": "e", "lontong": "ɔɔ",
    "meja": "e", "memang": "e", "mereka": "əe", "meter": "ɛə",
    "monyet": "oe", "museum": "e", "nenek": "ɛɛ", "nol": "ɔ", "nomor": "oɔ",
    "pena": "ɛ", "pendek": "ɛɛ", "pensil": "ɛ", "per": "ɛ", "permen": "əɛ",
    "persen": "əɛ", "restoran": "eo", "rok": "ɔ", "sate": "e",
    "sendok": "ɛo", "sepeda": "əɛ", "singkong": "ɔ", "sobek": "oɛ",
    "sore": "oe", "stroberi": "oɛ", "sweter": "eə", "teh": "ɛ",
    "telepon": "eeɔ", "televisi": "ee", "teras": "e", "terong": "ɛɔ",
    "toilet": "oɛ", "tolong": "ɔɔ", "zebra": "e",
}
# Words whose stressed syllable (counted from 0 by vowel) is not the rule's.
_ID_STRESS = {
    "indonesia": 2, "keempat": 1, "malaysia": 1, "suami": 0, "toilet": 0,
    "universitas": 4,
}
_ID_HINT = {"ê": "ə", "é": "e", "è": "ɛ", "ò": "ɔ", "ó": "o"}
_ID_DIGRAPHS = {"ny": "ɲ", "ng": "ŋ", "sy": "ʃ", "kh": "x", "gh": "ɣ"}
_ID_SINGLE = {"c": "tʃ", "j": "dʒ", "y": "j", "g": "ɡ", "q": "k"}
_ID_PLAIN = set("bdfhklmnprstvwz")
_ID_CLITICS = ("nya", "ku", "mu", "lah", "kah", "pun")
# Words that end in a clitic's letters but have none (stressed as one word).
_ID_NOT_CLITIC = {"masalah", "sekolah", "sebelah", "ketemu", "pertamu"}
_ID_PUNCT = set(".,?!;:\"“”()…")
_ID_STOPS = {"p", "b", "t", "d", "k", "ɡ"}


def indonesian_ipa(text: str, hint: str | None = None) -> str:
    """Standard Indonesian, broad, with the stress marked on words of two
    syllables or more. Raises CannotRead for a letter, digit or sign that
    Indonesian spelling does not use."""
    text = unicodedata.normalize("NFC", text.lower())
    split = r"[\s\-–—]+"
    words = [w for w in re.split(split, text) if w]
    marked: list[str] = []
    if hint:
        hint = unicodedata.normalize("NFC", hint.lower())
        hw = [w for w in re.split(split, hint) if w]
        if len(hw) == len(words) and all(
                _id_plain(a) == b for a, b in zip(hw, words)):
            marked = hw
    out = []
    for n, raw in enumerate(words):
        w = "".join(c for c in raw if c not in _ID_PUNCT)
        for c in w:
            if not "a" <= c <= "z":
                raise CannotRead(f"not an Indonesian letter: {c!r}")
        h = "".join(c for c in marked[n] if c not in _ID_PUNCT) \
            if marked else ""
        if w:
            out.append(_id_word(w, h))
    return " ".join(out)


def _id_plain(word: str) -> str:
    word = "".join(c for c in word if c not in _ID_PUNCT)
    return "".join("e" if c in "êéè" else "o" if c in "òó" else c
                   for c in word)


def _id_word(w: str, hint: str) -> str:
    # An enclitic (-nya, -ku, -mu, -lah, -kah, -pun) is ignored for stress:
    # the host word is stressed as if it were absent and the clitic follows
    # unstressed (Wikipedia, Indonesian phonology, Stress: "Some suffixes
    # shift stress and some do not"; Wiktionary's Appendix: "some suffixes
    # are ignored for stress placement"). Only a host of two or more vowels
    # counts, so buku, kamu, punya, tanya are not hosts, and the few words
    # that merely end in a clitic's letters are listed.
    if w not in _ID_NOT_CLITIC:
        for clitic in _ID_CLITICS:
            stem = w[:-len(clitic)]
            # A host has two vowels of its own: after a verb prefix (ber-,
            # per-, ter-, me-, pe-) the root counts, so bertemu and bersalah
            # (root temu, salah) are not host and clitic.
            root = re.sub(r"^(?:ber|per|ter|me|pe)", "", stem, count=1)
            if w.endswith(clitic) and sum(c in "aeiou" for c in root) >= 2:
                head = _id_word(stem, hint[:len(stem)] if hint else "")
                return head + _id_word(clitic, "").replace("ˈ", "")
    # The quality of each e and o, in order: the hint's mark, else the table's
    # character, else ə for e and o for o.
    table = _ID_VOWELS.get(w, "")
    hint_all = [c for c in hint if c in "eoêéèòó"] if hint else []
    quality: list[str] = []
    k = 0
    for c in w:
        if c in "eo":
            q = ""
            if hint_all and k < len(hint_all) and hint_all[k] in _ID_HINT:
                q = _ID_HINT[hint_all[k]]
            if not q and k < len(table):
                q = table[k]
            quality.append(q or ("ə" if c == "e" else "o"))
            k += 1
    ph: list[str] = []
    nuc: list[int] = []         # index in ph of each syllable's first vowel
    k = 0
    i = 0
    n = len(w)
    while i < n:
        c = w[i]
        two = w[i:i + 2]
        if c in "aiu" or c in "eo":
            if c in "eo":
                v = quality[k]
                k += 1
            else:
                v = c
            if two in ("ai", "au", "oi") and i + 2 == n and nuc:
                nuc.append(len(ph))
                ph.append(v + two[1])
                i += 2
                continue
            nuc.append(len(ph))
            ph.append(v)
        elif w[i:i + 3] == "ngg":
            ph.extend(["ŋ", "ɡ"])
            i += 2
        elif two in _ID_DIGRAPHS:
            ph.append(_ID_DIGRAPHS[two])
            i += 1
        elif c == "x":
            ph.extend(["k", "s"])
        elif c in _ID_SINGLE:
            ph.append(_ID_SINGLE[c])
        elif c in _ID_PLAIN:
            ph.append(c)
        else:
            raise CannotRead(f"not an Indonesian letter: {c!r}")
        i += 1
    if len(nuc) < 2:
        return "".join(ph)
    target = len(nuc) - 2
    if ph[nuc[target]] == "ə":
        target += 1
    if not hint and _ID_STRESS.get(w, 99) < len(nuc):
        target = _ID_STRESS[w]      # a word whose entry marks another syllable
    # The mark goes before the target syllable's onset: the consonants after
    # the previous vowel, shared between the two syllables (one goes to the
    # next syllable; a stop and r or l go together).
    if target == 0:
        start = 0
    else:
        between = ph[nuc[target - 1] + 1:nuc[target]]
        take = 0
        if between:
            take = 1
            if len(between) >= 2 and between[-1] in ("r", "l") and \
                    between[-2] in _ID_STOPS | {"f"}:
                take = 2
        start = nuc[target] - take
    return "".join(ph[:start]) + "ˈ" + "".join(ph[start:])


# --- Afrikaans ---------------------------------------------------------------

# Standard Afrikaans, broad. The conventions are Wiktionary's Afrikaans
# entries (read 2026-12-01 from the kaikki.org dump) with one spelling of each
# sound where those entries vary: x for g and ch (Wiktionary writes x or χ), iə
# for ee, uə for oo and iø for eu (Wiktionary writes ɪə or eə, ʊə or oə, ɪø or
# eø), œu for ou and au, œi for ui, əi for ei and y, and v for w (the labial
# approximant of a w after a consonant is not marked). Long vowels carry ː
# (aa ɑː, ê ɛː, ô ɔː, and a single a in a stressed open syllable ɑː); the
# short a is a, which is how Wiktionary writes it (the first cards of
# decks/af write ɑ).
#
# Letters: a a, aa ɑː, ae ɑːə (ɑː before r), au œu, b b, c k (s before
# e i y), ch x, d d, e ɛ (stressed) or ə (unstressed) or iə (stressed, open),
# ee iə, eeu iu, ei əi, eu iø, f f, g x, gh ɡ, h ɦ, i ə (ie i), j j, k k,
# l l, m m, n n, ng ŋ, nk ŋk, o ɔ (oo uə, open stressed uə, oe u, oei ui,
# ooi oːi, ou œu, oi ɔi, oer uːr), p p, q k, r r, s s, sch sk, sj ʃ,
# t t, tj k (tʃ at the start of a word, tsj tʃ), u œ (uu y, ui œi), v f,
# w v, x ks, y əi, z z,
# ê ɛː, ô ɔː, é e, è ɛ, and the diaeresis ë after a vowel (oë uə, eë iə, ië iə,
# aë ɑːə). 'n, ʼn and ŉ (the article) is ə.
#
# Rules: a word is stressed on its first syllable, or on the first syllable
# after one of the prefixes be-, ge-, ver-, ont-, her- (said bə- xə- fər-
# ɔnt- ɦər-); the mark ˈ is put before a word of two syllables or more. A
# single vowel letter in an unstressed syllable is reduced: e and i to ə, a
# to a, o to ɔ, u to œ. A single a, e or o before one consonant and a vowel
# (or at the end of the word) is long (water, sewe, lewe, ja). b and d at the
# end of a word or before a final s or t are voiceless (aand ɑːnt, lands).
# The suffixes -ig, -lik, -ing, -heid, -er, -el, -e follow the unstressed
# vowel rule (-ig əx, -lik lək, -ing əŋ, -heid ɦəit).
#
# Limits, which a hint or an entry of _AF_WORDS covers (no ending predicts
# the stress of a loan word in the dump's entries: -eer is final in 10 of 13,
# the other three being compounds, so only listed words are read right; a
# compound is read by part only for -kamer, otherwise the second part keeps
# no stress of its own): the stress of a loan
# word (hallo, asseblief, totsiens, rivier; no ending predicts it in the
# entries of the dump, so only the listed words are read right), a gh inside
# a word is g and h (veiligheid), not the ɡ of ghong, an apostrophe between
# letters is dropped (hy's ɦəis) and the listed contractions are by hand,
# a root that begins like a prefix
# (hertog), the quality of an unstressed vowel that is not ə or a, a compound
# (the second part keeps no stress of its own), a word that Wiktionary
# reads with a lengthened vowel before r and a consonant (werk ʋɛːrk), the
# dialect variants (the ɐ of kat, the ɦɔɪ̯ŋki of hondjie, the dropped r of
# hierdie), an i that is not ə (taxi, ski), an e that is æ (ek, lekker; the
# standard is ɛ), and a letter Afrikaans spelling does not use.
#
# A hint is the Wiktionary IPA of the text, one piece for each word, with its
# slashes or brackets, ˌ, dots and the tie and length marks of the narrow
# forms removed and χ ʊə ɪə eə ɪø written as x uə iə iə iø. It is used only
# if it has the text's words and only IPA letters of this section. It
# stands for the word.
_AF_WORDS = {
    # stress, or a vowel the rules do not read (Wiktionary entries)
    "baie": "ˈbɑjə", "hallo": "ɦaˈləu", "asseblief": "asəˈblif",
    "totsiens": "tɔtˈsins", "vandag": "fənˈdax", "omdat": "ɔmˈdat",
    "begin": "bəˈxən", "verder": "ˈfɛrdər", "hierdie": "ˈɦirdi",
    "daardie": "ˈdɑːrdi", "altyd": "ˈaltəit", "gister": "ˈxəstər",
    "meisie": "ˈməisi", "tafel": "ˈtɑːfəl", "dié": "di",
    "ek": "ɛk", "en": "ɛn", "nou": "nœu", "my": "məi",
    "te": "tə", "se": "sə", "die": "di", "nie": "ni", "is": "əs",
    "dit": "dət", "wat": "vat", "dis": "dəs",
    # loan-word stress, read from the entries (2026-12-01)
    "lemoen": "ləˈmun", "tamatie": "taˈmɑːti", "rivier": "rəˈfiːr",
    "polisie": "puəˈlisi", "kombuis": "kɔmˈbœis", "hospitaal": "ˈɦɔspitɑːl",
    "restaurant": "rɛstuˈrant", "lughawe": "ˈlœxɦavə",
    # contractions: Wiktionary's s'n sən, g'n χən, 'is əs, ma' ma, vi' fə
    # common A1 words the rules read wrongly, each from its dump entry
    # (2026-12-03): written in the engine's convention (no ˌ, x for χ, v
    # for w); an ɑ or o is the entry's own
    "oranje": "oˈrɑɲə", "korrek": "kɔˈrɛk", "presies": "prəˈsis",
    "eenvoudig": "iənˈfœudəx", "vanaand": "fəˈnɑːnt",
    "vandeesweek": "fənˈdiəsviək", "oormôre": "uərˈmɔːrə",
    "telefoneer": "tiələfuəˈniər", "arriveer": "ariˈfiər",
    "fabriek": "faˈbrik", "adres": "aˈdrɛs", "jogurt": "ˈjoxœrt",
    "aandete": "ˈɑːntiətə", "pampoen": "pamˈpun", "papier": "paˈpiːr",
    "motor": "ˈmuətər", "onderbroek": "ˈɔnərbruk",
    "aandrok": "ˈɑːntrɔk", "vloer": "flur", "horlosie": "ɦɔrˈluəsi",
    "koerant": "kuˈrant", "sambreel": "samˈbriəl", "kameel": "kaˈmiəl",
    "skootrekenaar": "ˈskuətriəkənɑːr", "foto": "ˈfuətuə",
    "olifant": "ˈuəlifant", "arm": "ɑrm",
    "s'n": "sən", "g'n": "xən", "'is": "əs", "ma'": "ma", "vi'": "fə",
}
_AF_VOWELS3 = {"eeu": "iu", "ooi": "oːi", "oei": "ui", "aai": "ɑːi"}
_AF_VOWELS2 = {"aa": "ɑː", "ee": "iə", "oo": "uə", "uu": "y", "ie": "i",
               "oe": "u", "eu": "iø", "ei": "əi", "ou": "œu", "au": "œu",
               "ui": "œi", "oi": "ɔi", "ae": "ɑːə", "ij": "əi", "oë": "uə",
               "eë": "iə", "ië": "iə", "aë": "ɑːə"}
_AF_VOWELS1 = {"a": "a", "e": "ɛ", "i": "ə", "o": "ɔ", "u": "œ", "y": "əi",
               "ê": "ɛː", "ô": "ɔː", "é": "e", "è": "ɛ", "ë": "ə",
               "ï": "i"}
_AF_CONS = {"b": "b", "c": "k", "d": "d", "f": "f", "g": "x", "h": "ɦ",
            "j": "j", "k": "k", "l": "l", "m": "m", "n": "n", "p": "p",
            "q": "k", "r": "r", "s": "s", "t": "t", "v": "f", "w": "v",
            "x": "ks", "z": "z"}
_AF_CONS2 = {"ch": "x", "sj": "ʃ", "ng": "ŋ", "nk": "ŋk"}
_AF_PREFIXES = {"be": "bə", "ge": "xə", "ver": "fər", "ont": "ɔnt",
                "her": "ɦər"}
_AF_ONSETS = ("pl", "pr", "bl", "br", "fl", "fr", "kl", "kr", "gl", "gr",
              "dr", "tr", "sk", "st", "sp", "sl", "sm", "sn", "sw", "sch",
              "vr", "wr", "tw", "dw", "kw", "kn", "gn", "ps", "ts", "sj")
_AF_UNSTRESSED = {"ɛ": "ə", "ə": "ə", "a": "a", "ɔ": "ɔ", "œ": "œ"}
_AF_LONG = {"a": "ɑː", "ɛ": "iə", "ɔ": "uə", "œ": "y"}
_AF_PUNCT = set(".,?!;:\"“”()…")
_AF_IPA = set("abdefghijklmnoprstuvwxyzɑɔəɛœøɦŋʃʒɡɪʊcɲːˈ")
_AF_HINT_DROP = str.maketrans({"χ": "x", "ˌ": None, ".": None, "̯": None,
                               "ˑ": None, "‿": None, "/": None, "[": None,
                               "]": None})


def afrikaans_ipa(text: str, hint: str | None = None) -> str:
    """Standard Afrikaans, broad, with ˈ before the stressed syllable of
    each word of two syllables or more. [hint] is the Wiktionary IPA of the
    text, one piece for each word (see the section header); it is used only
    if it fits. The limits are the section header's. Raises CannotRead for a
    letter, digit or sign that Afrikaans spelling does not use."""
    words = _af_words(text)
    hints = _af_hint_words(words, hint)
    return " ".join(h if h else _af_word(w)
                    for w, h in zip(words, hints or [""] * len(words)))


def _af_words(text: str) -> list[str]:
    text = unicodedata.normalize("NFC", text.lower())
    text = text.replace("ŉ", "'n").replace("ʼ", "'").replace("’", "'")
    out = []
    for raw in re.split(r"[\s\-–—]+", text):
        w = "".join(c for c in raw if c not in _AF_PUNCT)
        if not w:
            continue
        if "'" in w and w != "'n" and w not in _AF_WORDS:
            # hy's, dit's: the apostrophe between letters is dropped
            if w.startswith("'") or w.endswith("'"):
                raise CannotRead("not an Afrikaans letter: \"'\"")
            w = w.replace("'", "")
        for c in w.replace("'n", "n"):
            if c not in _AF_VOWELS1 and c not in _AF_CONS:
                raise CannotRead(f"not an Afrikaans letter: {c!r}")
        out.append(w)
    return out


def _af_hint_words(words: list[str], hint: str | None) -> list[str]:
    if not hint:
        return []
    hw = [w for w in unicodedata.normalize("NFC", hint).translate(
        _AF_HINT_DROP).split() if w]
    if len(hw) != len(words) or any(
            c not in _AF_IPA for w in hw for c in w):
        return []
    return hw


def _afrikaans(text: str, hint: str | None) -> Transcription:
    ipa = afrikaans_ipa(text, hint)
    fitted = not hint or bool(_af_hint_words(_af_words(text), hint))
    return Transcription(text, ipa, fitted)


def _af_prefix(w: str) -> str:
    """The prefix of [w] that is said without stress, or ''."""
    for p in _AF_PREFIXES:
        if not w.startswith(p) or w in _AF_WORDS:
            continue
        rest = w[len(p):]
        if not any(c in _AF_VOWELS1 for c in rest):
            continue
        onset = re.match(r"[^aeiouyêôëï]*", rest).group()
        if len(onset) >= 2 and not onset.startswith(_AF_ONSETS):
            continue                # bergwind, bedkussing: not a prefix
        if p in ("be", "ge") and rest[0] in "aeiouyêôë" and \
                not rest.startswith(("a", "in")):
            continue                # geel, beer, beit: not a prefix
        if p == "ver" and rest[0] in "aeiou" and w == "veer":
            continue
        return p
    return ""


def _af_word(w: str) -> str:
    if w == "'n":
        return "ə"
    if w in _AF_WORDS:
        return _AF_WORDS[w]
    if w.endswith("kamer") and len(w) > 5:     # slaapkamer: a compound
        head = _af_word(w[:-5])
        return (head if "ˈ" in head else "ˈ" + head) + "kɑːmər"
    prefix = _af_prefix(w)
    root = w[len(prefix):]
    toks = _af_tokens(root)
    # toks: [kind, ipa, letters, single-vowel-letter]
    first = next((k for k, t in enumerate(toks) if t[0] == "V"), None)
    nuclei = [k for k, t in enumerate(toks) if t[0] == "V"]
    total = len(nuclei) + (1 if prefix else 0)
    out = []
    for k, t in enumerate(toks):
        ipa = t[1]
        if t[0] == "V" and t[3]:
            if k == first:
                if _af_open(toks, k):
                    ipa = _AF_LONG.get(ipa, ipa)
            else:
                ipa = _AF_UNSTRESSED.get(ipa, ipa)
        if t[0] == "V" and t[3] and k == nuclei[-1] and k != first and \
                k == len(toks) - 1:
            if t[2] == "i":
                ipa = "i"                           # kombi
            elif t[2] == "o":
                ipa = "uə"                          # foto
        out.append(ipa)
    # b and d are voiceless at the end of a word and before s t k f x p b
    for j, t in enumerate(toks):
        if t[1] in ("b", "d") and (j == len(toks) - 1 or (
                toks[j + 1][0] == "C" and toks[j + 1][1] in
                ("s", "t", "k", "f", "x", "p", "b", "ks"))):
            out[j] = "p" if t[1] == "b" else "t"
        elif t[1] in ("b", "d") and all(
                u[0] == "C" and u[1] in ("s", "t") for u in toks[j + 1:]):
            out[j] = "p" if t[1] == "b" else "t"
    mark = "ˈ" if total >= 2 else ""
    return _AF_PREFIXES.get(prefix, "") + mark + "".join(out)


def _af_open(toks: list, k: int) -> bool:
    """Whether the vowel at toks[k] ends its syllable: it is the last token,
    or one consonant and a vowel follow."""
    rest = toks[k + 1:]
    if not rest:
        return True
    return len(rest) >= 2 and rest[0][0] == "C" and rest[1][0] == "V" and \
        len(rest[0][2]) == 1


def _af_tokens(w: str) -> list:
    toks: list = []
    i = 0
    n = len(w)
    while i < n:
        if w[i:i + 3] == "oer":             # boer, voer: a long u
            toks.append(["V", "uː", "oe", False])
            i += 2
            continue
        if w[i:i + 3] == "aer":             # maer, laer: no second vowel
            toks.append(["V", "ɑː", "ae", False])
            i += 2
            continue
        for size, table in ((3, _AF_VOWELS3), (2, _AF_VOWELS2)):
            if w[i:i + size] in table:
                toks.append(["V", table[w[i:i + size]], w[i:i + size],
                             False])
                i += size
                break
        else:
            c = w[i]
            if c in _AF_VOWELS1:
                toks.append(["V", _AF_VOWELS1[c], c, c in "aeiou"])
                i += 1
            elif w[i:i + 3] == "sch":
                toks.extend([["C", "s", "s", False], ["C", "k", "k", False]])
                i += 3
            elif w[i:i + 3] == "tsj":
                toks.append(["C", "tʃ", "tsj", False])
                i += 3
            elif w[i:i + 2] in ("tj", "dj"):
                if i == 0:
                    toks.append(["C", "tʃ" if c == "t" else "dʒ", c + "j",
                                 False])
                else:
                    toks.append(["C", "k", c + "j", False])
                i += 2
            elif w[i:i + 2] == "gh" and i == 0:
                toks.append(["C", "ɡ", "gh", False])   # ghong; not lug|hawe
                i += 2
            elif w[i:i + 2] in _AF_CONS2:
                toks.append(["C", _AF_CONS2[w[i:i + 2]], w[i:i + 2], False])
                i += 2
            elif c == "c":
                toks.append(["C", "s" if w[i + 1:i + 2] in ("e", "i", "y")
                             else "k", c, False])
                i += 1
            elif c in _AF_CONS:
                toks.append(["C", _AF_CONS[c], c, False])
                i += 1
                if i < n and w[i] == c:     # a double letter, said once
                    toks[-1][2] = c + c     # and it closes the syllable
                    i += 1
            else:
                raise CannotRead(f"not an Afrikaans letter: {c!r}")
    return toks


# --- Pashto ------------------------------------------------------------------

# Southern Pashto, the Kandahar standard, broad. Pashto is written in the
# Perso-Arabic script with its short vowels left out, so the engine cannot
# read the target: it reads the card's `reading`, the Latin reading that the
# deck builders write (the way Telugu and Hindi readings are typed). The
# reading scheme is the one the first cards of decks/ps use (and Wiktionary's
# Pashto romanisation, which differs only in the letters noted), extended by
# the letters those cards did not yet need. One letter, one sound; the engine
# adds nothing and takes nothing away, so the reading must say what is said
# (a vowel that is said but not written in the script, such as the ə of
# wəkṛəy, is written in the reading).
#
#   reading  IPA   script        reading  IPA   script
#   a        a     ـَ            p b t d  same  پ ب ت د
#   ā        ɑ     ا             k        k     ک
#   ə        ə     ـَ ـه         g        ɡ     ګ ګ
#   e        e     ې ي           q        q     ق (loans)
#   i        i     ي             f        f     ف
#   o        o     و             s z      same  س ز ص ض ذ ظ
#   u        u     و             š  ž     ʃ ʒ  ش ژ
#   p-b-t-d  as written          č  j     tʃ dʒ چ ج
#   ṭ        ʈ     ټ             ś  ź     ts dz څ ځ
#   ḍ        ɖ     ډ             x        x     خ
#   ṛ        ɽ     ړ             x̌        ʂ     ښ
#   ṇ        ɳ     ڼ             ǵ        ʐ     ږ
#   ġ        ɣ     غ             h m n l r  same  ه م ن ل ر
#   w        w     و             y        j     ی ي ۍ
#   '        (nothing: a syllable break, ع and ء)    - and space: a word break
#
# Vowels: a is [a], ā is [ɑ], ə is [ə]; e i o u are as written; a macron or
# circumflex on e i o u (ē ī ū ō, â) is only a spelling, ā and â are ɑ.
# Wiktionary's ë ǝ are ə, its ǧ ğ are ġ, its â is ā (the engine reads them
# too). Glides: y and w are consonants (the j and w of ay aw uy), never a
# syllable of their own. n before k or g is ŋ (ng is ŋɡ). No length, no
# aspiration, no nasal vowels; dental t d are written plain, as the repo's
# other engines do. ǵ is [ʐ] and x̌ is [ʂ] as the Kandahar standard says them
# (the other dialects say ɡ and x or ç); ṛ is [ɽ], the retroflex flap that
# Wiktionary writes ɻ or ɽ.
#
# Stress is lexical in Pashto and the script does not show it, so it is a
# mark in the reading: an acute accent on the vowel of the stressed syllable
# (á é í ó ú ə́ ā́, as Wiktionary writes it). The engine puts ˈ before that
# syllable. A word of one syllable has no mark; a word of two or more with no
# acute gets none either (the engine does not guess: of Wiktionary's
# Kandahar, Southern and untagged forms of two syllables, 239 of 311 are
# stressed on the last syllable and 72 on the first; of three syllables the
# last and the middle are about even, so no default is right often enough).
# The mark goes before the syllable's onset: the last consonant before the
# stressed vowel, with the one before it when that is a stop or fricative and
# the last is r l w (as Wiktionary: /bəˈʂna/ after the cluster; but pəʂˈto,
# kutʃˈnaj, tɑʃˈnɑb split). Sources: Wiktionary Pashto entries (the kaikki
# dump, Kandahar and Southern forms) and Wikipedia, "Pashto phonology".
_PS_VOWELS = {"a": "a", "e": "e", "i": "i", "o": "o", "u": "u", "ə": "ə",
              "ǝ": "ə"}
_PS_CONS = {"b": "b", "p": "p", "t": "t", "d": "d", "k": "k", "g": "ɡ",
            "q": "q", "f": "f", "h": "h", "m": "m", "n": "n", "l": "l",
            "r": "r", "s": "s", "z": "z", "w": "w", "y": "j", "j": "dʒ",
            "v": "v", "x": "x"}
# letter with a combining mark (NFD) -> IPA
_PS_MARKED = {("s", "̌"): "ʃ", ("z", "̌"): "ʒ",
              ("c", "̌"): "tʃ", ("x", "̌"): "ʂ",
              ("s", "́"): "ts", ("z", "́"): "dz",
              ("g", "́"): "ʐ", ("g", "̇"): "ɣ",
              ("g", "̌"): "ɣ", ("g", "̆"): "ɣ",
              ("t", "̣"): "ʈ", ("d", "̣"): "ɖ",
              ("r", "̣"): "ɽ", ("n", "̣"): "ɳ"}
_PS_PUNCT = set(".,?!;:\"“”()…؟،")
_PS_VOICELESS_CLUSTER = {"p", "b", "t", "d", "k", "ɡ", "q", "f", "s", "z",
                         "ʃ", "ʒ", "x", "ʂ", "ʐ", "ɣ", "h"}


def pashto_ipa(reading: str) -> str:
    """Southern Pashto (Kandahar), broad, from the Latin reading of the
    card, with ˈ before a syllable whose vowel has an acute accent. Raises
    CannotRead for a character the reading scheme does not use (and for the
    Perso-Arabic target itself, which has no short vowels to read)."""
    text = unicodedata.normalize("NFD", reading.lower())
    words = [w for w in re.split(r"[\s\-–—]+", text) if w]
    out = []
    for raw in words:
        w = "".join(c for c in raw if c not in _PS_PUNCT)
        if w:
            out.append(_ps_word(w))
    return " ".join(out)


def _ps_clusters(w: str) -> list[tuple[str, str]]:
    """The letters of [w] (NFD): (base, marks) pairs."""
    pairs: list[tuple[str, str]] = []
    for c in w:
        if unicodedata.combining(c) and pairs:
            b, m = pairs[-1]
            pairs[-1] = (b, m + c)
        else:
            pairs.append((c, ""))
    return pairs


def _ps_word(w: str) -> str:
    ph: list[str] = []
    stress: list[int] = []         # index in ph of each acute-marked vowel
    nuc: list[int] = []            # index in ph of each syllable's vowel
    for base, marks in _ps_clusters(w):
        if base == "'" or base == "ʼ" or base == "’":
            if marks:
                raise CannotRead(f"not a Pashto letter: {base + marks!r}")
            ph.append("")          # a syllable break, said as nothing
            continue
        if base == "ë":
            base, marks = "e", marks + "̈"
        if base in _PS_VOWELS:
            acute = "́" in marks
            rest = marks.replace("́", "")
            if base == "ə" or base == "ǝ":
                ok = rest == ""
                v = "ə"
            elif base == "e" and rest == "̈":
                ok, v = True, "ə"                 # Wiktionary's ë
            elif base == "a" and rest in ("̄", "̂"):
                ok, v = True, "ɑ"                 # ā â
            elif base in "eiou" and rest in ("", "̄", "̂"):
                ok, v = True, _PS_VOWELS[base]    # ē ī ū ō are plain
            elif base == "a" and rest == "":
                ok, v = True, "a"
            else:
                ok, v = False, ""
            if not ok:
                raise CannotRead(f"not a Pashto letter: {base + marks!r}")
            if acute:
                stress.append(len(ph))
            nuc.append(len(ph))
            ph.append(v)
        elif (base, marks) in _PS_MARKED:
            ph.append(_PS_MARKED[(base, marks)])
        elif marks == "" and base in _PS_CONS:
            ph.append(_PS_CONS[base])
        else:
            raise CannotRead(f"not a Pashto letter: {base + marks!r}")
    # n before k or g is ŋ
    for i, p in enumerate(ph[:-1]):
        if p == "n" and ph[i + 1] in ("k", "ɡ"):
            ph[i] = "ŋ"
    if len(stress) > 1:
        raise CannotRead("a Pashto word has one stressed vowel (one acute)")
    if len(nuc) < 2 or not stress:
        return "".join(ph)
    k = nuc.index(stress[0])
    if k == 0:
        return "ˈ" + "".join(ph)
    prev = nuc[k - 1]
    between = [i for i in range(prev + 1, nuc[k]) if ph[i] != ""]
    take = 1 if between else 0
    if len(between) >= 2 and ph[between[-1]] in ("r", "l", "w", "n") and \
            ph[between[-2]] in ("p", "b", "t", "d", "k", "ɡ", "f", "s", "z",
                                "ʃ", "ʒ", "x", "ʂ", "ʐ", "ɣ", "h"):
        take = 2
    start = between[-take] if take else nuc[k]
    return "".join(ph[:start]) + "ˈ" + "".join(ph[start:])


def _pashto(text: str, hint: str | None) -> Transcription:
    """The card's target is Perso-Arabic, which has no short vowels: the
    reading (the hint) is what is read. A Latin text is its own reading."""
    latin = bool(text) and not any(
        0x0600 <= ord(c) <= 0x06FF or 0x0750 <= ord(c) <= 0x077F
        for c in text)
    src = text if latin else (hint or "")
    if not src:
        raise CannotRead("Pashto is read from its Latin reading: give one")
    return Transcription(src, pashto_ipa(src), True)


# --- Italian -----------------------------------------------------------------

# Standard Italian, broad, as the decks write it: ˈ before the stressed
# syllable of a word of two syllables or more (as for Spanish), ɛ ɔ for the
# open mid vowels, doubled letters doubled in IPA (ˈnɔtte, ˈɡrattsje), the
# sounds that are long between vowels written long (ʎʎ ɲɲ ʃʃ, and tts for
# -zione), s between vowels z, and i and u before a vowel, or after a, e or o,
# the glides j and w. An s before a consonant closes the syllable before it
# (stuˈdɛn.te, mos.ˈtra.to), as Wiktionary divides.
#
# What the letters show: the consonants and their doubling, the glides, the
# stress of a word with a written accent (always the last vowel) and the
# default stress on the second to last syllable. What they do not show, and
# Italian spelling leaves to the reader's lexicon: which words are stressed
# on the third to last syllable (`tavolo`), whether a stressed e or o is open
# or closed (`bene` ɛ, `sera` e), whether a z is ts or dz, whether an i or u
# before a vowel is a glide (`storia`) or a syllable (`farmacìa`), and the
# voicing of an s between vowels that begins a word's second part
# (`buonasera` is s; _IT_S_VOICELESS lists the few the engine knows, any
# other such compound is read with z). The engine settles the
# stress, the openness and the z in four ways, and no more:
#  1. a written accent is believed, and a *hint* (the text with its words
#     marked as a dictionary marks them: `tàvolo`, `bène`, `farmacìa`) gives
#     the stress and the openness of words that have none: è ò for open, é ó
#     for closed, à ì ù for the stressed vowel of any other. A hint is used
#     only if, with its accents removed, it is the text;
#  2. a few endings that fix the stress or the openness of nearly every word
#     with them: _IT_ANTEPENULT (-bile, -ico, -issimo, ...), -ai/-ei/-oi
#     stressed last, _IT_OPEN_E and _IT_OPEN_O, e after j and o after w, the
#     ri- and -logia kinds of hiatus, and _IT_DZ for z;
#  3. _IT_MARKS, a short table of very frequent words that follow no rule,
#     which is read as a hint is (and _IT_PENULT, the frequent exceptions to
#     the -ico, -ile endings);
#  4. otherwise penultimate stress, a closed e or o and ts.
# Measured against the 85,616 single words of Wiktionary's Italian entries
# that have one untagged broad form (read 2026-11-27, kaikki.org; mostly
# rare, derived and learned words): 69.8 percent are read exactly as
# Wiktionary writes them, 8.6 percent differ only in where the stress is,
# 14.5 only in a vowel's openness, 0.8 only in the voicing of an s or z, and
# 6.5 in something else (mostly i or u as a syllable or a glide, and loan
# words). On 153 words of everyday vocabulary, 138 are exact. A card whose
# broad `ipa` the engine misreads is given a hint.
#
# Sources: Wikipedia "Italian phonology"; Wiktionary "Appendix:Italian
# pronunciation" and its entries' pronunciations (the measurement above).
_IT_ACCENTS = {"à": ("a", ""), "è": ("e", "ɛ"), "é": ("e", "e"),
               "ì": ("i", ""), "í": ("i", ""), "ò": ("o", "ɔ"),
               "ó": ("o", "o"), "ù": ("u", ""), "ú": ("u", "")}
_IT_PUNCT = set(".,?!;:\"“”«»()…-–—")
_IT_STOPS = "pbtdkɡfv"
# Very frequent words that no rule reads, as the dictionary marks them
# (read exactly as a hint is): open vowels, a stress the suffixes miss.
_IT_MARKS = {
    "ho": "hò", "no": "nò", "bene": "bène", "sempre": "sèmpre",
    "tempo": "tèmpo", "ecco": "ècco", "vecchio": "vècchio",
    "vecchia": "vècchia", "vecchi": "vècchi", "vecchie": "vècchie",
    "poco": "pòco", "cosa": "còsa", "cose": "còse", "porta": "pòrta",
    "forte": "fòrte", "volta": "vòlta", "gente": "gènte", "cento": "cènto",
    "venti": "vènti", "trenta": "trènta", "sette": "sètte", "terra": "tèrra",
    "devo": "dèvo", "deve": "dève", "devi": "dèvi", "oggi": "òggi",
    "adesso": "adèsso", "presto": "prèsto", "albergo": "albèrgo",
    "essere": "èssere", "poi": "pòi", "sei": "sèi", "lei": "lèi",
    "tavolo": "tàvolo", "numero": "nùmero", "camera": "càmera",
    "sabato": "sàbato", "perdere": "pèrdere", "prendere": "prèndere",
    "mezzo": "mèzzo", "mezza": "mèzza", "io": "ìo", "idea": "idèa",
    "costa": "còsta", "costo": "còsto", "studente": "studènte",
    "notte": "nòtte", "otto": "òtto", "nove": "nòve", "treno": "trèno",
    "aereo": "aèreo", "sedia": "sèdia", "finestra": "finèstra",
    "troppo": "tròppo", "donna": "dònna", "occhio": "òcchio",
    "testa": "tèsta", "prego": "prègo", "spagnolo": "spagnòlo",
    "parola": "paròla", "parole": "paròle", "leggere": "lèggere",
    "scrivere": "scrìvere", "piccolo": "pìccolo", "piccola": "pìccola",
    "macchina": "màcchina", "farmacia": "farmacìa",
    "telefono": "telèfono", "zucchero": "zùcchero",
    "scena": "scèna", "scene": "scène", "rosa": "ròsa", "rose": "ròse",
    "zero": "zèro", "gnocchi": "gnòcchi", "gnocco": "gnòcco", "so": "sò",
    "dopo": "dòpo", "nonno": "nònno", "nonna": "nònna",
    "destra": "dèstra", "prezzo": "prèzzo", "pezzo": "pèzzo",
    "america": "amèrica",
}
# Words whose s after the first part of the compound is voiceless, by the
# index of the s (buona-sera, risalire, girasole): every other s between
# vowels is z.
_IT_S_VOICELESS = {"buonasera": (5,), "risalire": (2,), "girasole": (4,)}
# One-syllable words with ui, which the rules would read as a glide.
_IT_FIXED = {"cui": "kui", "sui": "sui"}
# z is dz in these (zero, mezzo, pranzo, azzurro, -izzare); every other z
# is ts. Measured on Wiktionary's entries; the rest of the dz words need
# a hint-free respelling the engine does not have.
_IT_DZ = re.compile(r"^zer|^zeb|^zon|^zain|^zanz|^zucch|mezz|pranz|azzurr|romanz|"
                    r"izz(?=ar|az|at|abil|ant|and|er)")
# A word beginning ri- and a vowel keeps both vowels (riabbellire, riesplorare:
# 561 of 563 such words of six letters or more in Wiktionary); one that ends
# in one of these has a stressed i before its last vowel (-logia, -eria:
# farmacologia, macelleria). The rare exceptions (riempire, materia) need a
# hint.
_IT_HIATUS_END = re.compile(r"(?:logi|grafi|foni|nomi|eri|si|mi)[ae]$")


# The articles and prepositions that elide before a vowel, to their IPA when
# the letters alone cannot give it (l has no vowel); else "".
_IT_ELIDED = {"l": "l", "un": "", "dell": "", "all": "",
              "nell": "", "sull": "", "dall": "", "coll": "", "quell": "",
              "quest": "", "anch": "", "bell": "", "sant": "", "tutt": "",
              "senz": "", "nient": ""}


def italian_ipa(text: str, hint: str | None = None) -> str:
    """Standard Italian, broad. [hint] is the text with each word marked as a
    dictionary marks it (see the section header); it is used only if, with its
    accents removed, it is the text. Raises CannotRead for a letter Italian
    spelling does not use."""
    text = unicodedata.normalize("NFC", text.lower())
    for c in text:
        if c.isspace() or c in _IT_PUNCT or c in "'’":
            continue
        if not ("a" <= c <= "z") and c not in _IT_ACCENTS:
            raise CannotRead(f"not an Italian letter: {c!r}")
    words = [w for w in re.split(r"[\s\-–—]+", text) if w]
    hints = _it_hint_words(words, hint)
    out = []
    for k, raw in enumerate(words):
        out.append(_it_word(raw, hints[k] if hints else ""))
    return " ".join(w for w in out if w)


def _it_hint_words(words: list[str], hint: str | None) -> list[str]:
    """The hint's words if they are the text's words with stress marks, else
    none."""
    if not hint:
        return []
    hints = [w for w in re.split(r"[\s\-–—]+",
                                 unicodedata.normalize("NFC", hint.lower()))
             if w]
    if len(hints) != len(words) or any(
            _it_plain(h) != _it_plain(w) for h, w in zip(hints, words)):
        return []
    return hints


def _italian(text: str, hint: str | None) -> Transcription:
    ipa = italian_ipa(text, hint)
    words = [w for w in re.split(r"[\s\-–—]+",
                                 unicodedata.normalize("NFC", text.lower()))
             if w]
    fitted = not hint or bool(_it_hint_words(words, hint))
    return Transcription(text, ipa, fitted)


def _indonesian(text: str, hint: str | None) -> Transcription:
    ipa = indonesian_ipa(text, hint)
    fitted = True
    if hint:
        plain = lambda t: [w for w in re.split(  # noqa: E731
            r"[\s\-–—]+", unicodedata.normalize("NFC", t.lower())) if w]
        hw, tw = plain(hint), plain(text)
        fitted = len(hw) == len(tw) and all(
            _id_plain(a) == b for a, b in zip(hw, tw))
    return Transcription(text, ipa, fitted)


def _it_plain(word: str) -> str:
    """A word without its stress marks and punctuation, to compare a hint."""
    word = "".join(c for c in word if c not in _IT_PUNCT)
    return "".join(_IT_ACCENTS[c][0] if c in _IT_ACCENTS else c
                   for c in word)


def _it_word(raw: str, hint: str) -> str:
    # Elision: an article or preposition before an apostrophe (l'amico,
    # un'idea, dell'acqua) is read apart, unstressed, and the host word has
    # its own stress and openness; dov'è, cos'è, c'è are one word.
    head, apos, host = raw.partition("'") if "'" in raw else \
        raw.partition("’")
    if apos and host and head in _IT_ELIDED:
        h_head, _, h_host = hint.replace("’", "'").partition("'")
        tail = _it_word(host, h_host if h_head else "")
        front = _IT_ELIDED[head] if _IT_ELIDED[head] else \
            _it_word(head, "").replace("ˈ", "")
        if tail.startswith("ˈ") and front:
            return front[:-1] + "ˈ" + front[-1] + tail[1:]
        return front + tail
    word = "".join(c for c in raw if c not in _IT_PUNCT and c not in "'’")
    marked = "".join(c for c in hint if c not in _IT_PUNCT and c not in "'’")
    if not word:
        return ""
    plain = _it_plain(word)
    if plain in _IT_FIXED and not marked:
        return _IT_FIXED[plain]
    if not marked and plain in _IT_MARKS and \
            not any(c in _IT_ACCENTS for c in word):
        marked = _IT_MARKS[plain]
    # The letters, with each vowel's accent: the word's own, else the hint's.
    src = marked if marked and any(c in _IT_ACCENTS for c in marked) else word
    s = _it_plain(src)
    acc: dict[int, str] = {}        # index -> quality ('' for a, i, u)
    for i, c in enumerate(src):
        if c in _IT_ACCENTS:
            acc[i] = _IT_ACCENTS[c][1]
    # A word that is only a consonant, a glide and a vowel (`mio`, `zio`,
    # `dio`, `tua`) has its i or u as a syllable.
    if not acc and re.fullmatch(r"[^aeiouqgh][iu][aeiou]", s):
        acc[1] = ""
    syll: set[int] = set()          # an i or u that is a syllable, unstressed
    if not acc and len(s) > 5:
        if re.match(r"ri[aeiou]", s):
            syll.add(1)
        elif _IT_HIATUS_END.search(s):
            acc[len(s) - 2] = ""
    toks = _it_tokens(s, acc, syll)
    return _it_stress(toks, s, acc)


def _it_vowel(s: str, i: int) -> bool:
    return 0 <= i < len(s) and s[i] in "aeiou"


def _it_tokens(s: str, acc: dict[int, str],
               syll: set[int] = frozenset()) -> list[list]:
    """The word's sounds as [phoneme, kind, letter index]. Kind V is a
    syllable's vowel, v the second vowel of a diphthong (ai, au), G a glide
    and C a consonant."""
    n = len(s)
    toks: list[list] = []
    dz_at = {j for m in _IT_DZ.finditer(s) for j in range(m.start(), m.end())
             if s[j] == "z"}

    def add(ph: str, kind: str, idx: int) -> None:
        toks.append([ph, kind, idx])

    def after_vowel() -> bool:
        return bool(toks) and toks[-1][1] in ("V", "v", "G")

    def silent_i(j: int) -> bool:
        # The i of ci, gi, sci, gli before a vowel only marks the sound.
        return j < n and s[j] == "i" and _it_vowel(s, j + 1) and j not in acc

    i = 0
    while i < n:
        c = s[i]
        nx = s[i + 1] if i + 1 < n else ""
        dbl = nx == c and c in "bcdfgklmnprstvz"
        k = i + 2 if dbl else i + 1          # the letter after the sound
        kc = s[k] if k < n else ""
        if c in "aeiou":
            if c in "iu" and _it_vowel(s, i + 1) and i not in acc and \
                    i not in syll:
                add("j" if c == "i" else "w", "G", i)
            elif c + nx in _IT_FALLING and i + 1 not in acc and \
                    not _it_vowel(s, i + 2):
                add(c, "V", i)
                add("j" if nx == "i" else "w", "v", i + 1)
                i += 1
            else:
                add(c, "V", i)
        elif c == "h":
            pass
        elif c in "cg" and silent_i(k):
            soft = "tʃ" if c == "c" else "dʒ"
            if dbl:
                add("t" if c == "c" else "d", "C", i)
            add(soft, "C", i)
            i = k
        elif c in "cg" and kc in "ei":
            soft = "tʃ" if c == "c" else "dʒ"
            if dbl:
                add("t" if c == "c" else "d", "C", i)
            add(soft, "C", i)
            i = k - 1
        elif c in "cg":
            hard = "k" if c == "c" else "ɡ"
            if kc == "h":
                k += 1
            elif c == "g" and kc == "n" and not dbl:
                # gn: one long sound between vowels, `bagno`.
                if after_vowel():
                    add("ɲ", "C", i)
                add("ɲ", "C", i)
                i = k
                i += 1
                continue
            elif c == "g" and kc == "l" and not dbl and \
                    k + 1 < n and s[k + 1] == "i":
                # gli: ʎ, long between vowels; the i is silent before a vowel.
                if after_vowel():
                    add("ʎ", "C", i)
                add("ʎ", "C", i)
                i = k + 1 if silent_i(k + 1) else k
                i += 1
                continue
            add(hard, "C", i)
            if dbl:
                add(hard, "C", i)
            i = k - 1
        elif c == "q":
            add("k", "C", i)
        elif c == "s":
            if nx == "c" and s[i + 2:i + 3] in ("e", "i"):
                # sce, sci: one long ʃ between vowels; sci before a vowel
                # has a silent i.
                if after_vowel():
                    add("ʃ", "C", i)
                add("ʃ", "C", i)
                i += 1
                if silent_i(i + 1):
                    i += 1
            elif nx == "c" and s[i + 2:i + 3] == "h":
                add("s", "C", i)
                add("k", "C", i)
                i += 2
            elif dbl:
                add("s", "C", i)
                add("s", "C", i)
                i += 1
            elif i in _IT_S_VOICELESS.get(s, ()):
                add("s", "C", i)
            elif nx and nx in "bdglmnrv" or \
                    (after_vowel() and _it_vowel(s, i + 1)):
                add("z", "C", i)
            else:
                add("s", "C", i)
        elif c == "z":
            voiced = i in dz_at
            ph = "dz" if voiced else "ts"
            stop = "d" if voiced else "t"
            if dbl:
                add(stop, "C", i)
                i += 1
            elif after_vowel() and nx == "i" and _it_vowel(s, i + 2):
                add(stop, "C", i)        # -zione, -zia: long, `ɡrattsje`
            add(ph, "C", i)
        elif c in "bdfklmnprtv":
            add(c, "C", i)
            if dbl:
                add(c, "C", i)
                i += 1
        elif c in "jy":
            add("j", "G", i)
        elif c == "w":
            add("w", "G", i)
        elif c == "x":
            add("k", "C", i)
            add("s", "C", i)
        else:
            raise CannotRead(f"not an Italian letter: {c!r}")
        i += 1
    return toks


# Falling diphthongs, one syllable: ai ei oi au eu (the i or u is j or w).
_IT_FALLING = {"ai", "ei", "oi", "au", "eu"}
# Words of three syllables or more that end in one of these are stressed on
# the third to last syllable (measured on Wiktionary's Italian entries: each
# is right for 85 to 100 percent of the words, `-bile` and `-issimo` for all).
# Words of two syllables or more that end in -ai, -ei or -oi are stressed on
# that last syllable instead (vorrei, farai).
_IT_ANTEPENULT = ("bile", "bili", "ico", "ica", "ici", "iche", "ile",
                  "evole", "evoli", "issimo", "issima", "issimi", "issime",
                  "imo", "ono")
# The frequent words those suffixes get wrong: stressed on the second to
# last syllable.
_IT_PENULT = {"amico", "amica", "amici", "amiche", "nemico", "nemica",
              "nemici", "nemiche", "antico", "antica", "antici", "antiche",
              "fatica", "gentile", "sottile", "civile", "aprile", "fucile"}
# A stressed e or o is closed unless the word's end says otherwise: these
# are the endings (after the stressed vowel) measured to be open in at least
# 90 percent of the words, and e after j and o after w. About two thirds of
# the stressed e and three quarters of the stressed o of Wiktionary's entries
# come out right; the rest need a hint or a line in _IT_MARKS.
_IT_OPEN_E = re.compile(r"(ll[aeio]|nz[ae]|bbe|ic[oaei]|iche)$")
_IT_OPEN_O = re.compile(r"(ri[oa]|ic[oaei]|iche|cco|ma)$")


def _it_pick_stress(toks: list[list], s: str, acc: dict[int, str]) -> int:
    """The index in [toks] of the stressed vowel."""
    nuclei = [k for k, t in enumerate(toks) if t[1] == "V"]
    for k in nuclei:
        if toks[k][2] in acc:
            return k
    if not acc and len(nuclei) > 1 and toks[-1][1] == "v" and \
            toks[-2][1] == "V" and s.endswith(("ai", "ei", "oi")):
        return nuclei[-1]       # vorrei, farai: 98 percent of the -ai, -oi
    if len(nuclei) > 2 and s not in _IT_PENULT and \
            s.endswith(_IT_ANTEPENULT):
        return nuclei[-3]
    return nuclei[-2] if len(nuclei) > 1 else nuclei[-1]


def _it_stress(toks: list[list], s: str, acc: dict[int, str]) -> str:
    nuclei = [k for k, t in enumerate(toks) if t[1] == "V"]
    if not nuclei:
        raise CannotRead(f"no vowel to read: {s!r}")
    stressed = _it_pick_stress(toks, s, acc)
    for k in nuclei:
        t = toks[k]
        if t[0] in "eo":
            if t[2] in acc and acc[t[2]]:
                t[0] = acc[t[2]]
            elif k == stressed and not acc:
                glide = toks[k - 1][0] if k and toks[k - 1][1] == "G" else ""
                t[0] = _it_openness(s, t[0], t[2], glide)
    if len(nuclei) < 2:
        return "".join(t[0] for t in toks)
    # The mark goes before the stressed syllable's onset: a glide, then the
    # consonants that can begin a syllable (a single one, or a stop with l or
    # r after it; an s closes the syllable before it, as Wiktionary divides
    # `stuˈdɛn.te`, `mos.ˈtra.to`), a doubled one split between the two.
    pos = stressed
    if pos > 0 and toks[pos - 1][1] == "G":
        pos -= 1
    if pos > 0 and toks[pos - 1][1] == "C":
        pos -= 1
        while pos > 0 and toks[pos - 1][1] == "C" and \
                _it_joins(toks[pos - 1][0], toks[pos][0]):
            pos -= 1
    if not any(t[1] in ("V", "v") for t in toks[:pos]):
        pos = 0             # a word's first s and consonant: `ˈskuzi`
    out = [t[0] for t in toks]
    out.insert(pos, "ˈ")
    return "".join(out)


def _it_joins(first: str, second: str) -> bool:
    """Whether [first] and [second], two consonants before a vowel, begin
    the same syllable."""
    if first == second:
        return False
    return first in _IT_STOPS and second in ("l", "r")


def _it_openness(s: str, vowel: str, idx: int, glide: str) -> str:
    rest = s[idx + 1:]
    if vowel == "e":
        if glide == "j" or _IT_OPEN_E.search(rest):
            return "ɛ"
    elif glide == "w" or _IT_OPEN_O.search(rest):
        return "ɔ"
    return vowel


# --- German ------------------------------------------------------------------

# Standard German (Hochdeutsch, de-DE), broad, as the decks write it: ˈ before
# the stressed syllable of a word of two syllables or more, ː for a long
# vowel, ç and x for ch, ʃ for sch and for initial sp and st, ts for z and
# tz, v for w, f for v and ph, ʁ for r (the uvular sound, as Wiktionary's
# phonemic forms and the first cards write it) and ɐ̯ for r after a long
# vowel or a diphthong before a consonant or the end (hiːɐ̯, aber ʁ after a
# short one: ˈɡaʁtən), ɐ for the unstressed ending -er, ŋ for ng and nk, ɛː
# for a long ä, final-obstruent devoicing (b d g to p t k at the end of a
# syllable: ɡuːt, ʊnt, ɡɪpt), ə for the unstressed -e, -en, -el, -em, -es,
# written with the schwa (ˈɡuːtən, never a syllabic n), aɪ for ei, ɔɪ for eu
# and äu, aʊ for au. The glottal stop that begins a vowel is not written, nor
# is secondary stress, nor the non-syllabic mark under the second part of a
# diphthong.
#
# What the letters show: the consonants, the vowels and the diphthongs, the
# length of a vowel before one consonant or before two or more (Tag, Wasser;
# Rad against Stadt), a silent h or a doubled vowel or ie for length, and the
# default stress on the first syllable of a word that has no prefix. What
# they do not show, and German spelling leaves to the reader's lexicon:
#  - stress in loan words and in compounds (Computer, Restaurant, Hotel), and
#    the few native words with an unstressed first syllable;
#  - the length of a vowel before ch or before a cluster that is not one
#    (Mädchen, Sprache, Sache);
#  - words whose h is said (Alkohol, Uhu) and the glide of -ie (Familie);
#  - schwa deletion (the speaker says -n, -l without a vowel; the engine
#    writes ən, əl) and which unstressed e in the middle of a word is a schwa;
#  - whether ng is ŋ or n+ɡ, and v in native against foreign words.
# The engine settles the stress and the length in these ways, and no more:
#  1. a *hint*: the text with its words marked as a dictionary marks them. An
#     acute on a vowel (á é í ó ú, or ä ö ü followed by U+0301) marks the
#     stressed one (`Banáne`), a colon after a vowel marks it long (`Mä:dchen`,
#     `Spra:che`) and a caret after a vowel marks it short (`Mo^nd` if a word
#     the rules read long is short). Only the marked vowels change. A hint is
#     used only if, with its marks removed, it is the text. A bar starts the
#     next part of a compound (`Fahr|ra:d`): each part is read as a word;
#  2. endings and prefixes that fix the stress: the unstressed prefixes be-
#     ge- er- ver- zer- ent- emp- miss- (the stress goes to the stem, and the
#     prefix is read apart, `verstehen` fɛɐ̯ˈʃteːən); -ieren verbs, -ier,
#     -ei, -ie, -tion, -ität, -ur, -ent (Student), which carry the stress
#     themselves; the separable and other prefixes zurück-, zusammen-,
#     her-/hin- with a second prefix, and da-/wo- compounds (damit, wofür),
#     which take it on their second part; every other separable prefix (an-
#     auf- aus- ein- mit- vor- zu- ab- nach- her- hin- weg-) begins the word
#     and so takes the default stress;
#  3. _DE_MARKS, a short table of very frequent words that follow no rule,
#     read as a hint is (short vowels before one consonant: und, mit, bis,
#     das, es, in, man; the loan words of the first decks);
#  4. otherwise the first syllable, long before a single consonant and
#     short before two or more (a stop and l or r count as one).
# A card whose broad `ipa` the engine misreads is given a hint.
# Measured on 208 everyday words picked by hand and read from en.wiktionary on
# 2026-11-28 (not a random sample): 182 are read as one of the forms the
# entry lists, once its syllable dots, secondary stress, glottal stops and
# non-syllabic marks are left out (many of the 208 are in _DE_MARKS, whose
# entries were read from the same pages). The rest are the limits above: loan
# word stress and sounds (Computer, Restaurant, Banane, Familie, November,
# Toilette, Chef, Handy, Ferien), the length of Mond, Sprache, Bücher and of
# the vowel of a compound's second part not listed in _DE_MARKS (Telefon,
# Wochenende), the ɐ̯ that Wiktionary writes after a short vowel before r
# (Schmerzen), and ʁ against χ and ɐ in its narrow forms.
#
# Sources: Wikipedia "Standard German phonology"; Wiktionary "Appendix:German
# pronunciation" and its entries' pronunciations.
_DE_VOWELS = "aeiouäöüy"
_DE_PUNCT = set(".,?!;:\"“”«»()…-–—")
_DE_STOPS = "pbtdkɡf"
# Words that no rule reads, as a hint marks them (see the section header).
_DE_MARKS = {
    "und": "u^nd", "mit": "mi^t", "bis": "bi^s",
    "das": "da^s", "es": "e^s", "in": "i^n", "man": "ma^n", "bin": "bi^n",
    "hat": "ha^t", "an": "a^n", "am": "a^m", "um": "u^m", "ab": "a^b",
    "ob": "o^b", "von": "vo^n", "vom": "vo^m", "zum": "zu^m",
    "was": "wa^s", "ins": "i^ns", "hin": "hi^n",
    "des": "de^s", "kaffee": "kaffeé", "hallo": "halló:", "hotel": "hoté^l",
    "kino": "kíno:", "mädchen": "mä:dchen", "damit": "damí^t",
    # Length before r and a consonant, and the long vowel of a compound's
    # second part, which the letters do not show.
    "arzt": "a:rzt", "urlaub": "u:rlaub", "erste": "e:rste",
    "geburtstag": "gebú:rtstag", "fahrrad": "fahr|ra:d",
    "montag": "mo:ntag", "nachmittag": "na:chmittag",
    "vormittag": "vo:rmittag", "bahnhof": "bahnho:f",
    "flughafen": "flu:gha:fen", "flugzeug": "flu:gzeug",
    "schlafzimmer": "schla:fzimmer", "handtuch": "hand|tu:ch",
    "erdbeere": "e:rdbeere", "erdgeschoss": "e:rdgeschoss",
    "vielleicht": "vie^lléicht", "vierzig": "vie^rzig", "obst": "o:bst",
    "brötchen": "brö:tchen", "nämlich": "nä:mlich",
    # Loan words and others with lexical stress or length.
    "natürlich": "natü\u0301:rlich", "apotheke": "apothé:ke",
    "kartoffel": "kartóffel", "tomate": "tomáte", "salat": "salát",
    "marmelade": "marmeláde", "gitarre": "gitárre", "minute": "minúte",
    "januar": "ja^nua:r", "februar": "fe:brua:r", "april": "aprí^l",
    "oktober": "október", "dezember": "dezémber",
}
# Whole-word forms for words the stress and length tables cannot give: loan
# words with sounds of their own and a few exceptions. Each is the first form
# that the word's entry on en.wiktionary lists (read 2026-11-28), in the
# engine's conventions: ʁ for r, ɡ, and no secondary stress, glottal stop,
# syllable dot or non-syllabic mark. A hint on the text beats an entry here.
_DE_RESPELL = {
    "handy": "ˈhɛndi", "chef": "ʃɛf", "ferien": "ˈfeːʁiən",
    "china": "ˈçiːna", "chance": "ˈʃãːsə", "computer": "kɔmˈpjuːtɐ",
    "restaurant": "ʁɛstoˈʁãː", "familie": "faˈmiːliə",
    "banane": "baˈnaːnə", "telefon": "teːləˈfoːn",
    "november": "noˈvɛmbɐ", "museum": "muˈzeːʊm", "toilette": "toaˈlɛtə",
    "job": "dʒɔp", "team": "tiːm", "sport": "ʃpɔʁt", "pizza": "ˈpɪtsa",
    "tee": "teː", "taxi": "ˈtaksi", "bus": "bʊs", "foto": "ˈfoːto",
    "familien": "faˈmiːliən",
}
# The names of the letters, for a letter and a word (S-Bahn, U-Bahn): the
# first form of each letter's entry on en.wiktionary, glottal stop left out.
_DE_LETTER_NAMES = {
    "a": "aː", "b": "beː", "c": "tseː", "d": "deː", "e": "eː", "f": "ɛf",
    "g": "ɡeː", "h": "haː", "i": "iː", "j": "jɔt", "k": "kaː", "l": "ɛl",
    "m": "ɛm", "n": "ɛn", "o": "oː", "p": "peː", "q": "kuː", "r": "ɛʁ",
    "s": "ɛs", "t": "teː", "u": "uː", "v": "faʊ", "w": "veː", "x": "ɪks",
    "y": "ʏpsilɔn", "z": "tsɛt",
}
# Prefixes read apart and never stressed: letters, then the phonemes.
_DE_PREFIXES = (("miss", "mɪs"), ("emp", "ɛmp"), ("ent", "ɛnt"),
                ("zer", "tsɛɐ̯"), ("ver", "fɛɐ̯"), ("be", "bə"),
                ("ge", "ɡə"), ("er", "ɛɐ̯"))
# The stress goes on the second part: the letter index where it begins.
_DE_SECOND = re.compile(
    r"^(?:(?:her|hin)(?=aus|ein|auf|ab|an|um|unter|über|vor|zu|durch)|"
    r"(?:da|dar|wo|wor)(?=(?:bei|mit|von|zu|für|gegen|nach|auf|an|in|um|"
    r"über|aus|vor|her|hin|runter)$)|zu(?=rück|sammen|erst|letzt|gleich|"
    r"mindest|nächst))")
# A word ending in one of these has its stress on the letter group that
# matches, the named group `at` (the first letter of the stressed vowel).
_DE_END_STRESS = re.compile(
    r"(?:(?P<a>i)er(?:en|e|st|t|te|ten)?$|(?P<c>e)i(?:en)?$|"
    r"(?:g|ph|krat|nom)(?P<d>i)e$|ti(?P<e>o)n(?:en)?$|it(?P<f>ä)t(?:en)?$|"
    r"(?P<g>u)r$|(?<=[b-df-hj-np-tv-z])(?P<h>e)nt(?:en|in|innen)?$)")
# An h before a vowel after zu-, da- or wo- at the start is said (zuhören,
# daher, wohin); every other h after a vowel is silent.
_DE_H_SAID = re.compile(r"^(?:zu|da|wo)h[aeiouäöü]")
# -sam is long (langsam), as the rule would not say.
_DE_SEPARABLE = ("an", "ab", "auf", "aus", "ein", "mit", "vor", "zu", "nach",
                 "her", "hin", "weg", "zurück", "um", "bei")
_DE_LONG_SAM = re.compile(r"sa(?=m(?:e|en|er|es|em)?$)")
# -tag is long (Freitag, Mittag): the a of the second part.
_DE_LONG_TAG = re.compile(r"(?<=..)ta(?=g(?:e|en|es|s)?$)")
_DE_NO_FRONT = "aou"


@dataclass
class _DeTok:
    ph: str                 # the phoneme(s)
    kind: str               # V nucleus, C consonant
    start: int              # letter span in the word
    end: int
    weight: int = 1         # consonant: letters, for the length before it
    vowel: str = ""         # plain vowel letter whose quality the rules give
    long: bool = False
    fixed: bool = False     # a diphthong, ie, or a prefix: ph is final
    src: str = ""
    r: bool = False         # the letter r
    sp: bool = False        # the sch of an initial sp or st
    ch: bool = False        # the letters ch


def german_ipa(text: str, hint: str | None = None) -> str:
    """Standard German, broad. [hint] is the text with each word marked as a
    dictionary marks it (see the section header): an acute on the stressed
    vowel, a colon after a long vowel, a caret after a short one; it is used
    only if, with its marks removed, it is the text. The limits are the
    section header's: loan word stress, the length of a vowel before ch or
    an odd cluster, schwa deletion, and the words whose h or ie is read
    otherwise. Raises CannotRead for a letter German spelling does not use."""
    text = unicodedata.normalize("NFC", text.lower())
    for c in text:
        if c.isspace() or c in _DE_PUNCT or c in "'’":
            continue
        if not ("a" <= c <= "z") and c not in "äöüßé":
            raise CannotRead(f"not a German letter: {c!r}")
    if re.search(r"(?<!\w)[a-z]-\w", text):
        # A letter and a word (S-Bahn): the letter's name, then the word.
        toks = text.split()
        hs = hint.split() if hint else []
        if len(hs) != len(toks):
            hs = [""] * len(toks)
        return " ".join(w for w in (
            _de_letter_compound(t, h) for t, h in zip(toks, hs)) if w)
    words = [w for w in re.split(r"[\s\-–—]+", text) if w]
    plain = [w.replace("é", "e") for w in words]
    hints = _de_hint_words(plain, hint)
    out = []
    for k, raw in enumerate(words):
        h = hints[k] if hints else ""
        if not h and "é" in raw:
            h = raw.replace("é", "é:")      # é is stressed and long (Café)
        out.append(_de_word(plain[k], h))
    return " ".join(w for w in out if w)


def _de_letter_compound(tok: str, hint: str = "") -> str:
    """[tok] (a word of the text, a hint word for it) with its surrounding
    punctuation left out; a letter, a hyphen and a word is read by the
    letter's name and then the word (hint for the word, if it fits)."""
    strip = "".join(_DE_PUNCT - {"-"}) + "'’"
    tok = tok.strip(strip)
    head, sep, rest = tok.partition("-")
    if not (sep and len(head) == 1 and "a" <= head <= "z" and rest):
        return german_ipa(tok, hint.strip(strip) or None)
    if head not in _DE_LETTER_NAMES:
        raise CannotRead(f"no letter name for: {head!r}")
    h = hint.strip(strip).partition("-")[2]
    return "ˈ" + _DE_LETTER_NAMES[head] + german_ipa(rest, h or None)


def _de_marks(hint: str) -> tuple[str, int | None, dict[int, str],
                                  set[int]]:
    """A hint word's letters, the index of its stressed vowel, the marks of
    length by letter index ("L" long, "S" short) and the letter indices where
    a compound's next part begins (a bar, `Fahr|rad`)."""
    letters: list[str] = []
    stress: int | None = None
    marks: dict[int, str] = {}
    bounds: set[int] = set()
    for c in unicodedata.normalize("NFD", hint.lower()):
        if c == "|" and letters:
            bounds.add(len(letters))
        elif c == "̈" and letters:
            letters[-1] = unicodedata.normalize("NFC", letters[-1] + c)
        elif c == "́" and letters:
            stress = len(letters) - 1
        elif c in ":^" and letters and letters[-1] in _DE_VOWELS:
            marks[len(letters) - 1] = "L" if c == ":" else "S"
        elif c in _DE_PUNCT or c in "'’":
            continue
        else:
            letters.append(c)
    return "".join(letters), stress, marks, bounds


def _de_clean(word: str) -> str:
    return "".join(c for c in word if c not in _DE_PUNCT and c not in "'’")


def _de_hint_words(words: list[str], hint: str | None) -> list[str]:
    """The hint's words if they are the text's words with marks, else none."""
    if not hint:
        return []
    hints = [w for w in re.split(r"[\s\-–—]+",
                                 unicodedata.normalize("NFC", hint.lower()))
             if w]
    if len(hints) != len(words) or any(
            _de_marks(h)[0] != _de_clean(w) for h, w in zip(hints, words)):
        return []
    return hints


def _german(text: str, hint: str | None) -> Transcription:
    ipa = german_ipa(text, hint)
    words = [w for w in re.split(r"[\s\-–—]+",
                                 unicodedata.normalize("NFC", text.lower()))
             if w]
    fitted = not hint or bool(_de_hint_words(words, hint))
    return Transcription(text, ipa, fitted)


def _de_is_vowel(s: str, i: int) -> bool:
    return 0 <= i < len(s) and s[i] in _DE_VOWELS


def _de_prefix(word: str) -> tuple[int, str]:
    """The length and phonemes of the unstressed prefix [word] begins with,
    or (0, "")."""
    if word == "berlin":
        return 3, "bɛɐ̯"
    for letters, ph in _DE_PREFIXES:
        if not word.startswith(letters):
            continue
        rest = word[len(letters):]
        nuclei = len(re.findall(r"[aeiouäöüy]+", rest))
        if not nuclei:
            continue
        if letters in ("be", "ge") and rest[0] in "iue":
            continue            # a diphthong or ee: geil, beuge, Beere
        if letters == "be" and rest[0] == "r" and len(rest) > 1 and \
                rest[1] not in _DE_VOWELS:
            continue            # Berg, Bernd
        if letters == "er" and re.match(r"d[^aeiouäöüy]", rest):
            continue            # Erdbeere, Erdgeschoss
        if letters == "miss" and rest[0] in _DE_VOWELS:
            continue
        # A stem that only looks like a prefix: geben, gehen, Erde, gerne.
        if nuclei == 1 and re.fullmatch(
                r"[^aeiouäöüy]*e(?:[nrlsm]|rn|rm|rs|ns|ls)?", rest):
            continue
        return len(letters), ph
    return 0, ""


def _de_prefix_toks(ph: str, n: int) -> list[_DeTok]:
    """The tokens of a prefix: its consonants and its one vowel."""
    toks: list[_DeTok] = []
    for m in re.finditer(r"(ɛɐ̯|ɛ|ə|ɪ)|(.)", ph):
        if m.group(1):
            toks.append(_DeTok(m.group(1), "V", 0, n, fixed=True))
        else:
            toks.append(_DeTok(m.group(2), "C", 0, n))
    return toks


def _de_tokens(s: str, base: int, initial: bool) -> list[_DeTok]:
    """The sounds of [s], the word from letter index [base] on. [initial]:
    whether [s] begins a word or the part after a prefix."""
    n = len(s)
    toks: list[_DeTok] = []

    def add(ph: str, kind: str, i: int, j: int, **kw) -> _DeTok:
        t = _DeTok(ph, kind, base + i, base + j, src=s[i:j], **kw)
        toks.append(t)
        return t

    def vowel_at(i: int) -> bool:
        return i < n and s[i] in _DE_VOWELS

    i = 0
    while i < n:
        c = s[i]
        two = s[i:i + 2]
        if c in _DE_VOWELS:
            if c == "y" and i == 0 and vowel_at(1):
                add("j", "C", i, i + 1)
                i += 1
                continue
            if c == "i" and s[i:i + 2] == "ig" and (
                    i + 2 == n or re.match(r"(?:keit|lich)", s[i + 2:])):
                add("ɪ", "V", i, i + 1, fixed=True)
                add("ç", "C", i + 1, i + 2, weight=1)
                i += 2
                continue
            if two in ("ei", "ai", "ey", "ay"):
                t = add("aɪ", "V", i, i + 2, fixed=True)
                j = i + 2
            elif two in ("eu", "äu"):
                t = add("ɔɪ", "V", i, i + 2, fixed=True)
                j = i + 2
            elif two == "au":
                t = add("aʊ", "V", i, i + 2, fixed=True)
                j = i + 2
            elif two == "ie":
                t = add("iː", "V", i, i + 2, fixed=True, long=True)
                j = i + 2
            elif two in ("aa", "ee", "oo"):
                t = add(c, "V", i, i + 2, vowel=c, long=True)
                j = i + 2
            else:
                t = add(c, "V", i, i + 1, vowel="ü" if c == "y" else c)
                j = i + 1
            # An h after a vowel is silent and makes a plain vowel long.
            if j < n and s[j] == "h" and not (
                    base == 0 and j == 2 and _DE_H_SAID.match(s)):
                if not t.fixed or t.ph == "iː":
                    t.long = True
                t.end += 1
                j += 1
            i = j
            continue
        nx = s[i + 1] if i + 1 < n else ""
        # Letter groups of consonants, longest first.
        if s[i:i + 4] == "tsch":
            add("tʃ", "C", i, i + 4, weight=2)
            i += 4
        elif s[i:i + 4] == "tion" and i > 0:
            add("tsj", "C", i, i + 2)
            add("oː", "V", i + 2, i + 3, fixed=True, long=True)
            i += 3
        elif s[i:i + 3] == "sch":
            add("ʃ", "C", i, i + 3, weight=2)
            i += 3
        elif s[i:i + 3] == "chs":
            add("k", "C", i, i + 2, weight=2)
            add("s", "C", i + 2, i + 3)
            i += 3
        elif two == "ch":
            back = bool(toks) and toks[-1].kind == "V" and (
                (toks[-1].vowel != "" and toks[-1].vowel in _DE_NO_FRONT)
                or toks[-1].ph == "aʊ")
            if i == 0 and initial and not toks:
                ph = "k" if s[i + 2:i + 3] in ("a", "o", "u", "l", "r") \
                    else "ç"
            else:
                ph = "x" if back else "ç"
            add(ph, "C", i, i + 2, weight=2, ch=True)
            i += 2
        elif two == "ck":
            add("k", "C", i, i + 2, weight=2)
            i += 2
        elif two == "tz":
            add("ts", "C", i, i + 2, weight=2)
            i += 2
        elif two == "pf":
            add("pf", "C", i, i + 2, weight=2)
            i += 2
        elif two == "ph":
            add("f", "C", i, i + 2)
            i += 2
        elif two == "th":
            add("t", "C", i, i + 2)
            i += 2
        elif two == "dt":
            add("t", "C", i, i + 2, weight=2)
            i += 2
        elif c == "q":
            if nx == "u":
                add("kv", "C", i, i + 2, weight=2)
                i += 2
            else:
                add("k", "C", i, i + 1)
                i += 1
        elif c == "n" and nx in ("g", "k") and (
                s[:i + 1] in _DE_SEPARABLE and (
                    nx == "k" or s[:i + 1] == "ein" or
                    s[i + 2:i + 3] == "e")):
            add("n", "C", i, i + 1)
            i += 1
        elif c == "n" and nx == "g":
            add("ŋ", "C", i, i + 2, weight=2)
            i += 2
        elif c == "n" and nx == "k":
            add("ŋ", "C", i, i + 1)
            i += 1
        elif c == "s":
            if nx == "s":
                add("s", "C", i, i + 2, weight=2)
                i += 2
            elif nx in ("p", "t") and (i == 0 and initial or
                                       s[:i] in _DE_SEPARABLE):
                add("ʃ", "C", i, i + 1, sp=True)
                i += 1
            elif i == 1 and initial and s[0] == "p":
                add("s", "C", i, i + 1)         # Psalm, Psychologe
                i += 1
            elif vowel_at(i + 1):
                add("z", "C", i, i + 1)
                i += 1
            else:
                add("s", "C", i, i + 1)
                i += 1
        elif c == "ß":
            add("s", "C", i, i + 1)
            i += 1
        elif c == "z":
            j = i + 2 if nx == "z" else i + 1
            add("ts", "C", i, j, weight=j - i)
            i = j
        elif c == "x":
            add("ks", "C", i, i + 1, weight=2)
            i += 1
        elif c == "c":
            ph = "ts" if nx in ("e", "i", "ä", "ö", "ü", "y") else "k"
            add(ph, "C", i, i + 1)
            i += 1
        elif c == "v":
            if i == 0 or not vowel_at(i + 1):
                add("f", "C", i, i + 1)
            else:
                add("v", "C", i, i + 1)
            i += 1
        elif c == "w":
            add("v", "C", i, i + 1)
            i += 1
        elif c == "j":
            add("j", "C", i, i + 1)
            i += 1
        elif c == "h":
            add("h", "C", i, i + 1)
            i += 1
        elif c == "r":
            j = i + 2 if nx == "r" else i + 1
            add("ʁ", "C", i, j, weight=j - i, r=True)
            i = j
        elif c in "bdfgklmnpt":
            ph = "ɡ" if c == "g" else c
            j = i + 2 if nx == c else i + 1
            add(ph, "C", i, j, weight=j - i)
            i = j
        else:
            raise CannotRead(f"not a German letter: {c!r}")
    return toks


def _de_joins(a: _DeTok, b: _DeTok) -> bool:
    """Whether [a] and [b], two consonants before a vowel, begin the same
    syllable: a stop or f and then l or r, ʃ and then p t l m n v or r
    (schlafen, sprechen, Schwester), or ts and v (zwanzig)."""
    if a.kind != "C" or b.kind != "C":
        return False
    if a.ph == "ʃ":
        return b.ph in ("p", "t", "l", "m", "n", "v") or b.r
    if a.ph == "ts":
        return b.ph == "v"
    return a.ph in _DE_STOPS and (b.ph == "l" or b.r)


def _de_cluster(toks: list[_DeTok], k: int) -> list[_DeTok]:
    """The consonants after the nucleus at [k], up to the next one."""
    out = []
    j = k + 1
    while j < len(toks) and toks[j].kind == "C":
        out.append(toks[j])
        j += 1
    return out


def _de_onset_only(cluster: list[_DeTok]) -> bool:
    """Whether the whole cluster, followed by a vowel, begins a syllable."""
    return len(cluster) > 1 and all(
        _de_joins(a, b) for a, b in zip(cluster, cluster[1:]))


def _de_pick_stress(word: str, toks: list[_DeTok], off: int, k0: int,
                    hint_at: int | None) -> int:
    """The index in [toks] of the stressed nucleus; [off] is the length of
    the prefix, [k0] the index of the first token after it."""
    nuclei = [k for k, t in enumerate(toks) if t.kind == "V"]

    def at(pos: int) -> int | None:
        for k in nuclei:
            if toks[k].end > pos:
                return k
        return None

    if hint_at is not None and at(hint_at) is not None:
        return at(hint_at)  # type: ignore[return-value]
    m = _DE_SECOND.match(word)
    if m and m.end() < len(word):
        k = at(m.end())
        if k is not None:
            return k
    m = _DE_END_STRESS.search(word)
    if m and len(nuclei) > 1:
        group = next(g for g, v in m.groupdict().items() if v)
        k = at(m.start(group))
        if k is not None and (off == 0 or toks[k].start >= off):
            return k
    after = [k for k in nuclei if k >= k0]
    return after[0] if after else nuclei[0]


def _de_word(raw: str, hint: str) -> str:
    word = _de_clean(raw)
    if not word:
        return ""
    if not hint:
        if word in _DE_RESPELL:
            return _DE_RESPELL[word]
        if word.endswith("s") and word[:-1] in _DE_RESPELL:
            return _DE_RESPELL[word[:-1]] + "s"     # Fotos, Jobs
    stress_at: int | None = None
    marks: dict[int, str] = {}
    bounds: set[int] = set()
    if hint:
        _, stress_at, marks, bounds = _de_marks(hint)
    elif word in _DE_MARKS:
        _, stress_at, marks, bounds = _de_marks(_DE_MARKS[word])
    n_pre, pre_ph = _de_prefix(word)
    if n_pre and stress_at is not None and stress_at < n_pre:
        n_pre, pre_ph = 0, ""       # a hint that stresses the prefix
    toks = _de_prefix_toks(pre_ph, n_pre) if n_pre else []
    k0 = len(toks)
    edges = [n_pre] + sorted(b for b in bounds if n_pre < b < len(word)) + [
        len(word)]
    for a, b in zip(edges, edges[1:]):
        toks += _de_tokens(word[a:b], a, True)
    return _de_resolve(word, toks, n_pre, k0, stress_at, marks)


def _de_resolve(word: str, toks: list[_DeTok], n_pre: int, k0: int,
                stress_at: int | None, marks: dict[int, str]) -> str:
    nuclei = [k for k, t in enumerate(toks) if t.kind == "V"]
    if not nuclei:
        raise CannotRead(f"no vowel to read: {word!r}")
    stressed = _de_pick_stress(word, toks, n_pre, k0, stress_at)
    sam = {m.start() + 1 for m in _DE_LONG_SAM.finditer(word)}
    sam |= {m.start() + 1 for m in _DE_LONG_TAG.finditer(word)}
    for k in nuclei:
        t = toks[k]
        mark = next((marks[j] for j in range(t.start, t.end) if j in marks),
                    None)
        if t.fixed:
            if t.ph == "iː" and mark == "S":
                t.ph = "ɪ" if k == stressed else "i"     # vierzig, vielleicht
            continue
        cl = _de_cluster(toks, k)
        has_next = k + 1 + len(cl) < len(toks)
        onset_only = bool(cl) and has_next and _de_onset_only(cl)
        # The consonants that close the syllable; the last one of a cluster
        # before a vowel begins the next.
        coda = [] if onset_only or (
            len(cl) == 1 and has_next and (
                cl[0].weight == 1 or cl[0].ph in ("ʃ", "ç", "x", "tʃ"))
        ) else (
            cl[:-1] if has_next and len(cl) > 1 else cl)
        if not cl:
            w = 0
        elif onset_only:
            w = 1
        elif has_next and len(cl) == 1:
            w = cl[0].weight
        else:
            w = sum(c.weight for c in cl)
        if t.vowel == "u" and len(cl) == 1 and cl[0].ch:
            w = 1               # Buch, Tuch, Kuchen
        if mark == "L":
            t.long = True
        elif mark == "S":
            t.long = False
        elif t.start in sam:
            t.long = True
        elif k == stressed and not t.long:
            t.long = w < 2
        v = t.vowel
        if k == stressed or t.long or mark:
            t.ph = _DE_LONG[v] if t.long else _DE_SHORT[v]
            continue
        if v == "e" and k > stressed:
            if coda and coda[0].r:
                t.ph = "ɐ"          # unstressed er before a consonant or end
                coda[0].ph = ""
                coda[0].r = False
                continue
            if re.fullmatch(r"[lmnstdh]{0,2}", "".join(c.src for c in coda)):
                t.ph = "ə"
                continue
        elif v == "e" and k != nuclei[0] and not coda:
            t.ph = "ə"              # the e of Telefon, Bäckerei
            continue
        # Any other unstressed short vowel: the tense one when the syllable
        # is open and the vowel final, before a vowel or before the stress,
        # else the lax one.
        tense = not coda and (k < stressed or not cl or v == "i")
        t.ph = _DE_TENSE[v] if tense else _DE_SHORT[v]
    _de_consonants(toks)
    return _de_join(toks, stressed, len(nuclei))


_DE_LONG = {"a": "aː", "e": "eː", "i": "iː", "o": "oː", "u": "uː",
            "ä": "ɛː", "ö": "øː", "ü": "yː"}
_DE_SHORT = {"a": "a", "e": "ɛ", "i": "ɪ", "o": "ɔ", "u": "ʊ",
             "ä": "ɛ", "ö": "œ", "ü": "ʏ"}
_DE_TENSE = {"a": "a", "e": "e", "i": "i", "o": "o", "u": "u",
             "ä": "ɛ", "ö": "ø", "ü": "y"}


def _de_consonants(toks: list[_DeTok]) -> None:
    """Resolve r and the voicing of b, d, g in place."""
    for j, t in enumerate(toks):
        if t.kind != "C":
            continue
        prev = toks[j - 1] if j else None
        nxt = toks[j + 1] if j + 1 < len(toks) else None
        if t.r:
            if nxt is not None and nxt.kind == "V":
                t.ph = "ʁ"
            elif prev is not None and prev.kind == "V" and (
                    prev.ph.endswith("ː") or prev.ph in ("aɪ", "aʊ", "ɔɪ")):
                t.ph = "ɐ̯"
            else:
                t.ph = "ʁ"
        elif t.ph in ("b", "d", "ɡ"):
            onset = nxt is not None and nxt.kind == "C" and (
                nxt.ph == "l" or nxt.r or (j == 0 and nxt.ph == "n")
            ) and j + 2 < len(toks) and toks[j + 2].kind == "V"
            if nxt is None or (nxt.kind == "C" and not onset):
                t.ph = {"b": "p", "d": "t", "ɡ": "k"}[t.ph]


def _de_join(toks: list[_DeTok], stressed: int, n_nuclei: int) -> str:
    out = [t.ph for t in toks]
    if n_nuclei < 2:
        return "".join(out)
    pos = stressed
    if pos > 0 and toks[pos - 1].kind == "C":
        pos -= 1
        while pos > 0 and _de_joins(toks[pos - 1], toks[pos]):
            pos -= 1
    if all(t.kind == "C" for t in toks[:pos]):
        pos = 0             # the whole initial cluster is the onset: Kneipe
    out.insert(pos, "ˈ")
    return "".join(out)


# --- Russian -----------------------------------------------------------------

# Standard Russian (the Moscow norm), broad, as the decks write it: ˈ before
# the stressed syllable of a word of two syllables or more (none on a word of
# one), ʲ after a palatalised consonant, ɨ for ы, ʂ ʐ for ш ж, tɕ for ч, ɕː for
# щ, ts for ц, x for х, ɡ for г, j for й and for the glide before е ё ю я at
# the start of a word or after a vowel or a sign, and the reduced vowels of
# unstressed syllables: ɐ for о and а just before the stress or at the start
# of a word, ə for them elsewhere, ɪ for и, е and я (and for а after ч щ),
# ʊ for у and ю. The reading is the decks' transliteration, not a standard:
# BGN/PCGN's letters (ё yo, ж zh, х kh, ц ts, ч ch, ш sh, щ shch, ы y, э e,
# й y, ю yu, я ya) with these choices, each read off the cards already in
# decks/ru and kept: a soft or hard sign is written ' at the end of a word
# and before a vowel and left out before a consonant (ochen', bolshoye,
# skolko); е is ye at the start of a word and after а о у ы э ю я ё й or a
# sign but e after a consonant, и or е (dobroye, svidanie, medlennee); -ый is
# y (dobry); capitals stay capitals; the stress mark is never written.
#
# Sources: Wikipedia, "Russian phonology" (vowel reduction by position and
# by the consonant before; palatalisation; final devoicing and voicing
# assimilation, в excepted; the silent consonants of стн, вств, лнц, рдц; сч
# and зч as ɕː; long consonants; the -ся after т or ть as hard) and
# Wiktionary, "Appendix:Russian pronunciation" (the vowels, ж ш as hard,
# ч щ й as soft, the ɐ of an unstressed word-initial а or о). The broad
# symbols follow Wiktionary's phonemic forms and the first cards (ɐ ə ɪ ʊ, not
# ʌ). Not stated on those pages, and so the engine's own rules (several read
# off the first cards): -тся and -ться as tsə, the ɐ of the first pretonic
# syllable, ɪ for an unstressed э, the values of a final unstressed е and я,
# г as x before к and ч, the glide after a vowel, and the doubled-consonant
# rule below.
#
# Stress is in the lexicon, not the letters. The engine takes it from:
#  1. the text itself: a combining acute U+0301 after the stressed vowel
#     (`приве́т`) or an ё (always stressed);
#  2. a *hint*: the same words with their stress marked as in (1); used only
#     if, with its marks removed and ё read as е, it is the text;
#  3. a word of one vowel (stressed, no mark written), and a proclitic
#     (a preposition, conjunction or particle of one syllable such as в на не
#     и, in a text of two words or more), which is unstressed;
#  else a *guess*: the second-last syllable, which Russian does not make
#  safe. A guessed word is named in the Transcription's `notes`.
# Known limits: the guess; loan words whose е is hard (тест) or whose о is not
# reduced (радио); ё written е; the word-final г of бог; г as v in -ого -его
# is applied to every such word but a short list (много, строго, дорого ...);
# the stems of вств (чувство, здравствуй) are listed, so баловство keeps its
# в; стн, здн and стл drop their т or д everywhere, though some words keep
# it (костный); ч is ш only in что чтобы конечно скучно нарочно; no
# assimilation of softness (стʲ before a soft consonant) and no voicing
# across a word boundary; doubled soft consonants (Россия) are not checked;
# тч дц тс are not simplified; a prefix before с or з and ч (без часов) is
# read as щ; the proclitics are the listed words only; the й of пожалуйста
# is dropped (as the first cards write it), and no other word with a silent
# letter is known.

_RU_VOWELS = "аеёиоуыэюя"
_RU_CONS = "бвгджзклмнпрстфхцчшщй"
_RU_PUNCT = set(".,?!;:\"“”«»()…-–—")
_RU_CLITICS = {"в", "во", "к", "ко", "с", "со", "у", "о", "об", "обо",
               "от", "до", "за", "на", "по", "над", "под", "при", "про",
               "без", "из", "для", "не", "ни", "и", "а", "но", "же", "ли",
               "бы", "то", "ль"}
_RU_BASE = {"б": "b", "в": "v", "г": "ɡ", "д": "d", "ж": "ʐ", "з": "z",
            "к": "k", "л": "l", "м": "m", "н": "n", "п": "p", "р": "r",
            "с": "s", "т": "t", "ф": "f", "х": "x", "ц": "ts", "ч": "tɕ",
            "ш": "ʂ", "щ": "ɕː", "й": "j"}
_RU_DEVOICE = {"b": "p", "v": "f", "ɡ": "k", "d": "t", "ʐ": "ʂ", "z": "s"}
_RU_VOICE = {v: k for k, v in _RU_DEVOICE.items()}
_RU_VOICELESS = {"p", "f", "k", "t", "ʂ", "s", "ts", "tɕ", "ɕː", "x"}
_RU_VOICED_OBS = {"b", "d", "ɡ", "z", "ʐ"}
_RU_NO_V = {"ого", "много", "немного", "строго", "нестрого", "убого",
            "дорого", "недорого", "лого", "бого"}
_RU_CH_SH = {"что", "чтобы", "конечно", "скучно", "нарочно"}
_RU_VSTV = ("здравств", "чувств", "безмолвств")
_RU_ROMAN = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "ж": "zh", "з": "z",
    "и": "i", "й": "y", "к": "k", "л": "l", "м": "m", "н": "n", "о": "o",
    "п": "p", "р": "r", "с": "s", "т": "t", "у": "u", "ф": "f", "х": "kh",
    "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch", "ы": "y", "э": "e",
    "ю": "yu", "я": "ya", "ё": "yo"}
_RU_ACUTE = "́"
_RU_OBSTRUENT = {"p", "b", "t", "d", "k", "ɡ", "f", "v", "x", "s", "z", "ʂ",
                 "ʐ", "ts", "tɕ"}
_RU_SIBILANT = {"s", "z", "ʂ", "ʐ", "ɕ"}


def _ru_check(text: str) -> None:
    for c in text.lower():
        if (c.isspace() or c in _RU_PUNCT or c == _RU_ACUTE
                or c in _RU_VOWELS or c in _RU_CONS or c in "ьъ"):
            continue
        raise CannotRead(f"not a Russian letter: {c!r}")


def _ru_words(text: str) -> list[str]:
    return "".join(" " if c in _RU_PUNCT else c for c in text).split()


def _ru_parse(word: str) -> tuple[str, int | None]:
    """A word's letters and the index of its marked vowel, if any."""
    letters: list[str] = []
    stress: int | None = None
    for c in word:
        if c == _RU_ACUTE:
            if letters:
                stress = len(letters) - 1
            continue
        if c == "ё":
            stress = len(letters)
        letters.append(c)
    return "".join(letters), stress


def _ru_fold(word: str) -> str:
    return _ru_parse(word)[0].replace("ё", "е")


def _ru_hint_words(words: list[str], hint: str | None) -> list[str]:
    """The hint's words if they are the text's words with stress marks, else
    none."""
    if not hint:
        return []
    hints = _ru_words(unicodedata.normalize("NFC", hint).lower())
    if len(hints) != len(words) or any(
            _ru_fold(h) != _ru_fold(w) for h, w in zip(hints, words)):
        return []
    return hints


def russian_ipa(text: str, hint: str | None = None) -> str:
    """Standard Russian, broad. [hint] is the text with its words' stress
    marked (an acute U+0301 after the stressed vowel); it is used only if,
    with its marks removed, it is the text. The limits and the stress rules
    are the section header's. Raises CannotRead for a letter Russian
    spelling does not use."""
    return _ru_ipa(text, hint)[0]


def _ru_ipa(text: str, hint: str | None) -> tuple[str, list[str]]:
    text = unicodedata.normalize("NFC", text).lower()
    _ru_check(text)
    words = _ru_words(text)
    hints = _ru_hint_words(words, hint)
    out: list[str] = []
    notes: list[str] = []
    for k, raw in enumerate(words):
        letters, stress = _ru_parse(raw)
        if stress is None and hints:
            stress = _ru_parse(hints[k])[1]
        clitic = (len(words) > 1 and stress is None
                  and letters in _RU_CLITICS)
        ipa, guess = _ru_word(letters, stress, clitic)
        if guess:
            notes.append(f"{letters}: stress guessed (second-last "
                         f"syllable); mark it with an acute or give a hint")
        out.append(ipa)
    return " ".join(w for w in out if w), notes


def _russian(text: str, hint: str | None) -> Transcription:
    ipa, notes = _ru_ipa(text, hint)
    words = _ru_words(unicodedata.normalize("NFC", text).lower())
    fitted = not hint or bool(_ru_hint_words(words, hint))
    return Transcription(russian_reading(text), ipa, fitted, notes)


def russian_reading(text: str) -> str:
    """[text] in the decks' transliteration (see the section header). Raises
    CannotRead for a letter Russian spelling does not use."""
    text = unicodedata.normalize("NFC", text).replace(_RU_ACUTE, "")
    _ru_check(text)
    out: list[str] = []
    for m in re.finditer(r"[^\W\d_]+|[\W\d_]", text):
        w = m.group()
        if not w.isalpha():
            out.append(w)
            continue
        low = w.lower()
        parts: list[str] = []
        for i, c in enumerate(low):
            prev = low[i - 1] if i else ""
            nxt = low[i + 1] if i + 1 < len(low) else ""
            if c in "ьъ":
                before_vowel = bool(nxt) and nxt in _RU_VOWELS
                parts.append("'" if before_vowel or (not nxt and c == "ь")
                             else "")
            elif c == "е":
                ye = not prev or prev in "аоуыэюяёйьъ"
                parts.append("ye" if ye else "e")
            elif c == "й" and not nxt and prev == "ы":
                parts.append("")        # -ый is y
            else:
                parts.append(_RU_ROMAN[c])
        r = "".join(parts)
        if len(w) > 1 and w.isupper():
            r = r.upper()
        elif w[0].isupper():
            r = r[0].upper() + r[1:]
        out.append(r)
    return "".join(out)


@dataclass
class _RuUnit:
    kind: str                   # "C" or "V"
    letter: str
    stressed: bool = False
    base: str = ""
    soft: bool = False
    long: bool = False
    ctx: str = ""               # for a vowel: init, vowel, sign, soft, hard, hzs


def _ru_prepare(letters: str, stress: int | None) -> list[list]:
    """The word's letters, as [letter, stressed] pairs, with the spelling
    rules that drop or change a letter applied."""
    toks = [[c, i == stress] for i, c in enumerate(letters)]

    def word() -> str:
        return "".join(t[0] for t in toks)

    s = word()
    if s in _RU_CH_SH:
        toks[s.index("ч")][0] = "ш"
    if s == "сегодня":
        toks[2][0] = "в"
    if len(s) >= 3 and s.endswith(("ого", "его")) and s not in _RU_NO_V:
        toks[-2][0] = "в"
    if s == "пожалуйста":
        del toks[s.index("й")]          # the й is not said
    if any(st in s for st in _RU_VSTV):
        del toks[s.index("вств")]
    for pat, drop in (("стн", 1), ("здн", 1), ("стл", 1), ("лнц", 0),
                      ("рдц", 1)):
        while pat in word():
            del toks[word().index(pat) + drop]
    for tail in ("ться", "тся"):
        if word().endswith(tail) and not any(t[1] for t in toks[-len(tail):]):
            del toks[-len(tail):]
            toks.extend([["ц", False], ["а", False]])
            break
    for pair in ("сч", "зч"):
        while pair in word():
            i = word().index(pair)
            toks[i:i + 2] = [["щ", toks[i][1] or toks[i + 1][1]]]
    return toks


def _ru_units(toks: list[list]) -> list[_RuUnit]:
    units: list[_RuUnit] = []
    pending_sign = False
    for ch, st in toks:
        if ch in _RU_CONS:
            units.append(_RuUnit("C", ch, False, _RU_BASE[ch]))
            pending_sign = False
        elif ch in "ьъ":
            if units and units[-1].kind == "C":
                if ch == "ь" and units[-1].letter not in "жшцчщй":
                    units[-1].soft = True
            pending_sign = True
        else:
            if pending_sign:
                ctx = "sign"
            elif not units:
                ctx = "init"
            elif units[-1].kind == "V":
                ctx = "vowel"
            else:
                last = units[-1]
                if last.letter in "жшц":
                    ctx = "hzs"
                elif last.letter in "чщй":
                    ctx = "soft"
                elif ch in "еёиюя":
                    last.soft = True
                    ctx = "soft"
                else:
                    ctx = "hard"
            units.append(_RuUnit("V", ch, st, ctx=ctx))
            pending_sign = False
    merged: list[_RuUnit] = []
    for i, u in enumerate(units):
        if (u.kind == "C" and merged and merged[-1].kind == "C"
                and merged[-1].letter == u.letter):
            if i + 1 < len(units) and units[i + 1].kind == "V":
                merged[-1].long = True
            merged[-1].soft = merged[-1].soft or u.soft
            continue
        merged.append(u)
    return merged


def _ru_voicing(units: list[_RuUnit]) -> None:
    """Final devoicing and voicing assimilation, within the word."""
    n = len(units)
    for j in range(n - 1, -1, -1):
        u = units[j]
        if u.kind != "C":
            continue
        nxt = units[j + 1] if j + 1 < n else None
        if nxt is None:
            if u.base in _RU_DEVOICE:
                u.base = _RU_DEVOICE[u.base]
        elif nxt.kind == "C":
            if u.base == "ɡ" and nxt.base in ("k", "tɕ"):
                u.base = "x"            # мягкий, легко
            elif nxt.base in _RU_VOICELESS and u.base in _RU_DEVOICE:
                u.base = _RU_DEVOICE[u.base]
            elif nxt.base in _RU_VOICED_OBS and u.base in _RU_VOICE:
                u.base = _RU_VOICE[u.base]


def _ru_vowel(u: _RuUnit, rel: str, last: bool, prev_v: str) -> str:
    """One vowel's IPA, with the glide before it. [rel] is its place against
    the stress: stress, pre1 (just before it), pre or post."""
    letter, ctx = u.letter, u.ctx
    j = "j" if ctx in ("init", "vowel", "sign") and letter in "еёюя" else ""
    if rel == "stress":
        p = {"а": "a", "о": "o", "у": "u", "э": "ɛ", "ы": "ɨ", "е": "e",
             "ё": "o", "ю": "u", "я": "a", "и": "i"}[letter]
        if ctx == "hzs":
            p = {"е": "ɛ", "и": "ɨ"}.get(letter, p)
        return j + p
    if letter in "ао":
        if ctx == "soft" and not (last and rel == "post"):
            return "ɪ"
        return "ɐ" if rel == "pre1" or ctx == "init" else "ə"
    if letter in "ую":
        return j + "ʊ"
    if letter == "ы":
        return "ɨ"
    if letter == "и":
        return "ɨ" if ctx == "hzs" else "ɪ"
    if letter == "э":
        return "ɪ"
    if letter == "е":
        if ctx == "hzs":
            return "ɨ" if rel == "pre1" else "ə"
        if ctx == "vowel" and rel == "post" and prev_v not in ("ɪ", "i"):
            return j + "ə"
        return j + "ɪ"
    # я
    if ctx == "hzs":
        return "ɨ"
    return j + ("ə" if last and rel == "post" else "ɪ")


def _ru_legal(cl: list[str]) -> bool:
    """Whether the consonants can begin a syllable together."""
    if len(cl) == 1:
        return True
    if len(cl) == 2:
        a, b = cl
        return ((a in _RU_OBSTRUENT and b in {"l", "r", "v", "n", "m"})
                or (a in _RU_SIBILANT and b in _RU_OBSTRUENT | {
                    "m", "n", "l", "v"}))
    if len(cl) == 3:
        return cl[0] in _RU_SIBILANT and _ru_legal(cl[1:])
    return False


def _ru_word(letters: str, stress: int | None, clitic: bool
             ) -> tuple[str, bool]:
    """The IPA of one word, and whether its stress was guessed."""
    units = _ru_units(_ru_prepare(letters, stress))
    _ru_voicing(units)
    vowels = [i for i, u in enumerate(units) if u.kind == "V"]
    guessed = False
    s: int | None = None
    marked = [k for k, i in enumerate(vowels) if units[i].stressed]
    if marked:
        s = marked[0]
    elif len(vowels) == 1 and not clitic:
        s = 0
    elif len(vowels) >= 2 and not clitic:
        s = len(vowels) - 2
        guessed = True
    atoms: list[tuple[str, str]] = []       # (kind, text)
    stress_at = -1
    prev_v = ""
    for i, u in enumerate(units):
        if u.kind == "C":
            t = u.base + ("ʲ" if u.soft and u.letter not in "жшцчщй" else "")
            if u.long and not t.endswith("ː"):
                t += "ː"
            atoms.append(("C", t))
            continue
        k = vowels.index(i)
        if s is None:
            rel = "pre"
        elif k == s:
            rel = "stress"
        elif k == s - 1:
            rel = "pre1"
        elif k < s:
            rel = "pre"
        else:
            rel = "post"
        p = _ru_vowel(u, rel, k == len(vowels) - 1, prev_v)
        prev_v = p[-1]
        if rel == "stress":
            stress_at = len(atoms)
        atoms.append(("V", p))
    if stress_at >= 0 and len(vowels) >= 2:
        start = stress_at
        while start > 0 and atoms[start - 1][0] == "C":
            start -= 1
        run = [a[1].rstrip("ʲː") for a in atoms[start:stress_at]]
        pos = stress_at
        if start == 0:
            pos = 0                 # the whole initial cluster: мно́го
            run = []
        for b in range(len(run)):
            if _ru_legal(run[b:]):
                pos = start + b
                break
        atoms.insert(pos, ("M", "ˈ"))
    return "".join(a[1] for a in atoms), guessed


# --- Ukrainian ---------------------------------------------------------------

# Standard Ukrainian, broad, in the symbols of the decks/uk cards. Sources
# (CC BY-SA, read 2026-12-01): en.wikipedia.org "Ukrainian phonology" and
# "Romanization of Ukrainian" (the 2010 national system).
#
# IPA. Vowels: а ɑ, е ɛ, и ɪ, і i, о ɔ, у u; є ɛ, ю u, я ɑ, with a glide or a
# soft consonant before them (below); ї is always ji. No vowel reduction: the
# unstressed allophones the page lists ([e], [ɐ], [o], [ʊ]) are not written.
# Consonants: г ɦ, ґ ɡ, в ʋ ([w] in a coda and before a consonant on the
# page; not written), л l (the page's ɫ is not written), ж ʒ, ч tʃ, ш ʃ,
# щ ʃtʃ, ц ts, х x, дж dʒ and дз dz as one sound. A consonant is soft (ʲ)
# before ь, before є ю я, and before і (the page: "typically palatalized
# before /i/"); the labials п б м ф в are soft before є ю я and ь only (the
# page: their palatalization is debated) and ж ч ш щ й are never soft. The
# apostrophe keeps the consonant hard and the following я ю є is j plus the
# vowel; a я ю є after a vowel, or at the start of a word, is j plus the
# vowel. A dental (н т д ц с з л р) is soft before a soft dental (the page).
# A doubled consonant letter is long before a vowel (the page: па́на, па́нна).
# A voiceless obstruent (п т к с ш ц ч) is voiced before a voiced one (б д ґ
# з ж дз дж г) inside the word (the page: "наш дід"); a voiced final is not
# devoiced, as the page says.
# Stress is lexical, so, as in Russian, it comes from an acute U+0301 in the
# text, or from a hint (the text with its stress marked, used only if it is
# the text); a word of one vowel is stressed (and gets no ˈ); else the
# second-last syllable is a guess, named in the Transcription's `notes`. ˈ
# goes before the whole onset of a first syllable, else before the one
# consonant (with its ʲ, or the j of я ю є ї) that stands before the stressed
# vowel.
# Reading: the national 2010 system as the decks write it: я ю є ї й are
# ya yu ye yi y at the start of a word and ia iu ie i i elsewhere, г h, ґ g,
# и y, х kh, ц ts, ч ch, ш sh, щ shch, ж zh, зг zgh; ь and the apostrophe are
# not written. A capital stays a capital.
# Known limits: stress (the guess); the exceptions to "no devoicing" (легко,
# нігті); a д before ж or з across a prefix (відзначити) is read as дз; the
# [w] and ɫ allophones; unstressed vowel allophones; no assimilation across
# a word boundary or of х ф; the softness of р and the velars before є ю я
# is not checked; a ь before a vowel letter is not made a j.

_UK_VOWELS = "аеєиіїоуюя"
_UK_CONS = "бвгґджзйклмнпрстфхцчшщ"
_UK_APOS = "'’ʼ‘`"
_UK_BASE = {"б": "b", "в": "ʋ", "г": "ɦ", "ґ": "ɡ", "д": "d", "ж": "ʒ",
            "з": "z", "й": "j", "к": "k", "л": "l", "м": "m", "н": "n",
            "п": "p", "р": "r", "с": "s", "т": "t", "ф": "f", "х": "x",
            "ц": "ts", "ч": "tʃ", "ш": "ʃ", "щ": "ʃtʃ"}
_UK_VOWEL_IPA = {"а": "ɑ", "е": "ɛ", "є": "ɛ", "и": "ɪ", "і": "i", "о": "ɔ",
                 "у": "u", "ю": "u", "я": "ɑ", "ї": "i"}
_UK_HARD = set("жчшщй")
_UK_LABIAL = {"p", "b", "m", "f", "ʋ"}
_UK_DENTAL = {"n", "t", "d", "ts", "dz", "s", "z", "l", "r"}
_UK_VOICE = {"p": "b", "t": "d", "k": "ɡ", "s": "z", "ʃ": "ʒ", "ts": "dz",
             "tʃ": "dʒ"}
_UK_VOICED_OBS = {"b", "d", "ɡ", "z", "ʒ", "dz", "dʒ", "ɦ"}
_UK_ROMAN = {
    "а": "a", "б": "b", "в": "v", "г": "h", "ґ": "g", "д": "d", "е": "e",
    "ж": "zh", "з": "z", "и": "y", "і": "i", "к": "k", "л": "l", "м": "m",
    "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
    "ф": "f", "х": "kh", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch"}
_UK_ROMAN_IOTATED = {"є": ("ye", "ie"), "ї": ("yi", "i"), "й": ("y", "i"),
                     "ю": ("yu", "iu"), "я": ("ya", "ia")}
# Unit fields.
_UK_KIND, _UK_IPA, _UK_SOFT, _UK_LONG, _UK_STRESSED, _UK_LETTER = range(6)


def _uk_norm(text: str) -> str:
    text = unicodedata.normalize("NFC", text).lower()
    return "".join("'" if c in _UK_APOS else c for c in text)


def _uk_check(text: str) -> None:
    for c in text:
        if (c.isspace() or c in _RU_PUNCT or c == _RU_ACUTE or c == "'"
                or c in _UK_VOWELS or c in _UK_CONS or c == "ь"):
            continue
        raise CannotRead(f"not a Ukrainian letter: {c!r}")


def ukrainian_ipa(text: str, hint: str | None = None) -> str:
    """Standard Ukrainian, broad. [hint] is the text with its words' stress
    marked (an acute U+0301 after the stressed vowel); it is used only if,
    with its marks removed, it is the text. The rules and limits are the
    section header's. Raises CannotRead for a letter Ukrainian spelling does
    not use."""
    return _uk_ipa(text, hint)[0]


def _uk_ipa(text: str, hint: str | None) -> tuple[str, list[str]]:
    text = _uk_norm(text)
    _uk_check(text)
    words = _ru_words(text)
    hints = _ru_hint_words(words, _uk_norm(hint) if hint else None)
    out: list[str] = []
    notes: list[str] = []
    for k, raw in enumerate(words):
        letters, stress = _ru_parse(raw)
        if stress is None and hints:
            stress = _ru_parse(hints[k])[1]
        ipa, guess = _uk_word(letters, stress)
        if guess:
            notes.append(f"{letters}: stress guessed (second-last "
                         f"syllable); mark it with an acute or give a hint")
        out.append(ipa)
    return " ".join(w for w in out if w), notes


def _ukrainian(text: str, hint: str | None) -> Transcription:
    ipa, notes = _uk_ipa(text, hint)
    words = _ru_words(_uk_norm(text))
    fitted = not hint or bool(_ru_hint_words(words, _uk_norm(hint)))
    return Transcription(ukrainian_reading(text), ipa, fitted, notes)


def ukrainian_reading(text: str) -> str:
    """[text] in the decks' transliteration (see the section header). Raises
    CannotRead for a letter Ukrainian spelling does not use."""
    text = unicodedata.normalize("NFC", text).replace(_RU_ACUTE, "")
    _uk_check(_uk_norm(text))
    out: list[str] = []
    for m in re.finditer(r"[^\W\d_]+(?:['’ʼ‘`][^\W\d_]+)*|[\W\d_]", text):
        w = m.group()
        if not w[0].isalpha():
            out.append(w)
            continue
        low = _uk_norm(w)
        parts: list[str] = []
        for i, c in enumerate(low):
            if c in "ь'":
                continue
            if c == "г" and i and low[i - 1] == "з":
                parts.append("gh")
            elif c in _UK_ROMAN_IOTATED:
                parts.append(_UK_ROMAN_IOTATED[c][0 if i == 0 else 1])
            else:
                parts.append(_UK_ROMAN[c])
        r = "".join(parts)
        if len(w) > 1 and w.isupper():
            r = r.upper()
        elif w[0].isupper():
            r = r[0].upper() + r[1:]
        out.append(r)
    return "".join(out)


def _uk_units(letters: str, stress: int | None) -> list[list]:
    """The word as units [kind, ipa, soft, long, stressed, letter]; kind is
    C or V, and the letter of a doubled consonant is its first."""
    units: list[list] = []
    apos = False
    i = 0
    while i < len(letters):
        c = letters[i]
        prev = units[-1] if units else None
        if c == "'":
            apos = True
        elif c == "ь":
            if prev and prev[0] == "C" and prev[5] not in _UK_HARD:
                prev[2] = True
        elif c in _UK_CONS:
            nxt = letters[i + 1] if i + 1 < len(letters) else ""
            if c == "д" and nxt in ("ж", "з"):
                units.append(["C", "dʒ" if nxt == "ж" else "dz", False,
                              False, False, "д" + nxt])
                i += 1
            else:
                units.append(["C", _UK_BASE[c], False, False, False, c])
            apos = False
        else:
            iotated = c in "єюяї"
            after_cons = bool(prev) and prev[0] == "C"
            if iotated and (c == "ї" or apos or not after_cons):
                units.append(["C", "j", False, False, False, "й"])
            elif (after_cons and prev[5] not in _UK_HARD
                  and (iotated or c == "і")
                  and not (c == "і" and prev[1] in _UK_LABIAL)):
                prev[2] = True
            units.append(["V", _UK_VOWEL_IPA[c], False, False,
                          i == stress, c])
            apos = False
        i += 1
    merged: list[list] = []
    for k, u in enumerate(units):
        if (u[0] == "C" and merged and merged[-1][0] == "C"
                and merged[-1][5] == u[5] and u[5] != "й"):
            if k + 1 < len(units) and units[k + 1][0] == "V":
                merged[-1][3] = True
            merged[-1][2] = merged[-1][2] or u[2]
            continue
        merged.append(u)
    return merged


def _uk_word(letters: str, stress: int | None) -> tuple[str, bool]:
    """The IPA of one word, and whether its stress was guessed."""
    units = _uk_units(letters, stress)
    for j in range(len(units) - 2, -1, -1):
        u, nxt = units[j], units[j + 1]
        if u[0] != "C" or nxt[0] != "C":
            continue
        if u[1] in _UK_DENTAL and nxt[1] in _UK_DENTAL and nxt[2]:
            u[2] = True                 # soft before a soft dental
        if u[1] in _UK_VOICE and nxt[1] in _UK_VOICED_OBS:
            u[1] = _UK_VOICE[u[1]]      # наш дід
    vowels = [j for j, u in enumerate(units) if u[0] == "V"]
    marked = [k for k, j in enumerate(vowels) if units[j][4]]
    guessed = False
    s: int | None = None
    if marked:
        s = marked[0]
    elif len(vowels) == 1:
        s = 0
    elif len(vowels) >= 2:
        s = len(vowels) - 2
        guessed = True
    atoms: list[str] = []
    for u in units:
        if u[0] == "V":
            atoms.append(u[1])
        else:
            soft = "ʲ" if u[2] and u[5] not in _UK_HARD else ""
            atoms.append(u[1] + soft + ("ː" if u[3] else ""))
    if s is not None and len(vowels) >= 2:
        at = vowels[s]
        pos = 0 if s == 0 else (at - 1 if units[at - 1][0] == "C" else at)
        atoms.insert(pos, "ˈ")
    return "".join(atoms), guessed


# --- Modern Greek ------------------------------------------------------------

# Standard Modern Greek (monotonic spelling), broad, as the decks write it: ˈ
# before the stressed syllable of a word of two syllables or more (none on a
# word of one), ɾ for ρ, ɡ for γκ, ð θ for δ θ, ɣ for γ, ʝ for γ before a
# front vowel (the front vowels are ε η ι υ and the digraphs αι ει οι υι),
# x for χ, ps and ks for ψ and ξ. Vowels: α a, ε e, η ι υ i, ο ω o; digraphs
# αι e, ει οι υι i, ου u; αυ and ευ are av ev before a vowel or a voiced
# consonant and af ef elsewhere. A tonos on the first letter of a pair (άι,
# όυ) or a diaeresis (ϊ ϋ ΐ ΰ) keeps the two vowels apart. An unstressed ι,
# ει or οι after a consonant (or at the start of a word) and before a vowel is
# the glide j (μια mja, πιο pjo, ποιος pjos), and a ʝ absorbs it (για ʝa,
# γεια ʝa). Consonant groups: μπ is b at the start of a word and mb inside
# it, ντ d and nd, γκ ɡ and ŋɡ, γγ ŋɡ (ŋɣ before ν), γχ ŋx,
# γξ ŋks, τσ ts, τζ dz; a doubled consonant is single (ελληνικά eliniˈka); σ and ς are z before a voiced consonant (β γ δ ζ λ μ ν ρ, b d ɡ
# from μπ ντ γκ) and s elsewhere, inside a word only.
#
# Choices read off the cards already in decks/el: κ and χ are not
# palatalised (όχι ˈoxi, not ˈoçi), and the stress mark goes before the
# longest group of consonants that can begin a syllable (taˈksiði, ˈkrio,
# staθˈmos, kurazˈmenos).
#
# Sources: Wiktionary, "Appendix:Greek pronunciation" and en.wikipedia.org,
# "Modern Greek phonology" (the vowels and digraphs, the voicing of αυ ευ, the
# nasal-stop groups, the voicing of σ, ʝ before front vowels); the glide and
# the onset groups are the engine's own rules, read off the first cards.
#
# Stress is the written tonos. A word of one syllable is unstressed and
# needs none; a word of two or more with no tonos (or with two) is refused
# with CannotRead, never guessed. Known limits: loan words (μπ ντ in a
# foreign word are read as native), a word spelt with υ or η before a vowel
# without a tonos (δυο: refused), the glide is not made after a vowel,
# elision marks and capitals written without a tonos (refused), ancient and
# polytonic letters (refused), no assimilation across a word boundary.
# The reading is the course's own Latin scheme (naí, óchi, ch for χ), which
# is not computed: the stored reading (the hint) is echoed.

_EL_PUNCT = set(".,?!;:\"“”«»()…-–—·")
_EL_LETTERS = set("αβγδεζηθικλμνξοπρσςτυφχψω")
_EL_BASE = {"β": "v", "δ": "ð", "ζ": "z", "θ": "θ", "κ": "k", "λ": "l",
            "μ": "m", "ν": "n", "ξ": "ks", "π": "p", "ρ": "ɾ", "τ": "t",
            "φ": "f", "χ": "x", "ψ": "ps"}
_EL_VOWEL_IPA = {"α": "a", "ε": "e", "η": "i", "ι": "i", "ο": "o", "υ": "i",
                 "ω": "o"}
_EL_DIGRAPH = {"αι": "e", "ει": "i", "οι": "i", "υι": "i", "ου": "u"}
_EL_VOICED_START = set("bdɡvɣʝðzmnlɾŋ")
_EL_OBSTRUENT = set("pbtdkɡfvθðxɣ")
_EL_LIQUID = {"ɾ", "l", "j"}
_EL_STOPS = set("ptkbdɡ")
_EL_VOWELS = set("aeiou")
_EL_TONOS = "́"
_EL_DIAERESIS = "̈"


@dataclass
class _ElUnit:
    kind: str                   # "C" or "V"
    ipa: str
    stressed: bool = False
    glide: bool = False
    front: bool = False
    raw: str = ""               # a pending letter: "γ" or "σ"


def _el_check(text: str) -> None:
    for c in unicodedata.normalize("NFD", text.lower()):
        if (c.isspace() or c in _EL_PUNCT or c in _EL_LETTERS
                or c in (_EL_TONOS, _EL_DIAERESIS)):
            continue
        raise CannotRead(f"not a Modern Greek letter: {c!r}")


def _el_words(text: str) -> list[str]:
    return "".join(" " if c in _EL_PUNCT else c for c in text).split()


def _el_letters(word: str) -> list[list]:
    """A word as [letter, stressed, diaeresis] lists, from its decomposed
    form (ά is α and a tonos, ΐ is ι with a diaeresis and a tonos)."""
    out: list[list] = []
    for c in unicodedata.normalize("NFD", word):
        if c == _EL_TONOS:
            if not out:
                raise CannotRead(f"a tonos with no letter in {word!r}")
            out[-1][1] = True
        elif c == _EL_DIAERESIS:
            if not out:
                raise CannotRead(f"a diaeresis with no letter in {word!r}")
            out[-1][2] = True
        else:
            out.append([c, False, False])
    return out


def _el_units(word: str) -> list[_ElUnit]:
    """The word's sounds, before the context rules (γ, σ, αυ, ευ, glides)."""
    ls = _el_letters(word)
    units: list[_ElUnit] = []
    i, n = 0, len(ls)
    while i < n:
        c, st, dia = ls[i]
        nxt = ls[i + 1] if i + 1 < n else None
        if c in _EL_VOWEL_IPA:
            if (nxt and not st and not dia and not nxt[2]
                    and c + nxt[0] in _EL_DIGRAPH):
                ipa = _EL_DIGRAPH[c + nxt[0]]
                units.append(_ElUnit("V", ipa, nxt[1], front=ipa in "ei"))
                i += 2
            elif (nxt and not st and not dia and not nxt[2] and c in "αε"
                    and nxt[0] == "υ"):
                units.append(_ElUnit("V", _EL_VOWEL_IPA[c], nxt[1],
                                     front=c == "ε"))
                units.append(_ElUnit("C", "", raw="υ"))   # v or f, below
                i += 2
            else:
                ipa = _EL_VOWEL_IPA[c]
                units.append(_ElUnit("V", ipa, st, front=ipa in "ei"))
                i += 1
            continue
        pair = c + nxt[0] if nxt else ""
        if c == "μ" and pair == "μπ":
            units.append(_ElUnit("C", "b" if not units else "mb"))
            i += 2
        elif pair == "ντ":
            units.append(_ElUnit("C", "d" if not units else "nd"))
            i += 2
        elif pair == "γκ":
            units.append(_ElUnit("C", "ɡ" if not units else "ŋɡ"))
            i += 2
        elif pair == "γγ":
            units.append(_ElUnit("C", "", raw="γγ"))
            i += 2
        elif pair == "γχ":
            units.append(_ElUnit("C", "ŋx"))
            i += 2
        elif pair == "γξ":
            units.append(_ElUnit("C", "ŋks"))
            i += 2
        elif pair == "τσ":
            units.append(_ElUnit("C", "ts"))
            i += 2
        elif pair == "τζ":
            units.append(_ElUnit("C", "dz"))
            i += 2
        elif nxt and nxt[0] == c and (c in _EL_BASE or c == "σ"):
            i += 1                      # a doubled consonant is single
        elif c == "γ":
            units.append(_ElUnit("C", "", raw="γ"))
            i += 1
        elif c in "σς":
            units.append(_ElUnit("C", "", raw="σ"))
            i += 1
        else:
            units.append(_ElUnit("C", _EL_BASE[c]))
            i += 1
    return units


def _el_glides(units: list[_ElUnit]) -> None:
    """Mark an unstressed ι, ει or οι (a vowel unit of i) after a consonant
    or at the start of a word and before a vowel as a glide."""
    for k, u in enumerate(units):
        if (u.kind != "V" or u.ipa != "i" or u.stressed
                or k + 1 >= len(units)):
            continue
        if k and units[k - 1].kind != "C":
            continue
        if units[k + 1].kind != "V":
            continue
        u.glide = True
        u.ipa = "j"


def _el_context(units: list[_ElUnit]) -> None:
    """Resolve γ, γγ, σ, αυ and ευ from what follows."""
    n = len(units)
    for k, u in enumerate(units):
        nxt = units[k + 1] if k + 1 < n else None
        if u.raw == "γ":
            u.ipa = "ʝ" if nxt and nxt.kind == "V" and nxt.front else "ɣ"
        elif u.raw == "γγ":
            u.ipa = "ŋɣ" if nxt and nxt.ipa == "n" else "ŋɡ"
    # Voicing needs the sound after, so a second pass.
    for k, u in enumerate(units):
        nxt = units[k + 1] if k + 1 < n else None
        voiced = nxt is not None and (
            nxt.kind == "V"
            or (nxt.raw not in ("σ", "υ") and nxt.ipa[:1] in _EL_VOICED_START))
        if u.raw == "σ":
            u.ipa = "z" if (nxt is not None and nxt.kind == "C"
                            and voiced) else "s"
        elif u.raw == "υ":
            u.ipa = "v" if voiced else "f"


def _el_legal(cl: list[str]) -> bool:
    """Whether the sounds can begin a syllable together."""
    if len(cl) == 1:
        return True
    if len(cl) == 2:
        a, b = cl
        return ((a in _EL_OBSTRUENT and b in _EL_LIQUID)
                or (a in ("s", "z") and b in _EL_STOPS)
                or (a, b) == ("ɣ", "n"))
    if len(cl) == 3:
        return cl[0] == "s" and _el_legal(cl[1:])
    return False


def _el_sounds(units: list[_ElUnit]) -> tuple[list[str], int]:
    """The word's sounds one by one (ts dz ks ps stay whole, mb is m and b),
    and the index of the stressed vowel's sound (-1 if none)."""
    sounds: list[str] = []
    at = -1
    for k, u in enumerate(units):
        if u.glide and k and units[k - 1].ipa == "ʝ":
            continue                    # a ʝ takes the glide in: για ʝa
        if u.stressed:
            at = len(sounds)
        rest = u.ipa
        while rest:
            for whole in ("ks", "ps", "ts", "dz"):
                if rest.startswith(whole):
                    sounds.append(whole)
                    rest = rest[2:]
                    break
            else:
                sounds.append(rest[0])
                rest = rest[1:]
    return sounds, at


def _el_word(word: str) -> str:
    """The IPA of one word. Raises CannotRead for a word of two syllables or
    more with no tonos, or with two."""
    units = _el_units(word)
    _el_glides(units)
    _el_context(units)
    nuclei = [u for u in units if u.kind == "V" and not u.glide]
    marked = [u for u in nuclei if u.stressed]
    if len(marked) > 1:
        raise CannotRead(f"two tonos marks in {word!r}")
    if not marked and len(nuclei) > 1:
        raise CannotRead(f"no tonos on {word!r}: mark the stressed vowel")
    sounds, at = _el_sounds(units)
    if marked and len(nuclei) > 1:
        start = at
        while start > 0 and sounds[start - 1] not in _EL_VOWELS:
            start -= 1
        pos = at
        for b in range(start, at):
            if _el_legal(sounds[b:at]):
                pos = b
                break
        sounds.insert(0 if start == 0 else pos, "ˈ")
    return "".join(sounds)


def greek_ipa(text: str, hint: str | None = None) -> str:
    """Modern Greek, broad. The stress is the written tonos, so [hint] is
    not needed and is not used for the IPA. Raises CannotRead for a letter
    Greek spelling does not use, and for a word of two syllables or more
    without exactly one tonos."""
    text = unicodedata.normalize("NFC", text).lower()
    _el_check(text)
    return " ".join(w for w in (_el_word(w) for w in _el_words(text)) if w)


def _greek(text: str, hint: str | None) -> Transcription:
    return Transcription(hint or "", greek_ipa(text, hint), True)


# --- Persian -----------------------------------------------------------------

# Standard Persian of Tehran (Perso-Arabic script), broad. Persian writes its
# long vowels (ا و ی) and not the short ones (a e o), so the IPA cannot be
# read from the target. It is read from the card's `reading`, a Latin
# romanisation with every vowel written: [text] is only checked (the same
# number of words), and [hint], the reading, is the source. Without a reading
# there is no IPA (CannotRead).
#
# The reading's letters (a card writes it lowercase):
#   vowels   a æ | â ɒː | e e | i i | o o | u u   (no length on i, u: the
#            Tehran vowels differ in quality, and â is written long because
#            the decks have always written it so)
#   plain    b p t d k g f v s z x h m n l, y j, w w, r ɾ, j dʒ
#   marked   š ʃ, č tʃ, ž ʒ, q ɢ (also ğ, ġ: ق and غ are one sound in
#            Tehran), ' or ʿ or ʾ ʔ (ء and ع; none is written at the start
#            of a word, where the glottal onset is predictable)
#   a doubled consonant is a geminate (bačče bætʃˈtʃe, mohemm), and two
#   vowels side by side get a glottal stop between them (taʼassof)
# Hyphens: -e and -ye are the ezafe, an unstressed suffix after the stress of
# its host (hâl-e hɒːle: ˈhɒːle); any other hyphen joins morphemes into one
# word (âheste-tar, ketâb-hâ), stressed as one word.
# Stress: ˈ before the syllable. A word of one syllable has no mark. In a
# word of two or more it is on the last syllable (nouns, adjectives, adverbs,
# pronouns), the Persian default; the exceptions are written in the reading:
# an acute accent on the vowel marks the stressed syllable (finite verbs are
# stressed on their first syllable: míkonam, bébaxšid, bérou), a grave accent
# on a vowel marks a word that takes no stress in its phrase (the light verb
# of a compound verb: sohbát kònid). Two forms need no accent: the negative
# durative nemi- and the verbs "to be" hastam, nistam (all persons) are
# always stressed on their first syllable.
_FA_VOWELS = {"a": "æ", "â": "ɒː", "e": "e", "i": "i", "o": "o", "u": "u"}
_FA_CONSONANTS = {"b": "b", "p": "p", "t": "t", "d": "d", "k": "k", "g": "ɡ",
                  "f": "f", "v": "v", "w": "w", "s": "s", "z": "z",
                  "š": "ʃ", "ž": "ʒ", "x": "x", "h": "h", "m": "m",
                  "n": "n", "l": "l", "r": "ɾ", "y": "j", "j": "dʒ",
                  "č": "tʃ", "q": "ɢ", "ğ": "ɢ", "ġ": "ɢ", "ʔ": "ʔ"}
_FA_EZAFE = {"e": ["e"], "ye": ["j", "e"]}
_FA_ALWAYS_FIRST = {p + s for p in ("hast", "nist")
                    for s in ("am", "i", "", "im", "id", "and")}
_FA_PUNCT = set(".,;:?!()\"“”«»…،؛؟-–—")
_FA_APOS = set("'’ʼʿʾʻ")


def _fa_tokens(text: str) -> list[tuple[str, str, str]]:
    """Kind ("C" or "V"), IPA and mark ("", "acute", "grave") of each sound of
    one hyphen-free piece of reading."""
    out: list[tuple[str, str, str]] = []
    marks = {"̀": "grave", "́": "acute"}
    chars = unicodedata.normalize("NFD", text)
    i = 0
    while i < len(chars):
        c = chars[i]
        i += 1
        accents = set()
        while i < len(chars) and unicodedata.category(chars[i]) == "Mn":
            accents.add(chars[i])
            i += 1
        stress = ""
        for a in accents:
            if a in marks:
                stress = marks[a]
        accents -= set(marks)
        letter = unicodedata.normalize("NFC", c + "".join(sorted(accents)))
        if c in _FA_APOS:
            out.append(("C", "ʔ", ""))
        elif letter in _FA_VOWELS:
            if out and out[-1][0] == "V":
                out.append(("C", "ʔ", ""))
            out.append(("V", _FA_VOWELS[letter], stress))
        elif letter in _FA_CONSONANTS:
            if stress:
                raise CannotRead(f"a stress mark on a consonant: {text!r}")
            out.append(("C", _FA_CONSONANTS[letter], ""))
        else:
            hint = ""
            if letter in ("c", "ch", "sh", "zh", "kh", "gh"):
                hint = " (č š ž x q are written with one letter)"
            raise CannotRead(
                f"not a letter of the Persian reading: {letter!r}{hint}")
    return out


def _fa_syllables(tokens: list[tuple[str, str, str]]
                  ) -> list[tuple[list[str], str]]:
    """(sounds, mark) of each syllable: a run of consonants between two
    vowels gives all but its last to the first syllable."""
    nuclei = [k for k, t in enumerate(tokens) if t[0] == "V"]
    if not nuclei:
        raise CannotRead("a Persian word has a vowel")
    cuts = [0]
    for a, b in zip(nuclei, nuclei[1:]):
        cuts.append(b if b - a == 1 else b - 1)
    cuts.append(len(tokens))
    return [([t[1] for t in tokens[s:e]],
             tokens[nuclei[n]][2]) for n, (s, e)
            in enumerate(zip(cuts, cuts[1:]))]


def _fa_unit(pieces: list[str], ezafe: list[str]) -> str:
    plain = "".join(p for p in pieces)
    tokens = [t for p in pieces for t in _fa_tokens(p)]
    if tokens and tokens[0] == ("C", "ʔ", ""):
        tokens = tokens[1:]      # a vowel-initial word's glottal onset
    syls = _fa_syllables(tokens)
    plain = "".join(c for c in unicodedata.normalize("NFD", plain)
                    if unicodedata.category(c) != "Mn" or c == "̂")
    total = len(syls) + (1 if ezafe else 0)
    marks = [m for _, m in syls]
    stress: int | None
    if "grave" in marks:
        stress = None
    elif "acute" in marks:
        stress = marks.index("acute")
    elif (unicodedata.normalize("NFC", plain) in _FA_ALWAYS_FIRST
          or (plain.startswith("nemi") and len(plain) > 4)):
        stress = 0
    else:
        stress = len(syls) - 1
    parts = ["".join(s) for s, _ in syls]
    if ezafe:
        parts.append("".join(ezafe))
    if stress is not None and total > 1:
        parts[stress] = "ˈ" + parts[stress]
    return "".join(parts)


def _fa_word(raw: str) -> str:
    word = "".join(c for c in raw if c not in _FA_PUNCT or c == "-")
    pieces: list[str] = []
    out: list[str] = []
    for seg in word.split("-"):
        key = unicodedata.normalize("NFC", seg)
        if key in _FA_EZAFE and pieces:
            out.append(_fa_unit(pieces, _FA_EZAFE[key]))
            pieces = []
        elif key:
            pieces.append(seg)
    if pieces:
        out.append(_fa_unit(pieces, []))
    return " ".join(out)


def _fa_words(reading: str) -> list[str]:
    return [w for w in (_fa_word(r) for r in
                        unicodedata.normalize("NFC", reading.lower()).split())
            if w]


def persian_ipa(reading: str) -> str:
    """Standard Persian, broad, from a reading (see the section header).
    Raises CannotRead for a letter the reading does not use."""
    return " ".join(_fa_words(reading))


def _persian(text: str, hint: str | None) -> Transcription:
    if not hint or not hint.strip():
        raise CannotRead(
            f"Persian short vowels are not written: {text!r} needs its reading")
    notes: list[str] = []
    ours = [w for w in text.split()
            if any(c.isalpha() for c in w)]
    theirs = [w for w in unicodedata.normalize("NFC", hint).split()
              if any(c.isalpha() for c in w)]
    fitted = len(ours) == len(theirs)
    if not fitted:
        notes.append(f"{len(ours)} words in the text, {len(theirs)} in the reading")
    return Transcription(hint, persian_ipa(hint), fitted, notes)


# --- Arabic ------------------------------------------------------------------

# Modern Standard Arabic (arb), broad, in the pausal style a beginner is
# taught: no case or mood endings (the reading does not write them, except
# tanwin -an as in shukran), and the ta marbuta is read -a. Arabic script
# leaves its short vowels unwritten, so the IPA cannot be read from the
# target. Like Persian it is read from the card's `reading`, a Latin
# romanisation with every vowel written: [text] is only checked (the same
# number of words) and [hint], the reading, is the source. Without a reading
# there is no IPA (CannotRead).
#
# The reading's letters (lowercase):
#   vowels   a a | i i | u u | ā aː | ī iː | ū uː  (a diphthong is a vowel
#            and w or y: aw aw, ay aj)
#   plain    b t d r z s f k l m n h w, y j, q q, j dʒ
#   digraphs sh ʃ, kh x, gh ɣ, th θ, dh ð: each is ONE letter. To write two
#            letters that look like a digraph (s and h in mas-had) put a
#            hyphen between them.
#   dotted   ṣ sˤ, ḍ dˤ, ṭ tˤ, ẓ ðˤ, ḥ ħ   (emphatic and pharyngeal)
#   ʿ ʕ (ayn); ʾ or ' or ʼ or ’ ʔ (hamza). A word that starts with a vowel
#            gets a glottal stop (anā ʔana), so a written ʾ there is not
#            doubled.
#   x c e o g p v ch zh and any other letter are refused, so a mistake cannot
#   hide (j is MSA dʒ, never g).
#   a doubled letter is a geminate, written doubled in the IPA (shukkar
#   ʃukkar; a doubled digraph too: shsh ʃʃ).
# The definite article is written al- with a hyphen, assimilated before a sun
# letter exactly as it is said: ash-shams ʔaʃʃams, an-nās ʔannaːs, al-qamar
# ʔalqamar. A hyphen is only a boundary: it joins what is on both sides into
# one word. The elision of the article's hamza after another word (hamzat
# al-wasl) is NOT modelled: each word is read on its own, so the article
# always keeps its glottal stop.
# Not marked: stress (a broad transcription leaves out Arabic's rule) and the
# spread of emphasis to the vowels around ṣ ḍ ṭ ẓ q, which stay a i u.
# Two vowels side by side are refused (write the hamza), and so is a word
# without a vowel.
_AR_VOWELS = {"a": "a", "i": "i", "u": "u", "ā": "aː", "ī": "iː", "ū": "uː"}
_AR_CONSONANTS = {
    "b": "b", "t": "t", "d": "d", "r": "r", "z": "z", "s": "s", "f": "f",
    "k": "k", "l": "l", "m": "m", "n": "n", "h": "h", "w": "w", "y": "j",
    "q": "q", "j": "dʒ", "ṣ": "sˤ", "ḍ": "dˤ", "ṭ": "tˤ", "ẓ": "ðˤ",
    "ḥ": "ħ", "ʿ": "ʕ", "sh": "ʃ", "kh": "x", "gh": "ɣ", "th": "θ",
    "dh": "ð"}
_AR_DIGRAPHS = {"sh", "kh", "gh", "th", "dh"}
_AR_PUNCT = set(".,;:?!()\"“”«»…،؛؟–—")
_AR_APOS = set("'’ʼʾ")


def _ar_word(raw: str) -> str:
    word = "".join(c for c in raw if c not in _AR_PUNCT)
    word = unicodedata.normalize("NFC", word)
    out: list[tuple[str, str]] = []     # (kind "C" or "V", ipa)
    for seg in word.split("-"):
        i = 0
        while i < len(seg):
            c = seg[i]
            if seg[i:i + 2] in _AR_DIGRAPHS:
                out.append(("C", _AR_CONSONANTS[seg[i:i + 2]]))
                i += 2
                continue
            i += 1
            if c in _AR_APOS:
                out.append(("C", "ʔ"))
            elif c in _AR_VOWELS:
                if out and out[-1][0] == "V":
                    raise CannotRead(
                        f"two vowels side by side (write the hamza): {raw!r}")
                out.append(("V", _AR_VOWELS[c]))
            elif c in _AR_CONSONANTS:
                out.append(("C", _AR_CONSONANTS[c]))
            else:
                hint = ""
                if c in ("x", "c", "g", "e", "o", "p", "v"):
                    hint = " (kh gh sh th dh are digraphs; j is dʒ)"
                raise CannotRead(
                    f"not a letter of the Arabic reading: {c!r}{hint}")
    if not out:
        return ""
    if not any(k == "V" for k, _ in out):
        raise CannotRead(f"an Arabic word has a vowel: {raw!r}")
    if out[0][0] == "V":
        out.insert(0, ("C", "ʔ"))   # a vowel-initial word's glottal onset
    return "".join(p for _, p in out)


def _ar_words(reading: str) -> list[str]:
    return [w for w in (_ar_word(r) for r in
                        unicodedata.normalize("NFC", reading.lower()).split())
            if w]


def arabic_ipa(reading: str) -> str:
    """Modern Standard Arabic, broad and pausal, from a reading (see the
    section header for the letters). Raises CannotRead for a letter the
    reading does not use."""
    return " ".join(_ar_words(reading))


def _arabic(text: str, hint: str | None) -> Transcription:
    if not hint or not hint.strip():
        raise CannotRead(
            f"Arabic short vowels are not written: {text!r} needs its reading")
    notes: list[str] = []
    ours = [w for w in text.split() if any(c.isalpha() for c in w)]
    theirs = [w for w in unicodedata.normalize("NFC", hint).split()
              if any(c.isalpha() for c in w)]
    fitted = len(ours) == len(theirs)
    if not fitted:
        notes.append(f"{len(ours)} words in the text, {len(theirs)} in the reading")
    return Transcription(hint, arabic_ipa(hint), fitted, notes)


# --- Polish ------------------------------------------------------------------

# Standard Polish, broad, as the decks write it: ˈ before the stressed
# syllable of a word of two syllables or more (none on a word of one), ɡ for g,
# ɨ for y, ɛ ɔ for e o, u for u and ó, w for ł, v for w, x for ch and h, j for
# j and for the glide of "ia ie io iu" after any consonant but c s z dz n
# (kiedy ˈkjɛdɨ, mieć mjɛtɕ, rozumiem rɔˈzumjɛm, as Wiktionary writes
# them), ts dz for c dz, tɕ dʑ ɕ ʑ ɲ for ć dź ś ź ń (and for c dz s z n
# before an i), tʂ dʐ ʂ ʐ for cz dż sz and for rz and ż (ʂ for rz after a
# voiceless consonant). The letter i before a vowel is a softness mark and
# makes no syllable: after c s z dz n it makes the consonant palatal (ciało
# tɕawɔ, nie ɲɛ); after any other consonant it is a glide j; at the start of
# a word and after a vowel it is j. No ʲ is written: before a vowel i the
# consonant is plain (kilogram kiˈlɔɡram, bilet ˈbilɛt, mi mi, gips ɡips),
# but c s z dz n before an i become palatal (ci tɕi, zi ʑi, ni ɲi).
#
# The nasal vowels ą and ę are written by what follows, as in the cards of
# decks/pl (dziękuję dʑɛŋˈkujɛ): ɛm ɔm before p b, ɛn ɔn before t d ts dz tʂ dʐ,
# ɛɲ ɔɲ before tɕ dʑ, ɛŋ ɔŋ before k g, a plain ɛ ɔ before l ł, ɛ̃ ɔ̃ before a
# fricative or a sonorant, and at the end of a word ę is ɛ (wodę ˈvɔdɛ, as the
# cards write it) and ą is ɔ̃. An n before k or g is ŋ (angielski). Voicing:
# a voiced obstruent is voiceless at the end of a word and before a voiceless
# one, a voiceless one is voiced before a voiced one (not before w or rz,
# which do not pass their voicing back); w and rz are voiceless after a
# voiceless obstruent (przepraszam pʂɛpraˈʂam, kwiat kfjat); one-letter words
# without a vowel (w, z) are said with the next word (w porządku f pɔˈʐɔntku).
# The reading is the written word: Polish is Latin script, so no reading is
# made.
#
# Sources: Wikipedia, "Polish phonology" (consonants and vowels, the nasal
# vowels and their allophones, voicing assimilation, the softness of i,
# penultimate stress) and Wiktionary, "Appendix:Polish pronunciation". The
# placing of the mark before the longest group of consonants that can begin a
# syllable, the glides after lip consonants and the forms of the nasal vowels
# before the letters above are the engine's own rules, read off the first
# cards of decks/pl (the exceptions are listed in the pull request that added
# this engine).
#
# Stress is penultimate unless told otherwise. The engine takes it from:
#  1. the text itself: a combining acute U+0301 after the stressed vowel
#     (`muzýka`), or á é í ú ý;
#  2. a *hint*: the same words with their stress marked as in (1); used only
#     if, with its marks removed, it is the text;
#  3. else the second-last syllable, which is right for nearly every native
#     word, and a word of one syllable is unmarked. The exceptions (muzyka,
#     uniwersytet, matematyka, most words in -yka -ika -ologia, the
#     compound numbers and some loan words) need a mark or a hint.
# Known limits: dz is always one sound (podziemny, odzew); rz is always
# one sound; no voicing across a word boundary except for the one-letter
# words w and z; ch is not voiced before a voiced consonant; a doubled
# consonant is kept as written (Anna anna); vowels side by side (Europa,
# nauka) are two syllables, so the penultimate rule is wrong for the loan
# words that say them as one; foreign letters q v x are refused with
# CannotRead.

_PL_VOWELS = set("aąeęioóuy")
_PL_LETTERS = set("aąbcćdeęfghijklłmnńoóprsśtuwyzźż")
_PL_PUNCT = set(".,?!;:\"“”«»()…-–—")
_PL_ACUTE = "́"
_PL_STRESSED = {"á": "a", "é": "e", "í": "i", "ú": "u", "ý": "y"}
_PL_BASE = {"b": "b", "c": "ts", "ć": "tɕ", "d": "d", "f": "f", "g": "ɡ",
            "h": "x", "j": "j", "k": "k", "l": "l", "ł": "w", "m": "m",
            "n": "n", "ń": "ɲ", "p": "p", "r": "r", "s": "s", "ś": "ɕ",
            "t": "t", "w": "v", "z": "z", "ź": "ʑ", "ż": "ʐ"}
_PL_VOWEL_IPA = {"a": "a", "e": "ɛ", "i": "i", "o": "ɔ", "ó": "u", "u": "u",
                 "y": "ɨ"}
_PL_NASAL = {"ą": "ɔ", "ę": "ɛ"}
_PL_DEVOICE = {"b": "p", "d": "t", "ɡ": "k", "v": "f", "z": "s", "ʑ": "ɕ",
               "ʐ": "ʂ", "dz": "ts", "dʑ": "tɕ", "dʐ": "tʂ"}
_PL_VOICE = {v: k for k, v in _PL_DEVOICE.items()}
_PL_OBSTRUENT = set(_PL_DEVOICE) | set(_PL_VOICE) | {"x"}
_PL_PALATAL = {"ts": "tɕ", "s": "ɕ", "z": "ʑ", "dz": "dʑ", "n": "ɲ"}
_PL_LABIAL = {"p", "b", "f", "v", "m"}
_PL_VELAR = {"k", "ɡ", "x"}
_PL_ONSET_A = {"p", "b", "t", "d", "k", "ɡ", "f", "v", "s", "z", "x", "ʂ",
               "ʐ", "ɕ", "ʑ"}
_PL_ONSET_B = {"r", "l", "v", "w", "m", "n", "ɲ", "j"}


@dataclass
class _PlTok:
    kind: str                   # "C" or "V"
    ipa: str
    stressed: bool = False
    letter: str = ""            # the plain letter of c s z dz n, for i
    palatal: bool = False       # a letter already palatal: ś ć ź ń dź
    prog: bool = False          # w and rz: devoiced after a voiceless one
    nasal: str = ""             # ɛ or ɔ for ę and ą, until resolved


def _pl_check(text: str) -> None:
    for c in text.lower():
        if (c.isspace() or c in _PL_PUNCT or c == _PL_ACUTE
                or c in _PL_LETTERS or c in _PL_STRESSED):
            continue
        raise CannotRead(f"not a Polish letter: {c!r}")


def _pl_words(text: str) -> list[str]:
    return "".join(" " if c in _PL_PUNCT else c for c in text).split()


def _pl_parse(word: str) -> tuple[list[str], int | None]:
    """A word's letters, and the index of its marked vowel, if any."""
    letters: list[str] = []
    stress: int | None = None
    for c in word:
        if c == _PL_ACUTE:
            if letters and letters[-1] in _PL_VOWELS:
                stress = len(letters) - 1
        elif c in _PL_STRESSED:
            stress = len(letters)
            letters.append(_PL_STRESSED[c])
        else:
            letters.append(c)
    return letters, stress


def _pl_hint_words(words: list[str], hint: str | None) -> list[str]:
    if not hint:
        return []
    hints = _pl_words(unicodedata.normalize("NFC", hint).lower())
    if len(hints) != len(words) or any(
            _pl_parse(h)[0] != _pl_parse(w)[0] for h, w in zip(hints, words)):
        return []
    return hints


def _pl_tokens(ls: list[str], stress: int | None) -> list[_PlTok]:
    """One word's sounds, before the context rules (voicing, nasals)."""
    toks: list[_PlTok] = []
    i, n = 0, len(ls)
    while i < n:
        c = ls[i]
        nxt = ls[i + 1] if i + 1 < n else ""
        pair = c + nxt
        if c in _PL_NASAL:
            toks.append(_PlTok("V", "", i == stress, nasal=_PL_NASAL[c]))
        elif c == "i":
            _pl_soft_i(toks, nxt in _PL_VOWELS, i == stress)
        elif c in _PL_VOWEL_IPA:
            toks.append(_PlTok("V", _PL_VOWEL_IPA[c], i == stress))
        elif pair == "ch":
            toks.append(_PlTok("C", "x"))
            i += 1
        elif pair == "cz":
            toks.append(_PlTok("C", "tʂ"))
            i += 1
        elif pair == "sz":
            toks.append(_PlTok("C", "ʂ"))
            i += 1
        elif pair == "rz":
            toks.append(_PlTok("C", "ʐ", prog=True))
            i += 1
        elif pair == "dź":
            toks.append(_PlTok("C", "dʑ", palatal=True))
            i += 1
        elif pair == "dż":
            toks.append(_PlTok("C", "dʐ"))
            i += 1
        elif pair == "dz":
            toks.append(_PlTok("C", "dz", letter="dz"))
            i += 1
        else:
            toks.append(_PlTok("C", _PL_BASE[c], letter=c if c in "csznd"
                               else "", palatal=c in "ćńśź", prog=c == "w"))
            if c == "c":
                toks[-1].letter = "ts"
        i += 1
    return _pl_merge(toks)


_PL_AFFRICATES = ({"tɕ", "dʑ"}, {"tʂ", "dʐ"}, {"ts", "dz"})


def _pl_merge(toks: list[_PlTok]) -> list[_PlTok]:
    """An affricate before one of the same place is one sound (pięćdziesiąt
    pjɛɲˈdʑɛɕɔnt, not dʑdʑ), and ć before s is ts (pięćset)."""
    out: list[_PlTok] = []
    for t in toks:
        prev = out[-1] if out else None
        if prev is not None and prev.kind == "C" and t.kind == "C":
            if any(prev.ipa in g and t.ipa in g for g in _PL_AFFRICATES):
                out.pop()
            elif prev.ipa == "tɕ" and t.ipa == "s":
                out.pop()
                t = _PlTok("C", "ts", palatal=True)
        out.append(t)
    return out


def _pl_soft_i(toks: list[_PlTok], before_vowel: bool, stressed: bool
               ) -> None:
    """Add the letter i: a vowel, or a softness mark before a vowel."""
    prev = toks[-1] if toks and toks[-1].kind == "C" else None
    if prev is not None and prev.letter in _PL_PALATAL:
        prev.ipa = _PL_PALATAL[prev.letter]
        prev.letter, prev.palatal = "", True
        if not before_vowel:
            toks.append(_PlTok("V", "i", stressed))
        return
    if not before_vowel:
        toks.append(_PlTok("V", "i", stressed))
        return
    if prev is None:
        toks.append(_PlTok("C", "j"))       # at the start or after a vowel
    elif prev.palatal or prev.ipa == "j":
        pass                                # already soft: the i is only a mark
    else:
        toks.append(_PlTok("C", "j"))


def _pl_base(t: _PlTok) -> str:
    return t.ipa.rstrip("ʲ")


def _pl_flip(t: _PlTok, table: dict[str, str]) -> None:
    base = _pl_base(t)
    if base in table:
        t.ipa = table[base] + t.ipa[len(base):]


def _pl_is_obstruent(t: _PlTok) -> bool:
    return t.kind == "C" and _pl_base(t) in _PL_OBSTRUENT


def _pl_voicing(toks: list[_PlTok]) -> None:
    """Voicing: w and rz after a voiceless obstruent, final devoicing, and
    assimilation of a cluster to its last obstruent (a voiced w or rz does
    not pass its voicing back)."""
    n = len(toks)
    for j in range(1, n):
        if (toks[j].prog and _pl_is_obstruent(toks[j - 1])
                and _pl_base(toks[j - 1]) not in _PL_DEVOICE):
            _pl_flip(toks[j], _PL_DEVOICE)
    if n and _pl_is_obstruent(toks[-1]):
        _pl_flip(toks[-1], _PL_DEVOICE)
    for j in range(n - 2, -1, -1):
        a, b = toks[j], toks[j + 1]
        if not (_pl_is_obstruent(a) and _pl_is_obstruent(b)):
            continue
        base = _pl_base(b)
        if base == "x":
            _pl_flip(a, _PL_DEVOICE)
        elif base in _PL_DEVOICE:
            if not b.prog:
                _pl_flip(a, _PL_VOICE)
        else:
            _pl_flip(a, _PL_DEVOICE)


def _pl_nasals(toks: list[_PlTok]) -> list[_PlTok]:
    """Write ą and ę by what follows, and n before k g as ŋ."""
    out: list[_PlTok] = []
    for j, t in enumerate(toks):
        nxt = _pl_base(toks[j + 1]) if j + 1 < len(toks) else ""
        if t.ipa == "n" and nxt in ("k", "ɡ"):
            t.ipa = "ŋ"
        if not t.nasal:
            out.append(t)
            continue
        v = t.nasal
        if not nxt:
            out.append(_PlTok("V", v if v == "ɛ" else "ɔ̃", t.stressed))
            continue
        if nxt in ("p", "b"):
            nas = "m"
        elif nxt == "ts" and toks[j + 1].palatal:
            nas = "ɲ"                       # pięćset: the ć shows
        elif nxt in ("t", "d", "ts", "dz", "tʂ", "dʐ"):
            nas = "n"
        elif nxt in ("tɕ", "dʑ"):
            nas = "ɲ"
        elif nxt in ("k", "ɡ"):
            nas = "ŋ"
        elif nxt in ("l", "w"):
            nas = ""
        else:
            out.append(_PlTok("V", v + "̃", t.stressed))
            continue
        out.append(_PlTok("V", v, t.stressed))
        if nas:
            out.append(_PlTok("C", nas))
    return out


def _pl_legal(cl: list[str]) -> bool:
    """Whether the consonants can begin a syllable together."""
    if len(cl) == 1:
        return True
    return (len(cl) == 2 and cl[0].rstrip("ʲ") in _PL_ONSET_A
            and cl[1].rstrip("ʲ") in _PL_ONSET_B)


def _pl_stress_at(w: list[_PlTok]) -> int | None:
    """Where the mark goes in a word's tokens (None for no mark)."""
    vowels = [k for k, t in enumerate(w) if t.kind == "V"]
    if len(vowels) < 2:
        return None
    marked = [k for k in vowels if w[k].stressed]
    at = marked[0] if marked else vowels[-2]
    start = at
    while start > 0 and w[start - 1].kind == "C":
        start -= 1
    if start == 0:
        return 0                    # the whole initial cluster: mnożyć
    run = [t.ipa for t in w[start:at]]
    for b in range(len(run)):
        if _pl_legal(run[b:]):
            return start + b
    return at


def _pl_ipa(text: str, hint: str | None) -> str:
    text = unicodedata.normalize("NFC", text).lower()
    _pl_check(text)
    words = _pl_words(text)
    hints = _pl_hint_words(words, hint)
    out: list[str] = []
    group: list[tuple[list[_PlTok], bool]] = []
    for k, raw in enumerate(words):
        letters, stress = _pl_parse(raw)
        if stress is None and hints:
            stress = _pl_parse(hints[k])[1]
        toks = _pl_tokens(letters, stress)
        group.append((toks, not any(t.kind == "V" for t in toks)))
        if group[-1][1] and k + 1 < len(words):
            continue                # a word with no vowel joins the next
        flat = [t for g, _ in group for t in g]
        _pl_voicing(flat)
        parts: list[str] = []
        for g, _ in group:
            g[:] = _pl_nasals(g)
            at = _pl_stress_at(g)
            syl = [t.ipa for t in g]
            if at is not None:
                syl.insert(at, "ˈ")
            parts.append("".join(syl))
        out.extend(parts)
        group = []
    return " ".join(w for w in out if w)


def polish_ipa(text: str, hint: str | None = None) -> str:
    """Standard Polish, broad. [hint] is the text with its words' stress
    marked (an acute U+0301 after the stressed vowel); it is used only if,
    with its marks removed, it is the text. The limits and the stress rules
    are the section header's. Raises CannotRead for a letter Polish spelling
    does not use."""
    return _pl_ipa(text, hint)


def _polish(text: str, hint: str | None) -> Transcription:
    words = _pl_words(unicodedata.normalize("NFC", text).lower())
    fitted = not hint or bool(_pl_hint_words(words, hint))
    return Transcription(text, _pl_ipa(text, hint), fitted)


# --- Japanese, Korean, Mandarin and Toki Pona (#612) -------------------------

class CannotRead(ValueError):
    """A text the tables cannot read: Han characters with no romanisation
    to go by, or a script with no table here."""


# Hiragana to (Hepburn without macrons, IPA), as the Japanese decks write
# them: long vowels are doubled (`ohayou`, `ookii`), ん is `n`.
_KANA = {
    "あ": ("a", "a"), "い": ("i", "i"), "う": ("u", "ɯ"), "え": ("e", "e"),
    "お": ("o", "o"),
    "か": ("ka", "ka"), "き": ("ki", "ki"), "く": ("ku", "kɯ"),
    "け": ("ke", "ke"), "こ": ("ko", "ko"),
    "さ": ("sa", "sa"), "し": ("shi", "ɕi"), "す": ("su", "sɯ"),
    "せ": ("se", "se"), "そ": ("so", "so"),
    "た": ("ta", "ta"), "ち": ("chi", "tɕi"), "つ": ("tsu", "tsɯ"),
    "て": ("te", "te"), "と": ("to", "to"),
    "な": ("na", "na"), "に": ("ni", "ni"), "ぬ": ("nu", "nɯ"),
    "ね": ("ne", "ne"), "の": ("no", "no"),
    "は": ("ha", "ha"), "ひ": ("hi", "çi"), "ふ": ("fu", "ɸɯ"),
    "へ": ("he", "he"), "ほ": ("ho", "ho"),
    "ま": ("ma", "ma"), "み": ("mi", "mi"), "む": ("mu", "mɯ"),
    "め": ("me", "me"), "も": ("mo", "mo"),
    "や": ("ya", "ja"), "ゆ": ("yu", "jɯ"), "よ": ("yo", "jo"),
    "ら": ("ra", "ɾa"), "り": ("ri", "ɾi"), "る": ("ru", "ɾɯ"),
    "れ": ("re", "ɾe"), "ろ": ("ro", "ɾo"),
    "わ": ("wa", "wa"), "を": ("o", "o"),
    "が": ("ga", "ɡa"), "ぎ": ("gi", "ɡi"), "ぐ": ("gu", "ɡɯ"),
    "げ": ("ge", "ɡe"), "ご": ("go", "ɡo"),
    "ざ": ("za", "dza"), "じ": ("ji", "dʑi"), "ず": ("zu", "dzɯ"),
    "ぜ": ("ze", "dze"), "ぞ": ("zo", "dzo"),
    "だ": ("da", "da"), "ぢ": ("ji", "dʑi"), "づ": ("zu", "dzɯ"),
    "で": ("de", "de"), "ど": ("do", "do"),
    "ば": ("ba", "ba"), "び": ("bi", "bi"), "ぶ": ("bu", "bɯ"),
    "べ": ("be", "be"), "ぼ": ("bo", "bo"),
    "ぱ": ("pa", "pa"), "ぴ": ("pi", "pi"), "ぷ": ("pu", "pɯ"),
    "ぺ": ("pe", "pe"), "ぽ": ("po", "po"),
    "ゔ": ("vu", "vɯ"),
}
_SMALL_VOWELS = {"ぁ": "a", "ぃ": "i", "ぅ": "u", "ぇ": "e", "ぉ": "o"}
_SMALL_IPA = {"a": "a", "i": "i", "u": "ɯ", "e": "e", "o": "o"}
_YOON = {"ゃ": "a", "ゅ": "u", "ょ": "o"}
_YOON_IPA = {"a": "a", "u": "ɯ", "o": "o"}
# The three letters Hepburn writes whole before a small ya, yu or yo.
_YOON_WHOLE = {"shi": ("sh", "ɕ"), "chi": ("ch", "tɕ"), "ji": ("j", "dʑ")}
_YOON_IPA_STEM = {"hi": "ç", "ni": "ɲ", "ri": "ɾj"}
_KANA_PUNCT = {"。": ".", "、": ",", "？": "?", "！": "!", "，": ",",
               "．": ".", "・": " ", "　": " ", "「": "'", "」": "'"}
_LONG = {("a", "a"), ("i", "i"), ("u", "u"), ("e", "e"), ("e", "i"),
         ("o", "o"), ("o", "u")}
_HAN = ((0x3400, 0x4DBF), (0x4E00, 0x9FFF), (0xF900, 0xFAFF))


def kana_to_hiragana(text: str) -> str:
    """[text] with its katakana written as hiragana; ー is kept."""
    return "".join(chr(ord(c) - 0x60) if 0x30A1 <= ord(c) <= 0x30F6
                   else c for c in text)


def japanese(text: str) -> Transcription:
    """[text], in kana, as Hepburn letters without macrons and as IPA.

    Han characters cannot be read from their shape, so they raise
    CannotRead: the importer takes Wiktionary's romaji for them. は and へ
    are read `ha` and `he`; as particles they are `wa` and `e`, which only
    the sentence shows. ん is `n`, and `n'` before a vowel or y."""
    tokens: list[list[str]] = []      # [romaji, ipa, last vowel or ""]
    chars = list(kana_to_hiragana(text))
    sokuon = False
    i = 0
    while i < len(chars):
        c = chars[i]
        nxt = chars[i + 1] if i + 1 < len(chars) else ""
        if any(lo <= ord(c) <= hi for lo, hi in _HAN):
            raise CannotRead(text)
        if c in _KANA:
            rom, ipa = _KANA[c]
            if nxt in _YOON:
                v = _YOON[nxt]
                stem, ipa_stem = _YOON_WHOLE.get(
                    rom, (rom[:-1] + "y", _YOON_IPA_STEM.get(
                        # Hepburn's ASCII g must not leak into the IPA (#1428).
                        rom, rom[:-1].replace("g", "\u0261") + "j")))
                rom, ipa = stem + v, ipa_stem + _YOON_IPA[v]
                i += 1
            elif nxt in _SMALL_VOWELS:
                v = _SMALL_VOWELS[nxt]
                if rom == "u":
                    rom, ipa = "w" + v, "w" + _SMALL_IPA[v]
                else:
                    stem, ipa_stem = _YOON_WHOLE.get(
                        rom, (rom[:-1], ipa[:-1]))
                    rom, ipa = stem + v, ipa_stem + _SMALL_IPA[v]
                i += 1
            if sokuon:
                rom = ("t" if rom.startswith("ch") else rom[0]) + rom
                ipa = ipa[0] + ipa
                sokuon = False
            tokens.append([rom, ipa, rom[-1]])
        elif c == "っ":
            sokuon = True
        elif c == "ん":
            nxt_rom = _KANA.get(nxt, ("",))[0] if nxt else ""
            apostrophe = bool(nxt_rom) and nxt_rom[0] in "aiueoy" \
                or (nxt in _KANA and nxt_rom[:1] in "aiueoy")
            tokens.append(["n'" if apostrophe else "n", "ɴ", ""])
        elif c == "ー":
            if tokens and tokens[-1][2]:
                tokens[-1][0] += tokens[-1][2]
                tokens[-1][1] += "ː"
        elif c in _KANA_PUNCT:
            tokens.append([_KANA_PUNCT[c], "", ""])
        elif c.isascii() or c == " ":
            tokens.append([c, c if c.isalpha() or c == " " else "", ""])
        else:
            raise CannotRead(text)
        i += 1
    # A vowel after the same vowel, or o after u, is one long vowel.
    out: list[list[str]] = []
    for tok in tokens:
        prev = out[-1] if out else None
        if (prev and prev[2] and tok[0] in ("a", "i", "u", "e", "o")
                and (prev[2], tok[0]) in _LONG and not prev[1].endswith("ː")):
            prev[0] += tok[0]
            prev[1] += "ː"
            prev[2] = tok[0]
            continue
        out.append(tok)
    return Transcription("".join(t[0] for t in out).strip(),
                         "".join(t[1] for t in out).strip(), True)


# Revised Romanization of Korean. Initials, vowels and the sound each final
# letter has, in Unicode's order.
_HG_INITIAL = ["g", "kk", "n", "d", "tt", "r", "m", "b", "pp", "s", "ss", "",
               "j", "jj", "ch", "k", "t", "p", "h"]
_HG_VOWEL = ["a", "ae", "ya", "yae", "eo", "e", "yeo", "ye", "o", "wa", "wae",
             "oe", "yo", "u", "wo", "we", "wi", "yu", "eu", "ui", "i"]
_HG_FINAL = ["", "ㄱ", "ㄲ", "ㄳ", "ㄴ", "ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ", "ㄻ", "ㄼ",
             "ㄽ", "ㄾ", "ㄿ", "ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ", "ㅆ", "ㅇ", "ㅈ",
             "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]
_HG_INITIAL_JAMO = ["ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
                    "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]
# A final letter's parts, and how a single final letter is said at the end of
# a syllable.
_HG_PARTS = {"ㄳ": "ㄱㅅ", "ㄵ": "ㄴㅈ", "ㄶ": "ㄴㅎ", "ㄺ": "ㄹㄱ", "ㄻ": "ㄹㅁ",
             "ㄼ": "ㄹㅂ", "ㄽ": "ㄹㅅ", "ㄾ": "ㄹㅌ", "ㄿ": "ㄹㅍ", "ㅀ": "ㄹㅎ",
             "ㅄ": "ㅂㅅ"}
_HG_SAID = {"ㄲ": "ㄱ", "ㅋ": "ㄱ", "ㅅ": "ㄷ", "ㅆ": "ㄷ", "ㅈ": "ㄷ",
            "ㅊ": "ㄷ", "ㅌ": "ㄷ", "ㅍ": "ㅂ"}
_HG_CODA_ROM = {"ㄱ": "k", "ㄴ": "n", "ㄷ": "t", "ㄹ": "l", "ㅁ": "m",
                "ㅂ": "p", "ㅇ": "ng"}
_HG_ASPIRATE = {"ㄱ": "ㅋ", "ㄷ": "ㅌ", "ㅈ": "ㅊ", "ㅂ": "ㅍ"}
# A single obstruent final letter before ㅎ joins it into one aspirate (표준
# 발음법 12.2; Wikipedia, Korean phonology): 못하다 mot-ada, 젖히다 jeochida.
_HG_ASPIRATE_BEFORE_H = {"ㄱ": "ㅋ", "ㄲ": "ㅋ", "ㅋ": "ㅋ", "ㄷ": "ㅌ",
                         "ㅅ": "ㅌ", "ㅆ": "ㅌ", "ㅌ": "ㅌ", "ㅈ": "ㅊ",
                         "ㅊ": "ㅌ", "ㅂ": "ㅍ", "ㅍ": "ㅍ"}
_HG_NASAL = {"ㄱ": "ㅇ", "ㄷ": "ㄴ", "ㅂ": "ㅁ"}
_HG_INITIAL_ROM = dict(zip(_HG_INITIAL_JAMO, _HG_INITIAL)) | {"ㅍ": "p"}


# Broad phonemic IPA of Standard (Seoul) Korean, written beside the reading.
# Sources, read 2026-11-26: Wikipedia "Korean phonology" (phoneme inventory,
# fortition after obstruents, nasalisation, lateralisation, vowels) and
# Wiktionary Module:ko-pron (which writes tense stops with the ͈ mark and the
# glides j w ɰ). Conventions, one only:
#  - phonemic, no brackets, no syllable dots; words separated by single spaces
#    as in the reading; punctuation is dropped;
#  - stops and affricates, three ways: plain k t p tɕ, tense k͈ t͈ p͈ t͈ɕ (the
#    combining ͈ U+0348, as Wikipedia writes them), aspirated kʰ tʰ pʰ tɕʰ;
#    sibilants s and s͈; ㅎ h. Voicing between sonorants ([ɡ d b dʑ]), [ɕ]
#    before i and j, and the ㅎ allophones are narrow detail and not written;
#  - ㄹ is ɾ before a vowel and l at the end of a syllable, ll when two meet
#    (신라 is silla, as the reading has it);
#  - ㅇ at the end of a syllable is ŋ; the unreleased finals [k̚ t̚ p̚] are
#    written as the plain phonemes k t p (broad), as is every coda;
#  - vowels: a ʌ o u ɯ i; ㅐ and ㅔ are both e (the Seoul merger Wikipedia
#    gives, [e̞]); ㅚ ㅙ ㅞ are we, ㅟ is wi (Wikipedia: mostly diphthongs now);
#    ㅢ is ɰi, and i after a consonant (Wikipedia: merges into [i]); the glides
#    are j and w (ㅑ ja, ㅕ jʌ, ㅘ wa, ㅝ wʌ ...);
#  - the sound changes of the reading apply (liaison, nasalisation, ㄹ's
#    changes, ㅎ's aspiration, cluster reduction), and an obstruent coda
#    (k t p) tenses a plain ㄱ ㄷ ㅂ ㅅ ㅈ that follows it, in the same word
#    (학교 hakk͈jo; Wikipedia: "/kt/ is pronounced [k̚t͈]"; ㅅ and ㅈ are in its
#    realisation table, not its prose). The reading does not write tensing.
# NOT handled (no source read, or not a letter-by-letter rule): tensing after
# a verb stem's ㄴ ㅁ (신다) and in compounds or after a Sino-Korean ㄹ
# (발달); ㄷ ㅌ + 이 palatalisation (같이 → 가치); ㅎ weakening between vowels;
# word-initial ㄹ said n or dropped (native) vs ɾ (loans); ㅢ as the particle
# "of" said e; ㅈ ㅉ ㅊ + glide (져 is tɕʌ, written tɕjʌ here); vowel length;
# ㄼ ㄺ ㄿ's second letter before a vowel-less suffix in particular words.
_HG_IPA_ONSET = {"ㄱ": "k", "ㄲ": "k͈", "ㄴ": "n", "ㄷ": "t", "ㄸ": "t͈",
                 "ㄹ": "ɾ", "ㅁ": "m", "ㅂ": "p", "ㅃ": "p͈", "ㅅ": "s",
                 "ㅆ": "s͈", "ㅇ": "", "ㅈ": "tɕ", "ㅉ": "t͈ɕ", "ㅊ": "tɕʰ",
                 "ㅋ": "kʰ", "ㅌ": "tʰ", "ㅍ": "pʰ", "ㅎ": "h"}
_HG_IPA_CODA = {"ㄱ": "k", "ㄴ": "n", "ㄷ": "t", "ㄹ": "l", "ㅁ": "m",
                "ㅂ": "p", "ㅇ": "ŋ", "ㅎ": "", "": ""}
_HG_IPA_TENSE = {"ㄱ": "ㄲ", "ㄷ": "ㄸ", "ㅂ": "ㅃ", "ㅅ": "ㅆ", "ㅈ": "ㅉ"}
# In _HG_VOWEL's order (ㅏ ㅐ ㅑ ㅒ ㅓ ㅔ ㅕ ㅖ ㅗ ㅘ ㅙ ㅚ ㅛ ㅜ ㅝ ㅞ ㅟ ㅠ ㅡ ㅢ ㅣ).
_HG_IPA_VOWEL = ["a", "e", "ja", "je", "ʌ", "e", "jʌ", "je", "o", "wa", "we",
                 "we", "jo", "u", "wʌ", "we", "wi", "ju", "ɯ", "ɰi", "i"]


def _hg_coda_said(final: str) -> str:
    """The one consonant letter a (possibly double) final letter is said as at
    the end of a syllable, by the same choices the reading makes."""
    parts = _HG_PARTS.get(final, final)
    if len(parts) == 2 and parts != "ㄹㅁ":
        parts = parts[0] if parts[0] != "ㄹ" or parts[1] in "ㅅㅌㅎ" else (
            "ㄱ" if parts == "ㄹㄱ" else "ㄹ" if parts == "ㄹㅂ" else "ㅂ")
    elif parts == "ㄹㅁ":
        parts = "ㅁ"
    return _HG_SAID.get(parts, parts)


def _hangul_word(word: str) -> str:
    """One word's Revised Romanization (see _hangul_word_both)."""
    return _hangul_word_both(word)[0]


def _hangul_word_both(word: str) -> tuple[str, str]:
    """A word's Revised Romanization and broad IPA, with the sound changes
    between its syllables: liaison (`한국어` hangugeo), nasalisation (`학문` hangmun),
    ㄹ's changes (`신라` silla, `종로` jongno) and ㅎ's (`좋다` jota). Tensing
    is not written, as the standard has it."""
    syl = []   # [initial jamo, vowel romanised, final jamo(s) or ""]
    vow = []   # each syllable's vowel index into _HG_VOWEL, None for others
    for ch in word:
        n = ord(ch) - 0xAC00
        if 0 <= n < 11172:
            syl.append([_HG_INITIAL_JAMO[n // 588],
                        _HG_VOWEL[n % 588 // 28], _HG_FINAL[n % 28]])
            vow.append(n % 588 // 28)
        else:
            syl.append([None, ch, ""])
            vow.append(None)
    for k in range(len(syl) - 1):
        a, b = syl[k], syl[k + 1]
        if a[0] is None or b[0] is None or not a[2]:
            continue
        coda = a[2]
        if b[0] == "ㅇ":
            if coda == "ㅇ":
                continue
            parts = _HG_PARTS.get(coda, coda)
            if parts[-1] == "ㅎ":
                parts = parts[:-1]
                a[2] = parts
                continue
            b[0] = parts[-1]
            a[2] = parts[:-1]
            continue
        parts = _HG_PARTS.get(coda, coda)
        if parts[-1] == "ㅎ" and b[0] in _HG_ASPIRATE:
            b[0] = _HG_ASPIRATE[b[0]]
            a[2] = parts[:-1]
            continue
        if b[0] == "ㅎ" and parts[-1] in _HG_ASPIRATE:
            b[0] = _HG_ASPIRATE[parts[-1]]
            a[2] = parts[:-1] if len(parts) > 1 else ""
            continue
        if b[0] == "ㅎ" and len(parts) == 1 and parts in _HG_ASPIRATE_BEFORE_H:
            b[0] = _HG_ASPIRATE_BEFORE_H[parts]
            a[2] = ""
            continue
        if len(parts) == 2 and parts not in ("ㄹㅁ",):
            # Of two final letters, the first is said, except ㄺ ㄻ ㄼ ㄿ's
            # second in some words; the standard's common case.
            parts = parts[0] if parts[0] != "ㄹ" or parts[1] in "ㅅㅌㅎ" else (
                "ㅁ" if parts == "ㄹㅁ" else "ㄱ" if parts == "ㄹㄱ" else
                "ㄹ" if parts == "ㄹㅂ" else "ㅂ")
        elif parts == "ㄹㅁ":
            parts = "ㅁ"
        coda = _HG_SAID.get(parts, parts)
        init = b[0]
        if init in ("ㄴ", "ㅁ") and coda in _HG_NASAL:
            coda = _HG_NASAL[coda]
        elif init == "ㄹ":
            if coda in ("ㅁ", "ㅇ"):
                b[0] = "ㄴ"
            elif coda in ("ㄱ", "ㅂ"):
                coda = _HG_NASAL[coda]
                b[0] = "ㄴ"
            elif coda == "ㄴ":
                coda = "ㄹ"
        elif init == "ㄴ" and coda == "ㄹ":
            b[0] = "ㄹ"
        a[2] = coda
    out = []
    ipa = []
    for k, (init, vowel, final) in enumerate(syl):
        if init is None:
            out.append(vowel)
            if not unicodedata.category(vowel).startswith("P"):
                ipa.append(vowel)
            continue
        rom = _HG_INITIAL_ROM[init]
        after_l = bool(k and syl[k - 1][2] == "ㄹ")
        if init == "ㄹ" and after_l:
            rom = "l"
        out.append(rom + vowel)
        for jamo in _HG_PARTS.get(final, final):
            jamo = _HG_SAID.get(jamo, jamo)
            out.append(_HG_CODA_ROM.get(jamo, ""))
        # The IPA: tense a plain onset after an obstruent coda of the
        # syllable before, ㄹㄹ is ll, ㅢ after a consonant is i.
        onset = init
        prev_coda = (_hg_coda_said(syl[k - 1][2])
                     if k and syl[k - 1][0] is not None else "")
        if prev_coda in ("ㄱ", "ㄷ", "ㅂ") and onset in _HG_IPA_TENSE:
            onset = _HG_IPA_TENSE[onset]
        sound = _HG_IPA_ONSET[onset]
        if onset == "ㄹ" and after_l:
            sound = "l"
        v = vow[k]
        vsound = "i" if v == 19 and onset != "ㅇ" else _HG_IPA_VOWEL[v]
        ipa.append(sound + vsound + _HG_IPA_CODA[_hg_coda_said(final)])
    return "".join(out), "".join(ipa)


def korean(text: str) -> Transcription:
    """[text] in Hangul, in the Revised Romanization the Korean decks use.
    Spaces end a word: no change runs across them."""
    if any(ord(c) > 0x7F and not 0xAC00 <= ord(c) <= 0xD7A3
           and not unicodedata.category(c).startswith("P") for c in text):
        raise CannotRead(text)
    both = [_hangul_word_both(w) for w in text.split(" ")]
    return Transcription(" ".join(r for r, _ in both),
                         " ".join(i for _, i in both if i), True)


# --- Mandarin ----------------------------------------------------------------

# Pinyin cannot be derived from characters, so a card's reading is the hint
# (Wiktionary's pinyin with tone marks, as it was given; sandhi is not
# applied, a card writes the citation tones except 不 and 一, written as said).
# The broad IPA is derived from that pinyin, deterministically, by the tables
# below (wiki: Deck-Work-Queue-ZH, section 4). Conventions:
#  - phonemic, no brackets, no tie bars, no syllable dots; a pinyin word is one
#    IPA word and the words stay separated by single spaces, as in the reading;
#    punctuation is dropped (`,` `.` `?` and the like), as in the other courses;
#  - every syllable ends in its tone, so the string is unambiguous without
#    dots: Chao tone letters for the citation tones (1 ˥˥, 2 ˧˥, 3 ˨˩˦,
#    4 ˥˩), as the Cantonese and Vietnamese decks do, and ˙ (U+02D9, the
#    light-tone mark) for the neutral tone, whose pitch depends on the tone
#    before it (the narrow rules give it one);
#  - initials: b p m f d t n l g k h = p pʰ m f t tʰ n l k kʰ x, j q x = tɕ
#    tɕʰ ɕ, zh ch sh = ʈʂ ʈʂʰ ʂ, r = ɻ, z c s = ts tsʰ s (Wikipedia, Standard
#    Chinese phonology: r is [ʐ ~ ɻ]; the broad form takes ɻ);
#  - the apical "vowels" of zhi chi shi ri zi ci si are written ɨ (the
#    alternative analysis Wikipedia gives); the narrow rules make them ɹ̩ and ɻ̩;
#  - e is ɤ, and ə in a neutral-tone syllable (de, le, me); ê is ɛ; en eng are
#    ən əŋ; ong is ʊŋ; ie üe ian üan have ɛ; ai ei ao ou are ai ei au ou;
#  - the glides are j w ɥ: ya ye you yan = ja jɛ jou jɛn, wo wei wen = wo wei
#    wən, yue yuan = ɥɛ ɥɛn; y and w are spellings, not sounds;
#  - the spellings are undone first: ü is written u after j q x y (ju qu xu
#    yu), uo is written o after b p m f (bo = pwo), and iu ui un are iou uei
#    uen (yin ying and jin are in iŋ... as written);
#  - erhua (a final r, 花儿 huār) follows Wikipedia, Erhua: the coda i or n is
#    deleted, ŋ nasalises the vowel, and the rhotic ɻ or ɚ ends the syllable
#    (shìr = ʂɚ˥˩); the standalone syllable er is ɚ.
ZH_INITIALS = ("zh", "ch", "sh", "b", "p", "m", "f", "d", "t", "n", "l", "g",
               "k", "h", "j", "q", "x", "r", "z", "c", "s", "y", "w")
ZH_INITIAL_IPA = {
    "b": "p", "p": "pʰ", "m": "m", "f": "f", "d": "t", "t": "tʰ", "n": "n",
    "l": "l", "g": "k", "k": "kʰ", "h": "x", "j": "tɕ", "q": "tɕʰ",
    "x": "ɕ", "zh": "ʈʂ", "ch": "ʈʂʰ", "sh": "ʂ", "r": "ɻ", "z": "ts",
    "c": "tsʰ", "s": "s", "": "",
}
# The full (unabbreviated) finals, with y and w and the shortenings undone.
ZH_FINAL_IPA = {
    "a": "a", "o": "o", "e": "ɤ", "ê": "ɛ", "ai": "ai", "ei": "ei",
    "ao": "au", "ou": "ou", "an": "an", "en": "ən", "ang": "aŋ",
    "eng": "əŋ", "ong": "ʊŋ", "er": "ɚ",
    "i": "i", "ia": "ja", "ie": "jɛ", "iao": "jau", "iou": "jou",
    "ian": "jɛn", "in": "in", "iang": "jaŋ", "ing": "iŋ", "iong": "jʊŋ",
    "u": "u", "ua": "wa", "uo": "wo", "uai": "wai", "uei": "wei",
    "uan": "wan", "uen": "wən", "uang": "waŋ", "ueng": "wəŋ",
    "ü": "y", "üe": "ɥɛ", "üan": "ɥɛn", "ün": "yn",
    "io": "jo",
}
# The same finals said with a final r (Wikipedia, Erhua, its chart with the
# rhotic mark ʵ written ɻ). The apical i is handled apart (ɚ).
ZH_ERHUA_IPA = {
    "a": "aɻ", "o": "oɻ", "e": "ɤɻ", "ai": "ɐɻ", "ei": "ɚ", "ao": "auɻ",
    "ou": "ouɻ", "an": "ɐɻ", "en": "ɚ", "ang": "ɑ̃ɻ",
    "eng": "ɤ̃ɻ", "i": "jɚ", "ia": "jaɻ", "ie": "jɛɻ", "iao": "jauɻ",
    "iou": "jouɻ", "ian": "jɐɻ", "in": "jɚ", "iang": "jɑ̃ɻ",
    "ing": "jɤ̃ɻ", "u": "uɻ", "ua": "waɻ", "uo": "woɻ", "uai": "wɐɻ",
    "uei": "wɚ", "uan": "wɐɻ", "uen": "wɚ", "uang": "wɑ̃ɻ",
    "ong": "ʊ̃ɻ", "ü": "ɥɚ", "üe": "ɥɛɻ", "üan": "ɥɐɻ", "ün": "ɥɚ",
    "iong": "jʊ̃ɻ", "er": "ɚ", "ê": "ɛɻ",
}
ZH_TONE_LETTERS = {1: "˥˥", 2: "˧˥", 3: "˨˩˦", 4: "˥˩", 0: "˙"}
ZH_TONE_MARKS = {"̄": 1, "́": 2, "̌": 3, "̀": 4}
ZH_APICAL = ("zh", "ch", "sh", "r", "z", "c", "s")
ZH_PUNCT = ".,;:!?…\"“”‘’()[]、，。！？；：—-"


def _zh_full_final(initial: str, written: str) -> tuple[str, str] | None:
    """The (initial, full final) a written pinyin syllable [initial]+[written]
    is, with the spellings undone, or None when the final is not one."""
    if initial == "y":
        # yi yin ying keep their i; ya ye yao you yan yang yong yo add it; yu
        # yue yuan yun are ü.
        if written[:1] == "i":
            full = written
        elif written[:1] in ("u", "ü"):
            full = "ü" + written[1:]
        else:
            full = "i" + written
        initial = ""
    elif initial == "w":
        full = written if written == "u" else "u" + written
        initial = ""
    elif initial in ("j", "q", "x") and written[:1] in ("u", "ü"):
        full = "ü" + written[1:]        # ju jue juan jun
    elif initial in ("b", "p", "m", "f") and written == "o":
        full = "uo"                     # bo is pwo
    else:
        full = written
        if initial and full in ("iu", "ui", "un"):
            full = {"iu": "iou", "ui": "uei", "un": "uen"}[full]
    if full == "er" and initial:
        return None                     # er is a syllable of its own: ger is g + er
    return (initial, full) if full in ZH_FINAL_IPA else None


def _zh_segment(letters: list[str], i: int, first: bool
                ) -> list[tuple[int, int, str, str]] | None:
    """The syllables (start, end, initial, full final) of letters[i:], longest
    syllable first, or None. Only a word's first syllable, or one after an
    apostrophe, may begin with a vowel: `dangan` is dan gan, `xi'an` xi an."""
    if i == len(letters):
        return []
    if letters[i] == "'":
        return _zh_segment(letters, i + 1, True)
    for end in range(min(len(letters), i + 6), i, -1):
        piece = "".join(letters[i:end])
        if "'" in piece:
            continue
        for initial in ZH_INITIALS + ("",):
            if initial and not piece.startswith(initial):
                continue
            if not initial and not first:
                continue
            written = piece[len(initial):]
            if not written:
                continue
            found = _zh_full_final(initial, written)
            if found is None:
                continue
            rest = _zh_segment(letters, end, False)
            if rest is not None:
                return [(i, end, found[0], found[1])] + rest
    return None


def _zh_word_ipa(word: str) -> str:
    """The broad IPA of one pinyin word (no spaces), or ValueError."""
    letters: list[str] = []
    tone_at: dict[int, int] = {}
    word = word.replace("\u2019", "'")
    for ch in unicodedata.normalize("NFD", word.lower()):
        if ch in ZH_TONE_MARKS:
            if not letters:
                raise ValueError(word)
            tone_at[len(letters) - 1] = ZH_TONE_MARKS[ch]
        elif ch == "̈" and letters and letters[-1] == "u":
            letters[-1] = "ü"
        elif ch == "̂" and letters and letters[-1] == "e":
            letters[-1] = "ê"
        elif ch == "'" or ("a" <= ch <= "z"):
            letters.append(ch)
        else:
            raise ValueError(word)
    erhua = False
    syllables = _zh_segment(letters, 0, True)
    if syllables is None and letters[-1:] == ["r"] and len(letters) > 1:
        syllables = _zh_segment(letters[:-1], 0, True)
        erhua = syllables is not None
    if not syllables:
        raise ValueError(word)
    out = []
    for n, (a, b, initial, final) in enumerate(syllables):
        tone = next((t for k, t in tone_at.items() if a <= k < b), 0)
        if erhua and n == len(syllables) - 1:
            if final == "i" and initial in ZH_APICAL:
                nucleus = "ɚ"
            elif final in ZH_ERHUA_IPA:
                nucleus = ZH_ERHUA_IPA[final]
            else:
                raise ValueError(word)
        elif final == "i" and initial in ZH_APICAL:
            nucleus = "ɨ"
        elif final == "e" and tone == 0:
            nucleus = "ə"
        else:
            nucleus = ZH_FINAL_IPA[final]
        out.append(ZH_INITIAL_IPA[initial] + nucleus + ZH_TONE_LETTERS[tone])
    return "".join(out)


def mandarin_ipa(pinyin: str) -> str:
    """The broad IPA of [pinyin] (tone-marked, words separated by spaces),
    punctuation dropped; ValueError naming the word it cannot read."""
    words = []
    for token in unicodedata.normalize("NFC", pinyin).split():
        token = token.strip(ZH_PUNCT)
        if token:
            words.append(_zh_word_ipa(token))
    return unicodedata.normalize("NFC", " ".join(words))


def mandarin(text: str, hint: str | None) -> Transcription:
    """Pinyin cannot be derived from characters, so the reading is the hint's:
    Wiktionary's, with its tone marks, as it was given. Sandhi is not
    applied; a card writes the citation tones. The broad IPA is derived from
    that pinyin (`mandarin_ipa`); a pinyin it cannot read gives an empty IPA,
    `fitted` false and a note naming the word. The narrow IPA (the `phonetic`
    field) is not made here: tools/derive_phonetic.py writes it from the broad
    IPA by decks/zh/zh-phonetics.yaml."""
    if not hint or not hint.strip():
        raise CannotRead(text)
    reading = unicodedata.normalize("NFC", hint.strip())
    try:
        return Transcription(reading, mandarin_ipa(reading), True)
    except ValueError as e:
        return Transcription(reading, "", False,
                             [f"pinyin not read: {e}"])


def toki_pona(text: str) -> Transcription:
    """Toki Pona is written as it is said: no reading is needed, and its
    IPA puts stress on the first syllable of a word of two or more. The
    letters are the IPA's, except that a capital marks a name."""
    out = []
    for w in re.findall(r"[^\W\d_]+", text.lower()):
        vowels = sum(c in "aeiou" for c in w)
        out.append(("ˈ" if vowels > 1 else "") + w)
    return Transcription(text, " ".join(out), True)


# --- Malayalam ---------------------------------------------------------------

# Malayalam is written as it is said, so it is read from its letters with no
# hint (the hint is ignored). The decks' conventions, from the Malayalam
# decks and their review queue:
#  - a geminate (ക്ക, ത്ത, ന്ന) is written and said doubled: kk, tt, nn;
#    a vowel is long (ː) where it is written long, and a consonant never is;
#  - the inherent vowel is written a and said [ə], except when it is the
#    word's last vowel, which is [a]; the vowel-less ് ending a word
#    (samvruthokaram) is not written or said;
#  - ṇ is [ɳ], ṟ and r are the tap [ɾ], ḻ is [ɻ], ḷ is [ɭ], ന is n and the
#    chillu ൻ is ṉ, also [n]; ം is ṁ, said [m];
#  - ന്റ is nṟ, said [nt̪ɾ]; റ്റ is ṟṟ, said [tt]; after സ് (സ്റ്റ, as
#    in English st) it is ṭ, said [ʈ].
ML_VOWEL_SIGNS = {"S", "V", "I"}


def malayalam(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Malayalam's letters. The narrow
    IPA (the `phonetic` field) is not made here: tools/derive_phonetic.py
    writes it from the broad IPA by the language's rules file. The one
    thing the letters do not say is whether ഫ is [pʰ] or [f], as it is in
    words from English: a hint that has an f for it makes it f."""
    units = parse(text, "ml")
    words: list[list[Unit]] = [[]]
    for u in units:
        if u.kind == "SP":
            words.append([])
        else:
            words[-1].append(u)
    hints = (hint or "").lower().split()
    if len(hints) != len(words):
        hints = [""] * len(words)
    out_iso: list[str] = []
    out_ipa: list[str] = []
    for word, typed in zip(words, hints):
        if "f" in typed:
            for u in word:
                if u.kind == "C" and u.letter == "ph":
                    u.fixed = ("f", "f", ["f"])
        iso, ipa = _malayalam_word(word)
        out_iso.append(iso)
        if ipa:
            out_ipa.append(ipa)
    reading = _tidy(" ".join(out_iso))
    return Transcription(
        reading, unicodedata.normalize("NFC", " ".join(out_ipa)), True)


def _malayalam_word(units: list[Unit]) -> tuple[str, str]:
    # The word's last vowel keeps its [a]; earlier inherent vowels are [ə].
    last = max((k for k, u in enumerate(units) if u.kind in ML_VOWEL_SIGNS),
               default=-1)
    iso: list[str] = []
    ipa: list[str] = []
    skip_next = False
    for k, u in enumerate(units):
        if skip_next:
            skip_next = False
            continue
        nxt = units[k + 1] if k + 1 < len(units) else None
        prev = units[k - 1] if k > 0 else None
        if u.kind == "C":
            i_iso, i_ipa = (u.fixed[0], u.fixed[1]) if u.fixed else \
                consonant(u.letter, "ml")
            joined = nxt is not None and nxt.kind == "C"
            if joined and nxt.letter == u.letter and u.letter.endswith("h"):
                # ഖ്ഖ, a held kh, is said kkh.
                i_iso, i_ipa = i_iso[:-1], i_ipa.rstrip("ʰʱ")
            if joined and u.letter == "ṟ" and nxt.letter == "ṟ":
                if prev is not None and prev.kind == "C" and \
                        prev.letter == "s":
                    # സ്റ്റ: st, as in station.
                    iso.append("ṭ")
                    ipa.append("ʈ")
                    skip_next = True
                    continue
                i_ipa = "t"
            elif u.letter == "ṟ" and prev is not None and \
                    prev.kind == "C" and prev.letter == "ṟ":
                i_ipa = "t"
            elif u.letter == "ch" and prev is not None and \
                    prev.kind == "C" and prev.letter == "c":
                # ച്ഛ (acchan) is said as a held ച, with no breath.
                i_ipa = "tʃ"
            elif u.letter == "ṟ" and prev is not None and \
                    prev.kind == "C" and prev.letter == "n":
                # ന്റ: a stop and a tap after the n.
                i_ipa = "t̪ɾ"
            iso.append(i_iso)
            ipa.append(i_ipa)
        elif u.kind in ("V", "S", "I"):
            letter = "a" if u.kind == "I" else u.letter
            i_iso, i_ipa = VOWEL_TABLES["ml"][letter]
            if letter == "a" and k == last:
                i_ipa = "a"
            iso.append(i_iso)
            ipa.append(i_ipa)
        elif u.kind == "N":
            iso.append("ṁ")
            ipa.append("m")
        elif u.kind == "H":
            iso.append("ḥ")
            ipa.append("h")
        elif u.kind == "P":
            iso.append(u.letter if u.letter not in "'\"" else "'")
    return "".join(iso), "".join(ipa)


# --- Tamil -------------------------------------------------------------------

# Tamil is written as it is said, so it is read from its letters with no hint.
# The decks' conventions (decks/ta):
#  - the pulli ் ends a consonant; there are no ligatures, so a cluster is
#    just consonants in a row, and a geminate is written and said doubled;
#  - க ச ட த ப are written k c ṭ t p and said voiceless: the voiced or
#    fricative sounds between vowels are the narrow IPA's, not the broad;
#  - ச is [s], but [tʃ] after a stop or a nasal (cc, ñc, ṉc, ṭc), and ஜ
#    is [dʒ];
#  - ற is ṟ [r] and ர r [ɾ]; ன ṉ and ந n are both [n]; ழ ḻ [ɻ], ள ḷ [ɭ];
#  - a word-final ம் is m (not ṁ: it is a consonant, not an anusvara);
#  - ஃ (aytam) is ḵ, said [x].


TA_STOPS_NASALS = {"k", "c", "ṭ", "t", "p", "ṅ", "ñ", "ṇ", "n", "ṉ", "m"}


def tamil(text: str) -> Transcription:
    """[text]'s reading and broad IPA, by Tamil's letters."""
    units = parse(text, "ta")
    iso: list[str] = []
    ipa: list[str] = []
    for k, u in enumerate(units):
        prev = units[k - 1] if k > 0 else None
        if u.kind == "C":
            i_iso, i_ipa = consonant(u.letter, "ta")
            if u.letter == "c":
                nxt = units[k + 1] if k + 1 < len(units) else None
                if (prev is not None and prev.kind == "C" and
                        prev.letter in TA_STOPS_NASALS) or \
                        (nxt is not None and nxt.kind == "C" and
                         nxt.letter == "c"):
                    i_ipa = "tʃ"
            iso.append(i_iso)
            ipa.append(i_ipa)
        elif u.kind in ("V", "S", "I"):
            i_iso, i_ipa = VOWEL_TABLES["ta"]["a" if u.kind == "I"
                                              else u.letter]
            iso.append(i_iso)
            ipa.append(i_ipa)
        elif u.kind == "N":
            iso.append("ṁ")
            ipa.append("m")
        elif u.kind == "H":
            iso.append("ḵ")
            ipa.append("x")
        elif u.kind == "SP":
            iso.append(" ")
            ipa.append(" ")
        elif u.kind == "P":
            iso.append(u.letter if u.letter not in "'\"" else "'")
    return Transcription(
        _tidy("".join(iso)),
        unicodedata.normalize("NFC", " ".join("".join(ipa).split())), True)


# --- Santali (Ol Chiki) ------------------------------------------------------

# Ol Chiki (U+1C50-1C7F) is an alphabet, not an abugida: every letter is a
# consonant or a vowel, there is no inherent vowel, and a word is read letter
# for letter. Letter values are Wiktionary's Santali letter pages (the sound
# of each letter and its Latin name: lô, ôt, ôk', iñ, eṛ, ...), and the marks
# are the glosses of Wiktionary's mark pages; none is guessed. Readings are
# Latin letters based on ISO 15919, as the Santali cards write them:
#  - ᱚ (LA) is ô, written o̠ (o and U+0320) and said [ɔ]; ᱳ is o [o]; ᱮ is e
#    [e]; ᱟ ᱤ ᱩ are a i u;
#  - ᱸ (mu ttuddag) nasalises the vowel before it (a tilde: hẽ); ᱹ (gahla
#    ttuddag) and ᱻ (relaa) extend it (a macron: ā, [aː]); ᱺ (mu-gahla
#    ttuddag) does both (ā̃);
#  - ᱜ ᱫ ᱵ ᱡ are g d b j, but at the end of a word (or with ᱼ phaarkaa) they
#    are the checked stops k' t' p' c', said [k t p tʃ], the glottal stop
#    written ' as the cards do (dak', mit', ac'); ᱽ (ahad) keeps the plain
#    value at the end of a word;
#  - ᱷ after a stop is its aspiration (bh dh kh), [ʱ] after a voiced stop and
#    [ʰ] after a voiceless one; ᱪ is c [tʃ], ᱡ is j [dʒ], ᱝ is ṅ, ᱧ is ñ,
#    ᱬ is ṇ, ᱰ is ḍ, ᱴ is ṭ, ᱲ is ṛ [ɽ], ᱭ is y [j], ᱶ is w̃;
#  - a digit is read as the digit and has no IPA: Wiktionary gives no name for
#    any digit; ᱾ and ᱿ are written as a full stop.
SAT_VOWELS = {
    "ᱚ": ("o̠", "ɔ"), "ᱟ": ("a", "a"), "ᱤ": ("i", "i"),
    "ᱩ": ("u", "u"), "ᱮ": ("e", "e"), "ᱳ": ("o", "o")}
SAT_CONSONANTS = {
    "ᱛ": ("t", "t"), "ᱝ": ("ṅ", "ŋ"), "ᱞ": ("l", "l"), "ᱠ": ("k", "k"),
    "ᱢ": ("m", "m"), "ᱣ": ("w", "w"), "ᱥ": ("s", "s"), "ᱦ": ("h", "h"),
    "ᱧ": ("ñ", "ɲ"), "ᱨ": ("r", "r"), "ᱪ": ("c", "tʃ"), "ᱬ": ("ṇ", "ɳ"),
    "ᱭ": ("y", "j"), "ᱯ": ("p", "p"), "ᱰ": ("ḍ", "ɖ"), "ᱱ": ("n", "n"),
    "ᱲ": ("ṛ", "ɽ"), "ᱴ": ("ṭ", "ʈ"), "ᱶ": ("w̃", "w̃"), "ᱷ": ("h", "ʰ")}
# ᱜ ᱫ ᱵ ᱡ: (plain reading, checked reading, plain IPA, checked IPA).
SAT_CHECKABLE = {
    "ᱜ": ("g", "k'", "ɡ", "k"), "ᱫ": ("d", "t'", "d", "t"),
    "ᱵ": ("b", "p'", "b", "p"), "ᱡ": ("j", "c'", "dʒ", "tʃ")}
SAT_VOICED = set(SAT_CHECKABLE) | {"ᱰ"}
SAT_ASPIRABLE = SAT_VOICED | {"ᱠ", "ᱛ", "ᱯ", "ᱪ", "ᱴ"}
SAT_NASAL, SAT_LONG, SAT_NASAL_LONG, SAT_RELAA = "ᱸ", "ᱹ", "ᱺ", "ᱻ"
SAT_PHAARKAA, SAT_AHAD = "ᱼ", "ᱽ"
SAT_STOPS = {"᱾": ".", "᱿": "."}


def santali(text: str) -> Transcription:
    """[text]'s reading and broad IPA, by Ol Chiki's letters. The narrow IPA
    (the `phonetic` field) is not made here. Raises CannotRead on a letter
    or mark out of place (a mark with nothing to attach to)."""
    out_iso: list[str] = []
    out_ipa: list[str] = []
    notes: list[str] = []
    for word in unicodedata.normalize("NFC", text).split():
        iso, ipa, digits = _santali_word(word)
        out_iso.append(iso)
        if ipa:
            out_ipa.append(ipa)
        if digits and not notes:
            notes.append("a digit is read as the digit; Wiktionary gives no "
                         "name for it, so it has no IPA")
    return Transcription(_tidy(" ".join(out_iso)),
                         unicodedata.normalize("NFC", " ".join(out_ipa)),
                         True, notes)


def _santali_word(word: str) -> tuple[str, str, bool]:
    # Pass one: letters and marks to units. A unit is a list:
    # [kind, letter, long, nasal, mode]; kind V vowel, C consonant, D digit,
    # P punctuation; mode is "", "keep" (ᱼ) or "plain" (ᱽ).
    units: list[list] = []
    for c in word:
        prev = units[-1] if units else None
        if c in SAT_VOWELS:
            units.append(["V", c, False, False, ""])
        elif c in SAT_CONSONANTS or c in SAT_CHECKABLE:
            units.append(["C", c, False, False, ""])
        elif c in (SAT_NASAL, SAT_LONG, SAT_NASAL_LONG, SAT_RELAA):
            if prev is None or prev[0] != "V":
                raise CannotRead(f"{c!r} must follow an Ol Chiki vowel")
            if c in (SAT_NASAL, SAT_NASAL_LONG):
                prev[3] = True
            if c != SAT_NASAL:
                prev[2] = True
        elif c in (SAT_PHAARKAA, SAT_AHAD):
            if prev is None or prev[0] != "C" or prev[1] not in SAT_CHECKABLE:
                raise CannotRead(f"{c!r} must follow ᱜ, ᱫ, ᱵ or ᱡ")
            prev[4] = "keep" if c == SAT_PHAARKAA else "plain"
        elif 0x1C50 <= ord(c) <= 0x1C59:
            units.append(["D", str(ord(c) - 0x1C50), False, False, ""])
        elif c in SAT_STOPS:
            units.append(["P", SAT_STOPS[c], False, False, ""])
        elif c in ".,?!;:'\"()-":
            units.append(["P", c, False, False, ""])
        else:
            raise CannotRead(f"cannot read {c!r} as Santali")
    # Pass two: render.
    iso: list[str] = []
    ipa: list[str] = []
    for k, (kind, c, long, nasal, mode) in enumerate(units):
        prev = units[k - 1] if k > 0 else None
        nxt = units[k + 1] if k + 1 < len(units) else None
        if kind == "V":
            i_iso, i_ipa = SAT_VOWELS[c]
            if long:
                i_iso += "̄"
            if nasal:
                i_iso += "̃"
                i_ipa += "̃"
            if long:
                i_ipa += "ː"
            iso.append(i_iso)
            ipa.append(i_ipa)
        elif kind == "C" and c in SAT_CHECKABLE:
            p_iso, c_iso, p_ipa, c_ipa = SAT_CHECKABLE[c]
            final = nxt is None or nxt[0] in ("P", "D")
            if mode == "keep" or (final and mode != "plain"):
                iso.append(c_iso)
                ipa.append(c_ipa)
            else:
                iso.append(p_iso)
                ipa.append(p_ipa)
        elif kind == "C":
            i_iso, i_ipa = SAT_CONSONANTS[c]
            if c == "ᱷ" and prev is not None and prev[0] == "C" and \
                    prev[1] in SAT_ASPIRABLE:
                i_ipa = "ʱ" if prev[1] in SAT_VOICED else "ʰ"
            iso.append(i_iso)
            ipa.append(i_ipa)
        else:
            iso.append(c)
    digits = any(u[0] == "D" for u in units)
    return "".join(iso), "".join(ipa), digits


# --- Classical Sanskrit ------------------------------------------------------

# Classical (sa) and Vedic (vsn) Sanskrit are read from their letters alone, in
# IAST, as the Vedic course does: ṃ ḥ ṛ ṝ ḷ ś ṣ and long vowels with macrons. This departs from ISO 15919
# in four letters (ṃ for ṁ, ṛ ṝ ḷ for r̥ r̥̄ l̥, e o for ē ō); see
# wiki/Readings-ISO-15919.md. Every inherent a is said, word-final included
# (no Hindi schwa deletion), so the engine takes no hint: the letters are the
# whole reading. The IPA is broad and follows the house Indic choices: short a
# [ə], c j as [tʃ dʒ], ś [ʃ] and ṣ [ʂ] and s kept apart, aspirated stops,
# retroflexes, dentals t̪ d̪, v as ʋ, no tie bars. Vedic accent marks are never
# in the reading or the IPA; each is reported in `Transcription.notes`.
SA_VOWELS = {
    0x05: "a", 0x06: "ā", 0x07: "i", 0x08: "ī", 0x09: "u", 0x0A: "ū",
    0x0B: "ṛ", 0x60: "ṝ", 0x0C: "ḷ", 0x61: "ḹ", 0x0F: "e", 0x10: "ai",
    0x13: "o", 0x14: "au"}
SA_SIGNS = {
    0x3E: "ā", 0x3F: "i", 0x40: "ī", 0x41: "u", 0x42: "ū", 0x43: "ṛ",
    0x44: "ṝ", 0x62: "ḷ", 0x63: "ḹ", 0x47: "e", 0x48: "ai", 0x4B: "o",
    0x4C: "au"}
# A vowel's IAST letter to its broad IPA. Short a is the central [ɐ], long
# ā [aː]; e and o are always long; ai and au are diphthongs.
SA_VOWEL_IPA = {
    "a": "ə", "ā": "aː", "i": "i", "ī": "iː", "u": "u", "ū": "uː",
    "ṛ": "r̩", "ṝ": "r̩ː", "ḷ": "l̩", "ḹ": "l̩ː",
    "e": "eː", "ai": "əi", "o": "oː", "au": "əu"}
# Vedic ai and au are long diphthongs, āi and āu (Macdonell 1916, pp. 4-5; to
# be pinned by the Vedic sourcing task).
SA_VEDIC_DIPHTHONGS = {"ai": "aːi", "au": "aːu"}
SA_CONSONANTS = {
    0x15: "k", 0x16: "kh", 0x17: "g", 0x18: "gh", 0x19: "ṅ",
    0x1A: "c", 0x1B: "ch", 0x1C: "j", 0x1D: "jh", 0x1E: "ñ",
    0x1F: "ṭ", 0x20: "ṭh", 0x21: "ḍ", 0x22: "ḍh", 0x23: "ṇ",
    0x24: "t", 0x25: "th", 0x26: "d", 0x27: "dh", 0x28: "n",
    0x2A: "p", 0x2B: "ph", 0x2C: "b", 0x2D: "bh", 0x2E: "m",
    0x2F: "y", 0x30: "r", 0x32: "l", 0x35: "v",
    0x36: "ś", 0x37: "ṣ", 0x38: "s", 0x39: "h"}
SA_CONSONANT_IPA = {
    "k": "k", "kh": "kʰ", "g": "ɡ", "gh": "ɡʱ", "ṅ": "ŋ",
    "c": "tʃ", "ch": "tʃʰ", "j": "dʒ", "jh": "dʒʱ", "ñ": "ɲ",
    "ṭ": "ʈ", "ṭh": "ʈʰ", "ḍ": "ɖ", "ḍh": "ɖʱ", "ṇ": "ɳ",
    "t": "t̪", "th": "t̪ʰ", "d": "d̪", "dh": "d̪ʱ", "n": "n",
    "p": "p", "ph": "pʰ", "b": "b", "bh": "bʱ", "m": "m",
    "y": "j", "r": "r", "l": "l", "v": "ʋ",
    "ś": "ʃ", "ṣ": "ʂ", "s": "s", "h": "ɦ"}
# The nasal an anusvara is said as before a stop, by the stop's row.
SA_ROW_NASAL = {
    **dict.fromkeys(("k", "kh", "g", "gh", "ṅ"), "ŋ"),
    **dict.fromkeys(("c", "ch", "j", "jh", "ñ"), "ɲ"),
    **dict.fromkeys(("ṭ", "ṭh", "ḍ", "ḍh", "ṇ"), "ɳ"),
    **dict.fromkeys(("t", "th", "d", "dh", "n"), "n"),
    **dict.fromkeys(("p", "ph", "b", "bh", "m"), "m")}
# Before these the anusvara nasalises the vowel before it.
SA_NASALISING = {"y", "r", "l", "v", "ś", "ṣ", "s", "h"}
SA_ORIGIN = 0x0900
# The Vedic accent marks, all combining marks: removed before reading and
# reported in the notes. U+0951 is the svarita of the Rigveda and Atharvaveda
# editions (Unicode names it udātta), U+0952 the anudātta. U+0953 and U+0954
# are not Vedic accents and cannot be read.
SA_ACCENT_MARKS = (
    {0x0951, 0x0952} | set(range(0x1CD0, 0x1CD3)) | set(range(0x1CD4, 0x1CE9))
    | {0x1CED, 0x1CF4, 0x1CF8, 0x1CF9} | set(range(0xA8E0, 0xA8F2)))
SA_ACCENT_NAMES = {0x0951: "svarita", 0x0952: "anudātta"}
SA_JIHVAMULIYA, SA_UPADHMANIYA = 0x1CF5, 0x1CF6   # ᳵ ᳶ, Vedic letters
SA_LA = 0x33                                       # ळ, Vedic


def _sa_nasalise(ipa: list[str], k: int | None) -> None:
    """Put a tilde on the vowel at [ipa][k] (before its length mark)."""
    if k is None:
        return
    s = ipa[k]
    ipa[k] = s[:-1] + "̃ː" if s.endswith("ː") else s + "̃"


def sanskrit(text: str, variety: str = "sa") -> Transcription:
    """[text]'s IAST reading and broad IPA, by Devanagari's letters.
    [variety] is "sa" (Classical) or "vsn" (Vedic): Vedic adds ळ ळ्ह and the
    letters ᳵ ᳶ, says ऐ औ as long diphthongs, and cannot read ॐ.

    Raises CannotRead on a Devanagari letter Sanskrit does not use (the
    nukta letters) and on any other letter."""
    vedic = variety == "vsn"
    chars = [c for c in unicodedata.normalize("NFC", text) if c not in ZW]
    # An accent mark written between a consonant and its vowel sign is read
    # as if written after the sign, where editions print it.
    for j in range(1, len(chars) - 1):
        if ord(chars[j]) in SA_ACCENT_MARKS and \
                ord(chars[j + 1]) - SA_ORIGIN in SA_SIGNS and \
                ord(chars[j - 1]) - SA_ORIGIN in SA_CONSONANTS:
            chars[j], chars[j + 1] = chars[j + 1], chars[j]
    iso: list[str] = []
    ipa: list[str] = []
    notes: list[str] = []
    syllables = 0
    vowel: int | None = None     # index in [ipa] of the vowel just said

    def off(j: int) -> int | None:
        if j >= len(chars):
            return None
        o = ord(chars[j]) - SA_ORIGIN
        return o if 0 <= o < 0x80 else None

    def put_vowel(name: str) -> None:
        nonlocal vowel, syllables
        iso.append(name)
        ipa.append(SA_VEDIC_DIPHTHONGS.get(name) if vedic and
                   name in SA_VEDIC_DIPHTHONGS else SA_VOWEL_IPA[name])
        vowel = len(ipa) - 1
        syllables += 1

    i = 0
    while i < len(chars):
        c = chars[i]
        o = off(i)
        if ord(c) in SA_ACCENT_MARKS:
            name = SA_ACCENT_NAMES.get(ord(c), f"accent U+{ord(c):04X}")
            notes.append(f"{name} on syllable {syllables}")
            i += 1
        elif c.isspace():
            iso.append(" ")
            ipa.append(" ")
            vowel = None
            i += 1
        elif o in SA_CONSONANTS or (vedic and o == SA_LA):
            if o == SA_LA:
                letter, sound = "ḷ", "ɭ"
                # ळ्ह is one sound, ḷh [ɭʱ].
                if off(i + 1) == VIRAMA and off(i + 2) == 0x39:
                    letter, sound = "ḷh", "ɭʱ"
                    i += 2
            else:
                letter = SA_CONSONANTS[o]
                sound = SA_CONSONANT_IPA[letter]
            iso.append(letter)
            ipa.append(sound)
            vowel = None
            i += 1
            if off(i) == VIRAMA:
                i += 1
            elif off(i) in SA_SIGNS:
                put_vowel(SA_SIGNS[off(i)])
                i += 1
            else:
                put_vowel("a")
        elif o in SA_VOWELS:
            put_vowel(SA_VOWELS[o])
            i += 1
        elif o == ANUSVARA:
            # Always written ṃ; said as the nasal of the next stop, as a
            # nasal vowel before y r l v, a sibilant or h, and m at a word's
            # end or before anything else.
            iso.append("ṃ")
            nxt = SA_CONSONANTS.get(off(i + 1))
            if nxt in SA_ROW_NASAL:
                ipa.append(SA_ROW_NASAL[nxt])
                vowel = None
            elif nxt in SA_NASALISING:
                _sa_nasalise(ipa, vowel)
            else:
                ipa.append("m")
                vowel = None
            i += 1
        elif o == CANDRABINDU:
            iso.append("m\u0310")
            _sa_nasalise(ipa, vowel)
            i += 1
        elif o == VISARGA:
            iso.append("ḥ")
            ipa.append("h")
            vowel = None
            i += 1
        elif vedic and ord(c) in (SA_JIHVAMULIYA, SA_UPADHMANIYA):
            iso.append("ḥ")
            ipa.append("x" if ord(c) == SA_JIHVAMULIYA else "ɸ")
            vowel = None
            i += 1
        elif o == AVAGRAHA:
            iso.append("'")
            vowel = None
            i += 1
        elif o == 0x50 and not vedic:    # ॐ; its Vedic value is not pinned
            iso.append("oṃ")
            ipa.append("oːm")
            vowel = None
            i += 1
        elif o is not None and o in DIGITS:
            iso.append(str(o - 0x66))
            i += 1
        elif c in DANDA:
            iso.append(DANDA[c])
            i += 1
        elif c in QUOTES:
            iso.append(QUOTES[c])
            i += 1
        elif c.isalpha() or unicodedata.category(c).startswith("M") or \
                (o is not None and o not in SA_CONSONANTS) or \
                0x1CD0 <= ord(c) <= 0x1CFF or 0xA8E0 <= ord(c) <= 0xA8FF:
            raise CannotRead(f"cannot read {c!r} as Sanskrit")
        else:
            iso.append(c)
            i += 1
    return Transcription(
        _tidy("".join(iso)),
        unicodedata.normalize("NFC", " ".join("".join(ipa).split())), True,
        notes)


# --- Urdu (Perso-Arabic script) ----------------------------------------------

# Hindustani is one course with two scripts, so Urdu-script text is read into
# the same reading letters and IPA as the Devanagari cards, by the `hi`
# tables above (UR_READING_LANG). `transcribe.py ur "..."` always reads
# Perso-Arabic; `transcribe.py hi "..."` does so when the text is in that
# script. A language joins this engine by adding a row to PERSO_ARABIC and its
# letter tables below; the lexicon is a plain data file.
#
# Urdu leaves its short vowels unwritten, so the engine never invents them:
#  - a word with its marks (zabar, zer, pesh, sukun) is read as written;
#  - a hint (the word in Devanagari or typed in Latin letters) is read against
#    the consonants, as for the Indic scripts, and supplies the vowels;
#  - a word in tools/urdu_words.tsv (extendable: word, reading, optional note)
#    takes its reading from there, else one in tools/urdu_lexicon_kaikki.tsv
#    (generated from Wiktionary by tools/build_urdu_lexicon.py); a spelling
#    with several readings there is printed as ambiguous, never picked;
#  - otherwise the consonant skeleton is printed, with `?` where a short vowel
#    may be, and a note, so a person reviews it.
# A letter that has several readings (و ō/ū/v/au, ی ī/ē/y, ے ē/ai, a final
# ہ) gets its commonest one and a note.
PERSO_ARABIC = {"ur": "hi", "hi": "hi"}    # language code -> reading tables
PERSO_ARABIC_ONLY = {"ur"}                 # always read in this script
UR_READING_LANG = "hi"

UR_CONSONANTS = {
    "ب": "b", "پ": "p", "ت": "t", "ٹ": "ṭ", "ث": "s", "ج": "j", "چ": "c",
    "ح": "h", "خ": "k͟h", "د": "d", "ڈ": "ḍ", "ذ": "z", "ر": "r", "ڑ": "ṛ",
    "ز": "z", "ژ": "z͟h", "س": "s", "ش": "ś", "ص": "s", "ض": "z", "ط": "t",
    "ظ": "z", "غ": "ġ", "ف": "f", "ق": "q", "ک": "k", "گ": "g", "ل": "l",
    "م": "m", "ن": "n", "ہ": "h"}
# Letters written in another form by an Arabic keyboard, to the Urdu form.
UR_NORMALISE = str.maketrans({"ي": "ی", "ى": "ی", "ك": "ک", "ه": "ہ",
                              "ۃ": "ہ", "ۓ": "ے", "ؤ": "و"})
UR_IGNORE = {"ـ", "‌", "‍", "‎", "‏", "\ufeff"}
UR_ZABAR, UR_ZER, UR_PESH = "َ", "ِ", "ُ"
UR_SHADDA, UR_SUKUN, UR_DAGGER, UR_HAMZA_ABOVE = "ّ", "ْ", "ٰ", "ٔ"
UR_MARKS = {UR_ZABAR: "a", UR_ZER: "i", UR_PESH: "u"}
UR_OTHER_MARKS = {"ً", "ٌ", "ٍ", UR_SHADDA, UR_SUKUN, UR_DAGGER,
                  UR_HAMZA_ABOVE, "ٖ", "ٗ", "٘", "ٙ", "ٚ", "ٛ", "ٜ", "ٝ", "ٞ"}
UR_ASPIRATE = "ھ"
UR_NASAL = "ں"
UR_EZAFE = ("-e", "ɪ")                    # the written linking vowel, its IPA
UR_NASAL_MARK = "m̐"
UR_UNKNOWN = "?"
UR_PUNCT = {"،": ",", "؛": ";", "؟": "?", "۔": ".", "٫": ".", "٪": "%"}
UR_SHORT = {"a": "a", "i": "i", "u": "u"}
# Sonorants take the aspirate too (lh, mh, nh, rh), said breathy.
UR_BREATHY = {"l", "m", "n", "r"}
UR_EXTRA_IPA = {"z͟h": "ʒ"}
# Letters that are the same sound for judging whether a hint fits.
UR_FOLD = {"k͟h": "kh", "ġ": "g", "q": "k", "z͟h": "z", "ṭ": "t", "ḍ": "d",
           "ṇ": "n", "ṛ": "r", "ś": "s", "ṣ": "s", "ṭh": "th", "ḍh": "dh",
           "ṛh": "rh", "gh": "g", "ṅ": "n", "ñ": "n"}


def _ur_vowel_ipa() -> dict[str, str]:
    return {iso: ipa for iso, ipa in VOWEL_TABLES[UR_READING_LANG].values()}


def _ur_consonant_ipa(letter: str) -> str | None:
    if letter in UR_EXTRA_IPA:
        return UR_EXTRA_IPA[letter]
    if letter in _IPA:
        return consonant(letter, UR_READING_LANG)[1]
    if len(letter) > 1 and letter.endswith("h") and letter[:-1] in UR_BREATHY:
        return consonant(letter[:-1], UR_READING_LANG)[1] + "ʱ"
    return None


def _ur_tokens(reading: str) -> list[tuple[str, str]]:
    """[reading] split into ("C", letter), ("V", vowel), ("N", nasal) and
    ("X", anything else) pieces, longest letter first."""
    reading = unicodedata.normalize("NFC", reading)
    vowels = _ur_vowel_ipa()
    letters = sorted(set(_IPA) | set(UR_EXTRA_IPA) |
                     {c + "h" for c in UR_BREATHY}, key=len, reverse=True)
    out: list[tuple[str, str]] = []
    i = 0
    while i < len(reading):
        if reading.startswith(UR_NASAL_MARK, i):
            out.append(("N", UR_NASAL_MARK))
            i += len(UR_NASAL_MARK)
            continue
        hit = next((v for v in sorted(vowels, key=len, reverse=True)
                    if reading.startswith(v, i)), None)
        cons = next((c for c in letters if reading.startswith(c, i)), None)
        # A vowel letter beats a consonant that starts the same way (a, ai).
        if hit and (not cons or len(hit) >= len(cons)):
            out.append(("V", hit))
            i += len(hit)
        elif cons:
            out.append(("C", cons))
            i += len(cons)
        else:
            out.append(("X", reading[i]))
            i += 1
    return out


def reading_to_ipa(reading: str) -> str:
    """The broad IPA of a reading written in the course's letters."""
    vowels = _ur_vowel_ipa()
    out: list[str] = []
    toks = _ur_tokens(reading)
    ez = UR_EZAFE[0]
    skip = False
    for k, (kind, tok) in enumerate(toks):
        if skip:
            skip = False
            continue
        if (kind == "X" and tok == "-" and k + 1 < len(toks)
                and toks[k + 1] == ("V", ez[1:]) and (
                    k + 2 == len(toks) or toks[k + 2][0] == "X")):
            out.append(UR_EZAFE[1])
            skip = True
            continue
        if kind == "V":
            out.append(vowels[tok])
        elif kind == "C":
            out.append(_ur_consonant_ipa(tok) or tok)
        elif kind == "N":
            if out:
                last = out[-1]
                out[-1] = last[0] + "̃" + last[1:]
        elif tok == "'":
            out.append("ʔ")
        elif tok != "-":
            out.append(tok)
    return unicodedata.normalize("NFC", "".join(out))


@dataclass
class _UrLetter:
    ch: str
    vow: str | None = None        # a, i, u written on it
    shadda: bool = False
    sukun: bool = False
    dagger: bool = False
    hamza: bool = False


@dataclass
class _UrTok:
    kind: str                     # C, V, Q (hamza), A (a silent carrier), X
    iso: str = ""
    mark: str | None = None       # a consonant's written vowel; "0" for none
    nasal: bool = False


def _ur_letters(word: str) -> list[_UrLetter]:
    word = unicodedata.normalize("NFC", word).translate(UR_NORMALISE)
    out: list[_UrLetter] = []
    for c in word:
        if c in UR_IGNORE:
            continue
        if c == "ۂ":
            out.append(_UrLetter("ہ", hamza=True))
        elif c == "ئ":
            out.append(_UrLetter("ی", hamza=True))
        elif c in "أإ":
            out.append(_UrLetter("ا"))
        elif c in UR_MARKS and out:
            out[-1].vow = UR_MARKS[c]
        elif c == UR_SHADDA and out:
            out[-1].shadda = True
        elif c == UR_SUKUN and out:
            out[-1].sukun = True
        elif c == UR_DAGGER and out:
            out[-1].dagger = True
        elif c == UR_HAMZA_ABOVE and out:
            out[-1].hamza = True
        elif c in UR_OTHER_MARKS:
            continue
        else:
            out.append(_UrLetter(c))
    return out


def _ur_bare(word: str) -> str:
    """[word]'s letters alone, to look it up in the lexicon."""
    return "".join(l.ch for l in _ur_letters(word))


def _ur_parse(word: str) -> tuple[list[_UrTok], bool, list[str]]:
    """[word] as tokens; whether it ends in the linking vowel; and notes on
    letters that could be read more than one way."""
    letters = _ur_letters(word)
    notes: list[str] = []
    ezafe = False
    if len(letters) > 1:
        last = letters[-1]
        if last.ch == "ہ" and last.hamza:
            ezafe = True
        elif last.vow == "i" and last.ch not in "اآو":
            ezafe = True
            last.vow = None
    toks: list[_UrTok] = []
    aspirable = {"b", "p", "t", "ṭ", "j", "c", "d", "ḍ", "ṛ", "k", "g",
                 "l", "m", "n", "r"}

    def add_c(iso: str, L: _UrLetter) -> None:
        if L.shadda:
            toks.append(_UrTok("C", iso, "0"))
        mark = L.vow if L.vow else ("0" if L.sukun else None)
        toks.append(_UrTok("C", iso, mark))
        if L.dagger:
            toks.append(_UrTok("V", "ā"))

    for i, L in enumerate(letters):
        ch = L.ch
        nxt = letters[i + 1] if i + 1 < len(letters) else None
        prev = toks[-1] if toks else None
        after_c = prev is not None and prev.kind == "C"
        if ch == "آ":
            toks.append(_UrTok("V", "ā"))
        elif ch == "ا":
            if L.vow:
                toks.append(_UrTok("V", UR_SHORT[L.vow]))
            elif len(letters) == 1 or after_c or (
                    prev is not None and prev.kind in ("V", "A", "Q")):
                toks.append(_UrTok("V", "ā"))
            elif nxt is not None and nxt.ch in "وی ے".replace(" ", "") \
                    and not nxt.vow:
                toks.append(_UrTok("A"))
            else:
                toks.append(_UrTok("V", UR_UNKNOWN))
        elif ch == "ع":
            if L.vow:
                toks.append(_UrTok("V", UR_SHORT[L.vow]))
            elif nxt is None:
                toks.append(_UrTok("A"))
            elif nxt.ch in "اآوی" and not nxt.vow:
                toks.append(_UrTok("A"))
            else:
                toks.append(_UrTok("V", UR_UNKNOWN))
        elif ch == "ء":
            toks.append(_UrTok("Q", "'"))
        elif ch == "و":
            if L.vow:
                add_c("v", L)
            elif after_c and prev.mark in ("u", "a", "i"):
                # The mark and the letter write one long vowel or diphthong.
                toks.append(_UrTok("V", {"u": "ū", "a": "au", "i": "ō"}[
                    prev.mark]))
                prev.mark = "0"
            elif prev is None or prev.kind in ("Q",):
                add_c("v", L)
            elif prev.kind == "A":
                toks.append(_UrTok("V", "ō"))
                notes.append("و: ō, ū or au")
            elif after_c and nxt is not None and nxt.ch in "اآ":
                add_c("v", L)
            elif after_c:
                toks.append(_UrTok("V", "ō"))
                notes.append("و: ō, ū or au")
            elif prev.kind == "V" and nxt is not None and nxt.ch not in "ںی":
                add_c("v", L)
            else:
                toks.append(_UrTok("V", "ō"))
                notes.append("و: ō, ū or au")
        elif ch == "ی":
            glide = nxt is not None and not (
                nxt.ch == "و" and not nxt.vow) and (
                nxt.ch in "اآوے" or (L.hamza and nxt.ch == "ی"))
            if L.vow:
                add_c("y", L)
            elif prev is None and nxt is not None:
                add_c("y", L)
            elif L.hamza and glide:
                add_c("y", L)
            elif prev is not None and prev.kind in ("V", "Q") and glide:
                add_c("y", L)
            elif after_c and nxt is not None and nxt.ch in "اآ":
                if prev.mark is None:
                    # دیا, پیار: the vowel before the glide is not written.
                    toks.append(_UrTok("V", UR_UNKNOWN))
                add_c("y", L)
            elif after_c and prev.mark in ("i", "a"):
                toks.append(_UrTok("V", {"i": "ī", "a": "ai"}[prev.mark]))
                prev.mark = "0"
            elif any(l.ch != UR_NASAL for l in letters[i + 1:]):
                # Not word-final and unmarked: ī, i, ē, ai or iy (ایسا, دیکھیں,
                # بیٹھے, بیتاب): not derivable, so a person reviews it.
                toks.append(_UrTok("V", UR_UNKNOWN))
            else:
                toks.append(_UrTok("V", "ī"))
                notes.append("ی: ī or ē")
        elif ch == "ے":
            if after_c and prev.mark == "a":
                toks.append(_UrTok("V", "ai"))
                prev.mark = "0"
            else:
                toks.append(_UrTok("V", "ē"))
                if len(letters) > 1:
                    notes.append("ے: ē or ai")
        elif ch == UR_ASPIRATE:
            if after_c and prev.iso in aspirable and not prev.iso.endswith("h"):
                prev.iso += "h"
                if L.vow:
                    prev.mark = L.vow
                elif L.sukun:
                    prev.mark = "0"
            else:
                add_c("h", L)
        elif ch == "ہ":
            final = nxt is None
            if ezafe and final and L.hamza:
                toks.append(_UrTok("V", "a"))
            elif L.vow or prev is None or not final:
                add_c("h", L)
            elif prev.kind == "V":
                add_c("h", L)
            elif after_c:
                toks.append(_UrTok("V", UR_UNKNOWN))
                notes.append("final ہ: a silent vowel (a, ā or ē) or h")
            else:
                add_c("h", L)
        elif ch == UR_NASAL:
            if prev is not None and prev.kind == "V":
                prev.nasal = True
            else:
                toks.append(_UrTok("V", UR_UNKNOWN, nasal=True))
        elif ch in UR_CONSONANTS:
            add_c(UR_CONSONANTS[ch], L)
        elif ch.isdigit():
            toks.append(_UrTok("X", str(unicodedata.digit(ch, 0))))
        else:
            toks.append(_UrTok("X", UR_PUNCT.get(ch, ch)))
    return toks, ezafe, sorted(set(notes))


def _ur_reading(toks: list[_UrTok], ezafe: bool) -> str:
    out: list[str] = []
    for k, t in enumerate(toks):
        if t.kind == "C":
            out.append(t.iso)
            nxt = toks[k + 1] if k + 1 < len(toks) else None
            if t.mark in UR_SHORT:
                out.append(UR_SHORT[t.mark])
            elif t.mark is None and nxt is not None and nxt.kind == "C":
                out.append(UR_UNKNOWN)
        elif t.kind in ("V", "Q", "X"):
            out.append(t.iso + (UR_NASAL_MARK if t.nasal else ""))
    return "".join(out) + (UR_EZAFE[0] if ezafe else "")


def _ur_skeleton(items: list[str]) -> list[str]:
    folded = [UR_FOLD.get(c, c) for c in items]
    return [c for k, c in enumerate(folded) if k == 0 or c != folded[k - 1]]


def _ur_typed_to_reading(hint: str) -> str:
    """A hint as a reading: Devanagari is read by the Hindi engine, a hint
    with accented letters is kept, and one typed in plain Latin letters is
    turned into the reading's letters (aa to ā, sh to ś, lone e to ē, a final
    a to ā)."""
    hint = unicodedata.normalize("NFC", hint.strip())
    if any(0x0900 <= ord(c) < 0x0980 for c in hint):
        return transcribe(hint, "hi").reading
    if any(ord(c) > 127 for c in hint):
        return hint
    table = {"chh": "ch", "ch": "c", "sh": "ś", "aa": "ā", "ee": "ī",
             "ii": "ī", "oo": "ū", "uu": "ū"}
    s = re.sub(r"chh|ch|sh|aa|ee|ii|oo|uu",
               lambda m: table[m.group(0)], hint.lower())
    s = s.replace("e", "ē").replace("o", "ō")
    return re.sub(r"(?<=[^aāeēiīoōuūh\W])a(?=\b)", "ā", s)


_UR_LEXICON: dict[str, tuple[str, str]] | None = None


UR_LEXICON_FILES = ("urdu_lexicon_kaikki.tsv", "urdu_words.tsv")
UR_LEXICON_DIR = Path(__file__).resolve().parent


def _ur_read_lexicon(name: str, into: dict[str, tuple[str, str]]) -> None:
    """The rows of the lexicon file [name] (beside this script) put in
    [into], replacing a word already there; a word listed twice in one file
    is an error."""
    path = UR_LEXICON_DIR / name
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except OSError:
        return
    seen: set[str] = set()
    for line in lines:
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        cols = line.lstrip("\ufeff").split("\t")
        if len(cols) >= 2:
            key = _ur_bare(cols[0].strip())
            if key in seen:
                raise ValueError(f"{name}: {cols[0].strip()} is listed twice")
            seen.add(key)
            into[key] = (unicodedata.normalize("NFC", cols[1].strip()),
                         cols[2].strip() if len(cols) > 2 else "")


def urdu_lexicon() -> dict[str, tuple[str, str]]:
    """Bare Urdu word -> (reading, note). tools/urdu_lexicon_kaikki.tsv (made
    by tools/build_urdu_lexicon.py from the kaikki.org dump) is read first, and
    tools/urdu_words.tsv, the hand-written list, wins over it. A reading
    with `|` holds several readings of one spelling: it is ambiguous."""
    global _UR_LEXICON
    if _UR_LEXICON is None:
        lex: dict[str, tuple[str, str]] = {}
        for name in UR_LEXICON_FILES:
            _ur_read_lexicon(name, lex)
        _UR_LEXICON = lex
    return _UR_LEXICON


def _ur_word(word: str, hint: str | None
             ) -> tuple[str, bool | None, list[str]]:
    """One Urdu word's reading; whether its hint fitted (None: no hint); and
    notes."""
    toks, ezafe, notes = _ur_parse(word)
    reading = _ur_reading(toks, ezafe)
    unknown = UR_UNKNOWN in reading
    fitted: bool | None = None
    if hint:
        head, _, tail = _ur_typed_to_reading(hint).partition("-")
        theirs = _ur_skeleton([t for k, t in _ur_tokens(head) if k == "C"])
        ours = _ur_skeleton([t.iso for t in toks if t.kind == "C"])
        # A typed final n stands for ں, which is no consonant.
        if any(t.nasal for t in toks) and theirs and theirs[-1] == "n" and (
                not ours or ours[-1] != "n"):
            theirs = theirs[:-1]
            if head.endswith("n"):
                head = head[:-1] + UR_NASAL_MARK
        if ours == theirs:
            fitted = True
            reading = head + (UR_EZAFE[0] if tail or ezafe else "")
            return reading, fitted, []
        fitted = False
    if not unknown and not notes:
        return reading, fitted, []
    entry = urdu_lexicon().get(_ur_bare(word))
    if entry and "|" in entry[0]:
        # Several readings are listed for this spelling: none is picked.
        alts = entry[0].split("|")
        notes = notes + ["ambiguous: " + " / ".join(alts) + ", review"]
    elif entry:
        extra = [f"{word}: {entry[1]}"] if entry[1] else []
        return entry[0] + (UR_EZAFE[0] if ezafe else ""), fitted, extra
    elif unknown:
        notes = notes + [
            "unvowelled: short vowels are not written; the ? marks where "
            "one may be, so a person must review this reading"]
    return reading, fitted, [f"{word}: {n}" for n in notes]


def urdu(text: str, hint: str | None = None) -> Transcription:
    """[text], Urdu in Perso-Arabic script, as a reading and its broad IPA.
    The hint, if any, is one reading per word (see this section's header)."""
    words = text.split()
    hints = hint.split() if hint else []
    n_words = sum(1 for w in words
                  if any(c.isalpha() or unicodedata.category(c) == "Mn"
                         for c in w))
    notes: list[str] = []
    if hints and len(hints) != n_words:
        notes.append("the hint has a different number of words; ignored")
        hints = []
    readings: list[str] = []
    fitted_all = True
    h = 0
    for w in words:
        start = 0
        while start < len(w) and not (w[start].isalpha() or
                                      unicodedata.category(w[start]) in
                                      ("Mn", "Nd")):
            start += 1
        end = len(w)
        while end > start and not (w[end - 1].isalpha() or
                                   unicodedata.category(w[end - 1]) in
                                   ("Mn", "Nd")):
            end -= 1
        core = w[start:end]
        lead = "".join(UR_PUNCT.get(c, c) for c in w[:start])
        trail = "".join(UR_PUNCT.get(c, c) for c in w[end:])
        if not core:
            readings.append(lead + trail)
            continue
        if not any(c.isalpha() for c in core):
            readings.append(lead + "".join(
                str(unicodedata.digit(c, 0)) if c.isdigit() else c
                for c in core) + trail)
            continue
        r, fit, n = _ur_word(core, hints[h] if hints else None)
        h += 1 if hints else 0
        if fit is False:
            fitted_all = False
        notes.extend(n)
        readings.append(lead + r + trail)
    reading = " ".join(readings)
    return Transcription(reading, reading_to_ipa(reading), fitted_all, notes)


# --- Dutch -------------------------------------------------------------------
# Standard Netherlands Dutch, broad, in the convention of Wiktionary's Dutch
# entries and of the decks' first Dutch cards: ɦ for h, ɣ for g (x finally), ʋ
# for w, v and z voiced, plain r (the uvular r is an allophone and is not
# written), ɛi œy ɑu for ij/ei, ui and au/ou, ː on aː eː oː øː only (ie uu oe
# are i y u), ˈ before the stressed syllable's onset (never inside a consonant
# onset), ˌ for a secondary stress, and no mark in a word of one syllable.
# Belgian differences (soft g, diphthong-free ee oo, r) are for a card's notes.
#
# Spelling gives the sound in these ways:
#  * a vowel letter alone is long in an open syllable (`ma-ken`) and short in
#    a closed one (`pen`, `man`). A syllable is closed by a consonant after it
#    in the syllable, or by two consonants after it even when both begin the
#    next syllable (`gis-te-ren`), except a stop or f/v and l/r, which count
#    as one (`ze-bra`). A doubled consonant letter closes the syllable before
#    it and is said once (`han-nen`, `zeg-gen`). i and u are never long: i is
#    [i] open, [ɪ] closed; u is [y] open, [ʏ] closed. A doubled vowel (aa ee oo
#    uu) is long and ie oe eu ui au/ou ei/ij oi ai aai ooi oei are fixed;
#    an unstressed open a or o is long (`zebra` ˈzeːbraː, `euro` ˈøːroː), as
#    Wiktionary writes it. eeuw ieuw uw end in a glide written u (`leeuw`
#    leːu, `nieuw` niu, `uw` yu); auw and ouw are ɑu.
#  * an unstressed e is schwa: the prefixes be- ge- ver- ont-, the endings
#    -e -en -el -er -es -em, and every other unstressed syllable. -ig and
#    -lijk read ə (`gezellig` ɣəˈzɛləx, `eigenlijk` ˈɛiɣənlək), -isch reads is.
#  * final devoicing: b d v z g in a syllable's coda are p t f s x (`hebt`
#    ɦɛpt, `huis` ɦœys, `graag` ɣraːx). A g or z after a voiceless consonant
#    in the same word is x or s (`uitgaan` ˈœytxaːn, `afzien`), and f+v is f
#    (`afval`). No other assimilation is written (`zakdoek` ˈzɑkduk), none
#    across words. An s between vowels is z (`basis`, `asiel`).
#  * ng ŋ, n before k or g ŋ (`bank`, `ingang`), sj ʃ (the vowel before
#    -sje is short: `zusje` ˈzʏʃə), tj tj (as Wiktionary writes it: `kindje`
#    ˈkɪntjə, `beetje` ˈbeːtjə), ch x, sch sx (`school`; -isch is), th t,
#    ph f (not across a separable prefix: `ophalen` ˈɔpɦaːlən), c s before e
#    i y and k otherwise (an s between vowels is z, a c is not: `precies`),
#    qu kʋ, x ks, ck k, y i (j before a vowel at the start or between
#    vowels: `mayonaise`), -tie tsi and -sie zi
#    after a vowel (`politie`, `televisie`), -ctie ksi, nj n+j (`Spanje`). h is
#    ɦ before a vowel and silent elsewhere (`ah` aː).
#  * A diaeresis starts a new vowel (`ideeën`, `ruïne`); a hyphen or space
#    ends a word; a clitic 's joins the word after it ('s morgens ˈsmɔrɣəns);
#    an apostrophe in a word is left out (`auto's` ˈɑutoːs), `zo'n` `'t` `'n`
#    `m'n` `z'n` `d'r` `'k` are entries of _NL_WORDS.
#
# Stress is lexical, and the engine settles it in this order:
#  1. a *hint*: the text with its words marked as a dictionary marks it. An
#     acute on a vowel (á é í ó ú) is the primary stress (`banáán`), a grave
#     the secondary (`goèdemórgen`), a colon after a vowel marks it long
#     (`the:áter`), a caret short (`ho^nd`), a tilde a schwa (`te~lefóón`),
#     and a bar starts the next part of a compound or splits a digraph
#     (`voet|bal`, `mùsé|úm`). It is used only if, with its marks removed, it
#     is the text. _NL_WORDS holds the words no rule reads, hinted or respelt
#     in Dutch letters (loan words), and is read when there is no hint;
#  2. the ending: -tie -sie -cie, -ade -age -ine (the syllable before the
#     last), -logie -grafie -nomie -metrie, -eur -iek -ist -teit -air -ier
#     -ment -rij -tij -ijn -ee (the last syllable), -iseren -ieren;
#  2b. -isch and -aise (the syllable before the last, with a full first e:
#     `elastisch`), -aal and -ent -ant (the last syllable, but not in a
#     compound ending in a short word: `allemaal`, `moedertaal`, `olifant`);
#     -zelf is stressed (`mezelf` məˈzɛlf) and its z stays voiced;
#  3. the unstressed prefixes be- ge- ver- ont- onge- (er- her- before the
#     few letters that show a prefix): the stress goes to the next syllable
#     (`begrijp` bəˈɣrɛip), but not in a word where they only look like a
#     prefix (`geven`, `beter`, `bezem`, `bezig`);
#  4. otherwise the first syllable. Separable-prefix verbs (uitgaan, opstaan)
#     are stressed on the prefix, which is the first syllable, so they need
#     no rule, but the stem's e is a full vowel (`oversteken`, `opstellen`),
#     and prefix + h is two letters (`ophalen`, not ph).
# Limits: loan word stress and sounds (`agenda`, `tango`, `energie`,
# `abonnement`, `baby`), a compound's secondary stress and the stress of one
# whose first part is not a prefix (`eenvoudig`), the length of uu before r
# (`buurman`), the unstressed e that is not a schwa (`universiteit`), and the
# few s between vowels read s (`Pasen`). The tests list them. A card the
# engine misreads is given a hint or an entry of _NL_WORDS.
# Measured on everyday words picked by hand and read from the kaikki.org dump
# of en.wiktionary on 2026-12-01 (the entry's broad forms, optional sounds and
# syllable dots left out, a secondary stress not compared): the unhinted rules
# equal one form of the entry on 549 of 622 words (88%; 117 of 133 on the last
# batch, 86% before the few rules that batch showed); the 73 others are the
# limits above and stress that only a word list knows. With _NL_WORDS (built
# from the first three batches' misses) 595 of 622 agree.
#
# Sources: Wikipedia "Dutch phonology"; Wiktionary "Appendix:Dutch
# pronunciation" and its entries' pronunciations.
_NL_PUNCT = set(".,?!;:\"“”«»()…")
_NL_NUC = re.compile(
    r"eeuw|ieuw|auw|ouw|aai|ooi|oei|uw|aa|ee|oo|uu|ie|oe|eu|ui|au|ou|ei|ij|"
    r"oi|ai(?=se$)|ai|"
    r"[aeiouyAEIOUY]")
_NL_CONS = re.compile(
    r"tsj|sch|ch|ng|sj|tj|th|ph|ck|qu|dt|zj|([bdfgklmnprstvwz])\1|[a-z]")
# sound by key: (as an onset, as a coda)
_NL_PH = {
    "b": ("b", "p"), "d": ("d", "t"), "g": ("ɣ", "x"), "v": ("v", "f"),
    "z": ("z", "s"), "zj": ("ʒ", "ʃ"), "f": ("f", "f"), "s": ("s", "s"),
    "k": ("k", "k"), "p": ("p", "p"), "t": ("t", "t"), "l": ("l", "l"),
    "m": ("m", "m"), "n": ("n", "n"), "r": ("r", "r"), "w": ("ʋ", "ʋ"),
    "j": ("j", "j"), "h": ("ɦ", ""), "ng": ("ŋ", "ŋ"), "ch": ("x", "x"),
    "sch": ("sx", "s"), "sj": ("ʃ", "ʃ"), "tj": ("tj", "tj"),
    "ts": ("ts", "ts"),     "tsj": ("tʃ", "tʃ"), "gu": ("u", "u"),
}
# stop or f/v and a liquid: one consonant for the length of the vowel before
_NL_OPEN2 = {(a, b) for a in "pbtdkgfv" for b in "lr"}
# Onsets Dutch allows after a vowel (a longer one than these is split).
_NL_ONSET2 = {
    ("p", "l"), ("b", "l"), ("k", "l"), ("g", "l"), ("f", "l"), ("v", "l"),
    ("p", "r"), ("b", "r"), ("t", "r"), ("d", "r"), ("k", "r"), ("g", "r"),
    ("f", "r"), ("v", "r"), ("t", "w"), ("d", "w"), ("k", "w"), ("z", "w"),
    ("s", "w"), ("s", "p"), ("s", "t"), ("s", "k"), ("s", "m"), ("s", "n"),
    ("s", "l"), ("k", "n"), ("g", "n"), ("sch", "r"), ("sch", "l"),
    ("sch", "n"), ("sch", "w"), ("sch", "m"), ("p", "j"), ("b", "j"),
}
_NL_DIGRAPH = {
    "aa": "aː", "ee": "eː", "oo": "oː", "uu": "y", "ie": "i", "oe": "u",
    "eu": "øː", "ui": "œy", "au": "ɑu", "ou": "ɑu", "ei": "ɛi", "ij": "ɛi",
    "aai": "aːi", "ooi": "oːi", "oei": "ui", "oi": "ɔi", "ai": "ɑi",
    "aise": "ɛː",
}
_NL_SHORT = {"a": "ɑ", "e": "ɛ", "i": "ɪ", "o": "ɔ", "u": "ʏ"}
_NL_LONG = {"a": "aː", "e": "eː", "i": "i", "o": "oː", "u": "y"}
_NL_UNSTRESSED_OPEN = {"a": "aː", "e": "ə", "i": "i", "o": "oː", "u": "y"}
# Words that no rule reads, or that are loan words, as a hint marks them; a
# value of other letters than its key is a respelling in Dutch spelling.
# Each entry was read from its Wiktionary page (2026-12-01).
_NL_WORDS: dict[str, str] = {
    # unstressed forms
    "de": "de~", "je": "je~", "ze": "ze~", "me": "me~", "ge": "ge~",
    "te": "te~", "we": "we~", "een": "ee~n", "'t": "e~t", "'n": "e~n",
    "'k": "e~k", "z'n": "ze~n", "m'n": "me~n", "d'r": "de~r", "zo'n": "zo:n",
    # stress on another syllable than the rules give
    "hallo": "halló", "alleen": "alléén", "adres": "adrés",
    "pardon": "pardón", "student": "studént", "vandaag": "vandáág",
    "goedkoop": "goedkóóp", "minuut": "minúút", "natuurlijk": "natúúrlijk",
    "omdat": "omdát", "terug": "terúg", "vriendin": "vriendín",
    "waarom": "waaróm", "daarom": "daaróm", "citroen": "citróen",
    "ongeveer": "on|gevéér", "restaurant": "re^storánt",
    "januari": "jà^nuári", "examen": "èxámen", "theater": "the:áter",
    "museum": "mùsé|úm", "mama": "ma^ma", "papa": "pa^pa",
    "goedemorgen": "goèdemórgen", "goedenavond": "goèdenávond",
    "goedenacht": "goèdenácht", "alsjeblieft": "alsjebliéft",
    "alstublieft": "alstubliéft", "telefoon": "tèlefóón",
    "misschien": "mi^schién", "yoghurt": "jo^churt",
    # loan words, respelt in Dutch letters
    "toilet": "twalét", "computer": "kompjóeter", "diner": "diné",
    "station": "sta:sjón", "lunch": "lunsj", "chef": "sjef",
    "chocola": "sjòkolá", "machine": "ma^sjíne", "garage": "garázje",
    "bagage": "bagázje", "logeren": "lozjéren", "bureau": "buróó",
    "cadeau": "kadóó", "douche": "doesj", "chocolade": "sjokoláde",
    "ideeen": "idéeën", "banaan": "banáán", "tomaat": "tomáát", "helaas": "he:láás",
    "hoeveel": "hoevéél", "hotel": "hotél", "familie": "famílie",
    "telefoneren": "tèlefonéren", "kantoor": "kantóór", "gitaar": "gitáár",
    "meneer": "menéér", "mevrouw": "mevróuw", "oranje": "oránje",
    "benzine": "be^nzíne", "bijvoorbeeld": "bijvóórbeeld",
    "waarschijnlijk": "waarschíjnlijk", "akkoord": "akkóórd", "uitstekend": "úitstèkend", "goedemiddag": "goèdemíddag",
    "goedendag": "goèdendág", "dankjewel": "dankjewél", "spaghetti": "spa^gétti",
    "miljoen": "miljóen", "apotheek": "a^pothéék", "opnieuw": "opniéuw",
    "terugkomen": "terúgkòmen", "achtentachtig": "àchtentáchtig", "studeren": "studéren", "chauffeur": "sjofeur",
    "reserveren": "rèse^rvéren", "repareren": "rèparéren", "seizoen": "seizóen", "balkon": "balkón",
    "vannacht": "vannácht",
    "enorm": "enórm", "persoon": "persóón", "tevreden": "tevréden",
    "ingewikkeld": "in|gewikkeld", "morgenochtend": "mòrgenóchtend", "ingang": "in|gang",
    # loan words and compounds read from Wiktionary (2026-12-01); the
    # secondary stress is written where the entry has it
    "champignon": "sjàmpiejón", "ketchup": "ke^tsju^p",
    "politiebureau": "polítie|buròò", "benzinestation": "be^nzíne|sta:sjòn",
    "cafetaria": "càfe:tária", "collega": "colléga", "salaris": "saláris",
    "project": "projékt", "agent": "agént", "procent": "procént",
    "kapot": "kapót", "volledig": "vollédig",
    "interessant": "ìnte~re^ssánt", "kilometer": "kilomèter",
    "bioscoop": "bìo^scóóp", "paraplu": "pàraplú", "pyjama": "pyjáma",
    "precies": "pre~cíes", "inderdaad": "inderdáád", "vooral": "voorál",
    "tegelijk": "te~ge~líjk", "vanavond": "va^návond",
    "meteen": "me~téén", "elkaar": "e^lkáár", "zoiets": "zo:|íets",
    "overhemd": "over|hèmd", "hemzelf": "he^m|zélf",
}
# Two-word phrases said as one (the ts of tot ziens, Wiktionary tɔtˈsins).
_NL_PHRASES = {("tot", "ziens"): "tɔtˈsins"}
_NL_NO_PREFIX = {"bezig", "bezit"}
# separable prefixes (opstaan, uithalen)
_NL_SEPARABLE = re.compile(
    r"(?:op|af|in|aan|uit|bij|door|om|mee|na|toe|weer|terug|onder|over)")


@dataclass
class _NlTok:
    kind: str                   # V nucleus, C consonant
    key: str                    # V: the letters; C: a key of _NL_PH
    start: int                  # letter span in the word
    end: int
    marks: set = field(default_factory=set)
    gem: bool = False           # a doubled letter: closes the syllable before
    letter: str = ""            # the letter, where it matters (c, not s)
    bound: bool = False         # a bar before this token


def _nl_parse(word: str) -> tuple[str, dict[int, set[str]], set[int]]:
    """A word's letters, the marks by letter index (1 primary stress, 2
    secondary, t diaeresis, s cedilla, L long, S short, A schwa) and the
    letter indices where a bar starts a compound's next part."""
    letters: list[str] = []
    marks: dict[int, set[str]] = {}
    bounds: set[int] = set()
    table = {"́": "1", "̀": "2", "̈": "t", "̧": "s"}
    for c in unicodedata.normalize("NFD", word.lower()):
        if c in table and letters:
            marks.setdefault(len(letters) - 1, set()).add(table[c])
        elif c in ":^~" and letters:
            marks.setdefault(len(letters) - 1, set()).add(
                {":": "L", "^": "S", "~": "A"}[c])
        elif c == "|":
            bounds.add(len(letters))
        elif unicodedata.combining(c):
            continue
        else:
            letters.append(c)
    return "".join(letters), marks, bounds


def _nl_tokens(w: str, marks: dict[int, set[str]],
               bounds: set[int]) -> list[_NlTok]:
    """The word's nuclei and consonants. A letter with a diaeresis is a
    nucleus of its own."""
    masked = "".join(c.upper() if "t" in marks.get(i, ()) and c in "aeiouy"
                     else c for i, c in enumerate(w))
    toks: list[_NlTok] = []

    def mk(kind, key, a, b, **kw):
        m: set[str] = set()
        for i in range(a, b):
            m |= marks.get(i, set())
        toks.append(_NlTok(kind, key, a, b, m, bound=a in bounds, **kw))

    i = 0
    n = len(masked)
    while i < n:
        ch = masked[i]
        if ch == "y" and i + 1 < n and masked[i + 1] in "aeiou" and (
                i == 0 or masked[i - 1] in "aeiou"):   # yoghurt, mayonaise
            mk("C", "j", i, i + 1)
            i += 1
            continue
        if ch == "y" and i == 0 and i + 1 < n and masked[i + 1] in "aeiou":
            mk("C", "j", i, i + 1)
            i += 1
            continue
        m = _NL_NUC.match(masked, i)
        if m:
            s = m.group()
            e = m.end()
            if any(j in bounds for j in range(i + 1, e)):
                mk("V", s[0].lower(), i, i + 1)      # a bar splits a pair
                i += 1
                continue
            if s in ("eeuw", "ieuw"):
                mk("V", s[:2], i, e - 2)
                mk("C", "gu", e - 2, e)
            elif s == "uw":
                mk("V", "uu", i, e - 1)
                mk("C", "gu", e - 1, e)
            elif s in ("auw", "ouw"):
                mk("V", s[:2], i, e)
            elif s == "ai" and masked[e:] == "se":
                mk("V", "aise", i, e)           # mayonaise: ɛː
            else:
                mk("V", s.lower(), i, e)
            i = e
            continue
        m = _NL_CONS.match(masked, i)
        if not m:
            raise CannotRead(f"not a Dutch letter: {masked[i]!r}")
        s = m.group()
        e = m.end()
        if any(j in bounds for j in range(i + 1, e)):
            s, e = masked[i], i + 1             # a bar splits a pair
        rest = masked[e:]
        # the rest of this part of a compound (politie|bureau)
        seg = masked[e:min((j for j in bounds if j >= e), default=n)]
        if s == "x":
            mk("C", "k", i, e)
            mk("C", "s", i, e)
        elif s == "qu":
            mk("C", "k", i, e)
            mk("C", "w", i, e)
        elif s == "c":
            soft = "s" in marks.get(i, ()) or rest[:1] in tuple("eiyEIY")
            mk("C", "s" if soft else "k", i, e, letter="c")
        elif s == "q":
            mk("C", "k", i, e)
        elif s == "ck":
            mk("C", "k", i, e, gem=True)
        elif s in ("dt", "th"):
            mk("C", "t", i, e)
        elif s == "ph":
            mk("C", "f", i, e)
        elif len(s) == 2 and s[0] == s[1]:
            mk("C", s[0], i, e, gem=True)
        elif s == "t" and re.fullmatch(r"ie(?:s)?", seg) and i > 1 and \
                masked[i - 1] != "s":
            mk("C", "ts", i, e)
        elif s == "s" and re.fullmatch(r"ie(?:s)?", seg) and i > 1 and \
                masked[i - 1] in "aeiou":
            mk("C", "z", i, e)
        else:
            mk("C", s, i, e)
        i = e
    return toks


def _nl_onset_ok(keys: list[str]) -> bool:
    if len(keys) == 1:
        return keys[0] != "ng"
    if len(keys) == 2:
        return (keys[0], keys[1]) in _NL_ONSET2
    return (len(keys) == 3 and keys[0] == "s" and keys[1] in ("p", "t", "k")
            and keys[2] in ("l", "r", "w"))


def _nl_syllables(toks: list[_NlTok]) -> list[dict]:
    """The syllables: onset, nucleus, coda (lists of tokens) and `closed`."""
    nuclei = [k for k, t in enumerate(toks) if t.kind == "V"]
    if not nuclei:
        return [{"onset": toks, "nuc": None, "coda": [], "closed": False}]
    syls: list[dict] = [{"onset": toks[:nuclei[0]], "nuc": toks[nuclei[0]],
                         "coda": [], "closed": False}]
    for a, b in zip(nuclei, nuclei[1:]):
        cluster = toks[a + 1:b]
        cut = len(cluster)             # where the next onset begins
        bound = next((k for k, t in enumerate(cluster) if t.bound), None)
        if bound is None and cluster and toks[b].bound:
            bound = len(cluster)    # a bar before the vowel: all coda
        if bound is not None:
            cut = bound
        else:
            for take in (min(3, len(cluster)), 2, 1):
                if 0 < take <= len(cluster) and _nl_onset_ok(
                        [t.key for t in cluster[len(cluster) - take:]]):
                    cut = len(cluster) - take
                    break
        syls[-1]["coda"] = cluster[:cut]
        onset = cluster[cut:]
        # a vowel is short before two consonants, even when both begin the
        # next syllable (gisteren), but not before a stop and a liquid (zebra)
        said = [t for t in cluster if t.kind == "C"]
        if said and said[-1].key == "h" and cut < len(cluster):
            said = said[:-1]
        if (onset and (onset[0].gem or (onset[0].key == "sj" and
                                      toks[b].key == "e"))) or \
                len(said) > 2 or (
                len(said) == 2 and (said[0].key, said[1].key) not in _NL_OPEN2):
            syls[-1]["closed"] = True
        syls.append({"onset": onset, "nuc": toks[b], "coda": [],
                     "closed": False})
    syls[-1]["coda"] = toks[nuclei[-1] + 1:]
    for s in syls:
        if any(t.key != "h" for t in s["coda"]):
            s["closed"] = True
    return syls


_NL_STRESS_END = (
    # (ending, syllables at least, the stressed syllable counted from the end)
    (re.compile(r"(?:[ct]ie|sie)s?$"), 3, 2),
    (re.compile(r"(?:logie|grafie|nomie|metrie)$"), 3, 1),
    (re.compile(r"(?:ade|age|ine)$"), 3, 2),
    (re.compile(r"(?:eur|iek|ist|teit|air|ier|ment|rij|tij|ijn)$"), 2, 1),
    (re.compile(r"(?:iseren|ieren)$"), 3, 2),
    (re.compile(r"[^e]ee$"), 2, 1),
    (re.compile(r"theek$"), 3, 1),
    (re.compile(r"(?:isch|aise)$"), 3, 2),      # biologisch, mayonaise
)


# -aal is stressed (maximaal, nationaal), but not in a compound that ends in
# a short word (allemaal, moedertaal, collegezaal, nachtegaal)
_NL_AAL_COMPOUND = re.compile(
    r"(?:(?<![imr])maal|(?<!i)taal|zaal|paal|staal|straal|schaal|haal|"
    r"nachtegaal)$")


# -ent -ant: stressed (interessant, president), but not in a compound that
# ends in a short word or in olifant, betekent
_NL_ANT_COMPOUND = re.compile(
    r"(?:kant|plant|want|klant|krant|trant|olifant|tekent|vent|prent|tent|"
    r"fazant|migrant)$")


def _nl_stress(w: str, syls: list[dict]) -> int:
    n = len(syls)
    if n >= 3 and w.endswith("aal") and not _NL_AAL_COMPOUND.search(w):
        return n - 1
    if n >= 3 and re.search(r"[ea]nt$", w) and not _NL_ANT_COMPOUND.search(w):
        return n - 1                # interessant, president
    for pat, least, back in _NL_STRESS_END:
        if pat.search(w) and n >= least:
            return n - back
    if w.startswith("onge") and n >= 4:
        return 2
    if re.match(r"verge.*[aeiouy]", w) and n >= 4:
        return 2                    # vergelijken: ver+ge, then the stem
    if w not in _NL_NO_PREFIX and n >= 2:
        m = re.match(r"(be|ge|ver|ont)(?P<rest>.+)$", w)
        if m:
            pre, rest = m.group(1), m.group("rest")
            stem_like = re.fullmatch(
                r"[^aeiouy]*e(?:[nrlsmd]|rn|ns|ls|rs|rd)?", rest)
            if (re.search(r"[aeiouy]", rest) and not stem_like and
                    not (pre in ("be", "ge") and rest[0] in "aeiouy")):
                return 1
        m = re.match(r"(er(?=[kv])|her(?=h|in|k|op|ov))", w)
        if m and re.search(r"[aeiouy]", w[len(m.group(1)):]):
            return 1
    return 0


def _nl_vowel(key: str, stressed: bool, closed: bool, marks: set) -> str:
    if "A" in marks:
        return "ə"
    if key in _NL_DIGRAPH:
        return _NL_DIGRAPH[key]
    v = "i" if key == "y" else key
    if "S" in marks:
        return _NL_SHORT[v]
    if "L" in marks:
        return _NL_LONG[v]
    if closed:
        return "ə" if v == "e" and not stressed else _NL_SHORT[v]
    if v == "e":
        return "eː" if stressed else "ə"
    return _NL_LONG[v] if stressed else _NL_UNSTRESSED_OPEN[v]


def _nl_word(raw: str, hint: str | None = None) -> str:
    raw = raw.replace("’", "'")
    plain, own, _ = _nl_parse(raw)
    entry = None
    if hint:
        hint = hint.replace("’", "'")
        if _nl_parse(hint)[0] == plain:
            entry = hint
    if entry is None:
        # a word written with its own marks (één, café) is not looked up
        stressed = any(m & {"1", "2"} for m in own.values())
        entry = raw if stressed else _NL_WORDS.get(plain, raw)
    w, marks, bounds = _nl_parse(entry.replace("'", ""))
    if re.search(r"[aeiouy]'s$", entry) and not entry.startswith("'"):
        marks.setdefault(len(w) - 2, set()).add("L")   # auto's: o is long
    if not w:
        return ""
    if w.startswith("onge") and not bounds:
        bounds = {2}                # on|ge: the n and the g are two letters
    elif re.match(r"(?:op|af)[lr]", w) and not bounds:
        bounds = {2}                # op|lossen: a short vowel, not zebra
    sep = _NL_SEPARABLE.match(w)
    if sep and not bounds and w[sep.end():sep.end() + 1] == "h":
        bounds = {sep.end()}        # op|halen: p and h are two letters
    zelf = len(w) > 5 and w.endswith("zelf")
    if zelf and not bounds:
        bounds = {len(w) - 4}       # mezelf, zichzelf: the z is voiced
    if sep and not bounds and sep.group() not in ("na", "om", "in"):
        # oversteken, opstellen: the stem's e is full (it has a secondary
        # stress), not a schwa (not after na- om- in-: naderen, interen)
        stem = re.fullmatch(r"([^aeiouy]{1,3})e([^aeiouy]{1,2})en",
                            w[sep.end():])
        if stem and not w.endswith("eren"):
            marks.setdefault(sep.end() + len(stem.group(1)), set()).add(
                "S" if len(stem.group(2)) == 2 else "L")   # opstellen: ɛ
    if not marks and not bounds and re.search(r"ationa|ationeel|ationele", w):
        w = re.sub(r"(?<=a)tion(?=[ae])", "tsjon", w)   # nationaal: (t)ʃ
    if w.endswith("centrum") and len(w) > 7 and not bounds:
        marks.setdefault(len(w) - 6, set()).add("2")   # winkelcentrum
    tens = re.fullmatch(r"(.+en)(?:twintig|dertig|veertig|vijftig|zestig|"
                        r"zeventig|tachtig|negentig)", w)
    if tens and not bounds:
        # eenentwintig: the tens word begins a part (negenen|negentig has
        # two n), and zes-en keeps its s in the coda
        bounds = {len(tens.group(1))}
        if tens.group(1).endswith("zesen"):
            bounds.add(len(tens.group(1)) - 2)
    if re.match(r"her(?=h|in|k|op|ov)|er(?=[kv])", w):
        marks.setdefault(w.index("e"), set()).add("S")   # herinneren: ɛ
    for c in w:
        if not "a" <= c <= "z":
            raise CannotRead(f"not a Dutch letter: {c!r}")
    toks = _nl_tokens(w, marks, bounds)
    syls = _nl_syllables(toks)
    n = len(syls)
    primary = next((k for k, s in enumerate(syls) if s["nuc"] and
                    "1" in s["nuc"].marks), None)
    secondary = next((k for k, s in enumerate(syls) if s["nuc"] and
                      "2" in s["nuc"].marks), None)
    tens = re.fullmatch(r"(.+en)(?:twintig|dertig|veertig|vijftig|zestig|"
                        r"zeventig|tachtig|negentig)", w)
    if tens and secondary is None and n >= 4:
        # eenentwintig: the first syllable, and a secondary on the tens
        secondary = _nl_syl_at(syls, len(tens.group(1)))
    if primary is None and zelf and n > 1:
        primary = _nl_syl_at(syls, len(w) - 4)      # mezelf: the zelf
    if primary is None:
        primary = _nl_stress(w, syls) if n > 1 else 0
    schwa: set[int] = set()         # -ig and -lijk, if unstressed
    for pat in (r"i(?=g(?:e|en|er|ere|st|ste|heid)?$)",
                r"(?<=l)ij(?=k(?:e|en|er|ere|s|st|ste|heid)?$)"):
        m = re.search(pat, w)
        if m:
            schwa.add(m.start())
    isch = re.search(r"i(?=sch$)", w)  # -isch: i, not ɪ (praktisch)
    isch_word = bool(isch) and n >= 3
    out: list[str] = []
    for k, s in enumerate(syls):
        ph = "".join(_nl_cons(t, toks, True) for t in s["onset"])
        if s["nuc"] is not None:
            nuc = s["nuc"]
            stressed = n == 1 or k == primary or k == secondary
            if (nuc.key == "ie" and not s["coda"] and k + 1 < n and
                    [t.key for t in syls[k + 1]["onset"]] == ["r"]):
                ph += "iː"              # vieren, dieren
            elif nuc.start in schwa and not stressed:
                ph += "ə"
            elif isch and nuc.start == isch.start() and not stressed:
                ph += "i"
            elif isch_word and nuc.key == "e" and not stressed and (
                    k == 0 or (k + 1 < n and not syls[k + 1]["onset"])):
                # elastisch, epidemisch, paleolithisch: a full e
                ph += "ɛ" if s["closed"] else "eː"
            elif nuc.key == "ie" and n > 1 and k == n - 1 == primary and \
                    re.search(r"ier$", w):
                ph += "iː"              # papier, plezier
            else:
                ph += _nl_vowel(nuc.key, stressed, s["closed"], nuc.marks)
        ph += "".join(_nl_cons(t, toks, False) for t in s["coda"])
        if n > 1 and k == primary:
            ph = "ˈ" + ph
        elif n > 1 and k == secondary:
            ph = "ˌ" + ph
        out.append(ph)
    return "".join(out)


def _nl_syl_at(syls: list[dict], pos: int) -> int | None:
    """The syllable whose nucleus is the first at or after letter [pos]."""
    for k, s in enumerate(syls):
        if s["nuc"] is not None and s["nuc"].start >= pos:
            return k
    return None


def _nl_cons(t: _NlTok, flat: list[_NlTok], onset: bool) -> str:
    k = flat.index(t)
    nxt = flat[k + 1] if k + 1 < len(flat) else None
    if t.key == "n" and nxt is not None and nxt.kind == "C" and \
            nxt.key in ("k", "g"):
        return "ŋ"                  # bank, inkopen, ingang
    if t.key == "h":
        return "ɦ" if nxt is not None and nxt.kind == "V" else ""
    on, co = _NL_PH[t.key]
    prev = flat[k - 1] if k else None
    if onset and t.key == "s" and t.letter != "c" and not t.gem and \
            prev is not None and \
            prev.kind == "V" and nxt is not None and nxt.kind == "V":
        return "z"                  # basis, asiel, organiseren
    if onset and t.key == "v" and prev is not None and prev.key == "f":
        return ""                   # afval: the f and the v are one sound
    if onset and t.key in ("g", "z") and not t.bound and prev is not None and \
            prev.kind == "C" and prev.key in ("p", "t", "k", "f", "s", "ch"):
        return "x" if t.key == "g" else "s"     # uitgaan, afzien
    if t.gem:                       # said once, voiced between vowels
        return on
    return on if onset else co


def dutch_ipa(text: str, hint: str | None = None) -> str:
    """Standard Netherlands Dutch, broad. [hint] is the text with each word
    marked as a dictionary marks it (see the section header): an acute on the
    stressed vowel, a grave on a secondary stress, a colon after a long
    vowel, a caret after a short one, a tilde after a schwa and a bar between
    the parts of a compound; it is used only if, with its marks removed, it
    is the text. The limits are the section header's: lexical stress outside
    the endings and prefixes it names, loan word stress and sounds, the length
    of an unstressed open vowel, and the unstressed e that is not a schwa.
    Raises CannotRead for a letter Dutch spelling does not use."""
    text = unicodedata.normalize("NFC", text.lower())
    words = _nl_words(text)
    hints = _nl_hint_words(words, hint)
    out = []
    k = 0
    while k < len(words):
        if not hints and tuple(words[k:k + 2]) in _NL_PHRASES:
            out.append(_NL_PHRASES[tuple(words[k:k + 2])])
            k += 2
            continue
        out.append(_nl_word(words[k], hints[k] if hints else None))
        k += 1
    return " ".join(w for w in out if w)


_NL_ALLOWED = set("abcdefghijklmnopqrstuvwxyz'’")
# acute, grave, circumflex, diaeresis, cedilla
_NL_MARKS = set("\u0301\u0300\u0302\u0308\u0327")


def _nl_words(text: str) -> list[str]:
    """The words of [text]: no punctuation; a hyphen or space ends a word and
    a clitic 's joins the word after it ('s morgens)."""
    words: list[str] = []
    for t in re.split(r"[\s\-–—]+", text):
        t = "".join(c for c in t if c not in _NL_PUNCT)
        if not t:
            continue
        for c in unicodedata.normalize("NFD", t):
            if c in _NL_MARKS or c in _NL_ALLOWED or c in ":^~|":
                continue
            raise CannotRead(f"not a Dutch letter: {c!r}")
        words.append(t)
    merged: list[str] = []
    k = 0
    while k < len(words):
        if words[k] in ("'s", "’s") and k + 1 < len(words):
            merged.append("s" + words[k + 1])
            k += 2
        else:
            merged.append(words[k])
            k += 1
    return merged


def _nl_hint_words(words: list[str], hint: str | None) -> list[str]:
    if not hint:
        return []
    hw = _nl_words(unicodedata.normalize("NFC", hint.lower()))
    if len(hw) != len(words) or any(
            _nl_parse(a)[0].replace("'", "") != _nl_parse(b)[0].replace(
                "'", "") for a, b in zip(hw, words)):
        return []
    return hw


def _dutch(text: str, hint: str | None) -> Transcription:
    ipa = dutch_ipa(text, hint)
    words = _nl_words(unicodedata.normalize("NFC", text.lower()))
    fitted = not hint or bool(_nl_hint_words(words, hint))
    return Transcription(text, ipa, fitted)


# --- Punjabi (Gurmukhi) ------------------------------------------------------

# Eastern Punjabi in Gurmukhi (U+0A00), read by punjabi() below. The decks'
# conventions, from the first pa cards and wiki/Deck-Work-Queue-PA.md:
#  - the reading keeps every letter, aspirates and h included (ghar, dhanvād,
#    cāh, paṛh), and writes ੇ ੋ as e o (there is no short e or o): merā, bolo;
#    ਸ਼ ਖ਼ ਗ਼ ਜ਼ ਫ਼ ਲ਼ are ś k͟h ġ z f ḷ;
#  - the bindi ਂ is ṁ everywhere (hāṁ, pīṁdā); the tippi ੰ is the nasal
#    consonant of the stop after it (caṅgā, pañjābī, miṇṭ), n or m before a
#    nasal (kinne, kamm), and ṁ before anything else (saṁsār);
#  - the addak ੱ holds the next consonant: ikk, vicc, callīe, vaḍḍā;
#  - the inherent vowel is a, said [ə]; a word's last one is not said.
# Sounds (Wikipedia "Punjabi language", Phonology; Wiktionary's Punjabi
# entries, read 2026-12-03):
#  - vowels ɪ iː ʊ uː eː ɛː oː ɔː aː ə. A nasal sign after a long vowel
#    nasalises it, before a stop too (ਹਾਂ ɦãː, ਪੀਂਦਾ pĩːd̪aː). After a short
#    vowel it is a nasal consonant homorganic with the stop after it (ਚੰਗਾ
#    tʃəŋɡaː, ਮੁੰਡਾ mʊɳɖaː, ਪੰਜਾਬੀ pəɲdʒaːbiː), n before ਸ (ਸੰਸਾਰ sənsaːɾ),
#    and the same nasal held before a nasal (ਕਿੰਨਾ kɪnːaː, ਕੰਮ kəmː);
#  - a consonant held by the addak is long (ː): ਇੱਕ ɪkː, ਵੱਡਾ ʋəɖːaː;
#  - TONE. ਘ ਝ ਢ ਧ ਭ (gh jh ḍh dh bh) lost their breath and left a tone:
#      * word-initial: said k tʃ ʈ t̪ p, and the vowel after them has the LOW
#        tone, written ˥˩ (a falling contour: Wikipedia calls it "falling",
#        Wiktionary writes ghoṛā koː˥˩ɽaː): ਘੋੜਾ koː˥˩ɽaː, ਘਰ kə˥˩ɾ,
#        ਧੰਨਵਾਦ t̪ə˥˩nːʋaːd̪. ਕੋੜਾ, with ਕ, is level;
#      * not word-initial: said as the plain voiced stop ɡ dʒ ɖ d̪ b, and the
#        vowel before them has the HIGH tone, written ˥ (a rising contour:
#        Wikipedia "rising", Wiktionary cāh t͡ʃäː˥): ਮੋਢਾ moː˥ɖaː, ਦੁੱਧ d̪ʊ˥d̪ː;
#    ਹ is the other tonal consonant: after a vowel, or as the subjoined ੍ਹ, it
#    is not said and the vowel before it has the high tone: ਚਾਹ tʃaː˥, ਮੂੰਹ
#    mũː˥, ਚੜ੍ਹ tʃə˥ɽ, ਸੋਹਣਾ soː˥ɳaː. With ih, uh, ah, ahi and ahu the vowel
#    becomes eː, oː, aː, ɛː and ɔː: ਇਹ eː˥, ਉਹ oː˥, ਸ਼ਹਿਰ ʃɛː˥ɾ, ਬਹੁਤ bɔː˥t̪.
#    Before a long vowel it is ɦ (ਸਹੀ səɦiː, ਨਹੀਂ nəɦĩː, as the cards and most
#    of Wiktionary's entries say), except in a short vowel and ਹਾ, where the
#    h goes and the ā has the low tone (ਪਹਾੜ pəaː˥˩ɽ, ਤੁਹਾਡਾ t̪ʊaː˥˩ɖaː:
#    Wikipedia's pahāṛ > păā̀ṛ). Word-initial ਹ is ɦ (ਹਾਂ ɦãː, ਹੈ ɦɛː). A
#    level tone is not marked, and a
#    tone mark follows the vowel with its length and nasal mark. Wiktionary's
#    marks for the same words differ among themselves (˥˩ ˥ ˦ ˩ ˨ ˩˥, and a
#    place after the syllable's last consonant: kəlː˥): this is one fixed
#    spelling of them, not theirs.
#  - not modelled: stress after the first syllable, the rising-falling
#    fourth tone, the vowel lengthened before a final nasal (ਕਿਉਂ).
# The hint (the word typed in Latin) decides which inherent vowels are said
# (karnā: ਕਰਨਾ kərnaː); without one, Hindi's rule drops the middle ones.

PA_BASE = {
    "ਕ": "k", "ਖ": "kh", "ਗ": "g", "ਘ": "gh", "ਙ": "ṅ", "ਚ": "c", "ਛ": "ch",
    "ਜ": "j", "ਝ": "jh", "ਞ": "ñ", "ਟ": "ṭ", "ਠ": "ṭh", "ਡ": "ḍ", "ਢ": "ḍh",
    "ਣ": "ṇ", "ਤ": "t", "ਥ": "th", "ਦ": "d", "ਧ": "dh", "ਨ": "n", "ਪ": "p",
    "ਫ": "ph", "ਬ": "b", "ਭ": "bh", "ਮ": "m", "ਯ": "y", "ਰ": "r", "ਲ": "l",
    "ਵ": "v", "ਸ": "s", "ਹ": "h", "ੜ": "ṛ"}
# A consonant with a nukta (ਸ਼ ਖ਼ ਗ਼ ਜ਼ ਫ਼ ਲ਼), as NFC writes them: base and U+0A3C.
PA_NUKTA = {"s": "ś", "kh": "k͟h", "g": "ġ", "j": "z", "ph": "f", "l": "ḷ",
            "k": "q"}
PA_SIGNS = {"ਾ": "aa", "ਿ": "i", "ੀ": "ii", "ੁ": "u", "ੂ": "uu", "ੇ": "e",
            "ੈ": "ai", "ੋ": "o", "ੌ": "au"}
PA_VOWELS = {"ਅ": "a", "ਆ": "aa", "ਇ": "i", "ਈ": "ii", "ਉ": "u", "ਊ": "uu",
             "ਏ": "e", "ਐ": "ai", "ਓ": "o", "ਔ": "au"}
# ਅ ੲ ੳ carry a vowel sign: ਅ+ਾ is ਆ, ੲ+ਿ is ਇ, ੳ+ੁ is ਉ.
PA_CARRIERS = {"ਅ", "ੲ", "ੳ"}
PA_TIPPI, PA_BINDI, PA_ADDAK, PA_CANDRA = "ੰ", "ਂ", "ੱ", "ਁ"
PA_VIRAMA, PA_NUKTA_SIGN = "੍", "਼"
PA_DIGITS = {chr(0x0A66 + n): str(n) for n in range(10)}
PA_PUNCT = {"।": ".", "॥": ".", "…": "...", "—": " - ", "–": " - "}
# ਘ ਝ ਢ ਧ ਭ: the plain stop said word-initially (voiceless) and elsewhere
# (voiced).
PA_TONAL = {"gh": ("k", "ɡ"), "jh": ("tʃ", "dʒ"), "ḍh": ("ʈ", "ɖ"),
            "dh": ("t̪", "d̪"), "bh": ("p", "b")}
PA_ASPIRATES = {"kh", "gh", "ch", "jh", "ṭh", "ḍh", "th", "dh", "ph", "bh"}
PA_LOW, PA_HIGH = "˥˩", "˥"
# The nasal consonant of the stop after a tippi (or a bindi on a short vowel).
PA_NASAL_OF = {"k": "ṅ", "kh": "ṅ", "g": "ṅ", "gh": "ṅ", "ṅ": "ṅ",
               "c": "ñ", "ch": "ñ", "j": "ñ", "jh": "ñ", "ñ": "ñ",
               "ṭ": "ṇ", "ṭh": "ṇ", "ḍ": "ṇ", "ḍh": "ṇ", "ṇ": "ṇ", "ṛ": "ṇ",
               "t": "n", "th": "n", "d": "n", "dh": "n", "n": "n",
               "p": "m", "ph": "m", "b": "m", "bh": "m", "m": "m"}
PA_NASAL_IPA = {"ṅ": "ŋ", "ñ": "ɲ", "ṇ": "ɳ", "n": "n", "m": "m"}
# After a short vowel a tippi before these is an n (ਸੰਸਾਰ sənsaːɾ).
PA_N_BEFORE = {"s", "ś", "z", "f", "k͟h", "ġ", "q", "h"}


def _pa_units(word: str) -> list[Unit]:
    """[word] (no spaces) as units: a consonant is `C`, a written vowel `V`
    or `S` (a sign), the inherent vowel `I`, a nasal sign `N` (letter
    "tippi" or "bindi"). A consonant held by the addak is two `C` units, the
    first marked `gem` (it carries no sound of its own); a subjoined letter
    (the ਰ of ਪ੍ਰ, the ਹ of ਪੜ੍ਹ) is a `C` marked `sub`."""
    units: list[Unit] = []
    chars = list(unicodedata.normalize("NFC", word))
    i = 0
    held = False

    def consonant_at(i: int) -> tuple[str, int] | None:
        c = chars[i] if i < len(chars) else ""
        if c not in PA_BASE:
            return None
        letter = PA_BASE[c]
        i += 1
        if i < len(chars) and chars[i] == PA_NUKTA_SIGN:
            letter = PA_NUKTA.get(letter, letter)
            i += 1
        return letter, i

    while i < len(chars):
        c = chars[i]
        got = consonant_at(i)
        if got is not None:
            letter, i = got
            if held:
                first = Unit("C", letter[:-1] if letter in PA_ASPIRATES
                             else letter)
                first.gem = True
                units.append(first)
                held = False
            units.append(Unit("C", letter))
            # A subjoined letter: the ਰ of ਪ੍ਰ, the ਹ of ਪੜ੍ਹ.
            if i < len(chars) and chars[i] == PA_VIRAMA:
                sub = consonant_at(i + 1)
                if sub is not None:
                    letter, i = sub
                    u = Unit("C", letter)
                    u.sub = True
                    units.append(u)
            if i < len(chars) and chars[i] in PA_SIGNS:
                units.append(Unit("S", PA_SIGNS[chars[i]]))
                i += 1
            else:
                units.append(Unit("I", "a"))
            continue
        if c in PA_CARRIERS:
            if i + 1 < len(chars) and chars[i + 1] in PA_SIGNS:
                units.append(Unit("V", PA_SIGNS[chars[i + 1]]))
                i += 2
            else:
                units.append(Unit("V", PA_VOWELS.get(c, "a")))
                i += 1
            continue
        if c in PA_VOWELS:
            units.append(Unit("V", PA_VOWELS[c]))
        elif c == PA_ADDAK:
            held = True
        elif c in (PA_TIPPI, PA_BINDI, PA_CANDRA):
            units.append(Unit("N", "tippi" if c == PA_TIPPI else "bindi"))
        elif c in PA_DIGITS:
            units.append(Unit("P", PA_DIGITS[c]))
        elif c in PA_PUNCT:
            units.append(Unit("P", PA_PUNCT[c]))
        elif c in QUOTES:
            units.append(Unit("P", QUOTES[c]))
        elif c in ZW or c in (PA_NUKTA_SIGN, PA_VIRAMA):
            pass
        else:
            units.append(Unit("P", c))
        i += 1
    return units


def _pa_default_drops(units: list[Unit]) -> set[int]:
    """The inherent vowels not said, with no hint that fits: a word's last
    one, and Hindi's VC_CV middle ones (ਕਰਨਾ kərnaː). One before a vowel or a
    nasal sign is always said, and one after a ਹ that follows a vowel is
    not (ਸੋਹਣਾ)."""
    drops: set[int] = set()
    vowels = [u for u in units if u.kind in ("V", "S", "I")]
    for k, u in enumerate(units):
        if u.kind != "I":
            continue
        nxt = units[k + 1] if k + 1 < len(units) else None
        if nxt is not None and nxt.kind in ("V", "N", "S"):
            continue
        if nxt is None or nxt.kind == "P":
            # a word of one consonant keeps its vowel
            if len(vowels) > 1:
                drops.add(k)
            continue
        prev = units[k - 1]
        if prev.kind == "C" and prev.letter == "h" and k >= 2 and \
                not getattr(prev, "sub", False) and \
                units[k - 2].kind in ("V", "S", "I"):
            drops.add(k)
        elif _pa_schwa_drops(units, k):
            drops.add(k)
    return drops


def _pa_schwa_drops(units: list[Unit], k: int) -> bool:
    """Hindi's VC_CV rule (`_schwa_drops`), where a nasal sign counts as the
    vowel's: ਧੰਨਵਾਦ dhannvād."""
    if k < 2 or k + 2 >= len(units):
        return False
    before, after_c, after_v = units[k - 2], units[k + 1], units[k + 2]
    said_after = after_v.kind == "S" or (
        after_v.kind == "I" and k + 3 < len(units)
        and units[k + 3].kind not in ("SP", "P"))
    return (before.kind in ("V", "S", "I", "N") and after_c.kind == "C"
            and said_after)


def _pa_pick(units: list[Unit], hint: str) -> tuple[set[int], bool]:
    """The inherent vowels dropped (indexes into [units]) and whether the
    hint fitted. A vowel before a vowel or a nasal sign is never dropped."""
    drops = _pa_default_drops(units)
    if not hint:
        return drops, True
    picked = align(units, hint, "pa")
    if picked is None:
        return drops, False
    # A word's last inherent vowel is never said, whatever a hint types
    # (riccha for ਰਿੱਛ), nor the one after a ਹ that follows a vowel.
    out: set[int] = {k for k in drops if k + 1 >= len(units) or
                     units[k + 1].kind == "P" or
                     (units[k - 1].kind == "C" and units[k - 1].letter == "h")}
    for k, (u, ch) in enumerate(zip(units, picked)):
        if u.kind != "I":
            continue
        nxt = units[k + 1] if k + 1 < len(units) else None
        if ch.tag == "drop" and (nxt is None or nxt.kind not in ("V", "N")):
            out.add(k)
    return out, True


def punjabi(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Gurmukhi's letters and the rules in
    the comment above. The narrow IPA (the `phonetic` field) is not made
    here."""
    words = text.split(" ")
    hints = hint.split(" ") if hint else []
    paired = len(hints) == len(words)
    if not paired:
        hints = [""] * len(words)
    iso_out: list[str] = []
    ipa_out: list[str] = []
    fitted = paired or not hint
    for w, h in zip(words, hints):
        if not w:
            continue
        iso, ipa, ok = _pa_word(w, h)
        fitted = fitted and ok
        iso_out.append(iso)
        if ipa:
            ipa_out.append(ipa)
    return Transcription(_tidy(" ".join(iso_out)),
                         unicodedata.normalize("NFC", " ".join(ipa_out)),
                         fitted)


def _pa_word(word: str, hint: str) -> tuple[str, str, bool]:
    units = _pa_units(word)
    if not units:
        return "", "", True
    drops, fitted = _pa_pick(units, hint.lower())
    iso: list[str] = []
    # Pieces of the IPA: k is V (a vowel: it may be nasalised and take a
    # tone) or C; a held consonant takes a ː.
    segs: list[dict] = []
    low_pending = False
    hold = False
    skip = 0
    n = len(units)

    def vowel_before() -> dict | None:
        for s in reversed(segs):
            if s["k"] == "V":
                return s
        return None

    def put_vowel(ipa: str) -> None:
        nonlocal low_pending
        segs.append({"k": "V", "t": ipa, "tone": PA_LOW if low_pending
                     else "", "nasal": False, "long": ipa.endswith("ː")})
        low_pending = False

    def next_said(j: int) -> int:
        while j < n and units[j].kind == "I" and j in drops:
            j += 1
        return j

    for k, u in enumerate(units):
        if skip:
            skip -= 1
            continue
        if u.kind == "P":
            iso.append(u.letter if u.letter not in "'\"" else "'")
        elif u.kind == "I":
            if k not in drops:
                iso.append("a")
                put_vowel("ə")
        elif u.kind in ("V", "S"):
            i_iso, i_ipa = VOWEL_TABLES["pa"][u.letter]
            iso.append(i_iso)
            put_vowel(i_ipa)
        elif u.kind == "N":
            hold = _pa_nasal(units, k, iso, segs)
        elif u.kind == "C" and getattr(u, "gem", False):
            iso.append(u.letter)
            hold = True
        elif u.kind == "C":
            letter = u.letter
            i_iso, i_ipa = consonant(letter, "pa")
            if letter in PA_TONAL:
                if not segs:
                    i_ipa = PA_TONAL[letter][0]
                    low_pending = True
                else:
                    i_ipa = PA_TONAL[letter][1]
                    v = vowel_before()
                    if v is not None and not v["tone"]:
                        v["tone"] = PA_HIGH
            elif letter == "h":
                sub = getattr(u, "sub", False)
                v = vowel_before() if sub else \
                    segs[-1] if segs and segs[-1]["k"] == "V" else None
                j = next_said(k + 1)
                follow = units[j] if j < n else None
                ends = follow is None or follow.kind in ("P", "C")
                merges = (not sub and v is not None and v["t"] == "ə" and
                          follow is not None and follow.kind == "S" and
                          follow.letter in ("i", "u"))
                # Said as ɦ: at the start of a word or a syllable that is
                # a long vowel's or after a consonant. Not said: after a
                # vowel at the end of a word or before a consonant, and in
                # ahi, ahu (ਸ਼ਹਿਰ, ਬਹੁਤ), or as the subjoined ੍ਹ.
                # A short vowel and ਹਾ (ਪਹਾੜ, ਤੁਹਾਡਾ): the h goes, the ā has
                # the low tone (Wikipedia: pahāṛ > păā̀ṛ).
                blend = (not sub and v is not None and not v["long"] and
                         follow is not None and follow.kind == "S" and
                         follow.letter == "aa" and j == k + 1)
                if blend:
                    iso.append("h")
                    low_pending = True
                    continue
                if v is None or not (sub or ends or merges):
                    i_ipa = "ɦ"
                else:
                    iso.append("h")
                    v["tone"] = PA_HIGH
                    if sub:
                        pass
                    elif v["t"] == "ɪ" and ends:
                        v["t"], v["long"] = "eː", True
                    elif v["t"] == "ʊ" and ends:
                        v["t"], v["long"] = "oː", True
                    elif v["t"] == "ə" and ends:
                        v["t"], v["long"] = "aː", True
                    elif merges:
                        v["t"], v["long"] = ("ɛː", True) if \
                            follow.letter == "i" else ("ɔː", True)
                        iso.append(VOWEL_TABLES["pa"][follow.letter][0])
                        skip = j - k
                    continue
            iso.append(i_iso)
            segs.append({"k": "C", "t": i_ipa + ("ː" if hold else "")})
            hold = False
    return "".join(iso), "".join(_pa_seg(s) for s in segs), fitted


def _pa_seg(s: dict) -> str:
    t = s["t"]
    if s["k"] == "V":
        if s["nasal"]:
            t = t[0] + "̃" + t[1:]
        return t + s["tone"]
    return t


def _pa_nasal(units: list[Unit], k: int, iso: list[str],
              segs: list[dict]) -> bool:
    """The tippi or bindi at [k]: its reading and its sound. True when it
    is a nasal that holds the nasal after it (ਕਿੰਨਾ kɪnːaː)."""
    u = units[k]
    nxt = units[k + 1] if k + 1 < len(units) else None
    target = nxt.letter if nxt is not None and nxt.kind == "C" else None
    v = segs[-1] if segs and segs[-1]["k"] == "V" else None
    short = v is not None and not v["long"]
    if target in PA_NASAL_OF and v is not None:
        letter = PA_NASAL_OF[target]
        iso.append(letter if u.letter == "tippi" else "ṁ")
        if target in ("n", "m", "ṇ", "ṅ", "ñ"):
            return True
        segs.append({"k": "C", "t": PA_NASAL_IPA[letter]})
        return False
    iso.append("ṁ")
    if short and target in PA_N_BEFORE:
        segs.append({"k": "C", "t": "n"})
    elif v is not None:
        v["nasal"] = True
    return False


# --- Nepali ------------------------------------------------------------------

# Nepali (ne) in Devanagari: the reading in ISO 15919's letters as the decks
# write it, and broad IPA. Sources (all CC BY-SA, read 2026-12-03):
# en.wikipedia.org "Nepali language" (Phonology) and "Help:IPA/Nepali";
# en.wiktionary.org Nepali entries (pronunciations, read through kaikki.org).
#
#   Vowels: inherent अ ʌ (written a), आ aː, ए e, ओ o, ऐ ʌi, औ ʌu, ऋ ri. ि ी
#     and ु ू are one quality in speech, so the IPA has i and u (no length)
#     while the reading keeps ISO's length (i ī u ū). A chandrabindu or an
#     anusvara that is not before a consonant nasalises the vowel (ũ, ãː).
#   Consonants: the affricates are t͡s t͡sʰ d͡z d͡zʱ (च छ ज झ), as both
#     sources give them (the course's first 39 cards wrote t͡ʃ: that
#     is a decision recorded in the pull request); श ष स are all s, which is
#     the sources' one phoneme (ʃ is a loanword variant and is not written);
#     त थ द ध are dental t̪ t̪ʰ d̪ d̪ʱ, ट ठ ड ढ retroflex; ण is n, the native
#     phoneme that Wikipedia says replaces ɳ; ह ɦ; ङ ŋ; ञ ɲ; व w, but b
#     beside i, e, o and ai ("constrained", Help:IPA/Nepali: विद्यार्थी
#     bid̪jaːrt̪ʰi; a heuristic: Wikipedia lists more contexts than the
#     engine can tell); क्ष t͡sʰ and ज्ञ ɡj (Wiktionary: क्षेत्र t͡sʰet̪rʌ, ज्ञान
#     ɡjan); murmured stops are ɡʱ bʱ d̪ʱ and so on, as Wikipedia writes them.
#   Schwa: a medial inherent vowel between two syllables is dropped, as in
#     Hindi, right to left (सरकार sarkār, तरकारी, दरबार; Wiktionary
#     [sʌrkär] [t̪ʌrkäɾi] [d̪ʌrbär]), but not in a conjunct (चन्द्रमा keeps
#     the a of the cluster), not after ह, not before a vowel-less syllable,
#     and not where the next consonant is r l y v (कसरी kasarī: Wiktionary
#     [kʌsʌɾi]); a hint that types the a keeps it. A word-final one
#     is dropped (घर ɡʱʌr is ghar, नेपाल nepāl) except where Wikipedia says
#     it is kept: after a conjunct (अन्त anta), in a verb form, in adverbs
#     and postpositions. The engine knows a verb only by its endings (छ, and
#     the negative -इन -एन -ऐन) and the words in _NE_KEEP_A; any other word
#     is read as a noun (verb detection is by ending only). A hint (the word
#     typed) overrides it: `ghara` keeps the schwa, `ghar` drops it, and it
#     is what decides for a bare imperative stem (गर, जा).
#   Not marked: stress (Nepali stress is not written in broad IPA here, as
#     for Hindi and Marathi), intervocalic h-deletion and the fricative
#     variants of aspirates (Wikipedia's [x ɸ ɣ β]).
#   The reading: च c, छ ch, श ś, ष ṣ, ण ṇ, व v (always), a retroflex or
#     dental letter as ISO; ए ओ are e o; ऐ औ are ai au; ऋ is ri; ज्ञ is gy;
#     a chandrabindu is ũ where the nasal vowel has its own letter (ĩ ũ ẽ õ
#     ã) and m̐ otherwise (hām̐); an anusvara is ṁ at the end of a word or
#     before y r l v s h, and the nasal of the next stop's class before a stop
#     (aṅgrejī).

_NE_C = {
    0x15: ("k", "k"), 0x16: ("kh", "kʰ"), 0x17: ("g", "ɡ"),
    0x18: ("gh", "ɡʱ"), 0x19: ("ṅ", "ŋ"),
    0x1A: ("c", "t͡s"), 0x1B: ("ch", "t͡sʰ"), 0x1C: ("j", "d͡z"),
    0x1D: ("jh", "d͡zʱ"), 0x1E: ("ñ", "ɲ"),
    0x1F: ("ṭ", "ʈ"), 0x20: ("ṭh", "ʈʰ"), 0x21: ("ḍ", "ɖ"),
    0x22: ("ḍh", "ɖʱ"), 0x23: ("ṇ", "n"),
    0x24: ("t", "t̪"), 0x25: ("th", "t̪ʰ"), 0x26: ("d", "d̪"),
    0x27: ("dh", "d̪ʱ"), 0x28: ("n", "n"),
    0x2A: ("p", "p"), 0x2B: ("ph", "pʰ"), 0x2C: ("b", "b"),
    0x2D: ("bh", "bʱ"), 0x2E: ("m", "m"),
    0x2F: ("y", "j"), 0x30: ("r", "r"), 0x32: ("l", "l"), 0x35: ("v", "w"),
    0x36: ("ś", "s"), 0x37: ("ṣ", "s"), 0x38: ("s", "s"), 0x39: ("h", "ɦ"),
}
# क़ ख़ ग़ ज़ ड़ ढ़ फ़ य़ (precomposed, or with a nukta after the letter).
_NE_NUKTA = {0x15: ("q", "q"), 0x16: ("k͟h", "x"), 0x17: ("ġ", "ɣ"),
             0x1C: ("z", "z"), 0x21: ("ṛ", "ɽ"), 0x22: ("ṛh", "ɽʱ"),
             0x2B: ("f", "f"), 0x2F: ("ẏ", "j")}
_NE_PRECOMPOSED = {0x58: 0x15, 0x59: 0x16, 0x5A: 0x17, 0x5B: 0x1C,
                   0x5C: 0x21, 0x5D: 0x22, 0x5E: 0x2B, 0x5F: 0x2F}
# Vowel name to (reading, IPA).
_NE_V = {"a": ("a", "ʌ"), "aa": ("ā", "aː"), "i": ("i", "i"),
         "ii": ("ī", "i"), "u": ("u", "u"), "uu": ("ū", "u"),
         "r": ("ri", "ri"), "e": ("e", "e"), "ai": ("ai", "ʌi"),
         "o": ("o", "o"), "au": ("au", "ʌu")}
_NE_INDEP = {0x05: "a", 0x06: "aa", 0x07: "i", 0x08: "ii", 0x09: "u",
             0x0A: "uu", 0x0B: "r", 0x0F: "e", 0x10: "ai", 0x11: "o", 0x13: "o",
             0x14: "au"}
_NE_SIGN = {0x3E: "aa", 0x3F: "i", 0x40: "ii", 0x41: "u", 0x42: "uu",
            0x43: "r", 0x45: "o", 0x47: "e", 0x48: "ai", 0x49: "o", 0x4B: "o",
            0x4C: "au"}
_NE_NASAL_OF = {"k": "ṅ", "kh": "ṅ", "g": "ṅ", "gh": "ṅ", "ṅ": "ṅ",
                "c": "ñ", "ch": "ñ", "j": "ñ", "jh": "ñ", "ñ": "ñ",
                "ṭ": "ṇ", "ṭh": "ṇ", "ḍ": "ṇ", "ḍh": "ṇ", "ṇ": "ṇ",
                "t": "n", "th": "n", "d": "n", "dh": "n", "n": "n",
                "p": "m", "ph": "m", "b": "m", "bh": "m", "m": "m"}
_NE_NASAL_IPA = {"ṅ": "ŋ", "ñ": "ɲ", "ṇ": "n", "n": "n", "m": "m"}
# Words that keep a final schwa (Wikipedia: adverbs and postpositions, and a
# few nouns): the engine cannot tell them from nouns by their letters.
_NE_KEEP_A = {"अब", "तिर", "किन", "जब", "तब", "सुख", "दुख", "दुःख",
              "सँग", "संग", "बाट", "भर"}
# Postpositions and the plural that follow a noun: the noun's own final
# schwa is dropped before them as it is at the end of a word (घरमा gharmā,
# नेपालमा nepālmā, घरहरू gharharū), which the letters do not show.
_NE_SUFFIXES = ("मा", "को", "का", "की", "ले", "लाई", "बाट", "देखि", "सम्म",
                "हरू", "सँग", "संग")
_NE_TOKEN = re.compile(
    "[ऀ-ॣ॰-ॿ‌‍]+|[।॥]|"
    "[०-९]+|\\s+|.", re.S)
_NE_TILDE = {"a": "ã", "e": "ẽ", "i": "ĩ", "o": "õ", "u": "ũ"}


@dataclass
class _NeSeg:
    kind: str                 # C consonant, V independent vowel, N mark
    iso: str = ""
    ipa: str = ""
    letter: str = ""          # a consonant's plain ISO letter
    vowel: str | None = None  # a consonant's vowel: a (inherent) ... or None
    inherent: bool = False
    cluster: bool = False     # member of a conjunct after the first
    mark: str = ""            # N: can, anu or vis
    gem: bool = False         # a visarga before: said doubled


def _ne_parse(word: str) -> list[_NeSeg]:
    segs: list[_NeSeg] = []
    chars = [c for c in word if c not in ZW]
    i, n = 0, len(chars)
    after_virama = False
    while i < n:
        c = chars[i]
        o = ord(c) - 0x900
        if o in _NE_C or o in _NE_PRECOMPOSED:
            if o in _NE_PRECOMPOSED:
                iso, ipa = _NE_NUKTA[_NE_PRECOMPOSED[o]]
                o = _NE_PRECOMPOSED[o]
            else:
                iso, ipa = _NE_C[o]
            i += 1
            if i < n and ord(chars[i]) - 0x900 == NUKTA_SIGN:
                if o not in _NE_NUKTA:
                    raise CannotRead(f"{word}: no Nepali letter {c}+nukta")
                iso, ipa = _NE_NUKTA[o]
                i += 1
            seg = _NeSeg("C", iso, ipa, iso, cluster=after_virama)
            if i < n and ord(chars[i]) - 0x900 == VIRAMA:
                i += 1
                seg.vowel = None
                after_virama = True
            else:
                after_virama = False
                if i < n and (ord(chars[i]) - 0x900) in _NE_SIGN:
                    seg.vowel = _NE_SIGN[ord(chars[i]) - 0x900]
                    i += 1
                else:
                    seg.vowel, seg.inherent = "a", True
            segs.append(seg)
            continue
        after_virama = False
        if o in _NE_INDEP:
            segs.append(_NeSeg("V", vowel=_NE_INDEP[o]))
        elif o == ANUSVARA:
            segs.append(_NeSeg("N", mark="anu"))
        elif o == CANDRABINDU:
            segs.append(_NeSeg("N", mark="can"))
        elif o == VISARGA:
            segs.append(_NeSeg("N", mark="vis"))
        else:
            raise CannotRead(f"{word}: {c!r} is not read in Nepali")
        i += 1
    # ज्ञ and क्ष are said as one sound.
    out: list[_NeSeg] = []
    for s in segs:
        p = out[-1] if out else None
        if s.kind == "C" and p and p.kind == "C" and p.vowel is None \
                and ((p.letter, s.letter) in (("j", "ñ"), ("k", "ṣ"))):
            p.iso, p.letter = ("gy", "gy") if p.letter == "j" else \
                ("kṣ", "kṣ")
            p.ipa = "ɡj" if p.letter == "gy" else "t͡sʰ"
            p.vowel, p.inherent = s.vowel, s.inherent
            continue
        out.append(s)
    return out


def _ne_keeps_final(segs: list[_NeSeg], word: str, hint: str | None) -> bool:
    """Whether the word's final inherent vowel is said (see the section
    header). [hint] is the typed word, if any."""
    if hint is not None:
        return hint.endswith("a")
    last = segs[-1]
    prev = segs[-2] if len(segs) > 1 else None
    if word in _NE_KEEP_A or len(segs) == 1:   # म, र: one syllable
        return True
    if last.cluster or last.letter in ("gy", "kṣ"):
        # a conjunct: kept, but not ञ्च ञ्ज (मञ्च mañc)
        return not (prev is not None and prev.letter == "ñ"
                    and last.letter in ("c", "j"))
    if last.letter == "ch":
        return True
    if last.letter == "n" and prev is not None:
        if prev.kind == "V" and prev.vowel in ("i", "e", "ai"):
            return True
        if prev.kind == "C" and prev.vowel in ("e", "ai"):
            return True
    return False


def _ne_nasalise(iso: list[str], ipa: list[str], iso_at: int, ipa_at: int,
                 plain: str | None) -> None:
    """A chandrabindu or an anusvara said on the vowel written at iso[iso_at]
    and ipa[ipa_at]."""
    s = ipa[ipa_at]
    ipa[ipa_at] = s[:-1] + "̃ː" if s.endswith("ː") else s + "̃"
    if plain in _NE_TILDE:
        iso[iso_at] = unicodedata.normalize("NFC", iso[iso_at] + "̃")
    else:
        iso[iso_at] += "m̐"


def _ne_word(word: str, hint: str | None) -> tuple[str, str]:
    segs = _ne_parse(word)
    if not segs:
        return "", ""
    last = segs[-1]
    if last.kind == "C" and last.inherent and \
            not _ne_keeps_final(segs, word, hint):
        last.vowel, last.inherent = None, False
    else:
        for sfx in _NE_SUFFIXES:
            if not word.endswith(sfx) or len(word) == len(sfx):
                continue
            stem = segs[:len(segs) - len(_ne_parse(sfx))]
            if len(stem) < 2 or stem[-1].kind != "C" or \
                    not stem[-1].inherent or stem[-1].letter == "h":
                continue
            keep = _ne_keeps_final(stem, word[:-len(sfx)], None)
            if hint is not None:
                # The typed word keeps the schwa if it has a between the
                # stem's last consonant and the suffix's first.
                f = _ne_fold(hint)
                nxt_iso = _ne_fold(_ne_parse(sfx)[0].iso)
                keep = (_ne_fold(stem[-1].iso) + "a" + nxt_iso) in f
            if not keep:
                stem[-1].vowel, stem[-1].inherent = None, False
            break
    # Medial deletion, Hindi-style, right to left: an inherent vowel between
    # two syllables is dropped (सरकार sarkār). Not in a conjunct, not after
    # a ह, not before a nasal mark, and not where the next consonant is r l
    # y v (कसरी kasarī, Wiktionary kʌsʌɾi: the cluster would not be said);
    # a hint that types the vowel keeps it.
    for k in range(len(segs) - 2, 0, -1):
        s, p, n = segs[k], segs[k - 1], segs[k + 1]
        if s.kind != "C" or not s.inherent or s.cluster or s.letter == "h":
            continue
        if not (p.kind == "V" or (p.kind == "C" and p.vowel is not None)):
            continue
        if n.kind != "C" or n.vowel is None or \
                n.letter in ("r", "l", "y", "v"):
            continue
        if hint is not None and (_ne_fold(s.iso) + "a" + _ne_fold(n.iso)
                                 in _ne_fold(hint)):
            continue
        s.vowel, s.inherent = None, False
    iso: list[str] = []
    ipa: list[str] = []
    vow: tuple[int, int, str | None] | None = None   # the last vowel said
    for k, s in enumerate(segs):
        nxt = segs[k + 1] if k + 1 < len(segs) else None
        if s.kind == "C":
            i_iso, i_ipa = s.iso, s.ipa
            if s.letter == "v" and s.vowel in ("i", "ii", "e", "ai", "o"):
                i_ipa = "b"
            # A doubled consonant is said doubled; its first half is not
            # aspirated (ठ्ठ ṭṭh).
            if nxt is not None and nxt.kind == "C" and s.vowel is None \
                    and nxt.letter == s.letter:
                i_iso = i_iso.rstrip("h") if len(i_iso) > 1 and \
                    i_iso.endswith("h") else i_iso
                i_ipa = i_ipa.rstrip("ʰʱ")
            if s.gem:
                iso.append("")
                ipa.append(i_ipa.rstrip("ʰʱ"))
            iso.append(i_iso)
            ipa.append(i_ipa)
            vow = None
            if s.vowel is not None:
                v_iso, v_ipa = _NE_V[s.vowel]
                iso.append(v_iso)
                ipa.append(v_ipa)
                vow = (len(iso) - 1, len(ipa) - 1,
                       None if s.inherent else v_iso)
        elif s.kind == "V":
            v_iso, v_ipa = _NE_V[s.vowel]
            iso.append(v_iso)
            ipa.append(v_ipa)
            vow = (len(iso) - 1, len(ipa) - 1, v_iso)
        else:
            if s.mark == "vis":
                iso.append("ḥ")
                if nxt is None:
                    ipa.append("ɦ")
                elif nxt.kind == "C":
                    nxt.gem = True
                continue
            # After a long vowel an anusvara only nasalises it (तपाईंको
            # tapāīṁko); after a short one it is the next stop's nasal.
            long_before = vow is not None and vow[2] in (
                "ā", "ī", "ū", "e", "ai", "o", "au")
            before_stop = nxt is not None and nxt.kind == "C" and \
                nxt.letter in _NE_NASAL_OF and not long_before
            if s.mark == "anu" and before_stop:
                nas = _NE_NASAL_OF[nxt.letter]
                iso.append(nas)
                ipa.append(_NE_NASAL_IPA[nas])
            elif vow is None:
                iso.append("ṁ" if s.mark == "anu" else "m̐")
            elif s.mark == "anu":
                s0 = ipa[vow[1]]
                ipa[vow[1]] = s0[:-1] + "\u0303ː" if s0.endswith("ː") \
                    else s0 + "\u0303"
                iso.append("ṁ")
            else:
                _ne_nasalise(iso, ipa, vow[0], vow[1], vow[2])
    return "".join(iso), "".join(ipa)


def _ne_fold(text: str) -> str:
    """Lower-case Latin letters without diacritics."""
    d = unicodedata.normalize("NFD", text.lower())
    return "".join(c for c in d if not unicodedata.category(c).startswith("M"))


def _ne_hint_words(text_words: list[str], hint: str | None) -> list[str]:
    if not hint:
        return []
    folded = unicodedata.normalize("NFD", hint.lower())
    folded = "".join(c for c in folded
                     if not unicodedata.category(c).startswith("M") or c in
                     "ँं")
    words = re.findall(r"[^\W\d_]+", folded)
    return words if len(words) == len(text_words) else []


def nepali(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Devanagari's letters and the rules
    in the section header. [hint] is the text typed in Latin letters, word
    for word; it decides only whether each word's final schwa is said.
    Raises CannotRead on a letter that is not Devanagari or that Nepali
    does not use."""
    text = unicodedata.normalize("NFC", text)
    tokens = _NE_TOKEN.findall(text)
    dev = [t for t in tokens if "ऀ" <= t[0] <= "ॿ"
           and t[0] not in "।॥" and not t[0].isdigit()]
    hints = _ne_hint_words(dev, hint)
    reading: list[str] = []
    ipa: list[str] = []
    k = 0
    for t in tokens:
        if t in ("।", "॥"):
            reading.append(".")
        elif t[0].isdigit():
            reading.append("".join(str(int(d)) for d in t))
        elif t[0].isspace():
            reading.append(" ")
            ipa.append(" ")
        elif t[0].isalpha() or "ऀ" <= t[0] <= "ॿ":
            if not (t[0].isalpha() and "ऀ" <= t[0] <= "ॿ") and \
                    not unicodedata.category(t[0]).startswith("M"):
                raise CannotRead(f"{t!r} is not Nepali Devanagari")
            r, i = _ne_word(t, hints[k] if hints else None)
            k += 1
            reading.append(r)
            ipa.append(i)
        else:
            reading.append(QUOTES.get(t, DANDA.get(t, t)))
    # The validator requires NFC: ã ĩ ũ compose, the tie bar and the dental
    # sign (t͡s, t̪) stay as they are.
    return Transcription(
        unicodedata.normalize("NFC", "".join(reading).strip()),
        unicodedata.normalize("NFC", re.sub(" +", " ", "".join(ipa)).strip()),
        not hint or bool(hints))

# --- Maithili ----------------------------------------------------------------

# Maithili (mai) in Devanagari: the reading in ISO 15919's letters as the decks
# write it, and broad IPA. Sources (all CC BY-SA, read 2026-12-04):
# en.wikipedia.org "Maithili language" (Phonology, Orthography and the notes
# on the vowel table) and en.wiktionary.org Module:mai-IPA and
# Module:mai-translit (the code behind {{mai-IPA}} on Maithili entries).
#
#   Vowels: the inherent अ is ə (Wikipedia ə~ɐ, Wiktionary ə; ɔ is the
#     separate short back vowel that the sources write with the Devanagari
#     Extended sign, and Wikipedia adds that it is ə in northern dialects
#     and o in the southernmost: the course's cards use ə, so does the
#     engine, and _MAI_A is the one place to change it); इ ɪ and उ ʊ are
#     short and ई iː ऊ uː long (so the IPA keeps the length that the Nepali
#     engine drops); ए eː ओ oː (the short ॆ ॊ are e o); आ aː; ऐ əɪ̯ and
#     औ əʊ̯ (Wikipedia's diphthongs; it adds that they and eː oː often
#     swap, which the engine does not model); ऋ rɪ (Wiktionary); ऑ ɔ, ऍ æ.
#     An independent vowel after a vowel is a glide: आइ aːi̯, आउ aːu̯,
#     आए aːe̯, आओ aːo̯, as the diphthong list in Wikipedia has them.
#     A chandrabindu, or an anusvara not before a stop, nasalises the vowel
#     (ãː ĩː ə̃); Wikipedia's further rule that every vowel next to a nasal
#     consonant is nasal is not modelled.
#   Consonants: च छ ज झ are the alveolo-palatal affricates t͡ɕ t͡ɕʰ d͡ʑ d͡ʑʱ
#     (both sources); श and ष are s, because Wikipedia says ɕ ʂ occur only
#     marginally in tatsama words and "are typically pronounced as /s/",
#     except ɕ before च छ and ʂ before ट ठ, which the engine writes; ष्प is
#     ɸp and ह्य is ɦʑ (Wikipedia); क्ष is t͡ɕʰ, after a vowel t̚t͡ɕʰ
#     (Wiktionary); ज्ञ is d͡ʑɲ (Wiktionary's letter by letter value; no
#     source gives a special one); त थ द ध are dental, ट ठ ड ढ retroflex;
#     ण ɳ and ञ ɲ as Wikipedia's table; र is ɾ; व ʋ everywhere (the
#     sources also give b word-initially and w in clusters: not modelled);
#     ह ɦ; the murmured stops are ɡʱ bʱ d̪ʱ and so on; ड़ ɽ and ढ़ ɽʱ; the
#     Perso-Arabic letters q x ɣ z f as the other Devanagari engines here.
#     Wikipedia's "ɖ and ɖʱ become ɽ ɽʱ after a vowel" is not modelled
#     (it belongs in a deck's phonetic rules, as Nepali's does).
#   Schwa: a final inherent vowel is not said (Wikipedia: "Final schwa is
#     deleted in Maithili, though written": घर ɡʱər, हम ɦəm), except in a
#     word of one consonant letter and after a conjunct ending in r l y v,
#     where a weak ᵊ stays. A medial inherent vowel between two syllables,
#     where Hindi would drop it (right to left, not in a conjunct), is
#     weakened and not dropped, because Wikipedia says "Maithili weakens the
#     non-final schwa, instead of deleting it" and Wiktionary writes
#     हमरा ɦəmᵊraː; so सरकार is sərᵊkaːr. The reading keeps its a.
#     _MAI_WEAK_MEDIAL = False drops the medial vowel instead. A hint (the
#     word typed in Latin letters) that ends in a keeps the final one, and a
#     hint that types the medial a keeps it whole (ə).
#   Not marked: stress, and the "backward transposition" of a final i or u
#     (अछि as əit͡ɕʰ), which Wikipedia calls a recent colloquial change.
#   The reading: च c, छ ch, श ś, ष ṣ, ण ṇ, व v, ऋ ri, ए ओ e o (their long
#     value is in the IPA), ऐ औ ai au; a nasal vowel has a tilde (hã, ahā̃);
#     an anusvara is ṁ at the end of a word or before y r l v s h, and the
#     nasal of the next stop's class before a stop.

_MAI_A = "ə"
_MAI_WEAK_MEDIAL = True
_MAI_C = {
    0x15: ("k", "k"), 0x16: ("kh", "kʰ"), 0x17: ("g", "ɡ"),
    0x18: ("gh", "ɡʱ"), 0x19: ("ṅ", "ŋ"),
    0x1A: ("c", "t͡ɕ"), 0x1B: ("ch", "t͡ɕʰ"), 0x1C: ("j", "d͡ʑ"),
    0x1D: ("jh", "d͡ʑʱ"), 0x1E: ("ñ", "ɲ"),
    0x1F: ("ṭ", "ʈ"), 0x20: ("ṭh", "ʈʰ"), 0x21: ("ḍ", "ɖ"),
    0x22: ("ḍh", "ɖʱ"), 0x23: ("ṇ", "ɳ"),
    0x24: ("t", "t̪"), 0x25: ("th", "t̪ʰ"), 0x26: ("d", "d̪"),
    0x27: ("dh", "d̪ʱ"), 0x28: ("n", "n"),
    0x2A: ("p", "p"), 0x2B: ("ph", "pʰ"), 0x2C: ("b", "b"),
    0x2D: ("bh", "bʱ"), 0x2E: ("m", "m"),
    0x2F: ("y", "j"), 0x30: ("r", "ɾ"), 0x32: ("l", "l"), 0x35: ("v", "ʋ"),
    0x36: ("ś", "s"), 0x37: ("ṣ", "s"), 0x38: ("s", "s"), 0x39: ("h", "ɦ"),
}
_MAI_NUKTA = {0x15: ("q", "q"), 0x16: ("k͟h", "x"), 0x17: ("ġ", "ɣ"),
              0x1C: ("z", "z"), 0x21: ("ṛ", "ɽ"), 0x22: ("ṛh", "ɽʱ"),
              0x2B: ("f", "f"), 0x2F: ("ẏ", "j")}
# ऋ is ri, ipa rɪ: Wiktionary's Module:mai-IPA maps r̥ to rɪ.
_MAI_V = {"a": ("a", _MAI_A), "aa": ("ā", "aː"), "i": ("i", "ɪ"),
          "ii": ("ī", "iː"), "u": ("u", "ʊ"), "uu": ("ū", "uː"),
          "r": ("ri", "rɪ"), "e": ("e", "eː"), "se": ("e", "e"),
          "ai": ("ai", "əɪ̯"), "o": ("o", "oː"), "so": ("o", "o"),
          "au": ("au", "əʊ̯"), "ae": ("ê", "æ"), "ao": ("ô", "ɔ")}
# After a vowel an independent vowel is a glide (आइ aːi̯).
_MAI_GLIDE = {"i": "i̯", "ii": "i̯", "u": "u̯", "uu": "u̯", "e": "e̯",
              "se": "e̯", "o": "o̯", "so": "o̯"}
_MAI_INDEP = {0x05: "a", 0x06: "aa", 0x07: "i", 0x08: "ii", 0x09: "u",
              0x0A: "uu", 0x0B: "r", 0x0F: "e", 0x0E: "se", 0x10: "ai",
              0x13: "o", 0x12: "so", 0x14: "au", 0x0D: "ae", 0x11: "ao"}
_MAI_SIGN = {0x3E: "aa", 0x3F: "i", 0x40: "ii", 0x41: "u", 0x42: "uu",
             0x43: "r", 0x47: "e", 0x46: "se", 0x48: "ai", 0x4B: "o",
             0x4A: "so", 0x4C: "au", 0x45: "ae", 0x49: "ao"}
_MAI_NASAL_OF = _NE_NASAL_OF
_MAI_NASAL_IPA = {"ṅ": "ŋ", "ñ": "ɲ", "ṇ": "ɳ", "n": "n", "m": "m"}
_MAI_TOKEN = _NE_TOKEN
_MAI_TILDE = {"a": "ã", "e": "ẽ", "i": "ĩ", "o": "õ", "u": "ũ"}
_MAI_SONORANT = ("r", "l", "y", "v")


@dataclass
class _MaiSeg:
    kind: str                 # C consonant, V independent vowel, N mark
    iso: str = ""
    ipa: str = ""
    letter: str = ""          # a consonant's plain ISO letter
    vowel: str | None = None  # a consonant's vowel: a (inherent) ... or None
    inherent: bool = False
    weak: bool = False        # the inherent vowel is said weak (ᵊ)
    cluster: bool = False     # member of a conjunct after the first
    mark: str = ""            # N: can, anu or vis
    ks: bool = False          # क्ष said as one sound


def _mai_parse(word: str) -> list[_MaiSeg]:
    segs: list[_MaiSeg] = []
    chars = [c for c in word if c not in ZW]
    i, n = 0, len(chars)
    after_virama = False
    while i < n:
        c = chars[i]
        o = ord(c) - 0x900
        if o in _MAI_C or o in _NE_PRECOMPOSED:
            if o in _NE_PRECOMPOSED:
                o = _NE_PRECOMPOSED[o]
                iso, ipa = _MAI_NUKTA[o]
            else:
                iso, ipa = _MAI_C[o]
            i += 1
            if i < n and ord(chars[i]) - 0x900 == NUKTA_SIGN:
                if o not in _MAI_NUKTA:
                    raise CannotRead(f"{word}: no Maithili letter {c}+nukta")
                iso, ipa = _MAI_NUKTA[o]
                i += 1
            seg = _MaiSeg("C", iso, ipa, iso, cluster=after_virama)
            if i < n and ord(chars[i]) - 0x900 == VIRAMA:
                i += 1
                seg.vowel = None
                after_virama = True
            else:
                after_virama = False
                if i < n and (ord(chars[i]) - 0x900) in _MAI_SIGN:
                    seg.vowel = _MAI_SIGN[ord(chars[i]) - 0x900]
                    i += 1
                else:
                    seg.vowel, seg.inherent = "a", True
            segs.append(seg)
            continue
        after_virama = False
        if o in _MAI_INDEP:
            segs.append(_MaiSeg("V", vowel=_MAI_INDEP[o]))
        elif o == ANUSVARA:
            segs.append(_MaiSeg("N", mark="anu"))
        elif o == CANDRABINDU:
            segs.append(_MaiSeg("N", mark="can"))
        elif o == VISARGA:
            segs.append(_MaiSeg("N", mark="vis"))
        else:
            raise CannotRead(f"{word}: {c!r} is not read in Maithili")
        i += 1
    # क्ष is said as one sound.
    out: list[_MaiSeg] = []
    for s in segs:
        p = out[-1] if out else None
        if s.kind == "C" and p and p.kind == "C" and p.vowel is None \
                and (p.letter, s.letter) == ("k", "ṣ"):
            p.iso = p.letter = "kṣ"
            p.ipa, p.ks = "t͡ɕʰ", True
            p.vowel, p.inherent = s.vowel, s.inherent
            continue
        out.append(s)
    return out


def _mai_keeps_final(segs: list[_MaiSeg], hint: str | None) -> str:
    """How the word's final inherent vowel is said: "" not at all, "w" weak,
    "a" whole."""
    if hint is not None:
        return "a" if hint.endswith("a") else ""
    last = segs[-1]
    if len(segs) == 1:
        return "a"                      # one consonant letter: कहि क
    if last.cluster and last.letter in _MAI_SONORANT:
        return "w"                      # मित्र: a cluster that needs a vowel
    return ""


def _mai_nasalise(iso: list[str], ipa: list[str], at_iso: int, at_ipa: int,
                  plain: str | None) -> None:
    """A chandrabindu or an anusvara said on the vowel written at iso[at_iso]
    and ipa[at_ipa]."""
    s = ipa[at_ipa]
    if s.endswith("̯") and len(s) == 2:   # a glide
        ipa[at_ipa] = s + "\u0303"
    elif s.endswith("̯"):             # a diphthong: both halves
        ipa[at_ipa] = s[0] + "̃" + s[1:] + "̃"
    elif s.endswith("ː"):
        ipa[at_ipa] = s[:-1] + "̃ː"
    else:
        ipa[at_ipa] = s + "̃"
    v = iso[at_iso]
    if v in ("ai", "au"):
        iso[at_iso] = v[0] + "̃" + v[1:]
    elif v == "ri":
        iso[at_iso] = v + "m̐"
    else:
        iso[at_iso] = v + "̃"
    iso[at_iso] = unicodedata.normalize("NFC", iso[at_iso])


def _mai_word(word: str, hint: str | None) -> tuple[str, str]:
    segs = _mai_parse(word)
    if not segs:
        return "", ""
    last = segs[-1]
    if last.kind == "C" and last.inherent:
        keep = _mai_keeps_final(segs, hint)
        if keep != "a":
            last.weak = keep == "w"
            if keep == "":
                last.vowel, last.inherent = None, False
    # Medial: where Hindi drops an inherent vowel (between two syllables,
    # right to left, not in a conjunct) it is said weak, or dropped when
    # _MAI_WEAK_MEDIAL is off; before r l y v it is always weak.
    for k in range(len(segs) - 2, 0, -1):
        s, p, n = segs[k], segs[k - 1], segs[k + 1]
        if s.kind != "C" or not s.inherent or s.cluster:
            continue
        if not (p.kind in ("V", "N") or (p.kind == "C" and p.vowel is not None)):
            continue
        # A weak vowel counts as dropped for the syllable before it, as in
        # Hindi's right-to-left rule (बुझलहुँ bʊd͡ʑʱəlᵊɦʊ̃).
        if n.kind != "C" or n.vowel is None or n.weak:
            continue
        if hint is not None and (_ne_fold(s.iso) + "a" + _ne_fold(n.iso)
                                 in _ne_fold(hint)):
            continue
        if n.letter in _MAI_SONORANT or _MAI_WEAK_MEDIAL:
            s.weak = True
        else:
            s.vowel, s.inherent = None, False
    iso: list[str] = []
    ipa: list[str] = []
    vow: tuple[int, int, str | None] | None = None   # the last vowel said
    for k, s in enumerate(segs):
        nxt = segs[k + 1] if k + 1 < len(segs) else None
        prv = segs[k - 1] if k else None
        if s.kind == "C":
            i_iso, i_ipa = s.iso, s.ipa
            if s.vowel is None and nxt is not None and nxt.kind == "C":
                if s.letter == "ś" and nxt.letter in ("c", "ch"):
                    i_ipa = "ɕ"
                elif s.letter == "ṣ" and nxt.letter in ("ṭ", "ṭh"):
                    i_ipa = "ʂ"
                elif s.letter == "ṣ" and nxt.letter == "p":
                    i_ipa = "ɸ"
            if s.letter == "y" and s.cluster and prv is not None and \
                    prv.letter == "h":
                i_ipa = "ʑ"
            if s.ks and vow is not None:
                i_ipa = "t̚" + i_ipa
            # A doubled consonant is said doubled; its first half is not
            # aspirated (ठ्ठ ṭṭh).
            if nxt is not None and nxt.kind == "C" and s.vowel is None \
                    and nxt.letter == s.letter:
                i_iso = i_iso.rstrip("h") if len(i_iso) > 1 and \
                    i_iso.endswith("h") else i_iso
                i_ipa = i_ipa.rstrip("ʰʱ")
            iso.append(i_iso)
            ipa.append(i_ipa)
            vow = None
            if s.vowel is not None:
                v_iso, v_ipa = _MAI_V[s.vowel]
                if s.weak and s.inherent:
                    v_ipa = "ᵊ"
                iso.append(v_iso)
                ipa.append(v_ipa)
                vow = (len(iso) - 1, len(ipa) - 1,
                       None if s.inherent else v_iso)
        elif s.kind == "V":
            v_iso, v_ipa = _MAI_V[s.vowel]
            after_vowel = prv is not None and (
                prv.kind == "V" or (prv.kind == "C" and prv.vowel is not None))
            if after_vowel and s.vowel in _MAI_GLIDE:
                v_ipa = _MAI_GLIDE[s.vowel]
            iso.append(v_iso)
            ipa.append(v_ipa)
            vow = (len(iso) - 1, len(ipa) - 1, v_iso)
        else:
            if s.mark == "vis":
                iso.append("ḥ")
                ipa.append("h")
                continue
            # After a long vowel an anusvara only nasalises it; after a
            # short one it is the next stop's nasal.
            long_before = vow is not None and vow[2] in (
                "ā", "ī", "ū", "e", "ai", "o", "au")
            before_stop = nxt is not None and nxt.kind == "C" and \
                nxt.letter in _MAI_NASAL_OF and not long_before
            if s.mark == "anu" and before_stop:
                nas = _MAI_NASAL_OF[nxt.letter]
                iso.append(nas)
                ipa.append(_MAI_NASAL_IPA[nas])
            elif vow is None:
                iso.append("ṁ" if s.mark == "anu" else "m̐")
            elif s.mark == "anu":
                # the IPA nasalises the vowel; the reading writes ṁ
                _mai_nasalise(["x"], ipa, 0, vow[1], vow[2])
                iso.append("ṁ")
            else:
                _mai_nasalise(iso, ipa, vow[0], vow[1], vow[2])
    return "".join(iso), "".join(ipa)


def maithili(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Devanagari's letters and the rules
    in the section header. [hint] is the text typed in Latin letters, word
    for word; it decides only whether each word's final schwa, and a medial
    one, is said whole. Raises CannotRead on a letter that is not Devanagari
    or that Maithili does not use."""
    text = unicodedata.normalize("NFC", text)
    tokens = _MAI_TOKEN.findall(text)
    dev = [t for t in tokens if "ऀ" <= t[0] <= "ॿ"
           and t[0] not in "।॥" and not t[0].isdigit()]
    hints = _ne_hint_words(dev, hint)
    reading: list[str] = []
    ipa: list[str] = []
    k = 0
    for t in tokens:
        if t in ("।", "॥"):
            reading.append(".")
        elif t[0].isdigit():
            reading.append("".join(str(int(d)) for d in t))
        elif t[0].isspace():
            reading.append(" ")
            ipa.append(" ")
        elif t[0].isalpha() or "ऀ" <= t[0] <= "ॿ":
            if not (t[0].isalpha() and "ऀ" <= t[0] <= "ॿ") and \
                    not unicodedata.category(t[0]).startswith("M"):
                raise CannotRead(f"{t!r} is not Maithili Devanagari")
            r, i = _mai_word(t, hints[k] if hints else None)
            k += 1
            reading.append(r)
            ipa.append(i)
        else:
            reading.append(QUOTES.get(t, DANDA.get(t, t)))
    return Transcription(
        unicodedata.normalize("NFC", "".join(reading).strip()),
        unicodedata.normalize("NFC", re.sub(" +", " ", "".join(ipa)).strip()),
        not hint or bool(hints))


# --- Konkani (kok) -----------------------------------------------------------

# Konkani (kok) in Devanagari, the deck script: the reading in ISO 15919's
# letters as the decks write it, and broad IPA. Kannada and Malayalam are
# secondary scripts of Konkani: there is no engine for them, a card carries
# the Kannada spelling of a word only as a sourced second spelling. Sources
# (CC BY-SA, read 2026-12-06): en.wikipedia.org "Konkani language"
# (Phonology: vowel and consonant tables, the notes on length, deletion and
# stress, and the Alphabet table) and en.wiktionary.org Konkani entries
# (pronunciations: केळें [kɛɭɛ̃], कुंकळी, आकाश, अक्खो). Wiktionary has no
# Module:kok-IPA (the page does not exist), and its entries are written by
# hand and differ from one another (ə or ɵ, ɑː or a), so the tables of
# Wikipedia decide and the entries are used only to check a value.
#
#   Vowels: nine oral vowels, each with a nasal partner (Wikipedia): i e ɛ
#     ɵ ʌ a ɔ o u (and æ in brackets). Vowel length is not phonemic
#     ("monosyllabic vowels long, others short"), so the IPA writes no
#     length mark and the reading keeps ISO's length (ā ī ū). The inherent
#     अ is ɵ, the close-mid central vowel that Wikipedia calls "one of the
#     most distinguishing features", used instead of the schwa of Hindustani
#     and Marathi (_KOK_A is the one place to change it). ए े is e and the
#     short sign ॆ (ऎ) is ɛ; ओ ो is o and the short sign ॊ (ऒ) is ɔ; ऑ ॉ is
#     ɔ; ऍ ॅ ॲ is æ; ऐ ai, औ au; ऋ ru. The reading keeps ISO's pairs: े ē ॆ e,
#     ो ō ॊ o, ॉ ô, ॅ ê. The alternation of open-mid and close-mid vowels
#     (Wikipedia: before a close or close-mid vowel, "opaque due to vowel
#     deletion") and ʌ as a phoneme apart from ɵ are not modelled: a word
#     is read from its letters, and the card's spelling must carry ॆ or ॊ
#     where a word is said open. A vowel after a vowel is a hiatus, with no
#     glide (Wikipedia gives none).
#   Nasalisation: a chandrabindu and an anusvara both nasalise the vowel
#     before them (कशें kaśēṁ, येतां yētāṁ), as Konkani writes a nasal vowel
#     with ं (Wikipedia: "different types of nasal vowels are a special
#     feature"). So, unlike Hindi or Maithili, an anusvara before a stop is
#     NOT turned into the stop's nasal consonant (कोंकणी kōṁkṇī, kõkɳi).
#     Wiktionary's कुंकळी has kuŋ.kə.ɭ̆iː, which does: the one entry that
#     disagrees, and a point for a native speaker. The reading writes ṁ for
#     ं and m̐ for ँ (ISO's letters; the validator takes no tilded letter in
#     a reading).
#   Consonants (Wikipedia's table, with its symbols): stops and affricates in
#     four series, plain and murmured (क ख ग घ, ट ठ ड ढ, त थ द ध dental
#     t̪ t̪ʰ d̪ d̪ʱ, प फ ब भ); ङ ŋ ञ ɲ ण ɳ न n म m; the table has TWO
#     affricate series, alveolar t͡s d͡z and (alveolo-)palatal t͡ɕ d͡ʑ, but says
#     nothing of which letter is which and Devanagari has only च छ ज झ.
#     CONVENTION: च छ ज झ are the palatal series t͡ɕ t͡ɕʰ d͡ʑ d͡ʑʱ (the series
#     the other eastern Indo-Aryan engines use), never t͡ʃ d͡ʒ and never t͡s
#     d͡z. The usual description, t͡s d͡z before a back vowel, is not in the
#     sources and is a point for a phonetician. श and ष are both ɕ (the
#     table has ɕ, and no ʂ), स is s (the table writes s̪); य j, र ɾ, ल l,
#     व ʋ, ह h. ळ is ɭ (Wiktionary's [kɛɭɛ̃]; Wikipedia's table has the
#     retroflex lateral flap 𝼈, a letter the validator does not take, and
#     Wiktionary's ɭ̆ for the same sound in कुंकळी): the reading is ḷ. ड़ ढ़
#     are ɽ ɽʱ; क़ ख़ ग़ ज़ फ़ are q x ɣ z f.
#     Murmured sonorants: म्ह न्ह ण्ह व्ह ल्ह र्ह (a sonorant, a halant and ह)
#     are said as one murmured sound, mʱ nʱ ɳʱ ʋʱ lʱ ɾʱ (all in Wikipedia's
#     table), read mh nh ṇh vh lh rh. Every other conjunct is its letters one
#     after the other (क्ष is k then ɕ, ज्ञ is d͡ʑ then ɲ), a doubled one
#     doubled, its first half unaspirated (अक्खो is ɵkkʰo). Wikipedia's
#     palatalisation of obstruents and the rarity of aspirates inside a word
#     are not modelled.
#   Schwa: "vowels are deleted in medial syllables between consonants that
#     are not in clusters" (Wikipedia), so a medial inherent vowel between
#     two syllables is dropped, right to left, never in a conjunct and never
#     from the first syllable (the Hindi rule). A word-final inherent vowel
#     is not said (नाव nāv), except in a word of one consonant letter and
#     after a conjunct (मित्र mit̪rɵ). Wikipedia does not say the final
#     one is dropped and Konkani words mostly end in a written vowel, so the
#     consonant-final words are few; a point for a native speaker. A hint
#     (the word typed in Latin letters) that ends in a keeps the final one,
#     and a hint that types a medial a keeps it. Not marked: stress
#     (Wikipedia: "predictable, non-phonemic"), and accent signs.
#   The reading: च c, छ ch, श ś, ष ṣ, ण ṇ, ळ ḷ, व v, ऋ ru; a vowel sign has
#     its ISO letter (see above); an anusvara is ṁ, a chandrabindu m̐, a
#     visarga ḥ; the avagraha ऽ is an apostrophe, silent in the IPA.

_KOK_A = "ɵ"
_KOK_C = {
    0x15: ("k", "k"), 0x16: ("kh", "kʰ"), 0x17: ("g", "ɡ"),
    0x18: ("gh", "ɡʱ"), 0x19: ("ṅ", "ŋ"),
    0x1A: ("c", "t͡ɕ"), 0x1B: ("ch", "t͡ɕʰ"), 0x1C: ("j", "d͡ʑ"),
    0x1D: ("jh", "d͡ʑʱ"), 0x1E: ("ñ", "ɲ"),
    0x1F: ("ṭ", "ʈ"), 0x20: ("ṭh", "ʈʰ"), 0x21: ("ḍ", "ɖ"),
    0x22: ("ḍh", "ɖʱ"), 0x23: ("ṇ", "ɳ"),
    0x24: ("t", "t̪"), 0x25: ("th", "t̪ʰ"), 0x26: ("d", "d̪"),
    0x27: ("dh", "d̪ʱ"), 0x28: ("n", "n"),
    0x2A: ("p", "p"), 0x2B: ("ph", "pʰ"), 0x2C: ("b", "b"),
    0x2D: ("bh", "bʱ"), 0x2E: ("m", "m"),
    0x2F: ("y", "j"), 0x30: ("r", "ɾ"), 0x32: ("l", "l"), 0x33: ("ḷ", "ɭ"),
    0x35: ("v", "ʋ"),
    0x36: ("ś", "ɕ"), 0x37: ("ṣ", "ɕ"), 0x38: ("s", "s"), 0x39: ("h", "h"),
}
_KOK_NUKTA = {0x15: ("q", "q"), 0x16: ("k͟h", "x"), 0x17: ("ġ", "ɣ"),
              0x1C: ("z", "z"), 0x21: ("ṛ", "ɽ"), 0x22: ("ṛh", "ɽʱ"),
              0x2B: ("f", "f"), 0x2F: ("ẏ", "j")}
# A sonorant before a halant and ह is one murmured sound.
_KOK_MURMURED = {"m": "mʱ", "n": "nʱ", "ṇ": "ɳʱ", "v": "ʋʱ", "l": "lʱ",
                 "r": "ɾʱ"}
# Vowel name to (reading, IPA).
_KOK_V = {"a": ("a", _KOK_A), "aa": ("ā", "a"), "i": ("i", "i"),
          "ii": ("ī", "i"), "u": ("u", "u"), "uu": ("ū", "u"),
          "r": ("ru", "ru"), "e": ("ē", "e"), "se": ("e", "ɛ"),
          "ai": ("ai", "ai"), "o": ("ō", "o"), "so": ("o", "ɔ"),
          "au": ("au", "au"), "ae": ("ê", "æ"), "ao": ("ô", "ɔ")}
_KOK_INDEP = {0x05: "a", 0x06: "aa", 0x07: "i", 0x08: "ii", 0x09: "u",
              0x0A: "uu", 0x0B: "r", 0x0F: "e", 0x0E: "se", 0x10: "ai",
              0x13: "o", 0x12: "so", 0x14: "au", 0x0D: "ae", 0x11: "ao",
              0x72: "ae"}
_KOK_SIGN = {0x3E: "aa", 0x3F: "i", 0x40: "ii", 0x41: "u", 0x42: "uu",
             0x43: "r", 0x47: "e", 0x46: "se", 0x48: "ai", 0x4B: "o",
             0x4A: "so", 0x4C: "au", 0x45: "ae", 0x49: "ao"}
_KOK_TOKEN = _NE_TOKEN


@dataclass
class _KokSeg:
    kind: str                 # C consonant, V independent vowel, N mark
    iso: str = ""
    ipa: str = ""
    letter: str = ""          # a consonant's plain ISO letter
    vowel: str | None = None  # a consonant's vowel: a (inherent) ... or None
    inherent: bool = False
    cluster: bool = False     # member of a conjunct after the first
    mark: str = ""            # N: can, anu, vis or avag


def _kok_parse(word: str) -> list[_KokSeg]:
    segs: list[_KokSeg] = []
    chars = [c for c in word if c not in ZW]
    i, n = 0, len(chars)
    after_virama = False
    while i < n:
        c = chars[i]
        o = ord(c) - 0x900
        if o in _KOK_C or o in _NE_PRECOMPOSED:
            if o in _NE_PRECOMPOSED:
                o = _NE_PRECOMPOSED[o]
                iso, ipa = _KOK_NUKTA[o]
            else:
                iso, ipa = _KOK_C[o]
            i += 1
            if i < n and ord(chars[i]) - 0x900 == NUKTA_SIGN:
                if o not in _KOK_NUKTA:
                    raise CannotRead(f"{word}: no Konkani letter {c}+nukta")
                iso, ipa = _KOK_NUKTA[o]
                i += 1
            seg = _KokSeg("C", iso, ipa, iso, cluster=after_virama)
            if i < n and ord(chars[i]) - 0x900 == VIRAMA:
                i += 1
                seg.vowel = None
                after_virama = True
            else:
                after_virama = False
                if i < n and (ord(chars[i]) - 0x900) in _KOK_SIGN:
                    seg.vowel = _KOK_SIGN[ord(chars[i]) - 0x900]
                    i += 1
                else:
                    seg.vowel, seg.inherent = "a", True
            segs.append(seg)
            continue
        after_virama = False
        if o in _KOK_INDEP:
            segs.append(_KokSeg("V", vowel=_KOK_INDEP[o]))
        elif o == ANUSVARA:
            segs.append(_KokSeg("N", mark="anu"))
        elif o == CANDRABINDU:
            segs.append(_KokSeg("N", mark="can"))
        elif o == VISARGA:
            segs.append(_KokSeg("N", mark="vis"))
        elif o == AVAGRAHA:
            segs.append(_KokSeg("N", mark="avag"))
        else:
            raise CannotRead(f"{word}: {c!r} is not read in Konkani")
        i += 1
    # A sonorant, a halant and ह: one murmured sound (म्ह, न्ह, ल्ह ...).
    out: list[_KokSeg] = []
    for s in segs:
        p = out[-1] if out else None
        if s.kind == "C" and s.letter == "h" and p and p.kind == "C" \
                and p.vowel is None and p.letter in _KOK_MURMURED:
            p.ipa = _KOK_MURMURED[p.letter]
            p.iso = p.letter = p.letter + "h"
            p.vowel, p.inherent = s.vowel, s.inherent
            continue
        out.append(s)
    return out


def _kok_word(word: str, hint: str | None) -> tuple[str, str]:
    segs = _kok_parse(word)
    if not segs:
        return "", ""
    last = segs[-1]
    if last.kind == "C" and last.inherent:
        if hint is not None:
            keep = hint.endswith("a")
        else:
            keep = sum(s.kind == "C" for s in segs) == 1 or last.cluster
        if not keep:
            last.vowel, last.inherent = None, False
    # Medial: between two syllables, right to left, not in a conjunct, and
    # not from the first syllable (the Hindi rule; see the section header).
    for k in range(len(segs) - 2, 0, -1):
        s, p, n = segs[k], segs[k - 1], segs[k + 1]
        if s.kind != "C" or not s.inherent or s.cluster:
            continue
        if not (p.kind in ("V", "N") or (p.kind == "C" and p.vowel is not None)):
            continue
        if n.kind != "C" or n.vowel is None:
            continue
        if hint is not None and (_ne_fold(s.iso) + "a" + _ne_fold(n.iso)
                                 in _ne_fold(hint)):
            continue
        s.vowel, s.inherent = None, False
    iso: list[str] = []
    ipa: list[str] = []
    vow: int | None = None                 # the last vowel said, in ipa
    for k, s in enumerate(segs):
        nxt = segs[k + 1] if k + 1 < len(segs) else None
        if s.kind == "C":
            i_iso, i_ipa = s.iso, s.ipa
            # A doubled consonant is said doubled; its first half is not
            # aspirated (ख्ख kkh).
            if nxt is not None and nxt.kind == "C" and s.vowel is None \
                    and nxt.letter == s.letter:
                if len(i_iso) > 1 and i_iso.endswith("h"):
                    i_iso = i_iso[:-1]
                i_ipa = i_ipa.rstrip("ʰʱ")
            iso.append(i_iso)
            ipa.append(i_ipa)
            vow = None
            if s.vowel is not None:
                v_iso, v_ipa = _KOK_V[s.vowel]
                iso.append(v_iso)
                ipa.append(v_ipa)
                vow = len(ipa) - 1
        elif s.kind == "V":
            v_iso, v_ipa = _KOK_V[s.vowel]
            iso.append(v_iso)
            ipa.append(v_ipa)
            vow = len(ipa) - 1
        elif s.mark == "vis":
            iso.append("ḥ")
            ipa.append("h")
            vow = None
        elif s.mark == "avag":
            iso.append("'")
        else:
            iso.append("ṁ" if s.mark == "anu" else "m̐")
            if vow is not None:
                v = ipa[vow]
                # a diphthong is nasal in both halves
                ipa[vow] = "".join(ch + "̃" for ch in v) \
                    if v in ("ai", "au") else v + "̃"
    return "".join(iso), "".join(ipa)


def konkani(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Devanagari's letters and the rules
    in the section header. [hint] is the text typed in Latin letters, word
    for word; it decides only whether each word's final inherent vowel, and
    a medial one, is said. Raises CannotRead on a letter that is not
    Devanagari or that Konkani does not use."""
    text = unicodedata.normalize("NFC", text)
    tokens = _KOK_TOKEN.findall(text)
    dev = [t for t in tokens if "ऀ" <= t[0] <= "ॿ"
           and t[0] not in "।॥" and not t[0].isdigit()]
    hints = _ne_hint_words(dev, hint)
    reading: list[str] = []
    ipa: list[str] = []
    k = 0
    for t in tokens:
        if t in ("।", "॥"):
            reading.append(".")
        elif t[0].isdigit():
            reading.append("".join(str(int(d)) for d in t))
        elif t[0].isspace():
            reading.append(" ")
            ipa.append(" ")
        elif t[0].isalpha() or "ऀ" <= t[0] <= "ॿ":
            if not (t[0].isalpha() and "ऀ" <= t[0] <= "ॿ") and \
                    not unicodedata.category(t[0]).startswith("M"):
                raise CannotRead(f"{t!r} is not Konkani Devanagari")
            r, i = _kok_word(t, hints[k] if hints else None)
            k += 1
            reading.append(r)
            ipa.append(i)
        else:
            reading.append(QUOTES.get(t, DANDA.get(t, t)))
    return Transcription(
        unicodedata.normalize("NFC", "".join(reading).strip()),
        unicodedata.normalize("NFC", re.sub(" +", " ", "".join(ipa)).strip()),
        not hint or bool(hints))


# --- Odia --------------------------------------------------------------------

# Odia (or) in the Odia script (U+0B00, the ISCII layout): the reading in
# letters based on ISO 15919 (not strictly it), and broad IPA. The engine's
# conventions stand (ଯ is j, ଁ nasalises the vowel); the 30 phrasebook and
# first-words cards that predate the engine are regenerated from it.
# Sources (all
# CC BY-SA, read 2026-12-04): en.wikipedia.org "Odia language" (Phonology;
# "Odia phonology" redirects there) and en.wiktionary.org Odia entries
# (pronunciations, read through kaikki.org: about 2,000 words with an IPA).
#
#   Vowels: six in speech, ɔ a i u e o; length is not contrastive, so ି ୀ
#     and ୁ ୂ are one quality each in the IPA while the reading keeps ISO's
#     length (i ī u ū). ଅ is ɔ (written a), ଆ a (ā), ଐ ɔi (ai), ଔ ɔu (au),
#     ଋ ୃ ru (Wiktionary: କୃଷ୍ଣ kɾusɳɔ), ୠ the same. A vowel after a vowel
#     is its own syllable with no glide (ପୁଅ puɔ, ଓଡ଼ିଆ oɽia).
#   The inherent vowel ɔ is KEPT, medially and at the end of a word:
#     Wikipedia says final vowels are pronounced in standard Odia (ଫୁଲ pʰulɔ,
#     where Bengali has pʰul) and every Wiktionary entry keeps the medial
#     ones too (ନମସ୍କାର n̪ɔmɔskaɾɔ, ଘର ɡʱɔɾɔ, ହାତ hat̪ɔ), also after a
#     conjunct (ଲକ୍ଷ lɔksɔ). So there is no schwa-deletion rule here, unlike
#     Hindi or Nepali. Fast speech does drop some (a heuristic that would
#     need a native speaker); a hint that types the word without an a
#     (`ghar`) drops it, and the hint is how a card records such a word.
#   Consonants (Wikipedia's table, Wiktionary's symbols): stops and affricates
#     in five series with breathy ɡʱ d͡ʒʱ ɖʱ d̪ʱ bʱ; ଚ t͡ʃ, ଛ t͡ʃʰ, ଜ and ଯ d͡ʒ
#     (ଯ is not a glide in Odia: ଯୁଗ d͡ʒuɡɔ; the glide is ୟ j); ତ ଥ ଦ ଧ ନ
#     are dental (t̪ t̪ʰ d̪ d̪ʱ n̪, the dental sign as Wiktionary writes it);
#     ଣ is ɳ (a phoneme in Wikipedia's table); ଞ is written n̪ in every
#     Wiktionary entry (ପାଞ୍ଚ pan̪t͡ʃɔ): Odia has no palatal nasal phoneme
#     there, and a native speaker should confirm; ଙ ŋ; ଲ l and ଳ ɭ are
#     distinct; ର ɾ (Wikipedia: r~ɾ); ଶ ଷ ସ are all s, as in every Wiktionary
#     entry (Wikipedia lists ʃ~ɕ and ʂ in brackets, kept in some clusters,
#     which the engine does not model); ହ is ɦ (Wikipedia; Wiktionary writes
#     h for the same entries) and the visarga ଃ is h (ଦୁଃଖ d̪uhkʰɔ); ବ b and
#     ୱ ଵ w (ଦ୍ୱୀପ d̪wipɔ, ସ୍ୱର swɔɾɔ); ଡ଼ ɽ and ଢ଼ ɽʱ (ଓଡ଼ିଆ, ପଢ଼ିବା), written
#     with the nukta after ଡ ଢ or as the precomposed letters; ୟ j.
#   Conjuncts are said as their letters one after the other, a doubled one
#     doubled (ତ୍ତ t̪t̪, ଣ୍ଣ ɳɳ): ୍ୟ is j (ସଂଖ୍ୟା sɔ̃kʰja, ଧନ୍ୟ d̪ʱɔn̪jɔ), ୍ବ b,
#     ୍ୱ w, ୍ର ɾ, ଜ୍ଞ d͡ʒn̪ (ଜ୍ଞାନ d͡ʒn̪an̪ɔ), କ୍ଷ ks (ଶିକ୍ଷା siksa). A word
#     that STARTS with କ୍ଷ is kʰj (କ୍ଷମା kʰjɔma): Wiktionary has that one
#     word only, so it is a guess for the rest. A final hasanta leaves a
#     bare consonant (ଭୁଲ୍ bʱul).
#   Nasal marks: a chandrabindu ଁ and an anusvara ଂ both nasalise the vowel
#     before them (ମୁଁ mũ, ହଁ hɔ̃, ସଂସ୍କୃତ sɔ̃skɾut̪ɔ, ସ୍ୱୟଂ swɔjɔ̃), as every
#     Wiktionary entry has it. Wikipedia also says nasals assimilate in
#     place before a stop and gives ଏବଂ as ebɔŋ; Wiktionary has ebɔ̃. The
#     engine follows Wiktionary's entries: a point for a native speaker.
#   Not modelled: stress, the variants of ଶ ଷ, h-deletion, and the vowel
#     ɛ that Wikipedia hears for e or for ya.
#   The reading: ଅ a, ଆ ā, ଇ i, ଈ ī, ଉ u, ଊ ū, ଋ ୃ ru, ଏ ୍ େ e, ଐ ai, ଓ o,
#     ଔ au; ଖ kh ଘ gh ଙ ṅ ଚ c ଛ ch ଝ jh ଞ ñ ଟ ṭ ଠ ṭh ଡ ḍ ଢ ḍh ଣ ṇ ଥ th ଧ dh
#     ଫ ph ଭ bh ଶ ś ଷ ṣ ଳ ḷ ଡ଼ ṛ ଢ଼ ṛh; ଯ j, ୟ y, ବ b, ୱ w, ଵ v (not
#     ISO's own for ଯ); ଁ is ĩ ũ and so on where the vowel has a tilde and
#     m̐ otherwise; ଂ is ṁ; ଃ is ḥ.

_OR_C = {
    0x15: ("k", "k"), 0x16: ("kh", "kʰ"), 0x17: ("g", "ɡ"),
    0x18: ("gh", "ɡʱ"), 0x19: ("ṅ", "ŋ"),
    0x1A: ("c", "t͡ʃ"), 0x1B: ("ch", "t͡ʃʰ"), 0x1C: ("j", "d͡ʒ"),
    0x1D: ("jh", "d͡ʒʱ"), 0x1E: ("ñ", "n̪"),
    0x1F: ("ṭ", "ʈ"), 0x20: ("ṭh", "ʈʰ"), 0x21: ("ḍ", "ɖ"),
    0x22: ("ḍh", "ɖʱ"), 0x23: ("ṇ", "ɳ"),
    0x24: ("t", "t̪"), 0x25: ("th", "t̪ʰ"), 0x26: ("d", "d̪"),
    0x27: ("dh", "d̪ʱ"), 0x28: ("n", "n̪"),
    0x2A: ("p", "p"), 0x2B: ("ph", "pʰ"), 0x2C: ("b", "b"),
    0x2D: ("bh", "bʱ"), 0x2E: ("m", "m"),
    0x2F: ("j", "d͡ʒ"), 0x30: ("r", "ɾ"), 0x32: ("l", "l"),
    0x33: ("ḷ", "ɭ"), 0x35: ("v", "w"),
    0x36: ("ś", "s"), 0x37: ("ṣ", "s"), 0x38: ("s", "s"), 0x39: ("h", "ɦ"),
    0x5F: ("y", "j"), 0x71: ("w", "w"),
}
# The nukta forms: ଡ଼ ଢ଼ ଯ଼ (= ୟ). NFC splits the precomposed ଡ଼ ଢ଼ into the
# letter and a nukta, so only the nukta is handled.
_OR_NUKTA = {0x21: ("ṛ", "ɽ"), 0x22: ("ṛh", "ɽʱ"), 0x2F: ("y", "j")}
# Vowel name to (reading, IPA).
_OR_V = {"a": ("a", "ɔ"), "aa": ("ā", "a"), "i": ("i", "i"),
         "ii": ("ī", "i"), "u": ("u", "u"), "uu": ("ū", "u"),
         "r": ("ru", "ɾu"), "e": ("e", "e"), "ai": ("ai", "ɔi"),
         "o": ("o", "o"), "au": ("au", "ɔu")}
_OR_INDEP = {0x05: "a", 0x06: "aa", 0x07: "i", 0x08: "ii", 0x09: "u",
             0x0A: "uu", 0x0B: "r", 0x60: "r", 0x0F: "e", 0x10: "ai",
             0x13: "o", 0x14: "au"}
_OR_SIGN = {0x3E: "aa", 0x3F: "i", 0x40: "ii", 0x41: "u", 0x42: "uu",
            0x43: "r", 0x44: "r", 0x47: "e", 0x48: "ai", 0x4B: "o",
            0x4C: "au"}
_OR_TILDE = {"a": "ã", "e": "ẽ", "i": "ĩ", "o": "õ", "u": "ũ"}
_OR_TOKEN = re.compile(
    "[୦-୯]+|[଀-୥୰ୱ‌‍]+|[।॥]|\\s+|.", re.S)


@dataclass
class _OrSeg:
    kind: str                 # C consonant, V independent vowel
    iso: str = ""             # a consonant's reading letters
    ipa: str = ""
    letter: str = ""
    vowel: str | None = None  # a consonant's vowel name, or None
    inherent: bool = False
    marks: list[str] = field(default_factory=list)   # can, anu, vis after it


def _or_parse(word: str) -> list[_OrSeg]:
    segs: list[_OrSeg] = []
    chars = [c for c in word if c not in ZW]
    i, n = 0, len(chars)
    while i < n:
        o = ord(chars[i]) - 0xB00
        if o in _OR_C:
            if o == 0x2F and i > 0 and \
                    ord(chars[i - 1]) - 0xB00 == VIRAMA:
                o = 0x5F   # ya-phala: ଯ after a virama reads like ୟ
            iso, ipa = _OR_C[o]
            c = chars[i]
            i += 1
            if i < n and ord(chars[i]) - 0xB00 == NUKTA_SIGN:
                if o not in _OR_NUKTA:
                    raise CannotRead(f"{word}: no Odia letter {c}+nukta")
                iso, ipa = _OR_NUKTA[o]
                i += 1
            seg = _OrSeg("C", iso, ipa, iso)
            if i < n and ord(chars[i]) - 0xB00 == VIRAMA:
                i += 1
            elif i < n and (ord(chars[i]) - 0xB00) in _OR_SIGN:
                seg.vowel = _OR_SIGN[ord(chars[i]) - 0xB00]
                i += 1
            else:
                seg.vowel, seg.inherent = "a", True
            segs.append(seg)
            continue
        if o in _OR_INDEP:
            segs.append(_OrSeg("V", vowel=_OR_INDEP[o]))
        elif o in (0x01, 0x02, 0x03):
            if not segs:
                raise CannotRead(f"{word}: a nasal mark with no letter")
            segs[-1].marks.append({1: "can", 2: "anu", 3: "vis"}[o])
        else:
            raise CannotRead(f"{word}: {chars[i]!r} is not read in Odia")
        i += 1
    # କ୍ଷ at the start of a word is kʰj (see the section header).
    if len(segs) > 1 and segs[0].kind == "C" and segs[0].vowel is None and \
            segs[0].letter == "k" and segs[1].kind == "C" and \
            segs[1].letter == "ṣ":
        segs[0].iso, segs[0].letter, segs[0].ipa = "kṣ", "kṣ", "kʰj"
        segs[0].vowel, segs[0].inherent = segs[1].vowel, segs[1].inherent
        segs[0].marks = segs[1].marks
        del segs[1]
    return segs


def _or_render(segs: list[_OrSeg], dropped: set[int]) -> tuple[str, str]:
    """The reading and IPA of [segs]; the inherent vowels at the indexes in
    [dropped] are not said."""
    iso: list[str] = []
    ipa: list[str] = []
    for k, s in enumerate(segs):
        vow: tuple[str, str] | None = None
        if s.kind == "C":
            iso.append(s.iso)
            ipa.append(s.ipa)
            if s.vowel is not None and k not in dropped:
                vow = _OR_V[s.vowel]
        else:
            vow = _OR_V[s.vowel]
        if vow is not None:
            iso.append(vow[0])
            ipa.append(vow[1])
        for m in s.marks:
            if m == "vis":
                iso.append("ḥ")
                ipa.append("h")
            elif vow is None:
                iso.append("ṁ" if m == "anu" else "m̐")
                ipa.append("ŋ" if m == "anu" else "")
            else:
                if m == "anu":
                    iso[-1] = iso[-1] + "ṁ"
                elif s.vowel in _OR_TILDE:
                    iso[-1] = unicodedata.normalize(
                        "NFC", iso[-1] + "\u0303")
                else:
                    iso[-1] = iso[-1] + "m̐"
                ipa[-1] = ipa[-1] + "\u0303"
    return "".join(iso), "".join(ipa)


def _or_hint_words(n_words: int, hint: str | None) -> list[str]:
    if not hint:
        return []
    words = re.findall(r"[^\W\d_]+", _ne_fold(hint))
    return words if len(words) == n_words else []


def _or_word(word: str, hint: str | None) -> tuple[str, str, bool]:
    """The reading, the IPA and whether [hint] fitted. Every inherent vowel
    is said unless the hint types the word without it: each way of dropping
    some of them is read, and the one closest to the hint is kept."""
    segs = _or_parse(word)
    if not segs:
        return "", "", True
    keep_all = _or_render(segs, set())
    if hint is None:
        return keep_all[0], keep_all[1], True
    slots = [k for k, s in enumerate(segs) if s.kind == "C" and s.inherent]
    if len(slots) > 8:
        return keep_all[0], keep_all[1], False
    want = _ne_fold(hint)
    best, best_score = keep_all, -1.0
    for mask in range(1 << len(slots)):
        drop = {slots[b] for b in range(len(slots)) if mask >> b & 1}
        cand = _or_render(segs, drop)
        score = difflib.SequenceMatcher(
            None, _ne_fold(cand[0]), want).ratio()
        if score > best_score:
            best, best_score = cand, score
    if best_score < 0.6:
        return keep_all[0], keep_all[1], False
    return best[0], best[1], True


def odia(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by Odia's letters and the rules in
    the section header. [hint] is the text typed in Latin letters, word for
    word; it decides only which inherent vowels are not said. Raises
    CannotRead on a letter that is not Odia."""
    text = unicodedata.normalize("NFC", text)
    text = "".join(c for c in text if c not in ZW)
    tokens = _OR_TOKEN.findall(text)
    odia_words = [t for t in tokens if "଀" <= t[0] <= "ୱ"
                  and not "୦" <= t[0] <= "୯"]
    hints = _or_hint_words(len(odia_words), hint)
    reading: list[str] = []
    ipa: list[str] = []
    fitted = not hint or bool(hints)
    k = 0
    for t in tokens:
        if t in ("।", "॥"):
            reading.append(".")
        elif "୦" <= t[0] <= "୯":
            reading.append("".join(str(ord(d) - 0xB66) for d in t))
        elif t[0].isspace():
            reading.append(" ")
            ipa.append(" ")
        elif "଀" <= t[0] <= "ୱ":
            r, i, ok = _or_word(t, hints[k] if hints else None)
            k += 1
            fitted = fitted and ok
            reading.append(r)
            ipa.append(i)
        elif t.isalnum():
            raise CannotRead(f"{t!r} is not Odia")
        else:
            reading.append(QUOTES.get(t, DANDA.get(t, t)))
    return Transcription(
        unicodedata.normalize("NFC", "".join(reading).strip()),
        unicodedata.normalize("NFC", re.sub(" +", " ", "".join(ipa)).strip()),
        fitted)

# --- Sindhi (sd) -------------------------------------------------------------

# Sindhi in Devanagari, in Perso-Arabic with its short vowels written, and in
# the Latin reading the decks print. The Perso-Arabic target normally omits
# the short vowels, so its spelling alone does not say how a word is read:
# the reading is then the `hint` (the card's reading), and the IPA is
# derived from it, as for Pashto. Three routes, one scheme:
#   Devanagari target -> reading (by letters) -> IPA (from the reading)
#   Perso-Arabic + hint -> the hint is the reading -> IPA
#   Perso-Arabic, no hint -> read only if it carries harakat (best effort)
#   Latin text -> its own reading -> IPA
# The IPA is always made from the reading, so the three cannot disagree.
#
# Reading scheme (based on ISO 15919; never claimed to follow it strictly):
#   vowels  a ə   ā ɑː   i ɪ   ī iː   u ʊ   ū uː   e eː   o oː   ai æː
#           au ɔː   (ô ɔː for ऑ); a short a i u is short, never lengthened;
#           e and o have no short partner in Sindhi, so they carry no macron
#   plain   k g ṅ  c j ñ  ṭ ḍ ṇ  t d n  p b m  y r l v  s h  ṛ ɽ
#   aspir.  kh gh  ch jh  ṭh ḍh ṇh  th dh nh  ph bh mh  lh  ṛh (a letter + h)
#   implos. b̄ ɓ  d̄ ɗ  j̄ ʄ  ḡ ɠ   (ٻ ڏ ڄ ڳ, Devanagari ॿ ॾ ॼ ॻ)
#   loans   ś ʃ  ṣ ʂ  z z  k͟h x  ġ ɣ  f f  q q  ' ʔ
#   nasal   m̐ nasalises the vowel before it (ँ, ں); ṁ is the anusvara, which
#           is the homorganic nasal (ṅ ñ ṇ n m) before a stop after a short
#           vowel, and nasalises the vowel otherwise
#   a doubled letter is a long (geminate) consonant: kk ṭṭh; a hyphen keeps
#   two letters apart (a-i is a then i, ai is one vowel)
# Devanagari: the inherent vowel is ə inside a word and is not said at the
# end of a word (Sindhi words end in a written short vowel: उभणु); a
# halanta before ह after म न ण ल makes the aspirated sonorant (माण्हू
# māṇhū). Perso-Arabic harakat: fatha a, kasra i, damma u, with ي/و: kasra +
# ي ī, damma + و ū, fatha + ي ai, fatha + و au; a bare ي or و after a
# consonant is e or o; ا is ā; shadda doubles; ھ aspirates the letter before
# it; ں nasalises; ء with a vowel is a hiatus.
# IPA: broad, after en.wikipedia "Sindhi language" (Phonology): ɓ ɗ ʄ ɠ;
# dental t̪ d̪; retroflex ʈ ɖ ɳ, flap ɽ; t͡ɕ d͡ʑ ɲ ŋ; ʋ; ɪ ʊ ə short, other
# vowels with ː; the lengthening of a consonant after a short vowel is not
# written. en.wiktionary Module:sd-IPA was not reachable. Text CC BY-SA.
_SD_C = {
    "k": "k", "kh": "kʰ", "g": "ɡ", "gh": "ɡʱ", "ṅ": "ŋ",
    "c": "t͡ɕ", "ch": "t͡ɕʰ", "j": "d͡ʑ", "jh": "d͡ʑʱ", "ñ": "ɲ",
    "ṭ": "ʈ", "ṭh": "ʈʰ", "ḍ": "ɖ", "ḍh": "ɖʱ", "ṇ": "ɳ", "ṇh": "ɳʱ",
    "t": "t̪", "th": "t̪ʰ", "d": "d̪", "dh": "d̪ʱ", "n": "n", "nh": "nʱ",
    "p": "p", "ph": "pʰ", "b": "b", "bh": "bʱ", "m": "m", "mh": "mʱ",
    "b̄": "ɓ", "d̄": "ɗ", "j̄": "ʄ", "ḡ": "ɠ",
    "y": "j", "r": "r", "l": "l", "lh": "lʱ", "v": "ʋ",
    "ṛ": "ɽ", "ṛh": "ɽʱ",
    "ś": "ʃ", "ṣ": "ʂ", "s": "s", "h": "h", "z": "z",
    "k͟h": "x", "ġ": "ɣ", "f": "f", "q": "q", "'": "ʔ",
}
_SD_V = {"a": ("ə", ""), "ā": ("ɑ", "ː"), "i": ("ɪ", ""), "ī": ("i", "ː"),
         "u": ("ʊ", ""), "ū": ("u", "ː"), "e": ("e", "ː"), "ē": ("e", "ː"),
         "o": ("o", "ː"), "ō": ("o", "ː"), "ai": ("æ", "ː"),
         "au": ("ɔ", "ː"), "ô": ("ɔ", "ː")}
_SD_C = {unicodedata.normalize("NFC", k): v for k, v in _SD_C.items()}
_SD_V = {unicodedata.normalize("NFC", k): v for k, v in _SD_V.items()}
_SD_NASAL = ("m̐", "ṁ")
_SD_NASAL = tuple(unicodedata.normalize("NFC", k) for k in _SD_NASAL)
_SD_TOKEN = re.compile("|".join(
    re.escape(k) for k in sorted(
        [*_SD_C, *_SD_V, *_SD_NASAL, "-"], key=len, reverse=True)))
_SD_PUNCT = set(".,?!;:\"“”‘’()…؟،؛।॥")


def sindhi_ipa(reading: str) -> str:
    """Broad IPA of a Sindhi reading in the scheme above, NFC, with no
    punctuation. Raises CannotRead on a letter the scheme does not use."""
    out = []
    for raw in unicodedata.normalize("NFC", reading.lower()).split():
        w = "".join(c for c in raw if c not in _SD_PUNCT)
        ph: list[list] = []
        pos = 0
        while pos < len(w):
            m = _SD_TOKEN.match(w, pos)
            if not m:
                raise CannotRead(f"not a Sindhi reading letter: {w[pos]!r}")
            t, pos = m.group(), m.end()
            if t == "-":
                continue
            if t in _SD_NASAL:
                if not ph or ph[-1][0] != "V":
                    raise CannotRead(f"{t!r} needs a vowel before it")
                ph[-1][3] = True
            elif t in _SD_V:
                ph.append(["V", *_SD_V[t], False])
            else:
                ipa = _SD_C[t]
                asp = ipa[-1] if ipa[-1] in "ʰʱ" else ""
                base = ipa[:-1] if asp else ipa
                if ph and ph[-1][0] == "C" and ph[-1][1] == base and \
                        not ph[-1][2]:
                    ph[-1] = ["C", base + "ː", asp]
                else:
                    ph.append(["C", base, asp])
        out.append("".join(
            p[1] + p[2] if p[0] == "C" else
            p[1] + ("̃" if p[3] else "") + p[2] for p in ph))
    return unicodedata.normalize("NFC", " ".join(x for x in out if x))


_SD_DEVA_C = {
    "क": "k", "ख": "kh", "ग": "g", "घ": "gh", "ङ": "ṅ", "ॻ": "ḡ",
    "च": "c", "छ": "ch", "ज": "j", "झ": "jh", "ञ": "ñ", "ॼ": "j̄",
    "ट": "ṭ", "ठ": "ṭh", "ड": "ḍ", "ढ": "ḍh", "ण": "ṇ", "ॾ": "d̄",
    "त": "t", "थ": "th", "द": "d", "ध": "dh", "न": "n",
    "प": "p", "फ": "ph", "ब": "b", "भ": "bh", "म": "m", "ॿ": "b̄",
    "य": "y", "र": "r", "ल": "l", "व": "v", "श": "ś", "ष": "ṣ",
    "स": "s", "ह": "h"}
_SD_DEVA_NUKTA = {"क": "q", "ख": "k͟h", "ग": "ġ", "ज": "z", "फ": "f",
                  "ड": "ṛ", "ढ": "ṛh"}
_SD_DEVA_V = {"अ": "a", "आ": "ā", "इ": "i", "ई": "ī", "उ": "u", "ऊ": "ū",
              "ए": "e", "ऐ": "ai", "ओ": "o", "औ": "au", "ऑ": "ô"}
_SD_DEVA_M = {"ा": "ā", "ि": "i", "ी": "ī", "ु": "u", "ू": "ū", "े": "e",
              "ै": "ai", "ो": "o", "ौ": "au", "ॉ": "ô"}
_SD_HOMORGANIC = {
    **dict.fromkeys(("k", "kh", "g", "gh", "ḡ", "ṅ"), "ṅ"),
    **dict.fromkeys(("c", "ch", "j", "jh", "j̄", "ñ"), "ñ"),
    **dict.fromkeys(("ṭ", "ṭh", "ḍ", "ḍh", "ṇ"), "ṇ"),
    **dict.fromkeys(("t", "th", "d", "dh", "d̄", "n"), "n"),
    **dict.fromkeys(("p", "ph", "b", "bh", "b̄", "m"), "m")}
_SD_VIRAMA, _SD_NUKTA_SIGN = "्", "़"


def _sd_deva_word(w: str) -> str:
    """The reading of one Devanagari word."""
    out: list[str] = []
    n = len(w)
    i = 0

    def vowel_before() -> str:
        # the vowel the output ends in, "" if it ends in a consonant
        for v in ("ai", "au", "ā", "ī", "ū", "ô", "a", "i", "u", "e", "o"):
            if "".join(out).endswith(v):
                return v
        return ""

    while i < n:
        c = w[i]
        if c in _SD_DEVA_C:
            r = _SD_DEVA_C[c]
            i += 1
            if i < n and w[i] == _SD_NUKTA_SIGN:
                if c not in _SD_DEVA_NUKTA:
                    raise CannotRead(f"{c + w[i]!r} is not a Sindhi letter")
                r = _SD_DEVA_NUKTA[c]
                i += 1
            if r in ("m", "n", "ṇ", "l") and i + 1 < n and \
                    w[i] == _SD_VIRAMA and w[i + 1] == "ह":
                r += "h"                     # ल्ह, म्ह, ण्ह: aspirated
                i += 2
            if i < n and w[i] == _SD_VIRAMA:
                out.append(r)
                i += 1
            elif i < n and w[i] in _SD_DEVA_M:
                out.append(r + _SD_DEVA_M[w[i]])
                i += 1
            else:
                # the inherent vowel, not said at the end of a word
                out.append(r + ("a" if i < n else ""))
        elif c in _SD_DEVA_V:
            v = _SD_DEVA_V[c]
            if vowel_before() == "a" and v[0] in "iu":
                out.append("-")
            out.append(v)
            i += 1
        elif c == "ं":
            nxt = _SD_DEVA_C.get(w[i + 1]) if i + 1 < n else None
            if nxt in _SD_HOMORGANIC and vowel_before() in ("a", "i", "u"):
                out.append(_SD_HOMORGANIC[nxt])
            else:
                out.append("ṁ")
            i += 1
        elif c == "ँ":
            out.append("m̐")
            i += 1
        elif c.isdigit():
            out.append(str(unicodedata.digit(c)))
            i += 1
        else:
            raise CannotRead(f"{c!r} is not a Sindhi Devanagari letter")
    return "".join(out)


_SD_ARAB_C = {
    "ب": "b", "ٻ": "b̄", "ڀ": "bh", "پ": "p", "ت": "t", "ٿ": "th",
    "ٽ": "ṭ", "ٺ": "ṭh", "ث": "s", "ج": "j", "ڄ": "j̄", "ڃ": "ñ",
    "چ": "c", "ڇ": "ch", "ح": "h", "خ": "k͟h", "د": "d", "ڌ": "dh",
    "ڏ": "d̄", "ڊ": "ḍ", "ڍ": "ḍh", "ذ": "z", "ر": "r", "ڙ": "ṛ",
    "ز": "z", "س": "s", "ش": "ś", "ص": "s", "ض": "z", "ط": "t",
    "ظ": "z", "ع": "'", "غ": "ġ", "ف": "f", "ڦ": "ph", "ق": "q",
    "ڪ": "k", "ک": "kh", "ڳ": "ḡ", "گ": "g", "ڱ": "ṅ", "ل": "l",
    "م": "m", "ن": "n", "ڻ": "ṇ", "ه": "h", "ہ": "h", "ھ": "",
    "ي": "y", "ی": "y", "ى": "y", "و": "v", "ا": "", "آ": "", "ء": "",
    "ں": ""}
_SD_HARAKA = {"َ": "a", "ِ": "i", "ُ": "u"}
_SD_SUKUN, _SD_SHADDA, _SD_DAGGER = "ْ", "ّ", "ٰ"
_SD_ARAB_MARKS = set("ًٌٍَُِّْٰ") | {"ٓ", "ٔ"}


def _sd_arab_word(w: str) -> str:
    """The reading of one Perso-Arabic word with its harakat. Best effort:
    a bare ي or و is e or o, and a consonant with no mark before another
    consonant, or at the end, has no vowel. Raises CannotRead for a word
    with no short vowel mark and more than one consonant, which has no
    reading to be derived (give a hint)."""
    w = w.replace("ـ", "")
    clusters: list[tuple[str, set]] = []
    for c in w:
        if c in _SD_ARAB_MARKS:
            if not clusters:
                raise CannotRead("a mark with no letter before it")
            clusters[-1][1].add(c)
        elif c in _SD_ARAB_C:
            clusters.append((c, set()))
        else:
            raise CannotRead(f"{c!r} is not a Sindhi letter")
    consonants = sum(1 for c, _ in clusters if c not in "اآءںھويیى")
    if consonants > 1 and not any(m & set(_SD_HARAKA) for _, m in clusters):
        raise CannotRead("no short vowels written: give the reading as a "
                         "hint")
    out: list[str] = []          # reading pieces
    last = ""                    # "C" bare consonant, "M" vowel from a mark
    hiatus = False               # after ء
    for c, m in clusters:
        mark = next((_SD_HARAKA[x] for x in m if x in _SD_HARAKA), "")
        if c in "ويیى" and not mark and not m & {_SD_SHADDA, _SD_SUKUN} \
                and out:
            v = "ī" if c != "و" else "ū"
            if last == "M" and out[-1] == ("i" if c != "و" else "u"):
                out[-1] = v
            elif last == "M" and out[-1] == "a":
                out[-1] = "ai" if c != "و" else "au"
            elif last == "C":
                out.append("e" if c != "و" else "o")
            else:
                raise CannotRead("a vowel letter that carries no vowel")
            last = "V"
            continue
        if c in "اآ":
            if mark and c == "ا":
                out.append(mark)         # alif carrying a short vowel
                last = "M"
            elif c == "آ" or not out or last == "C":
                out.append("ā")
                last = "V"
            elif last == "M" and out[-1] == "a":
                out[-1] = "ā"
                last = "V"
            else:
                raise CannotRead("a vowel letter that carries no vowel")
            continue
        if c == "ء":
            out.append("-")
            if mark:
                out.append(mark)
            last = "V"
            continue
        if c == "ں":
            if last not in ("V", "M"):
                raise CannotRead("ں needs a vowel before it")
            out.append("m̐")
            continue
        if c == "ھ":
            if last not in ("C",) or not out:
                raise CannotRead("ھ needs a consonant before it")
            if out[-1] != "kh":          # کھ is kh, already aspirated
                out[-1] += "h"
            if mark:
                out.append(mark)
                last = "M"
            continue
        r = _SD_ARAB_C[c]
        if c in "ويیى" and (mark or m & {_SD_SUKUN, _SD_SHADDA}):
            r = {"و": "v"}.get(c, "y")
        out.append(r)
        if _SD_SHADDA in m:
            if c == "ک":
                out[-1] = "k"            # doubled kh is kkh
            out.append(r)
        last = "C"
        if _SD_DAGGER in m:
            out.append("ā")
            last = "V"
        elif mark:
            out.append(mark)
            last = "M"
    return "".join(out)


def sindhi(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by the scheme above.

    Devanagari [text] (Sindhi Devanagari, with ॻ ॼ ॾ ॿ) is read by its
    letters; [hint] is not needed. Perso-Arabic [text] has no short vowels,
    so with a [hint] (the Latin reading) the hint is the reading and the IPA
    is derived from it; with no hint the text is read only if its short
    vowels are written. Latin [text] is its own reading. Raises CannotRead
    on a letter the scheme does not use or a mix of scripts."""
    text = unicodedata.normalize("NFC", text)
    deva = any("ऀ" <= c <= "ॿ" and c not in "।॥" and not c.isdigit()
               for c in text)
    arab = any("؀" <= c <= "ۿ" or "ݐ" <= c <= "ݿ" for c in text)
    if deva and arab:
        raise CannotRead("Sindhi text mixes Devanagari and Perso-Arabic")
    fitted = True
    if arab and hint:
        reading = unicodedata.normalize("NFC", hint.strip())
        fitted = len(reading.split()) == len(text.split())
    elif deva or arab:
        pieces = []
        for tok in re.findall(r"[^\s]+", text):
            core = "".join(c for c in tok if c not in _SD_PUNCT)
            r = _sd_deva_word(core) if deva else _sd_arab_word(core)
            pieces.append(tok.replace(core, r) if core else tok)
        reading = " ".join(pieces)
        reading = reading.translate(str.maketrans({"।": ".", "॥": ".",
                                                   "؟": "?", "،": ",",
                                                   "؛": ";"}))
    else:
        reading = text
    return Transcription(unicodedata.normalize("NFC", reading),
                         sindhi_ipa(reading), fitted)


# --- Kashmiri (ks) --------------------------------------------------------------
# The reading is in the dictionary style the Kashmiri cards already use, based
# on ISO 15919 (the letters of en.wiktionary Module:ks-translit and the
# "Transliteration" columns of en.wikipedia "Kashmiri language"): ā ī ū ē ō for
# the long vowels, ṭ ḍ ṛ ś, ċ for ts (ژ), k͟h for خ, ʿ is not written (ع is
# silent), and four dotted vowels for the vowels Kashmiri adds:
#   ạ ə    ạ̄ əː    ụ ɨ    ụ̄ ɨː    ọ ɔ    ọ̄ ɔː     (a o e i u are as written)
#   kh ph th ṭh ch ċh   aspirates (a hyphen keeps k-h apart: k-h)
#   '    a palatalised consonant before it (`as'` əsʲ); a y after a consonant
#        is the same sound (`kyāh` kʲaːh), a y after a vowel is j (`ay`)
#   m̐    nasalises the vowel before it (ں, a ن with ٛ, ं, ँ)
#   a hyphen between two vowels is a hiatus
# Perso-Arabic is the deck script and writes nearly every vowel (Wikipedia:
# "regularly indicates all vowel sounds"). Letters and marks, as read here:
#   َ a   ِ i   ُ u   ٔ ạ   ٕ ụ   ٟ ụ̄ (U+065F)   أ ạ   ٲ ạ̄   آ ā   ا ā (after a
#   consonant; at the start of a word silent, the vowel is then the next
#   letter)   ۄ ọ   ۄا ọ̄   ۆ o   ؤ vạ   ۂ hạ   ێ e   ؠ ' at the end of a word
#   and before a ZWNJ, ya elsewhere   و ō after a bare consonant, v after a
#   vowel or a marked consonant   وٗ ū   وٚ o   ی ī at the end, ē inside
#   (after a bare consonant), y as a glide before a vowel letter   یٖ ī   یٚ e
#   ے ē after a bare consonant, y after a vowel   ٛ (U+065B) no vowel: ٛ on ن
#   after a vowel nasalises it (Wiktionary: "nasalise preceding vowel, no
#   following vowel"), on ی is the palatalising y, elsewhere cuts the vowel
#   ۯ r with no vowel   ھ aspirates پ ت ٹ چ ژ ک   ع silent   ہ is h, but a
#   final ہ that carries a vowel mark only carries it (بہٕ bụ)
# Devanagari (Kashmiri): the inherent a is said inside a word and not at the
# end; च़ ċ  छ़ ċh  ज़ z, फ़ f, ख़ k͟h, ग़ ġ, क़ q, ड़ ṛ; ॅ ऺ ạ  ॉ ऻ ạ̄  ॖ ॶ ụ  ॗ ॷ
# ụ̄  ॏ ॵ ọ  ॆ ऎ e  ॊ ऒ o  ै ऐ ai ([əi]); व after a halanta is the vowel ọ (क्व
# kọ; ा after it makes ọ̄) and is v elsewhere; ं ँ nasalise.
# IPA: broad, after en.wikipedia "Kashmiri language" (Phonology): dental
# t̪ d̪, retroflex ʈ ɖ, t͡s t͡ʃ d͡ʒ, ʋ, i ɨ u (the short high vowels are
# near-high on the page, written plain here as in its examples), e ə o a ɔ
# and each with ː, nasal vowels with a tilde, palatalised consonants with
# ʲ. The lengthening or doubling of consonants is not written. Not reachable:
# en.wiktionary Module:ks-IPA (404); the vowel marks of the Perso-Arabic
# script are as the Wikipedia table gives them, and و + ٚ (o), the ai of
# fatha + ی and a final bare ہ are not in it. Text CC BY-SA.
_KS_C = {
    "b": "b", "p": "p", "ph": "pʰ", "t": "t̪", "th": "t̪ʰ", "ṭ": "ʈ",
    "ṭh": "ʈʰ", "d": "d̪", "ḍ": "ɖ", "ṛ": "ɽ", "k": "k", "kh": "kʰ",
    "g": "ɡ", "c": "t͡ʃ", "ch": "t͡ʃʰ", "j": "d͡ʒ", "ċ": "t͡s",
    "ċh": "t͡sʰ", "s": "s", "ś": "ʃ", "z": "z", "h": "h", "k͟h": "x",
    "ġ": "ɣ", "f": "f", "q": "q", "m": "m", "n": "n", "r": "r", "l": "l",
    "v": "ʋ", "y": "j"}
_KS_V = {"a": ("a", ""), "ā": ("a", "ː"), "ạ": ("ə", ""), "ạ̄": ("ə", "ː"),
         "i": ("i", ""), "ī": ("i", "ː"), "u": ("u", ""), "ū": ("u", "ː"),
         "ụ": ("ɨ", ""), "ụ̄": ("ɨ", "ː"), "e": ("e", ""), "ē": ("e", "ː"),
         "o": ("o", ""), "ō": ("o", "ː"), "ọ": ("ɔ", ""), "ọ̄": ("ɔ", "ː"),
         "ai": ("ə", "i")}
_KS_C = {unicodedata.normalize("NFC", k): v for k, v in _KS_C.items()}
_KS_V = {unicodedata.normalize("NFC", k): v for k, v in _KS_V.items()}
_KS_NASAL = unicodedata.normalize("NFC", "m̐")
_KS_PALATAL = "'"
_KS_TOKEN = re.compile("|".join(
    re.escape(k) for k in sorted(
        [*_KS_C, *_KS_V, _KS_NASAL, _KS_PALATAL, "-"], key=len,
        reverse=True)))
_KS_PUNCT = set(".,?!;:\"“”()…؟،؛।॥")
_KS_ASPIRABLE = {"p", "t", "ṭ", "c", "ċ", "k"}
_KS_NFC = unicodedata.normalize


def kashmiri_ipa(reading: str) -> str:
    """Broad IPA of a Kashmiri reading in the scheme above, NFC, with no
    punctuation. Raises CannotRead on a letter the scheme does not use."""
    out = []
    reading = reading.replace("’", "'").replace("ʼ", "'")
    for raw in _KS_NFC("NFC", reading.lower()).split():
        w = "".join(c for c in raw if c not in _KS_PUNCT)
        ph: list[list] = []     # ["C", ipa, aspirate, palatal] / ["V", ipa, length, nasal]
        pos = 0
        while pos < len(w):
            m = _KS_TOKEN.match(w, pos)
            if not m:
                raise CannotRead(f"not a Kashmiri reading letter: {w[pos]!r}")
            t, pos = m.group(), m.end()
            if t == "-":
                continue
            if t == _KS_NASAL:
                if not ph or ph[-1][0] != "V":
                    raise CannotRead(f"{t!r} needs a vowel before it")
                ph[-1][3] = True
            elif t == _KS_PALATAL:
                if not ph or ph[-1][0] != "C":
                    raise CannotRead("' needs a consonant before it")
                ph[-1][3] = True
            elif t in _KS_V:
                ph.append(["V", *_KS_V[t], False])
            elif t == "y" and ph and ph[-1][0] == "C" and not ph[-1][3]:
                ph[-1][3] = True        # a y after a consonant palatalises it
            else:
                ipa = _KS_C[t]
                asp = ipa[-1] if ipa[-1] == "ʰ" else ""
                ph.append(["C", ipa[:-1] if asp else ipa, asp, False])
        out.append("".join(
            p[1] + p[2] + ("ʲ" if p[3] else "") if p[0] == "C" else
            p[1] + ("̃" if p[3] else "") + p[2] for p in ph))
    return _KS_NFC("NFC", " ".join(x for x in out if x))


_KS_ARAB_C = {
    "ب": "b", "پ": "p", "ت": "t", "ٹ": "ṭ", "ث": "s", "ج": "j", "چ": "c",
    "ح": "h", "خ": "k͟h", "د": "d", "ڈ": "ḍ", "ذ": "z", "ر": "r", "ڑ": "ṛ",
    "ز": "z", "ژ": "ċ", "س": "s", "ش": "ś", "ص": "s", "ض": "z", "ط": "t",
    "ظ": "z", "غ": "ġ", "ف": "f", "ق": "q", "ک": "k", "ك": "k", "گ": "g",
    "ل": "l", "م": "m", "ن": "n", "ہ": "h", "ه": "h", "ع": ""}
_KS_ARAB_MARK_V = {"َ": "a", "ِ": "i", "ُ": "u", "ٔ": "ạ", "ٕ": "ụ",
                   "ٟ": "ụ̄"}
_KS_ZERO, _KS_YEH_LONG, _KS_WAW_LONG, _KS_E_MARK = "ٛ", "ٖ", "ٗ", "ٚ"
_KS_ARAB_MARKS = set(_KS_ARAB_MARK_V) | {_KS_ZERO, _KS_YEH_LONG,
                                         _KS_WAW_LONG, _KS_E_MARK}
_KS_ARAB_VOWEL_LETTERS = set("اآأإٲٳۄۆێؤۂ")
_KS_ARAB_OTHER = set("ؠںھۯويیے")
_KS_ZWNJ = "‌"


def _ks_join(toks: list[tuple[str, str]]) -> str:
    """The pieces of a word (kind C consonant, V vowel, N nasal sign, P
    palatal sign) as a reading, with a hyphen between two vowels and before
    an h that would else join the consonant before it as an aspirate."""
    out: list[str] = []
    prev = ("", "")
    for kind, text in toks:
        if not text:
            continue
        if kind == "V" and prev[0] == "V":
            out.append("-")
        if kind == "C" and text == "h" and prev[0] == "C" and \
                prev[1] in _KS_ASPIRABLE:
            out.append("-")
        out.append(text)
        if kind in "CV":
            prev = (kind, text)
    return "".join(out)


def _ks_arab_word(w: str) -> str:
    """The reading of one Perso-Arabic word, from its letters and marks.
    Raises CannotRead for a letter or mark outside Kashmiri, a mark with no
    letter, and a word with no vowel written at all and two consonants side
    by side (nothing shows what is between them: give a hint). A ZWNJ ends a
    stem: ؠ before it is the palatal sign."""
    w = _KS_NFC("NFC", w).replace("ـ", "")
    return "".join(_ks_arab_part(p) for p in w.split(_KS_ZWNJ) if p)


def _ks_arab_part(w: str) -> str:
    cl: list[tuple[str, set]] = []
    for c in w:
        if c in _KS_ARAB_MARKS:
            if not cl:
                raise CannotRead("a mark with no letter before it")
            cl[-1][1].add(c)
        elif c in _KS_ARAB_C or c in _KS_ARAB_VOWEL_LETTERS or \
                c in _KS_ARAB_OTHER or c.isdigit():
            cl.append((c, set()))
        else:
            raise CannotRead(f"{c!r} is not a Kashmiri Perso-Arabic letter")
    n = len(cl)
    written = any(m for _, m in cl) or any(
        c in _KS_ARAB_VOWEL_LETTERS - {"ا"} or c == "ؠ" for c, _ in cl)
    if not written:
        for (c, _), (d, _) in zip(cl, cl[1:]):
            if c in _KS_ARAB_C and c != "ع" and d in _KS_ARAB_C:
                raise CannotRead("no vowels written: give the reading as a "
                                 "hint")
    toks: list[tuple[str, str]] = []

    def last() -> str:
        # the kind of the last piece that is a consonant or a vowel
        return next((k for k, _ in reversed(toks) if k in "CV"), "")

    silent_alif = False
    for i, (c, m) in enumerate(cl):
        nxt = cl[i + 1][0] if i + 1 < n else ""
        final = i == n - 1
        mv = next((_KS_ARAB_MARK_V[x] for x in sorted(m)
                   if x in _KS_ARAB_MARK_V), "")
        if c.isdigit():
            toks.append(("C", str(unicodedata.digit(c))))
        elif c in "ہه" and final and mv and last() == "C":
            toks.append(("V", mv))                    # carries the mark only
        elif c in "ہه" and final and i and cl[i - 1][0] in "ہه" and \
                not cl[i - 1][1] and toks[-1] == ("C", "h"):
            continue                                  # ہہ at the end is one h
        elif c == "ع":
            if mv:
                toks.append(("V", mv))
        elif c in _KS_ARAB_C:
            if c in "ہه" and final and not mv and i and cl[i - 1][0] == "ع":
                toks.append(("V", "a"))               # Arabic -ʿa: jumʿa
                continue
            if _KS_ZERO in m and c == "ن" and last() == "V" and nxt:
                toks.append(("N", _KS_NASAL))         # nasalises the vowel
                continue
            if m & {_KS_YEH_LONG, _KS_WAW_LONG, _KS_E_MARK}:
                raise CannotRead(f"a mark of ی or و on {c!r}")
            toks.append(("C", _KS_ARAB_C[c]))
            if mv:
                toks.append(("V", mv))
        elif c == "ھ":
            if last() == "C" and toks[-1][1] in _KS_ASPIRABLE:
                toks[-1] = ("C", toks[-1][1] + "h")
            elif i and cl[i - 1][1] and last() == "V" and len(toks) > 1 and \
                    toks[-2] == ("C", toks[-2][1]) and \
                    toks[-2][1] in _KS_ASPIRABLE and \
                    cl[i - 1][0] in _KS_ARAB_C:
                # the vowel mark written on the consonant before the ھ:
                # چُھ is chu, as چھُ
                toks[-2] = ("C", toks[-2][1] + "h")
            elif last() == "C":
                raise CannotRead("ھ after a consonant that Kashmiri does "
                                 "not aspirate")
            else:
                toks.append(("C", "h"))
            if mv:
                toks.append(("V", mv))
        elif c == "ں":
            if last() != "V":
                raise CannotRead("ں needs a vowel before it")
            toks.append(("N", _KS_NASAL))
        elif c == "ۯ":
            toks.append(("C", "r"))
            if mv:
                toks.append(("V", mv))
        elif c == "ؠ":
            if mv:
                toks += [("C", "y"), ("V", mv)]
            elif _KS_ZERO in m:
                toks.append(("C", "y"))
            elif final and toks:
                if last() != "C":
                    raise CannotRead("ؠ needs a consonant before it")
                toks.append(("P", _KS_PALATAL))
            else:
                toks += [("C", "y"), ("V", "a")]
        elif c == "ا":
            if mv:
                toks.append(("V", mv))
            elif i == 0:
                if nxt not in ("و", "ی", "ي", "ے", "ۄ", "ۆ", "ێ", "ٲ"):
                    raise CannotRead("alif at the start with no vowel mark: "
                                     "give the reading as a hint")
                silent_alif = True
            elif last() == "V" and toks[-1][1] == "ọ":
                toks[-1] = ("V", _KS_NFC("NFC", "ọ̄"))
            elif last() == "C":
                toks.append(("V", "ā"))
            else:
                raise CannotRead("alif after a vowel")
        elif c in "آأإٲٳۄۆێ":
            r = {"آ": "ā", "أ": "ạ", "إ": "ụ", "ٲ": "ạ̄", "ٳ": "ụ̄",
                 "ۄ": "ọ", "ۆ": "o", "ێ": "e"}[c]
            toks.append(("V", _KS_NFC("NFC", r)))
        elif c in "ؤۂ":
            toks += [("C", "v" if c == "ؤ" else "h"), ("V", "ạ")]
        elif c == "و":
            if _KS_WAW_LONG in m:
                toks.append(("V", "ū"))
            elif _KS_E_MARK in m:
                toks.append(("V", "o"))
            elif mv:
                toks += [("C", "v"), ("V", mv)]
            elif _KS_ZERO in m:
                toks.append(("C", "v"))
            elif silent_alif and i == 1:
                toks.append(("V", "ō"))
            elif nxt in _KS_ARAB_VOWEL_LETTERS or nxt in "ویيؠ":
                toks.append(("C", "v"))               # a و before a vowel
            elif not toks:
                raise CannotRead("و at the start of a word with no mark: "
                                 "give the reading as a hint")
            elif last() == "C":
                toks.append(("V", "ō"))
            else:
                toks.append(("C", "v"))
        elif c in "یي":
            glide_next = nxt in _KS_ARAB_VOWEL_LETTERS or nxt == "و"
            if _KS_YEH_LONG in m:
                toks.append(("V", "ī"))
            elif _KS_E_MARK in m:
                toks.append(("V", "e"))
            elif mv:
                toks += [("C", "y"), ("V", mv)]
            elif _KS_ZERO in m or not toks or glide_next:
                toks.append(("C", "y"))
            elif last() == "C":
                toks.append(("V", "ī" if final else "ē"))
            elif toks[-1] == ("V", "i"):
                toks[-1] = ("V", "ī")
            else:
                toks.append(("C", "y"))               # a + y, ā + y ...
        elif c == "ے":
            if _KS_E_MARK in m:
                toks.append(("V", "e"))
            elif last() == "C":
                toks.append(("V", "ē"))
            else:
                toks.append(("C", "y"))
        else:
            raise CannotRead(f"{c!r} is not a Kashmiri Perso-Arabic letter")
    return _ks_join(toks)


_KS_DEVA_C = {
    "क": "k", "ख": "kh", "ग": "g", "च": "c", "छ": "ch", "ज": "j",
    "ट": "ṭ", "ठ": "ṭh", "ड": "ḍ", "ण": "n", "त": "t", "थ": "th",
    "द": "d", "न": "n", "प": "p", "फ": "ph", "ब": "b", "म": "m",
    "य": "y", "र": "r", "ल": "l", "व": "v", "श": "ś", "स": "s",
    "ह": "h"}
_KS_DEVA_NUKTA = {"क": "q", "ख": "k͟h", "ग": "ġ", "ज": "z", "फ": "f",
                  "ड": "ṛ", "च": "ċ", "छ": "ċh"}
_KS_DEVA_V = {"अ": "a", "आ": "ā", "इ": "i", "ई": "ī", "उ": "u", "ऊ": "ū",
              "ए": "ē", "ऎ": "e", "ऐ": "ai", "ओ": "ō", "ऒ": "o", "औ": "ọ̄",
              "ॵ": "ọ", "ऑ": "ạ̄", "ॲ": "ạ", "ॳ": "ạ", "ॴ": "ạ̄",
              "ॶ": "ụ", "ॷ": "ụ̄"}
_KS_DEVA_M = {"ा": "ā", "ि": "i", "ी": "ī", "ु": "u", "ू": "ū", "े": "ē",
              "ॆ": "e", "ै": "ai", "ो": "ō", "ॊ": "o", "ौ": "ọ̄", "ॅ": "ạ",
              "ॉ": "ạ̄", "ऺ": "ạ", "ऻ": "ạ̄", "ॏ": "ọ", "ॖ": "ụ", "ॗ": "ụ̄"}
_KS_DEVA_C = {k: unicodedata.normalize("NFC", v)
              for k, v in _KS_DEVA_C.items()}
_KS_DEVA_V = {k: unicodedata.normalize("NFC", v)
              for k, v in _KS_DEVA_V.items()}
_KS_DEVA_M = {k: unicodedata.normalize("NFC", v)
              for k, v in _KS_DEVA_M.items()}
_KS_VIRAMA, _KS_NUKTA_SIGN = "्", "़"


def _ks_deva_word(w: str) -> str:
    """The reading of one Kashmiri Devanagari word (see the scheme above)."""
    w = unicodedata.normalize("NFC", w)
    w = unicodedata.normalize("NFD", w) if any(
        c in w for c in "ऩऱऴक़ख़ग़ज़ड़"
        "ढ़फ़य़") else w
    toks: list[tuple[str, str]] = []
    n = len(w)
    i = 0
    after_virama = False
    while i < n:
        c = w[i]
        if c in _KS_DEVA_C:
            i += 1
            r = _KS_DEVA_C[c]
            if i < n and w[i] == _KS_NUKTA_SIGN:
                if c not in _KS_DEVA_NUKTA:
                    raise CannotRead(f"{c + w[i]!r} is not a Kashmiri letter")
                r = _KS_DEVA_NUKTA[c]
                i += 1
            if c == "व" and after_virama and r == "v":
                # व after a halanta is the vowel ɔ (क्व kọ); ा lengthens it
                if i < n and w[i] == "ा":
                    toks.append(("V", _KS_NFC("NFC", "ọ̄")))
                    i += 1
                else:
                    toks.append(("V", _KS_NFC("NFC", "ọ")))
                after_virama = False
                continue
            toks.append(("C", r))
            after_virama = False
            if i < n and w[i] == _KS_VIRAMA:
                after_virama = True
                i += 1
            elif i + 1 < n and w[i] == "ा" and w[i + 1] == "ॅ":
                toks.append(("V", _KS_NFC("NFC", "ạ̄")))    # ा + ॅ: ạ̄
                i += 2
            elif i < n and w[i] in _KS_DEVA_M:
                toks.append(("V", _KS_DEVA_M[w[i]]))
                i += 1
            elif i < n:
                toks.append(("V", "a"))      # the inherent vowel, said inside
        elif c in _KS_DEVA_V:
            toks.append(("V", _KS_DEVA_V[c]))
            after_virama = False
            i += 1
        elif c in "ंँ":
            if not toks or not any(k == "V" for k, _ in toks[-1:]):
                raise CannotRead(f"{c!r} needs a vowel before it")
            toks.append(("N", _KS_NASAL))
            i += 1
        elif c.isdigit():
            toks.append(("C", str(unicodedata.digit(c))))
            i += 1
        else:
            raise CannotRead(f"{c!r} is not a Kashmiri Devanagari letter")
    if len(toks) > 1 and toks[-1] == ("C", "y") and toks[-2][0] == "C":
        toks[-1] = ("P", _KS_PALATAL)     # स्य at the end is as' (əsʲ)
    return _ks_join(toks)


def kashmiri(text: str, hint: str | None = None) -> Transcription:
    """[text]'s reading and broad IPA, by the scheme above.

    Perso-Arabic [text] (the deck script) is read from its letters and
    marks; with a [hint] (the Latin reading) the hint is the reading and the
    IPA is made from it, which is how a word with no vowel marks (a loan such
    as سلام) is done. Devanagari [text] is read by its letters. Latin [text]
    is its own reading. Sharada is not read. Raises CannotRead on a letter
    the scheme does not use, a mix of scripts, or Perso-Arabic with no marks
    and no hint where the vowels cannot be told."""
    text = unicodedata.normalize("NFC", text)
    if any("\U00011180" <= c <= "\U000111df" for c in text):
        raise CannotRead("Sharada is not read here")
    deva = any("ऀ" <= c <= "ॿ" and c not in "।॥" and not c.isdigit()
               for c in text)
    arab = any("؀" <= c <= "ۿ" or "ݐ" <= c <= "ݿ" for c in text)
    if deva and arab:
        raise CannotRead("Kashmiri text mixes Devanagari and Perso-Arabic")
    fitted = True
    if arab and hint:
        reading = unicodedata.normalize("NFC", hint.strip())
        fitted = len(reading.split()) == len(text.split())
    elif deva or arab:
        pieces = []
        for tok in re.findall(r"[^\s]+", text):
            core = "".join(c for c in tok if c not in _KS_PUNCT)
            r = _ks_deva_word(core) if deva else _ks_arab_word(core)
            pieces.append(tok.replace(core, r) if core else tok)
        reading = " ".join(pieces)
        reading = reading.translate(str.maketrans({"।": ".", "॥": ".",
                                                   "؟": "?", "،": ",",
                                                   "؛": ";"}))
    else:
        reading = text
    return Transcription(unicodedata.normalize("NFC", reading),
                         kashmiri_ipa(reading), fitted)


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    lang, text = argv[1], argv[2]
    hint = argv[3] if len(argv) > 3 else None
    t = transcribe(text, lang, hint)
    print(f"reading: {t.reading}")
    print(f"ipa:     /{t.ipa}/")
    for note in t.notes:
        print(f"note:    {note}")
    if hint and not t.fitted:
        print("the hint did not fit the letters; the rules were used")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
