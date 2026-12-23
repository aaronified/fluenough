#!/usr/bin/env python3
"""Check the interface translations, lib/l10n/app_*.arb, against the English.

Usage:
    python3 tools/check_arb.py [lib/l10n]    # 0 ok, 1 errors, 2 bad args

app_en.arb is the template (ADR-0006). Every file must parse, as JSON and each
message as ICU. A translation may hold no key the English lacks, and must keep
each message's placeholders and its plural and select cases. In Hindi, Bengali
and Gujarati 0 takes a plural's "one" form, so a `=1` or `one` branch that
writes the digit 1 needs a `=0` branch beside it, or nothing found would read
"1".

A key a translation has not got yet is not an error, as the app then shows the
English. It is printed, so that it is seen.

Requires only Python 3.11+, like the other checks, so it needs no Flutter
toolchain.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

TEMPLATE = "app_en.arb"

# The languages in which CLDR puts 0 in the "one" category.
ZERO_IS_ONE = ("hi", "bn", "gu")

# A 1 standing alone, in Western digits or the script's own.
LONE_ONE = re.compile(r"(?<![\d.,])[1१১૧](?![.,]?\d)")

# A parsed message is a list of nodes: ("text", "..."), ("arg", name), or
# (kind, name, {case: nodes}) where kind is "plural" or "select".
Node = tuple


def _parse_message(text: str, at: int) -> tuple[list[Node], int]:
    nodes: list[Node] = []
    plain = ""
    while at < len(text) and text[at] != "}":
        if text[at] != "{":
            plain += text[at]
            at += 1
            continue
        if plain:
            nodes.append(("text", plain))
            plain = ""
        node, at = _parse_argument(text, at)
        nodes.append(node)
    if plain:
        nodes.append(("text", plain))
    return nodes, at


def _parse_argument(text: str, at: int) -> tuple[Node, int]:
    end = at + 1
    while end < len(text) and text[end] not in ",}":
        end += 1
    if end >= len(text):
        raise ValueError("unclosed {")
    name = text[at + 1 : end].strip()
    if not re.fullmatch(r"\w+", name):
        raise ValueError(f"bad placeholder name {name!r}")
    if text[end] == "}":
        return ("arg", name), end + 1

    comma = text.find(",", end + 1)
    kind = text[end + 1 : comma].strip() if comma >= 0 else ""
    if kind not in ("plural", "select"):
        raise ValueError(f"{{{name}}} is neither a plural nor a select")
    at = comma + 1
    cases: dict[str, list[Node]] = {}
    while True:
        while at < len(text) and text[at].isspace():
            at += 1
        if at >= len(text):
            raise ValueError(f"unclosed {kind} {{{name}}}")
        if text[at] == "}":
            return (kind, name, cases), at + 1
        brace = text.find("{", at)
        if brace < 0:
            raise ValueError(f"a case of {{{name}}} has no body")
        case = text[at:brace].strip()
        body, at = _parse_message(text, brace + 1)
        if at >= len(text):
            raise ValueError(f"unclosed case {case!r} of {{{name}}}")
        cases[case] = body
        at += 1


def parse(message: str) -> list[Node]:
    """The nodes of an ICU message. Raises ValueError where it is not one."""
    nodes, end = _parse_message(message, 0)
    if end != len(message):
        raise ValueError("a } with no {")
    return nodes


def placeholders(nodes: list[Node]) -> set[str]:
    """Every placeholder named anywhere in [nodes]."""
    found: set[str] = set()
    for node in nodes:
        if node[0] == "arg":
            found.add(node[1])
        elif node[0] != "text":
            found.add(node[1])
            for body in node[2].values():
                found |= placeholders(body)
    return found


def blocks(nodes: list[Node]) -> list[Node]:
    """Every plural and select in [nodes], nested ones included."""
    found: list[Node] = []
    for node in nodes:
        if node[0] in ("plural", "select"):
            found.append(node)
            for body in node[2].values():
                found += blocks(body)
    return found


def written(nodes: list[Node]) -> str:
    """The text [nodes] can put on screen, with placeholders left as names."""
    out = ""
    for node in nodes:
        if node[0] == "text":
            out += node[1]
        elif node[0] == "arg":
            out += "{" + node[1] + "}"
        else:
            out += " ".join(written(body) for body in node[2].values())
    return out


def compare(code: str, english: list[Node], translated: list[Node]) -> list[str]:
    """What [translated], in the language [code], has wrong beside [english]."""
    errors: list[str] = []
    wanted, got = placeholders(english), placeholders(translated)
    if wanted != got:
        errors.append(
            f"placeholders differ: English {sorted(wanted)}, "
            f"here {sorted(got)}"
        )

    theirs: dict[tuple[str, str], list[dict]] = {}
    for kind, name, cases in blocks(translated):
        theirs.setdefault((kind, name), []).append(cases)

    for kind, name, cases in blocks(english):
        found = theirs.get((kind, name))
        if found is None:
            errors.append(f"the {kind} on {{{name}}} is gone")
            continue
        for block in found:
            lost = sorted(set(cases) - set(block))
            if lost:
                errors.append(f"{kind} {{{name}}} lost case {', '.join(lost)}")
            if kind == "select":
                extra = sorted(set(block) - set(cases))
                if extra:
                    errors.append(
                        f"select {{{name}}} adds case {', '.join(extra)}"
                    )
            if "other" in cases and "other" in block:
                dropped = placeholders(cases["other"]) - placeholders(
                    block["other"]
                )
                if dropped:
                    errors.append(
                        f"{kind} {{{name}}} other case dropped "
                        f"{', '.join(sorted(dropped))}"
                    )

    if code in ZERO_IS_ONE:
        for (kind, name), found in theirs.items():
            if kind != "plural":
                continue
            for block in found:
                if "=0" in block:
                    continue
                for case in ("=1", "one"):
                    if case in block and LONE_ONE.search(written(block[case])):
                        errors.append(
                            f"plural {{{name}}} {case} case writes 1, which "
                            f"this language also shows for 0; write "
                            f"{{{name}}} or add a =0 case"
                        )
    return errors


def load(path: Path) -> dict[str, object]:
    """The messages of one ARB file, without the @ entries."""
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("not a JSON object")
    return {k: v for k, v in data.items() if not k.startswith("@")}


def parse_file(path: Path, errors: list[str]) -> dict[str, list[Node]]:
    """Each message of [path] parsed; what does not parse goes to [errors]."""
    try:
        messages = load(path)
    except (OSError, ValueError) as error:
        errors.append(f"{path.name}: does not parse: {error}")
        return {}
    parsed: dict[str, list[Node]] = {}
    for key, value in messages.items():
        if not isinstance(value, str) or not value.strip():
            errors.append(f"{path.name} {key}: not a message")
            continue
        try:
            parsed[key] = parse(value)
        except ValueError as error:
            errors.append(f"{path.name} {key}: {error}")
    return parsed


def main(argv: list[str]) -> int:
    default = Path(__file__).resolve().parent.parent / "lib" / "l10n"
    directory = Path(argv[1]) if len(argv) > 1 else default
    template = directory / TEMPLATE
    if len(argv) > 2 or not template.is_file():
        print(f"error: no {TEMPLATE} in {directory}", file=sys.stderr)
        return 2

    errors: list[str] = []
    english = parse_file(template, errors)
    try:
        english_keys = list(load(template))
    except (OSError, ValueError):
        english_keys = []

    files = sorted(directory.glob("app_*.arb"))
    missing = 0
    for path in files:
        if path.name == TEMPLATE or not english_keys:
            continue
        # app_hi.arb and app_bn_IN.arb are Hindi and Bengali.
        code = path.stem.removeprefix("app_").split("_")[0]
        translated = parse_file(path, errors)
        try:
            keys = set(load(path))
        except (OSError, ValueError):
            continue
        for key in sorted(keys - set(english_keys)):
            errors.append(f"{path.name} {key}: the English has no such key")
        for key in english_keys:
            if key not in keys:
                print(f"missing {path.name} {key} (shows the English)")
                missing += 1
            elif key in english and key in translated:
                errors += [
                    f"{path.name} {key}: {message}"
                    for message in compare(code, english[key], translated[key])
                ]

    for error in errors:
        print(f"ERROR {error}")
    print(
        f"check_arb: {len(files)} file(s), {len(errors)} error(s), "
        f"{missing} key(s) not translated"
    )
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
