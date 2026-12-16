# Build report: Odia dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Odia/kaikki.org-dictionary-Odia.jsonl`, 4610166 bytes, Last-Modified Fri, 30 Oct 2026 23:10:52 GMT, fetched 2026-12-16; 2284 lines read, 2007 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 405 sentences read, 367 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.5 s | 81.0 MB |
| convert | 0.2 s | 30.0 MB |
| link examples | 0.1 s | 26.3 MB |
| normalise | 0.1 s | 23.8 MB |
| validate entries | 0.0 s | 19.6 MB |
| build | 0.1 s | 27.7 MB |

## Counts

* Entries: 2646; forms rows: 119; search keys: 2623; English gloss words: 3444.
* From the converter: {'records_read': 2694, 'entries': 2646, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 13, 'form_records_unresolved': 1, 'senses_bare_form_pointer': 0}

## Size

* Pack: 164814 bytes in 8 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 43990}.
* By part (bytes): {'e': 114650, 'NOTICE.md': 2712, 'manifest.json': 3838, 'g': 25272, 'i': 18016, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 2646 | 100.0% |
| `p` | 2646 | 100.0% |
| `s` | 2646 | 100.0% |
| `g` | 19 | 0.7% |
| `fm` | 85 | 3.2% |
| `ex` | 26 | 1.0% |
| `ety` | 1702 | 64.3% |
| `rel` | 19 | 0.7% |
| senses with an example | 28 of 5237 | 0.5% |
| senses with tags | 902 of 5237 | 17.2% |
| senses with synonyms | 216 of 5237 | 4.1% |
| entries with any example (sense or Tatoeba) | 51 | 1.9% |

Examples: {'pairs_read': 367, 'pairs_blocked': 4, 'pairs_blocked_by_reason': {"the phrase 'ବଞ୍ଚିବାକୁ ଚାହୁଁ'": 1, "the word 'bastard'": 1, "the word 'shit'": 1, "the word 'bullshit'": 1}, 'pairs_in_length_range': 78, 'pairs_linked_to_an_entry': 21, 'links_dropped_translation_does_not_say_the_gloss': 86, 'entries': 2646, 'entries_sensitive_without_tatoeba': 7, 'entries_with_tatoeba_examples': 26, 'entries_with_a_wiktionary_sense_example': 25, 'entries_with_any_example': 51, 'share_entries_with_any_example': 0.0193, 'entries_by_number_of_tatoeba_examples': {'1': 23, '2': 3}}

Links to words the pack lacks, dropped: 359.

## Skipped by the converter, by reason

* 1972: form dropped: not in the language's script (e.g. bhāṣā, hāta, kāna, ḍālamā, auṣadha)
* 16: record dropped: headword not in the language's script (e.g. ୧, ୨, ୩, ୪, ୫)
* 2: record dropped: no usable sense (e.g. ଗୋଟା, ବିଷ)
* 1: sense dropped: tagged rare (e.g. ଗୋଟା)
* 1: sense dropped: tagged offensive (e.g. ବିଷ)
* 1: form not kept: its base word is not an entry (e.g. ମୋଟର -> ମଟର)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
