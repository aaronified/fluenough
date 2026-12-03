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
        self.cfg = dl.load_config("es")
        self.entries, _ = dc.convert(self.cfg, lean())
        self.before = copy.deepcopy(self.entries)
        self.stats = dx.link(self.cfg, self.entries, pairs())
        self.by_id = {e["id"]: e for e in self.entries}

    def texts(self, id_):
        return [x["t"] for x in self.by_id[id_].get("ex", [])]

    def test_sentences_are_linked_by_headword_and_by_form(self):
        self.assertIn("¿Por qué no nos vamos a casa?", self.texts("casa#noun"))
        self.assertIn("Mi mamá se fijó que mis pies no estaban limpios.", self.texts("pie#noun"))
        self.assertIn("Hablé por teléfono.", self.texts("hablar#verb"))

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


if __name__ == "__main__":
    unittest.main()
