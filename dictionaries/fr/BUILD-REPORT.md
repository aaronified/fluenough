# Build report: French dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/French/kaikki.org-dictionary-French.jsonl`, 592920809 bytes, Last-Modified Fri, 30 Oct 2026 23:28:47 GMT, fetched 2026-12-05; 404127 lines read, 392863 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 732189 sentences read, 373898 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 56.8 s | 311.9 MB |
| convert | 26.8 s | 828.1 MB |
| link examples | 190.4 s | 1060.9 MB |
| normalise | 10.3 s | 710.9 MB |
| validate entries | 7.9 s | 34.1 MB |
| build | 12.9 s | 662.6 MB |

## Counts

* Entries: 85590; forms rows: 442055; search keys: 396786; English gloss words: 62565.
* From the converter: {'records_read': 392863, 'entries': 85590, 'form_rows_added_from_form_records': 5327, 'form_records_already_in_table': 301921, 'form_records_unresolved': 28888, 'senses_bare_form_pointer': 58}

## Size

* Pack: 10675466 bytes in 101 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 454310}.
* By part (bytes): {'e': 8373516, 'i': 1546062, 'NOTICE.md': 2392, 'manifest.json': 32262, 'g': 720906, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 85590 | 100.0% |
| `p` | 85590 | 100.0% |
| `s` | 85590 | 100.0% |
| `g` | 49806 | 58.2% |
| `ipa` | 85462 | 99.9% |
| `ph` | 85462 | 99.9% |
| `fm` | 70730 | 82.6% |
| `ex` | 17297 | 20.2% |
| `ety` | 48534 | 56.7% |
| `rel` | 6323 | 7.4% |
| senses with an example | 6570 of 107387 | 6.1% |
| senses with tags | 40194 of 107387 | 37.4% |
| senses with synonyms | 10977 of 107387 | 10.2% |
| entries with any example (sense or Tatoeba) | 19763 | 23.1% |

Examples: {'pairs_read': 373898, 'pairs_blocked': 3127, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 261, 'too many digits': 203, "the phrase '\\\\b(me|te|se|nous|vous) (tuer|tue|tues|tuent|tuons|tuez|tua|tuerai|tuera)\\\\b'": 174, "the word 'naked'": 132, "the word 'merde'": 106, "the word 'cul'": 89, "the word 'sex'": 87, "the word 'drowned'": 86, "the word 'shit'": 85, "the word 'chatte'": 78, "the word 'suicide'": 75, "the word 'fuck'": 73, "the phrase '(?<!^)(?<!\\\\bgrande )(?<!\\\\bgrandes )(?<!\\\\bde la )(?<!\\\\btire la )(?<!\\\\btirer la )(?<!\\\\btirent la )(?<!\\\\btires la )\\\\bgueules?\\\\b(?! de bois)(?! ouverte)(?! (du|de la|de l|des|d) )'": 65, "the word 'foutre'": 57, "the word 'putain'": 55, "the word 'con'": 48, "the word 'suicider'": 45, "the word 'ass'": 42, "the word 'chier'": 41, "the word 'conneries'": 41, "the word 'piss'": 33, "the word 'baise'": 33, "the word 'couilles'": 30, "the word 'bite'": 28, "the word 'breasts'": 28}, 'pairs_in_length_range': 354369, 'pairs_linked_to_an_entry': 311923, 'links_dropped_translation_does_not_say_the_gloss': 1072749, 'entries': 85590, 'entries_sensitive_without_tatoeba': 404, 'entries_with_tatoeba_examples': 17297, 'entries_with_a_wiktionary_sense_example': 5268, 'entries_with_any_example': 19763, 'share_entries_with_any_example': 0.2309, 'entries_by_number_of_tatoeba_examples': {'1': 5061, '2': 2460, '3': 9776}}

Links to words the pack lacks, dropped: 8122.

## Skipped by the converter, by reason

* 28888: form not kept: its base word is not an entry (e.g. aberrant -> aberrer, abluent -> abluer, abstruse -> abstrus, accolade -> accolader, accolade -> accolader)
* 2978: record dropped: no usable sense (e.g. language, colon, software, computer, computer)
* 1068: sense dropped: tagged obsolete (e.g. abject, abjurer, or, for, cousin)
* 901: sense dropped: tagged archaic (e.g. ablactation, abord, y, language, software)
* 773: sense dropped: tagged derogatory (e.g. bled, woke, pomme, province, frappe)
* 577: sense dropped: tagged rare (e.g. able, ablution, abord, bot, llama)
* 462: sense dropped: tagged vulgar (e.g. colon, bite, m, pipe, con)
* 163: example dropped: a blocked word, link or number (e.g. nu, nu, nu, de, nature)
* 138: sense dropped: tagged nonstandard (e.g. computer, al, pet, MM, coeur)
* 108: record dropped: headword not in the language's script (e.g. nº, 2, &, 69, ⠷)
* 101: sense dropped: no gloss (e.g. ore, barra, pastorale, collodion, tamper)
* 72: sense dropped: tagged offensive (e.g. boy, baleine, gueux, citron, trisomique)
* 70: sense dropped: tagged misspelling (e.g. colon, concessionaire, ect., inclu, peut être)
* 62: sense dropped: tagged proscribed (e.g. digital, futur, vs., tranche, réaliser)
* 56: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. switch, parachute, patron, verse, soft)
* 23: form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) (e.g. ac -> avec, eine -> une, eine -> une, oe -> ouais, ak -> avec)
* 18: sense tag removed: an error- tag (e.g. coke: error-lua-timeout, scier: error-lua-exec, bibi: error-misspelling, pilule: error-lua-exec, pilule: error-lua-exec)
* 12: sense dropped: tagged slur (e.g. Paki, bougnoule, giaour, raton, goddam)
* 7: form dropped: the source marked it with an error- tag (e.g. curriculums vitæ, bla-blas, pare-feux, reais, réis)
* 2: sense dropped: tagged pejorative (e.g. bourbine, islamo-gauchisme)
* 2: form not kept: its sense is tagged misconstruction (filters.drop_form_tags) (e.g. comme même -> quand même, décennaire -> décénaire)

## Not covered by the engines

* 128: engine error: CannotRead (e.g. A.M., piñata, bokmål, 4x4, N.B., E=mc², 2CV, háček, 4L, RU-486)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
