#!/usr/bin/env python3
"""Tests for the dictionary pipeline (tools/dictionary_*.py): the config, the
search and sort keys, fetch's cutting of a kaikki line, the converter, the
engines' IPA, the pack builder, the reference reader and the gates. They run
on a few real Spanish entries from kaikki.org's extract
(tools/fixtures/dictionary/); nothing is downloaded.

Stdlib `unittest` plus PyYAML, like the tools.
"""

from __future__ import annotations

import unicodedata
import bz2
import copy
import gzip
import hashlib
import io
import json
import sys
import tarfile
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import dictionary_build as db  # noqa: E402
import dictionary_convert as dc  # noqa: E402
import dictionary_examples as dx  # noqa: E402
import dictionary_fetch as df  # noqa: E402
import dictionary_index as di  # noqa: E402
import dictionary_lib as dl  # noqa: E402
import dictionary_normalise as dn  # noqa: E402
import dictionary_pack as dp  # noqa: E402
import dictionary_lexemes as dlx  # noqa: E402
import dictionary_translations as dtr  # noqa: E402
import dictionary_validate as dv  # noqa: E402

FIX = Path(__file__).resolve().parent / "fixtures" / "dictionary"


def lean() -> list[dict]:
    return [json.loads(line) for line in (FIX / "es-lean.jsonl").read_text(encoding="utf-8").splitlines()]


class ConfigTest(unittest.TestCase):
    def test_spanish_config_loads(self):
        cfg = dl.load_config("es")
        self.assertEqual(cfg["language"], "es")

    def test_every_shipped_config_loads(self):
        for p in sorted(dl.LANGS_DIR.glob("*.yaml")):
            self.assertEqual(dl.load_config(p)["language"], p.stem)

    def test_bad_configs_are_refused(self):
        cfg = dl.load_config("es")
        for mutate in (lambda c: c.pop("pack"),
                       lambda c: c["sources"].pop("wiktionary"),
                       lambda c: c["collation"].update(alphabet=["a", "a"]),
                       lambda c: c["collation"].update(sort="reading"),
                       lambda c: c.update(scripts=["latin"]),
                       lambda c: c["filters"].pop("pos")):
            bad = copy.deepcopy(cfg)
            mutate(bad)
            with self.assertRaises(dl.ConfigError):
                dl.check_config(bad)


