# Dictionary: Gujarati (`gu`)

Source of truth: this wiki page. Build notes of the Gujarati dictionary pack, first built 2026-12-04 and rebuilt 2026-12-05 with main's current tools (`python3 tools/dictionary_run.py gu`), config only ([tools/dictionary_langs/gu.yaml](https://github.com/aaronified/fluenough/blob/dict/gu-config2/tools/dictionary_langs/gu.yaml), branch `dict/gu-config2`, the same file as `dict/gu-config`; pack on branch `dict/gu-pack2`, no pull request opened yet; the earlier build is on `dict/gu-pack`). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Rebuild of 2026-12-05 (tool PRs #1925 and #1931)

Rebuilt from the unchanged config with the current tools (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the 8-step key fold). No config change: the new tool features did not apply.

* Forms rows 19,004 to 18,965 and index keys 14,438 to 14,400: 49 forms made of a combining mark after a space (`ઇતિહાસ ો`, a notation fragment) are now dropped and counted. The 3,795 form rows the source marked with an `error-` tag (`સારા`, `સારી`, `લાંબા`: adjective-table rows the extractor could not read) were already dropped by the config's drop tags; the report now counts them. Entries (5,990), glosses and examples are unchanged (90 Tatoeba sentences on 65 entries).
* New skip reasons, both counted in the convert report: "form dropped: the source marked it with an error- tag" (3,795), "form dropped: a combining mark after a space (notation fragment)" (49), "sense tag removed: an error- tag" (2: `સત શ્રી અકાલ`, `error-unknown-tag`). No "gloss holds unparsed markup" and no redirect rows dropped: the Gujarati glosses carry no wiki markup.
* "form not kept: its base word is not an entry": 34, as before. `filters.target_fold: "marks"` would not help: Gujarati marks are letters, and the targets that stay unresolved (`તારો -> તારું`, `ઉજવણી -> ઉજમણું`) are not spelled differently from an entry only by marks (`નીચે -> નીચ` would wrongly meet `નીચું`). Not adopted.
* `--audit-blocklist` on the new pack: 0 examples hit the block lists. Pack 635,706 to 635,154 bytes, largest file 83,846; all 8 test searches pass.

## Script taken and why

GUJARATI script only (`scripts: ["GUJARATI"]`), the first and only script of the `gu` entry in `assets/languages.yaml` (`gujarati`). Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. `filters.forms_in_script: true` drops every form with a letter outside Gujarati script (romanisations, table markers, notes), `engines.reading: false`, so there is no romanised key. Gujarati has one script on its language entry (the 210 Arabic-script letters in the extract belong to Perso-Arabic headwords such as `لسان`, which are not Gujarati script and are skipped), so `filters.script_forms` is not set.

## Numbers

