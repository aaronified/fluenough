# Build report: Hausa dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Hausa/kaikki.org-dictionary-Hausa.jsonl`, 2885445 bytes, Last-Modified Fri, 30 Oct 2026 23:25:22 GMT, fetched 2026-12-16; 2193 lines read, 1878 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 21850 sentences read, 20951 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.8 s | 95.1 MB |
| convert | 0.1 s | 28.6 MB |
| link examples | 2.8 s | 56.6 MB |
| normalise | 0.1 s | 25.0 MB |
| validate entries | 0.1 s | 20.5 MB |
| build | 0.2 s | 28.0 MB |

## Counts

* Entries: 1963; forms rows: 2234; search keys: 3898; English gloss words: 2811.
* From the converter: {'records_read': 2155, 'entries': 1963, 'form_rows_added_from_form_records': 24, 'form_records_already_in_table': 25, 'form_records_unresolved': 67, 'senses_bare_form_pointer': 3}

## Size

* Pack: 195359 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 78331}.
* By part (bytes): {'e': 149576, 'NOTICE.md': 2774, 'manifest.json': 3082, 'g': 19997, 'i': 19603, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1963 | 100.0% |
| `p` | 1963 | 100.0% |
| `s` | 1963 | 100.0% |
| `g` | 35 | 1.8% |
| `fm` | 1303 | 66.4% |
| `ex` | 580 | 29.5% |
| `ety` | 878 | 44.7% |
| `rel` | 11 | 0.6% |
| senses with an example | 8 of 2509 | 0.3% |
| senses with tags | 359 of 2509 | 14.3% |
| senses with synonyms | 96 of 2509 | 3.8% |
| entries with any example (sense or Tatoeba) | 582 | 29.6% |

Examples: {'pairs_read': 20951, 'pairs_blocked': 173, 'pairs_blocked_by_reason': {'too many digits': 29, "the phrase '\\\\bkashe\\\\w* (?:\\\\w+ ){0,2}(?:kansa|kanta|kanka|kanki|kaina|kanmu|kanku|kansu|ransa|ranta|raina|ransu)\\\\b'": 16, "the word 'bullshit'": 10, 'the phrase "\\\\bjima[\'ʼ’ ]?i"': 9, "the word 'torture'": 8, "the word 'shit'": 7, "the word 'karuwa'": 7, "the word 'fyade'": 6, "the word 'drowned'": 5, "the word 'karuwar'": 5, "the word 'luwadi'": 5, "the word 'nono'": 4, "the word 'shitty'": 4, "the word 'suicide'": 4, "the word 'virgin'": 4, "the word 'penis'": 3, "the word 'tsirara'": 3, "the word 'sexy'": 2, "the phrase '\\\\b[ƙk]on(?:e|a|ewa)\\\\w* (?:\\\\w+ ){0,2}(?:kansa|kanta|kanka|kanki|kaina|kanmu|kanku|kansu)\\\\b'": 2, 'an e-mail address or a link': 2, "the phrase '\\\\bscrew you\\\\b'": 2, "the word 'naked'": 2, "the word 'tortured'": 2, "the word 'sex'": 2, "the word 'luwaɗi'": 2}, 'pairs_in_length_range': 18267, 'pairs_linked_to_an_entry': 5370, 'links_dropped_translation_does_not_say_the_gloss': 37405, 'entries': 1963, 'entries_sensitive_without_tatoeba': 12, 'entries_with_tatoeba_examples': 580, 'entries_with_a_wiktionary_sense_example': 7, 'entries_with_any_example': 582, 'share_entries_with_any_example': 0.2965, 'entries_by_number_of_tatoeba_examples': {'1': 132, '2': 83, '3': 365}}

Links to words the pack lacks, dropped: 88.

## Skipped by the converter, by reason

* 67: form not kept: its base word is not an entry (e.g. sum -> gùm, manja -> manjò, fula -> hū̀lā, tim -> tîk, sau -> sàkā)
* 9: sense dropped: tagged obsolete (e.g. mula, jaka, dala, lawur, biya)
* 8: record dropped: no usable sense (e.g. kolo, mula, duri, lawur, ajuza)
* 4: form dropped: not in the language's script (e.g. کَفَا, کَفَا, رُومُو, تُنْتُو)
* 3: sense dropped: tagged derogatory (e.g. kolo, ajuza, kaɗo)
* 1: sense dropped: tagged vulgar (e.g. duri)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
