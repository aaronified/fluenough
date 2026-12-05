# Dictionary: Mandarin Chinese (`zh`)

Source of truth: this wiki page. Build notes of the Mandarin Chinese dictionary pack, built 2026-12-05 and **rebuilt 2026-12-05 with main's merged tools** (`python3 tools/dictionary_run.py zh`; tool PR #1939 made the headword fixes below). Config: [tools/dictionary_langs/zh.yaml](https://github.com/aaronified/fluenough/blob/dict/batch6-config/tools/dictionary_langs/zh.yaml), branch `dict/batch6-config` (batch 5's config on main, #1945, plus the Unicode fix below); pack on branch `dict/batch5-pack` (with Japanese; no pull request opened yet). Earlier builds: `dict/zh-config3` and `dict/zh-pack3` (built with the unmerged patch), `dict/zh-config`. Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary.** No native review (owner, 2026-12-04: the pack is Wiktionary content and needs no check). **No Tatoeba**: Han text has no spaces, so Tatoeba sentences cannot be linked to words, and Tatoeba's `cmn` is about half Traditional; the only examples are Wiktionary's own. **No reading and no IPA**.

**Rebuilt with main's tools: not blocked any more.** The patch the first build waited for is merged (#1939), and the pack now builds with main only. It is the same as the patched build: 131,261 entries, 14,357 `char`, `hf` on 57.1%. Checked on the rebuilt pack: headwords are Simplified (30 random entries read; 你好 not `亻尔女子`; 西 a plain `char`, not 卤; 学校 without 学较; 伯 without 陌 or 迫; 马 `hf` 馬; 国 `hf` 國; 关 `hf` 關 and 笑 its own entry); no Traditional headword 馬, 國, 關, 學校 or 電話; of 30 random entries with an `hf`, every `hf` is a page title of the source whose Simplified row is the headword (29), or a soft page (1); no sense carries a Cantonese, Hokkien, Min, Hakka or Wu tag; the 10 test searches pass; the block-list audit finds 0. The "tool change needed" section below is kept as the record of what #1939 fixed.

## What changed, and the current numbers (batch 6, 2026-12-05)

