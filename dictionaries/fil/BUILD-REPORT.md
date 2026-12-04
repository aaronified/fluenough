# Build report: Filipino dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Tagalog/kaikki.org-dictionary-Tagalog.jsonl`, 152170648 bytes, Last-Modified None, fetched 2026-12-04; 40946 lines read, 35178 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 79671 sentences read, 37854 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 2.8 s | 23.0 MB |
| convert | 4.3 s | 205.8 MB |
| link examples | 17.0 s | 233.0 MB |
| normalise | 1.3 s | 195.4 MB |
| validate entries | 1.4 s | 26.0 MB |
| build | 3.4 s | 202.6 MB |

## Counts

* Entries: 25956; forms rows: 115216; search keys: 121519; English gloss words: 21632.
* From the converter: {'records_read': 35178, 'entries': 25956, 'form_rows_added_from_form_records': 194, 'form_records_already_in_table': 4031, 'form_records_unresolved': 667, 'other_script_entries': 25932, 'other_script_spellings': 25960, 'other_script_spellings_with_vowel_marks': 25343}

## Size

* Pack: 3352541 bytes in 34 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 286543}.
* By part (bytes): {'e': 2424110, 'i': 626292, 'NOTICE.md': 2276, 'manifest.json': 12990, 'g': 286543, 'LICENSE.txt': 330}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 25956 | 100.0% |
| `p` | 25956 | 100.0% |
| `s` | 25956 | 100.0% |
| `g` | 17 | 0.1% |
| `fm` | 10262 | 39.5% |
| `ex` | 3190 | 12.3% |
| `ety` | 21261 | 81.9% |
| senses with an example | 1602 of 40033 | 4.0% |
| senses with tags | 8407 of 40033 | 21.0% |
| senses with synonyms | 16649 of 40033 | 41.6% |
| entries with any example (sense or Tatoeba) | 4138 | 15.9% |

Examples: {'pairs_read': 37854, 'pairs_blocked': 152, 'pairs_blocked_by_reason': {"the word 'titi'": 32, 'too many digits': 21, "the word 'fuck'": 14, "the word 'tatoeba'": 14, "the word 'nagpakamatay'": 11, "the word 'penis'": 11, "the word 'magpakamatay'": 8, "the word 'shit'": 6, "the word 'ass'": 5, "the word 'sex'": 3, "the word 'asshole'": 2, "the word 'bayag'": 2, "the phrase '\\\\b(kill|kills|killed|killing) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'boobs'": 2, "the word 'panggagahasa'": 2, "the word 'suicide'": 1, "the phrase '\\\\bgusto kong mamatay\\\\b'": 1, "the word 'kantot'": 1, "the word 'seksi'": 1, "the word 'masturbated'": 1, "the word 'porn'": 1, "the word 'prostitusyon'": 1, "the word 'bitches'": 1, "the word 'nagpatiwakal'": 1, "the phrase '\\\\bpatayin (ang )?(aking |iyong |kanyang |ating |kong |mong |niyang )?(sarili|sarili ko|sarili mo|sarili niya)\\\\b'": 1}, 'pairs_in_length_range': 35915, 'pairs_linked_to_an_entry': 26187, 'links_dropped_translation_does_not_say_the_gloss': 82434, 'entries': 25956, 'entries_sensitive_without_tatoeba': 101, 'entries_with_tatoeba_examples': 3190, 'entries_with_a_wiktionary_sense_example': 1371, 'entries_with_any_example': 4138, 'share_entries_with_any_example': 0.1594, 'entries_by_number_of_tatoeba_examples': {'1': 721, '2': 498, '3': 1971}}

Links to words the pack lacks, dropped: 17713.

## Skipped by the converter, by reason

* 16789: form dropped: not in the language's script (e.g. ᜓᜋ᜔, ᜇᜆᜒᜅ᜔, ᜇᜓᜋᜆᜒᜅ᜔, ᜇᜓᜋᜆᜒᜅ᜔, ᜇᜓᜅ᜔ᜋᜆᜒᜅ᜔)
* 2260: sense dropped: tagged obsolete (e.g. A, abada, kun, kun, abusion)
* 2047: record dropped: no usable sense (e.g. A, aam, abada, kun, kun)
* 1416: record dropped: headword not in the language's script (e.g. ᜁᜎᜓᜄ᜔, ᜃᜇᜄᜆᜈ᜔, ᜀ, ᜀ, ᜀ)
* 667: form not kept: its base word is not an entry (e.g. day -> 'day, te -> term of address for an elder sister, te -> female senior, te -> or any female older than the speaker, to -> 'to)
* 342: sense dropped: tagged dialectal (e.g. aam, ate, kita, kata, tuna)
* 210: sense dropped: tagged derogatory (e.g. animal, negro, negro, buldog, buldog)
* 185: sense dropped: tagged archaic (e.g. y, de, de, kali, kali)
* 123: sense dropped: tagged vulgar (e.g. abnormal, puke, matira, tumira, burat)
* 65: sense dropped: tagged offensive (e.g. Bombay, tonto, tonto, bobo, bobo)
* 41: sense dropped: tagged nonstandard (e.g. Mar., bilin, may-kaya, laban, koral)
* 31: sense dropped: tagged rare (e.g. ban, mano, neptuno, ari, kansa)
* 11: example dropped: a blocked word, link or number (e.g. bold, amp, amp, amats, maluwat)
* 8: sense dropped: tagged proscribed (e.g. Filipino, Filipino, kok, Filipina, batchoy)
* 7: script form dropped: not in the scripts listed for tag baybayin (e.g. ᜇᜌᜓᜐ᜔ X, T-ᜊᜒᜇ᜔ᜇ᜔, ᜊᜒᜆᜋᜒᜈ C, x-ᜀᜃ᜔ᜐᜒᜐ᜔, y-ᜀᜃ᜔ᜐᜒᜐ᜔)
* 6: sense dropped: tagged misspelling (e.g. kantunan, hasaab, bulwacc, bulwacc, bayad-hila)
* 2: sense dropped: no gloss (e.g. puyos, buladas)

## Not covered by the engines

* 25956: no ipa engine configured (e.g. may, may, abate, abay, abay, abdomen, abdominal, abnormal, on, lente)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
