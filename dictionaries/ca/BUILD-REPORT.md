# Build report: Catalan dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Catalan/kaikki.org-dictionary-Catalan.jsonl`, 247179824 bytes, Last-Modified Fri, 30 Oct 2026 23:13:28 GMT, fetched 2026-12-05; 198685 lines read, 195933 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 11019 sentences read, 4271 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 30.3 s | 82.3 MB |
| convert | 12.1 s | 457.0 MB |
| link examples | 6.1 s | 345.3 MB |
| normalise | 2.5 s | 335.7 MB |
| validate entries | 1.5 s | 24.7 MB |
| build | 5.6 s | 324.4 MB |

## Counts

* Entries: 31590; forms rows: 282139; search keys: 220747; English gloss words: 26012.
* From the converter: {'records_read': 195933, 'entries': 31590, 'form_rows_added_from_form_records': 1722, 'form_records_already_in_table': 168719, 'form_records_unresolved': 11231, 'senses_bare_form_pointer': 45}

## Size

* Pack: 3605224 bytes in 42 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 263984}.
* By part (bytes): {'e': 2565488, 'i': 750537, 'NOTICE.md': 2275, 'manifest.json': 22611, 'g': 263984, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 31590 | 100.0% |
| `p` | 31590 | 100.0% |
| `s` | 31590 | 100.0% |
| `g` | 21182 | 67.1% |
| `fm` | 28505 | 90.2% |
| `ex` | 1866 | 5.9% |
| `ety` | 25112 | 79.5% |
| `rel` | 3661 | 11.6% |
| senses with an example | 1316 of 42912 | 3.1% |
| senses with tags | 14384 of 42912 | 33.5% |
| senses with synonyms | 7540 of 42912 | 17.6% |
| entries with any example (sense or Tatoeba) | 2774 | 8.8% |

Examples: {'pairs_read': 4271, 'pairs_blocked': 44, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 12, "the word 'ass'": 3, "the word 'merda'": 2, "the word 'dick'": 2, "the word 'puta'": 2, "the word 'fuck'": 2, "the word 'cagar'": 2, 'too many digits': 2, "the word 'suicidar'": 2, "the word 'sexe'": 2, "the word 'meuca'": 1, "the word 'masturbar'": 1, "the word 'cock'": 1, "the word 'suicida'": 1, "the word 'asshole'": 1, "the word 'shit'": 1, "the word 'incest'": 1, "the word 'arse'": 1, "the word 'masturbacio'": 1, "the word 'horny'": 1, "the word 'pedofils'": 1, "the word 'faggot'": 1, "the word 'marico'": 1}, 'pairs_in_length_range': 3872, 'pairs_linked_to_an_entry': 3367, 'links_dropped_translation_does_not_say_the_gloss': 10305, 'entries': 31590, 'entries_sensitive_without_tatoeba': 114, 'entries_with_tatoeba_examples': 1866, 'entries_with_a_wiktionary_sense_example': 1097, 'entries_with_any_example': 2774, 'share_entries_with_any_example': 0.0878, 'entries_by_number_of_tatoeba_examples': {'1': 971, '2': 317, '3': 578}}

Links to words the pack lacks, dropped: 7853.

## Skipped by the converter, by reason

* 11231: form not kept: its base word is not an entry (e.g. aberrant -> aberrar, de -> dar, de -> dar, van -> anar used to form periphrastic past, is -> i)
* 1558: form dropped: the source marked it with an error- tag (e.g. jo, mi, em, m’, -me)
* 421: record dropped: no usable sense (e.g. ab, y, color, dat, port)
* 318: sense dropped: tagged archaic (e.g. color, color, port, humor, for)
* 127: sense dropped: tagged obsolete (e.g. ab, y, dat, dar, do)
* 93: sense dropped: tagged vulgar (e.g. cul, merda, figa, cony, cony)
* 76: sense dropped: tagged derogatory (e.g. mec, mec, puta, tropa, puto)
* 22: sense dropped: no gloss (e.g. mencionar, vindicar, encerrar, persignar, plastre)
* 18: sense dropped: tagged rare (e.g. port, neula, trota, ateista, miliard)
* 16: sense dropped: tagged proscribed (e.g. lo, pues, pues, bueno, bueno)
* 16: example dropped: a blocked word, link or number (e.g. verge, verge, acabar, broc, jeure)
* 10: sense dropped: tagged nonstandard (e.g. basta, 1er, faltos, domés, prous)
* 3: sense dropped: tagged misspelling (e.g. estandarizar, estàn, estandaritzar)
* 2: sense dropped: tagged pejorative (e.g. element, llatinòrum)
* 2: record dropped: headword not in the language's script (e.g. &, 1ª)
* 2: sense dropped: tagged offensive (e.g. manicomi, ofensiu)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
