# Build report: Pashto dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Pashto/kaikki.org-dictionary-Pashto.jsonl`, 4352793 bytes, Last-Modified Fri, 30 Oct 2026 23:09:04 GMT, fetched 2026-12-04; 1646 lines read, 1462 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 66 sentences read, 38 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.1 s | 86.3 MB |
| convert | 0.2 s | 29.7 MB |
| link examples | 0.1 s | 29.9 MB |
| normalise | 0.1 s | 26.5 MB |
| validate entries | 0.0 s | 19.5 MB |
| build | 0.1 s | 29.1 MB |

## Counts

* Entries: 1361; forms rows: 7902; search keys: 5813; English gloss words: 1927.
* From the converter: {'records_read': 1462, 'entries': 1361, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 56, 'form_records_unresolved': 3}

## Size

* Pack: 137854 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 61744}.
* By part (bytes): {'e': 82574, 'NOTICE.md': 2421, 'manifest.json': 15079, 'g': 12532, 'i': 24920, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1361 | 100.0% |
| `p` | 1361 | 100.0% |
| `s` | 1361 | 100.0% |
| `g` | 847 | 62.2% |
| `fm` | 677 | 49.7% |
| `ex` | 13 | 1.0% |
| `ety` | 610 | 44.8% |
| `rel` | 41 | 3.0% |
| senses with an example | 12 of 1847 | 0.6% |
| senses with tags | 171 of 1847 | 9.3% |
| senses with synonyms | 91 of 1847 | 4.9% |
| entries with any example (sense or Tatoeba) | 25 | 1.8% |

Examples: {'pairs_read': 38, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 33, 'pairs_linked_to_an_entry': 11, 'links_dropped_translation_does_not_say_the_gloss': 83, 'entries': 1361, 'entries_sensitive_without_tatoeba': 11, 'entries_with_tatoeba_examples': 13, 'entries_with_a_wiktionary_sense_example': 12, 'entries_with_any_example': 25, 'share_entries_with_any_example': 0.0184, 'entries_by_number_of_tatoeba_examples': {'1': 12, '2': 1}}

Links to words the pack lacks, dropped: 116.

## Skipped by the converter, by reason

* 7278: form dropped: not in the language's script (e.g. emām, islā́m, čirā́ǧ, anā́, no-table-tags)
* 17: record dropped: no usable sense (e.g. قاموس, جهاز, پلو, روش, هدف)
* 9: sense dropped: tagged obsolete (e.g. قاموس, جهاز, بازو, روش, روش)
* 6: sense dropped: tagged dialectal (e.g. هڅکه, هڅکه, هڅکه, زامبه, اغستل)
* 3: form not kept: its base word is not an entry (e.g. جنکۍ -> جنۍ, ویښتۀ -> ویښتۀ, مرګری -> مرګرې)
* 2: sense dropped: no gloss (e.g. پلو, شهود)
* 2: sense dropped: tagged rare (e.g. دارو, پتخ)
* 2: sense dropped: tagged vulgar (e.g. غيڼ, کونه)
* 2: sense dropped: tagged derogatory (e.g. رنډۍ, رنډۍ)
* 1: record dropped: headword not in the language's script (e.g. ۶)
* 1: sense dropped: tagged archaic (e.g. جګړن)
* 1: sense dropped: tagged misspelling (e.g. ولسولي)

## Not covered by the engines

* 1361: no ipa engine configured (e.g. امام, اسلام, چراغ, انا, من, يوم, بحر, آواز, نه, چتر)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
