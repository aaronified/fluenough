# Build report: Nepali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Nepali/kaikki.org-dictionary-Nepali.jsonl`, 18367971 bytes, Last-Modified Fri, 30 Oct 2026 22:54:31 GMT, fetched 2026-12-16; 2337 lines read, 2117 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 4506 sentences read, 3633 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.6 s | 84.1 MB |
| convert | 0.8 s | 57.5 MB |
| link examples | 0.8 s | 60.0 MB |
| normalise | 0.2 s | 52.9 MB |
| validate entries | 0.1 s | 19.7 MB |
| build | 0.5 s | 58.2 MB |

## Counts

* Entries: 2867; forms rows: 28144; search keys: 28051; English gloss words: 2986.
* From the converter: {'records_read': 3232, 'entries': 2867, 'form_rows_added_from_form_records': 121, 'form_records_already_in_table': 212, 'form_records_unresolved': 37, 'senses_bare_form_pointer': 0}

## Size

* Pack: 413193 bytes in 8 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 102921}.
* By part (bytes): {'e': 275536, 'NOTICE.md': 2722, 'manifest.json': 9144, 'g': 22542, 'i': 102921, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 2867 | 100.0% |
| `p` | 2867 | 100.0% |
| `s` | 2867 | 100.0% |
| `g` | 98 | 3.4% |
| `fm` | 679 | 23.7% |
| `ex` | 510 | 17.8% |
| `ety` | 938 | 32.7% |
| `rel` | 11 | 0.4% |
| senses with an example | 82 of 3565 | 2.3% |
| senses with tags | 1264 of 3565 | 35.5% |
| senses with synonyms | 163 of 3565 | 4.6% |
| entries with any example (sense or Tatoeba) | 555 | 19.4% |

Examples: {'pairs_read': 3633, 'pairs_blocked': 15, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 5, "the word 'आत्महत्या'": 2, "the word 'हरामी'": 1, "the word 'छक्का'": 1, "the word 'fuck'": 1, "the word 'shit'": 1, "the word 'h'": 1, "the word 'penis'": 1, "the word 'asshole'": 1, 'too many digits': 1}, 'pairs_in_length_range': 3477, 'pairs_linked_to_an_entry': 1968, 'links_dropped_translation_does_not_say_the_gloss': 6861, 'entries': 2867, 'entries_sensitive_without_tatoeba': 14, 'entries_with_tatoeba_examples': 510, 'entries_with_a_wiktionary_sense_example': 70, 'entries_with_any_example': 555, 'share_entries_with_any_example': 0.1936, 'entries_by_number_of_tatoeba_examples': {'1': 183, '2': 87, '3': 240}}

Links to words the pack lacks, dropped: 169.

## Skipped by the converter, by reason

* 53907: form dropped: the source marked it with an error- tag (e.g. खान्छु, kʰänt͡sʰu, खान्छौं, kʰänt͡sʰʌ̃ũ̯, खान्छस्)
* 17139: form dropped: not in the language's script (e.g. viśwa, ā, ū, no-table-tags, ne-decl-pron)
* 1517: form dropped: a combining mark after a space (notation fragment) (e.g. nʌ ͜ kʰälä, nʌ ͜ kʰäli, nʌ ͜ kʰälän, nʌ ͜ kʰänʌn, nʌ ͜ kʰälin, nʌ ͜ kʰänin, nʌ ͜ kʰäos)
* 37: form not kept: its base word is not an entry (e.g. नेपालको -> नेपाल, ला -> लाउनु, ला -> लाउनु, हब्शी -> हब्सी, मोमो -> मःमः)
* 20: record dropped: no usable sense (e.g. उ, रंडी, देसी, श्रीमान, लाडो)
* 15: sense dropped: tagged vulgar (e.g. भालू, घण्टा, लाडो, पुती, मुजी)
* 13: sense dropped: tagged derogatory (e.g. छक्का, छक्का, धोती, धोती, जाँठो)
* 11: sense dropped: tagged offensive (e.g. घण्टा, रंडी, देसी, देसी, मुजी)
* 2: sense dropped: tagged nonstandard (e.g. उ, श्रीमान)
* 2: sense tag removed: an error- tag (e.g. मर्मत गर्नु: error-lua-exec, मर्मत गर्नु: error-lua-exec)
* 1: example dropped: a blocked word, link or number (e.g. समलिङ्गी)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
