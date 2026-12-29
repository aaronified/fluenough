# Deck format, schema 1

This page is the only deck format document (owner, 2026-11-02: "Wiki is the main home for all docs. other docs are obsolete"). `docs/DECK-FORMAT.md` in the repo is a pointer to it. Agents read it in the repo as `wiki/Deck-Format.md`. See [ADR-0044](ADR-0044-Documentation-Lives-In-The-Wiki).


**This file is the guide; `tools/validate_decks.py` is the test.** When the
two disagree, what the validator does is what passes CI, and this guide is
fixed to match it (owner, 2026-10-13, #506: "validator is the test.
deck-format is the guide"). This file also holds everything the old B1
format spec said that a deck author or a tool needs: that plan is folded
in here and deleted, and its history is in git and
[ADR-0036](ADR-0036-B1-Deck-Format).

A deck is a single UTF-8 YAML file, or a core and its layers (see
[Core and layer files](#core-and-layer-files)). Filenames are
`<deck-id>.yaml` and live under `decks/<language-code>/`; a layer lives one
folder down, in `decks/<language-code>/<native-code>/`.

Four kinds of deck exist: `vocab` (a list of cards), `grammar` (a pattern
table that expands into cards), `rules` (a table of a rule's forms over the
words of one kind, which expands into cards; see [Rules decks](#rules-decks))
and `reading` (passages with questions about them). Another kind of file,
`facts`, holds a language's daily facts rather than anything drilled. All
five share the same header, with the differences a core and a layer make. Beside them sit files that are not decks: the shared
[themes](#themes), each language's [number rules](#number-rules), and each
language's [path](#paths).

**Where the files are** (owner, 2026-12-27: "yes, use
aaronified/fluenough-decks"): decks and dictionaries are in the public
repository
[aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks),
on `main`, and a deck pull request targets it
([ADR-0065](ADR-0065-Decks-Download-From-Their-Own-Repository)). The `decks/`
paths on this page are paths in that repository. The tools are in
[aaronified/fluenough](https://github.com/aaronified/fluenough): lay them over a
decks checkout with its `tools/lay_tools.py`
([Deck tools](Deck-Tools#lay_toolspy)), then run every `tools/` command on this
page from the decks checkout. `--next-id` above all: in a code checkout it reads
an old, frozen `decks/` and hands out ids already used.

Validate before committing:

```sh
python3 tools/validate_decks.py decks/
```

### How the validator reports

- **Three kinds of message.** An error fails the run. A warning is a hint a
  contributor should read and, where it is wrong, explain. An info line
  never changes the exit code or the `N/M decks valid` line: it reports
  coverage, such as how much of a core a layer teaches. Each is printed
  under its file, `error`, `warning` or `info`, with where in the file it is.
- **Errors again at the end.** When a run fails, it ends with an `Errors:`
  section, after the `N/M decks valid` line, repeating every error: each
  cross-file error as `error: {message}` and each file's errors as
  `error: {file}: {where}: {message}`. CI's log is thousands of lines long
  and the cross-file errors print near the top, so the end of the log is
  where to read them. A passing run has no such section.
- **Checks across files** (card ids, refs, the path, phrasebook sizes, rows,
  bases coverage) print an error as `error: {file}: {where}: {message}`, and
  attach a warning or an info line to the file it is about. They report only
  on the files given now, on the command line or under a given directory.
  To check them, the validator also reads the rest of the language's files
  from `decks/<lang>/` and one folder below it, and from the folders of the
  given files, so a fixture tree in a temporary folder is read like the
  repository. A file read for context is never reported on.
- **The app agrees.** The Dart parser (`lib/core/data/deck_parser.dart`) never
  rejects a file the validator accepts, and both read every accepted file the
  same way, plain scalars included ([YAML values](#yaml-values)). Every
  rejection by the parser is also a validator error; the validator may
  check more.

## Script in prose: always with its reading

The owner: "Always keep the transliteration, even in descriptions or
labels." A learner reads a card's notes, meanings, descriptions, labels and
facts long before they can read the script. So wherever deck text other than
the word itself quotes a word, a letter or a sign in a script other than
Latin, its reading (in letters based on ISO 15919) follows it in parentheses:

```yaml
notes: "లేదు (lēdu) is 'there is not', the opposite of ఉంది (undi)."   # right
notes: "లేదు is 'there is not', the opposite of ఉంది."                  # rejected
```

- A suffix keeps its hyphen, `-ने (-ne)`; a vowel sign reads as its vowel,
  `ा (ā)`; a digit as its number, `३ (3)`.
- The reading may come first instead: `lēdu (లేదు)`.
- **Not needed** in the fields that are the word itself (`target`,
  `reading`, `ipa`, `forms`, `letters`, `term`, `example`, a passage's
  `text`), for signs with no sound of their own (the virama and the nukta),
  or, in text written for speakers of another language (a fact's `hi` or
  `bn`), for words in that reader's own script. A word in a third script
  there still takes one, in Latin or in the reader's script.
- **In a single file,** text that no key names a language for (`name`,
  `description`, a passage's `title`) is in the file's `native` language. So
  a Telugu deck for Bengali speakers needs no reading beside the Bengali of
  its description, and does beside a Telugu word there.
- **In a [core and its layers](#core-and-layer-files),** every string of a
  layer is read as written for the layer's native language, whatever its
  key, and every string of a core is the language learnt's. So a Bengali
  layer's own Bengali words need no reading, and a Telugu word in it does.
  A key never decides the language there: the slot keys `"lo"` and `"to"`
  are not Lao and Tongan.
- **The new prose fields** are held to it as every other: a note's `text`
  and a layer's note texts, a base's `meaning`, example translations, a
  rules layer's `slot_name`, slot labels, `prompts`, and each rule's `name`
  and `explanation`, a grammar layer's `name`, `slot_name`, `prompt`,
  glosses and `notes`, a layer's `name` and `description`, and a path's
  passage descriptions and region names, each read as written for its
  key's language, as a facts file's texts are. The language facts beside
  them (`word`, `base`, `ref`, `words`, `region`, a passage's `id`, a
  core's slot keys) are the word itself and need none.
- **Placeholders are checked before they are filled.** A layer that quotes
  its core's words as `{1}`, `{2}` (see [Notes](#notes)) holds no script at
  that point, so it needs no reading there: the reading comes with the word
  from the core.

`tools/transcribe.py` gives the reading, and `tools/validate_decks.py`
rejects a word without one.

---

## Header

Common to every kind.

| Field | Required | Notes |
|---|---|---|
| `schema` | yes | Must be `1`. |
| `id` | yes | Unique, `[a-z0-9-]+`, must equal the filename stem. A vocab or grammar deck's id starts with the language learned and then the language it is taught from: `hi-en-market` is Hindi from English. A facts file is about one language: `hi-facts`. A core's id is the language and a name, `te-home`; its layer's is the language, the native language and the same name, `te-en-home`, which is also the merged deck's id ([Core and layer files](#core-and-layer-files)). |
| `name` | yes, except on a core | Human-readable title. A core has none: each layer gives it, in its own language. |
| `kind` | no | `vocab` (default), `grammar`, `rules` for a [rules deck](#rules-decks) (a core and layers only), `reading` for [passages](#reading-decks), `layer` for a [layer](#a-layer), or `facts` for a [facts file](#facts-files). The files beside the decks have their own: `themes`, `numbers`, `path`, `romanisation`, `sounds` and `script`. |
| `part` | on a core | `"core"`, and only on a core ([A core](#a-core)). Left out everywhere else. |
| `core` | on a layer | The id of the core the layer translates, `"te-home"`. |
| `language` | yes, except on a layer | The language being learned. See below. A layer takes its core's. |
| `native` | yes, except on a facts file or a core | The language explanations are written in. A core has none: each layer names its own. |
| `license` | yes | SPDX identifier: `"CC-BY-SA-4.0"` in this repository ([Licensing deck content](#licensing-deck-content)). |
| `authors` | no | List of `{name, url?}`. |
| `source` | no | Where the content comes from: a URL, or for a book its title, author, year and licence, as in `"Sahaj Path, part 1, by Rabindranath Tagore (1930), in the public domain"`. The app shows it on the deck's page, and Settings lists it under Sources. |
| `description` | no | One or two sentences. |
| `tags` | no | Deck-level tags, e.g. `[beginner, core]`. The tag `unreviewed` marks a deck no native speaker has checked: the app says so on the deck's screen. `reviewed` marks one a speaker has checked; a deck is one or the other, never both. A file with a [culture note](#notes) must carry one of them. A deck of offensive words is tagged `offensive`; until native speakers have rated its words it is seen by the Offensive words review alone, and once rated it gains the tag `rated` and follows the adult gate (#630); `rated` on a deck not tagged `offensive` is an error. |
| `theme` | no | On a vocab deck: the theme it teaches, by its id in [`decks/themes.yaml`](#themes). |
| `genre` | no | `culture`, `proverbs`, `multiword` or `professional`: what a deck is about beyond the path ([Deck kinds](#deck-kinds-levels-hidden-decks-sources-creators-and-topics)). On a core or a single file, never a layer. Not `kind`: that is the file's structure. |
| `level` | on a genre deck | `A1` to `C2`: the lowest level the deck suits. |
| `hidden` | no (`true` on `professional`) | Left out of the Decks tab, Today and the path; found by search. |
| `professional` | on `professional` | A profession id from `decks/sections.yaml`. |
| `section` | no | Where the Decks tab lists it; defaults to its genre's section. |
| `weave` | no | Whether the courses weave its items in; defaults to its genre's. |

### `language`

| Field | Required | Notes |
|---|---|---|
| `code` | yes | BCP-47 primary subtag, e.g. `es`, `ja`, `pt`. This is the tag voices and the app key on. |
| `iso639_3` | yes | Three-letter ISO 639-3 code, e.g. `spa`, `jpn`, `hin`, `eng`. It names the language unambiguously, including languages with no two-letter code, and sits beside `code` rather than replacing it. |
| `name` | yes | English name of the language. |
| `script` | yes | A lowercase script name. The validator knows `latin`, `cyrillic`, `greek`, `arabic`, `hebrew`, `devanagari`, `bengali`, `gujarati`, `gurmukhi`, `odia`, `telugu`, `tamil`, `kannada`, `malayalam`, `sinhala`, `kana`, `han`, `hangul`, `thai`, `ipa`, `braille`, `sitelen_pona`, `signwriting` and `other`. Any other name is accepted with a warning ([ADR-0009](ADR-0009-Scripts-Are-Open)). Every script but `latin`, `cyrillic`, `greek`, `ipa`, `braille` and `signwriting` expects a `reading` on each card. `ipa` is for [the IPA course](#the-ipa-course) alone, and `braille` for [the English Braille course](#the-english-braille-course), whose answers are typed on the app's own braille keyboard. |
| `scripts` | no | For a language written in more than one script, every script it is taught in, `script` first: `["devanagari", "perso_arabic"]` for Hindustani, `["han", "han_traditional"]` for Chinese, `["han", "kana"]` for Japanese kanji decks ([below](#japanese-kanji)). Two or more names, none twice. A card's other spellings are written under [`target_scripts`](#a-cards-other-scripts-target_scripts). A script id is lowercase words joined by an underscore (`perso_arabic`, `ol_chiki`), as the app's own list of scripts has it; the validator accepts a hyphen too. |
| `tts` | no | BCP-47 tag handed to the TTS engine, e.g. `es-ES`, `pt-BR`. Defaults to `code`. Omitting it on a language with major regional variation is a mistake. |
| `rtl` | no | `true` for right-to-left scripts. Defaults to `false`. A deck's text is drawn in its own direction, not the interface's: a card's target, the tiles of the word-order drill (built from the right, the words in Latin letters excepted), and where the interface quotes it, as in "Answer: …", the quote is isolated from the words around it so that neither reorders the other. |
| `typed` | no | `false` for a language whose answers cannot be typed: its production is asked by choosing the word among others, in reviews, in lessons and in the check of a hard word, never by typing. Defaults to `true`. Only [the IPA course](#the-ipa-course) is `false`. [English Braille](#the-english-braille-course) is typed, on the app's own keyboard, which its script names. |
| `icon` | no | What the language's chip shows: the first letter of its own name, as `"हि"` for Hindi or `"Es"` for Spanish ([ADR-0027](ADR-0027-Language-Icons)). Give the same one on every deck of the language; the validator checks that they agree. Without one, a chip shows the first letter of the language's first card. |

### `native`

`{code, iso639_3, name}` — same meaning, for the learner's own language. Every
language named anywhere, learned or native, carries its ISO 639-3 code.

### YAML values

The validator and the app read a plain (unquoted) value the same way, as
YAML 1.2 does:

| Plain value | Read as |
|---|---|
| `true`, `True`, `TRUE`, `false`, `False`, `FALSE` | a boolean |
| `[-+]?[0-9]+` | a whole number, in base 10: `060` is 60 |
| `0o17`, `0x1F` | a whole number in base 8 or 16 |
| `1.5`, `.5`, `1e3`, `.inf`, `.nan` | a number with a fraction |
| `null`, `Null`, `NULL`, `~`, nothing | null |
| anything else: `yes`, `no`, `on`, `off`, `y`, `n`, `1_000`, `1:30`, `0b101` | text |

So `phrasebook: yes` is the text `"yes"`, not true, and is refused. Do not
lean on the table: **quote every value that is text, and every key that is
text too** (`"lo":`, `"stem":`, `"te-9001":`), as the examples below do.
Only three kinds of value stay unquoted, because they are meant as what
they are: booleans (`phrasebook: true`, `rtl: true`), whole numbers
(`schema: 1`, `words: 45`) and `null` for an empty grammar cell. A quoted
`"true"` is refused where a boolean is wanted. In a layer, and in a rules
core's `table` and `rules`, a key that is not text is an error: `1:` is the
number 1, and must be written `"1":`.

---

## Core and layer files

A deck may be written as two kinds of file instead of one
([ADR-0036](ADR-0036-B1-Deck-Format)):

- **The core** holds what belongs to the language learnt, the same for
  every learner: card ids, targets, readings, IPA, parts of speech,
  pictures, forms, [base words](#base-words-bases), the
  [rules](#sentences-and-their-rules-rules) a sentence uses, and the
  language facts of [notes](#notes).
- **A layer** holds what belongs to one native language: the deck's name
  and description, each card's meaning, its note texts, its examples'
  translations, and a grammar or rules deck's labels and explanations, keyed
  by card id.
- **Merged, they are one deck,** whose id is the layer's. A card the layer
  does not translate is not taught from that language: it is left out, not
  shown in English.

So teaching a language from Bengali as well as English means adding Bengali
layers; the core does not change. Every deck in a [B1 plan](#the-b1-plan)
is split into a core and its layers as the plan is written. A single-file
deck stays valid in every form it has, and may use every new card field.
[Rules decks](#rules-decks) exist only as a core and layers; reading decks
stay single-file (owner, 2026-10-14: "Keep reading decks single-file"),
[one file for each native language](#one-file-for-each-native-language); a
deck a learner adds in the app is single-file. A language's
[script guide](#script-guides) and [sounds file](#sounds-files) are split
the same way, into a core that keeps their letters and a layer per native
language that keeps their text (#498).

The ids in the examples below, `te-9001` and on, are made up. Take real ones
from `python3 tools/validate_decks.py --next-id te`.

**How a file is told apart,** in this order: `kind: "layer"` is a layer (a
`part` key on it is an error); else `part: "core"` is a core; else a `part`
key with any other value is an error, and the file is checked as a
single-file deck; else it is a single-file deck. A core is marked by `part`,
never by a missing `native`, so a forgotten `native` on a single-file deck
is not mistaken for a core. A single-file deck that gives `core`, `table` or
`rules`, or `kind: "rules"`, is refused with a message saying it belongs in
a core and layers; the app's parser refuses the same words.

### Files and ids

| File | Where | Id |
|---|---|---|
| Core | `decks/<lang>/<lang>-<name>.yaml` | `<lang>-<name>`: `te-home` |
| Layer | `decks/<lang>/<native>/<lang>-<native>-<name>.yaml` | `<lang>-<native>-<name>`: `te-en-home` |
| The merged deck | (none) | the layer's id, `te-en-home` |

- **`<name>`** matches `[a-z0-9]+(-[a-z0-9]+)*`, and is the same in the core
  and every layer of it.
- **The merged deck's id is the id a single-file deck of that course has
  today,** so placement, a learner's added deck and the review log all know
  it unchanged, and the language's path, which lists the core id
  (`te-home`), does not change. Splitting `decks/te/te-en-home.yaml` into
  `decks/te/te-home.yaml` and `decks/te/en/te-en-home.yaml` keeps the deck id
  and every card id.
- **Reserved names:** a deck's core is never `<lang>-facts`,
  `<lang>-numbers`, `<lang>-romanisation`, `<lang>-script`, `<lang>-sounds`
  or `<lang>-path`, the files beside the decks, and a deck's id never ends in
  `-script`. (The script guide and the sounds file have cores of their own
  under those names: a layer whose `core` is `<lang>-script` or
  `<lang>-sounds`, or ends in `-script`, is theirs, see
  [Script guides](#script-guides) and [Sounds files](#sounds-files).)
- **A core's name never starts with a native language's code,** nor with the
  name of a folder beside it: a core `te-en-x` would read as a deck of the
  `te-en` course. Nor is a core's id the id of any other file of the
  language.
- **A grammar or rules core's cells** take the core's id as their deck name:
  `te-grammar-past` expands to `te-grammar-past-<key>-<i>`, exactly as the
  single-file `te-en-grammar-past` does ([Expansion](#expansion)). Splitting
  a grammar deck keeps every cell id as long as the core's id is the old
  deck id without its native language, and the slots keep their order.
- **One namespace of card ids per language.** A card is written once in the
  language, in a core, a layer or a single-file deck, and `--next-id` sees
  all three. A core's card and a single-file deck's card with one id is
  refused (the one exception is a reading question, written in the reading
  deck's [file for each native language](#one-file-for-each-native-language)),
  and so is a ref, a `pair`, a pair note or a base naming a card no
  deck writes.
- **A core's `icon`** is held to the other decks' of the language, as a
  single-file deck's is. A layer has no language block and no icon.

### A core

```yaml
schema: 1
id: "te-home"
part: "core"
kind: "vocab"
language: { code: "te", iso639_3: "tel", name: "Telugu", script: "telugu", tts: "te-IN", icon: "తె" }
license: "CC-BY-SA-4.0"
authors:
  - { name: "Fluenough contributors" }
theme: "home"
tags: ["beginner", "unreviewed"]
cards:
  - id: "te-9001"
    target: "ఇల్లు"
    reading: "illu"
    ipa: "illu"
    pos: "noun"
    picture: "🏠"
    notes:
      - { id: "stem", kind: "behaviour", words: [{ word: "ఇంటి-", reading: "iṇṭi-" }] }
  - id: "te-9002"
    target: "నేను ఇంటికి వెళ్తాను."
    reading: "nēnu iṇṭiki veḷtānu."
    pos: "phrase"
    rules: ["te-rule-ki"]
    bases:
      - { word: "ఇంటికి", ref: "te-9001" }
      - { word: "వెళ్తాను", ref: "te-9003" }
  - ref: "te-9010"
```

| Field | Required | Notes |
|---|---|---|
| `schema` | yes | `1`. |
| `id` | yes | `<lang>-<name>`, the filename stem. |
| `part` | yes | `"core"`. It is what marks the file as a core. |
| `kind` | no | `"vocab"` (default), `"grammar"` or `"rules"`. Not `"reading"`: a reading deck stays a single-file deck. |
| `language` | yes | The full language block, `icon` included where the language's other decks give one. |
| `license` | yes | SPDX, for the core's content. |
| `authors`, `source`, `tags` | no | As on any deck. |
| `theme` | no | On a vocab core: the theme it teaches. |
| `cards` | on a vocab core | A non-empty list, below. |
| `pattern` | on a grammar core | [A grammar core](#a-grammar-core). |
| `table`, `rules` | on a rules core | [Rules decks](#rules-decks). |
| `native`, `name`, `description` | **not allowed** | They are the learner's language: each layer gives them. |

The file sits in `decks/<language.code>/`. A core no layer names is warned
of: no learner is taught it.

**A core card** has the language side only. It may give `id`, `target`,
`reading`, `ipa`, `alt_target`, `target_scripts`, `pos`, `gender`, `tags`, `audio` (with
`audio_credit`), `examples`, `modes`, `picture`, `image` (with
`image_credit`), `notes` (the core form, below),
`phrasebook`, `bases` and `rules`. It may **not** give `native`,
`alt_native` or `wiktionary`, which are the native language's and go in each
layer, nor `pair`: in a core a [pair note](#notes) names the partner, and
the card's sound-alike is taken from it.

**A set card,** `kind: "set"`, is the one other card a vocab core writes:
`id`, `kind`, `members` and, for a set of one slot across the words,
`shown` only ([Set cards](#set-cards)).

**A core example** is `{ target, reading?, ipa?, bases?, source? }`. Its
translation is in each layer, keyed by its target, so two examples of one
card may not have the same target, and the target is written in Unicode's
composed form (NFC), as every layer key that names it is. `source` names
where an example taken from outside came from (a Tatoeba sentence, a
Wiktionary quotation), per item (owner, #506: "Per item"); an example
written for the deck leaves it out. A layer never gives a `source`: the
sentence is the core's. How many examples a word card needs is in
[Card data](#examples).

**A core ref**, `- ref: "te-9010"`, lists a card written in another deck. It
may give `reading`, `ipa`, `tags`, `modes`, and `examples` and `notes` in the
core form; not `native`, `alt_native`, `not_synonyms` or `wiktionary`.

### A grammar core

The core keeps the table's language side, and the slot labels stay the keys
of `forms`:

```yaml
schema: 1
id: "te-grammar-past"
part: "core"
kind: "grammar"
language: { code: "te", iso639_3: "tel", name: "Telugu", script: "telugu", tts: "te-IN", icon: "తె" }
license: "CC-BY-SA-4.0"
pattern:
  slots: ["నేను", "నువ్వు"]
  entries:
    - lemma: "వెళ్ళు"
      key: "vellu"
      reading: "veḷḷu"
      forms: { "నేను": "వెళ్ళాను", "నువ్వు": "వెళ్ళావు" }
      readings: { "నేను": "veḷḷānu", "నువ్వు": "veḷḷāvu" }
```

A core `pattern` gives `slots` and `entries`, and each entry `lemma`, `key`,
`forms`, `reading`, `readings`, `ipa` and `ipas`, under every rule of
[Grammar decks](#grammar-decks). Its `name`, `slot_name`, `prompt` and
`notes`, and each entry's `gloss`, are in each layer: a core that gives one
is an error.

### A layer

```yaml
schema: 1
id: "te-en-home"
kind: "layer"
core: "te-home"
native: { code: "en", iso639_3: "eng", name: "English" }
name: "Home and neighbourhood"
description: "Rooms, the house and the street."
license: "CC-BY-SA-4.0"
tags: ["unreviewed"]
cards:
  "te-9001":
    native: "home; house"
    wiktionary: true
    notes:
      "stem": "Before an ending, it becomes {1}: ఇంట్లో (iṇṭlō), at home."
  "te-9002":
    native: "I will go home."
  "te-9010":
    native: "door"
  "te-9020":
    target: "ఇంటి పేరు"
    reading: "iṇṭi pēru"
    native: "surname (literally 'house name')"
    bases:
      - { word: "ఇంటి", ref: "te-9001" }
      - { word: "పేరు", base: "పేరు", reading: "pēru", meaning: "name" }
    notes:
      - { kind: "culture", text: "A Telugu surname often comes first, before the given name.", source: "https://en.wikipedia.org/wiki/Telugu_people#Names" }
```

| Field | Required | Notes |
|---|---|---|
| `schema` | yes | `1`. |
| `id` | yes | `<lang>-<native>-<name>`, the filename stem, where the core is `<lang>-<name>`. |
| `kind` | yes | `"layer"`. |
| `core` | yes | The core's id. The core is `<core>.yaml` in the folder above the layer's. |
| `native` | yes | The native language block, `{ code, iso639_3, name }`. |
| `name` | yes | The deck's title, in this language. |
| `license` | yes | SPDX, for the layer's text. |
| `description`, `authors`, `source`, `tags` | no | As on any deck. |
| `cards` | on a layer of a vocab core | A **mapping** from card id to what this language gives the card. |
| `pattern` | on a layer of a grammar core | Below. |
| `table`, `rules` | on a layer of a rules core | [The layer of a rules core](#the-layer-of-a-rules-core). |
| `language`, `theme`, `part` | **not allowed** | They are the core's. |

The file sits in `decks/<lang>/<native.code>/`. The validator reads the core
beside it even when the layer is validated alone, and checks the layer's
readings against the core's language and its
[romanisation file](#romanisation-files).

**An entry for a card the core writes:**

| Field | Notes |
|---|---|
| `native` | **Required.** The meaning. A card with no entry, or an entry with no `native`, is not taught from this language. |
| `alt_native` | As on any card. |
| `not_synonyms` | As on any card: the card's refusal of listed synonyms (ADR-0050). |
| `notes` | A mapping from the core note's `id` to its text in this language ([Notes](#notes)). |
| `examples` | A mapping from a core example's `target`, exactly as the core writes it, to its translation: text, or `{ native, bases }`, where `bases` gives the example's inline bases their meanings as the card's `bases` below does. |
| `bases` | A mapping from the `word` of one of the core card's inline bases to its meaning: text, or `{ meaning, wiktionary }` ([Base words](#base-words-bases)). |
| `wiktionary` | `true` ([The Wiktionary link](#the-wiktionary-link)). |
| `dictionary` | A short entry imported from Wiktionary, `{ senses, etymology?, source }` ([A dictionary entry](#a-dictionary-entry-dictionary)). |
| `explanation` | Only on a [set card's](#set-cards) entry, which gives `native`, its name, and `explanation`, both required, and nothing else. |

Anything else, `target`, `reading`, `ipa`, `pos`, `tags`, `modes` and the
rest, is an error on such an entry: a layer cannot change the word.

**An entry for a card the core lists by `ref`:** the same fields, but
`native` is optional. With it, the card has its own meaning in this deck, as
a ref with `native` has today. Without it, the card takes the meaning of
the card it names, through a deck of the same native language, as
[a ref](#a-word-in-more-than-one-deck-ref) does; the entry may still give
`alt_native` and `wiktionary`. It gives `notes` and `examples` only where
the core's ref gives core-form ones for it to key on.

**A card only this layer has** is an entry whose id the core does not have:
a whole single-file card without its `id` line, since the key is its id.
`target` and `native` are required and every card field is allowed, `pair`
included, with notes in the [single-file form](#notes) and bases written in
full. Its id is taken from the language's sequence like any other. Use it
for what only these learners need: Bengali false friends for a Bengali
speaker learning Hindi, say. A layer whose own card has a culture note is
tagged `unreviewed`, as the one above is, since the claim is in the layer.

**A layer of a grammar core** gives the learner's side of the pattern:

```yaml
pattern:
  name: "Past tense"
  slot_name: "person"
  prompt: "{lemma} ({gloss}) — {slot}"
  slots: { "నేను": "I, నేను (nēnu)", "నువ్వు": "you, నువ్వు (nuvvu)" }
  entries: { "vellu": "to go" }
  notes: "The past adds -ఆ- (-ā-) before the person ending."
```

`name`, `slot_name` and `entries` are required, and `prompt` is retired (see
[`pattern` fields](#pattern-fields)); `entries` maps each
core entry's `key`, or its lemma where it has none, to its gloss, and
**every core entry must have one**: the validator errors on an entry with
no gloss (`gives no gloss for ...`), and on a key that is not an entry of
the core. `slots` is optional: it maps a core slot to the label `{slot}`
shows, and a slot without one shows its key; a key that is not a slot of
the core is an error. `notes` is optional.

**What the validator checks on a layer:**

- **Errors:** an entry that names nothing in the core (a note id, an
  example's target, an inline base's word or a grammar entry the core does
  not have), so that a core edit cannot silently lose a translation; a
  missing `native` on a card the core writes; a field that belongs to the
  word; a text key that is not in Unicode's composed form (NFC), since a
  key must match the core's text letter for letter.
- **Warnings:** a core note with no text here, an example with no
  translation, and an inline base with no meaning: learners from this
  language do not see them, or see the base without one.
- **One info line:** `covers n of m cards of te-home (p%)`, how much of the
  core this layer teaches.

### What the merged deck is

The app merges each layer with its core into one deck, and the validator
checks the same deck:

- **The deck:** the layer's id, `name` and `description`; the core's `kind`,
  `language` and `theme`; the layer's `native`. Its `license` is the core's
  when the two agree, else `"<core's> AND <layer's>"`. Its tags are the
  core's, then the layer's, and `reviewed` is dropped when either says
  `unreviewed`, so a deck reads as unreviewed until both files are checked.
  Its authors are the core's then the layer's.
- **Its cards,** in the core's order: each written card the layer gives a
  `native`, and each ref that has a meaning in this language, by the layer
  or through a deck of the same native language; a ref with neither is
  skipped. The layer's own cards follow, in the layer's order. Its `source`
  is the layer's, else the core's; its `theme` the core's.
- **A merged card** takes the word from the core and the meaning,
  `alt_native` and `wiktionary` from the layer. Its notes are the core's, in
  order, each with the layer's text, its placeholders filled; a note with
  no text in this layer is left out. Its examples are the core's, each with
  the layer's translation; one without is left out. Its `pair` is the
  partner of its first pair note.

### Splitting a deck

`python3 tools/split_deck.py decks/te/te-en-home.yaml` does all of this
(#397): it writes the core and the English layer, deletes the old file,
and refuses to write a split that, merged back, would not be the old deck.
`--check` tries it without writing. By hand, or checking what the tool did:

1. The core is `decks/<lang>/<lang>-<name>.yaml`, its id the old deck id
   without the native language: `te-en-home` gives `te-home`.
2. The layer is `decks/<lang>/<native>/<old id>.yaml`, with the old id.
3. **Every card id stays as it is.** A card the old deck wrote is written in
   the core, with its meaning, notes and translations in the layer; a ref
   stays a ref. A note written as text becomes a core note
   `{ id: "n1", kind: "note" }`, its text the layer's `"n1"`. A card's
   `pair`, which a core cannot give, becomes a pair note: the card's one
   note when it names the partner, else a new note `"pair"` whose text names
   the partner, its reading and its meaning.
4. A grammar deck keeps every entry's `key` and the order of its slots, so
   its cells keep their ids.
5. **The old file is deleted in the same change.** The validator refuses the
   two side by side: they have the same id.
6. **Nothing goes in `pubspec.yaml`.** The app bundles no deck: it downloads
   them from the decks repository ([ADR-0037](ADR-0037-Decks-Download-From-Main),
   [ADR-0065](ADR-0065-Decks-Download-From-Their-Own-Repository)), so a new layer
   folder needs no asset line. `decks/index.json` is regenerated there after the
   merge ([How the app gets decks](#how-the-app-gets-decks-indexjson)).
7. The path does not change: it lists the deck's core id, `te-home`, which
   the single-file deck had too. Once a language has a core, its path needs
   its [B1 plan](#the-b1-plan).

**Where the split stands (2026-10-13).** Every vocab and grammar deck is
a core and an English layer: Hindi, Marathi, Gujarati, Kannada, Assamese
and Spanish with their B1 rewrite, and Bengali and Telugu by
`tools/split_deck.py` (#498: "Change them via grep", owner, 2026-10-13).
Japanese (hidden) stays single-file: a language with a core needs a
[B1 plan](#the-b1-plan) in its path, and Japanese has none, so
`ja-en-hiragana` is not split (owner, 2026-10-16, #498: "Keep
single-file"). It stays as it is until Japanese is worked on again.
Each language's script guide and sounds file are split too ("Split script
+ sounds", owner, 2026-10-13); its path, facts, numbers and romanisation
files stay one file. **Reading decks stay single-file** (owner, 2026-10-14:
"Keep reading decks single-file"): the validator refuses a core of
`kind: "reading"`, and `tools/split_deck.py` leaves them alone. A
validator warning on a B1 deck still single-file
([The B1 plan](#the-b1-plan)) is how a language's remaining decks show.

---

## Vocab decks

```yaml
schema: 1
id: es-en-core-100
name: Spanish Core 100
kind: vocab
language: { code: es, iso639_3: spa, name: Spanish, script: latin, tts: es-ES }
native:   { code: en, iso639_3: eng, name: English }
license: "CC-BY-SA-4.0"
tags: [beginner, core]
cards:
  - id: es-0001
    target: la casa
    native: the house
    pos: noun
    tags: [noun, home]
```

### Card fields

| Field | Required | Notes |
|---|---|---|
| `id` | yes | The language learned and a number, `es-0001`: unique in the language, across every deck and course. **Never reuse or renumber** — review history is keyed on it. |
| `target` | yes | The text in the language being learned. |
| `native` | yes | The meaning, in the learner's language. |
| `reading` | no | Romanisation, as the language's [romanisation file](#romanisation) says: for the Indic languages, letters based on ISO 15919, as the word is said. Required in practice for non-Latin scripts. |
| `ipa` | no | How the word is said, in the IPA: broad, without the slashes, which the app adds, as `"paːlu"` ([ADR-0025](ADR-0025-Iso-15919-And-Ipa)). `tools/transcribe.py` writes one. |
| `phonetic` | no | The word in a narrow IPA transcription, inside square brackets: `"[ˈkʰæt]"`. `ipa` stays broad and is still what the app compares; this is the finer form, for a pronunciation check. Written only by tools, never by hand (owner, 2026-10-26; wiki: Plan-Ipa-Revamp-And-Language-Phonology): `tools/import_phonetic.py` takes it from Wiktionary, then `tools/derive_phonetic.py` derives it by the language's [phonetic rules](#phonetic-rules-files) for a card Wiktionary has none for. Both add the two lines after the card's `ipa:` line as text and touch nothing else, and skip a card that already has a `phonetic`. IPA letters and marks only, in `[ ]`, NFC (the validator checks it). Needs `phonetic_source`. **A deck can use it only once a release that reads it is out: the released parser rejects unknown fields** (0.6.6 reads it). The app reads it and does not show it yet. **Attribution** (owner, 2026-10-30): Pronunciations in [ ] adapted from [Wiktionary](https://en.wiktionary.org), licensed [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The app's Sources screen carries the same line. |
| `phonetic_source` | with `phonetic` | Where `phonetic` came from: `"wiktionary"` (a Wiktionary entry has this form) or `"rules"` (derived by the language's rules, so less certain). Required when `phonetic` is given, and only then. The app may treat the two differently. |
| `alt_target` | no | Additional answers accepted in production drills. |
| `target_scripts` | no | For a language whose block lists several `scripts`: the word spelled in each script but the first, `{ perso_arabic: "کتاب" }`. See [below](#a-cards-other-scripts-target_scripts). |
| `words` | in a B1 deck in a script without spaces | The target's words, in order, `["我", "听不懂"]` for 我听不懂 (wǒ tīng bu dǒng): for Chinese, Japanese and Thai, written without spaces. Allowed on any card. See [Base words](#base-words-bases). |
| `alt_native` | no | Additional meanings accepted when the meaning is typed, in Hear (ADR-0034). **An English `native` or `alt_native` separates alternatives with `;`** (`Take care!; Careful!`): the typed-meaning grader accepts each `;`-separated part and no other split, so a meaning with a sentence break (`.`, `!` or `?` then more text, outside brackets and abbreviations such as `Mr.`) and no `;` is a validator error (#924). A card whose sentences must all be said is listed in `MEANING_ALL_REQUIRED` in `tools/validate_decks.py`; the check covers a card's `native` and `alt_native`, not its examples. |
| `not_synonyms` | no | Typed English answers the [synonym sets](ADR-0050-English-Synonym-Sets) must not accept for this card (ADR-0050, #924): a quoted list of words in comparison form (lower case, no leading `to`, no punctuation), each once, none of them one of the card's own answers. It is the escape for a set partner that is the wrong sense here, e.g. `not_synonyms: ["shore"]` on a river's bank. It never blocks `native` or `alt_native`. On the native side only (a single-file card, a ref, a layer's entry), English native only; a core card has none. `tools/validate_synonyms.py` reads it and refuses an entry that is in no set with another of the card's answers, and a set escaped on two cards. **Released apps reject the key, so decks do not use it until a release after the app that reads it (as for `warning`, #691).** |
| `pos` | no | Part of speech: `noun`, `verb`, `adj`, `adv`, `pronoun`, `phrase`, `particle`, `other`; a script's letter or sign is `letter` and its digit `digit` (#522 step 7), and Hear asks for what was heard of it, typing its form. A [rules deck](#rules-decks) picks its rows by it, so give every word its own: a pronoun is `pronoun`, not `other`. |
| `hears` | no | `form`: a word that is heard and typed as its form, as a letter or digit is, though it keeps its part of speech: a script reading or spelling word. Only `form` is a value. An app older than the release that added it rejects the card, so decks give it a release after the app that reads it (#522 step 7). |
| `warning` | no | The one warning the card's teach card shows ([Which warning the teach card shows](#which-warning-the-teach-card-shows-warning)): the `id` of one of its `pair`, `homograph` or `lookalike` notes, `"senses"`, or `"none"`. A core card only. An app older than the release that added it rejects the card, so decks give it a release after the app that reads it (#691). |
| `not_sounds_like`, `not_looks_like` | no | A reviewer's rejection of a [sound-alike or look-alike pair](#a-rejected-pair-not_sounds_like-and-not_looks_like): a list of the ids of the offensive words of the language that the card was found to sound like (`not_sounds_like`) or look like (`not_looks_like`), and does not. A core card only. An app older than the release that added them rejects the card, so decks give them a release after the app that reads them (#808). |
| `gender` | no | Grammatical gender, as text. On a noun it is one of its language's classes, which the language's path lists (`genders`): see [Gender](#gender). |
| `tags` | no | Card-level tags. Drills can be filtered by tag. In a script deck, `own-letter` marks a letter the language adds to, or writes differently from, a script it shares with other languages: Assamese ৰ (rô) and ৱ (wô) in Eastern Nagari. |
| `notes` | no | Text, or a list of typed notes: see [Notes](#notes). Shown when the word is taught and after answering. |
| `audio` | no | The card's own recording, played in place of text-to-speech: `"decks/hi/audio/hi-0001.opus"`, a file shipped with the deck, with its `audio_credit`. See [A card's own recording](#a-cards-own-recording-audio). |
| `audio_credit` | with a shipped `audio` | `{ source, license, credit }`: the file it was made from, its licence and its speaker. |
| `image` | no | The card's own image, shown where `picture` shows and in its place: `"decks/hi/images/hi-0001.webp"`, a file shipped with the deck, with its `image_credit`. See [A card's own image](#a-cards-own-image-image). |
| `image_credit` | with `image` | `{ source, license, credit }`: the file it was made from, its licence, and whom to credit. |
| `examples` | no | List of `{target, native}` sentence pairs; a word card has at least 2 once its language is filled in (see [Examples](#examples)). An example may also give its `reading`, `ipa`, [`bases`](#base-words-bases), [`words`](#base-words-bases), `source`, and, for [the IPA course](#the-ipa-course), its `language` and whether it `sounds`. |
| `phrasebook` | no | `true` on a survival phrase taught whole, first: see [The phrasebook](#the-phrasebook). Leave it out otherwise. |
| `bases` | no | The base word of each inflected or derived word in the target and its examples: see [Base words](#base-words-bases). `"self"` on a word that is its own root ([Card data](#root-word-synonyms-and-antonyms)). |
| `register` | no | How formal or rude the word is: `"formal"`, `"neutral"`, `"informal"`, `"slang"` or `"offensive"`. See [Register, forms, collocations and senses](#register-forms-collocations-and-senses). |
| `frequency` | no | `{ rank, source }`: the word's rank in a count of its language, and where it was counted. See [Frequency](#frequency). |
| `synonyms`, `antonyms`, `collocations`, `confusables`, `forms`, `senses` | no | A core card's [card data](#card-data), its text in each layer by id. Not on a single-file card or a layer's own card. |
| `rules` | no | On a sentence: the ids of the rules it uses, `["te-rule-ki"]`. See [Sentences and their rules](#sentences-and-their-rules-rules). |
| `wiktionary` | no | `true` where the learner's language's Wiktionary has an entry for the target: see [The Wiktionary link](#the-wiktionary-link). |
| `modes` | no | The skills this card is excluded from (an opt-out, #522 step 6: `recognition`, `production`, `listening`, `speaking`, or `grammar` for both grammar skills). Defaults to every skill the card's data allows, except that a `pos: phrase` card is not typed: it defaults to recognition, listening and speaking, and production by rearranging its words when it has two or more (ADR-0024). |
| `pair` | no | The id of a word of the language that sounds almost the same, its minimal-pair partner: `te-0111`, కాలం (kālam), time, on కలం (kalam), pen. Hear offers the partner's meaning among its options, to catch a learner who confuses the two ([ADR-0034](ADR-0034-Hear-Say-Write)). It belongs to the word, so a ref cannot give it. A [pair note](#notes) gives it too: a card without `pair` takes its first pair note's partner, and a core card has no `pair` at all, only pair notes. |
| `picture` | no | One emoji, quoted, showing what a concrete word means: `"🏠"` on house. Its picture, from [Noto Emoji](https://github.com/googlefonts/noto-emoji) (Apache-2.0), is a cue beside the meaning in Write and beside each meaning Hear offers ([ADR-0034](ADR-0034-Hear-Say-Write)); it is also one of the four pictures of a picture choice, a form of Recognition, which needs four words of the deck with a picture (not a `picture_ask` one) that are not twins or the same meaning. Only for a picture that means exactly the word: not for abstract words, kinship, or near misses; the one exception is a question word that sets [`picture_ask`](#a-question-words-picture-picture_ask). Run `python3 tools/pictures.py path/to/noto-emoji` to bundle its image; the validator checks it is there. It belongs to the word, so a ref cannot give it. |
| `picture_ask` | no | `true` on a question word whose `picture` asks rather than shows: the app draws the emoji with a small "?" badge on its corner. Unquoted `true` or left out, never `false`. It requires `picture`, and belongs to the word, so a ref cannot give it. See [A question word's picture](#a-question-words-picture-picture_ask). A release that reads it must be out before a deck uses it: the released parser rejects unknown fields. |
| `proposed` | no | Written by the review bot: changes reviewers proposed, waiting for agreement. See [Proposals](#proposals-proposed). Allowed on any card entry: a single-file card or ref, a core's card or ref, a layer's entry. |
| `checked_by` | no | Written by the review bot: the rater codes of the reviewers who signed the card off, `["FL-7K3M-Q9TD-6"]`. See [Who checked it](#who-checked-it-checked_by). Allowed on any card entry, as `proposed` is. |
| `verified` | no | Written by the review bot, from the daily questions: the data points of the card two reviewers agreed are right, `["meaning", "example:1a2b3c4d", "confusable:stem", "sound"]`. See [Settled points](#settled-points-verified). Allowed on any card entry, as `checked_by` is. An app older than the release that added it rejects the card, so decks give it a release after the app that reads it (#519). |
| `facet_checks` | no | Written by the review bot: what other reviewers said about each facet of the card, `{"reading": {"by": ["FL-7K3M-Q9TD-6"]}}`, with flags and fixes. See [Facet checks](#facet-checks-facet_checks). Allowed on any card entry, as `checked_by` is. An app older than the release that reads it rejects the card, so the bot writes it only after that release (ADR-0058 W9; the format is a proposal for the owner to confirm). |

In a [core and its layers](#core-and-layer-files), the core card gives
every field above but `native`, `alt_native`, `wiktionary` and `pair`; the
layer gives `native`, `alt_native` and `wiktionary`, and the texts of the
core's notes, examples and card data.

### A question word's picture: `picture_ask`

A question word (where, when, who, what, why, how, which, how many) has no
picture that means exactly the word, so it is the one exception to the
`picture` rule above: it may take a `picture` that stands for the sense, and
`picture_ask: true` to say so. The app draws that emoji with a small "?" badge
on its corner (owner, 2026-10-22). `picture_ask` needs a `picture`, is only
`true`, and a ref cannot give it, as with `picture`.

```yaml
- id: "te-0120"
  target: "ఎక్కడ"
  native: "where"
  reading: "ekkaḍa"
  picture: "📍"
  picture_ask: true
```

Suggested pictures; the deck pass picks each per course and per sense, and
the review confirms it:

| Word | Picture |
|---|---|
| where | 📍 |
| when | 🕐 |
| who | 👤 |
| what | 📦 |
| why | 💭 |
| how | ⚙️ |
| which | 👉 |
| how many / how much | 🔢 |

Bundle each emoji's image with `tools/pictures.py`, as for any `picture`.

### A card's other scripts: `target_scripts`

A language the learner may read in more than one script (Hindustani:
Devanagari or Perso-Arabic, as Punjabi has Gurmukhi or Shahmukhi) lists them
in its `language` block, `scripts: ["devanagari", "perso_arabic"]`, the
deck's own `script` first. The card's `target` stays in that first script, so
every card, layer and id is as it was, and the card spells the same word in
each other script under `target_scripts`, a map from script id to text:

```yaml
- id: "hi-0004"
  target: "किताब"
  target_scripts: { perso_arabic: "کتاب" }
  reading: "kitāb"
```

Toki Pona does the same with `sitelen_pona` (U+F1900 to U+F19FF, the UCSUR
block), written by `tools/tok_sitelen.py`: its cards keep the Latin `target`
and give `target_scripts: { sitelen_pona: ... }`
([ADR-0055](ADR-0055-Sitelen-Pona-As-A-Second-Script)).

There is **one** `reading` and **one** `ipa` per card: they say how the word
sounds, which every spelling shares, so a second reading is never written.
A word that differs by more than its spelling (a Sanskrit-leaning synonym in
Devanagari, a Persian-leaning one in Perso-Arabic) is a card of its own, or a
synonym of the card, not a second spelling. `alt_target` stays in the first
script. A core card gives `target_scripts`, and the layer needs nothing.

The validator checks that each key is one of the language's `scripts` other
than the first (so a language with one script gives none), that the text is
in that script's Unicode blocks (Perso-Arabic and Shahmukhi: the Arabic
blocks; Chinese, traditional or simplified: the CJK ones; a script it has no
blocks for is not checked), and that it differs from `target`. The value is
not "script in prose": the card's `reading` serves it.

The app parses and keeps it (`Card.targetScripts`). A card shows its main
text in the script the learner learns, and beneath it, smaller, its spelling
in every other script the learner learns or already reads, where it has one
(owner, 2026-11-22); a script they neither learn nor read is not shown. The
validator's summary prints, per multi-script language, how many cards have each
other script (informational, never a failure). A card's
[`words`](#base-words-bases) are its target's; another spelling takes them
letter for letter where it has as many letters.

It is also what a backup voice says (#641). The Perso-Arabic decks are voiced
`tts: "ur-PK"`. On a phone with the Hindi voice (`hi-IN`) but not the Urdu
one, the Hindi voice says each card from its `devanagari` spelling, so those
decks list `scripts: ["perso_arabic", "devanagari"]` and give every card a
`devanagari` spelling the Hindi voice can read: a letter with its vowel
(`ب` is `ब`), a word in its normal Hindi spelling. A card with no sensible
spelling, such as a bare nasal mark, gives none, and no backup is said for it.

### Japanese kanji

Japanese is written in kana and kanji. Its two scripts are `kana` and `han`
(the app names `han` "Kanji"), and a card written in kanji is a card of a
language with two scripts, so it uses the machinery above and nothing new
(owner, 2026-11-02, [ADR-0053](ADR-0053-Japanese-Kanji): "From each kanji unit on, cards write the target in
kanji with the kana reading shown (like Chinese hanzi with pinyin); earlier
cards stay kana."). Cards before the first kanji unit are as they were:
`script: kana`, one script, the target in kana.

A **kanji deck** has `script: han` and `scripts: [han, kana]`. Its card's
`target` is in kanji, with its okurigana where it has them, and the kana
reading, the word spelled in kana, is `target_scripts.kana`:

```yaml
language: { code: ja, iso639_3: jpn, name: Japanese, script: han, scripts: [han, kana], tts: ja-JP }
cards:
  - id: "ja-0301"
    target: "食べる"
    target_scripts: { kana: "たべる" }
    words: ["食べる"]
    reading: "taberu"
    ipa: "tabeɾɯ"
    pos: "verb"
```

- **The kana reading is `target_scripts.kana`, and `reading` stays the
  romaji.** `reading` is the course's Hepburn romanisation, which typed
  romaji answers, `ipa` and the readings in prose all follow, so it does not
  change. The kana is the card's second spelling, so one card has one
  `reading` and one `ipa`, as Hindustani's two spellings do.
- **Every target with a kanji in it needs a kana reading.** The validator
  refuses a kanji target with none, and a reading with a kanji (or romaji)
  in it: its letters must be hiragana, katakana (ー and ・ too) or halfwidth
  katakana. 々, 〆 and 〇 count as kanji. A target in kana alone (ありがとう,
  です, a particle) gives none: the kana is the target.
- **A word that mixes the two stays one word.** 食べる and 食べました are
  one `words` entry each; their `bases` name the base in kanji (`base:
  "食べる"`) with its romaji `reading`, and the card of the base is the card
  whose `target` is 食べる. `words` is the target's only, as for any
  `target_scripts` spelling: the kana spelling has no `words` of its own and
  is split at spaces, since it need not have as many letters (日本語 is
  three, にほんご is four).
- **Examples are written in kanji too, each with its kana line.** An example
  takes `target_scripts`, in the card's shape, and an example with a kanji in
  it needs `target_scripts: { kana: ... }` as a card does (owner, 2026-11-02:
  "Add a kana line"). The romaji `reading` stays, and the translation is in
  each layer, keyed by the example's `target` as before:

  ```yaml
  examples:
    - target: "私は食べます。"
      target_scripts: { kana: "わたしはたべます。" }
      words: ["私", "は", "食べます"]
      reading: "watashi wa tabemasu."
  ```

  The kana line has no `words` of its own, like a card's. Only `target_scripts`
  is new on an example; an example in kana alone gives none. The app shows the
  kana line under the kanji example, as a card shows its kana, for a learner
  who learns kanji and kana, and the kana alone to one who learns kana only.
- **A card id never changes when its card moves to kanji.** A card already
  in a kana deck keeps its id and its history; the kanji spelling lands as a
  new card of a kanji deck only where the word is new.

**A script unit of kanji** (`script-kanji-1` to `script-kanji-38`, deck ids
`ja-kanji-N`, listed under the path's `alphabet`) is a vocab deck tagged
`script`, as Chinese's `characters-N` is, and its cards are single kanji:

```yaml
  - id: "ja-0401"
    target: "日"
    target_scripts: { kana: "ひ" }
    words: ["日"]
    reading: "hi"
    pos: "noun"
    notes:
      - { id: "n1", kind: "note" }
    examples:
      - target: "日曜日です。"
        words: ["日曜日", "です"]
        reading: "nichiyoubi desu."
```

The kana reading is the one reading the unit teaches the kanji by: the word
it stands for alone (ひ, sun, day), or for a kanji that never stands alone,
its commonest word's. The other on and kun readings are the card's notes
(`日: on ニチ (nichi), ジツ (jitsu); kun ひ (hi), か (ka)`, in the layer, with
the romaji beside each kana, as notes quote any word), and the kanji's use in
words is taught by the examples and by the kanji word cards that follow.

A learner learns kanji on top of kana. Kana is the script a Japanese course
starts with, however many of its decks are kanji decks (`primaryScript`),
and a learner of kana alone sees a kanji deck's cards in kana, from their
`target_scripts.kana`, and leaves the kanji script units out as any skipped
script's are. A learner who learns kanji sees the kanji with the kana beneath
it, as the app shows a card's other spellings, and may write either: the kana
spelling, which accepts the kanji too, or the kanji.

A card's `target_scripts` is a field the released app reads, but **an
example's `target_scripts` is new**: the released app refuses an example with
a field it does not know, so a deck file that has one cannot be read by an
app before this version. A kanji deck therefore lands after the
release that carries this, and each such file is held to it with
`decks/min_app.json`
([ADR-0052](ADR-0052-Minimum-App-Version-In-The-Deck-Index)).

### Character data (`character_scheme`, `character`)

A card of a script deck (`pos: "letter"` or `"digit"`: one character on the
card) may carry structured data about its character, so that a filter, a
question or a search can use it instead of reading prose in a note (#1226).
It is the same for every language and every script: the deck says which kinds
of reading and which level schemes its characters have, and each card gives
its values. No language or script is named in the app or in the tools.

The deck's header (a single-file deck, or a core) names the kinds and the
schemes:

```yaml
character_scheme:
  readings:
    first:  { name: { en: "First reading", es: "Primera lectura" }, script: "bengali" }
    second: { name: { en: "Second reading" }, script: "latin" }
  levels:
    grade: { name: { en: "School grade" }, values: [1, 2, 3, 4, 5, 6] }
    exam:  { name: { en: "Exam" }, values: ["E2", "E1"] }
```

- `readings`: a mapping of kind id (`[a-z0-9-]+`) to `name` (text by
  language code, `en` required: what the app shows) and `script`, the script
  id the kind's readings are written in. A language with one way of reading a
  character has one kind; one with two (a Han character read two ways) has
  two. At least one of `readings` and `levels` is there.
- `levels`: a mapping of scheme id to `name` (as above) and optional
  `values`, the allowed values in order, whole numbers or text, none twice.
  Without `values` any value is allowed.

A card's block, in a core or a single-file deck (never in a layer, which
carries no `character`: the validator and the app refuse it there):

```yaml
  - id: "zz-9801"
    target: "ক"
    pos: "letter"
    character:
      readings:
        - { kind: "first", text: "কা", reading: "kaa" }
        - { kind: "second", text: "ka" }
      level: { grade: 1, exam: "E2" }
      strokes: 4
      radical: "ক"
```

| Field | Rule |
|---|---|
| `readings` | A non-empty list of `{ kind, text, reading? }`. `kind` is one of the header's reading kinds; `text` is the reading, written in that kind's `script` (letters and marks only are checked, as for `target_scripts`; a script the validator has no blocks for is not checked); `reading` is its romanisation, optional. The same kind and text is not listed twice. |
| `level` | A mapping of scheme id to value, each scheme one of the header's `levels` and each value one of its `values` where it has them. |
| `strokes` | A whole number from 1 to 64. |
| `radical` | One character (one code point). |

Every field is optional, but the block is not empty. The block needs the
header's `character_scheme`, and the card needs `pos: "letter"` or `"digit"`.
A deck that uses neither is checked as before. The app reads the block into
`Card.character` and the header into `Deck.characterScheme`
(`lib/core/models/character.dart`); nothing shows or drills it yet.

**A released app refuses a card field it does not know, so a file that has a
`character` block, or a `character_scheme`, waits for the app that reads
them.** `tools/deck_index.py` writes that itself: the validator marks the file
as using a new card field, and the index gives its entry `min_app` of
`CARD_FIELD_MIN_APP["character"]` (today `0.10.2`, the first release that
reads it), with no line in `decks/min_app.json`
([ADR-0052](ADR-0052-Minimum-App-Version-In-The-Deck-Index)). A hand entry
newer than that wins; an older one does not lower it. Until the kanji tasks
move over, the readings stay in the fixed note shape. The fixtures are the
`zz` decks of `tools/test_validate_character.py` and
`test/character_data_test.dart`.

### A note on `id`

Card ids are the primary key of the user's entire review history. Changing an
id orphans that card's history; reusing one silently attaches old history to
new content. Treat ids as immutable once published. To retire a card, delete
it — do not repurpose it.

An id names the language, not the deck or the course
([ADR-0018](ADR-0018-Card-Ids-Name-The-Language)). Numbers are shared by
every deck of the language, so take the next free one:

```sh
python3 tools/validate_decks.py --next-id es
```

### A word in more than one deck: `ref`

A word is one card, written once. Another deck that teaches it lists it by
its id, and the learner has one schedule for it, whichever deck they meet it
in, and whichever language they learn it from:

```yaml
cards:
  - ref: es-0001
    notes: "In this deck: the house you live in."
```

A ref may give the card's native side for this deck: `native`, `alt_native`,
`not_synonyms`, `reading`, `ipa`, `notes`, `tags`, `examples`, `modes` and `wiktionary`. What the
card is in the language learned, its `target`, `alt_target`, `pos`,
`gender` and `audio`, stays where it is written, and so do `phrasebook`,
`bases`, `rules`, `pair` and `picture`: a ref cannot give them.

- **The same native language:** what the ref does not give comes from the
  card.
- **Another native language,** say an `es-bn` deck listing a card written in
  an `es-en` one: the ref gives its own `native`. The card's `notes`, `tags`,
  `alt_native` and `examples`, written for English speakers, do not come
  across; its `reading` and `modes`, which belong to the word, do unless the
  ref gives its own.
- **A card written in a core** has its meaning in each layer. A ref to it
  from a single-file `te-en` deck takes the meaning the core's English layer
  gives it; with no English layer that translates it, the ref gives its own
  `native`.
- `wiktionary` on a ref is its own where given; otherwise it comes from the
  card, as `notes` does, when the deck has the card's native language.
- The validator checks that each ref names a card written in another deck
  of the language, and that no card is written twice.

### The phrasebook

A course starts with a small phrasebook: 15 to 25 survival phrases, taught
whole from the first lesson, never held back until their words are known
([ADR-0036](ADR-0036-B1-Deck-Format)). Greetings, thanks and sorry, yes
and no, "I don't know Telugu", "I don't understand", "please speak slowly",
and the like.

```yaml
  - id: "te-9100"
    target: "నాకు తెలుగు రాదు."
    reading: "nāku telugu rādu."
    native: "I don't know Telugu."
    pos: "phrase"
    phrasebook: true
    bases:
      - { word: "నాకు", ref: "te-9101" }
      - { word: "తెలుగు", ref: "te-9102" }
      - { word: "రాదు", base: "రా", reading: "rā", meaning: "to come; here, to know (a language)" }
```

That is the single-file form. In a core the card has no `native`, and the
inline base no `meaning`: the layer gives both.

- **`phrasebook: true`, unquoted,** or nothing. `false`, `"true"` and `yes`
  are refused. It goes on a card where the card is written, never on a ref.
- **15 to 25 per course,** counted over every deck of the course, by
  distinct card id. The validator checks the count once a course has one
  phrasebook card, or a [B1 plan](#the-b1-plan). A Bengali layer's own
  phrasebook cards count for Bengali learners only.
- **In the course's first unit.** In a course with a B1 plan, every
  phrasebook card is taught by a deck of the course's first unit on the
  path, the first it has a deck in. A later
  deck may list one by `ref`, as long as a first-unit deck teaches it too.
- **Its words are not counted as taught by it.** Each word of a phrase comes
  again later as a word card, and its `bases` say which. A phrasebook card
  is never counted as a word of the course: not in a unit's words, not as a
  row of a rule's table, and not as the card that covers a word of another
  text ([Base words](#base-words-bases)).

### Base words: `bases`

A card names the base word of every inflected or derived word in its target
and its examples. For "He went to our school" the card also gives "go" and
"we". They are shown with the taught details: on the lesson's teach card,
and in reviews once the question is answered, never before, since on a
Write question they would give the answer away.

**Single-file deck, or a layer's own card:**

```yaml
    bases:
      - { word: "ఇంటికి", ref: "te-9001" }
      - { word: "రాదు", base: "రా", reading: "rā", meaning: "to come", wiktionary: true }
```

**In a core,** the meaning and the Wiktionary mark of a base written in full
are in each layer:

```yaml
    bases:
      - { word: "ఇంటికి", ref: "te-9001" }
      - { word: "రాదు", base: "రా", reading: "rā" }
```

```yaml
  "te-9100":
    native: "I don't know Telugu."
    bases:
      "రాదు": { meaning: "to come; here, to know (a language)", wiktionary: true }
```

| Field | Required | Notes |
|---|---|---|
| `word` | yes | The word as it stands in the text, ఇంటికి (iṇṭiki): one of the text's words, compared in Unicode's composed form and ignoring case. |
| `ref` | one of `ref` and `base` | The card that teaches the base, ఇల్లు (illu). Its target, reading and meaning are shown, in the learner's language. Prefer it. |
| `base` | one of `ref` and `base` | The base written in full, when no card teaches it. |
| `reading` | with `base`, in a script that needs one | The base's reading. A missing one is an error here, not a warning: the app shows it. |
| `ipa` | no, with `base` | The base in the IPA. |
| `meaning` | with `base`, single-file only | Its meaning. In a core it is in the layer. |
| `wiktionary` | no, with `base`, single-file only | `true` ([The Wiktionary link](#the-wiktionary-link)). In a core it is in the layer. |

- **Examples** take `bases` the same way, on the example:
  `examples: [{ target: "...", reading: "...", bases: [...] }]`. A layer
  gives an example's inline bases their meanings under
  `examples: { "<target>": { native: "...", bases: { "<word>": ... } } }`.
- **Not on a ref:** a base belongs to the text it is a word of.
- A `word` is given once per text, and is a word of that text. A `ref` names
  a card of the language, not the card itself. `reading`, `ipa`, `meaning`
  and `wiktionary` are only for a base written in full.
- **Errors on a base:** it gives `ref` and `base` together, or neither; its
  `ref` is not a card of the language, or is the card itself, or no deck
  writes it; its `word` is not a word of the text, or is given twice; a base
  written in full has no `reading` in a script that needs one; in a
  single-file deck it has no `meaning`; in a core it has a `meaning` or
  `wiktionary` (they are in the layer). Two words are the same when they are
  equal in Unicode's composed form, ignoring case.
- **Words** are the text split at spaces and punctuation (an apostrophe
  inside a word is kept), with digits dropped, or, where the card or the
  example gives them, its `words` (below).
- **A changed stem is said in the card's notes.** When the inflected form
  does not show its base, the card says so in one short line, so the learner
  sees the link. The base రావడం (rāvaḍam), to come, becomes వచ్చింది
  (vaccindi), she came, so that card's note reads "రావడం (rāvaḍam) changes
  its stem in the past: వచ్చ- (vacc-)." Every past-tense card built on it
  carries the line. The validator warns where a base's word does not start
  with its base's first letter and no note of the card, in its core or any
  layer, names the base: a hint, not an error, since a prefix can move the
  first letter without a new stem. **A pronoun is exempt** (#480): its case
  forms are not a new stem, so তাৰ (tār) on সি (xi) is not warned of. A base
  is a pronoun when its card is `pos: "pronoun"`, or its lemma is a lemma of
  a pronoun grammar deck.

**In a [B1 deck](#the-b1-plan), every word is covered.** Each word of a
target, and of each example's target, is either the target, or an
`alt_target`, of a word card the course teaches (a vocab card that is
neither a phrasebook card nor a phrase), or has a `bases` entry. A grammar
or rules cell does not count, since an inflected form taught as a cell is
still a derived word that names its base, and nor does a card taught only
from another native language. Phrasebook cards are checked too. Decks on no
B1 plan are not checked: they gain their bases as their language's plan is
written.

**A script written without spaces gives its words: `words`** (#661). Spaces
cannot show where a Chinese, Japanese or Thai word ends, so a card gives its
target's words, in order, and each example its own:

```yaml
  - id: "zh-0011"
    target: "我听不懂"
    target_scripts: { han_traditional: "我聽不懂" }
    words: ["我", "听不懂"]
    reading: "wǒ tīng bu dǒng"
    bases:
      - { word: "听不懂", base: "听懂", reading: "tīngdǒng" }
    examples:
      - target: "对不起，我听不懂。"
        words: ["对不起", "我", "听不懂"]
        reading: "duìbuqǐ, wǒ tīng bu dǒng."
```

我 (wǒ) is a word card of the course, so it needs no base; 听不懂 (tīng bu
dǒng) names its base, as an inflected word in a spaced language does.

- **They join to the target.** Joined, with spaces, punctuation and
  symbols left out of both, the words are the target (or the example's
  target), in Unicode's composed form. A word has no space in it and is not
  a mark alone. The validator names the card and what the words join to
  where they do not.
- **Where given, they are the text's words.** A base's `word` is one of
  them, B1 coverage checks each of them, a card of one word counts as a
  word of its unit, and the app puts a phrase's words in order by them:
  each word a tile, each mark between them a tile of its own. A card of two
  or more words is a phrase the app has put in order, as a spaced one is.
- **Required in a B1 deck in a script without spaces** (`han`,
  `han_simplified`, `han_traditional`, `kana`, `thai`): on every card's
  target and every example the deck shows; the validator names each that
  has none ("card zh-0011: no `words`"). Elsewhere `words` is allowed and
  used, and a text without it is split at spaces.
- **Japanese** writes its particles as words of their own: `["私", "は",
  "学生", "です"]`; a set phrase stays whole where a learner says it whole,
  `["ありがとう", "ございます"]`.
- **A card's other spellings** (`target_scripts`, such as Chinese
  traditional characters) have no `words` of their own. The app carries the
  target's words over letter for letter, which is right for simplified and
  traditional Chinese, one character for one: 我聽不懂 is 我 and 聽不懂. A
  spelling with another number of letters than the target is split at
  spaces, as an `alt_target` always is. The validator checks the words of
  the target only.

### Notes

Notes are a list of facts about the word, each of a kind. The app shows one
at a time, when the word is taught and after an answer: shuffled, never
repeated until every note of the card has been shown once.

Which one is the app's choice, not the deck's (#421): the teach card and the
answer reveal each show one prose note, chosen at random from the card's
notes that are not a `pair`, `homograph` or `lookalike` warning, and the next
showing takes one not yet shown, so every note shows once before any repeats;
a new round never opens with the note that closed the last. The app
remembers by card id and note id for the run of the app, so a note added later
is due at once. The word sheet lists every note. A text note, and the
decks written before typed notes, read as one note: nothing changes for them.
`tools/propose_pairs.py` proposes `pair` notes (read-only): the words of a
language whose IPA differs by one segment between very close sounds.

**Typed notes need a release that reads them.** The released parser rejects
an unknown note shape, so the typed list, like every new field, goes into a
deck only a release after the app that reads it. The app has read it since
the B1 format (ADR-0036); a deck written before is unchanged, so no deck
moves to the typed list until its language's B1 plan.

| Kind | What it says |
|---|---|
| `pair` | A minimal pair, shown with the ear icon ("Sounds like another word"): a word of the language whose IPA differs by exactly one segment, and only between very close sounds, such as a short and long vowel (e/eː), an unaspirated and aspirated consonant (k/kʰ) or a dental and retroflex one (t̪/ʈ). Its text names that sound difference. It names the partner by `ref` (owner, 2026-10-22). |
| `homograph` | The same spelling as another word of the language, with a different sound or meaning. Shown with the ear-off icon ("Looks like another word"); its text is about the spelling. It names that word by `ref`, like `pair`. |
| `lookalike` | Differs from another word only by a dot, a length mark or another short mark, such as a nukta. Shown with the ear-off icon ("Looks like another word"); its text says how the spelling differs, not how it sounds (owner, 2026-10-22). It names that word by `ref`, like `pair`. |
| `culture` | The word's cultural significance. It names its `source`. |
| `usage` | Another context it is used in, or another sense. |
| `behaviour` | How it behaves unlike similar words: an irregular form, a gender, a use. |
| `note` | Anything else worth knowing. |

**Single-file deck, or a layer's own card:**

```yaml
    notes:
      - { kind: "pair", ref: "te-9007", text: "Not కాలం (kālam), time: the a is long there." }
      - { kind: "homograph", ref: "te-9008", text: "Spelled like కలం (kalaṁ), a pen, but read with another vowel: a different word." }
      - { kind: "lookalike", ref: "te-9009", text: "Only the dot differs from కలం (kalaṁ), a pen." }
      - { kind: "culture", text: "A pen was a gift for the first day at school.", source: "https://example.org/telugu-school-customs" }
      - { kind: "usage", text: "Also a pen-name, in old usage." }
      - { kind: "behaviour", id: "plural", text: "Its plural is {1}.", words: [{ word: "కలాలు", reading: "kalālu" }] }
      - { kind: "note", text: "A word from Arabic, through Persian." }
```

| Field | Required | Notes |
|---|---|---|
| `kind` | yes | `pair`, `homograph`, `lookalike`, `culture`, `usage`, `behaviour` or `note`. |
| `text` | yes | The note, in the deck's native language. [Script in prose](#script-in-prose-always-with-its-reading) applies. |
| `id` | no | The note's id: starts with a letter, `[a-z0-9-]+`, not one of `yes`, `no`, `on`, `off`, `true`, `false`, `y`, `n`, and unique in the card. Without one, a note's id is its place, `"1"`, `"2"`. The app remembers which notes it has shown by card and note id, so give ids once a card's notes may be reordered. |
| `ref` | on a `pair`, `homograph` or `lookalike` note, and only there | The other word: another card of the language. For a `pair`, the partner that sounds almost the same; for a `homograph`, the word with the same spelling; for a `lookalike`, the word that differs by a mark. |
| `source` | on a `culture` note; optional on the rest | Where the claim can be checked: a URL, or a book with its author and year. |
| `words` | no | The words of the language the text quotes, `{ word, reading, ipa? }`, `reading` required in a script that needs one. The text names them `{1}`, `{2}` (below). |
| `region` | no | On a note of any kind: the [regions](#regions) of the language it is about, a region id or a list of them, each a region of the language's path. |

`notes` may still be text, as every deck had it: it reads as one note of
kind `note`. An empty string is no notes. A list may not be empty.

**A region note** says how the word is used, or heard, in some of the
language's regions: regional vocabulary, or an offensive word whose raters
from different regions differ by a band or more. On ఉల్లిపాయ (ullipāya),
onion:

```yaml
    notes:
      - { kind: "usage", region: "telangana", text: "In Telangana often {1}.", words: [{ word: "ఉల్లిగడ్డ", reading: "ulligaḍḍa" }] }
```

A region is a fact about the language, the same for every learner, so in a
core it is on the core's note, `{ id: "telangana", kind: "usage", region:
"telangana", words: [...] }`, and each layer gives the text by the note's
id.

**In a core,** a note keeps its language facts, and each layer writes the
explanation around them. A core note has an `id`, required, and no `text`,
and `notes` in a core is always a list, never a string; a culture note's
`source` is in the core, shared by every layer, and a layer cannot add its
own:

```yaml
    notes:
      - { id: "pair", kind: "pair", ref: "te-9007" }
      - { id: "same", kind: "homograph", ref: "te-9008" }
      - { id: "dot", kind: "lookalike", ref: "te-9009" }
      - { id: "school", kind: "culture", source: "https://example.org/telugu-school-customs" }
      - { id: "plural", kind: "behaviour", words: [{ word: "కలాలు", reading: "kalālu" }] }
```

The layer gives each note's text by its id:

```yaml
  "te-9005":
    native: "pen"
    notes:
      "pair": "Not to be confused with కాలం (kālam), time: the a is long there."
      "school": "A new pen was a gift for the first day at school."
      "plural": "Its plural is {1}."
```

**Placeholders.** In a note's text, and in a rule's explanation, `{1}`,
`{2}` … `{12}` stand for the first, second and twelfth of the note's (or the
rule's) `words`, shown as the word and its reading in brackets: `{1}` above
reads కలాలు (kalālu). So the word and its reading are written once, in the
core, and every layer shows the same. `{0}` and `{01}` are errors, and so is
a number past the last word; a word the text never uses is warned of. Any
other brace is just a brace. A layer may still quote a word directly, with
its reading.

**What the validator checks on notes:**

- **A warning on a word card with no notes,** in a [B1 deck](#the-b1-plan):
  every word card should have one or more. A word card is a vocab card that
  is not a phrasebook card or a phrase, and is one word, or a noun, verb,
  adjective, adverb or pronoun of several.
- **A pair note's partner is taught in the same course,** so that it has a
  meaning in the learner's language: the minimal-pair panel shows the two
  words side by side, each with its reading and meaning. It is an error
  when no deck of the course teaches the partner. A layer that cannot
  teach the partner leaves that note's text out. When the panel is built,
  it shows its button only where the partner is in the catalog in the
  learner's native language, so a deck a learner adds cannot open a panel
  on a word with no meaning.
- **A homograph or lookalike note's `ref` follows the pair note's rules**
  but for the minimal-pair panel: it is a card of the language, not the
  card itself, and a card some deck writes. It need not be taught from the
  learner's language, since no panel shows the two words side by side yet.
- **Errors on a note:** a `kind` other than the seven; no `text` in a
  single-file note; a `ref` on a note that is not `pair`, `homograph` or
  `lookalike`, on one of those that names its own card or no card of the
  language, or that no deck writes; no `source` on a culture
  note; a `region` that is not a region of the language's
  [path](#regions); an `id` used twice in a card; an empty list. An
  all-blank string reads as no notes.
- **A warning on a card with `pair` and no pair note naming the partner,**
  in a B1 deck: the minimal-pair button needs the note.
- **Culture notes keep a deck marked.** A file that holds a culture note's
  claim (a core with one, a single-file deck with one, a layer whose own
  card has one) carries `unreviewed` until a speaker checks it, then
  `reviewed`: one of the two, never both (#99). The tag belongs to the file
  that holds the claim: the core for a core card's culture note, the layer
  for a layer's own card. A layer may carry `unreviewed` for its own texts
  too.

### Which warning the teach card shows: `warning`

A word can warn of several things: a word it sounds like (`pair`), a word it
looks like (`homograph`, `lookalike`) and its other meanings (`senses`). The
teach card has room for one, so a core card says which with `warning`
(owner, 2026-10-23: "Deck field picks it"). The [word sheet](#notes) still
shows every one of them, titled.

```yaml
  - id: "te-0110"
    target: "కలం"
    warning: "pen-sound"     # the id of one of this card's notes
    notes:
      - { id: "pen-sound", kind: "pair", ref: "te-0111" }
      - { id: "same", kind: "homograph", ref: "te-9008" }
```

| Value | The teach card shows |
|---|---|
| The `id` of a `pair`, `homograph` or `lookalike` note | That note's warning. A note written without an `id` is named by its place in the list, `"1"`, `"2"`. |
| `"senses"` | The word's other meanings. The card must have `senses`. |
| `"none"` | No warning, for a word whose only warning is a rude word that is not close and rude enough to show. |

- **Without the key** the card keeps the fixed order: a rude word it is like,
  else the word it sounds like, the word it looks like, then its other
  meanings.
- **A rude word** is picked only when it is very close (its IPA differs by at
  most one segment) and very rude (the partner's `level` is `strong` or
  `strongest`). Otherwise another warning, or `"none"`.
- **Errors:** a value that is not text; one that names no `pair`, `homograph`
  or `lookalike` note of the card; `"senses"` on a card with no `senses`;
  `warning` on a card that is not a core card's.
- **A new deck sets `warning` when it is written** (owner, 2026-10-23: "Newly
  written decks will choose the order when building"), choosing the warning
  that matters most to the learner. A reviewer can change it. For decks
  already written, `tools/pick_warning.py` fills the field: the most
  important warning wins, equals are drawn at random seeded by the card id,
  and a card that already has a `warning` is left alone.
- **Two releases.** Released apps reject a card key they do not know, so the
  app and the validator learn `warning` first and the decks set it one
  release later, as for `hears`.

### A rejected pair: `not_sounds_like` and `not_looks_like`

`tools/offensive_alikes.py` lists the words that sound (IPA, one segment
apart) or look (one letter or mark apart) like an offensive word of their
language, and the validator warns of each pair that no note explains
([Plan: offensive words](Plan-Offensive-Words)). A reviewer keeps a real pair
with a `pair` note (sound) or a `lookalike` or `homograph` note (writing). A
pair the reviewer rejects, because the two words are not alike enough to need
care, is recorded on the card instead (owner, 2026-10-24, #808), by the kind
of closeness rejected:

```yaml
  - id: "te-9901"
    target: "విధవ"
    not_sounds_like: ["te-9951"]   # the offensive word's id
    not_looks_like: ["te-9951"]
```

Each is a list of the ids of other cards of the language. A pair is rejected
for the kind named only: a card that rejects the sound still has its
look-alike warning until a note or `not_looks_like` explains it. Either word
of the pair may carry the key, the offensive word or the other. The tool
lists the pair as explained, and the validator does not warn of it.

- **Errors:** a value that is not a non-empty list of card ids of the
  language; an id twice; the card's own id; an id no deck writes; the key on a
  card that is not a core card's.
- **Two releases.** Released apps reject a card key they do not know, so the
  app and the validator learn these keys first and the decks use them one
  release later, as for `warning`. Until a release that reads them is out,
  the check "Released app reads the decks" in CI fails on any deck that uses
  one; do not work around it. Rejected pairs are recorded once that release
  is out.

### A dictionary entry: `dictionary`

A layer's entry may carry a short entry imported from Wiktionary, in the
layer's language: the word's other meanings, and where it comes from. It is
the native language's, so it is never in a core.

```yaml
  "te-9001":
    native: "home; house"
    wiktionary: true
    dictionary:
      senses: ["household", "family", "a square of a chessboard"]
      etymology: "From Proto-Dravidian *il, house."
      source: "https://en.wiktionary.org/wiki/ఇల్లు"
```

| Field | Required | Notes |
|---|---|---|
| `senses` | yes | A non-empty list of the word's other meanings, each text in the layer's language. |
| `etymology` | no | Text, in the layer's language. |
| `source` | yes | The Wiktionary page the entry was imported from, `https://en.wiktionary.org/wiki/<word>`: the page only, with no fragment or query, as for any `source` that names Wiktionary. It is the credit that CC BY-SA 4.0 asks for, which is why it is required. |

Anything else is an error. `dictionary` goes with [the `wiktionary`
mark](#the-wiktionary-link) but does not need it: `wiktionary: true` says an
entry exists, `dictionary` carries a copy of part of it. Only the layer's own
entry for a card of its core may carry it; a layer's own card (one the core
does not have) and a set card's entry may not. The app does not show it yet.

### The Wiktionary link

The app links a word to its Wiktionary entry, with its etymology, in the
learner's own language's edition:
`https://en.wiktionary.org/wiki/ఇల్లు#Telugu` for ఇల్లు (illu), taught from
English. The link is built from the word, not stored. What is stored is that
the entry exists:

```yaml
  "te-9001":
    native: "home; house"
    wiktionary: true
```

- **`true`, or left out where that Wiktionary has no entry.** Nothing else
  is accepted. Many words of the Indian languages have none yet.
- **It belongs with the native language,** since en.wiktionary may have a
  Telugu word that bn.wiktionary lacks: on a single-file card or ref, in a
  layer's entry, or on a base written in full. Never in a core.
- **The title is the target.** For a base given by `ref`, it is that card's
  target; for a base written in full, its `base`. A card whose target is not
  an entry's title, such as a sentence or an inflected form, is not marked:
  its bases carry the mark for their words.
- **Mark only an entry you have seen:** the word's own page, with a section
  for the language. `tools/mark_wiktionary.py` marks the cards of a core
  from Wiktionary's extracts ([Deck tools](Deck-Tools#mark_wiktionarypy));
  mark a base written in full by hand, checking its page.
- **In the app,** a word's sheet shows "Wiktionary: <word>" for the card
  itself and for each marked base word, which opens the page in the browser
  (the address for English Wiktionary ends in the language's section, such
  as `#Telugu`; Hindustani's is `#Hindi`; another edition's has none, since
  its headings are in its own language). Nothing is fetched until it is
  tapped, and a word without the mark has no link. The key is not new, so
  decks that use it need no release guard.

### A card's own recording: `audio`

Owner, 2026-10-13 (#518): "No stream, download and ship with deck". A card
may have a recording of a person saying it, played in place of the phone's
text-to-speech voice. It is an Opus file beside the deck, named by the
card's id, and it downloads with the deck, so it plays offline:

```yaml
  - id: "hi-0001"
    target: "घर"
    audio: "decks/hi/audio/hi-0001.opus"
    audio_credit: { source: "https://commons.wikimedia.org/wiki/File:Hi-घर.ogg", license: "CC-BY-SA-4.0", credit: "A. Speaker" }
```

- **Exactly the card's text** (owner: "If the phrase itself exists then the
  sound can be used"). A recording is only ever of the word or phrase the
  card teaches, never joined from recordings of its words. Sentences,
  examples, and any card without its own recording are spoken by
  text-to-speech ("Sentences will still be tts").
- **The file** is `decks/<lang>/audio/<card id>.opus`, and `audio` names it
  by that path. It belongs to the word: on a core card or a single-file
  card, never in a layer, and a ref cannot give it. Every file in the
  folder is named by its card; a file no card names is an error.
- **`audio_credit`** is required with it: `source`, the file it was made
  from (its Wikimedia Commons page); `license`, its licence as an SPDX-like
  id; and `credit`, the speaker as the source credits them. The licence is
  one that can ship in a CC BY-SA 4.0 deck
  ([ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa)): `CC0-1.0`, `public-domain`,
  or `CC-BY` or `CC-BY-SA` from 2.0 to 4.0, ported versions too
  (`CC-BY-SA-3.0-DE`). GFDL alone, NC and ND cannot. The deck screen shows
  each credit, and Settings' Sources screen each language's.
- **The file is compressed** (owner, 2026-11-21: "Use a sound format that can
  compress the sounds to save space (16bit, max 128kbps ogg format)";
  [ADR-0059](ADR-0059-Sounds-Decks-With-Compressed-Audio)). The validator
  reads the file's own bytes, with no ffmpeg, and refuses one that is not
  **Ogg Opus** (it starts `OggS` and its first packet is `OpusHead`; Ogg
  Vorbis, WAV and MP3 are refused), not **mono**, over **128 kbps** (the
  file's size over its length, which comes from the last Ogg page's granule
  position) or over **16 kB** (16,384 bytes). All the decks' recordings
  together may not pass **50 MB**. Encode with `ffmpeg -c:a libopus -ac 1
  -b:a 32k`: about 32 kbps is what an isolated sound or word needs, a
  quarter of the cap. A card with no `audio` stays valid: the phone's
  text-to-speech says it.
- **The credit is checked**: `source` is the link of the recording's page
  (`http` or `https`; the one exception is audio the repository's own tools
  made, such as the Morse tones, whose licence is `CC0-1.0` and whose source
  says `Generated by tools/<script>.py ...`), `credit` names the author and `license` is on the
  allow-list above. A licence with `NC` or `ND` in it is refused by name:
  NonCommercial and NoDerivatives recordings never ship.
- **Reviewers judge every recording** (owner: "All, reviewers judge"): one
  that is not a native speaker, or not the word, is removed with its file.
- **`tools/import_wiktionary.py`** fills it from the recordings Wiktionary
  links, converted with `ffmpeg` (see `tools/README.md`).
- An `audio` that is an asset path or a URL, with no credit, is still read,
  but not played.

### A card's own image: `image`

Owner, 2026-10-13 (#523): "Oh, decks need images too". Delivery: "Yes,
ship with the deck". Owner, 2026-10-16 (#523): the shape `image` and
`image_credit`, "Approve"; where images come from, "Wiktionary only" (no
Wikidata), in this order: the one picture in the language's section of the
word's Wiktionary page, then OpenMoji, then the Noto picture. A card may
have its own image, a picture from Wikimedia Commons or an
[OpenMoji](https://openmoji.org) drawing (CC BY-SA 4.0), a WebP of about
256 pixels beside the deck, named by the card's id:

```yaml
  - id: "hi-0419"
    target: "मकान"
    picture: "🏠"
    image: "decks/hi/images/hi-0419.webp"
    image_credit: { source: "https://openmoji.org/library/emoji-1F3E0/", license: "CC-BY-SA-4.0", credit: "OpenMoji" }
```

- **Only for a concrete word it shows exactly**, as [`picture`](#card-fields)
  is ([ADR-0034](ADR-0034-Hear-Say-Write)): not for abstract words,
  kinship, or near misses. A card with a `picture` is such a word. So is a
  noun, verb or adjective without one that a reviewer approves (owner,
  2026-10-16, #523: "Also mark concrete", "Nouns, verbs, adjectives", and
  how: "Importer proposes"): the importer proposes its image, and a
  reviewer approves each before it lands. The approval names the card and
  the file, `hi-0419=File.jpg` ("Pin the file"), so no other file can land;
  approvals by mail come with #519.
- **The shape is `audio`'s** ([A card's own recording](#a-cards-own-recording-audio)):
  the file is `decks/<lang>/images/<card id>.webp`, and `image` names it by
  that path, on a core card or a single-file card, never in a layer or on a
  ref. Every file in the folder is named by its card; a file no card names
  is an error. **`image_credit`** is required with it, `{ source, license,
  credit }`, with a licence that can ship in a CC BY-SA 4.0 deck, as for a
  recording (the same rule and the same `source` check, below under
  [Shared culture images](#shared-culture-images-a-creators-portrait-and-a-works-poster)).
  `source` is the file's Commons page, or the OpenMoji page of its emoji, and
  names it per item. The file is at most 1024 px on a side and 300 KB.
- **The app** shows the image where `picture` shows, in its place, once it
  is downloaded; without it, `picture`'s Noto Emoji drawing, which stays
  bundled with the app. The deck screen credits each image, and Settings'
  Sources screen each language's.
- **Reviewers can flag a bad image,** and it is dropped with its file, as a
  recording is (#508).
- **`tools/import_wiktionary.py --images`** fills it, for a card that has a
  `picture`: the one picture in the language's section of the word's
  Wiktionary page, from Commons with its licence and credit checked, else
  OpenMoji's drawing of the card's `picture`, converted with `ffmpeg`. For
  a noun without a `picture` it writes nothing: its report proposes the
  page's picture (the card, word, Commons file, licence, credit and pages),
  and `--approve <card id>` writes it once a reviewer has approved it (see
  `tools/README.md`).

### Sign languages (SignWriting)

Owner, 2026-11-18 ([ADR-0056](ADR-0056-SignWriting-For-Sign-Languages)): "Yes.
Use it. But explain it well in the cards first." Sign languages, Indian
(`ins`) and American (`ase`) first, are written in Sutton SignWriting, with
the existing card model and no new field.

**The language block** is `{ code: "ase", iso639_3: "ase", name: "American Sign
Language", script: "signwriting", typed: false, icon: "ASL" }`: no `tts`, no
`scripts`, and the language in `assets/languages.yaml` keeps no `scripts` (the
app's sign-language handling, one Gestures skill, stays). The deck's cards
carry `modes: ["listening", "speaking"]`, the opt-out: a sign has no sound.
There is no `reading`: `signwriting` is read as drawn, as braille is, and the
description of a card is its `native` and its note.

**A symbol card** teaches one symbol of the International SignWriting
Alphabet 2010. Its `target` is Unicode SignWriting, U+1D800 to U+1DAAF: one
base symbol, then, if it has them, a fill modifier (U+1DA9B to U+1DA9F; none
is white, U+1DA9B half, U+1DA9C black) and a rotation modifier (U+1DAA1 to
U+1DAAF; none is the first rotation, each next is an eighth of a turn, the
ninth to sixteenth mirror the first eight for the other hand). Noto Sans
SignWriting draws it as text; the validator checks the block. Its `native`
names the symbol (`index finger`, `flat hand, back of the hand toward you`)
and its note says what it draws and why. The explainer decks are of these:

| Deck | Teaches |
|---|---|
| `<lang>-script-hands` | the handshapes: a square for the fist, a line for each finger out |
| `<lang>-script-orientation` | facing (white, half, black) and turning (rotations and their mirrors) |
| `<lang>-script-contact-movement` | touch, grasp, strike, brush, rub; the arrows |
| `<lang>-script-face-body` | the head and what the face does; the shoulders |

with a script guide `<lang>-script` ("How SignWriting works"). They are a
path's alphabet unit and come before any sign.

**A sign card** teaches a whole sign, and a sign is two-dimensional: each
symbol is at its own x and y in a sign box, which no font lays out. So:

```yaml
- id: "ase-0100"
  target: "M507x507S1f720487x492"        # the sign in FSW, the source of truth
  image: "decks/ase/images/ase-0100.webp" # drawn from it by tools/signwriting_image.py
  image_credit: { source: "https://www.signwriting.org/", license: "<open owner decision>", credit: "Sutton SignWriting, ase fingerspelling, letter A" }  # not valid yet: see below
  modes: ["listening", "speaking"]
  notes:
    - { id: "n1", kind: "note" }
```

with, in the English layer, `native: "A (fingerspelled)"` and
`notes: { "n1": "A fist, the back of the hand toward you, the thumb along the side." }`.

- **`target` is one unstyled FSW sign**: a box (`B`, `L`, `M` or `R` and its
  width and height) and its symbols, each `S`, a three digit base symbol
  (100 to 38b), a fill 0 to 5 and a rotation 0 to f, and `x` `y`
  (`FSW_RE`). A sequence of signs is not a card.
- **`image` is required** with an FSW target, the file named by the card's
  id, as for any image, and written by
  `python3 tools/signwriting_image.py --fonts DIR 'FSW' out.webp`, which
  needs Pillow and the Sutton SignWriting fonts (OFL-1.1, not in the
  repository). A picture is never drawn by hand: redraw it from the FSW.
- **`native` is the meaning**: for a sign, its gloss in capitals by sign
  language convention (`HELLO`, `THANK-YOU`), or the plain word where the
  sign is a letter; for a symbol, its name.
- **The description is the note**: handshape, which way the palm faces,
  where the hand is against the body, how it moves, what it touches and what
  the face does, in plain English. A card whose sign the builder could not
  check against an open-licensed source is not written: signs are never
  invented. Every sign deck is `unreviewed` until a Deaf signer has checked
  it.
- **Credit and licence of the picture are an OPEN OWNER DECISION**, recorded
  in [ADR-0056](ADR-0056-SignWriting-For-Sign-Languages). The glyph shapes are
  Valerie Sutton's and the Center for Sutton Movement Writing's, the FSW
  strings come from an MIT-licensed package and the fonts are OFL-1.1; the
  repository cannot dedicate the rendered picture as CC0, and `Generated by
  tools/...` is not accepted for an image. The validator applies the one
  licence rule ([Shared culture images](#shared-culture-images-a-creators-portrait-and-a-works-poster))
  with an https `source` link, so the example credit above does not pass yet.
  **No sign picture ships until it is settled.** CC-BY-NC data (SignBank Plus
  on Hugging Face, for one) cannot be used, the decks being CC BY-SA 4.0.
- **What the app shows.** Symbol cards, being text, show in every existing
  drill. A sign card's picture needs the app to draw `image` as the prompt
  and as the options of a choice, not as the small cue beside the meaning;
  that app work is stage two of the ADR, so a sign deck is gated in
  `decks/min_app.json` until it ships.

Three example sign cards for `ase`, proven through the pipeline (FSW from
the MIT `signwriting` package's ASL alphabet): A `M507x507S1f720487x492`, B
`M507x507S14720493x485`, and the ASL fingerspelling of "hello",
`M515x563S11502477x437S14a20492x457S1dc20484x477S1dc20484x512S17620492x547`.
There is no open-licensed Indian Sign Language SignWriting source reachable,
so `ins` has no example signs yet.

### Sentences and their rules: `rules`

A sentence names the rules it uses, by their ids:

```yaml
  - id: "te-9002"
    target: "నేను ఇంటికి వెళ్తాను."
    reading: "nēnu iṇṭiki veḷtānu."
    pos: "phrase"
    rules: ["te-rule-ki"]
    bases:
      - { word: "ఇంటికి", ref: "te-9001" }
      - { word: "వెళ్తాను", ref: "te-9003" }
```

With `bases`, it is what decides when the sentence is offered: once every
word in it, by its base, and every rule it names are known. Until then it
does not hold back its unit.

- A list of rule ids, each `<lang>-rule-<name>`, none twice, each defined by
  a [rules deck](#rules-decks) of the language.
- Written where the sentence is written: a single-file card, a core card or
  a layer's own card. Not on a ref.

---

## Card data

Owner, 2026-10-13 (#506): "not just example sentences. we need also synonyms,
antonyms, root word, meaning, minimal pairs, phonemic contrasts, facts,
images, etc on each card, as applicable. some would be mandatory, others will
be optional." And: "a simple card should be able to generate all kinds of
questions". So a question type asks for **data**, and any card that has the
data can be asked it ([ADR-0039](ADR-0039-Questions-Derived-From-Card-Data),
[the question engine plan](Plan-Question-Engine)).

**One marker.** This section holds rules the owner decided before the
validator and the app support them. Each is marked **Decided, not yet built**.
Until it is built, the validator rejects the field (an unknown field is an
error) and the app ignores it, so do not write it into a deck yet. A field
that is not marked is built, and the [card fields](#card-fields) table is
what the validator accepts today. **Core** below means a fact about the
language, the same for every learner; **layer** means text in the learner's
language ([Core and layer files](#core-and-layer-files)).

### The data a card carries

Each item says where it lives, and each is built.

- **Meaning.** `native` (and `alt_native`): exists. A word's separate
  meanings can be its `senses` (#517).
- **Reading and `ipa`.** Exist. Required for a non-Latin script (the reading).
- **Examples.** Built (#511); see [Examples](#examples) below.
- **Gender.** Built (#512); see [Gender](#gender) below.
- **Root word, synonyms and antonyms.** Built (#513); see [Root word,
  synonyms and antonyms](#root-word-synonyms-and-antonyms) below.
- **Confusables.** Built (#514); see [Confusables](#confusables) below.
- **Frequency.** Built, with its counting tool (#516); see [Frequency](#frequency)
  below.
- **Facts naming cards.** Built (#516): a fact's `cards`, see
  [Facts files](#facts-files).
- **Register, forms, collocations and senses.** Built (#517); see
  [Register, forms, collocations and senses](#register-forms-collocations-and-senses)
  below.
- **Learner-language text** of all the new data (a `why`, a synonym's
  meaning) lives in each native layer (owner: "In each native layer"), keyed
  by id as notes are.
- **Picture, image, audio, `pair`, notes, the sounds file.** Exist,
  optional. A card's own image is [`image`](#a-cards-own-image-image) (#523).
  Phonemic contrasts come from a word's `ipa` and the sounds file, not from a
  field on the card.

### Examples

Built (#511). Owner (#506): a word card has "At least 2" examples.

- **Shape.** Each example is a sentence. Its `target`, `reading` (for a
  script that needs one) and `ipa` are in the core; its translation is in
  each native layer, keyed by the target (owner: "In each native layer").
  An example taken from outside names its own `source` (owner: "Per
  item"), in the core. A single-file deck writes `native` on the example
  itself.

  ```yaml
  # core
  examples:
    - target: "घर बड़ा है।"
      reading: "ghar baṛā hai."
      ipa: "ɡʱəɾ bəɽaː ɦɛː"
    - target: "मेरा घर यहाँ है।"
      reading: "merā ghar yahā̃ hai."
      source: "https://tatoeba.org/en/sentences/show/<n>"
  # layer (hi-9001 is a made-up id)
  cards:
    "hi-9001":
      native: "house; home"
      examples:
        "घर बड़ा है।": "The house is big."
        "मेरा घर यहाँ है।": "My house is here."
  ```
- **`language` and `sounds`, for the IPA.** An example is in the card's
  language unless it gives its own `language`, a language code such as
  `"en"`: an IPA card takes its examples from several languages, and the
  app says each in that language's voice. `sounds` is a boolean, `true`
  when left out: `false` says that the card's letter is *not* said with the
  card's sound in this word, and what it is said as goes in the example's
  translation. Both are on the core's example, as a single-file deck's
  example writes them. See [the IPA course](#the-ipa-course). An IPA-course
  example that needs a narrow transcription writes it in square brackets,
  as `ipa: "[pʰɪn]"`, and is shown so; every other `ipa` stays broad,
  without slashes or brackets.

  ```yaml
  # the card of ɒ, in a core
  examples:
    - { target: "hot", language: "en", ipa: "hɒt" }                   # sounds
    - { target: "go", language: "en", sounds: false, ipa: "ɡəʊ" }      # does not
  ```
- **At least 2 on a word card** (a word card as in [Notes](#notes)): fewer
  is a validator **error once the language is filled in**, and nothing is
  reported before. The languages filled in are `FILLED_LANGUAGES` in
  `tools/validate_decks.py`, empty for now; a language is added there when
  its fill issue is closed (owner: "Hindi, Bengali, Telugu, then path
  order"). Whether a language not yet filled in should be warned meanwhile
  (the proposed rollout below) is **open**.
- **The questions** that use examples (cloze, listening in context, the
  sentence bank) are asked only of cards that have them (owner: "Ship; use
  cards that have them"). They come with the question engine
  ([plan](Plan-Question-Engine)); the app reads the examples today but
  shows no new question from them.

### Gender

Built (#512). One field, `gender`, with per-language values (owner: "One
field, per-language values"; approved "Decided as listed"; Spanish and
Japanese "es m/f; ja none").

- **The classes** are listed once per language, in its path file,
  `decks/<lang>/<lang>-path.yaml` ([Paths](#paths)), as `genders`:

  ```yaml
  # decks/te/te-path.yaml
  genders: ["mahat", "amahat"]
  # decks/bn/bn-path.yaml: a language without gender
  genders: []
  ```

  | Language | `genders` |
  |---|---|
  | hi | `["m", "f"]` |
  | mr, gu, kn | `["m", "f", "n"]` |
  | te | `["mahat", "amahat"]` |
  | es | `["m", "f"]` |
  | bn, as, ja | `[]`: the field is not used |

  Each class is quoted text, listed once. The app reads them with the path.
- **Nouns only** (owner: "Nouns only"). On a card with `pos: "noun"`, a
  `gender` outside its language's classes is a validator **error**, and so
  is any `gender` in a language with `[]`. A noun with no `gender` is an
  error **once the language is filled in** (`FILLED_LANGUAGES` in
  `tools/validate_decks.py`, as for [examples](#examples)), and nothing is
  reported before. Other parts of speech are never checked, and nor is a
  language whose path lists no `genders`. The nine paths list theirs.
- **Where it is written.** `gender` is a fact of the language: on a core's
  card or a single-file deck's, never in a layer's entry for a core card.

### Root word, synonyms and antonyms

Built (#513). The fields are "mandatory when available": the builder adds
them, and their absence is never an error.

- **A word that is its own root** says `bases: "self"` (owner, 2026-10-13),
  on the card, never on an example. Any other card gives its root as
  [Base words](#base-words-bases) says.
- **`synonyms` and `antonyms`** (owner: "Approve these names") are lists on
  a core card. Each item has an `id`, and names the card that teaches the
  word, `ref`, when one exists; otherwise it gives the `word` with its
  `reading` (owner: "Yes, with reading + meaning"). An item taken from
  outside names its `source` (owner: "Per item"). The meaning of a `word`
  is in each layer, by id; a `ref` takes its card's meaning.
- **`ipa` and `source` on every item** (owner, 2026-10-15: "Yes, all items
  may take ipa and source"): synonyms, antonyms, collocations, confusables
  and forms all accept both. `ipa` is for a word written in full, as
  `reading` is; a `ref` takes its card's.

  ```yaml
  # core
  synonyms:
    - { id: "abode", word: "निवास", reading: "nivās", source: "https://en.wiktionary.org/wiki/निवास" }
  antonyms:
    - { id: "out", ref: "hi-9002" }
  # layer
  synonyms: { "abode": "abode, dwelling" }
  ```
- **Checked when present:** each `id` starts with a letter, `[a-z0-9-]+`,
  once in its list; an item gives `word` or `ref`, not both; a `ref` is a
  card of the language, not the card itself; a `word` has its `reading` in
  a script that needs one; `reading` and `ipa` are on a `word` only, never
  on a `ref`; a layer key that is no item of the core card is an error, and
  a `word` with no meaning in a layer is a warning.

### Confusables

Built (#514). `confusables` are the shared wrong alternatives (owner: "One
shared list", for word-order extra tiles, known mistakes and listening in
context). Shape (owner, approval 3: "Approve as proposed"): an `id`, a
`word` or card `ref`, its `reading` where the script needs one, a `kind`
(`form`, `word`, `sound` or `mark`), and an optional `why` in the layer, by
id, as notes are. Like every item, it may also give `ipa` and `source`
(owner, 2026-10-15):

```yaml
confusables:
  - { id: "masc", word: "पिया", reading: "piyā", kind: "form" }
  - { id: "mark", word: "?", kind: "mark" }
```
and in the layer `confusables: { "masc": { why: "चाय (cāy) is feminine, so पी (pī)." } }`.

- **Mandatory when available,** on a sentence used for word order above all
  (owner: "Confusables on word-order sentences"), but never an error when
  absent. A card with none has them "Generated from card data" (owner): the
  engine draws them from the same part of speech and theme, the pair
  partner, other forms and words of the same root. Nothing is stored for
  them.
- **As word-order tiles** (owner: "2–3, never a needed tile"): on a card put
  in order (three words or more, or a phrase of two or more), a card has 2
  to 3, and none is a tile the answer needs; either is an error. A
  missing `why` in a layer is a warning.
- **Checked when present:** the ids, `word` or `ref` and the `ref` as for
  [synonyms](#root-word-synonyms-and-antonyms); `kind` is one of the four;
  a `word` other than a `mark` has its `reading` in a script that needs one.

### Frequency

Built (#516). `frequency` is optional: the word's rank in a
count of its language's **Wikipedia** (owner, 2026-10-13: "Count from
Wikipedia instead"), and where it was counted, named on the item (owner:
"Per item"). It is a fact of the language, on a core's card or a
single-file deck's.

```yaml
frequency: { rank: 412, source: "hi.wikipedia.org, 2026-10" }
```

`rank` is a whole number from 1, the most frequent; `source` is required.
**Never written by hand:** `tools/wikipedia_frequency.py` counts the words
of the language's Wikipedia dump (`<lang>wiki-<date>-pages-articles.xml.bz2`),
and gives each card whose target is one word its rank, with the source
`"<lang>.wikipedia.org, <the dump's month>"`. A card that has a
`frequency` keeps it, and a phrase gets none (see `tools/README.md`).
Words are ranked by their surface form: an inflected form is not counted
with its lemma. The owner approved these choices on 2026-10-16 (#516):
"Approve as built".

### Register, forms, collocations and senses

Built (#517), with the shapes the owner approved on 2026-10-13 ("Ok on the
forms"; `register`, `collocations` and `senses`: "Approve as proposed").
Each is a fact of the language on a core card, with its text in each layer
by id, and none is ever an error when absent.

- **`register`:** one of `"formal"`, `"neutral"`, `"informal"`, `"slang"`
  and `"offensive"`. It has no layer text: why goes in a `usage` or
  `behaviour` note. A layer cannot give it. It may also be written on a
  single-file card.
- **`forms`:** a word's inflected forms, `{ id, kind, word, reading, ipa?,
  source? }`, `kind` one of `"plural"`, `"oblique"`, `"oblique-plural"`,
  `"feminine"`, `"masculine"` and `"other"`. The `word` differs from the
  target, and has its `reading` in a script that needs one. A layer may
  give one line per id, and must for a form of kind `other`. A form a rules
  table already has as a cell of the card's row is warned of: the table is
  the source.
- **`collocations`:** words the word often goes with, `{ id, word or ref,
  reading?, ipa?, source? }`, checked as [synonyms](#root-word-synonyms-and-antonyms)
  are. A layer gives a `word`'s meaning, as text or `{ native, note }`; a
  `word` with none is warned of.
- **`senses`:** separate meanings, `{ id, pos?, examples?, source? }`, each
  example as a core card's (`target`, `reading`, `ipa`, `bases`), with its
  `reading` in a script that needs one. A layer gives each `{ native,
  examples? }`, its examples keyed by target as a card's are. A sense with
  no `native` in a layer is a warning, and an error once the language is
  filled in; two senses with the same `native` are warned of. The card's
  own `native` stays its main meaning: senses add, never replace.

```yaml
# core
- id: "hi-9201"
  target: "लड़का"
  reading: "laṛkā"
  pos: "noun"
  gender: "m"
  register: "neutral"
  forms:
    - { id: "pl", kind: "plural", word: "लड़के", reading: "laṛke" }
  collocations:
    - { id: "good", word: "अच्छा", reading: "acchā" }
  senses:
    - id: "boy"
      examples:
        - { target: "लड़का घर पर है।", reading: "laṛkā ghar par hai." }
# layer
"hi-9201":
  native: "boy"
  forms: { "pl": "boys; also the form before a postposition" }
  collocations: { "good": "good" }
  senses:
    "boy": { native: "boy", examples: { "लड़का घर पर है।": "The boy is at home." } }
```

Open: "a card in the offensive-words ratings must be `offensive`" is
approved, but no ratings exist in the repository yet, so it is not checked;
and a rules table's cell cannot carry a `register` yet.

### What applies to which card type

M is mandatory, R recommended, O optional, `-` not applicable. Only the
owner's mandatory set is decided: meaning, the reading for a non-Latin
script, at least 2 examples on a word card, the root word, gender where the
language has it, and confusables on word-order sentences. **Every other
cell is Proposed**, and so is applying the owner's set to a type the owner
did not name.

| Data | word | phrase | sentence | cell | sound | number |
|---|---|---|---|---|---|---|
| Meaning (`native`) | M | M | M | M | R | M |
| Reading | M | M | M | M | M | - |
| `ipa` | R | R | R | R | M | - |
| Examples | M (2) | O | - | R | R | - |
| Synonyms | R | O | - | - | - | - |
| Antonyms | O | - | - | - | - | - |
| Root word (`bases`) | M | R | R | M | - | - |
| Gender | M if the language has it | - | - | - | - | - |
| Confusables | R | O | M (word order) | R | - | - |
| Facts, notes | O | O | O | - | O | - |
| Picture | O | - | - | - | - | - |
| Audio | O | O | O | - | R | - |
| Frequency | R | O | - | - | - | - |

A set card has no row: it is taught, never asked (see [Set cards](#set-cards)).

### What the validator enforces

The owner's rule (approval 5, 2026-10-13): "Confusables or other stuff are
mandatory when available. But when they aren't available we have no way to
verfiy and will need to depend on the deck builder. The reviewer will have
access to each and every field anyway (will need to enhance the review
pipeline yet again)."

- **The validator enforces only what it can check:** the meaning, the
  reading, at least 2 examples on a word card, and gender on nouns in a
  language that has gender. These become **errors once a language is filled
  in.** The 2 examples ([Examples](#examples)) and the gender check
  ([Gender](#gender)) are built, and so is every field above.
- **Data that is "mandatory when available" is never a validator error:**
  confusables, root word, synonyms, antonyms, minimal pairs and the rest. The
  validator cannot tell whether such data was available. The deck builder
  adds it (the build-deck skill says so) and reviewers check it. The review
  pipeline work this needs is #508.
- **A field's content is checked when it is present:** a `ref` must exist, a
  reading is needed in a script that needs one, and so on. Only the
  *presence* of "mandatory when available" data is never checked.

**Proposed rollout** for the checks that are enforced: a warning first, naming
the card and the field; an error per language once its fill issue is closed;
each new field lands with its check and its entry here; a test only for a behaviour no test covers yet (AGENTS.md, "Tests check behaviour").

### Card data: decided on 2026-10-13

Answers from the owner, asked one at a time (#506). Each field group is
built in its own issue in 0.5.0, after the relicensing (#510); all are
built, and so are the Wiktionary import (#518) and the frequency count
(#516).

- **A word that is its own root:** `bases: self` (#513): built.
- **`source` for Wiktionary and Tatoeba data:** "Per item". Each
  item taken from outside names its own source. For Wiktionary, "Link
  only" (owner, 2026-10-16, #518): the entry's page,
  `https://en.wiktionary.org/wiki/<word>`, with no dump date.
- **Gender classes:** Spanish and Japanese are "es m/f; ja none". The
  validator checks "Nouns only": on a noun, a value outside the language's
  classes is an error, and so is a missing gender once the language is
  filled in (#512): built, see [Gender](#gender).
- **Frequency:** first "Leipzig Corpora lists", then, because Leipzig's
  terms conflict, "Count from Wikipedia instead" (#516): the field and
  its count, `tools/wikipedia_frequency.py`, are built.
- **Word data from Wiktionary:** "Yes, in 0.5.0". A tool imports from the
  kaikki.org extracts, naming the source per item (#518). IndoWordNet:
  "Don't use it".
- **Field names:** "Approve these names": `synonyms`, `antonyms` and
  `frequency` on a card, and `cards` on a fact (#513, #516): built.
- **Drafted fields:** all four are kept: `register`, `forms`,
  `collocations` and `senses`, their shapes approved (#517): built.
- **Confusables as word-order tiles:** "2–3, never a needed tile". One
  equal to a tile the answer needs is an error, and a missing "why" is a
  warning (#514): built.
- **The relicensing ADR** is written "In the relicensing issue" (#510): ADR-0040, built.

---

## Set cards

Owner, 2026-10-13 (#506): "a language's grammar decks must cover adjectives,
genders, pronouns, etc. not just as cards, but also together. like a card with
"English has three articles, a, an, and the", and then drill each one
separately in the same lesson." Verb forms are a closed group too (owner,
2026-10-16, #515: "Verb forms need set cards too."). The lesson was drawn in
an approved mockup, `docs/mockups/set-cards.html`, removed once built (see
git history).

A set card is a card of a **vocab core**, `kind: "set"`. Its id is a card id
of the language, taken from `--next-id`, and permanent like any other. It
has no question data of its own: it is **taught only**, shown in its lesson
before its members, and never scheduled, asked or logged. Its members are
ordinary cards, asked as they are.

```yaml
# decks/hi/hi-pronouns.yaml, a core
cards:
  - id: "hi-9301"
    kind: "set"
    members: [{ ref: "hi-0101" }, { ref: "hi-0102" }, { ref: "hi-0103" }]
```

```yaml
# decks/hi/en/hi-en-pronouns.yaml, its layer
cards:
  "hi-9301":
    native: "You: three words"
    explanation: "Hindi has three words for you, from the most respectful to the most intimate."
```

**Members by ref.** `members` lists cards of the language by `ref`, in the
order the set shows them: at least two, each once, none a set card. A ref
names a card any deck of the language writes, as a ref does.

**Members of a rules table: rule and axis** (owner, 2026-10-16: "Rule +
axis"). A set of verb forms names a rule and one fixed value of its table,
and its members are the table's cells with that value:

```yaml
  - id: "te-9401"
    kind: "set"
    members: { rule: "te-grammar-verb-present", verb: "తాగు" }
  - id: "te-9402"
    kind: "set"
    members: { rule: "te-grammar-verb-present", person: "atanu" }
    shown: [{ ref: "te-0301" }, { ref: "te-0302" }, { ref: "te-0305" }]
```

- **`rule`** names a rule, such as `te-rule-present-third`, for its slots
  only, or a rules core, such as `te-grammar-verb-present`, for every slot
  of its table.
- **The one other key** fixes a value. A part of speech of the table's rows
  (`verb`, `noun`) fixes a **row**: its value is the row's word, as its card
  writes it (`తాగు`) or by its card id, and the members are that word's
  cells in slot order, one verb across the persons. Any other key
  (`person`, `case`) fixes a **slot**: its value is a slot key of the table
  (and of the rule, where `rule` names one), and the members are that
  slot's cells in row order, one person across the verbs.
- **`shown`**, on a set of one slot across the words only, and required
  there: the rows its card shows, a few the deck chooses, as
  `[{ ref: "<the row's card id>" }]`, at least two, each once, in the order
  the card shows them (owner, 2026-10-16, #515: "A few curated verbs should
  be good enough. And a full list will show all verbs in the course, with
  unlearnt ones as well, but marked as such (learnt ones sorted to be on
  top)."). Its members are those rows' cells of the slot. Its **Full
  list** shows every cell of the slot in the course, in the table's order:
  the learnt ones first, then the ones this lesson teaches, then the rest,
  marked **Not learnt yet**.
- **Member order is the table's** (owner, 2026-10-16: "Grammar order,
  request in"): a row's cells come in slot order, so the polite request,
  the last slot, is the last member.

**The layer** gives each set it teaches `native`, its name, shown at the
top of the Full list, and `explanation`, the text on the set card, both
required. A set card the layer gives no entry is not taught from its
language. Nothing else goes on the entry. Its explanation keeps the
transliteration of every word it quotes, as any prose does ([Script in
prose](#script-in-prose-always-with-its-reading)).

**In a lesson** (owner, 2026-10-13 and 2026-10-16, #515):

- **Show the whole set; drill only new ones.** A set is shown when one of
  the lesson's new cards is a member and it has a member not taught yet.
  Every member is shown, the known ones marked **Known**, the others
  **New**; a set with no new member is not shown.
- **Taught together.** Every new member of a set is taught in that lesson,
  however many: "The cap is for per card, not set. Set can have whatever.
  And it will be taught together." The lesson's cap of three cells
  (#414) holds only outside sets.
- **At most four on a card.** A larger set is divided into the fewest even
  parts of at most four, in its order: nine as 3 + 3 + 3, eight as 4 + 4,
  six as 3 + 3. Each part is a card of the lesson, labelled "The set · 1
  of 3", and repeats the explanation. A part whose members are all known
  is still shown.
- **Both sets, then drills.** Every set's parts come first: every row's
  set (one verb across the persons) before every slot's (one person across
  the verbs), even when a slot's set has a member picked first, and each
  kind in the order its first member is reached. Then the drills.
- **A new word** keeps its own New card and its first question. **A new
  verb form** (a rules table's cell) goes straight to its question, with
  no New card: the set card taught it. Each is asked once, in the order it
  first appears, even when it is in two sets.
- **The Full list** (owner: "Split sets only"): a set split over two cards
  or more has a Full list button on each part. It opens the whole set in a
  bottom sheet, each member marked as on the card. A set of one slot
  across the words always has one: its card shows only its `shown` rows,
  and its Full list every row of the course, as above. A question about a
  member of a split set, or about any cell in a slot set's Full list,
  shows the same button once answered, in a lesson, in practice and in
  review, never before; for a form in two sets the sheet lists both
  ("Show both").
- **What is skipped is named** (owner, 2026-10-16: "Name them always"):
  the line under a set's last part names the known members, each with its
  reading, as "You know तुम (tum) already.", for a split set and for verb
  forms too.
- **Long words** on a question card break between syllables ("Break
  between syllables"): only between aksharas (grapheme clusters, a virama
  joined to the consonant after it), never inside one, and only when the
  word is wider than the card. A word in a joined script, such as Urdu's
  Arabic script, is never broken: it shrinks until it fits ("Shrink Urdu
  instead").

**What the validator checks:** a set card only in a vocab core (a
single-file deck or a layer's own card is refused), with only `id`,
`kind` and `members`; at least two members, each a `{ ref }` once, not the
set itself; across files, each ref a card of the language and not a set,
and no deck listing a set card by ref; a rules set's `rule` a rule or rules
core of the language, its value a row of the table under a part of speech
of its rows, or else a slot of the table and the rule; `shown` on a slot's
set only, and required there, at least two refs, each once, each a row of
the table with a form in that slot; and on each layer
entry, `native` and `explanation`, and nothing else.

**Every closed group** (owner) needs one, in each language where the group
applies: articles, pronouns (by person, number and formality), genders,
cases and postpositions, demonstratives, question words, conjunctions,
days, months, number words 1-10, colours, and verb forms.

Still open (**Proposed**): how a closed group of the B1 plan is listed, so
that the validator can warn of one with members but no set card (the
language file lists the groups by id and a set card names its group);
whether that warning becomes an error per language; whether the learner can
open a set card again from a card list or the course map.

---

## Grammar decks

A grammar deck describes an inflection table and expands into one production
card per cell. This keeps the app free of per-language grammar logic.

```yaml
schema: 1
id: es-en-grammar-present-ar
name: Spanish present tense, regular -ar verbs
kind: grammar
language: { code: es, iso639_3: spa, name: Spanish, script: latin, tts: es-ES }
native:   { code: en, iso639_3: eng, name: English }
license: "CC-BY-SA-4.0"
pattern:
  name: Present tense, regular -ar verbs
  slot_name: person
  slots: [yo, tú, él/ella, nosotros, vosotros, ellos]
  prompt: "{lemma} ({gloss}) — {slot}"
  entries:
    - lemma: hablar
      gloss: to speak
      forms:
        yo: hablo
        tú: hablas
        él/ella: habla
        nosotros: hablamos
        vosotros: habláis
        ellos: hablan
```

### `pattern` fields

| Field | Required | Notes |
|---|---|---|
| `name` | yes | Describes the inflection. |
| `slot_name` | yes | What the slots are: `person`, `case`, `tense`, `number`… |
| `slots` | yes | Ordered list of slot labels. |
| `prompt` | no, retired | Template. `{lemma}`, `{gloss}` and `{slot}` are substituted. Without one, a cell is asked as `{lemma} ({gloss}) — {slot}` (ADR-0039). The app reads one where given and the validator warns of it. Released apps that need it are still in use, so leave a deck's as it is until they are not. |
| `entries` | yes | List of `{lemma, gloss, forms}`, each with an optional `key`, and in a script that needs them `reading` and `readings`. Each may give `ipa`, the lemma in the IPA, and `ipas`, the form shown in each slot in the IPA, one per slot that has a form. |
| `notes` | no | Shown after answering. |

`forms` must supply a key for every slot. A cell with no valid form (a
defective verb, say) may be `null` and is skipped rather than drilled. A cell
with more than one right form lists them: the first is shown, and every one
is accepted (#144).

```yaml
      forms:
        "আমি / আমরা": ["এলাম", "আসলাম"]   # two forms, both accepted
```

### Entry keys

A lemma goes into every card id its row expands to, and card ids are
lowercase ASCII. A lemma that is not, such as Hindi जाना, needs a `key`: an
ASCII name for the row, used in the ids in its place. The drill still shows
the lemma. The validator requires a `key` whenever the lemma is not
`[a-z0-9-]+`, and like a card id, **a key is permanent**.

```yaml
  entries:
    - lemma: "जाना"
      key: jaanaa
      gloss: "to go"
      forms: { ... }
```

### A table that varies in more than one way

The slots are one list. A form that varies by person and gender together,
like the Hindi past tense, has one slot per combination: `"मैं (m)"`,
`"मैं (f)"`, and so on.

### Expansion

Each `(entry, slot)` pair becomes one production card:

- **id** — `<language>-<deck name>-<key>-<slot-index>`, where the deck name
  is the deck id without its course: `es-en-grammar-present-ar` expands to
  `es-grammar-present-ar-hablar-0`, and so would the same table in a deck
  taught from another language (ADR-0018). It is stable as long as `slots`
  keeps its order and the key is unchanged. The key is the entry's `key`,
  or its `lemma` when it has none. **Reordering `slots` rewrites every id in
  the deck and orphans its history.** Append new slots at the end.
- **target** — `forms[slot]`, the first form where a cell lists several, and
  **alt_target** the rest
- **native** — `prompt` with substitutions applied, or `{lemma} ({gloss}) — {slot}` where there is none
- **modes** — the four vocabulary skills (recognition, production, listening, speaking), so a pattern's cell is only a grammar cell

A grammar deck may also be written as [a core and its
layers](#a-grammar-core). Split, it keeps every cell id, as long as the
core's id is the old deck id without its native language and every entry
keeps its `key` and the slots their order. A grammar table whose rows are
the words of one kind, a noun's case endings or a verb's persons, is better
written as a [rules deck](#rules-decks): its rows are then every word of
that kind the course teaches, not a few chosen ones.

---

## Rules decks

Grammar taught as rules, practised over the words the learner knows
([ADR-0036](ADR-0036-B1-Deck-Format)). A rules deck is **one table**:
its rows are the words of one kind, each with every form listed; its
columns are the forms, and each column belongs to a **rule**, which has an
id, a name and an explanation. A case-endings table has a rule for each
ending; a tense table may have one rule for all its persons. Each cell is a
card, and its questions test the rule, never the word: the word is always
one the learner was taught.

A rules deck is a core and its layers; there is no single-file form.

### The core

`decks/te/te-grammar-case-endings.yaml`:

```yaml
schema: 1
id: "te-grammar-case-endings"
part: "core"
kind: "rules"
language: { code: "te", iso639_3: "tel", name: "Telugu", script: "telugu", tts: "te-IN", icon: "తె" }
license: "CC-BY-SA-4.0"
tags: ["grammar", "unreviewed"]
table:
  applies_to:
    pos: ["noun"]
    except: ["te-9030"]
  slots: ["lo", "ki", "to", "nunci"]
  rows:
    - word: "te-9001"
      forms: { "lo": "ఇంట్లో", "ki": "ఇంటికి", "to": "ఇంటితో", "nunci": "ఇంటి నుంచి" }
      readings: { "lo": "iṇṭlō", "ki": "iṇṭiki", "to": "iṇṭitō", "nunci": "iṇṭi nuñci" }
    - word: "te-9004"
      forms: { "lo": "అమ్మలో", "ki": "అమ్మకి", "to": "అమ్మతో", "nunci": "అమ్మ నుంచి" }
      readings: { "lo": "ammalō", "ki": "ammaki", "to": "ammatō", "nunci": "amma nuñci" }
rules:
  - id: "te-rule-lo"
    slots: ["lo"]
    words:
      - { word: "-లో", reading: "-lō" }
      - { word: "ఇల్లు", reading: "illu" }
      - { word: "ఇంట్లో", reading: "iṇṭlō" }
  - id: "te-rule-ki"
    slots: ["ki"]
    words:
      - { word: "-కి", reading: "-ki" }
      - { word: "-కు", reading: "-ku" }
  - id: "te-rule-to"
    slots: ["to"]
    words: [{ word: "-తో", reading: "-tō" }]
  - id: "te-rule-nunci"
    slots: ["nunci"]
    words: [{ word: "నుంచి", reading: "nuñci" }]
```

The header is a core's, `kind: "rules"`, with `table` and `rules` in place
of `cards`, and no `theme`.

**`table`:**

| Field | Required | Notes |
|---|---|---|
| `applies_to` | yes | Which words are its rows. `pos`, required: a non-empty list of parts of speech, not `phrase`. `tags`, optional: a word qualifies only with one of them. `except`, optional: card ids of words of that kind the rule does not apply to, such as an indeclinable loanword. |
| `slots` | yes | The column keys, in order: distinct **slot keys**. **Permanent in order:** a cell's id holds its slot's place. Add new slots at the end. |
| `rows` | yes | A non-empty list, below. |

**A slot key** starts with a letter and matches `[a-z0-9-]+`, as `"lo"` or
`"past-1"`, and is none of `yes`, `no`, `on`, `off`, `true`, `false`, `y` and
`n`. Quote it wherever it is a key.

**A row:**

| Field | Required | Notes |
|---|---|---|
| `word` | yes | The id of the vocab card that teaches the word. |
| `key` | no | The row's part of its cells' ids, `[a-z0-9-]+`. Only to keep the cell ids of a grammar deck being turned into rules: the old entry's `key`, or its lemma. Without it, the row's part is the number of `word`, `9001` for `te-9001`. |
| `forms` | yes | Every slot: a form, a list of forms (the first shown, all accepted), or `null` where the word has no such form. At least one is not null. |
| `readings` | in a script that needs one | Every filled slot's reading, as a [grammar entry's](#romanisation). |
| `ipas` | no | As a grammar entry's. |

A form that is `null` has no reading and no IPA: leave the slot out of
`readings` and `ipas`, or write `null` there; a reading given under a null
form is an error. A row's `key` may start with a digit, as an old entry's
key may, since it is never a mapping key. A part that two rows share is
refused: give one of them a `key`. A row's word may not be a row twice, nor
also in `except`.

**`rules`,** a non-empty list:

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `<lang>-rule-<name>`, `<name>` matching `[a-z0-9]+(-[a-z0-9]+)*`, unique in the language. **Permanent:** sentences and a path's grammar topics name it, and its mastery is counted from its cells. |
| `slots` | yes | The table's slots this rule makes. Every slot belongs to exactly one rule. |
| `words` | no | The words of the language its explanation quotes, `{ word, reading, ipa? }`: the layer's explanation names them `{1}`, `{2}` ([placeholders](#notes)). |

A rule id is unique in the language, across every rules core. A slot that no
rule makes is an error, and so is a slot in two rules. Sentences and a
path's grammar topics name rule ids, so one that no rules deck defines is an
error where it is named.

### Every word of its kind has its row

The validator holds the table to the course, not to a list someone keeps:

- each row's `word` is a vocab card of the language, of a part of speech in
  `applies_to.pos` (with one of its `tags`, when given), not a phrasebook
  card, not in `except`, and with a reading where the script needs one,
  since every typed cell shows the word with its reading;
- each `except` id is a card of the language;
- **every word of the kind that a [B1 deck](#the-b1-plan) of the language
  teaches has its row,** or is in `except`. It is an error, naming the word
  and the deck that teaches it. So a noun added to a B1 deck needs its row
  in every noun table in the same change. A noun only a Bengali layer
  teaches needs its row too; English learners never see that row.

A row with one form only is warned of: its questions cannot offer a choice.

### The layer of a rules core

`decks/te/en/te-en-grammar-case-endings.yaml`:

```yaml
schema: 1
id: "te-en-grammar-case-endings"
kind: "layer"
core: "te-grammar-case-endings"
native: { code: "en", iso639_3: "eng", name: "English" }
name: "In, to, with, from: case endings"
license: "CC-BY-SA-4.0"
table:
  slot_name: "case"
  slots:
    "lo": "in {meaning}"
    "ki": "to {meaning}"
    "to": "with {meaning}"
    "nunci": "from {meaning}"
  prompts:
    "te-9001": { "lo": "at home", "ki": "home (going there)" }
rules:
  "te-rule-lo":
    name: "-లో (-lō): in"
    explanation: "{1} means in. It joins the noun's oblique stem: {2} becomes {3}."
  "te-rule-ki":
    name: "-కి (-ki): to"
    explanation: "{1}, or {2} after some nouns, means to: to a place, or to the person given or told something."
  "te-rule-to":
    name: "-తో (-tō): with"
    explanation: "{1} means with: with a person, or with a tool."
  "te-rule-nunci":
    name: "నుంచి (nuñci): from"
    explanation: "{1} follows the noun as a separate word and means from."
```

- **`table`,** required: `slot_name`, what the columns are; `slots`, a label
  for **every** core slot, which is also its cells' prompt; and `prompts`,
  optional, the whole prompt of a cell the label gets wrong, by row `word`
  and slot.
- **A label's only placeholder is `{meaning}`,** the word's meaning in this
  language. The word itself is never written into a label: the app shows it,
  with its reading, on every typed cell. A label without `{meaning}` is shown
  after the meaning, as `mother: plural`.
- **`rules`,** required: each rule id with its `name` and `explanation`,
  both text. A rule id that is not a rule of the core is an error.
  **A rule the layer leaves out is not taught from this language,** and its
  cells are not asked. The validator's info line counts the rules covered
  and names those whose cells are not asked.
- **Errors in a layer's `table`:** no `slot_name`; no label for a core slot,
  or a label for a key that is not a slot; a label with a placeholder other
  than `{meaning}`; a `prompts` word that is not a row of the core, or a
  prompt slot that is not a slot of the core.

### Its cells

For each row whose word is taught in the learner's language, and each slot
with a form whose rule the layer explains, the deck has one card:

- **id:** `<core id>-<row part>-<slot index>`: `te-grammar-case-endings-9001-0`
  is ఇంట్లో (iṇṭlō). It stays the same while the core's id, the row's word
  or key, and the order of the slots stay the same. A row or slot left out
  shifts no other cell's id.
- **target:** the slot's first form, and the rest as alternatives, with
  their readings and IPA.
- **native:** the layer's `prompts` for the cell, or else the slot's label
  with `{meaning}` filled. The meaning is the first meaning of the word's
  card in this language, up to its first `/`, `;` or `,`: "with mother".
- **modes:** the four vocabulary skills, so a cell is only a grammar cell (below).

A rule itself is not a card. It is taught before its cells, with its name
and explanation, and it counts as known once its cells are.

**What each question shows:**

| Mode | Shown | Answer |
|---|---|---|
| `grammarUnderstood` | The form and its reading: అమ్మతో (ammatō) | Its meaning, "with mother", chosen among the meanings of the same word's other forms in the table: "in mother", "to mother", "from mother". Never another word's, and never one of a rule this layer leaves out. |
| `grammar` | The word and its reading, then the meaning: "అమ్మ (amma): with mother" | The form, chosen among the same word's forms while the cell is new or was last missed, typed once it was last remembered |

These are the two grammar schedules: **grammar understood**, shown a form
and choosing what it means, and **grammar produced**, giving the form.
`grammar` keeps its name and meaning, so every grammar answer already logged
keeps its meaning. A card or ref cannot list `grammarUnderstood` in its
`modes`: only a rules table's cells take it, and existing grammar decks
(`kind: "grammar"`) are not given it; whether they should be, for a table
whose rows have two forms or more, is left for later. A cell whose row has no other
form is only typed, and one whose row's other forms all mean the same as it
is not asked its meaning.

---

## Reading decks

Short passages, each with questions about it (#98,
[ADR-0019](ADR-0019-Reading-Comprehension)). The learner reads a
passage, or hears it read aloud, and answers its questions by choosing.
Each question is scheduled like a card, in the `reading` mode, and heard in
`listening` where the phone has a voice.

**Decided, not yet built** (owner, 2026-10-13, #506 and #509): reading
passages are exam items. They are not reviewed and not scheduled; they appear
only in exams (placement, #481, and the B1 milestones), and a learner can
retake an exam but never meets a passage through review. Exam answers move
the words' schedules like any practice. The app still schedules reading
questions as described above until that is built, and the format of a deck
does not change. See [Plan-Question-Engine](Plan-Question-Engine), "Reading passages".

```yaml
schema: 1
id: bn-en-reading-home
name: "Bengali reading: going home"
kind: reading
language: { code: bn, iso639_3: ben, name: Bengali, script: bengali, tts: bn-IN }
native:   { code: en, iso639_3: eng, name: English }
license: "CC-BY-SA-4.0"
source: "Written for this example"
passages:
  - id: bn-going-home
    title: "Going home"
    theme: market
    sentences:
      - text: "সে কাজ ক’রে বাড়ি যায়।"
        reading: "she kaj kore bari jay."
      - text: "বাড়িতে সে ভাত খায়।"
        reading: "barite she bhat khay."
    glossary:
      - word: "ক’রে"
        modern: "করে"
        reading: "kore"
        meaning: { en: "having done" }
        note: { en: "older spelling; the apostrophe marks a dropped ই" }
    questions:
      - id: bn-0901
        prompt:
          en: "They eat rice at home."
          hi: "वे घर पर चावल खाते हैं।"
        answer: true
      - id: bn-0902
        prompt: { en: "Where do they go after work?" }
        options:
          - { en: "Home" }
          - { en: "To the market" }
        answer: 1
```

A reading deck has the usual header, with `passages` in place of `cards`,
and no `theme` of its own: each passage names the theme it follows. Each
file is a single file, never a core and layers (owner, 2026-10-14: "Keep
reading decks single-file").

### One file for each native language

Every course taught from a language has the same reading decks as the course
taught from English (owner, 2026-12-25: "All english decks should be handled
by every language of instruction"). Each native language has its own file,
and the files share their passage and question ids:
`te-en-reading-adverbs`, `te-hi-reading-adverbs` and `te-bn-reading-adverbs`
are one deck, listed on the path once as `te-reading-adverbs`. A learner's
history of a question is kept under its one id.

**Identical in every file:** the `language` block, the header keys that say
where the deck goes (`genre`, `level`, `section`, `professional`, `hidden`,
`weave`), the passages and their order, and in each passage everything but its `title`:
`theme`, `source`, `level`, `creator`, the sentences, each glossary word with
its `modern`, `reading` and `ipa`, the question ids, answers and number of
options, and every `en` text (prompts, options, glossary meanings and notes).
A glossary entry has a note in every file or in none.

**Each file's own:** the header's `id`, `name`, `description`, `native`,
`tags`, `license`, `source` and review marks, each passage's `title`, and the
text in the native language.

A text keyed by language has `en`, and in a file whose `native` is not
English it also has that language: the `te-hi` file writes
`{ en: "...", hi: "..." }`. The validator compares each file with the English
one (else the first by native code), also when one file is validated alone,
and names both files, the passage and the field that differ.

### Passage fields

| Field | Required | Notes |
|---|---|---|
| `id` | yes | The language and a name, `bn-going-home`: unique in the deck among its passages and questions, and the same in every native language's file. Permanent. |
| `title` | yes | The passage's name, in the language the deck is taught from, as the deck's `name` is. |
| `sentences` | yes | A non-empty list of sentences, below. |
| `questions` | yes | 2 to 4 questions, below. |
| `source` | no | Where this passage comes from, shown with it on every screen of the drill and on the deck's page. Without one, the deck's `source` is shown. |
| `theme` | no | The theme whose words it uses, by its id in [`decks/themes.yaml`](#themes). |
| `glossary` | no | Older or unusual words in it, below. |

### Sentences

| Field | Required | Notes |
|---|---|---|
| `text` | yes | The sentence in the language learned, exactly as written. Quote it. |
| `reading` | yes, in a script that needs one | Its romanisation, written as [Deck-Building-Guide](Deck-Building-Guide) says. Shown when Latin-letter readings is on. |
| `ipa` | no | How it is said, in the IPA, without punctuation or slashes. |

**A passage's text is kept letter for letter.** Passages may quote a book,
so nothing in the app or the validator trims, normalises or corrects
`text`, a glossary's `word` or `modern`, or their readings: no Unicode
normalisation, and no straightening of ’ or ‘. Write the text exactly as
the source has it. The validator only warns of leading or trailing spaces,
which are kept.

### Questions

| Field | Required | Notes |
|---|---|---|
| `id` | yes | A card id of the language, `bn-0901` ([ADR-0018](ADR-0018-Card-Ids-Name-The-Language)): a question is a card, with the same id in every native language's file. **Never reuse or renumber**: it keys the question's review history. |
| `prompt` | yes | The question, or for true or false the statement, keyed by language code as a [fact's](#fact-fields) `text` is: `{ en: ..., hi: ... }`. `en` is required, and so is the file's native language. |
| `options` | no | 2 to 4 choices, each keyed by language like `prompt` and in exactly its languages. Leave it out for a true-or-false question. |
| `answer` | yes | The number of the right option, counting from 1. For a true-or-false question, `true` or `false`, unquoted. |

A question is shown in the best language the learner speaks that it is
written in, as facts are (#53), else in English. Its true and false are the
app's own words.

### Glossary

Older Bengali, in its sadhu and chalit forms, reads differently from the
language the decks teach. A glossary gives today's form of a passage's
older or unusual words. The drill opens it from Words, wherever the
passage's text shows.

| Field | Required | Notes |
|---|---|---|
| `word` | yes | The word exactly as the passage writes it. It must occur in the passage's sentences, character for character. |
| `modern` | yes | Today's standard colloquial form. |
| `reading` | yes, in a script that needs one | `modern` in the Latin alphabet, as in a sentence's `reading`. |
| `ipa` | no | `modern` in the IPA. |
| `meaning` | yes | What it means, keyed by language, with `en` and the file's native language. |
| `note` | no | More about it, keyed by language, with `en` and the file's native language: "older colloquial; the apostrophe marks a dropped ই". |

### Rules

- **On its language's path, after its theme.** A reading deck is an ordinary
  deck: it is listed on the Decks tab, and the path puts it in a unit after
  the theme decks its passages use, so that its new questions come once
  their words are taught. The validator warns of a passage whose theme's
  deck is in the same unit or a later one.
- **Words no deck teaches are warned of.** Validating a course's decks
  together, the validator lists each passage's words that no vocab or
  grammar deck of the course contains, its glossary's aside. This is a
  warning, not an error: a passage has inflected forms and names.
- **A file for each native language**, the same but for its titles and its
  text in the native language ([above](#one-file-for-each-native-language)).
  A question id written anywhere else, in another reading deck or a vocab
  deck, is refused.
- **The validator checks the rest:** ids unique and well formed, 2 to 4
  questions and options, an answer that is an option or true or false,
  `en` and the file's native language in every text keyed by language, a
  reading on every sentence in a
  script that needs one, and every glossary word in its passage.

---

## Themes

Vocabulary is taught along one shared path of themes, like the units of a
course ([ADR-0010](ADR-0010-Themes)). `decks/themes.yaml` lists them, in
order:

```yaml
schema: 1
kind: themes
themes:
  - { id: first-words, name: "First words" }
  - { id: market, name: "Market" }
```

A theme deck is an ordinary vocab deck with a `theme`, and its id is the
course plus the theme: `hi-en-market` is Hindi from English, Market. Every
language teaches the themes in the same order, with its own words. A course
need not have a deck for every theme: a theme a course has no deck for is
skipped in it, and a [path](#paths) says which themes a language teaches
and when.

- **Theme ids are permanent**, like card ids: decks name their theme by it.
- **One deck per theme per course.** The validator fails a second
  `hi-en` deck for `market`, and a `theme` that `themes.yaml` does not list.
- **New cards follow the path.** A course's theme decks are drilled in the
  file's order unless the learner picks a theme. Nothing is locked. A
  course with a [path](#paths) is ordered by that instead.
- **Phrases are not typed.** Mark a card of more than one word `pos: phrase`:
  a whole sentence is too hard to grade fairly when typed, so it is
  produced by putting its words in order instead (ADR-0024). Any card of
  three words or more is produced that way too.
- **Grammar decks are not themes.** A course's path places them beside the
  theme decks they go with.

## The IPA course

The IPA is taught like a language
([ADR-0041](ADR-0041-The-Ipa-Course)), as a core and layers in
`decks/ipa/`, and offered in the list of languages. Its language block is

```yaml
language: { code: "ipa", iso639_3: "zxx", name: "IPA", script: "ipa", typed: false, icon: "ə" }
```

- **Cards.** A card is a symbol: its `target` is the symbol (`ɒ`, `pʰ`,
  `ː`), its meaning says what it is. The ids are `ipa-0001` on, permanent
  like any other. The language has no `tts` tag and its cards no `reading`:
  it is not spoken, and its examples are said in their own languages.
- **Examples, by one rule.** Every symbol has at least two examples, one
  where a letter is said with the symbol's sound and one where the same
  letter is not (`sounds: false`, saying in its translation what it is said
  as instead), each with its `language`, in any language the app has, or
  another where the app's languages lack the sound. The card shows which is
  which. The sound is optional: an example in a language the phone has no
  voice for is shown without a speaker.
- **Tags.** Each card's tags are the languages that use the sound, by code,
  and `core` for the symbols every learner needs. The course is the whole
  chart, one entry in the list of languages; the tags are there for a learner
  to focus on the symbols of their languages. (A second course, "IPA: my
  languages", cut by these tags, was dropped on 2026-10-23, #735: its
  learners keep their progress, which is keyed by card.)
- **Order.** Symbols learners mix up are adjacent in a deck: ɒ and ɔ, ʈ and
  t̪, ɪ and i, ɾ and r.
- **Answers.** A card's production is chosen, never typed (`typed: false`).
- **The path** has no B1 plan: the IPA is no language taught to a level, so
  its `ipa-path.yaml` lists its decks in order, and the validator asks for
  no milestones on it.
- **A card's sounds.** Every card of every language that has an `ipa` has a
  button (labelled "The sounds of this word" for a screen reader, with the
  tooltip "Symbols"), which opens a recorded session of the
  IPA cards whose symbols occur in that `ipa`: a card's `target`, found in
  the word's transcription. So an IPA card's `target` is exactly the
  symbol as it is written in a transcription.

## The English Braille course

English Braille is taught like a language, as the IPA is
([ADR-0043](ADR-0043-English-Braille-Course)): Unified English Braille
(UEB) uncontracted, grade 1, as a core and layers in `decks/qbe/`. Its
language block is

```yaml
language: { code: "qbe", iso639_3: "eng", name: "English Braille", script: "braille", icon: "⠃" }
```

- **The code** `qbe` is in ISO 639's range for local use, `qaa`–`qtz`, so it
  is never a real language's. Its ids are `qbe-0001` on, permanent like any
  other.
- **Cards.** A card's `target` is the cell or cells in Unicode braille
  (U+2800–U+28FF): `⠃`, or `⠼⠁` for the digit 1. Its meaning is its print
  equivalent (`b`, `1`, "capital letter indicator"), and its note begins
  with its dots, "Dots 1-2", then says how it relates to cells learned
  before. There is no `reading`: beside the cell it would give the answer
  away. Every card is `modes: ["listening", "speaking"]`. A note that
  quotes a letter's cell gives its letter after it, `⠁ (a)`, as a word in a
  script takes its reading.
- **One cell, one card.** Where UEB gives one cell two uses, as ⠦ for the
  question mark and the opening quotation mark, it is one card whose
  meaning names both.
- **No voice, no `tts`.** Braille is read, not heard: listening is never
  drilled.
- **Answers are typed** on the app's own keyboard, which the `braille`
  script names: six dots in the Perkins layout, 1-2-3 down the left and
  4-5-6 down the right, "Enter cell", Space and Backspace. The language has
  no `typed: false`.
- **The path** has no B1 plan, as the IPA's has none: its units are the
  letters a to j, k to t (a to j with dot 3), u to z with w, the capital
  indicators, the numbers with the grade 1 indicator, and the punctuation.
  Grade 2's contractions follow as units (owner, 2026-10-20:
  "Uncontracted now, contractions later"; 2026-10-24: "Fold into the existing
  card"): the strong and lower groupsigns, the initial- and final-letter
  contractions and the 75 shortforms. A contraction that shares a cell with a
  letter or a punctuation mark is folded into that card's meaning. UEB has no
  contraction for to, into, by, com, dd, ble or o'clock, so none has a card. It is learned only when chosen,
  placed by nothing, and Complete once its path is written.
- **Its script guide**, `qbe-script.yaml` and its layers, shows the
  patterns: the numbered dots, the top row, dot 3, dots 3 and 6, mirror
  images, the indicators and the low punctuation.

## Paths

A language is taught along a curated path
([ADR-0013](ADR-0013-Course-Paths), [ADR-0036](ADR-0036-B1-Deck-Format)):
its decks in teaching order, in **units**. There is **one path per language
learnt**, shared by every native language it is taught from:
`decks/hi/hi-path.yaml` is Hindi's, for learners from English and from any
other language alike. It names each deck by its **core id**:

```yaml
schema: 1
kind: "path"
id: "hi-path"
language: "hi"
units:
  - ["hi-first-words", "hi-grammar-sentences", "*"]
  - ["hi-questions", "hi-grammar-questions", "*"]
  - ["hi-addressing", "hi-grammar-pronouns", "*"]
  - ["*"]
```

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `<language>-path`, and the filename stem. |
| `language` | yes | The code of the language learned, such as `hi`, the name of its folder. |
| `native` | **not allowed** | The path is every native language's. A path still written for one course, `<lang>-<native>-path.yaml` with `native`, is refused, with what to do. |
| `units` | yes | A non-empty list. Each unit is a non-empty list of core ids, which may end in the wildcard `"*"`, or a mapping (see [The B1 plan](#the-b1-plan)). |
| `alphabet` | no | The core ids of the decks that need the alphabet: the script, spelling and reading decks. Each must be on the path. A learner who learns the language without its alphabet is not taught them. |
| `regions` | no | The language's regions ([Regions](#regions)). |
| `genders` | no | The language's gender classes, such as `["m", "f"]`, or `[]` for a language without gender: what a noun's `gender` may be ([Gender](#gender)). |
| `levels` | no | The words per level, such as `{ A1: 120, A2: 60, B1: 80 }`, in place of the default sizes ([The sizes](#the-b1-plan), [ADR-0045](ADR-0045-Path-Level-Sizes)). |
| `achievement_sets` | no | The sets the Achievements count (#322): a list of `{ id, kind, decks }`, about 14 a course. `id` is `[a-z0-9-]+` and unique, `kind` is `word` (Pronouns, Family) or `grammar` (Past tense), and `decks` are core ids the path lists: the deck, its sentences deck and its reading deck. A set is mastered when every card of those decks has been known. A path without the key has no sets. The app holds each set's name in every interface language (`_setName` in `lib/features/achievements/achievement_texts.dart`), so take an `id` another path uses where it fits; one the app has no name for is shown as its words, in English. |
| `description` | no | Free text. |

**A deck's core id** is `<lang>-<name>`: a core's own id, a layer's core
(`te-en-home` is `te-home`), or a single-file deck's id without its native
(`hi-en-addressing` is `hi-addressing`). A deck split into a core and its
layers keeps its core id, so the path does not change when a deck is split.

**How a course reads its language's path.** For learners from a native
language `n`, each core id `<lang>-<name>` stands for the deck
`<lang>-<n>-<name>`: the layer merged with its core, or the single-file deck
of that id. A core id with no deck in `n` is taken from another language the
course may borrow from, else from English, and marked
([ADR-0064](ADR-0064-Explaining-Language-And-Borrowed-Decks)); where none has
it, it is skipped for that course, and a written unit left with no deck is
"Coming" for its learners, as a planned unit is: lessons and placement skip
it. `alphabet` maps the same way, and `"*"` takes the decks of `n` the path
does not list. A deck only one
native language needs, such as English learners' "sounds English lacks",
has a core id like any other, `te-sound-differences`; a Bengali course gives
its own deck for it, `te-bn-sound-differences`, or none.

**Which native language a learner is taught from** follows one rule
([ADR-0064](ADR-0064-Explaining-Language-And-Borrowed-Decks)): their own
choice for the course, else their usual language, else the best they read,
else English. When more than one of the languages they speak teaches a
language, the app asks, showing how many of the path's written units each one
teaches ("From English: 30 of 34 units"). They can change it in Settings
("Learn Telugu from"). A unit with no deck in the chosen language is taught
from another's, marked "in English". Progress is kept by card id, so changing
loses nothing the cores share, and
placement carries across: a deck whose core id was placed in another course
of the language, or whose unit was placed whole there, reads as placed.

- **A unit is what is taught together**: a theme deck and the grammar that
  goes with it, or a script. Today takes new cards from the first unit not
  yet finished and the one after it, mixing the two, and placement passes
  or places a unit whole (ADR-0013), so keep a unit to what a learner would
  take in together.
- **Every deck of the language is on its path, exactly once,** by its core
  id, in every course: a single-file deck and a layer of any native
  language alike. A core is on the path through its id. The validator fails
  a deck left out, an id listed twice, a course's deck id listed in place
  of its core id (`hi-en-market` for `hi-market`), and a core id with no
  core and no deck in any course. Adding a deck means adding its core id to
  the path, once; a second native language's deck for a core id already
  listed adds nothing.
- **One path per language,** and every language with a deck in `decks/`
  has one: the validator fails a language without, and a second path file
  of the language, such as a course's path left beside the new one. A new
  course of a language that has a path adds no path. A deck added in the app
  to a course with no path is taught in its course's theme order, and then
  its other decks.
- **The wildcard `"*"` takes decks the path does not list,** such as a deck
  a learner adds in the app ([ADR-0020](ADR-0020-Added-Decks)). Quote
  it: a bare `*` is YAML for an alias. It may only end a unit, and a unit
  of `"*"` alone may only be the last. A deck the path does not list goes
  at the bottom of the first unit ending in `"*"` that holds a theme deck
  of its theme, and otherwise into the unit of `"*"` alone, at the end of
  the course. So a unit ending in `"*"` needs a theme deck in some course,
  which the validator checks. Every path in the repository ends each unit that has a
  theme deck in `"*"`, and has a last unit of `"*"` alone.
- **Order is a teaching decision.** Grammar goes with the theme that first
  needs it, and a [reading deck](#reading-decks) in a unit after the themes
  it uses.
- **A course opens with words, not letters.** Its first units are a few
  words and basic sentences, the sounds the learner's language lacks and how
  the grammar differs from it, then five more themes; the script comes after
  those six themes, before the rest. Until the learner is past the script
  units, answers typed in Latin letters count in full (ADR-0022), and
  readings show beside the script. The sound and grammar units are typed
  too: their short sentences leave out `pos: phrase`. A letter
  that sounds exactly like another, such as Bengali ন and ণ, or whose
  sound a recogniser writes another way (ঋ is written রি), is drilled by
  reading and writing only (`modes: ["listening", "speaking"]`), since no
  ear and no recogniser can tell them apart; so is a mark that is not a
  sound of its own, written on a host letter (কং).
- **The move from course paths.** Until ADR-0036 a path was one course's,
  `hi-en-path.yaml`, with `native` and deck ids. The nine bundled paths
  were moved once: renamed `<lang>-path.yaml`, `native` taken out, and each
  deck id's native taken out (`hi-en-market` became `hi-market`). No deck,
  card id or deck id changed.

### The B1 plan

Every path is to carry a plan of the language up to B1, written once for
every native language and read by the app
([ADR-0036](ADR-0036-B1-Deck-Format)). The app shows from it how far a
course reaches ("18% of B1 · 12 of 30 grammar topics"), shows the units not
written yet as "Coming", and skips them in lessons.

```yaml
schema: 1
kind: "path"
id: "te-path"
language: "te"
regions:
  - { id: "telangana", name: { "en": "Telangana" } }
  - { id: "coastal-andhra", name: { "en": "Coastal Andhra" } }
  - { id: "rayalaseema", name: { "en": "Rayalaseema" } }
alphabet:
  - "te-script-vowels"
units:
  - decks: ["te-first-words", "te-grammar-sentences", "*"]
    words: 40
    grammar: ["sentences"]
  - decks: ["te-grammar-differences"]
    words: 0
  - decks: ["te-family", "te-grammar-be", "*"]
    words: 45
    grammar: ["be"]
  - ["te-script-vowels"]
  - decks: ["te-home", "te-grammar-case-endings", "*"]
    words: 45
    grammar: ["lo", "ki", "to", "nunci"]
    milestone: "A1"
  - decks: ["te-market", "*"]
    words: 60
    milestone: "A2"
  - planned:
      id: "te-health"
      theme: "health"
      words: 60
    listening_passages:
      - { id: "doctor-call", text: { "en": "Booking a doctor's appointment by phone" } }
    reading_passages:
      - { id: "clinic-notice", text: { "en": "A notice at the clinic" } }
  - planned: { id: "te-grammar-conditional", grammar: "conditional" }
    listening_passages:
      - { id: "rain-plans", text: { "en": "A friend's plans if it rains" } }
    reading_passages:
      - { id: "late-train", text: { "en": "A message: if the train is late" } }
    milestone: "B1"
  - ["te-registers"]
  - ["*"]
```

A unit is a list of core ids, as before, or a mapping:

| Field | Notes |
|---|---|
| `decks` | A written unit's core ids, as the list form, wildcard and all. |
| `planned` | A unit not written yet: `{ id, theme, words }` for a theme unit, `{ id, grammar, words? }` for a grammar unit. `id` is the core id its decks will have (`te-health`; each course's deck for it is then `te-en-health`, `te-bn-health`, …), which must not exist yet: no core of that id, and no deck `te-<native>-health` in any course. When the first of them is written, the unit turns into `decks` in the same change; courses with no deck for it in any language they borrow from see it as "Coming". |
| `words` | The unit's planned size in words, a whole number, 0 or more: a unit of grammar or reading decks gives 0, and so does a planned theme unit with no new roots. One size for every native language. On a planned unit, inside `planned` or beside it, not both. |
| `grammar` | The grammar topics it teaches, below: a list, or one as text. On a planned unit, inside `planned` or beside it, not both. |
| `milestone` | `"A1"`, `"A2"` or `"B1"`, on the unit where that level ends. A unit of `"*"` alone carries none. |
| `listening_passages`, `reading_passages` | The unit's listening and reading passages, each `{ id, text }`. **Both are required on every planned unit.** A written unit's passages are its [reading decks](#reading-decks), and it need not list them. |

**A passage** is named once, in the path, and described in each native
language:

| Field | Notes |
|---|---|
| `id` | `[a-z0-9-]+`, unique in the path across both lists. It names the passage for every native language: reword a description and the id stays. |
| `text` | The description, keyed by native language code as a facts file's texts are: `{ "en": "...", "bn": "..." }`. At least one; [Script in prose](#script-in-prose-always-with-its-reading) applies to each as written for its key's language. A native language a course of the language is taught from, with no text here, is warned of, once per passage: its learners see the passage without a description. |

So a Bengali course written after the English one adds `"bn":` beside
`"en":` on each passage, and nothing else in the path: its units, sizes and
milestones are already there.

- **A path has a B1 plan** when some unit is a mapping with `planned`,
  `words`, `grammar` or `milestone`. Then it has the three milestones, `A1`,
  `A2` and `B1`, each once and in that order. **A path needs one** once its
  language has a core file; every path will need one once every language
  has its plan.
- **Up to B1** is every unit before the one marked `B1`, and that one. Every
  unit up to B1 is a mapping with `words` or `grammar`, except two kinds
  that may stay lists and count nothing: a unit all of whose core ids are
  in `alphabet`, and the unit of `"*"` alone. A planned unit after the B1
  mark is an error: the units after it are written as before.
- **The shape of a unit** is checked: a list of core ids, or a mapping with
  `decks` or `planned`, not both and not neither; an unknown field; a
  `words` that is a boolean or text (`1_000` is text); `words` or `grammar`
  given both inside `planned` and beside it; a milestone twice; a passage
  id used twice in the path; a unit of `"*"` alone with a milestone or a
  plan. A listed id that is a course's deck id and not a core id, a listed
  core id that is no deck of the language (no core, and no deck
  `<lang>-<native>-<name>` in any course), and a planned id that already
  exists as a core, a layer or a single-file deck are errors.
- **A grammar topic** counts once toward the plan's figure, and is listed
  once up to B1. On a written unit, a topic must be taught by one of the
  unit's decks, and names one of:
  - **a rule** of a rules deck the unit lists, by the rule id's name: topic
    `ki` is `te-rule-ki`, so a table of four rules is four topics;
  - **a grammar deck** the unit lists, by its core id's name, if it is not a
    rules deck: topic `be` is `te-grammar-be` (today the single-file
    `te-en-grammar-be`). A grammar deck not yet turned into rules counts as
    one topic; once it is, its topics are its rules, and its own name is no
    topic unless a rule has it: `case-endings` next to `lo`, `ki`, `to` and
    `nunci` would count the table twice, and is an error.

  A planned unit's topic is any name, `[a-z0-9-]+`, checked once the unit is
  written.
- **Words are counted per course** from a unit's decks in that course, as
  distinct card ids written or listed by ref: the vocab cards that are not
  phrasebook cards, not `pos: phrase`, and are one word, or a noun, verb,
  adjective, adverb or pronoun of several. Alphabet decks, grammar and rules
  decks, reading decks and `"*"` count none. Each course's count is held to
  the unit's one size.
- **The B1 decks** of a course are its decks for the core ids the plan's
  units list, less the alphabet decks and reading decks. They are held to
  the B1 checks: every word covered by a word card or a
  [base](#base-words-bases), every word card with a [note](#notes) (a
  warning), every word of a rule's kind with its
  [row](#every-word-of-its-kind-has-its-row), and the
  [phrasebook](#the-phrasebook)'s size and place. A B1 deck still
  single-file is warned of: it is split into a core and its layers as the
  plan is written.
- **The sizes:** about 700 words for A1, 900 more for A2 and 1,200 more for
  B1, about 2,800 in all (owner, 2026-10-09; low confidence). The
  validator's info line gives each level's words, the grammar topics and the
  units planned. It warns of a level outside half to one and a half times
  its size, of planned words up to B1 outside 2,000–3,500, of a written unit
  with more words than it plans for learners from some native language
  (raise `words`), and of a planned theme not yet in `decks/themes.yaml`.
- **A path's own sizes:** `levels: { A1: 120, A2: 60, B1: 80 }` gives the
  words per level, A1 and then A2 and B1 each in addition, and replaces the
  sizes above for that path
  ([ADR-0045](ADR-0045-Path-Level-Sizes)). All three levels are given, each
  a whole number of 1 or more. The level warnings and the info line use
  them, and the planned words up to B1 are held to half to one and a half
  times their sum. The app counts toward that sum. A path without `levels`
  keeps the defaults. **Roots only:** a compound of several words is written
  `pos: "phrase"` and counts toward no level. A released app refuses a path
  with an unknown key, so a path first sets `levels` one release after the
  app that reads it.

### Regions

A language's regions are listed in its path, since they are the language's
and every native language shares them. The app asks a rater "Where you
speak Telugu", offering the regions and then Elsewhere, and a card's
[region note](#notes) names the regions it is about.

```yaml
regions:
  - id: "telangana"
    name: { "en": "Telangana" }
  - id: "coastal-andhra"
    name: { "en": "Coastal Andhra" }
  - id: "rayalaseema"
    name: { "en": "Rayalaseema" }
```

| Field | Notes |
|---|---|
| `id` | A region id: starts with a letter, `[a-z0-9-]+`, not one of YAML 1.1's boolean words, unique in the path, and not `elsewhere`, which the app keeps for its own answer. **Permanent, as a card id is:** a rater's answers and the cards' region notes name it. Rename a region's `name`, never its `id`; retire one only when nothing names it. |
| `name` | The region's name, keyed by language code as a facts text is: `en` required, any other beside it. The app shows the learner's (or rater's) language where given, else English. [Script in prose](#script-in-prose-always-with-its-reading) applies per key: a Telugu name under `"en"` gives its reading, తెలంగాణ (telaṅgāṇa). |

The list is in the order the app shows it. The app adds **Elsewhere** after
it, an interface string, never deck data, stored as `elsewhere`. A language
with no `regions` asks no region question.

The validator checks the list's shape, and that every region a note names
is a region of its language's path, given or on disk: a note naming one the
path does not list, or a language whose path lists none, is an error.

Telugu's regions are Telangana, Coastal Andhra and Rayalaseema (ids
`telangana`, `coastal-andhra`, `rayalaseema`), the three its dialects are
usually grouped by. Bengali's are its dialect groups ("By dialect group",
owner, 2026-10-09), each named with example districts so that a rater who
does not know the terms can still place themselves: Rāṛhī (`rarhi`, west
central: Kolkata, Nadia, Bardhaman), Vaṅgīya (`vangiya`, east: Dhaka,
Mymensingh, Barishal), Varendrī (`varendri`, north central: Rajshahi,
Malda, Dinajpur), Kāmarūpī (`kamrupi`, north: Rangpur, Cooch Behar,
Jalpaiguri), Mānbhūmī (`manbhumi`, west: Purulia, Bankura) and south-eastern
(`south-eastern`: Chittagong, Noakhali, Sylhet, Tripura). A native
reviewer checks both lists, and whether Sylheti and Chittagonian belong in
one group, before any rating names a region.

A region is used in two places: the rater's answer to "Where you speak
Telugu" in reviewer mode, kept with the rater's ratings by region id, and a
card's region note. Where a rater's regions differ by a band or more on an
offensive word, the difference becomes a region note
([Plan-Offensive-Words](Plan-Offensive-Words)).

## Writing a B1 course

The checklist for writing a course up to B1, deck by deck, in the order
below. Each step is one or more small commits that validate on their own:
run `python3 tools/validate_decks.py decks/` after every one, and fix every
error before moving on. Read the warnings; do not leave them unexplained.

**Before you start:**

- Read [Agentic-Coding](Agentic-Coding), [Plan-B1-Plans](Plan-B1-Plans) and
  [Plan-Words-Rules-Sentences](Plan-Words-Rules-Sentences), and this file through (its
  [Core and layer files](#core-and-layer-files) section replaces the removed
  `native-layers.md` plan).
- **Card ids are permanent.** Splitting, moving or converting a deck keeps
  every id it has. A new card takes
  `python3 tools/validate_decks.py --next-id <lang>`, and nothing else does.
- **Quote every text value and every text key** ([YAML values](#yaml-values)).
- **Every word of the script quoted in prose carries its ISO 15919 reading**
  ([Script in prose](#script-in-prose-always-with-its-reading)): in
  meanings, notes, labels, explanations, descriptions and passage
  descriptions. `python3 tools/transcribe.py <code> "<word>" <as typed>`
  writes the reading and the IPA.
- **Each deck is a core and its English layer**
  ([Core and layer files](#core-and-layer-files)): the phrasebook, theme,
  sound, script, number, rules and sentence decks alike. Reading decks stay
  single-file, and so do the files beside the decks (facts, number rules,
  romanisation, sounds, script guide, path).

**In this order:**

1. **The romanisation file**, `<lang>-romanisation.yaml`
   ([Romanisation files](#romanisation-files)). Every reading you write is
   checked against it, so settle it first. Where it exists, check it rather
   than rewrite it.
2. **The path's B1 plan**, in the language's path, `<lang>-path.yaml`
   ([The B1 plan](#the-b1-plan)), by core id, with the language's
   [regions](#regions). Write every unit up to B1 in teaching order: the
   written units as mappings with `words` and `grammar`, the rest as
   `planned` units with their listening and reading passages, each with an
   `id` and its English description, and the three milestones, about 700,
   1,600 and 2,800 words in. Take the themes
   and grammar of each level from the CEFR skeleton in `b1-plans.md`, and
   their order from [Plan-Language-Paths-Scheme](Plan-Language-Paths-Scheme) for the language's
   family. The first unit holds the phrasebook. The plan comes before the
   first core: once the language has one, the path must have its plan. A
   new theme goes into `decks/themes.yaml` in a small change of its own,
   agreed with whoever is writing the other courses, since every course
   shares the file and theme ids are permanent.
3. **Split the existing decks** the plan lists into a core and an English
   layer ([Splitting a deck](#splitting-a-deck)), one deck per commit, each
   old file deleted in the same commit. Do not commit `decks/index.json`: a
   workflow writes it after the merge. Nothing is added to `pubspec.yaml`
   ([ADR-0037](ADR-0037-Decks-Download-From-Main)). Give each word its `pos`
   as you go (a pronoun is `pronoun`): rules decks select their rows by it.
4. **The sounds file and the script guide**, `<lang>-sounds.yaml` and
   `<lang>-script.yaml` ([Sounds files](#sounds-files),
   [Script guides](#script-guides)): every contrast of sounds the language
   has and English lacks, with its pairs, and every feature of the script a
   learner from English misses. Check them where they exist.
5. **The phrasebook**, the core `<lang>-phrasebook` and its layer
   `<lang>-en-phrasebook` ([The phrasebook](#the-phrasebook)): 15 to 25
   survival phrases, `pos: "phrase"` and `phrasebook: true`, listed in the
   first unit. Every word of each has a `bases` entry: by `ref` where a
   word card teaches it, else written in full, and turned into a `ref`
   when its word card is written. A phrase moved out of `first-words` keeps
   its id.
6. **Sounds and minimal pairs**, the sound-differences deck and its layer:
   pairs of everyday words that differ in one contrast of the sounds file,
   each card tagged with the contrast's `id`. Each word of a pair has a
   `pair` note naming the other ([Notes](#notes)), and both are taught in
   the course: in this deck, or in a theme deck by `ref`.
7. **Then each unit, in the path's order,** and within it:
   1. **Its theme's words**, the theme core `<lang>-<theme>` and its layer
      `<lang>-en-<theme>`: single words first, each with
      - its `reading` and `ipa`, and a `pos`;
      - **one or more typed notes** (`behaviour`, `usage`, `culture`,
        `note`, `pair`): their words and readings in the core, their texts
        in the layer. A culture note names its `source`, and the file that
        holds it is tagged `unreviewed`;
      - **`wiktionary: true` in the layer** only where you have seen
        en.wiktionary's page for the target, with a section for the
        language ([The Wiktionary link](#the-wiktionary-link));
      - **a `picture`** only from `tools/data/picture-mapping.json`: an
        emoji whose `kept` meaning is the card's meaning, never one of its
        `dropped` matches, and only for a concrete word. Its image must be in
        `assets/pictures/`, or the validator fails;
        `python3 tools/pictures.py path/to/noto-emoji` copies it there. A
        card that has a picture keeps it;
      - **a `pair` note** where a word of the course sounds almost the same
        (a short or a long vowel, the tongue on the teeth or curled back,
        a single or a double consonant), naming the partner, which must be
        taught in the course; the partner gets the note naming this word;
      - **`bases`** on every inflected or derived word, in the target and
        in each example, and a note on each card whose base changes its
        stem ([Base words](#base-words-bases)).
   2. **Its rules**, a rules core `<lang>-grammar-<topic>` and its layer
      ([Rules decks](#rules-decks)): word forms first (a noun's plural,
      oblique stem, case endings and postpositions; pronouns and their
      forms; a verb's person and tense endings), then conjunctions. **Every
      form is listed for every word,** and every word of the table's kind
      that a B1 deck teaches has its row: the words of this unit and of
      every earlier one. A word added later adds its row to every table of
      its kind in the same change; only a word the rule does not apply to,
      such as an indeclinable loanword, goes in `applies_to.except`
      instead. Each rule's explanation quotes its words
      through `{1}`, `{2}`. The unit's `grammar` lists the rules' names. A
      grammar deck turned into rules keeps its cell ids: the core's id is
      the old id without `en`, each row's `key` is the old entry's key, and
      the slots keep their order. An old grammar deck of fixed phrases
      becomes words, a rules deck and sentences instead.
   3. **Its sentences**, a core `<lang>-<theme>-sentences` and its layer,
      with no `theme`, since a course has one deck per theme: sentences
      built from the words and rules taught so far, `pos: "phrase"`, each
      with `rules` naming every rule it uses
      ([Sentences and their rules](#sentences-and-their-rules-rules)), and
      `bases` for every word that is not a word card's target. An old
      deck's sentences move here with their ids.
   4. **Its passages**, when the unit has any: a
      [reading deck](#reading-decks) `<lang>-en-reading-<name>`,
      single-file, in a unit after the themes its words come from, its
      questions' ids from `--next-id`, every prompt in English (and in
      Bengali and Hindi where you can). It is also the unit's listening
      passage: a reading question is heard in `listening`, its text hidden
      until it is answered, so a passage written to be heard, a
      conversation or an announcement, is a reading deck too. Use the
      words the course teaches: the validator lists those it does not. A
      reading deck that needs the script is listed in `alphabet`; a unit of
      reading decks that are not gives `words: 0`.

   5. **Flag the facet you doubt.** Before finishing the unit, append a row
      to `docs/review-queue/<lang>.md` in the decks repository ([the sidecar's
      README](https://github.com/aaronified/fluenough-decks/blob/main/docs/review-queue/README.md))
      for each facet of a card you are unsure of, in the same commit as the
      unit, under the header
      `| card id | unit | facet | concern (optional) | raised by | date |`.
      The facet is one of `word`, `reading`, `ipa`, `meaning`, `example`,
      `note`, `unit`, `offence`, `audio`, and the card must have it; one row
      per card and facet. **Write no question:** the app asks "Is the <facet>
      on this card correct?" itself. The optional concern is one plain
      statement of at most 140 characters, with no `?` and no other card id.
      Use the card's real id and never invent one. A doubt about a unit or the
      course is not a row: put it in the unit's notes or an issue. **Never put
      a flag in the deck YAML**: released apps reject unknown card keys. CI
      runs `tools/check_review_queue.py` on the rows. (Owner, 2026-11-06,
      asked "Questions for a bilingual reviewer: will these be in the decks?
      and asked to the reviewer when they review?", answered "go B": one
      sidecar list per language, nothing shipped to learners. Owner,
      2026-11-22: "Yes, go with option A and add the checker. Also, the
      questions should be more about is this facet on this card correct? Yes /
      options + free text. Do not try to invent questions from the free text
      fields. That is inviting disaster.") This is the per-unit counterpart of
      the build-deck skill's step 7a.

   When a planned unit's deck is written, the unit's `planned` becomes
   `decks` in the same change, and its `words` is checked against what it
   now counts.
8. **Numbers**, in their place on the path: the `numbers-1-20` and
   `numbers-big` decks and their layers, then `<lang>-numbers.yaml`
   ([Number rules](#number-rules)), which may spell only with the words
   those decks teach.
9. **Script decks**, in their place on the path: the letters, vowel signs,
   conjuncts and script reading decks, each listed in `alphabet`, split like
   the rest. A letter that sounds exactly like another is drilled by reading
   and writing only ([Paths](#paths)). The B1 checks pass them
   by.
10. **The facts file**, `<lang>-facts.yaml` ([Facts files](#facts-files)):
    at least 30 facts without a `contrast`, each in English, Bengali and
    Hindi, with a `source` for anything a reader could doubt, and every word
    they quote carrying its reading in each language's text.
11. **Last, across the course:**
    - every pair note's partner taught in the course, and every pair noted
      on both of its words;
    - every word card with a note, and every word of every text covered by
      a word card or a base: the validator lists what is missing;
    - each unit's `words` at least what it counts, and the levels near 700,
      900 and 1,200 words;
    - every deck on the path once, and every split deck's old file gone;
    - CI's "Validate decks" and `flutter test`, which parses every deck the
      index lists, green (never run locally, CLAUDE.md);
    - the work reviewed once, as [Agentic-Coding](Agentic-Coding) says: one
      review per change, and no extra verification passes. A contributor's
      pull request is reviewed in the pull request
      ([CONTRIBUTING.md](Contributing#pull-requests)).

## How the app gets decks: `index.json`

The app bundles no deck. It downloads each language's files from `main` of
[aaronified/fluenough-decks](https://github.com/aaronified/fluenough-decks), on
`raw.githubusercontent.com`, the first time a learner chooses the language, and
checks for changes at most once a day after that
([ADR-0037](ADR-0037-Decks-Download-From-Main),
[ADR-0065](ADR-0065-Decks-Download-From-Their-Own-Repository)). Releases 0.9.0
to 0.20.0 read the `decks-live` branch of the code repository instead, a
read-only mirror of the same files until 2027-03-31, then frozen and never
deleted ([The mirror](Plan-Decks-Repo-Split#the-mirror)). What the app
downloads is listed in `decks/index.json`:

- **Every language** in `decks/`, except those in `HIDDEN` in
  `tools/deck_index.py` (none now): its name, own name, icon and
  script, whether it has script decks, the native languages it is taught
  from, its path's order, and each unit's planned words and the words its
  decks have, per native language.
- **Every file** of the language: its path, size, SHA-256, `schema` and
  `kind`, and for a deck its native language and the core id its path
  lists it by. A core is marked `"part": "core"`, and a file holding
  [proposals](#proposals-proposed) says how many, `"proposed": 2`.
  `content_sha256` is the SHA-256 of the file with its proposals taken
  out, and its cards' [`checked_by`](#who-checked-it-checked_by),
  `verified` and [`facet_checks`](#facet-checks-facet_checks) too: a
  learner's phone is offered an update only when that changes, and a phone
  in reviewer mode when `sha256` does (#444, #449). A deck's `tags` are
  not taken out, so a deck becoming `reviewed` is an update. Every
  download is still checked against `size` and `sha256`.
- **`script_guides`**: the [guides of a language's other
  scripts](#one-guide-per-script) and their layers, each listed as a file is.
  They are kept out of `files` because the released app (0.5.1) rejects a
  script guide whose id is not `<lang>-script`; the app that knows
  `script_guides` downloads them with the language's other files, and the
  language's `size` counts them.
- **`media`**: every [recording](#a-cards-own-recording-audio) and
  [image](#a-cards-own-image-image) in the language's folders, with its
  path, size, SHA-256 and `kind`, `"audio"` or `"image"`.
  They are listed apart from `files`, so that an app too old to read them
  passes them by, and the language's `size` counts them. They download
  after the decks, and are checked against their hash alone.
- **`fonts`**: the font of each script the language's decks are shown in,
  for scripts that phones often draw wrongly or lack
  ([ADR-0042](ADR-0042-Script-Fonts-Download-Per-Course)): `path`,
  `size`, `sha256`, `script` and `family`. A language's scripts are the one
  its language block names, then the others `assets/languages.yaml` lists
  for it, so that Hindustani lists Devanagari and Perso-Arabic. The files
  are one OFL-licensed Noto font per script, with its `OFL.txt`, in
  `decks/fonts/<script>/`; `FONTS` in `tools/deck_index.py` says which.
  Never put a font in `files` or `media`: the released app reads those, and
  passes `fonts` by. The language's `size` does not count them. A font
  shared by courses in one script is one file, listed by each and
  downloaded once. No font is over 2 MB; Chinese, Japanese and Korean have
  none, as phones have them. The `.ttf` files are marked binary in
  `.gitattributes`: the line-ending rule for `decks/` would change bytes
  and break the hash.
- **`resources`**: the language's [resources file](#resources-files), if it
  has one: `path`, `size`, `sha256`, `schema` and `kind`, `"resources"`. It
  is listed apart from `files`, so that an app too old to read it passes it
  by, and the language's `size` does not count it. The app fetches it alone.
- **`bundled`**: `decks/themes.yaml`, the copy that ships inside the app, for
  an app that does not know `shared` (kept for old apps).
- **`shared`**: the deck-owned files that belong to no one language and
  change with the decks (owner, 2026-11-11), today `decks/themes.yaml`: each
  `path`, `size`, `sha256`, `content_sha256`, `schema`, `kind` and, when
  `decks/min_app.json` gates it, `min_app`. The app downloads them with the
  decks update, checks size, hash, schema, `min_app` and that it parses, keeps
  them on the phone and reads them before its bundled copy (the fallback for an
  offline first start). `SHARED` in `tools/deck_index.py` names them
  ([Plan-Deck-Owned-Data](Plan-Deck-Owned-Data)). Two kinds were added for
  the sentence cloze ([Plan-Sentence-Building](Plan-Sentence-Building)), each
  with `min_app` 0.15.0 so an older app never downloads them:
  `decks/sentence-bank-<code>.yaml` (`kind: "sentence-bank"`) and a course's
  `decks/<code>/<code>-sentence-answers.yaml` (`kind: "sentence-answers"`),
  both `schema: 1`. The answers file is listed here, never under the
  language's `files`.

**You do not write the index.** A workflow of the decks repository
(`deck-index.yml`) runs `python3 tools/deck_index.py` after each merge to its
`main` that touches `decks/` and commits the result (owner, 2026-10-23), so a
pull request is not failed
for a stale index: the validate job and the tools' test that validates the real decks set `FLUENOUGH_SKIP_INDEX_CHECK`. The validator still checks it when run locally. A phone
checks each file against its hash and refuses one that does not match.

What a learner downloads for a language: its own files (path, facts,
romanisation, sounds, number rules, script guide), its cores, and its decks
and layers for the native languages they speak, or its English ones where
it has none in theirs. They can start once the first five decks of its path
are in; the rest follow. A file of a `schema` newer than the app reads is
skipped until the app is updated.

So that an update never costs a learner anything:

- **Card ids are permanent** (AGENTS.md, rule 1): progress is keyed by card
  id, so a changed deck keeps every card's history.
- **Deleting a deck does not delete it from phones.** A file the index no
  longer lists stays on the phone, unless a new file takes its place: a
  deck split into a core and its layer replaces its single file, and a new
  path replaces the language's old one. To retire cards, delete them from
  the deck, which the update then carries.
- **Every file must parse.** A phone checks each downloaded file as it reads
  it, and keeps none of a language's update if any file fails.

## Proposals: `proposed`

A change a reviewer proposed to one field of a card, waiting for other
reviewers to agree ([ADR-0038](ADR-0038-Review-Proposals)). **The review
bot writes and removes them; nobody writes one by hand.** Learners never see
them: only reviewer mode shows a card's proposals, with Accept, Edit and
Reject.

```yaml
  - id: "te-0986"
    target: "కుక్క"
    reading: "kukka"
    proposed:
      - { id: "3f9c0a1b2d", field: "reading", now: "kukka", text: "kukkā", by: "FL-7K3M-Q9TD-6", date: "2026-10-09", why: "The final vowel is long here.", accepted: ["FL-0000-0000-0"] }
```

A proposal sits on the card, in the file that holds the field: a core's
card for its `target`, `reading`, `ipa` or plain-text `notes`; a layer's
entry for its `native`; a single-file card, or a ref, for any it gives.
Each is one line:

| Field | Notes |
|---|---|
| `id` | Ten hex digits: the start of the SHA-256 of the card id, `field`, `now`, `text` and `by`, joined by U+001F. The validator checks it, so a proposal is never edited, only removed. |
| `field` | `target`, `reading`, `ipa`, `native`, `notes`, `bases`, `alt_target`, `gender`, `register`, `hears`, `warning`, `alt_native_add` or `not_synonyms_add`, as the entry may give it. A note is proposed only where `notes` is plain text. |
| `now` | The field's text when the reviewer proposed the change, `""` if the card had none. |
| `text` | The new text. Not checked as deck content until it is applied. |
| `by` | The proposer's rater code, `FL-XXXX-XXXX-C`. |
| `date` | `"YYYY-MM-DD"`, quoted: the day of the review. |
| `why` | Optional: the reviewer's reason. |
| `with` | Optional: the `id` of the change to the card's `target` this one came with (#476). |
| `accepted` | Optional: the rater codes that accepted it verbatim, none of them the proposer's. |

**Base words and alternatives (#476).** A proposal on `bases` adds, changes
or removes one base: its `now` and `text` are the base before and after,
each one line of JSON, `{"word": "শুভ", "base": "শুভ", "reading": "śubho",
"meaning": "auspicious; good"}` or `{"word": "সকাল", "ref": "bn-0318"}`,
and `""` for none (an added base has no `now`, a removed one no `text`).
It sits where the base's meaning is: a layer's entry for a core's card, the
card itself otherwise. Applied, the bot rewrites the base's one line in
the core's `bases` and its meaning's line in the layer; a base removed, or
now given by ref, loses its meaning in every layer of the core. An added
base whose form is the word of another card of the language becomes a
`ref` to it, unless the reviewer unlinked it. A proposal on `alt_target`
has the list before and after as JSON, `["শুভ সকাল!"]`, `"[]"` for none.

**Gender, register, `hears` and the warning (#508; owner, 2026-10-30:
"Scalars + warning").** The card's own one-value fields are proposed like a
reading, on a card written in full: a core's card or a single-file deck's,
never a ref or a layer's entry, and `warning` on a core's card only. The
review bot writes only a value the field may have, as above: `gender` one of
its language's `genders`, `register` one of the five, `hears` `form`, and
`warning` the `id` of one of the card's own `pair`, `homograph` or
`lookalike` notes, `"senses"` when the card has `senses`, or `"none"`. The
validator checks the `text` of a proposal on `register` or `hears`; the bot
checks a gender against the path and a warning against the card's notes
when it proposes and again when it applies, and a value that fails is left
for the owner, never written. The bot never removes a field, so a
proposal's `text` is never empty. A suggestion on a list item, a fact, or a
flag is not proposed at all.

**An answer or a refused synonym (ADR-0050, #924; owner, 2026-10-30).** A
proposal on `alt_native_add` or `not_synonyms_add` adds one item to the
card's `alt_native` or `not_synonyms`, on its native side only: a
single-file card, a ref or a layer's entry, never a core's card. Its `now`
is always `""` (nothing is replaced) and its `text` is the one item, so two
proposals to the same list do not outdate each other. The validator checks
the shape: `alt_native_add` is one answer with no `;`; `not_synonyms_add` is
in comparison form (lower case, no leading `to`, no punctuation, as the
review bot makes it from what the reviewer typed) and on English meanings.
When an agreement is applied the bot appends `text` to the list, writing the
list on one line, and closes the other proposals of the same item; a
proposal of another item waits for the next run, since two agreements on one
line cannot both merge. It is outdated once the list has the item. The bot
refuses, and leaves for the owner, a `not_synonyms_add` that CI would
reject: a word that is one of the card's own answers, one in no set of
`assets/synonyms/en.yaml` with another of the card's answers (it would block
nothing), or one whose set another card escapes already. A list written over
several lines is left for the owner too. `tools/synonym_candidates.py`
prints the pairs of a card's answer and an extra one that several cards
share, counting `alt_native` and waiting proposals, for the owner to take
through the seeding workflow; a reviewer never edits the sets file.

**A new word for a card (#476).** A change to `target` sent with changes to
the same card's bases, alternatives, notes, reading or IPA makes those
proposals carry `with:` its id. They are never applied on their own: when
the word is agreed, one PR applies it and them, so the card is never
half-changed. The card's `id` never changes. A proposal whose `with` names
a proposal that is gone is outdated.

Once a reviewer other than the proposer has accepted a proposal (the review
quorum, `REVIEW_QUORUM` in `tools/review_quorum.py`, less the proposer's own
review), the bot writes `text` into the field and removes the proposal and
every other proposal on that field of the card. A proposal whose field no
longer says `now` is outdated: the validator notes it in an `info` line,
the app does not show it, and the bot removes it. To overrule a proposal,
delete its line, or change the field.

## Who checked it: `checked_by`

The rater codes of the reviewers who signed a card off: who marked it
"Looks right" in a review they sent ([ADR-0038](ADR-0038-Review-Proposals),
amended for #449). **The review bot writes it; nobody writes one by hand.**
The app shows "Checked by 2 speakers" on the card, and thanks a reviewer
whose code a deck lists.

```yaml
  - id: "te-0986"
    target: "కుక్క"
    reading: "kukka"
    checked_by: ["FL-7K3M-Q9TD-6", "FL-0000-0000-0"]
  - { id: "te-0987", target: "పిల్లి", reading: "pilli", checked_by: ["FL-7K3M-Q9TD-6"] }
```

- **One line.** On a card written as a block, `checked_by` is a line of its
  own, among the card's fields, before any `proposed`; on a card written on
  one line in flow style, the bot adds `, checked_by: [...]` before its
  closing brace. Each sign-off rewrites that one line, adding the code at
  the end, and a code is never listed twice.
- **Where.** On the entry in the file of the deck that was reviewed. A
  reviewer of a merged deck checked the word and the meaning, so the bot
  writes the code on the layer's entry and on the core's card. The merged
  deck's card is checked by the codes its layer's entry lists; for a card
  the layer gives nothing for, a core ref that takes its meaning from
  another deck, by the core's.
- **The validator** checks that it is a non-empty list of rater codes,
  `FL-XXXX-XXXX-C`, each written as the app writes it, none twice, and
  that it is where the bot puts it: a line of its own, or last in a card
  written on one line, `checked_by: [...] }`. In the middle of a flow card,
  or a flow card wrapped over lines, it is an error, because
  `content_sha256` could not leave it out.
- **No update for it.** `content_sha256` in `index.json` leaves it out, so a
  learner is not offered a deck update when only a sign-off changed.
- **The deck's tag.** Once every facet of every card entry of a deck file
  has the review quorum, the bot tags the file `reviewed` in place of
  `unreviewed` (adding a `tags` line before `cards:` where it had none).
  This replaces "every card entry lists a code" (ADR-0058, decision 12; W9).
  A facet is a detail of the card checked on its own (word, reading, IPA,
  meaning, example, note, unit placement, offence rating, audio); the
  entry owns the facets whose text it holds, so a core's card owns the
  word and the reading, its layer's entry the meaning. A facet has the
  quorum when the distinct rater codes that checked it reach the number in
  `tools/review_quorum.py` (`REVIEW_QUORUM`), each code counting by its
  latest answer, and none of them a flag. A code in the `checked_by` of a legacy entry counts
  once as "right" on every facet the entry owns, so a deck whose cards
  were all signed off by that many codes is tagged as before, and a card
  with no facet data stays valid. An entry that owns no facet asks nothing (a looser rule than "every entry lists a code"). The number is never shown to anyone. A core
  and its layer are tagged each on its own, and the merged deck reads as
  reviewed only once both are ([What the merged deck is](#what-the-merged-deck-is)):
  a core shared by several layers is reviewed once all its cards are
  checked, from any of them. A grammar or rules deck, which has no card
  entries, is left to the owner. Learners see this change, so it is an
  update.

To take a sign-off back, delete the code, or the line.

## Settled points: `verified`

The data points of a card that reviewers have settled as right, so that the
app's daily questions stop asking about them and the question generator
skips them (#519, owner, 2026-10-30: "a `verified` field on cards").
**The review bot writes it; nobody writes one by hand.**

```yaml
  - id: "te-0986"
    target: "కుక్క"
    reading: "kukka"
    verified: ["meaning", "example:0f3a9c21", "sound"]
  - { id: "te-0987", target: "పిల్లి", reading: "pilli", verified: ["meaning"] }
```

- **The shape.** A non-empty list of text, each a data point named as the
  daily questions name it: `meaning`; `example:` and the 8 hex digits of
  the example's hash (`pointHash` of its target text, as
  `lib/core/review/review_question.dart` has it); `confusable:` and the
  confusable's `id`; `sound`. Nothing else is recorded: not who agreed
  (that stays in `review-answers/`) and not a count. A point is listed once
  two reviewers (`REVIEW_QUORUM` in `tools/review_quorum.py`) have answered
  Yes. A point settled "no" or closed after a disagreement is never listed.
- **Where.** On every entry that holds the card itself (a single file's
  card, a core's card, a layer's own card), as one line like `checked_by`'s:
  its own line on a block card, last before the closing brace on a flow
  card. A layer's translation of a core card does not carry it: the merged
  deck lists the points of the core's card and of the layer's entry
  together, each once.
- **The app** reads it and does not ask about a listed point again; a card
  with a point not listed is asked about that point as before.
- **The validator** allows it where `checked_by` is allowed (a single file,
  a core, a layer), checks that it is a non-empty list of points of the
  shapes above, none twice, and that it is written where the bot writes
  it, as for `checked_by`.
- **No update for it.** `content_sha256` in `index.json` leaves it out, with
  `checked_by`, so a learner is not offered a deck update when only a
  settled point changed.
- **A release after the app.** A released app rejects a card key it does not
  know (v0.6.8 does), and a phone keeps the decks it has rather than take a
  batch with a file that fails ([ADR-0038](ADR-0038-Review-Proposals), ADR-0037). So the bot writes
  `verified` only once an app that reads it is released: the constant
  `WRITE_VERIFIED` in `tools/question_answers.py` is `False` until then, and
  the answers are only tallied in `review-answers/<language>.json`. The
  owner sets it to `True` in the release after the one that reads the field.

## Facet checks: `facet_checks`

What other reviewers said about each facet of a card, so that the app's
flagged queue and second-speaker views read real data (ADR-0058, work
package W9). **The review bot writes it; nobody writes one by hand.** This
format is the builder's proposal for the owner to confirm; it is the most
minimal additive shape: one key on the card's entry, nothing changed in
`checked_by`.

```yaml
  - id: "te-0986"
    target: "కుక్క"
    reading: "kukka"
    checked_by: ["FL-7K3M-Q9TD-6"]
    facet_checks: {"reading": {"by": ["FL-7K3M-Q9TD-6", "FL-0000-0000-0"]}, "word": {"flags": [{"by": "FL-0000-0000-0", "tags": ["spelling_wrong"], "fix": "కుక్క"}]}}
  - { id: "te-0987", target: "పిల్లి", reading: "pilli", facet_checks: {"reading": {"by": ["FL-7K3M-Q9TD-6"]}} }
```

- **The shape.** A non-empty mapping from a facet name (`word`, `reading`,
  `ipa`, `meaning`, `example`, `note`, `unit`, `offence`, `audio`) to
  `{"by": [...], "flags": [...]}`, with at least one of the two. `by` lists
  the rater codes whose latest answer to the facet is "right". `flags`
  lists the others' latest answers, each `{"by": code, "tags": [...],
  "fix": text}`: the pointer tags (`meaning_wrong`, `reading_wrong`,
  `ipa_wrong`, `spelling_wrong`, `unnatural_or_rare`, `wrong_register`,
  `offensive`, `example_wrong`, `note_wrong`, `wrong_unit`, `audio_wrong`),
  each on a facet it may be put on, and the replacement text when the
  reviewer gave one, only on a text facet (word, reading, IPA, meaning,
  example, note; a fix sent on another facet is dropped when the answer is
  read). A rater appears once on a facet, in `by` or in `flags`: a
  reviewer who changes their answer moves from one to the other. Rater codes
  only, never an address (Plan-Review-Staging). No count and no tier.
- **One line.** As `checked_by`: a line of its own among a block card's
  fields, before any `proposed`; last before the closing brace of a card
  written on one line in flow style (`, facet_checks: {...} }`), with
  `checked_by` and `verified` before or after it in either order. It is
  written as JSON, which is YAML, with every text in quotes.
- **Where.** On the entry that holds the facet's text: a core's or single
  file's card owns the word, reading, IPA, audio, its place in a unit and
  an offence rating; a layer's entry the meaning; an example or a note on
  every entry that has one. A card the merged deck gets from a core and a
  layer has the answers of both, per facet.
- **One source of truth.** An entry that carries `facet_checks` is read from
  it alone. Its `checked_by` is then only a mirror the bot keeps: the codes
  right on every facet the entry owns, for the apps and tools that only know
  `checked_by` (the "Checked by" line, `tools/review_queue.py`). The facet
  status never counts it a second time. An entry with no `facet_checks` is
  legacy: each code of its `checked_by` is right on every facet it owns, as
  before, and the old data stays valid. The first time the bot writes
  `facet_checks` on an entry it writes the entry's `checked_by` codes out as
  `by` on every facet it owns, so nobody's sign-off is lost. A card-level
  "Looks right" on an entry that carries it is that rater's latest answer,
  right on every facet it owns, in place of any flag of theirs. When a rater who
  signed a card off flags a facet, their code leaves `checked_by` (and the line
  goes when it is empty). Because `checked_by` is a mirror, a card has either
  both or `facet_checks` alone, never a code in `checked_by` that is not right
  everywhere.
- **What it means for the status of a facet.** The app and the tools read a
  facet's checks from `facet_checks` where the entry carries it, else (a
  legacy entry) from `checked_by`: each code of `by` is "right", each flag a
  flag, one answer a rater, the latest. In the app, a facet that is published
  is read from `facet_checks` alone and one that is not from `checked_by`.
  Any flag makes the facet unsettled (a flag with no fix is *flagged*, a flag
  beside a "right" is *contested*, flags that agree on one fix after Unicode
  NFC and white space are *agreed fix*, flags on different fixes are
  *contested*); otherwise it is settled at the quorum. A flagged or contested
  facet is not reviewed. The cases both implementations must agree on are in
  `test/support/facet_status_cases.json`, read by the Dart and the Python tests.
- **Fixes are proposals.** A fix sent with a flag becomes a [proposal](#proposals-proposed)
  on the facet's field (word is `target`, meaning `native`, note `notes`,
  reading and IPA as named), and a later flag with the same fix after
  normalisation is that proposal's acceptance, so it is applied by the rules
  of ADR-0038, and not while the facet is contested. When a fix is applied the
  facet's answers (they were to the old text) are taken out and the new text is
  checked afresh: on an entry with `facet_checks` the facet is removed from it
  (and its `checked_by` mirror follows, nobody being right everywhere any
  more); a legacy entry has its `checked_by` codes written out first, so the
  other facets keep them (while the bot writes the key), and while it does not,
  loses its `checked_by` altogether. An answer whose receipt hash is not the hash of the text the
  card says now is left out as stale.
- **The validator** allows it where `checked_by` is allowed, and checks the
  shape above: known facets, rater codes written as the app writes them,
  tags that belong on the facet, a fix only on a text facet, no rater twice
  on a facet, and where the bot writes it.
- **No update for it.** `content_sha256` in `index.json` leaves it out, with
  `checked_by`, so a learner is not offered a deck update when only an answer
  changed.
- **A release after the app.** As `verified`: a released app rejects a card
  key it does not know. The bot writes `facet_checks` only once an app that
  reads it is released: the constant `WRITE_FACET_CHECKS` in
  `tools/proposals.py` is `False` until then, and the bot still reads
  facet answers (stale ones dropped, fixes become proposals, a card right on
  every facet is signed off in `checked_by`). The owner sets it to `True` in
  the release after the one that reads the key, gated with `min_app` (W10),
  and never before the app that reads the key has shipped. **Risk while it is
  off:** a flag with no fix and a partial set of right answers are only
  logged and lost, so a flag cannot yet make a facet unsettled.

## Adding your own deck

A learner's own deck is **one file**: the target and the native text
together, with no core and layer split, and no rules deck (owner, 2026-10-12,
#495: "For custom decks, we need to keep it as simple as possible. So, no
split."). Any deck the app can read in that form can be added, a vocab deck,
a grammar deck or a reading deck. A custom deck lives only in the app's data
on the phone and in its backups; **nothing is sent anywhere**. Sending a deck
to the project was retired (owner, 2026-11-06, #1017: "File to file. Offline
sharing. Nothing to build.").

Settings, Your decks, Get a template saves the template
([`assets/deck-template.yaml`](https://github.com/aaronified/fluenough/blob/main/assets/deck-template.yaml)).
The app refuses a file that is not a deck or does not parse (its file, line
and message are shown), the id of a deck that comes with the app, and a card
id another deck has: write `<language>-my-NNNN`, which no deck in the
repository uses, and list a word another deck has by `ref`. The same file
again replaces the deck with that id.

The **sample deck pack**, `fluenough-sample-decks.zip`, is attached to every
[release](https://github.com/aaronified/fluenough/releases/latest/download/fluenough-sample-decks.zip):
one deck of every kind the fixtures cover (`test/fixtures/deck-kinds`, the
made-up language `zz`) and the Spanish and Telugu sample course
(`test/fixtures/sample-decks`), built by `tools/build_sample_pack.py`.

An added deck that names a theme goes at the bottom of that theme's unit,
through the path's wildcards; one with no theme, or a theme the course
does not have, goes at the end. An added deck can be removed; what was
learned from it stays.

**A whole language, or your own version of a course, is not a single file.**
It is a private language package, a `.fnzip` with the repository's own files
(cores, layers, a path) and ids that start `fnpd-<code>-`: see
[Private-Language-Package](Private-Language-Package) and
[Plan-Private-Languages](Plan-Private-Languages). The app-numbered `user-` ids
and the renumbering of a deck on adding that #495 planned are replaced by that
plan: the author writes the ids and the app never renumbers them. A card of a
private package may carry `replaces: "<built-in card id>"`, which the app reads
and the repository's validator refuses.

## Romanisation

Every `reading` in a language with its own script is written in one scheme
per language, so that a learner sees the same spelling everywhere (#47). For
the Indic languages the scheme is **letters based on ISO 15919's, spelled as
the word is said** ([ADR-0025](ADR-0025-Iso-15919-And-Ipa)). It is not
strict ISO 15919: where a learner is better served, it departs from the
standard. The
[README](Readings-ISO-15919#how-words-are-written-in-latin-letters-iso-15919) has
the table of letters and the
[list of departures](Readings-ISO-15919#where-the-readings-depart-from-iso-15919).

- Lowercase letters of ISO 15919, with spaces and the sentence's own
  punctuation: ā ī ū ē ō for long vowels, ṭ ḍ ṇ ḷ for the retroflex
  consonants, ś ṣ ṅ ñ, ṛ for ड़, ṁ for an anusvara that nasalises, m̐ for a
  nasal vowel. Composed letters (NFC), no capitals.
- Spelled as the word is said, not letter for letter: Hindi, Marathi and
  Gujarati leave out the inherent vowel where speakers do (*kitnā*,
  *samajh*); Bengali and Assamese write it as the *ô* or *o* it is said as
  (*kôthā*). A letter said as another is written as that one: Bengali ঈ is
  *i*, Assamese স is *x*, an anusvara is the nasal said (*aṇḍā*).
- Length is marked where the language says it long: Hindi, Telugu and
  Kannada mark ī and ū; Bengali, Assamese, Marathi and Gujarati, which say
  the two alike, do not.
- A letter card for ङ or ञ on its own reads *ṅa* or *ña*.
- A grammar row whose lemma is English, such as a demonstratives table's
  "this, that", has no `reading`; its forms do.
- Each language's romanisation file says its own conventions in its
  `scheme`. `tools/transcribe.py <code> "<word>" <as typed>` writes a
  reading and IPA, taking the word as people type it as the hint to what is
  said.

Transliteration letters outside the Indic standard are folded to a typed
spelling that keeps them apart (#616): Egyptian ꜣ is `3`, ꜥ `a`, ḫ `kh`,
ẖ `ch`, ṯ `th`, ḏ `dh` and ḳ `q`; sign indices and laryngeal subscripts are
digits (`du₃` as `du3`, `h₂` as `h2`); the raised letters of Sumerian
determinatives are optional, so `nanna`, `ᵈnanna`, `dnanna` and
`{d}nanna` are all right for `ᵈnanna`.
The fold turns ḥ into `h`, as the Indic readings need, so a language where ḥ
is a letter of its own, such as Egyptian, gives it a `typed` pair in its
romanisation file (`["ḥ", "hh"]`). Mycenaean hyphens and `₂` `₃` indices
(`pu₂-ra` as `pu2ra`) are typed or left out alike.

A typed answer never needs the marks: they are folded away, and the file's
`typed` list spells each reading as people type it before an answer is
compared with it, so *palu*, *paalu* and *pālu* are all right for పాలు.

A grammar row gives its lemma's `reading` and a `readings` map beside
`forms`, a reading per slot that has a form, or a list of them for a cell
that lists several forms, and an `ipas` map, the form shown in each slot in
the IPA:

```yaml
    - lemma: "जाना"
      key: jaanaa
      reading: "jānā"
      ipa: "dʒaːnaː"
      gloss: "to go"
      forms:
        "मैं (m)": "जाता हूँ"
        "तुम (m)": "जाते हो"
      readings:
        "मैं (m)": "jātā hūm̐"
        "तुम (m)": "jātē hō"
      ipas:
        "मैं (m)": "dʒaːt̪aː ɦũː"
        "तुम (m)": "dʒaːt̪eː ɦoː"
```

### Romanisation files

`decks/<code>/<code>-romanisation.yaml` names the scheme and the spellings a
learner may type for the same sound, which grading treats as one:

```yaml
schema: 1
kind: romanisation
id: hi-romanisation
language: hi
scheme: "Based on ISO 15919's letters, spelled as said: …"
standard: "ISO 15919"
typed:
  - ["ch", "chh"]
  - ["c", "ch"]
  - ["ś", "sh"]
  - ["m̐", "n"]
equivalents:
  - ["i", "ee", "ii"]
  - ["u", "oo", "uu"]
  - ["v", "w"]
```

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `<code>-romanisation`, and the filename stem. |
| `language` | yes | The language's code. |
| `scheme` | yes | How the language is romanised, in a paragraph, with its own conventions. |
| `standard` | no | `"ISO 15919"` when the readings are based on its letters, with the departures the `scheme` names. Without it, readings are lowercase ASCII. |
| `typed` | no, and only with `standard` | Pairs of the standard's letters and how they are typed: `["ś", "sh"]`. Each reading is spelled so, read from the left, the longest letters first, before an answer is compared with it. An empty second item means the letters are not typed, as Assamese chat leaves out m̐. |
| `equivalents` | yes | Groups of two or more lowercase spellings. The first of each group is the one the decks use. A spelling is in one group only. |

Once a language has the file, the validator checks every reading in that
language's files, cards, refs, grammar rows, passages, glossaries, sounds and
script guides, is in the scheme: lowercase, no capitals, and no diacritics
but the letters of ISO 15919 where the file names that standard. It checks every
`ipa` anywhere is broad IPA without slashes.

## Sounds files

A language's sound contrasts ([ADR-0015](ADR-0015-Sound-Contrasts)):
the pairs of sounds it tells apart and English doesn't, and how each is
written. When a spoken answer is wrong and the word heard is the answer
with one pair swapped, the speaking drill names the contrast.
`decks/bn/bn-sounds.yaml`:

```yaml
schema: 1
kind: sounds
id: bn-sounds
language: bn
contrasts:
  - id: aspiration
    name: "a breath after the consonant"
    pairs: [["ক", "খ"], ["ব", "ভ"]]
  - id: inherent-vowel
    name: "the open o against a"
    within_word: true
    pairs: [["", "া"]]
```

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `<language>-sounds`, and the filename stem. |
| `language` | yes | The code of the language, which is also its folder. |
| `contrasts` | yes | A non-empty list. |
| `description` | no | Free text. |

Each contrast:

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `[a-z0-9-]+`, unique in the file. A sound-differences deck tags each minimal pair with it. |
| `name` | yes | Completes "The difference is …", in the learner's language. |
| `pairs` | yes | A non-empty list of two different quoted strings, letters or signs, at most one of them empty (a sign there or not). |
| `within_word` | no | `true`: a sign added or taken away counts only inside a word, for a language that drops a word's final vowel (Bengali, Hindi), where a vowel sign added at the end adds a syllable. Swaps always count. |

**A core and its layers** (#498). The file may be split like a deck
([Core and layer files](#core-and-layer-files)): the core keeps its path and
id, `decks/bn/bn-sounds.yaml`, adds `part: "core"`, and leaves out the
`description` and each contrast's `name`; each native language's layer,
`decks/bn/en/bn-en-sounds.yaml`, gives them, keyed by contrast id:

```yaml
schema: 1
kind: "sounds"
part: "core"
id: "bn-sounds"
language: "bn"
contrasts:
  - id: "aspiration"
    pairs: [["ক", "খ"], ["ব", "ভ"]]
```

```yaml
schema: 1
id: "bn-en-sounds"
kind: "layer"
core: "bn-sounds"
native: { code: "en", iso639_3: "eng", name: "English" }
contrasts:
  "aspiration": "a breath after the consonant"
```

The layer's id is `<lang>-<native>-sounds`, and it gives `contrasts`, a
name for every contrast of the core and no other, and may give
`description`; nothing else. The app reads the English layer; which layer a
learner from another language sees is not decided yet (#498).

## Script guides

How a script works, before its letters ([ADR-0016](ADR-0016-Script-Guides)):
the features a learner from English misses because their own script has
nothing like them. The drill shows the guide once, before a language's
first script card; a session with two such languages shows both guides,
in the order it reaches them. A script deck's Tips opens it again.
`decks/bn/bn-script.yaml`:

```yaml
schema: 1
kind: script
id: bn-script
language: bn
name: "How Bengali script works"
intro: "A few ideas come back in letter after letter."
features:
  - id: headline
    name: "The headline"
    term: "মাত্রা"
    reading: "matra"
    example: "ক"
    text: "Most letters hang from a line along the top."
    letters: ["ক", "ঘ", "ত", "ন"]
```

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `<language>-script`, and the filename stem. For a guide of one of the language's other scripts, `<language>-<script>-script`: see [One guide per script](#one-guide-per-script). |
| `language` | yes | The code of the language, which is also its folder. |
| `name` | yes | The page's title. |
| `intro` | yes | A paragraph before the features. |
| `features` | yes | A non-empty list. |

Each feature:

| Field | Required | Notes |
|---|---|---|
| `id` | yes | `[a-z0-9-]+`, unique in the guide. |
| `name` | yes | The feature in plain English. |
| `term` | no | Its name in the language: `"মাত্রা"`. |
| `reading` | no | The term in the Latin alphabet, shown under it when Latin-letter readings is on. Only with a `term`. |
| `ipa` | no | The term in the IPA. Only with a `term`. |
| `example` | yes | One letter or short word that shows it, drawn large. |
| `text` | yes | What to look for, for a beginner from English. |
| `letters` | no | More letters that share it, each quoted. |

**A core and its layers** (#498). A guide may be split like a deck
([Core and layer files](#core-and-layer-files)): the core keeps its path and
id, `decks/bn/bn-script.yaml`, adds `part: "core"`, and leaves out `name`,
`intro`, and each feature's `name` and `text`; each native language's
layer, `decks/bn/en/bn-en-script.yaml`, gives them, keyed by feature id:

```yaml
schema: 1
kind: "script"
part: "core"
id: "bn-script"
language: "bn"
features:
  - id: "headline"
    term: "মাত্রা"
    reading: "mātrā"
    example: "ক"
    letters: ["ক", "ঘ", "ত", "ন"]
```

```yaml
schema: 1
id: "bn-en-script"
kind: "layer"
core: "bn-script"
native: { code: "en", iso639_3: "eng", name: "English" }
name: "How Bengali script works"
intro: "A few ideas come back in letter after letter."
features:
  "headline":
    name: "The headline"
    text: "Most letters hang from a line along the top."
```

The layer's id is `<lang>-<native>-script`. It gives `name`, `intro` and
`features`, a `name` and `text` for every feature of the core and no other;
nothing else. [Script in prose](#script-in-prose-always-with-its-reading)
holds in its text. The app reads the English layer; which layer a learner
from another language sees is not decided yet (#498).

### One guide per script

A language written in more than one script (its `scripts`, #623) may have a
guide for each. `<lang>-script` is the language's default guide;
`decks/hi/hi-perso-arabic-script.yaml`, id `hi-perso-arabic-script`, is
Hindustani's guide to the Perso-Arabic script, and its English layer
`decks/hi/en/hi-en-perso-arabic-script.yaml` has the id
`hi-en-perso-arabic-script` and the `core` `hi-perso-arabic-script`. The
script is written between the code and `-script`, hyphenated where its name in
a deck's language block has an underscore (`perso_arabic`), and the validator
requires it to be one of the scripts the language's decks are written in. A
deck's Tips, and the drill, show the guide of the deck's own `script`, else
the language's default guide; a learner is marked to have seen each guide
once, apart from the others. A deck's id never ends in `-script`, so no deck
core is mistaken for a guide. The shape of the guide is otherwise the same.

**The released app cannot read these files.** It accepts only
`<lang>-script` as a guide's id, and `decks/index.json` lists every file it
would download, so `tools/deck_index.py` lists a guide of another script, and
its layers, under the language's `script_guides` instead of `files`
([How the app gets decks](#how-the-app-gets-decks-indexjson)): an app that does not know the key
passes them by, as it does `media`, and keeps showing the default guide.

## Building script decks

A script deck teaches a language's letters, signs, conjuncts, digits and
reading before its words; the [script guide](#script-guides) explains how the
script works. The existing script decks are in the decks repository, and are the
model for new ones: `decks/bn/bn-script-*.yaml` (Bengali),
`decks/hi/hi-script-*.yaml` (Hindustani in Devanagari),
`decks/hi/hi-script-perso-arabic-*.yaml` (Hindustani in the Perso-Arabic
script), and the same for Assamese, Gujarati, Kannada, Marathi and Telugu.

### Which decks

| Deck | Teaches | Example, Bengali |
|---|---|---|
| `<lang>-script-vowels` | the independent vowels | `bn-0001` অ |
| `<lang>-script-consonants` | each consonant, with its inherent vowel | `bn-0012` ক |
| `<lang>-script-vowel-signs` | the vowel signs, each on a host consonant | `bn-0063` কা |
| `<lang>-script-conjuncts` | the conjuncts | `bn-0081` ক্ষ |
| `<lang>-script-digits` | the digits | `bn-1352` ০ |
| `<lang>-script-reading` | words written in the script, to read | `bn-0052` কলম |

Hindustani's Perso-Arabic decks are `hi-script-perso-arabic-letters`,
`-shapes`, `-vowels`, `-digits` and `-reading`.

Every deck is `kind: vocab` (the default) with `part: "core"`, and its
English layer is `decks/<lang>/en/<lang>-en-script-<part>.yaml`
([Core and layer files](#core-and-layer-files)). The header gives the
language's `script` and `tts`, `license: "CC-BY-SA-4.0"`, and the tags
`beginner`, `script` and `unreviewed` (the existing decks carry all three;
the English layers say they are not yet checked by a native speaker).

### Card fields

- **`target`**: the letter, sign, syllable, conjunct or digit, in its script.
- **`reading`**: the romanisation of the sound as it is said, in the
  language's scheme ([Romanisation](#romanisation)). A consonant card carries
  its inherent vowel: ক is `kô`, and অ is `ô`. A vowel-sign card reads the
  syllable: কা is `kā`.
- **`ipa`**: the broad IPA of the sound (`ক` is `kɔ`, `কা` is `ka`). The
  `ipa` is what the app compares.
- **`pos`**: `letter` for a letter, a vowel sign or a conjunct; `digit` for a
  digit ([`pos`](#card-fields)).
- **`notes`**: as the existing decks give it, `[{ id: "n1", kind: "note" }]`.
  The note's text is in the English layer, as for any core
  ([Core and layer files](#core-and-layer-files)).
- **`examples`**: one or two sentences that use the letter, each with its
  `target`, `reading`, `ipa` and `bases`, as any card's examples are.
- **`modes`**: on a letter that sounds exactly like another, `modes:
  ["listening", "speaking"]`, so that it is drilled by reading and writing
  only ([Paths](#paths)).
- **`hears: "form"`**: on a word of a `<lang>-script-reading` deck, which is
  heard and typed as its form ([`hears`](#card-fields)).
- **`ref`**: a reading-deck card may name a card of another deck by its id,
  as `bn-script-reading` does for words the course teaches elsewhere.
- **`tags`**: `own-letter` on a letter the language adds to, or writes
  differently from, a script it shares with others (Assamese ৰ and ৱ, see
  [Card fields](#card-fields)).

### Letters, combos and marks

- **One letter, one card.** Each letter is its own card; a letter that is
  said as another is written as that one ([Romanisation](#romanisation)).
- **Vowel signs are drilled on a host consonant.** The card's `target` is the
  written syllable, a consonant with its sign, such as কি (`ki`) or কী
  (`ki`); a sign is not drilled alone in the existing decks. The sign is
  written before the consonant in Bengali and read after it, so the reading
  is the order of the sound. Whether a sign is also drilled alone is **to
  decide**.
- **Conjuncts are one card each.** The `target` is the written cluster with
  its virama, such as ক্ষ (`kkhô`), not its parts.
- **Signs with no sound of their own** (the virama and the nukta) take no
  reading of their own in prose ([Script in prose](#script-in-prose-always-with-its-reading)).
- **The examples carry the combos.** A vowel sign or conjunct is learnt
  through the words that contain it, in the examples, as the consonants'
  examples do.

### Reading and IPA

- The `reading` is in the language's romanisation, as said, not strictly ISO
  15919; for Bengali an inherent vowel is written `ô` (see
  [Romanisation](#romanisation)).
- The `ipa` is broad. Existing script decks do **not** give a `phonetic`
  (narrow) IPA. Whether they get one, as the owner's rule for every card
  asks, is **to decide**.
- A script quoted in any prose field follows the
  [script in prose](#script-in-prose-always-with-its-reading) rule; the
  `target`, `reading` and `ipa` fields are the word itself and need none.

### Script topics

A script topic in the language's topics file has `kind: "script"`. It names
the script guide's features with `script_units` (their `features[].id` in
`<lang>-script`, or `<lang>-<script>-script`), and/or lists its own `chars`,
the characters as strings. `decks/ja/ja-topics.yaml` has examples (hiragana
and katakana, with `chars` and `decks`). The fields and their rules are
defined in [Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics), under
"Scripts are topics too".

### Character gating: a card shows only the characters the path has taught

A language whose path teaches a script's characters one at a time can have the
validator check that no card or example writes a character before the path has
taught it (#1227). Nothing is checked for a language without the file below, so
no existing deck changes.

The data is a **gating file**, `decks/<code>/<code>-gating.yaml` (`kind:
"gating"`), beside the path:

```yaml
schema: 1
kind: "gating"
id: "zz-gating"
language: "zz"
license: "CC-BY-SA-4.0"
character_gating:
  - script: "han"
    mode: "warn"
    allow: ["々"]
    blocks: ["4E00-9FFF"]
```

| Field | Rule |
|---|---|
| `script` | The gated script's id, once per file. |
| `mode` | `warn` (a warning, the build goes on) or `error`. Start with `warn`, and move to `error` once the language's decks pass. |
| `allow` | Optional list of characters taught from the start (a repeat mark, say), one character each. |
| `blocks` | Optional list of `"XXXX-YYYY"` hexadecimal code point ranges that say which characters belong to the script. Left out, the validator's own table for that script id is used; a script it has no table for needs `blocks`. |

**It is not a key of the path** on purpose: a released app refuses a path file
with a field it does not know, and a path cannot be put behind `min_app`
because the apps already hold it. The gating file is read by the validator
alone, as the phonetic rules are: `tools/deck_index.py` lists it nowhere, and
the app never downloads it.

For each unit of the path, in order, the validator knows the characters taught
so far: those of the **character decks** (a deck in the path's `alphabet`
tagged `script`) of earlier units, each card of one character teaching that
character. A card whose `target`, `alt_target`, `target_scripts` spelling, or
example `target` or `target_scripts` spelling writes a character of the gated
script that is not yet taught is reported, naming the card, where in it, the
character and the unit. What counts as taught:

- A deck of the unit is checked against the earlier units' characters and the
  characters of the unit's own character decks, so a sentence deck may share a
  unit with the characters it uses.
- Inside a character deck, a card is checked against the characters of the
  cards before it and its own: the card teaches its character before its
  examples use it.
- A spelling in another script has no character of the gated script, so it is
  not asked about: a word may be written in that script until its characters
  are taught.
- A deck the path does not list is not checked, and neither is a layer.

At most 20 reports are written for one deck, then a line says how many more.
The fixture is the made-up script `glyph` of `tools/test_validate_gating.py`
over the `zz` decks.

**`chars` is checked against the topic's `decks`** (#1228). For a script topic
that lists `decks`, every character in `chars` must be the `target` of a card
of those decks (a layer writes no target, so the core or the single-file deck
is read), or a letter or example of one of its `script_units`; one that is
neither is an error ("chars lists 'x', which is no card's target ..."). The
reverse, a one-character card of those decks that `chars` leaves out, is a
**warning** for now (`TOPIC_CHARS_MISSING_IS_ERROR` in
`tools/validate_decks.py`), because the decks repository's hiragana and katakana topics
list the 46 basic letters but also name the marks, combos and small-kana decks.
What counts as one character is Unicode's own (a letter with its marks, a
conjunct joined by a virama), never a script's name. A topic with `chars` and
`script_units` but no `decks` is checked against the script units' letters
only; a topic that is not `kind: "script"` is not checked.

`tools/topic_chars.py <lang>` writes `chars` from the decks, so a topic of
200 characters is never copied by hand:

```sh
python3 tools/topic_chars.py ja                 # report what would change
python3 tools/topic_chars.py ja --write         # patch decks/ja/ja-topics.yaml
python3 tools/topic_chars.py ja --check         # exit 1 if a topic differs
python3 tools/topic_chars.py ja --all-targets   # also two-character cards
```

It lists the one-character cards of each script topic's `decks` in deck and
card order, keeps a character's `{ text, reading }` mapping, rewrites only the
`chars` line, and leaves a topic with no `decks` alone. The fixture is a deck
of single characters added to `zz` in `tools/test_topic_chars.py`.

### Where script decks sit on the path

- **After the first words.** The script comes after a course's first themes,
  before the rest. In `decks/bn/bn-path.yaml` the script is units 7 and 8:
  `bn-script-vowels`, `bn-script-consonants` and `bn-script-reading`, then
  `bn-script-vowel-signs`, `bn-script-conjuncts` and `bn-script-digits`
  ([Paths](#paths)).
- **Listed in `alphabet`.** Each script deck is listed in the path's
  `alphabet`, and must be on the path. A learner who already reads the script
  skips them, and until a learner is past them answers typed in Latin letters
  count in full ([Paths](#paths)).

### Positional forms for Arabic-script languages: not yet built

Not yet built. Urdu and Shahmukhi need the positional forms of a letter
(isolated, initial, medial, final) taught as one letter. The issue's plan to
reuse the grammar `slots` table is **to decide**, with the Urdu work (#40).
Hindustani's `hi-script-perso-arabic-shapes` lists the forms as text in the
`target`, such as `بـ ـبـ ـب`; that is what exists today, and it is not a
`slots` table.

## Facts files

One short, true and surprising thing about the language, shown to the learner
once a day. Each language has one facts file, `decks/<code>/<code>-facts.yaml`,
beside its decks:

```yaml
schema: 1
id: hi-facts
name: Hindi facts
kind: facts
language: { code: hi, iso639_3: hin, name: Hindi, script: devanagari, tts: hi-IN }
license: "CC-BY-SA-4.0"
facts:
  - id: hi-fact-001
    tags: [script]
    text:
      en: "No Hindi word begins with ड़ or ढ़. These dotted letters only occur
        inside or at the end of a word, as in सड़क (sarak, road) and पढ़ना
        (parhna, to read)."
  - id: hi-fact-002
    tags: [script, conjuncts]
    text:
      en: "Two consonants with no vowel between them join into one conjunct
        (संयुक्ताक्षर, sanyuktakshar): क + ष = क्ष, त + र = त्र, ज + ञ = ज्ञ. Some
        look nothing like the letters they are made of."
  # ...at least 30 facts without a contrast...
  - id: hi-fact-101
    contrast: en
    tags: [pronunciation]
    text:
      en: "English writes the sh sound with two letters. Hindi gives it letters
        of its own, श and ष (most speakers now say them alike), so 'sh' in a
        romanisation stands for one sound, not s followed by h."
  - id: hi-fact-102
    contrast: bn
    tags: [pronunciation]
    text:
      bn: "হিন্দিতে স সবসময় 's' — বাংলার মতো 'শ' নয়।"
```

A facts file has the usual header, except that it has **no `native`**: each
fact carries its own text in every language it is written in. It has
`facts` in place of `cards`.

### Fact fields

| Field | Required | Notes |
|---|---|---|
| `id` | yes | Unique within the file, `[a-z0-9-]+`, conventionally `<code>-fact-NNN`. **Never reuse or renumber**: the app remembers which facts a learner has seen by id. |
| `text` | yes | The fact, keyed by language code (the same codes as `code`): `{ en: ..., bn: ... }`. A learner sees it in each language they speak that it is written in. |
| `contrast` | no | A language code. Set it when the fact compares this language with that one, as the `bn` fact above does. Such a fact is shown only to learners who speak that language, and `text` must have an entry for it. |
| `tags` | no | What the fact is about, e.g. `[script]`, `[pronunciation]`, `[grammar]`, `[history]`. |
| `source` | no | Where the fact can be checked. Give one whenever the fact is not common knowledge. |
| `cards` | no | The cards the fact is about, by id, `["hi-0042"]` (owner: "Yes, a fact can name cards"; #516), so it can show beside them. Each is a card of the language, listed once. |

### Rules

- **At least 30 facts without a `contrast`.** These are true whatever the
  learner speaks, a month of one fact a day, and the
  validator fails a file with fewer. Facts with a `contrast` are extra.
- **Write every fact in English, Bengali and Hindi, English first.** A
  learner can say they know any language in `assets/languages.yaml`, but
  only these three have facts so far; one who knows none of the three sees
  no fact card, and a language is added there without writing facts.
  English, and any other language a fact is written in, gets a warning when
  fewer than 30 contrast-free facts are written in it, since its learners see
  only that many.
- **Facts are about the language:** its script, sounds, grammar, words and
  history. Good material includes letters that never start a word, how
  conjuncts form, sounds the learner's language lacks (these usually want a
  `contrast`), schwa deletion, loanwords, numerals, and related languages.
- **True before interesting.** One to three sentences, no exaggeration, and a
  `source` for anything a reader could doubt.
- **The YAML quoting rule applies**, to keys too: Norwegian's code is `no`, so
  write it `"no":`.

---

## Deck kinds, levels, hidden decks, sources, creators and topics

Culture, proverb, multi-word-verb and professional decks arrive as data with
the decks; the design and the reasons are in
[Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics). The question types
stay the fixed set of #107: a genre only narrows which a card may be asked.

**Header.** `genre`, `level`, `hidden`, `professional`, `section` and `weave`
(table above), all on the core or single file and never on a layer.

| `genre` | Header `kind` | A card is asked | Its `modes` (what it is left out of) | Also required |
|---|---|---|---|---|
| `culture` | `vocab` (`pos: phrase`), `reading` | `recognition`, `listening` (a reading deck's questions take `reading`); never `production` or `grammar` | `["production", "speaking"]` | `level`, a `source` block and a `creator` on every card |
| `proverbs` | `vocab` | `recognition`, `listening` | `["production", "speaking"]` | `level`, a `source` block and a `register` on every card |
| `multiword` | `vocab`, `grammar` | `recognition`, `production`, `listening`, `grammar` on a pattern's cells | `["speaking"]` | `level`, a `usage` note on every card |
| `professional` | `vocab`, `reading` | `recognition`, `production`, `listening` | `["speaking"]` | `professional`, `hidden: true`, `level`; one deck is one situation of one profession in one language |

`modes` means here what it means on every card, the skills the card is left
**out of**, so a `vocab` genre deck's card names each vocabulary skill its genre
does not ask, and never `recognition`. The validator refuses a card that leaves
one of them unnamed, no `modes` at all included. A card may name more, such as
`listening` for a word the phone's voice cannot read. A `ref` in a
`multiword` or `professional` deck that gives no `modes` keeps the word's own;
in a `culture` or `proverbs` deck it names them, as the word itself is typed and
spoken.

**Levels.** `A1 < A2 < B1 < B2 < C1 < C2`. A deck's `level` is the lowest it
suits; a card's `level` (optional) may not be lower. A learner's level in a
language is the level of the furthest path unit they have reached (a unit's
level is the first milestone at or after it). An item above it is never
drilled or shown as content; decks, topics and situations above it are listed
in search marked with their level; culture and proverb cards above it are not
indexed for that learner.

**Hidden decks.** `hidden: true` keeps a deck out of the Decks tab, Today, the
path (the `"*"` wildcard skips it; a path may not name it), placement and
completeness counts. It is listed by search from the index (`shelves`) and
downloaded when the learner adds it.

**A card's `source`** (culture and proverb decks require it on every card):

```yaml
source:
  author: "Gurajada Apparao"      # or "anonymous"
  work: "Kanyasulkam"             # proverbs: `collection:`
  date: 1892                      # a year, "1892-1909" or "c. 1750"; BCE is negative: -479, "c. -400", "-475 to -221"
  edition: "Visalandhra, 1962"    # edition or url
  url: "https://example.org/..."
  basis: "public-domain"          # public-domain | licensed | quotation | oral-tradition
  author_died: 1915               # public-domain
  jurisdiction: "IN"              # ISO 3166-1 alpha-2
  licence: "CC-BY-4.0"            # licensed (SPDX) or quotation (the note)
  licence_url: "https://..."      # licensed
  rights_checked: "2026-11-12"
```

The validator requires `date`, `basis`, `jurisdiction`, `rights_checked`,
`author`, `work` or `collection`, and `edition` or `url`; checks the
public-domain floor; limits `quotation` to 25 words and 5 cards a deck; and
allows `oral-tradition` for proverbs and folk items only.

**Verse.** A verse of two or more lines is written with its line breaks, `\n`
in the quoted string, in `target`, in `reading` at the same words, and in the
layer's `native` where the translation is verse too:
`target: "Twinkle, twinkle, little star,\nHow I wonder what you are!"`. Never a
` / ` between lines, and never a break in `ipa` or `phonetic`. The app shows the
lines as lines and reads them aloud as one text.

**Creators.** A culture card names its creator, `creator: "te-gurajada"`. A
creator appears once, in `decks/creators/<code>.yaml` (`kind: creators`), a
deck-owned file listed in the index `shared` list: `id`, `name` per language
(`text`, `reading`, `ipa`), `born`, `died` (or `living: true`), `era` (an id of
the file's own `eras`, named in the language's tradition), `region`, `bio` per
UI language (and optionally `bio_target` by level), an optional `wikidata` (the creator's Wikidata item, `Q` and digits, such as
`Q7241`; CC0 data used to verify and to find an image; the app ignores it), an
optional `image` (`file`, `credit`, `author`, `licence`, `licence_url`,
`source_url`, `retrieved`, optionally `kind`; see [Shared culture
images](#shared-culture-images-a-creators-portrait-and-a-works-poster); absent
means a placeholder), `legacy` (`text` per UI language and one to six `items`, each a
`kind`, `text` and a `source`, which is required), and `related`. Dates must be
sane (born before died, no later than this year, an era that contains them).
A creator or legacy claim without a source, or an image without its credit and
licence, fails the validator. The timeline is derived from creators' dates, eras
and works' `source.date`, ending at the present year.

**Topics.** `decks/<code>/<code>-topics.yaml`, `kind: topics`, one per
language: `topics` with `id` (`<code>-<slug>`, permanent), `name` and `summary`
per UI language (`en` required), `term`, `level`, `kind` (display only) and
what it covers, any of `decks` (core ids), `units`, `cards`, `grammar` (path
concept ids), `situations` (sheet ids) and `topics`. It holds no card text.

**Recommendations.** `decks/recommendations/<code>.yaml`, `kind: recommendations`, deck-owned (index `shared`): works to find elsewhere, never reproduced. Each has `id` (`<code>-rec-<slug>`), `medium` (`book`, `film`, `series`, `song`, `play`, `podcast`, `comic`), `title` (`text`, `reading`, `ipa`), `creator` ids, `year`, a suggested `level`, `script` (books), `briefing` per UI language, 3 to 8 authored `questions`, optional `legal` links (https, a library, publisher, store or stream; never a pirate host), `quoted_in` (a culture deck that quotes the work when it is in the public domain), an optional `wikidata` (the work's Wikidata item, `Q` and digits) and an optional `image`, the work's poster, cover or title page ([Shared culture images](#shared-culture-images-a-creators-portrait-and-a-works-poster)). A learner's "completed" mark is progress data, not deck data; questions are asked only on completed works. Books are recommended only when the course includes script learning. A book's `script` must be one of the language's `scripts` in `assets/languages.yaml`, or one of its optional `book_scripts` (extra scripts a book may be printed in without the course teaching them: `latin` for `sa` and `vsn`, whose public-domain editions are English-printed). `book_scripts` is read by the validator only; the app ignores it, since the app's book gate never compares a book's script with the language's.

**Sections file.** `decks/sections.yaml`, `kind: sections`, deck-owned (index
`shared`): `sections`, `genres` (each with its `section`, `search_kind` and
`weave`), `professions` and `search_kinds` (`id`, `name`, `row`, `order`). A
new profession or search kind that reuses a row template is a row here, no code.

**In the index.** Genre decks, hidden ones included, are listed per language
under `shelves` (a `files` entry plus `genre`, `level`, `hidden`,
`professional`, `section`, `weave`, `title` and `cards`) and never in `files`;
the topics file under `topics`; creators and `sections.yaml` under `shared`,
creator images and work images under `shared_media`. Each carries `min_app`,
written by the tool; a work image's entry carries `min_app` 0.12.1
(`MIN_APP_WORK_IMAGES` in `tools/deck_index.py`, the lowest release that shows
work images; shipping a poster later is harmless). `SharedMediaFile.tryParse`
accepts both folders and skips an entry whose `min_app` is above the app's
version, so it is never downloaded; an older app passes the entry by with a
log line. A work's `image` block (the same keys as a creator's) is read into
`Recommendation.image`.

#### Shared culture images: a creator's portrait and a work's poster

([ADR-0060](ADR-0060-Culture-Media-From-Wikimedia-Commons),
[Plan-Culture-Media](Plan-Culture-Media).) A creator's `image` is
`decks/creators/images/<creator id>.webp`; a recommendation's `image` is
`decks/recommendations/images/<recommendation id>.webp`. Both are listed under
`shared_media`, kept out of a course's size and fetched when first shown, so
they may be larger than a card's own image. The credit is one mapping:
`file`, `credit`, `author`, `licence`, `licence_url`, `source_url`,
`retrieved`, and optionally `kind` (`portrait`, `photograph`, `painting`,
`statue`, `depiction`, `title-page` or `poster`: what the picture is, so that
a later painting of a poet with no portrait from life is not mistaken for his
face).

| Rule | Value |
|---|---|
| Size of a shared image | at most **2048 px** on the longest side (`SHARED_IMAGE_MAX_SIDE`; the owner's "Image size max: 2k", read as 2048) and **500 KB** (`SHARED_IMAGE_MAX_BYTES`) |
| Size of a card's own `image` | at most **1024 px** and **300 KB** (`CARD_IMAGE_MAX_SIDE`, `CARD_IMAGE_MAX_BYTES`): it downloads with the course. The pixel size is read from the header when the file has a readable one |
| Format | `.webp` is what the fetch tool writes; `.jpg` and `.png` stay valid for a creator's image as before, and are accepted for a work's. The file's own bytes must be that format |
| Never upscaled | A rule of the tool that writes the file, not of the validator (which cannot see the source): the fetch tool never makes an image larger than its source |
| Licence | The one rule for every credit, recordings and card images included: `CC0-1.0`, `public-domain`, `CC-BY` or `CC-BY-SA` 2.0 to 4.0 (ported versions too). NC, ND, GFDL alone and fair use are refused. The old 4.0-only rule for creators is gone |
| Credit | `author` is plain text (no `<` or `>`), at most 300 characters, and `Unknown author` only with `public-domain`; `licence_url` is required unless `public-domain`; `source_url` and `licence_url` are https links; a work's `source_url` is a page on `commons.wikimedia.org`; `retrieved` is a date; a living creator's image is never `public-domain` |
| Generated | A credit may say `Generated by tools/<script>.py ...` as its source only with `CC0-1.0`, and only for **audio** the repository's tools made (the Morse tones). An image never may: the repository cannot dedicate what it does not own |
| Dual licences | A Commons file under several licences (`GFDL, CC BY-SA 3.0`) is recorded with the CC BY-SA option alone: `CC-BY-SA-3.0` |
| NC and ND | Refused, including as a ported-version suffix (`CC-BY-SA-4.0-NC`) |
| Orphans | A file in `decks/creators/images/` or `decks/recommendations/images/` that no creator or recommendation cites is an error |
| Budget | All the shared images together: an error over **100 MB**, a warning over 75 MB. One language's (the file name's first part): an error over **10 MB**, a warning over 8 MB. `--image-report` prints the bytes per language |

`wikidata` is `Q` and digits (`^Q[1-9][0-9]*$`). The released app ignores the new
keys (its creator and recommendation readers take the keys they know), so no
card-field `min_app` is needed; the files are already behind the `creators` and
`recommendations` gates.

---

## Situations files

Cheatsheets for everyday moments (#724): hailing a cab, shopping, the doctor.
A language has one situations file, `decks/<code>/<code>-situations.yaml`,
beside its decks. It holds **no card text**: each situation lists the ids of
real cards in the language's decks, so a card fixed once is fixed on every
sheet, and progress, the "not learnt yet" dot, audio and Practise this sheet
all use the deck's own card. A word a situation needs that no deck has is
added to the right deck as a new card (a new id from
`validate_decks.py --next-id`), never written on the sheet.

```yaml
schema: 1
id: te-situations
name: "Telugu situations"
kind: situations
language: { code: te, iso639_3: tel, name: Telugu, script: telugu, tts: te-IN }
license: "CC-BY-SA-4.0"
situations:
  - id: taxi
    icon: taxi
    title: { en: "Taxi" }
    phrases: ["te-0276", "te-0275"]
    words: ["te-0273", "te-0274"]
```

The header is a facts file's: no `native`. The file name stem is its `id`.

| Field | Required | Notes |
|---|---|---|
| `id` | yes | Unique in the file, `[a-z0-9-]+`, permanent. |
| `icon` | yes | One of `taxi`, `shops`, `eat`, `doctor`, `traffic`, `rail`, `hotel`, `post`, `bank`, `greeting`, `emergency`, `school`, `work`, `travel`: it picks the button's icon and its own colour on Today. Each icon is used once per file, so a language has at most 14 situations. `post` and `bank` are separate keys: a post-and-bank sheet picks one. |
| `title` | yes | The sheet's title keyed by language code as a fact's text is; `en` is required. The learner sees the first of the languages they speak that it is written in. |
| `phrases` | one of these | Card ids shown first, in this order. |
| `words` | one of these | Card ids shown after the phrases, in this order. |

Every id must be a card of the language (the validator checks across the
language's files), listed once per situation. A card may be on several
situations. A course whose language has no situations file shows the
Situations buttons dimmed with an "Upcoming" pill.

**In the index.** The file is listed in `decks/index.json` under its own key,
`situations`, apart from `files` (as `script_guides` are), because the
released app has no case for `kind: situations` and would show it as a broken
deck. The app that knows the key reads it as one of the language's files and
downloads it with the decks; an older app never sees it. A situations
file is counted in the language's `size`. The `situations:` key belongs to a
situations file only, and a language has one file, named
`<code>-situations.yaml`; the validator refuses anything else.

**The new icon keys are gated** (#1269). The first six keys are drawn by every
released app; `hotel`, `post`, `bank`, `greeting`, `emergency`, `school`, `work`
and `travel` are drawn from app **0.10.3**, the next patch release after
0.10.2 (blocker code ships as a patch release). An older app would draw such a
button with a plain icon (but the sheet's own title). So a situations file that uses any of them
is marked by the validator (`CARD_FIELD_MIN_APP["situation_icons"]`) and
`tools/deck_index.py` gives its index entry `min_app` `0.10.3`, with no line in
`decks/min_app.json`, as for the `character` block (ADR-0052): older apps keep
the file they have. Raise the number if the release that carries it is not
0.10.3.

### What new situations teach (owner, 2026-11-12)

New situations, professional ones included, teach only words and phrases that are very widely used in that situation, and are not over-translated: one natural phrase per idea, the common register only, short glosses, no list of every synonym or variant, a handful of phrases per scene. The learner chooses which situations show on the situations screen (issue #1145); professional situations are hidden by default and found by search (issue #1139).

---

## Resources files

Where else to learn the language: a game, an app, a site, and later films,
books and music (#832, #215). The language's sheet, seen when the learner
picks the language and on Languages I'm learning, shows a card with a line
and a "Visit" button for each, up to three (owner, 2026-10-24). A language
has at most one, `decks/<code>/<code>-resources.yaml`, beside its decks:

```yaml
schema: 1
kind: "resources"
id: "ja-resources"
language: "ja"
resources:
  - id: "ja-res-wagotabi"
    name: "Wagotabi"
    url: "https://www.wagotabi.com/"
    kind: "game"
    why: "Wagotabi is a fun game for learning Japanese. We're not linked to it, but it may teach you more than we can. Try it too!"
```

| Field | Required | Meaning |
|---|---|---|
| `schema` | yes | `1`. |
| `kind` | yes | `"resources"`. |
| `id` | yes | `<code>-resources`, the file's name. |
| `language` | yes | The language's code. |
| `resources` | yes | One to three entries, shown in order. |

Each entry has exactly these fields, every scalar quoted
([rule 2 of AGENTS.md](https://github.com/aaronified/fluenough/blob/main/AGENTS.md)):

| Field | Meaning |
|---|---|
| `id` | `<code>-res-<name>`, permanent like a card id and never reused: the learner's choice to hide the suggestion is kept by it. |
| `name` | What it is called, as the "Visit Wagotabi" button says. |
| `url` | An `https` address. The app opens it in the browser only when the learner taps the button, and sends nothing. |
| `kind` | One of `app`, `game`, `site`, `book`, `film`, `music`. |
| `why` | The card's line about it, in English, at most 160 characters (two or three short lines at 1.4x text), in simple, soft words. Say that we are not linked to it where that is true: the file holds no separate "affiliated" field, so this line is where it is said. |

The card's title, the "Visit {name}" button and "Hide this" are interface
text in `lib/l10n/app_en.arb`; only `why` comes from the file. A learner can
hide a suggestion for good on Languages I'm learning; it stays hidden, by
its `id`. A language without a file shows nothing new, with no empty section.

The validator checks the file's shape, that every id starts with the
language's code and is used once, that `kind` is in the list and `url` is
`https`, and the length of `why`. Fields such as a level, where to show it,
or a film's creator and year are left out until the app uses them.

The file is not a deck: `tools/deck_index.py` lists it under the language's
`resources`, apart from `files` and not counted in the language's size, and
the app fetches that one file when a sheet first wants it, checks its hash,
and keeps it. The released app does not know the key and passes it by, so
adding or changing a file never touches what it reads. Suggestions show from
the release that carries the reader. A deck cannot be named `<code>-resources`.

## Phonetic rules files

The rules that turn a card's broad `ipa` into its narrow `phonetic`, for the
cards Wiktionary has no narrow form for (owner, 2026-10-26: "add all from
wikitionary, then use rules for the rest, add a field to denote the source").
A language has at most one, `decks/<code>/<code>-phonetics.yaml`, beside its
decks, and only `tools/derive_phonetic.py` reads it:

```yaml
schema: 1
kind: "phonetics"
id: "es-phonetics"
language: "es"
variety: "Standard Spanish, as the course's broad ipa writes it"
rules:
  - id: "es-n-velar"
    pattern: 'n(?=ˈ?[kɡx])'
    replace: 'ŋ'
    source: 'Hualde, The Sounds of Spanish (2005, CUP), ch. 6'
```

`rules` is an ordered list. The tool applies each rule's `pattern` (a Python
regular expression) to the card's whole `ipa` with `re.sub`, replacing every
match with `replace` (which may use `\1`), the first rule first and each on
the result of the one before. A rule needs an `id` that starts with the
language, a `source` naming the work that attests it (an author, a title, a
year), and may not be guessed: a rule that is not well attested is left out.
Single quotes keep the backslashes of a pattern as they are. The validator
checks the keys, the ids, that each pattern compiles, and that each rule has
a source.

A card whose `ipa` the rules do not change gets no `phonetic`, unless the
tool is run with `--bracket-unchanged`: its broad form in brackets would
claim a precision nobody checked. A result that is not IPA letters and marks
is refused and counted `invalid`.

The file is not a deck and the app never fetches it: `tools/deck_index.py`
leaves it out of the index and out of the language's size. A deck cannot be
named `<code>-phonetics`.

## Number rules

The number generator (#54, [ADR-0011](ADR-0011-Number-Generator)) makes
practice cards for 4-digit numbers, spelled from the words a language's
number decks teach. Each language that has them gives its rules in
`decks/<code>/<code>-numbers.yaml`:

```yaml
schema: 1
id: te-numbers
name: "Telugu numbers"
kind: numbers
language: { code: te, iso639_3: tel, name: Telugu, script: telugu, tts: te-IN }
license: "CC-BY-SA-4.0"
tens_and_units: true
words:
  1: "ఒకటి"
  5: ["ఐదు", "అయిదు"]
  20: "ఇరవై"
hundreds:
  1: ["వంద", "నూరు"]
  2: "రెండు వందలు"
hundreds_before:
  1: "నూట"
  2: "రెండు వందల"
thousands:
  1: "వెయ్యి"
  2: "రెండు వేలు"
thousands_before:
  1: "వెయ్యి"
  2: "రెండు వేల"
```

| Field | Required | Notes |
|---|---|---|
| `words` | yes | The numbers from 1 to 99 the decks teach a word for. |
| `tens_and_units` | no | `true` when a number from 21 to 99 without a word is its tens word and its units word, as Telugu's ఇరవై ఆరు is 26. Defaults to `false`: Hindi and Bengali have a word of their own for each. |
| `hundreds`, `thousands` | yes | 100–900 and 1,000–9,000 on their own, keyed 1 to 9. |
| `hundreds_before`, `thousands_before` | no | The same with more digits after them, where the word changes. Default to `hundreds` and `thousands`. |
| `join` | no | What goes between the parts. Defaults to a space. |

A value is a spelling or a list of spellings, the usual one first; every
one is accepted as an answer. A number whose last two digits have no word is
never generated. **Every word used must be taught:** the validator fails a
rules file that spells with a word that no card in the language's
`numbers-1-20` or `numbers-big` deck contains.

## Drill modes

| Mode | Prompt | Expected answer | Graded |
|---|---|---|---|
| `recognition` | `target` | `native` | self-assessed |
| `production` | `native` | `target` | automatically |
| `listening` | TTS audio of `target` | `target` | automatically |
| `grammarUnderstood` | a form of a [rules deck](#rules-decks)'s table, with its reading | its meaning, chosen among the meanings of the same word's forms: grammar understood | automatically |
| `grammar` | expanded `prompt`; on a rules deck's cell, the word with its reading and the meaning to express | the form, chosen among the same word's forms or typed: grammar produced | automatically |
| `speaking` | `native` | `target`, said aloud | automatically, from what the phone's speech recogniser heard |
| `reading` | a passage, then a question about it | the right choice | automatically |

Neither grammar mode implies the other, or a word's own skills, in the
scheduler: each is fitted per language on its own. A right choice of a
meaning counts as Good, a right choice of a form as Hard, and a typed form
as it always did ([ADR-0034](ADR-0034-Hear-Say-Write)); a form is chosen
while the cell is new or was last missed, and typed once it was last
remembered.

A reading question is also heard, in `listening`: the passage is read aloud
and its text is hidden until the question is answered. A card cannot take
`reading`; only a [reading deck](#reading-decks)'s questions do. Nor can it
take `grammarUnderstood`; only a rules table's cells do.

`listening` is offered only when a TTS voice for `language.tts` is available on
the device. `speaking` is offered only once the learner has switched it on,
which asks for the microphone, and only for a language the phone's speech
recogniser hears ([ADR-0014](ADR-0014-Speaking)). Matching is exact once
normalised: a near miss in speech is a different word, not a typo.
`recognition` is self-graded because judging a free-text translation is beyond
what an offline app should attempt.

---

## Grading

Automatically graded answers are normalised before comparison:

1. one spelling for text that looks the same: precomposed letters are
   decomposed (Devanagari and Bengali nukta letters such as क़ and য়, and
   Bengali and Telugu two-part vowel signs such as ো), Indic digits read as
   0–9, and zero-width joiners are ignored. This is a table for the scripts
   the app ships, not full Unicode NFC, which needs a package (#28); a new
   script adds its rows to `lib/core/grading/canonical.dart`
   Arabic letters that keyboards give for the Urdu ones (ي for ی, ك for ک,
   ه for ہ) are read as the Urdu letter, and Arabic-Indic and Persian
   digits as 0–9 (#616)
2. trim, collapse internal whitespace
3. case folding
4. strip the punctuation at the end, by Unicode class (`؟`, `۔`, `…` and
   guillemets as well as `.` `?` `।`), and at the start only the marks that
   open a sentence (opening brackets and quotes, `¿`, `¡` and plain quotes).
   A leading full stop, hyphen, ellipsis, asterisk or middle dot is part of
   the answer. Keep `%`, `#`, `&`, `@`, `*`, `/`, `\` and the Hebrew geresh;
   an answer that is only a mark is compared as typed. A spoken answer
   ignores punctuation everywhere, but for an apostrophe or hyphen between
   two letters, and the Hebrew geresh and gershayim stay

For **Lojban** (language code `jbo`) the normalisation also ignores the
pause `.` and the syllable break `,` wherever they stand, ignores spaces
(`lonu` for `lo nu`: cmavo may be joined), and reads `h` as the apostrophe
(`caho` for `ca'o`), so `ui` is right for `.ui` (#616).

If that does not match, a second pass **also** strips diacritics (the Latin
accents, the Greek accents and breathings, the Russian ё as е, the Devanagari
and Bengali nukta, and the Arabic-script vowel marks
zabar, zer, pesh, shadda and sukun, so a word typed with or without them is
right, flagged) and leading articles declared
for the language. A match at
this stage counts as correct but the UI flags what was missed — the answer was
right, the accent was not. Greek accents and breathings and the Russian ё are
folded as a near miss: flagged, counted right. й is a separate letter from и
and is never folded into it.

Finally, an answer within a Levenshtein distance of 1 (for targets of 8
characters or more, distance 2) is reported as a near miss and offered for
self-assessment rather than marked wrong outright.

`alt_target` and `alt_native` entries are each run through the same pipeline;
matching any one of them is a match.

---

## A YAML trap worth knowing about

YAML resolves the bare words `no`, `yes`, `on`, `off`, `true` and `false` to
**booleans**, not strings. This bites romanisation decks immediately — the
hiragana `の` romanises to `no`:

```yaml
- id: ja-en-hiragana-025
  target: の
  native: no          # WRONG: parses as the boolean false
  native: "no"        # correct
```

The same applies to values that look numeric: a card whose target is `007` or
`1.0` will arrive as a number. **Quote any value that is not obviously prose.**

`tools/validate_decks.py` detects both cases and says so explicitly. This is
the main reason deck validation runs in CI rather than being left to reviewers
to spot by eye.

---

## Licensing deck content

Decks are **CC BY-SA 4.0**, with attribution
([ADR-0040](ADR-0040-Decks-Are-Cc-By-Sa); owner, 2026-10-13, #506:
"Relicense decks to CC BY-SA"). Every deck in the repository declares
`license: "CC-BY-SA-4.0"`, and so does the deck template. The app's code
stays GPL-3.0, and the pictures stay Noto Emoji under Apache-2.0.

```yaml
license: "CC-BY-SA-4.0"
```

Only contribute content you may legally relicense under CC BY-SA 4.0.
Wordlists derived from copyrighted textbooks or commercial courses **are not
acceptable** even when reworded. Good sources are public-domain frequency
lists, Wiktionary (CC BY-SA 4.0), counts from Wikipedia (CC BY-SA), Tatoeba
(CC BY 2.0 FR, attribution per sentence) and original work. Recordings from
Wikimedia Commons each keep their own licence and speaker credit.

- **Data from outside names its source, per item** (owner: "Per item"). An
  item has its own `source`: for Wiktionary, the entry's page and nothing
  else (owner, 2026-10-16, #518: "Link only"). A deck's own `source` names
  a source the whole deck draws on.
- **CC0 content already given stays usable,** because CC0 allows it.
- **The app credits the sources.** Settings > Your languages > Sources names CC BY-SA 4.0 for
  deck content, and credits Wiktionary, Wikimedia Commons, Wikipedia and
  Tatoeba when a deck's source names them.
- **The validator accepts any SPDX identifier** in `license`, so a deck a
  learner adds from a file may carry its own. It does not yet check that an
  item taken from a source carries its attribution. It does check the
  shape of a `source` that names Wiktionary: exactly
  `https://en.wiktionary.org/wiki/<word>`, nothing after the word (owner,
  2026-10-17: "Wiktionary source shape").

See also: [Deck-Building-Guide](Deck-Building-Guide) · [Home](Home)
