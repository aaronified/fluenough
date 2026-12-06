"""Tests for transcribe.py's Konkani engine (`kok`, Devanagari).

Expected IPA follows en.wikipedia "Konkani language", Phonology, in the
engine's one spelling of each sound (see the section header in
transcribe.py for the conventions and the points left to a phonetician).
Wiktionary's [kɛɭɛ̃] for केळें is the check on ॆ, ळ and the nasal vowel."""

import unicodedata
import unittest

import validate_decks
from transcribe import CannotRead, transcribe


def nfc(s):
    return unicodedata.normalize("NFC", s)


def kok(word, hint=None):
    t = transcribe(word, "kok", hint)
    return nfc(t.reading), nfc(t.ipa)


def want(reading, ipa):
    return nfc(reading), nfc(ipa)


class KonkaniTest(unittest.TestCase):
    def test_the_language_name_drops_the_schwa_between_syllables(self):
        # "vowels are deleted in medial syllables between consonants that are
        # not in clusters" (Wikipedia); the anusvara nasalises the vowel
        self.assertEqual(kok("कोंकणी"), want("kōṁkṇī", "kõkɳi"))

    def test_anusvara_after_a_vowel_sign_nasalises_it(self):
        self.assertEqual(kok("कशें"), want("kaśēṁ", "kɵɕẽ"))

    def test_pronoun_with_anusvara_and_a_final_consonant(self):
        self.assertEqual(kok("हांव"), want("hāṁv", "hãʋ"))

    def test_verb_ending_in_anusvara(self):
        self.assertEqual(kok("येतां"), want("yētāṁ", "jet̪ã"))

    def test_the_inherent_vowel_is_a_close_mid_central_vowel(self):
        self.assertEqual(kok("घर"), want("ghar", "ɡʱɵɾ"))

    def test_conjunct_with_a_retroflex_sibilant(self):
        # क्ष is k then ɕ; the inherent vowel of the final र is not said (the र itself is still read)
        self.assertEqual(kok("अक्षर"), want("akṣar", "ɵkɕɵɾ"))

    def test_retroflex_lateral_letter(self):
        self.assertEqual(kok("कुंकळी"), want("kuṁkḷī", "kũkɭi"))

    def test_short_e_sign_is_open_and_the_long_one_is_close(self):
        # Wiktionary: केळें is [kɛɭɛ̃]
        self.assertEqual(kok("कॆळें"), want("keḷēṁ", "kɛɭẽ"))
        self.assertEqual(kok("केळें"), want("kēḷēṁ", "keɭẽ"))

    def test_short_o_and_candra_o_are_open(self):
        self.assertEqual(kok("कॊळ"), want("koḷ", "kɔɭ"))
        self.assertEqual(kok("ऑफिस"), want("ôphis", "ɔpʰis"))
        self.assertEqual(kok("कॉलेज"), want("kôlēj", "kɔled͡ʑ"))

    def test_doubled_letter_is_doubled_and_a_different_pair_is_not(self):
        self.assertEqual(kok("पट्टा"), want("paṭṭā", "pɵʈʈa"))
        self.assertEqual(kok("अक्खो"), want("akkhō", "ɵkkʰo"))

    def test_murmured_sonorant_is_one_sound(self):
        self.assertEqual(kok("म्हाका"), want("mhākā", "mʱaka"))

    def test_final_vowel_is_kept_after_a_conjunct_and_in_a_one_letter_word(self):
        self.assertEqual(kok("मित्र"), want("mitra", "mit̪ɾɵ"))
        self.assertEqual(kok("न"), want("na", "nɵ"))

    def test_hint_keeps_a_final_and_a_medial_vowel(self):
        self.assertEqual(kok("घर", "ghara"), want("ghara", "ɡʱɵɾɵ"))
        self.assertEqual(kok("सरकार"), want("sarkār", "sɵɾkaɾ"))
        self.assertEqual(kok("सरकार", "sarakara"),
                         want("sarakāra", "sɵɾɵkaɾɵ"))

    def test_diphthong_nasalised_in_both_halves(self):
        self.assertEqual(kok("हैं"), want("haiṁ", "hãĩ"))

    def test_chandrabindu_and_visarga(self):
        self.assertEqual(kok("हाँ"), want("hām̐", "hã"))
        self.assertEqual(kok("दुःख"), want("duḥkh", "d̪uhkʰ"))

    def test_nukta_letter_in_a_loan_word(self):
        self.assertEqual(kok("फ़ोन"), want("fōn", "fon"))

    def test_sentence_keeps_spaces_and_turns_the_danda_into_a_stop(self):
        t = transcribe("हांव येतां।", "kok")
        self.assertEqual(nfc(t.reading), nfc("hāṁv yētāṁ."))
        self.assertEqual(nfc(t.ipa), nfc("hãʋ jet̪ã"))

    def test_a_letter_that_is_not_konkani_is_refused(self):
        with self.assertRaises(CannotRead):
            transcribe("कa", "kok")
        with self.assertRaises(CannotRead):
            transcribe("कऴ", "kok")

    def test_every_output_passes_the_validators_letters(self):
        # the reading takes ISO 15919's letters only (no tilde), the IPA the
        # validator's pattern
        for word in ("कोंकणी", "कशें", "हांव", "येतां", "कुंकळी", "कॆळें",
                     "ऑफिस", "म्हाका", "हैं", "हाँ", "दुःख", "फ़ोन", "अक्षर"):
            with self.subTest(word=word):
                t = transcribe(word, "kok")
                self.assertTrue(
                    validate_decks.ISO_ROMAN_RE.fullmatch(nfc(t.reading)),
                    t.reading)
                self.assertTrue(
                    validate_decks.IPA_RE.fullmatch(nfc(t.ipa)), t.ipa)


if __name__ == "__main__":
    unittest.main()
