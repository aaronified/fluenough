# Build report: Bengali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Bengali/kaikki.org-dictionary-Bengali.jsonl`, 40392785 bytes, Last-Modified Fri, 30 Oct 2026 23:25:24 GMT, fetched 2026-12-05; 11376 lines read, 9645 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 15853 sentences read, 8678 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 14.4 s | 86.5 MB |
| convert | 2.1 s | 104.3 MB |
| link examples | 2.8 s | 110.4 MB |
| normalise | 1.3 s | 118.6 MB |
| validate entries | 0.5 s | 21.1 MB |
| build | 1.5 s | 106.8 MB |

## Counts

* Entries: 8566; forms rows: 58359; search keys: 54030; English gloss words: 9864.
* From the converter: {'records_read': 9645, 'entries': 8566, 'form_rows_added_from_form_records': 172, 'form_records_already_in_table': 579, 'form_records_unresolved': 54, 'senses_bare_form_pointer': 1}

## Size

* Pack: 1459644 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 168541}.
* By part (bytes): {'e': 1119982, 'i': 232457, 'NOTICE.md': 2356, 'manifest.json': 8611, 'g': 95909, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8566 | 100.0% |
| `p` | 8566 | 100.0% |
| `s` | 8566 | 100.0% |
| `g` | 98 | 1.1% |
| `ipa` | 8566 | 100.0% |
| `ph` | 8566 | 100.0% |
| `fm` | 4800 | 56.0% |
| `ex` | 1180 | 13.8% |
| `ety` | 7316 | 85.4% |
| `rel` | 737 | 8.6% |
| senses with an example | 1981 of 12856 | 15.4% |
| senses with tags | 1620 of 12856 | 12.6% |
| senses with synonyms | 2157 of 12856 | 16.8% |
| entries with any example (sense or Tatoeba) | 2455 | 28.7% |

Examples: {'pairs_read': 8678, 'pairs_blocked': 157, 'pairs_blocked_by_reason': {"the word 'boobs'": 11, "the word 'ধর্ষণ'": 11, 'too many digits': 8, "the word 'fuck'": 8, "the word 'পাছা'": 8, "the word 'tatoeba'": 7, "the word 'shit'": 5, "the word 'breasts'": 5, "the word 'বীর্য'": 4, "the word 'ass'": 4, "the word 'penis'": 4, "the word 'শিশ্ন'": 4, "the word 'vagina'": 4, "the word 'যৌনকর্মী'": 4, "the word 'সহবাস'": 4, "the word 'যৌনমিলন'": 4, "the word 'চুদি'": 3, "the word 'চোদো'": 3, "the word 'যৌন'": 3, "the word 'butt'": 3, "the word 'আত্মহত্যা'": 3, "the word 'শিশ্নটি'": 3, "the word 'যোনী'": 3, "the word 'anal'": 3, "the word 'চুদবো'": 2}, 'pairs_in_length_range': 7719, 'pairs_linked_to_an_entry': 5513, 'links_dropped_translation_does_not_say_the_gloss': 18285, 'entries': 8566, 'entries_sensitive_without_tatoeba': 29, 'entries_with_tatoeba_examples': 1180, 'entries_with_a_wiktionary_sense_example': 1649, 'entries_with_any_example': 2455, 'share_entries_with_any_example': 0.2866, 'entries_by_number_of_tatoeba_examples': {'1': 446, '2': 180, '3': 554}}

Links to words the pack lacks, dropped: 5130.

## Skipped by the converter, by reason

* 16962: form dropped: not in the language's script (e.g. baṅla, bhalōbaśa, no-table-tags, bn-conj-cac-cec, no-table-tags)
* 255: form dropped: a combining mark after a space (notation fragment) (e.g. মুখ ে, জন্মদিন ে, ছাত্র ী, শিশ্ন ে, লিঙ্গ ে)
* 161: record dropped: no usable sense (e.g. দুগ্ধ, আর্দ্র, পুটকি, পুটকিচুদা, পুটকিচুদা)
* 68: sense dropped: tagged rare (e.g. সে, দুধ, দুধ, দুগ্ধ, দুগ্ধ)
* 62: form dropped: a template leak ({{ or }} in its text) (e.g. চেষ্টা {{{3}}}ো, চেষ্টা {{{3}}}ে, চেষ্টা {{{3}}}েন, {{{3}}}ো, {{{3}}}ে)
* 56: sense dropped: tagged derogatory (e.g. বাঁদর, গোরু, কুত্তা, শয়তান, আঁতেল)
* 54: form not kept: its base word is not an entry (e.g. নয় -> নহে, খ্রিস্ট ধর্ম -> খ্রিস্টধর্ম, মই -> মুই, মোক -> মুই, আল্লা -> আল্লাহ)
* 45: sense dropped: tagged obsolete (e.g. কেন, বাঙালি, বাঙালি, মূত্রনালী, খবরদার)
* 40: sense dropped: tagged archaic (e.g. আমি, তুমি, তুই, পহু, বিহা)
* 34: sense dropped: tagged vulgar (e.g. ধন, পুটকি, পুটকিচুদা, পুটকিচুদা, পুটকিচোদা)
* 25: form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) (e.g. কেও -> কেউ, ঠ্যাং -> ঠেং, খীর -> ক্ষীর, পায়েস -> পায়স, রিশকা -> রিকশা)
* 17: example dropped: a blocked word, link or number (e.g. ডিলডো, কন্ডম, হাত মারা, মাল ফেলা, বাল)
* 14: sense tag removed: an error- tag (e.g. আজি: error-unknown-tag, কালি: error-unknown-tag, কালি: error-unknown-tag, বাহির: error-unknown-tag, বাহির: error-unknown-tag)
* 5: sense dropped: tagged misspelling (e.g. কিভাবে, অন্ডকোষ, অগ্রনী, অগ্রনী, দুনিয়াবি)
* 4: sense dropped: no gloss (e.g. কুলাঙ্গার, আসিব, রাহাত, নগদ)
* 3: sense dropped: tagged nonstandard (e.g. মিনিড, মিথ্যুক, মিথ্যুক)
* 2: record dropped: headword not in the language's script (e.g. ॐ, SN)
* 2: sense dropped: tagged offensive (e.g. কালা, গলাত দাও দেওয়া)
* 2: form not kept: its sense is tagged hypercorrect (filters.drop_form_tags) (e.g. গরু -> গোরু, মতি -> মোতি)
* 1: etymology cleaned: template remnants removed (e.g. ডাল)
* 1: sense dropped: tagged proscribed (e.g. ইতিমধ্যে)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
