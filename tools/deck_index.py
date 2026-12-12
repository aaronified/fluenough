#!/usr/bin/env python3
"""Write decks/index.json: the decks the app downloads from GitHub (#210).

Usage:
    python3 tools/deck_index.py            # write decks/index.json
    python3 tools/deck_index.py --check    # exit 1 if it is out of date

The app reads the index from the repository's main branch, with no token,
and downloads each language's files from there (ADR-0037). For each language
it lists its name, icon and script; the native languages it is taught from;
its path's order, and each unit's planned and counted words, so the
language picker can show completeness toward B1 before a download; and
each file's path, size, SHA-256, schema and kind, and how many proposals
reviewers have made in it (ADR-0038); and, under `media`, the recordings
and images its cards name (#518, #523), each with its path, size, SHA-256
and kind, `audio` or `image`, which the language's size counts. They are
listed apart from `files` so that an app too old to read them passes them
by. So are the script guides of a language's other scripts, such as
`hi-perso-arabic-script`, under `script_guides` (ADR-0016): the app before
them reads only `<code>-script` and fails a file named otherwise. So is
the situations file (#724), under `situations`: the released app has no case
for its kind and would show it as a broken deck. Under
`fonts` it lists the font of each script its decks are shown in,
for scripts that phones often draw wrongly or lack (ADR-0042): path, size,
SHA-256, `script` and `family`, kept apart from `files` and left out of the
language's size, for the same reason. Each file's `content_sha256` is the
SHA-256 of the file with its proposals and its cards' `checked_by`,
`verified` and `facet_checks` taken out, so that a learner's phone is not
offered an update when only a proposal or a reviewer's answer changed
(#444, #449, ADR-0058).

The decks with a `genre` (hidden ones too) are listed apart under `shelves`,
a language's topics file under `topics`, the shared files (themes, sections,
creators, recommendations) under `shared` and creator and work images under the
top-level `shared_media`; each new entry carries `min_app` from MIN_APP_KINDS
(wiki/Plan-Deck-Kinds-And-Topics.md, D9).

A language, or one file, may carry `min_app`, the oldest app version that can
read it (ADR-0052), written from decks/min_app.json. The app that knows the
key does not download what needs a newer app and says so; the released app
before it ignores the key, so a language the latest release already ships, or
a file it already reads, is refused (read from the latest v* git tag; without
git or the tag a warning, or an error with --strict-released or
FLUENOUGH_STRICT_RELEASED=1, which CI's release-reader job sets).

A file that uses a card field the released app refuses (`vd.CARD_FIELD_MIN_APP`,
today the `character` block of a script deck) gets `min_app` too, written from
the field itself, so no deck needs a line in decks/min_app.json for it.

Writing the index also keeps the languages badge in the root README.md
current: its number (`languages-N` and `N languages`) is the count of the
index's real languages, leaving out the notation courses (script `ipa` or
`braille`, else code `ipa` or `qbe`). It is rewritten only when it changed,
and skipped when README.md or the badge is not there.

`tools/validate_decks.py decks/` fails when the index is out of date, so CI
keeps it current. Run this after changing any file under decks/.

Needs only Python 3.11+ and PyYAML, like the validator it reads decks with.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))

import validate_decks as vd  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DECKS = ROOT / "decks"
INDEX = DECKS / "index.json"
README = ROOT / "README.md"
MIN_APP = DECKS / "min_app.json"

# Notation courses, not languages: the badge does not count them.
NOTATION_SCRIPTS = {"ipa", "braille", "morse"}
NOTATION_CODES = {"ipa", "qbe", "qmo"}
_BADGE = re.compile(r'(badge/languages-)\d+(-[^"\s]*"\s+alt=")\d+( languages")')

# The index format. The app refuses an index of a newer version and asks
# for an app update; raise it only for a change an older app would misread.
INDEX_VERSION = 1

# The oldest app version that can read a language, or one file, written to
# the index as `min_app` (ADR-0052) from decks/min_app.json:
#   {"languages": {"pt": "0.7.1"}, "files": {"decks/es/es-en-x.yaml": "0.7.2"}}
# An app that knows the key (0.7.1 and later) does not download what needs a
# newer app and says "needs app X"; an older one ignores it, as it ignores
# every key it does not know. Nothing listed, nothing written.
_APP_VERSION = re.compile(r"^\d+\.\d+\.\d+$")


class MinAppError(ValueError):
    """decks/min_app.json is not what it should be."""


def load_min_app() -> tuple[dict[str, str], dict[str, str]]:
    """The language and file requirements of decks/min_app.json, checked for
    shape: two maps of strings to versions like 0.7.1. A missing file is no
    requirements. Whether each key names something is checked against the
    index being built ([check_min_app])."""
    if not MIN_APP.is_file():
        return {}, {}
    try:
        raw = json.loads(MIN_APP.read_text(encoding="utf-8"))
    except ValueError as e:
        raise MinAppError(f"{_rel(MIN_APP)} is not JSON: {e}") from e
    if not isinstance(raw, dict):
        raise MinAppError(f"{_rel(MIN_APP)} must be an object")
    unknown = sorted(set(raw) - {"languages", "files", "note"})
    if unknown:
        raise MinAppError(f"{_rel(MIN_APP)} has unknown keys {unknown}; "
                          f"it has languages and files")
    maps: list[dict[str, str]] = []
    for key in ("languages", "files"):
        block = raw.get(key, {})
        if not isinstance(block, dict):
            raise MinAppError(f"{_rel(MIN_APP)}: {key} must be an object")
        for name, version in block.items():
            if not isinstance(version, str) or not _APP_VERSION.match(version):
                raise MinAppError(
                    f"{_rel(MIN_APP)}: {key}[{name!r}] is {version!r}, "
                    f"not a version like \"0.7.1\"")
        maps.append(dict(block))
    return maps[0], maps[1]


def check_min_app(languages: dict[str, str], files: dict[str, str],
                  listed_languages: set[str], listed_files: set[str]) -> list[str]:
    """What names nothing in the index being built: a language that is not
    in it, or a file it does not list. A requirement that points nowhere
    would silently do nothing."""
    problems = []
    for code in sorted(languages):
        if code not in listed_languages:
            problems.append(f"{_rel(MIN_APP)}: language {code!r} is not in the "
                            f"index (no decks, or hidden)")
    for path in sorted(files):
        if path not in listed_files:
            problems.append(f"{_rel(MIN_APP)}: file {path!r} is not listed in "
                            f"the index")
    return problems


class ReleasedUnknown(Exception):
    """The latest release cannot be read here (no git, no tag)."""


def _git(root: Path, *args: str) -> str:
    try:
        done = subprocess.run(["git", "-C", str(root), *args],
                              capture_output=True, text=True, check=False)
    except OSError as e:
        raise ReleasedUnknown(f"git is not available ({e})") from e
    if done.returncode != 0:
        raise ReleasedUnknown(done.stderr.strip() or f"git {args[0]} failed")
    return done.stdout


def released_app(root: Path) -> tuple[str, set[str], set[str]]:
    """The latest release tag of the repository at [root], the language codes
    in its assets/languages.yaml, and the paths under decks/ it holds: what
    the released app ships (ADR-0052). Raises [ReleasedUnknown] without git,
    a repository of its own at [root], a v* tag, or a readable languages file."""
    if _git(root, "rev-parse", "--show-prefix").strip():
        raise ReleasedUnknown("not the top of a git repository")
    tags = _git(root, "tag", "--list", "v*", "--sort=-v:refname").split()
    if not tags:
        raise ReleasedUnknown("the repository has no v* tag (fetch tags)")
    tag = tags[0]
    try:
        raw = yaml.safe_load(_git(root, "show", f"{tag}:assets/languages.yaml"))
        codes = {str(lang["code"]) for lang in raw["languages"]}
    except (yaml.YAMLError, KeyError, TypeError) as e:
        raise ReleasedUnknown(f"assets/languages.yaml at {tag} is unreadable ({e})") from e
    paths = set(_git(root, "ls-tree", "-r", "--name-only", tag, "--", "decks/").split("\n"))
    return tag, codes, paths - {""}


def check_released(languages: dict[str, str], files: dict[str, str],
                   root: Path | None = None, strict: bool = False
                   ) -> tuple[list[str], list[str]]:
    """What decks/min_app.json gates that the latest released app already
    ships: a language in its assets/languages.yaml, or a file in its decks/.
    That app cannot know the key, so the entry is refused (errors). When the
    release cannot be read, nothing is checked and a warning says so, or, if
    [strict], it is an error. Returns (errors, warnings)."""
    if not languages and not files:
        return [], []
    try:
        tag, codes, paths = released_app(root or ROOT)
    except ReleasedUnknown as e:
        message = (f"{_rel(MIN_APP)}: cannot check against the latest release: "
                   f"{e}")
        return ([message], []) if strict else ([], [message + "; skipped"])
    problems = []
    for code in sorted(languages):
        if code in codes:
            problems.append(
                f"{_rel(MIN_APP)}: language {code!r} is already shipped by the "
                f"latest release {tag} (it is in assets/languages.yaml there); "
                f"remove it (gate new files, not a shipped language)")
    for path in sorted(files):
        if path in paths:
            problems.append(
                f"{_rel(MIN_APP)}: file {path!r} already exists in the latest "
                f"release {tag}, which reads it; gate only new files")
    return problems, []


# Languages kept in the repository, and validated like any other, but not
# offered in the app for now. Remove a line to offer the language.
# Languages kept in the repository, and validated like any other, but left
# out of the index so no phone is offered them. Empty: v0.7.1 is released
# with the language list (the planned languages' starter decks, #959, are
# offered to every phone; owner, 2026-11-01). To hide a language again, for
# example while its first decks are drafted, add its code here: it stays
# validated but is not listed. Keep SHIPPED in tools/test_deck_index.py in
# step when a language goes out.
HIDDEN: set[str] = set()

# What ships inside the app rather than downloading (the plan's item 7):
# the theme list. The spoken languages live in assets/, not here.
BUNDLED = {"decks/themes.yaml"}

# Deck-owned data (owner, 2026-11-11): files that are entirely about the decks
# and change with them, that belong to no one language. The index lists them
# apart, under `shared`, and an app that knows the key downloads them with the
# decks update, checks them, and reads them in place of its bundled copy.
# An older app ignores the key and keeps using its bundled copy (BUNDLED).
# Add a path here only after the app can read it from the downloads
# (lib/core/decks/shared_data.dart names the kinds it can).
# A path with a `*` is a pattern: every file it matches, in order, is listed
# (decks/creators/<code>.yaml, decks/recommendations/<code>.yaml, one per
# language; wiki/Plan-Deck-Kinds-And-Topics.md, D9).
SHARED = ("decks/themes.yaml", "decks/sections.yaml", "decks/creators/*.yaml",
          "decks/recommendations/*.yaml",
          # The sentence bank and a course's answers to it (wiki/Plan-
          # Sentence-Building.md): the app that reads them (0.15.0) builds its
          # sentence cloze from them; an older app never downloads them.
          "decks/sentence-bank-*.yaml", "decks/*/*-sentence-answers.yaml")
# The folders under decks/ that are shared data, not a language's.
SHARED_FOLDERS = {"creators", "recommendations"}
# Creator images, listed under the top-level `shared_media`: downloaded on
# demand when a creator is shown, checked by hash alone.
SHARED_MEDIA = "decks/creators/images"
# Work posters and covers (ADR-0060): a second shared folder, listed the same
# way, each entry carrying `min_app` (MIN_APP_WORK_IMAGES). An app that knows
# the prefix (`SharedMediaFile.tryParse`) skips an entry whose `min_app` is
# above its version, so it never downloads a poster it cannot show; an older
# app passes the entry by. 0.12.1 is the lowest release that can show them;
# shipping a poster later than that release is harmless.
SHARED_MEDIA_WORKS = "decks/recommendations/images"
MIN_APP_WORK_IMAGES = "0.12.1"

# The oldest app that can read each new key, written to every entry under it
# as `min_app` (D9), so no deck needs a line in decks/min_app.json. The
# release that holds tasks T10 to T12 of the plan; raise it to the real
# number when that release is cut (owner question 10).
MIN_APP_KINDS = {
    "shelves": "0.9.6",
    "topics": "0.9.6",
    "sections": "0.9.6",
    "creators": "0.9.6",
    "recommendations": "0.9.6",
    "sentence-bank": "0.15.0",
    "sentence-answers": "0.15.0",
}

# The fonts the app downloads with a course (ADR-0042): for each script that
# phones often draw wrongly or lack, one OFL-licensed Noto font in
# `decks/fonts/<script>/`, with its OFL.txt. The Noto CJK fonts (simplified
# and traditional Han, kana, Hangul) are 10 to 18 MB each: they download
# only when the learner says the phone's own font shows boxes (#611).
# Japanese's `han` (kanji) is Noto Sans JP too, as `kana` is: the app keeps
# a font by its path, which must sit in its script's folder, so the file is
# there twice rather than shared. The key is the script as
# `assets/languages.yaml` and the deck files name it; the value, the
# font's family name and its file.
FONTS = {
    "perso_arabic": ("Noto Nastaliq Urdu", "NotoNastaliqUrdu.ttf"),
    "devanagari": ("Noto Sans Devanagari", "NotoSansDevanagari.ttf"),
    "bengali": ("Noto Sans Bengali", "NotoSansBengali.ttf"),
    "telugu": ("Noto Sans Telugu", "NotoSansTelugu.ttf"),
    "kannada": ("Noto Sans Kannada", "NotoSansKannada.ttf"),
    "gujarati": ("Noto Sans Gujarati", "NotoSansGujarati.ttf"),
    "gurmukhi": ("Noto Sans Gurmukhi", "NotoSansGurmukhi.ttf"),
    "odia": ("Noto Sans Oriya", "NotoSansOriya.ttf"),
    "tamil": ("Noto Sans Tamil", "NotoSansTamil.ttf"),
    "malayalam": ("Noto Sans Malayalam", "NotoSansMalayalam.ttf"),
    "egyptian_hieroglyphs": (
        "Noto Sans Egyptian Hieroglyphs", "NotoSansEgyptianHieroglyphs.ttf"),
    "cuneiform": ("Noto Sans Cuneiform", "NotoSansCuneiform.ttf"),
    "linear_b": ("Noto Sans Linear B", "NotoSansLinearB.ttf"),
    "perso_arabic_naskh": ("Noto Naskh Arabic", "NotoNaskhArabic.ttf"),
    "ol_chiki": ("Noto Sans Ol Chiki", "NotoSansOlChiki.ttf"),
    "hebrew": ("Noto Sans Hebrew", "NotoSansHebrew.ttf"),
    "han_simplified": ("Noto Sans SC", "NotoSansSC.ttf"),
    "han_traditional": ("Noto Sans TC", "NotoSansTC.ttf"),
    "han": ("Noto Sans JP", "NotoSansJP.ttf"),
    "kana": ("Noto Sans JP", "NotoSansJP.ttf"),
    "hangul": ("Noto Sans KR", "NotoSansKR.ttf"),
    "thai": ("Noto Sans Thai", "NotoSansThai.ttf"),
    "meitei_mayek": ("Noto Sans Meetei Mayek", "NotoSansMeeteiMayek.ttf"),
    "brahmi": ("Noto Sans Brahmi", "NotoSansBrahmi.ttf"),
    # Magahi's second script (owner, 2026-12-12: "Add Kaithi"): Noto Sans
    # Kaithi, SIL OFL-1.1, the whole block.
    "kaithi": ("Noto Sans Kaithi", "NotoSansKaithi.ttf"),
    # Toki Pona's second script (owner, 2026-11-16; ADR-0055): sitelen seli
    # kiwen asuki, SIL OFL-1.1, subset to the UCSUR block U+F1900-F19FF.
    "sitelen_pona": ("sitelen seli kiwen asuki", "SitelenSeliKiwen.ttf"),
    # SignWriting's symbols, for the sign languages' explainer decks (owner,
    # 2026-11-18; ADR-0056): Noto Sans SignWriting, SIL OFL-1.1, subset to the
    # symbols those decks use and the fill and rotation modifiers. A whole sign
    # is a picture, not text, so no font draws signs.
    "signwriting": ("Noto Sans SignWriting", "NotoSansSignWriting.ttf"),
    # The content fonts (owner, 2026-11-16: "Latin languages can share one
    # font. Same for Cyrillic. I don't want to depend on system fonts for
    # content."): one Noto Sans subset per script, shared by every language
    # in it, and always downloaded with a course, never asked about. Latin
    # holds the IPA, Latin Extended and combining marks the decks use.
    "latin": ("Noto Sans", "NotoSansLatin.ttf"),
    "cyrillic": ("Noto Sans", "NotoSansCyrillic.ttf"),
    "greek": ("Noto Sans", "NotoSansGreek.ttf"),
}
CONTENT_FONTS = ("latin", "cyrillic", "greek")
# Every course lists the Latin font too: its decks quote readings and IPA in
# Latin letters, so that no content character falls back to the phone's font.
COMPANION_FONT = "latin"
# Scripts that share another script's font file instead of having their own:
# Arabic is Naskh, Punjabi's Shahmukhi is the Urdu Nastaliq, and the IPA is
# set in the Latin font. The app's `scriptFontAliases`
# (lib/core/decks/script_fonts.dart) holds the same table, and a test keeps
# the two equal.
FONT_ALIASES = {
    "arabic": "perso_arabic_naskh",
    "shahmukhi": "perso_arabic",
    "ipa": "latin",
    "morse": "latin",
}
FONTS_DIR = DECKS / "fonts"

# A language that draws a script in another font than the script's own
# (owner, 2026-11-02): Persian, Pashto, Sindhi and Kashmiri are set in Naskh,
# which has the Sindhi kaf (U+06AA) that Nastaliq lacks, while the Urdu
# `perso_arabic` font stays Nastaliq for Hindustani and the others. The key
# is (language code, script), the value a FONTS key; the app's
# `fontScriptFor` (lib/core/decks/script_fonts.dart) holds the same table,
# and a test keeps the two equal.
LANGUAGE_FONTS = {
    ("fa", "perso_arabic"): "perso_arabic_naskh",
    ("ps", "perso_arabic"): "perso_arabic_naskh",
    ("sd", "perso_arabic"): "perso_arabic_naskh",
    ("ks", "perso_arabic"): "perso_arabic_naskh",
}

# Kinds of file that hold no deck: one of each per language at most. A
# language whose files are all of these has no written deck, and is left
# out of the index.
NOT_DECKS = {
    "path",
    "facts",
    "situations",
    "numbers",
    "romanisation",
    "sounds",
    "script",
    "resources",
    "phonetics",
    "gating",
    "topics",
    "sentence-answers",
}


# The core a layer names when it is the layer of a script guide for one of a
# language's other scripts: hi-perso-arabic-script, not hi-script.
_OTHER_SCRIPT_CORE = re.compile(r"[a-z]{2,3}-[a-z]+(?:-[a-z]+)*-script")


def _other_script_guide(path: Path, entry: dict) -> bool:
    """Whether the file is a script guide, or a layer of one, for another
    script of its language than the default `<code>-script` guide."""
    code = entry["path"].split("/")[1]
    if entry["kind"] not in ("script", "layer"):
        return False
    text = path.read_text(encoding="utf-8", errors="replace")
    if entry["kind"] == "script":
        guide = _top(text, "id")
        return guide is not None and guide != f"{code}-script"
    core = _top(text, "core")
    return core is not None and _OTHER_SCRIPT_CORE.fullmatch(core) is not None


def _own_names() -> dict[str, str]:
    """Each language's name for itself, from assets/languages.yaml."""
    raw = vd._load_raw(ROOT / "assets" / "languages.yaml")
    names: dict[str, str] = {}
    if isinstance(raw, dict) and isinstance(raw.get("languages"), list):
        for entry in raw["languages"]:
            if isinstance(entry, dict) and vd._is_str(entry.get("code")) \
                    and vd._is_str(entry.get("own_name")):
                names[entry["code"]] = entry["own_name"]
    return names


