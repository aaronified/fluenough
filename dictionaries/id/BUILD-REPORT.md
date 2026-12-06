# Build report: Indonesian dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Indonesian/kaikki.org-dictionary-Indonesian.jsonl`, 70005729 bytes, Last-Modified Fri, 30 Oct 2026 23:18:52 GMT, fetched 2026-12-05; 40742 lines read, 38113 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 28441 sentences read, 21950 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 17.7 s | 91.6 MB |
| convert | 4.2 s | 161.8 MB |
| link examples | 8.7 s | 171.0 MB |
| normalise | 1.3 s | 147.6 MB |
| validate entries | 1.5 s | 25.6 MB |
| build | 2.9 s | 154.4 MB |

## Counts

* Entries: 30883; forms rows: 32981; search keys: 52075; English gloss words: 28108.
* From the converter: {'records_read': 38113, 'entries': 30883, 'form_rows_added_from_form_records': 537, 'form_records_already_in_table': 1245, 'form_records_unresolved': 1121, 'senses_bare_form_pointer': 39}

## Size

* Pack: 3407750 bytes in 37 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 431297}.
* By part (bytes): {'e': 2627643, 'i': 334204, 'NOTICE.md': 2458, 'manifest.json': 11816, 'g': 431297, 'LICENSE.txt': 332}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 30883 | 100.0% |
| `p` | 30883 | 100.0% |
| `s` | 30883 | 100.0% |
| `g` | 13 | 0.0% |
| `fm` | 23720 | 76.8% |
| `ex` | 3192 | 10.3% |
| `ety` | 28007 | 90.7% |
| `rel` | 2653 | 8.6% |
| senses with an example | 1378 of 46912 | 2.9% |
| senses with tags | 18023 of 46912 | 38.4% |
| senses with synonyms | 12700 of 46912 | 27.1% |
| entries with any example (sense or Tatoeba) | 4039 | 13.1% |

Examples: {'pairs_read': 21950, 'pairs_blocked': 156, 'pairs_blocked_by_reason': {'too many digits': 34, "the word 'tatoeba'": 26, "the phrase '\\\\b\\\\w*bunuh\\\\w* (?:\\\\w+ ){0,1}diri'": 16, "the word 'naked'": 8, "the phrase '\\\\b(?:ingin|pengin) (?:\\\\w+ ){0,1}mati\\\\b'": 5, "the word 'drowned'": 4, "the word 'seksi'": 4, "the word 'biseksual'": 4, "the word 'bercinta'": 3, "the word 'homo'": 3, "the phrase '\\\\blebih baik (?:\\\\w+ ){0,1}mati\\\\b'": 3, "the word 'bullshit'": 3, "the word 'cock'": 3, "the word 'tortured'": 3, "the word 'pelacur'": 3, "the word 'dick'": 2, "the word 'homoseksual'": 2, "the word 'ass'": 2, "the word 'fucking'": 2, "the word 'keparat'": 2, "the word 'fuck'": 2, "the word 'butt'": 2, "the word 'kondom'": 2, "the word 'cabul'": 1, "the word 'bastard'": 1}, 'pairs_in_length_range': 20010, 'pairs_linked_to_an_entry': 15866, 'links_dropped_translation_does_not_say_the_gloss': 44355, 'entries': 30883, 'entries_sensitive_without_tatoeba': 126, 'entries_with_tatoeba_examples': 3192, 'entries_with_a_wiktionary_sense_example': 1181, 'entries_with_any_example': 4039, 'share_entries_with_any_example': 0.1308, 'entries_by_number_of_tatoeba_examples': {'1': 1285, '2': 522, '3': 1385}}

Links to words the pack lacks, dropped: 25406.

## Skipped by the converter, by reason

* 2698: record dropped: no usable sense (e.g. abate, zero, port, sela, ci)
* 1450: form dropped: the source marked it with an error- tag (e.g. mendiagnosis, terdiagnosis, didiagnosis, diagnosis, diagnosislah)
* 1121: form not kept: its base word is not an entry (e.g. FTP -> fakultas teknologi pertanian, AD -> anno Domini, ASAP -> Englishas soon as possible, SMS -> senapan mesin sedang, SIM -> sistem informasi manajemen)
* 932: sense dropped: tagged dialectal (e.g. abate, bio, pit, lama, lama)
* 928: sense dropped: tagged archaic (e.g. sela, kiwi, kiwi, rat, bad)
* 671: form not kept: its sense is tagged abbreviation (filters.drop_form_tags) (e.g. y -> ya, PM -> polisi militer, PM -> perdana menteri, AD -> angkatan darat, AD -> anggaran dasar)
* 466: sense dropped: tagged nonstandard (e.g. port, pen, kita, bia, asetilen)
* 437: sense dropped: tagged rare (e.g. abstain, zero, zero, person, bahasa)
* 432: sense dropped: tagged obsolete (e.g. ci, anu, natal, rata, bang)
* 96: sense dropped: no gloss (e.g. gigolo, kupu-kupu, homonim, daras, lalang)
* 91: sense dropped: tagged vulgar (e.g. laki, babi, babi, bunting, asu)
* 89: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 89: sense dropped: tagged derogatory (e.g. jantan, babu, Cina, ex cathedra, kampung)
* 67: sense dropped: tagged proscribed (e.g. kemarin, kemarin, samurai, mu, dos)
* 44: sense dropped: tagged offensive (e.g. homo, jalang, jalang, jalang, sial)
* 34: sense dropped: tagged misspelling (e.g. protest, dimana, dimana, mee, bilyart)
* 24: sense dropped: tagged prokem (e.g. bokis, bokis, pembokat, rokum, celokat)
* 20: example dropped: a blocked word, link or number (e.g. à, duh, merdeka, mampu, angka)
* 16: sense dropped: tagged riau (e.g. pakcik, lepak, samak, asak, anjang)
* 15: sense dropped: tagged medan (e.g. kali, nembak, mandi, pompa, awak)
* 11: sense dropped: tagged regional (e.g. kau, oto, daya, tenaga, awak)
* 3: sense dropped: tagged banten (e.g. akang, lenca, martabak manis)
* 2: sense tag removed: an error- tag (e.g. santer: error-unknown-tag, santer: error-unknown-tag)
* 2: sense dropped: tagged sumbawa (e.g. bila, berang)
* 2: sense dropped: tagged bima (e.g. datu, Datu)
* 2: record dropped: headword not in the language's script (e.g. 8390, raʻjat)
* 1: sense dropped: tagged borneo (e.g. engkau)
* 1: etymology cleaned: template remnants removed (e.g. singel)
* 1: sense dropped: tagged west-sumatra (e.g. encik)
* 1: sense dropped: tagged slur (e.g. cacing ungu)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
