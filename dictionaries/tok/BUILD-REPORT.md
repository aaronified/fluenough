# Build report: Toki Pona dictionary, version 2026-12-16

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/TokiPona/kaikki.org-dictionary-TokiPona.jsonl`, 0 bytes, Last-Modified None, fetched 2026-12-16; 0 lines read, 0 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 80603 sentences read, 39003 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 13.1 s | 100.0 MB |
| convert | 0.0 s | 21.4 MB |
| link examples | 7.7 s | 79.0 MB |
| normalise | 0.0 s | 18.9 MB |
| validate entries | 0.0 s | 19.1 MB |
| build | 0.0 s | 19.2 MB |

## Counts

* Entries: 168; forms rows: 0; search keys: 110; English gloss words: 367.
* From the converter: {'records_read': 168, 'entries': 168, 'form_rows_added_from_form_records': 0, 'form_records_already_in_table': 0, 'form_records_unresolved': 0, 'senses_bare_form_pointer': 0}

## Size

* Pack: 23571 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 15534}.
* By part (bytes): {'NOTICE.md': 2583, 'manifest.json': 2466, 'g': 2002, 'e': 15534, 'i': 655, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 168 | 100.0% |
| `p` | 168 | 100.0% |
| `s` | 168 | 100.0% |
| `ex` | 103 | 61.3% |
| senses with an example | 0 of 503 | 0.0% |
| senses with tags | 0 of 503 | 0.0% |
| senses with synonyms | 0 of 503 | 0.0% |
| entries with any example (sense or Tatoeba) | 103 | 61.3% |

Examples: {'pairs_read': 39003, 'pairs_blocked': 474, 'pairs_blocked_by_reason': {"the word 'sex'": 80, "the word 'tatoeba'": 72, "the word 'fuck'": 50, "the word 'shit'": 37, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 28, "the word 'fucked'": 22, "the word 'ass'": 13, "the word 'naked'": 10, "the word 'fucking'": 10, "the word 'penis'": 10, 'too many digits': 10, "the word 'sexual'": 8, "the word 'dick'": 8, "the word 'breasts'": 8, "the word 'sexy'": 7, "the word 'suicide'": 6, "the word 'drowned'": 5, "the word 'butt'": 5, "the word 'shitty'": 5, "the word 'anal'": 4, "the word 'asshole'": 4, "the word 'bullshit'": 4, "the word 'sluts'": 4, "the word 'pedophile'": 4, "the word 'cum'": 3}, 'pairs_in_length_range': 35898, 'pairs_linked_to_an_entry': 14866, 'links_dropped_translation_does_not_say_the_gloss': 119013, 'entries': 168, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 103, 'entries_with_a_wiktionary_sense_example': 0, 'entries_with_any_example': 103, 'share_entries_with_any_example': 0.6131, 'entries_by_number_of_tatoeba_examples': {'3': 103}}

Links to words the pack lacks, dropped: 0.

## Skipped by the converter, by reason


## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
