# Build report: Hungarian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Hungarian/kaikki.org-dictionary-Hungarian.jsonl`, 590467907 bytes, Last-Modified Fri, 30 Oct 2026 23:29:35 GMT, fetched 2026-12-04; 78895 lines read, 74664 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 444726 sentences read, 169840 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 55.2 s | 176.3 MB |
| convert | 38.7 s | 1915.4 MB |
| link examples | 61.3 s | 2029.2 MB |
| normalise | 13.0 s | 1883.5 MB |
| validate entries | 5.8 s | 27.2 MB |
| build | 27.3 s | 1786.5 MB |

## Counts

* Entries: 35155; forms rows: 1944486; search keys: 1617064; English gloss words: 25109.
* From the converter: {'records_read': 74664, 'entries': 35155, 'form_rows_added_from_form_records': 1743, 'form_records_already_in_table': 35351, 'form_records_unresolved': 2128}

## Size

* Pack: 15882566 bytes in 81 files; largest file {'name': 'e0020.jsonl.gz', 'bytes': 406850}.
* By part (bytes): {'i': 4541815, 'e': 11004417, 'NOTICE.md': 2283, 'manifest.json': 35850, 'g': 297870, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 35155 | 100.0% |
| `p` | 35155 | 100.0% |
| `s` | 35155 | 100.0% |
| `g` | 5 | 0.0% |
| `fm` | 31239 | 88.9% |
| `ex` | 10064 | 28.6% |
| `ety` | 33388 | 95.0% |
| `rel` | 2589 | 7.4% |
| senses with an example | 5847 of 44343 | 13.2% |
| senses with tags | 19721 of 44343 | 44.5% |
| senses with synonyms | 8383 of 44343 | 18.9% |
| entries with any example (sense or Tatoeba) | 12754 | 36.3% |

Examples: {'pairs_read': 169840, 'pairs_blocked': 1589, 'pairs_blocked_by_reason': {"the word 'fuck'": 197, 'too many digits': 88, "the word 'tatoeba'": 79, "the word 'szar'": 48, "the word 'fucking'": 42, "the word 'shit'": 39, "the word 'meztelenül'": 32, "the word 'kurva'": 30, "the word 'asshole'": 29, "the word 'dick'": 26, "the word 'bassza'": 26, "the word 'faszom'": 25, "the word 'boobs'": 25, "the word 'baszd'": 21, "the word 'szex'": 19, "the word 'öngyilkosságot'": 18, "the word 'meztelen'": 18, "the word 'fucked'": 17, "the word 'pussy'": 17, "the word 'kibaszott'": 16, "the word 'seggfej'": 16, "the word 'szart'": 16, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 15, "the word 'öngyilkos'": 15, "the word 'faszt'": 15}, 'pairs_in_length_range': 146407, 'pairs_linked_to_an_entry': 115995, 'links_dropped_translation_does_not_say_the_gloss': 289228, 'entries': 35155, 'entries_sensitive_without_tatoeba': 188, 'entries_with_tatoeba_examples': 10064, 'entries_with_a_wiktionary_sense_example': 4697, 'entries_with_any_example': 12754, 'share_entries_with_any_example': 0.3628, 'entries_by_number_of_tatoeba_examples': {'1': 3092, '2': 1495, '3': 5477}}

Links to words the pack lacks, dropped: 15460.

## Skipped by the converter, by reason

* 184978: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 2128: form not kept: its base word is not an entry (e.g. OS -> Englishoperating system, tao -> társasági adó és osztalékadó, percent -> percen, luka -> third-person singular single-possession possessive of luk, fax -> faxüzenet)
* 1293: record dropped: no usable sense (e.g. al, bakter, sing, bel, haj)
* 1021: sense dropped: tagged archaic (e.g. eleven, al, bakter, bakter, sing)
* 490: sense dropped: tagged rare (e.g. bal, abbé, tíz, mink, mente)
* 344: sense dropped: tagged derogatory (e.g. here, bestia, bestia, bestia, bestia)
* 281: sense dropped: tagged dialectal (e.g. haj, mama, hun, papa, tik)
* 196: sense dropped: tagged obsolete (e.g. vers, franc, franc, fan, fan)
* 84: sense dropped: tagged misspelling (e.g. box, vive, bón, öre, bicigli)
* 83: sense dropped: tagged vulgar (e.g. franc, franc, kurva, kurva, kurva)
* 58: sense dropped: tagged proscribed (e.g. nej, mozi, lék, pumpa, teknősbéka)
* 31: sense dropped: tagged regional (e.g. ha, öreg, tészta, büszke, murva)
* 24: example dropped: a blocked word, link or number (e.g. fog, đồng, fix, anno, lélek)
* 20: sense dropped: tagged offensive (e.g. tata, cigány, rima, ugat, csőr)
* 16: sense dropped: tagged nonstandard (e.g. dong, dzsihad, hányik, ros hasana, pürroszi győzelem)
* 14: sense dropped: tagged pronunciation-spelling (e.g. mér, asszem, nemtom, aszittem, eccer)
* 8: sense dropped: tagged transylvania (e.g. kakas, punga, abonament, abonament, druzsba)
* 2: record dropped: headword not in the language's script (e.g. 1., 1.)
* 1: sense dropped: no gloss (e.g. aki nem dolgozik, ne is egyék)

## Not covered by the engines

* 35155: no ipa engine configured (e.g. fa, ablaut, kun, robot, de, de, van, te, GUI, bit)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
