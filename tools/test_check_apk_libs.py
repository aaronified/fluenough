"""Tests for check_apk_libs.py: the release APK holds ARM libraries only."""

from __future__ import annotations

import contextlib
import io
import tempfile
import unittest
import zipfile
from pathlib import Path

import check_apk_libs as cal

ARM = [
    "lib/arm64-v8a/libapp.so",
    "lib/arm64-v8a/libflutter.so",
    "lib/armeabi-v7a/libapp.so",
    "lib/armeabi-v7a/libflutter.so",
]


class CheckTest(unittest.TestCase):
    def test_both_arm_kinds_and_nothing_else_pass(self) -> None:
        self.assertEqual(cal.check(ARM), [])

    def test_a_library_of_another_kind_is_an_error_naming_it(self) -> None:
        # One a plugin brought, though Flutter's own are left out.
        errors = cal.check(ARM + ["lib/x86_64/libonnxruntime.so"])
        self.assertEqual(len(errors), 1)
        self.assertIn("lib/x86_64/libonnxruntime.so", errors[0])

    def test_a_missing_arm_kind_is_an_error_naming_it(self) -> None:
        errors = cal.check([n for n in ARM if "armeabi-v7a" not in n])
        self.assertEqual(len(errors), 1)
        self.assertIn("lib/armeabi-v7a/", errors[0])
        self.assertEqual(len(cal.check([])), 2)

    def test_a_kind_holding_only_plugin_libraries_is_an_error_naming_each_missing_file(
        self,
    ) -> None:
        # What a build without android-arm packs: the plugins' libraries
        # fill the folder, Flutter's engine and the app's code are absent.
        names = [n for n in ARM if "armeabi-v7a" not in n] + [
            "lib/arm64-v8a/libonnxruntime.so",
            "lib/armeabi-v7a/libonnxruntime.so",
        ]
        errors = cal.check(names)
        self.assertEqual(len(errors), 2)
        self.assertTrue(any("lib/armeabi-v7a/libflutter.so" in e for e in errors))
        self.assertTrue(any("lib/armeabi-v7a/libapp.so" in e for e in errors))
        self.assertFalse(any("arm64-v8a/lib" in e for e in errors))

    def test_one_missing_required_file_is_one_error(self) -> None:
        errors = cal.check([n for n in ARM if n != "lib/arm64-v8a/libapp.so"])
        self.assertEqual(len(errors), 1)
        self.assertIn("lib/arm64-v8a/libapp.so", errors[0])


class MainTest(unittest.TestCase):
    def run_on(self, names: list[str]) -> tuple[int, str]:
        with tempfile.TemporaryDirectory() as folder:
            apk = Path(folder) / "app-release.apk"
            with zipfile.ZipFile(apk, "w", zipfile.ZIP_STORED) as z:
                for name in names:
                    z.writestr(name, b"x" * 10)
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                status = cal.main(["check_apk_libs.py", str(apk)])
        return status, out.getvalue()

    def test_an_arm_apk_passes_and_files_outside_lib_are_not_read_as_libraries(
        self,
    ) -> None:
        status, out = self.run_on(ARM + ["classes.dex", "assets/lib/x86_64/a.so"])
        self.assertEqual(status, 0)
        self.assertIn("stored", out)
        self.assertNotIn("assets/", out)

    def test_an_apk_with_x86_64_fails_the_release(self) -> None:
        status, out = self.run_on(ARM + ["lib/x86_64/libapp.so"])
        self.assertEqual(status, 1)
        self.assertIn("::error::lib/x86_64/libapp.so", out)

    def test_an_apk_whose_32_bit_folder_has_only_a_plugin_library_fails_the_release(
        self,
    ) -> None:
        status, out = self.run_on(
            [n for n in ARM if "armeabi-v7a" not in n]
            + ["lib/armeabi-v7a/libonnxruntime.so"]
        )
        self.assertEqual(status, 1)
        self.assertIn("::error::The APK has no lib/armeabi-v7a/libflutter.so", out)
        self.assertIn("::error::The APK has no lib/armeabi-v7a/libapp.so", out)
        self.assertNotIn("libraries are for", out)

    def test_a_file_that_is_not_an_apk_is_a_usage_error(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            bad = Path(folder) / "app-release.apk"
            bad.write_text("not a zip", encoding="utf-8")
            with contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(cal.main(["check_apk_libs.py", str(bad)]), 2)


if __name__ == "__main__":
    unittest.main()
