"""Tests for transcribe.py's Odia engine (Odia script, `or`).

The expected IPA is Wiktionary's Odia entry for the word (kaikki.org's dump,
read 2026-12-04) or Wikipedia's "Odia language", Phonology, in the engine's
one spelling of each sound: Wiktionary's h (for ହ) is written ɦ, as
Wikipedia's table has it, and no stress or syllable dots. Where a word has
no entry the test says so."""

import unicodedata
import unittest

from transcribe import BLOCKS, CannotRead, transcribe


def odia(word, hint=None):
    t = transcribe(word, "or", hint)
    return t.reading, unicodedata.normalize("NFC", t.ipa)


class OdiaIpaTest(unittest.TestCase):
    def check(self, table):
        for word, ipa in table:
            with self.subTest(word=word):
                self.assertEqual(odia(word)[1],
                                 unicodedata.normalize("NFC", ipa))

    def test_or_is_an_odia_language(self):
        self.assertEqual(BLOCKS["or"], 0x0B00)

    def test_the_inherent_vowel_is_kept_at_the_end_of_a_word(self):
        # Wiktionary: /ɡʱɔɾɔ/, /bʱɔlɔ/, /n̪amɔ/, /lokɔ/, /d̪esɔ/; Wikipedia:
        # final vowels are pronounced, ଫୁଲ [pʰulɔ].
        self.check((("ଘର", "ɡʱɔɾɔ"), ("ଭଲ", "bʱɔlɔ"), ("ନାମ", "n̪amɔ"),
                    ("ଲୋକ", "lokɔ"), ("ଦେଶ", "d̪esɔ"), ("ଫୁଲ", "pʰulɔ")))

    def test_the_inherent_vowel_is_kept_inside_a_word(self):
        # Wiktionary: /n̪ɔmɔskaɾɔ/, /bʱaɾɔt̪ɔ/, /d͡ʒɔɭɔ/
        self.check((("ନମସ୍କାର", "n̪ɔmɔskaɾɔ"), ("ଭାରତ", "bʱaɾɔt̪ɔ"),
                    ("ଜଳ", "d͡ʒɔɭɔ")))

    def test_vowels(self):
        # Wiktionary: /ame/, /paɳi/, /puɔ/ and /d͡ʒʱiɔ/ (a vowel after a
        # vowel is its own syllable), /oɽia/. ଖାଇ has no entry: ā then i.
        self.check((("ଆମେ", "ame"), ("ପାଣି", "paɳi"), ("ପୁଅ", "puɔ"),
                    ("ଝିଅ", "d͡ʒʱiɔ"), ("ଓଡ଼ିଆ", "oɽia"), ("ଖାଇ", "kʰai")))

    def test_ai_and_au_are_ɔi_and_ɔu(self):
        # Wiktionary: /t̪ɔiɭɔ/ for ତୈଳ, /pɔut̪ɾɔ/ for ପୌତ୍ର
        self.check((("ତୈଳ", "t̪ɔiɭɔ"), ("ପୌତ୍ର", "pɔut̪ɾɔ")))

    def test_the_vocalic_r_is_ru(self):
        # Wiktionary: /kɾusɳɔ/ for କୃଷ୍ଣ
        self.check((("କୃଷ୍ଣ", "kɾusɳɔ"),))

    def test_ଶ_ଷ_ସ_are_all_s(self):
        # Wiktionary: /bʱasa/ (ଭାଷା), /siksa/, /d̪ɔsɔ/ (ଦଶ), /sapɔ/ (ସାପ)
        self.check((("ଭାଷା", "bʱasa"), ("ଶିକ୍ଷା", "siksa"),
                    ("ଦଶ", "d̪ɔsɔ"), ("ସାପ", "sapɔ")))

    def test_ଣ_is_ɳ_and_ନ_is_dental(self):
        # Wiktionary: /mɔɳisɔ/, /paɳi/, /ɡʱɔɳʈa/; /n̪amɔ/
        self.check((("ମଣିଷ", "mɔɳisɔ"), ("ଘଣ୍ଟା", "ɡʱɔɳʈa")))
        self.assertIn("ɳ", odia("ପାଣି")[1])
        self.assertIn("n̪", odia("ନାମ")[1])
        self.assertNotIn("ɳ", odia("ନାମ")[1])

    def test_ଳ_and_ଲ_are_two_letters(self):
        # Wiktionary: /d͡ʒɔɭɔ/ (ଜଳ), /kɔɭiŋɡɔ/ (କଳିଙ୍ଗ); ଭଲ /bʱɔlɔ/
        self.check((("ଜଳ", "d͡ʒɔɭɔ"), ("କଳିଙ୍ଗ", "kɔɭiŋɡɔ"),
                    ("ଭଲ", "bʱɔlɔ")))
        self.assertIn("ɭ", odia("ଜଳ")[1])
        self.assertNotIn("ɭ", odia("ଭଲ")[1])

    def test_the_flaps(self):
        # Wiktionary: /ɡʱoɽa/ (ଘୋଡ଼ା), /pɔɽʱiba/ (ପଢ଼ିବା), /d̪aɽʱi/. Both
        # the nukta after ଡ and the precomposed letter are read.
        self.check((("ଘୋଡ଼ା", "ɡʱoɽa"), ("ପଢ଼ିବା", "pɔɽʱiba"),
                    ("ଦାଢ଼ି", "d̪aɽʱi")))
        self.assertEqual(odia("ଓଡ଼ିଆ"), odia("ଓଡ଼ିଆ"))
        self.assertEqual(odia("ପଢ଼ିବା"), odia("ପଢ଼ିବା"))

    def test_ହ(self):
        # Wiktionary writes h for these: /hat̪ɔ/, /mɔhiɭa/
        self.check((("ହାତ", "ɦat̪ɔ"), ("ମହିଳା", "mɔɦiɭa")))

    def test_the_conjuncts(self):
        # Wiktionary: /d̪ʱɔn̪jɔbad̪ɔ/, /d̪wipɔ/, /swɔɾɔ/, /d͡ʒn̪an̪ɔ/,
        # /pɔt̪ɾɔ/, /sɔmpɔt̪t̪i/, /lɔksɔ/, /d̪uhkʰɔ/
        self.check((("ଧନ୍ୟବାଦ", "d̪ʱɔn̪jɔbad̪ɔ"), ("ଦ୍ୱୀପ", "d̪wipɔ"),
                    ("ସ୍ୱର", "swɔɾɔ"), ("ଜ୍ଞାନ", "d͡ʒn̪an̪ɔ"),
                    ("ପତ୍ର", "pɔt̪ɾɔ"), ("ସମ୍ପତ୍ତି", "sɔmpɔt̪t̪i"),
                    ("ଲକ୍ଷ", "lɔksɔ"), ("ଦୁଃଖ", "d̪uhkʰɔ")))

    def test_କ୍ଷ_at_the_start_of_a_word_is_kʰj(self):
        # Wiktionary: /kʰjɔma/ for କ୍ଷମା (its one such word); inside a word
        # it is ks (ଶିକ୍ଷା, ରକ୍ଷା /ɾɔksa/).
        self.check((("କ୍ଷମା", "kʰjɔma"), ("ରକ୍ଷା", "ɾɔksa")))

    def test_the_nasal_marks_nasalise_the_vowel_before_them(self):
        # Wiktionary: /mũ/, /ɡã/, /paĩ/, /sɔ̃skɾut̪ɔ/, /ebɔ̃/, /sɔ̃kʰja/,
        # /hɔ̃/ (ହଁ, with Wiktionary's h written ɦ)
        self.check((("ମୁଁ", "mũ"), ("ଗାଁ", "ɡã"), ("ପାଇଁ", "paĩ"),
                    ("ସଂସ୍କୃତ", "sɔ̃skɾut̪ɔ"), ("ଏବଂ", "ebɔ̃"),
                    ("ସଂଖ୍ୟା", "sɔ̃kʰja"), ("ହଁ", "ɦɔ̃")))

    def test_a_nasal_letter_before_a_stop_is_homorganic_by_letter(self):
        # Wiktionary: /beŋɡaɭuɾu/, /ɔɳɖa/, /pan̪t͡ʃɔ/
        self.check((("ବେଙ୍ଗାଳୁରୁ", "beŋɡaɭuɾu"), ("ଅଣ୍ଡା", "ɔɳɖa"),
                    ("ପାଞ୍ଚ", "pan̪t͡ʃɔ")))

    def test_the_final_hasanta_leaves_a_bare_consonant(self):
        # Wiktionary: /bʱul/, /mail/
        self.check((("ଭୁଲ୍", "bʱul"), ("ମାଇଲ୍", "mail")))

    def test_a_word_is_not_stressed_or_marked_with_dots(self):
        self.assertNotRegex(odia("ନମସ୍କାର")[1], "[ˈ.]")

    def test_a_sentence(self):
        r, i = odia("ମୁଁ ଓଡ଼ିଆ ଭାଷା କହେ।")
        self.assertEqual(r, "mũ oṛiā bhāṣā kahe.")
        self.assertEqual(i, "mũ oɽia bʱasa kɔɦe")

    def test_an_unknown_letter_is_refused(self):
        with self.assertRaises(CannotRead):
            transcribe("hello", "or")
        with self.assertRaises(CannotRead):
            transcribe("ଌ", "or")


