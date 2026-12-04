# Dictionary: Japanese (`ja`)

Source of truth: this wiki page. Build notes of the Japanese dictionary pack, built 2026-12-04 with the existing pipeline (`python3 tools/dictionary_run.py ja`), config only ([tools/dictionary_langs/ja.yaml](https://github.com/aaronified/fluenough/blob/dict/ja-config/tools/dictionary_langs/ja.yaml), branch `dict/ja-config`; pack on branch `dict/ja-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check). In this pack only the Wiktionary half exists. **No Tatoeba examples** and **no reading field**: both need a tool change, listed below. The pack is built without them and the branch layout lets both be added later.

## Script taken and why

Standard Japanese orthography as written, kanji and kana mixed (owner, 2026-12-04): the headword of 猫, 食べる and コーヒー is the word as a Japanese text writes it. No romaji headword, no romaji key, no romanised form. The `ja` entry in `assets/languages.yaml` has scripts `kana` and `han`; the config's `scripts` is `["CJK", "HIRAGANA", "KATAKANA", "KATAKANA-HIRAGANA", "IDEOGRAPHIC"]`. The last two are needed because the headword check is a Unicode **name prefix** rule (`NAME.startswith(prefix + " ")`):

* the prolonged sound mark ー (U+30FC) is named `KATAKANA-HIRAGANA PROLONGED SOUND MARK`, so the plain `KATAKANA` prefix rejects every loanword written with it (コーヒー, ページ, ボール);
* 々 is `IDEOGRAPHIC ITERATION MARK` (人々, 色々) and 〆 is `IDEOGRAPHIC CLOSING MARK`.

Measured on the extract: **5,190 distinct headwords (5,665 records) would have been lost** with only CJK, HIRAGANA and KATAKANA: 5,026 with ー, 164 with 々, none with 〆. The config fixes it by listing the two extra prefixes; no tool change. `filters.forms_in_script: true` drops the romaji rows of the conjugation tables (409,381 rows) and keeps kana and kanji forms.

## Numbers

| | |
|---|---|
| Entries | 75,720 (noun 55,803, verb 12,240, adj 3,646, adv 1,718, phrase 691, intj 507, pron 225, proverb 206, counter `clf` 184, particle 144, num 133, conj 133, adnominal `det` 89, postp 1) |
| Forms rows | 600,724 on 43,388 entries (57.3%) |
| Index keys | 536,752 |
| Gloss words | 39,273 |
| IPA coverage | 20,060 entries (26.5%), narrow `[ ]` form on all of them; exactly the 20,060 entries written in kana only (20,060 of the 75,720 headwords hold no Han character) |
| Reading (`rd`) | 0 entries: not shipped (see below) |
| Examples | Wiktionary's own sense examples only: 10,279 senses on 8,524 entries (11.3%); Tatoeba none |
| Pack size | 10,150,776 bytes (9.68 MiB), every file gzip, 94 files, largest 728,937 bytes (the gloss index) |
| Version | Wiktionary extract of kaikki.org `Japanese` (200,030 lines, 86,156 kept for part of speech and language), dated 2026-10-30 |
| Time | fetch 26.6 s, convert 13.7 s, normalise 5.0 s, validate 2.3 s, build 12.3 s, validate pack 5.2 s; peak memory 666 MB (build) |

## Reading handling: tool change needed for ja

The pack format's `rd` is "reading in Latin letters" and `engines.reading: true` takes it from `tools/transcribe.py`, whose Japanese reading is **romaji** (`ねこ` gives `neko`), which the owner ruled out. So `engines.reading` is **false**: no `rd`, and a kanji word cannot be found by typing its kana. Measured with the reader: `ねこ` finds `ねこかぶり`, `ねこぜ`... (headword prefixes) but **not** 猫. The kana typed for a word is the most common Japanese search, so this is the first tool change to make.

What the source holds (Kaikki `Japanese`, 62,603 kept records have a Han character):

* `head_templates[0].args["1"]` is the kana reading for `ja-noun`, `ja-verb`, `ja-adj`: pure kana on **54,249 records (86.7%)** (猫 `ねこ`, 食べる `たべる`, 大きい `おおきい`). A kana-only headword has no such argument: its reading is the headword. 日本語 has `1` `にほんご` and `2` `にっぽんご` (a second reading).
* `forms[]` rows tagged `canonical` carry `ruby`, pairs of `[kanji, kana]`: joined with the unannotated okurigana of the form they give a full reading for **62,492 records (99.8%)**, but for 6,281 of them the canonical form holds a `suru` or similar tail (安心 gives `あんしんする`), so the ruby may only be used where the form text equals the headword.
* `sounds[]` has `{"other": "ねこ"}` only on some nouns.

Neither field survives `dictionary_fetch.py`: `KEEP_ENTRY` has no `head_templates` and the form rows keep only `form` and `tags`.

Exact tool change (one coder pull request, language-neutral):

1. `tools/dictionary_fetch.py`: keep `head_templates` (name and `args` only) and each form row's `ruby`.
2. `tools/dictionary_convert.py`: when the config has `engines.reading_source: "head_template"`, set the entry's reading from `args["1"]` (pure kana) else from the `ruby` of the canonical form when that form equals the headword; none otherwise; a headword in kana only has none (it is its own reading). Never from romaji, never invented.
3. `tools/dictionary_normalise.py`: pass that entry reading through to `rd`; the config's `engines.reading` then names its source, not only true or false.
4. `tools/dictionary_validate.py` and the manifest: `rd` may be in any script (the check that it is Latin must go) and `field_sources.rd` is `w` (Wiktionary), not `e`.
5. `tools/dictionary_lib.py` `reading_keys`: it also indexes the reading with its **combining marks removed**; for kana that turns が into か (the dakuten U+3099 has combining class 8), so a kana reading would be found under the wrong letter. For a reading in kana only the as-written key must be indexed (and, wanted: its hiragana and katakana forms as one key, so `ネコ` finds `ねこ`).

Also worth doing in the same pull request: the **IPA of kanji words**. `transcribe.japanese()` raises `CannotRead` for every Han character (its docstring says the importer takes Wiktionary's romaji), so the 55,660 headwords with Han have no IPA. If `normalise` transcribed the sourced kana reading (still the app's engine's IPA, the reading is only its input), IPA coverage would be about 99.9%: tested on the 54,249 head-template readings, the engine reads all but six (`くゎじ`, `せきヶはら`, `まゐらす`, `まゐらする`, `くゑる`, `くゎんじん`). Not done here: nothing is converted from anything but the source's own text.

## IPA

All IPA and narrow forms come from `tools/transcribe.py` (`japanese`) and `decks/ja/ja-phonetics.yaml` (the app's engines), never from the source. The phonetics file lives on `decks-live`, not `main`, so the build copied it beside the tools (it is not committed on the config branch). 20,060 entries have it, 55,660 have none (`CannotRead`, every headword with a kanji; also 々 and digit-initial ones). Not filled by hand. The IPA is the course's broad Tokyo form (no pitch accent); は is read `ha` and へ `he` even where they are particles, which only a sentence shows.

## Collation and the jump list

`collation.sort: "codepoint-nfc"` (Pack-Format, #1888): hiragana (U+3041 and up, in gojūon order), then katakana, then Han in Unicode's order, which follows the Kangxi radical and then stroke count. The jump letters still come from `collation.alphabet`, and `letter()` only knows a letter that is **exactly the headword's first character** (a voiced kana is found under its base letter through its decomposition). So the alphabet lists:

* the 46 hiragana and the 46 katakana (jump list: あ at entry 9 ... ン at 21,694);
* 30 common kanji (一 人 先 出 前 同 地 大 実 小 後 悪 手 日 有 水 海 無 生 白 神 精 自 行 見 転 連 金 電 高), chosen from the built data as the commonest initial in each stretch of about 1,800 entries, so the jump list has a point every 1,800 entries or so inside the Han part (54,002 of 75,720 entries start with a kanji; no list of letters can name them all). A kanji's jump is the first entry that starts with it;
* `#` for everything else: the 9 digit-initial headwords at the start (`100円ショップ`) and any kanji not listed (it is not a jump target: it lies in the list between two jump letters).

Verified on the built manifest: 123 jump letters, all inside the entries, numbers ascending. The Han order is radical-stroke, not by reading. **A reading-based sort (gojūon order of the reading, then the kanji) is the right order and is not built**: it needs the reading above (tool change) and a `collation.sort: "reading"`. Until then a learner finds a kanji word by search, not by browsing.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form not kept: not in the language's script (romaji rows, table markers) | 409,381 | itai, no-table-tags, l |
| record dropped: no usable sense (other records of a word already kept) | 2,151 | 馬, 月 |
| sense dropped: tagged archaic | 1,417 | 月, 愛, 青 |
| form not kept: its base word is not an entry | 1,304 | 車 -> 車海老, 月 -> 月囲い |
| sense dropped: tagged obsolete | 682 | 痛い, 馬, 車 |
| sense dropped: tagged rare | 499 | 明日, 漢, 神 |
| record dropped: headword not in the language's script | 467 | GDP, GUI, OS, ISBN |
| sense dropped: no gloss | 262 | 東, 伴, 促 |
| sense dropped: tagged derogatory | 252 | あれ, 俺, 夷 |
| example dropped: a blocked word, link or number | 142 | 死ぬ, 兆, 分 |
| sense dropped: tagged vulgar / proscribed / nonstandard / offensive / misspelling / slur | 92 / 36 / 35 / 33 / 21 / 10 | 具 女 屁; 白金 違い; 婿 筵; ネカマ; こんにちわ; イエロー |

* The pipeline's safety set (all lower case) is dropped; form rows tagged `error-unrecognized-form`, `error-unknown-tag`, `error-misspelling` and the usual table markers too (`error-` tags are lower case in the config); form rows tagged `counter` (猫 gets `匹` as a form: a counter is not a form of the word) are dropped.
* Not kept: proper nouns (`name`, 19,240), `character` (the kanji pages, 15,007), `romanization`, `soft-redirect`, `syllable`, `symbol`, `punct`, `suffix`, `prefix`, `affix`, `root`, `combining_form`.
* Rows tagged `hiragana` and `historical` are **kept**: they include old kana spellings (`ありがたう`, `べんきやう`) but also, for many nouns, the modern kana spelling Wiktionary tags that way (`てんせん` for 点線), the only kana key a noun has until the reading is added. This is a trade-off, see limits.

## Examples and the block list

**Tatoeba is not shipped: tool defect for ja.** `tools/dictionary_examples.py` finds the words of a sentence with `dictionary_lib.words()`, runs of letters. A Japanese sentence has no spaces, so the whole sentence is one run: `words("私は猫が好きです。")` gives one word, `私は猫が好きです`, `words("彼は毎日コーヒーを飲みます。")` one, and no headword is ever found inside it (with `min_words: 3` nothing links; with 1 only a sentence equal to a headword would). Linking by substring would mis-link every short kana word (は, の, し, て) and by an off-the-shelf segmenter would add a dependency the tools do not have. Never ship wrong links, so the config has no `sources.tatoeba` block. The tool change: a word splitter for scripts without spaces (a longest-match segmenter over the pack's own headwords and forms, with the part-of-speech and gloss checks that already exist), then Tatoeba `jpn` with `eng` translations can be added by the config. Not done.

Wiktionary's own examples ship (10,279 senses carry one). The block list works on the Japanese side as **substring patterns**: the example checker takes the whole sentence as one word and `block_patterns` are searched in each word, so a pattern without `^` matches anywhere. The list (`block_patterns`, derived from this data's reading of the sentences, not invented): sexual and explicit terms (セックス, ちんこ, まんこ, 性交, 精液, 勃起, オナニー, エロ, 淫, ポルノ, 痴漢, 処女, 童貞, おっぱい, 乳首, 愛撫, うんこ...), violence and self-harm (殺 as a substring, so 殺す and 暗殺 both go; 自殺, 首吊り, 死にたい, 死のう, 自害, リストカット, 死ね, くたばれ), the word Tatoeba. The English side is the shared `tools/dictionary_block_en.yaml`. A scan of the shipped examples for the common obscenities, sexual words and slurs found none. 142 examples were blocked in the run.

**Limits.** The list knows only what was looked for in the examples and what Wiktionary tagged; it is not a profanity list for Japanese. A speaker should extend it (slang for sex, discrimination words, regional slurs) before the examples are shown without review. Substring matching over-blocks (`殺` takes `殺菌`, `エロ` takes a word that merely contains it): that drops an example, never an entry.

## Search

`search.strip_marks: false`: the dakuten and handakuten (U+3099, U+309A) are what make か and が different letters, and stripping marks would fold them. `lowercase: true`. Verified with the reader: `猫` finds 猫; `食べた` (past) and `たべた` land on 食べる as forms; `おおきく` lands on 大きい; `コーヒー` and `人々` find their headwords; `cat` finds 猫 first by gloss. Hiragana and katakana are different keys (`ネコ` is its own entry, 猫: cat; typing ネコ does not find ねこ words): the same kana folding the reading change would add.

The 10 test searches of the config (`checks`) all pass, and every check of the validator passes (every pack in the branch against its config, and the index against the packs).

## Odd things found

* The Japanese extract holds the Wikimedia artefact `メインページ` (Main page) as a noun: kept as sourced.
* The English glosses of the kana and katakana spellings of a word often start with the kanji form (`ネコ`: "猫: cat", `ねこぜ`: "猫背: stoop, hunchback"), as the source writes them; the gloss index finds them under the English word. These are the entries that give the kana a path to the kanji.
* `Last-Modified` of the kaikki file is 2026-10-30, so the pack version is 2026-10-30.
* Inflected forms are given in kanji and kana both (`食べた`, `たべた`), each a search key: a learner who types the kana of a verb or adjective form is found; one who types the kana of a noun is not (see reading).

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
