# Build report: Polish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Polish/kaikki.org-dictionary-Polish.jsonl`, 897507064 bytes, Last-Modified Fri, 30 Oct 2026 23:38:41 GMT, fetched 2026-12-05; 200176 lines read, 168329 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 137216 sentences read, 78113 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 85.1 s | 133.6 MB |
| convert | 50.4 s | 1606.1 MB |
| link examples | 50.4 s | 1588.9 MB |
| normalise | 15.2 s | 1561.5 MB |
| validate entries | 7.1 s | 29.9 MB |
| build | 27.7 s | 1400.2 MB |

## Counts

* Entries: 69495; forms rows: 1594343; search keys: 929320; English gloss words: 47899.
* From the converter: {'records_read': 168329, 'entries': 69495, 'form_rows_added_from_form_records': 4832, 'form_records_already_in_table': 87851, 'form_records_unresolved': 13322, 'senses_bare_form_pointer': 861}

## Size

* Pack: 16199271 bytes in 99 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 549928}.
* By part (bytes): {'i': 2874961, 'e': 12623261, 'NOTICE.md': 2381, 'manifest.json': 39871, 'g': 658469, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 69495 | 100.0% |
| `p` | 69495 | 100.0% |
| `s` | 69495 | 100.0% |
| `g` | 34752 | 50.0% |
| `ipa` | 69143 | 99.5% |
| `ph` | 69143 | 99.5% |
| `fm` | 57747 | 83.1% |
| `ex` | 9129 | 13.1% |
| `ety` | 65650 | 94.5% |
| `rel` | 10203 | 14.7% |
| senses with an example | 6212 of 111068 | 5.6% |
| senses with tags | 89187 of 111068 | 80.3% |
| senses with synonyms | 31791 of 111068 | 28.6% |
| entries with any example (sense or Tatoeba) | 12984 | 18.7% |

Examples: {'pairs_read': 78113, 'pairs_blocked': 504, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 62, 'too many digits': 54, "the word 'naked'": 24, "the word 'samobojstwo'": 18, "the word 'ass'": 15, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 14, "the word 'drowned'": 13, "the word 'gowno'": 12, "the word 'bitch'": 12, "the word 'kurwa'": 8, "the word 'dick'": 7, "the word 'seks'": 7, "the word 'butt'": 6, "the phrase '\\\\bchce (?:mi sie )?umrzec\\\\b'": 6, "the word 'piss'": 5, "the word 'shit'": 5, "the word 'samobojstwa'": 5, "the word 'fuck'": 5, "the phrase '\\\\b(?:podci|podcin|przeci|przecin)\\\\w* (?:\\\\w+ ){0,2}sobie'": 5, "the word 'pierdnał'": 5, "the word 'pierdnełas'": 5, "the word 'seksu'": 4, "the phrase '\\\\bzabi(?:c|ł|l|j)\\\\w* (?:\\\\w+ ){0,2}sie\\\\b'": 4, "the word 'cipka'": 4, "the word 'cock'": 4}, 'pairs_in_length_range': 69226, 'pairs_linked_to_an_entry': 59959, 'links_dropped_translation_does_not_say_the_gloss': 123426, 'entries': 69495, 'entries_sensitive_without_tatoeba': 575, 'entries_with_tatoeba_examples': 9129, 'entries_with_a_wiktionary_sense_example': 5069, 'entries_with_any_example': 12984, 'share_entries_with_any_example': 0.1868, 'entries_by_number_of_tatoeba_examples': {'1': 3465, '2': 1378, '3': 4286}}

Links to words the pack lacks, dropped: 37892.

## Skipped by the converter, by reason

* 108974: form dropped: the source marked it with an error- tag (e.g. on, ona, ono, oni, one)
* 13322: form not kept: its base word is not an entry (e.g. point -> pointa, Angola -> Angol, we -> used mostly before words that begin with consonant clusters, me -> moje, pico -> pica)
* 6237: record dropped: no usable sense (e.g. pies, war, war, um, adamant)
* 4799: sense dropped: tagged obsolete (e.g. war, but, um, dar, minister)
* 3456: sense dropped: tagged middle (e.g. absent, absent, port, port, port)
* 2317: sense dropped: tagged derogatory (e.g. pies, pies, pies, zero, minister)
* 2113: sense dropped: tagged archaic (e.g. tan, wet, ni, kopa, li)
* 953: sense dropped: tagged dialectal (e.g. nu, war, pupa, kawa, kobieta)
* 928: sense dropped: tagged vulgar (e.g. oral, kurwa, kurwa, kurwa, kurwa)
* 835: sense dropped: tagged rare (e.g. mandat, idiom, kara, kata, kilo)
* 147: sense dropped: tagged proscribed (e.g. familia, harmonia, genitalia, autor, ora)
* 131: sense dropped: tagged offensive (e.g. krowa, kurwa, kurwa, dziwka, pizda)
* 69: example dropped: a blocked word, link or number (e.g. bank, po, murzyn, trzepać gruchę, ogon)
* 59: sense dropped: tagged nonstandard (e.g. pika, ogonek, huligan, ekstrema, perfum)
* 45: form dropped: not in the language's script (e.g. 1., 2., 3., 4., 5.)
* 27: sense dropped: no gloss (e.g. fit, tatar, mula, bardzo, lulek)
* 12: sense dropped: tagged misspelling (e.g. huj, huj, napewno, dziubek, kociołek Panoramixa)
* 7: gloss holds unparsed markup (e.g. prawda, ramię, próg, bacówka, powstać)
* 6: sense tag removed: an error- tag (e.g. nadmarzniecie: error-lua-exec, łani: error-lua-exec, łani: error-lua-exec, pustogłów: error-lua-exec, radzać: error-lua-exec)
* 3: sense dropped: tagged slur (e.g. papista, chaj, papistka)

## Not covered by the engines

* 352: engine error: CannotRead (e.g. quiz, van, DVD, HIV, vox populi, cover, vel, live, live, live)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
