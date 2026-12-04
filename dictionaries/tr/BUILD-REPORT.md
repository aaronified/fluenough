# Build report: Turkish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Turkish/kaikki.org-dictionary-Turkish.jsonl`, 462889173 bytes, Last-Modified Fri, 30 Oct 2026 23:01:41 GMT, fetched 2026-12-04; 46254 lines read, 41278 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 750476 sentences read, 658105 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 52.8 s | 493.7 MB |
| convert | 49.1 s | 2069.6 MB |
| link examples | 228.4 s | 2195.6 MB |
| normalise | 11.8 s | 1526.4 MB |
| validate entries | 4.6 s | 26.6 MB |
| build | 23.7 s | 1401.2 MB |

## Counts

* Entries: 21967; forms rows: 1446800; search keys: 1207082; English gloss words: 22053.
* From the converter: {'records_read': 41278, 'entries': 21967, 'form_rows_added_from_form_records': 965, 'form_records_already_in_table': 17900, 'form_records_unresolved': 1718}

## Size

* Pack: 12360413 bytes in 57 files; largest file {'name': 'e0019.jsonl.gz', 'bytes': 452121}.
* By part (bytes): {'i': 3250372, 'e': 8825705, 'NOTICE.md': 2275, 'manifest.json': 28342, 'g': 253390, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 21967 | 100.0% |
| `p` | 21967 | 100.0% |
| `s` | 21967 | 100.0% |
| `g` | 10 | 0.0% |
| `fm` | 16683 | 75.9% |
| `ex` | 9159 | 41.7% |
| `ety` | 18943 | 86.2% |
| `rel` | 2646 | 12.0% |
| senses with an example | 2325 of 30366 | 7.7% |
| senses with tags | 8321 of 30366 | 27.4% |
| senses with synonyms | 6293 of 30366 | 20.7% |
| entries with any example (sense or Tatoeba) | 9828 | 44.7% |

Examples: {'pairs_read': 658105, 'pairs_blocked': 2772, 'pairs_blocked_by_reason': {'too many digits': 522, "the word 'tatoeba'": 388, "the word 'intihar'": 192, "the word 'cıplak'": 163, "the phrase '\\\\bkendi(?:ni|mi|ne|n)\\\\b (?:\\\\w+ ){0,2}oldur\\\\w*'": 159, "the word 'cinsel'": 97, "the word 'seks'": 90, "the word 'fuck'": 47, "the word 'seksi'": 47, "the word 'ass'": 45, "the word 'shit'": 45, "the word 'dick'": 41, "the word 'tecavuz'": 34, "the word 'fucking'": 32, "the phrase '\\\\bstrangl'": 32, "the phrase '\\\\bkendi(?:ni|mi|ne|n)\\\\b (?:\\\\w+ ){0,2}vur(?:m\\\\w*|d\\\\w*|ur\\\\b|ac\\\\w*|uy\\\\w*)'": 30, "the word 'porno'": 27, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 26, "the word 'bok'": 24, "the phrase '\\\\bkendi(?:ni|mi|ne|n)\\\\b (?:\\\\w+ ){0,2}yak(?:m\\\\w*|[tı]\\\\w*|ar\\\\b|ac\\\\w*|ıy\\\\w*)'": 24, "the word 'fahise'": 24, "the word 'sex'": 20, "the word 'prezervatif'": 19, 'an e-mail address or a link': 18, "the word 'intihara'": 17}, 'pairs_in_length_range': 614515, 'pairs_linked_to_an_entry': 499525, 'links_dropped_translation_does_not_say_the_gloss': 979696, 'entries': 21967, 'entries_sensitive_without_tatoeba': 125, 'entries_with_tatoeba_examples': 9159, 'entries_with_a_wiktionary_sense_example': 1811, 'entries_with_any_example': 9828, 'share_entries_with_any_example': 0.4474, 'entries_by_number_of_tatoeba_examples': {'1': 1698, '2': 932, '3': 6529}}

Links to words the pack lacks, dropped: 11929.

## Skipped by the converter, by reason

* 27441: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 1891: record dropped: no usable sense (e.g. ab, abdal, planet, and, it)
* 1718: form not kept: its base word is not an entry (e.g. robot -> mutfak robotu, DNA -> deoksiribonükleik asit DNA, balam -> bala, balan -> bala, MS -> milattan sonra)
* 960: sense dropped: tagged archaic (e.g. abdal, and, tin, bap, kara)
* 640: sense dropped: tagged dialectal (e.g. ten, as, men, pin, er)
* 618: sense dropped: tagged obsolete (e.g. ab, dar, ham, dem, kip)
* 150: sense dropped: tagged derogatory (e.g. it, it, mal, top, bok)
* 144: sense dropped: tagged vulgar (e.g. mal, nah, nah, am, bok)
* 120: sense dropped: tagged misspelling (e.g. dilbilgisi, ala, ayle, TC, emir)
* 79: sense dropped: tagged rare (e.g. planet, tin, su, yurt, cet)
* 50: sense dropped: tagged regional (e.g. yurt, yurt, maya, maya, dene)
* 48: example dropped: a blocked word, link or number (e.g. penis, alan, ki, hela, kurmak)
* 48: sense dropped: no gloss (e.g. damper, agami, kolay, fason, amfibi)
* 43: sense dropped: tagged adana (e.g. dal, dal, tat, dalga, bile)
* 31: sense dropped: tagged offensive (e.g. avel, avel, kömür, keçi, göt)
* 31: sense dropped: tagged cyprus (e.g. guli, pastro, bulli, potin, bülbül)
* 25: sense dropped: tagged nonstandard (e.g. stad, demi, personel, dakka, pisik)
* 21: sense dropped: tagged proscribed (e.g. burda, gaste, yanlız, yanlız, yanlız)
* 17: sense dropped: tagged burdur (e.g. sıcak, evren, evren, cici, bastırma)
* 16: sense dropped: tagged afyonkarahisar (e.g. er, dal, tat, yer, ayna)
* 16: record dropped: headword not in the language's script (e.g. 101, 0., 1., 2., 3.)
* 15: sense dropped: tagged konya (e.g. kara, apa, kuş, eğe, eğe)
* 12: sense dropped: tagged niğde (e.g. var, yıldız, sav, ayna, kuş)
* 10: sense dropped: tagged denizli (e.g. bile, yelken, tatlı, pardı, pardı)
* 7: sense dropped: tagged antalya (e.g. gale, tat, bahna, emlik, emlik)
* 7: sense dropped: tagged lubunyaca (e.g. manti, kolika, süpet, similya, laço)
* 6: sense dropped: tagged isparta (e.g. ayna, elçi, iğ, yelmek, kırnak)
* 5: sense dropped: tagged diyarbakır (e.g. kanat, tüy, tepmek, hedik, kardaş)
* 4: sense dropped: tagged kayseri (e.g. yer, körük, taslamak, taslamak)
* 4: sense dropped: tagged elazığ (e.g. sav, hezan, cücük, cücük)
* 4: sense dropped: tagged muğla (e.g. yeşil, tepmek, bastırma, yıkık)
* 4: sense dropped: tagged tokat (e.g. körük, ören, iye, küpdüşen)
* 3: sense dropped: tagged yozgat (e.g. tepmek, nörüyon, pıttık)
* 1: sense dropped: tagged slur (e.g. kâfir)
* 1: sense dropped: tagged ağrı (e.g. yüngül)

## Not covered by the engines

* 21967: no ipa engine configured (e.g. pound, fa, abdest, abdomen, abide, on, bone, robot, de, de)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
