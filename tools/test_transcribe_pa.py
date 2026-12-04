"""Tests for transcribe.py's Punjabi engine (Gurmukhi, `pa`).

The expected IPA is Wiktionary's Punjabi entry for the word (kaikki.org's
dump, read 2026-12-03) or Wikipedia's "Punjabi language", Phonology and
Tone, in the engine's one spelling of each sound: no syllable dots, a plain
a for ä, a long consonant written with ː, the dental n and the tie bar left
off, a word's last inherent vowel not said, and the tone written ˥˩ (low,
falling) or ˥ (high, rising) straight after its vowel (Wiktionary's own
marks for one word differ among themselves). Where a word has no entry the
test says so."""

import unicodedata
import unittest

from transcribe import BLOCKS, transcribe


def pa(word, hint=None):
    t = transcribe(word, "pa", hint)
    return t.reading, unicodedata.normalize("NFC", t.ipa)


class PunjabiIpaTest(unittest.TestCase):
    def check(self, table):
        for word, ipa in table:
            with self.subTest(word=word):
                self.assertEqual(pa(word)[1],
                                 unicodedata.normalize("NFC", ipa))

    def test_pa_is_a_gurmukhi_language(self):
        self.assertEqual(BLOCKS["pa"], 0x0A00)

    def test_vowels_and_consonants(self):
        # Wiktionary: /pə.t̪äː/, /päː.ɳiː/, /kʊ.ɽiː/, /mʊɳ.ɖäː/, /d̪oː/
        self.check((("ਪਤਾ", "pət̪aː"), ("ਪਾਣੀ", "paːɳiː"),
                    ("ਕੁੜੀ", "kʊɽiː"), ("ਮੁੰਡਾ", "mʊɳɖaː"),
                    ("ਦੋ", "d̪oː"), ("ਲ਼", "ɭə")))

    def test_the_tippi_and_the_bindi(self):
        # Wiktionary: /t͡ʃəŋ.ɡäː/, /pəɲ.d͡ʒäː.biː/, /sən.säːɾ/, /mɛ̃ː/,
        # /mũː˥/, /kɪn.naː/, /kəmːə̆/. ਹਾਂ and ਤੁਸੀਂ have no IPA there: the
        # nasal vowel is the one /mɛ̃ː/ and /mũː/ show.
        self.check((("ਚੰਗਾ", "tʃəŋɡaː"), ("ਪੰਜਾਬੀ", "pəɲdʒaːbiː"),
                    ("ਸੰਸਾਰ", "sənsaːɾ"), ("ਮੈਂ", "mɛ̃ː"),
                    ("ਮੂੰਹ", "mũː˥"), ("ਕਿੰਨਾ", "kɪnːaː"),
                    ("ਕੰਮ", "kəmː"), ("ਹਾਂ", "ɦãː"),
                    ("ਤੁਸੀਂ", "t̪ʊsĩː")))

    def test_the_addak_holds_a_consonant(self):
        # Wiktionary: /ɪkːə̆/, /ɡəll/. ਪੱਤਾ has no IPA there: its long t
        # follows ਇੱਕ and ਗੱਲ, and it differs from ਪਤਾ as pa-path.yaml says.
        self.check((("ਇੱਕ", "ɪkː"), ("ਗੱਲ", "ɡəlː"), ("ਪੱਤਾ", "pət̪ːaː")))
        self.assertNotEqual(pa("ਪੱਤਾ")[1], pa("ਪਤਾ")[1])

    def test_a_word_initial_ਘ_has_the_low_tone(self):
        # Wiktionary: /koː˥˩.ɽäː/ for ਘੋੜਾ. ਕੋੜਾ has no entry: it is the
        # level word pa-path.yaml sets against it ("whip").
        self.check((("ਘੋੜਾ", "koː˥˩ɽaː"), ("ਕੋੜਾ", "koːɽaː")))
        self.assertEqual(pa("ਘੋੜਾ")[1].replace("˥˩", ""), pa("ਕੋੜਾ")[1])
        # Wikipedia: ਘਰ /kə̀.rᵊ/ (falling); Wiktionary: ਧੰਨਵਾਦ
        # /t̪ə˥˩n̪ː.ˈʋaːd̪/
        self.check((("ਘਰ", "kə˥˩ɾ"), ("ਧੰਨਵਾਦ", "t̪ə˥˩nːʋaːd̪")))

    def test_a_later_ਢ_is_voiced_and_the_vowel_before_it_is_high(self):
        # Wiktionary: /moː˥.ɖäː/ for ਮੋਢਾ
        self.check((("ਮੋਢਾ", "moː˥ɖaː"),))

    def test_ਹ_gives_the_high_tone(self):
        # Wiktionary: /t͡ʃäː˥/, /eː˥/, /oː˥/ (ਇਹ, ਉਹ), /ɦɛː/ (ਹੈ, said
        # alone), /sə.ɦiː/; Wikipedia: ਚੜ੍ਹ /t͡ʃə́.ɽᵊ/ (rising), ਪਹਾੜ
        # /pə̯aː˥˩.ɽə̆/. ਸ਼ਹਿਰ is Wiktionary's /ʃɛː˦ɾə̆/ and ਬਹੁਤ its
        # /bɔː˩˥.t/, with the tone marked as above.
        self.check((("ਚਾਹ", "tʃaː˥"), ("ਇਹ", "eː˥"), ("ਉਹ", "oː˥"),
                    ("ਹੈ", "ɦɛː"), ("ਸਹੀ", "səɦiː"), ("ਚੜ੍ਹ", "tʃə˥ɽ"),
                    ("ਪਹਾੜ", "pəaː˥˩ɽ"), ("ਸ਼ਹਿਰ", "ʃɛː˥ɾ"),
                    ("ਬਹੁਤ", "bɔː˥t̪")))

    def test_a_level_word_has_no_mark(self):
        for word in ("ਕਰ", "ਪਾਣੀ", "ਪਤਾ", "ਇੱਕ"):
            with self.subTest(word=word):
                self.assertNotRegex(pa(word)[1], "[˥˩]")


