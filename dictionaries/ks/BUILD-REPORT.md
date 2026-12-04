# Build report: Kashmiri dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Kashmiri/kaikki.org-dictionary-Kashmiri.jsonl`, 4694912 bytes, Last-Modified Fri, 30 Oct 2026 23:33:41 GMT, fetched 2026-12-04; 2391 lines read, 2123 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 280 sentences read, 231 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 1.9 s | 27.1 MB |
| convert | 0.2 s | 26.3 MB |
| link examples | 0.1 s | 25.3 MB |
| normalise | 0.1 s | 23.1 MB |
| validate entries | 0.0 s | 19.3 MB |
| build | 0.1 s | 26.5 MB |

## Counts

* Entries: 1487; forms rows: 2297; search keys: 3741; English gloss words: 2412.
* From the converter: {'records_read': 2123, 'entries': 1487, 'form_rows_added_from_form_records': 22, 'form_records_already_in_table': 140, 'form_records_unresolved': 10, 'senses_bare_form_pointer': 0, 'other_script_entries': 524, 'other_script_spellings': 524, 'other_script_spellings_with_vowel_marks': 386}

## Size

* Pack: 132441 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 54766}.
* By part (bytes): {'e': 79872, 'NOTICE.md': 1463, 'manifest.json': 12237, 'g': 16946, 'i': 21593, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1487 | 100.0% |
| `p` | 1487 | 100.0% |
| `s` | 1487 | 100.0% |
| `g` | 1000 | 67.2% |
| `fm` | 378 | 25.4% |
| `ety` | 1012 | 68.1% |
| `rel` | 90 | 6.1% |
| senses with an example | 64 of 2255 | 2.8% |
| senses with tags | 232 of 2255 | 10.3% |
| senses with synonyms | 167 of 2255 | 7.4% |
| entries with any example (sense or Tatoeba) | 58 | 3.9% |

Examples: {'pairs_read': 231, 'pairs_blocked': 231, 'pairs_blocked_by_reason': {"the word 'b'": 72, "the word 'mie'": 72, "the word 'aysi'": 2, "the word 'eys'": 2, "the word 'suar'": 2, "the word 'qyah'": 2, "the word 'afsoos'": 2, "the word 'vaarai'": 1, "the word 'walyuw'": 1, "the word 'nazah'": 1, "the word 'patmi'": 1, "the word 'az'": 1, "the word 'tom'": 1, "the word 'tim'": 1, "the word 'veyn'": 1, "the word 'tchusaa'": 1, "the word 'hiekaa'": 1, "the word 'yied'": 1, "the word 'wadav'": 1, "the word 'saaway'": 1, "the word 'mubaarakh'": 1, "the word 'ahalun'": 1, "the word 'amal'": 1, "the word 'kaar'": 1, "the word 'harkath'": 1}, 'pairs_in_length_range': 0, 'pairs_linked_to_an_entry': 0, 'links_dropped_translation_does_not_say_the_gloss': 0, 'entries': 1487, 'entries_sensitive_without_tatoeba': 14, 'entries_with_tatoeba_examples': 0, 'entries_with_a_wiktionary_sense_example': 58, 'entries_with_any_example': 58, 'share_entries_with_any_example': 0.039, 'entries_by_number_of_tatoeba_examples': {}}

Links to words the pack lacks, dropped: 341.

## Skipped by the converter, by reason

* 1808: form dropped: not in the language's script (e.g. nār, 𑆤𑆳𑆫𑇀, āvāz, āb, 𑆄𑆧𑇀)
* 416: record dropped: headword not in the language's script (e.g. पर, बादाम, ज़बान, जहाज़, आब)
* 19: record dropped: no usable sense (e.g. اوش, مٔچھ, کیاہ, سۄاد, پاتھٕناوُن)
* 17: sense dropped: tagged archaic (e.g. اوش, سُل, سُل, دَجہِ, پَشُن)
* 10: sense dropped: tagged rare (e.g. مٔچھ, سۄاد, تٕژھ, پاتھٕناوُن, پاتھُن)
* 10: form not kept: its base word is not an entry (e.g. گۄڈنِچ -> گۄڈنیُٛک, کَشیٖر -> کٔشیٖر, ژھاوجہِ -> ژھاوٕج, ہونہِ -> ہوٗنؠ, نٔے -> نٔوؠ)
* 4: sense dropped: tagged offensive (e.g. پَنٛجٲبؠ, پَنٛجٲبؠ, بِہٲرؠ, بِہٲرؠ)
* 4: sense dropped: tagged derogatory (e.g. بِہٲرؠ, بِہٲرؠ, بَنٛگٲلؠ, بَنٛگٲلؠ)
* 2: sense dropped: tagged obsolete (e.g. وُلٹُن, نیٛوٗل)
* 2: sense dropped: tagged vulgar (e.g. ٹٔٹ, لَدُن)
* 2: example dropped: a blocked word, link or number (e.g. پان مارُن, پان مارُن)
* 1: sense dropped: tagged misspelling (e.g. کیاہ)
* 1: gloss holds unparsed markup (e.g. ژۆمرَن)

## Not covered by the engines

* 1487: no ipa engine configured (e.g. نار, آواز, آب, شیر, موج, آزاد, ناس, گان, سال, باغ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
