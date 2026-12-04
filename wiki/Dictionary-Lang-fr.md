# Dictionary: French (`fr`)

Source of truth: this wiki page. Build notes of the French dictionary pack, built 2026-12-04 with the existing pipeline (`python3 tools/dictionary_run.py fr`), config only ([tools/dictionary_langs/fr.yaml](https://github.com/aaronified/fluenough/blob/dict/fr-config/tools/dictionary_langs/fr.yaml), branch `dict/fr-config`; pack on branch `dict/fr-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

LATIN script (`scripts: ["LATIN"]`), the only script of the `fr` entry in `assets/languages.yaml`. Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. French has one script, so there are no other-script spellings to carry (`filters.script_forms` is not set) and `engines.reading` is false (the headword is already Latin). `search.strip_marks` is true, so `ete` finds `été` and `ca` finds `ça` (`œ` is a letter of its own and is not folded to `oe`).

## Numbers

| | |
|---|---|
| Entries | 85,613 |
| Forms rows | 442,088 |
| Index keys | 396,834 |
| Gloss words | 62,580 |
| IPA coverage | 85,485 of 85,613 entries (99.85%), narrow `[ ]` form on 85,485 (99.85%) |
| Examples | 39,466 Tatoeba sentences on 17,307 entries; 19,819 entries with any example before final validation (Wiktionary's own examples on 5,277 entries) |
| Pack size | 10,686,008 bytes (10.2 MiB), every file gzip, 101 files, largest 454,421 bytes |
| Version | Wiktionary extract of kaikki.org `French` (404,127 lines), Tatoeba `fra` with English translations (373,898 pairs) |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/fr/fr-phonetics.yaml` (the app's engines), never from the source. The phonetics file lives on `decks-live`, not `main`, so the build copied it beside the tools (it is not committed on the config branch). 128 entries have no IPA: the engine cannot read them (`CannotRead`): abbreviations and symbols such as `A.M.`, `4x4`, `E=mc²`, ordinals written with digits (`1o`, `15e`), and words with letters outside French (`piñata`, `bokmål`, `háček`, `ångström`). Not filled by hand.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form not kept: its base word is not an entry | 28870 | aberrant -> aberrer, abluent -> abluer, accolade -> accolader |
| record dropped: no usable sense | 2956 | language, colon, software, computer |
| sense dropped: tagged obsolete | 1068 | abject, abjurer, cousin |
| sense dropped: tagged archaic | 901 | ablactation, abord, language |
| sense dropped: tagged derogatory | 773 | bled, woke, pomme, province |
| sense dropped: tagged rare | 577 | able, ablution, bot |
| sense dropped: tagged vulgar | 462 | colon, bite, pipe, con |
| sense dropped: tagged nonstandard | 138 | computer, al, pet, coeur |
| record dropped: headword not in the language's script | 108 | nº, 2, &, 69 |
| sense dropped: no gloss | 101 | ore, barra, pastorale |
| sense dropped: tagged misspelling | 74 | colon, ect., inclu |
| sense dropped: tagged offensive | 72 | boy, baleine, gueux, trisomique |
| sense dropped: tagged proscribed | 62 | digital, futur, vs., réaliser |
| sense dropped: tagged slur | 12 | Paki, bougnoule, giaour, raton |
| sense dropped: tagged pejorative | 1 | islamo-gauchisme |

* The pipeline's safety set (all lower case) is dropped: archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, ethnic-slur, slur, vulgar, misspelling, nonstandard.
* Form rows tagged `error-unrecognized-form`, `error-unknown-tag`, `misconstruction`, `misspelling`, `hypercorrect`, `pronunciation-spelling` and the usual table markers are dropped.
* Form rows tagged `multiword-construction` (compound tenses such as `avoir + past participle`, about 91,000 rows) are dropped: they are table labels, not forms.
* The forms tables also carry IPA transcriptions as rows (`mɑ̃ʒ`, `/ʃwa.ʁe/`, 1,582 rows). `filters.form_strip` cuts any form holding a letter of the IPA block (U+0250 to U+02AF) or a combining mark to nothing, so it is dropped; French spelling uses neither.
* Proper nouns (`name`), `character`, `suffix`, `prefix`, `symbol` are not kept.

## Examples and the block list

Tatoeba has 373,898 French sentences with an English translation, 39,466 are linked (a sentence must hold the headword or a form as a whole word, its English must say a content word of one of the entry's glosses (`require_gloss_match`), and the once-preference of the pipeline spreads sentences over entries). The sentence and its English both pass the Blocker: the English side uses the shared `tools/dictionary_block_en.yaml`; the French side `block_words` (1,325 whole words, folded to lower case without accents) is **derived from this data, not invented**:

* French tokens that occur at least three times in Tatoeba sentences whose English the shared list refuses (for a reason other than the word Tatoeba, a link or digits) and in at least half of their sentences: 72 tokens (`merde`, `putain`, `sexe`, `suicide`, `viol`, `bite`...), minus ten that were noise (`appeal`, `clavardage`, `cocorico`, `coutures`, `empoigne`, `pilee`, `remplirai`, `tchat`, `transmissible`, `deconnez`);
* headwords of the Wiktionary extract whose senses are mostly (more than half) tagged vulgar, slur, ethnic-slur or offensive (174 headwords), with their single-word forms that share the first three letters of the headword; ten short or ambiguous ones were not taken (`m`, `ken`, `robert`, `tg`, `tirelire`, `clodo`, `NLP`, `RAF`, `Mamadou`, `PQ`, `boy`), and the form `chat` (cat) of `chatte` was left out. Compound headwords (hyphen or space) cannot be matched as one word and are not in the list.

`block_patterns` are `^tatoeba`, `^suicid`, `^pornogr`, `^prostitu`, `^masturb`, `^pedophil`, `^sexuel`, `^sexuell`, `^encul`, `^pute`. `block_phrases` block the self-harm phrases whose words are ordinary (`se tuer`, `se pendre`, `prendre sa propre vie`, `s'ôter la vie`, `mettre fin à ses jours`, `se donner la mort`). The Latin-letter pattern (`[a-z]`) used for the Indic packs does **not** apply: French is written in Latin. 2,810 pairs were blocked in the run. A scan of the shipped examples for the common obscenities, slurs and sexual words found none.

**Limits.** The list knows only what Wiktionary tagged and what the English filter caught; it is not a profanity list for French. A speaker should extend it with the obscenities and slurs Wiktionary does not tag before examples are shown without review. `me tuer`/`te tuer` and similar are blocked as self-harm phrases even when the sentence is a threat or a figure of speech.

## Collation

NFC alphabet `a` to `z`; accents are secondary (`ç` sorts with `c`, `é` with `e`). Test searches in the config (`checks`, 8: `maison`, `Été`, `ete`, `cœur`, `ça`, the form `chevaux` to `cheval`, the form `mangeait` to `manger`, the gloss `house`) all pass, and every check of the validator passes.

## Odd things found

* The French extract holds English-looking headwords that are French loanwords or relics (`book`, `computer`, `language`, `software`); several had only archaic or rare senses and were dropped (2,956 records with no usable sense), the rest are kept as sourced.
* 28,870 form records point to a base word that is not an entry (`aberrant -> aberrer`: `aberrer` has no entry); they are dropped.
* Wiktionary lists forms such as `100e` for `centième`; kept as sourced.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
