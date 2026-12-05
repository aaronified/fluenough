# Build report: Persian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Persian/kaikki.org-dictionary-Persian.jsonl`, 95770880 bytes, Last-Modified Fri, 30 Oct 2026 23:01:14 GMT, fetched 2026-12-05; 20350 lines read, 18179 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 31957 sentences read, 8203 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 18.4 s | 86.5 MB |
| convert | 4.5 s | 181.4 MB |
| link examples | 5.4 s | 188.3 MB |
| normalise | 1.2 s | 176.0 MB |
| validate entries | 1.1 s | 21.0 MB |
| build | 2.6 s | 179.1 MB |

## Counts

* Entries: 13493; forms rows: 115188; search keys: 111509; English gloss words: 13946.
* From the converter: {'records_read': 18179, 'entries': 13493, 'form_rows_added_from_form_records': 1466, 'form_records_already_in_table': 1328, 'form_records_unresolved': 416, 'senses_bare_form_pointer': 28}

## Size

* Pack: 2369178 bytes in 21 files; largest file {'name': 'i0001.tsv.gz', 'bytes': 190687}.
* By part (bytes): {'e': 1751533, 'i': 460413, 'NOTICE.md': 2275, 'manifest.json': 16409, 'g': 138219, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 13493 | 100.0% |
| `p` | 13493 | 100.0% |
| `s` | 13493 | 100.0% |
| `g` | 13 | 0.1% |
| `fm` | 5659 | 41.9% |
| `ex` | 2622 | 19.4% |
| `ety` | 10575 | 78.4% |
| `rel` | 1132 | 8.4% |
| senses with an example | 2371 of 20342 | 11.7% |
| senses with tags | 3665 of 20342 | 18.0% |
| senses with synonyms | 2658 of 20342 | 13.1% |
| entries with any example (sense or Tatoeba) | 3884 | 28.8% |

Examples: {'pairs_read': 8203, 'pairs_blocked': 51, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 4, 'too many digits': 4, "the word 'naked'": 3, "the word 'کیر'": 3, "the word 'torture'": 2, "the word 'drowned'": 2, "the word 'bavar'": 2, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'tit'": 2, "the word 'dos'": 2, "the word 'salam'": 1, "the word 'n'": 1, "the word 'virgin'": 1, 'an e-mail address or a link': 1, "the word 'dick'": 1, "the word 'ntt'": 1, "the phrase '\\\\bhanged\\\\b'": 1, "the word 'bastani'": 1, "the word 'ino'": 1, "the word 'barat'": 1, "the word 'cera'": 1, "the word 'man'": 1, "the word 'az'": 1, "the word 'bazar'": 1, "the word 'gardane'": 1}, 'pairs_in_length_range': 7578, 'pairs_linked_to_an_entry': 6324, 'links_dropped_translation_does_not_say_the_gloss': 24149, 'entries': 13493, 'entries_sensitive_without_tatoeba': 77, 'entries_with_tatoeba_examples': 2622, 'entries_with_a_wiktionary_sense_example': 2019, 'entries_with_any_example': 3884, 'share_entries_with_any_example': 0.2879, 'entries_by_number_of_tatoeba_examples': {'1': 1101, '2': 497, '3': 1024}}

Links to words the pack lacks, dropped: 5090.

## Skipped by the converter, by reason

* 33535: form dropped: not in the language's script (e.g. âyâ, hul, hol, ҳул, hel)
* 5875: form dropped: the source marked it with an error- tag (e.g. نامشان, نامهایشان, نام, نامهای, نامشان)
* 1116: record dropped: no usable sense (e.g. اب, ذهب, شجر, ا, حرف)
* 743: sense dropped: tagged archaic (e.g. اب, ذهب, مرحبا, قاموس, حرف)
* 507: sense dropped: tagged obsolete (e.g. شاذ, بان, دم, بالغ, ظهر)
* 416: form not kept: its base word is not an entry (e.g. هل -> هلیدن, چشم -> چشم بد, زن -> زَدَن, دیش -> دیش ماهواره, پله برقی -> پلهبرقی)
* 413: sense dropped: tagged dialectal (e.g. فارسی, ا, پا, کون, الو)
* 86: sense dropped: tagged rare (e.g. سامانه, شجر, فندق, لا, چه)
* 69: sense dropped: tagged vulgar (e.g. کس, کس, کس کردن, کس دادن, کون کردن)
* 61: sense dropped: tagged derogatory (e.g. مادر جنده, سگ, همجنس‌باز, همجنس‌باز, رژیم)
* 41: example dropped: a blocked word, link or number (e.g. جهاز, جنس, جنس, جنس, جنس)
* 29: record dropped: headword not in the language's script (e.g. כלב, אהל, אהל, או, מן)
* 16: sense dropped: tagged offensive (e.g. حیوان, لواط, مفت, مفت, جهود)
* 12: sense tag removed: an error- tag (e.g. مه: error-unknown-tag, باز: error-misspelling, آسیب: error-lua-exec, آسیب: error-lua-exec, اخگر: error-lua-exec)
* 12: sense dropped: tagged nonstandard (e.g. خربزه, آواکادو, کالج, آغا, باغات)
* 9: sense dropped: tagged misspelling (e.g. آقا, خد, غر, مارکت, صبا)
* 6: sense dropped: tagged proscribed (e.g. طالب, پرهیز, چنانچه, ضرب و شتم, خواهشا)
* 4: sense dropped: no gloss (e.g. معهد, تاباق, نوتروسفک, بازداری)
* 4: sense dropped: tagged impolite (e.g. خفه شدن, خفه شدن, چپ شدن, چپ شدن)
* 1: form not kept: its sense is tagged romanization (filters.drop_form_tags) (e.g. پیروزه -> فیروزه)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
