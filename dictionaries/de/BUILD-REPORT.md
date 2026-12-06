# Build report: German dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/German/kaikki.org-dictionary-German.jsonl`, 1095258648 bytes, Last-Modified Fri, 30 Oct 2026 23:13:57 GMT, fetched 2026-12-05; 371793 lines read, 358995 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 788602 sentences read, 487411 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 202.1 s | 384.1 MB |
| convert | 83.9 s | 1880.5 MB |
| link examples | 272.5 s | 2056.8 MB |
| normalise | 20.4 s | 1785.5 MB |
| validate entries | 9.5 s | 33.2 MB |
| build | 26.3 s | 1290.2 MB |

## Counts

* Entries: 81714; forms rows: 1545211; search keys: 479081; English gloss words: 45341.
* From the converter: {'records_read': 358995, 'entries': 81714, 'form_rows_added_from_form_records': 11015, 'form_records_already_in_table': 470191, 'form_records_unresolved': 27334, 'senses_bare_form_pointer': 40}

## Size

* Pack: 16801051 bytes in 99 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 623147}.
* By part (bytes): {'e': 14154019, 'i': 1864149, 'NOTICE.md': 2395, 'manifest.json': 77890, 'g': 702270, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 81714 | 100.0% |
| `p` | 81714 | 100.0% |
| `s` | 81714 | 100.0% |
| `g` | 52707 | 64.5% |
| `ipa` | 81478 | 99.7% |
| `ph` | 81478 | 99.7% |
| `fm` | 77371 | 94.7% |
| `ex` | 22217 | 27.2% |
| `ety` | 66688 | 81.6% |
| `rel` | 7141 | 8.7% |
| senses with an example | 9577 of 103723 | 9.2% |
| senses with tags | 77553 of 103723 | 74.8% |
| senses with synonyms | 18107 of 103723 | 17.5% |
| entries with any example (sense or Tatoeba) | 25681 | 31.4% |

Examples: {'pairs_read': 487411, 'pairs_blocked': 2601, 'pairs_blocked_by_reason': {'too many digits': 560, "the word 'tatoeba'": 321, "the phrase '\\\\b(?:mich|dich|sich|uns|euch) (?:\\\\w+ ){0,2}(?:umzubringen|umgebracht|umbringen|toten|getotet|erschiessen|erschossen|erschoss|erschiesst|erschießen|erschießt)\\\\b'": 227, "the word 'naked'": 140, "the word 'sex'": 82, "the word 'selbstmord'": 78, "the word 'arsch'": 71, "the phrase '\\\\b(?:bringt|brachte|bringe|bringen|brachten|bringst|bringe) (?:\\\\w+ ){0,2}(?:mich|dich|sich|uns|euch) (?:\\\\w+ ){0,2}um\\\\b'": 58, "the word 'scheiße'": 48, "the word 'drowned'": 45, "the word 'fuck'": 36, "the word 'sexy'": 32, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 31, "the word 'ertrank'": 28, "the word 'dick'": 27, "the phrase '\\\\b(?:mir|dir|sich|uns|euch) (?:\\\\w+ ){0,2}das leben (?:zu )?(?:nehmen|genommen)\\\\b'": 25, "the word 'ass'": 25, "the word 'tortured'": 23, "the word 'arschloch'": 22, "the word 'breasts'": 19, "the word 'shit'": 19, "the word 'scheiß'": 18, "the word 'bitch'": 18, "the word 'fucking'": 17, "the word 'torture'": 17}, 'pairs_in_length_range': 464330, 'pairs_linked_to_an_entry': 412778, 'links_dropped_translation_does_not_say_the_gloss': 1323011, 'entries': 81714, 'entries_sensitive_without_tatoeba': 417, 'entries_with_tatoeba_examples': 22217, 'entries_with_a_wiktionary_sense_example': 6902, 'entries_with_any_example': 25681, 'share_entries_with_any_example': 0.3143, 'entries_by_number_of_tatoeba_examples': {'1': 6862, '2': 3037, '3': 12318}}

Links to words the pack lacks, dropped: 32642.

## Skipped by the converter, by reason

* 27334: form not kept: its base word is not an entry (e.g. A -> Arbeitsjuden, A -> Å, dies -> dieses, PM -> Papiermaschine, PM -> Personenmonat)
* 4508: record dropped: no usable sense (e.g. nu, nu, feist, new, dar)
* 3368: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 2131: sense dropped: tagged archaic (e.g. nu, nu, dar, was, so)
* 1820: sense dropped: tagged obsolete (e.g. new, Japanese, so, complex, rotten)
* 1093: sense dropped: tagged derogatory (e.g. feist, bourgeois, bourgeois, Witz, blad)
* 877: sense dropped: tagged rare (e.g. rite, bass, Apfel, Herz, Herz)
* 466: form dropped: the source marked it with an error- tag (e.g. worin, darin, hierin, worum, darum)
* 278: sense dropped: tagged vulgar (e.g. Maus, fucking, prost, ficken, ficken)
* 209: sense dropped: tagged nonstandard (e.g. ab, bei, n, ABC, Fr)
* 141: form not kept: its sense is tagged class (filters.drop_form_tags) (e.g. saugen -> staubsaugen, heissen -> heißen, geniessen -> genießen, schliessen -> schließen, giessen -> gießen)
* 113: sense dropped: tagged offensive (e.g. blond, rot, rot, neger, Zigeuner)
* 111: example dropped: a blocked word, link or number (e.g. zählen, Seele, pro, c., zeigen)
* 71: sense dropped: tagged misspelling (e.g. sie, Disaster, ect., säkulär, Frohnleichnam)
* 58: record dropped: headword not in the language's script (e.g. 1, @, 100, 0., 1.)
* 55: sense dropped: tagged proscribed (e.g. tun, gleich, Mille, z.B., desto)
* 17: sense dropped: no gloss (e.g. erbrechen, nicht wahr, brechend, Ansäuern, Softwaretest)
* 12: sense dropped: tagged slur (e.g. Facharbeiter, Bombenleger, Ölauge, Fachkraft, Schwarzkopf)
* 4: sense tag removed: an error- tag (e.g. Gruppe: error-lua-exec, ß: error-lua-exec, Kolk: error-unknown-tag, Kolk: error-unknown-tag)
* 3: sense dropped: tagged pejorative (e.g. Viech, Frisöse, Gesundbeter)
* 1: gloss holds unparsed markup (e.g. draufschlagen)

## Not covered by the engines

* 232: engine error: CannotRead (e.g. DVD, SMS, X, BS, h, CD, hm, PC, à, PPS)
* 4: engine error: RecursionError (e.g. Doppel-T-Stein, Atom-U-Boot, Atom-Jagd-U-Boot, Jagd-U-Boot)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
