# Build report: Middle English dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Middle%20English/kaikki.org-dictionary-MiddleEnglish.jsonl`, 72162589 bytes, Last-Modified Fri, 30 Oct 2026 23:30:05 GMT, fetched 2026-12-05; 56687 lines read, 54590 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 1059 sentences read, 1003 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 15.8 s | 80.8 MB |
| convert | 2.8 s | 127.8 MB |
| link examples | 1.1 s | 105.3 MB |
| normalise | 0.6 s | 98.4 MB |
| validate entries | 0.3 s | 21.4 MB |
| build | 1.7 s | 108.2 MB |

## Counts

* Entries: 8689; forms rows: 85722; search keys: 62939; English gloss words: 12593.
* From the converter: {'records_read': 54590, 'entries': 8689, 'form_rows_added_from_form_records': 811, 'form_records_already_in_table': 40881, 'form_records_unresolved': 3097, 'senses_bare_form_pointer': 47}

## Size

* Pack: 1376673 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 166393}.
* By part (bytes): {'e': 958533, 'i': 266122, 'NOTICE.md': 2304, 'manifest.json': 9715, 'g': 139663, 'LICENSE.txt': 336}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8689 | 100.0% |
| `p` | 8689 | 100.0% |
| `s` | 8689 | 100.0% |
| `g` | 1 | 0.0% |
| `fm` | 7582 | 87.3% |
| `ex` | 353 | 4.1% |
| `ety` | 7879 | 90.7% |
| `rel` | 1229 | 14.1% |
| senses with an example | 117 of 18963 | 0.6% |
| senses with tags | 4676 of 18963 | 24.7% |
| senses with synonyms | 712 of 18963 | 3.8% |
| entries with any example (sense or Tatoeba) | 447 | 5.1% |

Examples: {'pairs_read': 1003, 'pairs_blocked': 28, 'pairs_blocked_by_reason': {"the word 'horesone'": 8, "the word 'tatoeba'": 3, "the word 'shit'": 3, "the word 'pussy'": 3, "the word 'whore'": 2, "the word 'swyve'": 2, "the word 'sex'": 2, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 1, "the word 'sluts'": 1, "the word 'horesones'": 1, "the word 'shitty'": 1, "the phrase '\\\\b(?:hym|him|hir|her|hem|them|me|my|thy|thi) ?-?(?:self|selven|selue|selfe|selve|seluen) (?:\\\\w+ ){0,2}(?:sle[ea]?n?|slow\\\\w*|slayn|kill\\\\w*|hang\\\\w*|honge\\\\w*|dreynt\\\\w*|drown\\\\w*|strangl\\\\w*)'": 1}, 'pairs_in_length_range': 920, 'pairs_linked_to_an_entry': 595, 'links_dropped_translation_does_not_say_the_gloss': 1697, 'entries': 8689, 'entries_sensitive_without_tatoeba': 15, 'entries_with_tatoeba_examples': 353, 'entries_with_a_wiktionary_sense_example': 101, 'entries_with_any_example': 447, 'share_entries_with_any_example': 0.0514, 'entries_by_number_of_tatoeba_examples': {'1': 191, '2': 64, '3': 98}}

Links to words the pack lacks, dropped: 1183.

## Skipped by the converter, by reason

* 5027: sense dropped: tagged rare (e.g. word, abay, abay, abbey, abreggen)
* 3097: form not kept: its base word is not an entry (e.g. abit -> abide, on -> a, accordable -> acordable, five -> fyve, are -> aren)
* 2823: form dropped: not in the language's script (e.g. -, -, 2, -, -)
* 1030: record dropped: no usable sense (e.g. abay, abstractly, o, fere, mars)
* 140: form dropped: the source marked it with an error- tag (e.g. word, day, dayes, dawes, namen)
* 56: sense tag removed: an error- tag (e.g. eve: error-unknown-tag, eve: error-unknown-tag, wæstm: error-unknown-tag, wæstm: error-unknown-tag, wæstm: error-unknown-tag)
* 22: sense dropped: tagged derogatory (e.g. sot, mare, colt, dogge, conventicle)
* 17: sense dropped: no gloss (e.g. dene, mesure, sille, yfere, sithe)
* 11: sense dropped: tagged vulgar (e.g. swyven, pissen, pissen, pisse, ters)
* 10: sense dropped: tagged reconstruction (e.g. ban, sipen, schole, schole, fukken)
* 5: example dropped: a blocked word, link or number (e.g. late, willen, somdel, delitable, nempne)
* 3: sense dropped: tagged misspelling (e.g. peter, noctiluca, totwne)
* 2: sense dropped: tagged hypercorrect (e.g. forster, drynesch)
* 1: sense dropped: tagged nonstandard (e.g. ifallen)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
