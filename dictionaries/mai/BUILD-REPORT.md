# Build report: Maithili dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 1082247 bytes, Last-Modified None, fetched 2026-12-16; 216 lines read, 145 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.0 s | 21.9 MB |
| convert | 0.0 s | 22.5 MB |
| normalise | 0.0 s | 17.9 MB |
| validate entries | 0.0 s | 19.0 MB |
| build | 0.0 s | 19.6 MB |

## Counts

* Entries: 155; forms rows: 520; search keys: 578; English gloss words: 177.
* From the converter: {'records_read': 205, 'entries': 155, 'form_rows_added_from_form_records': 25, 'form_records_already_in_table': 20, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 16598 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 7453}.
* By part (bytes): {'NOTICE.md': 1957, 'manifest.json': 3157, 'g': 1060, 'e': 7453, 'i': 2641, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 155 | 100.0% |
| `p` | 155 | 100.0% |
| `s` | 155 | 100.0% |
| `g` | 2 | 1.3% |
| `fm` | 36 | 23.2% |
| `ety` | 49 | 31.6% |
| `rel` | 2 | 1.3% |
| senses with an example | 0 of 187 | 0.0% |
| senses with tags | 65 of 187 | 34.8% |
| senses with synonyms | 3 of 187 | 1.6% |

Links to words the pack lacks, dropped: 5.

## Skipped by the converter, by reason

* 4727: form dropped: the source marked it with an error- tag (e.g. एकरा, ओकरा, हिनका, हुनका, हमरा)
* 349: form dropped: not in the language's script (e.g. ī, no-table-tags, mai-decl-pron, एकरा [ekᵊɾaː]^(ऎकरा) एकराल [ekᵊɾaːl], ū)
* 5: record dropped: headword not in the language's script (e.g. 𑒑𑒰𑒖𑒩, 𑒮𑒣𑒢𑒰, 𑒪𑒞𑒰𑒧, 𑒧𑒱𑒞, 𑒠𑒰𑒑)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
