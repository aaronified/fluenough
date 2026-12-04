# Build report: Hebrew dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Hebrew/kaikki.org-dictionary-Hebrew.jsonl`, 60179927 bytes, Last-Modified Fri, 30 Oct 2026 23:35:22 GMT, fetched 2026-12-04; 18182 lines read, 16010 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 213028 sentences read, 173046 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 18.6 s | 183.8 MB |
| convert | 3.0 s | 202.9 MB |
| link examples | 37.8 s | 422.8 MB |
| normalise | 1.4 s | 210.4 MB |
| validate entries | 1.8 s | 20.4 MB |
| build | 3.2 s | 200.5 MB |

## Counts

* Entries: 11757; forms rows: 153311; search keys: 120641; English gloss words: 13451.
* From the converter: {'records_read': 16010, 'entries': 11757, 'form_rows_added_from_form_records': 382, 'form_records_already_in_table': 198, 'form_records_unresolved': 2327}

## Size

* Pack: 2731155 bytes in 20 files; largest file {'name': 'e0007.jsonl.gz', 'bytes': 212087}.
* By part (bytes): {'e': 2139514, 'i': 448226, 'NOTICE.md': 2271, 'manifest.json': 10121, 'g': 130695, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 11757 | 100.0% |
| `p` | 11757 | 100.0% |
| `s` | 11757 | 100.0% |
| `g` | 1462 | 12.4% |
| `fm` | 8068 | 68.6% |
| `ex` | 4931 | 41.9% |
| `ety` | 5511 | 46.9% |
| `rel` | 461 | 3.9% |
| senses with an example | 1211 of 16877 | 7.2% |
| senses with tags | 6811 of 16877 | 40.4% |
| senses with synonyms | 360 of 16877 | 2.1% |
| entries with any example (sense or Tatoeba) | 5332 | 45.4% |

Examples: {'pairs_read': 173046, 'pairs_blocked': 937, 'pairs_blocked_by_reason': {'too many digits': 134, "the word 'tatoeba'": 123, "the word 'shit'": 39, "the word 'fuck'": 26, "the word 'ass'": 22, "the word 'התאבד'": 21, "the word 'sex'": 20, "the word 'להתאבד'": 20, "the word 'התאבדה'": 17, "the word 'זין'": 16, "the word 'חרא'": 16, "the phrase '(?:רוצה|רוצים|רצה|רצתה|רציתי) למות'": 14, "the word 'אנס'": 12, "the word 'זונה'": 12, "the word 'bullshit'": 12, "the word 'fucking'": 11, "the word 'fbi'": 10, "the phrase '(?:^| )[והבלמכש]{0,3}(?:הרג|הרגה|הרגו|הרגתי|הרגת|הרגנו|הורג|הורגת|הורגים|הורגות|להרוג|יהרוג|תהרוג|אהרוג|נהרוג|רצח|רצחה|רצחו|רצחתי|רצחת|לרצוח|ירצח|תרצח|ארצח|נרצח) (?:את )?עצמ\\\\w*'": 9, "the word 'סקסי'": 8, "the word 'dick'": 8, "the word 'c'": 7, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 7, "the phrase '(?:^| )[והבלמכש]{0,3}(?:ירה|ירתה|ירו|ירתי|לירות|יירה|תירה|אירה) ב(?:עצמ\\\\w*)'": 7, "the word 'ryck'": 7, "the phrase '\\\\bstrangl'": 6}, 'pairs_in_length_range': 156083, 'pairs_linked_to_an_entry': 86434, 'links_dropped_translation_does_not_say_the_gloss': 315504, 'entries': 11757, 'entries_sensitive_without_tatoeba': 51, 'entries_with_tatoeba_examples': 4931, 'entries_with_a_wiktionary_sense_example': 1001, 'entries_with_any_example': 5332, 'share_entries_with_any_example': 0.4535, 'entries_by_number_of_tatoeba_examples': {'1': 1216, '2': 632, '3': 3083}}

Links to words the pack lacks, dropped: 4970.

## Skipped by the converter, by reason

* 24722: form dropped: not in the language's script (e.g. kélev, kɛ́lɛḇ, no-table-tags, he-decl, khatúl)
* 2327: form not kept: its base word is not an entry (e.g. קדושה -> קָדוֹשׁ, רוסית -> רוּסִי, מקל -> הֵקֵל, טורקית -> טוּרְקִי, תאילנדית -> תַּיְלַנְדִּי)
* 1371: record dropped: no usable sense (e.g. חתול, שמר, שמר, שמר, עברית)
* 1108: sense dropped: tagged misspelling (e.g. חתול, שמר, שמר, שמר, עברית)
* 186: sense dropped: tagged archaic (e.g. שלום, מלאך, כלב ים, בן, בן)
* 66: sense dropped: tagged rare (e.g. עתיד, ל, אלוהים, אתה, אבוס)
* 57: sense dropped: tagged vav-consecutive (e.g. ויקרא, ותחמל, ותקרא, ויפן, ויך)
* 45: sense dropped: tagged obsolete (e.g. רב, רב, קרא, בד, בד)
* 39: sense dropped: tagged derogatory (e.g. כלב, ז׳רגון, ילד, עלוקה, ירידה)
* 34: sense dropped: tagged vulgar (e.g. חרא, חרא, תחת, ציצי, זין)
* 24: example dropped: a blocked word, link or number (e.g. עבר, עלה, יא, פין, משפט)
* 17: sense dropped: tagged proscribed (e.g. הלך, נשר, ישראלי, ישראלי, נמר)
* 15: sense dropped: no gloss (e.g. קרט, פ׳, מעי, ילדי, וידע)
* 3: sense dropped: tagged offensive (e.g. רוסי, רוסי, עבודה שחורה)
* 3: sense dropped: tagged nonstandard (e.g. תייש, זאתי, זאתי)
* 2: sense dropped: tagged slur (e.g. כושי, כושי)
* 1: record dropped: headword not in the language's script (e.g. 𐤔𐤓)

## Not covered by the engines

* 11757: no ipa engine configured (e.g. כלב, חתול, יד, ידיד, ארץ, שבוע, עדשה, מילה, מילון, שמר)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