def _rel(path: Path) -> str:
    return path.resolve().relative_to(ROOT).as_posix()


def _top(text: str, key: str) -> str | None:
    """A top-level key's plain value, read from the text: the validator has
    already parsed the file, and parsing it again doubles the run."""
    m = re.search(rf"(?m)^[\"']?{key}[\"']?\s*:\s*[\"']?([A-Za-z0-9-]+)", text)
    return m.group(1) if m else None


_PROPOSED_KEY = re.compile(r"^( *)proposed:[ \t]*$")
# A card's `checked_by`, the rater codes that signed it off (#449), its
# `verified`, the data points reviewers settled (#519), and its `facet_checks`,
# what reviewers said about each facet (ADR-0058, W9): one
# line as the bot writes it, `checked_by: ["FL-…"]`, or a bare key with
# its items under it.
_CHECKED_KEY = re.compile(r"^( *)(?:checked_by|verified|facet_checks):[ \t]*(\S.*)?$")
# The same, at the end of a card written on one line in flow style, as the
# bot writes it there: `- { id: "te-0001", …, checked_by: ["FL-…"] }`. A
# `facet_checks` mapping is a flow mapping of quoted text (any character in
# it, braces and brackets too), matched as one.
_CHECKED_IN_FLOW = re.compile(
    rb"(?:, (?:checked_by|verified): \[[^\]\n]*\]"
    rb"|, facet_checks: \{(?:\"(?:[^\"\\\n]|\\.)*\"|[^\"\n])*?\})+(?= ?\}[ \t]*\r?\n?$)")


