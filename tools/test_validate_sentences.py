#!/usr/bin/env python3
"""The sentence bank and a course's answers (wiki/Plan-Sentence-Building.md,
"File format"): decks/sentence-bank-en.yaml and decks/<lang>/<lang>-sentence-
answers.yaml. Each test writes the sample's two files to a temporary tree,
breaks one thing and checks the message."""

from __future__ import annotations

import shutil
import sys
import tempfile
import unittest
from pathlib import Path

import yaml

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

import validate_decks as vd  # noqa: E402

SAMPLE = TOOLS.parent / "test" / "fixtures" / "sample-decks" / "decks"
BANK = "sentence-bank-en.yaml"
ANSWERS = "te/te-sentence-answers.yaml"


def load(path: Path) -> dict:
    return yaml.safe_load(path.read_text(encoding="utf-8"))


class Sentences(unittest.TestCase):
    def setUp(self) -> None:
        self.root = Path(tempfile.mkdtemp()).resolve() / "decks"
        self.addCleanup(shutil.rmtree, self.root.parent, True)
        (self.root / "te").mkdir(parents=True)
        for rel in (BANK, ANSWERS):
            shutil.copyfile(SAMPLE / rel, self.root / rel)

    def edit(self, rel: str, change) -> None:
        data = load(self.root / rel)
        change(data)
        text = yaml.safe_dump(data, allow_unicode=True, sort_keys=False, width=1000)
        (self.root / rel).write_text(text, encoding="utf-8")

    def errors(self, rel: str) -> str:
        return "\n".join(vd.validate(self.root / rel).errors)

    def test_the_sample_files_are_valid(self) -> None:
        self.assertEqual(self.errors(BANK), "")
        self.assertEqual(self.errors(ANSWERS), "")

    def test_the_sample_validates_as_a_tree(self) -> None:
        reports = vd.validate_many(vd.collect(self.root))
        self.assertEqual([r.errors for r in reports], [[], []])

    # The bank -----------------------------------------------------------------

    def bank(self, change, needle: str) -> None:
        self.edit(BANK, change)
        self.assertIn(needle, self.errors(BANK))

    def test_a_sentence_without_an_id(self) -> None:
        self.bank(lambda d: d["sentences"][0].pop("id"), "id must be quoted text")

    def test_a_duplicate_id(self) -> None:
        self.bank(lambda d: d["sentences"][1].__setitem__("id", "sb-0001"),
                  "id 'sb-0001' is used twice")

    def test_a_bad_id_shape(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("id", "s1"),
                  "id must be quoted text")

    def test_an_unquoted_number_is_not_text(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("text", 7),
                  "text is required, quoted")

    def test_a_boolean_is_not_text(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("text", True),
                  "text is required, quoted")

    def test_an_unknown_type_tag(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("types", ["shouting"]),
                  "type 'shouting' is not one of")

    def test_no_types(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("types", []),
                  "types must be a non-empty list")

    def test_no_grammar_steps(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("steps", []),
                  "steps must be a non-empty list")

    def test_a_difficulty_out_of_range(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("difficulty", 4),
                  "difficulty must be a whole number 1 to 3")

    def test_an_unknown_field(self) -> None:
        self.bank(lambda d: d["sentences"][0].__setitem__("colour", "red"),
                  "unknown field 'colour'")

    def test_the_bank_file_name_follows_the_language(self) -> None:
        self.edit(BANK, lambda d: d.__setitem__("language", "fr"))
        self.assertIn("sentence-bank-fr.yaml", self.errors(BANK))

    def test_an_empty_bank(self) -> None:
        self.bank(lambda d: d.__setitem__("sentences", []),
                  "sentences: must be a non-empty list")

    # The answers --------------------------------------------------------------

    def answers(self, change, needle: str) -> None:
        self.edit(ANSWERS, change)
        self.assertIn(needle, self.errors(ANSWERS))

    def test_an_answer_for_an_unknown_bank_id(self) -> None:
        self.answers(lambda d: d["answers"][0].__setitem__("id", "sb-0099"),
                     "is for a sentence the bank does not have")

    def test_tiles_that_do_not_cover_the_target(self) -> None:
        self.answers(lambda d: d["answers"][0].__setitem__("tiles", ["కుక్క"]),
                     "tiles do not make up the target")

    def test_tiles_may_leave_out_punctuation_and_spaces(self) -> None:
        self.assertEqual(self.errors(ANSWERS), "")

    def test_empty_tiles(self) -> None:
        self.answers(lambda d: d["answers"][0].__setitem__("tiles", []),
                     "tiles must be a non-empty list")

    def test_a_blank_tile(self) -> None:
        self.answers(lambda d: d["answers"][0].__setitem__("tiles", ["కుక్క", " "]),
                     "every tile must be quoted, non-empty text")

    def test_a_duplicate_answer_id(self) -> None:
        self.answers(lambda d: d["answers"][1].__setitem__("id", "sb-0001"),
                     "id 'sb-0001' is used twice")

    def test_an_answer_without_an_id(self) -> None:
        self.answers(lambda d: d["answers"][0].pop("id"), "id must be quoted text")

    def test_an_answer_without_a_reading(self) -> None:
        self.answers(lambda d: d["answers"][0].pop("reading"),
                     "reading is required")

    def test_an_order_that_is_not_the_same_tiles(self) -> None:
        self.answers(lambda d: d["answers"][0].__setitem__("orders", [["కుక్క"]]),
                     "orders[0] must use exactly the tiles")

    def test_an_order_that_repeats_the_tiles_order(self) -> None:
        self.answers(
            lambda d: d["answers"][0].__setitem__(
                "orders", [["కుక్క", "నిద్రపోతోంది"]]),
            "orders[0] repeats")

    def test_the_file_name_follows_the_language(self) -> None:
        self.edit(ANSWERS, lambda d: d.__setitem__("language", "hi"))
        self.assertIn("hi-sentence-answers.yaml", self.errors(ANSWERS))

    def test_answers_with_no_bank_to_check_against_are_still_valid(self) -> None:
        (self.root / BANK).unlink()
        self.assertEqual(self.errors(ANSWERS), "")

    def test_a_tree_without_either_file_is_unaffected(self) -> None:
        (self.root / BANK).unlink()
        (self.root / ANSWERS).unlink()
        (self.root / "te").rmdir()
        self.assertEqual(vd.collect(self.root), [])


if __name__ == "__main__":
    unittest.main()
