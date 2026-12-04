# Build report: Tamil dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Tamil/kaikki.org-dictionary-Tamil.jsonl`, 89383804 bytes, Last-Modified Fri, 30 Oct 2026 23:05:56 GMT, fetched 2026-12-04; 13878 lines read, 12437 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 596 sentences read, 557 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 18.5 s | 94.5 MB |
| convert | 6.3 s | 321.5 MB |
| link examples | 4.3 s | 314.8 MB |
| normalise | 3.4 s | 314.0 MB |
| validate entries | 0.7 s | 20.9 MB |
| build | 7.2 s | 322.7 MB |

## Counts

* Entries: 9720; forms rows: 276430; search keys: 259656; English gloss words: 12119.
* From the converter: {'records_read': 12437, 'entries': 9720, 'form_rows_added_from_form_records': 206, 'form_records_already_in_table': 1139, 'form_records_unresolved': 133}

## Size

* Pack: 3295381 bytes in 21 files; largest file {'name': 'e0004.jsonl.gz', 'bytes': 241794}.
* By part (bytes): {'e': 2223558, 'i': 914494, 'NOTICE.md': 2380, 'manifest.json': 15413, 'g': 139209, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 9720 | 100.0% |
| `p` | 9720 | 100.0% |
| `s` | 9720 | 100.0% |
| `g` | 165 | 1.7% |
| `ipa` | 9720 | 100.0% |
| `fm` | 7117 | 73.2% |
| `ex` | 240 | 2.5% |
| `ety` | 8738 | 89.9% |
| `rel` | 1161 | 11.9% |
| senses with an example | 831 of 23362 | 3.6% |
| senses with tags | 7777 of 23362 | 33.3% |
| senses with synonyms | 8945 of 23362 | 38.3% |
| entries with any example (sense or Tatoeba) | 842 | 8.7% |

Examples: {'pairs_read': 557, 'pairs_blocked': 5, 'pairs_blocked_by_reason': {"the word 'மயிர்'": 2, "the word 'cd'": 1, "the word 'shit'": 1, 'too many digits': 1}, 'pairs_in_length_range': 396, 'pairs_linked_to_an_entry': 281, 'links_dropped_translation_does_not_say_the_gloss': 763, 'entries': 9720, 'entries_sensitive_without_tatoeba': 38, 'entries_with_tatoeba_examples': 240, 'entries_with_a_wiktionary_sense_example': 649, 'entries_with_any_example': 842, 'share_entries_with_any_example': 0.0866, 'entries_by_number_of_tatoeba_examples': {'1': 153, '2': 51, '3': 36}}

Links to words the pack lacks, dropped: 9057.

## Skipped by the converter, by reason

* 41132: form dropped: not in the language's script (e.g. akaram, akkā, no-table-tags, ta-decl, ā-stem)
* 549: record dropped: no usable sense (e.g. இந்து, அரவிந்தம், ஈ, ஐநூறு, நாய்)
* 407: sense dropped: tagged rare (e.g. அகம், ஈ, ஈ, தடி, போன்றீயம்)
* 394: sense dropped: tagged obsolete (e.g. அரவிந்தம், குண்டி, குண்டி, சொல், ஒளி)
* 383: sense dropped: tagged archaic (e.g. இந்து, ஒன்று, குடம், குலை, குலை)
* 133: form not kept: its base word is not an entry (e.g. அகம் -> அஹம், சர்க்கரை -> சர்க்கரை நோய், காப்ச்சா -> காப்சா, தங்கம் -> தங்கக்கட்டி, அலகு -> measurement)
* 34: sense dropped: tagged derogatory (e.g. ஆமை, நாய், நூல், வானவில், ஒன்பது)
* 26: sense dropped: tagged misspelling (e.g. ஐநூறு, தவிள், கரு, கின்னம், கொடை)
* 25: sense dropped: tagged vulgar (e.g. குண்டி, மயிர், பிறகுகாட்டல், ஓ, புண்டை)
* 19: record dropped: headword not in the language's script (e.g. ௧, ௦, ௨, ௩, ௪)
* 13: sense dropped: tagged nonstandard (e.g. ரோமம், ஜ்வாலை, ராணுவம், விருக்ஷம், பிரதக்ஷிணம்)
* 6: sense dropped: tagged offensive (e.g. மிருகம், குட்டி, நொண்டி, தற்குறி, பட்டிக்காடு)
* 4: example dropped: a blocked word, link or number (e.g. குடி, குடி, அறு, ஓடுகாலி)
* 3: sense dropped: no gloss (e.g. அணி, கதிரவன், தனிக்குறில்)
* 3: sense dropped: tagged proscribed (e.g. நீர்நாய், அதுகள், இதுகள்)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
