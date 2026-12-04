# Build report: Marathi dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Marathi/kaikki.org-dictionary-Marathi.jsonl`, 28911881 bytes, Last-Modified Fri, 30 Oct 2026 22:58:52 GMT, fetched 2026-12-04; 5970 lines read, 5369 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 88841 sentences read, 87626 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 15.6 s | 133.6 MB |
| convert | 1.3 s | 58.7 MB |
| link examples | 10.8 s | 173.9 MB |
| normalise | 0.7 s | 68.0 MB |
| validate entries | 0.6 s | 20.0 MB |
| build | 0.9 s | 67.8 MB |

## Counts

* Entries: 4939; forms rows: 29008; search keys: 23780; English gloss words: 7400.
* From the converter: {'records_read': 5369, 'entries': 4939, 'form_rows_added_from_form_records': 176, 'form_records_already_in_table': 98, 'form_records_unresolved': 20}

## Size

* Pack: 982426 bytes in 10 files; largest file {'name': 'e0001.jsonl.gz', 'bytes': 176720}.
* By part (bytes): {'e': 816322, 'NOTICE.md': 2336, 'manifest.json': 5267, 'g': 62725, 'i': 95447, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 4939 | 100.0% |
| `p` | 4939 | 100.0% |
| `s` | 4939 | 100.0% |
| `g` | 3074 | 62.2% |
| `ipa` | 4937 | 100.0% |
| `ph` | 4937 | 100.0% |
| `fm` | 815 | 16.5% |
| `ex` | 1571 | 31.8% |
| `ety` | 4670 | 94.6% |
| `rel` | 361 | 7.3% |
| senses with an example | 979 of 7193 | 13.6% |
| senses with tags | 2405 of 7193 | 33.4% |
| senses with synonyms | 1831 of 7193 | 25.5% |
| entries with any example (sense or Tatoeba) | 2074 | 42.0% |

Examples: {'pairs_read': 87626, 'pairs_blocked': 1496, 'pairs_blocked_by_reason': {"the word 'सेक्स'": 274, "the word 'संभोग'": 129, "the word 'सेक्सी'": 94, 'too many digits': 79, "the word 'बलात्कार'": 59, "the word 'स्तन'": 54, "the word 'आत्महत्या'": 45, "the word 'वेश्या'": 36, "the word 'तातोएबा'": 34, "the word 'लंड'": 33, "the word 'पॉर्न'": 30, "the word 'शिश्न'": 29, "the word 'गांड'": 25, "the word 'लैंगिक'": 22, "the word 'हस्तमैथुन'": 20, "the word 'गांडीत'": 19, "the word 'लवडा'": 18, "the word 'स्तनांना'": 16, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 14, "the word 'झवत'": 13, "the word 'झवला'": 13, "the word 'झवलो'": 13, "the word 'झवले'": 11, "the word 'सेक्सबद्दल'": 11, "the word 'सेक्सची'": 11}, 'pairs_in_length_range': 82779, 'pairs_linked_to_an_entry': 44930, 'links_dropped_translation_does_not_say_the_gloss': 85465, 'entries': 4939, 'entries_sensitive_without_tatoeba': 14, 'entries_with_tatoeba_examples': 1571, 'entries_with_a_wiktionary_sense_example': 808, 'entries_with_any_example': 2074, 'share_entries_with_any_example': 0.4199, 'entries_by_number_of_tatoeba_examples': {'1': 298, '2': 166, '3': 1107}}

Links to words the pack lacks, dropped: 1829.

## Skipped by the converter, by reason

* 27459: form dropped: not in the language's script (e.g. viśva, no-table-tags, lang, cons-stem, no-table-tags)
* 131: sense dropped: tagged rare (e.g. बुद्ध, यदि, यदि, जहर, सफेद)
* 84: record dropped: no usable sense (e.g. बुद्ध, यदि, बीज, जहर, सफेद)
* 33: sense dropped: tagged obsolete (e.g. स्नेह, पुरुष, कलम, अद्भुत, प्रधान)
* 26: sense dropped: tagged archaic (e.g. बीज, नाथ, राग, अंतर, अंडकोष)
* 20: form not kept: its base word is not an entry (e.g. केला -> केले, चन्द्र -> चंद्र, मुळाक्षरे -> मुळाक्षर, गेला -> गेले, ज्या -> जी)
* 15: record dropped: headword not in the language's script (e.g. 𑘨𑘰𑘜𑘲, 𑘁𑘙𑘻𑘯𑘲, 𑘭𑘭𑘰, 𑘀𑘠𑘲𑘎𑘰𑘨, 𑘭𑘳𑘨𑘿𑘧𑘻𑘟𑘧)
* 8: example dropped: a blocked word, link or number (e.g. वर्ग, ती, ती, बाई, अकाली उत्सर्ग)
* 8: sense dropped: tagged derogatory (e.g. भैया, भैया, रावण, बैल, थोबाड)
* 7: sense dropped: tagged vulgar (e.g. लंड, गांड, काळा, धंदा, ठोकणे)
* 3: sense dropped: tagged offensive (e.g. काळे, विटाळ, कुचकट)
* 3: sense dropped: no gloss (e.g. चलाख, मंडळ, खोडकर)

## Not covered by the engines

* 2: engine gave no IPA (e.g. ॐ, ॐ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
