# Build report: Portuguese dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Portuguese/kaikki.org-dictionary-Portuguese.jsonl`, 610118098 bytes, Last-Modified Fri, 30 Oct 2026 23:11:54 GMT, fetched 2026-12-05; 447028 lines read, 434810 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 446246 sentences read, 268357 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 58.8 s | 234.4 MB |
| convert | 27.8 s | 951.4 MB |
| link examples | 143.2 s | 951.4 MB |
| normalise | 6.1 s | 707.0 MB |
| validate entries | 4.5 s | 27.9 MB |
| build | 13.1 s | 657.5 MB |

## Counts

* Entries: 67151; forms rows: 570457; search keys: 435040; English gloss words: 51158.
* From the converter: {'records_read': 434810, 'entries': 67151, 'form_rows_added_from_form_records': 2441, 'form_records_already_in_table': 375020, 'form_records_unresolved': 38874, 'senses_bare_form_pointer': 132}

## Size

* Pack: 9293572 bytes in 84 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 425120}.
* By part (bytes): {'e': 7194889, 'i': 1501229, 'NOTICE.md': 2287, 'manifest.json': 34654, 'g': 560181, 'LICENSE.txt': 332}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 67151 | 100.0% |
| `p` | 67151 | 100.0% |
| `s` | 67151 | 100.0% |
| `g` | 41377 | 61.6% |
| `fm` | 54655 | 81.4% |
| `ex` | 12105 | 18.0% |
| `ety` | 39030 | 58.1% |
| `rel` | 5662 | 8.4% |
| senses with an example | 4168 of 92403 | 4.5% |
| senses with tags | 40610 of 92403 | 43.9% |
| senses with synonyms | 21189 of 92403 | 22.9% |
| entries with any example (sense or Tatoeba) | 13397 | 20.0% |

Examples: {'pairs_read': 268357, 'pairs_blocked': 1299, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 283, 'too many digits': 228, "the word 'naked'": 61, "the word 'suicidio'": 56, "the word 'sexo'": 49, "the phrase '\\\\b(me|te|se|nos) afog'": 46, "the phrase '\\\\b(me|te|se|nos) mat(o|a|as|am|amos|ei|ou|aram|aste)\\\\b'": 38, "the word 'merda'": 21, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 20, "the word 'penis'": 20, "the word 'dick'": 17, "the word 'puta'": 17, "the word 'torture'": 15, "the word 'fuck'": 14, "the word 'bullshit'": 14, "the word 'shit'": 13, "the word 'ass'": 13, "the word 'suicidou'": 12, "the word 'prostituta'": 12, "the word 'tortured'": 12, "the word 'sexy'": 11, "the word 'sexual'": 11, 'an e-mail address or a link': 10, "the word 'bitch'": 10, "the word 'piss'": 9}, 'pairs_in_length_range': 257222, 'pairs_linked_to_an_entry': 231110, 'links_dropped_translation_does_not_say_the_gloss': 661826, 'entries': 67151, 'entries_sensitive_without_tatoeba': 394, 'entries_with_tatoeba_examples': 12105, 'entries_with_a_wiktionary_sense_example': 2687, 'entries_with_any_example': 13397, 'share_entries_with_any_example': 0.1995, 'entries_by_number_of_tatoeba_examples': {'1': 3613, '2': 1628, '3': 6864}}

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
* 182: form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) (e.g. cum -> com, u -> o, si -> se, fio -> filho, fio -> filhos)
* 144: sense dropped: tagged proscribed (e.g. time, AIDS, box, box, box)
* 126: record dropped: headword not in the language's script (e.g. nº, 6, &, 69, 24/7)
* 90: sense dropped: tagged offensive (e.g. negro, cabra, mongol, polaco, macaco)
* 71: sense dropped: no gloss (e.g. datar, dental, rota, tope, jogo)
* 57: form not kept: its sense is tagged dated (filters.drop_form_tags) (e.g. hem -> hein, oca -> ocra, pancake -> panqueca, volleyball -> voleibol, matinée -> matinê)
* 49: example dropped: a blocked word, link or number (e.g. me, nada, h, s, casa)
* 22: form dropped: the source marked it with an error- tag (e.g. abulo, sine quibus non, sós, averiguo, empedirno)
* 19: sense dropped: tagged slur (e.g. giaour, crioulo, crioulo, nego, romanista)
* 13: sense tag removed: an error- tag (e.g. pelado: error-lua-exec, paisano: error-unknown-tag, paisano: error-unknown-tag, paisano: error-unknown-tag, galado: error-unknown-tag)
* 7: sense dropped: tagged pejorative (e.g. cotista, com os dias contados, tiozão, tiozinho, tiazona)
* 2: etymology cleaned: template remnants removed (e.g. formiga, xara)
* 1: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. cetona: ketone (organic chemicals with the >CO functional group))

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
