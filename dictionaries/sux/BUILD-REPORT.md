# Build report: Sumerian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Sumerian/kaikki.org-dictionary-Sumerian.jsonl`, 2313965 bytes, Last-Modified Fri, 30 Oct 2026 23:08:03 GMT, fetched 2026-12-16; 2503 lines read, 1254 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 1.9 s | 26.9 MB |
| convert | 0.4 s | 43.8 MB |
| normalise | 0.1 s | 34.6 MB |
| validate entries | 0.1 s | 20.5 MB |
| build | 0.4 s | 45.2 MB |

## Counts

* Entries: 8136; forms rows: 252; search keys: 15869; English gloss words: 4161.
* From the converter: {'records_read': 8615, 'entries': 8136, 'form_rows_added_from_form_records': 237, 'form_records_already_in_table': 14, 'form_records_unresolved': 4, 'senses_bare_form_pointer': 0}

## Size

* Pack: 347138 bytes in 14 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 96781}.
* By part (bytes): {'e': 192630, 'NOTICE.md': 2698, 'manifest.json': 6848, 'g': 47851, 'i': 96781, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8136 | 100.0% |
| `p` | 8136 | 100.0% |
| `s` | 8136 | 100.0% |
| `rd` | 7268 | 89.3% |
| `fm` | 180 | 2.2% |
| `ety` | 115 | 1.4% |
| `rel` | 40 | 0.5% |
| senses with an example | 38 of 10966 | 0.3% |
| senses with tags | 92 of 10966 | 0.8% |
| senses with synonyms | 32 of 10966 | 0.3% |
| entries with any example (sense or Tatoeba) | 33 | 0.4% |

Links to words the pack lacks, dropped: 69.

## Skipped by the converter, by reason

* 1559: form dropped: not in the language's script (e.g. nam-dub₃-sa, namdubsa, nam-gu₅-li, namguli, sag̃)
* 21: record dropped: headword not in the language's script (e.g. 𒐈, 𒑆, 𒐊, 𒐉, 𒐋)
* 20: form dropped: the source marked it with an error- tag (e.g. 𒃲𒃲, 𒋾𒋾, 𒌉𒌉, form 𒅊𒅊, 𒁻)
* 4: form not kept: its base word is not an entry (e.g. 𒆘 -> 𒀭𒆘, 𒉣 -> 𒉣𒆠, 𒊿 -> 𒊿𒊿, 𒀼 -> 𒐈)
* 2: example dropped: a blocked word, link or number (e.g. 𒀲𒆳𒊏, 𒋼𒀀𒀝𒆤)
* 1: sense dropped: tagged rare (e.g. 𒈙)
* 1: record dropped: no usable sense (e.g. 𒈙)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
