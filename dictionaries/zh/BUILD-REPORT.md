# Build report: Mandarin Chinese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Chinese/kaikki.org-dictionary-Chinese.jsonl`, 1214692243 bytes, Last-Modified Fri, 30 Oct 2026 23:19:14 GMT, fetched 2026-12-05; 328919 lines read, 184137 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 75.7 s | 33.9 MB |
| convert | 42.1 s | 534.0 MB |
| normalise | 4.3 s | 373.9 MB |
| validate entries | 3.0 s | 33.9 MB |
| build | 11.8 s | 453.3 MB |

## Counts

* Entries: 131181; forms rows: 25639; search keys: 214782; English gloss words: 43747.
* From the converter: {'records_read': 184137, 'entries': 131181, 'form_rows_added_from_form_records': 2660, 'form_records_already_in_table': 1756, 'form_records_unresolved': 2990, 'senses_bare_form_pointer': 51, 'headwords_replaced_by_the_tagged_form': 93153, 'soft_redirect_spellings_added': 4, 'soft_redirect_pages_not_confirmed': 1498}

## Size

* Pack: 8849991 bytes in 143 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 1010892}.
* By part (bytes): {'e': 6385416, 'i': 1344392, 'NOTICE.md': 1526, 'manifest.json': 34554, 'g': 1083765, 'LICENSE.txt': 338}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 131181 | 100.0% |
| `p` | 131181 | 100.0% |
| `s` | 131181 | 100.0% |
| `g` | 29 | 0.0% |
| `fm` | 17547 | 13.4% |
| `ety` | 13886 | 10.6% |
| `rel` | 17605 | 13.4% |
| senses with an example | 14652 of 176051 | 8.3% |
| senses with tags | 67139 of 176051 | 38.1% |
| senses with synonyms | 36259 of 176051 | 20.6% |
| entries with any example (sense or Tatoeba) | 11824 | 9.0% |

Links to words the pack lacks, dropped: 199219.

## Skipped by the converter, by reason

