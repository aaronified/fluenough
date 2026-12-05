# Build report: Spanish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Spanish/kaikki.org-dictionary-Spanish.jsonl`, 1119672965 bytes, Last-Modified Fri, 30 Oct 2026 23:17:33 GMT, fetched 2026-12-05; 814137 lines read, 803787 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 443958 sentences read, 257142 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 111.9 s | 239.9 MB |
| convert | 52.1 s | 2443.3 MB |
| link examples | 118.5 s | 2228.2 MB |
| normalise | 18.3 s | 2171.9 MB |
| validate entries | 7.0 s | 33.1 MB |
| build | 31.3 s | 1672.2 MB |

## Counts

* Entries: 105517; forms rows: 1509655; search keys: 1029994; English gloss words: 68246.
* From the converter: {'records_read': 803787, 'entries': 105517, 'form_rows_added_from_form_records': 13779, 'form_records_already_in_table': 644987, 'form_records_unresolved': 68783, 'senses_bare_form_pointer': 154}

## Size

* Pack: 17169272 bytes in 137 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 486683}.
* By part (bytes): {'i': 3130289, 'e': 13105561, 'NOTICE.md': 2349, 'manifest.json': 83367, 'g': 847377, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 105517 | 100.0% |
| `p` | 105517 | 100.0% |
| `s` | 105517 | 100.0% |
| `g` | 71154 | 67.4% |
| `ipa` | 105517 | 100.0% |
| `ph` | 105517 | 100.0% |
| `fm` | 92861 | 88.0% |
| `ex` | 14983 | 14.2% |
| `ety` | 55855 | 52.9% |
| `rel` | 8107 | 7.7% |
| senses with an example | 4170 of 133514 | 3.1% |
| senses with tags | 45116 of 133514 | 33.8% |
| senses with synonyms | 23160 of 133514 | 17.3% |
| entries with any example (sense or Tatoeba) | 16481 | 15.6% |

Examples: {'pairs_read': 257142, 'pairs_blocked': 1829, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 274, 'too many digits': 200, "the word 'mierda'": 90, "the word 'naked'": 88, "the phrase '\\\\bmat(arse|arme|arte|arnos|andose|andome|andote)\\\\b'": 49, "the phrase '\\\\b(me|te|se|nos) (mato|matas|mata|matamos|matan|mate|mates|maten|mataron|mataste)\\\\b'": 45, "the word 'sexo'": 45, "the word 'suicido'": 44, "the word 'drowned'": 43, "the word 'tortured'": 37, "the word 'puta'": 35, "the word 'fuck'": 31, "the word 'culo'": 31, "the word 'carajo'": 30, "the word 'shit'": 25, "the word 'dick'": 24, "the word 'sexual'": 23, "the word 'suicidarse'": 23, "the word 'suicidio'": 21, "the word 'ass'": 20, "the word 'fucking'": 19, "the word 'bitch'": 17, "the word 'cojones'": 16, "the word 'pene'": 16, "the word 'virgin'": 16}, 'pairs_in_length_range': 239984, 'pairs_linked_to_an_entry': 217461, 'links_dropped_translation_does_not_say_the_gloss': 572016, 'entries': 105517, 'entries_sensitive_without_tatoeba': 455, 'entries_with_tatoeba_examples': 14983, 'entries_with_a_wiktionary_sense_example': 3211, 'entries_with_any_example': 16481, 'share_entries_with_any_example': 0.1562, 'entries_by_number_of_tatoeba_examples': {'1': 4777, '2': 1947, '3': 8259}}

Links to words the pack lacks, dropped: 9680.

## Skipped by the converter, by reason

* 68783: form not kept: its base word is not an entry (e.g. may -> may., substantive -> substantivar, substantive -> substantivar, fa -> far, fa -> far)
* 4188: record dropped: no usable sense (e.g. deal, abada, abate, absconder, acceptable)
* 1713: sense dropped: tagged obsolete (e.g. abada, abate, absconder, o, pluvia)
* 918: sense dropped: tagged vulgar (e.g. cum, fuck, dar, banana, shit)
* 787: sense dropped: tagged derogatory (e.g. perro, gringo, gringo, gringo, gringo)
* 737: sense dropped: tagged archaic (e.g. acceptable, color, non, car, so)
* 624: sense dropped: tagged rare (e.g. deal, tesauro, derecho, amar, rail)
* 422: form dropped: the source marked it with an error- tag (e.g. estame, estate, estale, estanos, -)
* 281: sense dropped: tagged misspelling (e.g. bat, dia, comic, basket, samurai)
* 191: sense dropped: tagged nonstandard (e.g. ami, presidente, presidente, twit, c)
* 191: record dropped: headword not in the language's script (e.g. &, 24/7, ª, 1º, 1ª)
* 138: sense dropped: tagged proscribed (e.g. fatwa, estado, top, top, top)
* 135: sense dropped: no gloss (e.g. angular, vergüenza, seco, basto, congeries)
* 89: example dropped: a blocked word, link or number (e.g. dar, loco, cola, nude, porno)
* 75: sense dropped: tagged offensive (e.g. español, niche, polaco, trans, castellano)
* 27: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. cabalgar, juego, duro, varita, blando)
* 12: sense tag removed: an error- tag (e.g. soya: error-unknown-tag, soya: error-unknown-tag, fenol: error-unknown-tag, fenol: error-unknown-tag, agraciado: error-unknown-tag)
* 8: sense dropped: tagged slur (e.g. gabacho, sudaca, panchito, brazuca, brazuca)
* 4: sense dropped: tagged pejorative (e.g. cola, gabacho, mariconcito, hermanísimo)
* 3: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. guaireño: native or inhabitant of >the department of Guairá, Paraguay , bosníaco: Bosniak (of, from or relating to Bosnia<region of the countr, bosníaco: Bosniak (native or inhabitant of Bosnia<region of the countr)
* 1: etymology dropped: more than half of it is template remnants (e.g. apertura)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
