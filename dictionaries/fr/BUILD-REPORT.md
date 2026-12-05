# Build report: French dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/French/kaikki.org-dictionary-French.jsonl`, 592920809 bytes, Last-Modified Fri, 30 Oct 2026 23:28:47 GMT, fetched 2026-12-05; 404127 lines read, 392863 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 732189 sentences read, 373898 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 55.1 s | 312.0 MB |
| convert | 26.0 s | 827.6 MB |
| link examples | 175.2 s | 1056.2 MB |
| normalise | 10.1 s | 712.6 MB |
| validate entries | 5.8 s | 34.0 MB |
| build | 14.2 s | 662.5 MB |

## Counts

* Entries: 85614; forms rows: 442075; search keys: 396824; English gloss words: 62580.
* From the converter: {'records_read': 392863, 'entries': 85614, 'form_rows_added_from_form_records': 5327, 'form_records_already_in_table': 301938, 'form_records_unresolved': 28871, 'senses_bare_form_pointer': 58}

## Size

* Pack: 10684949 bytes in 101 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 454589}.
* By part (bytes): {'e': 8382156, 'i': 1546237, 'NOTICE.md': 2392, 'manifest.json': 32282, 'g': 721554, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 85614 | 100.0% |
| `p` | 85614 | 100.0% |
| `s` | 85614 | 100.0% |
| `g` | 49828 | 58.2% |
| `ipa` | 85486 | 99.9% |
| `ph` | 85486 | 99.9% |
| `fm` | 70749 | 82.6% |
| `ex` | 17335 | 20.2% |
| `ety` | 48551 | 56.7% |
| `rel` | 6324 | 7.4% |
| senses with an example | 6573 of 107443 | 6.1% |
| senses with tags | 40250 of 107443 | 37.5% |
| senses with synonyms | 10984 of 107443 | 10.2% |
| entries with any example (sense or Tatoeba) | 19798 | 23.1% |

Examples: {'pairs_read': 373898, 'pairs_blocked': 3223, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 261, 'too many digits': 203, "the phrase '\\\\b(me|te|se|nous|vous) (tuer|tue|tues|tuent|tuons|tuez|tua|tuerai|tuera)\\\\b'": 174, "the word 'naked'": 132, "the word 'merde'": 106, "the word 'gueule'": 102, "the word 'cul'": 88, "the word 'drowned'": 86, "the word 'shit'": 85, "the word 'baiser'": 84, "the word 'chatte'": 78, "the word 'suicide'": 75, "the word 'fuck'": 72, "the word 'sex'": 58, "the word 'foutre'": 57, "the word 'putain'": 55, "the word 'sexe'": 49, "the word 'con'": 48, "the word 'suicider'": 45, "the word 'ass'": 42, "the word 'chier'": 41, "the word 'conneries'": 41, "the word 'baise'": 33, "the word 'piss'": 31, "the word 'couilles'": 30}, 'pairs_in_length_range': 354280, 'pairs_linked_to_an_entry': 311963, 'links_dropped_translation_does_not_say_the_gloss': 1094325, 'entries': 85614, 'entries_sensitive_without_tatoeba': 438, 'entries_with_tatoeba_examples': 17335, 'entries_with_a_wiktionary_sense_example': 5269, 'entries_with_any_example': 19798, 'share_entries_with_any_example': 0.2312, 'entries_by_number_of_tatoeba_examples': {'1': 5062, '2': 2470, '3': 9803}}

Links to words the pack lacks, dropped: 8115.

## Skipped by the converter, by reason

* 28871: form not kept: its base word is not an entry (e.g. aberrant -> aberrer, abluent -> abluer, abstruse -> abstrus, accolade -> accolader, accolade -> accolader)
* 2954: record dropped: no usable sense (e.g. language, colon, software, computer, computer)
* 1068: sense dropped: tagged obsolete (e.g. abject, abjurer, or, for, cousin)
* 901: sense dropped: tagged archaic (e.g. ablactation, abord, y, language, software)
* 773: sense dropped: tagged derogatory (e.g. bled, woke, pomme, province, frappe)
* 577: sense dropped: tagged rare (e.g. able, ablution, abord, bot, llama)
* 462: sense dropped: tagged vulgar (e.g. colon, bite, m, pipe, con)
* 162: example dropped: a blocked word, link or number (e.g. nu, nu, nu, de, nature)
* 138: sense dropped: tagged nonstandard (e.g. computer, al, pet, MM, coeur)
* 108: record dropped: headword not in the language's script (e.g. nº, 2, &, 69, ⠷)
* 101: sense dropped: no gloss (e.g. ore, barra, pastorale, collodion, tamper)
* 72: sense dropped: tagged offensive (e.g. boy, baleine, gueux, citron, trisomique)
* 70: sense dropped: tagged misspelling (e.g. colon, concessionaire, ect., inclu, peut être)
* 62: sense dropped: tagged proscribed (e.g. digital, futur, vs., tranche, réaliser)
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
