#!/usr/bin/env python3
"""Tests for the interface translations' check, tools/check_arb.py."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

CHECKER = Path(__file__).resolve().parent / "check_arb.py"

ENGLISH = {
    "@@locale": "en",
    "hello": "Hello {name}",
    "@hello": {"placeholders": {"name": {"type": "String"}}},
    "cards": "{count, plural, =1{1 card} other{{count} cards}}",
    "named": "{code, select, bn{Bengali} ta{Tamil} other{{name}}}",
    "plain": "The learner's settings",
}

TAMIL = {
    "@@locale": "ta",
    "hello": "வணக்கம் {name}",
    "cards": "{count, plural, =1{1 அட்டை} other{{count} அட்டைகள்}}",
    "named": "{code, select, bn{வங்காளம்} ta{தமிழ்} other{{name}}}",
    "plain": "அமைப்புகள்",
}

HINDI = {
    "@@locale": "hi",
    "hello": "नमस्ते {name}",
    "cards": "{count, plural, =1{{count} कार्ड} other{{count} कार्ड}}",
    "named": "{code, select, bn{बंगाली} ta{तमिल} other{{name}}}",
    "plain": "सेटिंग",
}


class CheckArb(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.tmp, True)
        self.write("en", ENGLISH)

    def write(self, code: str, messages: dict) -> None:
        (self.tmp / f"app_{code}.arb").write_text(
            json.dumps(messages, ensure_ascii=False), encoding="utf-8"
        )

    def check(self) -> subprocess.CompletedProcess:
        return subprocess.run(
            [sys.executable, str(CHECKER), str(self.tmp)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )

    def assert_passes(self) -> str:
        result = self.check()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return result.stdout

    def assert_fails(self, *words: str) -> None:
        result = self.check()
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        for word in words:
            self.assertIn(word, result.stdout)

    def test_full_translations_pass(self) -> None:
        self.write("ta", TAMIL)
        self.write("hi", HINDI)
        self.assertIn("0 key(s) not translated", self.assert_passes())

    def test_a_missing_key_is_printed_and_passes(self) -> None:
        self.write("ta", {k: v for k, v in TAMIL.items() if k != "plain"})
        self.assertIn("missing app_ta.arb plain", self.assert_passes())

    def test_a_key_english_lacks_fails(self) -> None:
        self.write("ta", {**TAMIL, "extra": "மேலும்"})
        self.assert_fails("app_ta.arb extra")

    def test_a_lost_placeholder_fails(self) -> None:
        self.write("ta", {**TAMIL, "hello": "வணக்கம்"})
        self.assert_fails("app_ta.arb hello", "placeholders differ")

    def test_a_renamed_placeholder_fails(self) -> None:
        self.write("ta", {**TAMIL, "hello": "வணக்கம் {பெயர்}"})
        self.assert_fails("app_ta.arb hello")

    def test_a_lost_plural_case_fails(self) -> None:
        self.write("ta", {**TAMIL, "cards": "{count, plural, other{{count}}}"})
        self.assert_fails("app_ta.arb cards", "lost case =1")

    def test_a_plural_turned_into_text_fails(self) -> None:
        self.write("ta", {**TAMIL, "cards": "{count} அட்டைகள்"})
        self.assert_fails("app_ta.arb cards", "is gone")

    def test_a_lost_select_case_fails(self) -> None:
        self.write(
            "ta",
            {**TAMIL, "named": "{code, select, bn{வங்காளம்} other{{name}}}"},
        )
        self.assert_fails("app_ta.arb named", "lost case ta")

    def test_an_other_case_that_drops_its_placeholder_fails(self) -> None:
        self.write(
            "ta",
            {
                **TAMIL,
                "cards": "{count, plural, =1{{count}} other{அட்டைகள்}}",
            },
        )
        self.assert_fails("app_ta.arb cards", "other case dropped count")

    def test_a_literal_one_fails_where_zero_reads_as_one(self) -> None:
        for code in ("hi", "bn", "gu"):
            for case, digit in (("=1", "1"), ("one", "1"), ("=1", "১")):
                with self.subTest(code=code, case=case, digit=digit):
                    cards = (
                        "{count, plural, =1{{count}} "
                        if case == "one"
                        else "{count, plural, "
                    )
                    cards += f"{case}{{{digit} x}} other{{{{count}} x}}}}"
                    self.write(code, {**HINDI, "cards": cards})
                    self.assert_fails(f"app_{code}.arb cards", "writes 1")
                    (self.tmp / f"app_{code}.arb").unlink()

    def test_a_literal_one_passes_beside_a_zero_case(self) -> None:
        cards = "{count, plural, =0{0 x} =1{1 x} other{{count} x}}"
        self.write("hi", {**HINDI, "cards": cards})
        self.assert_passes()

    def test_a_longer_number_is_not_a_literal_one(self) -> None:
        cards = "{count, plural, =1{{count} 10 x 1.5} other{{count} x}}"
        self.write("hi", {**HINDI, "cards": cards})
        self.assert_passes()

    def test_broken_json_fails(self) -> None:
        (self.tmp / "app_ta.arb").write_text('{"hello": ', encoding="utf-8")
        self.assert_fails("app_ta.arb: does not parse")

    def test_broken_icu_fails(self) -> None:
        self.write("ta", {**TAMIL, "hello": "வணக்கம் {name"})
        self.assert_fails("app_ta.arb hello")

    def test_broken_english_fails(self) -> None:
        self.write("en", {**ENGLISH, "hello": "Hello {name}}"})
        self.assert_fails("app_en.arb hello")

    def test_no_english_file_is_a_usage_error(self) -> None:
        (self.tmp / "app_en.arb").unlink()
        self.assertEqual(self.check().returncode, 2)


if __name__ == "__main__":
    unittest.main()
