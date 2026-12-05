# Build report: Mycenaean Greek dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Mycenaean%20Greek/kaikki.org-dictionary-MycenaeanGreek.jsonl`, 775240 bytes, Last-Modified Fri, 30 Oct 2026 23:26:55 GMT, fetched 2026-12-05; 568 lines read, 414 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 2.2 s | 26.6 MB |
| convert | 0.0 s | 21.0 MB |
| normalise | 0.0 s | 19.0 MB |
| validate entries | 0.0 s | 19.4 MB |
| build | 0.0 s | 19.8 MB |

## Counts

* Entries: 329; forms rows: 45; search keys: 350; English gloss words: 504.
* From the converter: {'records_read': 414, 'entries': 329, 'form_rows_added_from_form_records': 10, 'form_records_already_in_table': 7, 'form_records_unresolved': 7, 'senses_bare_form_pointer': 0}

## Size

* Pack: 27133 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 16041}.
* By part (bytes): {'NOTICE.md': 1492, 'manifest.json': 3668, 'g': 3655, 'e': 16041, 'i': 1940, 'LICENSE.txt': 337}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 329 | 100.0% |
| `p` | 329 | 100.0% |
| `s` | 329 | 100.0% |
| `g` | 63 | 19.1% |
| `fm` | 30 | 9.1% |
| `ety` | 213 | 64.7% |
| `rel` | 3 | 0.9% |
| senses with an example | 2 of 397 | 0.5% |
| senses with tags | 39 of 397 | 9.8% |
| senses with synonyms | 0 of 397 | 0.0% |
| entries with any example (sense or Tatoeba) | 2 | 0.6% |

Links to words the pack lacks, dropped: 0.

## Skipped by the converter, by reason

* 463: form dropped: not in the language's script (e.g. pa-te, patḗr, pa-te, pántes, tu-ka-te)
* 54: record dropped: headword not in the language's script (e.g. 𐄇, 𐄈, 𐄉, 𐄊, 𐄋)
* 11: form dropped: the source marked it with an error- tag (e.g. -, 𐀁𐀒𐀳, e-ko-te, hékʰontes⁠, nominative plural present active)
* 7: form not kept: its base word is not an entry (e.g. 𐀈𐀮 -> 𐀇𐀈𐀁, 𐀇𐀈𐀯 -> 𐀇𐀈𐀁, 𐀇𐀈𐀯 -> 𐀇𐀈𐀁, 𐀠𐀪𐀁𐀳𐀩 -> 𐀠𐀪𐀁𐀳, 𐀠𐀪𐀁𐀳𐀯 -> 𐀠𐀪𐀁𐀳)
* 5: sense dropped: tagged reconstruction (e.g. 𐀡, 𐀀𐀵, 𐀇𐀈𐀁, 𐀠𐀪𐀁𐀳, 𐀠𐀪𐀁𐀳)
* 4: record dropped: no usable sense (e.g. 𐀡, 𐀀𐀵, 𐀇𐀈𐀁, 𐀠𐀪𐀁𐀳)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
