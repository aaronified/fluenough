# Build report: Punjabi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Punjabi/kaikki.org-dictionary-Punjabi.jsonl`, 38069877 bytes, Last-Modified Fri, 30 Oct 2026 23:24:20 GMT, fetched 2026-12-04; 10749 lines read, 9991 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 217 sentences read, 99 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 13.0 s | 80.8 MB |
| convert | 1.4 s | 107.9 MB |
| link examples | 0.7 s | 104.3 MB |
| normalise | 0.6 s | 101.3 MB |
| validate entries | 0.3 s | 20.1 MB |
| build | 1.2 s | 96.2 MB |

## Counts

* Entries: 5303; forms rows: 60707; search keys: 44413; English gloss words: 8263.
* From the converter: {'records_read': 9991, 'entries': 5303, 'form_rows_added_from_form_records': 209, 'form_records_already_in_table': 1769, 'form_records_unresolved': 72, 'other_script_entries': 3930, 'other_script_spellings': 3960, 'other_script_spellings_with_vowel_marks': 1090}

## Size

* Pack: 869389 bytes in 12 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 157702}.
* By part (bytes): {'e': 607312, 'i': 174533, 'NOTICE.md': 2275, 'manifest.json': 14781, 'g': 70159, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 5303 | 100.0% |
| `p` | 5303 | 100.0% |
| `s` | 5303 | 100.0% |
| `g` | 3572 | 67.4% |
| `fm` | 2733 | 51.5% |
| `ex` | 67 | 1.3% |
| `ety` | 3861 | 72.8% |
| `rel` | 494 | 9.3% |
| senses with an example | 491 of 8460 | 5.8% |
| senses with tags | 1616 of 8460 | 19.1% |
| senses with synonyms | 886 of 8460 | 10.5% |
| entries with any example (sense or Tatoeba) | 446 | 8.4% |

Examples: {'pairs_read': 99, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 89, 'pairs_linked_to_an_entry': 56, 'links_dropped_translation_does_not_say_the_gloss': 282, 'entries': 5303, 'entries_sensitive_without_tatoeba': 21, 'entries_with_tatoeba_examples': 67, 'entries_with_a_wiktionary_sense_example': 395, 'entries_with_any_example': 446, 'share_entries_with_any_example': 0.0841, 'entries_by_number_of_tatoeba_examples': {'1': 55, '2': 7, '3': 5}}

Links to words the pack lacks, dropped: 2045.

## Skipped by the converter, by reason

* 15933: form dropped: not in the language's script (e.g. pañjābī, haivān, chall, no-table-tags, l)
* 3359: record dropped: headword not in the language's script (e.g. آیا, امام, زبان, پانی, حسن)
* 72: form not kept: its base word is not an entry (e.g. ਨੇ -> ਹਨ, ਉਨ੍ਹਾਂ -> ਉਹਨਾਂ, ਸਾਡੀ -> ਸਾਡਾ, ਸਾਡੀ -> ਸਾਡਾ, ਜੇ -> ਹੋ)
* 53: record dropped: no usable sense (e.g. ਰੱਬ, ਅੱਛਾ, ਅੱਛਾ, ਸਹੀ, ਜੀ ਆਇਆ ਨੂੰ)
* 37: sense dropped: tagged rare (e.g. ਸਹੀ, ਅਗਰ, ਕਾਲ, ਹਿਮਾਇਤ, ਹਿਮਾਇਤ)
* 33: sense dropped: tagged derogatory (e.g. ਕੁੱਤਾ, ਖੋਤਾ, ਨਿਕੱਮਾ, ਡੰਗਰ, ਹਬਸ਼ੀ)
* 14: sense dropped: tagged archaic (e.g. ਅੱਛਾ, ਅੱਛਾ, ਅੱਛਾ, ਅੱਛਾ, ਅੱਛਾ)
* 7: sense dropped: tagged obsolete (e.g. ਕਾਹਵਾ, ਦਾਰੂ, ਸ਼ਾਹ, ਸਿਆਪਾ, ਕਲਮਘੜਾ)
* 6: sense dropped: tagged offensive (e.g. ਨੀਗਰੋ, ਨੀਗਰੋ, ਖੁਸਰਾ, ਖੁਸਰਾ, ਖੁਸਰਾ)
* 5: sense dropped: tagged vulgar (e.g. ਟੱਟੀ ਕਰਨਾ, ਪਰਾਂ ਮਰ, ਟੱਟਾ, ਲੁੱਲੀ, ਲੰਨ)
* 5: example dropped: a blocked word, link or number (e.g. ਬਲਾਤਕਾਰ, ਬਲਾਤਕਾਰ, ਜਬਰ ਜ਼ਨਾਹ, ਵਿਹਾਰ, ਠੇਠ)
* 3: sense dropped: no gloss (e.g. ਰੱਬ, ਛੰਡਣਾ, ਪਾਦਰੀ)
* 3: sense dropped: tagged misspelling (e.g. ਜੀ ਆਇਆ ਨੂੰ, ਤੁਆਡਾ, ਤਾਮਬਾ)
* 2: script form dropped: not in the scripts listed for tag shahmukhi (e.g. ਪ੍ਰਾਣਵਾਯੂ, Spelling کوئی)
* 2: sense dropped: tagged nonstandard (e.g. ਬੁੰਦ, ਅਸਾਨੂੰ)

## Not covered by the engines

* 5303: no ipa engine configured (e.g. ਪੰਜਾਬੀ, ਹੈਵਾਨ, ਛੱਲ, ਪੁਸਤਕਾਲਾ, ਮਨਮੌਜੀ, ਪਿਸਰ, ਸੇਵਾਦਾਰ, ਬਿੱਲੀ, ਬਿੱਲੀ, ਭਾਪਾ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
