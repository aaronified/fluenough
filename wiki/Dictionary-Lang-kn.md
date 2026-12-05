# Dictionary: Kannada (`kn`)

Source of truth: this wiki page. Build notes of the Kannada dictionary pack, built 2026-12-04 with the existing pipeline (`python3 tools/dictionary_run.py kn`), config only ([tools/dictionary_langs/kn.yaml](https://github.com/aaronified/fluenough/blob/dict/kn-config/tools/dictionary_langs/kn.yaml), branch `dict/kn-config`; pack on branch `dict/kn-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

KANNADA script only (`scripts: ["KANNADA"]`), the first and only script of the `kn` entry in `assets/languages.yaml` (`kannada`). Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. `filters.forms_in_script: true` drops every form with a letter outside Kannada script (romanisations, table markers, notes), `engines.reading: false`, so there is no romanised key. Kannada has one script on its language entry, so there are no other-script spellings to carry (`filters.script_forms` is not set).

## Numbers

| | |
|---|---|
| Entries | 2,298 |
| Forms rows | 21,286 |
| Index keys | 21,783 |
| Gloss words | 3,587 |
| IPA coverage | 2,298 of 2,298 entries (100%), narrow `[ ]` form on 2,298 (100%) |
| Examples | 129 Tatoeba sentences on 91 entries; 383 entries with any example (Wiktionary's own examples on 359 senses) |
| Pack size | 382,947 bytes (0.37 MiB), every file gzip, 8 files, largest 121,186 bytes |
| Version | 2026-12-04, Wiktionary extract from kaikki.org `Kannada`, Tatoeba `kan` with English translations |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/kn/kn-phonetics.yaml` (the app's engines), never from the source. A rough cross-check against the IPA Wiktionary gives for the same headword (compared after removing notation differences: length marks versus doubled letters, affricate ties, a/ɑ/ə): 1,777 of 1,819 headwords agree (98%). The rest are real differences of convention or rule, not checked by a speaker. The phonetics file lives on `decks-live`, not `main`, so a build needs it copied beside the tools.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 4786 | nuḍi, no-table-tags, kn-decl-e-i-ai, nuḍi, nighaṇṭu |
| sense dropped: tagged rare | 51 | ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಚಹಾ, ಓದುಗೆ |
| record dropped: no usable sense | 38 | ಬಿದು, ಹಾಯನ, ದುಗ್ಧ, ಖೂನಿ, ಕಡಲು |
| record dropped: headword not in the language's script | 10 | ೧, ೨, ೩, ೪, ೫ |
| sense dropped: tagged obsolete | 7 | ಖೂನಿ, ನೆತ್ತರು, ಹೊತ್ತು, ಇಸಮು, ಅಂಕುರ |
| form not kept: its base word is not an entry | 7 | ಬಂಜು -> ಬಾ, ಬೈಂದು -> ಬಾ, ಬಂದಿದ್ದಾಳೆ -> ಬಾ, ಬರಲು -> ಬಾ, ಬಪ್ಪುಲೆ -> ಬಾ |
| sense dropped: tagged derogatory | 4 | ಕಪಿ, ಕತ್ತೆ, ರಂಡೆ, ಸುಲಭ |
| sense dropped: tagged archaic | 2 | ಕಡಲು, ನಾಣ್ಯ |
| example dropped: a blocked word, link or number | 2 | ಆತ್ಮಹತ್ಯೆ, ಮಾದರಿ |
| sense dropped: tagged nonstandard | 1 | ಬಂಬು |
| sense dropped: tagged misspelling | 1 | ಅಥವ |
| sense dropped: tagged pejorative | 1 | ಗೂಬೆ |
| sense dropped: tagged vulgar | 1 | ಶಾಟ |

* Senses tagged archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, slur, vulgar, misspelling or nonstandard are dropped (the pipeline's safety set, all lower case so they match the lower-cased source tags), and a record left with no sense goes with them. 
* Form rows with tags `error-unrecognized-form`, `romanization`, `table-tags`, `inflection-template`, `canonical`, `misspelling` and the other drop tags are dropped.
* Proper nouns (`name`), `character`, `suffix`, `prefix`, `affix`, `symbol` are not kept (a part of speech not in `filters.pos`).

## Examples and the block list

Tatoeba has 299 Kannada sentences with an English translation here, so examples are few: 129 are linked (a sentence must hold the headword or a form as a whole word and its English must say the gloss). Blocking: `block_patterns` holds `[a-z]` (a native-side example with a Latin letter is dropped, so the example is in Kannada script only; digits and punctuation are fine) and `^tatoeba`; the English side uses `tools/dictionary_block_en.yaml`. The native-side `block_words` (1 word) is **derived from this data, not invented**: every headword whose records are mostly (more than half of their senses) tagged vulgar, slur, ethnic-slur, derogatory, offensive, pejorative or proscribed in the Wiktionary extract, with its in-script forms. Such an entry also gets no Tatoeba example (`sensitive_tags`). Pairs blocked in the run: 1 (the word 'naanu': 1).

**Limits of the block list.** It knows only what Wiktionary tagged; it is not a profanity list for Kannada. A speaker should extend it with the obscenities and slurs that Wiktionary does not tag before examples are shown without review. The English side is the shared list.

## Collation

NFC alphabet in `collation.alphabet`, vowels then anusvara/visarga then consonants; a longer unit beats its letters (a conjunct such as `ક્ષ, જ્ઞ` is listed as its own letter only where the language's alphabet lists it; `kn`: no). Every headword initial falls on a listed letter except a few digit or hyphen headwords, which go to `#`. Test searches in the config (`checks`, 8) pass.

## Odd things found

* Kannada rows tagged `rare` drop some ordinary words (`ಚಹಾ`, `ಕಡಲು`): that is the source's tag, not a choice here.\n* Verb tables give many forms per word ({cnt['forms']:,} forms on {cnt['entries']:,} entries).

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
