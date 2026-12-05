# Build report: Portuguese dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Portuguese/kaikki.org-dictionary-Portuguese.jsonl`, 610118098 bytes, Last-Modified None, fetched 2026-12-04; 447028 lines read, 434810 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 446169 sentences read, 268293 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 30.8 s | 233.8 MB |
| convert | 22.8 s | 955.8 MB |
| link examples | 152.7 s | 950.1 MB |
| normalise | 5.6 s | 708.0 MB |
| validate entries | 4.5 s | 27.5 MB |
| build | 13.1 s | 657.6 MB |

## Counts

* Entries: 67151; forms rows: 570671; search keys: 435166; English gloss words: 51158.
* From the converter: {'records_read': 434810, 'entries': 67151, 'form_rows_added_from_form_records': 2634, 'form_records_already_in_table': 375066, 'form_records_unresolved': 38874}

## Size

* Pack: 9299876 bytes in 84 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 425120}.
* By part (bytes): {'e': 7198747, 'i': 1502081, 'NOTICE.md': 2287, 'manifest.json': 36248, 'g': 560181, 'LICENSE.txt': 332}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 67151 | 100.0% |
| `p` | 67151 | 100.0% |
| `s` | 67151 | 100.0% |
| `g` | 41377 | 61.6% |
| `fm` | 54671 | 81.4% |
| `ex` | 12117 | 18.0% |
| `ety` | 39030 | 58.1% |
| `rel` | 5662 | 8.4% |
| senses with an example | 4175 of 92403 | 4.5% |
| senses with tags | 40614 of 92403 | 44.0% |
| senses with synonyms | 21189 of 92403 | 22.9% |
| entries with any example (sense or Tatoeba) | 13413 | 20.0% |

Examples: {'pairs_read': 268293, 'pairs_blocked': 1133, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 283, 'too many digits': 228, "the word 'suicidio'": 56, "the word 'sexo'": 49, "the phrase '\\\\b(me|te|se|nos) afog'": 46, "the phrase '\\\\b(me|te|se|nos) mat(o|a|as|am|amos|ei|ou|aram|aste)\\\\b'": 38, "the word 'merda'": 21, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 20, "the word 'penis'": 20, "the word 'dick'": 17, "the word 'puta'": 17, "the word 'fuck'": 14, "the word 'bullshit'": 14, "the word 'shit'": 13, "the word 'ass'": 13, "the word 'suicidou'": 12, "the word 'prostituta'": 12, "the word 'sexual'": 11, 'an e-mail address or a link': 10, "the word 'bitch'": 10, "the word 'porra'": 8, "the word 'sexualmente'": 7, "the word 'suicidar'": 7, "the phrase '\\\\bmat(ar|o|a|as|am|amos|ei|ou|aram|ando|ado|ada)[ -](me|te|se|nos)\\\\b'": 7, "the word 'camisinha'": 6}, 'pairs_in_length_range': 257323, 'pairs_linked_to_an_entry': 231191, 'links_dropped_translation_does_not_say_the_gloss': 662061, 'entries': 67151, 'entries_sensitive_without_tatoeba': 394, 'entries_with_tatoeba_examples': 12117, 'entries_with_a_wiktionary_sense_example': 2691, 'entries_with_any_example': 13413, 'share_entries_with_any_example': 0.1997, 'entries_by_number_of_tatoeba_examples': {'1': 3609, '2': 1632, '3': 6876}}

Links to words the pack lacks, dropped: 15426.

## Skipped by the converter, by reason

* 38874: form not kept: its base word is not an entry (e.g. lente -> lente de conta(c)to, PM -> policial militar, is -> i, AL -> alojamento local, maquiladora -> maquilador)
* 3460: record dropped: no usable sense (e.g. abada, absconder, quiz, lente, lente)
* 1700: sense dropped: tagged obsolete (e.g. abada, quiz, lente, star, say)
* 896: sense dropped: tagged derogatory (e.g. quisling, banana, animal, zebra, boy)
* 493: sense dropped: tagged rare (e.g. absconder, robot, perro, capital, cover)
* 436: sense dropped: tagged vulgar (e.g. dar, meter, baba, tomate, cobra)
* 347: sense dropped: tagged archaic (e.g. lente, color, color, ventana, tu)
* 277: sense dropped: tagged misspelling (e.g. dar a luz, mal, transsexual, transsexual, ca)
* 239: sense dropped: tagged nonstandard (e.g. dar a luz, home, ni, se, se)
* 144: sense dropped: tagged proscribed (e.g. time, AIDS, box, box, box)
* 126: record dropped: headword not in the language's script (e.g. nº, 6, &, 69, 24/7)
* 90: sense dropped: tagged offensive (e.g. negro, cabra, mongol, polaco, macaco)
* 71: sense dropped: no gloss (e.g. datar, dental, rota, tope, jogo)
* 42: example dropped: a blocked word, link or number (e.g. me, nada, h, s, casa)
* 19: sense dropped: tagged slur (e.g. giaour, crioulo, crioulo, nego, romanista)
* 7: sense dropped: tagged pejorative (e.g. cotista, com os dias contados, tiozão, tiozinho, tiazona)

## Not covered by the engines

* 67151: no ipa engine configured (e.g. gratis, livre, livre, aardvark, abactinal, abactor, abassi, abate, abater, abatis)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
