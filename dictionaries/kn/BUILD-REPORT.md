# Build report: Kannada dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Kannada/kaikki.org-dictionary-Kannada.jsonl`, 8974867 bytes, Last-Modified Fri, 30 Oct 2026 23:25:09 GMT, fetched 2026-12-16; 2747 lines read, 2449 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 312 sentences read, 299 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.1 s | 80.4 MB |
| convert | 0.5 s | 49.6 MB |
| link examples | 0.3 s | 46.6 MB |
| normalise | 0.4 s | 50.7 MB |
| validate entries | 0.1 s | 19.7 MB |
| build | 0.5 s | 52.3 MB |

## Counts

* Entries: 3599; forms rows: 21184; search keys: 23000; English gloss words: 4420.
* From the converter: {'records_read': 3751, 'entries': 3599, 'form_rows_added_from_form_records': 13, 'form_records_already_in_table': 49, 'form_records_unresolved': 7, 'senses_bare_form_pointer': 0}

## Size

* Pack: 460389 bytes in 9 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 99243}.
* By part (bytes): {'e': 323944, 'NOTICE.md': 3074, 'manifest.json': 8045, 'g': 33402, 'i': 91595, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 3599 | 100.0% |
| `p` | 3599 | 100.0% |
| `s` | 3599 | 100.0% |
| `g` | 233 | 6.5% |
| `ipa` | 3599 | 100.0% |
| `ph` | 3599 | 100.0% |
| `fm` | 1242 | 34.5% |
| `ex` | 99 | 2.8% |
| `ety` | 1814 | 50.4% |
| `rel` | 43 | 1.2% |
| senses with an example | 359 of 4770 | 7.5% |
| senses with tags | 1392 of 4770 | 29.2% |
| senses with synonyms | 444 of 4770 | 9.3% |
| entries with any example (sense or Tatoeba) | 391 | 10.9% |

Examples: {'pairs_read': 299, 'pairs_blocked': 1, 'pairs_blocked_by_reason': {"the word 'naanu'": 1}, 'pairs_in_length_range': 237, 'pairs_linked_to_an_entry': 110, 'links_dropped_translation_does_not_say_the_gloss': 325, 'entries': 3599, 'entries_sensitive_without_tatoeba': 3, 'entries_with_tatoeba_examples': 99, 'entries_with_a_wiktionary_sense_example': 319, 'entries_with_any_example': 391, 'share_entries_with_any_example': 0.1086, 'entries_by_number_of_tatoeba_examples': {'1': 72, '2': 15, '3': 12}}

Links to words the pack lacks, dropped: 364.

## Skipped by the converter, by reason

* 4722: form dropped: not in the language's script (e.g. nuḍi, no-table-tags, kn-decl-e-i-ai, nuḍi, nighaṇṭu)
* 92: form dropped: a template leak ({{ or }} in its text) (e.g. {{{3}}}ೆನು, {{{3}}}ೆ, {{{3}}}ೆ, {{{3}}}ಿ, {{{3}}}ನು ({{{3}}}nu))
* 51: sense dropped: tagged rare (e.g. ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಚಹಾ, ಓದುಗೆ)
* 39: record dropped: no usable sense (e.g. ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಖೂನಿ, ಕಡಲು)
* 32: form dropped: the source marked it with an error- tag (e.g. ಅದು, ಅದನ್ನು, ಅದರಿಂದ, ಅದಕ್ಕೆ, ಅದರ)
* 10: record dropped: headword not in the language's script (e.g. ೧, ೨, ೩, ೪, ೫)
* 7: sense dropped: tagged obsolete (e.g. ಖೂನಿ, ನೆತ್ತರು, ಹೊತ್ತು, ಇಸಮು, ಅಂಕುರ)
* 7: form not kept: its base word is not an entry (e.g. ಬಂಜು -> ಬಾ, ಬೈಂದು -> ಬಾ, ಬಂದಿದ್ದಾಳೆ -> ಬಾ, ಬರಲು -> ಬಾ, ಬಪ್ಪುಲೆ -> ಬಾ)
* 6: form dropped: a combining mark after a space (notation fragment) (e.g. ಸಲಹೆಗಾರ ್ತಿ, ಕಳ್ಳ ಿ, ಕನ್ನಡಿಗ ಿತಿ, ಕಳ್ಳ ಿ, ಹುಚ್ಚ ಿ)
* 4: sense dropped: tagged derogatory (e.g. ಕಪಿ, ಕತ್ತೆ, ರಂಡೆ, ಸುಲಭ)
* 2: sense dropped: tagged archaic (e.g. ಕಡಲು, ನಾಣ್ಯ)
* 2: example dropped: a blocked word, link or number (e.g. ಆತ್ಮಹತ್ಯೆ, ಮಾದರಿ)
* 1: sense dropped: tagged nonstandard (e.g. ಬಂಬು)
* 1: sense dropped: tagged misspelling (e.g. ಅಥವ)
* 1: sense dropped: tagged pejorative (e.g. ಗೂಬೆ)
* 1: sense dropped: tagged vulgar (e.g. ಶಾಟ)
* 1: gloss holds unparsed markup (e.g. ಅಂಗಂಬಡೆ)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