class WordsTest(unittest.TestCase):
    def setUp(self):
        self.cfg = dl.load_config("es")

    def test_fold_strips_accents_and_case(self):
        self.assertEqual(dl.fold("Niño", self.cfg), "nino")
        self.assertEqual(dl.fold("HABLÉ", self.cfg), "hable")

    def test_fold_keeps_marks_when_they_are_letters(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["search"]["strip_marks"] = False
        self.assertEqual(dl.fold("Niño", cfg), "niño")

    def test_script_gate(self):
        self.assertTrue(dl.script_ok("niño", self.cfg))
        self.assertTrue(dl.script_ok("a pie", self.cfg))
        self.assertFalse(dl.script_ok("日本", self.cfg))
        self.assertFalse(dl.script_ok("24/7", self.cfg))
        self.assertFalse(dl.script_ok("привет", self.cfg))

    def test_collation_puts_enye_after_n_and_accents_second(self):
        col = dl.Collator(self.cfg)
        words = ["ñu", "nube", "oso", "noche", "ñandú", "nada", "nadá"]
        self.assertEqual(sorted(words, key=col.key),
                         ["nada", "nadá", "noche", "nube", "ñandú", "ñu", "oso"])

    def test_jump_letters(self):
        col = dl.Collator(self.cfg)
        self.assertEqual(col.letter("ñu"), "ñ")
        self.assertEqual(col.letter("Árbol"), "a")
        self.assertEqual(col.letter("1º"), "#")


class CollationSortTest(unittest.TestCase):
    def cfg(self, sort=None):
        cfg = {"collation": {"alphabet": ["ᄀ", "ᄂ", "가"]}}
        if sort:
            cfg["collation"]["sort"] = sort
        return cfg

    def test_codepoint_nfc_sorts_hangul_by_syllable(self):
        words = ["각", "가나", "나"]
        self.assertEqual(sorted(words, key=dl.Collator(self.cfg("codepoint-nfc")).key),
                         ["가나", "각", "나"])
        # NFD: jamo code points, which put the final consonant after a vowel
        self.assertEqual(sorted(words, key=dl.Collator(self.cfg("nfd")).key),
                         ["가나", "각", "나"])
        # the default is the initials-only order this key replaces
        self.assertEqual(sorted(words, key=dl.Collator(self.cfg()).key)[0], "각")

    def test_default_is_unchanged(self):
        for cfg in (self.cfg(), self.cfg("alphabet")):
            col = dl.Collator(cfg)
            self.assertEqual(col.key("각"), dl.Collator(self.cfg()).key("각"))
        es = dl.load_config("es")
        self.assertEqual(sorted(["ñu", "nube", "oso"], key=dl.Collator(es).key),
                         ["nube", "ñu", "oso"])

    def test_jump_letter_ignores_the_sort_key(self):
        cfg = {"collation": {"alphabet": ["a", "b"], "sort": "codepoint-nfc"}}
        col = dl.Collator(cfg)
        self.assertEqual(col.letter("banana"), "b")
        self.assertEqual(col.letter("zebra"), "#")
        self.assertEqual(col.letter("각"), "#")

    def test_bad_sort_value_is_refused(self):
        cfg = dl.load_config("es")
        cfg["collation"]["sort"] = "unicode"
        with self.assertRaises(dl.ConfigError):
            dl.check_config(cfg)
        cfg["collation"]["sort"] = "codepoint-nfc"
        dl.check_config(cfg)


class FetchTest(unittest.TestCase):
    def test_prune_keeps_only_the_language_and_the_fields_read(self):
        cfg = dl.load_config("es")
        lines = [json.loads(x) for x in (FIX / "es-raw.jsonl").read_text(encoding="utf-8").splitlines()]
        kept = [df.prune(r, cfg) for r in lines]
        words = [k["word"] for k in kept if k]
        # The proper noun (pos name) and the English line are not for this pack.
        self.assertEqual(words, [lines[0]["word"], lines[1]["word"]])
        for k in kept:
            if k:
                self.assertNotIn("sounds", k)
                self.assertNotIn("etymology_templates", k)
                self.assertNotIn("head_templates", k)

    def test_fetch_from_a_local_file_writes_extract_and_sources(self):
        cfg = dl.load_config("es")
        with tempfile.TemporaryDirectory() as d:
            out = Path(d) / "x.jsonl.gz"
            counts = df.fetch_wiktionary(cfg, out, str(FIX / "es-raw.jsonl"))
            self.assertEqual(counts["lines_read"], 4)
            self.assertEqual(counts["lines_kept"], 2)
            self.assertEqual(len(list(dl.read_jsonl_gz(out))), 2)


class TranslationsTest(unittest.TestCase):
    """Words listed only in English entries' translation tables (source `x`)."""

    def setUp(self):
        self.cfg = dl.load_config("kn")

    def rows(self):
        return [
            {"w": "ಜೇನು", "en": "honey", "pos": "noun", "sense": "sweet fluid", "tags": []},
            {"w": "ನೀರು", "en": "water", "pos": "noun"},                      # has its own entry
            {"w": "ಮನೆ ತೋಟ", "en": "garden house", "pos": "noun"},
            {"w": "ತೋಟ", "en": "kick the bucket", "pos": "phrase"},            # idiom: skipped
            {"w": "ಅಜ್ಜ", "en": "grandfather", "pos": "name"},                # proper noun: skipped
            {"w": "honey", "en": "honey", "pos": "noun"},                      # Latin letters: skipped
            {"w": "ಜೇನು", "en": "nectar", "pos": "noun", "sense": "nectar of a flower"},    # second sense, same word
        ]

    def test_only_unlisted_words_become_entries_with_the_source_mark(self):
        recs, rep = dtr.build(self.cfg, self.rows(), {"ನೀರು"})
        self.assertEqual([r["word"] for r in recs], ["ಜೇನು", "ಮನೆ ತೋಟ"])
        self.assertTrue(all(r["src"] == "x" for r in recs))
        self.assertEqual([s["glosses"][0] for s in recs[0]["senses"]], ["honey", "nectar"])
        self.assertEqual(recs[0]["senses"][0]["tags"], ["sweet fluid"])
        self.assertNotIn("tags", recs[0]["senses"][1])     # the tag only repeats the gloss
        self.assertEqual(rep["skipped"]["already has its own entry or is a form"], 1)

    def test_the_converter_keeps_the_mark_and_the_validator_accepts_it(self):
        recs, _ = dtr.build(self.cfg, self.rows(), set())
        entries, _ = dc.convert(self.cfg, recs)
        self.assertTrue(entries and all(e["src"] == "x" for e in entries))
        err, _ = dv.validate_entries(self.cfg, entries)
        self.assertFalse(err.items, err.items)
        bad = copy.deepcopy(entries[0])
        bad["src"] = "z"
        err = dv.Errors()
        dv.check_entry(bad, self.cfg, err, packed=False, sources={"w", "x"})
        self.assertTrue(err.items)


class LexemesTest(unittest.TestCase):
    """Entries from Wikidata lexemes (source `d`)."""

    def lexemes(self):
        def lx(i, cuneiform, latin, cat, glosses):
            return {"id": i, "lexicalCategory": cat,
                    "lemmas": {"sux-xsux": {"value": cuneiform}, "sux-latn": {"value": latin}},
                    "senses": [{"glosses": {"en": {"value": g}}} for g in glosses]}
        return [lx("L1", "\U00012022\U00012004", "zeh", "Q1084", ["piglet"]),
                lx("L2", "\U00012022\U00012004", "zeh", "Q1084", ["young pig", "piglet"]),
                lx("L3", "\U00012000", "a", "Q147276", ["water"]),            # proper noun: not kept
                lx("L4", "\U00012001", "ab", "Q1084", [])]                    # no English gloss

    def test_lexemes_become_entries_with_source_id_and_transliteration(self):
        cfg = dl.load_config("sux")
        recs, rep = dlx.build(cfg, self.lexemes(), set())
        self.assertEqual(len(recs), 1)
        r = recs[0]
        self.assertEqual((r["src"], r["sr"], r["rd"]), ("d", "L1", "zeh"))
        self.assertEqual([s["glosses"][0] for s in r["senses"]], ["piglet", "young pig"])
        entries, _ = dc.convert(cfg, recs)
        self.assertEqual((entries[0]["src"], entries[0]["sr"], entries[0]["rd"]), ("d", "L1", "zeh"))
        err, _ = dv.validate_entries(cfg, entries)
        self.assertFalse(err.items, err.items)

    def test_a_word_with_its_own_page_is_skipped(self):
        cfg = dl.load_config("sux")
        recs, rep = dlx.build(cfg, self.lexemes(), {"\U00012022\U00012004"})
        self.assertEqual(recs, [])
        self.assertEqual(rep["skipped"]["already has its own entry or is a form"], 2)


class ConvertTest(unittest.TestCase):
    def setUp(self):
        self.cfg = dl.load_config("es")
        self.entries, self.report = dc.convert(self.cfg, lean())
        self.by_id = {e["id"]: e for e in self.entries}

    def test_a_form_of_another_word_is_never_an_entry(self):
        ids = set(self.by_id)
        self.assertNotIn("pies#noun", ids)
        self.assertNotIn("hablé#verb", ids)
        self.assertNotIn("hable#verb", ids)
        forms = {f[0] for f in self.by_id["hablar#verb"]["fm"]}
        self.assertIn("hablé", forms)
        self.assertIn("hable", forms)
        self.assertIn("pies", {f[0] for f in self.by_id["pie#noun"]["fm"]})

    def test_homographs_with_one_part_of_speech_are_merged(self):
        pie = self.by_id["pie#noun"]
        self.assertEqual(len([e for e in self.entries if e["id"] == "pie#noun"]), 1)
        glosses = [s["g"] for s in pie["s"]]
        self.assertIn("foot (a part of the body)", glosses)
        self.assertTrue(any("pie" in g.split() for g in glosses))

    def test_gender_and_examples_come_from_the_source(self):
        pie = self.by_id["pie#noun"]
        self.assertEqual(pie["g"], "m")
        ex = pie["s"][0]["ex"][0]
        self.assertEqual(ex["t"], "Deja de poner los pies en la mesa.")
        self.assertEqual(ex["s"], "w")
        self.assertLessEqual(sum(len(s.get("ex", [])) for s in pie["s"]),
                             self.cfg["filters"]["max_examples_per_entry"])

    def test_offensive_and_obsolete_senses_are_dropped_and_counted(self):
        self.assertNotIn("gringo#noun", self.by_id)
        self.assertNotIn("absconder#verb", self.by_id)
        reasons = self.report["skipped"]
        self.assertIn("sense dropped: tagged derogatory", reasons)
        self.assertIn("sense dropped: tagged obsolete", reasons)
        perro = self.by_id["perro#noun"]
        self.assertFalse(any("derogatory" in s.get("t", []) for s in perro["s"]))

    def test_forms_are_capped_and_unique(self):
        rows = self.by_id["hablar#verb"]["fm"]
        self.assertLessEqual(len(rows), self.cfg["filters"]["max_forms"])
        self.assertEqual(len({(f[0], tuple(f[1])) for f in rows}), len(rows))
        self.assertFalse(any("canonical" in f[1] for f in self.by_id["a#prep"]["fm"]))

    def test_no_pronunciation_is_read_from_the_source(self):
        for e in self.entries:
            for k in ("ipa", "ph", "rd"):
                self.assertNotIn(k, e)

    def test_etymology_outline_is_removed(self):
        text = ("Etymology tree\nProto-Indo-European *ped-\nLatin pedem\nSpanish pie\n"
                "Inherited from Latin pedem. Cognate with Catalan peu.")
        self.assertEqual(dc.clean_etymology(text, "pie", "Spanish", 500),
                         "Inherited from Latin pedem. Cognate with Catalan peu.")
        self.assertEqual(dc.clean_etymology("From Latin.", "x", "Spanish", 500), "From Latin.")
        self.assertIsNone(dc.clean_etymology("", "x", "Spanish", 500))
        long = "Word one. " * 100
        self.assertLessEqual(len(dc.clean_etymology(long, "x", "Spanish", 100)), 100)


class ExamplesTest(unittest.TestCase):
    def setUp(self):
        self.cfg = nogloss(dl.load_config("es"))
        self.entries, _ = dc.convert(self.cfg, lean())
        self.before = copy.deepcopy(self.entries)
        self.stats = dx.link(self.cfg, self.entries, pairs())
        self.by_id = {e["id"]: e for e in self.entries}

    def texts(self, id_):
        return [x["t"] for x in self.by_id[id_].get("ex", [])]

    def test_sentences_are_linked_by_headword_and_by_form(self):
        self.assertIn("¿Por qué no nos vamos a casa?", self.texts("casa#noun"))
        self.assertIn("Mi mamá se fijó que mis pies no estaban limpios.", self.texts("pie#noun"))
        self.assertTrue(any("habla" in t.lower() for t in self.texts("hablar#verb")))

    def test_a_headword_match_wins_over_a_form_match(self):
        # niña's table has the row `niño` (masculine); a sentence with niño is niño's.
        self.assertTrue(self.texts("niño#noun"))
        self.assertEqual(self.texts("niña#noun"), [])

    def test_at_most_the_cap_and_each_keeps_its_credit(self):
        cap = self.cfg["examples"]["tatoeba"]["max_per_entry"]
        for e in self.entries:
            self.assertLessEqual(len(e.get("ex", [])), cap)
            for x in e.get("ex", []):
                self.assertEqual(x["s"], "t")
                self.assertIsInstance(x["id"], int)
                self.assertIsInstance(x["tid"], int)
                self.assertTrue(x["by"] and x["tr"])

    def test_wiktionarys_own_examples_stay_where_they_were(self):
        for old, new in zip(self.before, self.entries):
            self.assertEqual(old["s"], new["s"])
        self.assertTrue(any("ex" in s for s in self.by_id["pie#noun"]["s"]))

    def test_the_same_input_gives_the_same_examples(self):
        again, _ = dc.convert(self.cfg, lean())
        dx.link(self.cfg, again, list(reversed(pairs())))
        self.assertEqual([e.get("ex") for e in again], [e.get("ex") for e in self.entries])

    def test_a_word_with_no_exact_match_is_found_by_its_folded_key(self):
        entries, _ = dc.convert(self.cfg, lean())
        dx.link(self.cfg, entries, [{"id": 1, "t": "Mi nino come pan hoy.", "tid": 2, "tr": "x", "by": "a"}])
        self.assertEqual([e["id"] for e in entries if "ex" in e], ["niño#noun"])

    def test_the_report_counts_coverage(self):
        self.assertEqual(self.stats["entries"], len(self.entries))
        self.assertGreater(self.stats["entries_with_tatoeba_examples"], 0)
        self.assertLessEqual(self.stats["entries_with_any_example"], len(self.entries))


def nogloss(cfg: dict) -> dict:
    """The config with the gloss-and-translation check off, for tests of the
    other linking rules, whose fake entries and sentences say nothing alike."""
    c = copy.deepcopy(cfg)
    c["examples"]["tatoeba"]["require_gloss_match"] = False
    return c


def fake(h, pos, forms=(), senses=None, **kw):
    """A converter-shaped entry for the linking tests."""
    e = {"id": f"{h}#{pos}", "h": h, "p": pos, "s": senses or [{"g": "x"}]}
    if forms:
        e["fm"] = [[f, ["plural"]] for f in forms]
    e.update(kw)
    return e


def pair(i, text, tr="A sentence.", by="Ann"):
    return {"id": i, "t": text, "tid": i + 1000, "tr": tr, "by": by}


class LinkingPrecisionTest(unittest.TestCase):
    def setUp(self):
        self.cfg = nogloss(dl.load_config("es"))

    def linked(self, entries, sentences):
        dx.link(self.cfg, entries, sentences)
        return {e["id"]: [x["t"] for x in e.get("ex", [])] for e in entries}

    def test_a_form_held_by_two_entries_links_to_neither(self):
        entries = [fake("pie", "noun", ["pies"]), fake("piar", "verb", ["pies"])]
        got = self.linked(entries, [pair(1, "Tengo los pies muy fríos hoy.")])
        self.assertEqual(got, {"pie#noun": [], "piar#verb": []})

    def test_a_form_held_by_one_entry_links(self):
        entries = [fake("pie", "noun", ["pies"]), fake("piar", "verb", ["pían"])]
        got = self.linked(entries, [pair(1, "Tengo los pies muy fríos hoy.")])
        self.assertEqual(got["pie#noun"], ["Tengo los pies muy fríos hoy."])

    def test_a_word_inside_a_longer_match_is_not_linked_on_its_own(self):
        entries = [fake("a ciegas", "adv"), fake("ciegas", "adj"), fake("cegar", "verb", ["ciegas"])]
        got = self.linked(entries, [pair(1, "Siempre cita a ciegas a los autores.")])
        self.assertEqual(got["a ciegas#adv"], ["Siempre cita a ciegas a los autores."])
        self.assertEqual(got["ciegas#adj"], [])
        self.assertEqual(got["cegar#verb"], [])

    def test_a_lone_interjection_or_particle_is_not_linked_by_its_headword(self):
        entries = [fake("nombre", "intj"), fake("nombrar", "verb", ["nombre"]), fake("casa", "noun")]
        got = self.linked(entries, [pair(1, "Su nombre no está en la lista."),
                                    pair(2, "Vamos a casa ahora mismo.")])
        self.assertEqual(got["nombre#intj"], [])
        # `nombre` is a headword, so it does not fall through to being a form of nombrar.
        self.assertEqual(got["nombrar#verb"], [])
        self.assertEqual(got["casa#noun"], ["Vamos a casa ahora mismo."])

    def test_a_multi_word_phrase_is_still_linked(self):
        entries = [fake("pelea de gallos", "phrase")]
        got = self.linked(entries, [pair(1, "Le gustan las peleas de gallos y la pelea de gallos.")])
        self.assertTrue(got["pelea de gallos#phrase"])

    def test_a_capitalised_word_is_a_name_or_a_sentence_start_and_is_not_linked(self):
        entries = [fake("isa", "noun"), fake("lunes", "noun")]
        got = self.linked(entries, [pair(1, "Los musulmanes llaman Isa a Jesús."),
                                    pair(2, "Isa es una danza canaria muy antigua."),
                                    pair(3, "Dicen que la isa es una danza antigua."),
                                    pair(4, "Lunes es el primer día de la semana.")])
        self.assertEqual(got["isa#noun"], ["Dicen que la isa es una danza antigua."])
        self.assertEqual(got["lunes#noun"], [])

    def test_a_capitalised_headword_still_links(self):
        entries = [fake("Internet", "noun")]
        got = self.linked(entries, [pair(1, "Mucha gente usa Internet cada día.")])
        self.assertTrue(got["Internet#noun"])

    def test_a_sentence_with_the_word_once_beats_one_with_it_twice(self):
        cfg = nogloss(self.cfg)
        cfg["examples"]["tatoeba"]["max_per_entry"] = 1
        entries = [fake("casa", "noun")]
        dx.link(cfg, entries, [pair(1, "Vi la casa y otra casa muy bonita."),
                               pair(2, "Vi la casa y otra amiga muy bonita."),
                               pair(3, "Mi amiga vive aquí con otra amiga."),
                               pair(4, "Tu amiga vive allí con otra amiga.")])
        self.assertEqual([x["id"] for x in entries[0]["ex"]], [2])

    def test_an_unaccented_word_is_a_headword_not_a_form_of_another(self):
        entries = [fake("máquina", "noun"), fake("maquinar", "verb", ["maquina"])]
        got = self.linked(entries, [pair(1, "Sabes quien inventó esta maquina hoy.")])
        self.assertEqual(got["maquinar#verb"], [])
        self.assertEqual(len(got["máquina#noun"]), 1)

    def test_homographs_of_several_parts_of_speech_go_to_the_fullest_entry(self):
        entries = [fake("mayor", "noun", senses=[{"g": "major"}]),
                   fake("mayor", "adj", senses=[{"g": "older"}, {"g": "bigger"}, {"g": "main"}])]
        got = self.linked(entries, [pair(1, "Mi hermana mayor se casó ayer mismo.")])
        self.assertEqual(got["mayor#noun"], [])
        self.assertTrue(got["mayor#adj"])

    def test_an_accented_word_is_not_folded_into_another_word(self):
        entries = [fake("alquilo", "noun")]
        got = self.linked(entries, [pair(1, "Tom alquiló una oficina grande."),
                                    pair(2, "Tom compró un alquilo muy raro.")])
        self.assertEqual(got["alquilo#noun"], ["Tom compró un alquilo muy raro."])

    def test_a_sensitive_entry_gets_no_tatoeba_and_still_makes_a_form_ambiguous(self):
        entries = [fake("polla", "noun", ["pollas"], sx=True), fake("gallina", "noun", ["pollas"])]
        got = self.linked(entries, [pair(1, "Ellos compraron dos pollas hoy mismo.")])
        self.assertEqual(got, {"polla#noun": [], "gallina#noun": []})


class GlossMatchTest(unittest.TestCase):
    def setUp(self):
        self.cfg = dl.load_config("es")

    def link(self, entries, sentence, translation):
        dx.link(self.cfg, entries, [pair(1, sentence, translation)])
        return {e["id"]: [x["t"] for x in e.get("ex", [])] for e in entries}

    def test_the_translation_must_say_what_the_entry_says(self):
        joke = fake("vaya", "noun", senses=[{"g": "joke; taunt"}])
        self.assertEqual(self.link([joke], "Espero que os vaya bien a todos.", "I hope you are all well."),
                         {"vaya#noun": []})
        joke = fake("vaya", "noun", senses=[{"g": "joke; taunt"}])
        self.assertTrue(self.link([joke], "Fue una vaya muy buena de Tom.", "That was a good joke by Tom.")["vaya#noun"])

    def test_a_regular_ending_is_allowed_and_a_synonym_is_not(self):
        talk = fake("hablar", "verb", ["habla"], senses=[{"g": "to talk; to speak"}])
        self.assertTrue(self.link([talk], "Mi madre siempre habla mucho.", "My mother is always talking a lot.")["hablar#verb"])
        house = fake("casa", "noun", senses=[{"g": "house"}])
        self.assertEqual(self.link([house], "Voy a casa ahora mismo.", "I am going home right now.")["casa#noun"], [])

    def test_the_parenthesised_explanation_does_not_count(self):
        foot = fake("pie", "noun", senses=[{"g": "foot (a part of the body)"}])
        self.assertEqual(self.link([foot], "Mi pie está en la cama.", "My body is in bed.")["pie#noun"], [])

    def test_the_matching_function(self):
        self.assertTrue(dl.gloss_matches({"talk"}, {"talking"}))
        self.assertTrue(dl.gloss_matches({"hope"}, {"hoping"}))
        self.assertTrue(dl.gloss_matches({"stop"}, {"stopped"}))
        self.assertFalse(dl.gloss_matches({"star"}, {"start"}))
        self.assertFalse(dl.gloss_matches({"term"}, {"terminal"}))
        self.assertEqual(dl.gloss_content_words("to talk (about things) and the house"), {"talk", "house"})


class BlockerTest(unittest.TestCase):
    def setUp(self):
        self.cfg = dl.load_config("es")
        self.b = dl.Blocker(self.cfg)

    def test_the_languages_words_are_blocked_after_folding(self):
        for text in ("Tom es un maricón.", "¡Me ha agarrado el CULO!", "Él tiene una polla gigante.",
                     "Chinga tu madre.", "Me encanta el sexo anal.", "Habló del suicidio de su amigo."):
            self.assertIsNotNone(self.b.reason(text, "t"), text)

    def test_ordinary_words_stay(self):
        for text in ("Voy a matar el tiempo.", "Los huevos están fríos.", "El tren está retrasado.",
                     "Tom compró una verdura.", "Siente vergüenza.", "Mi madre es profesora."):
            self.assertIsNone(self.b.reason(text, "t"), text)

    def test_the_translation_is_checked_in_english(self):
        self.assertIsNotNone(self.b.reason("He was raped.", "tr"))
        self.assertIsNotNone(self.b.reason("Tatoeba is a great site.", "tr"))
        self.assertIsNone(self.b.reason("I will kill time.", "tr"))
        self.assertIsNone(self.b.reason("Take the sexton's key.", "tr"))

    def test_self_harm_and_cruelty_are_blocked_in_both_languages(self):
        for text in ("Tom se ahorcó en su celda.", "El Hombre de Jengibre se colgó de un árbol.",
                     "Estaba a punto de quitarse la vida.", "Ahorcó a un gato.",
                     "Quiere matarse.", "Se mató anoche."):
            self.assertIsNotNone(self.b.reason(text, "t"), text)
        for text in ("Tom hanged himself in his cell.", "He was about to kill himself.",
                     "Go kill yourself.", "She took her own life.", "He strangled a cat.",
                     "The Gingerbread Man hanged himself."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)
        for text in ("Cuelga la ropa en el armario.", "Voy a matar el tiempo."):
            self.assertIsNone(self.b.reason(text, "t"), text)
        for text in ("They hung the picture on the wall.", "He killed the engine.", "Don't choke on the bone."):
            self.assertIsNone(self.b.reason(text, "tr"), text)

    def test_the_link_domains_come_from_the_config(self):
        self.assertIsNone(dl.Blocker({**self.cfg, "examples": {**self.cfg["examples"], "link_tlds": []}})
                          .reason("Visita ejemplo.mx hoy.", "t"))
        self.assertIsNotNone(self.b.reason("Visita ejemplo.mx hoy.", "t"))
        self.assertIsNotNone(self.b.reason("Visit example.com today.", "tr"))

    def test_addresses_links_and_numbers_are_blocked(self):
        for text in ("Escribe a tom@example.com ahora.", "Visita www.ejemplo.org hoy.",
                     "Mira https://x.y/z ahora.", "Llama al 1234-1234 ya.", "Cuesta 12345 euros."):
            self.assertIsNotNone(self.b.reason(text, "t"), text)
        self.assertIsNone(self.b.reason("Nació en 1999 y vive aquí.", "t"))

    def test_a_blocked_sentence_is_never_linked_and_is_counted(self):
        entries = [fake("casa", "noun")]
        stats = dx.link(nogloss(self.cfg), entries, [pair(1, "Tom vive en una casa grande."),
                                            pair(2, "Esa casa es un burdel.", "That house is a mess."),
                                            pair(3, "Una casa bonita y grande.", "Tatoeba has a house.")])
        self.assertEqual([x["t"] for x in entries[0]["ex"]], ["Tom vive en una casa grande."])
        self.assertEqual(stats["pairs_blocked"], 2)

    def test_the_converter_drops_a_blocked_wiktionary_example(self):
        rec = {"word": "cosa", "pos": "noun", "lang_code": "es", "forms": [], "senses": [{
            "glosses": ["thing"], "examples": [
                {"text": "Qué puta cosa tan rara.", "translation": "What a weird thing.", "type": "example"},
                {"text": "La cosa está en la mesa.", "translation": "The thing is on the table.",
                 "type": "example"}]}]}
        entries, report = dc.convert(self.cfg, [rec])
        self.assertEqual([x["t"] for x in entries[0]["s"][0]["ex"]], ["La cosa está en la mesa."])
        self.assertIn("example dropped: a blocked word, link or number", report["skipped"])

    def test_an_entry_of_mostly_vulgar_senses_is_sensitive_and_a_word_with_one_is_not(self):
        def rec(word, tag_list):
            return {"word": word, "pos": "noun", "lang_code": "es", "forms": [],
                    "senses": [{"glosses": [f"g{i}"], "tags": t} for i, t in enumerate(tag_list)]}
        entries, _ = dc.convert(self.cfg, [rec("zorro", [["vulgar"], [], ["slur"]]),
                                           rec("perro", [["derogatory"], [], [], []])])
        by = {e["id"]: e for e in entries}
        self.assertTrue(by["zorro#noun"].get("sx"))
        self.assertNotIn("sx", by["perro#noun"])

    def test_the_gate_catches_a_blocked_example_and_a_sensitive_entry_with_tatoeba(self):
        entries, _ = dc.convert(self.cfg, lean())
        dx.link(self.cfg, entries, pairs())
        e = next(e for e in entries if "ex" in e)
        e["ex"][0]["t"] = "Tom es un maricón."
        sense_e = next(x for x in entries if any("ex" in s for s in x["s"]))
        sense_e["s"][0].setdefault("ex", [{"t": "Mira www.x.org ya.", "tr": "Look.", "s": "w"}])
        sense_e["s"][0]["ex"][0]["t"] = "Mira www.x.org ya."
        entries[2]["sx"] = True
        entries[2]["ex"] = [{"t": "Una casa.", "tr": "A house.", "s": "t", "id": 1, "tid": 2}]
        err, _ = dv.validate_entries(self.cfg, entries)
        text = " | ".join(err.items)
        self.assertIn("which no example may", text)
        self.assertIn("e-mail address or a link", text)
        self.assertIn("sensitive entry carries", text)


class KeyOrderTest(unittest.TestCase):
    def test_keys_sort_by_utf16_code_unit_not_by_code_point(self):
        emoji, bmp = "\U0001F600", "\uffff"
        self.assertGreater(emoji, bmp)                       # Python: by code point
        self.assertLess(dl.ukey(emoji), dl.ukey(bmp))        # Dart and JavaScript: surrogates first
        self.assertEqual(sorted(["b", "a", "\u00e9"], key=dl.ukey), ["a", "b", "\u00e9"])


class Bz2StreamTest(unittest.TestCase):
    def lines(self, data: bytes):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "x.bz2"
            p.write_bytes(data)
            return list(df.stream_bz2_lines(str(p), retries=0))

    def test_a_whole_file_and_a_multi_stream_file_are_read_to_the_end(self):
        a = bz2.compress(b"one\ntwo\n")
        b = bz2.compress(b"three\nfour\n")
        self.assertEqual(self.lines(a), ["one", "two"])
        self.assertEqual(self.lines(a + b), ["one", "two", "three", "four"])

    def test_a_truncated_file_fails_loudly(self):
        big = bz2.compress("".join(f"line {i}\n" for i in range(200000)).encode())
        with self.assertRaises(OSError):
            self.lines(big[: len(big) // 2])
        with self.assertRaises(OSError):
            self.lines(bz2.compress(b"one\ntwo\n")[:-3])


class TatoebaFetchTest(unittest.TestCase):
    def test_pairs_are_read_from_the_three_exports(self):
        cfg = dl.load_config("es")
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            (root / "spa").mkdir()
            (root / "eng").mkdir()

            def put(path: Path, rows: list[str]) -> None:
                path.write_bytes(bz2.compress("".join(r + "\n" for r in rows).encode("utf-8")))

            put(root / "spa" / "spa-eng_links.tsv.bz2", ["1\t10", "1\t11", "2\t12", "3\t13", "9\t14"])
            put(root / "spa" / "spa_sentences_detailed.tsv.bz2", [
                "1\tspa\tLa casa es grande.\tAna\t\\N\t2020-01-01",
                "2\tspa\tHola.\t\\N\t\\N\t2020-01-01",
                "3\tspa\t" + "x" * 150 + "\tBo\t\\N\t2020-01-01",
                "4\tspa\tSin traduccion.\tCy\t\\N\t2020-01-01"])
            put(root / "eng" / "eng_sentences_detailed.tsv.bz2", [
                "10\teng\tThe house is big.\tCK\t\\N\t2020-01-01",
                "11\teng\tThe house is large.\tDee\t\\N\t2020-01-01",
                "12\teng\tHello.\t\\N\t\\N\t2020-01-01"])
            out = root / "t.jsonl.gz"
            counts = df.fetch_tatoeba(cfg, out, str(root))
            got = list(dl.read_jsonl_gz(out))
        # The oldest translation; an orphan sentence has no author; too long and
        # untranslated sentences are left out.
        self.assertEqual(got, [
            {"id": 1, "t": "La casa es grande.", "tid": 10, "tr": "The house is big.", "by": "Ana", "tby": "CK"},
            {"id": 2, "t": "Hola.", "tid": 12, "tr": "Hello."}])
        self.assertEqual(counts["pairs_kept"], 2)


class DroppedTagsTest(unittest.TestCase):
    def setUp(self):
        self.cfg = dl.load_config("es")

    def sense(self, **kw):
        return {"glosses": ["a thing"], **kw}

    def convert_one(self, sense):
        rec = {"word": "cosa", "pos": "noun", "lang_code": "es", "forms": [], "senses": [sense]}
        entries, report = dc.convert(self.cfg, [rec])
        return entries, report

    def test_every_dropped_tag_drops_the_sense(self):
        for tag in ("pejorative", "proscribed", "offensive", "ethnic-slur", "vulgar"):
            entries, _ = self.convert_one(self.sense(tags=[tag]))
            self.assertEqual(entries, [], tag)

    def test_raw_tags_are_judged_like_tags(self):
        entries, _ = self.convert_one(self.sense(raw_tags=["Offensive"]))
        self.assertEqual(entries, [])
        entries, _ = self.convert_one(self.sense(raw_tags=["colloquial, vulgar"]))
        self.assertEqual(entries, [])

    def test_a_tag_is_matched_by_its_words(self):
        self.assertEqual(dl.dropped_tags(["ethnic-slur"], ["slur"]), ["slur"])
        self.assertEqual(dl.dropped_tags(["Offensive term"], ["offensive"]), ["offensive"])
        self.assertEqual(dl.dropped_tags(["dated", "uncommon"], self.cfg["filters"]["drop_sense_tags"]), [])

    def test_dated_and_uncommon_senses_are_kept_with_their_tag(self):
        entries, _ = self.convert_one(self.sense(tags=["dated"]))
        self.assertEqual(entries[0]["s"][0]["t"], ["dated"])

    def test_the_gate_catches_a_leaked_tag(self):
        entries, _ = self.convert_one(self.sense(tags=["colloquial"]))
        entries[0]["s"][0]["t"] = ["pejorative"]
        err, _ = dv.validate_entries(self.cfg, entries)
        self.assertTrue(any("pejorative" in m for m in err.items))


class FetchLengthTest(unittest.TestCase):
    class Resp:
        def __init__(self, lines, headers, status=200):
            self.lines, self.headers, self.status = lines, headers, status

        def __enter__(self):
            return self

        def __exit__(self, *a):
            return False

        def __iter__(self):
            return iter(self.lines)

    def test_a_short_stream_is_resumed_and_a_stream_that_stays_short_fails(self):
        import unittest.mock as mock
        data = [b"a\n", b"bb\n", b"ccc\n"]
        calls = []

        def fake(url, offset):
            calls.append(offset)
            if offset == 0:
                return self.Resp(data[:1], {"Content-Length": "9"})
            return self.Resp(data[1:], {"Content-Range": "bytes 2-8/9"}, 206)

        with mock.patch.object(df, "_open", fake), mock.patch.object(df.time, "sleep", lambda s: None):
            self.assertEqual(list(df.stream_lines("u")), data)
        self.assertEqual(calls, [0, 2])
        with mock.patch.object(df, "_open", lambda url, off: self.Resp(data[:1], {"Content-Length": "9"})), \
                mock.patch.object(df.time, "sleep", lambda s: None):
            with self.assertRaises(OSError):
                list(df.stream_lines("u", retries=1))


class NormaliseTest(unittest.TestCase):
    def test_ipa_comes_from_the_apps_engine(self):
        cfg = dl.load_config("es")
        entries, _ = dc.convert(cfg, lean())
        out, report = dn.normalise(cfg, entries)
        by_id = {e["id"]: e for e in out}
        self.assertEqual(by_id["casa#noun"]["ipa"], "ˈkasa")
        self.assertEqual(by_id["niño#noun"]["ipa"], "ˈniɲo")
        self.assertTrue(by_id["casa#noun"]["ph"].startswith("["))
        self.assertEqual(report["stats"]["with ipa"], len(out))

    def test_an_entry_the_engine_cannot_cover_ships_without_ipa_and_is_listed(self):
        cfg = dl.load_config("es")
        entries = [{"id": "x#noun", "h": "x", "p": "noun", "s": [{"g": "x"}]}]
        eng = dn.Engines(cfg)
        eng.transcribe = lambda word, lang: type("T", (), {"ipa": "", "reading": ""})()
        fields, why = eng.one("x")
        self.assertEqual(fields, {})
        self.assertEqual(why, "engine gave no IPA")
        eng.transcribe = lambda word, lang: 1 / 0
        self.assertEqual(eng.one("x")[1], "engine error: ZeroDivisionError")
        self.assertEqual(entries[0].get("ipa"), None)


def pairs() -> list[dict]:
    return [json.loads(line) for line in
            (FIX / "tatoeba-pairs.jsonl").read_text(encoding="utf-8").splitlines()]


def build_fixture_pack(tmp: Path, cfg: dict | None = None):
    cfg = cfg or dl.load_config("es")
    entries, _ = dc.convert(cfg, lean())
    dx.link(cfg, entries, pairs())
    entries, _ = dn.normalise(cfg, entries)
    sources = {"sources": {"wiktionary": {"date": "2026-10-30"}, "tatoeba": {"date": "2026-11-28"}}}
    out = tmp / "es"
    manifest, report = db.build(cfg, entries, sources, out)
    return cfg, manifest, report, out


@unittest.skipUnless((dl.LANGS_DIR / "bn.yaml").exists(), "the Bengali config is not in this branch")
class BengaliTest(unittest.TestCase):
    """The proof run of the pipeline: a second language, with only its config
    (tools/dictionary_langs/bn.yaml). What it needed beyond a config is tested
    here: an Indic script's marks are letters."""

    def setUp(self):
        self.cfg = dl.load_config("bn")

    def test_collation_orders_syllables_and_keeps_the_nukta_letter_together(self):
        col = dl.Collator(self.cfg)
        words = ["কাল", "কলম", "কখন", "অংশ", "অক্ষর", "পড়া", "পথ", "আম"]
        self.assertEqual(sorted(words, key=col.key),
                         ["অংশ", "অক্ষর", "আম", "কখন", "কলম", "কাল", "পড়া", "পথ"])
        # The nukta letter is one unit (base + U+09BC), so পড়া has the letter ড়.
        self.assertEqual(col.letter("ড়াক"), "ড়")
        self.assertEqual(col.letter("ক্ষমা"), "ক")

    def test_search_keys_keep_marks_and_a_latin_reading_is_found_without_its_marks(self):
        self.assertEqual(dl.fold("পড়ে", self.cfg), "পড়ে")
        self.assertEqual(dl.reading_keys("bhāt", self.cfg), ["bhāt", "bhat"])
        self.assertEqual(dl.reading_keys("pôṛe", self.cfg), ["pôṛe", "pore"])
        # Where marks are stripped anyway there is one key.
        self.assertEqual(dl.reading_keys("Niño", dl.load_config("es")), ["nino"])

    def test_a_bengali_word_is_not_cut_at_its_vowel_signs(self):
        self.assertEqual(dx.words("আমি ভাত খাই, পড়া হয়!"), ["আমি", "ভাত", "খাই", "পড়া", "হয়"])
        self.assertEqual(dx.words("¿Por qué?"), ["por", "qué"])

    def test_forms_lose_their_notes_and_romanisations(self):
        rec = {"forms": [
            {"form": "মাসটি (maśṭa (colloquial), maśṭi (formal))", "tags": ["definite", "singular"]},
            {"form": "তারাকে  / tarake", "tags": ["objective"]},
            {"form": "Objective Note: In some dialects"},
            {"form": "maś", "tags": ["romanization"]},
            {"form": "মাসের", "tags": ["genitive"]}]}
        rows = dc.convert_forms(rec, self.cfg, "মাস")
        self.assertEqual(rows, [["মাসটি", ["definite", "singular"]], ["তারাকে", ["objective"]],
                                ["মাসের", ["genitive"]]])


class PackTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.cfg, cls.manifest, cls.report, cls.out = build_fixture_pack(Path(cls.tmp.name))
        cls.pack = dp.Pack(cls.out)

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_tatoeba_examples_are_credited_in_the_manifest_and_the_notice(self):
        self.assertEqual(self.manifest["field_sources"]["ex"], "t")
        self.assertEqual(self.manifest["field_sources"]["s.ex"], "w")
        t = self.manifest["sources"]["t"]
        self.assertEqual((t["licence"], t["dump"]), ("CC BY 2.0 FR", "2026-11-28"))
        text = (self.out / "NOTICE.md").read_text(encoding="utf-8")
        self.assertIn("Tatoeba", text)
        self.assertIn("CC BY 2.0 FR", text)
        e = self.pack.entry(self.pack.lookup("casa")[0]["n"])
        self.assertTrue(e["ex"][0]["id"] and e["ex"][0]["by"])

    def test_the_pack_has_the_documented_files(self):
        names = {p.name for p in self.out.iterdir()}
        for need in ("manifest.json", "NOTICE.md", "LICENSE.txt", "e0000.jsonl.gz",
                     "i0000.tsv.gz", "g0000.tsv.gz"):
            self.assertIn(need, names)
        self.assertEqual(self.manifest["format"], dl.FORMAT_VERSION)
        self.assertEqual(self.manifest["version"], "2026-10-30")
        self.assertFalse(self.manifest["reviewed"])
        self.assertIn("CC BY-SA 4.0", (self.out / "NOTICE.md").read_text(encoding="utf-8"))

    def test_entries_are_in_collation_order(self):
        heads = [self.pack.entry(n)["h"] for n in range(self.manifest["counts"]["entries"])]
        col = dl.Collator(self.cfg)
        self.assertEqual(heads, sorted(heads, key=col.key))

    def test_headword_search_ignores_case_and_accents(self):
        for q in ("niño", "Niño", "nino"):
            hits = [(self.pack.entry(r["n"])["id"], r["via"]) for r in self.pack.lookup(q)]
            self.assertIn(("niño#noun", "h"), hits)

    def test_a_form_lands_on_its_base_word_with_its_row(self):
        res = self.pack.lookup("pies")
        e = self.pack.entry(res[0]["n"])
        self.assertEqual((res[0]["via"], e["id"]), ("f", "pie#noun"))
        self.assertEqual(self.pack.form_row(e, res[0]["key"]), ["pies", ["plural"]])
        hits = {self.pack.entry(r["n"])["id"] for r in self.pack.lookup("hablé")}
        self.assertIn("hablar#verb", hits)

    def test_an_inflected_form_is_not_an_entry(self):
        heads = {self.pack.entry(n)["id"] for n in range(self.manifest["counts"]["entries"])}
        self.assertNotIn("pies#noun", heads)
        self.assertNotIn("hablé#verb", heads)

    def test_english_gloss_search(self):
        ids = {self.pack.entry(r["n"])["id"] for r in self.pack.gloss("house")}
        self.assertIn("casa#noun", ids)

    def test_prefix_search_and_the_search_mixes_all_three(self):
        ids = {self.pack.entry(r["n"])["id"] for r in self.pack.prefix("hab")}
        self.assertIn("hablar#verb", ids)
        vias = {r["via"] for r in self.pack.search("foot")}
        self.assertIn("g", vias)

    def test_only_a_shard_is_read_for_a_lookup(self):
        pack = dp.Pack(self.out)
        pack.lookup("casa")
        self.assertLessEqual(pack.shards_read, 1)

    def test_jump_letters_point_at_the_first_entry(self):
        for j in self.manifest["jump"]:
            self.assertEqual(dl.Collator(self.cfg).letter(self.pack.entry(j["n"])["h"]), j["l"])

    def test_the_build_is_reproducible(self):
        with tempfile.TemporaryDirectory() as d:
            _, m2, _, _ = build_fixture_pack(Path(d))
            self.assertEqual(m2, self.manifest)


class GatesTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.cfg, self.manifest, self.report, self.out = build_fixture_pack(Path(self.tmp.name))

    def tearDown(self):
        self.tmp.cleanup()

    def test_a_good_pack_passes_every_gate_and_the_test_searches(self):
        err, stats = dv.validate_pack(self.cfg, self.out)
        self.assertEqual(err.items, [])
        self.assertEqual(stats["test_searches"], len(self.cfg["checks"]))

    def test_a_changed_file_fails(self):
        shard = self.out / "e0000.jsonl.gz"
        shard.write_bytes(shard.read_bytes()[:-5])
        err, _ = dv.validate_pack(self.cfg, self.out)
        self.assertTrue(any("sha256" in m or "differs" in m for m in err.items))

    def test_a_pack_over_budget_fails(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["pack"]["budget_pack_bytes"] = 1000
        err, _ = dv.validate_pack(cfg, self.out)
        self.assertTrue(any("budget" in m for m in err.items))
        out2 = Path(self.tmp.name) / "again"
        _, report = db.build(cfg, dc.convert(cfg, lean())[0], {"sources": {"wiktionary": {"date": "d"}}}, out2)
        self.assertTrue(report["problems"])

    def test_a_missing_test_search_result_fails(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["checks"] = [{"query": "casa", "id": "perro#noun", "via": "h"}]
        err, _ = dv.validate_pack(cfg, self.out)
        self.assertTrue(any("test search" in m for m in err.items))

    def test_a_broken_redirect_fails(self):
        i = self.out / "i0000.tsv.gz"
        text = gzip.decompress(i.read_bytes()).decode("utf-8").replace("\tpie", "\tpie", 1)
        lines = text.split("\n")
        # Point the first headword key at an entry that does not exist.
        k, h, f = lines[0].split("\t")
        lines[0] = f"{k}\t9999\t{f}"
        dl.gz_write(i, "\n".join(lines).encode("utf-8"))
        manifest = json.loads((self.out / "manifest.json").read_text(encoding="utf-8"))
        manifest["index"][0]["bytes"] = i.stat().st_size
        manifest["index"][0]["sha256"] = dl.sha256_file(i)
        (self.out / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False), encoding="utf-8")
        err, _ = dv.validate_pack(self.cfg, self.out)
        self.assertTrue(any("out of range" in m or "not searchable" in m for m in err.items))

    def test_a_tatoeba_example_without_its_credit_ids_fails(self):
        entries, _ = dc.convert(self.cfg, lean())
        dx.link(self.cfg, entries, pairs())
        e = next(e for e in entries if "ex" in e)
        del e["ex"][0]["tid"]
        err, _ = dv.validate_entries(self.cfg, entries)
        self.assertTrue(any("ids of the sentence" in m for m in err.items))

    def test_entry_gates(self):
        entries, _ = dc.convert(self.cfg, lean())
        err, stats = dv.validate_entries(self.cfg, entries)
        self.assertEqual(err.items, [])
        self.assertEqual(stats["share_with_gloss"], 1.0)
        bad = copy.deepcopy(entries)
        bad[0]["h"] = "日本"
        bad.append(copy.deepcopy(entries[1]))                 # a duplicate headword and pos
        bad[2]["s"] = []                                      # no gloss
        bad[3]["s"][0]["ex"] = [{"t": "x", "tr": "y", "s": "z"}]   # an unknown source
        err, _ = dv.validate_entries(self.cfg, bad)
        text = " | ".join(err.items)
        self.assertIn("script", text)
        self.assertIn("duplicate", text)
        self.assertIn("at least one sense", text)
        self.assertIn("source 'z'", text)


class IndexTest(unittest.TestCase):
    def test_index_lists_every_file_with_size_and_hash(self):
        with tempfile.TemporaryDirectory() as d:
            _, manifest, _, out = build_fixture_pack(Path(d))
            idx = di.build_index(Path(d))["languages"]["es"]
            paths = {f["path"] for f in idx["files"]}
            self.assertIn("es/manifest.json", paths)
            self.assertIn("es/e0000.jsonl.gz", paths)
            for f in idx["files"]:
                p = Path(d) / f["path"]
                self.assertEqual(f["bytes"], p.stat().st_size)
                self.assertEqual(f["sha256"], dl.sha256_file(p))
            self.assertEqual(idx["words"], manifest["counts"]["entries"])
            self.assertEqual(idx["version"], "2026-10-30")
            self.assertEqual(idx["licence"], "CC BY-SA 4.0")

    def test_ci_step_checks_every_pack_and_the_index(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            build_fixture_pack(root)
            self.assertEqual(dv.validate_all(root), 1)            # no index yet
            (root / "index.json").write_text(
                json.dumps(di.build_index(root), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
            self.assertEqual(dv.validate_all(root), 0)
            (root / "index.json").write_text("{}\n", encoding="utf-8")
            self.assertEqual(dv.validate_all(root), 1)            # a stale index

    def test_build_report_reads_the_steps_reports(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            cfg, manifest, report, out = build_fixture_pack(root)
            work = root / "work"
            work.mkdir()
            (work / "build-report.json").write_text(json.dumps(report), encoding="utf-8")
            text = di.build_report(work, out)
            self.assertIn("Build report: Spanish dictionary, version 2026-10-30", text)
            self.assertIn("| `ipa` |", text)
            self.assertIn("Skipped by the converter", text)

    def test_spotcheck_is_seeded(self):
        with tempfile.TemporaryDirectory() as d:
            _, _, _, out = build_fixture_pack(Path(d))
            a = di.spotcheck(out, 3, 1)
            self.assertEqual(a, di.spotcheck(out, 3, 1))
            self.assertIn("https://en.wiktionary.org/wiki/", a)


class ScriptFormsTest(unittest.TestCase):
    """`filters.script_forms`: a form row with a configured tag, written in the
    listed scripts, is an other-script spelling of the headword (`hf`)."""

    RULE = [{"tag": "Urdu", "scripts": ["ARABIC"]}]

    def cfg_with(self, rules):
        cfg = copy.deepcopy(dl.load_config("es"))
        cfg["scripts"] = ["DEVANAGARI"]
        cfg["filters"]["script_forms"] = rules
        return cfg

    def rec(self, forms, word="करना"):
        return {"word": word, "pos": "verb", "lang_code": "hi", "forms": forms,
                "senses": [{"glosses": ["to do"]}]}

    def test_an_urdu_row_becomes_hf_and_not_a_form(self):
        rec = self.rec([{"form": "کرنا", "tags": ["Urdu"]},
                        {"form": "करता", "tags": ["masculine"]}])
        entries, report = dc.convert(self.cfg_with(self.RULE), [rec])
        self.assertEqual(entries[0]["hf"], ["کرنا"])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["करता"])
        self.assertNotIn("script form dropped", " ".join(report["skipped"]))

    def test_tag_match_ignores_case_and_vowel_marks_are_kept_as_given(self):
        rec = self.rec([{"form": "پَانِی", "tags": ["urdu"]}], word="पानी")
        entries, report = dc.convert(self.cfg_with(self.RULE), [rec])
        self.assertEqual(entries[0]["hf"], ["پَانِی"])
        self.assertEqual(report["stats"]["other_script_spellings_with_vowel_marks"], 1)
        self.assertNotIn("fm", entries[0])

    def test_a_row_outside_the_listed_scripts_is_dropped_with_a_reason(self):
        rec = self.rec([{"form": "karna", "tags": ["Urdu"]}, {"form": "کرنا", "tags": ["Urdu"]}])
        entries, report = dc.convert(self.cfg_with(self.RULE), [rec])
        self.assertEqual(entries[0]["hf"], ["کرنا"])
        reasons = [r for r in report["skipped"] if r.startswith("script form dropped")]
        self.assertEqual(len(reasons), 1)
        self.assertEqual(report["skipped"][reasons[0]]["count"], 1)
        self.assertEqual(report["skipped"][reasons[0]]["examples"], ["karna"])
        self.assertNotIn("fm", entries[0])

    def test_without_the_key_nothing_changes(self):
        rec = self.rec([{"form": "کرنا", "tags": ["Urdu"]}])
        plain = copy.deepcopy(self.cfg_with([]))
        del plain["filters"]["script_forms"]
        for cfg in (plain, self.cfg_with([])):
            entries, report = dc.convert(cfg, [rec])
            self.assertNotIn("hf", entries[0])
            self.assertNotIn("other_script_entries", report["stats"])
        self.assertEqual(dc.convert_forms(rec, plain, "करना"), [["کرنا", ["Urdu"]]])

    def test_hf_is_deduplicated_across_rows_and_records_and_keeps_order(self):
        recs = [self.rec([{"form": "کرنا", "tags": ["Urdu"]}, {"form": "کَرنا", "tags": ["Urdu"]},
                          {"form": "کرنا", "tags": ["Urdu"]}]),
                self.rec([{"form": "کرنا", "tags": ["Urdu"]}, {"form": "کر", "tags": ["Urdu"]}])]
        entries, _ = dc.convert(self.cfg_with(self.RULE), recs)
        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0]["hf"], ["کرنا", "کَرنا", "کر"])

    def test_a_script_form_is_not_dropped_by_forms_in_script(self):
        cfg = self.cfg_with(self.RULE)
        cfg["filters"]["forms_in_script"] = True
        entries, _ = dc.convert(cfg, [self.rec([{"form": "کرنا", "tags": ["Urdu"]}])])
        self.assertEqual(entries[0]["hf"], ["کرنا"])

    def test_a_bad_rule_is_a_config_error(self):
        for bad in ("Urdu", [{"tag": "Urdu"}], [{"tag": "", "scripts": ["ARABIC"]}],
                    [{"tag": "Urdu", "scripts": []}]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(self.cfg_with(bad), "test")


class GlossMarkupTest(unittest.TestCase):
    def test_noun_class_sample(self):
        g = "third-person singular ([[Appendix:Swahili_noun_classes#M-wa class|m class_((I))]]) of -ngali"
        self.assertEqual(dc.clean_gloss(g), "third-person singular (m class (I)) of -ngali")

    def test_inflected_form_sample(self):
        g = "[[Appendix:Swahili_noun_classes#Ki-vi class|ki class_((VII))]] inflected form of -a"
        self.assertEqual(dc.clean_gloss(g), "ki class (VII) inflected form of -a")

    def test_plain_link_and_category_link(self):
        self.assertEqual(dc.clean_gloss("a [[house]] and [[:Category:x|a y]]"), "a house and a y")

    def test_nested_links(self):
        self.assertEqual(dc.clean_gloss("see [[a|[[b|c]]]] now"), "see c now")

    def test_leftover_markup_is_dropped(self):
        for g in ("half [[open link", "template {{x}} left", "stray }} here"):
            self.assertIsNone(dc.clean_gloss(g))

    def test_clean_gloss_is_untouched(self):
        for g in ("to speak", "a  double  space kept", "(formal) hello; hi"):
            self.assertEqual(dc.clean_gloss(g), g)

    def test_sense_dropped_with_reason_and_pointer_counted(self):
        cfg = dl.load_config("es")
        rec = lambda w, gl: {"word": w, "pos": "noun", "senses": [{"glosses": [gl]}]}
        entries, rep = dc.convert(cfg, [
            rec("casa", "a [[house|home]]"),
            rec("mesa", "broken [[link"),
            rec("perros", "plural of perro"),
        ])
        by = {e["id"]: e for e in entries}
        self.assertEqual(by["casa#noun"]["s"][0]["g"], "a home")
        self.assertNotIn("mesa#noun", by)
        self.assertEqual(rep["skipped"]["gloss holds unparsed markup"]["count"], 1)
        self.assertEqual(rep["stats"]["senses_bare_form_pointer"], 1)
        self.assertIn("perros#noun", by)


class OtherScriptKeysTest(unittest.TestCase):
    """`hf` spellings are indexed as written and with their combining marks
    removed, for a language whose `strip_marks` is false (Hindustani)."""

    POINTED = "\u067e\u064e\u0627\u0646\u0650\u06cc"
    PLAIN = "\u067e\u0627\u0646\u06cc"

    def cfg_keep_marks(self):
        cfg = copy.deepcopy(dl.load_config("es"))
        cfg["search"]["strip_marks"] = False
        cfg["checks"] = []
        return cfg

    def build(self, tmp: Path, cfg: dict, hf: list[str] | None):
        entries, _ = dc.convert(cfg, lean())
        entries, _ = dn.normalise(cfg, entries)
        target = next(e for e in entries if e["h"] == "casa")
        if hf is not None:
            target["hf"] = hf
        manifest, _ = db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-10-30"}}}, tmp / "p")
        return dp.Pack(tmp / "p"), manifest

    def test_the_keys_are_as_written_and_without_marks(self):
        cfg = self.cfg_keep_marks()
        self.assertEqual(dl.other_script_keys([self.POINTED], cfg), [self.POINTED, self.PLAIN])
        self.assertEqual(dl.other_script_keys([self.PLAIN], cfg), [self.PLAIN])
        self.assertEqual(dl.other_script_keys([], cfg), [])
        # Where marks are stripped anyway the two are one key.
        self.assertEqual(dl.other_script_keys([self.POINTED], dl.load_config("es")), [self.PLAIN])

    def test_an_indic_spelling_keeps_its_vowel_signs(self):
        cfg = self.cfg_keep_marks()
        pul = "\u092a\u0941\u0932"
        self.assertEqual(dl.other_script_keys([pul], cfg), [pul])

    def test_a_pointed_spelling_is_found_by_the_unpointed_and_the_pointed_query(self):
        with tempfile.TemporaryDirectory() as d:
            pack, _ = self.build(Path(d), self.cfg_keep_marks(), [self.POINTED])
            for q in (self.PLAIN, self.POINTED):
                ids = {pack.entry(r["n"])["id"] for r in pack.lookup(q) if r["via"] == "h"}
                self.assertIn("casa#noun", ids)

    def test_nothing_changes_without_hf(self):
        cfg = self.cfg_keep_marks()
        with tempfile.TemporaryDirectory() as d1, tempfile.TemporaryDirectory() as d2:
            pack, without = self.build(Path(d1), cfg, None)
            _, with_hf = self.build(Path(d2), cfg, [self.POINTED])
            self.assertEqual(pack.lookup(self.PLAIN), [])
            # The spelling adds exactly its two keys; no entry's keys change.
            self.assertEqual(with_hf["counts"]["index_keys"], without["counts"]["index_keys"] + 2)
            self.assertEqual(with_hf["counts"]["entries"], without["counts"]["entries"])

    def test_the_validator_agrees_with_the_build(self):
        cfg = self.cfg_keep_marks()
        with tempfile.TemporaryDirectory() as d:
            self.build(Path(d), cfg, [self.POINTED])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])


# --- The batch of 2026-12: language-neutral tool options (all optional) ----------

def batch_cfg(**over) -> dict:
    """A copy of the Spanish config for the batch tests: `scripts`, `filters`,
    `engines`, `search` and `examples.tatoeba` keys in [over] are merged in,
    `language` is replaced."""
    cfg = copy.deepcopy(dl.load_config("es"))
    cfg["checks"] = []
    cfg["engines"].pop("phonetic_rules", None)
    for block, vals in over.items():
        if block in ("language", "scripts"):
            cfg[block] = vals
        elif block == "tatoeba":
            cfg["examples"]["tatoeba"].update(vals)
        else:
            cfg.setdefault(block, {}).update(vals)
    return cfg


def rec(word, pos="noun", gloss="x", **kw):
    r = {"word": word, "pos": pos, "lang_code": "xx", "forms": [], "senses": [{"glosses": [gloss]}]}
    r.update(kw)
    return r


def form_of(word, target, pos="noun"):
    return {"word": word, "pos": pos, "lang_code": "xx", "forms": [],
            "senses": [{"glosses": [f"form of {target}"], "form_of": [{"word": target}]}]}


class TargetFoldTest(unittest.TestCase):
    ACUTE = "́"

    def convert(self, records, **flt):
        cfg = batch_cfg(scripts=["CYRILLIC", "DEVANAGARI", "LATIN"], filters=flt,
                        search={"strip_marks": False})
        return dc.convert(cfg, records)

    def forms_of(self, entries, word):
        return [f[0] for f in next(e for e in entries if e["h"] == word).get("fm", [])]

    def test_a_stressed_target_is_found_with_target_fold_marks(self):
        recs = [rec("вода"), form_of("воды", "вода" + self.ACUTE)]
        entries, report = self.convert(recs, target_fold="marks")
        self.assertEqual(self.forms_of(entries, "вода"), ["воды"])
        self.assertEqual(report["stats"]["form_records_resolved_by_folded_key"], 1)

    def test_the_search_key_alone_does_not_remove_marks_a_language_keeps(self):
        recs = [rec("вода"), form_of("воды", "вода" + self.ACUTE)]
        entries, report = self.convert(recs, target_fold="search")
        self.assertEqual(self.forms_of(entries, "вода"), [])
        self.assertIn("form not kept: its base word is not an entry", report["skipped"])

    def test_without_the_key_nothing_is_resolved_by_folding(self):
        recs = [rec("Wien"), form_of("Wiens", "wien")]
        entries, report = self.convert(recs)
        self.assertEqual(self.forms_of(entries, "Wien"), [])
        self.assertNotIn("form_records_resolved_by_folded_key", report["stats"])

    def test_an_exact_headword_wins_and_an_ambiguous_key_is_not_guessed(self):
        recs = [rec("Wien"), rec("wien", gloss="y"), form_of("Wiens", "Wien"), form_of("wiens", "WIEN")]
        entries, report = self.convert(recs, target_fold="search")
        self.assertEqual(self.forms_of(entries, "Wien"), ["Wiens"])
        # `WIEN` folds to the key of two headwords: it names neither.
        self.assertEqual(self.forms_of(entries, "wien"), [])
        self.assertEqual(report["skipped"]["form not kept: its base word is not an entry"]["count"], 1)

    def test_target_equiv_makes_candrabindu_and_anusvara_one(self):
        recs = [rec("संसार"), form_of("संसारों", "सँसार")]
        entries, _ = self.convert(recs, target_fold="search", target_equiv=[["ं", "ँ"]])
        self.assertEqual(self.forms_of(entries, "संसार"), ["संसारों"])
        entries, _ = self.convert(recs, target_fold="search")
        self.assertEqual(self.forms_of(entries, "संसार"), [])

    def test_form_strip_is_applied_to_the_target(self):
        recs = [rec("wort"), form_of("worte", "wort (note)")]
        entries, _ = self.convert(recs, form_strip=[r" \(.*\)$"])
        self.assertEqual(self.forms_of(entries, "wort"), ["worte"])

    def test_headwords_are_never_folded(self):
        entries, _ = self.convert([rec("вода")], target_fold="marks")
        self.assertEqual([e["h"] for e in entries], ["вода"])

    def test_bad_values_are_config_errors(self):
        for flt in ({"target_fold": "all"}, {"target_equiv": [["a", "b"]]},
                    {"target_fold": "marks", "target_equiv": [["a"]]}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters=flt), "t")


class FoldRulesTest(unittest.TestCase):
    def search(self, **kw):
        return {"search": {"strip_marks": True, "lowercase": True, **kw}}

    def test_fold_map_applies_after_lower_case_and_before_marks(self):
        cfg = self.search(fold_map={"ß": "ss", "ł": "l", "ς": "σ", "ي": "ی", "ك": "ک"})
        self.assertEqual(dl.fold("Straße", cfg), "strasse")
        self.assertEqual(dl.fold("ŁÓDŹ", cfg), "lodz")
        self.assertEqual(dl.fold("ΛΟΓΟς", cfg), "λογοσ")
        self.assertEqual(dl.fold("كتاب", cfg), dl.fold("کتاب", cfg))

    def test_fold_map_is_one_pass_longest_key_first_and_nfkd_keyed(self):
        cfg = self.search(fold_map={"a": "b", "b": "c", "ab": "x"})
        self.assertEqual(dl.fold("ab", cfg), "x")
        self.assertEqual(dl.fold("ba", cfg), "cb")
        # a precomposed key still matches: the text is NFKD when the map is applied
        self.assertEqual(dl.fold("Köln", {"search": {"strip_marks": False, "lowercase": True,
                                                    "fold_map": {"ö": "oe"}}}), "koeln")

    def test_drop_chars_removes_the_zero_width_non_joiner(self):
        cfg = self.search(drop_chars=["‌"])
        self.assertEqual(dl.fold("می‌خواهم", cfg), "میخواهم")
        self.assertEqual(dl.fold("می‌خواهم", self.search()), "می‌خواهم")

    def test_kana_fold_makes_hiragana_and_katakana_one_key(self):
        cfg = self.search(strip_marks=False, kana_fold=True)
        self.assertEqual(dl.fold("サクラ", cfg), "さくら")
        self.assertEqual(dl.fold("ガッコウ", cfg), "がっこう")
        self.assertEqual(dl.fold("ｻｸﾗ", cfg), "さくら")        # half-width, by NFKD

    def test_without_the_keys_the_fold_is_what_it_was(self):
        es = dl.load_config("es")
        self.assertEqual(dl.fold("Niño ÁRBOL ß", es), "nino arbol ß")

    def test_words_keep_a_joiner_between_letters_only_when_asked(self):
        t = "می‌خواهم ‌ a‌ b"
        self.assertEqual(dl.words(t), ["می", "خواهم", "a", "b"])
        self.assertEqual(dl.words(t, zwnj=True), ["می‌خواهم", "a", "b"])
        self.assertTrue(dl.keeps_zwnj(self.search(drop_chars=["‌"])))
        self.assertFalse(dl.keeps_zwnj(self.search()))

    def test_bad_values_are_config_errors(self):
        for kw in ({"fold_map": ["ß"]}, {"fold_map": {"": "x"}}, {"drop_chars": "x"}, {"kana_fold": 1}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(search=kw), "t")

    def test_the_pack_folds_and_validates_with_the_map_and_the_manifest_carries_it(self):
        cfg = batch_cfg(search={"fold_map": {"ß": "ss"}, "drop_chars": ["‌"]})
        entries = [{"id": "Straße#noun", "h": "Straße", "p": "noun", "s": [{"g": "street"}]},
                   {"id": "casa#noun", "h": "casa", "p": "noun", "s": [{"g": "house"}],
                    "fm": [["ca‌sas", ["plural"]]]}]
        with tempfile.TemporaryDirectory() as d:
            manifest, _ = db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, Path(d) / "p")
            self.assertEqual(manifest["search"]["fold_map"], {"ß": "ss"})
            self.assertEqual(manifest["search"]["drop_chars"], ["‌"])
            pack = dp.Pack(Path(d) / "p")
            for q in ("strasse", "Straße", "STRASSE"):
                self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup(q)], ["Straße"])
            self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup("casas")], ["casa"])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])

    def test_a_config_without_the_keys_has_the_same_manifest_search(self):
        with tempfile.TemporaryDirectory() as d:
            _, manifest, _, _ = build_fixture_pack(Path(d))
            self.assertEqual(manifest["search"], {"strip_marks": True, "lowercase": True})


