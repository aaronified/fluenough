# Build report: Japanese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Japanese/kaikki.org-dictionary-Japanese.jsonl`, 387569265 bytes, Last-Modified Fri, 30 Oct 2026 23:06:33 GMT, fetched 2026-12-05; 200030 lines read, 86156 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 24.4 s | 27.2 MB |
| convert | 18.7 s | 613.9 MB |
| normalise | 6.6 s | 595.7 MB |
| validate entries | 2.7 s | 27.8 MB |
| build | 16.5 s | 705.5 MB |

## Counts

* Entries: 75719; forms rows: 600679; search keys: 562269; English gloss words: 39270.
* From the converter: {'records_read': 86156, 'entries': 75719, 'form_rows_added_from_form_records': 2570, 'form_records_already_in_table': 1399, 'form_records_unresolved': 1304, 'senses_bare_form_pointer': 37}

## Size

* Pack: 11167681 bytes in 95 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 728539}.
* By part (bytes): {'e': 7821816, 'i': 2586073, 'NOTICE.md': 1737, 'manifest.json': 29186, 'g': 728539, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 75719 | 100.0% |
| `p` | 75719 | 100.0% |
| `s` | 75719 | 100.0% |
| `g` | 16 | 0.0% |
| `ipa` | 75506 | 99.7% |
| `ph` | 75506 | 99.7% |
| `rd` | 55459 | 73.2% |
| `fm` | 43387 | 57.3% |
| `ety` | 34668 | 45.8% |
| `rel` | 5343 | 7.1% |
| senses with an example | 10269 of 103422 | 9.9% |
| senses with tags | 37410 of 103422 | 36.2% |
| senses with synonyms | 11988 of 103422 | 11.6% |
| entries with any example (sense or Tatoeba) | 8515 | 11.2% |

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
* 146: example dropped: a blocked word, link or number (e.g. 死ぬ, 兆, 分, 夜, 春)
* 92: sense dropped: tagged vulgar (e.g. 具, 女, 屁, 己, 我)
* 36: sense dropped: tagged proscribed (e.g. 白金, 違い, 羚羊, 基盤, 絵柄)
* 35: sense dropped: tagged nonstandard (e.g. 婿, 筵, ろうまじ, 他人事, とんでもありません)
* 33: sense dropped: tagged offensive (e.g. 躄, ネカマ, ネグロ, ニグロ, 瘋癲)
* 21: sense dropped: tagged misspelling (e.g. こんにちわ, つく, 羅漢, 来々週, 来来週)
* 15: example text cut to its first line (romaji and English lines dropped) (e.g. 次, 袖, 身, できる, 押す)
* 13: example dropped: translation holds a newline (romaji or English lines) (e.g. くらい, 危ない, ちかっぱい, カップル, 代える)
* 10: sense dropped: tagged slur (e.g. イエロー, ニダ, 怪鮮人, 不逞鮮人, チョッパリ)
* 5: example dropped: no Japanese text on its first line (e.g. 道, 枕詞, 内台, 海老蟹, 青二才)
* 2: gloss holds unparsed markup (e.g. 絶する, 掛絡)
* 1: etymology cleaned: template remnants removed (e.g. 柊)
* 1: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. 括弧: a bracket (generically any of "(", ")", "[", "]", "{", "}", )

## Not covered by the engines

* 190: no source reading and the headword is not kana (e.g. 乾, 他, 棍, 機, 穣, 華, 華, 鍼, 鰚, 朝寝坊)
* 23: engine error: CannotRead (e.g. 一ヶ月, ヶ, ヶ, 二ヶ月, 三ヶ月, 四ヶ月, 六ヶ月, ヵ, 八ヶ月, ヶ月)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.

## Verification (2026-12-05, main b7aa6f379 tools)

* Reading `rd` on 55459 of 75719 entries (73.2%); on 55421 of 55626 headwords with kanji (99.6%). IPA 75506 (99.7%); 213 without (engine could not read; no IPA is shipped without a reading). No Latin letter in any `rd`.
* Mixed kanji-and-kana headwords: 11163, 11076 with a reading (87 have none in the source). Truncation check (every headword's own kana, in order, inside `rd` after katakana to hiragana, は/へ/を/ヶ/ヴ/ー allowed to differ): 0 violations. アッシー君 あっしいくん, コーリャン酒 こうりゃんしゅ, 除夜の鐘 じょやのかね, お世話をする おせわをする, 1ミリ いちミリ.
* Examples: 11644 on 8177 entries; none holds a newline or has no Japanese on its first line (15 cut to their first line, 13 dropped for a newline in the translation, 5 dropped for no Japanese). No Tatoeba (Han text has no spaces): Wiktionary examples only.
* Jump letters: 152 plus `#`, none dead, each at its first entry.
* Test searches: 17 of 17 pass. Block-list audit: 0 examples hit.
* Known limit: a homograph has one reading (the first the source gives).
