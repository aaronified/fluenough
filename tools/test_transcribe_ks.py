"""Tests for transcribe.py's Kashmiri engine (`ks`).

Expected IPA follows en.wikipedia "Kashmiri language": the example words of
its Perso-Arabic consonant and vowel tables (Koul, Raina and Bhat, 2000), in
the engine's one spelling of each sound; the Devanagari words are headwords
of the Kashmiri dictionary pack (en.wiktionary, CC BY-SA)."""

import unicodedata
import unittest

import validate_decks
from transcribe import CannotRead, transcribe


def nfc(s):
    return unicodedata.normalize("NFC", s)


def ks(word, hint=None):
    t = transcribe(word, "ks", hint)
    return nfc(t.reading), nfc(t.ipa)


def want(reading, ipa):
    return nfc(reading), nfc(ipa)


class KashmiriPersoArabicTest(unittest.TestCase):
    def test_the_language_name_has_the_long_central_vowel(self):
        self.assertEqual(ks("کٲشُر"), want("kạ̄śur", "kəːʃur"))

    def test_central_vowel_marks_are_ə_and_ɨ_and_their_long_forms(self):
        self.assertEqual(ks("ژٔر"), want("ċạr", "t͡sər"))
        self.assertEqual(ks("کٔدٕل"), want("kạdụl", "kəd̪ɨl"))
        self.assertEqual(ks("تٟر"), want("tụ̄r", "t̪ɨːr"))

    def test_final_he_with_a_vowel_mark_only_carries_the_mark(self):
        self.assertEqual(ks("بہٕ"), want("bụ", "bɨ"))
        self.assertEqual(ks("بیٚنہِ"), want("beni", "beni"))

    def test_waw_and_yeh_make_long_vowels_with_their_marks(self):
        self.assertEqual(ks("پوٗت"), want("pūt", "puːt̪"))
        self.assertEqual(ks("مور"), want("mōr", "moːr"))
        self.assertEqual(ks("دۆب"), want("dob", "d̪ob"))
        self.assertEqual(ks("ریش"), want("rēś", "reːʃ"))
        self.assertEqual(ks("تَجويٖز"), want("tajvīz", "t̪ad͡ʒʋiːz"))

    def test_back_vowel_letter_is_ɔ_and_with_alif_long(self):
        self.assertEqual(ks("گۄلاب"), want("gọlāb", "ɡɔlaːb"))
        self.assertEqual(ks("سۄاد"), want("sọ̄d", "sɔːd̪"))

    def test_waw_after_a_marked_consonant_is_the_consonant_v(self):
        self.assertEqual(ks("پَلَو"), want("palav", "palaʋ"))
        self.assertEqual(ks("آتھوار"), want("āthvār", "aːt̪ʰʋaːr"))

    def test_vowel_mark_written_before_the_aspirating_he_still_aspirates(self):
        # the vowel mark is written on the consonant, then ھ: چُھ is چھُ
        self.assertEqual(ks("چُھ"), want("chu", "t͡ʃʰu"))
        self.assertEqual(ks("چھُ"), want("chu", "t͡ʃʰu"))

    def test_final_kashmiri_ye_is_the_palatal_sign(self):
        self.assertEqual(ks("بِکھٲرؠ"), want("bikhạ̄r'", "bikʰəːrʲ"))
        self.assertEqual(ks("ٹوٗپؠ"), want("ṭūp'", "ʈuːpʲ"))

    def test_medial_kashmiri_ye_is_a_palatalised_consonant_before_a(self):
        self.assertEqual(ks("مؠقراض"), want("myaqrāz", "mʲaqraːz"))

    def test_yeh_with_the_inverted_v_is_a_palatalising_glide(self):
        self.assertEqual(ks("کیٛا"), want("kyā", "kʲaː"))

    def test_noon_ghunna_and_noon_with_inverted_v_nasalise_the_vowel(self):
        self.assertEqual(ks("داں زٔمیٖن"), want("dām̐ zạmīn", "d̪ãː zəmiːn"))
        self.assertEqual(ks("پانٛژھ"), want("pām̐ċh", "pãːt͡sʰ"))

    def test_inverted_v_on_reh_cuts_the_vowel(self):
        self.assertEqual(ks("ترٛےٚ"), want("tre", "t̪re"))

    def test_final_yeh_barree_after_alif_is_the_consonant_y(self):
        self.assertEqual(ks("ڈاے"), want("ḍāy", "ɖaːj"))

    def test_hamza_letters_and_alif_with_wavy_hamza(self):
        self.assertEqual(ks("أچھ"), want("ạch", "ət͡ʃʰ"))
        self.assertEqual(ks("ٲس"), want("ạ̄s", "əːs"))
        self.assertEqual(ks("ؤری"), want("vạrī", "ʋəriː"))

    def test_initial_alif_is_silent_before_a_vowel_letter(self):
        self.assertEqual(ks("اول"), want("ōl", "oːl"))

    def test_zero_width_non_joiner_ends_a_stem(self):
        self.assertEqual(ks("ۂسؠ‌تِنؠ"), want("hạs'tin'", "həsʲt̪inʲ"))

    def test_a_loan_with_no_vowel_marks_takes_the_hint(self):
        self.assertEqual(ks("سلام", "salām"), want("salām", "salaːm"))
        with self.assertRaises(CannotRead):
            ks("سلام")

    def test_a_marked_word_is_read_with_no_hint_and_the_hint_wins_if_given(self):
        self.assertEqual(ks("بہٕ", "bụ"), want("bụ", "bɨ"))
        self.assertEqual(ks("بہٕ", "bu"), want("bu", "bu"))


