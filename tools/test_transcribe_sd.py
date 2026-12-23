"""Tests for transcribe.py's Sindhi engine (`sd`).

Expected IPA follows en.wikipedia "Sindhi language", Phonology, in the
engine's one spelling of each sound. The Devanagari words are headwords of
the Sindhi dictionary pack (en.wiktionary, CC BY-SA)."""

import unicodedata
import unittest

from transcribe import CannotRead, transcribe


def sd(word, hint=None):
    t = transcribe(word, "sd", hint)
    return t.reading, t.ipa


def nfc(s):
    return unicodedata.normalize("NFC", s)


class SindhiTest(unittest.TestCase):
    def test_each_implosive_in_devanagari(self):
        for letter, ipa in (("ॿ", "ɓ"), ("ॾ", "ɗ"), ("ॼ", "ʄ"), ("ॻ", "ɠ")):
            with self.subTest(letter=letter):
                self.assertEqual(sd(letter + "ा")[1], ipa + "ɑː")

    def test_implosive_readings_use_a_macron(self):
        self.assertEqual(sd("ॿ")[0], nfc("b̄"))
        self.assertEqual(sd("ॾ")[0], nfc("d̄"))
        self.assertEqual(sd("ॼ")[0], nfc("j̄"))
        self.assertEqual(sd("ॻ")[0], "ḡ")

    def test_word_with_an_implosive_and_long_vowels(self):
        self.assertEqual(sd("उॿासी"), (nfc("ub̄āsī"), "ʊɓɑːsiː"))

    def test_aspirates_and_a_short_vowel_ending(self):
        self.assertEqual(sd("उभणु"), ("ubhaṇu", "ʊbʱəɳʊ"))
        self.assertEqual(sd("ठीक"), ("ṭhīk", "ʈʰiːk"))

    def test_retroflex_nasal_before_a_retroflex_stop(self):
        self.assertEqual(sd("उपसमुंडु"), ("upasamuṇḍu", "ʊpəsəmʊɳɖʊ"))

    def test_halanta_before_ha_aspirates_a_nasal(self):
        self.assertEqual(sd("माण्हू"), ("māṇhū", "mɑːɳʱuː"))

    def test_candrabindu_nasalises_the_vowel(self):
        self.assertEqual(sd("आऊँ"), ("āūm̐", "ɑːũː"))

    def test_doubled_consonant_is_long_and_not_aspirated_twice(self):
        self.assertEqual(sd("अट्ठ"), ("aṭṭh", "əʈːʰ"))

    def test_loan_word_with_a_cluster(self):
        self.assertEqual(sd("अप्रेलु"), ("aprelu", "əpreːlʊ"))

    def test_sentence_has_no_punctuation_in_ipa(self):
        t = transcribe("अप्रेलु, उभणु।", "sd")
        self.assertEqual(t.reading, "aprelu, ubhaṇu.")
        self.assertEqual(t.ipa, "əpreːlʊ ʊbʱəɳʊ")

    def test_perso_arabic_is_read_from_the_hint(self):
        self.assertEqual(sd("اڀڻ", "ubhaṇu"), ("ubhaṇu", "ʊbʱəɳʊ"))
        self.assertEqual(sd("ٻه", nfc("b̄a"))[1], "ɓə")
        self.assertEqual(sd("ڏهه", nfc("d̄ahu"))[1], "ɗəhʊ")

    def test_perso_arabic_does_not_take_the_urdu_route(self):
        # the Urdu route would not know ڳ or ٻ at all
        self.assertEqual(sd("ڳالهه", nfc("ḡāla"))[1], "ɠɑːlə")

    def test_loan_letters_by_hint(self):
        self.assertEqual(sd("خبر", "k͟habaru")[1], "xəbərʊ")
        self.assertEqual(sd("غريب", "ġar\u012bbu")[1], "ɣəriːbʊ")

    def test_retroflex_flap_and_palatal_nasal_by_hint(self):
        self.assertEqual(sd("ڙ", "ṛa")[1], "ɽə")
        self.assertEqual(sd("ڃ", "ña")[1], "ɲə")

    def test_vowelled_perso_arabic_is_read_without_a_hint(self):
        self.assertEqual(sd("اَپريلُ"), ("aprelu", "əpreːlʊ"))
        self.assertEqual(sd("ڪِتابُ"), ("kitābu", "kɪt̪ɑːbʊ"))

    def test_kheh_is_aspirated_and_swash_kaf_is_not(self):
        # ک (U+06A9) is Sindhi khe, ڪ (U+06AA) is kāf
        self.assertEqual(sd("کَ"), ("kha", "kʰə"))
        self.assertEqual(sd("ڪَ"), ("ka", "kə"))
        self.assertEqual(sd("کھَ"), ("kha", "kʰə"))
        self.assertEqual(sd("کّ"), ("kkh", "kːʰ"))

    def test_unvowelled_perso_arabic_without_a_hint_is_refused(self):
        with self.assertRaises(CannotRead):
            sd("ٻه")

    def test_output_is_nfc(self):
        for args in (("आऊँ",), ("उॿासी",), ("اڀڻ", "ubhaṇu")):
            r, i = sd(*args)
            self.assertEqual(r, nfc(r))
            self.assertEqual(i, nfc(i))

    def test_mixed_scripts_are_refused(self):
        with self.assertRaises(CannotRead):
            sd("उॿاسي")


if __name__ == "__main__":
    unittest.main()
