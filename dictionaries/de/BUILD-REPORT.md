# Build report: German dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/German/kaikki.org-dictionary-German.jsonl`, 1095258648 bytes, Last-Modified Fri, 30 Oct 2026 23:13:57 GMT, fetched 2026-12-04; 371793 lines read, 358995 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 788134 sentences read, 487183 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 103.9 s | 383.8 MB |
| convert | 70.5 s | 1887.1 MB |
| link examples | 266.6 s | 2056.4 MB |
| normalise | 19.5 s | 1785.5 MB |
| validate entries | 9.3 s | 32.9 MB |
| build | 24.8 s | 1290.8 MB |

## Counts

* Entries: 81714; forms rows: 1545672; search keys: 479139; English gloss words: 45341.
* From the converter: {'records_read': 358995, 'entries': 81714, 'form_rows_added_from_form_records': 11036, 'form_records_already_in_table': 470307, 'form_records_unresolved': 27338}

## Size

* Pack: 16809205 bytes in 99 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 623150}.
* By part (bytes): {'e': 14157609, 'i': 1864775, 'NOTICE.md': 2395, 'manifest.json': 81825, 'g': 702273, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 81714 | 100.0% |
| `p` | 81714 | 100.0% |
| `s` | 81714 | 100.0% |
| `g` | 52707 | 64.5% |
| `ipa` | 81478 | 99.7% |
| `ph` | 81478 | 99.7% |
| `fm` | 77370 | 94.7% |
| `ex` | 22222 | 27.2% |
| `ety` | 66688 | 81.6% |
| `rel` | 7141 | 8.7% |
| senses with an example | 9588 of 103724 | 9.2% |
| senses with tags | 77555 of 103724 | 74.8% |
| senses with synonyms | 18108 of 103724 | 17.5% |
| entries with any example (sense or Tatoeba) | 25688 | 31.4% |

Examples: {'pairs_read': 487183, 'pairs_blocked': 2256, 'pairs_blocked_by_reason': {'too many digits': 559, "the word 'tatoeba'": 321, "the phrase '\\\\b(?:mich|dich|sich|uns|euch) (?:\\\\w+ ){0,2}(?:umzubringen|umgebracht|umbringen|toten|getotet|erschiessen|erschossen|erschoss|erschiesst|erschießen|erschießt)\\\\b'": 227, "the word 'sex'": 82, "the word 'selbstmord'": 78, "the word 'arsch'": 71, "the phrase '\\\\b(?:bringt|brachte|bringe|bringen|brachten|bringst|bringe) (?:\\\\w+ ){0,2}(?:mich|dich|sich|uns|euch) (?:\\\\w+ ){0,2}um\\\\b'": 58, "the word 'scheiße'": 48, "the word 'fuck'": 36, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 31, "the word 'ertrank'": 28, "the word 'dick'": 27, "the word 'sexy'": 25, "the phrase '\\\\b(?:mir|dir|sich|uns|euch) (?:\\\\w+ ){0,2}das leben (?:zu )?(?:nehmen|genommen)\\\\b'": 25, "the word 'ass'": 25, "the word 'arschloch'": 22, "the word 'shit'": 19, "the word 'scheiß'": 18, "the word 'bitch'": 18, "the word 'fucking'": 17, "the word 'kondom'": 16, 'an e-mail address or a link': 16, "the phrase '\\\\b(?:totet|totete|toten|tote|totest) (?:\\\\w+ ){0,2}(?:mich|dich|sich) (?:selbst)?\\\\b'": 13, "the word 'scheißegal'": 13, "the phrase '\\\\b(?:nahm|nahmen|nimmt|nehme|nehmen|nimmst|nehmt)\\\\b (?:\\\\w+ ){0,2}(?:mir|dir|sich|uns|euch) (?:\\\\w+ ){0,2}das leben\\\\b'": 12}, 'pairs_in_length_range': 464436, 'pairs_linked_to_an_entry': 412865, 'links_dropped_translation_does_not_say_the_gloss': 1303589, 'entries': 81714, 'entries_sensitive_without_tatoeba': 417, 'entries_with_tatoeba_examples': 22222, 'entries_with_a_wiktionary_sense_example': 6905, 'entries_with_any_example': 25688, 'share_entries_with_any_example': 0.3144, 'entries_by_number_of_tatoeba_examples': {'1': 6862, '2': 3038, '3': 12322}}

Links to words the pack lacks, dropped: 32643.

## Skipped by the converter, by reason

* 27338: form not kept: its base word is not an entry (e.g. A -> Arbeitsjuden, A -> Å, dies -> dieses, PM -> Papiermaschine, PM -> Personenmonat)
* 4508: record dropped: no usable sense (e.g. nu, nu, feist, new, dar)
* 3368: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 2131: sense dropped: tagged archaic (e.g. nu, nu, dar, was, so)
* 1820: sense dropped: tagged obsolete (e.g. new, Japanese, so, complex, rotten)
* 1093: sense dropped: tagged derogatory (e.g. feist, bourgeois, bourgeois, Witz, blad)
* 877: sense dropped: tagged rare (e.g. rite, bass, Apfel, Herz, Herz)
* 278: sense dropped: tagged vulgar (e.g. Maus, fucking, prost, ficken, ficken)
* 209: sense dropped: tagged nonstandard (e.g. ab, bei, n, ABC, Fr)
* 113: sense dropped: tagged offensive (e.g. blond, rot, rot, neger, Zigeuner)
* 95: example dropped: a blocked word, link or number (e.g. zählen, Seele, pro, c., zeigen)
* 71: sense dropped: tagged misspelling (e.g. sie, Disaster, ect., säkulär, Frohnleichnam)
* 58: record dropped: headword not in the language's script (e.g. 1, @, 100, 0., 1.)
* 55: sense dropped: tagged proscribed (e.g. tun, gleich, Mille, z.B., desto)
* 17: sense dropped: no gloss (e.g. erbrechen, nicht wahr, brechend, Ansäuern, Softwaretest)
* 12: sense dropped: tagged slur (e.g. Facharbeiter, Bombenleger, Ölauge, Fachkraft, Schwarzkopf)
* 3: sense dropped: tagged pejorative (e.g. Viech, Frisöse, Gesundbeter)

## Not covered by the engines

* 232: engine error: CannotRead (e.g. DVD, SMS, X, BS, h, CD, hm, PC, à, PPS)
* 4: engine error: RecursionError (e.g. Doppel-T-Stein, Atom-U-Boot, Atom-Jagd-U-Boot, Jagd-U-Boot)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
