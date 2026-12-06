# Build report: Aramaic (Imperial) dictionary, version 2026-12-05

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Aramaic/kaikki.org-dictionary-Aramaic.jsonl`, 4469385 bytes, Last-Modified None, fetched 2026-12-05; 2396 lines read, 2176 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 0.1 s | 22.4 MB |
| convert | 0.2 s | 26.6 MB |
| normalise | 0.0 s | 22.2 MB |
| validate entries | 0.0 s | 19.1 MB |
| build | 0.1 s | 25.5 MB |

## Counts

* Entries: 1874; forms rows: 2285; search keys: 2669; English gloss words: 2864.
* From the converter: {'records_read': 2176, 'entries': 1874, 'form_rows_added_from_form_records': 12, 'form_records_already_in_table': 5, 'form_records_unresolved': 99, 'senses_bare_form_pointer': 0}

## Size

* Pack: 113595 bytes in 7 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 40931}.
* By part (bytes): {'e': 73276, 'NOTICE.md': 1470, 'manifest.json': 4926, 'g': 19521, 'i': 14062, 'LICENSE.txt': 340}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 1874 | 100.0% |
| `p` | 1874 | 100.0% |
| `s` | 1874 | 100.0% |
| `g` | 708 | 37.8% |
| `fm` | 1004 | 53.6% |
| `ety` | 664 | 35.4% |
| `rel` | 18 | 1.0% |
| senses with an example | 13 of 2815 | 0.5% |
| senses with tags | 488 of 2815 | 17.3% |
| senses with synonyms | 8 of 2815 | 0.3% |
| entries with any example (sense or Tatoeba) | 10 | 0.5% |

Links to words the pack lacks, dropped: 127.

## Skipped by the converter, by reason

* 1430: form dropped: not in the language's script (e.g. kəṯaḇ, no-table-tags, arc-conj/G-strong, no-table-tags, -)
* 99: form not kept: its base word is not an entry (e.g. את -> אַנְתְּ, את -> אַתְּ, מלך -> מַלְכָּא, מלך -> מַלְכָּא, בית -> בַּיְתָא)
* 67: form dropped: the source marked it with an error- tag (e.g. כָּתֵב, כָּתְבָה, כָּתְבִין, כָּתְבָן, כָּתֵיב)
* 18: record dropped: headword not in the language's script (e.g. 𐡆𐡌𐡍𐡀, ܡܫܝܚܐ, 𐡌𐡋𐡊𐡀, 𐡁𐡉𐡍, 𐡉𐡓𐡇)
* 5: record dropped: no usable sense (e.g. אלעא, אכחדא, מקרי, דרדס, נמקא)
* 3: sense dropped: tagged rare (e.g. אכחדא, דרדס, נמקא)
* 2: sense tag removed: an error- tag (e.g. אדר: error-unknown-tag, אדת: error-unknown-tag)
* 1: sense dropped: tagged dialectal (e.g. אלעא)
* 1: sense dropped: no gloss (e.g. מקרי)
* 1: sense dropped: tagged misspelling (e.g. ארחא)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
