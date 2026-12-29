"""Tests for tools/check_decks_moved.py, the guard of decks-live's Deck CI."""

import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_decks_moved as guard  # noqa: E402


class Refused(unittest.TestCase):
    def test_a_file_in_each_of_the_four_folders(self):
        paths = ["decks/es/core.yaml", "decks/index.json", "dictionaries/fi/e0000.jsonl.gz",
                 "review-answers/one.md", "docs/review-queue/ta.md"]
        self.assertEqual(guard.refused(paths), paths)

    def test_a_folder_replaced_by_a_file_of_its_name(self):
        paths = ["decks", "dictionaries", "review-answers", "docs/review-queue"]
        self.assertEqual(guard.refused(paths), paths)

    def test_what_stays_on_decks_live_is_allowed(self):
        self.assertEqual(guard.refused([
            "README.md", "FROZEN.md", ".github/workflows/ci.yml", "docs/other.md",
            "docs/review-queue-old/a.md", "decks-notes.md", "decksx/a.yaml",
            "test/fixtures/sample-decks/decks/a.yaml",
        ]), [])

    def test_a_quoted_path_cannot_hide(self):
        self.assertEqual(guard.refused(['"decks/\\303\\251.yaml"']),
                         ["decks/\\303\\251.yaml"])


class Main(unittest.TestCase):
    def run_guard(self, text: str, head: str = "a-branch") -> tuple[int, str]:
        out = io.StringIO()
        with mock.patch.object(sys, "stdin", io.StringIO(text)), \
                contextlib.redirect_stdout(out):
            status = guard.main(["check_decks_moved.py"], {"GITHUB_HEAD_REF": head})
        return status, out.getvalue()

    def test_a_deck_change_fails_and_names_the_new_repository(self):
        status, text = self.run_guard("README.md\ndecks/es/core.yaml\n")
        self.assertEqual(status, 1)
        self.assertIn("https://github.com/aaronified/fluenough-decks", text)
        self.assertIn("decks/es/core.yaml", text)
        self.assertNotIn("README.md", text)

    def test_a_change_elsewhere_passes(self):
        self.assertEqual(self.run_guard("README.md\n.github/workflows/ci.yml\n")[0], 0)

    def test_the_freeze_branch_is_let_through(self):
        changed = "decks/aa/gated.yaml\ndecks/min_app.json\nFROZEN.md\n"
        self.assertEqual(self.run_guard(changed, head="decks-freeze")[0], 0)
        self.assertEqual(self.run_guard(changed, head="decks-freeze-2")[0], 1)

    def test_no_path_at_all_fails_so_a_failed_diff_never_passes(self):
        self.assertEqual(self.run_guard("")[0], 1)
        self.assertEqual(self.run_guard("\n\n")[0], 1)

    def test_a_long_list_is_cut_short(self):
        status, text = self.run_guard("".join(f"decks/a/{n}.yaml\n" for n in range(25)))
        self.assertEqual(status, 1)
        self.assertIn("and 5 more", text)

    def test_paths_from_a_file_and_bad_arguments(self):
        with tempfile.TemporaryDirectory() as tmp:
            listed = Path(tmp) / "files.txt"
            listed.write_text("decks/es/core.yaml\n", encoding="utf-8")
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(guard.main(["x", str(listed)], {}), 1)
                self.assertEqual(guard.main(["x", str(Path(tmp) / "missing")], {}), 2)
                self.assertEqual(guard.main(["x", "a", "b"], {}), 2)


if __name__ == "__main__":
    unittest.main()
