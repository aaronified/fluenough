# Build report: Vietnamese dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Vietnamese/kaikki.org-dictionary-Vietnamese.jsonl`, 83424329 bytes, Last-Modified None, fetched 2026-12-04; 52167 lines read, 38246 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 33327 sentences read, 21920 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.0 s | 107.4 MB |
| convert | 2.8 s | 130.9 MB |
| link examples | 10.1 s | 144.0 MB |
| normalise | 1.0 s | 119.4 MB |
| validate entries | 1.6 s | 23.9 MB |
| build | 2.1 s | 128.7 MB |

## Counts

* Entries: 28596; forms rows: 8384; search keys: 36799; English gloss words: 20427.
* From the converter: {'records_read': 38246, 'entries': 28596, 'form_rows_added_from_form_records': 601, 'form_records_already_in_table': 1020, 'form_records_unresolved': 261, 'other_script_entries': 5050, 'other_script_spellings': 12299, 'other_script_spellings_with_vowel_marks': 0}

## Size

* Pack: 2775944 bytes in 34 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 294150}.
* By part (bytes): {'e': 2197624, 'NOTICE.md': 2287, 'manifest.json': 9700, 'g': 294150, 'i': 271851, 'LICENSE.txt': 332}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 28596 | 100.0% |
| `p` | 28596 | 100.0% |
| `s` | 28596 | 100.0% |
| `g` | 15 | 0.1% |
| `fm` | 5665 | 19.8% |
| `ex` | 3894 | 13.6% |
| `ety` | 23365 | 81.7% |
| `rel` | 1877 | 6.6% |
| senses with an example | 6646 of 35063 | 19.0% |
| senses with tags | 10278 of 35063 | 29.3% |
| senses with synonyms | 4494 of 35063 | 12.8% |
| entries with any example (sense or Tatoeba) | 8327 | 29.1% |

Examples: {'pairs_read': 21920, 'pairs_blocked': 164, 'pairs_blocked_by_reason': {'too many digits': 31, "the word 'tatoeba'": 18, "the phrase '\\\\btự tử'": 13, "the word 'đéo'": 11, "the phrase '\\\\btình dục'": 10, "the phrase '\\\\bkhông muốn sống\\\\b'": 7, "the phrase '\\\\btự sát'": 7, "the word 'dâm'": 6, "the word 'fuck'": 6, "the word 'đếch'": 5, "the phrase '\\\\blàm tình'": 3, "the phrase '\\\\bmuốn chết\\\\b'": 3, "the word 'lồn'": 3, "the phrase '\\\\bxuất tinh'": 3, "the word 'sexy'": 2, "the word 'đĩ'": 2, "the word 'điếm'": 2, "the word 'chịch'": 2, "the word 'sexual'": 2, "the phrase '\\\\btự vẫn'": 2, "the phrase '\\\\bthằng chó'": 2, "the word 'asshole'": 2, "the phrase '\\\\bbao cao su'": 2, "the phrase '\\\\b(?:kết liễu|kết thúc|chấm dứt|tự chấm dứt) (?:\\\\w+ ){0,2}(?:cuộc đời|cuộc sống|mạng sống|đời mình|sinh mạng)'": 1, "the phrase '\\\\btự (?:\\\\w+ ){0,1}(?:giết|kết liễu|sát hại|hủy hoại|huỷ hoại|làm hại|làm đau|gây thương tích|đốt)\\\\b'": 1}, 'pairs_in_length_range': 20208, 'pairs_linked_to_an_entry': 17564, 'links_dropped_translation_does_not_say_the_gloss': 69584, 'entries': 28596, 'entries_sensitive_without_tatoeba': 156, 'entries_with_tatoeba_examples': 3894, 'entries_with_a_wiktionary_sense_example': 5634, 'entries_with_any_example': 8327, 'share_entries_with_any_example': 0.2912, 'entries_by_number_of_tatoeba_examples': {'1': 1511, '2': 599, '3': 1784}}

Links to words the pack lacks, dropped: 6589.

## Skipped by the converter, by reason

* 5880: record dropped: headword not in the language's script (e.g. 馬, 馬, 馬, 馬, 馬)
* 1294: record dropped: no usable sense (e.g. may, y, man, toe, qua)
* 419: sense dropped: tagged obsolete (e.g. man, hay, hay, go, ni)
* 405: sense dropped: tagged rare (e.g. may, lui, con, con, à)
* 364: sense dropped: tagged archaic (e.g. y, qua, ban, ban, song)
* 265: sense dropped: tagged derogatory (e.g. y, mi, a-lô, parky, cò)
* 261: form not kept: its base word is not an entry (e.g. ad -> admin, ban -> pan, g -> -ương, t -> tau, ha -> hecta)
* 133: example dropped: a blocked word, link or number (e.g. hành, búa, ăn, mà, háng)
* 115: sense dropped: tagged dialectal (e.g. ca, bom, va, loi, bá)
* 80: sense dropped: tagged vulgar (e.g. mít, móc, dê, hàu, chó)
* 40: sense dropped: tagged pronunciation-spelling (e.g. ga, í, í, lìn, nà)
* 33: sense dropped: no gloss (e.g. toe, sung, check, ken, ken)
* 30: sense dropped: tagged misspelling (e.g. set up, chuyện, chử, tuýp, sốt vang)
* 30: sense dropped: tagged offensive (e.g. bóng, câm, cút, cút, khốn nạn)
* 15: sense dropped: tagged proscribed (e.g. SCN, lầu, khóm, cứu cánh, cứu cánh)
* 8: form dropped: not in the language's script (e.g. ⚡, 人, 人, 人, ~)
* 4: sense dropped: tagged nonstandard (e.g. siêu virus, giâu, vô hình chung, bí thơ)
* 3: sense dropped: tagged slur (e.g. Tàu, mọi cà lơ, Tây lông)

## Not covered by the engines

* 28596: no ipa engine configured (e.g. A, may, may, day, robot, y, y, the, the, van)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
