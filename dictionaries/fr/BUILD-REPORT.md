# Build report: French dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/French/kaikki.org-dictionary-French.jsonl`, 592920809 bytes, Last-Modified Fri, 30 Oct 2026 23:28:47 GMT, fetched 2026-12-04; 404127 lines read, 392863 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 732189 sentences read, 373898 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 58.8 s | 312.2 MB |
| convert | 21.7 s | 826.9 MB |
| link examples | 180.3 s | 1054.3 MB |
| normalise | 10.2 s | 711.1 MB |
| validate entries | 5.5 s | 33.4 MB |
| build | 13.2 s | 662.8 MB |

## Counts

* Entries: 85613; forms rows: 442088; search keys: 396834; English gloss words: 62580.
* From the converter: {'records_read': 392863, 'entries': 85613, 'form_rows_added_from_form_records': 5340, 'form_records_already_in_table': 301948, 'form_records_unresolved': 28870}

## Size

* Pack: 10688728 bytes in 101 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 454421}.
* By part (bytes): {'e': 8385658, 'i': 1546425, 'NOTICE.md': 2392, 'manifest.json': 32460, 'g': 721465, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 85613 | 100.0% |
| `p` | 85613 | 100.0% |
| `s` | 85613 | 100.0% |
| `g` | 49828 | 58.2% |
| `ipa` | 85485 | 99.9% |
| `ph` | 85485 | 99.9% |
| `fm` | 70751 | 82.6% |
| `ex` | 17353 | 20.3% |
| `ety` | 48551 | 56.7% |
| `rel` | 6324 | 7.4% |
| senses with an example | 6584 of 107442 | 6.1% |
| senses with tags | 40255 of 107442 | 37.5% |
| senses with synonyms | 10983 of 107442 | 10.2% |
| entries with any example (sense or Tatoeba) | 19819 | 23.1% |

Examples: {'pairs_read': 373898, 'pairs_blocked': 2810, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 261, 'too many digits': 203, "the phrase '\\\\b(me|te|se|nous|vous) (tuer|tue|tues|tuent|tuons|tuez|tua|tuerai|tuera)\\\\b'": 174, "the word 'merde'": 106, "the word 'gueule'": 102, "the word 'cul'": 88, "the word 'shit'": 85, "the word 'baiser'": 84, "the word 'chatte'": 78, "the word 'suicide'": 75, "the word 'fuck'": 72, "the word 'sex'": 58, "the word 'foutre'": 57, "the word 'putain'": 55, "the word 'sexe'": 49, "the word 'con'": 48, "the word 'suicider'": 45, "the word 'ass'": 42, "the word 'chier'": 41, "the word 'conneries'": 41, "the word 'baise'": 33, "the word 'couilles'": 30, "the word 'viole'": 25, "the word 'bite'": 24, "the word 'penis'": 24}, 'pairs_in_length_range': 354670, 'pairs_linked_to_an_entry': 312279, 'links_dropped_translation_does_not_say_the_gloss': 1095471, 'entries': 85613, 'entries_sensitive_without_tatoeba': 438, 'entries_with_tatoeba_examples': 17353, 'entries_with_a_wiktionary_sense_example': 5277, 'entries_with_any_example': 19819, 'share_entries_with_any_example': 0.2315, 'entries_by_number_of_tatoeba_examples': {'1': 5063, '2': 2467, '3': 9823}}

Links to words the pack lacks, dropped: 8115.

## Skipped by the converter, by reason

* 28870: form not kept: its base word is not an entry (e.g. aberrant -> aberrer, abluent -> abluer, abstruse -> abstrus, accolade -> accolader, accolade -> accolader)
* 2956: record dropped: no usable sense (e.g. language, colon, software, computer, computer)
* 1068: sense dropped: tagged obsolete (e.g. abject, abjurer, or, for, cousin)
* 901: sense dropped: tagged archaic (e.g. ablactation, abord, y, language, software)
* 773: sense dropped: tagged derogatory (e.g. bled, woke, pomme, province, frappe)
* 577: sense dropped: tagged rare (e.g. able, ablution, abord, bot, llama)
* 462: sense dropped: tagged vulgar (e.g. colon, bite, m, pipe, con)
* 146: example dropped: a blocked word, link or number (e.g. nu, de, nature, hard, bitter)
* 138: sense dropped: tagged nonstandard (e.g. computer, al, pet, MM, coeur)
* 108: record dropped: headword not in the language's script (e.g. nº, 2, &, 69, ⠷)
* 101: sense dropped: no gloss (e.g. ore, barra, pastorale, collodion, tamper)
* 74: sense dropped: tagged misspelling (e.g. colon, concessionaire, ect., inclu, peut être)
* 72: sense dropped: tagged offensive (e.g. boy, baleine, gueux, citron, trisomique)
* 62: sense dropped: tagged proscribed (e.g. digital, futur, vs., tranche, réaliser)
* 12: sense dropped: tagged slur (e.g. Paki, bougnoule, giaour, raton, goddam)
* 1: sense dropped: tagged pejorative (e.g. islamo-gauchisme)

## Not covered by the engines

* 128: engine error: CannotRead (e.g. A.M., piñata, bokmål, 4x4, N.B., E=mc², 2CV, háček, 4L, RU-486)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