def content_bytes(data: bytes) -> bytes:
    """[data], a deck file, with its proposals and its cards' `checked_by`,
    `verified` and `facet_checks` taken out: what a learner is offered an
    update for (ADR-0038, #444, #449; ADR-0058, W9).

    The review bot writes a card's proposals as a `proposed:` line and its
    items, one line each, indented under it; this drops those lines and
    keeps every other byte as it is, blank lines after the items too: the
    file with its last proposal removed hashes as it did before the
    first. Items YAML allows at the key's own indent (`- ` lines straight
    under it) go too, so a proposal written that way by hand still leaves
    the content hash alone.

    The bot writes `checked_by` as one line, which is dropped the same way,
    with any items under a bare `checked_by:` written by hand; on a card
    written on one line in flow style it adds `, checked_by: [...]` before
    the closing brace, and that is taken out of the line. A deck's
    tags are kept: `reviewed` in place of `unreviewed` is a change a
    learner sees."""
    lines = [line.decode("utf-8", errors="replace").rstrip("\r\n")
             for line in data.splitlines(keepends=True)]
    raw = data.splitlines(keepends=True)
    out: list[bytes] = []
    i = 0
    while i < len(lines):
        m = _PROPOSED_KEY.match(lines[i])
        checked = _CHECKED_KEY.match(lines[i]) if m is None else None
        if checked is not None and checked.group(2) is not None \
                and not checked.group(2).startswith("#"):
            # The one line the bot writes, its value on it; a flow list
            # carried on over the next lines by hand goes up to its `]`.
            value = checked.group(2)
            i += 1
            if value.startswith("[") and "]" not in value:
                while i < len(lines) and "]" not in lines[i]:
                    i += 1
                i = min(i + 1, len(lines))
            continue
        m = m or checked
        if m is None:
            out.append(_CHECKED_IN_FLOW.sub(b"", raw[i])
                       if b"checked_by" in raw[i] or b"verified" in raw[i]
                       or b"facet_checks" in raw[i]
                       else raw[i])
            i += 1
            continue
        indent = len(m.group(1))
        i += 1
        # The items: every line indented deeper than the key, or a `- `
        # item at the key's own indent, and blank lines between two of them.
        while i < len(lines):
            j = i
            while j < len(lines) and not lines[j].strip():
                j += 1
            if j == len(lines):
                break
            line = lines[j]
            depth = len(line) - len(line.lstrip(" "))
            item = line[depth:]
            same_indent_item = depth == indent and (
                item == "-" or item.startswith("- "))
            if depth <= indent and not same_indent_item:
                break
            i = j + 1
    return b"".join(out)


