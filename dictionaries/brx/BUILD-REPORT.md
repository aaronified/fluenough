# Build report: Bodo dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 149127 bytes, Last-Modified None, fetched 2026-12-16; 83 lines read, 65 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.1 MB |
| convert | 0.0 s | 21.4 MB |
| normalise | 0.0 s | 17.4 MB |
| validate entries | 0.0 s | 18.7 MB |
| build | 0.0 s | 18.6 MB |

## Counts

* Entries: 66; forms rows: 8; search keys: 73; English gloss words: 86.
* From the converter: {'records_read': 69, 'entries': 66, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 8191 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 2596}.
* By part (bytes): {'NOTICE.md': 1945, 'manifest.json': 2324, 'g': 487, 'e': 2596, 'i': 513, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 66 | 100.0% |
| `p` | 66 | 100.0% |
| `s` | 66 | 100.0% |
| `g` | 1 | 1.5% |
| `fm` | 7 | 10.6% |
| `ety` | 30 | 45.5% |
| senses with an example | 0 of 77 | 0.0% |
| senses with tags | 7 of 77 | 9.1% |
| senses with synonyms | 1 of 77 | 1.3% |

Links to words the pack lacks, dropped: 1.

## Skipped by the converter, by reason

* 102: form dropped: not in the language's script (e.g. se, se, joholaw, Jwhwlao, jwhwlao)
* 3: record dropped: headword not in the language's script (e.g. dwi, dwima, gudu hagra)
* 1: example dropped: a blocked word, link or number (e.g. मुं)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
