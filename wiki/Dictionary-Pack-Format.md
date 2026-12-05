# Dictionary pack format

Source of truth: this wiki page. Format version **1**. The plan is [Plan-Dictionary](Plan-Dictionary); the tools that write a pack are `tools/dictionary_*.py` ([Deck-Tools](Deck-Tools) style, stdlib and PyYAML only); `tools/dictionary_pack.py` is the reference reader, and the app's reader is written against this page and that file, not against the builder.

A pack is the dictionary of one language: a folder `dictionaries/<lang>/` on the `decks-live` branch, with an entry in `dictionaries/index.json`. It is built by tools from open sources and never typed or edited by hand. The pack is published under **CC BY-SA 4.0**; the folder carries `NOTICE.md` and `LICENSE.txt`, apart from the app code and the deck licences.

## Files

| File | What | Read when |
|---|---|---|
| `manifest.json` | Small (under 100 KB for Spanish): everything a reader needs except the data | Once, on open |
| `e0000.jsonl.gz`, `e0001...` | **Entry shards**: 1,000 entries each (config `pack.shard_entries`), one JSON object per line, in collation order | An entry opens: only its shard |
| `i0000.tsv.gz`, ... | **Index shards**: sorted (UTF-16 code unit order) search keys with the entries they find (headwords and forms) | A search: one shard per key |
| `g0000.tsv.gz`, ... | **Gloss index shards**: sorted English words with the entries whose glosses hold them | An English search |
| `NOTICE.md`, `LICENSE.txt` | Licence and credits | The Sources screen |

Every `.gz` file is plain gzip (stdlib), written with no file name and no time, so the same input gives the same bytes. Each file is under 20 MB (config `pack.budget_file_bytes`) and the whole pack under its budget (Spanish: 40 MB); the build fails above either.

Nothing is loaded whole. A reader opens the manifest, finds the one index shard a key belongs to by binary search on the shards' `first` keys, reads it, and reads the entry's own shard. Measured on the Spanish pack: a lookup reads one index shard (about 25 ms in Python).

## Entries and numbers

