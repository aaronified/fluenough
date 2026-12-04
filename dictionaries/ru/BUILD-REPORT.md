# Build report: Russian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Russian/kaikki.org-dictionary-Russian.jsonl`, 948499874 bytes, Last-Modified Fri, 30 Oct 2026 23:05:21 GMT, fetched 2026-12-04; 443260 lines read, 437020 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 1242096 sentences read, 714865 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 105.9 s | 526.5 MB |
| convert | 38.4 s | 1125.2 MB |
| link examples | 218.3 s | 1832.9 MB |
| normalise | 8.1 s | 892.2 MB |
| validate entries | 7.1 s | 25.8 MB |
| build | 17.9 s | 866.6 MB |

## Counts

* Entries: 51547; forms rows: 886645; search keys: 616511; English gloss words: 35404.
* From the converter: {'records_read': 437020, 'entries': 51547, 'form_rows_added_from_form_records': 14695, 'form_records_already_in_table': 7827, 'form_records_unresolved': 381313}

## Size

* Pack: 12283674 bytes in 72 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 509902}.
* By part (bytes): {'e': 9259958, 'i': 2478318, 'NOTICE.md': 2275, 'manifest.json': 32892, 'g': 509902, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 51547 | 100.0% |
| `p` | 51547 | 100.0% |
| `s` | 51547 | 100.0% |
| `g` | 2383 | 4.6% |
| `fm` | 47220 | 91.6% |
| `ex` | 13699 | 26.6% |
| `ety` | 38757 | 75.2% |
| `rel` | 3351 | 6.5% |
| senses with an example | 10940 of 78636 | 13.9% |
| senses with tags | 29091 of 78636 | 37.0% |
| senses with synonyms | 1168 of 78636 | 1.5% |
| entries with any example (sense or Tatoeba) | 18936 | 36.7% |

Examples: {'pairs_read': 714865, 'pairs_blocked': 2354, 'pairs_blocked_by_reason': {'too many digits': 461, "the word 'tatoeba'": 445, "the phrase '\\\\bпокончи\\\\w* (?:с|со) (?:собои|собою)\\\\b'": 188, "the word 'suicide'": 105, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 54, "the word 'ass'": 43, "the word 'shit'": 42, "the word 'fuck'": 41, "the word 'секс'": 30, "the word 'fucking'": 29, "the word 'dick'": 25, "the word 'sex'": 24, "the phrase '\\\\bуби(?:ть|л|ла|ли|ло|вать|вал|вала|вали|вают|вает) себя\\\\b'": 20, "the phrase '\\\\bstrangl'": 20, "the word 'дерьмо'": 18, "the word 'нахуи'": 18, "the phrase '\\\\bhanged\\\\b'": 18, "the word 'блядь'": 18, "the word 'повесился'": 17, "the word 'хуи'": 16, "the word 'bitch'": 16, "the word 'сексом'": 15, 'an e-mail address or a link': 15, "the word 'cock'": 14, "the word 'сиськи'": 13}, 'pairs_in_length_range': 680195, 'pairs_linked_to_an_entry': 457144, 'links_dropped_translation_does_not_say_the_gloss': 1009230, 'entries': 51547, 'entries_sensitive_without_tatoeba': 361, 'entries_with_tatoeba_examples': 13699, 'entries_with_a_wiktionary_sense_example': 8374, 'entries_with_any_example': 18936, 'share_entries_with_any_example': 0.3674, 'entries_by_number_of_tatoeba_examples': {'1': 3978, '2': 1952, '3': 7769}}

Links to words the pack lacks, dropped: 79953.

## Skipped by the converter, by reason

* 381313: form not kept: its base word is not an entry (e.g. м -> мужско́й род, п -> пара́граф, ж -> же́нский род, ж -> же́нская убо́рная, уст. -> устаре́вший)
* 290400: form dropped: not in the language's script (e.g. sobáka, no-table-tags, ru-noun-table, velar-stem, accent-a)
* 1904: record dropped: no usable sense (e.g. баской, баять, бортник, братыня, брашно)
* 766: sense dropped: tagged derogatory (e.g. собака, вата, щенок, укроп, укроп)
* 680: sense dropped: tagged vulgar (e.g. ебаться, ебаться, ебаться, ебаться, сука)
* 677: sense dropped: tagged archaic (e.g. баять, брашно, былица, водка, мужик)
* 473: sense dropped: tagged obsolete (e.g. баской, баской, баской, бортник, братыня)
* 233: sense dropped: tagged rare (e.g. буево, весь, весь, весь, обезьяна)
* 132: record dropped: headword not in the language's script (e.g. о/`period`, №№, витамин B2, 200, 300)
* 115: sense dropped: tagged offensive (e.g. чёрный, сука, сука, сука, сукин)
* 112: example dropped: a blocked word, link or number (e.g. дом, запястье руки, январь, январь, февраль)
* 100: sense dropped: tagged nonstandard (e.g. беларус, тама, тута, использовывать, падонки)
* 80: sense dropped: no gloss (e.g. Россия, Украина, Америка, чулок, сумасшедший)
* 39: sense dropped: tagged proscribed (e.g. они, мечта, мечта, существительный, прилагательный)
* 36: sense dropped: tagged misspelling (e.g. што, што, ндрав, облоко, десятиричное)
* 20: sense dropped: tagged taboo (e.g. хуй, хуй, хуй, хуй, пизда)
* 15: sense dropped: tagged slur (e.g. чухонец, бульбаш, москаль, москаль, космополит)
* 1: sense dropped: tagged pejorative (e.g. силёнка)

## Not covered by the engines

* 51547: no ipa engine configured (e.g. собака, указ, зонт, большой, палец, кошка, кот, зонтик, к, о)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
