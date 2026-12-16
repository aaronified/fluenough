# Build report: Somali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Somali/kaikki.org-dictionary-Somali.jsonl`, 1699953 bytes, Last-Modified Fri, 30 Oct 2026 23:29:12 GMT, fetched 2026-12-16; 1136 lines read, 1040 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 164 sentences read, 87 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.4 s | 80.0 MB |
| convert | 0.1 s | 27.2 MB |
| link examples | 0.1 s | 23.7 MB |
| normalise | 0.0 s | 21.6 MB |
| validate entries | 0.0 s | 19.6 MB |
| build | 0.1 s | 23.9 MB |

## Counts

* Entries: 1456; forms rows: 2343; search keys: 2475; English gloss words: 1396.
* From the converter: {'records_read': 1530, 'entries': 1456, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 29, 'form_records_unresolved': 7, 'senses_bare_form_pointer': 4}

## Size

* Pack: 85769 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 36435}.
* By part (bytes): {'e': 54986, 'NOTICE.md': 2779, 'manifest.json': 6010, 'g': 9311, 'i': 12355, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1456 | 100.0% |
| `p` | 1456 | 100.0% |
| `s` | 1456 | 100.0% |
| `g` | 198 | 13.6% |
| `fm` | 321 | 22.0% |
| `ex` | 12 | 0.8% |
| `ety` | 470 | 32.3% |
| `rel` | 7 | 0.5% |
| senses with an example | 23 of 1613 | 1.4% |
| senses with tags | 550 of 1613 | 34.1% |
| senses with synonyms | 28 of 1613 | 1.7% |
| entries with any example (sense or Tatoeba) | 33 | 2.3% |

Examples: {'pairs_read': 87, 'pairs_blocked': 2, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 2}, 'pairs_in_length_range': 67, 'pairs_linked_to_an_entry': 13, 'links_dropped_translation_does_not_say_the_gloss': 59, 'entries': 1456, 'entries_sensitive_without_tatoeba': 3, 'entries_with_tatoeba_examples': 12, 'entries_with_a_wiktionary_sense_example': 22, 'entries_with_any_example': 33, 'share_entries_with_any_example': 0.0227, 'entries_by_number_of_tatoeba_examples': {'1': 10, '2': 2}}

Links to words the pack lacks, dropped: 20.

## Skipped by the converter, by reason

* 689: form dropped: the source marked it with an error- tag (e.g. beerta, beertii, beertan, beertaas, beerteer)
* 315: form dropped: a template leak ({{ or }} in its text) (e.g. {{{4}}}ayaa, {{{4}}}ayay, {{{4}}}aysay, {{{4}}}ayaa, {{{4}}}ayay)
* 10: record dropped: headword not in the language's script (e.g. 𐒡, 𐒢, 𐒣, 𐒤, 𐒥)
* 7: form not kept: its base word is not an entry (e.g. PL -> Puntland, naago -> naág, miisas -> míis, JL -> Jubaland, ciyaarid -> ciyaar)
* 6: form dropped: not in the language's script (e.g. 𐒔𐒖𐒐, -, -, 𐒖𐒍𐒖𐒇, -)
* 5: record dropped: no usable sense (e.g. naya, nacas, doqon, gaaniye, washensi)
* 2: sense dropped: tagged vulgar (e.g. nacas, doqon)
* 1: sense dropped: tagged offensive (e.g. naya)
* 1: sense dropped: tagged rare (e.g. gaaniye)
* 1: sense dropped: tagged derogatory (e.g. washensi)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
