# Build report: Mandarin Chinese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Chinese/kaikki.org-dictionary-Chinese.jsonl`, 1214692243 bytes, Last-Modified Fri, 30 Oct 2026 23:19:14 GMT, fetched 2026-12-05; 328919 lines read, 184137 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 79.7 s | 33.8 MB |
| convert | 18.7 s | 535.4 MB |
| normalise | 4.4 s | 373.8 MB |
| validate entries | 3.2 s | 33.8 MB |
| build | 10.5 s | 452.2 MB |

## Counts

* Entries: 131261; forms rows: 25682; search keys: 214926; English gloss words: 43772.
* From the converter: {'records_read': 184137, 'entries': 131261, 'form_rows_added_from_form_records': 2665, 'form_records_already_in_table': 1756, 'form_records_unresolved': 2988, 'senses_bare_form_pointer': 51, 'headwords_replaced_by_the_tagged_form': 93156, 'soft_redirect_spellings_added': 5, 'soft_redirect_variant_pages_not_used': 1330}

## Size

* Pack: 8873594 bytes in 143 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 1010285}.
* By part (bytes): {'e': 6407477, 'i': 1345361, 'NOTICE.md': 1526, 'manifest.json': 34765, 'g': 1084127, 'LICENSE.txt': 338}.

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
| senses with an example | 14831 of 176167 | 8.4% |
| senses with tags | 67185 of 176167 | 38.1% |
| senses with synonyms | 36283 of 176167 | 20.6% |
| entries with any example (sense or Tatoeba) | 11953 | 9.1% |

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
* 1268: sense dropped: tagged derogatory (e.g. 狗, 狗, 狗, 狗, 狗)
* 1172: sense dropped: tagged xiang (e.g. 㑲, 下, 乖, 傫, 傫)
* 970: sense dropped: tagged teochew (e.g. 赤, 層, 激, 激, 東)
* 870: sense dropped: tagged jin (e.g. 日, 日, 下, 下, 他)
* 531: sense dropped: tagged classical (e.g. 月, 安全, 水, 漢, 二)
* 530: sense dropped: tagged gan (e.g. 倈, 凼, 卡, 啷, 圞)
* 300: example dropped: a blocked word, link or number (e.g. 馬, 馬, 萬, 萬, 交)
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
* 4: sense dropped: tagged nonstandard (e.g. 冰冰面, 彪彪面, 附例, 赞口不绝)
* 4: gloss holds unparsed markup (e.g. 爱斯不难读, 万国新语, 肋间内肌, 用在刀刃上)
* 3: sense dropped: tagged zhangzhou (e.g. 象杯, 𫧃䆀, 蠓仔薰)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.

## Notes of this build (2026-12-05)

* **Status: Sourced: Wiktionary.** No native review, no Tatoeba: Han text has no spaces, so Tatoeba sentences cannot be linked to words; the only examples are Wiktionary's own (filtered by the block lists, `--audit-blocklist` 0 hits). No reading and no IPA (`engines.reading` false: pinyin is a romanisation, and the app's engine reads pinyin, not Han).
* **Built with an unmerged tool change** (branch `tools/zh-headword-form-fix`, on top of main 709fbc075): the merged `filters.headword_form` makes a form row tagged `alternative` the headword (3,462 records), turns variant Simplified rows into `hf`, and counts a record whose senses were all dropped by tag as a soft-redirect page. Rebuild with main's tools once that change has merged; the pack should then be identical.
* Headword: the Simplified spelling (93,156 records take the Simplified form row of the Kaikki page; Simplified single hanzi come from soft-redirect pages that Wiktionary's own aligned Simplified words confirm, and, where the extract has no such page, from those aligned words alone when one hanzi has at least 3 words and 80% of them). `hf`: the Traditional page title (75,096 spellings on 74,998 entries: 73,058 multi-character words and 1,940 single hanzi).
* Single hanzi are the part of speech `char` (shown as "character"), kept because the source gives them no other part of speech.
* Cantonese, Hokkien, Min, Hakka, Wu, Xiang, Gan, Jin, Teochew and the other Sinitic varieties the extract mixes in are dropped by sense tag (see the skip table), and `classical` (Literary Chinese) too.
