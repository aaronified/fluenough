# Build report: Egyptian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Egyptian/kaikki.org-dictionary-Egyptian.jsonl`, 17601161 bytes, Last-Modified Fri, 30 Oct 2026 23:30:57 GMT, fetched 2026-12-16; 5459 lines read, 3674 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 3.3 s | 27.5 MB |
| convert | 0.5 s | 45.3 MB |
| normalise | 0.2 s | 35.9 MB |
| validate entries | 0.1 s | 20.5 MB |
| build | 0.5 s | 47.3 MB |

## Counts

* Entries: 8297; forms rows: 0; search keys: 16193; English gloss words: 4565.
* From the converter: {'records_read': 11971, 'entries': 8297, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 2}

## Size

* Pack: 378251 bytes in 14 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 114406}.
* By part (bytes): {'e': 204957, 'NOTICE.md': 2094, 'manifest.json': 6101, 'g': 50363, 'i': 114406, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8297 | 100.0% |
| `p` | 8297 | 100.0% |
| `s` | 8297 | 100.0% |
| `rd` | 8295 | 100.0% |
| senses with an example | 0 of 11229 | 0.0% |
| senses with tags | 0 of 11229 | 0.0% |
| senses with synonyms | 0 of 11229 | 0.0% |

Links to words the pack lacks, dropped: 0.

## Skipped by the converter, by reason

* 3673: record dropped: headword not in the language's script (e.g. gp, my, h, j, j)
* 1: form dropped: not in the language's script (e.g. Z1)
* 1: gloss holds unparsed markup (e.g. 𓈖𓃭𓏤𓆭)
* 1: record dropped: no usable sense (e.g. 𓈖𓃭𓏤𓆭)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
