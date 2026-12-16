# Build report: Khasi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/raw-wiktextract-data.jsonl.gz`, 269467 bytes, Last-Modified None, fetched 2026-12-16; 223 lines read, 213 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 2497 sentences read, 2420 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 10.7 s | 91.3 MB |
| convert | 0.0 s | 22.2 MB |
| link examples | 0.2 s | 26.5 MB |
| normalise | 0.0 s | 18.0 MB |
| validate entries | 0.0 s | 19.1 MB |
| build | 0.0 s | 19.8 MB |

## Counts

* Entries: 232; forms rows: 35; search keys: 249; English gloss words: 378.
* From the converter: {'records_read': 233, 'entries': 232, 'form_rows_added_from_form_records': 1, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 27885 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 18664}.
* By part (bytes): {'NOTICE.md': 2707, 'manifest.json': 2697, 'g': 2108, 'e': 18664, 'i': 1382, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 232 | 100.0% |
| `p` | 232 | 100.0% |
| `s` | 232 | 100.0% |
| `g` | 102 | 44.0% |
| `fm` | 32 | 13.8% |
| `ex` | 83 | 35.8% |
| `ety` | 125 | 53.9% |
| `rel` | 30 | 12.9% |
| senses with an example | 31 of 281 | 11.0% |
| senses with tags | 24 of 281 | 8.5% |
| senses with synonyms | 5 of 281 | 1.8% |
| entries with any example (sense or Tatoeba) | 96 | 41.4% |

Examples: {'pairs_read': 2420, 'pairs_blocked': 20, 'pairs_blocked_by_reason': {"the word 'butt'": 3, "the word 'fuck'": 3, "the word 'shit'": 3, "the word 'ass'": 2, "the word 'fuckin'": 2, "the word 'asshole'": 2, "the word 'strangled'": 1, "the word 'erection'": 1, "the word 'drowned'": 1, "the word 'naked'": 1, "the word 'slut'": 1}, 'pairs_in_length_range': 2136, 'pairs_linked_to_an_entry': 516, 'links_dropped_translation_does_not_say_the_gloss': 2148, 'entries': 232, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 83, 'entries_with_a_wiktionary_sense_example': 30, 'entries_with_any_example': 96, 'share_entries_with_any_example': 0.4138, 'entries_by_number_of_tatoeba_examples': {'1': 19, '2': 11, '3': 53}}

Links to words the pack lacks, dropped: 175.

## Skipped by the converter, by reason


## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
