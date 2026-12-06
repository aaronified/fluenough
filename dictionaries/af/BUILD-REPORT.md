# Build report: Afrikaans dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Afrikaans/kaikki.org-dictionary-Afrikaans.jsonl`, 13828948 bytes, Last-Modified Fri, 30 Oct 2026 23:36:48 GMT, fetched 2026-12-04; 9921 lines read, 9025 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 4940 sentences read, 3446 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 12.4 s | 95.4 MB |
| convert | 0.5 s | 40.3 MB |
| link examples | 0.8 s | 42.8 MB |
| normalise | 0.2 s | 36.0 MB |
| validate entries | 0.3 s | 20.4 MB |
| build | 0.4 s | 40.5 MB |

## Counts

* Entries: 5169; forms rows: 7994; search keys: 11490; English gloss words: 5770.
* From the converter: {'records_read': 9025, 'entries': 5169, 'form_rows_added_from_form_records': 187, 'form_records_already_in_table': 3063, 'form_records_unresolved': 389}

## Size

* Pack: 432421 bytes in 11 files; largest file {'name': 'e0002.jsonl.gz', 'bytes': 65062}.
* By part (bytes): {'e': 319136, 'NOTICE.md': 2283, 'manifest.json': 4860, 'g': 44818, 'i': 60993, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 5169 | 100.0% |
| `p` | 5169 | 100.0% |
| `s` | 5169 | 100.0% |
| `g` | 2 | 0.0% |
| `fm` | 4238 | 82.0% |
| `ex` | 845 | 16.3% |
| `ety` | 4260 | 82.4% |
| `rel` | 169 | 3.3% |
| senses with an example | 344 of 6094 | 5.6% |
| senses with tags | 1668 of 6094 | 27.4% |
| senses with synonyms | 559 of 6094 | 9.2% |
| entries with any example (sense or Tatoeba) | 1013 | 19.6% |

Examples: {'pairs_read': 3446, 'pairs_blocked': 21, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 4, 'too many digits': 3, "the phrase '\\\\b(?:homself|haarself|myself|jouself|onsself|hulself|hulleself|jyself|sigself) (?:\\\\w+ ){0,2}(?:opgehang|ophang|hang|hangs|verhang|opgehang|doodgeskiet|doodskiet|doodgesteek|doodsteek|doodmaak|doodgemaak|vergiftig|verdrink|opgeblaas|opblaas|afgemaak|afmaak|vermoor|gedood|verbrand|verbrand|aan die brand|in brand|in die brand)\\\\b'": 3, "the word 'kak'": 3, "the word 'selfmoord'": 2, "the word 'hoer'": 2, "the word 'fuck'": 2, "the word 'seksuele'": 1, "the word 'pornography'": 1}, 'pairs_in_length_range': 3223, 'pairs_linked_to_an_entry': 2495, 'links_dropped_translation_does_not_say_the_gloss': 8708, 'entries': 5169, 'entries_sensitive_without_tatoeba': 24, 'entries_with_tatoeba_examples': 845, 'entries_with_a_wiktionary_sense_example': 264, 'entries_with_any_example': 1013, 'share_entries_with_any_example': 0.196, 'entries_by_number_of_tatoeba_examples': {'1': 326, '2': 141, '3': 378}}

Links to words the pack lacks, dropped: 831.

## Skipped by the converter, by reason

* 389: form not kept: its base word is not an entry (e.g. BTW -> belasting op toegevoegde waarde, bot -> bod, Japanese -> Japanees, Japanese -> Japanees, toe -> found chiefly in compounds)
* 186: record dropped: no usable sense (e.g. aardvark, ik, hij, ver, sin)
* 46: sense dropped: tagged cape-afrikaans (e.g. bra, staat, tik, tik, gaat)
* 43: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 29: sense dropped: tagged vulgar (e.g. gat, poes, poes, doos, soutpiel)
* 27: sense dropped: tagged rare (e.g. mantel, vuur, jong, varaan, fok)
* 26: sense dropped: tagged obsolete (e.g. hij, ver, syn, syn, syn)
* 25: sense dropped: tagged derogatory (e.g. poes, doos, moffie, heks, hoer)
* 23: sense dropped: tagged archaic (e.g. aardvark, ik, kopje, ander, boter)
* 15: sense dropped: tagged offensive (e.g. meid, meid, koelie, jou ma se poes, kafferkoring)
* 12: sense dropped: tagged misspelling (e.g. sin, veras, oppad, verassing, Japanees)
* 12: sense dropped: tagged nonstandard (e.g. lutetium, Soedanees, Soedanees, gewou, oralste)
* 12: record dropped: headword not in the language's script (e.g. ان, ان, دي, اِسْ, كُوْنِڠْ)
* 7: sense dropped: tagged dialectal (e.g. jas, mar, mar, slaat, doet)
* 6: example dropped: a blocked word, link or number (e.g. pond, gat, moer, fok, bordeel)
* 5: sense dropped: tagged regional (e.g. loop, ê, bietjie, knieg, neë)
* 3: sense dropped: no gloss (e.g. onkreukbaar, sorgeloos, kokkedoor)
* 2: sense dropped: tagged ethnic (e.g. kaffer, kaffertjie)

## Not covered by the engines

* 5169: no ipa engine configured (e.g. gratis, word, pond, A, April, September, November, aam, aardwolf, abba)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
