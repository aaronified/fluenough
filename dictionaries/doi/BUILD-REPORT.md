# Build report: Dogri dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 81351 bytes, Last-Modified None, fetched 2026-12-16; 51 lines read, 47 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.1 MB |
| convert | 0.0 s | 21.7 MB |
| normalise | 0.0 s | 17.6 MB |
| validate entries | 0.0 s | 18.9 MB |
| build | 0.0 s | 18.8 MB |

## Counts

* Entries: 41; forms rows: 4; search keys: 45; English gloss words: 47.
* From the converter: {'records_read': 53, 'entries': 41, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 7992 bytes in 6 files; largest file {'name': 'manifest.json', 'bytes': 2533}.
* By part (bytes): {'NOTICE.md': 1948, 'manifest.json': 2533, 'g': 315, 'e': 2461, 'i': 408, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 41 | 100.0% |
| `p` | 41 | 100.0% |
| `s` | 41 | 100.0% |
| `g` | 14 | 34.1% |
| `fm` | 3 | 7.3% |
| `ety` | 28 | 68.3% |
| senses with an example | 0 of 43 | 0.0% |
| senses with tags | 11 of 43 | 25.6% |
| senses with synonyms | 0 of 43 | 0.0% |

Links to words the pack lacks, dropped: 1.

## Skipped by the converter, by reason

* 36: form dropped: not in the language's script (e.g. pānī, ma͠i, ghar, akhbār, hā̃)
* 12: record dropped: headword not in the language's script (e.g. 𑠑𑠢𑠹𑠢𑠰, 𑠙𑠦𑠮, 𑠁𑠝𑠬, 𑠄𑠝𑠹𑠝, 𑠀𑠊𑠹𑠋)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
