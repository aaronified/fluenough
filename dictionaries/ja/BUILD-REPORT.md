# Build report: Japanese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Japanese/kaikki.org-dictionary-Japanese.jsonl`, 387569265 bytes, Last-Modified Fri, 30 Oct 2026 23:06:33 GMT, fetched 2026-12-05; 200030 lines read, 86156 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 24.4 s | 27.2 MB |
| convert | 19.5 s | 597.2 MB |
| normalise | 6.9 s | 592.6 MB |
| validate entries | 2.4 s | 27.6 MB |
| build | 16.5 s | 706.1 MB |

## Counts

* Entries: 75643; forms rows: 600497; search keys: 562102; English gloss words: 39234.
* From the converter: {'records_read': 86156, 'entries': 75643, 'form_rows_added_from_form_records': 2568, 'form_records_already_in_table': 1399, 'form_records_unresolved': 1306, 'senses_bare_form_pointer': 36}

## Size

* Pack: 11151724 bytes in 95 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 727518}.
* By part (bytes): {'e': 7807773, 'i': 2585221, 'NOTICE.md': 1737, 'manifest.json': 29145, 'g': 727518, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 75643 | 100.0% |
| `p` | 75643 | 100.0% |
| `s` | 75643 | 100.0% |
| `g` | 16 | 0.0% |
| `ipa` | 75430 | 99.7% |
| `ph` | 75430 | 99.7% |
| `rd` | 55430 | 73.3% |
| `fm` | 43365 | 57.3% |
| `ety` | 34641 | 45.8% |
| `rel` | 5340 | 7.1% |
| senses with an example | 10189 of 103275 | 9.9% |
| senses with tags | 37370 of 103275 | 36.2% |
| senses with synonyms | 11967 of 103275 | 11.6% |
| entries with any example (sense or Tatoeba) | 8448 | 11.2% |

Links to words the pack lacks, dropped: 19469.

## Skipped by the converter, by reason

* 408818: form dropped: not in the language's script (e.g. itai, no-table-tags, l, itakaro, itaku)
* 3421: form dropped: the source marked it with an error- tag (e.g. 合う, 合われました, 合われませんでした, 合わせました, 合わせませんでした)
* 2217: record dropped: no usable sense (e.g. 馬, 月, 月, 愛, 青)
* 1417: sense dropped: tagged archaic (e.g. 月, 月, 月, 愛, 青)
* 1306: form not kept: its base word is not an entry (e.g. 車 -> 車海老, 車 -> 車懸, 車 -> 手車, 月 -> 月囲い, あい -> 合い服)
* 682: sense dropped: tagged obsolete (e.g. 痛い, 馬, 車, 月, あれ)
* 499: sense dropped: tagged rare (e.g. 明日, 漢, 神, 神, 人間)
* 467: record dropped: headword not in the language's script (e.g. GDP, GUI, OS, AD, ISBN)
* 262: sense dropped: no gloss (e.g. 東, 伴, 促, 俣, 俤)
* 252: sense dropped: tagged derogatory (e.g. あれ, 俺, 夷, 夷, 尼)
* 245: example dropped: a blocked word, link or number (e.g. あく, 死ぬ, 兆, 分, 夜)
* 128: sense dropped: its gloss matches filters.drop_gloss_patterns (e.g. 行く: イく: (slang) to have an orgasm, to come, to cum, 柄: 穎: (archaic) an ear of grain, particularly of rice, 敵: 的: (historical) in the red-light district, a term of referen, 敵: 的: (historical, chiefly Kansai, somewhat derogatory) (by ext, 敵: 的: (historical, chiefly Kansai, somewhat derogatory) (by ext)
* 92: sense dropped: tagged vulgar (e.g. 具, 女, 屁, 己, 我)
* 36: sense dropped: tagged proscribed (e.g. 白金, 違い, 羚羊, 基盤, 絵柄)
* 35: sense dropped: tagged nonstandard (e.g. 婿, 筵, ろうまじ, 他人事, とんでもありません)
* 33: sense dropped: tagged offensive (e.g. 躄, ネカマ, ネグロ, ニグロ, 瘋癲)
* 21: sense dropped: tagged misspelling (e.g. こんにちわ, つく, 羅漢, 来々週, 来来週)
* 19: record dropped: headword matches filters.headword_drop (e.g. セッ○ス, ち○ぽ, ま○こ, ち○こ, お○んこ)
* 15: example text cut to its first line (romaji and English lines dropped) (e.g. 次, 袖, 身, できる, 押す)
* 13: example dropped: translation holds a newline (romaji or English lines) (e.g. くらい, 危ない, ちかっぱい, カップル, 代える)
* 10: sense dropped: tagged slur (e.g. イエロー, ニダ, 怪鮮人, 不逞鮮人, チョッパリ)
* 6: etymology cleaned: [[...]] links reduced to their text (e.g. 朝に道を聞かば夕べに死すとも可なり, 燕雀安んぞ鴻鵠の志を知らんや, 犬に論語, 一昨日来い, 高嶺の花)
* 5: example dropped: no Japanese text on its first line (e.g. 道, 枕詞, 内台, 海老蟹, 青二才)
* 2: gloss holds unparsed markup (e.g. 絶する, 掛絡)
* 1: etymology cleaned: template remnants removed (e.g. 柊)
* 1: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. 括弧: a bracket (generically any of "(", ")", "[", "]", "{", "}", )
* 1: gloss cleaned: filters.gloss_sub (e.g. 不器用者: bungler, blunderer, screwup, fuckup)

## Not covered by the engines

* 190: no source reading and the headword is not kana (e.g. 乾, 他, 棍, 機, 穣, 華, 華, 鍼, 鰚, 朝寝坊)
* 23: engine error: CannotRead (e.g. 一ヶ月, ヶ, ヶ, 二ヶ月, 三ヶ月, 四ヶ月, 六ヶ月, ヵ, 八ヶ月, ヶ月)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
