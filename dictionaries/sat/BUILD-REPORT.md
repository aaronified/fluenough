# Build report: Santali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Santali/kaikki.org-dictionary-Santali.jsonl`, 1688787 bytes, Last-Modified Fri, 30 Oct 2026 23:23:30 GMT, fetched 2026-12-04; 989 lines read, 885 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 6331 sentences read, 5639 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.3 s | 84.3 MB |
| convert | 0.1 s | 23.0 MB |
| link examples | 0.4 s | 31.9 MB |
| normalise | 0.1 s | 27.9 MB |
| validate entries | 0.0 s | 18.5 MB |
| build | 0.1 s | 24.7 MB |

## Counts

* Entries: 852; forms rows: 3421; search keys: 4090; English gloss words: 884.
* From the converter: {'records_read': 885, 'entries': 852, 'form_rows_added_from_form_records': 2, 'form_records_already_in_table': 14, 'form_records_unresolved': 3}

## Size

* Pack: 95342 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 67927}.
* By part (bytes): {'NOTICE.md': 2387, 'manifest.json': 3219, 'g': 5625, 'e': 67927, 'i': 15855, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 852 | 100.0% |
| `p` | 852 | 100.0% |
| `s` | 852 | 100.0% |
| `g` | 2 | 0.2% |
| `ipa` | 849 | 99.6% |
| `ph` | 849 | 99.6% |
| `fm` | 151 | 17.7% |
| `ex` | 208 | 24.4% |
| `ety` | 214 | 25.1% |
| `rel` | 2 | 0.2% |
| senses with an example | 97 of 966 | 10.0% |
| senses with tags | 58 of 966 | 6.0% |
| senses with synonyms | 58 of 966 | 6.0% |
| entries with any example (sense or Tatoeba) | 248 | 29.1% |

Examples: {'pairs_read': 5639, 'pairs_blocked': 31, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 25, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'wanker'": 2, "the word 'fucking'": 1, "the word 'shit'": 1}, 'pairs_in_length_range': 5034, 'pairs_linked_to_an_entry': 2180, 'links_dropped_translation_does_not_say_the_gloss': 4323, 'entries': 852, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 208, 'entries_with_a_wiktionary_sense_example': 87, 'entries_with_any_example': 248, 'share_entries_with_any_example': 0.2911, 'entries_by_number_of_tatoeba_examples': {'1': 52, '2': 29, '3': 127}}

Links to words the pack lacks, dropped: 30.

## Skipped by the converter, by reason

* 1224: form dropped: not in the language's script (e.g. ôl cemet’, dak’, no-table-tags, sat-decl-noun, dak’)
* 10: record dropped: headword not in the language's script (e.g. ᱕, ᱐, ᱑, ᱒, ᱓)
* 3: form not kept: its base word is not an entry (e.g. ᱦᱮᱰᱮᱡ -> ᱷᱮᱺᱰᱮᱹᱡ, ᱦᱮᱰᱮᱡ -> ᱷᱮᱺᱰᱮᱹᱡ, ᱠᱟᱱᱟ -> ᱠᱟᱱ)
* 1: sense dropped: no gloss (e.g. ᱟᱢᱟᱸ)
* 1: record dropped: no usable sense (e.g. ᱟᱢᱟᱸ)

## Not covered by the engines

* 3: engine error: CannotRead (e.g. ᱪᱩᱸᱫᱽᱸ, ᱥᱟ.ᱜᱟ.ᱭᱸ, ᱯᱟᱨᱪᱟᱸᱰᱽ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
