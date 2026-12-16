# Build report: Awadhi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 299682 bytes, Last-Modified None, fetched 2026-12-16; 122 lines read, 93 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.5 MB |
| convert | 0.0 s | 21.7 MB |
| normalise | 0.0 s | 17.4 MB |
| validate entries | 0.0 s | 18.8 MB |
| build | 0.0 s | 18.9 MB |

## Counts

* Entries: 100; forms rows: 11; search keys: 109; English gloss words: 161.
* From the converter: {'records_read': 102, 'entries': 100, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 1, 'senses_bare_form_pointer': 0}

## Size

* Pack: 11353 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 4840}.
* By part (bytes): {'NOTICE.md': 1894, 'manifest.json': 2567, 'g': 935, 'e': 4840, 'i': 789, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 100 | 100.0% |
| `p` | 100 | 100.0% |
| `s` | 100 | 100.0% |
| `g` | 36 | 36.0% |
| `fm` | 7 | 7.0% |
| `ety` | 79 | 79.0% |
| `rel` | 1 | 1.0% |
| senses with an example | 1 of 108 | 0.9% |
| senses with tags | 14 of 108 | 13.0% |
| senses with synonyms | 0 of 108 | 0.0% |
| entries with any example (sense or Tatoeba) | 1 | 1.0% |

Links to words the pack lacks, dropped: 7.

## Skipped by the converter, by reason

* 91: form dropped: not in the language's script (e.g. kamal, pānī, rūp, anār, din)
* 1: example dropped: a blocked word, link or number (e.g. पानी)
* 1: sense dropped: tagged archaic (e.g. अरथ)
* 1: record dropped: no usable sense (e.g. अरथ)
* 1: form not kept: its base word is not an entry (e.g. हमार -> हम)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
