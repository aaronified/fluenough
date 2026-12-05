# Dictionary: French (`fr`)

Source of truth: this wiki page. Build notes of the French dictionary pack, first built 2026-12-04 and rebuilt 2026-12-05 with main's current tools (`python3 tools/dictionary_run.py fr`), config only ([tools/dictionary_langs/fr.yaml](https://github.com/aaronified/fluenough/blob/dict/fr-config2/tools/dictionary_langs/fr.yaml), branch `dict/fr-config2`, the same file as `dict/fr-config`; pack on branch `dict/fr-pack2`, no pull request opened yet; the earlier build is on `dict/fr-pack`). Rules: [Plan-Dictionary](Plan-Dictionary), recipe [Dictionary-New-Language](Dictionary-New-Language), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Rebuild of 2026-12-05 (tool PRs #1925 and #1931)

Rebuilt from the unchanged config with the current tools (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the 8-step key fold). No config change.

* Entries 85,613 to 85,614, forms 442,088 to 442,075, index keys 396,834 to 396,824, Tatoeba sentences 39,466 to 39,411 (on 17,335 entries, was 17,307), entries with any example 19,819 to 19,798, pairs blocked 2,810 to 3,223 (the block lists now run at build time, including on the Wiktionary examples: 162 Wiktionary examples dropped, listed as "example dropped: a blocked word, link or number"). Pack 10,686,008 to 10,684,949 bytes, 101 files, largest 454,589.
* New skip reasons: "form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags)" (23: `ac -> avec`, `eine -> une`, `oe -> ouais`) and "... tagged misconstruction" (2: `comme même -> quand même`), the redirect rows now going through `drop_form_tags`; "form dropped: the source marked it with an error- tag" (7: `curriculums vitæ`, `pare-feux`, `reais`); "sense tag removed: an error- tag" (18: `coke: error-lua-timeout`, `scier: error-lua-exec`, `bibi: error-misspelling`). No "gloss holds unparsed markup": no French gloss carries wiki markup.
* "form not kept: its base word is not an entry": 28,871 (was 28,870), the biggest skip. The 28,871 records are mostly participles and inflected forms whose lemma Wiktionary lists without an entry in this extract (`aberrant -> aberrer`). `filters.target_fold: "search"` was tried on the same extract: it resolves 3,854 more targets, but the key strips accents, which French spelling uses for grammar (participle rows `bravés` and `ringardisées` landed on the adjective `brave` and the noun `ringardise`), so a sample of 30 of the new rows holds visibly wrong ones. Not adopted; the redirects stay dropped.
* `--audit-blocklist` on the new pack: 0 examples hit the block lists. All 8 test searches pass.

## Script taken and why

LATIN script (`scripts: ["LATIN"]`), the only script of the `fr` entry in `assets/languages.yaml`. Owner, 2026-12-04: the dictionary is in the language's own script, glosses in English. French has one script, so there are no other-script spellings to carry (`filters.script_forms` is not set) and `engines.reading` is false (the headword is already Latin). `search.strip_marks` is true, so `ete` finds `été` and `ca` finds `ça` (`œ` is a letter of its own and is not folded to `oe`).

## Numbers

