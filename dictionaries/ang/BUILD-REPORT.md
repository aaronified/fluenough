# Build report: Old English dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Old%20English/kaikki.org-dictionary-OldEnglish.jsonl`, 140580442 bytes, Last-Modified Fri, 30 Oct 2026 23:21:36 GMT, fetched 2026-12-05; 68904 lines read, 64521 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 904 sentences read, 830 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 20.3 s | 81.7 MB |
| convert | 6.9 s | 289.6 MB |
| link examples | 2.7 s | 241.4 MB |
| normalise | 1.5 s | 235.9 MB |
| validate entries | 0.6 s | 24.7 MB |
| build | 3.1 s | 213.6 MB |

## Counts

* Entries: 13626; forms rows: 253691; search keys: 107637; English gloss words: 10725.
* From the converter: {'records_read': 64521, 'entries': 13626, 'form_rows_added_from_form_records': 1733, 'form_records_already_in_table': 19409, 'form_records_unresolved': 47510, 'senses_bare_form_pointer': 24}

## Size

* Pack: 2095323 bytes in 21 files; largest file {'name': 'i0001.tsv.gz', 'bytes': 146747}.
* By part (bytes): {'e': 1557380, 'i': 388215, 'NOTICE.md': 2292, 'manifest.json': 12660, 'g': 134443, 'LICENSE.txt': 333}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 13626 | 100.0% |
| `p` | 13626 | 100.0% |
| `s` | 13626 | 100.0% |
| `g` | 2793 | 20.5% |
| `fm` | 11936 | 87.6% |
| `ex` | 260 | 1.9% |
| `ety` | 12617 | 92.6% |
| `rel` | 888 | 6.5% |
| senses with an example | 590 of 20487 | 2.9% |
| senses with tags | 2186 of 20487 | 10.7% |
| senses with synonyms | 544 of 20487 | 2.7% |
| entries with any example (sense or Tatoeba) | 693 | 5.1% |

Examples: {'pairs_read': 830, 'pairs_blocked': 11, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 2, "the word 'pussy'": 2, "the word 'suicide'": 1, "the word 'hæmede'": 1, "the word 'ilcahæmedeþ'": 1, "the word 'shit'": 1, "the word 'sluts'": 1, "the word 'hore'": 1, "the word 'sex'": 1}, 'pairs_in_length_range': 725, 'pairs_linked_to_an_entry': 415, 'links_dropped_translation_does_not_say_the_gloss': 835, 'entries': 13626, 'entries_sensitive_without_tatoeba': 68, 'entries_with_tatoeba_examples': 260, 'entries_with_a_wiktionary_sense_example': 479, 'entries_with_any_example': 693, 'share_entries_with_any_example': 0.0509, 'entries_by_number_of_tatoeba_examples': {'1': 164, '2': 40, '3': 56}}

Links to words the pack lacks, dropped: 6950.

## Skipped by the converter, by reason

* 47510: form not kept: its base word is not an entry (e.g. pie -> pēo, name -> nōme, fa -> fāh, abide -> ābīdan, abide -> ābīdan)
* 3664: form dropped: not in the language's script (e.g. -, -, -, -, ᚩᚾ)
* 483: sense dropped: tagged reconstruction (e.g. beat, beg, ese, mot, mot)
* 412: record dropped: no usable sense (e.g. os, stand, beat, beg, beginan)
* 76: sense dropped: tagged rare (e.g. os, os, stand, beginan, sin)
* 38: record dropped: headword not in the language's script (e.g. ⁊, ᚷᚫᚷᚩᚷᚫ, ᛗᚫᚷᚫ, ᛗᚫᚷ, ᛗᛖᛞᚢ)
* 10: sense tag removed: an error- tag (e.g. was: error-unknown-tag, was: error-unknown-tag, dung: error-unknown-tag, ist: error-unknown-tag, hest: error-unknown-tag)
* 10: sense dropped: no gloss (e.g. hice, cempa, gefeoht, selfbana, helleflor)
* 3: example dropped: a blocked word, link or number (e.g. te, ofslean, sylfmyrþ)
* 2: sense dropped: tagged archaic (e.g. wealh, missere)
* 1: sense dropped: tagged misspelling (e.g. færbu)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