def _file_entry(path: Path, rep: vd.Report | None) -> dict:
    data = path.read_bytes()
    text = data.decode("utf-8", errors="replace")
    schema = _top(text, "schema")
    entry: dict = {
        "path": _rel(path),
        "size": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
        # The hash a learner's phone compares: proposals, checked_by,
        # verified and facet_checks left out (#444, #449, #519, ADR-0058).
        "content_sha256": hashlib.sha256(content_bytes(data)).hexdigest(),
        "schema": int(schema) if schema is not None and schema.isdigit() else 0,
        "kind": _top(text, "kind") or "vocab",
    }
    if _top(text, "part") == "core":
        entry["part"] = "core"
    if rep is not None and rep.native_code is not None:
        entry["native"] = rep.native_code
    if rep is not None and rep.listed_as is not None:
        entry["deck"] = rep.listed_as
    # What reviewers have proposed in the file and not yet agreed
    # (ADR-0038); learners never see it.
    if "proposed" in text:
        proposed = vd.proposal_count(path)
        if proposed:
            entry["proposed"] = proposed
    return entry


def _media_entries(directory: Path) -> list[dict]:
    """The recordings and images in a language's folders (#518, #523)."""
    entries = []
    for kind, (folder, ending) in vd.MEDIA.items():
        for p in sorted((directory / folder).glob(f"*{ending}")):
            data = p.read_bytes()
            entries.append({"path": _rel(p), "size": len(data),
                            "sha256": hashlib.sha256(data).hexdigest(), "kind": kind})
    return entries


