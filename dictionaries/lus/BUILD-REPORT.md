# Build report: Mizo dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Mizo/kaikki.org-dictionary-Mizo.jsonl`, 810866 bytes, Last-Modified Fri, 30 Oct 2026 23:11:28 GMT, fetched 2026-12-04; 781 lines read, 768 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 1.9 s | 26.4 MB |
| convert | 0.1 s | 21.1 MB |
| normalise | 0.0 s | 18.3 MB |
| validate entries | 0.0 s | 18.9 MB |
| build | 0.0 s | 20.9 MB |

## Counts

* Entries: 742; forms rows: 193; search keys: 804; English gloss words: 1105.
* From the converter: {'records_read': 768, 'entries': 742, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 11, 'form_records_unresolved': 0}

## Size

* Pack: 37227 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 21937}.
* By part (bytes): {'NOTICE.md': 1539, 'manifest.json': 2208, 'g': 6914, 'e': 21937, 'i': 4303, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 742 | 100.0% |
| `p` | 742 | 100.0% |
| `s` | 742 | 100.0% |
| `g` | 1 | 0.1% |
| `fm` | 188 | 25.3% |
| `ety` | 540 | 72.8% |
| `rel` | 34 | 4.6% |
| senses with an example | 31 of 967 | 3.2% |
| senses with tags | 23 of 967 | 2.4% |
| senses with synonyms | 5 of 967 | 0.5% |
| entries with any example (sense or Tatoeba) | 29 | 3.9% |

Links to words the pack lacks, dropped: 17.

## Skipped by the converter, by reason

* 2: sense dropped: no gloss (e.g. hlaiba, khawrh fai)
* 2: record dropped: no usable sense (e.g. hlaiba, khawrh fai)

## Not covered by the engines

* 742: no ipa engine configured (e.g. fa, nu, en, in, in, in, man, be, um, mi)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
