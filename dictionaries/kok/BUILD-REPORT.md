# Build report: Konkani dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Konkani/kaikki.org-dictionary-Konkani.jsonl`, 3026141 bytes, Last-Modified Fri, 30 Oct 2026 22:58:41 GMT, fetched 2026-12-16; 1298 lines read, 1214 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 2.2 s | 26.8 MB |
| convert | 0.1 s | 26.9 MB |
| normalise | 0.0 s | 21.7 MB |
| validate entries | 0.0 s | 19.3 MB |
| build | 0.1 s | 25.7 MB |

## Counts

* Entries: 1227; forms rows: 1963; search keys: 4601; English gloss words: 1311.
* From the converter: {'records_read': 1306, 'entries': 1227, 'form_rows_added_from_form_records': 22, 'form_records_already_in_table': 49, 'form_records_unresolved': 14, 'senses_bare_form_pointer': 0, 'other_script_entries': 1004, 'other_script_spellings': 1004, 'other_script_spellings_with_vowel_marks': 839}

## Size

* Pack: 103821 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 51683}.
* By part (bytes): {'e': 64558, 'NOTICE.md': 1968, 'manifest.json': 4289, 'g': 8614, 'i': 24063, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1227 | 100.0% |
| `p` | 1227 | 100.0% |
| `s` | 1227 | 100.0% |
| `g` | 230 | 18.7% |
| `fm` | 245 | 20.0% |
| `ety` | 849 | 69.2% |
| `rel` | 9 | 0.7% |
| senses with an example | 10 of 1383 | 0.7% |
| senses with tags | 172 of 1383 | 12.4% |
| senses with synonyms | 106 of 1383 | 7.7% |
| entries with any example (sense or Tatoeba) | 9 | 0.7% |

Links to words the pack lacks, dropped: 252.

## Skipped by the converter, by reason

* 2497: form dropped: not in the language's script (e.g. nām, nam, ākāś, akash, no-table-tags)
* 14: form not kept: its base word is not an entry (e.g. आसाम -> आसप, जाला -> जाव्चे, मेले -> मर्चे, मेले -> मर्चे, मेले -> मर्चे)
* 6: sense dropped: tagged derogatory (e.g. अंकल, घाटी, आंडु गुंडु, आंडु गुंडु, कापो)
* 5: record dropped: no usable sense (e.g. आंडु गुंडु, आंडु गुंडु, कापो, अस्तरि, फोदो)
* 4: record dropped: headword not in the language's script (e.g. postis, xet, ಪೊರಣೆಂ, ಜುನೆಂ)
* 3: sense dropped: tagged vulgar (e.g. गू, झव्चे, फोदो)
* 1: script form dropped: not in the scripts listed for tag kannada (e.g. काकी)
* 1: sense dropped: tagged archaic (e.g. अस्तरि)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