def _own_scripts() -> dict[str, list[str]]:
    """Each language's scripts, from assets/languages.yaml."""
    raw = vd._load_raw(ROOT / "assets" / "languages.yaml")
    found: dict[str, list[str]] = {}
    if isinstance(raw, dict) and isinstance(raw.get("languages"), list):
        for entry in raw["languages"]:
            if isinstance(entry, dict) and vd._is_str(entry.get("code")) \
                    and isinstance(entry.get("scripts"), list):
                found[entry["code"]] = [
                    s for s in entry["scripts"] if vd._is_str(s)]
    return found


def _scripts_of(code: str, block: dict, scripts: dict[str, list[str]]) -> list[str]:
    """The scripts a language's decks are shown in: the one its language
    block names, then the others `assets/languages.yaml` lists for it, as
    Hindustani's Perso-Arabic."""
    found: list[str] = []
    if vd._is_str(block.get("script")):
        found.append(block["script"])
    for script in scripts.get(code, []):
        if script not in found:
            found.append(script)
    return found


def _font_entries(scripts: list[str], code: str = "") -> list[dict]:
    """The fonts of [scripts] that decks/fonts/ holds (ADR-0042), in the
    order of [scripts]. [code] is the language: LANGUAGE_FONTS swaps a
    script's font for the one its language draws it in, and FONT_ALIASES
    for the scripts that share another's file. Every language ends with the
    Latin font (COMPANION_FONT)."""
    entries = []
    seen = set()
    wanted = [LANGUAGE_FONTS.get((code, s), FONT_ALIASES.get(s, s))
              for s in scripts]
    if code and COMPANION_FONT not in wanted:
        wanted.append(COMPANION_FONT)
    for script in wanted:
        if script not in FONTS or script in seen:
            continue
        seen.add(script)
        family, name = FONTS[script]
        path = FONTS_DIR / script / name
        if not path.is_file():
            continue
        data = path.read_bytes()
        entries.append({"path": _rel(path), "size": len(data),
                        "sha256": hashlib.sha256(data).hexdigest(),
                        "script": script, "family": family})
    return entries


def _language_block(files: list[Path]) -> dict:
    """The language block of the first deck that has one."""
    for p in files:
        raw = vd._load_raw(p)
        if isinstance(raw, dict) and isinstance(raw.get("language"), dict):
            return raw["language"]
    return {}


