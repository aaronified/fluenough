# Build report: Malayalam dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Malayalam/kaikki.org-dictionary-Malayalam.jsonl`, 23945372 bytes, Last-Modified None, fetched 2026-12-04; 11688 lines read, 10672 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 884 sentences read, 821 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 9.4 s | 85.6 MB |
| convert | 0.8 s | 56.4 MB |
| link examples | 0.5 s | 49.6 MB |
| normalise | 0.8 s | 56.1 MB |
| validate entries | 0.3 s | 20.5 MB |
| build | 1.0 s | 59.7 MB |

## Counts

* Entries: 9728; forms rows: 9035; search keys: 17761; English gloss words: 9412.
* From the converter: {'records_read': 10672, 'entries': 9728, 'form_rows_added_from_form_records': 261, 'form_records_already_in_table': 296, 'form_records_unresolved': 41}

## Size

* Pack: 818333 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 102540}.
* By part (bytes): {'e': 607396, 'NOTICE.md': 2396, 'manifest.json': 6046, 'g': 99624, 'i': 102540, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 9728 | 100.0% |
| `p` | 9728 | 100.0% |
| `s` | 9728 | 100.0% |
| `g` | 205 | 2.1% |
| `ipa` | 9728 | 100.0% |
| `ph` | 9728 | 100.0% |
| `fm` | 2243 | 23.1% |
| `ex` | 274 | 2.8% |
| `ety` | 7142 | 73.4% |
| `rel` | 335 | 3.4% |
| senses with an example | 425 of 15205 | 2.8% |
| senses with tags | 1667 of 15205 | 11.0% |
| senses with synonyms | 2050 of 15205 | 13.5% |
| entries with any example (sense or Tatoeba) | 537 | 5.5% |

Examples: {'pairs_read': 821, 'pairs_blocked': 2, 'pairs_blocked_by_reason': {'too many digits': 1, "the word 'ലൈംഗിക'": 1}, 'pairs_in_length_range': 715, 'pairs_linked_to_an_entry': 372, 'links_dropped_translation_does_not_say_the_gloss': 723, 'entries': 9728, 'entries_sensitive_without_tatoeba': 49, 'entries_with_tatoeba_examples': 274, 'entries_with_a_wiktionary_sense_example': 273, 'entries_with_any_example': 537, 'share_entries_with_any_example': 0.0552, 'entries_by_number_of_tatoeba_examples': {'1': 179, '2': 52, '3': 43}}

Links to words the pack lacks, dropped: 1451.

## Skipped by the converter, by reason

* 10745: form dropped: not in the language's script (e.g. amma, no-table-tags, l-self, acchaṉ, no-table-tags)
* 190: record dropped: no usable sense (e.g. മരം, ചൊവ്വ, മീൻ, പേര്, നീ)
* 83: sense dropped: tagged archaic (e.g. മീൻ, മുതൽ, അയുതം, കേൾക്കുക, തൎക്കം)
* 69: sense dropped: tagged rare (e.g. മരം, പേര്, ഗണിനി, ഉള്ളി, ദൃശ്യം)
* 43: sense dropped: tagged obsolete (e.g. കളരി, പള്ളി, തുമ്പി, പൊരുത്തം, ഉറ)
* 41: form not kept: its base word is not an entry (e.g. തേക്ക് -> തേക്കുക, എന്റെ -> ഏൻ, ചെമപ്പ് -> ചുമപ്പ്, എന്റ -> എന്റെ, മലർ -> മയിർ)
* 30: sense dropped: tagged misspelling (e.g. കിരി, മദാമ, അലൂമിനിയം, ചിലവ്, പീഢനം)
* 27: record dropped: headword not in the language's script (e.g. ൧, ൨, ൩, ൪, ൫)
* 19: sense dropped: tagged vulgar (e.g. അടിക്കുക, കമ്പി, തായോളി, മയിർ, മയിർ)
* 13: sense dropped: tagged offensive (e.g. തന്ത, തള്ള, തള്ള, പിഴ, അൽപൻ)
* 12: sense dropped: no gloss (e.g. ചൊവ്വ, നീ, അവൻ, സൂര്യൻ, സഹിക്കുക)
* 8: sense dropped: tagged derogatory (e.g. നായ, ചരക്ക്, തീട്ടം, വാണം, വെടി)
* 5: example dropped: a blocked word, link or number (e.g. ഞെരുക്കുക, തൂക്കുക, കുന്തം, തൂങ്ങുക, വേഴ്ച)
* 2: sense dropped: tagged nonstandard (e.g. ശെരി, ഡകടർ)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