An **entry** is a base word of one part of speech. Entries are numbered `0 ... entries-1` in collation order over the whole pack; the number `n` is stable inside one pack version only (use the entry's `id`, `headword#pos`, for anything that must last: a content report, a link). Entry shard `k` holds entries `n .. n+count-1` (`manifest.entries[k].n` and `.count`); entry `n` is line `n - shard.n` of its shard (binary search `entries[].n`).

Inflected forms are **not entries** (owner decision, 2026-12-02). Each form is a row of its base word's `fm` table and a `f` row in the index that lands on the base word.

## Entry object

One JSON object per line. Short keys; a field that is empty is absent.

| Key | Type | Meaning |
|---|---|---|
| `h` | text | Headword, NFC |
| `p` | text | Part of speech: `noun verb adj adv pron det art prep postp conj intj num part contr phrase proverb` (the config's list), and `char` (shown as "character"; a Chinese character page, config `filters.pos` map `character: "char"`; *pending tool PR*) |
| `g` | text | Gender letters of `m f n`, sorted by that order (`m`, `f`, `mf`) |
| `ipa` | text | Broad IPA from the app's engine, no slashes |
| `ph` | text | Narrow IPA in square brackets, from the language's phonetic rules |
| `rd` | text | Reading in Latin letters (only languages whose engine gives one and it differs from `h`). *Pending tool PR:* with config `engines.reading_source: "head_template"` (Japanese) it is Wiktionary's reading, in kana (any script), `field_sources.rd` is `w`, and it is indexed as written only (see Reading keys) |
| `hf` | list of text | Other script forms of the headword (Hindustani's second script; *pending tool PR:* Chinese Traditional spellings of a Simplified headword, and Simplified pages that redirect to it); each is also a search key, indexed as written and with its combining marks removed (see Reading keys) |
| `s` | list of sense | At least one; see below |
| `fm` | list of `[form, tagset]` | The forms table; `tagset` is an index into `manifest.tagsets` |
| `ex` | list of example | Example sentences that are not tied to one sense (Tatoeba's, at most 3, short and common first); a sense's own examples (Wiktionary's) are in `s[].ex` and come first on screen |
| `ety` | text | Etymology, cut to a sentence end |
| `rel` | object | `rel` (related), `der` (derived) and `ant` (antonyms), lists of headwords **that are entries of this pack** (a link to a word the pack lacks is dropped by the build) |

**Sense:** `g` gloss (the English gloss; a gloss with a parent reads `parent: child`); `t` tags (register, region, topic: `colloquial`, `Mexico`, `anatomy`; text as the source writes them); `ex` examples; `syn` synonyms (headwords of the pack).

**Example:** `{"t": text, "tr": its English translation, "s": source code}`; for Tatoeba (`s` is `t`) also `id` and `by` (the sentence's id and contributor) and `tid` and `tby` (its translation's), the credit CC BY 2.0 FR needs. Tatoeba sentences are linked to entries by the words they hold (the headword, or a row of the forms table; a headword match wins over a form match; see `tools/dictionary_examples.py`); a sentence says nothing about which sense it shows, so they are entry-level.

**Forms row:** `["pies", 3]` with `manifest.tagsets[3] == ["plural"]`. Tags are the source's grammar tags (`first-person`, `present`, `singular`, `subjunctive`, ...), sorted. A reader prints a row as the form and its tags, and a redirect as "pies is a form of pie". ***Pending tool PR 2:*** with config `filters.forms_info_only_tags` (Chinese `["classifier"]`), a row whose tag set holds one of those tags (compared as lower-case tag words, like the dropped tags) is **shown in the entry but is not a search key**: it has no `f` index row, and `manifest.search.forms_info_only_tags` lists the tags so the validator and a reader know why. No row shape changes (the row is still `[form, tagset]`), so an older reader displays it as before; a reader never needs the list to look anything up, only to check an index. Entry-linking of Tatoeba sentences ignores such rows too.

## Search keys

The **key** of a text is made in these steps, in this order. A reader folds the learner's text the same way, and the validator computes the same keys as the build.

1. Unicode **NFKD**.
2. ***Pending tool PR 2:*** **lower map** (only if `manifest.search.lower_map` exists, an object text to text): applied exactly like the fold map of step 5 (keys are NFKD, so the Turkish `İ` is the key `I` plus U+0307; scan from the left, longest key first, one pass), but **before** lower case, for the letters whose lower case is not the language's (Turkish, Azeri, Crimean Tatar: `{"I": "ı", "İ": "i"}`, so `ISPARTA` is `ısparta` and `Işık` is `ışık`, where Python and Dart would give `isparta` and `i̇`...). It applies whether or not `lowercase` is true.
3. **Lower case** (only if `manifest.search.lowercase`).
4. ***Pending tool PR:*** **kana fold** (only if `manifest.search.kana_fold` is true): every character from U+30A1 to U+30F6 (katakana) becomes the character 0x60 lower (hiragana). Half-width katakana were made full-width by step 1.
5. ***Pending tool PR:*** **fold map** (only if `manifest.search.fold_map` exists, an object text to text): scan the text from the left; at each position take the longest key that matches there (keys are NFKD, so `ö` in the config matches `o` plus U+0308), write its value and continue after the matched text; the written value is not scanned again; a character with no key stays. Example: `{"ß": "ss", "ł": "l", "ς": "σ", "ي": "ی", "ك": "ک", "ى": "ی"}`.
6. ***Pending tool PR:*** **drop characters** (only if `manifest.search.drop_chars` exists, a list of text): every occurrence is removed (Persian: U+200C, the zero-width non-joiner).
7. **Strip marks** (only if `manifest.search.strip_marks`): every character with a non-zero combining class is removed (an Indic vowel sign has class 0 and stays; Arabic points, Latin accents and the Japanese dakuten U+3099 are removed).
8. **NFC**.

(Numbering of 2026-12 tool PR 2: the lower map took step 2, so the later steps moved down by one; the order of the steps that existed is unchanged.) A manifest without the optional keys of steps 2, 4, 5 and 6 folds exactly as before they existed (steps 1, 3, 7, 8). Spanish strips marks (so `nino` finds `niño`); a language whose marks are letters (the Indic scripts) sets `strip_marks` false. The keys are compared by **UTF-16 code unit** (big-endian code units, the order of Dart's `String.compareTo` and JavaScript's `<`; Python's own `str` order is by code point and differs only above U+FFFF, so the tools sort with `dictionary_lib.ukey`). The shards are sorted in that order and `first` is compared in it. The app may rank an exact accented match above its folded siblings: the entry has the true headword.

**Reading keys.** An entry's Latin reading `rd` is indexed under two keys: the reading folded as above, and the reading with its marks removed whatever `strip_marks` says (a reading is Latin text with diacritics, `bhāt`, `pôṛe`, that a learner types without them, `bhat`, `pore`; `dictionary_lib.reading_keys`). Where marks are stripped anyway the two are one key. The same rule applies to each `hf` spelling (`dictionary_lib.other_script_keys`): it is indexed as written and with its combining marks removed (NFD, drop category Mn, NFC), so the unpointed `پانی` finds an entry whose `hf` is the pointed `پَانِی`; where marks are stripped anyway the two are one key, and the validator computes the same keys as the build. Headword keys are not changed (an Indic vowel sign is a letter). Forms rows have no reading of their own, so a form is found by its script, not by a typed reading. *Pending tool PR:* a reading with letters but none of them Latin (Japanese kana) is indexed under **one** key, the reading as the language folds it with the marks kept (stripping them would turn が into か); with `kana_fold` a query in hiragana or katakana finds it.

**Index shard lines:** `key<TAB>h<TAB>f`, each of `h` and `f` a comma-separated list of entry numbers (possibly empty): `h` the entries whose headword (or `hf`, or `rd`) has this key, `f` the entries whose forms table has a row with this key (the key of the headword itself is not repeated in `f`). A form that is also a headword (`casa`, a noun, and `casa`, a form of `casar`) has both lists. `manifest.index[k]` has the shard's `first` key and key count; the shard for a key is the last one whose `first` is not above it; a prefix search continues into following shards while keys start with the prefix.

**Gloss shard lines:** `word<TAB>n,n,...`, English words (folded as above but **without step 2**: `search.lower_map` maps the language's own letters and would break English, so `Island` is `island` in a Turkish pack; a reader folds an English query the same way, *pending tool PR 2*; three letters or more, without stop words, parenthesised text ignored) from the first three senses' glosses, best first (an earlier sense, a shorter gloss, a one-word headword), at most 60 entries per word.

**Order of a search** (as `dictionary_pack.Pack.search`): exact headwords, exact forms (landing on the base word), headword prefixes, then English glosses.

## Manifest

| Key | Meaning |
|---|---|
| `format` | 1; a reader refuses a major number it does not know |
| `language`, `name` | Code and English name |
| `version` | The source dump's date (`YYYY-MM-DD`): a pack is versioned by its sources; an unchanged language is not rebuilt |
| `state` | `complete` or `partial` |
| `reviewed` | `false` until a native reviewer has read the spot-check sheet (the app shows "not yet reviewed") |
| `licence`, `licence_url`, `min_app` | The pack's licence and the oldest app that reads it |
| `sources` | Source table by code: `w` Wiktionary (name, via kaikki.org, licence and its link, the extract's URL, `page_url` template with `{title}`, `dump` date, `adapted: true`), `e` the app's engines; stage 2 adds `t` Tatoeba (`page_url` template with `{id}`) (Wikidata `d` is reserved: measured and not used for Spanish, see the build report) |
| `field_sources` | Entry field to source code: where each field comes from (`s.ex` is a sense's examples, `ex` the entry's). An example names its own `s`. This is the per-field attribution the entry screen's footer prints |
| `search` | `strip_marks`, `lowercase`, and, only when the config has them (*pending tool PR*): `kana_fold`, `fold_map`, `drop_chars` (see Search keys); *pending tool PR 2:* `lower_map` (Search keys, step 2) and `forms_info_only_tags` (Forms row) |
| `alphabet`, `jump` | The language's letters in order, and `[{l, n}]`: the first entry of each letter (`#` for others), so the app needs no collation of its own |
| `sort` | Only when the config's `collation.sort` is not `alphabet`: `codepoint-nfc`, `nfd` or (*pending tool PR 2*) `vi`. It is the key the entries are in order by, and the validator's order check uses it. Absent means `alphabet`, so existing packs do not change |
| `counts` | `entries`, `forms`, `index_keys`, `gloss_words` |
| `tagsets` | The distinct forms tag lists, most used first |
| `entries`, `index`, `gloss` | Shard lists: `f` file, `bytes`, `sha256`, and `n`, `count`, `first` (headword) for entries; `first` key and `keys` for the others |

## Index of packs: `dictionaries/index.json`

Beside the deck index, generated by `tools/dictionary_index.py index --root dictionaries` and checked in CI. Per language: `name`, `version`, `state`, `reviewed`, `words`, `forms`, `licence`, `licence_url`, `min_app`, `sources` (each source's name, licence and dump date), `format`, `bytes` (the download size) and `files`: every file with `path` (relative to `dictionaries/`), `bytes` and `sha256`, so a downloader can verify each. `min_app` is a placeholder until the Words tab is released.

## Attribution

Every entry is Wiktionary's work, adapted (shortened, filtered, re-arranged) by the tools: its page is `sources.w.page_url` with the headword for `{title}`, which lists the authors; the extract carries no page revision, so the dump date is the version. Pronunciation (`ipa`, `ph`, `rd`) is the app's own engines' output, never Wiktionary's. Tatoeba examples carry the sentence `id` and author `by` and its translation's `tid` and `tby`, and are CC BY 2.0 FR; the NOTICE credits Tatoeba and its contributors. The Sources screen and [Sources-and-Attributions](Sources-and-Attributions) carry the same lines.

## The config (`tools/dictionary_langs/<code>.yaml`)

The only input an agent supplies for a language; Spanish is `es.yaml`. Blocks: `language`, `name`, `scripts` (Unicode script prefixes a headword's letters must belong to); `pack` (licence, `min_app`, shard sizes, budgets); `sources` (each source's kind, URL, licence, page URL template); `filters` (`pos` map from the source's parts of speech to codes, sense and form tags dropped, and caps: senses, examples, forms, related words, etymology length; optional `form_strip`, regular expressions cut from a form's text, and `forms_in_script`, drop a form with a letter outside `scripts`, for a source that writes notes or romanisations in its forms; optional `script_forms`, a list of `{tag, scripts}`: a form row with that tag (matched case-insensitively) whose letters are all in the listed script prefixes becomes an other-script spelling of the headword (the entry's `hf`, NFC, deduplicated, in the source's order, not a forms row), and a tagged row that fails the script test is dropped and counted in the convert report; the spelling is the source's own, never transliterated or generated, and with or without vowel marks as given, which the report counts for native review); `engines` (`ipa: "transcribe"`, `phonetic_rules`, `reading`, `variety`); `collation.alphabet` and the optional `collation.sort` (`alphabet`, the default: the letters in order, an unlisted character by its initial only; `codepoint-nfc`: the NFC headword's code points, for precomposed Hangul; `nfd`: the NFD headword's code points; the jump letters always come from `alphabet`); `search`; `checks` (test searches the built pack must answer). A new language is a copy of a similar config with its own values; the recipe is [Dictionary-New-Language](Dictionary-New-Language) (written from the Bengali proof run).

## Pipeline

`dictionary_run.py <lang> --work W --out O` runs, and stops at the first failing gate: `dictionary_fetch` (stream the source, keep a lean extract, record versions), `dictionary_convert` (entries, forms as rows, filters, report of skips), `dictionary_examples` (Tatoeba sentences linked to entries, when the config has a `tatoeba` source), `dictionary_normalise` (IPA and reading from the engines, report of what they could not cover), `dictionary_validate` (entry gates), `dictionary_build` (the pack, the budget), `dictionary_validate --pack` (the pack gates and the test searches), and a spot-check sheet. `dictionary_validate.py --all dictionaries` is the decks-live CI step: every pack against its config, and the index against the packs. The work folder holds each step's report with wall time and peak memory.

***Pending tool PR 2:*** `dictionary_validate.py --all dictionaries --index {check,skip}`. `check` (the default, today's behaviour) also compares `dictionaries/index.json` with what `dictionary_index.py index` would write; `skip` validates every pack the same way but does not compare the index. decks-live CI passes `--index skip` on every event (the index is regenerated by the `Dictionary index` workflow after a merge, so a PR is never failed or conflicted by it); only that workflow runs with `check`, after it has regenerated the index. The flag exists only once main's tools carry it, since decks-live CI lays main's tools over its checkout.

**Optional config keys (pending tool PR).** Every one is optional; absent, the tools behave as before and a rebuilt pack is byte-identical.

* `filters.target_fold: "search" | "marks"`, `filters.target_equiv: [[a, b], ...]`: a form-of target no headword is spelled like is looked up by the language's search key (`search`), or by that key with the combining marks removed even where `search.strip_marks` is false (`marks`: Russian stress U+0301, Arabic harakat, Sanskrit accents; nukta and virama stay); `target_equiv` makes listed spellings one (Nepali `[["ं", "ँ"]]`). Used for the lookup only, never for a headword; exact first, and a folded key is taken only when it is one headword's. `filters.form_strip` is applied to the target before the lookup.
* `filters.headword_form: {tag, scripts}` (Chinese): a form row with that tag (case-insensitive), written in those scripts, becomes the headword, and the page title an `hf` spelling (so the Traditional title of a lemma is `hf` of its Simplified entry). A record with a `redirects` list and no senses (a Simplified single-hanzi soft-redirect page) becomes an `hf` of every entry it points at. Forms tagged Traditional-Chinese are variants, not `hf`.
* `filters.headword_drop` (regular expressions on the headword), `filters.drop_gloss_patterns` (on a sense's first gloss: the sense is dropped), `filters.no_forms_pos` (these parts of speech keep no forms table), `filters.form_split: {separator: " - "}` (text or list of text: a joined row becomes several rows with the same tags), all counted in the convert report. Always on: a form row with an `error-` tag is dropped, an `error-` sense tag is removed, a form with a combining mark right after a space is dropped, a leading U+FEFF is cut from headwords, forms and targets. The config's tag lists are lower-cased when loaded.
* `engines.ipa_input: "stressed_form"` (the canonical form row that is the headword plus marks, e.g. Russian stress, is the engine's hint), `engines.ipa_hint: "head_template_tr"` (the head template's romanisation is the engine's hint): hints only, never shipped. `engines.reading_source: "head_template"` (Japanese): `rd` is the head template's first argument when it is pure kana, else the ruby of the form row that is the headword; the IPA is made from it.
* `examples.tatoeba.segmenter: "longest-match"`: for a script without spaces, a sentence is cut into the longest headwords and forms of the pack before linking.
* `gates.strict_tr: true`: an example translation that holds IPA in brackets or slashes is an error instead of a warning (the validator counts such translations as warnings by default). The key is `gates`, not `checks`: `checks` is the list of test searches.

**Optional config keys (pending tool PR 2).** All optional; absent, output is byte-identical (the Spanish, Bengali, Tamil and Hindustani fixture builds are unchanged).

* `search.lower_map: {"I": "ı", "İ": "i"}`: fold step 2 (above), in `fold()`, in the word splitter (`dictionary_lib.words`, so example linking and block-list matching see `ısparta`), in the block matcher, in the collator (the headword is mapped before lower case, so `Işık` sorts under `ı`), in the manifest, in the validator and in `dictionary_pack.py`.
* `search.word_joiners: ["׳", "״", "־", "'", "\""]`: characters the word splitter keeps **inside** a word when a letter (or a mark that follows one) is before and a letter after, as it does for U+200C with `drop_chars`: Hebrew geresh U+05F3, gershayim U+05F4, maqaf U+05BE, apostrophes. `צה"ל` and `ג'ינס` are one word each for example linking and for block-list matching, so the block word `אנס` does not hit `צ'אנס`. Elsewhere the character is a separator as before. Tool-side only: not in the manifest and not part of the search key (a reader needs nothing).
* `filters.target_first_alternative: "\\"` (YAML double-quoted: one backslash): a form-of or alt-of target that lists alternatives (`a\b`) is its first alternative; counted in the convert report.
* `filters.max_forms_by_pos: {verb: 2000}`: the forms cap for those parts of speech (keys are values of `filters.pos`), overriding `max_forms`; others keep `max_forms`. No gate or constant caps forms per entry, so 2,000 is allowed; only the config's `pack.budget_pack_bytes` and `budget_file_bytes` bound the size (check them for Turkish, Hungarian, Finnish).
* `filters.keep_sense_tags: ["cantonese"]`: only senses (form-of and alt-of senses too) carrying at least one of these tags (lower case, as a tag or a word of a tag, like `drop_sense_tags`; sense `tags` and `raw_tags`) are kept; a record with no such sense is dropped ("record dropped: no sense with a kept tag" in the convert report). For Cantonese from the Chinese extract.
* `filters.gloss_form_of: [{pattern: "^((?:(?! of ).)+) of (\\S+)$", prefixes: ["third-person singular", "plural"]}]`: a sense with no `form_of` or `alt_of` whose first gloss matches the pattern (group 1 the description, group 2 the base word) and whose description (lower case) is one of the `prefixes` or starts with one at a word boundary (no `prefixes` key: any description) is not a sense but a form row of the base word, exactly as a `form_of` sense becomes one (the same lookup, drop tags and counts); the row's tags are the sense's tags plus the description, as one tag (`third-person singular single-possession possessive`), sorted. A description that holds ` of ` is refused ("plural of a piece of cake" stays a sense), the description is lower-cased for the tag, trailing `. , ; : )` are cut from the base word, and a group that took no part in the match means no conversion. A base word that is not an entry drops the sense, counted ("form not kept: its base word is not an entry"). For Hungarian's possessive forms.
* `collation.sort: "vi"` (Vietnamese): the table `dictionary_lib.SORT_TABLES["vi"]`. Primary: the letters in the order `a ă â b c d đ e ê f g h i j k l m n o ô ơ p q r s t u ư v w x y z`, where a base letter with a breve, circumflex or horn is its own letter; secondary: the tone marks of the letters, left to right, in the order none (ngang), grave (huyền), hook above (hỏi), tilde (ngã), acute (sắc), dot below (nặng): `a à ả ã á ạ`. Spaces and punctuation do not count; a letter missing from `collation.alphabet` (`f j w z`) has the jump letter `#`. The app does not sort: it reads the shard order and `jump`.
* `filters.forms_info_only_tags: ["classifier"]`: see Forms row above.
* `tools/dictionary_block_en.yaml` adds `naked nude breasts fondled virgin drowned cunnilingus` as whole words (so `Virgin Mary`, `virgin olive oil`, `naked eye` and `drowned` in any use block an example's translation: deliberate over-blocking, the list is a whole-word list; `breast`, `nudity`, `drown`, `sexton` are not listed).

**App side (pending tool PR).** Fold with the eight steps above (*pending tool PR 2*: the lower map is step 2); label `char` as "character"; hide any tag that starts with `error-` (older packs may carry one); show `rd` in any script, with its source `w`; show `hf` spellings in any script; a hiragana or katakana query matches either (step 3).

**Gloss cleaning (convert).** Every sense gloss passes a language-neutral cleaner before it is cut to 300 characters: a wiki link `[[a|b]]` becomes `b`, `[[a]]` becomes `a` (anchors with `#`, `[[:Category:x|y]]` and nested links included), the template residue `_((X))` becomes ` (X)`, repeated spaces collapse and the ends are trimmed. A gloss that still holds `[[`, `]]`, `{{` or `}}` is dropped, the sense with it, and counted in the convert report's `skipped` under "gloss holds unparsed markup". A gloss with none of this residue is left exactly as the source wrote it. The report's stats also count `senses_bare_form_pointer`: kept senses whose gloss is only a pointer such as "inflected form of -a"; they are not dropped, the count is for deciding later.

See also: [Plan-Dictionary](Plan-Dictionary) · [Sources-and-Attributions](Sources-and-Attributions).

## Wikidata lexemes: measured for Spanish, not used

Measured 2026-12-03 on `latest-lexemes.json.bz2` (dump of 2026-12-02, 497,650,322 bytes, streamed in 174 s, never stored): 1,776,330 lexemes, 68,385 of them Spanish (language Q1321). Of those, 43,057 have a lemma equal to a headword of the pack. What they would add that Wiktionary lacks is small: forms not already in the pack's tables for 2,208 lexemes (5,596 forms, against 1.5 million in the pack), English glosses for 3,226 lexemes (Wiktionary has senses for all 105,533 entries), and a lexeme id (a link out) that the app does not show. Grammatical features are Q-ids needing a mapping table per language, and lexeme and entry match only by lemma and part of speech. The value is low and the noise (a second source's senses and forms to reconcile) is real, so the pack does not use Wikidata and the `d` source code stays reserved. Revisit for a language whose Wiktionary extract is thin.

## Examples are filtered, and linked with care

No example sentence ships unfiltered (Wiktionary's and Tatoeba's alike), and a sentence is attached to an entry only when the link is safe.

- **Block lists.** The config's `examples.block_words` (whole words after lower-casing and removing accents) and `examples.block_patterns` (regular expressions searched in each word) cover sexual and explicit terms, slurs, obscenities, explicit violence against persons (rape, suicide), self-harm and cruelty (hanging, strangling, "quitarse la vida", "kill yourself") and the word Tatoeba; phrases whose words are all ordinary go in `examples.block_phrases` (regular expressions searched in the whole folded sentence; the English list has a `phrases` key too); the translation is checked against the shared English list `tools/dictionary_block_en.yaml`. A sentence with an e-mail address, a link (a scheme or `www` form, or a bare domain under a generic top-level domain or one of the config's `examples.link_tlds`), or more than `examples.max_digits` digits is dropped too. Ordinary words (`matar`, `huevos`) are left alone. The converter applies this to Wiktionary's examples, the example step to Tatoeba's, and `dictionary_validate` proves none is left in an entry set or a pack (the gate reads the same config).
- **Sensitive entries.** An entry with at least `examples.sensitive_share` of its senses dropped for a `sensitive_tags` tag (vulgar, slur, derogatory, offensive, pejorative), or a headword the block list refuses, is marked `sx` in the work files and gets no Tatoeba example. `sx` is not in the pack. A word with one vulgar sense among many (`para`, `perro`) is not sensitive.
- **Linking.** A headword match is taken first and blocks a form reading of the same word; a form matches only when exactly one entry holds that form (`pies` of `pie` and `piar` links to neither); a word inside a longer matched phrase is not linked on its own; a lone word of a part of speech in `examples.tatoeba.skip_pos` (interjections, particles, determiners, phrases, contractions) is never linked by itself. A sentence does not say which sense it shows, and an unambiguous form can still be a different word than the sentence means: the examples are illustrations, not a proof of the sense. Three more rules raise precision (`examples.tatoeba.require_gloss_match`): the English translation must hold a content word of one of the entry's glosses (up to a regular ending), so a sentence is tied to the sense it is shown with; a capitalised token (a name, or a sentence's first word) is never linked to a lower-case headword; and of several sentences, one holding the word once is preferred. The pilot measured 2 clearly wrong links and 3 sense-order mismatches in a hand-checked sample of 100 (Spanish), at 15.7% of entries with an example.
- **Licence.** Tatoeba sentences remain under CC BY 2.0 FR; the pack's CC BY-SA 4.0 does not relicense them (stated in NOTICE.md).
