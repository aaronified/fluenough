# Build report: Pashto dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Pashto/kaikki.org-dictionary-Pashto.jsonl`, 4352793 bytes, Last-Modified Fri, 30 Oct 2026 23:09:04 GMT, fetched 2026-12-16; 1646 lines read, 1462 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 66 sentences read, 38 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.8 s | 80.8 MB |
| convert | 0.4 s | 39.4 MB |
| link examples | 0.2 s | 35.7 MB |
| normalise | 0.1 s | 32.1 MB |
| validate entries | 0.1 s | 19.7 MB |
| build | 0.2 s | 36.3 MB |

## Counts

* Entries: 4401; forms rows: 7766; search keys: 8761; English gloss words: 3383.
* From the converter: {'records_read': 4504, 'entries': 4401, 'form_rows_added_from_form_records': 9, 'form_records_already_in_table': 56, 'form_records_unresolved': 3, 'senses_bare_form_pointer': 2}

## Size

* Pack: 242591 bytes in 10 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 44724}.
* By part (bytes): {'e': 152985, 'NOTICE.md': 2722, 'manifest.json': 14691, 'g': 27141, 'i': 44724, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 4401 | 100.0% |
| `p` | 4401 | 100.0% |
| `s` | 4401 | 100.0% |
| `g` | 845 | 19.2% |
| `fm` | 675 | 15.3% |
| `ex` | 18 | 0.4% |
| `ety` | 610 | 13.9% |
| `rel` | 44 | 1.0% |
| senses with an example | 11 of 5269 | 0.2% |
| senses with tags | 2822 of 5269 | 53.6% |
| senses with synonyms | 105 of 5269 | 2.0% |
| entries with any example (sense or Tatoeba) | 29 | 0.7% |

Examples: {'pairs_read': 38, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 33, 'pairs_linked_to_an_entry': 15, 'links_dropped_translation_does_not_say_the_gloss': 99, 'entries': 4401, 'entries_sensitive_without_tatoeba': 13, 'entries_with_tatoeba_examples': 18, 'entries_with_a_wiktionary_sense_example': 11, 'entries_with_any_example': 29, 'share_entries_with_any_example': 0.0066, 'entries_by_number_of_tatoeba_examples': {'1': 16, '2': 2}}

Links to words the pack lacks, dropped: 96.

## Skipped by the converter, by reason

* 7174: form dropped: not in the language's script (e.g. emām, islā́m, čirā́ǧ, anā́, no-table-tags)
* 177: form dropped: the source marked it with an error- tag (e.g. دوسته, دوستانو, کوره, کورونو, لېونئ)
* 19: record dropped: no usable sense (e.g. قاموس, جهاز, پلو, روش, هدف)
* 9: sense dropped: tagged obsolete (e.g. قاموس, جهاز, بازو, روش, روش)
* 6: sense dropped: tagged dialectal (e.g. هڅکه, هڅکه, هڅکه, زامبه, اغستل)
* 3: sense dropped: tagged wazirwola (e.g. مېلوه, مېلوه, ميېر)
* 3: form not kept: its base word is not an entry (e.g. جنکۍ -> جنۍ, ویښتۀ -> ویښتۀ, مرګری -> مرګرې)
* 2: sense dropped: no gloss (e.g. پلو, شهود)
* 2: sense dropped: tagged rare (e.g. دارو, پتخ)
* 2: sense dropped: tagged vulgar (e.g. غيڼ, کونه)
* 2: sense dropped: tagged derogatory (e.g. رنډۍ, رنډۍ)
* 1: record dropped: headword not in the language's script (e.g. ۶)
* 1: example dropped: a blocked word, link or number (e.g. ښه)
* 1: sense dropped: tagged archaic (e.g. جګړن)
* 1: sense dropped: tagged misspelling (e.g. ولسولي)
* 1: sense dropped: tagged offensive (e.g. زهر)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
