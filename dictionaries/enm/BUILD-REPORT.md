# Build report: Middle English dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Middle%20English/kaikki.org-dictionary-MiddleEnglish.jsonl`, 72162589 bytes, Last-Modified Fri, 30 Oct 2026 23:30:05 GMT, fetched 2026-12-04; 56687 lines read, 54590 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 1059 sentences read, 1003 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 14.6 s | 80.9 MB |
| convert | 2.6 s | 127.3 MB |
| link examples | 1.2 s | 104.6 MB |
| normalise | 0.6 s | 98.2 MB |
| validate entries | 0.3 s | 21.0 MB |
| build | 1.2 s | 108.3 MB |

## Counts

* Entries: 8695; forms rows: 85882; search keys: 62984; English gloss words: 12597.
* From the converter: {'records_read': 54590, 'entries': 8695, 'form_rows_added_from_form_records': 769, 'form_records_already_in_table': 40925, 'form_records_unresolved': 3097, 'senses_bare_form_pointer': 47}

## Size

* Pack: 1378720 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 166355}.
* By part (bytes): {'e': 959972, 'i': 266256, 'NOTICE.md': 2304, 'manifest.json': 10189, 'g': 139663, 'LICENSE.txt': 336}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8695 | 100.0% |
| `p` | 8695 | 100.0% |
| `s` | 8695 | 100.0% |
| `g` | 1 | 0.0% |
| `fm` | 7587 | 87.3% |
| `ex` | 353 | 4.1% |
| `ety` | 7885 | 90.7% |
| `rel` | 1229 | 14.1% |
| senses with an example | 118 of 18970 | 0.6% |
| senses with tags | 4707 of 18970 | 24.8% |
| senses with synonyms | 712 of 18970 | 3.8% |
| entries with any example (sense or Tatoeba) | 448 | 5.2% |

Examples: {'pairs_read': 1003, 'pairs_blocked': 28, 'pairs_blocked_by_reason': {"the word 'horesone'": 8, "the word 'tatoeba'": 3, "the word 'shit'": 3, "the word 'pussy'": 3, "the word 'whore'": 2, "the word 'swyve'": 2, "the word 'sex'": 2, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 1, "the word 'sluts'": 1, "the word 'horesones'": 1, "the word 'shitty'": 1, "the phrase '\\\\b(?:hym|him|hir|her|hem|them|me|my|thy|thi) ?-?(?:self|selven|selue|selfe|selve|seluen) (?:\\\\w+ ){0,2}(?:sle[ea]?n?|slow\\\\w*|slayn|kill\\\\w*|hang\\\\w*|honge\\\\w*|dreynt\\\\w*|drown\\\\w*|strangl\\\\w*)'": 1}, 'pairs_in_length_range': 920, 'pairs_linked_to_an_entry': 595, 'links_dropped_translation_does_not_say_the_gloss': 1698, 'entries': 8695, 'entries_sensitive_without_tatoeba': 16, 'entries_with_tatoeba_examples': 353, 'entries_with_a_wiktionary_sense_example': 102, 'entries_with_any_example': 448, 'share_entries_with_any_example': 0.0515, 'entries_by_number_of_tatoeba_examples': {'1': 191, '2': 64, '3': 98}}

Links to words the pack lacks, dropped: 1183.

## Skipped by the converter, by reason

* 5027: sense dropped: tagged rare (e.g. word, abay, abay, abbey, abreggen)
* 3097: form not kept: its base word is not an entry (e.g. abit -> abide, on -> a, accordable -> acordable, five -> fyve, are -> aren)
* 2827: form dropped: not in the language's script (e.g. -, -, 2, -, -)
* 1022: record dropped: no usable sense (e.g. abay, abstractly, o, fere, mars)
* 22: sense dropped: tagged derogatory (e.g. sot, mare, colt, dogge, conventicle)
* 17: sense dropped: no gloss (e.g. dene, mesure, sille, yfere, sithe)
* 12: sense dropped: tagged vulgar (e.g. swyven, pissen, pissen, pisse, ters)
* 5: example dropped: a blocked word, link or number (e.g. late, willen, somdel, delitable, nempne)
* 3: sense dropped: tagged misspelling (e.g. peter, noctiluca, totwne)
* 2: sense dropped: tagged hypercorrect (e.g. forster, drynesch)
* 1: sense dropped: tagged nonstandard (e.g. ifallen)

## Not covered by the engines

* 8695: no ipa engine configured (e.g. cat, word, pound, may, day, Monday, Wednesday, Thursday, Friday, noun)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
