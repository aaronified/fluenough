# Build report: Gujarati dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Gujarati/kaikki.org-dictionary-Gujarati.jsonl`, 20496234 bytes, Last-Modified Fri, 30 Oct 2026 23:08:06 GMT, fetched 2026-12-05; 7626 lines read, 6566 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 168 sentences read, 142 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.5 s | 80.6 MB |
| convert | 0.9 s | 56.5 MB |
| link examples | 0.3 s | 51.3 MB |
| normalise | 0.8 s | 75.4 MB |
| validate entries | 0.2 s | 20.5 MB |
| build | 0.6 s | 53.7 MB |

## Counts

* Entries: 5990; forms rows: 18964; search keys: 14399; English gloss words: 7056.
* From the converter: {'records_read': 6566, 'entries': 5990, 'form_rows_added_from_form_records': 86, 'form_records_already_in_table': 235, 'form_records_unresolved': 34, 'senses_bare_form_pointer': 2}

## Size

* Pack: 635115 bytes in 11 files; largest file {'name': 'e0000.jsonl.gz', 'bytes': 83840}.
* By part (bytes): {'e': 490188, 'NOTICE.md': 2387, 'manifest.json': 7085, 'g': 59569, 'i': 75556, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 5990 | 100.0% |
| `p` | 5990 | 100.0% |
| `s` | 5990 | 100.0% |
| `g` | 4270 | 71.3% |
| `ipa` | 5990 | 100.0% |
| `ph` | 5990 | 100.0% |
| `fm` | 2122 | 35.4% |
| `ex` | 65 | 1.1% |
| `ety` | 4980 | 83.1% |
| `rel` | 121 | 2.0% |
| senses with an example | 382 of 8093 | 4.7% |
| senses with tags | 1698 of 8093 | 21.0% |
| senses with synonyms | 1281 of 8093 | 15.8% |
| entries with any example (sense or Tatoeba) | 396 | 6.6% |

Examples: {'pairs_read': 142, 'pairs_blocked': 1, 'pairs_blocked_by_reason': {'too many digits': 1}, 'pairs_in_length_range': 112, 'pairs_linked_to_an_entry': 64, 'links_dropped_translation_does_not_say_the_gloss': 227, 'entries': 5990, 'entries_sensitive_without_tatoeba': 17, 'entries_with_tatoeba_examples': 65, 'entries_with_a_wiktionary_sense_example': 339, 'entries_with_any_example': 396, 'share_entries_with_any_example': 0.0661, 'entries_by_number_of_tatoeba_examples': {'1': 46, '2': 13, '3': 6}}

Links to words the pack lacks, dropped: 1785.

## Skipped by the converter, by reason

* 10019: form dropped: not in the language's script (e.g. gujrātī, gujrātī, vikṣanrī, phrā̃sīsī, urdū)
* 3795: form dropped: the source marked it with an error- tag (e.g. સારા, સારા, સારી, લાંબા, લાંબા)
* 134: record dropped: no usable sense (e.g. ઉર્દૂ, ઉદકજન, આસંદી, ઉદજન, કહવા)
* 86: sense dropped: tagged rare (e.g. ઉર્દૂ, ઉર્દૂ, ઉર્દૂ, ખૂન, સલામ)
* 60: record dropped: headword not in the language's script (e.g. ૧, لسان, ૨, ૩, ૪)
* 51: sense dropped: tagged obsolete (e.g. ગરીબ, સ્ત્રીચિન્હ, માથેમીંડું, હક, હકતાલા)
* 49: form dropped: a combining mark after a space (notation fragment) (e.g. ઇતિહાસ ો, રંગસૂત્ર ો, ઉમેરણ ો, ઉંદર ો, બાળક ો)
* 34: form not kept: its base word is not an entry (e.g. તારો -> તારું, ઉજવણી -> ઉજમણું, દાંત -> હાથીદાંત, કાલ -> કાળ, નીચે -> નીચ)
* 24: sense dropped: tagged derogatory (e.g. રાજ ચાલાવવું, ઓથાર, ચાટલું, બિલાડો, ઘરડાંઘર)
* 13: form dropped: a template leak ({{ or }} in its text) (e.g. {{{1}}}ો ({{{1}}}o), {{{1}}}ા, {{{1}}}ાઓ ({{{1}}}ā, {{{1}}}āo), {{{1}}}ા ({{{1}}}ā), {{{1}}}ાઓ ({{{1}}}āo))
* 11: sense dropped: tagged archaic (e.g. કોળી, કોળી, કોળી, લકડકોટ, ચાહા)
* 9: sense dropped: tagged misspelling (e.g. ઉદકજન, પરણાવું, ઉપર, સિલેટી, સિલોટી)
* 7: sense dropped: tagged nonstandard (e.g. ગિરજા, પારપત્ર, મોટાપા, બરામદા, હવાઈ જહાજ)
* 7: sense dropped: tagged vulgar (e.g. ગાંડ આંગળી કરવું, ગાંડ આંગળી કરવું, હગવું, ચોદવું, બાયલો)
* 5: sense dropped: tagged offensive (e.g. કાળું, ધોબી, અછૂત, મારવાડી, વાઘરી)
* 4: sense dropped: tagged slur (e.g. મારવાડી, કાફર, બાંડિયો, કાળિયો)
* 3: sense dropped: tagged pronunciation-spelling (e.g. બેન, ગીનાન, પ્રાથના)
* 2: sense tag removed: an error- tag (e.g. સત શ્રી અકાલ: error-unknown-tag, સત શ્રી અકાલ: error-unknown-tag)
* 2: sense dropped: no gloss (e.g. તમાલ, પારિજાતક)
* 1: sense dropped: tagged pejorative (e.g. બામણ)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
