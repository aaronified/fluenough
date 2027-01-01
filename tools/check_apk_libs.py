#!/usr/bin/env python3
"""Fail if a release APK's native libraries are not for ARM alone.

Usage:
    python3 tools/check_apk_libs.py build/app/outputs/flutter-apk/app-release.apk

Exit status: 0 when the APK's lib/ holds arm64-v8a and armeabi-v7a and
nothing else, and each of the two holds libflutter.so and libapp.so; 1 when
it holds a library for another kind of processor, lacks one of the two, or
one of the two lacks Flutter's engine or the app's own code; 2 if the
arguments are wrong or the file cannot be read.

The release APK is one file for ARM phones, 64-bit and 32-bit (owner,
2027-01-01; wiki Plan-Refactor). tools/brand_android.py leaves the other
kinds out of a release build, but a new plugin or a Flutter upgrade could
bring one back, or drop one of the two, without any test noticing: the
Android project is generated at build time. So the release workflow runs
this on the built APK before it publishes anything.

A folder for a kind is not enough. The plugins' libraries (ONNX Runtime,
libdartjni) are packed for every kind Gradle's abiFilters allow, whatever
Flutter was asked to build, while libflutter.so and libapp.so are added only
for the kinds in --target-platform. So an APK built without android-arm
still has lib/armeabi-v7a/, holding plugin libraries alone, and would not
start on a 32-bit phone. The check therefore asks for those two files by
name in each kind.

It also prints each library with its size and whether it is stored or
compressed, and the APK's size, so a release's log says what was shipped.
The libraries are meant to stay stored (owner, 2027-01-01: "Don't compress
if that means longer install"); that is printed, not enforced.

Requires only the Python standard library.
"""

from __future__ import annotations

import sys
import zipfile
from pathlib import Path

# The kinds of processor the release APK is built for.
WANTED = ("arm64-v8a", "armeabi-v7a")

# What every wanted kind must hold for the app to start: Flutter's engine and
# the app's compiled Dart code. Plugin libraries alone do not show that
# Flutter built for that kind.
REQUIRED = ("libflutter.so", "libapp.so")


def libraries(apk: zipfile.ZipFile) -> list[zipfile.ZipInfo]:
    """The APK's entries under lib/, folders themselves left out."""
    return [
        info
        for info in apk.infolist()
        if info.filename.startswith("lib/") and not info.is_dir()
    ]


def kind(name: str) -> str:
    """The processor kind an entry under lib/ is for: lib/<kind>/<file>."""
    parts = name.split("/")
    return parts[1] if len(parts) > 2 else ""


def check(names: list[str]) -> list[str]:
    """The errors for an APK with these entries under lib/; empty when it
    holds the wanted kinds and nothing else, and each wanted kind holds
    Flutter's engine and the app's code."""
    errors = []
    found = {kind(name) for name in names}
    for name in names:
        if kind(name) not in WANTED:
            errors.append(
                f"{name} is not for {' or '.join(WANTED)}: the release APK "
                "must hold ARM libraries only (tools/brand_android.py, "
                "RELEASE_LEFT_OUT)."
            )
    for wanted in WANTED:
        if wanted not in found:
            errors.append(
                f"The APK has no lib/{wanted}/ libraries, so it would not "
                "run on those phones."
            )
            continue
        for required in REQUIRED:
            path = f"lib/{wanted}/{required}"
            if path not in names:
                errors.append(
                    f"The APK has no {path}, so it would not start on "
                    f"{wanted} phones. Check the release build's "
                    "--target-platform."
                )
    return errors


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__.strip().split("\n\n")[1], file=sys.stderr)
        return 2
    path = Path(argv[1])
    try:
        with zipfile.ZipFile(path) as apk:
            found = libraries(apk)
        size = path.stat().st_size
    except (OSError, zipfile.BadZipFile) as error:
        print(f"Cannot read {path}: {error}", file=sys.stderr)
        return 2
    for info in sorted(found, key=lambda i: i.filename):
        packed = "stored" if info.compress_type == zipfile.ZIP_STORED else "compressed"
        print(f"{info.compress_size:>12,}  {packed:<10}  {info.filename}")
    print(f"{size:>12,}  {path.name} ({size / 1_000_000:.1f} MB)")
    errors = check([info.filename for info in found])
    for error in errors:
        # A GitHub Actions annotation; plain text anywhere else.
        print(f"::error::{error}")
    if errors:
        return 1
    print(f"The APK's libraries are for {' and '.join(WANTED)} only.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
