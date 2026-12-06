# Build report: Arabic dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Arabic/kaikki.org-dictionary-Arabic.jsonl`, 868082330 bytes, Last-Modified Fri, 30 Oct 2026 23:38:50 GMT, fetched 2026-12-04; 233417 lines read, 230747 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 68920 sentences read, 46517 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 72.7 s | 108.3 MB |
| convert | 29.3 s | 1719.1 MB |
| link examples | 32.7 s | 1745.1 MB |
| normalise | 12.2 s | 1698.6 MB |
| validate entries | 3.2 s | 23.6 MB |
| build | 22.0 s | 1108.9 MB |

## Counts

* Entries: 21246; forms rows: 1371070; search keys: 276583; English gloss words: 22616.
* From the converter: {'records_read': 230747, 'entries': 21246, 'form_rows_added_from_form_records': 24, 'form_records_already_in_table': 2, 'form_records_unresolved': 12601}

## Size

* Pack: 9169687 bytes in 33 files; largest file {'name': 'e0001.jsonl.gz', 'bytes': 410988}.
* By part (bytes): {'e': 7642144, 'i': 1079113, 'NOTICE.md': 2271, 'manifest.json': 154212, 'g': 291619, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 21246 | 100.0% |
| `p` | 21246 | 100.0% |
| `s` | 21246 | 100.0% |
| `g` | 113 | 0.5% |
| `fm` | 19900 | 93.7% |
| `ex` | 2646 | 12.5% |
| `ety` | 11716 | 55.1% |
| `rel` | 29 | 0.1% |
| senses with an example | 2498 of 42323 | 5.9% |
| senses with tags | 7763 of 42323 | 18.3% |
| senses with synonyms | 40 of 42323 | 0.1% |
| entries with any example (sense or Tatoeba) | 4152 | 19.5% |

Examples: {'pairs_read': 46517, 'pairs_blocked': 338, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 63, 'too many digits': 34, "the word 'fuck'": 17, "the word 'جنسيا'": 11, "the phrase 'قتل (?:ال)?نفس'": 9, "the phrase '(?:ممارس|مارس|يمارس|تمارس|نمارس|امارس)\\\\w* (?:ال)?جنس\\\\b'": 9, "the word 'الانتحار'": 8, "the word 'sex'": 8, "the word 'shit'": 8, "the word 'العاهرات'": 8, "the phrase '\\\\bstrangl'": 7, "the word 'انتحر'": 6, "the word 'fucking'": 6, "the word 'fucked'": 6, "the word 'انتحرت'": 5, 'an e-mail address or a link': 5, "the word 'bitch'": 5, "the phrase 'اريد (?:ان )?اموت'": 4, "the word 'عاهرة'": 4, "the word 'اغتصب'": 4, "the word 'الاباحية'": 4, "the word 'dick'": 3, "the word 'للاغتصاب'": 3, "the word 'asshole'": 3, "the word 'العاهرة'": 3}, 'pairs_in_length_range': 40256, 'pairs_linked_to_an_entry': 15704, 'links_dropped_translation_does_not_say_the_gloss': 61389, 'entries': 21246, 'entries_sensitive_without_tatoeba': 62, 'entries_with_tatoeba_examples': 2646, 'entries_with_a_wiktionary_sense_example': 2102, 'entries_with_any_example': 4152, 'share_entries_with_any_example': 0.1954, 'entries_by_number_of_tatoeba_examples': {'1': 1067, '2': 447, '3': 1132}}

Links to words the pack lacks, dropped: 9289.

## Skipped by the converter, by reason

* 197433: record dropped: no usable sense (e.g. أنا, أنا, هل, فاس, ملا)
* 196332: sense dropped: no gloss (e.g. أنا, أنا, هل, ملا, سنت)
* 164636: form dropped: not in the language's script (e.g. ʔana, ʔanā, ʔanā, no-table-tags, ar-decl-noun)
* 12601: form not kept: its base word is not an entry (e.g. مرأة -> اِمْرَأَة, حلال -> حَلَّ, جهاد -> جَاهَدَ, كلم -> كَلِمَة, صرب -> صَرَبَ)
* 1271: sense dropped: tagged obsolete (e.g. من, من, من, قاموس, روسية)
* 297: sense dropped: tagged archaic (e.g. فاس, زوج, جرس, مجلة, مجلة)
* 216: sense dropped: tagged rare (e.g. دين, دين, جان, ثمر, غزل)
* 90: record dropped: headword not in the language's script (e.g. overweight, מלך, אל, אהל, לילה)
* 70: sense dropped: tagged dialectal (e.g. ثعلب, ام, سال, قفل, شباك)
* 58: sense dropped: tagged derogatory (e.g. بريطاني, شاذ, شاذ, لوطي, لوطي)
* 30: sense dropped: tagged proscribed (e.g. حركة, بينما, نسر, صلعم, تم)
* 28: example dropped: a blocked word, link or number (e.g. نار, نار, نار, محرم, سر)
* 26: sense dropped: tagged nonstandard (e.g. ملت, شلال, أين, صرصار, يسمين)
* 16: sense dropped: tagged misspelling (e.g. أوردو, اللذين, الذين, سيء, هتان)
* 14: sense dropped: tagged slur (e.g. كافر, خارجي, مجوس, مجوس, تكفيري)
* 13: sense dropped: tagged vulgar (e.g. عاهرة, جنس, زبر, كس, شرموطة)
* 13: sense dropped: tagged offensive (e.g. زنجي, زنجي, بربري, بربري, عبد)

## Not covered by the engines

* 21246: no ipa engine configured (e.g. أنا, أنا, هل, حلال, حلال, جهاد, حماس, فتوى, خليفة, مؤذن)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
