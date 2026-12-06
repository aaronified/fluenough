# Build report: Italian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Italian/kaikki.org-dictionary-Italian.jsonl`, 779439733 bytes, Last-Modified Fri, 30 Oct 2026 22:55:06 GMT, fetched 2026-12-05; 624122 lines read, 604426 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 997096 sentences read, 653128 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 65.9 s | 397.6 MB |
| convert | 45.0 s | 1538.4 MB |
| link examples | 289.8 s | 1946.9 MB |
| normalise | 19.1 s | 1448.1 MB |
| validate entries | 7.2 s | 34.0 MB |
| build | 26.9 s | 1241.0 MB |

## Counts

* Entries: 140434; forms rows: 1109174; search keys: 698782; English gloss words: 75904.
* From the converter: {'records_read': 604426, 'entries': 140434, 'form_rows_added_from_form_records': 282181, 'form_records_already_in_table': 171475, 'form_records_unresolved': 62664, 'senses_bare_form_pointer': 81}

## Size

* Pack: 15379482 bytes in 164 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 542844}.
* By part (bytes): {'e': 11639746, 'i': 2636718, 'NOTICE.md': 2386, 'manifest.json': 66290, 'g': 1034013, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 140434 | 100.0% |
| `p` | 140434 | 100.0% |
| `s` | 140434 | 100.0% |
| `g` | 70191 | 50.0% |
| `ipa` | 140328 | 99.9% |
| `ph` | 140328 | 99.9% |
| `fm` | 91524 | 65.2% |
| `ex` | 14169 | 10.1% |
| `ety` | 70567 | 50.2% |
| `rel` | 10705 | 7.6% |
| senses with an example | 3980 of 174550 | 2.3% |
| senses with tags | 96205 of 174550 | 55.1% |
| senses with synonyms | 17600 of 174550 | 10.1% |
| entries with any example (sense or Tatoeba) | 15848 | 11.3% |

Examples: {'pairs_read': 653128, 'pairs_blocked': 3791, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 894, 'too many digits': 304, "the word 'naked'": 209, "the phrase '\\\\b(uccidermi|uccidersi)\\\\b'": 154, "the word 'sesso'": 138, "the word 'cazzo'": 137, "the word 'drowned'": 112, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 93, "the phrase '\\\\b(si e|mi sono|ti sei) (ucciso|uccisa)\\\\b'": 91, "the word 'merda'": 76, "the word 'culo'": 56, "the phrase '\\\\b(mi|ti|si) (uccido|uccidi|uccide|uccidiamo|uccidono|uccise|uccisero)\\\\b'": 52, "the word 'puttana'": 47, "the word 'suicidato'": 46, "the word 'suicidio'": 44, "the word 'tortured'": 42, "the word 'torture'": 41, "the word 'sexy'": 40, "the word 'sessuale'": 35, "the word 'fuck'": 34, "the word 'suicidarsi'": 33, "the word 'fanculo'": 31, "the word 'suicido'": 29, 'an e-mail address or a link': 28, "the word 'sessuali'": 26}, 'pairs_in_length_range': 621935, 'pairs_linked_to_an_entry': 547306, 'links_dropped_translation_does_not_say_the_gloss': 1194600, 'entries': 140434, 'entries_sensitive_without_tatoeba': 401, 'entries_with_tatoeba_examples': 14169, 'entries_with_a_wiktionary_sense_example': 2950, 'entries_with_any_example': 15848, 'share_entries_with_any_example': 0.1129, 'entries_by_number_of_tatoeba_examples': {'1': 3222, '2': 1643, '3': 9304}}

Links to words the pack lacks, dropped: 6993.

## Skipped by the converter, by reason

* 62664: form not kept: its base word is not an entry (e.g. abada -> bada, abalienate -> abalienato, aberrate -> aberrato, abominate -> abominato, abrase -> abraso)
* 5060: record dropped: no usable sense (e.g. the, color, can, o, sun)
* 3180: sense dropped: tagged archaic (e.g. color, are, fero, facere, men)
* 1890: sense tag removed: an error- tag (e.g. de: error-lua-exec, van: error-lua-exec, te: error-lua-exec, euro: error-lua-exec, euro: error-lua-exec)
* 1874: sense dropped: tagged rare (e.g. sun, tomato, el, grazie, torta)
* 1561: sense dropped: tagged obsolete (e.g. can, be, euro, radio, el)
* 715: sense dropped: tagged vulgar (e.g. dare, volatile, pesce, uccello, cappella)
* 345: sense dropped: tagged derogatory (e.g. vacca, compare, becco, mona, puttana)
* 242: form dropped: the source marked it with an error- tag (e.g. pianora, èsser, són, siàm, sém)
* 229: sense dropped: tagged misspelling (e.g. the, o, e, li, và)
* 123: sense dropped: no gloss (e.g. raro, raro, allenatore, puro, finito)
* 44: example dropped: a blocked word, link or number (e.g. li, accusa, rompere, rompere, di)
* 44: sense dropped: tagged proscribed (e.g. acetone, anaconda, acme, acme, melograno)
* 33: sense dropped: tagged nonstandard (e.g. gli, lettera, scendere, scendere, cè)
* 30: sense dropped: tagged offensive (e.g. negro, negro, negro, nano, pelo)
* 11: record dropped: headword not in the language's script (e.g. 6, &, 24/7, 1º, 1ª)
* 3: sense dropped: tagged slur (e.g. ladyboy, giaurro, travone)
* 2: form not kept: its sense is tagged auxiliary (filters.drop_form_tags) (e.g. reddire -> redire, risguardare -> riguardare)
* 1: sense dropped: tagged pejorative (e.g. rimbambinire)

## Not covered by the engines

* 106: engine error: CannotRead (e.g. DVD, SMS, RN, CD, CD-ROM, TV, LCD, RPG, VHS, BMW)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
