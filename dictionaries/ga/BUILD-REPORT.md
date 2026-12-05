# Build report: Irish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Irish/kaikki.org-dictionary-Irish.jsonl`, 112227977 bytes, Last-Modified Fri, 30 Oct 2026 23:03:41 GMT, fetched 2026-12-04; 38988 lines read, 36576 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 3042 sentences read, 2447 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 17.1 s | 82.6 MB |
| convert | 4.5 s | 372.8 MB |
| link examples | 4.6 s | 352.4 MB |
| normalise | 2.1 s | 345.0 MB |
| validate entries | 1.0 s | 25.4 MB |
| build | 5.7 s | 346.7 MB |

## Counts

* Entries: 19988; forms rows: 348693; search keys: 285584; English gloss words: 19406.
* From the converter: {'records_read': 36576, 'entries': 19988, 'form_rows_added_from_form_records': 2373, 'form_records_already_in_table': 12294, 'form_records_unresolved': 2818}

## Size

* Pack: 3934894 bytes in 32 files; largest file {'name': 'i0004.tsv.gz', 'bytes': 220069}.
* By part (bytes): {'e': 2417098, 'i': 1299222, 'NOTICE.md': 2267, 'manifest.json': 24712, 'g': 191268, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 19988 | 100.0% |
| `p` | 19988 | 100.0% |
| `s` | 19988 | 100.0% |
| `g` | 13494 | 67.5% |
| `fm` | 18986 | 95.0% |
| `ex` | 912 | 4.6% |
| `ety` | 14581 | 72.9% |
| `rel` | 2682 | 13.4% |
| senses with an example | 1356 of 29629 | 4.6% |
| senses with tags | 7968 of 29629 | 26.9% |
| senses with synonyms | 5039 of 29629 | 17.0% |
| entries with any example (sense or Tatoeba) | 1804 | 9.0% |

Examples: {'pairs_read': 2447, 'pairs_blocked': 11, 'pairs_blocked_by_reason': {"the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'feinmharu'": 1, "the phrase '\\\\blamh\\\\w*\\\\b.{0,30}\\\\bb(h|m)?as fein\\\\b'": 1, "the word 'arse'": 1, "the word 'dick'": 1, "the word 'bullshit'": 1, "the word 'fucking'": 1, "the word 'foc'": 1, "the word 'peidifileach'": 1, "the phrase '\\\\bciocha (\\\\w+ ){0,2}mora\\\\b'": 1}, 'pairs_in_length_range': 2281, 'pairs_linked_to_an_entry': 1782, 'links_dropped_translation_does_not_say_the_gloss': 5071, 'entries': 19988, 'entries_sensitive_without_tatoeba': 66, 'entries_with_tatoeba_examples': 912, 'entries_with_a_wiktionary_sense_example': 1076, 'entries_with_any_example': 1804, 'share_entries_with_any_example': 0.0903, 'entries_by_number_of_tatoeba_examples': {'1': 481, '2': 156, '3': 275}}

Links to words the pack lacks, dropped: 8240.

## Skipped by the converter, by reason

* 2818: form not kept: its base word is not an entry (e.g. in -> i, ad -> i, it -> i, mill -> meill, rite -> righ)
* 1513: record dropped: no usable sense (e.g. fa, fa, abb, abraid, re)
* 1348: sense dropped: tagged archaic (e.g. abraid, abraid, big, coin, braid)
* 533: sense dropped: tagged obsolete (e.g. fa, fa, fa, abb, re)
* 120: sense dropped: tagged nonstandard (e.g. san, na, siúil, sinn, dé)
* 42: sense dropped: tagged derogatory (e.g. cab, gall, amadán, óinseach, cailleach)
* 26: sense dropped: tagged rare (e.g. fara, fara, altra, beart, prae)
* 21: example dropped: a blocked word, link or number (e.g. breast, breast, breast, madra, rialtas)
* 9: sense dropped: tagged vulgar (e.g. slat, cac, cac, gléas, coinín)
* 7: sense dropped: tagged offensive (e.g. cam, allait, foc, cac, Páidín)
* 4: sense dropped: tagged initialism (e.g. TD, DDR, BBB, LADT)
* 1: record dropped: headword not in the language's script (e.g. ⁊)
* 1: sense dropped: tagged proscribed (e.g. anamchara)
* 1: sense dropped: tagged misspelling (e.g. tháinigh)

## Not covered by the engines

* 19988: no ipa engine configured (e.g. cat, ab, de, te, can, can, can, is, cum, port)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
