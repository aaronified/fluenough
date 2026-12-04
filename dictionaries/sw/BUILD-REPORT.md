# Build report: Swahili dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Swahili/kaikki.org-dictionary-Swahili.jsonl`, 86485272 bytes, Last-Modified Fri, 30 Oct 2026 23:14:14 GMT, fetched 2026-12-04; 21723 lines read, 20690 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 4588 sentences read, 4079 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 16.0 s | 96.5 MB |
| convert | 3.3 s | 162.7 MB |
| link examples | 2.8 s | 162.0 MB |
| normalise | 1.3 s | 170.3 MB |
| validate entries | 0.6 s | 21.5 MB |
| build | 2.3 s | 179.7 MB |

## Counts

* Entries: 10655; forms rows: 151254; search keys: 124611; English gloss words: 9553.
* From the converter: {'records_read': 20690, 'entries': 10655, 'form_rows_added_from_form_records': 403, 'form_records_already_in_table': 3616, 'form_records_unresolved': 5955}

## Size

* Pack: 1841166 bytes in 19 files; largest file {'name': 'i0002.tsv.gz', 'bytes': 206769}.
* By part (bytes): {'e': 1208149, 'i': 527392, 'NOTICE.md': 2397, 'manifest.json': 14465, 'g': 88434, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 10655 | 100.0% |
| `p` | 10655 | 100.0% |
| `s` | 10655 | 100.0% |
| `g` | 3 | 0.0% |
| `ipa` | 10638 | 99.8% |
| `ph` | 10638 | 99.8% |
| `fm` | 7632 | 71.6% |
| `ex` | 1552 | 14.6% |
| `ety` | 6828 | 64.1% |
| `rel` | 441 | 4.1% |
| senses with an example | 314 of 13182 | 2.4% |
| senses with tags | 9848 of 13182 | 74.7% |
| senses with synonyms | 1807 of 13182 | 13.7% |
| entries with any example (sense or Tatoeba) | 1756 | 16.5% |

Examples: {'pairs_read': 4079, 'pairs_blocked': 32, 'pairs_blocked_by_reason': {"the word 'uchi'": 4, 'too many digits': 4, "the word 'alijiua'": 3, "the word 'malaya'": 2, "the word 'shoga'": 2, "the word 'kujiua'": 1, 'an e-mail address or a link': 1, "the word 'uume'": 1, "the word 'sex'": 1, "the word 'bullshit'": 1, "the word 'raped'": 1, "the word 'suicide'": 1, "the word 'ngono'": 1, "the word 'uke'": 1, "the word 'sexual'": 1, "the word 'matiti'": 1, "the word 'kahaba'": 1, "the word 'ubakaji'": 1, "the word 'sexually'": 1, "the word 'shitty'": 1, "the word 'shit'": 1, "the word 'manii'": 1}, 'pairs_in_length_range': 3463, 'pairs_linked_to_an_entry': 2699, 'links_dropped_translation_does_not_say_the_gloss': 8211, 'entries': 10655, 'entries_sensitive_without_tatoeba': 62, 'entries_with_tatoeba_examples': 1552, 'entries_with_a_wiktionary_sense_example': 302, 'entries_with_any_example': 1756, 'share_entries_with_any_example': 0.1648, 'entries_by_number_of_tatoeba_examples': {'1': 714, '2': 280, '3': 558}}

Links to words the pack lacks, dropped: 1057.

## Skipped by the converter, by reason

* 5955: form not kept: its base word is not an entry (e.g. one -> -ona, take -> -taka, some -> -soma, we -> -wa, uwe -> -wa)
* 113: record dropped: no usable sense (e.g. babu, ama, poni, hakuna matata, zuri)
* 63: record dropped: headword not in the language's script (e.g. وَ, مُيُ, مُيُوْنِ, ضِهِرِشِ, يَغُ)
* 55: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 49: sense dropped: tagged rare (e.g. babu, ama, ama, poni, hakuna matata)
* 28: sense dropped: tagged obsolete (e.g. makasi, wakia, fungate, thumuni, thumuni)
* 18: sense dropped: no gloss (e.g. makani, kinga, mraba, mhazigi, pangusa)
* 16: sense dropped: tagged derogatory (e.g. fala, juha, ngamia, kupe, mzungu)
* 8: sense dropped: tagged vulgar (e.g. kuma, tomba, mkundu, mkundu, nyau)
* 7: sense dropped: tagged archaic (e.g. li, pawa, kashfa, mvi, kondo)
* 5: sense dropped: tagged offensive (e.g. mwanaharamu, kumamake, kuma ya mamako, kumanyoko, kumanina)
* 3: example dropped: a blocked word, link or number (e.g. afya, afya, tarehe)
* 3: sense dropped: tagged misspelling (e.g. viombo, thamana, Kikombe ya Umoja)
* 1: sense dropped: tagged nonstandard (e.g. mumo)

## Not covered by the engines

* 17: engine error: CannotRead (e.g. Mwiraqw, Kiiraqw, Kixhosa, mwana-CCM, Mxhosa, vitamini C, vitamini B12, vitamini B1, vitamini B2, vitamini B3)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
