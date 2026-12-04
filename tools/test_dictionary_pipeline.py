#!/usr/bin/env python3
"""Tests for the dictionary pipeline (tools/dictionary_*.py): the config, the
search and sort keys, fetch's cutting of a kaikki line, the converter, the
engines' IPA, the pack builder, the reference reader and the gates. They run
on a few real Spanish entries from kaikki.org's extract
(tools/fixtures/dictionary/); nothing is downloaded.

Stdlib `unittest` plus PyYAML, like the tools.
"""

from __future__ import annotations

import bz2
import copy
import gzip
import json
import sys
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


if __name__ == "__main__":
    unittest.main()
