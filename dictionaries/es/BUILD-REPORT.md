# Build report: Spanish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Spanish/kaikki.org-dictionary-Spanish.jsonl`, 1119672965 bytes, Last-Modified Fri, 30 Oct 2026 23:17:33 GMT, fetched 2026-12-03; 814137 lines read, 803787 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 443958 sentences read, 257142 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 17.7 s | 244.4 MB |
| convert | 44.3 s | 2351.2 MB |
| link examples | 35.6 s | 2247.9 MB |
| normalise | 22.6 s | 2211.2 MB |
| validate entries | 4.4 s | 32.2 MB |
| build | 32.7 s | 1692.9 MB |

## Counts

* Entries: 105533; forms rows: 1509921; search keys: 1030162; English gloss words: 68251.
* From the converter: {'records_read': 803787, 'entries': 105533, 'form_rows_added_from_form_records': 13719, 'form_records_already_in_table': 645057, 'form_records_unresolved': 68774}

## Size

* Pack: 17997172 bytes in 137 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 486712}.
* By part (bytes): {'i': 3131018, 'e': 13930820, 'NOTICE.md': 2105, 'manifest.json': 85280, 'g': 847620, 'LICENSE.txt': 329}.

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
| `ex` | 23007 | 21.8% |
| `ety` | 55868 | 52.9% |
| `rel` | 8107 | 7.7% |
| senses with an example | 4242 of 133539 | 3.2% |
| senses with tags | 45146 of 133539 | 33.8% |
| senses with synonyms | 23168 of 133539 | 17.3% |
| entries with any example (sense or Tatoeba) | 23969 | 22.7% |

Examples: {'pairs_read': 257142, 'pairs_in_length_range': 241641, 'pairs_linked_to_an_entry': 241638, 'entries': 105533, 'entries_with_tatoeba_examples': 23007, 'entries_with_a_wiktionary_sense_example': 3268, 'entries_with_any_example': 23969, 'share_entries_with_any_example': 0.2271, 'entries_by_number_of_tatoeba_examples': {'1': 6565, '2': 2988, '3': 13454}, 'mean_log2_sentence_words': 2.51}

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
* 75: sense dropped: tagged offensive (e.g. español, niche, polaco, trans, castellano)
* 8: sense dropped: tagged slur (e.g. gabacho, sudaca, panchito, brazuca, brazuca)
* 4: sense dropped: tagged pejorative (e.g. cola, gabacho, mariconcito, hermanísimo)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
