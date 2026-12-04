# Build report: Assamese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Assamese/kaikki.org-dictionary-Assamese.jsonl`, 38916682 bytes, Last-Modified Fri, 30 Oct 2026 23:23:59 GMT, fetched 2026-12-04; 4575 lines read, 4234 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 14804 sentences read, 14172 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 14.2 s | 88.9 MB |
| convert | 2.0 s | 119.7 MB |
| link examples | 3.7 s | 135.3 MB |
| normalise | 1.0 s | 125.5 MB |
| validate entries | 0.4 s | 19.4 MB |
| build | 1.7 s | 124.9 MB |

## Counts

* Entries: 3928; forms rows: 88700; search keys: 80056; English gloss words: 4058.
* From the converter: {'records_read': 4234, 'entries': 3928, 'form_rows_added_from_form_records': 29, 'form_records_already_in_table': 146, 'form_records_unresolved': 2}

## Size

* Pack: 1202864 bytes in 11 files; largest file {'name': 'e0002.jsonl.gz', 'bytes': 232804}.
* By part (bytes): {'e': 874671, 'i': 275446, 'NOTICE.md': 2318, 'manifest.json': 17294, 'g': 32805, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 3928 | 100.0% |
| `p` | 3928 | 100.0% |
| `s` | 3928 | 100.0% |
| `g` | 19 | 0.5% |
| `ipa` | 3928 | 100.0% |
| `ph` | 3928 | 100.0% |
| `fm` | 2707 | 68.9% |
| `ex` | 1018 | 25.9% |
| `ety` | 3301 | 84.0% |
| `rel` | 291 | 7.4% |
| senses with an example | 908 of 5454 | 16.6% |
| senses with tags | 1089 of 5454 | 20.0% |
| senses with synonyms | 1192 of 5454 | 21.9% |
| entries with any example (sense or Tatoeba) | 1481 | 37.7% |

Examples: {'pairs_read': 14172, 'pairs_blocked': 345, 'pairs_blocked_by_reason': {"the word 'কেলা'": 38, "the word 'বাল'": 24, "the word 'বাৰি'": 14, "the word 'গূ'": 14, "the word 'ass'": 12, "the word 'shit'": 12, "the word 'বালৰ'": 12, "the word 'ছেক্স'": 12, 'too many digits': 11, "the word 'কটি'": 9, "the word 'fuck'": 9, "the word 'bitch'": 9, "the word 'আত্মহত্যা'": 8, "the word 'tatoeba'": 8, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 7, "the word 'bullshit'": 5, "the word 'fucked'": 5, "the word 'চোদা'": 5, "the word 'cd'": 5, "the word 'চুদি'": 4, "the word 'asshole'": 4, "the word 'বাৰিৰ'": 4, "the word 'হাগি'": 4, "the word 'porn'": 3, "the word 'হাগোঁ'": 3}, 'pairs_in_length_range': 12148, 'pairs_linked_to_an_entry': 6328, 'links_dropped_translation_does_not_say_the_gloss': 16999, 'entries': 3928, 'entries_sensitive_without_tatoeba': 21, 'entries_with_tatoeba_examples': 1018, 'entries_with_a_wiktionary_sense_example': 753, 'entries_with_any_example': 1481, 'share_entries_with_any_example': 0.377, 'entries_by_number_of_tatoeba_examples': {'1': 309, '2': 146, '3': 563}}

Links to words the pack lacks, dropped: 2335.

## Skipped by the converter, by reason

* 15429: form dropped: not in the language's script (e.g. kolkata, ghonta, din, no-table-tags, as-noun-oটো)
* 9: record dropped: no usable sense (e.g. দুগ্ধ, বাল, কেলা, কেলা, তোমোলাক)
* 7: sense dropped: tagged vulgar (e.g. বাল, কেলা, কেলা, কেলা, কণী)
* 7: example dropped: a blocked word, link or number (e.g. হাগা, কিয়বা, মোৰ নাম ..., হগা, মানে)
* 5: sense dropped: tagged obsolete (e.g. ছাগলী, খীৰ, ৰাইজ, ৰেণু, ফালাপ)
* 2: form not kept: its base word is not an entry (e.g. আইচক্ৰিম -> আইচ্ক্ৰিম, উৎসৱ -> উত্সব)
* 1: sense dropped: tagged rare (e.g. দুগ্ধ)
* 1: record dropped: headword not in the language's script (e.g. 𑜒𑜪𑜨𑜍𑜣𑜄)
* 1: sense dropped: tagged archaic (e.g. তোমোলাক)
* 1: sense dropped: no gloss (e.g. আঁঠুৱা)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
