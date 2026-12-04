# Build report: Classical Sanskrit dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Sanskrit/kaikki.org-dictionary-Sanskrit.jsonl`, 147956911 bytes, Last-Modified Fri, 30 Oct 2026 23:16:04 GMT, fetched 2026-12-04; 15065 lines read, 13783 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 167 sentences read, 134 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 20.9 s | 80.7 MB |
| convert | 6.0 s | 333.9 MB |
| link examples | 3.8 s | 319.4 MB |
| normalise | 2.7 s | 320.4 MB |
| validate entries | 0.6 s | 20.6 MB |
| build | 5.6 s | 312.6 MB |

## Counts

* Entries: 10255; forms rows: 357635; search keys: 204816; English gloss words: 11536.
* From the converter: {'records_read': 13783, 'entries': 10255, 'form_rows_added_from_form_records': 725, 'form_records_already_in_table': 1109, 'form_records_unresolved': 552}

## Size

* Pack: 3380782 bytes in 21 files; largest file {'name': 'e0007.jsonl.gz', 'bytes': 259055}.
* By part (bytes): {'e': 2465102, 'i': 735076, 'NOTICE.md': 2409, 'manifest.json': 19233, 'g': 158622, 'LICENSE.txt': 340}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 10255 | 100.0% |
| `p` | 10255 | 100.0% |
| `s` | 10255 | 100.0% |
| `g` | 84 | 0.8% |
| `ipa` | 10234 | 99.8% |
| `fm` | 8496 | 82.8% |
| `ex` | 32 | 0.3% |
| `ety` | 9255 | 90.2% |
| `rel` | 832 | 8.1% |
| senses with an example | 288 of 25439 | 1.1% |
| senses with tags | 6263 of 25439 | 24.6% |
| senses with synonyms | 616 of 25439 | 2.4% |
| entries with any example (sense or Tatoeba) | 258 | 2.5% |

Examples: {'pairs_read': 134, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 53, 'pairs_linked_to_an_entry': 33, 'links_dropped_translation_does_not_say_the_gloss': 55, 'entries': 10255, 'entries_sensitive_without_tatoeba': 13, 'entries_with_tatoeba_examples': 32, 'entries_with_a_wiktionary_sense_example': 230, 'entries_with_any_example': 258, 'share_entries_with_any_example': 0.0252, 'entries_by_number_of_tatoeba_examples': {'1': 24, '2': 7, '3': 1}}

Links to words the pack lacks, dropped: 5879.

## Skipped by the converter, by reason

* 71805: form dropped: not in the language's script (e.g. विश्व  stem, víśva, no-table-tags, sa-decl-adj-mfn, a-stem)
* 552: form not kept: its base word is not an entry (e.g. त -> ते, अस्मद् -> अ॒स्म, युष्मद् -> यु॒ष्म, राजा -> राज॑न्, पिता -> पि॒तृ)
* 533: record dropped: headword not in the language's script (e.g. ભારત, ભારત, คุณ, ភូមិ, ពុទ្ធ)
* 43: record dropped: no usable sense (e.g. गर्भावस्था, पद, बुध्न, शत, श्रीणति)
* 40: sense dropped: tagged rare (e.g. पद, पद, पद, पद, पद)
* 24: sense dropped: no gloss (e.g. गर्भावस्था, प्रतिनिधित्व, स्वर्णकार, हीर, कत्थति)
* 8: sense dropped: tagged misspelling (e.g. बुध्न, श्रीणति, धारित, छत्रक, छत्रक)
* 5: sense dropped: tagged derogatory (e.g. म्लेच्छ, म्लेच्छ, पुद्गल, शिश्नदेव, शिश्नदेव)
* 4: sense dropped: tagged archaic (e.g. सृष्टि, सृष्टि, खण्ड, रिख्)
* 3: example dropped: a blocked word, link or number (e.g. यभति, समर्थ, भी)
* 2: sense dropped: tagged vulgar (e.g. कुक्कुर, सर्दिगृदि)

## Not covered by the engines

* 21: engine error: CannotRead (e.g. ईळ्, मीळ्ह, दूळभ, रेळ्हि, नीळ, वोळ्हृ, गूळ्ह, दृळ्ह, पुरोळाश्, क्रीळति)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
