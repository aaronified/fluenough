# Dictionary: adding a language

Source of truth: this wiki page. The recipe an orchestrating agent follows to build the dictionary of one more language. It is written from the Bengali proof run (2026-12-03), which built a second language with a config file and two small, language-neutral tool changes; Spanish is the pilot. The plan is [Plan-Dictionary](Plan-Dictionary), the pack is [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Your job is orchestration.** You write one config file, run one command, read the reports and change the config. You never write, edit or "fix" an entry, never type an IPA or a reading, and never change a tool to make a report pass: a tool defect is its own coder pull request (say so in your report). Tests run only in CI; the dictionary tools themselves you do run on the real data, that is the job.

## 0. Before you start

* The language has a Wiktionary extract on kaikki.org: `https://kaikki.org/dictionary/<Name>/kaikki.org-dictionary-<Name>.jsonl` (the name is the language's English name, `Bengali`; Hindustani is `Hindi`). Check it answers (`curl -sI`). The file is streamed, never kept: Bengali is 40 MB, Spanish 1.1 GB.
* The app has an IPA engine for the language: `tools/transcribe.py` must handle its code (`python3 -c "import sys; sys.path.insert(0,'tools'); import transcribe; print(transcribe.transcribe('<a word>', '<code>'))"` prints a reading and an IPA). The language's rules file `decks/<code>/<code>-phonetics.yaml` (in the decks repository) gives the narrow `[ ]` form. Without an engine there is no IPA: ship without and list it (there is no threshold), or stop and report.
* Tatoeba is optional. Its codes are ISO 639-3 (`ben`, `spa`, `tel`); check `https://downloads.tatoeba.org/exports/per_language/<code>/<code>_sentences.tsv.bz2` answers. `tatoeba.org` and `downloads.tatoeba.org` must be allowed hosts of your environment.
* Work in a worktree on a branch from the pipeline's branch (or `main`, once the pipeline has merged). Packs go on a branch from `main` of [aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks) (after the languages already there, so `dictionaries/index.json` lists every language). The tools are not in that repository: lay your worktree's over the decks checkout with `python3 tools/lay_tools.py <decks checkout>` ([Deck tools](Deck-Tools#lay_toolspy)), and again after each change to the config.
* Disk: stream, and delete the work folder afterwards. A small language needs under 100 MB in all.

## 1. Write the config: `tools/dictionary_langs/<code>.yaml`

Copy the nearest language's file (`es.yaml` for a Latin-script language, `bn.yaml` for an Indic one) and change the values. Quote every scalar (YAML reads an unquoted `no:` as false). The keys that decide the result:

| Key | What to put | Mistake it prevents |
|---|---|---|
| `language`, `name` | The code the app uses (`bn`) and the English name | The pack lands in `dictionaries/<code>/` |
| `scripts` | Unicode script prefixes of the headword letters: `["BENGALI"]`, `["DEVANAGARI"]`, `["LATIN"]` | A headword in another script (an English word, a symbol) is skipped and listed. `python3 -c "import unicodedata; print(unicodedata.name('ক'))"` shows the prefix |
| `sources.wiktionary` | `dump`, `url`, `lang_code`, `page_url` with `{title}` and the language's section (`#Bengali`) | Wrong credits and links |
| `sources.tatoeba` and `examples.tatoeba` | The ISO 639-3 code as `lang`, `translation: "eng"`, the limits copied from `es.yaml` | Leave both blocks out if Tatoeba has too little |
| `filters.pos` | Map the part-of-speech names the extract uses to the short codes. Count them first (see step 2). Add the language's own (Bengali `classifier: "clf"`). Proper nouns (`name`), `suffix`, `prefix`, `character` are left out | A part of speech not listed is skipped, silently by you but counted in the report |
| `filters.drop_sense_tags` | Copy Spanish's safety set (`archaic obsolete rare offensive derogatory pejorative proscribed ethnic-slur slur vulgar misspelling nonstandard`). Add a tag only when the data shows one that means "do not teach this" | The validator's gate fails when a dropped tag is left in a sense |
| `filters.drop_form_tags` | Copy Spanish's (it removes the source's table markers and its `romanization` rows) | Junk rows in the forms table |
| `filters.form_strip`, `filters.forms_in_script` | Optional. Only if the forms rows hold notes or romanisations (step 3). `form_strip` is a list of regular expressions cut from a form's text; `forms_in_script: true` drops a form with a letter outside `scripts` | Search keys made of a table note |
| `filters.script_forms` | Optional. A list of `{tag: "Urdu", scripts: ["ARABIC"]}`: a source form row with that tag (case-insensitive) written only in those Unicode script prefixes goes to the entry's `hf` (the headword's sourced spelling in another script, searchable); a tagged row outside the scripts is dropped and reported. Never transliterated: only what the source gives, vowel marks as given (the report counts them for native review). Empty: unchanged | Hindi's Urdu spelling, Chinese Traditional/Simplified |
| `engines` | `ipa: "transcribe"`, `phonetic_rules: "decks/<code>/<code>-phonetics.yaml"`, `reading: true` only for a language whose engine gives a Latin reading that differs from the headword (the Indic scripts, Japanese, Chinese...), `variety` (what the IPA is) | IPA or a reading from anywhere but the engines |
| `collation.alphabet` | The letters in dictionary order, each a string, **in NFC**. A letter written as a base plus a nukta (Bengali ড় = U+09A1 U+09BC) must be written as that pair, because U+09DC, U+09DD and U+09DF do not survive NFC. A longer unit beats its letters. Do not list vowel signs or the virama: they sort after the letters by code point | A wrong order of the list and of the jump letters |
| `collation.sort` | Optional. Absent or `"alphabet"`: today's key, the letters in order (right for Latin, Bengali and the other Indic scripts). `"codepoint-nfc"`: the primary key is the NFC code point order of the headword, right for precomposed Hangul (가나 before 각, which the alphabet key gets wrong because it keeps only an unlisted character's initial). `"nfd"`: full NFD code point order. Anything else is a config error. The jump letters and the letter rail still come from `collation.alphabet`, whatever the sort; a headword whose letter is not listed lands on `#`. `"vi"` (Vietnamese): a table-driven sort, the letters `a ă â b c d đ e ê ...` (a base letter with a breve, circumflex or horn is its own letter) and then the tone marks in the order none, grave, hook above, tilde, acute, dot below; list the language's letters in `collation.alphabet` for the jump letters. Japanese kana and kanji and Chinese will likely use `codepoint-nfc` or a later reading-based sort (not built) | Hangul out of syllable order; a wrong jump letter |
| `search.lower_map` | Optional. `{"I": "ı", "İ": "i"}` for Turkish, Azeri and Crimean Tatar: mapped before lower case in the key, the word splitter, the block matcher and the collation. Without it `ISPARTA` folds to `isparta`, not `ısparta` | Dotted and dotless i |
| `search.word_joiners` | Optional. Single characters kept inside a word when letters are on both sides: Hebrew `["׳", "״", "־", "'", "\""]`. For example linking and block-list matching only | A block word hitting a longer word that holds it (`אנס` in `צ'אנס`) |
| `filters.target_first_alternative` | Optional. `"\\"` (one backslash): a form-of target `a\b` is `a` | Unresolved form-of targets |
| `filters.max_forms_by_pos` | Optional. `{verb: 2000}`: the forms cap of those parts of speech, over `max_forms`. Check `pack.budget_*` | Turkish, Hungarian and Finnish verbs cut at the global cap |
| `filters.keep_sense_tags` | Optional. `["cantonese"]`: keep only senses with one of these tags; a record with none is dropped and counted | A shared extract (Chinese) used for one variety |
| `filters.gloss_form_of` | Optional. `[{pattern: "^(.+?) of (\\S+)$", prefixes: ["third-person singular", "plural"]}]`: a sense whose gloss only says "<description> of <word>" becomes a form row of that word (it must be an entry), the description its tag | Hungarian's ~5,700 possessive-form records with no `form_of` |
| `filters.forms_info_only_tags` | Optional. `["classifier"]`: form rows with those tags are shown but not indexed | Classifiers found as a search key |
| `filters.drop_sense_topics` | Optional. `["sexuality", "sex"]`: drop senses whose Kaikki topics hold one of these (lower case); an entry left with no sense is dropped | Dropped senses and entries in the convert report |
| `examples.tatoeba.exact_accent` | Optional. `true`: sentences link only on accents-intact words, and a hyphenated headword needs the hyphen in the sentence | Accented/hyphenated headwords linked through a plainer spelling |
| `search.strip_marks` | `true` where marks are accents (Latin: `nino` finds `niño`), `false` where they are letters (Indic scripts) | A search that cannot tell two Bengali words apart, or that cannot find an accented word |
| `checks` | Six to ten real searches the built pack must answer: a headword in its script, one with a conjunct or special letter, a form that lands on its base word (`via: "f"`), a Latin reading with and without its marks (`via: "h"`), an English gloss (`via: "g"`). Take the ids from the converter's output, never invent a word | A pack that builds but cannot be searched |
| `pack.min_app` | The placeholder (`"0.14.0"`) until the Words tab ships | |

## 2. Look at the source first (five minutes)

Download the extract to the scratch folder once and count (`json`, one line per record): the `pos` names, the sense `tags` and `raw_tags`, the form `tags`, and read two or three records of a common noun and a verb. This is where you find a part of speech to map, a tag to drop and whether the forms rows are clean.

## 3. Run the chain

Run it, and every command below, from the decks checkout with the tools laid over it: the phonetic rules it reads are that repository's, and the `decks/` of a code checkout is an old, frozen copy.

```sh
python3 tools/dictionary_run.py <code> --work $SCRATCH/work --out $SCRATCH/out
```

It runs fetch, convert, examples (if Tatoeba is configured), normalise, validate the entries, build, validate the pack with the test searches, and writes the spot-check sheet; it stops at the first failing gate. `--skip-fetch` reuses the extract. Each step prints its counts, wall time and peak memory; the work folder keeps the reports: `convert-report.json` (what was skipped and why), `examples-report.json`, `normalise-report.json` (entries the engine could not cover, listed), `build-report.json` (coverage per field), `run-report.json` (each step's time).

Read the reports, change the **config** only and run again. Things to check each time:

1. `convert-report.json`, "skipped": every reason with its examples. A large count of "form not kept" or "record dropped: no usable sense" is normal; a reason you cannot explain is not.
2. A sample of forms rows. If a form holds brackets, a slash, Latin letters or words that are notes (Bengali noun tables did: `মাসটি (maśṭa (colloquial), maśṭi (formal))`), set `form_strip` and `forms_in_script` and rerun.
3. `normalise-report.json`: how many entries have no IPA. Do not hand-fill; list the count and the examples in your report.
4. A sample of the sentences: they must hold the headword or one of its forms as a **whole word** (a wrong link means the word splitter cut a word at its marks: that is a tool defect, report it).
5. The validator's message, if it fails. A failing test search is a real finding, not a reason to loosen the check.

## 4. Pack, index, reports

On a branch from `main` of `aaronified/fluenough-decks` (with the languages already published), the tools laid over it:

```sh
python3 tools/dictionary_run.py <code> --skip-fetch --work $SCRATCH/work --out dictionaries   # writes dictionaries/<code>/
python3 tools/dictionary_index.py index --root dictionaries                                    # rewrites dictionaries/index.json for every language
python3 tools/dictionary_index.py report <code> --work $SCRATCH/work --pack dictionaries/<code> --out dictionaries/<code>/BUILD-REPORT.md
python3 tools/dictionary_index.py spotcheck <code> --pack dictionaries/<code> --out dictionaries/<code>/SPOTCHECK.md
python3 tools/dictionary_validate.py --all dictionaries      # every pack against its config, and the index against the packs
```

Never edit `dictionaries/index.json` by hand: when two language branches both changed it, take either side and run `index` again. Commit the pack folder, the index, `BUILD-REPORT.md` and `SPOTCHECK.md`; the pack pull request goes to `main` of `aaronified/fluenough-decks` as a draft until the tools it was built with have merged. Deck-side files are not touched. The language's config goes to `main` of the code repository in its own pull request (docs and tools are not deck content).

## 5. Run ten lookups and report

With the reference reader, `python3 tools/dictionary_pack.py dictionaries/<code> "<query>"`, run ten real searches: a headword in the script, a single letter, a conjunct or special letter, a form (it must land on its base word and say so), the Latin reading with and without marks, an English word, a prefix. Paste the results.

Your report has: the pull request numbers; counts (entries, forms, keys, gloss words); coverage per field (the build report's table); the size of the pack and the time and peak memory of each step; the number of entries without IPA with examples; how many entries carry Tatoeba examples; the ten lookups; every change you needed beyond the config, listed as **"tool change needed for `<code>`"** with the reason (a defect in a tool is evidence the design is not config-driven, so each one is reviewed); and anything a native reviewer should read (the spot-check sheet).

## What the Bengali run needed

Config only: everything in `bn.yaml`. Two tool defects were found, both language-neutral and both about Indic scripts, and one optional config pair was added for dirty forms rows:

* The example linker cut words at every vowel sign (a letters-only pattern; marks are not letters), so Bengali sentences were linked to the wrong entries. Fixed: a word is letters and the marks inside it.
* A Latin reading was indexed with its marks only (`bhāt`), so `bhat` found nothing in a language whose `strip_marks` is false. Fixed: the reading is indexed both as written and with its marks removed.
* `filters.form_strip` and `filters.forms_in_script` (optional, off by default, so Spanish is unchanged): Bengali's declension tables put notes and romanisations in about 10,000 forms rows.

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).

## Owner rule: script and language (2026-12-04)

Owner, 2026-12-04, verbatim: "Stop deck work after the current ones complete. Instead do the dictionaries of all first list languages first. And remember, even when script is not learnt, the dictionary will be in the language's script only. All meanings in english. If a language has two scripts, the dictionary will be in the first script (like devnagari for Hindustani)."

For a new language this means: `scripts` in the config is the first script of the language entry in `assets/languages.yaml` only (Hindustani `["DEVANAGARI"]`, Chinese Simplified Han only, Japanese kana and Han), `forms_in_script: true` so no romanised form is kept, and `engines.reading: false` unless the reading is in the language's own script (Japanese kana). The page of each language says which script was taken and why. Order and the rest: [Plan-Dictionary](Plan-Dictionary#owner-order-first-list-dictionaries-own-script-only-2026-12-04).

Correction (2026-12-04, owner, relayed): "Dictionary entries will have all scripts, btw." The headword is in the first script; sourced spellings in the other scripts are kept as other forms (so `scripts` lists the first script for the headword, and the other-script forms are carried and searchable). See [Plan-Dictionary](Plan-Dictionary#owner-order-first-list-dictionaries-own-script-only-2026-12-04). Whether the pack format can carry them is checked first; if not, report it.
