# Build report: Somali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Somali/kaikki.org-dictionary-Somali.jsonl`, 1699953 bytes, Last-Modified Fri, 30 Oct 2026 23:29:12 GMT, fetched 2026-12-04; 1136 lines read, 1040 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 164 sentences read, 87 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 10.6 s | 80.9 MB |
| convert | 0.1 s | 24.2 MB |
| link examples | 0.1 s | 23.4 MB |
| normalise | 0.0 s | 21.5 MB |
| validate entries | 0.0 s | 19.4 MB |
| build | 0.1 s | 23.4 MB |

## Counts

* Entries: 966; forms rows: 3347; search keys: 2693; English gloss words: 1080.
* From the converter: {'records_read': 1040, 'entries': 966, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 29, 'form_records_unresolved': 7}

## Size

* Pack: 72616 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 46084}.
* By part (bytes): {'NOTICE.md': 2271, 'manifest.json': 5761, 'g': 6855, 'e': 46084, 'i': 11317, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 966 | 100.0% |
| `p` | 966 | 100.0% |
| `s` | 966 | 100.0% |
| `g` | 198 | 20.5% |
| `fm` | 321 | 33.2% |
| `ex` | 11 | 1.1% |
| `ety` | 470 | 48.7% |
| `rel` | 6 | 0.6% |
| senses with an example | 23 of 1115 | 2.1% |
| senses with tags | 145 of 1115 | 13.0% |
| senses with synonyms | 27 of 1115 | 2.4% |
| entries with any example (sense or Tatoeba) | 32 | 3.3% |

Examples: {'pairs_read': 87, 'pairs_blocked': 2, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 2}, 'pairs_in_length_range': 67, 'pairs_linked_to_an_entry': 13, 'links_dropped_translation_does_not_say_the_gloss': 53, 'entries': 966, 'entries_sensitive_without_tatoeba': 2, 'entries_with_tatoeba_examples': 11, 'entries_with_a_wiktionary_sense_example': 22, 'entries_with_any_example': 32, 'share_entries_with_any_example': 0.0331, 'entries_by_number_of_tatoeba_examples': {'1': 9, '2': 1, '3': 1}}

Links to words the pack lacks, dropped: 23.

## Skipped by the converter, by reason

* 10: record dropped: headword not in the language's script (e.g. 𐒡, 𐒢, 𐒣, 𐒤, 𐒥)
* 7: form not kept: its base word is not an entry (e.g. PL -> Puntland, naago -> naág, miisas -> míis, JL -> Jubaland, ciyaarid -> ciyaar)
* 6: form dropped: not in the language's script (e.g. 𐒔𐒖𐒐, -, -, 𐒖𐒍𐒖𐒇, -)
* 5: record dropped: no usable sense (e.g. naya, nacas, doqon, gaaniye, washensi)
* 2: sense dropped: tagged vulgar (e.g. nacas, doqon)
* 1: sense dropped: tagged offensive (e.g. naya)
* 1: sense dropped: tagged rare (e.g. gaaniye)
* 1: sense dropped: tagged derogatory (e.g. washensi)

## Not covered by the engines

* 966: no ipa engine configured (e.g. kun, can, beer, is, war, ci, dar, been, was, wax)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