* 41251: record dropped: no usable sense (e.g. 犬, 馬, 西, 間, 青)
* 16586: sense dropped: tagged hokkien (e.g. 馬, 青, 青, 赤, 赤)
* 10463: sense dropped: tagged cantonese (e.g. 馬, 馬, 西, 西, 西)
* 8568: sense dropped: no gloss (e.g. 国, 数, 车, 马, 猫)
* 5579: sense dropped: tagged min (e.g. 犬, 青, 人, 人, 人)
* 3007: sense dropped: tagged hakka (e.g. 愛, 人, 㓾, 下, 乜)
* 2990: form not kept: its base word is not an entry (e.g. 馬 -> 馬祖, 馬 -> 马祖, 馬 -> 馬來西亞, 馬 -> 马来西亚, 馬 -> 馬克思)
* 2734: sense dropped: tagged archaic (e.g. 愛, 水, 文, 㒒, 下)
* 2552: gloss cleaned: filters.gloss_sub (e.g. 馬: horse (Classifier: 匹 m c; 隻／只 m c h mn; 條／条 h), 車: land vehicle; (specifically) car (Classifier: 輛／辆 m; 部 m c; , 車: machine; rig; engine; motor; locomotive; tractor; truck; lor, 車: chariot; rook: 🩫 (Classifier: 隻／只 c), 月: moon (Classifier: 輪／轮 m))
* 1940: sense dropped: tagged obsolete (e.g. 間, 間, 青, 青, 朝)
* 1736: sense dropped: tagged wu (e.g. 下, 乃, 亮, 介, 介)
* 1710: record dropped: headword not in the language's script (e.g. book, GDP, A, A, A)
* 1514: soft redirect not kept: Wiktionary's Simplified rows do not confirm it (e.g. 悪, 説, 伝, 冖, 㐅)
* 1268: sense dropped: tagged derogatory (e.g. 狗, 狗, 狗, 狗, 狗)
* 1204: example dropped: a blocked word, link or number (e.g. 馬, 馬, 人, 人, 人)
* 1168: sense dropped: tagged xiang (e.g. 㑲, 下, 乖, 傫, 傫)
* 966: sense dropped: tagged teochew (e.g. 赤, 層, 激, 激, 東)
* 870: sense dropped: tagged jin (e.g. 日, 日, 下, 下, 他)
* 666: record dropped: headword matches filters.headword_drop (e.g. 佢, 冇, 冇, 冇, 冇)
* 531: sense dropped: tagged classical (e.g. 月, 安全, 水, 漢, 二)
* 529: sense dropped: tagged gan (e.g. 倈, 凼, 卡, 啷, 圞)
* 273: sense dropped: tagged hainanese (e.g. 爽快, 爽快, 儂, 儂, 分)
* 235: sense dropped: tagged vulgar (e.g. 入, 上, 噴, 失, 小)
* 160: form dropped: not in the language's script (e.g. ⺗, ⿻屮⿱⿻⿰コ匚一冂, ⼩, For pronunciation and definitions of 蜋 – see 螂. ., ⻍)
* 150: sense dropped: tagged rare (e.g. 漢, 漢, 㑳, 僜, 卌)
* 131: sense dropped: tagged taishanese (e.g. 人, 乃, 偌, 善, 嚀)
* 83: sense dropped: tagged huizhou (e.g. 朝, 揵, 皮, 硬, 青菜)
* 76: sense dropped: tagged pinghua (e.g. 亞, 呻, 撓, 更, 翳)
* 74: sense dropped: tagged offensive (e.g. 呸, 死, 死, 默, 泼妇)
* 58: sense tag removed: an error- tag (e.g. 傻: error-lua-timeout, 儕: error-lua-timeout, 冒: error-unknown-tag, 冒: error-unknown-tag, 啖: error-lua-timeout)
* 56: sense dropped: tagged misspelling (e.g. 吹, 在, 範, 苯, 茨)
* 48: sense dropped: tagged xiamen (e.g. 哄, 枴, 躇, 飲, 䆀手)
* 47: sense dropped: its gloss matches filters.drop_gloss_patterns (e.g. 去: what the hell; what; damn; fuck, 尻: to fuck, 尻: to masturbate; to jerk off, 戳: to fuck; to have sex with, 搞: to have sex; to fuck)
* 44: sense dropped: tagged proscribed (e.g. 喳, 闕, 衣服, 白金, 白金)
* 38: sense dropped: tagged quanzhou (e.g. 刮, 挐, 緝, 巴刹, 火萤)
* 25: soft redirect not kept: its target is not an entry (e.g. 偬 -> 傯, 笕 -> 筧, 缜 -> 縝, 莹 -> 瑩, 讵 -> 詎)
* 17: sense dropped: tagged slur (e.g. 轮子, 生番, 倭寇, 阿三, 二鬼子)
* 15: sense dropped: tagged shanghainese (e.g. 歇, 麻将, 䐁, 我伲, 因得)
* 6: sense dropped: tagged pejorative (e.g. 得意, 毛子, 毛子, 油水, 厂妹)
* 4: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. 括弧: brackets; parentheses: brackets in general (any of "(", ")",, 奇變偶不變，符號看象限: An aid for simplifying expressions involving trigonometric f, 奇變偶不變，符號看象限: An aid for simplifying expressions involving trigonometric f, 奇變偶不變，符號看象限: An aid for simplifying expressions involving trigonometric f)
* 4: sense dropped: tagged nonstandard (e.g. 冰冰面, 彪彪面, 附例, 赞口不绝)
* 4: gloss holds unparsed markup (e.g. 爱斯不难读, 万国新语, 肋间内肌, 用在刀刃上)
* 3: sense dropped: tagged zhangzhou (e.g. 象杯, 𫧃䆀, 蠓仔薰)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