**Current numbers (these supersede the older tables below):** entries **131,181**, senses 176,051, `hf` 75,054 spellings on 74,957 entries (57.1%), forms rows 25,639 on 17,547 entries, search keys 214,782, gloss words 43,747, examples 26,860 on 11,824 entries (Wiktionary's own; no Tatoeba), pack 8,849,991 bytes in 143 files (largest 1,010,892, the gloss index). Parts of speech: noun 70,587, verb 26,198, `char` 14,328, phrase 8,335, adj 7,956, adv 1,911, proverb 649, intj 306, pron 248, conj 240, `clf` 149, num 125, prep 79, part 30, postp 27, det 13. Built from the same extract (2026-10-30) with main's tools including #1949.

**What changed since the first rebuild**

* Batch 7 review fixes (section below): dialect codes after classifiers, description-sequence and Cantonese headwords, Cantonese and killing examples, explicit glosses, the English placeholder example translation.
* **Batch 6, CI failure on the pack pull request (#1946), job "Dictionaries: validate".** CI's Python (`setup-python` 3.12, CPython 3.12.16) carries Unicode **15.0**; the local build ran on a newer Python (Unicode 15.1). **CJK Extension I** (U+2EBF0 to U+2EE5F, added in 15.1) therefore has no name and is not a letter there, so eight headwords made only of such characters failed "headword is not in the language's script ['CJK']" and "out of collation order" (U+2EC35, U+2EC5A, U+2EC63, U+2EC79, U+2ECA2, U+2ED99, U+2EDDB, U+2EE39), and two headwords that merely contained one (右 and 左 with U+2EDD7) sorted differently ("out of collation order": the collation key skips what is not a letter or digit). The validator is unchanged. Fix, config only: `headword_drop` also matches a headword containing a character of `[U+2EBF0-U+2EE5F]` (and of CJK Extension J, U+323B0 to U+3347F, Unicode 17, which no available Python knows), and `form_strip` cuts a whole form row that contains one (the empty form is skipped). Removed: **12 entries** (the 10 headwords above plus two with Extension J, `U+323BF们` and `U+32EEF苳`), **14 form rows** (3 of them with such a character and the rest rows of the removed entries) and 5 `hf` spellings (of removed entries); 3 entries appear that the Python-3.13 build lacks (舰, 轰, 顾: see the odd note below). Entries 131,190 to 131,181.
* How CI-compatibility was checked: the pack was built and validated with **Python 3.12** (`python3.12 tools/dictionary_run.py zh ...`, Unicode 15.0, the same as CI), then the whole `dictionaries/` tree was validated with `python3.12 tools/dictionary_validate.py --all dictionaries --index skip`, the CI command (all packs ok); the pack also validates on Python 3.13 (Unicode 15.1). A scan of every field of the pack for characters that are unassigned in Unicode 15.0 finds only four occurrences, all inside the etymology text of four kept entries (席 度 庶 with U+327C1, 暴 with U+2ECA1; not letters, so they cannot fail a script or order check); no headword, form or `hf` holds one.

**Known limits (zh)**

* No reading, no IPA, no pinyin (own script only), no Tatoeba.
* `examples.dedupe_by_translation` stays **off**: the tool keeps the Traditional copy of a sentence, so every example exists in both scripts until a tool change keeps the copy in the headword's script.
* Policy on anatomical words (owner may override): they stay, they are ordinary dictionary words (卵子 keeps "testicles; balls", "penis", "scrotum"); crude words and slang for the act, and a crude synonym at the end of a gloss list, are cut.
* Build with **Python 3.12** to reproduce this pack: on 3.13 (Unicode 15.1) the Simplified row of 艦, 轟 and 顧 is an Extension I character, the headword is dropped by the rule above, and the entries 舰, 轰 and 顾 (headword from the soft pages, `hf` the Traditional) do not appear. The 3.12 build keeps them, which is the better result.

## Review fixes (batch 7, 2026-12-05)

A Sonnet review of the batch 5 pack found data-quality defects. Fixed by **config plus the tools of PR #1949** (`filters.gloss_sub`, the English placeholder phrase; merge pending when this was built: the pack was built with main plus branch `tools/dictionary-batch-7`). Config `dict/batch5-config` (`zh.yaml`), pack `dict/batch5-pack`, same Wiktionary extract (2026-10-30). Numbers below supersede the older tables where they differ.

| Fix | Before | After |
|---|---|---|
| Dialect codes after a classifier (`gloss_sub`; `Classifier: 條／条 m c h mn-t`: m Mandarin, c Cantonese, mn Min Nan, h Hakka, mn-t Taiwanese Hokkien; the codes found in the pack are m c mn h mn-t w g x md j mb px) | 2,548 senses | 0 (the classifiers stay). The pattern is the one of the tools tests plus `mn-t mb md px`, which the data showed |
| Ideographic Description Sequence headwords (`^[⿰-⿿]`) | 21 | 0 |
| Cantonese headwords (`headword_drop`: 嘅 啱 咗 嚿 嚟 喺 冇 嘢 哋 咁 噉 佢 嗰 嘥 啲, and 睇 except 睇视) | 16 entries | 0 (617 source records matched; 37 had an entry) |
| Cantonese examples (`block_patterns`: those characters plus 睇 嬲 揾 咩 唔 㗎 嗮 𠺝 啫 攞, 乜 not before 斜, 大咪咪) | 345 examples | 0 (30 read: all Cantonese sentences) |
| Killing examples (`(?<!抹)[杀殺]`, as `ja` blocks 殺) | 44 more | 2 left (抹杀) |
| Explicit glosses (`drop_gloss_patterns`: blowjob, handjob, pussy, cunt, fuck, wank, creampie, fellatio, cunnilingus, "jerk off", "cum dumpster", ...) | 53 senses (34 entries lost every sense) | 0 |
| Senses tagged `Hong-Kong` | 1,242 | **left**: a 40-sense sample is mostly standard Chinese terms used in Hong Kong (软件, 三级片, 手令); only 3 hold a Cantonese character |
| `examples.dedupe_by_translation` | not set | **left off**: see the tool change below |

Kept on purpose, because Mandarin writes them: 揾 (wèn, "wipe"), 嬲 (niǎo, "tease"), 咩 (the sheep's bleat), 係 (the Traditional of 系), 咪, 喇, 嘛, 啦. The censored-headword pattern asked for (`[○●◎*]`) matches nothing in the Chinese extract (0 records), so it is not in the config.

Totals: entries 131,261 to **131,190** (71 removed: 21 description sequences, 16 Cantonese, 34 explicit), senses 176,167 to 176,060, `hf` 74,961 (57.1%), examples 27,189 to **26,862** on 11,825 entries, pack 8,850,953 bytes (about 8.8 MB gzipped as one archive). All 10 test searches pass, the block-list audit has 0 hits, the jump list (98 letters plus `#`) has no dead letter.

### Tool change needed for zh: keep the Simplified copy when examples are deduplicated

Wiktionary gives most examples twice, in Traditional and in Simplified, with one English translation. `examples.dedupe_by_translation: true` drops the second copy with the same translation, and the extract lists the Traditional copy first, so the pack kept **3,497 Traditional against 15 Simplified** examples (and 8,000 fewer examples). The headword script is Simplified, so the setting stays off until the tool keeps the copy written in the headword's script (for example by preferring the example whose text has no character of the pack's other-script forms). Until then every example exists in both scripts, as before.

Judgement call (the owner may override): anatomical words stay, so 卵子 keeps "testicles; balls", "penis" and "scrotum" (colloquial and dialectal senses from the source). A crude synonym at the end of a gloss list is cut and the sense stays (混球: "scoundrel; asshole; punk; jerk"). 口交 and the other "oral sex; blowjob" entries are gone because their glosses carry the word.

## Script taken and why

**Simplified Han**, the first script of the `zh` entry in `assets/languages.yaml` (owner, 2026-12-04: the headword is in the first script). `scripts: ["CJK"]` (Han letters are named `CJK UNIFIED IDEOGRAPH-xxxx`; the Unicode prefix is `CJK`, not `HAN`). The sourced **Traditional** spelling is carried as an other-script form (`hf`) and is a search key, so 電話 finds 电话 and 馬 finds 马. Glosses are English. `engines.reading` is false and there is no `engines.ipa`: pinyin is a romanisation (owner: own script only) and the app's engine reads pinyin, not Han (`CannotRead` on 水).

## How Simplified and Traditional are taken

The Kaikki `Chinese` extract titles a word by its **Traditional** spelling and gives the Simplified one in a form row tagged `Simplified-Chinese`. The reverse of `filters.script_forms`, so the config uses `filters.headword_form: {tag: "Simplified-Chinese", scripts: ["CJK"]}`: that row becomes the headword and the page title the `hf` (93,156 records). Rows tagged `Traditional-Chinese` are **variants** (other spellings and word orders), not `hf`, and are never used as such.

Single hanzi are different: their Simplified spelling is a separate soft-redirect page (`马` redirects to `馬`), not a form row, and the extract has such a page for only some characters (马 简 国 爱 汉 have one; 间 来 学 亚 have none, and 万 has a page of its own that is only about 万俟).

### Tool change needed for zh (done: merged as #1939)

Measured on the 2026-10-30 extract (328,919 lines, 184,137 kept). main's `headword_form` and soft-redirect pass give wrong results in four ways:

1. **A form tagged `alternative` (or `Second-Round-Simplified-Chinese`, a dialect, `obsolete`) is taken as the headword.** 3,463 records have a Simplified row only of that kind: 西 becomes the headword 卤, 馬 becomes 码, 你好 becomes `亻尔女子` (an Internet joke spelling; the test search `你好` fails), 歌 becomes 𬤐. Needed: take only a row whose tags are exactly the configured tag (93,414 of the 96,877 records with such a row).
2. **Further Simplified rows become `hf`** ("then further rows with the tag"): 学校 got `学较` (obsolete), 风餐露宿 got three word-order variants. Needed: the only `hf` of a swapped record is its page title.
3. **A record whose senses were all dropped by a tag counts as a soft-redirect page** if it has a `redirects` list (伯 "alternative form of 霸", obsolete, with `redirects: [陌, 迫]`), so unrelated characters became `hf` (伯 got 陌 and 迫). Needed: a soft page is a record none of whose source senses has a gloss.
4. **A single hanzi stays headed by its Traditional title** (the soft-redirect pass only adds an `hf`; `马` becomes an `hf` of the entry headed `馬`), against the owner's rule that the headword is Simplified. Needed: the soft page heads the entry of the page it points at and the Traditional title becomes the `hf` (entries of the same Simplified headword and part of speech are merged, 乾 and 幹 into 干, 發 and 髮 into 发). A soft page must be confirmed by Wiktionary's own data: the Simplified page and the Traditional page must be aligned in at least one multi-character word whose Simplified row differs (馬 and 马 in 马上; `关` redirects to 關 and to 笑, and only 關 aligns; Japanese `悪` to 惡 and the variant pages 囯 囻 圀 䆐 of 國 have no alignment and are not used: 1,330 soft links not used). Where the extract has no page at all (間, 來, 萬, 亞: 892 Traditional single hanzi), the headword is the one Simplified character that at least 3 words and 80% of the aligned words give (間 with 425 words gives 间), again only from Wiktionary's own Simplified rows, never generated.

The patch is `tools/dictionary_convert.py` only (about 100 lines): `headword_from_form` (exact tag set, page title as the only extra `hf`), the soft-redirect test, the alignment counter and the two renaming passes. It needs unit tests, and the wiki format page (`filters.headword_form` text) a line.

## Numbers

| | |
|---|---|
| Entries | 131,261 (noun 70,604, verb 26,212, `char` 14,357, phrase 8,342, adj 7,959, adv 1,912, proverb 649, intj 312, pron 251, conj 240, classifier `clf` 149, num 125, prep 79, particle 30, postp 27, det 13) |
| Headword Simplified | 93,156 records take the page's Simplified row; Simplified single hanzi come from soft pages and aligned words |
| `hf` (Traditional) | 75,096 spellings on 74,998 entries (57.1%): 73,058 multi-character words and 1,940 single hanzi |
| Forms rows | 25,682 on 17,567 entries (13.4%) |
| Index keys | 214,926 |
| Gloss words | 43,773 |
| IPA and reading | none (by decision) |
| Examples | Wiktionary's own only: 27,189 examples on 11,950 entries (9.1%); the Simplified and the Traditional text of one sentence are often both kept; Tatoeba none |
| Pack size | 8,873,355 bytes (8.5 MiB; 8.9 MB gzipped as a tar), every file gzip, 143 files, largest 1,010,278 (the gloss index) |
| Version | Wiktionary extract of kaikki.org `Chinese` (1,214,692,243 bytes streamed, never stored), dated 2026-10-30 |
| Time | fetch 75.6 s, convert 46.9 s, normalise 4.4 s, validate 3.2 s, build 9.5 s, validate pack 4.2 s; peak memory 536 MB (convert) |

## `char`: single hanzi

The 14,357 single-hanzi entries are the part of speech `char` (shown as "character"; the format page lists it). The source gives a hanzi page no part of speech (its senses mix nouns, verbs and classifiers: 我 "I; me; my", 马 "horse"), and the first Chinese words a learner meets (我, 水, 好, 爱) are only there. `filters.pos` maps `character: "char"`. 24 single-hanzi entries have another part of speech (侃 verb, 喂 intj, 诺 pron, 还 adv: pages of one character with a real part of speech; the Traditional ones among them are renamed like the `char` pages).

## Languages left out

The extract is shared by all Sinitic varieties. Senses tagged Cantonese (11,035), Hokkien (16,617), Min (5,589), Hakka (3,018), Wu (1,736), Xiang (1,172), Teochew (970), Jin (870), Gan (530), Hainanese, Taishanese, Huizhou, Pinghua, Shanghainese, Xiamen, Quanzhou and Zhangzhou, and `classical` (Literary Chinese, 531), are dropped by `drop_sense_tags`; 41,777 records are dropped because nothing usable is left (mostly the Hokkien and Cantonese-only ones). Region tags that are Mandarin (Taiwan, Mainland-China, Beijing, Sichuanese) stay as sense tags.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| record dropped: no usable sense | 41,777 | 犬, 馬, 西 |
| sense dropped: tagged hokkien / cantonese / min / hakka / wu | 16,617 / 11,035 / 5,589 / 3,018 / 1,736 | 馬, 青, 赤; 西; 犬; 愛; 下 |
| sense dropped: no gloss | 8,609 | 国, 数, 车 (the soft-redirect pages) |
| form not kept: its base word is not an entry | 2,988 | 馬 -> 馬祖 |
| sense dropped: tagged archaic / obsolete | 2,735 / 1,941 | 愛, 水; 間, 青 |
| record dropped: headword not in the language's script | 1,745 | book, GDP, A |
| sense dropped: tagged derogatory / vulgar / rare / offensive | 1,268 / 235 / 151 / 74 | |
| example dropped: a blocked word, link or number | 300 | |
| gloss holds unparsed markup | 4 | |

The pipeline's safety set (archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, ethnic-slur, slur, vulgar, misspelling, nonstandard) is dropped as for every language. Not kept: proper nouns (`name`), `suffix`, `prefix`, `symbol`. `filters.forms_info_only_tags: ["classifier"]` shows classifier rows in the entry but does not index them (a classifier is not a form of the word).

## Examples and the block list

Only Wiktionary's own sense examples ship (27,189). With no spaces, a "word" of the example checker is a whole clause, so `block_patterns` are **substrings** of the sentence, both Simplified and Traditional: sexual and explicit terms (强奸, 性交, 做爱, 手淫, 色情, 阴茎, 阴道, 卖淫, 妓女, 嫖娼, 轮奸), suicide (自杀) and the word Tatoeba. The list is conservative and not data-derived (there is no Chinese Tatoeba pass to read), and the English side is the shared `tools/dictionary_block_en.yaml`. 306 examples were blocked; `python3 tools/dictionary_validate.py --audit-blocklist` on the pack: 0 hits. **Limit:** this is not a profanity list for Chinese; a speaker should extend it before the examples are shown without review.

## Collation and the jump list

`collation.sort: "codepoint-nfc"`: Han in Unicode's order (radical, then stroke count). 131,000 headwords cannot be named by their letters, so the jump letters are points into the list: the commonest initial hanzi in each stretch of about 1,300 entries (98 hanzi from 一 to 龙, plus `#`), in code point order. The draft's 214 Kangxi radicals did not fit: they are mostly Traditional forms (門, 車) that no longer start a Simplified headword. The order is by character, not by pinyin: a pinyin sort needs a reading, which this pack does not carry.

## Search

`search.strip_marks: false`, `lowercase: true`. The 10 test searches pass on the rebuild: 电话 and 電話 find 电话 (`hf`), 学校 and 學校 find 学校, 你好, 我, 马 and 馬 find 马 (`char`), and the English words telephone and horse find 电话 and 马. Verified with the reference reader: `馬` finds 马 first, then the compounds that list 馬 as an abbreviation; `電話` finds 电话, 电话亭, 电话卡.

## Odd things found

* Known limits: no reading, no IPA and no pinyin (own script only); no Tatoeba; a homograph with several Traditional spellings merges them into one entry (发 發 and 髮), correct for Simplified; entries are in character order, not pinyin order. The entry order uses the collator key, which skips punctuation at the first level (so `一……也……` follows `一之为甚`).
* Source errors seen again on the rebuild: 万难 takes the sense "late marriage" and `hf` 晚婚 from the page 晚婚, whose Simplified row says 万难, as 学校 takes 校名 below; the tool cannot tell them from homographs without a Traditional-Simplified table.
* Wiktionary data errors the tools cannot see: the page 校名 ("school name") carries a Simplified row 学校, so 学校 got `校名` as an `hf` and its sense; the permutations of a four-character idiom (风餐露宿, 露宿风餐) are separate entries that Wiktionary links to each other, and some `hf` lists hold a word-order variant.
* A few rare single hanzi still carry a variant as headword or `hf` (second-round simplifications such as 𬛼 for 輿): Wiktionary tags them as Simplified and aligns them with only a handful of words. A few Traditional characters stay as headwords because their aligned words do not agree (縞 with 缟, 噁).
* The DEF gloss of 出乖弄丑 is Wiktionary's own placeholder, kept as sourced.
* `field_sources` and NOTICE.md are generated by the tools and name only Wiktionary; there is no hook for an extra line, so "no Tatoeba" is stated here and in BUILD-REPORT.md.

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format) · [Dictionary-Lang-ja](Dictionary-Lang-ja).