class IpaHintsTest(unittest.TestCase):
    ACUTE = "́"

    def ru_cfg(self, **eng):
        return batch_cfg(language="ru", scripts=["CYRILLIC"], engines=eng)

    def test_the_stressed_canonical_form_is_kept_as_a_hint_and_not_shipped(self):
        r = rec("вода", forms=[{"form": "вода" + self.ACUTE, "tags": ["canonical"]},
                               {"form": "voda", "tags": ["romanization"]}])
        cfg = self.ru_cfg(ipa_input="stressed_form")
        entries, _ = dc.convert(cfg, [r])
        self.assertEqual(entries[0]["ih"], "вода" + self.ACUTE)
        out, _ = dn.normalise(cfg, entries)
        self.assertNotIn("ih", out[0])
        import transcribe
        self.assertEqual(out[0]["ipa"], transcribe.transcribe("вода", "ru", "вода" + self.ACUTE).ipa)
        # the stress moves the IPA: without the hint the engine guesses the second-last syllable
        self.assertNotEqual(out[0]["ipa"], transcribe.transcribe("вода", "ru").ipa)

    def test_a_canonical_row_that_is_another_word_is_not_a_hint(self):
        r = rec("вода", forms=[{"form": "земля" + self.ACUTE, "tags": ["canonical"]}])
        entries, _ = dc.convert(self.ru_cfg(ipa_input="stressed_form"), [r])
        self.assertNotIn("ih", entries[0])

    def test_without_the_key_the_converter_adds_nothing(self):
        r = rec("вода", forms=[{"form": "вода" + self.ACUTE, "tags": ["canonical"]}],
                head_templates=[{"name": "x", "args": {"tr": "voda"}}])
        entries, _ = dc.convert(self.ru_cfg(), [r])
        self.assertEqual({k for k in entries[0]} & {"ih", "ht", "rs"}, set())

    def test_the_head_template_romanisation_is_a_hint_only(self):
        r = rec("آب", head_templates=[{"name": "fa-noun", "args": {"head": "آب", "tr": "âb"}}])
        cfg = batch_cfg(language="fa", scripts=["ARABIC"], engines={"ipa_hint": "head_template_tr"})
        entries, _ = dc.convert(cfg, [r])
        self.assertEqual(entries[0]["ht"], "âb")
        import unittest.mock as mock
        seen = []
        eng = dn.Engines(cfg)
        eng.transcribe = lambda word, lang, hint=None: seen.append((word, hint)) or type(
            "T", (), {"ipa": "ɒːb", "reading": ""})()
        with mock.patch.object(dn, "Engines", lambda c: eng):
            out, _ = dn.normalise(cfg, entries)
        self.assertEqual(seen, [("آب", "âb")])
        self.assertNotIn("ht", out[0])
        self.assertNotIn("rd", out[0])

    def test_fetch_keeps_the_head_template_arguments_and_ruby_only_when_asked(self):
        raw = {"word": "桜", "pos": "noun", "lang_code": "es",
               "head_templates": [{"name": "ja-noun", "args": {"1": "さくら", "junk": "z"}, "expansion": "..."}],
               "forms": [{"form": "桜", "tags": ["canonical"], "ruby": [["桜", "さくら"]]}],
               "senses": [{"glosses": ["cherry"]}], "redirects": ["x"], "sounds": [{"ipa": "y"}]}
        plain = batch_cfg()
        self.assertNotIn("head_templates", df.prune(raw, plain))
        self.assertNotIn("ruby", df.prune(raw, plain)["forms"][0])
        self.assertNotIn("redirects", df.prune(raw, plain))
        cfg = batch_cfg(engines={"reading_source": "head_template"})
        cfg["filters"]["headword_form"] = {"tag": "simplified-chinese", "scripts": ["CJK"]}
        lean_rec = df.prune(raw, cfg)
        self.assertEqual(lean_rec["head_templates"], [{"name": "ja-noun", "args": {"1": "さくら"}}])
        self.assertEqual(lean_rec["forms"][0]["ruby"], [["桜", "さくら"]])
        self.assertEqual(lean_rec["redirects"], ["x"])
        self.assertNotIn("sounds", lean_rec)


class ReadingSourceTest(unittest.TestCase):
    def cfg(self):
        return batch_cfg(language="ja", scripts=["CJK", "HIRAGANA", "KATAKANA"],
                         engines={"reading_source": "head_template", "reading": True},
                         search={"strip_marks": False, "kana_fold": True})

    def ja(self, word, head=None, forms=(), pos="noun"):
        return rec(word, pos, head_templates=[{"name": "ja-noun", "args": head}] if head is not None else [],
                   forms=list(forms))

    def test_the_reading_is_the_templates_kana_else_the_headwords_ruby_else_none(self):
        cfg = self.cfg()
        entries, _ = dc.convert(cfg, [
            self.ja("桜", {"1": "さくら"}),
            self.ja("日本", {"1": "-"}, [{"form": "日本", "tags": ["canonical"],
                                         "ruby": [["日", "に"], ["本", "ほん"]]}]),
            self.ja("私", {"1": "わたし%"}, [{"form": "私様", "ruby": [["私", "x"]]}]),
            self.ja("猫", None, [{"form": "猫", "ruby": [["猫", "ねこ"]]}]),
            self.ja("犬"),
        ])
        got = {e["h"]: e.get("rs") for e in entries}
        self.assertEqual(got, {"桜": "さくら", "日本": "にほん", "私": None, "猫": "ねこ", "犬": None})

    def test_normalise_ships_the_source_reading_and_makes_the_ipa_from_it(self):
        import transcribe
        cfg = self.cfg()
        entries, _ = dc.convert(cfg, [self.ja("桜", {"1": "さくら"}), self.ja("さくら", {"1": "さくら"})])
        out, report = dn.normalise(cfg, entries)
        by = {e["h"]: e for e in out}
        self.assertEqual(by["桜"]["rd"], "さくら")
        self.assertEqual(by["桜"]["ipa"], transcribe.transcribe("さくら", "ja").ipa)
        self.assertNotIn("rd", by["さくら"])             # equal to the headword: no reading
        self.assertEqual(report["stats"]["with ipa"], 2)
        self.assertNotIn("rs", by["桜"])

    def test_an_entry_with_no_reading_is_listed_not_guessed(self):
        cfg = self.cfg()
        entries, _ = dc.convert(cfg, [self.ja("犬")])
        out, report = dn.normalise(cfg, entries)
        self.assertNotIn("ipa", out[0])
        self.assertEqual(report["stats"]["without ipa"], 1)

    def test_a_kana_reading_is_searchable_in_either_kana_and_the_pack_validates(self):
        cfg = self.cfg()
        cfg["engines"]["ipa"] = "transcribe"
        entries, _ = dc.convert(cfg, [self.ja("桜", {"1": "さくら"}), self.ja("学校", {"1": "がっこう"})])
        entries, _ = dn.normalise(cfg, entries)
        with tempfile.TemporaryDirectory() as d:
            manifest, _ = db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, Path(d) / "p")
            self.assertEqual(manifest["field_sources"]["rd"], "w")
            self.assertEqual(manifest["search"]["kana_fold"], True)
            self.assertIn("Reading", (Path(d) / "p" / "NOTICE.md").read_text(encoding="utf-8"))
            pack = dp.Pack(Path(d) / "p")
            for q in ("さくら", "サクラ"):
                self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup(q)], ["桜"])
            # the dakuten is not stripped: が is not か
            self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup("ガッコウ")], ["学校"])
            self.assertEqual(pack.lookup("かっこう"), [])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])

    def test_reading_keys_of_a_non_latin_reading_are_the_one_as_written_key(self):
        cfg = {"search": {"strip_marks": True, "lowercase": True, "kana_fold": True}}
        self.assertEqual(dl.reading_keys("ガッコウ", cfg), ["がっこう"])
        # a Latin reading keeps the two keys
        self.assertEqual(dl.reading_keys("bhāt", {"search": {"strip_marks": False, "lowercase": True}}),
                         ["bhāt", "bhat"])


