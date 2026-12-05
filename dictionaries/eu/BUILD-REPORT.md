# Build report: Basque dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Basque/kaikki.org-dictionary-Basque.jsonl`, 61560997 bytes, Last-Modified Fri, 30 Oct 2026 22:53:41 GMT, fetched 2026-12-04; 18747 lines read, 17722 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 6438 sentences read, 2175 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 14.7 s | 81.6 MB |
| convert | 2.4 s | 228.7 MB |
| link examples | 2.9 s | 222.4 MB |
| normalise | 1.2 s | 215.1 MB |
| validate entries | 0.4 s | 19.7 MB |
| build | 3.3 s | 222.9 MB |

## Counts

* Entries: 4694; forms rows: 241921; search keys: 195850; English gloss words: 4962.
* From the converter: {'records_read': 17722, 'entries': 4694, 'form_rows_added_from_form_records': 62, 'form_records_already_in_table': 2758, 'form_records_unresolved': 189}

## Size

* Pack: 1739055 bytes in 14 files; largest file {'name': 'e0002.jsonl.gz', 'bytes': 256866}.
* By part (bytes): {'e': 1141229, 'i': 510786, 'NOTICE.md': 2271, 'manifest.json': 45992, 'g': 38449, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 4694 | 100.0% |
| `p` | 4694 | 100.0% |
| `s` | 4694 | 100.0% |
| `g` | 2 | 0.0% |
| `fm` | 4197 | 89.4% |
| `ex` | 536 | 11.4% |
| `ety` | 3642 | 77.6% |
| `rel` | 260 | 5.5% |
| senses with an example | 252 of 6233 | 4.0% |
| senses with tags | 4371 of 6233 | 70.1% |
| senses with synonyms | 1144 of 6233 | 18.4% |
| entries with any example (sense or Tatoeba) | 672 | 14.3% |

Examples: {'pairs_read': 2175, 'pairs_blocked': 15, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 5, 'too many digits': 2, "the word 'kondoirik'": 1, "the phrase '\\\\bburuaz beste\\\\b'": 1, "the word 'sexu'": 1, "the word 'bortxaketa'": 1, "the word 'kabroia'": 1, "the word 'fuck'": 1, "the word 'suicidal'": 1, "the word 'puta'": 1}, 'pairs_in_length_range': 2000, 'pairs_linked_to_an_entry': 1298, 'links_dropped_translation_does_not_say_the_gloss': 3264, 'entries': 4694, 'entries_sensitive_without_tatoeba': 29, 'entries_with_tatoeba_examples': 536, 'entries_with_a_wiktionary_sense_example': 195, 'entries_with_any_example': 672, 'share_entries_with_any_example': 0.1432, 'entries_by_number_of_tatoeba_examples': {'1': 249, '2': 99, '3': 188}}

Links to words the pack lacks, dropped: 2892.

## Skipped by the converter, by reason

* 10328: record dropped: no usable sense (e.g. die, radio, bio, balik, begin)
* 10180: sense dropped: no gloss (e.g. die, bio, balik, begin, du)
* 189: form not kept: its base word is not an entry (e.g. hire -> your, ondo -> hondo, abei -> aba, abak -> aba, abak -> aba)
* 77: sense dropped: tagged rare (e.g. lizarki, aba, amore, ope, ari)
* 28: sense dropped: tagged abbreviation (e.g. mar., letra, ig., as., al.)
* 28: sense dropped: tagged archaic (e.g. ze, guda, uri, etse, beltz)
* 24: sense dropped: tagged nonstandard (e.g. radio, ur, parra, errez, errez)
* 17: sense dropped: tagged derogatory (e.g. uso, puta, txakur, alu, marikoi)
* 13: sense dropped: tagged proscribed (e.g. aeroplano, cello, razionalismo, mauka, abonu)
* 12: sense dropped: tagged obsolete (e.g. anu, ze, ope, denda, erri)
* 4: sense dropped: tagged vulgar (e.g. alu, zakilkada, buztan, tirrin)
* 2: sense dropped: tagged offensive (e.g. ofentsiba, espainiera)
* 1: example dropped: a blocked word, link or number (e.g. madarikatu)

## Not covered by the engines

* 4694: no ipa engine configured (e.g. abdomen, on, robot, de, te, o, zero, seme, be, are)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
