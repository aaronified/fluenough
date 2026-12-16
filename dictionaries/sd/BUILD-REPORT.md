# Build report: Sindhi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Sindhi/kaikki.org-dictionary-Sindhi.jsonl`, 4483007 bytes, Last-Modified Fri, 30 Oct 2026 23:10:09 GMT, fetched 2026-12-16; 1835 lines read, 1617 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 7 sentences read, 7 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.0 s | 80.8 MB |
| convert | 0.1 s | 27.2 MB |
| link examples | 0.1 s | 24.3 MB |
| normalise | 0.0 s | 21.5 MB |
| validate entries | 0.0 s | 19.6 MB |
| build | 0.1 s | 24.9 MB |

## Counts

* Entries: 1622; forms rows: 955; search keys: 2910; English gloss words: 1765.
* From the converter: {'records_read': 2056, 'entries': 1622, 'form_rows_added_from_form_records': 5, 'form_records_already_in_table': 7, 'form_records_unresolved': 39, 'senses_bare_form_pointer': 0, 'other_script_entries': 1026, 'other_script_spellings': 1039, 'other_script_spellings_with_vowel_marks': 742}

## Size

* Pack: 108409 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 44334}.
* By part (bytes): {'e': 71344, 'NOTICE.md': 2722, 'manifest.json': 4298, 'g': 11944, 'i': 17773, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1622 | 100.0% |
| `p` | 1622 | 100.0% |
| `s` | 1622 | 100.0% |
| `g` | 92 | 5.7% |
| `fm` | 209 | 12.9% |
| `ex` | 3 | 0.2% |
| `ety` | 1083 | 66.8% |
| `rel` | 2 | 0.1% |
| senses with an example | 26 of 1903 | 1.4% |
| senses with tags | 496 of 1903 | 26.1% |
| senses with synonyms | 21 of 1903 | 1.1% |
| entries with any example (sense or Tatoeba) | 27 | 1.7% |

Examples: {'pairs_read': 7, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 7, 'pairs_linked_to_an_entry': 5, 'links_dropped_translation_does_not_say_the_gloss': 5, 'entries': 1622, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 3, 'entries_with_a_wiktionary_sense_example': 25, 'entries_with_any_example': 27, 'share_entries_with_any_example': 0.0166, 'entries_by_number_of_tatoeba_examples': {'1': 1, '2': 2}}

Links to words the pack lacks, dropped: 176.

## Skipped by the converter, by reason

* 1704: form dropped: not in the language's script (e.g. imāmu, zubāna, masjidi, salāmu, salāmu)
* 371: record dropped: headword not in the language's script (e.g. त, पर, को, को, नमस्ते)
* 39: form not kept: its base word is not an entry (e.g. جهاز -> هَوائِي جَهازُ, تندور -> تَنُورُ, هن -> هِي, هن -> هُو, هن -> هُوءَ)
* 3: record dropped: no usable sense (e.g. سهو, چوڙ, گديل)
* 2: sense dropped: no gloss (e.g. سهو, چوڙ)
* 1: sense dropped: tagged rare (e.g. گديل)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