class HeadwordFormTest(unittest.TestCase):
    RULE = {"tag": "simplified-chinese", "scripts": ["CJK"]}

    def convert(self, records, rule=RULE):
        cfg = batch_cfg(scripts=["CJK"], filters={"pos": {"noun": "noun", "character": "char"},
                                                  "headword_form": rule})
        return dc.convert(cfg, records)

    def lemma(self, title, simp=None, pos="noun", extra=(), gloss="x"):
        forms = [{"form": simp, "tags": ["Simplified-Chinese"]}] if simp else []
        return rec(title, pos, gloss, forms=[*forms, *extra])

    def test_the_simplified_form_is_the_headword_and_the_title_an_other_script_form(self):
        entries, report = self.convert([self.lemma("學習", "学习", extra=[
            {"form": "學习", "tags": ["Traditional-Chinese"]}])])
        e = entries[0]
        self.assertEqual((e["h"], e["id"], e["hf"]), ("学习", "学习#noun", ["學習"]))
        # a Traditional variant is neither the headword nor an hf; the routed row is not a form
        self.assertEqual([f[0] for f in e.get("fm", [])], ["學习"])
        self.assertEqual(report["stats"]["headwords_replaced_by_the_tagged_form"], 1)

    def test_without_a_tagged_form_the_title_stays(self):
        entries, _ = self.convert([self.lemma("你好")])
        self.assertEqual((entries[0]["h"], entries[0].get("hf")), ("你好", None))

    def test_a_form_outside_the_listed_scripts_is_no_headword(self):
        entries, _ = self.convert([self.lemma("學習", "xuexi")])
        self.assertEqual(entries[0]["h"], "學習")

    def test_a_confirmed_soft_redirect_page_heads_the_entry_it_points_at(self):
        soft = {"word": "发", "pos": "character", "lang_code": "xx", "forms": [], "senses": [],
                "redirects": ["髮", "發"]}
        entries, report = self.convert([self.lemma("髮", pos="character"), self.lemma("發", pos="character"),
                                        self.lemma("頭髮", "头发"), soft])
        by = {e["h"]: e for e in entries}
        # 頭髮 -> 头发 aligns 髮 with 发; 發 has no aligned word, so it keeps its own head
        self.assertEqual((by["发"]["hf"], by["发"]["p"], by["发"]["id"]), (["髮"], "char", "发#char"))
        self.assertNotIn("髮", by)
        self.assertEqual(by["發"].get("hf"), None)

    def test_a_soft_redirect_to_a_missing_entry_is_counted_not_added(self):
        soft = {"word": "发", "pos": "character", "lang_code": "xx", "forms": [], "senses": [], "redirects": ["髮"]}
        entries, report = self.convert([self.lemma("頭髮", "头发"), soft])
        self.assertEqual([e["h"] for e in entries], ["头发"])
        self.assertIn("soft redirect not kept: its target is not an entry", report["skipped"])

    def test_a_form_of_record_finds_its_entry_by_the_old_title(self):
        records = [self.lemma("學習", "学习"), form_of("學習了", "學習")]
        entries, _ = self.convert(records)
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["學習了"])

    def test_without_the_key_nothing_changes(self):
        cfg = batch_cfg(scripts=["CJK"], filters={"pos": {"noun": "noun"}})
        entries, report = dc.convert(cfg, [self.lemma("學習", "学习")])
        self.assertEqual(entries[0]["h"], "學習")
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["学习"])
        self.assertNotIn("headwords_replaced_by_the_tagged_form", report["stats"])

    def test_the_other_script_spellings_are_search_keys_and_link_examples(self):
        entries, _ = self.convert([self.lemma("學習", "学习")])
        cfg = batch_cfg(scripts=["CJK"])
        self.assertEqual(dl.other_script_keys(entries[0]["hf"], cfg), ["學習"])
        self.assertIn("學習", dx.Linker(batch_cfg(), entries).head)

    def test_bad_rules_are_config_errors(self):
        for bad in ("simplified", {"tag": "x"}, {"tag": "", "scripts": ["CJK"]}, {"tag": "x", "scripts": []}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"headword_form": bad}), "t")

    def test_the_char_part_of_speech_is_a_pos_the_pack_accepts(self):
        cfg = batch_cfg(scripts=["CJK"], filters={"pos": {"character": "char"}})
        entries = [{"id": "髮#char", "h": "髮", "p": "char", "s": [{"g": "hair"}]}]
        err, _ = dv.validate_entries(cfg, entries)
        self.assertEqual(err.items, [])
        entries[0]["p"] = "noun"
        entries[0]["id"] = "髮#noun"
        err, _ = dv.validate_entries(cfg, entries)
        self.assertTrue(err.items)


class SegmenterTest(unittest.TestCase):
    def setUp(self):
        self.cfg = batch_cfg(scripts=["CJK"], tatoeba={"segmenter": "longest-match", "require_gloss_match": False,
                                                       "min_words": 2, "max_words": 12})
        self.entries = [fake("学生", "noun", senses=[{"g": "student"}]),
                        fake("老师", "noun", senses=[{"g": "teacher"}]),
                        fake("老", "adj", senses=[{"g": "old"}]),
                        fake("喜欢", "verb", forms=["喜欢了"], senses=[{"g": "to like"}])]

    def test_tokens_are_the_longest_known_words_left_to_right(self):
        lk = dx.Linker(self.cfg, self.entries)
        self.assertEqual(lk.tokens("我喜欢老师和学生。")[0], ["我", "喜欢", "老师", "和", "学生"])
        self.assertEqual(lk.tokens("我喜欢了iPhone")[0], ["我", "喜欢了", "iphone"])

    def test_without_the_option_a_run_of_han_is_one_word_and_links_nothing(self):
        off = batch_cfg(scripts=["CJK"], tatoeba={"require_gloss_match": False, "min_words": 1})
        entries = copy.deepcopy(self.entries)
        dx.link(off, entries, [pair(1, "我喜欢老师和学生。")])
        self.assertEqual([e for e in entries if "ex" in e], [])

    def test_a_sentence_is_linked_by_its_segmented_words(self):
        dx.link(self.cfg, self.entries, [pair(1, "我喜欢老师和学生。", "I like the teacher and the student.")])
        self.assertEqual([e["h"] for e in self.entries if "ex" in e], ["学生", "老师", "喜欢"])

    def test_the_longest_match_wins_over_a_shorter_headword(self):
        dx.link(self.cfg, self.entries, [pair(1, "我喜欢老师。", "I like the teacher.")])
        self.assertEqual(sorted(e["h"] for e in self.entries if "ex" in e), ["喜欢", "老师"])   # not 老

    def test_the_gloss_rule_still_applies(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["examples"]["tatoeba"]["require_gloss_match"] = True
        dx.link(cfg, self.entries, [pair(1, "我喜欢老师和学生。", "The teacher is here.")])
        self.assertEqual([e["h"] for e in self.entries if "ex" in e], ["老师"])

    def test_a_blocked_sentence_and_a_sensitive_entry_still_get_nothing(self):
        self.entries[0]["sx"] = True
        dx.link(self.cfg, self.entries, [pair(1, "学生和老师。", "The student and the teacher."),
                                         pair(2, "老师来了。", "The teacher fucks up.")])
        self.assertEqual([e["h"] for e in self.entries if "ex" in e], ["老师"])
        self.assertEqual(len(self.entries[1]["ex"]), 1)

    def test_a_bad_value_is_a_config_error(self):
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(tatoeba={"segmenter": "jieba"}), "t")

    def test_persian_joiner_words_link_as_one_word(self):
        cfg = batch_cfg(scripts=["ARABIC"], search={"drop_chars": ["‌"]},
                        tatoeba={"require_gloss_match": False, "min_words": 1})
        entries = [fake("می‌خواهم", "verb", senses=[{"g": "I want"}])]
        dx.link(cfg, entries, [pair(1, "من می‌خواهم آب")])
        self.assertEqual(len(entries[0]["ex"]), 1)


class SmallFiltersTest(unittest.TestCase):
    def convert(self, records, **flt):
        return dc.convert(batch_cfg(scripts=["LATIN", "DEVANAGARI", "CYRILLIC"], filters=flt), records)

    def test_headword_drop_counts_what_it_drops(self):
        entries, report = self.convert([rec("casa"), rec("x-"), rec("-y")], headword_drop=[r"^-", r"-$"])
        self.assertEqual([e["h"] for e in entries], ["casa"])
        self.assertEqual(report["skipped"]["record dropped: headword matches filters.headword_drop"]["count"], 2)

    def test_form_split_makes_one_row_per_alternate_with_the_same_tags(self):
        r = rec("casa", forms=[{"form": "casas - casitas", "tags": ["plural"]},
                               {"form": "a، b", "tags": ["x"]}])
        rows = dc.convert_forms(r, batch_cfg(filters={"form_split": {"separator": [" - ", "،"]}}), "casa")
        self.assertEqual(rows, [["casas", ["plural"]], ["casitas", ["plural"]], ["a", ["x"]], ["b", ["x"]]])
        rows = dc.convert_forms(r, batch_cfg(filters={"form_split": {"separator": " - "}}), "casa")
        self.assertEqual([f[0] for f in rows], ["casas", "casitas", "a، b"])
        self.assertEqual([f[0] for f in dc.convert_forms(r, batch_cfg(), "casa")], ["casas - casitas", "a، b"])

    def test_drop_gloss_patterns_judge_the_first_gloss(self):
        r = {"word": "color", "pos": "noun", "forms": [], "senses": [
            {"glosses": ["pre-reform spelling of colour"]}, {"glosses": ["obsolete spelling of color"]},
            {"glosses": ["hue", "pre-reform spelling of x"]}, {"glosses": ["a hue"]}]}
        entries, report = self.convert([r], drop_gloss_patterns=["^pre-reform spelling", "^obsolete spelling of"])
        self.assertEqual([s["g"] for s in entries[0]["s"]], ["hue: pre-reform spelling of x", "a hue"])
        reason = "sense dropped: its gloss matches filters.drop_gloss_patterns"
        self.assertEqual(report["skipped"][reason]["count"], 2)

    def test_no_forms_pos_keeps_forms_off_those_entries(self):
        recs = [rec("yo", "pron", forms=[{"form": "me", "tags": ["objective"]}]),
                form_of("mi", "yo", "pron"), rec("casa", forms=[{"form": "casas", "tags": ["plural"]}])]
        recs[0]["pos"] = recs[1]["pos"] = "adj"
        entries, report = self.convert(recs, no_forms_pos=["adj"], pos={"noun": "noun", "adj": "adj"})
        by = {e["h"]: e for e in entries}
        self.assertNotIn("fm", by["yo"])
        self.assertEqual([f[0] for f in by["casa"]["fm"]], ["casas"])
        self.assertIn("form not kept: its base word's part of speech takes no forms (filters.no_forms_pos)",
                      report["skipped"])

    def test_error_tags_drop_a_form_row_and_are_removed_from_a_sense(self):
        r = {"word": "casa", "pos": "noun", "forms": [{"form": "bad", "tags": ["error-unrecognized-form"]},
                                                      {"form": "casas", "tags": ["plural"]}],
             "senses": [{"glosses": ["house"], "tags": ["error-unknown-tag", "colloquial"],
                         "raw_tags": ["Error-x"]}]}
        entries, report = self.convert([r])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["casas"])
        self.assertEqual(entries[0]["s"][0]["t"], ["colloquial"])
        self.assertIn("form dropped: the source marked it with an error- tag", report["skipped"])

    def test_a_combining_mark_after_a_space_is_a_notation_fragment(self):
        r = rec("पुरुष", forms=[{"form": "पुरुष ी", "tags": ["x"]}, {"form": "पुरुषों", "tags": ["y"]}])
        entries, report = self.convert([r])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["पुरुषों"])
        self.assertEqual(report["skipped"]["form dropped: a combining mark after a space (notation fragment)"]
                         ["examples"], ["पुरुष ी"])

    def test_a_leading_byte_order_mark_is_stripped_from_headwords_forms_and_targets(self):
        recs = [rec("﻿casa", forms=[{"form": "﻿casas", "tags": ["plural"]}]), form_of("cas", "﻿casa")]
        entries, _ = self.convert(recs)
        self.assertEqual(entries[0]["h"], "casa")
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["casas", "cas"])

    def test_config_tags_are_lower_cased_on_load_and_where_they_are_compared(self):
        self.assertEqual(dl.dropped_tags(["Vulgar", "slang"], ["VULGAR", "Rare"]), ["vulgar"])
        import yaml
        raw = yaml.safe_load((dl.LANGS_DIR / "es.yaml").read_text(encoding="utf-8"))
        raw["filters"]["drop_sense_tags"] = ["ARCHAIC", "Rare"]
        raw["examples"]["sensitive_tags"] = ["Vulgar"]
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / "x.yaml").write_text(yaml.safe_dump(raw, allow_unicode=True), encoding="utf-8")
            cfg = dl.load_config(Path(d) / "x.yaml")
            self.assertEqual(cfg["filters"]["drop_sense_tags"], ["archaic", "rare"])
            self.assertEqual(cfg["examples"]["sensitive_tags"], ["vulgar"])
        cfg = batch_cfg(filters={"drop_form_tags": ["Obsolete"]})
        rows = dc.convert_forms(rec("casa", forms=[{"form": "x", "tags": ["obsolete"]}]), cfg, "casa")
        self.assertEqual(rows, [])

    def test_bad_values_are_config_errors(self):
        for flt in ({"headword_drop": ["("]}, {"drop_gloss_patterns": "x"}, {"no_forms_pos": "pron"},
                    {"form_split": " - "}, {"form_split": {"separator": ""}}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters=flt), "t")


class TranslationIpaGateTest(unittest.TestCase):
    def entry(self, tr, h="casa"):
        return {"id": f"{h}#noun", "h": h, "p": "noun",
                "s": [{"g": "house", "ex": [{"t": "Mi casa.", "tr": tr, "s": "w"}]}]}

    def test_ipa_in_a_translation_is_a_warning_not_an_error(self):
        cfg = batch_cfg()
        err, _ = dv.validate_entries(cfg, [self.entry("My house [ˈhaʊs]"), self.entry("My /ˈhaʊs/ house", "casita")])
        self.assertEqual(err.items, [])
        self.assertEqual(err.warn_total, 2)
        self.assertIn("IPA", err.warnings[0])

    def test_ordinary_brackets_and_slashes_are_not_ipa(self):
        err, _ = dv.validate_entries(batch_cfg(), [self.entry("He/she [laughs] and/or cries (fast)")])
        self.assertEqual((err.items, err.warnings), ([], []))

    def test_the_gate_can_be_made_strict(self):
        cfg = batch_cfg(gates={"strict_tr": True})
        err, _ = dv.validate_entries(cfg, [self.entry("My house [ˈhaʊs]")])
        self.assertEqual(err.total, 1)
        self.assertEqual(err.warn_total, 0)
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(gates={"strict_tr": "yes"}), "t")

    def test_a_built_pack_reports_the_warning_too(self):
        cfg = batch_cfg()
        entries = [self.entry("My house [ˈhaʊs]")]
        with tempfile.TemporaryDirectory() as d:
            db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, Path(d) / "p")
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual((err.items, err.warn_total), ([], 1))


class BuildReportIpaTest(unittest.TestCase):
    def report(self, cfg):
        with tempfile.TemporaryDirectory() as d:
            work = Path(d) / "work" / cfg["language"]
            work.mkdir(parents=True)
            entries, _ = dc.convert(cfg, lean())
            entries, norm = dn.normalise(cfg, entries)
            (work / "normalise-report.json").write_text(json.dumps(norm), encoding="utf-8")
            sources = {"sources": {"wiktionary": {"date": "2026-10-30"}}}
            manifest, bld = db.build(cfg, entries, sources, Path(d) / "p")
            (work / "build-report.json").write_text(json.dumps(bld), encoding="utf-8")
            return di.build_report(work, Path(d) / "p")

    def test_a_pack_with_no_ipa_engine_says_so(self):
        cfg = batch_cfg()
        cfg["engines"] = {"variety": "none"}
        text = self.report(cfg)
        self.assertIn("No IPA engine configured", text)
        self.assertNotIn("every entry has", text)

    def test_a_pack_with_ipa_everywhere_still_says_every_entry_has_it(self):
        text = self.report(batch_cfg())
        self.assertIn("every entry has `ipa`", text)
        self.assertNotIn("No IPA engine configured", text)


class BlockListBatchTest(unittest.TestCase):
    def setUp(self):
        self.b = dl.Blocker(dl.load_config("es"))

    def test_the_new_terms_block_a_translation(self):
        for text in ("He bought condoms.", "A condom.", "She wore a sexy dress.", "An erotic novel.",
                     "Piss off!", "Don't piss on it.", "He is retarded.", "She copulated.", "They were copulating.",
                     "You shithead.", "You bastard!", "Kiss my butt.", "Her nipples hurt.", "A nipple.",
                     "She is a hooker.", "He is horny.", "Screw you!", "An erect penis.", "The nipple is erect."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)

    def test_ordinary_words_that_share_letters_are_left_alone(self):
        for text in ("Butter and bread.", "The bastion fell.", "He erected a statue.", "Screw the lid on.",
                     "A hook and a cook.", "Sexton rang the bell.", "The butte is high.", "Erecting a tent."):
            self.assertIsNone(self.b.reason(text, "tr"), text)

    def test_the_language_side_is_not_affected(self):
        self.assertIsNone(self.b.reason("Una butt de vino.", "t"))


class BlocklistAuditTest(unittest.TestCase):
    """The block lists apply at build time; a shipped pack that holds a hit
    does not fail the pack gate, and the audit reports it."""

    def make(self, root: Path):
        cfg = dl.load_config("es")
        entries = [{"id": "casa#noun", "h": "casa", "p": "noun", "s": [{"g": "house", "ex": [
                        {"t": "Mi casa.", "tr": "My bastard house.", "s": "w"}]}]},
                   {"id": "mesa#noun", "h": "mesa", "p": "noun", "s": [{"g": "table"}]}]
        db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, root / "es")
        return cfg

    def test_the_pack_gate_does_not_fail_on_a_block_list_hit_but_the_entry_gate_does(self):
        with tempfile.TemporaryDirectory() as d:
            cfg = self.make(Path(d))
            err, _ = dv.validate_pack(dict(cfg, checks=[]), Path(d) / "es")
            self.assertEqual(err.items, [])
            entries = [{"id": "casa#noun", "h": "casa", "p": "noun", "s": [{"g": "house", "ex": [
                {"t": "Mi casa.", "tr": "My bastard house.", "s": "w"}]}]}]
            err, _ = dv.validate_entries(cfg, entries)
            self.assertTrue(any("which no example may" in i for i in err.items))

    def test_the_audit_lists_the_hit_and_always_exits_zero(self):
        with tempfile.TemporaryDirectory() as d:
            self.make(Path(d))
            lines: list[str] = []
            self.assertEqual(dv.audit_blocklist(Path(d), lines.append), 0)
            self.assertEqual(lines[0], "audit es: 1 example(s) hit the block lists")
            self.assertIn("casa#noun: Mi casa. / My bastard house.", lines[1])
            self.assertEqual(dv.main(["--audit-blocklist", d]), 0)


class RedirectRowTagsTest(unittest.TestCase):
    def convert(self, tags, drop=("abbreviation", "misspelling")):
        cfg = batch_cfg(filters={"drop_form_tags": list(drop)})
        fo = form_of("cas", "casa")
        fo["senses"][0]["tags"] = tags
        return dc.convert(cfg, [rec("casa"), fo])

    def rows(self, entries):
        return [f[0] for f in entries[0].get("fm", [])]

    def test_a_form_of_sense_tagged_with_a_dropped_form_tag_gives_no_row(self):
        entries, report = self.convert(["abbreviation", "form-of"])
        self.assertEqual(self.rows(entries), [])
        self.assertIn("form not kept: its sense is tagged abbreviation (filters.drop_form_tags)", report["skipped"])

    def test_the_comparison_is_in_lower_case_and_an_alt_of_row_is_judged_by_its_own_tags(self):
        entries, report = self.convert(["Abbreviation"])
        self.assertIn("form not kept: its sense is tagged abbreviation (filters.drop_form_tags)", report["skipped"])
        self.assertEqual(self.rows(entries), [])
        cfg = batch_cfg(filters={"drop_form_tags": ["alternative"]})
        alt = {"word": "cas", "pos": "noun", "forms": [],
               "senses": [{"glosses": ["x"], "alt_of": [{"word": "casa"}]}]}
        entries, _ = dc.convert(cfg, [rec("casa"), alt])
        self.assertEqual(self.rows(entries), ["cas"])      # the added `alternative` tag is not judged

    def test_an_error_tag_drops_the_row_always(self):
        cfg = batch_cfg()
        fo = form_of("cas", "casa")
        fo["senses"][0]["tags"] = ["error-unknown-tag"]
        entries, _ = dc.convert(cfg, [rec("casa"), fo])
        self.assertEqual(self.rows(entries), ["cas"])      # convert_senses removes it from the sense first

    def test_an_untagged_form_of_gives_one_row_and_no_config_is_unchanged(self):
        entries, _ = self.convert([])
        self.assertEqual(self.rows(entries), ["cas"])
        entries, _ = self.convert(["abbreviation"], drop=())
        self.assertEqual(self.rows(entries), ["cas"])


class RelatedWordShapesTest(unittest.TestCase):
    """`derived`, `related`, `synonyms`, `antonyms` are lists of strings or of
    objects with a `word` (the Tagalog extract)."""

    def record(self, shape):
        mk = (lambda w: w) if shape == "str" else (lambda w: {"word": w, "tags": ["x"], "_dis1": "0 0"})
        r = rec("casa", derived=[mk("casita")], related=[mk("hogar")], synonyms=[mk("vivienda")],
                antonyms=[mk("calle")])
        r["senses"][0]["synonyms"] = [mk("hogar")]
        return r

    def test_both_shapes_give_the_same_entry(self):
        a, _ = dc.convert(batch_cfg(), [self.record("str")])
        b, _ = dc.convert(batch_cfg(), [self.record("dict")])
        self.assertEqual(a, b)
        self.assertEqual(a[0]["rel"], {"rel": ["hogar", "vivienda"], "der": ["casita"], "ant": ["calle"]})
        self.assertEqual(a[0]["s"][0]["syn"], ["hogar"])

    def test_an_item_with_no_usable_word_is_skipped_and_counted(self):
        r = rec("casa", related=[{"tags": ["x"]}, {"word": ""}, 5, {"word": "hogar"}])
        entries, report = dc.convert(batch_cfg(), [r])
        self.assertEqual(entries[0]["rel"], {"rel": ["hogar"]})
        self.assertEqual(report["skipped"]["related word dropped: no usable word"]["count"], 3)

    def test_fetch_keeps_words_of_either_shape(self):
        raw = {"word": "casa", "pos": "noun", "lang_code": "es", "senses": [{"glosses": ["x"]}],
               "derived": [{"word": "casita", "tags": ["x"]}, "casona", {"tags": []}]}
        self.assertEqual(df.prune(raw, batch_cfg())["derived"], ["casita", "casona"])


# --- Tool PR 2: lower_map, word joiners, per-pos caps, tag keep, gloss form-of, vi sort, info-only forms ---

def entries_pack(cfg, entries, d):
    manifest, _ = db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, Path(d) / "p")
    return manifest, dp.Pack(Path(d) / "p")


class LowerMapTest(unittest.TestCase):
    TR = {"I": "ı", "İ": "i"}

    def cfg(self, **kw):
        return {"search": {"strip_marks": False, "lowercase": True, "lower_map": self.TR, **kw}}

    def test_fold_maps_before_lower_case(self):
        cfg = self.cfg()
        self.assertEqual(dl.fold("ISPARTA", cfg), "ısparta")
        self.assertEqual(dl.fold("Işık", cfg), "ışık")
        self.assertEqual(dl.fold("İstanbul", cfg), "istanbul")
        self.assertEqual(dl.fold("ışık", cfg), "ışık")
        # without the map Python's own lower case runs: I is i
        plain = {"search": {"strip_marks": False, "lowercase": True}}
        self.assertEqual(dl.fold("ISPARTA", plain), "isparta")

    def test_words_map_too_and_a_language_without_the_key_is_unchanged(self):
        self.assertEqual(dl.words("ISPARTA Işık İzmir", lower_map=self.TR), ["ısparta", "ışık", "izmir"])
        self.assertEqual(dl.words("ISPARTA"), ["isparta"])
        self.assertEqual(dl.word_options({"search": {}}), {})
        self.assertEqual(dl.word_options(self.cfg()), {"lower_map": self.TR})

    def test_the_block_matcher_uses_it(self):
        cfg = batch_cfg(search={"lower_map": self.TR, "strip_marks": False}, examples={"block_words": ["ışık"]})
        b = dl.Blocker(cfg)
        self.assertIsNotNone(b.reason("Işık yandı.", "t"))
        self.assertIsNotNone(b.reason("IŞIK yandı.", "t"))
        self.assertIsNone(b.reason("Isık yandı.", "t"))

    def test_config_check(self):
        for bad in ({"lower_map": ["I"]}, {"lower_map": {"": "x"}}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(search=bad), "t")

    def test_pack_manifest_carries_it_and_reader_and_validator_agree(self):
        cfg = batch_cfg(search={"lower_map": self.TR, "strip_marks": False})
        entries = [{"id": "ısparta#noun", "h": "ısparta", "p": "noun", "s": [{"g": "a city"}]},
                   {"id": "Işık#noun", "h": "Işık", "p": "noun", "s": [{"g": "a name"}]}]
        with tempfile.TemporaryDirectory() as d:
            manifest, pack = entries_pack(cfg, entries, d)
            self.assertEqual(manifest["search"]["lower_map"], self.TR)
            self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup("ISPARTA")], ["ısparta"])
            self.assertEqual([pack.entry(r["n"])["h"] for r in pack.lookup("ışık")], ["Işık"])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])

    def test_the_collation_maps_the_headword_too(self):
        cfg = {"collation": {"alphabet": ["a", "b", "ı", "i", "j"]}, "search": {"lower_map": self.TR}}
        col = dl.Collator(cfg)
        self.assertLess(col.key("Işık"), col.key("ik"))      # I is ı, which sorts before i
        plain = dl.Collator({"collation": cfg["collation"]})
        self.assertGreater(plain.key("Işık"), plain.key("ik"))