class PunjabiReadingTest(unittest.TestCase):
    def test_the_readings_of_the_first_pa_cards(self):
        for word, reading in (
                ("ਹਾਂ", "hāṁ"), ("ਨਹੀਂ", "nahīṁ"), ("ਮੈਂ", "maiṁ"),
                ("ਤੁਸੀਂ", "tusīṁ"), ("ਪਾਣੀ", "pāṇī"), ("ਚੰਗਾ", "caṅgā"),
                ("ਇੱਕ", "ikk"), ("ਵੱਡਾ", "vaḍḍā"), ("ਘਰ", "ghar"),
                ("ਆਓ", "āo"), ("ਪੰਜਾਬੀ", "pañjābī"), ("ਮਿੰਟ", "miṇṭ"),
                ("ਕਿੰਨੇ", "kinne"), ("ਪੀਂਦਾ", "pīṁdā"),
                ("ਚੱਲੀਏ", "callīe"), ("ਹੌਲੀ", "haulī"), ("ਵਿੱਚ", "vicc"),
                ("ਚਾਹ", "cāh"), ("ਮਾਫ਼", "māf"),
                ("ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ", "sati srī akāl"),
                ("ਇੱਕ ਚਾਹ, ਕਿਰਪਾ ਕਰਕੇ।", "ikk cāh, kirpā karke.")):
            with self.subTest(word=word):
                self.assertEqual(pa(word)[0], reading)

    def test_the_letters_the_reading_keeps(self):
        for word, reading in (("ਪੜ੍ਹ", "paṛh"), ("ਸ਼ਹਿਰ", "śahir"),
                              ("ਖ਼ਬਰ", "k͟habar"), ("ਲ਼", "ḷa"),
                              ("ਪ੍ਰੀਤ", "prīt"), ("ਧੰਨਵਾਦ", "dhannvād")):
            with self.subTest(word=word):
                self.assertEqual(pa(word)[0], reading)


class PunjabiHintTest(unittest.TestCase):
    def test_a_hint_decides_the_inherent_vowels(self):
        # Wiktionary: ਕਰਨਾ /kəɾ.näː/ (karnā)
        self.assertEqual(pa("ਕਰਨਾ", "karna"), ("karnā", "kəɾnaː"))
        self.assertEqual(pa("ਕਰਨਾ", "karana"), ("karanā", "kəɾənaː"))

    def test_without_a_hint_the_middle_vowel_goes_as_in_hindi(self):
        self.assertEqual(pa("ਕਰਨਾ"), ("karnā", "kəɾnaː"))

    def test_a_hint_that_does_not_fit_is_reported(self):
        t = transcribe("ਕਰਨਾ", "pa", "xyz")
        self.assertFalse(t.fitted)
        self.assertEqual(t.ipa, "kəɾnaː")

    def test_a_cards_stored_reading_fits(self):
        t = transcribe("ਮੈਨੂੰ ਪੰਜਾਬੀ ਨਹੀਂ ਆਉਂਦੀ।", "pa",
                       "mainūṁ pañjābī nahīṁ āuṁdī.")
        self.assertTrue(t.fitted)
        self.assertEqual(t.reading, "mainūṁ pañjābī nahīṁ āuṁdī.")


if __name__ == "__main__":
    unittest.main()
