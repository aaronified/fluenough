# Build report: English dictionary, version 2026-10-30-2

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/English/kaikki.org-dictionary-English.jsonl`, 3431211190 bytes, Last-Modified Fri, 30 Oct 2026 23:08:49 GMT, fetched 2027-01-02; 1499161 lines read, 64562 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2027-01-02, licence CC BY 2.0 FR; 2044721 sentences read, 1462717 short enough and by a self-declared native speaker.
* Word choice: 38106 words (38000 by rank, the rest from `sources.frequency.also`), ranked by their counts in:
  * FrequencyWords, 2022-02-07, licence CC BY-SA 4.0 (https://github.com/hermitdave/FrequencyWords), 1 file(s), first `https://raw.githubusercontent.com/hermitdave/FrequencyWords/525f9b560de45753a5ea01069454e72e9aa541c6/content/2018/en/en_full.txt` (sha256 `7fea67ab954e2c01df6c608c9826e594cf36f8823b3243554f88245fb75dc506`).
  * Google Books Ngram, 2020-02-17, licence CC BY 3.0 (https://storage.googleapis.com/books/ngrams/books/datasetsv3.html), 18 file(s), first `https://storage.googleapis.com/books/ngrams/books/20200217/eng/1-00006-of-00024.gz` (sha256 `e0d13c8664bf917a4cf40805a5191125f31275dc2a3d7f106dc132493b94753a`).
* Pronunciation: none. No engine of the app's speaks this language, and Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| count the word lists | 125.0 s | 1594.8 MB |
| fetch (streams the dump) | 362.4 s | 1594.8 MB |
| convert | 12.3 s | 397.3 MB |
| link examples | 114.4 s | 1757.2 MB |
| normalise | 3.5 s | 380.3 MB |
| validate entries | 5.9 s | 25.8 MB |
| build | 7.3 s | 326.8 MB |

## Counts

* Entries: 36510; forms rows: 77060; search keys: 71892; English gloss words: 36689.
* From the converter: {'records_read': 64562, 'entries': 36510, 'form_rows_added_from_form_records': 2123, 'form_records_already_in_table': 14901, 'form_records_unresolved': 10922, 'senses_bare_form_pointer': 78}

## Size

* Pack: 9511155 bytes in 43 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 807977}.
* By part (bytes): {'e': 8244079, 'i': 421936, 'NOTICE.md': 3029, 'manifest.json': 33805, 'g': 807977, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 36510 | 100.0% |
| `p` | 36510 | 100.0% |
| `s` | 36510 | 100.0% |
| `g` | 11 | 0.0% |
| `fm` | 32111 | 88.0% |
| `ex` | 22437 | 61.5% |
| `ety` | 31450 | 86.1% |
| `rel` | 10334 | 28.3% |
| senses with an example | 28980 of 111498 | 26.0% |
| senses with tags | 74892 of 111498 | 67.2% |
| senses with synonyms | 14538 of 111498 | 13.0% |
| entries with any example (sense or Tatoeba) | 26525 | 72.7% |

Examples: {'pairs_read': 1462717, 'pairs_blocked': 6085, 'pairs_blocked_by_reason': {'too many digits': 1116, "the word 'tatoeba'": 504, "the word 'sex'": 448, "the word 'suicide'": 314, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 309, "the word 'naked'": 257, "the word 'shit'": 238, "the word 'fuck'": 237, "the word 'drowned'": 184, "the word 'ass'": 164, "the word 'butt'": 121, "the word 'sexual'": 119, "the word 'fucking'": 94, "the word 'bitch'": 93, "the word 'tortured'": 85, "the word 'torture'": 78, "the word 'sexy'": 72, "the word 'asshole'": 63, "the word 'porn'": 60, "the phrase '\\\\b(?:shoot|shoots|shot|shooting) (?:oneself|himself|herself|myself|themselves|yourself|yourselves|ourselves)\\\\b'": 59, "the word 'strangled'": 58, "the word 'sexually'": 55, "the word 'piss'": 53, "the word 'dick'": 50, "the word 'bullshit'": 49}, 'pairs_in_length_range': 1419386, 'pairs_linked_to_an_entry': 1418168, 'links_dropped_translation_does_not_say_the_gloss': 0, 'entries': 36510, 'entries_sensitive_without_tatoeba': 259, 'entries_with_tatoeba_examples': 22437, 'entries_with_a_wiktionary_sense_example': 15571, 'entries_with_any_example': 26525, 'share_entries_with_any_example': 0.7265, 'entries_by_number_of_tatoeba_examples': {'1': 2510, '2': 1894, '3': 18033}}

Links to words the pack lacks, dropped: 24067.

## Skipped by the converter, by reason

* 10922: form not kept: its base word is not an entry (e.g. free -> free kick, cat -> cat-o'-nine-tails, cat -> catalytic converter, cat -> catamaran, cat -> CAT)
* 7333: sense dropped: tagged obsolete (e.g. free, free, free, cat, word)
* 3832: record dropped: no usable sense (e.g. book, pond, pie, raven, march)
* 3188: sense dropped: tagged archaic (e.g. thesaurus, cat, cat, cat, cat)
* 1081: sense dropped: tagged derogatory (e.g. cat, crow, brown, dialect, alien)
* 1018: sense dropped: tagged dialectal (e.g. book, minute, swap, abbey, able)
* 867: sense dropped: tagged rare (e.g. dictionary, word, December, January, February)
* 550: sense dropped: tagged vulgar (e.g. cat, pound, head, bone, can)
* 519: example dropped: a blocked word, link or number (e.g. free, day, product, head, abbey)
* 338: sense dropped: tagged nonstandard (e.g. A, verb, abroad, can, o)
* 215: sense dropped: tagged proscribed (e.g. die, most, war, war, fiscal)
* 186: entry dropped: all capitals, and the word itself is an entry or a form (filters.drop_all_caps_homographs) (e.g. OS, AM, AA, LOL, LOL)
* 172: sense dropped: tagged misspelling (e.g. google, one, are, now, thou)
* 165: sense dropped: tagged offensive (e.g. crow, dialect, cunt, motherfucker, rape)
* 160: sense dropped: no gloss (e.g. winter, autumn, summer, spring, Brazil)
* 153: sense dropped: tagged poetic (e.g. may, may, may, hour, abrupt)
* 126: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. bit, AA, wall, French, French)
* 124: form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) (e.g. free -> three, de -> the, year -> here, year -> hear, wall -> well)
* 55: record dropped: on filters.drop_words (e.g. nigger, nigger, fag, fag, fag)
* 43: sense dropped: its gloss matches filters.drop_gloss_patterns (e.g. December: A surname., April: A female given name transferred from the month name [in turn, April: A surname., June: A female given name transferred from the month name [in turn, June: A male given name, or more often nickname, for a boy who is )
* 39: form dropped: the source marked it with an error- tag (e.g. forecasted, forecasted, deers, khakies, foot)
* 32: sense dropped: tagged slur (e.g. brown, Englishman, Englishman, ivory, rice)
* 31: sense tag removed: an error- tag (e.g. cut: error-misspelling, sin: error-lua-exec, sin: error-lua-exec, sin: error-lua-exec, sin: error-lua-exec)
* 22: sense dropped: tagged northumbria (e.g. de, skew, us, aa, laddie)
* 7: form not kept: its sense is tagged humorous (filters.drop_form_tags) (e.g. pen -> pan, spice -> spouse, sauce -> source, blog -> Blog, tanks -> thanks)
* 6: etymology cleaned: template remnants removed (e.g. Klingon, kit, quark, fallow, fallow)
* 4: sense dropped: tagged pejorative (e.g. leaf, professional, nylon, Leaf)
* 3: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. bracket: Any of the characters “(”, “)”, “[”, “]”, “{”, “}”, “⟨”, “⟩”, bracket: Any of the characters “(”, “)”, “[”, “]”, “{”, “}”, “⟨”, “⟩”, norm: given two vectors v,w, ‖v+w‖<‖v‖+‖w‖ (the triangle inequalit)
* 1: gloss holds unparsed markup (e.g. transient)
* 1: form dropped: a template leak ({{ or }} in its text) (e.g. skewer a b c d e f g h 8 8 7 [Alt: {{{square}}} black queen] [Alt: {{{square}}} black king] 7 6 6 5 [Alt: {{{square}}} black bishop] 5 4 [Alt: {{{square}}} white king] [Alt: {{{square}}} white rook] 4 3 [Alt: {{{square}}} white queen] 3 2 2 1 1 a b c d e f g h The white king is skewered by the black bishop)
* 1: record dropped: headword not in the language's script (e.g. Δ)
* 1: etymology dropped: more than half of it is template remnants (e.g. fossa)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in the decks' CI.