| | |
|---|---|
| Entries | 5,990 |
| Forms rows | 18,965 (was 19,004) |
| Index keys | 14,400 (was 14,438) |
| Gloss words | 7,056 |
| IPA coverage | 5,990 of 5,990 entries (100%), narrow `[ ]` form on 5,990 (100%) |
| Examples | 90 Tatoeba sentences on 65 entries; 396 entries with any example (Wiktionary's own examples on 382 senses) |
| Pack size | 635,154 bytes (0.61 MiB; was 635,706), every file gzip, 11 files, largest 83,846 bytes |
| Version | 2026-12-04, Wiktionary extract from kaikki.org `Gujarati`, Tatoeba `guj` with English translations |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/gu/gu-phonetics.yaml` (the app's engines), never from the source. A rough cross-check against the IPA Wiktionary gives for the same headword (compared after removing notation differences: length marks versus doubled letters, affricate ties, a/ɑ/ə): 3,350 of 3,933 headwords agree (85%). The rest are real differences of convention or rule, not checked by a speaker. The phonetics file lives on `decks-live`, not `main`, so a build needs it copied beside the tools.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 10031 | gujrātī, gujrātī, vikṣanrī, phrā̃sīsī |
| form dropped: the source marked it with an error- tag | 3795 | સારા, સારા, સારી, લાંબા |
| record dropped: no usable sense | 134 | ઉર્દૂ, ઉદકજન, આસંદી, ઉદજન |
| sense dropped: tagged rare | 86 | ઉર્દૂ, ઉર્દૂ, ઉર્દૂ, ખૂન |
| record dropped: headword not in the language's script | 60 | ૧, لسان, ૨, ૩ |
| sense dropped: tagged obsolete | 51 | ગરીબ, સ્ત્રીચિન્હ, માથેમીંડું, હક |
| form dropped: a combining mark after a space (notation fragment) | 49 | ઇતિહાસ ો, રંગસૂત્ર ો, ઉમેરણ ો, ઉંદર ો |
| form not kept: its base word is not an entry | 34 | તારો -> તારું, ઉજવણી -> ઉજમણું, દાંત -> હાથીદાંત, કાલ -> કાળ |
| sense dropped: tagged derogatory | 24 | રાજ ચાલાવવું, ઓથાર, ચાટલું, બિલાડો |
| sense dropped: tagged archaic | 11 | કોળી, કોળી, કોળી, લકડકોટ |
| sense dropped: tagged misspelling | 9 | ઉદકજન, પરણાવું, ઉપર, સિલેટી |
| sense dropped: tagged nonstandard | 7 | ગિરજા, પારપત્ર, મોટાપા, બરામદા |
| sense dropped: tagged vulgar | 7 | ગાંડ આંગળી કરવું, ગાંડ આંગળી કરવું, હગવું, ચોદવું |
| sense dropped: tagged offensive | 5 | કાળું, ધોબી, અછૂત, મારવાડી |
| sense dropped: tagged slur | 4 | મારવાડી, કાફર, બાંડિયો, કાળિયો |
| sense dropped: tagged pronunciation-spelling | 3 | બેન, ગીનાન, પ્રાથના |
| sense tag removed: an error- tag | 2 | સત શ્રી અકાલ: error-unknown-tag, સત શ્રી અકાલ: error-unknown-tag |
| sense dropped: no gloss | 2 | તમાલ, પારિજાતક |
| sense dropped: tagged pejorative | 1 | બામણ |

* Senses tagged archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, slur, vulgar, misspelling or nonstandard are dropped (the pipeline's safety set, all lower case so they match the lower-cased source tags), and a record left with no sense goes with them. Gujarati also drops `pronunciation-spelling` senses (respellings the source marks as not standard).
* Form rows with tags `error-unrecognized-form`, `romanization`, `table-tags`, `inflection-template`, `canonical`, `misspelling` and the other drop tags are dropped.
* Proper nouns (`name`), `character`, `suffix`, `prefix`, `affix`, `symbol` are not kept (a part of speech not in `filters.pos`).

## Examples and the block list

Tatoeba has 142 Gujarati sentences with an English translation here, so examples are few: 90 are linked (a sentence must hold the headword or a form as a whole word and its English must say the gloss). Blocking: `block_patterns` holds `[a-z]` (a native-side example with a Latin letter is dropped, so the example is in Gujarati script only; digits and punctuation are fine) and `^tatoeba`; the English side uses `tools/dictionary_block_en.yaml`. The native-side `block_words` (80 words) is **derived from this data, not invented**: every headword whose records are mostly (more than half of their senses) tagged vulgar, slur, ethnic-slur, derogatory, offensive, pejorative or proscribed in the Wiktionary extract, with its in-script forms. Such an entry also gets no Tatoeba example (`sensitive_tags`). Pairs blocked in the run: 1 (too many digits: 1).

**Limits of the block list.** It knows only what Wiktionary tagged; it is not a profanity list for Gujarati. A speaker should extend it with the obscenities and slurs that Wiktionary does not tag before examples are shown without review. The English side is the shared list.

## Collation

NFC alphabet in `collation.alphabet`, vowels then anusvara/visarga then consonants; a longer unit beats its letters (a conjunct such as `ક્ષ, જ્ઞ` is listed as its own letter only where the language's alphabet lists it; `gu`: yes, `ક્ષ` and `જ્ઞ`). Every headword initial falls on a listed letter except a few digit or hyphen headwords, which go to `#`. Test searches in the config (`checks`, 8) pass.

## Odd things found

* Some noun entries carry a form row from the source that is another word (`માતા` lists `પિતા` as a masculine form): sourced, not corrected.
* Several block-list words are ordinary words the source tags derogatory in their only sense (`ઘરડાંઘર`, `કોળી`): they only lose their Tatoeba examples.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).

## Batch 4 rebuild (2026-12-05, tool PR #1936)

Rebuilt with main's tools after tool PR #1936; pack on branch `dict/gu-pack4`, config on `dict/gu-config4` (the file is new on main until [PR #1934](https://github.com/aaronified/fluenough/pull/1934) merges). Config change: the rare letters `ઌ` (vocalic L), `ૠ` (long vocalic R) and the avagraha `ઽ` are in `collation.alphabet`: `ૠ` and `ઌ` after `ઋ` (before `ઍ`), `ઽ` after the visarga `ઃ` (before the consonants), the order of the Unicode block. None of the 5,990 headwords holds one of these letters (the extract has no such headword), so the pack is unchanged by it; the letters are listed so a future headword gets its own jump letter and not `#`.

| | Before (batch 2 rebuild) | After (batch 4) |
|---|---|---|
| Entries | 5,990 | 5,990 |
| Forms rows | 18,965 | 18,964 |
| Index keys | 14,400 | 14,399 |
| Tatoeba examples | 90 on 65 entries (396 with any example) | 90 on 65 entries (396 with any example) |
| IPA | 5,990 of 5,990 (100%) | 5,990 of 5,990 (100%) |
| Pack size | 635,154 bytes | 635,115 bytes (11 files, largest 83,840) |
| Audit hits | 0 | 0 |

13 form rows with a template leak (`{{{1}}}ો`, `{{{1}}}ાઓ ({{{1}}}āo)`) are dropped and counted; the pack holds no `{{` or `}}`.
