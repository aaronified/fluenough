# Build report: Kashmiri dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Kashmiri/kaikki.org-dictionary-Kashmiri.jsonl`, 4694912 bytes, Last-Modified Fri, 30 Oct 2026 23:33:41 GMT, fetched 2026-12-16; 2391 lines read, 2123 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 2.1 s | 27.2 MB |
| convert | 0.2 s | 29.4 MB |
| normalise | 0.1 s | 23.8 MB |
| validate entries | 0.0 s | 19.7 MB |
| build | 0.1 s | 27.5 MB |

## Counts

* Entries: 1765; forms rows: 2294; search keys: 4016; English gloss words: 2517.
* From the converter: {'records_read': 2401, 'entries': 1765, 'form_rows_added_from_form_records': 22, 'form_records_already_in_table': 140, 'form_records_unresolved': 10, 'senses_bare_form_pointer': 0, 'other_script_entries': 524, 'other_script_spellings': 524, 'other_script_spellings_with_vowel_marks': 386}

## Size

* Pack: 143911 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 50908}.
* By part (bytes): {'e': 87041, 'NOTICE.md': 1916, 'manifest.json': 12702, 'g': 18188, 'i': 23734, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1765 | 100.0% |
| `p` | 1765 | 100.0% |
| `s` | 1765 | 100.0% |
| `g` | 1000 | 56.7% |
| `fm` | 378 | 21.4% |
| `ety` | 1012 | 57.3% |
| `rel` | 98 | 5.6% |
| senses with an example | 64 of 2551 | 2.5% |
| senses with tags | 462 of 2551 | 18.1% |
| senses with synonyms | 171 of 2551 | 6.7% |
| entries with any example (sense or Tatoeba) | 58 | 3.3% |

Links to words the pack lacks, dropped: 310.

## Skipped by the converter, by reason

* 1808: form dropped: not in the language's script (e.g. nār, 𑆤𑆳𑆫𑇀, āvāz, āb, 𑆄𑆧𑇀)
* 416: record dropped: headword not in the language's script (e.g. पर, बादाम, ज़बान, जहाज़, आब)
* 19: record dropped: no usable sense (e.g. اوش, مٔچھ, کیاہ, سۄاد, پاتھٕناوُن)
* 17: sense dropped: tagged archaic (e.g. اوش, سُل, سُل, دَجہِ, پَشُن)
* 10: sense dropped: tagged rare (e.g. مٔچھ, سۄاد, تٕژھ, پاتھٕناوُن, پاتھُن)
* 10: form not kept: its base word is not an entry (e.g. گۄڈنِچ -> گۄڈنیُٛک, کَشیٖر -> کٔشیٖر, ژھاوجہِ -> ژھاوٕج, ہونہِ -> ہوٗنؠ, نٔے -> نٔوؠ)
* 4: sense dropped: tagged offensive (e.g. پَنٛجٲبؠ, پَنٛجٲبؠ, بِہٲرؠ, بِہٲرؠ)
* 4: sense dropped: tagged derogatory (e.g. بِہٲرؠ, بِہٲرؠ, بَنٛگٲلؠ, بَنٛگٲلؠ)
* 3: form dropped: a combining mark after a space (notation fragment) (e.g. کُنٛز ٕ, کَتھ ٕ, گونٛژھ ٕ)
* 2: sense dropped: tagged obsolete (e.g. وُلٹُن, نیٛوٗل)
* 2: sense dropped: tagged vulgar (e.g. ٹٔٹ, لَدُن)
* 2: example dropped: a blocked word, link or number (e.g. پان مارُن, پان مارُن)
* 1: sense dropped: tagged misspelling (e.g. کیاہ)
* 1: gloss holds unparsed markup (e.g. ژۆمرَن)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
