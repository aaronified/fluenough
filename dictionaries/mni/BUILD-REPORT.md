# Build report: Manipuri dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 797270 bytes, Last-Modified None, fetched 2026-12-16; 882 lines read, 738 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.1 MB |
| convert | 0.0 s | 23.0 MB |
| normalise | 0.0 s | 18.3 MB |
| validate entries | 0.0 s | 18.9 MB |
| build | 0.0 s | 20.4 MB |

## Counts

* Entries: 620; forms rows: 22; search keys: 594; English gloss words: 1008.
* From the converter: {'records_read': 758, 'entries': 620, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 30218 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 15463}.
* By part (bytes): {'NOTICE.md': 1900, 'manifest.json': 2688, 'g': 6143, 'e': 15463, 'i': 3694, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 620 | 100.0% |
| `p` | 620 | 100.0% |
| `s` | 620 | 100.0% |
| `fm` | 21 | 3.4% |
| `ety` | 202 | 32.6% |
| `rel` | 28 | 4.5% |
| senses with an example | 0 of 926 | 0.0% |
| senses with tags | 76 of 926 | 8.2% |
| senses with synonyms | 10 of 926 | 1.1% |

Links to words the pack lacks, dropped: 675.

## Skipped by the converter, by reason

* 717: form dropped: not in the language's script (e.g. kei, কৈ, kei, কৈ, khun)
* 16: sense dropped: tagged derogatory (e.g. ꯍꯣꯏꯔꯣꯡ, ꯍꯨꯏ ꯊꯨ, ꯀꯁꯨꯕ, ꯀꯁꯨꯕꯤ, ꯀꯁꯨꯕꯤ)
* 15: record dropped: headword not in the language's script (e.g. nong, ইসিং, ꯰, ꯱, ꯲)
* 14: record dropped: no usable sense (e.g. ꯍꯣꯏꯔꯣꯡ, ꯍꯨꯏ ꯊꯨ, ꯀꯁꯨꯕ, ꯀꯁꯨꯕꯤ, ꯀꯁꯨꯕꯤ ꯃꯆꯥ)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
