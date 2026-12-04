# Dictionary: Hindustani

Source of truth: this wiki page. The Hindustani dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Devanagari, the first script of the Hindustani entry in `assets/languages.yaml` (owner, 2026-12-04: headwords and forms in the first script only, even where the learner reads the other; all meanings in English). `scripts: ["DEVANAGARI"]`, `forms_in_script: true`, `engines.reading: false`. The Perso-Arabic (Urdu) script is never a headword: it is carried only as the **sourced** other-script spelling of the entry (`filters.script_forms`, the `Urdu` form rows of the extract, never transliterated or generated; an entry without one has none). Kaikki's `Hindi` extract holds Devanagari headwords only, so the number of Urdu-only entries skipped is 0. No romanised headword, form or search alias.

## Numbers (built 2026-12-04)

| | |
|---|---|
| Entries | 20,218 (from 35,838 Wiktionary records) |
| Forms rows | 461,067 |
| Search keys | 270,224 |
| English gloss words | 17,481 |
| IPA coverage | 20,216 of 20,218 (99.99%); the two without are the headword `ॐ`, which the engine does not read |
| Other-script spellings | 9,087 entries (44.9%) carry a sourced Urdu (Perso-Arabic) spelling, 9,201 spellings in all, 1,665 of them with vowel marks (as Wiktionary gives them); they are search keys too, and the unpointed form finds the pointed one |
| Entries with Tatoeba examples | 2,270 |
| Entries with any example (Wiktionary or Tatoeba) | 4,925 (24.4%) |
| Pack size (gzip shards, index and manifest) | 5,233,281 bytes in 32 files (about 5.2 MB) |
| Wiktionary pack | `dictionaries/hi/` on `decks-live`; config `tools/dictionary_langs/hi.yaml` on `main` |

IPA comes only from `tools/transcribe.py` and the rules file `decks/hi/hi-phonetics.yaml`; no reading field (the dictionary is in the language's own script). 

## Skipped, and why

| Count | Reason |
|---|---|
| 66,088 | form dropped: not in the language's script (the extract's romanisation rows, Latin and Urdu form rows, table markers) |
| 988 | sense dropped: tagged rare |
| 902 | form not kept: its base word is not an entry |
| 791 | record dropped: no usable sense |
| 110 / 79 / 54 / 43 / 34 / 11 / 5 / 2 | senses dropped: tagged derogatory / obsolete / archaic / vulgar / misspelling / offensive / nonstandard / proscribed |
| 20 | example dropped: a blocked word, link or number |
| 15 | sense dropped: no gloss |
| 0 | record dropped: headword not in the script (Urdu-only entries) |

## Tatoeba examples and the limits of the blocklist

Tatoeba `hin`: 16,479 sentences, 13,247 with an English pair in range, 10,349 linked to an entry, and a link is kept only when the English translation says one of the entry's glosses (`require_gloss_match`). 221 pairs are blocked: the shared English list (`tools/dictionary_block_en.yaml`) refuses sexual, explicit and self-harm sentences by their translation, and the Devanagari list below blocks them by their own words. Every Hindi sentence with a Latin letter is blocked (`[a-z]`).

The Devanagari list is derived from the data, not invented: the Hindi words that occur in at least two sentences whose English was refused and are more than half of that word's occurrences (सेक्स, बलात्कार, शिश्न, लंड, चोद-, चूत, योनि, स्तन, मैथुन, गुदा, आत्महत्या and their forms), applied as prefixes. A few ordinary words sharing a prefix lose their Tatoeba example only (स्तनधारी, चूसना). The limit: a Hindi-only obscenity whose English translation is clean is caught only if it is on the list; a native reviewer should read a sample of the sentences. No placeholder sentences ("please add the primary text") were found in the Wiktionary or Tatoeba examples.

## Checks

The pack validator passes: 9 test searches (Devanagari headwords, a conjunct, a form landing on its base word, an English gloss, and the Urdu spelling pointed and unpointed), every entry has a gloss, no dropped tag or blocked word is left in the pack, size is far under the budget. The spot-check sheet (`SPOTCHECK.md` beside the pack) is a build aid, not a sign-off.

Drops worth knowing: `error-unrecognized-form` form rows are dropped by tag; capitalised source tags in config were checked (none used, all config tags are lower case).

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-New-Language](Dictionary-New-Language) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
