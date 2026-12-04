# Build report: Norwegian Bokmål dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Norwegian%20Bokm%C3%A5l/kaikki.org-dictionary-NorwegianBokm%C3%A5l.jsonl`, 93359512 bytes, Last-Modified Fri, 30 Oct 2026 23:32:56 GMT, fetched 2026-12-04; 81648 lines read, 79569 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 18899 sentences read, 14041 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 17.1 s | 89.6 MB |
| convert | 4.1 s | 165.6 MB |
| link examples | 5.3 s | 144.2 MB |
| normalise | 1.0 s | 127.0 MB |
| validate entries | 1.1 s | 24.8 MB |
| build | 2.2 s | 142.5 MB |

## Counts

* Entries: 21745; forms rows: 73732; search keys: 82327; English gloss words: 18994.
* From the converter: {'records_read': 79569, 'entries': 21745, 'form_rows_added_from_form_records': 572, 'form_records_already_in_table': 58930, 'form_records_unresolved': 2874}

## Size

* Pack: 2326460 bytes in 29 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 215749}.
* By part (bytes): {'e': 1749530, 'i': 348181, 'NOTICE.md': 2328, 'manifest.json': 10333, 'g': 215749, 'LICENSE.txt': 339}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 21745 | 100.0% |
| `p` | 21745 | 100.0% |
| `s` | 21745 | 100.0% |
| `g` | 14005 | 64.4% |
| `fm` | 19867 | 91.4% |
| `ex` | 3213 | 14.8% |
| `ety` | 18072 | 83.1% |
| `rel` | 2216 | 10.2% |
| senses with an example | 2702 of 27867 | 9.7% |
| senses with tags | 6145 of 27867 | 22.1% |
| senses with synonyms | 2133 of 27867 | 7.7% |
| entries with any example (sense or Tatoeba) | 4770 | 21.9% |

Examples: {'pairs_read': 14041, 'pairs_blocked': 119, 'pairs_blocked_by_reason': {"the word 'faen'": 17, 'too many digits': 14, "the phrase '\\\\b(?:drepe|dreper|drepte|drept)\\\\b (?:\\\\w+ ){0,2}(?:meg|deg|seg|oss)\\\\b'": 11, "the word 'kåt'": 10, "the word 'tatoeba'": 7, "the word 'selvmord'": 6, "the phrase '\\\\b(?:skyte|skyter|skjøt|skutt)\\\\b (?:\\\\w+ ){0,2}(?:meg|deg|seg|oss)\\\\b'": 6, "the word 'shit'": 6, "the word 'jævla'": 5, "the word 'dritt'": 5, "the word 'sex'": 4, "the word 'kondom'": 2, "the phrase '\\\\bstrangl'": 2, "the word 'drittsekk'": 2, "the word 'kåte'": 2, "the word 'rasshøl'": 2, "the word 'seksuelt'": 1, "the word 'sæd'": 1, "the word 'insest'": 1, "the word 'dick'": 1, "the word 'sexy'": 1, "the word 'analsex'": 1, "the word 'shits'": 1, "the phrase '\\\\b(?:ta|tar|tok|tatt|tog)\\\\b (?:\\\\w+ ){0,2}(?:sitt|mitt|ditt|vart|deres) (?:egen |eget )?liv\\\\b'": 1, "the word 'penisen'": 1}, 'pairs_in_length_range': 12692, 'pairs_linked_to_an_entry': 10961, 'links_dropped_translation_does_not_say_the_gloss': 30130, 'entries': 21745, 'entries_sensitive_without_tatoeba': 84, 'entries_with_tatoeba_examples': 3213, 'entries_with_a_wiktionary_sense_example': 1966, 'entries_with_any_example': 4770, 'share_entries_with_any_example': 0.2194, 'entries_by_number_of_tatoeba_examples': {'1': 1380, '2': 535, '3': 1298}}

Links to words the pack lacks, dropped: 4203.

## Skipped by the converter, by reason

* 2874: form not kept: its base word is not an entry (e.g. A -> ampere, A -> massetall, abominable -> abominabel, abominable -> abominabel, morning -> morgning)
* 632: record dropped: no usable sense (e.g. nu, nigger, fuck, small, adel)
* 253: sense dropped: tagged dialectal (e.g. krill, adel, lam, tore, tore)
* 184: sense dropped: tagged nonstandard (e.g. small, kara, kek, e, tank)
* 121: sense dropped: tagged archaic (e.g. abort, nu, rode, sette, ei)
* 119: sense dropped: tagged rare (e.g. ha, hallo, ruse, chateau, være)
* 97: sense dropped: tagged obsolete (e.g. ab, abandon, rode, nazi, ha)
* 90: sense dropped: tagged derogatory (e.g. dust, neger, idiot, fucking, pedo)
* 78: example dropped: a blocked word, link or number (e.g. fy, ha, sex, sex, sex)
* 62: sense dropped: tagged vulgar (e.g. fuck, mus, fucking, fucking, fitte)
* 17: sense dropped: tagged misspelling (e.g. due, avise, igår, ronke, instilling)
* 13: sense dropped: tagged offensive (e.g. nigger, neger, neger, neger, neger)
* 6: sense dropped: tagged riksmål (e.g. igår, vide, haveløken, haveløkene, haveløker)
* 2: sense dropped: tagged proscribed (e.g. henspeile, returkamp)
* 1: record dropped: headword not in the language's script (e.g. -')
* 1: sense dropped: no gloss (e.g. vegn)
* 1: form dropped: not in the language's script (e.g. 40.)

## Not covered by the engines

* 21745: no ipa engine configured (e.g. gratis, A, august, antonym, synonym, synonym, verb, f, fable, ab)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
