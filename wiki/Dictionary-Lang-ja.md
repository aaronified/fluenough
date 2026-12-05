# Dictionary: Japanese (`ja`)

Source of truth: this wiki page. Build notes of the Japanese dictionary pack, first built 2026-12-04 and **rebuilt twice on 2026-12-05** with main's tools (`python3 tools/dictionary_run.py ja`): the second rebuild uses the merged tool fixes #1940 and #1944. Config only: [tools/dictionary_langs/ja.yaml](https://github.com/aaronified/fluenough/blob/dict/batch6-config/tools/dictionary_langs/ja.yaml), branch `dict/batch6-config` (batch 5's config on main, #1945, plus the wider label filter below); pack on branch `dict/batch5-pack` (with Chinese; no pull request opened yet). Earlier builds: `dict/ja-config3` and `dict/ja-pack3`, `dict/ja-config` and `dict/ja-pack`. Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary.** No native review (owner, 2026-12-04: the pack is Wiktionary content and needs no check). **No Tatoeba**: a Japanese sentence has no spaces, so its words cannot be linked to entries (see Examples); the only examples are Wiktionary's own. The reading field, the IPA of kanji words and the kana search are in.

## What changed, and the current numbers (batch 6, 2026-12-05)

**Current numbers (these supersede the older tables below):** entries **75,643**, senses 103,275, forms rows 600,497 on 43,365 entries, search keys 562,102, gloss words 39,234, reading `rd` 55,430, IPA and narrow form 75,430 (213 without), examples 11,549 on 8,448 entries (Wiktionary's own), pack 11,151,724 bytes in 95 files (largest 727,518, the gloss index). Parts of speech: noun 55,750, verb 12,231, adj 3,642, adv 1,715, phrase 690, intj 505, pron 220, proverb 206, `clf` 184, part 144, conj 133, num 133, det 89, postp 1. Same extract (2026-10-30), main's tools including #1949.

**What changed since the first rebuild**

* Batch 7 review fixes (section below): censored obscene headwords, description-sequence headwords, explicit glosses, obsolete-labelled pointer glosses, the English placeholder example translation, `[[...]]` in etymologies.
* **Batch 6: the label filter is wider.** The pointer-style gloss pattern (`kanji: (label) ...`) is now `(?i)^[^:]+: \((?:[a-z ,]*\b)?(?:obsolete|archaic|offensive|derogatory|dated|historical|vulgar|slur)\b`: case-insensitive (so a capitalised word such as LGBTQ or Classical Japanese may precede the label), no length cap on the pointer part (the first version allowed 12 characters), and `vulgar` and `slur` added. Result: **4 entries** removed (かち and アメこう, historical; 思ほゆ and 見ゆ, Classical Japanese, archaic; every sense of each was labelled) and **5 more senses** from kept entries: おかま (two senses, "(slang, LGBTQ, often offensive)": "a gay man; a faggot" and "a trans woman; a tranny"), はこせこ ("(historical)" wallet), 出る ("(vulgar, specifically of semen)": "to exit the penis during ejaculation") and 金玉 ("(slang, mildly vulgar)": testicles). All 9 were read; nothing ordinary is lost. Entries 75,647 to 75,643, senses 103,286 to 103,275.
* No script problem in this pack: it was built and validated with **Python 3.12** (Unicode 15.0, as CI) and a scan of every field finds no character unassigned in Unicode 15.0 (the Chinese pack had CJK Extension I characters; Japanese has none, including the kana additions of 15.0 and 15.1). The whole `dictionaries/` tree validates with the CI command `python3.12 tools/dictionary_validate.py --all dictionaries --index skip`.

**Known limits (ja)**

* Labels are read only in pointer-style glosses (`kanji: (label) ...`) and in the sense tags; a label written another way stays. 'rare' written inline (20 senses) is not in the list and stays on purpose.
* Anatomical words (penis, vagina, testicle, anus, semen) stay (ordinary dictionary words; owner may override); おっぱい keeps "breasts".
* A homograph has one reading; no pitch accent; no Tatoeba; Wiktionary examples only; the Han order is radical-stroke, not by reading.
* `examples.dedupe_by_translation` is not set: short translations such as "Yes." repeat across different sentences.

## Review fixes (batch 7, 2026-12-05)

A Sonnet review of the batch 5 pack found data-quality defects. Fixed by **config plus the tools of PR #1949** (`examples.dedupe_by_translation`, `filters.gloss_sub`, `[[...]]` cleaning, the English placeholder phrase; merge pending when this was built: the pack was built with main plus branch `tools/dictionary-batch-7`). Config `dict/batch5-config`, pack `dict/batch5-pack`; the pack is rebuilt from the same Wiktionary extract (2026-10-30). Numbers below supersede the older tables where they differ.

| Fix | Before | After |
|---|---|---|
| Censored obscene headwords: `headword_drop` `(?<=[ぁ-ヿ])[○●◎◯☆*＊](?=[ぁ-ヿ])` (a mark between two kana: ち○こ, ま*こ, セッ○ス, や○い, ま☆こ ...) | 15 | 0 (19 source records dropped). `○×ゲーム` (tic-tac-toe) stays; 〇 (U+3007, the numeral) is a different character and is never matched |
| Ideographic Description Sequence headwords (`^[⿰-⿿]`, e.g. `⿰魚◎`) | 4 | 0 |
| Explicit glosses: `drop_gloss_patterns`, whole words (blowjob, handjob, pussy but not "pussy willow", cunt, fuck, wank, creampie, fellatio, cunnilingus, "jerk off", "cum dumpster", "to cum", ...) | 41 senses | 0 |
| Pointer-style glosses whose inline label says obsolete, archaic, offensive, derogatory, dated or historical (`^kanji: (obsolete) ...`; えた 穢多, かす, あばく, くち 鷹) | 86 senses | 0 (archaic 35, obsolete 34, historical 9, derogatory 4, dated 3, offensive 1) |
| English placeholder "(please add an English translation of this example)" | 94 examples | 0 (shared list, tool PR #1949) |
| `[[...]]` links in etymologies | 6 | 0 |
| `examples.dedupe_by_translation` | not set | **not set on purpose**: short translations such as "Yes." repeat across different Japanese sentences |

Totals: entries 75,719 to **75,647** (72 removed, none added), senses 103,422 to 103,286, examples 11,644 to **11,549** on 8,448 entries, reading `rd` 55,432 (73.3%), IPA 75,434 (99.7%), pack 11,153,862 bytes (about 11.0 MB gzipped as one archive). All 17 test searches pass, the block-list audit has 0 hits, the jump list (152 letters plus `#`) has no dead letter.

Judgement calls (the owner may override): anatomical words (penis, vagina, testicle, anus, semen) stay, they are ordinary dictionary words; only the crude words and slang for the act go. A crude synonym at the end of an otherwise ordinary gloss list is cut and the sense stays (不器用者: "bungler, blunderer, screwup", `, fuckup` removed). "Dated" and "historical" labels are dropped with the others because the owner's fix list named them (12 senses; all describe Edo-period or obsolete usage).

Known limits: the label filter reads only the pointer-style glosses (`kanji: (label) ...`); a sense whose label is spelled another way is kept. おっぱい keeps its "breasts" sense.

## Rebuild with tool fixes #1940 and #1944 (2026-12-05)

What changed against the first rebuild (tool PRs #1925 and #1931, below):

* **Full reading from the ruby.** A headword that mixes kanji and kana (お世話をする, 除夜の鐘, 1ミリ, アッシー君, コーリャン酒) used to get a reading cut to its kana-only part (`おせわをする` was `をする`). The reading is now the full one, from the ruby of the headword's own form row, and a ruby pair must cover the headword's own kana, in order, or the reading is not used. Checked on the whole pack: 11,163 mixed headwords, 11,076 with a reading (87 have none in the source), **0** whose own kana are missing from `rd` (katakana read as hiragana; は, へ, を, ヶ, ヴ and ー allowed to differ). アッシー君 `あっしいくん`, コーリャン酒 `こうりゃんしゅ`, 除夜の鐘 `じょやのかね`, お世話をする `おせわをする`, 1ミリ `いちミリ`; the three last are config checks that find the entry by its full kana reading.
* **No IPA without a reading** for a kanji headword, so no IPA is made from a cut reading: 0 kanji headwords with IPA and no `rd`.
* **Examples.** The translation is cut at a newline (the romaji and English lines Wiktionary adds): 15 examples cut to their first line, 13 dropped for a newline in the translation, 5 dropped for no Japanese text on the first line. In the pack none holds a newline or lacks Japanese.
* **Redundant `rd` removed**: a reading equal to the headword in kana is not stored.

| | First rebuild | This rebuild |
|---|---|---|
| Entries | 75,719 | 75,719 |
| Reading `rd` | 56,277 (74.3%) | 55,459 (73.2%): 55,421 of 55,626 headwords with a Han character (99.6%), 38 kana-only headwords whose reading differs |
| IPA and narrow form | 75,557 (99.79%) | 75,506 (99.72%); 213 without |
| Mixed headwords with a cut reading | many | 0 |
| Examples | 11,651 | 11,644 on 8,177 entries |
| Index keys | 561,357 | 562,269 |
| Pack size | 11,144,858 bytes | 11,167,681 bytes (11.0 MB gzipped as a tar), 95 files |
| Jump letters | 153 | 152 and `#`, none dead |
| Test searches | 14 | 17, all pass |

`--audit-blocklist`: 0 examples hit the block lists. Known limits: a homograph has one reading (the first the source gives, so 日本語 is `にほんご`, not `にっぽんご`); no Tatoeba; Wiktionary examples only; no pitch accent; the 213 entries without IPA are the ones the engine cannot read or that have no reading.

## First rebuild of 2026-12-05 (tool PRs #1925 and #1931)

The tool changes the first build asked for are merged, so the pack is rebuilt from the same config with three new keys: `engines.reading_source: "head_template"`, `engines.reading: true` and `search.kana_fold: true`.

| | First build (2026-12-04) | Rebuild (2026-12-05) |
|---|---|---|
| Entries | 75,720 | 75,719 |
| Reading `rd` (kana) | none | 56,277 entries: 55,479 of the 55,635 headwords with a Han character (99.72%) and 798 kana-only headwords whose reading differs |
| IPA and narrow `[ ]` form | 20,060 entries (26.5%), kana headwords only | 75,557 of 75,719 (99.79%) |
| Search by kana | `ねこ` did not find 猫 | `ねこ`, `ネコ` and `にほんご` find 猫 and 日本語 |
| Forms rows | 600,724 | 600,679 |
| Index keys | 536,752 | 561,357 |
| Pack size | 10,150,776 bytes, 94 files | 11,144,858 bytes, 95 files, largest 728,539 |
| Jump letters | 123 | 153 |

`--audit-blocklist` on the new pack: 0 examples hit the block lists. All 14 test searches pass.

## Script taken and why

Standard Japanese orthography as written, kanji and kana mixed (owner, 2026-12-04): the headword of 猫, 食べる and コーヒー is the word as a Japanese text writes it. No romaji headword, no romaji key, no romanised form. The `ja` entry in `assets/languages.yaml` has scripts `kana` and `han`; the config's `scripts` is `["CJK", "HIRAGANA", "KATAKANA", "KATAKANA-HIRAGANA", "IDEOGRAPHIC"]`. The last two are needed because the headword check is a Unicode **name prefix** rule (`NAME.startswith(prefix + " ")`):

* the prolonged sound mark ー (U+30FC) is named `KATAKANA-HIRAGANA PROLONGED SOUND MARK`, so the plain `KATAKANA` prefix rejects every loanword written with it (コーヒー, ページ, ボール);
* 々 is `IDEOGRAPHIC ITERATION MARK` (人々, 色々) and 〆 is `IDEOGRAPHIC CLOSING MARK`.

Measured on the extract: **5,190 distinct headwords (5,665 records) would have been lost** with only CJK, HIRAGANA and KATAKANA: 5,026 with ー, 164 with 々, none with 〆. The config fixes it by listing the two extra prefixes; no tool change. `filters.forms_in_script: true` drops the romaji rows of the conjugation tables (409,033 rows) and keeps kana and kanji forms.

## Numbers

| | |
|---|---|
| Entries | 75,719 (noun 55,803, verb 12,239, adj 3,646, adv 1,718, phrase 691, intj 507, pron 225, proverb 206, counter `clf` 184, particle 144, num 133, conj 133, adnominal `det` 89, postp 1) |
| Forms rows | 600,679 on 43,387 entries (57.3%) |
| Index keys | 562,269 |
| Gloss words | 39,270 |
| Reading (`rd`, kana) | 55,459 entries; every headword with a Han character has one except 205 (see Reading) |
| IPA coverage | 75,506 entries (99.72%), narrow `[ ]` form on all of them; the 213 left are the engine's `CannotRead` or have no reading |
| Examples | Wiktionary's own sense examples only: 11,644 examples on 8,177 entries (10.8%); Tatoeba none |
| Pack size | 11,167,681 bytes (10.6 MiB), every file gzip, 95 files, largest 728,539 bytes (the gloss index) |
| Version | Wiktionary extract of kaikki.org `Japanese` (200,030 lines, 86,156 kept for part of speech and language), dated 2026-10-30 |
| Time | fetch 24.6 s, convert 19.0 s, normalise 6.8 s, validate 2.8 s, build 16.8 s, validate pack 7.8 s; peak memory 705 MB (build) |

## Reading handling

The pack format's `rd` is "reading in Latin letters" by default, and the app's engine reads Japanese as **romaji**, which the owner ruled out (no romaji). With `engines.reading_source: "head_template"` the reading is instead **Wiktionary's own, in kana** (`field_sources.rd` is `w`): the first argument of the head template (`ja-noun`, `ja-verb`, `ja-adj`) when it is pure kana (猫 `ねこ`, 食べる `たべる`), else the ruby of the form row that is the headword when that reads as pure kana (日本 `にほん`), else none. A kana-only headword has no separate reading (it is its own reading, and `rd` is left out when equal to the headword). Nothing is converted from romaji and nothing is invented.

* 55,421 of the 55,626 headwords with a Han character (99.6%) have a reading (the first rebuild: 55,479 of 55,635; the 58 now missing are mixed headwords whose ruby does not cover their own kana, shipped without a cut reading). The other 156 of the first count have a head template that is no kana and no ruby row for the headword (乾, 他, 棍, 機, 穣, 華, 鍼, 日向, 朝寝坊, 言い訳, 安分守己, 七転八起 ...): they ship without a reading and without IPA, listed in the build report, never guessed.
* A second reading, such as `にっぽんご` for 日本語 (head template argument `2`), is not taken; the first is.
* The reading is indexed as written (the dakuten U+3099 makes か and が different letters; stripping it would fold them) and, with `kana_fold`, a query in hiragana or katakana finds it, so `ネコ` and `ねこ` find 猫.

## IPA

All IPA and narrow forms come from `tools/transcribe.py` (`japanese`) and `decks/ja/ja-phonetics.yaml` (the app's engines), never from the source. The engine reads kana only, so for a word with kanji it is fed the source's kana reading (`reading_source`): the reading is Wiktionary's, the IPA is the engine's. The phonetics file lives on `decks-live`, not `main`, so the build copied it beside the tools (it is not committed on the config branch). 75,506 entries have IPA and the narrow form; 213 have none (`CannotRead`: the 156 headwords without a reading above, and `ヶ`). Not filled by hand. The IPA is the course's broad Tokyo form (no pitch accent); は is read `ha` and へ `he` even where they are particles, which only a sentence shows; a word's rendaku or devoicing as the engine writes it (`前記` ぜんき gives `dzeɴki`) is the engine's output and is not corrected here.

## Collation and the jump list

`collation.sort: "codepoint-nfc"` (Pack-Format, #1888): hiragana (U+3041 and up, in gojūon order), then katakana, then Han in Unicode's order, which follows the Kangxi radical and then stroke count. The jump letters still come from `collation.alphabet`, and `letter()` only knows a letter that is **exactly the headword's first character** (a voiced kana is found under its base letter through its decomposition). So the alphabet lists:

* the 46 hiragana and the 46 katakana (jump list: あ at entry 9 ... ン at 21,694);
* 60 common kanji (一 不 二 人 休 保 入 出 前 十 反 同 和 地 外 大 女 実 小 山 平 後 悪 愛 手 接 文 日 有 本 検 気 水 海 火 無 特 生 白 真 神 立 精 総 脱 自 花 行 見 言 調 転 通 過 金 長 電 風 高 黒), chosen from the built data as the commonest initial in each stretch of about 900 entries (the first build had 30, one per 1,800), so the jump list has a point every 900 entries or so inside the Han part (53,987 of 75,719 entries start with a kanji; no list of letters can name them all). A kanji's jump is the first entry that starts with it;
* `#` for everything else: the 9 digit-initial headwords at the start (`100円ショップ`) and any kanji not listed (it is not a jump target: it lies in the list between two jump letters).

Verified on the built manifest: 153 jump letters (92 kana, 60 kanji, `#`), all inside the entries, numbers ascending. The Han order is radical-stroke, not by reading. **A reading-based sort (gojūon order of the reading, then the kanji) is the right order and is not built**: the reading now exists, but a `collation.sort: "reading"` does not. Until then a learner finds a kanji word by search, not by browsing.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form not kept: not in the language's script (romaji rows, table markers) | 409,033 | itai, no-table-tags, l |
| form dropped: the source marked it with an error- tag (conjugation rows of 合う, 合わせる ...) | 3,421 | 合う, 合われました |
| record dropped: no usable sense (other records of a word already kept) | 2,152 | 馬, 月 |
| sense dropped: tagged archaic | 1,417 | 月, 愛, 青 |
| form not kept: its base word is not an entry | 1,304 | 車 -> 車海老, 月 -> 月囲い |
| sense dropped: tagged obsolete | 682 | 痛い, 馬, 車 |
| sense dropped: tagged rare | 499 | 明日, 漢, 神 |
| record dropped: headword not in the language's script | 467 | GDP, GUI, OS, ISBN |
| sense dropped: no gloss | 262 | 東, 伴, 促 |
| sense dropped: tagged derogatory | 252 | あれ, 俺, 夷 |
| example dropped: a blocked word, link or number | 145 | 死ぬ, 兆, 分 |
| sense dropped: tagged vulgar / proscribed / nonstandard / offensive / misspelling / slur | 92 / 36 / 35 / 33 / 21 / 10 | 具 女 屁; 白金 違い; 婿 筵; ネカマ; こんにちわ; イエロー |

* The pipeline's safety set (all lower case) is dropped; form rows tagged `error-unrecognized-form`, `error-unknown-tag`, `error-misspelling` and the usual table markers too (`error-` tags are lower case in the config); form rows tagged `counter` (猫 gets `匹` as a form: a counter is not a form of the word) are dropped.
* Not kept: proper nouns (`name`, 19,240), `character` (the kanji pages, 15,007), `romanization`, `soft-redirect`, `syllable`, `symbol`, `punct`, `suffix`, `prefix`, `affix`, `root`, `combining_form`.
* Rows tagged `hiragana` and `historical` are **kept**: they include old kana spellings (`ありがたう`, `べんきやう`) but also, for many nouns, the modern kana spelling Wiktionary tags that way (`てんせん` for 点線), a kana key a noun now also has through its reading. This is a trade-off: a few such rows are old spellings.

## Examples and the block list

**Tatoeba is not shipped (owner decision for this run, 2026-12-05).** A Japanese sentence has no spaces, so the example linker's `dictionary_lib.words()` reads a whole sentence as one run (`words("私は猫が好きです。")` is one word) and no headword is found inside it. Linking by substring would mis-link every short kana word (は, の, し, て). The longest-match segmenter that is now merged (`examples.tatoeba.segmenter: "longest-match"`) could cut a sentence into the pack's headwords and forms, but the owner's order for this run is no Tatoeba for Han and Japanese text, and never ship wrong links: the config has no `sources.tatoeba` block and the pack's status is "Sourced: Wiktionary". Adding Tatoeba `jpn` with `eng` translations later is a config change.

Wiktionary's own examples ship (10,276 senses carry one, 11,651 examples). The block list works on the Japanese side as **substring patterns**: the example checker takes the whole sentence as one word and `block_patterns` are searched in each word, so a pattern without `^` matches anywhere. The list (`block_patterns`, derived from this data's reading of the sentences, not invented): sexual and explicit terms (セックス, ちんこ, まんこ, 性交, 精液, 勃起, オナニー, エロ, 淫, ポルノ, 痴漢, 処女, 童貞, おっぱい, 乳首, 愛撫, うんこ...), violence and self-harm (殺 as a substring, so 殺す and 暗殺 both go; 自殺, 首吊り, 死にたい, 死のう, 自害, リストカット, 死ね, くたばれ), the word Tatoeba. The English side is the shared `tools/dictionary_block_en.yaml`. A scan of the shipped examples for the common obscenities, sexual words and slurs found none. 145 examples were blocked in the run; `--audit-blocklist` on the pack finds 0 hits.

**Limits.** The list knows only what was looked for in the examples and what Wiktionary tagged; it is not a profanity list for Japanese. A speaker should extend it (slang for sex, discrimination words, regional slurs) before the examples are shown without review. Substring matching over-blocks (`殺` takes `殺菌`, `エロ` takes a word that merely contains it): that drops an example, never an entry.

## Search

`search.strip_marks: false`: the dakuten and handakuten (U+3099, U+309A) are what make か and が different letters, and stripping marks would fold them. `lowercase: true`, and **`kana_fold: true`**: every katakana from U+30A1 to U+30F6 becomes its hiragana before the key is made, for the query, the headwords and the readings alike. Verified with the reference reader: `猫` finds 猫; `ねこ` and `ネコ` find 猫 (by its reading, with the katakana word ネコ and compounds such as シャム猫); `にほんご` finds 日本語; `こーひー` finds コーヒー; `食べた` (past) and `たべた` land on 食べる as forms; `おおきく` lands on 大きい; `コーヒー` and `人々` find their headwords (4,839 headwords with ー and 193 with 々 are kept); `cat` finds 猫 first by gloss.

The 17 test searches of the config (`checks`; kana queries for 猫, 日本語, コーヒー and 食べる among them) all pass, and every check of the validator passes (every pack in the branch against its config, and the index against the packs).

## Odd things found

* The Japanese extract holds the Wikimedia artefact `メインページ` (Main page) as a noun: kept as sourced.
* The English glosses of the kana and katakana spellings of a word often start with the kanji form (`ネコ`: "猫: cat", `ねこぜ`: "猫背: stoop, hunchback"), as the source writes them; the gloss index finds them under the English word. These are the entries that give the kana a path to the kanji.
* The 156 Han headwords with no kana reading are ones whose head template carries no kana (乾, 他, 機, 日向 ...); the conjugation tables of 合う and 合わせる carry `error-` tags in the source, so 3,421 of their rows are dropped.
* `Last-Modified` of the kaikki file is 2026-10-30, so the pack version is 2026-10-30.
* Inflected forms are given in kanji and kana both (`食べた`, `たべた`), each a search key: a learner who types the kana of a verb or adjective form is found; one who types the kana of a noun is not (the reading now covers nouns).

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
