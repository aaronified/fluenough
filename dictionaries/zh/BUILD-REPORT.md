# Build report: Mandarin Chinese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Chinese/kaikki.org-dictionary-Chinese.jsonl`, 1214692243 bytes, Last-Modified Fri, 30 Oct 2026 23:19:14 GMT, fetched 2026-12-05; 328919 lines read, 184137 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 75.7 s | 33.9 MB |
| convert | 46.9 s | 536.4 MB |
| normalise | 4.4 s | 374.1 MB |
| validate entries | 3.2 s | 34.0 MB |
| build | 9.5 s | 452.2 MB |

## Counts

* Entries: 131261; forms rows: 25682; search keys: 214926; English gloss words: 43773.
* From the converter: {'records_read': 184137, 'entries': 131261, 'form_rows_added_from_form_records': 2665, 'form_records_already_in_table': 1756, 'form_records_unresolved': 2988, 'senses_bare_form_pointer': 51, 'headwords_replaced_by_the_tagged_form': 93156, 'soft_redirect_spellings_added': 5, 'soft_redirect_pages_not_confirmed': 1517}

## Size

* Pack: 8873355 bytes in 143 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 1010278}.
* By part (bytes): {'e': 6407232, 'i': 1345361, 'NOTICE.md': 1526, 'manifest.json': 34763, 'g': 1084135, 'LICENSE.txt': 338}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 131261 | 100.0% |
| `p` | 131261 | 100.0% |
| `s` | 131261 | 100.0% |
| `g` | 29 | 0.0% |
| `fm` | 17567 | 13.4% |
| `ety` | 13907 | 10.6% |
| `rel` | 17615 | 13.4% |
| senses with an example | 14828 of 176167 | 8.4% |
| senses with tags | 67185 of 176167 | 38.1% |
| senses with synonyms | 36283 of 176167 | 20.6% |
| entries with any example (sense or Tatoeba) | 11950 | 9.1% |

Links to words the pack lacks, dropped: 199291.

## Skipped by the converter, by reason

* 41777: record dropped: no usable sense (e.g. 犬, 馬, 西, 間, 青)
* 16617: sense dropped: tagged hokkien (e.g. 馬, 青, 青, 赤, 赤)
* 11035: sense dropped: tagged cantonese (e.g. 馬, 馬, 西, 西, 西)
* 8609: sense dropped: no gloss (e.g. 国, 数, 车, 马, 猫)
* 5589: sense dropped: tagged min (e.g. 犬, 青, 人, 人, 人)
* 3018: sense dropped: tagged hakka (e.g. 愛, 人, 㓾, 下, 乜)
* 2988: form not kept: its base word is not an entry (e.g. 馬 -> 馬祖, 馬 -> 马祖, 馬 -> 馬來西亞, 馬 -> 马来西亚, 馬 -> 馬克思)
* 2735: sense dropped: tagged archaic (e.g. 愛, 水, 文, 㒒, 下)
* 1941: sense dropped: tagged obsolete (e.g. 間, 間, 青, 青, 朝)
* 1745: record dropped: headword not in the language's script (e.g. book, GDP, A, A, A)
* 1736: sense dropped: tagged wu (e.g. 下, 乃, 亮, 介, 介)
* 1533: soft redirect not kept: Wiktionary's Simplified rows do not confirm it (e.g. 悪, 説, 伝, 冖, 㐅)
* 1268: sense dropped: tagged derogatory (e.g. 狗, 狗, 狗, 狗, 狗)
* 1172: sense dropped: tagged xiang (e.g. 㑲, 下, 乖, 傫, 傫)
* 970: sense dropped: tagged teochew (e.g. 赤, 層, 激, 激, 東)
* 870: sense dropped: tagged jin (e.g. 日, 日, 下, 下, 他)
* 531: sense dropped: tagged classical (e.g. 月, 安全, 水, 漢, 二)
* 530: sense dropped: tagged gan (e.g. 倈, 凼, 卡, 啷, 圞)
* 306: example dropped: a blocked word, link or number (e.g. 馬, 馬, 萬, 萬, 交)
* 273: sense dropped: tagged hainanese (e.g. 爽快, 爽快, 儂, 儂, 分)
* 235: sense dropped: tagged vulgar (e.g. 入, 上, 噴, 失, 小)
* 181: form dropped: not in the language's script (e.g. 𲎰, ⺗, 𲓜, 𲓜, 𲟱)
* 151: sense dropped: tagged rare (e.g. 漢, 漢, 㑳, 僜, 卌)
* 133: sense dropped: tagged taishanese (e.g. 人, 乃, 偌, 善, 嚀)
* 83: sense dropped: tagged huizhou (e.g. 朝, 揵, 皮, 硬, 青菜)
* 77: sense dropped: tagged pinghua (e.g. 亞, 呻, 撓, 更, 翳)
* 74: sense dropped: tagged offensive (e.g. 呸, 死, 死, 默, 泼妇)
* 59: sense tag removed: an error- tag (e.g. 傻: error-lua-timeout, 儕: error-lua-timeout, 冒: error-unknown-tag, 冒: error-unknown-tag, 啖: error-lua-timeout)
* 56: sense dropped: tagged misspelling (e.g. 吹, 在, 範, 苯, 茨)
* 48: sense dropped: tagged xiamen (e.g. 哄, 枴, 躇, 飲, 䆀手)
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

## Verification (2026-12-05, main b7aa6f379 tools)

* Entries 131261 (as the earlier patched build), forms 25682, `char` entries 14357 (1952 with an `hf`), `hf` on 74998 entries (57.1%). No reading, no IPA (own script only).
* Headwords are Simplified: 你好 (no `亻尔女子`), 学校 (`hf` 學校 and 校名: see the source error below; no 学较), 电话 (電話), 马 (馬), 国 (國), 关 (關), 西 a plain `char` (not 卤), 伯 (no 陌 or 迫 `hf`), 笑 its own entry. No Traditional headword 馬, 國, 關, 學校, 電話. Entries are in the collator's key order (punctuation skipped at the first level, as the tool documents).
* A random 30 of the entries with an `hf`: 29 have every `hf` as a page title of the source whose Simplified row is the headword; the 30th (秋, hf 鞦) is a single-hanzi soft-redirect page. Every `hf` of the whole pack is a source page title.
* Dialect senses: 16617 Hokkien, 11035 Cantonese, 5589 Min, 3018 Hakka, 1736 Wu, 1172 Xiang and others dropped by tag; no sense in the pack still carries such a tag.
* Jump list: 98 common hanzi plus `#`, none dead, each at its first entry.
* Test searches: 10 of 10 pass. Block-list audit: 0 examples hit.
* Known source errors (Wiktionary's Simplified row of the page names another word): 学校 takes the sense "school name" and `hf` 校名 from the page 校名; 万难 takes 晚婚 ("late marriage"). Both are in the source data; the tool cannot tell them from real homographs without a Traditional-Simplified table. A few dozen entries merge several Traditional spellings of one Simplified word (发 發/髮), which is correct.
* Examples: 27189 on 11950 entries; Wiktionary's own, with the Simplified and Traditional text of one sentence often both kept. No Tatoeba.
