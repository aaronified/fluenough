# Build report: Sindhi dictionary

Status: Sourced: Wiktionary / Tatoeba (no native check). Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships).

* Headwords: Perso-Arabic Sindhi script only. Wiktionary extract: 1,835 records, 1,389 ARABIC headwords; Devanagari (329), Khudawadi (99), Khojki (2), no-letter (15) and Latin (1) headwords are skipped as not in script.
* Entries: 1,183; forms rows: 954; search keys: 2,529; English gloss words: 1,536.
* Devanagari spellings taken as sourced forms (`hf`): 1,039 spellings on 1,026 entries; nothing transliterated.
* IPA: none (tools/transcribe.py has no Sindhi engine; no decks/sd phonetic rules). Reading: none.
* Examples: Tatoeba `snd` has 7 sentences (3 entries carry Tatoeba examples); 25 entries have a Wiktionary sense example; 27 entries have any example.
* Pack: 91,068 bytes in 7 files, largest file 49,911 bytes (budget 41,943,040).
* Gates: validate entries ok, validate pack ok (9 test searches).
