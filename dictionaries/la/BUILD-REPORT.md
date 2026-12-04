# Build report: Latin dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Latin/kaikki.org-dictionary-Latin.jsonl`, 1250206785 bytes, Last-Modified None, fetched 2026-12-04; 893463 lines read, 874544 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 57108 sentences read, 39059 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 44.0 s | 100.3 MB |
| convert | 50.4 s | 1812.2 MB |
| link examples | 25.3 s | 1245.1 MB |
| normalise | 8.6 s | 1207.1 MB |
| validate entries | 3.3 s | 26.7 MB |
| build | 19.3 s | 1060.8 MB |

## Counts

* Entries: 37735; forms rows: 1156941; search keys: 750726; English gloss words: 30668.
* From the converter: {'records_read': 874544, 'entries': 37735, 'form_rows_added_from_form_records': 36658, 'form_records_already_in_table': 33813, 'form_records_unresolved': 857072, 'senses_bare_form_pointer': 90}

## Size

* Pack: 9841533 bytes in 61 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 424052}.
* By part (bytes): {'e': 7277249, 'i': 2095151, 'NOTICE.md': 2267, 'manifest.json': 42487, 'g': 424052, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 37735 | 100.0% |
| `p` | 37735 | 100.0% |
| `s` | 37735 | 100.0% |
| `g` | 5593 | 14.8% |
| `fm` | 30974 | 82.1% |
| `ex` | 3113 | 8.2% |
| `ety` | 28889 | 76.6% |
| `rel` | 2567 | 6.8% |
| senses with an example | 1361 of 59710 | 2.3% |
| senses with tags | 52572 of 59710 | 88.0% |
| senses with synonyms | 3504 of 59710 | 5.9% |
| entries with any example (sense or Tatoeba) | 3759 | 10.0% |

Examples: {'pairs_read': 39059, 'pairs_blocked': 179, 'pairs_blocked_by_reason': {'too many digits': 30, "the word 'tatoeba'": 16, "the phrase '\\\\b(?:se|sibi)\\\\b (?:\\\\w+ ){0,1}(?:interfic|interfec|occid|neca|trucid|iugul|ingul|confoss|transfix|interemi|interemp|perempt|occis)\\\\w*'": 9, "the word 'tatoebae'": 6, "the word 'irrumabo'": 6, "the word 'tatoebam'": 5, "the word 'mentula'": 5, "the word 'cock'": 4, "the word 'fuck'": 4, "the word 'raped'": 4, "the word 'sex'": 4, "the word 'cacavit'": 4, "the word 'penis'": 4, "the word 'futuit'": 4, "the word 'shit'": 4, "the word 'futui'": 3, "the word 'meretrix'": 3, "the word 'ass'": 3, "the word 'culum'": 3, "the word 'pedicavit'": 3, "the word 'pedicavi'": 3, "the word 'meretricem'": 2, "the phrase '\\\\bhanged\\\\b'": 2, "the word 'futue'": 2, "the word 'vulvam'": 2}, 'pairs_in_length_range': 33302, 'pairs_linked_to_an_entry': 21382, 'links_dropped_translation_does_not_say_the_gloss': 43873, 'entries': 37735, 'entries_sensitive_without_tatoeba': 117, 'entries_with_tatoeba_examples': 3113, 'entries_with_a_wiktionary_sense_example': 1151, 'entries_with_any_example': 3759, 'share_entries_with_any_example': 0.0996, 'entries_by_number_of_tatoeba_examples': {'1': 1246, '2': 446, '3': 1421}}

Links to words the pack lacks, dropped: 45009.

## Skipped by the converter, by reason

* 857072: form not kept: its base word is not an entry (e.g. pies -> piō, minute -> minūtus, trade -> trādō, adjective -> adjectīvus, substantive -> substantīvus)
* 112470: form dropped: not in the language's script (e.g. 𐌕𐌄𐌃, -, -, -, -)
* 969: record dropped: no usable sense (e.g. en, consensus, eo, eo, eo)
* 672: sense dropped: tagged rare (e.g. consensus, abdico, abdico, abdico, abdico)
* 204: sense dropped: tagged obsolete (e.g. ex, opero, lingua, amo, lemma)
* 127: sense dropped: tagged archaic (e.g. en, vero, penis, dice, kom)
* 88: sense dropped: tagged vulgar (e.g. landica, pedo, caverna, merda, avunculus)
* 76: sense dropped: tagged derogatory (e.g. mus, rex, fungus, simia, mulus)
* 59: sense dropped: tagged proscribed (e.g. stylus, per annum, acqua, author, mesa)
* 58: sense dropped: no gloss (e.g. rito, tributo, quantique, vigia, chaeta)
* 49: sense dropped: tagged nonstandard (e.g. eo, eo, eo, eo, eo)
* 47: record dropped: headword not in the language's script (e.g. &, ☾, ♁, ☿, ♎)
* 22: example dropped: a blocked word, link or number (e.g. mus, turpiloquium, libido, vagina, vagina)
* 14: sense dropped: tagged misspelling (e.g. foemina, spiratus, arctus, illustrarum, perpetia)
* 1: gloss holds unparsed markup (e.g. dulcamara)

## Not covered by the engines

* 37735: no ipa engine configured (e.g. thesaurus, encyclopaedia, gratis, pie, aquila, December, September, October, November, fabella)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
