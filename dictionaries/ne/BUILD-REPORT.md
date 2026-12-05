# Build report: Nepali dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Nepali/kaikki.org-dictionary-Nepali.jsonl`, 18367971 bytes, Last-Modified None, fetched 2026-12-04; 2337 lines read, 2117 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 4506 sentences read, 3633 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 10.4 s | 82.1 MB |
| convert | 0.9 s | 81.9 MB |
| link examples | 1.2 s | 87.3 MB |
| normalise | 0.5 s | 79.6 MB |
| validate entries | 0.2 s | 19.6 MB |
| build | 0.9 s | 84.0 MB |

## Counts

* Entries: 1753; forms rows: 55601; search keys: 52784; English gloss words: 2272.
* From the converter: {'records_read': 2117, 'entries': 1753, 'form_rows_added_from_form_records': 98, 'form_records_already_in_table': 234, 'form_records_unresolved': 38}

## Size

* Pack: 543438 bytes in 8 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 204981}.
* By part (bytes): {'e': 345819, 'i': 167600, 'NOTICE.md': 2271, 'manifest.json': 10986, 'g': 16434, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1753 | 100.0% |
| `p` | 1753 | 100.0% |
| `s` | 1753 | 100.0% |
| `g` | 98 | 5.6% |
| `fm` | 678 | 38.7% |
| `ex` | 431 | 24.6% |
| `ety` | 938 | 53.5% |
| `rel` | 10 | 0.6% |
| senses with an example | 82 of 2418 | 3.4% |
| senses with tags | 347 of 2418 | 14.4% |
| senses with synonyms | 155 of 2418 | 6.4% |
| entries with any example (sense or Tatoeba) | 476 | 27.2% |

Examples: {'pairs_read': 3633, 'pairs_blocked': 15, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 5, "the word 'आत्महत्या'": 2, "the word 'हरामी'": 1, "the word 'छक्का'": 1, "the word 'fuck'": 1, "the word 'shit'": 1, "the word 'h'": 1, "the word 'penis'": 1, "the word 'asshole'": 1, 'too many digits': 1}, 'pairs_in_length_range': 3477, 'pairs_linked_to_an_entry': 1981, 'links_dropped_translation_does_not_say_the_gloss': 6893, 'entries': 1753, 'entries_sensitive_without_tatoeba': 12, 'entries_with_tatoeba_examples': 431, 'entries_with_a_wiktionary_sense_example': 70, 'entries_with_any_example': 476, 'share_entries_with_any_example': 0.2715, 'entries_by_number_of_tatoeba_examples': {'1': 138, '2': 68, '3': 225}}

Links to words the pack lacks, dropped: 185.

## Skipped by the converter, by reason

* 44713: form dropped: not in the language's script (e.g. viśwa, ā, ū, no-table-tags, ne-decl-pron)
* 38: form not kept: its base word is not an entry (e.g. सांझ -> साँझ, नेपालको -> नेपाल, ला -> लाउनु, ला -> लाउनु, हब्शी -> हब्सी)
* 19: record dropped: no usable sense (e.g. उ, रंडी, देसी, श्रीमान, लाडो)
* 15: sense dropped: tagged vulgar (e.g. भालू, घण्टा, लाडो, पुती, मुजी)
* 13: sense dropped: tagged derogatory (e.g. छक्का, छक्का, धोती, धोती, जाँठो)
* 9: sense dropped: tagged offensive (e.g. घण्टा, रंडी, देसी, देसी, मुजी)
* 2: sense dropped: tagged nonstandard (e.g. उ, श्रीमान)
* 1: example dropped: a blocked word, link or number (e.g. समलिङ्गी)

## Not covered by the engines

* 1753: no ipa engine configured (e.g. विश्व, आ, ऊ, ए, छ, छ, त, म, नाम, समुद्र)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