| | |
|---|---|
| Entries | 85,614 (was 85,613) |
| Forms rows | 442,075 (was 442,088) |
| Index keys | 396,824 (was 396,834) |
| Gloss words | 62,580 |
| IPA coverage | 85,486 of 85,614 entries (99.85%), narrow `[ ]` form on 85,486 (99.85%) |
| Examples | 39,411 Tatoeba sentences on 17,335 entries; 19,798 entries with any example (Wiktionary's own examples on 5,269 entries) |
| Pack size | 10,684,949 bytes (10.2 MiB), every file gzip, 101 files, largest 454,589 bytes |
| Version | Wiktionary extract of kaikki.org `French` (404,127 lines), Tatoeba `fra` with English translations (373,898 pairs) |

## IPA

All IPA and narrow forms come from `tools/transcribe.py` and `decks/fr/fr-phonetics.yaml` (the app's engines), never from the source. The phonetics file lives on `decks-live`, not `main`, so the build copied it beside the tools (it is not committed on the config branch). 128 entries have no IPA (as before): the engine cannot read them (`CannotRead`): abbreviations and symbols such as `A.M.`, `4x4`, `E=mc²`, ordinals written with digits (`1o`, `15e`), and words with letters outside French (`piñata`, `bokmål`, `háček`, `ångström`). Not filled by hand.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form not kept: its base word is not an entry | 28871 | aberrant -> aberrer, abluent -> abluer, abstruse -> abstrus, accolade -> accolader |
| record dropped: no usable sense | 2954 | language, colon, software, computer |
| sense dropped: tagged obsolete | 1068 | abject, abjurer, or, for |
| sense dropped: tagged archaic | 901 | ablactation, abord, y, language |
| sense dropped: tagged derogatory | 773 | bled, woke, pomme, province |
| sense dropped: tagged rare | 577 | able, ablution, abord, bot |
| sense dropped: tagged vulgar | 462 | colon, bite, m, pipe |
| example dropped: a blocked word, link or number | 162 | nu, nu, nu, de |
| sense dropped: tagged nonstandard | 138 | computer, al, pet, MM |
| record dropped: headword not in the language's script | 108 | nº, 2, &, 69 |
| sense dropped: no gloss | 101 | ore, barra, pastorale, collodion |
| sense dropped: tagged offensive | 72 | boy, baleine, gueux, citron |
| sense dropped: tagged misspelling | 70 | colon, concessionaire, ect., inclu |
| sense dropped: tagged proscribed | 62 | digital, futur, vs., tranche |
| form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) | 23 | ac -> avec, eine -> une, eine -> une, oe -> ouais |
| sense tag removed: an error- tag | 18 | coke: error-lua-timeout, scier: error-lua-exec, bibi: error-misspelling, pilule: error-lua-exec |
| sense dropped: tagged slur | 12 | Paki, bougnoule, giaour, raton |
| form dropped: the source marked it with an error- tag | 7 | curriculums vitæ, bla-blas, pare-feux, reais |
| sense dropped: tagged pejorative | 2 | bourbine, islamo-gauchisme |
| form not kept: its sense is tagged misconstruction (filters.drop_form_tags) | 2 | comme même -> quand même, décennaire -> décénaire |

* The pipeline's safety set (all lower case) is dropped: archaic, obsolete, rare, offensive, derogatory, pejorative, proscribed, ethnic-slur, slur, vulgar, misspelling, nonstandard.
* Form rows tagged `error-unrecognized-form`, `error-unknown-tag`, `misconstruction`, `misspelling`, `hypercorrect`, `pronunciation-spelling` and the usual table markers are dropped.
* Form rows tagged `multiword-construction` (compound tenses such as `avoir + past participle`, about 91,000 rows) are dropped: they are table labels, not forms.
* The forms tables also carry IPA transcriptions as rows (`mɑ̃ʒ`, `/ʃwa.ʁe/`, 1,582 rows). `filters.form_strip` cuts any form holding a letter of the IPA block (U+0250 to U+02AF) or a combining mark to nothing, so it is dropped; French spelling uses neither.
* Proper nouns (`name`), `character`, `suffix`, `prefix`, `symbol` are not kept.

## Examples and the block list

Tatoeba has 373,898 French sentences with an English translation, 39,411 are linked (a sentence must hold the headword or a form as a whole word, its English must say a content word of one of the entry's glosses (`require_gloss_match`), and the once-preference of the pipeline spreads sentences over entries). The sentence and its English both pass the Blocker: the English side uses the shared `tools/dictionary_block_en.yaml`; the French side `block_words` (1,325 whole words, folded to lower case without accents) is **derived from this data, not invented**:

* French tokens that occur at least three times in Tatoeba sentences whose English the shared list refuses (for a reason other than the word Tatoeba, a link or digits) and in at least half of their sentences: 72 tokens (`merde`, `putain`, `sexe`, `suicide`, `viol`, `bite`...), minus ten that were noise (`appeal`, `clavardage`, `cocorico`, `coutures`, `empoigne`, `pilee`, `remplirai`, `tchat`, `transmissible`, `deconnez`);
* headwords of the Wiktionary extract whose senses are mostly (more than half) tagged vulgar, slur, ethnic-slur or offensive (174 headwords), with their single-word forms that share the first three letters of the headword; ten short or ambiguous ones were not taken (`m`, `ken`, `robert`, `tg`, `tirelire`, `clodo`, `NLP`, `RAF`, `Mamadou`, `PQ`, `boy`), and the form `chat` (cat) of `chatte` was left out. Compound headwords (hyphen or space) cannot be matched as one word and are not in the list.

`block_patterns` are `^tatoeba`, `^suicid`, `^pornogr`, `^prostitu`, `^masturb`, `^pedophil`, `^sexuel`, `^sexuell`, `^encul`, `^pute`. `block_phrases` block the self-harm phrases whose words are ordinary (`se tuer`, `se pendre`, `prendre sa propre vie`, `s'ôter la vie`, `mettre fin à ses jours`, `se donner la mort`). The Latin-letter pattern (`[a-z]`) used for the Indic packs does **not** apply: French is written in Latin. 3,223 pairs were blocked in the run (2,810 in the 2026-12-04 build). A scan of the shipped examples for the common obscenities, slurs and sexual words found none.

**Limits.** The list knows only what Wiktionary tagged and what the English filter caught; it is not a profanity list for French. A speaker should extend it with the obscenities and slurs Wiktionary does not tag before examples are shown without review. `me tuer`/`te tuer` and similar are blocked as self-harm phrases even when the sentence is a threat or a figure of speech.

## Collation

NFC alphabet `a` to `z`; accents are secondary (`ç` sorts with `c`, `é` with `e`). Test searches in the config (`checks`, 8: `maison`, `Été`, `ete`, `cœur`, `ça`, the form `chevaux` to `cheval`, the form `mangeait` to `manger`, the gloss `house`) all pass, and every check of the validator passes.

## Odd things found

* The French extract holds English-looking headwords that are French loanwords or relics (`book`, `computer`, `language`, `software`); several had only archaic or rare senses and were dropped (2,954 records with no usable sense), the rest are kept as sourced.
* 28,871 form records point to a base word that is not an entry (`aberrant -> aberrer`: `aberrer` has no entry); they are dropped.
* Wiktionary lists forms such as `100e` for `centième`; kept as sourced.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).

## Batch 4 rebuild (2026-12-05, tool PR #1936)

Rebuilt with main's tools after tool PR #1936; pack on branch `dict/fr-pack4`, config on `dict/fr-config4` (the file is new on main until [PR #1934](https://github.com/aaronified/fluenough/pull/1934) merges). Three config changes: `examples.tatoeba.exact_accent: true`, a tuned block list, and `filters.drop_sense_topics: ["sexuality"]`. "Before" is the batch 2 config rebuilt today with the same tools.

| | Before | After (batch 4) |
|---|---|---|
| Entries | 85,614 | 85,590 |
| Forms rows | 442,075 | 442,055 |
| Index keys | 396,824 | 396,786 |
| Gloss words | 62,580 | 62,565 |
| IPA | 85,486 (99.85%) | 85,462 of 85,590 (99.85%); 128 unreadable, as before |
| Tatoeba examples | 39,402 on 17,333 entries (19,796 entries with any example) | 39,309 on 17,297 entries (19,763 with any example) |
| Pairs blocked | 3,277 | 3,127 |
| Entries sensitive, no Tatoeba | 438 | 404 |
| Pack size | 10,684,509 bytes (this run's size with the old config) | 10,675,466 bytes (101 files, largest 454,310) |
| Audit hits | 0 | 0 |

**`exact_accent`.** A French word is linked only to a sentence that spells it with the same accents, and a hyphenated headword only to the hyphenated token: `facilité` no longer takes the sentences of `facile` (the noun `facilité` has none; the participle `facilité` has "Il a facilité les pourparlers"), and `sud-est` is linked to "Le sud-est de l'Angleterre est densément peuplé", not to `sud est`. Tatoeba links 39,402 to 39,309: the lost ones were mostly accent-folded wrong links.

**Block list.** The bare words `gueule`, `baiser`, `sexe`, `trombone`, `poutre`, `viole`, `pendu`, `suce`, `attarde` (with `attardee`, `attardes`, `attardees`) and the plurals `gueules`, `trombones`, `poutres` are out of `block_words` (15 words, 1,325 to 1,310). The block phrases (a regular expression searched in the folded sentence; a word is blocked unless it is in an ordinary use read in the Tatoeba data) now hold: `baiser` blocked except after a determiner or adjective (`un baiser`, `son premier baiser`, `le plus long baiser`) or in `baiser la main`; `gueule(s)` blocked except `gueule de bois`, `grande gueule`, `avoir de la gueule`, `tirer la gueule`, `gueule du loup / du poisson`, `gueule d'enterrement`; `sexe` blocked in `travailleur du sexe`, `mon / son sexe`, `sexe anal / oral`; `viole` blocked except with a law-like object (`violé la loi`, `son contrat`, `le serment`, `les brevets`, `le cessez-le-feu a été violé`); `pendu` blocked except `jouer au pendu`, `pendu au téléphone`, `pendu son chapeau`; `suce` blocked except `suce son pouce`, `a sucé son sang`, and `suce-moi / le / la` always; `attardé` blocked except after a reflexive (`s'est attardé`, `t'attarde`, `je me suis attardé`). `(?<!^)` is at the front of those phrases so that the headword alone (`baiser`, `gueule`, `viole`) is not refused and its entry can get examples; the nouns `baiser`, `gueule`, `trombone`, `poutre` now do.

Measured on the 373,898 Tatoeba pairs (a pair counts as blocked when the French or the English side is refused for any reason):

| Word | Pairs with the word | Blocked before | Blocked after | Why |
|---|---|---|---|---|
| `gueule(s)` | 107 | 107 | 69 | 38 pairs of `gueule de bois`, `grande gueule`, animals, `tirer la gueule` pass; `ta sale gueule`, `casser la gueule`, `se bourrer la gueule` stay blocked |
| `baiser` | 84 | 84 | 18 | 66 pairs about the kiss pass; the verb (`te baiser`, `envie de baiser`) stays blocked, by the French phrase or by "fuck" / "sex" in the English |
| `sexe` | 50 | 50 | 42 | 8 pairs of `de sexe féminin`, `même sexe`, `changer de sexe`; the English list blocks "sex" in the rest |
| `trombone`, `trombones` | 10 | 10 | 0 | the instrument and the paper clip |
| `poutre`, `poutres` | 10 | 10 | 0 | the beam (and the slang verb, "je les poutre") |
| `viole` | 26 | 26 | 18 | 8 pairs of violating a law, a contract, a ceasefire pass; every person "violé" stays blocked |
| `pendu` | 20 | 20 | 17 | 3 pairs (the hangman game, a hat on a peg, on the phone) pass; hangings of people stay blocked |
| `suce` | 10 | 10 | 8 | the thumb and the leech pass |
| `attardé` family | 20 | 20 | 15 | 5 reflexive uses pass; the insult stays blocked |
| `con` | 49 | 49 | 49 | kept: all 49 are the insult |
| `tronche`, `rosse`, `etrangle(e)` | 3, 3, 12 | all | all | kept: faces insulted, beatings, strangling of people (8 of 9 `étranglé` pairs) |
| `esquimau(x)` | 3 | 3 | 3 | kept (the offensive sense is dropped too) |
| `tain`, `pine`, `tzigane` | 0 | 0 | 0 | no pair; kept |

150 pairs are unblocked in all and none is newly blocked. I read every one of the 150 (not only 20 per word): all are ordinary sentences. What stays wrong: `pendue` (`La femme que ma sœur a tuée devrait être pendue`) was never on the list and ships (a hanging of a person; not a regression), and the English list does not see "hung" outside "hung himself". A French speaker should still extend the list.

**Sexuality senses.** `filters.drop_sense_topics: ["sexuality"]`: 63 senses in the Kaikki data carry the topic (`cunnilingus`, `vibromasseur`, `turlute`, `mettre` (to penetrate), `urophilie`, the BDSM roles `switch`, `verse`, `soumis`...); the convert report counts 56 dropped (the difference to 63 was not traced: senses the pipeline had already dropped for another reason come first), and 24 entries had no other sense and are gone (85,614 to 85,590: `échangisme`, `échangiste`, `charnellement`, `shibari`...). Ordinary senses of the same words stay (`patron`, `retrait`, `quatuor`, `fantasme` keep the rest). The price: `charnellement` and `fantasme` lose a clean sense; judged acceptable, adopted.

**Checks.** The sexist Tatoeba sentence 2201114 ("Cette blonde aux gros seins est bête comme ses pieds", English "big busted") is gone (the entry `bête comme ses pieds` keeps two clean sentences). Audit: 0 hits. All 8 test searches pass.
