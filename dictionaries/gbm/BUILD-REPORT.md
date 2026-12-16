# Build report: Garhwali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 82761 bytes, Last-Modified None, fetched 2026-12-16; 57 lines read, 56 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.2 MB |
| convert | 0.0 s | 21.7 MB |
| normalise | 0.0 s | 17.4 MB |
| validate entries | 0.0 s | 18.9 MB |
| build | 0.0 s | 18.9 MB |

## Counts

* Entries: 57; forms rows: 13; search keys: 68; English gloss words: 48.
* From the converter: {'records_read': 59, 'entries': 57, 'form_rows_added_from_form_records': 2, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 8820 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 3216}.
* By part (bytes): {'NOTICE.md': 1900, 'manifest.json': 2583, 'g': 300, 'e': 3216, 'i': 491, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 57 | 100.0% |
| `p` | 57 | 100.0% |
| `s` | 57 | 100.0% |
| `g` | 11 | 19.3% |
| `fm` | 12 | 21.1% |
| `ety` | 44 | 77.2% |
| `rel` | 1 | 1.8% |
| senses with an example | 9 of 62 | 14.5% |
| senses with tags | 13 of 62 | 21.0% |
| senses with synonyms | 2 of 62 | 3.2% |
| entries with any example (sense or Tatoeba) | 8 | 14.0% |

Links to words the pack lacks, dropped: 1.

## Skipped by the converter, by reason

* 54: form dropped: not in the language's script (e.g. tum, tū, ham, kitāb, cal)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
