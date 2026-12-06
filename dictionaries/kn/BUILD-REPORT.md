# Build report: Kannada dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Kannada/kaikki.org-dictionary-Kannada.jsonl`, 8974867 bytes, Last-Modified None, fetched 2026-12-04; 2747 lines read, 2449 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 312 sentences read, 299 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 9.1 s | 93.8 MB |
| convert | 0.5 s | 44.4 MB |
| link examples | 0.3 s | 43.6 MB |
| normalise | 0.4 s | 47.4 MB |
| validate entries | 0.1 s | 19.2 MB |
| build | 0.5 s | 48.5 MB |

## Counts

* Entries: 2298; forms rows: 21286; search keys: 21783; English gloss words: 3587.
* From the converter: {'records_read': 2449, 'entries': 2298, 'form_rows_added_from_form_records': 13, 'form_records_already_in_table': 49, 'form_records_unresolved': 7}

## Size

* Pack: 382947 bytes in 8 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 121186}.
* By part (bytes): {'e': 267929, 'NOTICE.md': 2382, 'manifest.json': 7434, 'g': 25847, 'i': 79026, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 2298 | 100.0% |
| `p` | 2298 | 100.0% |
| `s` | 2298 | 100.0% |
| `g` | 233 | 10.1% |
| `ipa` | 2298 | 100.0% |
| `ph` | 2298 | 100.0% |
| `fm` | 1243 | 54.1% |
| `ex` | 91 | 4.0% |
| `ety` | 1814 | 78.9% |
| `rel` | 42 | 1.8% |
| senses with an example | 359 of 3437 | 10.4% |
| senses with tags | 341 of 3437 | 9.9% |
| senses with synonyms | 424 of 3437 | 12.3% |
| entries with any example (sense or Tatoeba) | 383 | 16.7% |

Examples: {'pairs_read': 299, 'pairs_blocked': 1, 'pairs_blocked_by_reason': {"the word 'naanu'": 1}, 'pairs_in_length_range': 237, 'pairs_linked_to_an_entry': 103, 'links_dropped_translation_does_not_say_the_gloss': 305, 'entries': 2298, 'entries_sensitive_without_tatoeba': 3, 'entries_with_tatoeba_examples': 91, 'entries_with_a_wiktionary_sense_example': 319, 'entries_with_any_example': 383, 'share_entries_with_any_example': 0.1667, 'entries_by_number_of_tatoeba_examples': {'1': 65, '2': 14, '3': 12}}

Links to words the pack lacks, dropped: 395.

## Skipped by the converter, by reason

* 4786: form dropped: not in the language's script (e.g. nuḍi, no-table-tags, kn-decl-e-i-ai, nuḍi, nighaṇṭu)
* 51: sense dropped: tagged rare (e.g. ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಚಹಾ, ಓದುಗೆ)
* 38: record dropped: no usable sense (e.g. ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಖೂನಿ, ಕಡಲು)
* 10: record dropped: headword not in the language's script (e.g. ೧, ೨, ೩, ೪, ೫)
* 7: sense dropped: tagged obsolete (e.g. ಖೂನಿ, ನೆತ್ತರು, ಹೊತ್ತು, ಇಸಮು, ಅಂಕುರ)
* 7: form not kept: its base word is not an entry (e.g. ಬಂಜು -> ಬಾ, ಬೈಂದು -> ಬಾ, ಬಂದಿದ್ದಾಳೆ -> ಬಾ, ಬರಲು -> ಬಾ, ಬಪ್ಪುಲೆ -> ಬಾ)
* 4: sense dropped: tagged derogatory (e.g. ಕಪಿ, ಕತ್ತೆ, ರಂಡೆ, ಸುಲಭ)
* 2: sense dropped: tagged archaic (e.g. ಕಡಲು, ನಾಣ್ಯ)
* 2: example dropped: a blocked word, link or number (e.g. ಆತ್ಮಹತ್ಯೆ, ಮಾದರಿ)
* 1: sense dropped: tagged nonstandard (e.g. ಬಂಬು)
* 1: sense dropped: tagged misspelling (e.g. ಅಥವ)
* 1: sense dropped: tagged pejorative (e.g. ಗೂಬೆ)
* 1: sense dropped: tagged vulgar (e.g. ಶಾಟ)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