class WordJoinersTest(unittest.TestCase):
    J = "׳״־'"

    def test_joiners_stay_between_letters_only(self):
        self.assertEqual(dl.words('צה"ל ג\'ינס', joiners=self.J + '"'), ['צה"ל', "ג'ינס"])
        self.assertEqual(dl.words("a-b 'a b' a' a'b", joiners="'"), ["a", "b", "a", "b", "a", "a'b"])
        self.assertEqual(dl.words("בית־ספר", joiners=self.J), ["בית־ספר"])
        self.assertEqual(dl.words("ג׳ינס", joiners=self.J), ["ג׳ינס"])
        self.assertEqual(dl.words("ג׳ינס"), ["ג", "ינס"])        # without the option: a separator as before

    def test_options_from_the_config(self):
        cfg = {"search": {"strip_marks": True, "lowercase": True, "word_joiners": ["׳", "'"], "drop_chars": ["‌"]}}
        self.assertEqual(dl.word_options(cfg), {"zwnj": True, "joiners": "׳'"})

    def test_block_word_does_not_hit_a_longer_word_that_holds_it(self):
        cfg = batch_cfg(scripts=["HEBREW", "LATIN"], search={"word_joiners": ["'"], "strip_marks": False},
                        examples={"block_words": ["אנס"]})
        b = dl.Blocker(cfg)
        self.assertIsNotNone(b.reason("הוא אנס אותה", "t"))
        self.assertIsNone(b.reason("יש לו צ'אנס", "t"))
        no_joiner = dl.Blocker(batch_cfg(scripts=["HEBREW", "LATIN"], search={"strip_marks": False},
                                         examples={"block_words": ["אנס"]}))
        self.assertIsNotNone(no_joiner.reason("יש לו צ'אנס", "t"))     # the old behaviour

    def test_example_linking_matches_whole_words_with_joiners(self):
        cfg = batch_cfg(scripts=["HEBREW", "LATIN"], search={"word_joiners": ["'", '"'], "strip_marks": False})
        entries = [fake("ג'ינס", "noun"), fake("ג", "noun"), fake("צה\"ל", "noun")]
        lk = dx.Linker(cfg, entries)
        ws, _ = lk.tokens("קניתי ג'ינס חדשים של צה\"ל")
        self.assertIn("ג'ינס", ws)
        self.assertIn('צה"ל', ws)
        self.assertEqual(set(lk.hits(ws)), {0, 2})

    def test_config_check(self):
        for bad in ({"word_joiners": "'"}, {"word_joiners": ["ab"]}, {"word_joiners": [1]}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(search=bad), "t")


class TargetFirstAlternativeTest(unittest.TestCase):
    def test_the_first_alternative_is_the_target(self):
        cfg = batch_cfg(filters={"target_first_alternative": "\\"})
        entries, report = dc.convert(cfg, [rec("casa"), form_of("cas", "casa\\casita")])
        self.assertEqual(entries[0]["fm"], [["cas", []]])
        self.assertEqual(report["skipped"][
            "form-of target had alternatives: the first taken (filters.target_first_alternative)"]["count"], 1)

    def test_alt_of_too_and_absent_key_is_unchanged(self):
        alt = {"word": "cas", "pos": "noun", "forms": [],
               "senses": [{"glosses": ["x"], "alt_of": [{"word": "casa\\b"}]}]}
        entries, _ = dc.convert(batch_cfg(filters={"target_first_alternative": "\\"}), [rec("casa"), alt])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["cas"])
        entries, report = dc.convert(batch_cfg(), [rec("casa"), alt])
        self.assertNotIn("fm", entries[0])
        self.assertIn("form not kept: its base word is not an entry", report["skipped"])

    def test_config_check(self):
        for bad in ("", 3, ["\\"]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"target_first_alternative": bad}), "t")


class MaxFormsByPosTest(unittest.TestCase):
    def forms(self, n):
        return [{"form": f"f{i}", "tags": ["x"]} for i in range(n)]

    def test_the_pos_cap_overrides_the_global_one(self):
        recs = [rec("a", pos="verb", forms=self.forms(30)), rec("b", pos="noun", forms=self.forms(30))]
        entries, _ = dc.convert(batch_cfg(filters={"max_forms": 5, "max_forms_by_pos": {"verb": 20}}), recs)
        got = {e["h"]: len(e["fm"]) for e in entries}
        self.assertEqual(got, {"a": 20, "b": 5})

    def test_without_the_key_the_global_cap_applies_and_a_big_cap_is_not_blocked(self):
        entries, _ = dc.convert(batch_cfg(filters={"max_forms": 5}), [rec("a", pos="verb", forms=self.forms(30))])
        self.assertEqual(len(entries[0]["fm"]), 5)
        entries, _ = dc.convert(batch_cfg(filters={"max_forms": 5, "max_forms_by_pos": {"verb": 2000}}),
                                [rec("a", pos="verb", forms=self.forms(1900))])
        self.assertEqual(len(entries[0]["fm"]), 1900)

    def test_a_big_table_builds_and_validates(self):
        cfg = batch_cfg(filters={"max_forms": 5, "max_forms_by_pos": {"verb": 2000}})
        entries, _ = dc.convert(cfg, [rec("a", pos="verb", forms=self.forms(1900))])
        with tempfile.TemporaryDirectory() as d:
            manifest, _ = entries_pack(cfg, entries, d)
            self.assertEqual(manifest["counts"]["forms"], 1900)
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])

    def test_config_check(self):
        for bad in ({"verb": -1}, {"nope": 5}, {"verb": "x"}, ["verb"]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"max_forms_by_pos": bad}), "t")


class KeepSenseTagsTest(unittest.TestCase):
    def sense(self, gloss, tags=(), raw=()):
        return {"glosses": [gloss], "tags": list(tags), "raw_tags": list(raw)}

    def test_only_senses_with_a_kept_tag_stay(self):
        r = rec("x")
        r["senses"] = [self.sense("mandarin only"), self.sense("canto", raw=["Cantonese"]),
                       self.sense("both", tags=["colloquial", "Cantonese"])]
        entries, report = dc.convert(batch_cfg(filters={"keep_sense_tags": ["Cantonese"]}), [r])
        self.assertEqual([s["g"] for s in entries[0]["s"]], ["canto", "both"])
        self.assertEqual(report["skipped"]["sense dropped: no tag of filters.keep_sense_tags"]["count"], 1)

    def test_an_entry_with_no_such_sense_is_dropped_and_counted(self):
        r = rec("x")
        r["senses"] = [self.sense("mandarin only")]
        entries, report = dc.convert(batch_cfg(filters={"keep_sense_tags": ["cantonese"]}), [r, rec("y")])
        self.assertEqual(entries, [])
        self.assertEqual(report["skipped"]["record dropped: no sense with a kept tag"]["count"], 2)

    def test_the_tag_is_matched_as_a_word_like_dropped_tags(self):
        r = rec("x")
        r["senses"] = [self.sense("a", tags=["Hong-Kong-Cantonese"])]
        entries, _ = dc.convert(batch_cfg(filters={"keep_sense_tags": ["cantonese"]}), [r])
        self.assertEqual(len(entries), 1)

    def test_a_form_of_sense_without_the_tag_makes_no_row(self):
        fo = form_of("cas", "casa")
        fo["senses"][0]["tags"] = ["cantonese"]
        other = form_of("kasa", "casa")
        entries, _ = dc.convert(batch_cfg(filters={"keep_sense_tags": ["cantonese"]}),
                                [{**rec("casa"), "senses": [self.sense("h", tags=["cantonese"])]}, fo, other])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["cas"])

    def test_the_tags_are_lower_cased_on_load_and_checked(self):
        cfg = batch_cfg(filters={"keep_sense_tags": ["Cantonese"]})
        dl.lowercase_tags(cfg)
        self.assertEqual(cfg["filters"]["keep_sense_tags"], ["cantonese"])
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(filters={"keep_sense_tags": "cantonese"}), "t")

    def test_no_key_keeps_everything(self):
        entries, _ = dc.convert(batch_cfg(), [rec("x")])
        self.assertEqual(len(entries), 1)


class GlossFormOfTest(unittest.TestCase):
    RULE = {"pattern": r"^((?:(?! of ).)+) of (\S+)$", "prefixes": ["third-person singular", "plural"]}

    def convert(self, records, rules=None):
        return dc.convert(batch_cfg(filters={"gloss_form_of": rules or [self.RULE]}), records)

    def test_a_matching_gloss_becomes_a_form_row_with_its_description(self):
        r = rec("halmom", gloss="third-person singular single-possession possessive of halom")
        entries, report = self.convert([rec("halom"), r])
        self.assertEqual([e["h"] for e in entries], ["halom"])
        self.assertEqual(entries[0]["fm"], [["halmom", ["third-person singular single-possession possessive"]]])
        self.assertIn("sense turned into a form row of its base word (filters.gloss_form_of; "
                      "dropped later if the base word is not an entry)", report["skipped"])

    def test_the_row_is_found_by_search(self):
        cfg = batch_cfg(filters={"gloss_form_of": [self.RULE]})
        entries, _ = dc.convert(cfg, [rec("halom"), rec("halmom", gloss="plural of halom")])
        with tempfile.TemporaryDirectory() as d:
            _, pack = entries_pack(cfg, entries, d)
            hit = pack.lookup("halmom")
            self.assertEqual([(r["via"], pack.entry(r["n"])["h"]) for r in hit], [("f", "halom")])
            self.assertEqual(pack.entry(hit[0]["n"])["fm"], [["halmom", ["plural"]]])

    def test_a_prefix_not_in_the_list_keeps_the_sense_as_it_is(self):
        entries, _ = self.convert([rec("halom"), rec("x", gloss="diminutive of halom")])
        self.assertEqual({e["h"] for e in entries}, {"halom", "x"})
        self.assertNotIn("fm", entries[0])

    def test_prefix_is_whole_words_and_case_insensitive(self):
        entries, _ = self.convert([rec("halom"), rec("x", gloss="Plural of halom")])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["x"])
        entries, _ = self.convert([rec("halom"), rec("y", gloss="pluralish of halom")])
        self.assertEqual({e["h"] for e in entries}, {"halom", "y"})

    def test_a_base_word_that_is_not_an_entry_drops_the_sense_and_counts(self):
        entries, report = self.convert([rec("halmom", gloss="plural of nothere")])
        self.assertEqual(entries, [])
        self.assertEqual(report["skipped"]["form not kept: its base word is not an entry"]["count"], 1)

    def test_other_senses_of_the_record_stay(self):
        r = rec("halmom", gloss="plural of halom")
        r["senses"].append({"glosses": ["a real meaning"]})
        entries, _ = self.convert([rec("halom"), r])
        by = {e["h"]: e for e in entries}
        self.assertEqual([s["g"] for s in by["halmom"]["s"]], ["a real meaning"])
        self.assertEqual([f[0] for f in by["halom"]["fm"]], ["halmom"])

    def test_no_key_changes_nothing_and_bad_rules_are_refused(self):
        entries, _ = dc.convert(batch_cfg(), [rec("halom"), rec("halmom", gloss="plural of halom")])
        self.assertEqual(len(entries), 2)
        for bad in ([{"pattern": "(["}], [{"pattern": "^(.+) of$"}],
                    [{"pattern": "^(.+) of (.+)$", "prefixes": "x"}], {"a": 1}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"gloss_form_of": bad}), "t")


class VietnameseSortTest(unittest.TestCase):
    ALPHABET = list("aăâbcdđeêghiklmnoôơpqrstuưvxy")

    def col(self):
        return dl.Collator({"collation": {"alphabet": self.ALPHABET, "sort": "vi"}})

    def test_letters_with_marks_are_their_own_letters(self):
        c = self.col()
        order = ["an", "ao", "ăn", "ân", "ba", "da", "dê", "đa", "ep", "êm", "ma", "on", "ôn", "ơn", "ua", "uy", "ưa"]
        self.assertEqual(sorted(reversed(order), key=c.key), order)

    def test_tones_break_ties_in_the_standard_order(self):
        c = self.col()
        tones = ["ma", "mà", "mả", "mã", "má", "mạ"]
        self.assertEqual(sorted(reversed(tones), key=c.key), tones)
        self.assertEqual(sorted(["ốc", "ộc", "ôn", "ốn"], key=c.key), ["ốc", "ộc", "ôn", "ốn"])
        # a letter beats a tone: ă with a tone is still after plain a and before â
        self.assertLess(c.key("ắn"), c.key("ân"))
        self.assertLess(c.key("ao"), c.key("ắn"))

    def test_decomposed_input_sorts_like_precomposed(self):
        import unicodedata
        c = self.col()
        for w in ("ằn", "ộc", "Đức", "hoà", "ưởng"):
            self.assertEqual(c.key(unicodedata.normalize("NFD", w))[:2], c.key(unicodedata.normalize("NFC", w))[:2])

    def test_spaces_and_case_do_not_count(self):
        c = self.col()
        self.assertEqual(c.key("Ba Lô")[0], c.key("balô")[0])

    def test_jump_letters(self):
        c = self.col()
        self.assertEqual([c.letter(w) for w in ("ằn", "ộc", "Đà", "ưa", "ba", "zoo", "1")],
                         ["ă", "ô", "đ", "ư", "b", "#", "#"])

    def test_the_mode_is_known_and_unknown_modes_are_still_refused(self):
        self.assertIn("vi", dl.SORT_MODES)
        cfg = batch_cfg()
        cfg["collation"]["sort"] = "vi"
        dl.check_config(cfg, "t")
        cfg["collation"]["sort"] = "zz"
        with self.assertRaises(dl.ConfigError):
            dl.check_config(cfg, "t")

    def test_pack_is_ordered_carries_the_sort_and_validates(self):
        cfg = batch_cfg()
        cfg["collation"] = {"alphabet": self.ALPHABET, "sort": "vi"}
        heads = ["ơn", "ốc", "đa", "ba", "ân", "ăn", "an", "bà"]
        entries = [{"id": f"{h}#noun", "h": h, "p": "noun", "s": [{"g": "x"}]} for h in heads]
        with tempfile.TemporaryDirectory() as d:
            manifest, pack = entries_pack(cfg, entries, d)
            self.assertEqual(manifest["sort"], "vi")
            self.assertEqual([pack.entry(n)["h"] for n in range(8)],
                             ["an", "ăn", "ân", "ba", "bà", "đa", "ốc", "ơn"])
            self.assertEqual([j["l"] for j in manifest["jump"]], ["a", "ă", "â", "b", "đ", "ô", "ơ"])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])


class InfoOnlyFormsTest(unittest.TestCase):
    def entries(self):
        return [{"id": "书#noun", "h": "书", "p": "noun", "s": [{"g": "book"}],
                 "fm": [["本", ["classifier"]], ["册", ["Classifier", "formal"]], ["書", ["traditional"]]]},
                {"id": "本#noun", "h": "本", "p": "noun", "s": [{"g": "root"}]}]

    def cfg(self, **flt):
        return batch_cfg(scripts=["CJK", "LATIN"], filters=flt, search={"strip_marks": False})

    def test_rows_stay_in_the_entry_but_have_no_index_key(self):
        cfg = self.cfg(forms_info_only_tags=["classifier"])
        dl.lowercase_tags(cfg)
        with tempfile.TemporaryDirectory() as d:
            manifest, pack = entries_pack(cfg, self.entries(), d)
            self.assertEqual(manifest["search"]["forms_info_only_tags"], ["classifier"])
            self.assertEqual(manifest["counts"]["forms"], 3)
            book = next(pack.entry(n) for n in range(2) if pack.entry(n)["h"] == "书")
            self.assertEqual([f[0] for f in book["fm"]], ["本", "册", "書"])
            self.assertEqual(pack.lookup("册"), [])
            self.assertEqual([(r["via"], pack.entry(r["n"])["h"]) for r in pack.lookup("書")], [("f", "书")])
            # 本 is a headword of its own entry and is not also a form hit of 书
            self.assertEqual([(r["via"], pack.entry(r["n"])["h"]) for r in pack.lookup("本")], [("h", "本")])
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])

    def test_the_validator_catches_a_pack_whose_index_disagrees(self):
        cfg = self.cfg(forms_info_only_tags=["classifier"])
        with tempfile.TemporaryDirectory() as d:
            entries_pack(self.cfg(), self.entries(), d)          # built with every key
            mpath = Path(d) / "p" / "manifest.json"
            m = json.loads(mpath.read_text(encoding="utf-8"))
            m["search"]["forms_info_only_tags"] = ["classifier"]
            mpath.write_text(json.dumps(m, ensure_ascii=False), encoding="utf-8")
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertTrue(any("index rows point at an entry that does not hold them" in x for x in err.items),
                            err.items)

    def test_no_key_has_no_manifest_key_and_indexes_every_form(self):
        with tempfile.TemporaryDirectory() as d:
            manifest, pack = entries_pack(self.cfg(), self.entries(), d)
            self.assertNotIn("forms_info_only_tags", manifest["search"])
            self.assertEqual([(r["via"], pack.entry(r["n"])["h"]) for r in pack.lookup("册")], [("f", "书")])

    def test_sentences_are_not_linked_by_such_a_form(self):
        cfg = self.cfg(forms_info_only_tags=["classifier"])
        dl.lowercase_tags(cfg)
        ents = [{"id": "书#noun", "h": "书", "p": "noun", "s": [{"g": "book"}], "fm": [["册", ["classifier"]]]}]
        self.assertNotIn("册", dx.Linker(cfg, ents).form)
        self.assertIn("册", dx.Linker(self.cfg(), ents).form)

    def test_config_check(self):
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(filters={"forms_info_only_tags": "classifier"}), "t")


class BlockListBatch2Test(unittest.TestCase):
    def setUp(self):
        self.b = dl.Blocker(dl.load_config("es"))

    def test_the_new_words_block_a_translation(self):
        for text in ("He was naked.", "A nude painting.", "Chicken breasts.", "She was fondled.", "A virgin.",
                     "He drowned.", "Cunnilingus."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)

    def test_whole_words_only(self):
        for text in ("A breast pocket.", "The nakedness of it.", "He fondly remembers.",
                     "Virginia is a state.", "They drown slowly.", "A sexton rang the bell."):
            self.assertIsNone(self.b.reason(text, "tr"), text)

    def test_known_overblocking_is_the_listed_words_themselves(self):
        # Documented: these ordinary uses are blocked along with the rest.
        for text in ("Virgin olive oil.", "The Virgin Mary.", "A naked eye.", "The sailor drowned at sea."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)


