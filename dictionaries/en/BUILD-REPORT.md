# Build report: English dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/English/kaikki.org-dictionary-English.jsonl`, 3431211190 bytes, Last-Modified Fri, 30 Oct 2026 23:08:49 GMT, fetched 2027-01-01; 1499161 lines read, 65897 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-26, licence CC BY 2.0 FR; 2044152 sentences read, 1462490 short enough and by a self-declared native speaker.
* Word choice: the 40000 most common words of `https://files.pythonhosted.org/packages/24/61/62835c475d69872d30689f284497853fe33fe1d6dd18f57346d13305861d/wordfreq-3.1.1-py3-none-any.whl` (released 2023-11-21, sha256 `4b1c6ecffc6198be3396d5cf871c4423ca71c907c231348d352dd54d62b97473`), licence CC BY-SA 4.0.
* Pronunciation: none. No engine of the app's speaks this language, and Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 233.3 s | 110.3 MB |
| convert | 11.4 s | 396.0 MB |
| link examples | 108.5 s | 1744.4 MB |
| normalise | 3.0 s | 377.9 MB |
| validate entries | 5.3 s | 25.6 MB |
| build | 6.9 s | 324.2 MB |

## Counts

* Entries: 36356; forms rows: 76297; search keys: 71205; English gloss words: 36540.
* From the converter: {'records_read': 65897, 'entries': 36356, 'form_rows_added_from_form_records': 2399, 'form_records_already_in_table': 15312, 'form_records_unresolved': 13155, 'senses_bare_form_pointer': 75}

## Size

* Pack: 9432554 bytes in 43 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 804577}.
* By part (bytes): {'e': 8172343, 'i': 418546, 'NOTICE.md': 2807, 'manifest.json': 33952, 'g': 804577, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 36356 | 100.0% |
| `p` | 36356 | 100.0% |
| `s` | 36356 | 100.0% |
| `g` | 12 | 0.0% |
| `fm` | 31831 | 87.6% |
| `ex` | 22029 | 60.6% |
| `ety` | 31267 | 86.0% |
| `rel` | 10224 | 28.1% |
| senses with an example | 28816 of 111146 | 25.9% |
| senses with tags | 74883 of 111146 | 67.4% |
| senses with synonyms | 14244 of 111146 | 12.8% |
| entries with any example (sense or Tatoeba) | 26155 | 71.9% |

Examples: {'pairs_read': 1462490, 'pairs_blocked': 6083, 'pairs_blocked_by_reason': {'too many digits': 1116, "the word 'tatoeba'": 504, "the word 'sex'": 447, "the word 'suicide'": 314, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 309, "the word 'naked'": 257, "the word 'shit'": 238, "the word 'fuck'": 237, "the word 'drowned'": 184, "the word 'ass'": 164, "the word 'butt'": 121, "the word 'sexual'": 119, "the word 'fucking'": 94, "the word 'bitch'": 93, "the word 'tortured'": 85, "the word 'torture'": 78, "the word 'sexy'": 72, "the word 'asshole'": 63, "the word 'porn'": 60, "the phrase '\\\\b(?:shoot|shoots|shot|shooting) (?:oneself|himself|herself|myself|themselves|yourself|yourselves|ourselves)\\\\b'": 59, "the word 'strangled'": 58, "the word 'sexually'": 55, "the word 'piss'": 52, "the word 'dick'": 50, "the word 'bullshit'": 49}, 'pairs_in_length_range': 1419174, 'pairs_linked_to_an_entry': 1417867, 'links_dropped_translation_does_not_say_the_gloss': 0, 'entries': 36356, 'entries_sensitive_without_tatoeba': 260, 'entries_with_tatoeba_examples': 22029, 'entries_with_a_wiktionary_sense_example': 15446, 'entries_with_any_example': 26155, 'share_entries_with_any_example': 0.7194, 'entries_by_number_of_tatoeba_examples': {'1': 2535, '2': 1832, '3': 17662}}

Links to words the pack lacks, dropped: 24075.

## Skipped by the converter, by reason

* 13155: form not kept: its base word is not an entry (e.g. free -> free kick, cat -> cat-o'-nine-tails, cat -> catalytic converter, cat -> catamaran, cat -> CAT)
* 7139: sense dropped: tagged obsolete (e.g. free, free, free, cat, word)
* 3829: record dropped: no usable sense (e.g. book, pond, pie, raven, march)
* 3099: sense dropped: tagged archaic (e.g. thesaurus, cat, cat, cat, cat)
* 1063: sense dropped: tagged derogatory (e.g. cat, crow, brown, multiculturalism, dialect)
* 1049: sense dropped: tagged dialectal (e.g. book, minute, swap, abbey, able)
* 858: sense dropped: tagged rare (e.g. dictionary, word, December, January, February)
* 593: sense dropped: tagged vulgar (e.g. cat, pound, head, bone, can)
* 515: example dropped: a blocked word, link or number (e.g. free, day, product, head, abbey)
* 367: sense dropped: tagged nonstandard (e.g. A, verb, abroad, can, o)
* 212: sense dropped: tagged proscribed (e.g. die, most, war, war, fiscal)
* 207: sense dropped: tagged misspelling (e.g. google, one, are, now, thou)
* 191: entry dropped: all capitals, and the word itself is an entry or a form (filters.drop_all_caps_homographs) (e.g. OS, AM, AA, LOL, LOL)
* 159: sense dropped: tagged offensive (e.g. crow, dialect, cunt, motherfucker, rape)
* 152: sense dropped: tagged poetic (e.g. may, may, may, hour, abrupt)
* 152: sense dropped: no gloss (e.g. winter, autumn, summer, spring, Brazil)
* 148: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. bit, AA, wall, French, French)
* 122: form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) (e.g. free -> three, de -> the, year -> here, year -> hear, wall -> well)
* 42: sense dropped: its gloss matches filters.drop_gloss_patterns (e.g. December: A surname., April: A female given name transferred from the month name [in turn, April: A surname., June: A female given name transferred from the month name [in turn, June: A male given name, or more often nickname, for a boy who is )
* 38: form dropped: the source marked it with an error- tag (e.g. forecasted, forecasted, deers, khakies, foot)
* 37: sense tag removed: an error- tag (e.g. sequoia: error-lua-timeout, sequoia: error-lua-timeout, cut: error-misspelling, sin: error-lua-exec, sin: error-lua-exec)
* 30: sense dropped: tagged slur (e.g. brown, Englishman, Englishman, ivory, rice)
* 28: record dropped: on filters.drop_words (e.g. nigger, nigger, fag, fag, fag)
* 24: sense dropped: tagged northumbria (e.g. de, skew, us, aa, den)
* 7: form not kept: its sense is tagged humorous (filters.drop_form_tags) (e.g. pen -> pan, spice -> spouse, sauce -> source, blog -> Blog, tanks -> thanks)
* 6: etymology cleaned: template remnants removed (e.g. Klingon, kit, quark, fallow, fallow)
* 4: sense dropped: tagged pejorative (e.g. leaf, professional, nylon, Leaf)
* 3: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. bracket: Any of the characters “(”, “)”, “[”, “]”, “{”, “}”, “⟨”, “⟩”, bracket: Any of the characters “(”, “)”, “[”, “]”, “{”, “}”, “⟨”, “⟩”, norm: given two vectors v,w, ‖v+w‖<‖v‖+‖w‖ (the triangle inequalit)
* 2: record dropped: headword not in the language's script (e.g. ♥, Δ)
* 1: gloss holds unparsed markup (e.g. transient)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in the decks' CI.