class OdiaReadingTest(unittest.TestCase):
    def test_the_readings(self):
        for word, reading in (
                ("ଘର", "ghara"), ("ଓଡ଼ିଆ", "oṛiā"), ("ଭାଷା", "bhāṣā"),
                ("ଖାଇ", "khāi"), ("ନମସ୍କାର", "namaskāra"),
                ("ଶିକ୍ଷା", "śikṣā"), ("କ୍ଷମା", "kṣamā"), ("ଜଳ", "jaḷa"),
                ("ଭଲ", "bhala"), ("ମଣିଷ", "maṇiṣa"),
                ("ଧନ୍ୟବାଦ", "dhanyabāda"), ("ପାଞ୍ଚ", "pāñca"),
                ("ଜ୍ଞାନ", "jñāna"), ("ଝିଅ", "jhia"), ("ପଢ଼ିବା", "paṛhibā"),
                ("କୃଷ୍ଣ", "kruṣṇa"), ("ସ୍ୱର", "swara"), ("ଦୁଃଖ", "duḥkha"),
                ("ମୁଁ", "mũ"), ("ଗାଁ", "gām̐"), ("ଏବଂ", "ebaṁ"),
                ("ସଂସ୍କୃତ", "saṁskruta"), ("ଭୁଲ୍", "bhul"),
                ("ଐ", "ai"), ("ଔ", "au"), ("ଶୂନ୍ୟ", "śūnya")):
            with self.subTest(word=word):
                self.assertEqual(odia(word)[0], reading)

    def test_a_ya_after_a_virama_reads_like_ya_phala(self):
        # ଯ (U+0B2F) after a hasanta is the same ya-phala as ୟ (U+0B5F).
        self.assertEqual(odia("ଧନ୍ଯ"), odia("ଧନ୍ୟ"))
        self.assertEqual(odia("ଧନ୍ଯ")[0], "dhanya")
        self.assertEqual(odia("ଯାଏ")[0], "jāe")

    def test_a_zero_width_joiner_is_not_read(self):
        for word in ("\u200cଘର", "\u200dଘର", "ଘ\u200cର", "ଘର\u200d"):
            with self.subTest(word=word):
                self.assertEqual(odia(word), odia("ଘର"))
        self.assertEqual(odia("ମୁଁ \u200cଘର")[0], "mũ ghara")

    def test_the_digits_and_the_danda(self):
        self.assertEqual(odia("୧୨୩")[0], "123")
        self.assertEqual(odia("ହଁ।")[0], "hã.")


