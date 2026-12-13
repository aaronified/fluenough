"""Tests for transcribe.py's Afrikaans engine. The expected forms are
Wiktionary's Afrikaans entries (read 2026-12-01), written with the engine's
one spelling of each sound (x for χ, iə for ɪə, uə for ʊə)."""

import unittest

from transcribe import CannotRead, afrikaans_ipa, transcribe


class AfrikaansTest(unittest.TestCase):
    def check(self, table):
        for word, ipa in table:
            with self.subTest(word=word):
                self.assertEqual(afrikaans_ipa(word), ipa)

    def test_the_vowels_and_diphthongs(self):
        self.check((("kat", "kat"), ("melk", "mɛlk"), ("kind", "kənt"),
                    ("hond", "ɦɔnt"), ("lê", "lɛː"), ("môre", "ˈmɔːrə"),
                    ("tee", "tiə"), ("groot", "xruət"), ("boek", "buk"),
                    ("uur", "yr"), ("kleur", "kliør"), ("klein", "kləin"),
                    ("vyf", "fəif"), ("jou", "jœu"), ("huis", "ɦœis"),
                    ("koei", "kui"), ("mooi", "moːi"), ("braai", "brɑːi"),
                    ("sneeu", "sniu"), ("voël", "fuəl")))

    def test_the_consonants(self):
        self.check((("goed", "xut"), ("dag", "dax"), ("wat", "vat"),
                    ("vier", "fir"), ("bank", "baŋk"), ("sing", "səŋ"),
                    ("sjoe", "ʃu"), ("ertjie", "ˈɛrki"),
                    ("bietjie", "ˈbiki"), ("hy", "ɦəi")))

    def test_a_single_vowel_is_long_when_a_stressed_syllable_is_open(self):
        self.check((("water", "ˈvɑːtər"), ("sewe", "ˈsiəvə"),
                    ("lewe", "ˈliəvə"), ("nege", "ˈniəxə"),
                    ("ja", "jɑː")))
        # a double consonant or a cluster closes the syllable
        self.check((("jammer", "ˈjamər"), ("lekker", "ˈlɛkər"),
                    ("hulle", "ˈɦœlə"), ("dankie", "ˈdaŋki")))

    def test_b_and_d_are_voiceless_at_the_end_of_a_word_or_cluster(self):
        self.check((("geld", "xɛlt"), ("aand", "ɑːnt"),
                    ("landbou", "ˈlantbœu"), ("liefde", "ˈlifdə")))

    def test_stress_is_on_the_first_syllable_after_an_unstressed_prefix(self):
        self.check((("moeder", "ˈmudər"), ("suiker", "ˈsœikər"),
                    ("gebruik", "xəˈbrœik"), ("begin", "bəˈxən"),
                    ("verstaan", "fərˈstɑːn"), ("verskoon", "fərˈskuən")))
        # bergwind begins like a prefix and is not one
        self.assertEqual(afrikaans_ipa("bergwind"), "ˈbɛrxvənt")

    def test_a_word_of_one_syllable_has_no_mark(self):
        self.assertNotIn("ˈ", afrikaans_ipa("kat"))
        self.assertNotIn("ˈ", afrikaans_ipa("ek weet nie"))

    def test_the_article_and_a_phrase(self):
        self.assertEqual(afrikaans_ipa("'n appel"), "ə ˈapəl")
        self.assertEqual(afrikaans_ipa("Ek is lekker."), "ɛk əs ˈlɛkər")
        self.assertEqual(afrikaans_ipa("goeie môre"), "ˈxuiə ˈmɔːrə")

    def test_a_word_by_hand_where_the_rules_do_not_reach(self):
        self.check((("hallo", "ɦaˈləu"), ("asseblief", "asəˈblif"),
                    ("totsiens", "tɔtˈsins"), ("baie", "ˈbɑjə")))

    def test_loan_words_and_contractions_are_read_from_the_entries(self):
        self.check((("lemoen", "ləˈmun"), ("tamatie", "taˈmɑːti"),
                    ("rivier", "rəˈfiːr"), ("polisie", "puəˈlisi"),
                    ("kombuis", "kɔmˈbœis"), ("hospitaal", "ˈɦɔspitɑːl"),
                    ("restaurant", "rɛstuˈrant"), ("dis", "dəs"),
                    ("s'n", "sən"), ("g'n", "xən"), ("hy's", "ɦəis"),
                    ("veiligheid", "ˈfəiləxɦəit"), ("ghong", "ɡɔŋ")))

    def test_common_words_read_from_their_entries(self):
        self.check((("oranje", "oˈrɑɲə"), ("korrek", "kɔˈrɛk"),
                    ("presies", "prəˈsis"), ("eenvoudig", "iənˈfœudəx"),
                    ("vanaand", "fəˈnɑːnt"), ("oormôre", "uərˈmɔːrə"),
                    ("vandeesweek", "fənˈdiəsviək"),
                    ("telefoneer", "tiələfuəˈniər"),
                    ("arriveer", "ariˈfiər"), ("fabriek", "faˈbrik"),
                    ("adres", "aˈdrɛs"), ("jogurt", "ˈjoxœrt"),
                    ("aandete", "ˈɑːntiətə"), ("pampoen", "pamˈpun"),
                    ("papier", "paˈpiːr"), ("motor", "ˈmuətər"),
                    ("onderbroek", "ˈɔnərbruk"), ("vloer", "flur"),
                    ("horlosie", "ɦɔrˈluəsi"), ("koerant", "kuˈrant"),
                    ("sambreel", "samˈbriəl"), ("foto", "ˈfuətuə"),
                    ("olifant", "ˈuəlifant"), ("arm", "ɑrm"),
                    ("skootrekenaar", "ˈskuətriəkənɑːr")))

    def test_kamer_is_long_in_a_compound_too(self):
        self.check((("kamer", "ˈkɑːmər"), ("slaapkamer", "ˈslɑːpkɑːmər"),
                    ("sitkamer", "ˈsətkɑːmər")))

    def test_a_hint_stands_for_the_word_if_it_fits(self):
        t = transcribe("natuur", "af", "/naˈtyr/")
        self.assertEqual((t.ipa, t.fitted), ("naˈtyr", True))
        t = transcribe("goed dag", "af", "/χut ˈdaχ/")
        self.assertEqual((t.ipa, t.fitted), ("xut ˈdax", True))
        t = transcribe("natuur", "af", "naˈtyr nog")      # two words, one
        self.assertEqual((t.ipa, t.fitted), ("ˈnɑːtyr", False))

    def test_the_dispatch_keeps_the_text_as_its_reading(self):
        t = transcribe("dankie", "af")
        self.assertEqual((t.reading, t.ipa, t.fitted),
                         ("dankie", "ˈdaŋki", True))

    def test_a_letter_afrikaans_does_not_use_is_refused(self):
        for bad in ("straße", "a1", "ಕನ್ನಡ", "señor"):
            with self.subTest(bad=bad):
                with self.assertRaises(CannotRead):
                    afrikaans_ipa(bad)

    def test_the_known_limits(self):
        # Each is a word the rules read otherwise than Wiktionary does; the
        # section header of tools/transcribe.py names the cause. A card with
        # one is given a hint or an entry of _AF_WORDS.
        limits = {
            "natuur": ("ˈnɑːtyr", "naˈtyr"),           # a loan word's stress
            "kapel": ("ˈkɑːpəl", "kaˈpɛl"),
            "hertog": ("ɦərˈtɔx", "ˈɦɛrtɔx"),         # a root like a prefix
            "werk": ("vɛrk", "vɛːrk"),                 # length before r + C
            "lekker": ("ˈlɛkər", "ˈlækər"),            # the variant æ
        }
        for word, (engine, wiktionary) in limits.items():
            with self.subTest(word=word):
                self.assertEqual(afrikaans_ipa(word), engine)
                self.assertNotEqual(engine, wiktionary)


if __name__ == "__main__":
    unittest.main()
