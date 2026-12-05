# Build report: Telugu dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Telugu/kaikki.org-dictionary-Telugu.jsonl`, 32823503 bytes, Last-Modified None, fetched 2026-12-04; 23342 lines read, 20799 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 318 sentences read, 314 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 10.5 s | 93.5 MB |
| convert | 1.3 s | 75.4 MB |
| link examples | 0.7 s | 64.8 MB |
| normalise | 1.2 s | 72.8 MB |
| validate entries | 0.3 s | 20.7 MB |
| build | 1.7 s | 79.5 MB |

## Counts

* Entries: 14362; forms rows: 15704; search keys: 28502; English gloss words: 11958.
* From the converter: {'records_read': 20799, 'entries': 14362, 'form_rows_added_from_form_records': 3169, 'form_records_already_in_table': 2695, 'form_records_unresolved': 434}

## Size

* Pack: 1204183 bytes in 20 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 175247}.
* By part (bytes): {'e': 864280, 'NOTICE.md': 2377, 'manifest.json': 7868, 'g': 154083, 'i': 175247, 'LICENSE.txt': 328}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 14362 | 100.0% |
| `p` | 14362 | 100.0% |
| `s` | 14362 | 100.0% |
| `g` | 2571 | 17.9% |
| `ipa` | 14362 | 100.0% |
| `ph` | 14362 | 100.0% |
| `fm` | 10823 | 75.4% |
| `ex` | 117 | 0.8% |
| `ety` | 7934 | 55.2% |
| `rel` | 1152 | 8.0% |
| senses with an example | 658 of 19309 | 3.4% |
| senses with tags | 2188 of 19309 | 11.3% |
| senses with synonyms | 4190 of 19309 | 21.7% |
| entries with any example (sense or Tatoeba) | 701 | 4.9% |

Examples: {'pairs_read': 314, 'pairs_blocked': 0, 'pairs_blocked_by_reason': {}, 'pairs_in_length_range': 277, 'pairs_linked_to_an_entry': 133, 'links_dropped_translation_does_not_say_the_gloss': 355, 'entries': 14362, 'entries_sensitive_without_tatoeba': 10, 'entries_with_tatoeba_examples': 117, 'entries_with_a_wiktionary_sense_example': 614, 'entries_with_any_example': 701, 'share_entries_with_any_example': 0.0488, 'entries_by_number_of_tatoeba_examples': {'1': 88, '2': 13, '3': 16}}

Links to words the pack lacks, dropped: 1922.

## Skipped by the converter, by reason

* 15295: form dropped: not in the language's script (e.g. karrī, ṭāksī, ṣāmpū, telugu, rautu mettanaitē gurraṁ mūḍu kāḷḷa mīda parigettutundi)
* 434: form not kept: its base word is not an entry (e.g. మళ్లీ -> మళ్లి, మరలా -> మరల, రాతి -> రాయి, మ -> మత్తేభవిక్రీడితము, ఉ -> ఉత్పలమాల)
* 130: record dropped: no usable sense (e.g. ఎఱ్ఱ, ఆసియా, గుద్ద, కుక్క, ఱంకుముండ)
* 89: sense dropped: tagged archaic (e.g. కత్తి, శైలము, హరితము, వరుణము, గంధకితము)
* 31: record dropped: headword not in the language's script (e.g. ౧, ౨, ౩, ౪, ౫)
* 24: sense dropped: tagged vulgar (e.g. పప్ప, గుద్ద, గుద్ద, పో, కుక్క)
* 16: sense dropped: tagged derogatory (e.g. గొర్రె, గజ్జి, గిడుగు, ఱంకుముండ, ముండ)
* 9: sense dropped: tagged misspelling (e.g. ఓటు, ఓటువేయు, ఆవులించు, ఆవులింత, కల్తీ)
* 6: sense dropped: tagged rare (e.g. నెల, తల్లితల్లి, దుగ్ధము, చీనీ, గణనయంత్రము)
* 6: sense dropped: no gloss (e.g. ఆసియా, సలహా, వృక్కసిరలు, హృద్ధమని, బ్రెజిలియను)
* 4: example dropped: a blocked word, link or number (e.g. సంభోగించు, అనాది, సౌర, లోలుడు)
* 4: sense dropped: tagged nonstandard (e.g. నైరుతి, అక్షింతలు, తలంబ్రాలు, తలంబరాలు)
* 3: sense dropped: tagged offensive (e.g. ఎవతె, వెర్రి, వెర్రిపూకు)
* 2: sense dropped: tagged obsolete (e.g. ఎఱ్ఱ, ఱేఁడు)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
