"""Tests for lay_tools.py, on temporary code and decks checkouts."""

import contextlib
import io
import tempfile
import unittest
from pathlib import Path

import lay_tools


class LayToolsTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        base = Path(tmp.name)
        self.source = base / "code"
        self.target = base / "decks"
        self.source.mkdir()
        self.target.mkdir()
        self.write(self.target, "decks/zz/a.yaml", "a deck")
        for name in lay_tools.FOLDERS:
            self.write(self.source, f"{name}/file.txt", f"code {name}")
        self.write(self.source, "tools/__pycache__/x.pyc", "compiled")
        self.write(self.source, "tools/mod.pyc", "compiled")
        self.write(self.source, "test/fixtures/sample-decks/index.json", "{}")
        self.write(self.source, "decks/card.yaml", "frozen main deck")

    def write(self, root, name, text):
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def read(self, root, name):
        return (root / name).read_text(encoding="utf-8")

    def test_the_four_folders_are_laid_over_the_target(self):
        lay_tools.lay(self.source, self.target)
        for name in lay_tools.FOLDERS:
            self.assertEqual(self.read(self.target, f"{name}/file.txt"), f"code {name}")
        self.assertEqual(self.read(self.target, "test/fixtures/sample-decks/index.json"), "{}")

    def test_an_existing_file_is_overwritten_and_extra_files_are_kept(self):
        self.write(self.target, "tools/file.txt", "old")
        self.write(self.target, "tools/only-in-decks.txt", "keep me")
        lay_tools.lay(self.source, self.target)
        self.assertEqual(self.read(self.target, "tools/file.txt"), "code tools")
        self.assertEqual(self.read(self.target, "tools/only-in-decks.txt"), "keep me")

    def test_caches_are_not_copied(self):
        lay_tools.lay(self.source, self.target)
        self.assertFalse((self.target / "tools" / "__pycache__").exists())
        self.assertFalse((self.target / "tools" / "mod.pyc").exists())

    def test_decks_are_not_copied(self):
        lay_tools.lay(self.source, self.target)
        self.assertFalse((self.target / "decks" / "card.yaml").exists())
        self.assertEqual(self.read(self.target, "decks/zz/a.yaml"), "a deck")

    def test_a_target_that_is_not_a_directory_is_refused(self):
        missing = self.target / "missing"
        with self.assertRaises(ValueError):
            lay_tools.lay(self.source, missing)
        self.assertFalse(missing.exists())

    def test_the_code_checkout_itself_is_refused_and_nothing_changes(self):
        self.write(self.source, "tools/file.txt", "untouched")
        with self.assertRaises(ValueError):
            lay_tools.lay(self.source, self.source)
        self.assertEqual(self.read(self.source, "tools/file.txt"), "untouched")

    def test_another_code_checkout_is_refused_and_nothing_changes(self):
        self.write(self.target, "pubspec.yaml", "name: fluenough")
        self.write(self.target, "tools/file.txt", "uncommitted edit")
        with self.assertRaises(ValueError):
            lay_tools.lay(self.source, self.target)
        self.assertEqual(self.read(self.target, "tools/file.txt"), "uncommitted edit")
        self.assertFalse((self.target / "lib").exists())

    def test_a_folder_without_decks_is_refused_and_nothing_is_written(self):
        unrelated = self.target.parent / "unrelated"
        unrelated.mkdir()
        with self.assertRaises(ValueError):
            lay_tools.lay(self.source, unrelated)
        self.assertEqual(list(unrelated.iterdir()), [])

    def test_a_missing_source_folder_is_refused(self):
        for path in (self.source / "lib").iterdir():
            path.unlink()
        (self.source / "lib").rmdir()
        with self.assertRaises(ValueError):
            lay_tools.lay(self.source, self.target)
        self.assertFalse((self.target / "tools").exists())

    def test_run_reports_a_refusal_on_stderr_and_exits_non_zero(self):
        err = io.StringIO()
        with contextlib.redirect_stderr(err):
            status = lay_tools.run(self.source, str(self.source))
        self.assertEqual(status, 1)
        self.assertIn("the target is the code checkout itself", err.getvalue())

    def test_run_exits_zero_on_success(self):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = lay_tools.run(self.source, str(self.target))
        self.assertEqual(status, 0)
        self.assertEqual(self.read(self.target, "lib/file.txt"), "code lib")

    def test_main_needs_exactly_one_argument(self):
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(lay_tools.main(["lay_tools.py"]), 2)
            self.assertEqual(lay_tools.main(["lay_tools.py", "a", "b"]), 2)


if __name__ == "__main__":
    unittest.main()
