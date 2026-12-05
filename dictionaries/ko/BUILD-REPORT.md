# Build report: Korean dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Korean/kaikki.org-dictionary-Korean.jsonl`, 207649961 bytes, Last-Modified Fri, 30 Oct 2026 23:11:46 GMT, fetched 2026-12-05; 64457 lines read, 48991 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 15971 sentences read, 10695 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 25.4 s | 88.3 MB |
| convert | 9.5 s | 431.6 MB |
| link examples | 7.7 s | 416.2 MB |
| normalise | 3.9 s | 421.3 MB |
| validate entries | 2.0 s | 23.8 MB |
| build | 6.9 s | 460.1 MB |

## Counts

* Entries: 30988; forms rows: 407934; search keys: 365915; English gloss words: 22553.
* From the converter: {'records_read': 48991, 'entries': 30988, 'form_rows_added_from_form_records': 892, 'form_records_already_in_table': 448, 'form_records_unresolved': 331, 'senses_bare_form_pointer': 16, 'other_script_entries': 14230, 'other_script_spellings': 16487, 'other_script_spellings_with_vowel_marks': 0}

## Size

* Pack: 5863370 bytes in 45 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 310452}.
* By part (bytes): {'e': 4219550, 'i': 1308769, 'NOTICE.md': 2389, 'manifest.json': 21882, 'g': 310452, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 30988 | 100.0% |
| `p` | 30988 | 100.0% |
| `s` | 30988 | 100.0% |
| `g` | 10 | 0.0% |
| `ipa` | 30929 | 99.8% |
| `ph` | 30929 | 99.8% |
| `fm` | 5656 | 18.3% |
| `ex` | 1616 | 5.2% |
| `ety` | 29548 | 95.4% |
| `rel` | 1329 | 4.3% |
| senses with an example | 5066 of 40718 | 12.4% |
| senses with tags | 10638 of 40718 | 26.1% |
| senses with synonyms | 5383 of 40718 | 13.2% |
| entries with any example (sense or Tatoeba) | 5137 | 16.6% |

Examples: {'pairs_read': 10695, 'pairs_blocked': 192, 'pairs_blocked_by_reason': {'too many digits': 26, "the word 'fuck'": 18, "the word 'tv'": 8, "the word 'tatoeba'": 7, "the word 'tv를'": 7, "the phrase '죽고 싶'": 6, "the word '자살했다'": 6, "the word '자살을'": 5, "the word '존나'": 5, "the word 'fucking'": 4, "the word 'drowned'": 4, "the word 'shit'": 3, "the word '자살입니다'": 3, "the word '자살은'": 3, "the word '씨발'": 3, "the word '씨발놈아'": 3, "the word 'k팝을'": 3, "the word 'muiriel'": 2, "the word 'emily가'": 2, "the word 'tom은'": 2, "the word 'tom이'": 2, "the word '빌어먹을'": 2, "the word 'tv가'": 2, 'an e-mail address or a link': 2, "the word 'tv에서'": 2}, 'pairs_in_length_range': 9883, 'pairs_linked_to_an_entry': 5461, 'links_dropped_translation_does_not_say_the_gloss': 13090, 'entries': 30988, 'entries_sensitive_without_tatoeba': 177, 'entries_with_tatoeba_examples': 1616, 'entries_with_a_wiktionary_sense_example': 4175, 'entries_with_any_example': 5137, 'share_entries_with_any_example': 0.1658, 'entries_by_number_of_tatoeba_examples': {'1': 819, '2': 275, '3': 522}}

Links to words the pack lacks, dropped: 7200.

## Skipped by the converter, by reason

* 62167: form dropped: not in the language's script (e.g. yeoja, yeoseong, han'gugeo, namu, il)
* 11968: record dropped: headword not in the language's script (e.g. OK, OK, 明日, 安心, 安全)
* 1302: record dropped: no usable sense (e.g. 이, 누리, 서, 년, 저)
* 558: sense dropped: no gloss (e.g. 태아, 태아, 파, 옴, 구경)
* 331: form not kept: its base word is not an entry (e.g. 일 -> 일요일(日曜日), 피씨방 -> PC방, 화 -> 화요일(火曜日), 수 -> 수요일(水曜日), 날 -> 나를)
* 309: sense dropped: tagged derogatory (e.g. 돼지, 소리, 친구, 벌레, 개)
* 169: sense dropped: tagged rare (e.g. 이, 이, 누리, 생, 전)
* 135: sense dropped: tagged nonstandard (e.g. 쥐, 벽, 벽, 케익, 맞추다)
* 124: sense dropped: tagged archaic (e.g. 이, 소리, 서, 저, 겨레)
* 109: sense dropped: tagged vulgar (e.g. 가다, 먹다, 좆, 개새끼, 자지)
* 103: example dropped: a blocked word, link or number (e.g. 하다, 요, 예, 다, 보다)
* 86: sense dropped: tagged obsolete (e.g. 하늘, 구, 바람, 머구리, 머루)
* 72: form dropped: a template leak ({{ or }} in its text) (e.g. {{{stem1}}}다 ({{{stem1_r}}}da), past: {{{haet}}}다 ({{{stem1_r}}}tda), {{{stem1}}} ({{{stem1_r}}}), past: {{{haet}}}어 ({{{stem1_r}}}sseo), {{{stem1}}}요 ({{{stem1_r}}}yo))
* 52: sense dropped: tagged misspelling (e.g. 계시판, 김치찌게, 된장찌게, 행, 지피다)
* 38: sense dropped: tagged proscribed (e.g. 한글, 한글, 영어, 너구리, 대다)
* 21: sense dropped: tagged offensive (e.g. 년, 벙어리, 놈, 개자식, 거지)
* 15: form dropped: the source marked it with an error- tag (e.g. 대, 권, 개, 명, 척)
* 13: sense tag removed: an error- tag (e.g. 가다: error-unknown-tag, 가다: error-unknown-tag, 가다: error-unknown-tag, 가다: error-unknown-tag, 가다: error-unknown-tag)
* 9: sense dropped: tagged slur (e.g. 깜둥이, 유럽짱깨, 섬짱깨, 똥양인, 백마)
* 5: script form dropped: not in the scripts listed for tag hanja (e.g. 歷事 and 歷仕, 箋筒 and 箋筩, 箭筒 and 箭筩, fact 暴力, fact暴)

## Not covered by the engines

* 33: engine output is not IPA (e.g. 2월, 2차적, 1월, 3월, 4월, 5월, 6월, 8월, 9월, 10월)
* 26: engine error: CannotRead (e.g. ㅅ, ㅋ, ㅇㅇ, ㅇㅇ, ㅋㅋㅋ, ㅈㅅ, ㄴㄴ, ㄱㄴㄷ순, ㅎㅎ, ㄱㄱ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
