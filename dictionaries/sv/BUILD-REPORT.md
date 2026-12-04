# Build report: Swedish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Swedish/kaikki.org-dictionary-Swedish.jsonl`, 359966907 bytes, Last-Modified Fri, 30 Oct 2026 23:31:14 GMT, fetched 2026-12-04; 313822 lines read, 308859 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 56878 sentences read, 38699 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 57.3 s | 117.5 MB |
| convert | 23.1 s | 718.4 MB |
| link examples | 22.5 s | 582.6 MB |
| normalise | 4.2 s | 546.0 MB |
| validate entries | 3.9 s | 27.0 MB |
| build | 9.9 s | 527.8 MB |

## Counts

* Entries: 55195; forms rows: 461825; search keys: 357452; English gloss words: 34773.
* From the converter: {'records_read': 308859, 'entries': 55195, 'form_rows_added_from_form_records': 2070, 'form_records_already_in_table': 249267, 'form_records_unresolved': 18302}

## Size

* Pack: 7419890 bytes in 69 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 503036}.
* By part (bytes): {'e': 5624215, 'i': 1266592, 'NOTICE.md': 2275, 'manifest.json': 23443, 'g': 503036, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 55195 | 100.0% |
| `p` | 55195 | 100.0% |
| `s` | 55195 | 100.0% |
| `g` | 8288 | 15.0% |
| `fm` | 50397 | 91.3% |
| `ex` | 6463 | 11.7% |
| `ety` | 44356 | 80.4% |
| `rel` | 6234 | 11.3% |
| senses with an example | 12545 of 69215 | 18.1% |
| senses with tags | 45876 of 69215 | 66.3% |
| senses with synonyms | 9972 of 69215 | 14.4% |
| entries with any example (sense or Tatoeba) | 13366 | 24.2% |

Examples: {'pairs_read': 38699, 'pairs_blocked': 176, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 25, "the word 'självmord'": 17, 'too many digits': 12, "the word 'shit'": 11, "the word 'sex'": 10, "the phrase '\\\\bfan\\\\b(?! av\\\\b)'": 8, "the phrase '\\\\blivet av (?:mig|dig|sig|oss|er)\\\\b'": 6, "the word 'penis'": 5, "the word 'bög'": 4, "the word 'jävla'": 4, "the word 'skitstövel'": 4, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 4, "the phrase '\\\\b(?:gå|dra|far|fara|gick|drog) åt helvete\\\\b'": 4, "the word 'fuck'": 3, "the phrase '\\\\bskj(?:uta|uter|öt|utit)\\\\b (?:\\\\w+ ){0,2}(?:mig|dig|sig|oss)\\\\b'": 3, "the word 'sexliv'": 3, "the phrase '\\\\b(hang|hangs|hanged|hanging|hung) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 3, "the phrase '\\\\b(?:ta|tar|tog|tagit|tagen|tagna|tänker ta|ska ta)\\\\b (?:\\\\w+ ){0,2}(?:mitt|ditt|sitt|vårt|ert) (?:egna )?liv\\\\b'": 3, "the phrase '\\\\bförgift(?:a|ar|ade|at)\\\\b (?:\\\\w+ ){0,2}(?:mig|dig|sig|oss)\\\\b'": 3, "the word 'jävligt'": 2, "the word 'jävel'": 2, "the word 'våldtog'": 2, "the phrase '\\\\bstrangl'": 2, "the word 'bitch'": 2, "the word 'ungjävlar'": 1}, 'pairs_in_length_range': 36536, 'pairs_linked_to_an_entry': 31638, 'links_dropped_translation_does_not_say_the_gloss': 80648, 'entries': 55195, 'entries_sensitive_without_tatoeba': 275, 'entries_with_tatoeba_examples': 6463, 'entries_with_a_wiktionary_sense_example': 9386, 'entries_with_any_example': 13366, 'share_entries_with_any_example': 0.2422, 'entries_by_number_of_tatoeba_examples': {'1': 2748, '2': 995, '3': 2720}}

Links to words the pack lacks, dropped: 10365.

## Skipped by the converter, by reason

* 89254: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 18302: form not kept: its base word is not an entry (e.g. o -> o̲, router -> route, son -> so, bad -> bedja, bed -> bedja)
* 2562: record dropped: no usable sense (e.g. de, de, port, hell, quisling)
* 905: sense dropped: tagged archaic (e.g. vecka, hell, vi, give, million)
* 533: sense dropped: tagged abbreviation (e.g. AD, AD, port, dar, el)
* 458: sense dropped: tagged derogatory (e.g. quisling, as, woke, profit, homo)
* 449: sense dropped: tagged obsolete (e.g. abort, given, by, by, fast)
* 282: example dropped: a blocked word, link or number (e.g. dygn, fy, beige, shit, ba)
* 253: sense dropped: tagged rare (e.g. so, dart, oxygen, dator, meja)
* 209: sense dropped: tagged vulgar (e.g. fan, fan, knulla, fucking, fucking)
* 193: sense dropped: tagged dialectal (e.g. en, adel, adel, na, ar)
* 139: sense dropped: tagged nonstandard (e.g. befallen, han, due, st., folder)
* 120: sense dropped: tagged misspelling (e.g. de, pers, dem, dem, yogurt)
* 102: sense dropped: tagged regional (e.g. he, he, pula, gale, fen)
* 77: sense dropped: tagged pronunciation-spelling (e.g. de, de, tin, ba, re)
* 44: sense dropped: tagged offensive (e.g. nigger, fan, neger, negress, negroid)
* 41: sense dropped: no gloss (e.g. da, luffa, svale, hå, matchbild)
* 30: sense dropped: tagged proscribed (e.g. data, tills, bikinis, bikinis, airbags)
* 4: record dropped: headword not in the language's script (e.g. &, 180, -:, 08)
* 3: sense dropped: tagged west-sweden (e.g. mot, mot, mot)
* 3: sense dropped: tagged gotland (e.g. tun, lamm, starur)
* 3: sense dropped: tagged initialism (e.g. s.a.s., p.s.s., p.m.s.)
* 2: sense dropped: tagged misconstruction (e.g. åtminstonde, på sistonde)
* 1: sense dropped: tagged impolite (e.g. tiga)
* 1: sense dropped: tagged gothenburg (e.g. munk)
* 1: sense dropped: tagged västergötland (e.g. knalle)
* 1: sense dropped: tagged hypercorrect (e.g. geväder)
* 1: sense dropped: tagged piteå (e.g. i/languages M to Z)

## Not covered by the engines

* 55195: no ipa engine configured (e.g. gratis, gratis, A, A, antonym, antonym, synonym, synonym, hyponym, verb)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
