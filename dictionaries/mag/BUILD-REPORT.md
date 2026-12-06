# Build report: Magahi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Magahi/kaikki.org-dictionary-Magahi.jsonl`, 1159704 bytes, Last-Modified Fri, 30 Oct 2026 23:38:46 GMT, fetched 2026-12-04; 835 lines read, 821 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 1.9 s | 26.7 MB |
| convert | 0.0 s | 19.2 MB |
| normalise | 0.0 s | 18.5 MB |
| validate entries | 0.0 s | 19.1 MB |
| build | 0.0 s | 18.5 MB |

## Counts

* Entries: 17; forms rows: 2; search keys: 18; English gloss words: 36.
* From the converter: {'records_read': 821, 'entries': 17, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 1, 'senses_bare_form_pointer': 0}

## Size

* Pack: 5859 bytes in 6 files; largest file {'name': 'manifest.json', 'bytes': 2037}.
* By part (bytes): {'NOTICE.md': 1498, 'manifest.json': 2037, 'g': 228, 'e': 1590, 'i': 178, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 17 | 100.0% |
| `p` | 17 | 100.0% |
| `s` | 17 | 100.0% |
| `g` | 5 | 29.4% |
| `fm` | 2 | 11.8% |
| `ety` | 13 | 76.5% |
| senses with an example | 4 of 25 | 16.0% |
| senses with tags | 1 of 25 | 4.0% |
| senses with synonyms | 4 of 25 | 16.0% |
| entries with any example (sense or Tatoeba) | 4 | 23.5% |

Links to words the pack lacks, dropped: 8.

## Skipped by the converter, by reason

* 803: record dropped: headword not in the language's script (e.g. 𑂔𑂪, 𑂃𑂪𑂏, 𑂄, 𑂄𑂧, 𑂍𑂗𑂯𑂩)
* 17: form dropped: not in the language's script (e.g. ham, har, pān, acār, ahē)
* 1: form not kept: its base word is not an entry (e.g. है -> हकै)

## Not covered by the engines

* 17: no ipa engine configured (e.g. हम, हर, पान, अचार, अहे, बोलल, सकल, सकल, अगुआ, सतीं)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
