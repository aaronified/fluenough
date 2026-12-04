# Build report: Malay dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Malay/kaikki.org-dictionary-Malay.jsonl`, 28867677 bytes, Last-Modified None, fetched 2026-12-04; 17812 lines read, 16619 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 7791 sentences read, 3927 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 10.4 s | 95.9 MB |
| convert | 1.3 s | 67.7 MB |
| link examples | 1.6 s | 71.6 MB |
| normalise | 0.4 s | 62.1 MB |
| validate entries | 0.7 s | 22.2 MB |
| build | 0.8 s | 69.0 MB |

## Counts

* Entries: 10129; forms rows: 9815; search keys: 22478; English gloss words: 11696.
* From the converter: {'records_read': 16619, 'entries': 10129, 'form_rows_added_from_form_records': 231, 'form_records_already_in_table': 522, 'form_records_unresolved': 126, 'other_script_entries': 7771, 'other_script_spellings': 7824, 'other_script_spellings_with_vowel_marks': 0}

## Size

* Pack: 1179808 bytes in 16 files; largest file {'name': 'i0000.tsv.gz', 'bytes': 142690}.
* By part (bytes): {'e': 909783, 'NOTICE.md': 2367, 'manifest.json': 7790, 'g': 116851, 'i': 142690, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 10129 | 100.0% |
| `p` | 10129 | 100.0% |
| `s` | 10129 | 100.0% |
| `fm` | 6986 | 69.0% |
| `ex` | 1122 | 11.1% |
| `ety` | 8286 | 81.8% |
| `rel` | 541 | 5.3% |
| senses with an example | 2903 of 14360 | 20.2% |
| senses with tags | 3939 of 14360 | 27.4% |
| senses with synonyms | 4011 of 14360 | 27.9% |
| entries with any example (sense or Tatoeba) | 2743 | 27.1% |

Examples: {'pairs_read': 3927, 'pairs_blocked': 182, 'pairs_blocked_by_reason': {"the word 'ساي'": 32, "the word 'توم'": 17, "the word 'دي'": 5, "the word 'اداكه'": 5, "the word 'tatoeba'": 4, "the word 'سامي'": 4, 'too many digits': 3, "the phrase '\\\\b(?:mencederakan|mencederai|menyakiti|melukai|mencalar|mendera) diri'": 3, "the word 'كامو'": 3, "the word 'اڤ'": 3, "the word 'ماري'": 3, "the word 'سموا'": 2, "the word 'اد'": 2, "the word 'ڤندميک'": 2, "the word 'تتاڤي'": 2, "the word 'كامي'": 2, "the word 'اڤاکه'": 2, "the word 'تياد'": 2, "the word 'کندراءن'": 2, "the word 'ميجا'": 2, "the word 'كنڤ'": 2, "the word 'نمڤقڽ'": 2, "the word 'برهنتي'": 2, "the word 'لاون'": 2, "the phrase '\\\\b(?:ingin|hendak|mahu|nak|pengen) (?:\\\\w+ ){0,1}mati\\\\b'": 1}, 'pairs_in_length_range': 3533, 'pairs_linked_to_an_entry': 2691, 'links_dropped_translation_does_not_say_the_gloss': 9679, 'entries': 10129, 'entries_sensitive_without_tatoeba': 58, 'entries_with_tatoeba_examples': 1122, 'entries_with_a_wiktionary_sense_example': 2016, 'entries_with_any_example': 2743, 'share_entries_with_any_example': 0.2708, 'entries_by_number_of_tatoeba_examples': {'1': 536, '2': 193, '3': 393}}

Links to words the pack lacks, dropped: 9296.

## Skipped by the converter, by reason

* 4869: record dropped: headword not in the language's script (e.g. اب, اب, سلم, شمس, سوريا)
* 601: record dropped: no usable sense (e.g. gratis, anu, baru, musik, kemarin)
* 262: sense dropped: tagged obsolete (e.g. anu, anu, kali, sama, boat)
* 148: sense dropped: tagged archaic (e.g. kita, sat, baba, tuna, tuna)
* 126: form not kept: its base word is not an entry (e.g. AA -> Asia-Afrika, pen -> penting, AB -> anggaran belanja, r -> -lah, aa -> -lah)
* 103: sense dropped: tagged indonesia (e.g. gratis, musik, Jepang, kamar, beda)
* 100: sense dropped: tagged dialectal (e.g. la, lah, balai, ujan, cabai)
* 96: form dropped: not in the language's script (e.g. هيليوم, نيون, مݢنيسيوم, اسا, س)
* 79: sense dropped: tagged rare (e.g. abang, isi, gera, jaga, adik)
* 74: sense dropped: tagged derogatory (e.g. binatang, babi, anjing, katak, kampung)
* 48: sense dropped: tagged vulgar (e.g. jalang, sial, sial, pukimak, stim)
* 40: sense dropped: tagged nonstandard (e.g. kemarin, ah, la, peha, sushi)
* 22: sense dropped: tagged riau (e.g. es, takse, takse, kantor, getah)
* 17: sense dropped: tagged javanese (e.g. diem, kaula, kaula, kula, kula)
* 17: sense dropped: tagged offensive (e.g. kafir, jakun, bangsat, bangsat, mampus)
* 17: example dropped: a blocked word, link or number (e.g. saat, derma, haram, dapat, boti)
* 11: sense dropped: tagged pahang (e.g. barat, yang, menciput, kome, rakyat)
* 10: sense dropped: tagged jakarta (e.g. abu-abu, pondok, pirit, yuyu, yuyu)
* 9: sense dropped: tagged sabah (e.g. bah, tamu, sapi, kupang, kupang)
* 8: sense dropped: tagged proscribed (e.g. baru, di mana, yang mana, bila, analisa)
* 7: sense dropped: tagged medan (e.g. can, aer, kereta, pasar, laga)
* 7: script form dropped: not in the scripts listed for tag jawi (e.g. before consonant-initial words د, before vowel-initial words دأ, کوچيڠ ليار Afrika, kemarau, تاءيڤ C)
* 7: sense dropped: tagged misspelling (e.g. prang, utan, mee, merdaka, kemaskini)
* 2: sense dropped: tagged penang (e.g. hang, riang)
* 2: sense dropped: tagged north (e.g. royat, royat)
* 1: sense dropped: tagged netherlands (e.g. tante)
* 1: sense dropped: tagged eastern (e.g. baku)
* 1: sense dropped: tagged southern (e.g. serdadu)
* 1: sense dropped: tagged johore (e.g. tuban)
* 1: sense dropped: tagged sarawak-malay (e.g. celapa)

## Not covered by the engines

* 10129: no ipa engine configured (e.g. cat, abalone, abdomen, abet, abiogenesis, abnormal, abomasum, van, can, mandat)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
