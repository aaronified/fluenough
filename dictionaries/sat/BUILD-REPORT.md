# Build report: Santali dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Santali/kaikki.org-dictionary-Santali.jsonl`, 1688787 bytes, Last-Modified Fri, 30 Oct 2026 23:23:30 GMT, fetched 2026-12-16; 989 lines read, 885 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-12, licence CC BY 2.0 FR; 6355 sentences read, 5663 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 11.9 s | 84.3 MB |
| convert | 0.1 s | 25.1 MB |
| link examples | 0.4 s | 30.1 MB |
| normalise | 0.1 s | 28.1 MB |
| validate entries | 0.1 s | 19.0 MB |
| build | 0.1 s | 24.0 MB |

## Counts

* Entries: 881; forms rows: 2176; search keys: 2875; English gloss words: 908.
* From the converter: {'records_read': 914, 'entries': 881, 'form_rows_added_from_form_records': 2, 'form_records_already_in_table': 14, 'form_records_unresolved': 3, 'senses_bare_form_pointer': 0}

## Size

* Pack: 88326 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 63548}.
* By part (bytes): {'NOTICE.md': 3136, 'manifest.json': 3336, 'g': 5794, 'e': 63548, 'i': 12183, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 881 | 100.0% |
| `p` | 881 | 100.0% |
| `s` | 881 | 100.0% |
| `g` | 2 | 0.2% |
| `ipa` | 878 | 99.7% |
| `ph` | 878 | 99.7% |
| `fm` | 151 | 17.1% |
| `ex` | 211 | 24.0% |
| `ety` | 214 | 24.3% |
| `rel` | 2 | 0.2% |
| senses with an example | 97 of 995 | 9.7% |
| senses with tags | 80 of 995 | 8.0% |
| senses with synonyms | 58 of 995 | 5.8% |
| entries with any example (sense or Tatoeba) | 251 | 28.5% |

Examples: {'pairs_read': 5663, 'pairs_blocked': 34, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 25, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'bastard'": 2, "the word 'wanker'": 2, "the word 'fucking'": 1, "the word 'shit'": 1, "the word 'drowned'": 1}, 'pairs_in_length_range': 5057, 'pairs_linked_to_an_entry': 2189, 'links_dropped_translation_does_not_say_the_gloss': 4354, 'entries': 881, 'entries_sensitive_without_tatoeba': 0, 'entries_with_tatoeba_examples': 211, 'entries_with_a_wiktionary_sense_example': 87, 'entries_with_any_example': 251, 'share_entries_with_any_example': 0.2849, 'entries_by_number_of_tatoeba_examples': {'1': 53, '2': 30, '3': 128}}

Links to words the pack lacks, dropped: 30.

## Skipped by the converter, by reason

* 1276: form dropped: the source marked it with an error- tag (e.g. ᱫᱟᱜᱨᱮᱱ, ᱫᱟᱜᱠᱤᱱᱨᱮᱱ, ᱫᱟᱜᱠᱚᱨᱮᱱ, ᱫᱟᱜᱟᱜ, ᱫᱟᱜᱨᱮᱭᱟᱜ)
* 1148: form dropped: not in the language's script (e.g. ôl cemet’, dak’, no-table-tags, sat-decl-noun, dak’)
* 47: form dropped: a template leak ({{ or }} in its text) (e.g. {{{14}}}, {{{27}}}, {{{5}}}, {{{6}}}, {{{18}}})
* 10: record dropped: headword not in the language's script (e.g. ᱕, ᱐, ᱑, ᱒, ᱓)
* 3: form not kept: its base word is not an entry (e.g. ᱦᱮᱰᱮᱡ -> ᱷᱮᱺᱰᱮᱹᱡ, ᱦᱮᱰᱮᱡ -> ᱷᱮᱺᱰᱮᱹᱡ, ᱠᱟᱱᱟ -> ᱠᱟᱱ)
* 1: sense dropped: no gloss (e.g. ᱟᱢᱟᱸ)
* 1: record dropped: no usable sense (e.g. ᱟᱢᱟᱸ)

## Not covered by the engines

* 3: engine error: CannotRead (e.g. ᱪᱩᱸᱫᱽᱸ, ᱥᱟ.ᱜᱟ.ᱭᱸ, ᱯᱟᱨᱪᱟᱸᱰᱽ)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
