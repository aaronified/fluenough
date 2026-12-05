# Build report: Ukrainian dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Ukrainian/kaikki.org-dictionary-Ukrainian.jsonl`, 322795063 bytes, Last-Modified None, fetched 2026-12-04; 60297 lines read, 55387 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 188961 sentences read, 182285 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 20.2 s | 191.8 MB |
| convert | 13.1 s | 558.5 MB |
| link examples | 40.5 s | 710.0 MB |
| normalise | 4.5 s | 531.9 MB |
| validate entries | 3.0 s | 23.6 MB |
| build | 9.4 s | 506.5 MB |

## Counts

* Entries: 25684; forms rows: 516718; search keys: 342766; English gloss words: 24712.
* From the converter: {'records_read': 55387, 'entries': 25684, 'form_rows_added_from_form_records': 1476, 'form_records_already_in_table': 376, 'form_records_unresolved': 30885}

## Size

* Pack: 6449102 bytes in 39 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 271774}.
* By part (bytes): {'e': 4849131, 'i': 1304151, 'NOTICE.md': 2283, 'manifest.json': 21432, 'g': 271774, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 25684 | 100.0% |
| `p` | 25684 | 100.0% |
| `s` | 25684 | 100.0% |
| `g` | 856 | 3.3% |
| `fm` | 23582 | 91.8% |
| `ex` | 5602 | 21.8% |
| `ety` | 21876 | 85.2% |
| `rel` | 319 | 1.2% |
| senses with an example | 3027 of 40828 | 7.4% |
| senses with tags | 20674 of 40828 | 50.6% |
| senses with synonyms | 544 of 40828 | 1.3% |
| entries with any example (sense or Tatoeba) | 7490 | 29.2% |

Examples: {'pairs_read': 182285, 'pairs_blocked': 1216, 'pairs_blocked_by_reason': {'too many digits': 78, "the word 'tatoeba'": 56, "the word 'fuck'": 53, "the word 'вiн'": 39, "the word 'лаино'": 29, "the word 'хуи'": 22, "the word 'shit'": 19, "the word 'мудак'": 18, "the word 'самогубством'": 18, "the word 'менi'": 17, "the word 'самогубство'": 17, "the word 'нахуи'": 13, "the word 'дупу'": 12, "the word 'dick'": 11, "the word 'wi'": 11, "the word 'suicide'": 10, "the word 'бля'": 10, "the word 'сексуальна'": 10, "the word 'хуиня'": 8, "the word 'гомосексуаліст'": 8, "the phrase '\\\\bнаклав\\\\w* на себе руки\\\\b'": 8, "the word 'курво'": 8, "the word 'windows'": 7, "the word 'дупа'": 7, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 7}, 'pairs_in_length_range': 166877, 'pairs_linked_to_an_entry': 93462, 'links_dropped_translation_does_not_say_the_gloss': 251758, 'entries': 25684, 'entries_sensitive_without_tatoeba': 193, 'entries_with_tatoeba_examples': 5602, 'entries_with_a_wiktionary_sense_example': 2565, 'entries_with_any_example': 7490, 'share_entries_with_any_example': 0.2916, 'entries_by_number_of_tatoeba_examples': {'1': 1722, '2': 795, '3': 3085}}

Links to words the pack lacks, dropped: 36313.

## Skipped by the converter, by reason

* 158094: form dropped: not in the language's script (e.g. sobáka, no-table-tags, uk-ndecl, accent-a, ukáz)
* 30885: form not kept: its base word is not an entry (e.g. ручка -> рука́, лиса -> ли́сий, напр. -> напри́клад, скучать -> ску́чити pf, май -> ма́ти)
* 1075: record dropped: no usable sense (e.g. собака, водка, весь, да, око)
* 613: sense dropped: tagged dialectal (e.g. по, да, баба, воздух, булка)
* 557: sense dropped: tagged rare (e.g. водка, знать, город, речник, бумага)
* 296: sense dropped: tagged derogatory (e.g. собака, знать, баба, баба, пес)
* 188: sense dropped: tagged archaic (e.g. весь, око, око, но, путь)
* 152: sense dropped: tagged vulgar (e.g. сука, сука, мудак, курва, курва)
* 117: sense dropped: tagged obsolete (e.g. авантюра, голуб, округ, оркан, стан)
* 46: sense dropped: tagged southwestern (e.g. бабка, батяр, батярка, батяри, бацяр)
* 42: sense dropped: tagged proscribed (e.g. август, масло, сахар, вони, язик)
* 39: sense dropped: no gloss (e.g. Україна, Росія, умирати, аванложа, авансодавець)
* 30: example dropped: a blocked word, link or number (e.g. ли, година, снивати, снивати, лавр)
* 29: sense dropped: tagged offensive (e.g. абрек, бидло, від'їбатися, гівно, вразливий)
* 13: sense dropped: tagged nonstandard (e.g. неділя, кушати, проект, священик, всесвітньовідомий)
* 12: sense dropped: tagged misspelling (e.g. блять, агенство, будь-ласка, доречі, не має)
* 11: sense dropped: tagged regional (e.g. чувак, беріг, синенький, строїти, диканя)
* 7: record dropped: headword not in the language's script (e.g. QR-код, vony, pered, peredvyborčy, šče)
* 3: sense dropped: tagged taboo (e.g. хуй, хуй, пизда)
* 2: sense dropped: tagged misconstruction (e.g. торгівельний, торгівельний центр)
* 1: sense dropped: tagged slur (e.g. гяур)
* 1: sense dropped: tagged hypercorrect (e.g. підкаст)

## Not covered by the engines

* 25684: no ipa engine configured (e.g. собака, указ, з, к, о, о, а, а, а, в)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