class OdiaHintTest(unittest.TestCase):
    def test_a_hint_that_types_the_final_a_keeps_it(self):
        self.assertEqual(odia("ଘର", "ghara"), ("ghara", "ɡʱɔɾɔ"))

    def test_a_hint_without_it_drops_it(self):
        # Fast speech and loanwords drop some (Wiktionary: ମିଶର /misɔr/,
        # ଫୋନ /pʰon̪/); the hint is how a card records such a word.
        self.assertEqual(odia("ଘର", "ghar"), ("ghar", "ɡʱɔɾ"))
        self.assertEqual(odia("ଫୋନ", "phon"), ("phon", "pʰon̪"))

    def test_without_a_hint_every_inherent_vowel_is_said(self):
        self.assertEqual(odia("ଫୋନ"), ("phona", "pʰon̪ɔ"))

    def test_a_hint_that_does_not_fit_is_reported(self):
        t = transcribe("ଘର", "or", "xyz qq")
        self.assertFalse(t.fitted)
        self.assertEqual(t.ipa, "ɡʱɔɾɔ")
        self.assertFalse(transcribe("ଘର", "or", "zzzzzzzz").fitted)

    def test_a_cards_stored_reading_fits(self):
        t = transcribe("ମୁଁ ଓଡ଼ିଆ ଭାଷା କହେ।", "or",
                       "mũ oṛiā bhāṣā kahe.")
        self.assertTrue(t.fitted)
        self.assertEqual(t.reading, "mũ oṛiā bhāṣā kahe.")

    def test_typed_spelling_of_a_hint(self):
        t = transcribe("ମୁଁ ଘର ଯାଏ।", "or", "mu ghar jae")
        self.assertTrue(t.fitted)
        self.assertEqual(t.ipa, "mũ ɡʱɔɾ d͡ʒae")


if __name__ == "__main__":
    unittest.main()