class KashmiriOtherScriptsTest(unittest.TestCase):
    def test_devanagari_central_vowels_and_the_nukta_letters(self):
        self.assertEqual(ks("ॳछ"), want("ạch", "ət͡ʃʰ"))
        self.assertEqual(ks("च़ऺर"), want("ċạr", "t͡sər"))
        self.assertEqual(ks("तॗर"), want("tụ̄r", "t̪ɨːr"))

    def test_devanagari_anusvara_nasalises_and_final_a_is_not_said(self):
        self.assertEqual(ks("पांछ़"), want("pām̐ċh", "pãːt͡sʰ"))
        self.assertEqual(ks("ओल"), want("ōl", "oːl"))

    def test_devanagari_va_after_a_halanta_is_the_vowel_ɔ(self):
        self.assertEqual(ks("स्वाद"), want("sọ̄d", "sɔːd̪"))
        self.assertEqual(ks("ज़्यव"), want("zyav", "zʲaʋ"))

    def test_devanagari_final_sya_is_the_palatal_sign(self):
        self.assertEqual(ks("ॳस्य"), want("ạs'", "əsʲ"))

    def test_latin_text_is_its_own_reading(self):
        self.assertEqual(ks("kạ̄śur"), want("kạ̄śur", "kəːʃur"))

    def test_sentence_has_no_punctuation_in_ipa(self):
        t = transcribe("بہٕ، ژٕ؟", "ks")
        self.assertEqual(nfc(t.reading), "bụ, ċụ?")
        self.assertEqual(nfc(t.ipa), "bɨ t͡sɨ")

    def test_output_is_nfc_and_the_ipa_passes_the_validator_pattern(self):
        for word in ("کٲشُر", "داں زٔمیٖن", "ؤری", "پانٛژھ", "ॳस्य"):
            with self.subTest(word=word):
                r, i = ks(word)
                self.assertEqual(r, nfc(r))
                self.assertTrue(validate_decks.IPA_RE.fullmatch(i), i)

    def test_sharada_mixed_scripts_and_foreign_letters_are_refused(self):
        for bad in ("\U00011191", "بہٕ ॳछ", "ٻہ", "घर", "گھر"):
            with self.subTest(bad=bad):
                with self.assertRaises(CannotRead):
                    ks(bad)


if __name__ == "__main__":
    unittest.main()
