# Build report: Bhojpuri dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 185403 bytes, Last-Modified None, fetched 2026-12-16; 18 lines read, 0 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.2 MB |
| convert | 0.0 s | 22.4 MB |
| normalise | 0.0 s | 17.9 MB |
| validate entries | 0.0 s | 19.0 MB |
| build | 0.0 s | 19.8 MB |

## Counts

* Entries: 462; forms rows: 0; search keys: 461; English gloss words: 458.
* From the converter: {'records_read': 462, 'entries': 462, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 21301 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 10232}.
* By part (bytes): {'NOTICE.md': 1957, 'manifest.json': 2866, 'g': 2735, 'e': 10232, 'i': 3181, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 462 | 100.0% |
| `p` | 462 | 100.0% |
| `s` | 462 | 100.0% |
| senses with an example | 0 of 474 | 0.0% |
| senses with tags | 375 of 474 | 79.1% |
| senses with synonyms | 0 of 474 | 0.0% |

Links to words the pack lacks, dropped: 0.

## Skipped by the converter, by reason


## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
