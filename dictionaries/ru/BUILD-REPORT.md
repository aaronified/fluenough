# Build report: Russian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Russian/kaikki.org-dictionary-Russian.jsonl`, 948499874 bytes, Last-Modified Fri, 30 Oct 2026 23:05:21 GMT, fetched 2026-12-05; 443260 lines read, 437020 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 1244084 sentences read, 716174 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 88.8 s | 526.7 MB |
| convert | 49.5 s | 1297.3 MB |
| link examples | 234.6 s | 2067.6 MB |
| normalise | 14.5 s | 1221.4 MB |
| validate entries | 8.0 s | 25.9 MB |
| build | 20.2 s | 1060.0 MB |

## Counts

* Entries: 51542; forms rows: 1210513; search keys: 617028; English gloss words: 35400.
* From the converter: {'records_read': 437020, 'entries': 51542, 'form_rows_added_from_form_records': 339212, 'form_records_already_in_table': 36198, 'form_records_unresolved': 27855, 'senses_bare_form_pointer': 32, 'form_records_resolved_by_folded_key': 353456}

## Size

* Pack: 15286994 bytes in 72 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 509635}.
* By part (bytes): {'e': 12249365, 'i': 2483071, 'NOTICE.md': 2414, 'manifest.json': 42180, 'g': 509635, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 51542 | 100.0% |
| `p` | 51542 | 100.0% |
| `s` | 51542 | 100.0% |
| `g` | 2383 | 4.6% |
| `ipa` | 51527 | 100.0% |
| `ph` | 51527 | 100.0% |
| `fm` | 47255 | 91.7% |
| `ex` | 17997 | 34.9% |
| `ety` | 38752 | 75.2% |
| `rel` | 3351 | 6.5% |
| senses with an example | 10884 of 78628 | 13.8% |
| senses with tags | 29083 of 78628 | 37.0% |
| senses with synonyms | 1168 of 78628 | 1.5% |
| entries with any example (sense or Tatoeba) | 22306 | 43.3% |

Examples: {'pairs_read': 716174, 'pairs_blocked': 3728, 'pairs_blocked_by_reason': {'too many digits': 461, "the word 'tatoeba'": 436, "the word 'naked'": 207, "the phrase '\\\\bпокончи\\\\w* (?:с|со) (?:собои|собою)\\\\b'": 188, "the word 'drowned'": 109, "the word 'suicide'": 105, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 54, "the word 'ass'": 43, "the word 'shit'": 42, "the word 'fuck'": 41, "the word 'c'": 33, "the word 'секс'": 30, "the word 'fucking'": 29, "the word 'dick'": 25, "the word 'sex'": 24, "the word 'google'": 24, "the word 'butt'": 24, "the word 'youtube'": 22, "the word 'tortured'": 22, "the word 'torture'": 21, "the phrase '\\\\bуби(?:ть|л|ла|ли|ло|вать|вал|вала|вали|вают|вает) себя\\\\b'": 20, "the word 'windows'": 20, "the word 'breasts'": 20, "the word 'condom'": 19, "the word 'a'": 18}, 'pairs_in_length_range': 680163, 'pairs_linked_to_an_entry': 606000, 'links_dropped_translation_does_not_say_the_gloss': 1197459, 'entries': 51542, 'entries_sensitive_without_tatoeba': 361, 'entries_with_tatoeba_examples': 17997, 'entries_with_a_wiktionary_sense_example': 8333, 'entries_with_any_example': 22306, 'share_entries_with_any_example': 0.4328, 'entries_by_number_of_tatoeba_examples': {'1': 4284, '2': 2213, '3': 11500}}

Links to words the pack lacks, dropped: 79953.

## Skipped by the converter, by reason

* 290365: form dropped: not in the language's script (e.g. sobáka, no-table-tags, ru-noun-table, velar-stem, accent-a)
* 27855: form not kept: its base word is not an entry (e.g. ж -> же́нская убо́рная, ГУЛАГ -> Гла́вное управле́ние исправи́тельно-трудовы́х лагере́й, чай -> ча́ять, стена -> стен, пенька -> пенёк)
* 1911: record dropped: no usable sense (e.g. баской, баять, бортник, братыня, брашно)
* 766: sense dropped: tagged derogatory (e.g. собака, вата, щенок, укроп, укроп)
* 680: sense dropped: tagged vulgar (e.g. ебаться, ебаться, ебаться, ебаться, сука)
* 677: sense dropped: tagged archaic (e.g. баять, брашно, былица, водка, мужик)
* 673: form dropped: the source marked it with an error- tag (e.g. лиси́ц, они́, oní, ?, ?)
* 550: form not kept: its sense is tagged dated (filters.drop_form_tags) (e.g. веденіе -> веде́ние, для -> длить, вѣдѣніе -> ве́дение, цвѣтокъ -> цвето́к, цвѣтокъ -> цвето́к)
* 473: sense dropped: tagged obsolete (e.g. баской, баской, баской, бортник, братыня)
* 233: sense dropped: tagged rare (e.g. буево, весь, весь, весь, обезьяна)
* 196: example dropped: a blocked word, link or number (e.g. палец, как, играть, дом, запястье руки)
* 132: record dropped: headword not in the language's script (e.g. о/`period`, №№, витамин B2, 200, 300)
* 115: sense dropped: tagged offensive (e.g. чёрный, сука, сука, сука, сукин)
* 100: sense dropped: tagged nonstandard (e.g. беларус, тама, тута, использовывать, падонки)
* 85: form dropped: a combining mark after a space (notation fragment) (e.g. крем для бритья ́, я вас люблю ́, крем для лица ́, как дела ́, всё равно ́)
* 80: sense dropped: no gloss (e.g. Россия, Украина, Америка, чулок, сумасшедший)
* 39: sense dropped: tagged proscribed (e.g. они, мечта, мечта, существительный, прилагательный)
* 36: sense dropped: tagged misspelling (e.g. што, што, ндрав, облоко, десятиричное)
* 20: sense dropped: tagged taboo (e.g. хуй, хуй, хуй, хуй, пизда)
* 15: sense dropped: tagged slur (e.g. чухонец, бульбаш, москаль, москаль, космополит)
* 10: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. хентай, госпожа, половой, буккакэ, окончание)
* 10: sense tag removed: an error- tag (e.g. щи: error-unknown-tag, щи: error-unknown-tag, очеп: error-lua-exec, ушкан: error-lua-exec, мамбет: error-unknown-tag)
* 1: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. кетон: ketone (organic chemicals with the >CO functional group))
* 1: sense dropped: tagged pejorative (e.g. силёнка)

## Not covered by the engines

* 15: engine error: CannotRead (e.g. гвт/ч, см/сек, км/час, кот-д'ивуарский, в/о, груз 200, груз 300, страна 404, ея̈, Т9)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
