# Build report: Haryanvi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 179154 bytes, Last-Modified None, fetched 2026-12-16; 222 lines read, 219 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.3 MB |
| convert | 0.0 s | 22.1 MB |
| normalise | 0.0 s | 17.8 MB |
| validate entries | 0.0 s | 19.0 MB |
| build | 0.0 s | 19.4 MB |

## Counts

* Entries: 224; forms rows: 13; search keys: 235; English gloss words: 568.
* From the converter: {'records_read': 225, 'entries': 224, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 17999 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 7892}.
* By part (bytes): {'NOTICE.md': 1957, 'manifest.json': 2803, 'g': 3325, 'e': 7892, 'i': 1692, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 224 | 100.0% |
| `p` | 224 | 100.0% |
| `s` | 224 | 100.0% |
| `g` | 5 | 2.2% |
| `fm` | 11 | 4.9% |
| `ety` | 55 | 24.6% |
| `rel` | 4 | 1.8% |
| senses with an example | 0 of 281 | 0.0% |
| senses with tags | 7 of 281 | 2.5% |
| senses with synonyms | 0 of 281 | 0.0% |

Links to words the pack lacks, dropped: 4.

## Skipped by the converter, by reason

* 222: form dropped: not in the language's script (e.g. judh, tīj, baraph, ke, rān)
* 1: example dropped: a blocked word, link or number (e.g. मखो)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