def _gate(entry: dict, kind: str, hand: str | None) -> None:
    """Writes `min_app` on [entry]: the release that reads its kind
    (MIN_APP_KINDS), or a newer one decks/min_app.json asks for by hand."""
    auto = MIN_APP_KINDS.get(kind)
    versions = [v for v in (auto, hand) if v is not None]
    if versions:
        entry["min_app"] = max(versions, key=lambda v: tuple(int(x) for x in v.split(".")))


def _gate_fields(entry: dict, rep: vd.Report | None) -> None:
    """Raises `min_app` on [entry] to the release that reads the newest card
    field its file uses (`vd.CARD_FIELD_MIN_APP`): a released app refuses a
    card field it does not know, so the file waits for the app that does
    (ADR-0052). Nothing is written for a file with none, or by hand."""
    if rep is None or not rep.new_fields:
        return
    versions = [vd.CARD_FIELD_MIN_APP[f] for f in rep.new_fields
                if f in vd.CARD_FIELD_MIN_APP]
    if entry.get("min_app"):
        versions.append(entry["min_app"])
    if versions:
        entry["min_app"] = max(versions, key=lambda v: tuple(int(x) for x in v.split(".")))


def _gate_layers(entries: list[dict]) -> None:
    """Gives each layer the `min_app` of the core of its deck: the app skips a
    core it is too old for but would still download a layer alone, so a layer
    is never listed for an app that cannot read its core (ADR-0052). Keeps a
    newer gate the layer has itself."""
    def newest(versions: list[str]) -> str:
        return max(versions, key=lambda v: tuple(int(x) for x in v.split(".")))

    cores: dict[str, str] = {}
    for e in entries:
        if e.get("part") == "core" and e.get("deck") and e.get("min_app"):
            cores[e["deck"]] = newest([cores[e["deck"]], e["min_app"]]) \
                if e["deck"] in cores else e["min_app"]
    for e in entries:
        if e.get("part") != "core" and e.get("native") and e.get("deck") in cores:
            e["min_app"] = newest([v for v in (e.get("min_app"), cores[e["deck"]]) if v])


def _sections() -> dict:
    """decks/sections.yaml read for the genres' default section and weave,
    or {} when it is not there."""
    raw = vd._load_raw(ROOT / "decks" / "sections.yaml")
    genres = {}
    if isinstance(raw, dict) and isinstance(raw.get("genres"), list):
        for g in raw["genres"]:
            if isinstance(g, dict) and vd._is_str(g.get("id")):
                genres[g["id"]] = g
    return genres


def _shelf_entry(entry: dict, rep: vd.Report, path: Path, genres: dict) -> dict:
    """A deck file with a `genre` as `shelves` lists it: its `files` entry,
    and the genre, level, hidden flag, profession, section, weave, title and
    card count the app searches by before it has the file."""
    raw = vd._load_raw_view(path)
    raw = raw if isinstance(raw, dict) else {}
    genre = genres.get(rep.genre, {})
    shelf = dict(entry)
    shelf["genre"] = rep.genre
    shelf["hidden"] = rep.hidden
    if rep.level is not None:
        shelf["level"] = rep.level
    if rep.professional is not None:
        shelf["professional"] = rep.professional
    shelf["section"] = rep.section or genre.get("section") or "path"
    weave = rep.weave
    if weave is None:
        weave = genre.get("weave") if isinstance(genre.get("weave"), bool) else False
    shelf["weave"] = weave
    if vd._is_str(raw.get("name")):
        shelf["title"] = raw["name"]
    members = raw.get("cards") if raw.get("cards") is not None else raw.get("passages")
    shelf["cards"] = len(members) if isinstance(members, (list, dict)) else 0
    if rep.listed_as is not None:
        shelf["core"] = rep.listed_as
    return shelf


def _shared_media() -> list[dict]:
    """The creator images (`decks/creators/images/`) and the work images
    (`decks/recommendations/images/`), one entry each; a work image carries
    `min_app` (MIN_APP_WORK_IMAGES)."""
    entries = []
    for media, work in ((SHARED_MEDIA, False), (SHARED_MEDIA_WORKS, True)):
        folder = ROOT / media
        if not folder.is_dir():
            continue
        for p in sorted(folder.iterdir()):
            if p.suffix not in (".jpg", ".png", ".webp") or not p.is_file():
                continue
            data = p.read_bytes()
            entry = {"path": _rel(p), "size": len(data),
                     "sha256": hashlib.sha256(data).hexdigest(), "kind": "image",
                     "language": p.stem.split("-")[0]}
            if work:
                entry["min_app"] = MIN_APP_WORK_IMAGES
            entries.append(entry)
    return entries


