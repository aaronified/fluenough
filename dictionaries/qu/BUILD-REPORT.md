# Build report: Quechua dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Quechua/kaikki.org-dictionary-Quechua.jsonl`, 31990312 bytes, Last-Modified Fri, 30 Oct 2026 23:29:52 GMT, fetched 2026-12-16; 2861 lines read, 2667 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 644 sentences read, 529 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.8 s | 91.2 MB |
| convert | 4.3 s | 194.1 MB |
| link examples | 2.8 s | 233.4 MB |
| normalise | 1.0 s | 184.2 MB |
| validate entries | 0.2 s | 20.1 MB |
| build | 3.5 s | 256.8 MB |

## Counts

* Entries: 2894; forms rows: 287479; search keys: 278579; English gloss words: 3599.
* From the converter: {'records_read': 3330, 'entries': 2894, 'form_rows_added_from_form_records': 34, 'form_records_already_in_table': 373, 'form_records_unresolved': 41, 'senses_bare_form_pointer': 2}

## Size

* Pack: 1701996 bytes in 14 files; largest file {'name': 'e0001.jsonl.gz', 'bytes': 371412}.
* By part (bytes): {'e': 981023, 'i': 683144, 'NOTICE.md': 2784, 'manifest.json': 6712, 'g': 28004, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 2894 | 100.0% |
| `p` | 2894 | 100.0% |
| `s` | 2894 | 100.0% |
| `g` | 4 | 0.1% |
| `fm` | 1810 | 62.5% |
| `ex` | 71 | 2.5% |
| `ety` | 421 | 14.5% |
| `rel` | 275 | 9.5% |
| senses with an example | 26 of 3927 | 0.7% |
| senses with tags | 1737 of 3927 | 44.2% |
| senses with synonyms | 64 of 3927 | 1.6% |
| entries with any example (sense or Tatoeba) | 92 | 3.2% |

Examples: {'pairs_read': 529, 'pairs_blocked': 2, 'pairs_blocked_by_reason': {"the word 'shits'": 1, "the word 'virgin'": 1}, 'pairs_in_length_range': 326, 'pairs_linked_to_an_entry': 126, 'links_dropped_translation_does_not_say_the_gloss': 209, 'entries': 2894, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 71, 'entries_with_a_wiktionary_sense_example': 24, 'entries_with_any_example': 92, 'share_entries_with_any_example': 0.0318, 'entries_by_number_of_tatoeba_examples': {'1': 44, '2': 9, '3': 18}}

Links to words the pack lacks, dropped: 171.

## Skipped by the converter, by reason

* 41: form not kept: its base word is not an entry (e.g. nin -> niy, inka -> royal blood, ukuta -> uku, ch'akichikuy -> ch'akichiy to dry oneself, armakuy -> armay to bathe)
* 8: sense dropped: tagged archaic (e.g. anti, anti, anti, apu, yaya)
* 1: record dropped: no usable sense (e.g. qulla)
* 1: sense tag removed: an error- tag (e.g. juk'ucha: error-unknown-tag)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