class ValidateAllIndexOptionTest(unittest.TestCase):
    def test_skip_ignores_a_missing_or_stale_index_but_default_fails(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            build_fixture_pack(root)
            self.assertEqual(dv.validate_all(root), 1)                    # missing index
            self.assertEqual(dv.validate_all(root, "skip"), 0)
            (root / "index.json").write_text("{}\n", encoding="utf-8")
            self.assertEqual(dv.validate_all(root), 1)                    # stale index
            self.assertEqual(dv.validate_all(root, "skip"), 0)
            self.assertEqual(dv.main(["--all", str(root)]), 1)
            self.assertEqual(dv.main(["--all", str(root), "--index", "check"]), 1)
            self.assertEqual(dv.main(["--all", str(root), "--index", "skip"]), 0)
            self.assertEqual(dv.main(["--all", str(root), "--index=skip"]), 0)
            self.assertEqual(dv.main(["--all", str(root), "--index", "bogus"]), 2)

    def test_skip_still_validates_every_pack(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            build_fixture_pack(root)
            (root / "es" / "e0000.jsonl.gz").write_bytes(b"corrupt")
            self.assertEqual(dv.validate_all(root, "skip"), 1)


class GlossFormOfFixesTest(unittest.TestCase):
    RULE = {"pattern": r"^((?:(?! of ).)+) of (\S+)$", "prefixes": ["third-person singular", "plural"]}
    LAZY = {"pattern": r"^(.+?) of (\S+)$", "prefixes": ["plural"]}

    def convert(self, records, rule=None):
        return dc.convert(batch_cfg(filters={"gloss_form_of": [rule or self.RULE]}), records)

    def test_a_description_with_of_inside_is_not_converted(self):
        for gloss in ("plural of a piece of cake", "plural of the king of France"):
            for rule in (self.RULE, self.LAZY):
                entries, _ = self.convert([rec("cake"), rec("x", gloss=gloss)], rule)
                self.assertEqual({e["h"] for e in entries}, {"cake", "x"}, (gloss, rule))
                self.assertNotIn("fm", entries[0])

    def test_the_possessive_example_is_converted(self):
        entries, _ = self.convert([rec("halom"), rec("halmom", gloss="third-person singular single-possession possessive of halom")])
        self.assertEqual(entries[0]["fm"], [["halmom", ["third-person singular single-possession possessive"]]])

    def test_the_tag_is_lower_case_and_the_base_word_loses_trailing_punctuation(self):
        entries, _ = self.convert([rec("dog"), rec("dogs", gloss="Plural of dog.")])
        self.assertEqual(entries[0]["fm"], [["dogs", ["plural"]]])
        entries, _ = self.convert([rec("dog"), rec("dogs", gloss="plural of dog;")])
        self.assertEqual([f[0] for f in entries[0]["fm"]], ["dogs"])

    def test_an_optional_group_that_does_not_match_does_not_crash(self):
        rule = {"pattern": r"^(plural)(?: of (\S+))?$", "prefixes": ["plural"]}
        entries, _ = self.convert([rec("dog"), rec("x", gloss="plural")], rule)
        self.assertEqual({e["h"] for e in entries}, {"dog", "x"})


class EnglishGlossFoldTest(unittest.TestCase):
    def test_gloss_search_ignores_the_language_lower_map(self):
        cfg = batch_cfg(search={"lower_map": {"I": "ı", "İ": "i"}, "strip_marks": False})
        entries = [{"id": "ada#noun", "h": "ada", "p": "noun", "s": [{"g": "Island"}]},
                   {"id": "italyan#noun", "h": "italyan", "p": "noun", "s": [{"g": "Italian"}]}]
        with tempfile.TemporaryDirectory() as d:
            _, pack = entries_pack(cfg, entries, d)
            for q in ("island", "Island", "ISLAND"):
                self.assertEqual([pack.entry(r["n"])["h"] for r in pack.gloss(q)], ["ada"], q)
            for q in ("italian", "Italian", "ITALIAN"):
                self.assertEqual([pack.entry(r["n"])["h"] for r in pack.gloss(q)], ["italyan"], q)
            err, _ = dv.validate_pack(cfg, Path(d) / "p")
            self.assertEqual(err.items, [])


class JapaneseFullReadingTest(unittest.TestCase):
    def cfg(self):
        return batch_cfg(language="ja", scripts=["CJK", "HIRAGANA", "KATAKANA"],
                         engines={"reading_source": "head_template", "reading": True},
                         search={"strip_marks": False, "kana_fold": True})

    def reading(self, word, ruby=None, head=None):
        forms = [{"form": word, "tags": ["canonical"], "ruby": ruby}] if ruby else []
        heads = [{"name": "ja-noun", "args": {"1": head}}] if head else []
        entries, _ = dc.convert(self.cfg(), [rec(word, "noun", head_templates=heads, forms=forms)])
        return entries[0].get("rs")

    def test_mixed_headwords_keep_their_own_kana_in_the_reading(self):
        self.assertEqual(self.reading("1ミリ", [["1", "いち"]]), "いちミリ")
        self.assertEqual(self.reading("大アナコンダ", [["大", "おお"]], "おお"), "おおアナコンダ")
        self.assertEqual(self.reading("除夜の鐘", [["除夜", "じょや"], ["鐘", "かね"]]), "じょやのかね")
        self.assertEqual(self.reading("お世話をする", [["世話", "せわ"]]), "おせわをする")
        self.assertEqual(self.reading("口にする", [["口", "くち"]]), "くちにする")

    def test_ruby_that_leaves_a_kanji_uncovered_gives_no_reading(self):
        self.assertIsNone(self.reading("日本", [["日", "に"]]))

    def test_a_template_reading_is_used_only_when_it_holds_the_headwords_kana_in_order(self):
        self.assertEqual(self.reading("除夜の鐘", None, "じょやのかね"), "じょやのかね")
        self.assertIsNone(self.reading("除夜の鐘", None, "じょやかね"))
        self.assertIsNone(self.reading("大アナコンダ", None, "おお"))
        self.assertEqual(self.reading("桜", None, "さくら"), "さくら")

    def test_a_respelling_of_the_headword_ships_no_rd_but_keeps_the_ipa(self):
        cfg = self.cfg()
        cfg["engines"]["ipa"] = "transcribe"
        entries, _ = dc.convert(cfg, [rec("アカ", "noun", head_templates=[{"name": "ja-noun", "args": {"1": "あか"}}]),
                                      rec("1ミリ", "noun", forms=[{"form": "1ミリ", "ruby": [["1", "いち"]]}])])
        out, _ = dn.normalise(cfg, entries)
        by = {e["h"]: e for e in out}
        self.assertNotIn("rd", by["アカ"])
        self.assertIn("ipa", by["アカ"])
        self.assertEqual(by["1ミリ"]["rd"], "いちミリ")


class JapaneseExampleLinesTest(unittest.TestCase):
    def convert(self, examples, ja=True):
        eng = {"reading_source": "head_template"} if ja else {}
        cfg = batch_cfg(language="ja", scripts=["CJK", "HIRAGANA", "KATAKANA"], engines=eng,
                        search={"strip_marks": False})
        r = rec("できる", "verb")
        r["senses"][0]["examples"] = examples
        return dc.convert(cfg, [r])

    def test_only_the_first_line_of_the_text_is_kept_and_the_cut_is_counted(self):
        entries, report = self.convert([{"text": "できる\ndekiru\nEnglish", "translation": "I can."}])
        self.assertEqual(entries[0]["s"][0]["ex"], [{"t": "できる", "tr": "I can.", "s": "w"}])
        self.assertIn("example text cut to its first line (romaji and English lines dropped)",
                      json.dumps(report, ensure_ascii=False))

    def test_a_translation_with_a_newline_or_a_text_with_no_japanese_is_dropped(self):
        entries, report = self.convert([{"text": "できる\nx", "translation": "I can.\nromaji"},
                                        {"text": "dekiru\nできる", "translation": "I can."}])
        self.assertNotIn("ex", entries[0]["s"][0])
        text = json.dumps(report, ensure_ascii=False)
        self.assertIn("translation holds a newline", text)
        self.assertIn("no Japanese text on its first line", text)

    def test_a_language_without_the_reading_source_keeps_examples_as_they_were(self):
        entries, _ = self.convert([{"text": "a\nb", "translation": "c\nd"}], ja=False)
        self.assertEqual(entries[0]["s"][0]["ex"], [{"t": "a\nb", "tr": "c\nd", "s": "w"}])


# --- Batch 3 (2026-12): template leaks, gloss cleaner, exact accents, topics, block list ---

class TemplateLeakFormTest(unittest.TestCase):
    def test_a_form_with_braces_is_dropped_and_counted(self):
        r = rec("kitab")
        r["forms"] = [{"form": "{{{3}}}ো", "tags": ["plural"]}, {"form": "x}}", "tags": ["plural"]},
                      {"form": "kitabs", "tags": ["plural"]}]
        entries, report = dc.convert(batch_cfg(), [r])
        self.assertEqual(entries[0]["fm"], [["kitabs", ["plural"]]])
        self.assertEqual(report["skipped"]["form dropped: a template leak ({{ or }} in its text)"]["count"], 2)

    def test_a_redirect_form_with_braces_is_dropped(self):
        entries, report = dc.convert(batch_cfg(), [rec("dog"), form_of("{{{1}}}s", "dog")])
        self.assertNotIn("fm", entries[0])
        self.assertIn("form dropped: a template leak ({{ or }} in its text)", report["skipped"])


class GlossAndEtymologyResidueTest(unittest.TestCase):
    def test_gloss_cleaner(self):
        f = dc.strip_gloss_residue
        self.assertEqual(f("Bosnia<region of the country of Bosnia-Herzegovina>"), "Bosnia")
        self.assertEqual(f("native or inhabitant of >the department of Guair\u00e1"),
                         "native or inhabitant of the department of Guair\u00e1")
        self.assertEqual(f("a {{{name}}} thing [Alt: {{{n}}} rook] here"), "a thing here")
        for keep in ("an ordinary gloss (informal)", "the sign (<)", "a > b", "maps x -> y", "at least (>=)"):
            self.assertEqual(f(keep), keep)

    def test_gloss_is_cleaned_in_a_conversion_and_counted(self):
        entries, report = dc.convert(batch_cfg(), [rec("a", gloss="Bosnia<region of the country>"),
                                                   rec("b", gloss="{{{name}}}")])
        self.assertEqual([e["h"] for e in entries], ["a"])
        self.assertEqual(entries[0]["s"][0]["g"], "Bosnia")
        self.assertEqual(report["skipped"]["gloss cleaned: template remnants, <...> notes or stray < > removed"]["count"], 2)

    def test_etymology_remnants_are_stripped_or_the_etymology_dropped(self):
        mostly = "[Alt: {{{square}}} black rook] " * 30
        entries, report = dc.convert(batch_cfg(), [rec("apertura", etymology_text=mostly),
                                                   rec("b", etymology_text="From Latin b. [Alt: {{{x}}} y] Then c.")])
        by = {e["h"]: e for e in entries}
        self.assertNotIn("ety", by["apertura"])
        self.assertEqual(by["b"]["ety"], "From Latin b. Then c.")
        self.assertIn("etymology dropped: more than half of it is template remnants", report["skipped"])

    def test_the_etymology_arrow_is_left_alone(self):
        entries, _ = dc.convert(batch_cfg(), [rec("a", etymology_text="From < Latin casa < Greek.")])
        self.assertEqual(entries[0]["ety"], "From < Latin casa < Greek.")


class ExactAccentTest(unittest.TestCase):
    ENTS = [{"id": "sud-est#noun", "h": "sud-est", "p": "noun", "s": [{"g": "southeast"}]},
            {"id": "facilit\u00e9#noun", "h": "facilit\u00e9", "p": "noun", "s": [{"g": "ease"}]}]

    def link(self, exact, *texts):
        cfg = batch_cfg(tatoeba={"exact_accent": exact, "require_gloss_match": False})
        ents = copy.deepcopy(self.ENTS)
        dx.link(cfg, ents, [pair(i + 1, t) for i, t in enumerate(texts)])
        return {e["h"]: [x["id"] for x in e.get("ex", [])] for e in ents}

    def test_off_by_default_an_unaccented_word_and_apart_words_link(self):
        got = self.link(False, "le sud est grand", "c'est facilite totale")
        self.assertEqual(got["sud-est"], [1])
        self.assertEqual(got["facilit\u00e9"], [2])

    def test_on_accents_and_hyphens_must_match(self):
        got = self.link(True, "le sud est grand", "c'est facilite totale")
        self.assertEqual(got, {"sud-est": [], "facilit\u00e9": []})
        got = self.link(True, "le vent du sud-est", "quelle facilit\u00e9 totale")
        self.assertEqual(got, {"sud-est": [1], "facilit\u00e9": [2]})

    def test_config_check(self):
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(tatoeba={"exact_accent": "yes"}), "t")


class DropSenseTopicsTest(unittest.TestCase):
    def convert(self, **flt):
        a = rec("a")
        a["senses"] = [{"glosses": ["g1"], "topics": ["Sexuality"]}, {"glosses": ["g2"], "topics": ["anatomy"]}]
        b = rec("b")
        b["senses"] = [{"glosses": ["g1"], "topics": ["sex"]}]
        return dc.convert(batch_cfg(filters=flt), [a, b])

    def test_senses_with_a_listed_topic_are_dropped_and_the_empty_entry_too(self):
        entries, report = self.convert(drop_sense_topics=["sexuality", "sex"])
        self.assertEqual([(e["h"], [s["g"] for s in e["s"]]) for e in entries], [("a", ["g2"])])
        self.assertEqual(report["skipped"]["sense dropped: topic sexuality (filters.drop_sense_topics)"]["count"], 1)
        self.assertIn("record dropped: no usable sense", report["skipped"])

    def test_without_the_key_nothing_is_dropped(self):
        entries, _ = self.convert()
        self.assertEqual([e["h"] for e in entries], ["a", "b"])

    def test_the_lean_extract_keeps_topics(self):
        self.assertIn("topics", df.KEEP_SENSE)

    def test_config_check(self):
        with self.assertRaises(dl.ConfigError):
            dl.check_config(batch_cfg(filters={"drop_sense_topics": "sex"}), "t")


class BlockListBatch3Test(unittest.TestCase):
    def setUp(self):
        self.b = dl.Blocker(dl.load_config("es"))

    def test_new_terms_block_a_translation(self):
        for text in ("He was tortured.", "They torture animals.", "Torturing a cat.", "She was strangled.",
                     "He strangles it.", "A busty girl.", "That big busted blonde was dumb as a rock.",
                     "A big-busted woman.", "Sexual assault is a crime.", "Sexual abuse.", "Sexual violence.",
                     "A gang rape.", "The rapist ran."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)

    def test_look_alike_words_are_not_blocked(self):
        for text in ("Grape juice.", "The curtains were draped.", "My therapist helps.", "Strangely quiet.",
                     "A tortuous road.", "A busted pipe.", "The bust of Caesar.", "Rapeseed oil.", "Scrape it."):
            self.assertIsNone(self.b.reason(text, "tr"), text)

    def test_plain_kill_and_murder_stay_allowed(self):
        for text in ("They kill time.", "A murder mystery."):
            self.assertIsNone(self.b.reason(text, "tr"), text)


class ExactAccentSeparatorTest(unittest.TestCase):
    def link(self, heads, *texts):
        cfg = batch_cfg(tatoeba={"exact_accent": True, "require_gloss_match": False})
        ents = [{"id": f"{h}#noun", "h": h, "p": "noun", "s": [{"g": "thing"}]} for h in heads]
        dx.link(cfg, ents, [pair(i + 1, t) for i, t in enumerate(texts)])
        return {e["h"]: [x["id"] for x in e.get("ex", [])] for e in ents}

    def test_a_headword_with_a_hyphen_and_a_space(self):
        got = self.link(["est-ce que"], "est-ce que tu viens", "est ce que tu viens")
        self.assertEqual(got["est-ce que"], [1])
        got = self.link(["porte-monnaie \u00e9lectronique"], "un porte-monnaie \u00e9lectronique", "un porte monnaie \u00e9lectronique")
        self.assertEqual(got["porte-monnaie \u00e9lectronique"], [1])

    def test_a_plain_hyphenated_headword_still_needs_its_hyphen(self):
        got = self.link(["sud-est"], "le sud est grand", "le vent du sud-est")
        self.assertEqual(got["sud-est"], [2])


class GlossSymbolResidueTest(unittest.TestCase):
    def test_symbols_are_kept(self):
        for keep in ("I <3 you", "x>y", "if x<5 then", "a <-> b", "the symbols (<) and (>)", "the sign (<)",
                     "a > b", "maps x -> y", "at least (>=)", "an ordinary gloss (informal)"):
            self.assertEqual(dc.strip_gloss_residue(keep), keep)

    def test_residue_is_cleaned(self):
        for gloss, want in (("Bosnia<region of the country of Bosnia-Herzegovina>", "Bosnia"),
                            ("native or inhabitant of >the department of Guair\u00e1",
                             "native or inhabitant of the department of Guair\u00e1"),
                            ("Foo <b>bar</b> baz", "Foo bar baz"),
                            ("a {{{name}}} thing [Alt: {{{n}}} rook] here", "a thing here")):
            self.assertEqual(dc.strip_gloss_residue(gloss), want)


def soft_page(word, *targets, pos="character", glosses=None):
    """A Kaikki soft-redirect page: a record with a `redirects` list and, by
    default, no sense gloss (`glosses` gives a source sense text instead)."""
    senses = [{"glosses": glosses}] if glosses else []
    return {"word": word, "pos": pos, "lang_code": "xx", "forms": [], "senses": senses,
            "redirects": list(targets)}


class _HeadwordFormBase(unittest.TestCase):
    def convert(self, records, **flt):
        cfg = batch_cfg(scripts=["CJK"], filters={
            "pos": {"noun": "noun", "character": "char"}, **flt,
            "headword_form": {"tag": "simplified-chinese", "scripts": ["CJK"]}})
        return dc.convert(cfg, records)

    def heads(self, records, **flt):
        entries, report = self.convert(records, **flt)
        return {e["h"]: e for e in entries}, report

    @staticmethod
    def row(form, *tags):
        return {"form": form, "tags": list(tags) or ["Simplified-Chinese"]}


class HeadwordFormTagsTest(_HeadwordFormBase):
    def test_only_a_row_with_exactly_the_tag_is_the_headword(self):
        # 西: a Simplified-tagged alternative (a variant 卤-like row) is ignored
        by, _ = self.heads([rec("西", forms=[self.row("卤", "Simplified-Chinese", "alternative"),
                                              self.row("西")])])
        self.assertEqual(list(by), ["西"])
        self.assertEqual(by["西"].get("hf"), None)

    def test_a_variant_only_row_leaves_the_title_as_headword(self):
        by, report = self.heads([rec("西", forms=[self.row("卤", "Simplified-Chinese", "alternative")])])
        self.assertEqual(list(by), ["西"])
        self.assertEqual(report["stats"]["headwords_replaced_by_the_tagged_form"], 0)

    def test_dialect_second_round_and_obsolete_rows_are_no_headword(self):
        for tags in (["Simplified-Chinese", "alternative"], ["Second-Round-Simplified-Chinese"],
                     ["Simplified-Chinese", "Cantonese"], ["Simplified-Chinese", "obsolete"]):
            by, _ = self.heads([rec("你好", forms=[self.row("亻尔女子", *tags)])])
            self.assertEqual(list(by), ["你好"], tags)

    def test_the_only_hf_of_a_swapped_record_is_its_title(self):
        by, _ = self.heads([rec("學校", forms=[self.row("学校"), self.row("斈校", "Simplified-Chinese", "obsolete"),
                                                 self.row("學校", "Traditional-Chinese")])])
        e = by["学校"]
        self.assertEqual(e["hf"], ["學校"])
        self.assertNotIn("斈校", e["hf"])

    def test_a_second_plain_row_is_not_an_hf_either(self):
        by, _ = self.heads([rec("學校", forms=[self.row("学校"), self.row("学较")])])
        self.assertEqual(by["学校"]["hf"], ["學校"])


class HeadwordFormSoftPageTest(_HeadwordFormBase):
    HORSE = [rec("馬", pos="character"), rec("馬車", forms=[_HeadwordFormBase.row("马车")])]

    def test_a_page_whose_senses_were_all_dropped_by_tags_is_not_a_soft_page(self):
        dropped = {"word": "马", "pos": "character", "lang_code": "xx", "forms": [],
                   "senses": [{"glosses": ["archaic horse"], "tags": ["archaic"]}], "redirects": ["馬"]}
        by, report = self.heads([*self.HORSE, dropped], drop_sense_tags=["archaic"])
        self.assertNotIn("马", by)
        self.assertEqual(report["stats"]["soft_redirect_pages_not_confirmed"], 0)

    def test_a_soft_page_without_a_source_gloss_heads_the_entry(self):
        by, report = self.heads([*self.HORSE, soft_page("马", "馬")])
        self.assertEqual(sorted(by), ["马", "马车"])
        self.assertEqual((by["马"]["hf"], by["马"]["id"]), (["馬"], "马#char"))
        self.assertEqual(report["stats"]["soft_redirect_pages_not_confirmed"], 0)

    def test_a_soft_page_with_an_empty_gloss_list_still_counts_as_soft(self):
        page = soft_page("马", "馬")
        page["senses"] = [{"glosses": []}, {"tags": ["x"]}]
        by, _ = self.heads([*self.HORSE, page])
        self.assertIn("马", by)

    def test_an_unconfirmed_pair_is_not_used(self):
        # no aligned word gives 马 for 馬: the page stays unused and is counted
        by, report = self.heads([rec("馬", pos="character"), soft_page("马", "馬")])
        self.assertEqual(list(by), ["馬"])
        self.assertEqual(by["馬"].get("hf"), None)
        self.assertEqual(report["stats"]["soft_redirect_pages_not_confirmed"], 1)
        self.assertIn("soft redirect not kept: Wiktionary's Simplified rows do not confirm it", report["skipped"])

    def test_a_pair_aligned_the_other_way_is_not_confirmed(self):
        # 关 -> 笑 style: the soft page's character is not what the rows give for the target
        by, _ = self.heads([rec("笑", pos="character"), self.lemma_word("笑話", "笑话"), soft_page("关", "笑")])
        self.assertEqual(list(by), ["笑", "笑话"])

    def lemma_word(self, title, simp):
        return rec(title, forms=[self.row(simp)])

    def test_several_soft_pages_for_one_page_the_most_aligned_wins(self):
        words = [rec("國", pos="character")]
        words += [rec(f"國{c}", forms=[self.row(f"国{c}")]) for c in "家民人"]
        words += [rec("國囯", forms=[self.row("囯囯")])]
        by, report = self.heads([*words, soft_page("囯", "國"), soft_page("国", "國"), soft_page("囻", "國")])
        self.assertEqual(by["国"]["hf"], ["國"])
        self.assertNotIn("囯", by)
        self.assertNotIn("囻", by)
        self.assertEqual(report["stats"]["soft_redirect_pages_not_confirmed"], 2)

    def test_a_soft_page_pointing_at_two_pages_heads_only_the_confirmed_one(self):
        records = [rec("髮", pos="character"), rec("發", pos="character"),
                   rec("頭髮", forms=[self.row("头发")]), soft_page("发", "髮", "發")]
        by, _ = self.heads(records)
        self.assertEqual(by["发"]["hf"], ["髮"])
        self.assertEqual(by["發"].get("hf"), None)

    def test_a_soft_page_merges_into_an_entry_it_already_heads(self):
        # 马 also exists as its own page record with a gloss: the two merge, senses together
        records = [*self.HORSE, rec("马", pos="character", gloss="horse (simplified)"), soft_page("马", "馬")]
        entries, _ = self.convert(records)
        horse = [e for e in entries if e["h"] == "马"]
        self.assertEqual(len(horse), 1)
        self.assertEqual(horse[0]["hf"], ["馬"])
        self.assertEqual(len(horse[0]["s"]), 2)


class HeadwordFormAlignedHanziTest(_HeadwordFormBase):
    def words(self, trad, simp, n, total_extra=()):
        return [rec(f"{trad}{c}", forms=[self.row(f"{simp}{c}")]) for c in "甲乙丙丁戊"[:n]] + list(total_extra)

    def test_a_hanzi_without_a_soft_page_takes_the_character_three_words_agree_on(self):
        by, _ = self.heads([rec("間", pos="character"), *self.words("間", "间", 3)])
        self.assertEqual((by["间"]["hf"], by["间"]["id"]), (["間"], "间#char"))
        self.assertNotIn("間", by)

    def test_two_words_are_not_enough(self):
        by, _ = self.heads([rec("間", pos="character"), *self.words("間", "间", 2)])
        self.assertIn("間", by)
        self.assertNotIn("间", by)

    def test_the_character_needs_eighty_percent_of_the_words(self):
        # 4 of 5 words say 间 (80%): taken; 3 of 5 (60%): not
        odd = lambda k: [rec(f"間{c}", forms=[self.row(f"闲{c}")]) for c in "子丑"[:k]]
        by, _ = self.heads([rec("間", pos="character"), *self.words("間", "间", 4), *odd(1)])
        self.assertIn("间", by)
        by, _ = self.heads([rec("間", pos="character"), *self.words("間", "间", 3), *odd(2)])
        self.assertIn("間", by)
        self.assertNotIn("间", by)

    def test_a_hanzi_that_is_a_page_of_a_multi_character_word_is_left_alone(self):
        by, _ = self.heads([*self.words("間", "间", 3)])
        self.assertEqual(set(by), {"间甲", "间乙", "间丙"})

    def test_one_to_many_a_traditional_character_with_two_simplified_ones_takes_neither(self):
        # 髮 and 發 both simplify to 发; and 後 -> 后 only: here 干 comes from 幹 and 乾 and 干
        words = [rec(f"乾{c}", forms=[self.row(f"干{c}")]) for c in "甲乙丙"]
        words += [rec(f"乾{c}", forms=[self.row(f"乹{c}")]) for c in "丁戊"]
        by, _ = self.heads([rec("乾", pos="character"), *words])
        self.assertIn("乾", by)
        self.assertNotIn("干", by)

    def test_many_to_one_two_traditional_characters_may_share_a_simplified_one(self):
        records = [rec("髮", pos="character"), rec("發", pos="character"),
                   *self.words("髮", "发", 3), *self.words("發", "发", 3)]
        entries, _ = self.convert(records)
        heads = sorted(e["h"] for e in entries if len(e["h"]) == 1)
        self.assertEqual(heads, ["发"])
        merged = [e for e in entries if e["h"] == "发"][0]
        self.assertEqual(sorted(merged["hf"]), ["發", "髮"])


class HeadwordFormOffTest(_HeadwordFormBase):
    def test_without_the_key_nothing_changes(self):
        records = [rec("馬", pos="character"), rec("馬車", forms=[self.row("马车")]), soft_page("马", "馬")]
        cfg = batch_cfg(scripts=["CJK"], filters={"pos": {"noun": "noun", "character": "char"}})
        entries, report = dc.convert(cfg, records)
        self.assertEqual(sorted(e["h"] for e in entries), ["馬", "馬車"])
        self.assertNotIn("soft_redirect_pages_not_confirmed", report["stats"])
        self.assertFalse(any("_title" in e for e in entries))

    def test_the_spanish_fixture_output_is_unchanged(self):
        cfg = dl.load_config("es")
        self.assertNotIn("headword_form", cfg["filters"])
        entries, report = dc.convert(cfg, lean())
        self.assertFalse(any(k.startswith("_") for e in entries for k in e))
        self.assertFalse([k for k in report["stats"] if k.startswith("soft_redirect")])


class HeadwordFormOrderTest(_HeadwordFormBase):
    def test_shuffled_input_gives_identical_output(self):
        import random
        row = self.row
        records = [rec("乾", pos="character"), rec("幹", pos="character"), rec("國", pos="character"),
                   *[rec(f"乾{c}", forms=[row(f"干{c}")]) for c in "甲乙丙"],
                   *[rec(f"幹{c}", forms=[row(f"干{c}")]) for c in "丁戊己"],
                   *[rec(f"國{c}", forms=[row(f"囯{c}")]) for c in "甲乙"],
                   *[rec(f"國{c}", forms=[row(f"国{c}")]) for c in "丙丁"],
                   soft_page("囯", "國"), soft_page("国", "國")]

        def run(recs):
            entries, report = self.convert(recs)
            return sorted(entries, key=lambda e: e["id"]), report["stats"]

        want = run(records)
        for seed in range(6):
            shuffled = records[:]
            random.Random(seed).shuffle(shuffled)
            self.assertEqual(run(shuffled), want, seed)
        by = {e["h"]: e for e in want[0]}
        self.assertEqual(sorted(by["干"]["hf"]), ["乾", "幹"])
        # the equal-count tie goes to the lower code point
        self.assertIn("囯", by)
        self.assertNotIn("国", by)

    def test_a_reheaded_entry_keeps_its_sensitive_count(self):
        vulgar = {"word": "馬", "pos": "character", "lang_code": "xx", "forms": [],
                  "senses": [{"glosses": ["a crude word"], "tags": ["vulgar"]},
                             {"glosses": ["a plain sense"]}]}
        entries, _ = self.convert([vulgar, rec("馬車", forms=[self.row("马车")]), soft_page("马", "馬")])
        by = {e["h"]: e for e in entries}
        self.assertTrue(by["马"].get("sx"))
        self.assertFalse(by["马车"].get("sx"))



class JapaneseNoReadingNoIpaTest(unittest.TestCase):
    def test_a_non_kana_headword_with_no_source_reading_ships_no_ipa(self):
        cfg = batch_cfg(language="ja", scripts=["CJK", "HIRAGANA", "KATAKANA"],
                        engines={"reading_source": "head_template", "reading": True, "ipa": "transcribe"},
                        search={"strip_marks": False})
        entries = [{"id": f"{w}#noun", "h": w, "p": "noun", "s": [{"g": "x"}]} for w in ("Tシャツ", "3Dプリンター", "猫", "ねこ")]
        out, report = dn.normalise(cfg, entries)
        by = {e["h"]: e for e in out}
        for w in ("Tシャツ", "3Dプリンター", "猫"):
            self.assertNotIn("ipa", by[w])
        self.assertIn("ipa", by["ねこ"])
        self.assertEqual(report["stats"]["without ipa"], 3)

    def test_the_cut_counter_counts_only_kept_examples(self):
        cfg = batch_cfg(language="ja", scripts=["CJK", "HIRAGANA", "KATAKANA"],
                        engines={"reading_source": "head_template"}, search={"strip_marks": False})
        r = rec("できる", "verb")
        r["senses"][0]["examples"] = [{"text": "できる\nroma", "translation": "x"}]
        r["senses"][0]["examples"][0]["text"] = "できる\nroma" + "あ" * 0
        cfg["filters"]["example_max_chars"] = 2
        _, report = dc.convert(cfg, [r])
        self.assertNotIn("example text cut to its first line (romaji and English lines dropped)",
                         json.dumps(report, ensure_ascii=False))


class RubyCoverageTest(unittest.TestCase):
    def test_a_pair_whose_base_kana_the_reading_lacks_is_refused(self):
        rows = [{"form": "アッシー君", "ruby": [["アッシー君", "くん"]]},
                {"form": "アッシー君", "ruby": [["アッシー", "あっしー"], ["君", "くん"]]}]
        self.assertEqual(dc.source_reading({"forms": rows}, "アッシー君"), "あっしーくん")
        self.assertIsNone(dc.ruby_reading("コーリャン酒", [["コーリャン酒", "しゅ"]]))
        self.assertEqual(dc.ruby_reading("今日", [["今日", "きょう"]]), "きょう")
        self.assertEqual(dc.ruby_reading("巨ぬー", [["巨", "きょ"], ["ぬー", "ぬう"]]), "きょぬう")
        self.assertEqual(dc.ruby_reading("巨ぬー", [["巨ぬー", "きょぬう"]]), "きょぬう")

    def test_spoken_forms_of_ヶ_ヴ_and_particles_are_accepted(self):
        self.assertEqual(dc.ruby_reading("三ヶ月", [["三", "さん"], ["ヶ", "か"], ["月", "げつ"]]), "さんかげつ")
        self.assertEqual(dc.ruby_reading("一ヶ所", [["一", "いっ"], ["ヶ", "か"], ["所", "しょ"]]), "いっかしょ")
        self.assertEqual(dc.ruby_reading("ヴァイオリン", [["ヴァイオリン", "ばいおりん"]]), "ばいおりん")
        self.assertEqual(dc.ruby_reading("ヴァイオリン", [["ヴァイオリン", "ゔぁいおりん"]]), "ゔぁいおりん")
        self.assertEqual(dc.ruby_reading("私は", [["私", "わたし"], ["は", "わ"]]), "わたしわ")
        self.assertEqual(dc.source_reading({"forms": [], "head_templates": [{"args": {"1": "さんかげつ"}}]}, "三ヶ月"), "さんかげつ")
        self.assertEqual(dc.source_reading({"forms": [], "head_templates": [{"args": {"1": "かげつ"}}]}, "ヶ月"), "かげつ")

    def test_an_english_example_with_no_newline_is_dropped(self):
        t, _, why = dc.japanese_example("Feudal Japan was divided into several dō.", "Often translated as circuit.")
        self.assertEqual(why, "example dropped: no Japanese text on its first line")
        self.assertIsNone(dc.japanese_example("道を行く", "go on the road")[2])


class FormsDedupeMarksTest(unittest.TestCase):
    ACUTE = "́"

    def forms(self, rows, **flt):
        cfg = batch_cfg(scripts=["CYRILLIC", "LATIN"], filters=flt, search={"strip_marks": False})
        entries, report = dc.convert(cfg, [rec("глагол", forms=rows)])
        return entries[0].get("fm"), report

    def test_marked_and_unmarked_rows_merge_with_the_tags_united(self):
        rows = [{"form": "загрущу", "tags": ["future", "first-person"]},
                {"form": "загрущу" + self.ACUTE, "tags": ["future", "singular"]}]
        fm, report = self.forms(rows, forms_dedupe_marks=True)
        self.assertEqual(fm, [["загрущу" + self.ACUTE, ["first-person", "future", "singular"]]])
        self.assertEqual(report["stats"]["form_rows_merged_by_marks"], 1)
        self.assertEqual(report["stats"]["entries_with_form_rows_merged_by_marks"], 1)

    def test_an_unmarked_only_row_stays(self):
        fm, report = self.forms([{"form": "слово", "tags": ["plural"]}], forms_dedupe_marks=True)
        self.assertEqual(fm, [["слово", ["plural"]]])
        self.assertEqual(report["stats"]["form_rows_merged_by_marks"], 0)

    def test_yo_and_ye_and_short_i_rows_are_not_merged(self):
        rows = [{"form": "все", "tags": ["plural"]}, {"form": "всё", "tags": ["neuter"]},
                {"form": "мои", "tags": ["a"]}, {"form": "мой", "tags": ["b"]}]
        fm, _ = self.forms(rows, forms_dedupe_marks=True)
        self.assertEqual([r[0] for r in fm], ["все", "всё", "мои", "мой"])

    def test_a_listed_mark_set_replaces_the_default(self):
        grave = "̀"
        rows = [{"form": "а" + grave, "tags": ["x"]}, {"form": "а", "tags": ["y"]}]
        fm, _ = self.forms(rows, forms_dedupe_marks=[self.ACUTE])
        self.assertEqual(len(fm), 2)
        fm, _ = self.forms(rows, forms_dedupe_marks=[grave])
        self.assertEqual(fm, [["а" + grave, ["x", "y"]]])

    def test_the_marked_row_takes_the_first_position_of_its_group(self):
        rows = [{"form": "а", "tags": ["x"]}, {"form": "б", "tags": []},
                {"form": "а" + self.ACUTE, "tags": ["y"]}]
        fm, _ = self.forms(rows, forms_dedupe_marks=True)
        self.assertEqual(fm, [["а" + self.ACUTE, ["x", "y"]], ["б", []]])

    def test_a_redirect_row_is_merged_before_the_cap(self):
        # Own rows: a, then the unmarked form; the stressed twin arrives from a
        # form-of record. Capped at 2 before the merge, the stressed row is lost.
        recs = [rec("глагол", forms=[{"form": "глагола", "tags": ["genitive"]},
                                      {"form": "глаголу", "tags": ["dative"]}]),
                form_of("глаголу" + self.ACUTE, "глагол")]
        cfg = batch_cfg(scripts=["CYRILLIC"], filters={"forms_dedupe_marks": True, "max_forms": 2},
                        search={"strip_marks": False})
        entries, _ = dc.convert(cfg, recs)
        self.assertEqual([r[0] for r in entries[0]["fm"]], ["глагола", "глаголу" + self.ACUTE])
        cfg["filters"]["forms_dedupe_marks"] = False
        entries, _ = dc.convert(cfg, recs)
        self.assertEqual([r[0] for r in entries[0]["fm"]], ["глагола", "глаголу"])

    def test_off_by_default(self):
        rows = [{"form": "загрущу", "tags": ["a"]}, {"form": "загрущу" + self.ACUTE, "tags": ["b"]}]
        fm, report = self.forms(rows)
        self.assertEqual(len(fm), 2)
        self.assertNotIn("form_rows_merged_by_marks", report["stats"])

    def test_spanish_fixture_has_no_new_stats(self):
        _, report = dc.convert(dl.load_config("es"), lean())
        self.assertFalse([k for k in report["stats"] if "hyphen" in k or "by_marks" in k])


class TargetHyphenTest(unittest.TestCase):
    def convert(self, records, **flt):
        return dc.convert(batch_cfg(filters=flt), records)

    def test_a_bound_stem_target_finds_the_headword_of_the_same_pos(self):
        recs = [rec("taka", pos="verb"), form_of("anataka", "-taka", "verb")]
        entries, report = self.convert(recs, target_hyphen=True)
        self.assertEqual([r[0] for r in entries[0]["fm"]], ["anataka"])
        self.assertEqual(report["stats"]["form_records_resolved_by_hyphen_stripped_target"], 1)
        self.assertEqual(report["stats"]["form_records_unresolved"], 0)

    def test_a_headword_of_another_pos_stays_unresolved(self):
        recs = [rec("taka", pos="noun"), rec("taka", pos="adj"), form_of("anataka", "-taka", "verb")]
        entries, report = self.convert(recs, target_hyphen=True)
        self.assertFalse(any(e.get("fm") for e in entries))
        self.assertEqual(report["stats"]["form_records_unresolved"], 1)
        self.assertEqual(report["stats"]["form_records_resolved_by_hyphen_stripped_target"], 0)

    def test_off_by_default(self):
        recs = [rec("taka", pos="verb"), form_of("anataka", "-taka", "verb")]
        entries, report = self.convert(recs)
        self.assertEqual(report["stats"]["form_records_unresolved"], 1)
        self.assertNotIn("form_records_resolved_by_hyphen_stripped_target", report["stats"])

    def test_an_exact_hyphenated_headword_is_preferred(self):
        recs = [rec("-taka", pos="verb"), rec("taka", pos="verb"), form_of("anataka", "-taka", "verb")]
        entries, report = self.convert(recs, target_hyphen=True)
        by = {e["h"]: e for e in entries}
        self.assertIn("fm", by["-taka"])
        self.assertNotIn("fm", by["taka"])
        self.assertEqual(report["stats"]["form_records_resolved_by_hyphen_stripped_target"], 0)


class RegexOptionConfigTest(unittest.TestCase):
    def bad(self, **flt):
        with self.assertRaises(dl.ConfigError) as cm:
            dl.check_config(batch_cfg(filters=flt), "cfgname")
        return str(cm.exception)

    def test_gloss_sub_errors_name_the_config_and_index(self):
        msg = self.bad(gloss_sub=[{"pattern": "a", "repl": ""}, {"pattern": "(", "repl": ""}])
        self.assertIn("cfgname", msg)
        self.assertIn("filters.gloss_sub[1]", msg)
        for item in ({"repl": ""}, {"pattern": "a"}, {"pattern": 3, "repl": ""}, "x"):
            self.assertIn("filters.gloss_sub[0]", self.bad(gloss_sub=[item]))
        self.assertIn("filters.gloss_sub must be a list", self.bad(gloss_sub={"pattern": "a"}))

    def test_a_valid_gloss_sub_passes(self):
        dl.check_config(batch_cfg(filters={"gloss_sub": [{"pattern": "a+", "repl": ""}]}), "t")

    def test_the_other_regex_lists_name_the_index(self):
        self.assertIn("filters.headword_drop[1]", self.bad(headword_drop=["a", "["]))
        self.assertIn("filters.drop_gloss_patterns[0]", self.bad(drop_gloss_patterns=["("]))
        self.assertIn("filters.gloss_form_of[0]", self.bad(gloss_form_of=[{"pattern": "(", "prefixes": []}]))
        self.assertIn("filters.gloss_form_of[0]", self.bad(gloss_form_of=[{"prefixes": []}]))

    def test_the_new_option_values_are_checked(self):
        self.assertIn("target_hyphen", self.bad(target_hyphen="yes"))
        self.assertIn("forms_dedupe_marks", self.bad(forms_dedupe_marks=["ab"]))
        self.assertIn("forms_dedupe_marks", self.bad(forms_dedupe_marks=["a"]))
        self.assertIn("forms_dedupe_marks", self.bad(forms_dedupe_marks=[]))
        dl.check_config(batch_cfg(filters={"forms_dedupe_marks": ["́"], "target_hyphen": True}), "t")


class _Batch7Base(unittest.TestCase):
    def convert(self, records, filters=None, examples=None, **flt):
        cfg = batch_cfg(scripts=["CJK", "LATIN"], filters={"pos": {"noun": "noun"}, **(filters or {}), **flt})
        if examples:
            cfg["examples"].update(examples)
        return dc.convert(cfg, records)

    @staticmethod
    def ex(text, tr):
        return {"text": text, "translation": tr}


class DedupeByTranslationTest(_Batch7Base):
    def senses(self, *groups):
        return [{"glosses": [f"g{i}"], "examples": [self.ex(t, tr) for t, tr in g]}
                for i, g in enumerate(groups)]

    def test_a_second_version_of_a_sentence_with_the_same_translation_is_dropped(self):
        r = rec("马", senses=self.senses([("我有马", "I have a horse."), ("我有馬", "I have a horse.")]))
        entries, report = self.convert([r], examples={"dedupe_by_translation": True})
        self.assertEqual([x["t"] for x in entries[0]["s"][0]["ex"]], ["我有马"])
        self.assertEqual(report["skipped"]["example dropped: same translation as a kept example "
                                           "(examples.dedupe_by_translation)"]["count"], 1)

    def test_the_comparison_ignores_case_spaces_and_unicode_form(self):
        r = rec("x", senses=self.senses([("a", "Caf\u00e9  is   open"), ("b", " cafe\u0301 is open ")]))
        entries, _ = self.convert([r], examples={"dedupe_by_translation": True})
        self.assertEqual(len(entries[0]["s"][0]["ex"]), 1)

    def test_it_runs_before_the_cap_and_across_senses(self):
        pairs = [(f"s{i}", "same") if i % 2 == 0 else (f"s{i}", f"other {i}") for i in range(12)]
        r = rec("x", senses=self.senses(pairs, [("z", "same"), ("z2", "fresh")]))
        entries, _ = self.convert([r], examples={"dedupe_by_translation": True},
                                  max_examples_per_sense=5, max_examples_per_entry=5)
        got = [x["tr"] for s in entries[0]["s"] for x in s.get("ex", [])]
        self.assertEqual(got, ["same", "other 1", "other 3", "other 5", "other 7"])

    def test_off_by_default_keeps_every_example(self):
        r = rec("马", senses=self.senses([("我有马", "I have a horse."), ("我有馬", "I have a horse.")]))
        entries, report = self.convert([r])
        self.assertEqual(len(entries[0]["s"][0]["ex"]), 2)
        self.assertNotIn("example dropped: same translation as a kept example "
                         "(examples.dedupe_by_translation)", report["skipped"])


class GlossSubTest(_Batch7Base):
    ZH = r"(?<=[^\x00-\u2e7f])\s+(?:(?:m|c|h|mn|w|j|g|x|t|ct|cs|tw|hk)\b\s*)+(?=[;)])"
    HORSE = "horse (Classifier: \u5339 m c; \u96bb\uff0f\u53ea m c h mn; \u689d\uff0f\u6761 h)"

    def test_dialect_codes_after_a_classifier_are_removed(self):
        entries, report = self.convert([rec("x", gloss=self.HORSE)],
                                       gloss_sub=[{"pattern": self.ZH, "repl": ""}])
        self.assertEqual(entries[0]["s"][0]["g"],
                         "horse (Classifier: \u5339; \u96bb\uff0f\u53ea; \u689d\uff0f\u6761)")
        self.assertEqual(report["skipped"]["gloss cleaned: filters.gloss_sub"]["count"], 1)

    def test_plain_words_that_are_not_codes_stay(self):
        entries, _ = self.convert([rec("x", gloss="a c program (see h)")],
                                  gloss_sub=[{"pattern": self.ZH, "repl": ""}])
        self.assertEqual(entries[0]["s"][0]["g"], "a c program (see h)")

    def test_rules_apply_in_order_and_an_empty_result_drops_the_sense(self):
        entries, report = self.convert(
            [rec("x", gloss="foo"), rec("y", gloss="bar")],
            gloss_sub=[{"pattern": "^foo$", "repl": ""}, {"pattern": "bar", "repl": "baz"}])
        self.assertEqual([e["h"] for e in entries], ["y"])
        self.assertEqual(entries[0]["s"][0]["g"], "baz")
        self.assertIn("sense dropped: nothing left of its gloss after cleaning", report["skipped"])

    def test_without_the_key_nothing_changes(self):
        entries, report = self.convert([rec("x", gloss=self.HORSE)])
        self.assertEqual(entries[0]["s"][0]["g"], self.HORSE)
        self.assertNotIn("gloss cleaned: filters.gloss_sub", report["skipped"])


class EtymologyLinksTest(unittest.TestCase):
    def clean(self, text):
        skips = dc.Skips()
        return dc.clean_etymology(text, "w", "Japanese", 500, skips), skips.report()

    def test_triple_and_double_brackets_keep_their_display_text(self):
        out, report = self.clean("From [[[here]]] and [[[mountain|mountain\u2019s]]] peak, see [[peak]] and [[a|b]].")
        self.assertEqual(out, "From here and mountain\u2019s peak, see peak and b.")
        self.assertIn("etymology cleaned: [[...]] links reduced to their text", report)

    def test_the_from_arrow_and_plain_text_are_untouched(self):
        text = "From < Latin mons, with a [bracket] note."
        out, report = self.clean(text)
        self.assertEqual(out, text)
        self.assertEqual(report, {})

    def test_a_gloss_with_a_triple_bracket_is_cleaned_too(self):
        self.assertEqual(dc.clean_gloss("a [[[mountain|peak]]] of [[[snow]]]"), "a peak of snow")
        self.assertEqual(dc.clean_gloss("plain"), "plain")


class HeadwordDropAfterSwapTest(_Batch7Base):
    DROP = ["^[\u2ff0-\u2fff]", "[\u25cb\u25cf\u25ce*]"]

    def test_ideographic_description_and_symbol_headwords_are_dropped(self):
        recs = [rec(w) for w in ("\u2ff0\u5364\u4eca", "\u3061\u25cb\u3053", "\u307e*\u3053", "\u65e5\u672c\u8a9e")]
        entries, report = self.convert(recs, headword_drop=self.DROP)
        self.assertEqual([e["h"] for e in entries], ["\u65e5\u672c\u8a9e"])
        self.assertEqual(report["skipped"]["record dropped: headword matches filters.headword_drop"]["count"], 3)

    def test_the_rule_is_applied_to_the_swapped_headword_not_the_title(self):
        form = {"form": "\u2ff0\u5364\u4eca", "tags": ["Simplified-Chinese"]}
        cfg = batch_cfg(scripts=["CJK"], filters={
            "pos": {"noun": "noun"}, "headword_drop": ["^[\u2ff0-\u2fff]"],
            "headword_form": {"tag": "simplified-chinese", "scripts": ["CJK"]}})
        entries, _ = dc.convert(cfg, [rec("\u9e75\u4eca", forms=[form]), rec("\u9e75\u4e4b")])
        self.assertEqual([e["h"] for e in entries], ["\u9e75\u4e4b"])


class WiktionaryExampleBlockTest(_Batch7Base):
    PLACEHOLDER = "(please add an English translation of this example)"

    def test_a_placeholder_translation_is_dropped_by_the_shared_english_list(self):
        r = rec("x", senses=[{"glosses": ["g"], "examples": [self.ex("hola", self.PLACEHOLDER),
                                                              self.ex("adios", "Goodbye.")]}])
        entries, report = self.convert([r])
        self.assertEqual([x["tr"] for x in entries[0]["s"][0]["ex"]], ["Goodbye."])
        self.assertEqual(report["skipped"]["example dropped: a blocked word, link or number"]["count"], 1)

    def test_the_languages_block_phrases_and_patterns_apply_to_the_native_side(self):
        r = rec("x", senses=[{"glosses": ["g"], "examples": [self.ex("Mala Frase aqui", "Fine."),
                                                              self.ex("zzz Mal\u00edsimo", "Fine."),
                                                              self.ex("buenos dias", "Good day.")]}])
        entries, _ = self.convert([r], examples={"block_phrases": ["mala frase"], "block_patterns": ["^zzz"]})
        self.assertEqual([x["t"] for x in entries[0]["s"][0]["ex"]], ["buenos dias"])


class DedupePrefersHeadwordCopyTest(_Batch7Base):
    OPT = {"dedupe_by_translation": True}

    def texts(self, records, **kw):
        entries, _ = self.convert(records, examples=self.OPT, **kw)
        return [x["t"] for s in entries[0]["s"] for x in s.get("ex", [])]

    def senses(self, *groups):
        return [{"glosses": [f"g{i}"], "examples": [self.ex(t, tr) for t, tr in g]}
                for i, g in enumerate(groups)]

    def test_the_copy_that_contains_the_headword_is_kept_at_the_first_position(self):
        r = rec("马", senses=self.senses([("我有馬", "I have a horse."), ("别的句子", "Other."),
                                          ("我有马", "I have a horse.")]))
        self.assertEqual(self.texts([r]), ["我有马", "别的句子"])

    def test_neither_copy_contains_the_headword_keeps_the_first(self):
        r = rec("马", senses=self.senses([("我有牛", "I have an ox."), ("我有牛。", "I have an ox.")]))
        self.assertEqual(self.texts([r]), ["我有牛"])

    def test_both_copies_containing_the_headword_keep_the_first(self):
        r = rec("马", senses=self.senses([("马一", "A horse."), ("马二", "A horse.")]))
        self.assertEqual(self.texts([r]), ["马一"])

    def test_the_first_copy_containing_the_headword_is_not_replaced(self):
        r = rec("马", senses=self.senses([("馬", "A horse."), ("马甲", "A horse."), ("马乙", "A horse.")]))
        self.assertEqual(self.texts([r]), ["马甲"])

    def test_it_works_across_senses_of_a_record(self):
        r = rec("马", senses=self.senses([("我有馬", "I have a horse.")], [("我有马", "I have a horse.")]))
        entries, _ = self.convert([r], examples=self.OPT)
        self.assertEqual([x["t"] for x in entries[0]["s"][0]["ex"]], ["我有马"])
        self.assertFalse(entries[0]["s"][1:] and entries[0]["s"][1].get("ex"))

    def test_it_works_across_merged_homograph_records(self):
        a = rec("马", senses=self.senses([("我有馬", "I have a horse.")]))
        b = rec("马", senses=self.senses([("我有马", "I have a horse.")]))
        entries, _ = self.convert([a, b], examples=self.OPT)
        self.assertEqual([x["t"] for s in entries[0]["s"] for x in s.get("ex", [])], ["我有马"])

    def test_single_copies_are_unchanged(self):
        r = rec("casa", senses=self.senses([("la casa", "The house."), ("mi perro", "My dog.")]))
        self.assertEqual(self.texts([r]), ["la casa", "mi perro"])


class LinkerStressMarksTest(unittest.TestCase):
    ACUTE = "\u0301"

    def linker(self, strip_marks):
        cfg = batch_cfg(scripts=["CYRILLIC", "LATIN"], search={"strip_marks": strip_marks},
                        filters={"forms_dedupe_marks": True})
        entries = [fake("он", "pron", forms=["ему" + self.ACUTE])]
        return dx.Linker(cfg, entries)

    def linked(self, lk, sentence):
        ws, _ = lk.tokens(sentence)
        return set(lk.hits(ws))

    def test_a_stressed_form_links_an_unmarked_sentence_word(self):
        lk = self.linker(True)
        self.assertEqual(self.linked(lk, "Я дал ему книгу"), {0})
        self.assertIn("ему" + self.ACUTE, lk.form)

    def test_without_strip_marks_the_unmarked_word_does_not_link(self):
        lk = self.linker(False)
        self.assertEqual(self.linked(lk, "Я дал ему книгу"), set())
        self.assertNotIn("ему", lk.form)

    def test_headword_keys_are_unchanged(self):
        cfg = batch_cfg(scripts=["CYRILLIC", "LATIN"], search={"strip_marks": True},
                        filters={"forms_dedupe_marks": True})
        lk = dx.Linker(cfg, [fake("за" + self.ACUTE + "мок", "noun")])
        self.assertEqual(list(lk.head), ["за" + self.ACUTE + "мок"])
        self.assertEqual(lk.form, {})


class LinkerStressMarksCollisionTest(unittest.TestCase):
    def test_without_forms_dedupe_marks_existing_links_are_unchanged(self):
        cfg = batch_cfg(search={"strip_marks": True})
        entries = [fake("publicar", "verb", forms=["publica"]), fake("público", "noun", forms=["pública"])]
        lk = dx.Linker(cfg, entries)
        self.assertEqual(lk.form["publica"], [0])
        ws, _ = lk.tokens("Ella publica un libro")
        self.assertEqual(set(lk.hits(ws)), {0})

    def test_with_forms_dedupe_marks_a_taken_key_is_not_extended(self):
        cfg = batch_cfg(search={"strip_marks": True}, filters={"forms_dedupe_marks": True})
        entries = [fake("publicar", "verb", forms=["publica"]), fake("público", "noun", forms=["pública"])]
        lk = dx.Linker(cfg, entries)
        self.assertEqual(lk.form["publica"], [0])

    def test_only_the_named_marks_are_stripped(self):
        cfg = batch_cfg(scripts=["CYRILLIC", "LATIN"], search={"strip_marks": True},
                        filters={"forms_dedupe_marks": ["\u0300"]})
        lk = dx.Linker(cfg, [fake("он", "pron", forms=["ему\u0301"])])
        self.assertNotIn("ему", lk.form)


class BlockListRetardTest(unittest.TestCase):
    def test_retard_and_retards_are_blocked(self):
        b = dl.Blocker(dl.load_config("es"))
        for text in ("He is a retard.", "Two retards.", "He is retarded."):
            self.assertIsNotNone(b.reason(text, "tr"), text)
        self.assertIsNone(b.reason("Fire retardant paint.", "tr"))


class BlockListBatch9Test(unittest.TestCase):
    def setUp(self):
        self.b = dl.Blocker(dl.load_config("es"))

    def test_new_terms_block_a_translation(self):
        for text in ("He drowned himself.", "She is drowning herself.", "I will drown myself.", "To drown oneself.",
                     "They drown themselves.", "He poisoned himself.", "She poisons herself.", "To poison oneself.",
                     "I poisoned myself.", "He shot himself.", "She will shoot herself.", "They shoot themselves.",
                     "He is shooting himself.", "I shot myself.", "Did you shoot yourself?", "Drown yourself.",
                     "We poison ourselves.", "You shot yourself.", "Do not drown yourselves.", "He jumped off the bridge.",
                     "She wants to jump off a cliff.", "Jump off the roof.", "A jump off the building.",
                     "A noose.", "The nooses hung.", "A testicle.", "Both testicles.", "Genitals.",
                     "He is a retard.", "The retards.", "He is shit-faced.", "He is shitfaced.", "A shitface.",
                     "A shitfaced man.", "Motherfuckers.", "Motherfucking idiot.", "What a clusterfuck.",
                     "A mindfuck.", "Unfuck it.", "A fuck-up.", "A fuckup.", "Fuckers.", "Fucking hell."):
            self.assertIsNotNone(self.b.reason(text, "tr"), text)

    def test_look_alike_words_and_phrases_are_not_blocked(self):
        for text in ("The poisoning was an accident.", "A shooting star.", "He shot the film.", "Jump off the bus.",
                     "Jump off the train.", "Testicular cancer.", "A genital wart.", "Fire retardant.",
                     "Retardation of growth.", "Fuchs wrote it.", "Muckefuck is coffee.", "He drowns out the noise.",
                     "He poisoned the well.", "She shot the deer.", "A shitake mushroom.", "Hang the picture."):
            self.assertIsNone(self.b.reason(text, "tr"), text)

    def test_drowned_alone_stays_blocked_by_the_earlier_word(self):
        self.assertIn("drowned", self.b.reason("He drowned out the noise.", "tr"))

    def test_the_language_side_is_not_affected(self):
        self.assertIsNone(self.b.reason("Una noose de vino.", "t"))

    def test_the_audit_counts_hits_for_a_fixture_pack(self):
        with tempfile.TemporaryDirectory() as d:
            cfg = dl.load_config("es")
            entries = [{"id": "casa#noun", "h": "casa", "p": "noun", "s": [{"g": "house", "ex": [
                           {"t": "Mi casa.", "tr": "He jumped off the bridge.", "s": "w"},
                           {"t": "Tu casa.", "tr": "A noose.", "s": "w"},
                           {"t": "Su casa.", "tr": "Jump off the bus.", "s": "w"}]}]}]
            db.build(cfg, entries, {"sources": {"wiktionary": {"date": "2026-01-01"}}}, Path(d) / "es")
            lines: list[str] = []
            self.assertEqual(dv.audit_blocklist(Path(d), lines.append), 0)
            self.assertEqual(lines[0], "audit es: 2 example(s) hit the block lists")


class ScriptFormsExactTagsTest(unittest.TestCase):
    """`filters.script_forms[].exact_tags`: only a row tagged exactly the rule's
    tag is an other-script spelling; a dialectal alternative is a variant."""

    FORMS = [{"form": "积", "tags": ["alternative", "Simplified-Chinese", "Cantonese"]},
             {"form": "仄", "tags": ["Simplified-Chinese"]}]

    def cfg_with(self, **extra):
        cfg = copy.deepcopy(dl.load_config("es"))
        cfg["scripts"] = ["CJK"]
        cfg["filters"]["script_forms"] = [{"tag": "Simplified-Chinese", "scripts": ["CJK"], **extra}]
        return cfg

    def rec(self):
        return {"word": "昃", "pos": "verb", "lang_code": "yue", "forms": copy.deepcopy(self.FORMS),
                "senses": [{"glosses": ["afternoon"]}]}

    def test_exact_tags_takes_the_plain_row(self):
        entries, _ = dc.convert(self.cfg_with(exact_tags=True), [self.rec()])
        self.assertEqual(entries[0]["hf"], ["仄"])

    def test_without_the_option_the_first_tagged_row_is_taken(self):
        entries, _ = dc.convert(self.cfg_with(), [self.rec()])
        self.assertEqual(entries[0]["hf"], ["积", "仄"])
        explicit, _ = dc.convert(self.cfg_with(exact_tags=False), [self.rec()])
        self.assertEqual(explicit[0]["hf"], entries[0]["hf"])

    def test_exact_tags_with_only_a_variant_row_gives_no_hf(self):
        rec = self.rec()
        rec["forms"] = rec["forms"][:1]
        entries, _ = dc.convert(self.cfg_with(exact_tags=True), [rec])
        self.assertNotIn("hf", entries[0])

    def test_a_bad_exact_tags_type_is_a_config_error(self):
        for bad in ("yes", 1, None, ["x"]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(self.cfg_with(exact_tags=bad), "test")


class IgnoreStarFoldTest(unittest.TestCase):
    CFG = {"search": {"strip_marks": False, "lowercase": True, "ignore_star": True}}

    def test_star_is_optional_on_key_and_query(self):
        k = dl.fold("*h₂éws-", self.CFG)
        self.assertEqual(k, dl.fold("h₂éws-", self.CFG))
        self.assertEqual(k, dl.fold("**h₂éws-", self.CFG))
        self.assertFalse(k.startswith("*"))

    def test_only_a_leading_star_is_ignored(self):
        self.assertEqual(dl.fold("a*b", self.CFG), "a*b")

    def test_existing_pack_key_unchanged_without_the_option(self):
        cfg = {"search": {"strip_marks": False, "lowercase": True}}
        self.assertEqual(dl.fold("*fg*", cfg), "*fg*")
        self.assertEqual(dl.fold("*fg*", self.CFG), "fg*")

    def test_config_flag_must_be_boolean(self):
        cfg = batch_cfg(search={"ignore_star": True})
        dl.check_config(cfg, "t")
        cfg["search"]["ignore_star"] = "yes"
        with self.assertRaises(dl.ConfigError):
            dl.check_config(cfg, "t")


class HbsFormsDedupeMarksTest(unittest.TestCase):
    MARKS = ["\u0304", "\u030f", "\u0311", "\u0301", "\u0300", "\u0303"]

    def forms(self, rows, marks):
        cfg = batch_cfg(scripts=["LATIN"], filters={"forms_dedupe_marks": marks},
                        search={"strip_marks": True})
        entries, _ = dc.convert(cfg, [rec("ruka", forms=rows)])
        return entries[0].get("fm")

    def test_marked_forms_merge_with_the_plain_one(self):
        for marked in ("rúka", "rȕka", "r\u016bka", "ru\u0300ka"):
            fm = self.forms([{"form": "ruka", "tags": ["a"]}, {"form": marked, "tags": ["b"]}],
                            self.MARKS)
            self.assertEqual(fm, [[unicodedata.normalize("NFC", marked), ["a", "b"]]], marked)

    def test_stress_placement_difference_stays(self):
        rows = [{"form": "rúka", "tags": ["a"]}, {"form": "rukȁ", "tags": ["b"]}]
        fm = self.forms(rows, self.MARKS)
        self.assertEqual([r[0] for r in fm], [unicodedata.normalize("NFC", x) for x in ("rúka", "rukȁ")])

    def test_config_accepts_precomposed_marks_via_nfd_only_as_combining(self):
        cfg = batch_cfg(filters={"forms_dedupe_marks": self.MARKS})
        dl.check_config(cfg, "t")


class Batch13OptionsTest(unittest.TestCase):
    """Four opt-in options of tool PR 13 (found building Cantonese): `etymology_sub`,
    `synonyms_script_only`, `script_form_drop`, `form_drop_rows`, and the NOTICE's
    pronunciation line. Each is a no-op when its key is absent."""

    JYUT = r"\s*[(\[](?:[a-z]+[1-6]\s*)+[)\]]"

    def han_cfg(self, **flt):
        cfg = copy.deepcopy(dl.load_config("es"))
        cfg["scripts"] = ["CJK"]
        cfg["filters"].update(flt)
        return cfg

    def rec(self, **extra):
        r = {"word": "積", "pos": "verb", "lang_code": "zh", "senses": [{"glosses": ["to pile up"]}]}
        r.update(extra)
        return r

    # (1) etymology_sub and synonyms_script_only
    def test_etymology_sub_strips_a_parenthesised_or_bracketed_jyutping_run(self):
        text = "From 積 (zik1) and 累 [leoi5 zik1], meaning pile ."
        cfg = self.han_cfg(etymology_sub=[{"pattern": self.JYUT, "repl": ""}])
        entries, rep = dc.convert(cfg, [self.rec(etymology_text=text)])
        self.assertEqual(entries[0]["ety"], "From 積 and 累, meaning pile.")
        self.assertEqual(rep["skipped"]["etymology cleaned: filters.etymology_sub"]["count"], 1)

    def test_etymology_is_unchanged_without_the_key(self):
        text = "From 積 (zik1) and 累."
        entries, _ = dc.convert(self.han_cfg(), [self.rec(etymology_text=text)])
        self.assertEqual(entries[0]["ety"], text)

    def test_synonyms_script_only_drops_latin_synonyms_in_senses_and_related(self):
        rec = self.rec(senses=[{"glosses": ["to pile up"], "synonyms": [{"word": "累"}, {"word": "zik1"}]}],
                       synonyms=["堆", "dui1", "A1"])
        for on, want_syn in ((True, ["累"]), (False, ["累", "zik1"])):
            cfg = self.han_cfg(**({"synonyms_script_only": True} if on else {}))
            entries, _ = dc.convert(cfg, [rec])
            self.assertEqual(entries[0]["s"][0]["syn"], want_syn)
            self.assertEqual(entries[0]["rel"]["rel"], ["堆"] if on else ["堆", "dui1", "A1"])

    def test_synonyms_script_only_keeps_latin_for_a_latin_language(self):
        cfg = copy.deepcopy(dl.load_config("es"))
        cfg["filters"]["synonyms_script_only"] = True
        self.assertEqual(dc.filter_synonyms(["casa", "hogar"], cfg, None, "x"), ["casa", "hogar"])

    # (2) script_form_drop
    def test_script_form_drop_removes_one_hf_and_keeps_the_entry(self):
        forms = [{"form": "\u2ff0\u624c\u9ad8", "tags": ["Simplified-Chinese"]},
                 {"form": "搞", "tags": ["Simplified-Chinese"]}]
        sf = [{"tag": "Simplified-Chinese", "scripts": ["CJK"]}]
        base = dc.convert(self.han_cfg(script_forms=sf), [self.rec(word="搞軭", forms=forms)])[0]
        self.assertEqual(base[0]["hf"], ["\u2ff0\u624c\u9ad8", "搞"])
        cfg = self.han_cfg(script_forms=sf, script_form_drop=["[\u2ff0-\u2fff]"])
        entries, rep = dc.convert(cfg, [self.rec(word="搞軭", forms=forms)])
        self.assertEqual(entries[0]["hf"], ["搞"])
        self.assertEqual(rep["skipped"]["script form dropped: matches filters.script_form_drop"]["count"], 1)
        only = dc.convert(cfg, [self.rec(word="搞軭", forms=forms[:1])])[0]
        self.assertEqual(only[0]["h"], "搞軭")
        self.assertNotIn("hf", only[0])

    def test_script_form_drop_must_be_valid_regexes(self):
        dl.check_config(batch_cfg(filters={"script_form_drop": ["a+"]}), "t")
        for bad in (["("], "x", [1]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"script_form_drop": bad}), "t")

    # (3) form_drop_rows
    ROWS = [{"form": "仄", "tags": ["alternative", "Traditional-Chinese"]},
            {"form": "則", "tags": ["Traditional-Chinese", "alternative"]},
            {"form": "績效", "tags": ["alternative", "Traditional-Chinese"]},
            {"form": "績", "tags": ["alternative"]},
            {"form": "跡", "tags": ["Traditional-Chinese"]}]

    def forms_for(self, **flt):
        cfg = self.han_cfg(**flt)
        return [r[0] for r in dc.convert_forms({"forms": copy.deepcopy(self.ROWS)}, cfg, "積")]

    def test_form_drop_rows_drops_single_character_alternative_traditional_rows(self):
        self.assertEqual(self.forms_for(), ["仄", "則", "績效", "績", "跡"])
        got = self.forms_for(form_drop_rows=[{"tags": ["alternative", "Traditional-Chinese"],
                                              "single_char": True}])
        self.assertEqual(got, ["績效", "績", "跡"])

    def test_form_drop_rows_without_single_char_and_with_exact_tags(self):
        got = self.forms_for(form_drop_rows=[{"tags": ["alternative", "Traditional-Chinese"]}])
        self.assertEqual(got, ["績", "跡"])
        got = self.forms_for(form_drop_rows=[{"tags": ["Traditional-Chinese"], "exact_tags": True}])
        self.assertEqual(got, ["仄", "則", "績效", "績"])

    def test_the_headword_itself_is_never_a_dropped_single_character(self):
        cfg = self.han_cfg(form_drop_rows=[{"tags": ["alternative"], "single_char": True}])
        rows = dc.convert_forms({"forms": [{"form": "積", "tags": ["alternative"]},
                                           {"form": "跡", "tags": ["alternative"]}]}, cfg, "積")
        self.assertEqual(rows, [["積", ["alternative"]]])

    def test_a_dropped_row_is_not_a_search_key(self):
        cfg = self.han_cfg(form_drop_rows=[{"tags": ["alternative", "Traditional-Chinese"],
                                            "single_char": True}])
        rec = self.rec(word="積", forms=copy.deepcopy(self.ROWS))
        entries, _ = dc.convert(cfg, [rec])
        self.assertNotIn("仄", [f[0] for f in entries[0]["fm"]])
        self.assertIn("績效", [f[0] for f in entries[0]["fm"]])

    def test_form_drop_rows_config_errors(self):
        dl.check_config(batch_cfg(filters={"form_drop_rows": [{"tags": ["a"], "single_char": True}]}), "t")
        for bad in ("x", [{}], [{"tags": []}], [{"tags": ["a"], "single_char": "y"}],
                    [{"tags": ["a"], "exact_tags": 1}], [{"tags": [1]}]):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters={"form_drop_rows": bad}), "t")

    def test_etymology_sub_and_synonym_options_config_errors(self):
        dl.check_config(batch_cfg(filters={"etymology_sub": [{"pattern": "a", "repl": ""}],
                                           "synonyms_script_only": True}), "t")
        for flt in ({"etymology_sub": [{"pattern": "("  , "repl": ""}]}, {"etymology_sub": [{"pattern": "a"}]},
                    {"etymology_sub": "x"}, {"synonyms_script_only": "yes"}):
            with self.assertRaises(dl.ConfigError):
                dl.check_config(batch_cfg(filters=flt), "t")

    # (4) NOTICE
    PRON = "Fluenough's own rule"

    def build_notice(self, strip_pron: bool) -> str:
        with tempfile.TemporaryDirectory() as tmp:
            cfg = dl.load_config("es")
            entries, _ = dc.convert(cfg, lean())
            dx.link(cfg, entries, pairs())
            entries, _ = dn.normalise(cfg, entries)
            if strip_pron:
                for e in entries:
                    for k in ("ipa", "ph", "rd"):
                        e.pop(k, None)
            sources = {"sources": {"wiktionary": {"date": "2026-10-30"}, "tatoeba": {"date": "2026-11-28"}}}
            db.build(cfg, entries, sources, Path(tmp) / "es")
            return (Path(tmp) / "es" / "NOTICE.md").read_text(encoding="utf-8")

    def test_notice_states_the_engine_pronunciation_only_when_it_ships(self):
        with_pron = self.build_notice(False)
        self.assertIn(self.PRON, with_pron)
        self.assertIn("**Pronunciation**", with_pron)
        without = self.build_notice(True)
        self.assertNotIn(self.PRON, without)
        self.assertNotIn("Pronunciation", without)
        self.assertIn("**Wiktionary**", without)

    def test_notice_with_pronunciation_is_the_text_it_always_was(self):
        cfg = dl.load_config("es")
        with tempfile.TemporaryDirectory() as tmp:
            _, manifest, _, out = build_fixture_pack(Path(tmp), cfg)
            shipped = (out / "NOTICE.md").read_text(encoding="utf-8")
        self.assertEqual(shipped, db.notice(cfg, manifest))
        self.assertEqual(shipped, db.notice(cfg, manifest, True))
        self.assertIn("(`ipa`, `ph`, `rd`) is generated by Fluenough's own rule\n  engines", shipped)
        self.assertTrue(shipped.endswith(
            f"Variety: {cfg['engines'].get('variety', '')}.\n\nReport an error in an entry's meaning "
            "to Wiktionary, where it is fixed at the\nsource, and to Fluenough through the app's Report a problem.\n"))


