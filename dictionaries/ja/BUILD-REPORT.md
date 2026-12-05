# Build report: Japanese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Japanese/kaikki.org-dictionary-Japanese.jsonl`, 387569265 bytes, Last-Modified Fri, 30 Oct 2026 23:06:33 GMT, fetched 2026-12-05; 200030 lines read, 86156 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 24.8 s | 27.7 MB |
| convert | 17.3 s | 612.9 MB |
| normalise | 6.2 s | 593.0 MB |
| validate entries | 2.5 s | 27.6 MB |
| build | 14.3 s | 705.4 MB |

## Counts

* Entries: 75719; forms rows: 600679; search keys: 561357; English gloss words: 39270.
* From the converter: {'records_read': 86156, 'entries': 75719, 'form_rows_added_from_form_records': 2570, 'form_records_already_in_table': 1399, 'form_records_unresolved': 1304, 'senses_bare_form_pointer': 37}

## Size

* Pack: 11144858 bytes in 95 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 728539}.
* By part (bytes): {'e': 7804278, 'i': 2580792, 'NOTICE.md': 1737, 'manifest.json': 29182, 'g': 728539, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 75719 | 100.0% |
| `p` | 75719 | 100.0% |
| `s` | 75719 | 100.0% |
| `g` | 16 | 0.0% |
| `ipa` | 75557 | 99.8% |
| `ph` | 75557 | 99.8% |
| `rd` | 56277 | 74.3% |
| `fm` | 43387 | 57.3% |
| `ety` | 34668 | 45.8% |
| `rel` | 5343 | 7.1% |
| senses with an example | 10276 of 103422 | 9.9% |
| senses with tags | 37410 of 103422 | 36.2% |
| senses with synonyms | 11988 of 103422 | 11.6% |
| entries with any example (sense or Tatoeba) | 8521 | 11.3% |

Links to words the pack lacks, dropped: 19495.

## Skipped by the converter, by reason

* 409033: form dropped: not in the language's script (e.g. itai, no-table-tags, l, itakaro, itaku)
* 3421: form dropped: the source marked it with an error- tag (e.g. 合う, 合われました, 合われませんでした, 合わせました, 合わせませんでした)
* 2152: record dropped: no usable sense (e.g. 馬, 月, 月, 愛, 青)
* 1417: sense dropped: tagged archaic (e.g. 月, 月, 月, 愛, 青)
* 1304: form not kept: its base word is not an entry (e.g. 車 -> 車海老, 車 -> 車懸, 車 -> 手車, 月 -> 月囲い, あい -> 合い服)
* 682: sense dropped: tagged obsolete (e.g. 痛い, 馬, 車, 月, あれ)
* 499: sense dropped: tagged rare (e.g. 明日, 漢, 神, 神, 人間)
* 467: record dropped: headword not in the language's script (e.g. GDP, GUI, OS, AD, ISBN)
* 262: sense dropped: no gloss (e.g. 東, 伴, 促, 俣, 俤)
* 252: sense dropped: tagged derogatory (e.g. あれ, 俺, 夷, 夷, 尼)
* 145: example dropped: a blocked word, link or number (e.g. 死ぬ, 兆, 分, 夜, 春)
* 92: sense dropped: tagged vulgar (e.g. 具, 女, 屁, 己, 我)
* 36: sense dropped: tagged proscribed (e.g. 白金, 違い, 羚羊, 基盤, 絵柄)
* 35: sense dropped: tagged nonstandard (e.g. 婿, 筵, ろうまじ, 他人事, とんでもありません)
* 33: sense dropped: tagged offensive (e.g. 躄, ネカマ, ネグロ, ニグロ, 瘋癲)
* 21: sense dropped: tagged misspelling (e.g. こんにちわ, つく, 羅漢, 来々週, 来来週)
* 10: sense dropped: tagged slur (e.g. イエロー, ニダ, 怪鮮人, 不逞鮮人, チョッパリ)
* 2: gloss holds unparsed markup (e.g. 絶する, 掛絡)

## Not covered by the engines

* 162: engine error: CannotRead (e.g. 乾, 他, 棍, 機, 穣, 華, 華, 鍼, 鰚, 朝寝坊)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.

## Notes of this build (2026-12-05)

* **Status: Sourced: Wiktionary.** No native review, no Tatoeba: a Japanese sentence has no spaces, so Tatoeba sentences cannot be linked to words; the only examples are Wiktionary's own (filtered by the block lists, `--audit-blocklist` 0 hits).
* Built with main's tools (709fbc075) and config only: `engines.reading_source: "head_template"` (the kana reading `rd` is Wiktionary's head-template reading, or the ruby of the headword's own form row; the IPA and the narrow form are the app's engine's output made from that reading), `search.kana_fold: true`, `collation.sort: "codepoint-nfc"`.
* Reading: 55,479 of the 55,635 headwords with a Han character (99.72%) have a kana reading; the other 156 (乾, 他, 棍, 機, 日向, 朝寝坊, ...) have a head template that is no kana and no ruby row, and ship without reading and IPA. Kana-only headwords carry `rd` only when it differs (798 entries). IPA: 75,557 of 75,719 entries (99.79%), the 162 left are the engine's `CannotRead`.
* Headwords with `ー` (4,839) and `々` (193) are kept; romaji rows are dropped (409,033 form rows outside the scripts).
