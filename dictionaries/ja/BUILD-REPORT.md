# Build report: Japanese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Japanese/kaikki.org-dictionary-Japanese.jsonl`, 387569265 bytes, Last-Modified Fri, 30 Oct 2026 23:06:33 GMT, fetched 2026-12-04; 200030 lines read, 86156 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 26.6 s | 27.6 MB |
| convert | 13.7 s | 600.2 MB |
| normalise | 5.0 s | 557.6 MB |
| validate entries | 2.3 s | 27.2 MB |
| build | 12.3 s | 666.4 MB |

## Counts

* Entries: 75720; forms rows: 600724; search keys: 536752; English gloss words: 39273.
* From the converter: {'records_read': 86156, 'entries': 75720, 'form_rows_added_from_form_records': 2570, 'form_records_already_in_table': 1399, 'form_records_unresolved': 1304}

## Size

* Pack: 10150776 bytes in 94 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 728937}.
* By part (bytes): {'e': 7078714, 'i': 2313003, 'NOTICE.md': 1575, 'manifest.json': 28217, 'g': 728937, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 75720 | 100.0% |
| `p` | 75720 | 100.0% |
| `s` | 75720 | 100.0% |
| `g` | 16 | 0.0% |
| `ipa` | 20060 | 26.5% |
| `ph` | 20060 | 26.5% |
| `fm` | 43388 | 57.3% |
| `ety` | 34668 | 45.8% |
| `rel` | 5343 | 7.1% |
| senses with an example | 10279 of 103424 | 9.9% |
| senses with tags | 37411 of 103424 | 36.2% |
| senses with synonyms | 11988 of 103424 | 11.6% |
| entries with any example (sense or Tatoeba) | 8524 | 11.3% |

Links to words the pack lacks, dropped: 19495.

## Skipped by the converter, by reason

* 409381: form dropped: not in the language's script (e.g. itai, no-table-tags, l, itakaro, itaku)
* 2151: record dropped: no usable sense (e.g. 馬, 月, 月, 愛, 青)
* 1417: sense dropped: tagged archaic (e.g. 月, 月, 月, 愛, 青)
* 1304: form not kept: its base word is not an entry (e.g. 車 -> 車海老, 車 -> 車懸, 車 -> 手車, 月 -> 月囲い, あい -> 合い服)
* 682: sense dropped: tagged obsolete (e.g. 痛い, 馬, 車, 月, あれ)
* 499: sense dropped: tagged rare (e.g. 明日, 漢, 神, 神, 人間)
* 467: record dropped: headword not in the language's script (e.g. GDP, GUI, OS, AD, ISBN)
* 262: sense dropped: no gloss (e.g. 東, 伴, 促, 俣, 俤)
* 252: sense dropped: tagged derogatory (e.g. あれ, 俺, 夷, 夷, 尼)
* 142: example dropped: a blocked word, link or number (e.g. 死ぬ, 兆, 分, 夜, 春)
* 92: sense dropped: tagged vulgar (e.g. 具, 女, 屁, 己, 我)
* 36: sense dropped: tagged proscribed (e.g. 白金, 違い, 羚羊, 基盤, 絵柄)
* 35: sense dropped: tagged nonstandard (e.g. 婿, 筵, ろうまじ, 他人事, とんでもありません)
* 33: sense dropped: tagged offensive (e.g. 躄, ネカマ, ネグロ, ニグロ, 瘋癲)
* 21: sense dropped: tagged misspelling (e.g. こんにちわ, つく, 羅漢, 来々週, 来来週)
* 10: sense dropped: tagged slur (e.g. イエロー, ニダ, 怪鮮人, 不逞鮮人, チョッパリ)

## Not covered by the engines

* 55660: engine error: CannotRead (e.g. 痛い, 重い, 易しい, 大きい, 長い, 高い, 汚い, 明るい, 楽しい, 犬)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
