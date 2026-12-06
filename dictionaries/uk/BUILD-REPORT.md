# Build report: Ukrainian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Ukrainian/kaikki.org-dictionary-Ukrainian.jsonl`, 322795063 bytes, Last-Modified Fri, 30 Oct 2026 23:26:39 GMT, fetched 2026-12-05; 60297 lines read, 55387 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 188968 sentences read, 182285 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 37.2 s | 189.7 MB |
| convert | 14.9 s | 541.0 MB |
| link examples | 42.6 s | 690.9 MB |
| normalise | 4.1 s | 516.6 MB |
| validate entries | 3.0 s | 23.8 MB |
| build | 9.5 s | 491.2 MB |

## Counts

* Entries: 25684; forms rows: 499987; search keys: 326442; English gloss words: 24712.
* From the converter: {'records_read': 55387, 'entries': 25684, 'form_rows_added_from_form_records': 1476, 'form_records_already_in_table': 373, 'form_records_unresolved': 30885, 'senses_bare_form_pointer': 12}

## Size

* Pack: 6255029 bytes in 39 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 271774}.
* By part (bytes): {'e': 4755147, 'i': 1204323, 'NOTICE.md': 2283, 'manifest.json': 21171, 'g': 271774, 'LICENSE.txt': 331}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 25684 | 100.0% |
| `p` | 25684 | 100.0% |
| `s` | 25684 | 100.0% |
| `g` | 856 | 3.3% |
| `fm` | 23582 | 91.8% |
| `ex` | 5597 | 21.8% |
| `ety` | 21876 | 85.2% |
| `rel` | 319 | 1.2% |
| senses with an example | 3026 of 40828 | 7.4% |
| senses with tags | 20671 of 40828 | 50.6% |
| senses with synonyms | 544 of 40828 | 1.3% |
| entries with any example (sense or Tatoeba) | 7484 | 29.1% |

Examples: {'pairs_read': 182285, 'pairs_blocked': 1323, 'pairs_blocked_by_reason': {'too many digits': 78, "the word 'tatoeba'": 56, "the word 'fuck'": 52, "the word 'вiн'": 39, "the word 'naked'": 29, "the word 'лаино'": 29, "the word 'drowned'": 27, "the word 'хуи'": 22, "the word 'shit'": 19, "the word 'мудак'": 18, "the word 'самогубством'": 18, "the word 'менi'": 17, "the word 'самогубство'": 17, "the word 'torture'": 13, "the word 'нахуи'": 13, "the word 'дупу'": 12, "the word 'dick'": 11, "the word 'wi'": 11, "the word 'suicide'": 10, "the word 'бля'": 10, "the word 'сексуальна'": 10, "the word 'torturing'": 9, "the word 'хуиня'": 8, "the word 'гомосексуаліст'": 8, "the phrase '\\\\bнаклав\\\\w* на себе руки\\\\b'": 8}, 'pairs_in_length_range': 166785, 'pairs_linked_to_an_entry': 93432, 'links_dropped_translation_does_not_say_the_gloss': 251623, 'entries': 25684, 'entries_sensitive_without_tatoeba': 193, 'entries_with_tatoeba_examples': 5597, 'entries_with_a_wiktionary_sense_example': 2564, 'entries_with_any_example': 7484, 'share_entries_with_any_example': 0.2914, 'entries_by_number_of_tatoeba_examples': {'1': 1719, '2': 794, '3': 3084}}

Links to words the pack lacks, dropped: 36313.

## Skipped by the converter, by reason

* 138529: form dropped: not in the language's script (e.g. sobáka, no-table-tags, uk-ndecl, accent-a, ukáz)
* 36677: form dropped: the source marked it with an error- tag (e.g. Future conjugation of бути + infinitive, він бу́де ма́ти, Past conjugation of бути + past tense, він був ма́в, би + past tense)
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
* 32: example dropped: a blocked word, link or number (e.g. ли, година, снивати, снивати, лавр)
* 32: form dropped: a combining mark after a space (notation fragment) (e.g. ім'я ́, ім'я ́, сім'я ́, інтерв'ю ́, тім'я ́)
* 29: sense dropped: tagged offensive (e.g. абрек, бидло, від'їбатися, гівно, вразливий)
* 22: sense tag removed: an error- tag (e.g. многий: error-unknown-tag, многий: error-unknown-tag, капкан: error-lua-exec, капкан: error-lua-exec, торжество: error-unknown-tag)
* 13: sense dropped: tagged nonstandard (e.g. неділя, кушати, проект, священик, всесвітньовідомий)
* 12: sense dropped: tagged misspelling (e.g. блять, агенство, будь-ласка, доречі, не має)
* 11: sense dropped: tagged regional (e.g. чувак, беріг, синенький, строїти, диканя)
* 7: record dropped: headword not in the language's script (e.g. QR-код, vony, pered, peredvyborčy, šče)
* 3: sense dropped: tagged taboo (e.g. хуй, хуй, пизда)
* 3: form not kept: its sense is tagged dated (filters.drop_form_tags) (e.g. ґ -> к, шваля -> шваль, ік -> к)
* 2: sense dropped: tagged misconstruction (e.g. торгівельний, торгівельний центр)
* 1: sense dropped: tagged slur (e.g. гяур)
* 1: sense dropped: tagged hypercorrect (e.g. підкаст)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