def build(reports: list[vd.Report] | None = None,
          strict_released: bool | None = None) -> dict:
    """The index of the repository's decks/, from [reports] when the
    validator has them, else from validating every file here."""
    langs = sorted(p for p in DECKS.iterdir()
                   if p.is_dir() and p.name not in HIDDEN | {FONTS_DIR.name} | SHARED_FOLDERS)
    paths = [p for d in langs for p in vd._yaml_files(d)]
    if reports is None:
        reports = vd.validate_many(paths)
    by_path = {rep.path.resolve(): rep for rep in reports}
    missing = [p for p in paths if p.resolve() not in by_path]
    if missing:
        reports = reports + [vd.validate(p) for p in missing]
        by_path.update({rep.path.resolve(): rep for rep in reports})
    ctx = vd._context(reports)
    own = _own_names()
    own_scripts = _own_scripts()
    min_languages, min_files = load_min_app()
    listed_files: set[str] = set()
    shared = []
    sections = _sections()
    for pattern in SHARED:
        for shared_path in sorted(ROOT.glob(pattern)):
            if not shared_path.is_file():
                continue
            rel = _rel(shared_path)
            shared_entry = _file_entry(shared_path, None)
            _gate(shared_entry, shared_entry["kind"], min_files.get(rel))
            shared.append(shared_entry)
            listed_files.add(rel)
    shared_media = _shared_media()
    out = []
    for d in langs:
        code = d.name
        files = vd._yaml_files(d)
        if not files:
            continue
        lang = ctx.lang(code)
        block = _language_block(files)
        entries = [_file_entry(p, by_path.get(p.resolve())) for p in files]
        # The resources file (#832) is no deck: listed apart, below.
        resources = [e for e in entries if e["kind"] == "resources"]
        files = [p for p, e in zip(files, entries) if e["kind"] != "resources"]
        entries = [e for e in entries if e["kind"] != "resources"]
        # The situations file (#724) is listed apart too, under its own key:
        # the released app has no case for `kind: situations` and would show
        # the entry as a broken deck. The app that knows it reads the key
        # and fetches the file with the decks.
        situations = [e for e in entries if e["kind"] == "situations"]
        files = [p for p, e in zip(files, entries) if e["kind"] != "situations"]
        entries = [e for e in entries if e["kind"] != "situations"]
        # The topics file (D6) is listed apart too, for the same reason: its
        # kind is unknown to the released app.
        topics = [e for e in entries if e["kind"] == "topics"]
        files = [p for p, e in zip(files, entries) if e["kind"] != "topics"]
        entries = [e for e in entries if e["kind"] != "topics"]
        # A deck with a `genre` is listed apart from `files` (D9), hidden or
        # not, so a release that reads `files` never sees it. Its entry is a
        # files entry plus what the app needs before it downloads the file.
        shelves = []
        for p, e in zip(files, entries):
            rep = by_path.get(p.resolve())
            if rep is not None and rep.genre is not None:
                shelves.append(_shelf_entry(e, rep, p, sections))
        shelved = {e["path"] for e in shelves}
        files = [p for p, e in zip(files, entries) if e["path"] not in shelved]
        entries = [e for e in entries if e["path"] not in shelved]
        # The phonetic rules are for tools/derive_phonetic.py alone: not
        # listed, not fetched, not in the size.
        files = [p for p, e in zip(files, entries) if e["kind"] != "phonetics"]
        entries = [e for e in entries if e["kind"] != "phonetics"]
        # The character gating file (#1227) is the validator's alone, like
        # the phonetic rules: not listed, not fetched, not in the size.
        files = [p for p, e in zip(files, entries) if e["kind"] != "gating"]
        entries = [e for e in entries if e["kind"] != "gating"]
        # A course's sentence answers (Plan-Sentence-Building) are listed
        # under `shared` (SHARED), not here: a released app would show the
        # entry as a broken deck.
        files = [p for p, e in zip(files, entries) if e["kind"] != "sentence-answers"]
        entries = [e for e in entries if e["kind"] != "sentence-answers"]
        guides = [e for p, e in zip(files, entries) if _other_script_guide(p, e)]
        entries = [e for e in entries if e not in guides]
        # A course with a path but no written deck is not offered: the
        # app would list it empty. It appears once its first deck lands.
        if all(e["kind"] in NOT_DECKS for e in entries + guides + situations + topics):
            continue
        natives = lang.natives()
        path_rep = lang.path()
        plan = path_rep.plan if path_rep is not None else None
        language: dict = {
            "code": code,
            "name": block.get("name") if vd._is_str(block.get("name")) else code,
        }
        if code in own:
            language["own_name"] = own[code]
        if vd._is_str(block.get("icon")):
            language["icon"] = block["icon"]
        if vd._is_str(block.get("script")):
            language["script"] = block["script"]
        language["script_decks"] = bool(plan and plan.alphabet)
        if code in min_languages:
            language["min_app"] = min_languages[code]
        language["natives"] = [{"code": n, "name": lang.native_name(n)} for n in natives]
        media = _media_entries(d)
        # A hidden deck is fetched on demand, so it is in no size.
        visible = [e for e in shelves if not e["hidden"]]
        language["size"] = sum(e["size"] for e in
                               entries + guides + situations + media + visible + topics)
        if plan is not None:
            language["path"] = [core for u in plan.units for core in u.decks]
            units = []
            for u in plan.units:
                unit: dict = {"decks": list(u.decks)}
                if u.planned is not None:
                    unit["planned"] = True
                if u.words is not None:
                    unit["words"] = u.words
                if u.milestone is not None:
                    unit["milestone"] = u.milestone
                if u.grammar:
                    unit["grammar"] = list(u.grammar)
                has = {}
                for n in natives:
                    decks = lang.decks(n)
                    if any(lang.deck_for(n, core) in decks for core in u.decks):
                        has[n] = vd._unit_words(lang, u, plan, decks, n)
                if has:
                    unit["has"] = has
                units.append(unit)
            language["units"] = units
        for e in entries + guides + situations + shelves + topics:
            listed_files.add(e["path"])
        for e in entries + guides + situations:
            if e["path"] in min_files:
                e["min_app"] = min_files[e["path"]]
        for e in shelves:
            _gate(e, "shelves", min_files.get(e["path"]))
        for e in topics:
            _gate(e, "topics", min_files.get(e["path"]))
        # A file that uses a card field the released app refuses waits for the
        # app that reads it, with no line in min_app.json (ADR-0052).
        for e in entries + guides + situations + shelves:
            _gate_fields(e, by_path.get((ROOT / e["path"]).resolve()))
        _gate_layers(entries + guides + situations + shelves)
        language["files"] = entries
        if guides:
            language["script_guides"] = guides
        if situations:
            language["situations"] = situations
        if shelves:
            language["shelves"] = shelves
        if topics:
            language["topics"] = topics
        if media:
            language["media"] = media
        # Apart from `files` and from the size: the released app reads only
        # those, and passes this by (ADR-0042).
        fonts = _font_entries(_scripts_of(code, block, own_scripts), code)
        if fonts:
            language["fonts"] = fonts
        # Apart from `files` and from the size too: the released app passes
        # an unknown key by, and the app that knows it fetches the file
        # alone, when a sheet wants it (#832).
        if resources:
            language["resources"] = resources
        out.append(language)
    problems = check_min_app(min_languages, min_files,
                             {lang["code"] for lang in out}, listed_files)
    if strict_released is None:
        strict_released = bool(os.environ.get("FLUENOUGH_STRICT_RELEASED"))
    if not problems:
        # Only the gates written by hand: the keys that gate themselves
        # (MIN_APP_KINDS) are new files no release ships.
        problems, warnings = check_released(min_languages, min_files,
                                            strict=strict_released)
        for warning in warnings:
            print(f"warning: {warning}", file=sys.stderr)
    if problems:
        raise MinAppError("; ".join(problems))
    index = {
        "version": INDEX_VERSION,
        "schema": vd.SCHEMA,
        "bundled": sorted(BUNDLED),
    }
    if shared:
        index["shared"] = shared
    if shared_media:
        index["shared_media"] = shared_media
    index["languages"] = out
    return index