def english_record(word, pos, glosses, examples=(), forms=(), **sense):
    return {"word": word, "pos": pos, "lang_code": "en",
            "forms": [{"form": f, "tags": t} for f, t in forms],
            "senses": [{"glosses": [g], "examples": list(examples), **sense} for g in glosses]}


class MonolingualTest(unittest.TestCase):
    """The English pack: a frequency list picks the words, nothing is
    translated, and there is no pronunciation engine."""

    def setUp(self):
        self.cfg = dl.load_config("en")

    def lists(self, root: Path, subtitles: str, books: str) -> dict:
        """The config with its two frequency lists replaced by small ones in
        [root]."""
        cfg = copy.deepcopy(self.cfg)
        spoken, written = cfg["sources"]["frequency"]["lists"]
        for spec, name, data in ((spoken, "subtitles.txt", subtitles.encode("utf-8")),
                                 (written, "books.gz", gzip.compress(books.encode("utf-8")))):
            (root / name).write_bytes(data)
            spec["files"] = [{"url": f"https://example.invalid/{name}",
                              "sha256": hashlib.sha256(data).hexdigest()}]
        return cfg

    def test_words_are_ranked_by_both_lists_and_the_kept_ones_are_added(self):
        subtitles = "the 1000\nyou 900\ngo 500\nHouse 300\nhouse 100\n's 5000\nu.s. 800\n42 999\n"
        books = ("the\t2000,9000,1\n"
                 "house\t1999,5000,1\t2000,600,1\t2019,100,1\n"
                 "house_NOUN\t2000,700,1\n"
                 "abode\t2000,400,1\n"
                 "rare\t2000,99,1\n"
                 "old\t1990,9000,1\n")
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            cfg = self.lists(root, subtitles, books)
            fq = cfg["sources"]["frequency"]
            fq["words"], fq["absent_rank"], fq["also"] = 5, 3, ["Don't", "the"]
            # the 1000x9000, you 900x400, house 500x700, abode and go 500x400
            # (a word a list lacks counts as that list's 3rd); a piece cut at
            # an apostrophe, a number and an abbreviation are not words.
            self.assertEqual(df.frequency_words(cfg, str(root)),
                             ["the", "you", "house", "abode", "go", "don't"])
            fq["lists"][0]["files"][0]["sha256"] = "0" * 64
            with self.assertRaises(OSError):
                df.frequency_words(cfg, str(root))

    def test_a_pack_built_again_from_one_dump_is_a_later_version(self):
        again = db.pack_version({"revision": 2}, "2026-10-30")
        self.assertEqual(again, "2026-10-30-2")
        # The app takes the version that sorts later, and splits its keys at dots.
        self.assertGreater(again, "2026-10-30")
        self.assertLess(again, "2026-10-31")
        self.assertNotIn(".", again)
        self.assertEqual(db.pack_version({}, "2026-10-30"), "2026-10-30")

    def test_only_listed_words_are_kept_whatever_their_capitals(self):
        wanted = {"english", "house"}
        keep = df.prune(english_record("English", "noun", ["a language"]), self.cfg, wanted)
        self.assertEqual(keep["word"], "English")
        self.assertIsNone(df.prune(english_record("mansion", "noun", ["a large house"]), self.cfg, wanted))
        self.assertIsNone(df.prune(english_record("House", "name", ["a surname"]), self.cfg, wanted))

    def test_a_listed_name_is_kept_as_a_noun(self):
        month = english_record("May", "name", ["The fifth month."])
        self.assertEqual(df.prune(month, self.cfg, {"may"})["pos"], "noun")

    def test_a_nested_meaning_has_one_colon_and_is_not_cut_off(self):
        rec = english_record("go", "verb", ["x"])
        rec["senses"] = [{"glosses": ["To move:", "To move through space."]},
                         {"glosses": ["A" * 280 + ".", "To leave, to move away."]}]
        entries, _ = dc.convert(self.cfg, [rec])
        self.assertEqual([s["g"] for s in entries[0]["s"]],
                         ["To move: To move through space.", "To leave, to move away."])

    def test_related_words_the_pack_has_are_taken_before_the_cap(self):
        house = english_record("house", "noun", ["A building people live in."])
        house["derived"] = [f"house of {i}" for i in range(20)] + ["household"]
        household = english_record("household", "noun", ["The people of a house."])
        entries, _ = dc.convert(self.cfg, [house, household])
        self.assertEqual(next(e for e in entries if e["h"] == "house")["rel"]["der"], ["household"])

    def test_only_native_speakers_sentences_are_read(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            (root / "eng").mkdir()
            (root / "eng" / "eng_sentences_detailed.tsv.bz2").write_bytes(bz2.compress((
                "1\teng\tThe house is big.\tann\t\\N\t\\N\n"
                "2\teng\tThe house is bigs.\tbo\t\\N\t\\N\n"
                "3\teng\tNobody owns this.\t\\N\t\\N\t\\N\n"
                "4\teng\t" + "x" * 150 + "\tann\t\\N\t\\N\n").encode("utf-8")))
            rows = "eng\t5\tann\t\neng\t3\tbo\t\nfra\t5\tbo\t\n".encode("utf-8")
            with tarfile.open(root / "user_languages.tar.bz2", "w:bz2") as tar:
                info = tarfile.TarInfo("user_languages.csv")
                info.size = len(rows)
                tar.addfile(info, io.BytesIO(rows))
            out = root / "t.jsonl.gz"
            counts = df.fetch_tatoeba(self.cfg, out, str(root))
            got = list(dl.read_jsonl_gz(out))
        self.assertEqual(got, [{"id": 1, "t": "The house is big.", "by": "ann"}])
        self.assertEqual(counts["sentences_kept"], 1)
        self.assertEqual(counts["native_speakers"], 1)

    def records(self):
        return [
            english_record("house", "noun", ["A building people live in."], examples=[
                {"type": "example", "text": "a house by the sea"},
                {"type": "quotation", "text": "And the house was full."}],
                forms=[("houses", ["plural"])]),
            english_record("it", "pron", ["The thing spoken of."]),
            english_record("IT", "noun", ["Information technology."]),
            english_record("TV", "noun", ["Television."]),
        ]

    def test_usage_examples_need_no_translation_and_quotations_are_left_out(self):
        entries, _ = dc.convert(self.cfg, self.records())
        house = next(e for e in entries if e["h"] == "house")
        self.assertEqual(house["s"][0]["ex"], [{"t": "a house by the sea", "s": "w"}])

    def test_an_all_capitals_twin_of_a_word_is_dropped(self):
        entries, _ = dc.convert(self.cfg, self.records())
        self.assertEqual(sorted(e["h"] for e in entries), ["TV", "house", "it"])

    def test_sentences_are_linked_without_translations_and_the_english_list_applies(self):
        entries, _ = dc.convert(self.cfg, self.records())
        dx.link(self.cfg, entries, [
            {"id": 7, "t": "We bought a house.", "by": "ann"},
            {"id": 8, "t": "That house is full of shit.", "by": "ann"}])
        house = next(e for e in entries if e["h"] == "house")
        self.assertEqual(house["ex"], [{"t": "We bought a house.", "s": "t", "id": 7, "by": "ann"}])

    def test_a_listed_name_keeps_its_first_meaning_only(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["filters"]["keep_names"] = ["May"]
        records = [english_record("May", "noun", ["The fifth month.", "A town somewhere."])]
        entries, _ = dc.convert(cfg, records)
        self.assertEqual([s["g"] for s in entries[0]["s"]], ["The fifth month."])

    def test_a_dropped_word_is_left_out_whatever_its_senses_say(self):
        cfg = copy.deepcopy(self.cfg)
        cfg["filters"]["drop_words"] = ["Slurword"]
        records = [english_record("slurword", "noun", ["A bundle of sticks."]),
                   english_record("stick", "noun", ["A thin piece of wood."])]
        entries, _ = dc.convert(cfg, records)
        self.assertEqual([e["h"] for e in entries], ["stick"])

    def test_a_lower_case_word_is_not_a_capitalised_headword(self):
        records = [english_record("rule", "noun", ["A regulation."], forms=[("rules", ["plural"])]),
                   english_record("Rules", "noun", ["A code of football."]),
                   english_record("it", "pron", ["The thing spoken of."]),
                   english_record("It", "noun", ["The player who chases."])]
        entries, _ = dc.convert(self.cfg, records)
        dx.link(self.cfg, entries, [
            {"id": 1, "t": "We follow the rules.", "by": "ann"},
            {"id": 2, "t": "It was raining hard.", "by": "ann"}])
        got = {e["h"]: [x["id"] for x in e.get("ex", [])] for e in entries}
        self.assertEqual(got["Rules"], [])
        self.assertEqual(got["It"], [])
        self.assertEqual(got["rule"], [1])

    def test_an_example_has_no_translation_here_and_must_have_one_elsewhere(self):
        example = [{"t": "We bought a house.", "s": "t", "id": 7, "by": "ann"}]
        for mono, exs, ok in ((True, example, True),
                              (True, [{**example[0], "tr": "A translation."}], False),
                              (False, example, False)):
            err = dv.Errors()
            dv.check_examples(exs, "entry", {"t"}, err, mono=mono)
            self.assertEqual(err.total == 0, ok, (mono, exs, err.items))

    def test_the_pack_credits_the_word_lists_and_claims_no_pronunciation(self):
        with tempfile.TemporaryDirectory() as tmp:
            entries, _ = dc.convert(self.cfg, self.records())
            dx.link(self.cfg, entries, [{"id": 7, "t": "We bought a house.", "by": "ann"}])
            entries, _ = dn.normalise(self.cfg, entries)
            cfg = copy.deepcopy(self.cfg)
            cfg["checks"] = [{"query": "houses", "id": "house#noun", "via": "f"}]
            sources = {"sources": {"wiktionary": {"date": "2026-10-30"}, "tatoeba": {"date": "2026-12-26"}}}
            out = Path(tmp) / "en"
            manifest, _ = db.build(cfg, entries, sources, out)
            err, _ = dv.validate_pack(cfg, out)
            notice = (out / "NOTICE.md").read_text(encoding="utf-8")
        self.assertEqual(err.items, [])
        self.assertEqual(sorted(manifest["sources"]), ["f", "f2", "t", "w"])
        self.assertEqual(manifest["version"], "2026-10-30-2")
        self.assertNotIn("e", manifest["field_sources"].values())
        for name in ("FrequencyWords", "Google Books Ngram", "CC BY-SA 4.0", "CC BY 3.0",
                     "http://www.opensubtitles.org/"):
            self.assertIn(name, notice)
        self.assertIn("native speakers", notice)
        self.assertNotIn("translation", notice)
        self.assertNotIn("Pronunciation", notice)

    def linked(self, records, sentences):
        entries, _ = dc.convert(self.cfg, records)
        dx.link(self.cfg, entries, [{"id": n, "t": s, "by": "ann"} for n, s in enumerate(sentences, 1)])
        return {e["id"]: [x["id"] for x in e.get("ex", [])] for e in entries}

    def test_a_piece_of_a_word_cut_at_an_apostrophe_or_a_hyphen_is_not_linked(self):
        records = [english_record("don", "noun", ["A university teacher."]),
                   english_record("haven", "noun", ["A safe harbour."]),
                   english_record("o", "noun", ["A round shape."]),
                   english_record("al", "noun", ["The Indian mulberry."]),
                   english_record("e", "noun", ["A letter."]),
                   english_record("u", "noun", ["A Burmese title."]),
                   english_record("e-mail", "noun", ["A message sent by computer."])]
        got = self.linked(records, ["I don't know.", "We haven\u2019t met before.", "It is ten o'clock.",
                                    "He joined al-Qaida.", "Send me an e-mail.", "She lives in the U.S. now."])
        self.assertEqual(got, {"don#noun": [], "haven#noun": [], "o#noun": [], "al#noun": [],
                               "e#noun": [], "u#noun": [], "e-mail#noun": [5]})

    def test_a_typographic_apostrophe_finds_the_same_word(self):
        got = self.linked([english_record("o'clock", "adv", ["By the clock."])],
                          ["It is ten o\u2019clock."])
        self.assertEqual(got, {"o'clock#adv": [1]})

    def test_the_block_lists_still_read_each_part_of_a_word(self):
        blocker = dl.Blocker(self.cfg)
        for text in ("It was the ass's ear.", "He is a dumb-ass."):
            self.assertIsNotNone(blocker.reason(text, "t"), text)

    def test_of_a_noun_and_a_verb_with_as_many_senses_the_noun_gets_the_sentence(self):
        records = [english_record("colleague", "verb", ["To unite."],
                                  forms=[("colleagues", ["third-person"]), ("colleagued", ["past"])]),
                   english_record("colleague", "noun", ["A person one works with."],
                                  forms=[("colleagues", ["plural"])])]
        got = self.linked(records, ["This is my colleague."])
        self.assertEqual(got, {"colleague#noun": [1], "colleague#verb": []})
        # Both cut at the cap: the counts say nothing, and the forms decide.
        self.cfg = copy.deepcopy(self.cfg)
        self.cfg["filters"]["max_senses"] = 1
        got = self.linked(records, ["This is my colleague."])
        self.assertEqual(got, {"colleague#noun": [], "colleague#verb": [1]})

    def test_an_all_capitals_word_spelled_like_a_form_of_another_is_dropped(self):
        records = [english_record("be", "verb", ["To exist."],
                                  forms=[("am", ["first-person", "present"])]),
                   english_record("AM", "noun", ["A member of an order."]),
                   english_record("ai", "noun", ["A sloth."]),
                   english_record("AI", "noun", ["Artificial intelligence."]),
                   english_record("television", "noun", ["A receiver of pictures."],
                                  forms=[("tv", ["abbreviation"])]),
                   english_record("TV", "noun", ["Television."])]
        entries, _ = dc.convert(self.cfg, records)
        self.assertEqual(sorted(e["h"] for e in entries), ["AI", "TV", "ai", "be", "television"])


if __name__ == "__main__":
    unittest.main()
