# Build report: Spanish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Spanish/kaikki.org-dictionary-Spanish.jsonl`, 1119672965 bytes, Last-Modified Fri, 30 Oct 2026 23:17:33 GMT, fetched 2026-12-03; 814137 lines read, 803787 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 443958 sentences read, 257142 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 103.7 s | 239.8 MB |
| convert | 47.4 s | 2442.5 MB |
| link examples | 49.9 s | 2233.1 MB |
| normalise | 21.0 s | 2189.6 MB |
| validate entries | 6.9 s | 32.5 MB |
| build | 32.0 s | 1682.6 MB |

## Counts

* Entries: 105533; forms rows: 1509921; search keys: 1030162; English gloss words: 68251.
* From the converter: {'records_read': 803787, 'entries': 105533, 'form_rows_added_from_form_records': 13719, 'form_records_already_in_table': 645057, 'form_records_unresolved': 68774}

## Size

* Pack: 17742465 bytes in 137 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 486712}.
* By part (bytes): {'i': 3131018, 'e': 13675871, 'NOTICE.md': 2349, 'manifest.json': 85278, 'g': 847620, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 105533 | 100.0% |
| `p` | 105533 | 100.0% |
| `s` | 105533 | 100.0% |
| `g` | 71163 | 67.4% |
| `ipa` | 105533 | 100.0% |
| `ph` | 105533 | 100.0% |
| `fm` | 92876 | 88.0% |
| `ex` | 18920 | 17.9% |
| `ety` | 55868 | 52.9% |
| `rel` | 8107 | 7.7% |
| senses with an example | 4179 of 133539 | 3.1% |
| senses with tags | 45146 of 133539 | 33.8% |
| senses with synonyms | 23168 of 133539 | 17.3% |
| entries with any example (sense or Tatoeba) | 20159 | 19.1% |

Examples: {'pairs_read': 257142, 'pairs_blocked': 1389, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 274, 'too many digits': 200, "the word 'mierda'": 90, "the word 'sexo'": 45, "the word 'suicido'": 44, "the word 'puta'": 35, "the word 'fuck'": 31, "the word 'culo'": 31, "the word 'carajo'": 30, "the word 'shit'": 25, "the word 'dick'": 24, "the word 'sexual'": 23, "the word 'suicidarse'": 23, "the word 'suicidio'": 21, "the word 'ass'": 20, "the word 'fucking'": 19, "the word 'bitch'": 17, "the word 'cojones'": 16, "the word 'pene'": 16, "the word 'bullshit'": 14, "the word 'sexuales'": 14, "the word 'tetas'": 12, "the word 'cono'": 12, "the word 'fucked'": 12, "the word 'joder'": 10}, 'pairs_in_length_range': 240385, 'pairs_linked_to_an_entry': 240308, 'entries': 105533, 'entries_sensitive_without_tatoeba': 429, 'entries_with_tatoeba_examples': 18920, 'entries_with_a_wiktionary_sense_example': 3215, 'entries_with_any_example': 20159, 'share_entries_with_any_example': 0.191, 'entries_by_number_of_tatoeba_examples': {'1': 5835, '2': 2519, '3': 10566}}

Links to words the pack lacks, dropped: 9671.

## Skipped by the converter, by reason

* 68774: form not kept: its base word is not an entry (e.g. may -> may., substantive -> substantivar, substantive -> substantivar, fa -> far, fa -> far)
* 4173: record dropped: no usable sense (e.g. deal, abada, abate, absconder, acceptable)
* 1713: sense dropped: tagged obsolete (e.g. abada, abate, absconder, o, pluvia)
* 918: sense dropped: tagged vulgar (e.g. cum, fuck, dar, banana, shit)
* 787: sense dropped: tagged derogatory (e.g. perro, gringo, gringo, gringo, gringo)
* 737: sense dropped: tagged archaic (e.g. acceptable, color, non, car, so)
* 624: sense dropped: tagged rare (e.g. deal, tesauro, derecho, amar, rail)
* 281: sense dropped: tagged misspelling (e.g. bat, dia, comic, basket, samurai)
* 191: sense dropped: tagged nonstandard (e.g. ami, presidente, presidente, twit, c)
* 191: record dropped: headword not in the language's script (e.g. &, 24/7, ª, 1º, 1ª)
* 138: sense dropped: tagged proscribed (e.g. fatwa, estado, top, top, top)
* 135: sense dropped: no gloss (e.g. angular, vergüenza, seco, basto, congeries)
* 80: example dropped: a blocked word, link or number (e.g. dar, cola, porno, porno, porno)
* 75: sense dropped: tagged offensive (e.g. español, niche, polaco, trans, castellano)
* 8: sense dropped: tagged slur (e.g. gabacho, sudaca, panchito, brazuca, brazuca)
* 4: sense dropped: tagged pejorative (e.g. cola, gabacho, mariconcito, hermanísimo)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