def render(index: dict) -> str:
    """[index] as the file holds it: stable, one file to a line, so that a
    change to one deck is a one-line diff."""
    def dump(value: object) -> str:
        return json.dumps(value, ensure_ascii=False, sort_keys=True,
                          separators=(", ", ": "))

    lines = ["{"]
    lines.append(f'  "version": {index["version"]},')
    lines.append(f'  "schema": {index["schema"]},')
    lines.append(f'  "bundled": {dump(index["bundled"])},')
    for key in ("shared", "shared_media"):
        shared = index.get(key, [])
        if shared:
            lines.append(f'  "{key}": [')
            for j, f in enumerate(shared):
                lines.append(f"    {dump(f)}{',' if j < len(shared) - 1 else ''}")
            lines.append("  ],")
    lines.append('  "languages": [')
    for i, language in enumerate(index["languages"]):
        lines.append("    {")
        lists = ("files", "script_guides", "situations", "shelves", "topics", "media",
                 "fonts", "resources")
        keys = [k for k in language if k not in ("units", *lists)]
        for k in keys:
            lines.append(f'      "{k}": {dump(language[k])},')
        if "units" in language:
            lines.append('      "units": [')
            units = language["units"]
            for j, unit in enumerate(units):
                lines.append(f"        {dump(unit)}{',' if j < len(units) - 1 else ''}")
            lines.append("      ],")
        present = [k for k in lists if k in language]
        for key in present:
            last = key == present[-1]
            lines.append(f'      "{key}": [')
            files = language[key]
            for j, f in enumerate(files):
                lines.append(f"        {dump(f)}{',' if j < len(files) - 1 else ''}")
            lines.append("      ]" + ("" if last else ","))
        lines.append("    }" + ("," if i < len(index["languages"]) - 1 else ""))
    lines.append("  ]")
    lines.append("}")
    return "\n".join(lines) + "\n"


def stale(reports: list[vd.Report] | None = None) -> list[str]:
    """What is wrong with decks/index.json, if anything: missing, or not
    what this tool would write now."""
    try:
        wanted = render(build(reports))
    except MinAppError as e:
        return [str(e)]
    if not INDEX.exists():
        return [f"{_rel(INDEX)} is missing; run python3 tools/deck_index.py"]
    if INDEX.read_text(encoding="utf-8") != wanted:
        return [f"{_rel(INDEX)} is out of date; run python3 tools/deck_index.py "
                f"and commit it"]
    return []


def language_count(index: dict) -> int:
    """How many of the index's languages are real languages."""
    n = 0
    for lang in index.get("languages", []):
        script = lang.get("script")
        if script is not None:
            notation = script in NOTATION_SCRIPTS
        else:
            notation = lang.get("code") in NOTATION_CODES
        n += not notation
    return n


def update_badge(index: dict) -> bool:
    """Rewrite the README's languages badge to the index's count. True when
    it changed; False, silently, when README.md or the badge is missing or
    already right."""
    if not README.is_file():
        return False
    with README.open(encoding="utf-8", newline="") as f:
        text = f.read()
    count = str(language_count(index))
    new = _BADGE.sub(lambda m: m.group(1) + count + m.group(2) + count + m.group(3),
                     text, count=1)
    if new == text:
        return False
    with README.open("w", encoding="utf-8", newline="") as f:
        f.write(new)
    return True


def main(argv: list[str]) -> int:
    args = argv[1:]
    if "--strict-released" in args:
        args.remove("--strict-released")
        os.environ["FLUENOUGH_STRICT_RELEASED"] = "1"
    if args not in ([], ["--check"]):
        print("usage: deck_index.py [--check] [--strict-released]", file=sys.stderr)
        return 2
    if not DECKS.is_dir():
        print(f"error: {DECKS} does not exist", file=sys.stderr)
        return 2
    if args == ["--check"]:
        problems = stale()
        for problem in problems:
            print(f"error: {problem}")
        return 1 if problems else 0
    try:
        index = build()
    except MinAppError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1
    INDEX.write_text(render(index), encoding="utf-8")
    print(f"wrote {_rel(INDEX)}")
    if update_badge(index):
        print(f"updated the languages badge in {_rel(README)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
