# Build report: Swedish dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Swedish/kaikki.org-dictionary-Swedish.jsonl`, 359966907 bytes, Last-Modified None, fetched 2026-12-04; 313822 lines read, 308859 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 56878 sentences read, 38699 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 20.0 s | 102.0 MB |
| convert | 21.3 s | 719.1 MB |
| link examples | 22.8 s | 582.3 MB |
| normalise | 4.4 s | 546.4 MB |
| validate entries | 4.0 s | 26.5 MB |
| build | 10.0 s | 528.4 MB |

## Counts

* Entries: 55210; forms rows: 462179; search keys: 357670; English gloss words: 34774.
* From the converter: {'records_read': 308859, 'entries': 55210, 'form_rows_added_from_form_records': 2421, 'form_records_already_in_table': 249329, 'form_records_unresolved': 18503}

## Size

* Pack: 7429982 bytes in 69 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 503064}.
* By part (bytes): {'e': 5627849, 'i': 1268426, 'NOTICE.md': 2275, 'manifest.json': 28039, 'g': 503064, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 55210 | 100.0% |
| `p` | 55210 | 100.0% |
| `s` | 55210 | 100.0% |
| `g` | 8288 | 15.0% |
| `fm` | 50476 | 91.4% |
| `ex` | 6463 | 11.7% |
| `ety` | 44359 | 80.3% |
| `rel` | 6234 | 11.3% |
| senses with an example | 12555 of 69230 | 18.1% |
| senses with tags | 45891 of 69230 | 66.3% |
| senses with synonyms | 9974 of 69230 | 14.4% |
| entries with any example (sense or Tatoeba) | 13372 | 24.2% |

Examples: {'pairs_read': 38699, 'pairs_blocked': 175, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 25, "the word 'självmord'": 17, 'too many digits': 12, "the word 'shit'": 11, "the word 'sex'": 10, "the phrase '\\\\bfan\\\\b(?! av\\\\b)'": 8, "the phrase '\\\\blivet av (?:mig|dig|sig|oss|er)\\\\b'": 6, "the word 'penis'": 5, "the word 'bög'": 4, "the word 'jävla'": 4, "the word 'skitstövel'": 4, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 4, "the phrase '\\\\b(?:gå|dra|far|fara|gick|drog) åt helvete\\\\b'": 4, "the word 'fuck'": 3, "the phrase '\\\\bskj(?:uta|uter|öt|utit)\\\\b (?:\\\\w+ ){0,2}(?:mig|dig|sig|oss)\\\\b'": 3, "the word 'sexliv'": 3, "the phrase '\\\\b(hang|hangs|hanged|hanging|hung) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 3, "the phrase '\\\\b(?:ta|tar|tog|tagit|tagen|tagna|tänker ta|ska ta)\\\\b (?:\\\\w+ ){0,2}(?:mitt|ditt|sitt|vårt|ert) (?:egna )?liv\\\\b'": 3, "the phrase '\\\\bförgift(?:a|ar|ade|at)\\\\b (?:\\\\w+ ){0,2}(?:mig|dig|sig|oss)\\\\b'": 3, "the word 'jävligt'": 2, "the word 'jävel'": 2, "the word 'våldtog'": 2, "the phrase '\\\\bstrangl'": 2, "the word 'bitch'": 2, "the word 'ungjävlar'": 1}, 'pairs_in_length_range': 36537, 'pairs_linked_to_an_entry': 31638, 'links_dropped_translation_does_not_say_the_gloss': 80652, 'entries': 55210, 'entries_sensitive_without_tatoeba': 274, 'entries_with_tatoeba_examples': 6463, 'entries_with_a_wiktionary_sense_example': 9393, 'entries_with_any_example': 13372, 'share_entries_with_any_example': 0.2422, 'entries_by_number_of_tatoeba_examples': {'1': 2748, '2': 994, '3': 2721}}

Links to words the pack lacks, dropped: 10365.

## Skipped by the converter, by reason

* 89254: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 18503: form not kept: its base word is not an entry (e.g. o -> o̲, AD -> art director, AD -> assisterande domare, dar -> dagar, dar -> indefinite plural of dag)
* 2103: record dropped: no usable sense (e.g. hell, quisling, vi, give, million)
* 909: sense dropped: tagged archaic (e.g. vecka, hell, vi, give, million)
* 459: sense dropped: tagged derogatory (e.g. quisling, as, woke, profit, homo)
* 452: sense dropped: tagged obsolete (e.g. abort, given, by, by, fast)
* 277: example dropped: a blocked word, link or number (e.g. dygn, fy, beige, shit, ba)
* 254: sense dropped: tagged rare (e.g. so, dart, oxygen, dator, meja)
* 211: sense dropped: tagged vulgar (e.g. fan, fan, knulla, fucking, fucking)
* 195: sense dropped: tagged dialectal (e.g. en, adel, adel, na, ar)
* 142: sense dropped: tagged nonstandard (e.g. befallen, h, han, due, st.)
* 120: sense dropped: tagged misspelling (e.g. de, pers, dem, dem, yogurt)
* 102: sense dropped: tagged regional (e.g. he, he, pula, gale, fen)
* 44: sense dropped: tagged offensive (e.g. nigger, fan, neger, negress, negroid)
* 41: sense dropped: no gloss (e.g. da, luffa, svale, hå, matchbild)
* 30: sense dropped: tagged proscribed (e.g. data, tills, bikinis, bikinis, airbags)
* 4: record dropped: headword not in the language's script (e.g. &, 180, -:, 08)
* 3: sense dropped: tagged west-sweden (e.g. mot, mot, mot)
* 3: sense dropped: tagged gotland (e.g. tun, lamm, starur)
* 2: sense dropped: tagged misconstruction (e.g. åtminstonde, på sistonde)
* 1: sense dropped: tagged impolite (e.g. tiga)
* 1: sense dropped: tagged gothenburg (e.g. munk)
* 1: sense dropped: tagged västergötland (e.g. knalle)
* 1: sense dropped: tagged hypercorrect (e.g. geväder)
* 1: sense dropped: tagged piteå (e.g. i/languages M to Z)

## Not covered by the engines

* 55210: no ipa engine configured (e.g. gratis, gratis, A, A, antonym, antonym, synonym, synonym, hyponym, verb)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
