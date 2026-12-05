# Build report: Sumerian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Sumerian/kaikki.org-dictionary-Sumerian.jsonl`, 2313965 bytes, Last-Modified Fri, 30 Oct 2026 23:08:03 GMT, fetched 2026-12-05; 2503 lines read, 1254 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 2.5 s | 26.8 MB |
| convert | 0.1 s | 22.2 MB |
| normalise | 0.0 s | 18.9 MB |
| validate entries | 0.0 s | 18.9 MB |
| build | 0.0 s | 21.9 MB |

## Counts

* Entries: 792; forms rows: 245; search keys: 807; English gloss words: 1597.
* From the converter: {'records_read': 1254, 'entries': 792, 'form_rows_added_from_form_records': 230, 'form_records_already_in_table': 14, 'form_records_unresolved': 11, 'senses_bare_form_pointer': 0}

## Size

* Pack: 48368 bytes in 6 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 26714}.
* By part (bytes): {'NOTICE.md': 1463, 'manifest.json': 4773, 'g': 10197, 'e': 26714, 'i': 4891, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 792 | 100.0% |
| `p` | 792 | 100.0% |
| `s` | 792 | 100.0% |
| `fm` | 173 | 21.8% |
| `ety` | 115 | 14.5% |
| `rel` | 35 | 4.4% |
| senses with an example | 38 of 1587 | 2.4% |
| senses with tags | 59 of 1587 | 3.7% |
| senses with synonyms | 30 of 1587 | 1.9% |
| entries with any example (sense or Tatoeba) | 33 | 4.2% |

Links to words the pack lacks, dropped: 87.

## Skipped by the converter, by reason

* 1559: form dropped: not in the language's script (e.g. nam-dub₃-sa, namdubsa, nam-gu₅-li, namguli, sag̃)
* 21: record dropped: headword not in the language's script (e.g. 𒐈, 𒑆, 𒐊, 𒐉, 𒐋)
* 20: form dropped: the source marked it with an error- tag (e.g. 𒃲𒃲, 𒋾𒋾, 𒌉𒌉, form 𒅊𒅊, 𒁻)
* 11: form not kept: its base word is not an entry (e.g. 𒋼 -> 𒈨𒋼, 𒋼 -> 𒋼𒂗, 𒈹 -> 𒀭𒈹, 𒀕 -> 𒋼𒀕, 𒆘 -> 𒀭𒆘)
* 2: example dropped: a blocked word, link or number (e.g. 𒀲𒆳𒊏, 𒋼𒀀𒀝𒆤)
* 1: sense dropped: tagged rare (e.g. 𒈙)
* 1: record dropped: no usable sense (e.g. 𒈙)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
