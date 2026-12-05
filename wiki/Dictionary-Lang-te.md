# Dictionary: Telugu (`te`)

Source of truth: this wiki page. Build notes of the Telugu dictionary pack, built 2026-12-04 with the existing pipeline (`python3 tools/dictionary_run.py te`), config only ([tools/dictionary_langs/te.yaml](https://github.com/aaronified/fluenough/blob/dict/te-config/tools/dictionary_langs/te.yaml), branch `dict/te-config`; pack on branch `dict/te-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

TELUGU script only (`scripts: ["TELUGU"]`), the first and only script of the `te` entry in `assets/languages.yaml` (`telugu`). Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. `filters.forms_in_script: true` drops every form with a letter outside Telugu script (romanisations, table markers, notes), `engines.reading: false`, so there is no romanised key. Telugu has one script on its language entry, so there are no other-script spellings to carry (`filters.script_forms` is not set).

## Numbers

| | |
|---|---|
| Entries | 14,362 |
| Forms rows | 15,704 |
| Index keys | 28,502 |
| Gloss words | 11,958 |
| IPA coverage | 14,362 of 14,362 entries (100%), narrow `[ ]` form on 14,362 (100%) |
| Examples | 162 Tatoeba sentences on 117 entries; 701 entries with any example (Wiktionary's own examples on 658 senses) |
| Pack size | 1,204,183 bytes (1.15 MiB), every file gzip, 20 files, largest 175,247 bytes |
| Version | 2026-12-04, Wiktionary extract from kaikki.org `Telugu`, Tatoeba `tel` with English translations |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/te/te-phonetics.yaml` (the app's engines), never from the source. A rough cross-check against the IPA Wiktionary gives for the same headword (compared after removing notation differences: length marks versus doubled letters, affricate ties, a/ɑ/ə): 4,463 of 4,788 headwords agree (93%). The rest are real differences of convention or rule, not checked by a speaker. The phonetics file lives on `decks-live`, not `main`, so a build needs it copied beside the tools.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 15295 | karrī, ṭāksī, ṣāmpū, telugu, rautu mettanaitē gurraṁ mūḍu kāḷḷa mīda parigettutundi |
| form not kept: its base word is not an entry | 434 | మళ్లీ -> మళ్లి, మరలా -> మరల, రాతి -> రాయి, మ -> మత్తేభవిక్రీడితము, ఉ -> ఉత్పలమాల |
| record dropped: no usable sense | 130 | ఎఱ్ఱ, ఆసియా, గుద్ద, కుక్క, ఱంకుముండ |
| sense dropped: tagged archaic | 89 | కత్తి, శైలము, హరితము, వరుణము, గంధకితము |
| record dropped: headword not in the language's script | 31 | ౧, ౨, ౩, ౪, ౫ |
| sense dropped: tagged vulgar | 24 | పప్ప, గుద్ద, గుద్ద, పో, కుక్క |
| sense dropped: tagged derogatory | 16 | గొర్రె, గజ్జి, గిడుగు, ఱంకుముండ, ముండ |
| sense dropped: tagged misspelling | 9 | ఓటు, ఓటువేయు, ఆవులించు, ఆవులింత, కల్తీ |
| sense dropped: tagged rare | 6 | నెల, తల్లితల్లి, దుగ్ధము, చీనీ, గణనయంత్రము |
| sense dropped: no gloss | 6 | ఆసియా, సలహా, వృక్కసిరలు, హృద్ధమని, బ్రెజిలియను |
| example dropped: a blocked word, link or number | 4 | సంభోగించు, అనాది, సౌర, లోలుడు |
| sense dropped: tagged nonstandard | 4 | నైరుతి, అక్షింతలు, తలంబ్రాలు, తలంబరాలు |
| sense dropped: tagged offensive | 3 | ఎవతె, వెర్రి, వెర్రిపూకు |
| sense dropped: tagged obsolete | 2 | ఎఱ్ఱ, ఱేఁడు |

* Senses tagged archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, slur, vulgar, misspelling or nonstandard are dropped (the pipeline's safety set, all lower case so they match the lower-cased source tags), and a record left with no sense goes with them. 
* Form rows with tags `error-unrecognized-form`, `romanization`, `table-tags`, `inflection-template`, `canonical`, `misspelling` and the other drop tags are dropped.
* Proper nouns (`name`), `character`, `suffix`, `prefix`, `affix`, `symbol` are not kept (a part of speech not in `filters.pos`).

## Examples and the block list

Tatoeba has 314 Telugu sentences with an English translation here, so examples are few: 162 are linked (a sentence must hold the headword or a form as a whole word and its English must say the gloss). Blocking: `block_patterns` holds `[a-z]` (a native-side example with a Latin letter is dropped, so the example is in Telugu script only; digits and punctuation are fine) and `^tatoeba`; the English side uses `tools/dictionary_block_en.yaml`. The native-side `block_words` (49 words) is **derived from this data, not invented**: every headword whose records are mostly (more than half of their senses) tagged vulgar, slur, ethnic-slur, derogatory, offensive, pejorative or proscribed in the Wiktionary extract, with its in-script forms. Such an entry also gets no Tatoeba example (`sensitive_tags`). Pairs blocked in the run: 0 (none).

**Limits of the block list.** It knows only what Wiktionary tagged; it is not a profanity list for Telugu. A speaker should extend it with the obscenities and slurs that Wiktionary does not tag before examples are shown without review. The English side is the shared list.

## Collation

NFC alphabet in `collation.alphabet`, vowels then anusvara/visarga then consonants; a longer unit beats its letters (a conjunct such as `క్ష` is listed as its own letter only where the language's alphabet lists it; `te`: yes, `క్ష`). Every headword initial falls on a listed letter except a few digit or hyphen headwords, which go to `#`. Test searches in the config (`checks`, 8) pass.

## Odd things found

* Wiktionary's Telugu form rows include words with a space inside (`కర్రీ లు`), kept as sourced.\n* Telugu numeral headwords: 31 records (`౧`, `౨`) are skipped as not in script; 15 mixed numeral headwords (`౧వ`, `౧౦`) sort under `#`.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
