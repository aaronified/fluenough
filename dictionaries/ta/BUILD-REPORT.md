# Build report: Tamil dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Tamil/kaikki.org-dictionary-Tamil.jsonl`, 89383804 bytes, Last-Modified Fri, 30 Oct 2026 23:05:56 GMT, fetched 2026-12-05; 13878 lines read, 12437 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 596 sentences read, 557 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 17.3 s | 81.2 MB |
| convert | 5.5 s | 236.7 MB |
| link examples | 3.2 s | 230.4 MB |
| normalise | 2.0 s | 230.3 MB |
| validate entries | 0.7 s | 20.7 MB |
| build | 4.5 s | 237.4 MB |

## Counts

* Entries: 9720; forms rows: 183544; search keys: 170440; English gloss words: 12119.
* From the converter: {'records_read': 12437, 'entries': 9720, 'form_rows_added_from_form_records': 428, 'form_records_already_in_table': 917, 'form_records_unresolved': 133, 'senses_bare_form_pointer': 2}

## Size

* Pack: 2552383 bytes in 19 files; largest file {'name': 'e0004.jsonl.gz', 'bytes': 193395}.
* By part (bytes): {'e': 1782698, 'i': 614350, 'NOTICE.md': 2380, 'manifest.json': 13419, 'g': 139209, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 9720 | 100.0% |
| `p` | 9720 | 100.0% |
| `s` | 9720 | 100.0% |
| `g` | 165 | 1.7% |
| `ipa` | 9720 | 100.0% |
| `fm` | 7117 | 73.2% |
| `ex` | 211 | 2.2% |
| `ety` | 8738 | 89.9% |
| `rel` | 1161 | 11.9% |
| senses with an example | 829 of 23362 | 3.5% |
| senses with tags | 7773 of 23362 | 33.3% |
| senses with synonyms | 8945 of 23362 | 38.3% |
| entries with any example (sense or Tatoeba) | 815 | 8.4% |

Examples: {'pairs_read': 557, 'pairs_blocked': 5, 'pairs_blocked_by_reason': {"the word 'மயிர்'": 2, "the word 'cd'": 1, "the word 'shit'": 1, 'too many digits': 1}, 'pairs_in_length_range': 396, 'pairs_linked_to_an_entry': 265, 'links_dropped_translation_does_not_say_the_gloss': 744, 'entries': 9720, 'entries_sensitive_without_tatoeba': 38, 'entries_with_tatoeba_examples': 211, 'entries_with_a_wiktionary_sense_example': 647, 'entries_with_any_example': 815, 'share_entries_with_any_example': 0.0838, 'entries_by_number_of_tatoeba_examples': {'1': 138, '2': 44, '3': 29}}

Links to words the pack lacks, dropped: 9057.

## Skipped by the converter, by reason

* 99335: form dropped: the source marked it with an error- tag (e.g. அக்காவுடைய, அக்காக்களுடைய, அக்காவின், அக்காக்களின், அக்காவில்)
* 40344: form dropped: not in the language's script (e.g. akaram, akkā, no-table-tags, ta-decl, ā-stem)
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
* 6: example dropped: a blocked word, link or number (e.g. குடி, குடி, அறு, கடுப்பு, கிட்டக்க)
* 5: sense tag removed: an error- tag (e.g. அட்டு: error-unknown-tag, அட்டு: error-unknown-tag, அட்டு: error-unknown-tag, கூரல்: error-unknown-tag, குஜல்: error-unknown-tag)
* 3: sense dropped: no gloss (e.g. அணி, கதிரவன், தனிக்குறில்)
* 3: sense dropped: tagged proscribed (e.g. நீர்நாய், அதுகள், இதுகள்)
* 1: form dropped: a combining mark after a space (notation fragment) (e.g. பாம்ப ின் கால் பாம்பறியும்)

## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
