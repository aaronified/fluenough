# Build report: Bengali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Bengali/kaikki.org-dictionary-Bengali.jsonl`, 40392785 bytes, Last-Modified Fri, 30 Oct 2026 23:25:24 GMT, fetched 2026-12-03; 11376 lines read, 9645 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 15853 sentences read, 8678 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 15.0 s | 84.3 MB |
| convert | 1.4 s | 101.7 MB |
| link examples | 1.1 s | 111.0 MB |
| normalise | 1.3 s | 122.4 MB |
| validate entries | 0.2 s | 20.7 MB |
| build | 1.5 s | 115.8 MB |

## Counts

* Entries: 8566; forms rows: 58672; search keys: 68731; English gloss words: 9864.
* From the converter: {'records_read': 9645, 'entries': 8566, 'form_rows_added_from_form_records': 177, 'form_records_already_in_table': 601, 'form_records_unresolved': 54}

## Size

* Pack: 1675011 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 196099}.
* By part (bytes): {'e': 1248951, 'i': 318962, 'NOTICE.md': 2112, 'manifest.json': 8748, 'g': 95909, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8566 | 100.0% |
| `p` | 8566 | 100.0% |
| `s` | 8566 | 100.0% |
| `g` | 98 | 1.1% |
| `ipa` | 8566 | 100.0% |
| `ph` | 8566 | 100.0% |
| `rd` | 8566 | 100.0% |
| `fm` | 4817 | 56.2% |
| `ex` | 1982 | 23.1% |
| `ety` | 7316 | 85.4% |
| `rel` | 737 | 8.6% |
| senses with an example | 1997 of 12856 | 15.5% |
| senses with tags | 1632 of 12856 | 12.7% |
| senses with synonyms | 2157 of 12856 | 16.8% |
| entries with any example (sense or Tatoeba) | 3057 | 35.7% |

Examples: {'pairs_read': 8678, 'pairs_in_length_range': 7864, 'pairs_linked_to_an_entry': 7818, 'entries': 8566, 'entries_with_tatoeba_examples': 1982, 'entries_with_a_wiktionary_sense_example': 1662, 'entries_with_any_example': 3057, 'share_entries_with_any_example': 0.3569, 'entries_by_number_of_tatoeba_examples': {'1': 620, '2': 268, '3': 1094}, 'mean_log2_sentence_words': 2.15}

Links to words the pack lacks, dropped: 5130.

## Skipped by the converter, by reason

* 16978: form dropped: not in the language's script (e.g. baṅla, bhalōbaśa, no-table-tags, bn-conj-cac-cec, no-table-tags)
* 161: record dropped: no usable sense (e.g. দুগ্ধ, আর্দ্র, পুটকি, পুটকিচুদা, পুটকিচুদা)
* 68: sense dropped: tagged rare (e.g. সে, দুধ, দুধ, দুগ্ধ, দুগ্ধ)
* 56: sense dropped: tagged derogatory (e.g. বাঁদর, গোরু, কুত্তা, শয়তান, আঁতেল)
* 54: form not kept: its base word is not an entry (e.g. নয় -> নহে, খ্রিস্ট ধর্ম -> খ্রিস্টধর্ম, মই -> মুই, মোক -> মুই, আল্লা -> আল্লাহ)
* 45: sense dropped: tagged obsolete (e.g. কেন, বাঙালি, বাঙালি, মূত্রনালী, খবরদার)
* 40: sense dropped: tagged archaic (e.g. আমি, তুমি, তুই, পহু, বিহা)
* 34: sense dropped: tagged vulgar (e.g. ধন, পুটকি, পুটকিচুদা, পুটকিচুদা, পুটকিচোদা)
* 5: sense dropped: tagged misspelling (e.g. কিভাবে, অন্ডকোষ, অগ্রনী, অগ্রনী, দুনিয়াবি)
* 4: sense dropped: no gloss (e.g. কুলাঙ্গার, আসিব, রাহাত, নগদ)
* 3: sense dropped: tagged nonstandard (e.g. মিনিড, মিথ্যুক, মিথ্যুক)
* 2: record dropped: headword not in the language's script (e.g. ॐ, SN)
* 2: sense dropped: tagged offensive (e.g. কালা, গলাত দাও দেওয়া)
* 1: sense dropped: tagged proscribed (e.g. ইতিমধ্যে)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
