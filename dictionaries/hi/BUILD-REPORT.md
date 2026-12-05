# Build report: Hindustani dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Hindi/kaikki.org-dictionary-Hindi.jsonl`, 168373020 bytes, Last-Modified Fri, 30 Oct 2026 22:54:37 GMT, fetched 2026-12-04; 39513 lines read, 35838 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 16479 sentences read, 13247 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 22.5 s | 89.4 MB |
| convert | 11.7 s | 630.1 MB |
| link examples | 10.9 s | 622.1 MB |
| normalise | 5.5 s | 622.1 MB |
| validate entries | 2.1 s | 23.3 MB |
| build | 9.2 s | 498.8 MB |

## Counts

* Entries: 20218; forms rows: 461067; search keys: 270224; English gloss words: 17481.
* From the converter: {'records_read': 35838, 'entries': 20218, 'form_rows_added_from_form_records': 493, 'form_records_already_in_table': 20381, 'form_records_unresolved': 902, 'other_script_entries': 9087, 'other_script_spellings': 9201, 'other_script_spellings_with_vowel_marks': 1665}

## Size

* Pack: 5262770 bytes in 34 files; largest file {'name': 'e0007.jsonl.gz', 'bytes': 279006}.
* By part (bytes): {'e': 4005910, 'i': 990381, 'SPOTCHECK.md': 21145, 'NOTICE.md': 2337, 'manifest.json': 20462, 'g': 216528, 'BUILD-REPORT.md': 5675, 'LICENSE.txt': 332}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 20218 | 100.0% |
| `p` | 20218 | 100.0% |
| `s` | 20218 | 100.0% |
| `g` | 13065 | 64.6% |
| `ipa` | 20216 | 100.0% |
| `ph` | 20216 | 100.0% |
| `fm` | 14732 | 72.9% |
| `ex` | 2270 | 11.2% |
| `ety` | 18111 | 89.6% |
| `rel` | 1306 | 6.5% |
| senses with an example | 4070 of 30759 | 13.2% |
| senses with tags | 10427 of 30759 | 33.9% |
| senses with synonyms | 7781 of 30759 | 25.3% |
| entries with any example (sense or Tatoeba) | 4925 | 24.4% |

Examples: {'pairs_read': 13247, 'pairs_blocked': 221, 'pairs_blocked_by_reason': {"the word 'सेक्स'": 31, "the word 'बलात्कार'": 26, "the word 'शिश्न'": 19, "the word 'लंड'": 18, "the word 'स्तन'": 13, "the word 'चोद'": 13, "the word 'i'": 10, 'too many digits': 6, "the word 'मैथुन'": 6, "the word 'dick'": 5, "the word 'गुदा'": 5, "the word 'चोदा'": 5, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 4, "the word 'चूत'": 4, "the word 'स्तनों'": 4, "the word 'हस्तमैथुन'": 4, "the word 'tatoeba'": 3, "the word 'muriel'": 2, "the word 'मम्मे'": 2, "the word 'चूतिया'": 2, "the word 'यौन'": 2, "the word 'faggot'": 2, "the word 'shit'": 2, "the word 'चोदना'": 2, "the word 'motherfucker'": 1}, 'pairs_in_length_range': 12282, 'pairs_linked_to_an_entry': 10349, 'links_dropped_translation_does_not_say_the_gloss': 23436, 'entries': 20218, 'entries_sensitive_without_tatoeba': 59, 'entries_with_tatoeba_examples': 2270, 'entries_with_a_wiktionary_sense_example': 3463, 'entries_with_any_example': 4925, 'share_entries_with_any_example': 0.2436, 'entries_by_number_of_tatoeba_examples': {'1': 862, '2': 366, '3': 1042}}

Links to words the pack lacks, dropped: 5699.

## Skipped by the converter, by reason

* 66088: form dropped: not in the language's script (e.g. viśva, no-table-tags, hi-ndecl, cons-stem, viśva)
* 988: sense dropped: tagged rare (e.g. ओ, महाराष्ट्र, मातृ, हलक़, सलाम)
* 902: form not kept: its base word is not an entry (e.g. चोद -> चोदना, चोद -> चोदना, माता -> शीतला माता, तंबाकु -> तंबाकू, आंते -> आंत)
* 791: record dropped: no usable sense (e.g. ओ, महाराष्ट्र, मातृ, गणेश, हलक़)
* 110: sense dropped: tagged derogatory (e.g. मादरचोद, साला, साला, पेशा, दादा)
* 79: sense dropped: tagged obsolete (e.g. बंगाली, बंगाली, आप, दारू, दारू)
* 54: sense dropped: tagged archaic (e.g. आलू, काला, कोह, सरद, बंदी)
* 43: sense dropped: tagged vulgar (e.g. कुत्ता, कुत्ता, चोदना, साला, साला)
* 34: sense dropped: tagged misspelling (e.g. आंख, हथ्यार, भुगोल, यादाश्त, असान)
* 20: example dropped: a blocked word, link or number (e.g. चूसना, चूसना, प्रजनन, धोना, चढ़ना)
* 15: sense dropped: no gloss (e.g. गणेश, सूर्य, ज्यादा, पुस्तक, डाल)
* 11: sense dropped: tagged offensive (e.g. काला, मीठा, उल्लू, लँगड़ा, गुज्जू)
* 5: sense dropped: tagged nonstandard (e.g. सीखाना, घुड़नाल, नावक, सफ़ल, छप्पड़)
* 2: sense dropped: tagged proscribed (e.g. कुत्ती, आलू बुख़ारा)

## Not covered by the engines

* 2: engine gave no IPA (e.g. ॐ, ॐ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
