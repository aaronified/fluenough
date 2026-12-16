# Build report: Mizo dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Mizo/kaikki.org-dictionary-Mizo.jsonl`, 810866 bytes, Last-Modified Fri, 30 Oct 2026 23:11:28 GMT, fetched 2026-12-16; 781 lines read, 768 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 1.6 s | 26.9 MB |
| convert | 0.1 s | 24.2 MB |
| normalise | 0.0 s | 18.9 MB |
| validate entries | 0.0 s | 19.4 MB |
| build | 0.0 s | 21.6 MB |

## Counts

* Entries: 868; forms rows: 193; search keys: 925; English gloss words: 1141.
* From the converter: {'records_read': 894, 'entries': 868, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 11, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 41611 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 24320}.
* By part (bytes): {'NOTICE.md': 1953, 'manifest.json': 2580, 'g': 7344, 'e': 24320, 'i': 5088, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 868 | 100.0% |
| `p` | 868 | 100.0% |
| `s` | 868 | 100.0% |
| `g` | 1 | 0.1% |
| `fm` | 188 | 21.7% |
| `ety` | 540 | 62.2% |
| `rel` | 34 | 3.9% |
| senses with an example | 31 of 1094 | 2.8% |
| senses with tags | 117 of 1094 | 10.7% |
| senses with synonyms | 5 of 1094 | 0.5% |
| entries with any example (sense or Tatoeba) | 29 | 3.3% |

Links to words the pack lacks, dropped: 17.

## Skipped by the converter, by reason

* 2: sense dropped: no gloss (e.g. hlaiba, khawrh fai)
* 2: record dropped: no usable sense (e.g. hlaiba, khawrh fai)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
