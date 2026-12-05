# Build report: Konkani dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet. Status: Sourced: Wiktionary / Tatoeba (no Tatoeba export exists for Konkani, so Wiktionary only).

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Konkani/kaikki.org-dictionary-Konkani.jsonl`, 3026141 bytes, fetched 2026-12-04; 1298 lines read, 1214 kept for their part of speech and language.
* Tatoeba: none. `downloads.tatoeba.org/exports/per_language/kok/kok_sentences.tsv.bz2` answers 404.
* Pronunciation: none. `tools/transcribe.py` has no Konkani engine and there is no `decks/kok` phonetics file, so no entry has IPA.

## Headword scripts in the extract

* 1280 Devanagari headwords (taken, the first script in assets/languages.yaml), 2 Kannada-script (skipped), 4 Latin (skipped), 12 hyphen-led affix titles (suffixes, not kept). No Malayalam.
* 1004 entries carry one Kannada-script spelling (`hf`), the source's own form row tagged `Kannada`; none is converted by us.

## Measured

Whole run under 3 s, peak memory 27 MB.

## Counts

* Entries: 1135; forms rows: 1963; search keys: 4509; English gloss words: 1271.
* Pack: 99170 bytes in 7 files; largest file e0000.jsonl.gz 53575 bytes (budget 41943040).
* Entries with an example: 9 (Wiktionary's own). Entries with a gloss field `g`: 230; with forms table: 245.

## Skipped by the converter

* 2497 form rows not in Devanagari (romanisations, table markers)
* 14 form rows whose base word is not an entry
* 6 senses tagged derogatory, 3 vulgar, 1 archaic; 5 records with no usable sense left
* 4 headwords not in Devanagari
* 1 Kannada-tagged form written in Devanagari
