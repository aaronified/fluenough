# Build report: Spanish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Spanish/kaikki.org-dictionary-Spanish.jsonl`, 1119672965 bytes, Last-Modified Fri, 30 Oct 2026 23:17:33 GMT, fetched 2026-12-03; 814137 lines read, 803787 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 67.6 s | 27.0 MB |
| convert | 37.1 s | 2352.1 MB |
| normalise | 19.0 s | 2107.8 MB |
| validate entries | 3.3 s | 32.0 MB |
| build | 27.8 s | 1634.1 MB |

## Counts

* Entries: 105564; forms rows: 1510742; search keys: 1030671; English gloss words: 68262.
* From the converter: {'records_read': 803787, 'entries': 105564, 'form_rows_added_from_form_records': 13761, 'form_records_already_in_table': 645298, 'form_records_unresolved': 68578}

## Size

* Pack: 14932450 bytes in 137 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 486770}.
* By part (bytes): {'i': 3132147, 'e': 10865582, 'NOTICE.md': 1533, 'manifest.json': 85265, 'g': 847594, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 105564 | 100.0% |
| `p` | 105564 | 100.0% |
| `s` | 105564 | 100.0% |
| `g` | 71181 | 67.4% |
| `ipa` | 105564 | 100.0% |
| `ph` | 105564 | 100.0% |
| `fm` | 92904 | 88.0% |
| `ety` | 55888 | 52.9% |
| `rel` | 8107 | 7.7% |
| senses with an example | 4245 of 133592 | 3.2% |
| senses with tags | 45199 of 133592 | 33.8% |
| senses with synonyms | 23201 of 133592 | 17.4% |

Links to words the pack lacks, dropped: 9671.

## Skipped by the converter, by reason

* 68578: form not kept: its base word is not an entry (e.g. may -> may., substantive -> substantivar, substantive -> substantivar, fa -> far, fa -> far)
* 4061: record dropped: no usable sense (e.g. deal, abada, abate, absconder, acceptable)
* 1713: sense dropped: tagged obsolete (e.g. abada, abate, absconder, o, pluvia)
* 917: sense dropped: tagged vulgar (e.g. cum, fuck, dar, banana, shit)
* 787: sense dropped: tagged derogatory (e.g. perro, gringo, gringo, gringo, gringo)
* 737: sense dropped: tagged archaic (e.g. acceptable, color, non, car, so)
* 627: sense dropped: tagged rare (e.g. deal, tesauro, derecho, amar, rail)
* 281: sense dropped: tagged misspelling (e.g. bat, dia, comic, basket, samurai)
* 191: sense dropped: tagged nonstandard (e.g. ami, presidente, presidente, twit, c)
* 191: record dropped: headword not in the language's script (e.g. &, 24/7, ª, 1º, 1ª)
* 135: sense dropped: no gloss (e.g. angular, vergüenza, seco, basto, congeries)
* 75: sense dropped: tagged offensive (e.g. español, niche, polaco, trans, castellano)
* 8: sense dropped: tagged slur (e.g. gabacho, sudaca, panchito, brazuca, brazuca)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
