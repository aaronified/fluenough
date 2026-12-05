# Dictionary: Gujarati (`gu`)

Source of truth: this wiki page. Build notes of the Gujarati dictionary pack, built 2026-12-04 with the existing pipeline (`python3 tools/dictionary_run.py gu`), config only ([tools/dictionary_langs/gu.yaml](https://github.com/aaronified/fluenough/blob/dict/gu-config/tools/dictionary_langs/gu.yaml), branch `dict/gu-config`; pack on branch `dict/gu-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

GUJARATI script only (`scripts: ["GUJARATI"]`), the first and only script of the `gu` entry in `assets/languages.yaml` (`gujarati`). Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. `filters.forms_in_script: true` drops every form with a letter outside Gujarati script (romanisations, table markers, notes), `engines.reading: false`, so there is no romanised key. Gujarati has one script on its language entry (the 210 Arabic-script letters in the extract belong to Perso-Arabic headwords such as `لسان`, which are not Gujarati script and are skipped), so `filters.script_forms` is not set.

## Numbers

| | |
|---|---|
| Entries | 5,990 |
| Forms rows | 19,004 |
| Index keys | 14,438 |
| Gloss words | 7,056 |
| IPA coverage | 5,990 of 5,990 entries (100%), narrow `[ ]` form on 5,990 (100%) |
| Examples | 90 Tatoeba sentences on 65 entries; 396 entries with any example (Wiktionary's own examples on 382 senses) |
| Pack size | 635,706 bytes (0.61 MiB), every file gzip, 11 files, largest 83,889 bytes |
| Version | 2026-12-04, Wiktionary extract from kaikki.org `Gujarati`, Tatoeba `guj` with English translations |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/gu/gu-phonetics.yaml` (the app's engines), never from the source. A rough cross-check against the IPA Wiktionary gives for the same headword (compared after removing notation differences: length marks versus doubled letters, affricate ties, a/ɑ/ə): 3,350 of 3,933 headwords agree (85%). The rest are real differences of convention or rule, not checked by a speaker. The phonetics file lives on `decks-live`, not `main`, so a build needs it copied beside the tools.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 10627 | gujrātī, gujrātī, vikṣanrī, phrā̃sīsī, urdū |
| record dropped: no usable sense | 134 | ઉર્દૂ, ઉદકજન, આસંદી, ઉદજન, કહવા |
| sense dropped: tagged rare | 86 | ઉર્દૂ, ઉર્દૂ, ઉર્દૂ, ખૂન, સલામ |
| record dropped: headword not in the language's script | 60 | ૧, لسان, ૨, ૩, ૪ |
| sense dropped: tagged obsolete | 51 | ગરીબ, સ્ત્રીચિન્હ, માથેમીંડું, હક, હકતાલા |
| form not kept: its base word is not an entry | 34 | તારો -> તારું, ઉજવણી -> ઉજમણું, દાંત -> હાથીદાંત, કાલ -> કાળ, નીચે -> નીચ |
| sense dropped: tagged derogatory | 24 | રાજ ચાલાવવું, ઓથાર, ચાટલું, બિલાડો, ઘરડાંઘર |
| sense dropped: tagged archaic | 11 | કોળી, કોળી, કોળી, લકડકોટ, ચાહા |
| sense dropped: tagged misspelling | 9 | ઉદકજન, પરણાવું, ઉપર, સિલેટી, સિલોટી |
| sense dropped: tagged nonstandard | 7 | ગિરજા, પારપત્ર, મોટાપા, બરામદા, હવાઈ જહાજ |
| sense dropped: tagged vulgar | 7 | ગાંડ આંગળી કરવું, ગાંડ આંગળી કરવું, હગવું, ચોદવું, બાયલો |
| sense dropped: tagged offensive | 5 | કાળું, ધોબી, અછૂત, મારવાડી, વાઘરી |
| sense dropped: tagged slur | 4 | મારવાડી, કાફર, બાંડિયો, કાળિયો |
| sense dropped: tagged pronunciation-spelling | 3 | બેન, ગીનાન, પ્રાથના |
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

* Some noun entries carry a form row from the source that is another word (`માતા` lists `પિતા` as a masculine form): sourced, not corrected.\n* Several block-list words are ordinary words the source tags derogatory in their only sense (`ઘરડાંઘર`, `કોળી`): they only lose their Tatoeba examples.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
