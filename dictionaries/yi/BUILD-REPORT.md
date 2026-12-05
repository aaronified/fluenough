# Build report: Yiddish dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Yiddish/kaikki.org-dictionary-Yiddish.jsonl`, 30403385 bytes, Last-Modified Fri, 30 Oct 2026 23:11:09 GMT, fetched 2026-12-04; 12556 lines read, 11577 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 27605 sentences read, 26172 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 13.9 s | 96.5 MB |
| convert | 1.8 s | 92.0 MB |
| link examples | 5.4 s | 120.7 MB |
| normalise | 0.7 s | 92.3 MB |
| validate entries | 0.7 s | 20.2 MB |
| build | 1.6 s | 102.0 MB |

## Counts

* Entries: 8860; forms rows: 62424; search keys: 52106; English gloss words: 8628.
* From the converter: {'records_read': 11577, 'entries': 8860, 'form_rows_added_from_form_records': 1247, 'form_records_already_in_table': 1473, 'form_records_unresolved': 163}

## Size

* Pack: 1453115 bytes in 15 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 244483}.
* By part (bytes): {'e': 1056041, 'i': 314519, 'NOTICE.md': 2403, 'manifest.json': 7045, 'g': 72778, 'LICENSE.txt': 329}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 8860 | 100.0% |
| `p` | 8860 | 100.0% |
| `s` | 8860 | 100.0% |
| `g` | 1391 | 15.7% |
| `fm` | 4008 | 45.2% |
| `ex` | 2670 | 30.1% |
| `ety` | 7421 | 83.8% |
| `rel` | 609 | 6.9% |
| senses with an example | 350 of 11327 | 3.1% |
| senses with tags | 1578 of 11327 | 13.9% |
| senses with synonyms | 1528 of 11327 | 13.5% |
| entries with any example (sense or Tatoeba) | 2855 | 32.2% |

Examples: {'pairs_read': 26172, 'pairs_blocked': 444, 'pairs_blocked_by_reason': {"the word 'fuck'": 88, "the word 'tatoeba'": 34, "the word 'דרעק'": 26, "the word 'סעקס'": 17, "the word 'bullshit'": 16, "the word 'fucking'": 12, "the word 'fucked'": 12, "the word 'ass'": 11, "the word 'shit'": 11, "the word 'penis'": 11, "the word 'בריסט'": 11, "the word 'שמאק'": 9, "the word 'קאקן'": 8, "the word 'bitch'": 8, "the word 'נאקעט'": 7, "the word 'sex'": 7, "the word 'זונה'": 6, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 6, "the word 'פארגוואלדיקט'": 6, "the word 'suicide'": 6, 'too many digits': 6, "the word 'sluts'": 6, "the word 'קורווע'": 5, "the word 'קאקער'": 5, "the word 'ברוסט'": 5}, 'pairs_in_length_range': 24759, 'pairs_linked_to_an_entry': 18027, 'links_dropped_translation_does_not_say_the_gloss': 57546, 'entries': 8860, 'entries_sensitive_without_tatoeba': 82, 'entries_with_tatoeba_examples': 2670, 'entries_with_a_wiktionary_sense_example': 317, 'entries_with_any_example': 2855, 'share_entries_with_any_example': 0.3222, 'entries_by_number_of_tatoeba_examples': {'1': 733, '2': 399, '3': 1538}}

Links to words the pack lacks, dropped: 2106.

## Skipped by the converter, by reason

* 27384: form dropped: not in the language's script (e.g. plural ידידים, yedid, yedidim, mile, sholem)
* 456: record dropped: no usable sense (e.g. כלב, רב, שחור, פועל, אידיש)
* 231: sense dropped: tagged nonstandard (e.g. כלב, רב, פועל, אידיש, מלכה)
* 163: form not kept: its base word is not an entry (e.g. שפּאַנט -> שפּאַנען, שמעקל -> שמאָק, ענק -> עץ, יונגע -> of יונג, בעסערע -> בעסער)
* 152: sense dropped: tagged derogatory (e.g. שחור, גולם, עקשן, גנבֿ, בהמה)
* 66: sense dropped: tagged dialectal (e.g. עץ, עץ, סוד, דיר, בריק)
* 45: sense dropped: tagged daytshmerish (e.g. אויטאָר, טאַנטע, מער, פֿאָרווערטס, אונד)
* 33: sense dropped: tagged vulgar (e.g. זאַפֿטיק, זאַפֿטיק, שמעקעלע, שפּיל, זאַך)
* 16: sense dropped: tagged obsolete (e.g. קוה, זיסן, עקדיש, אָהן, מעהל)
* 13: sense dropped: tagged archaic (e.g. שירה, שווא, באַגינען, מויד, אימדאַר)
* 11: sense dropped: tagged rare (e.g. צמח, הי, קאַוועניק, שפּאַנען, ענגעל)
* 8: sense dropped: tagged offensive (e.g. שמעקל, שוואַרצער, שמאָק, שמאָק, פּאָץ)
* 4: record dropped: headword not in the language's script (e.g. hunt, un, Daytshmerish, daytshmerizm)
* 3: example dropped: a blocked word, link or number (e.g. מחנה, פּאָרנאָגראַפֿיע, פֿאַרקער)
* 2: sense dropped: tagged misspelling (e.g. אַ סאַך, גײַעס)

## Not covered by the engines

* 8860: no ipa engine configured (e.g. ידיד, מילה, שלום, שלום, ייִדיש, רב, משיח, קבלה, ברית, מוהל)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
