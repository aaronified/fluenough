# Build report: Odia dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Odia/kaikki.org-dictionary-Odia.jsonl`, 4610166 bytes, Last-Modified Fri, 30 Oct 2026 23:10:52 GMT, fetched 2026-12-04; 2284 lines read, 2007 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 405 sentences read, 367 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.2 s | 80.8 MB |
| convert | 0.1 s | 26.2 MB |
| link examples | 0.1 s | 24.3 MB |
| normalise | 0.1 s | 22.1 MB |
| validate entries | 0.1 s | 19.4 MB |
| build | 0.2 s | 26.2 MB |

## Counts

* Entries: 1960; forms rows: 119; search keys: 1943; English gloss words: 3028.
* From the converter: {'records_read': 2007, 'entries': 1960, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 13, 'form_records_unresolved': 1}

## Size

* Pack: 135314 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 48722}.
* By part (bytes): {'e': 95220, 'NOTICE.md': 2325, 'manifest.json': 3252, 'g': 21479, 'i': 12712, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1960 | 100.0% |
| `p` | 1960 | 100.0% |
| `s` | 1960 | 100.0% |
| `g` | 19 | 1.0% |
| `fm` | 85 | 4.3% |
| `ex` | 23 | 1.2% |
| `ety` | 1702 | 86.8% |
| `rel` | 19 | 1.0% |
| senses with an example | 28 of 4524 | 0.6% |
| senses with tags | 307 of 4524 | 6.8% |
| senses with synonyms | 200 of 4524 | 4.4% |
| entries with any example (sense or Tatoeba) | 48 | 2.4% |

Examples: {'pairs_read': 367, 'pairs_blocked': 3, 'pairs_blocked_by_reason': {"the phrase 'ବଞ୍ଚିବାକୁ ଚାହୁଁ'": 1, "the word 'shit'": 1, "the word 'bullshit'": 1}, 'pairs_in_length_range': 78, 'pairs_linked_to_an_entry': 19, 'links_dropped_translation_does_not_say_the_gloss': 79, 'entries': 1960, 'entries_sensitive_without_tatoeba': 6, 'entries_with_tatoeba_examples': 23, 'entries_with_a_wiktionary_sense_example': 25, 'entries_with_any_example': 48, 'share_entries_with_any_example': 0.0245, 'entries_by_number_of_tatoeba_examples': {'1': 20, '2': 3}}

Links to words the pack lacks, dropped: 378.

## Skipped by the converter, by reason

* 1972: form dropped: not in the language's script (e.g. bhāṣā, hāta, kāna, ḍālamā, auṣadha)
* 16: record dropped: headword not in the language's script (e.g. ୧, ୨, ୩, ୪, ୫)
* 1: sense dropped: tagged rare (e.g. ଗୋଟା)
* 1: record dropped: no usable sense (e.g. ଗୋଟା)
* 1: form not kept: its base word is not an entry (e.g. ମୋଟର -> ମଟର)

## Not covered by the engines

* 1960: no ipa engine configured (e.g. ଭାଷା, ହାତ, କାନ, ଡାଲମା, ଔଷଧ, ଘର, ଜହ୍ନ, ଅମ୍ଳଜାନ, ଅଙ୍ଗାରକ, ମୁଁ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
