# Build report: Tulu dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 591659 bytes, Last-Modified None, fetched 2026-12-16; 399 lines read, 375 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.4 MB |
| convert | 0.0 s | 22.3 MB |
| normalise | 0.0 s | 17.9 MB |
| validate entries | 0.0 s | 19.0 MB |
| build | 0.0 s | 19.5 MB |

## Counts

* Entries: 296; forms rows: 50; search keys: 331; English gloss words: 430.
* From the converter: {'records_read': 413, 'entries': 296, 'form_rows_added_from_form_records': 1, 'form_records_already_in_table': 15, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 22023 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 11920}.
* By part (bytes): {'NOTICE.md': 1945, 'manifest.json': 2955, 'g': 2497, 'e': 11920, 'i': 2380, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 296 | 100.0% |
| `p` | 296 | 100.0% |
| `s` | 296 | 100.0% |
| `g` | 3 | 1.0% |
| `fm` | 33 | 11.1% |
| `ety` | 170 | 57.4% |
| `rel` | 2 | 0.7% |
| senses with an example | 0 of 331 | 0.0% |
| senses with tags | 38 of 331 | 11.5% |
| senses with synonyms | 6 of 331 | 1.8% |

Links to words the pack lacks, dropped: 21.

## Skipped by the converter, by reason

* 489: form dropped: not in the language's script (e.g. jala, ജല, nāyi, spelling നായി, siṃha)
* 101: record dropped: headword not in the language's script (e.g. ഭൂമി, കളി, കലി, പൂ, ഗ്രാമ)
* 6: sense tag removed: an error- tag (e.g. ತರೆ: error-unknown-tag, ತರೆ: error-unknown-tag, ತರೆ: error-unknown-tag, ಕೆರೆಂಗ್: error-unknown-tag, ಕೋರಿ: error-unknown-tag)
* 1: sense dropped: tagged derogatory (e.g. ಕತ್ತೆ)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
