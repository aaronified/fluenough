# Build report: Russian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Russian/kaikki.org-dictionary-Russian.jsonl`, 948499874 bytes, Last-Modified Fri, 30 Oct 2026 23:05:21 GMT, fetched 2026-12-05; 443260 lines read, 437020 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 1244084 sentences read, 716174 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 80.6 s | 524.4 MB |
| convert | 49.7 s | 1169.2 MB |
| link examples | 239.7 s | 1974.2 MB |
| normalise | 12.0 s | 999.0 MB |
| validate entries | 8.4 s | 26.5 MB |
| build | 18.5 s | 922.3 MB |

## Counts

* Entries: 51529; forms rows: 873602; search keys: 616794; English gloss words: 35392.
* From the converter: {'records_read': 437020, 'entries': 51529, 'form_rows_added_from_form_records': 339167, 'form_records_already_in_table': 36170, 'form_records_unresolved': 27925, 'senses_bare_form_pointer': 32, 'form_records_resolved_by_folded_key': 353395, 'form_rows_merged_by_marks': 335944, 'entries_with_form_rows_merged_by_marks': 32631}

## Size

* Pack: 14237985 bytes in 74 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 509730}.
* By part (bytes): {'e': 11154439, 'i': 2480826, 'SPOTCHECK.md': 34489, 'NOTICE.md': 2414, 'manifest.json': 48093, 'g': 509730, 'BUILD-REPORT.md': 7665, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 51529 | 100.0% |
| `p` | 51529 | 100.0% |
| `s` | 51529 | 100.0% |
| `g` | 2381 | 4.6% |
| `ipa` | 51515 | 100.0% |
| `ph` | 51515 | 100.0% |
| `fm` | 47242 | 91.7% |
| `ex` | 19549 | 37.9% |
| `ety` | 38740 | 75.2% |
| `rel` | 3350 | 6.5% |
| senses with an example | 10879 of 78607 | 13.8% |
| senses with tags | 29070 of 78607 | 37.0% |
| senses with synonyms | 1168 of 78607 | 1.5% |
| entries with any example (sense or Tatoeba) | 23451 | 45.5% |

Examples: {'pairs_read': 716174, 'pairs_blocked': 3792, 'pairs_blocked_by_reason': {'too many digits': 461, "the word 'tatoeba'": 436, "the word 'naked'": 207, "the phrase '\\\\bпокончи\\\\w* (?:с|со) (?:собои|собою)\\\\b'": 188, "the word 'drowned'": 109, "the word 'suicide'": 105, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 54, "the word 'ass'": 43, "the word 'shit'": 42, "the word 'fuck'": 41, "the word 'c'": 33, "the word 'секс'": 30, "the word 'fucking'": 29, "the word 'dick'": 25, "the word 'sex'": 24, "the word 'google'": 24, "the word 'butt'": 24, "the phrase '\\\\bjump(?:s|ed|ing)? off (?:a|the) (?:bridge|roof|building|cliff)\\\\b'": 22, "the word 'youtube'": 22, "the word 'tortured'": 22, "the word 'torture'": 21, "the phrase '\\\\bуби(?:ть|л|ла|ли|ло|вать|вал|вала|вали|вают|вает) себя\\\\b'": 20, "the word 'windows'": 20, "the word 'breasts'": 20, "the word 'condom'": 19}, 'pairs_in_length_range': 680104, 'pairs_linked_to_an_entry': 611264, 'links_dropped_translation_does_not_say_the_gloss': 1267340, 'entries': 51529, 'entries_sensitive_without_tatoeba': 351, 'entries_with_tatoeba_examples': 19549, 'entries_with_a_wiktionary_sense_example': 8331, 'entries_with_any_example': 23451, 'share_entries_with_any_example': 0.4551, 'entries_by_number_of_tatoeba_examples': {'1': 4632, '2': 2448, '3': 12469}}

Links to words the pack lacks, dropped: 79926.

## Skipped by the converter, by reason

* 290243: form dropped: not in the language's script (e.g. sobáka, no-table-tags, ru-noun-table, velar-stem, accent-a)
* 27925: form not kept: its base word is not an entry (e.g. ж -> же́нская убо́рная, ГУЛАГ -> Гла́вное управле́ние исправи́тельно-трудовы́х лагере́й, чай -> ча́ять, стена -> стен, пенька -> пенёк)
* 1911: record dropped: no usable sense (e.g. баской, баять, бортник, братыня, брашно)
* 765: sense dropped: tagged derogatory (e.g. собака, вата, щенок, укроп, укроп)
* 677: sense dropped: tagged archaic (e.g. баять, брашно, былица, водка, мужик)
* 677: sense dropped: tagged vulgar (e.g. ебаться, ебаться, ебаться, ебаться, сука)
* 661: form dropped: the source marked it with an error- tag (e.g. лиси́ц, они́, oní, ?, ?)
* 550: form not kept: its sense is tagged dated (filters.drop_form_tags) (e.g. веденіе -> веде́ние, для -> длить, вѣдѣніе -> ве́дение, цвѣтокъ -> цвето́к, цвѣтокъ -> цвето́к)
* 473: sense dropped: tagged obsolete (e.g. баской, баской, баской, бортник, братыня)
* 232: sense dropped: tagged rare (e.g. буево, весь, весь, весь, обезьяна)
* 190: example dropped: a blocked word, link or number (e.g. палец, как, играть, дом, запястье руки)
* 132: record dropped: headword not in the language's script (e.g. о/`period`, №№, витамин B2, 200, 300)
* 114: sense dropped: tagged offensive (e.g. чёрный, сука, сука, сука, сукин)
* 100: sense dropped: tagged nonstandard (e.g. беларус, тама, тута, использовывать, падонки)
* 85: form dropped: a combining mark after a space (notation fragment) (e.g. крем для бритья ́, я вас люблю ́, крем для лица ́, как дела ́, всё равно ́)
* 80: sense dropped: no gloss (e.g. Россия, Украина, Америка, чулок, сумасшедший)
* 39: sense dropped: tagged proscribed (e.g. они, мечта, мечта, существительный, прилагательный)
* 36: sense dropped: tagged misspelling (e.g. што, што, ндрав, облоко, десятиричное)
* 20: sense dropped: tagged taboo (e.g. хуй, хуй, хуй, хуй, пизда)
* 15: record dropped: headword matches filters.headword_drop (e.g. шлюха, жид, пиздун, блядство, аид)
* 15: sense dropped: tagged slur (e.g. чухонец, бульбаш, москаль, москаль, космополит)
* 10: sense dropped: topic sexuality (filters.drop_sense_topics) (e.g. хентай, госпожа, половой, буккакэ, окончание)
* 10: sense tag removed: an error- tag (e.g. щи: error-unknown-tag, щи: error-unknown-tag, очеп: error-lua-exec, ушкан: error-lua-exec, мамбет: error-unknown-tag)
* 1: gloss cleaned: template remnants, <...> notes or stray < > removed (e.g. кетон: ketone (organic chemicals with the >CO functional group))
* 1: sense dropped: tagged pejorative (e.g. силёнка)
* 1: form not kept: its sense is tagged personal (filters.drop_form_tags) (e.g. недотепа -> недотёпа)

## Not covered by the engines

* 14: engine error: CannotRead (e.g. гвт/ч, см/сек, км/час, кот-д'ивуарский, в/о, груз 200, груз 300, страна 404, Т9, с*кс)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
