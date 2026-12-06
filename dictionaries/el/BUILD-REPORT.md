# Build report: Greek (Modern) dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Greek/kaikki.org-dictionary-Greek.jsonl`, 221294549 bytes, Last-Modified Fri, 30 Oct 2026 23:26:03 GMT, fetched 2026-12-05; 85425 lines read, 81454 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 43256 sentences read, 30708 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 27.8 s | 98.5 MB |
| convert | 15.3 s | 541.4 MB |
| link examples | 14.3 s | 524.1 MB |
| normalise | 4.9 s | 510.0 MB |
| validate entries | 2.6 s | 23.8 MB |
| build | 8.8 s | 444.7 MB |

## Counts

* Entries: 26647; forms rows: 425417; search keys: 237063; English gloss words: 26178.
* From the converter: {'records_read': 81454, 'entries': 26647, 'form_rows_added_from_form_records': 2576, 'form_records_already_in_table': 59592, 'form_records_unresolved': 6134, 'senses_bare_form_pointer': 12}

## Size

* Pack: 5613462 bytes in 37 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 283626}.
* By part (bytes): {'e': 4370139, 'i': 918243, 'NOTICE.md': 2392, 'manifest.json': 38726, 'g': 283626, 'LICENSE.txt': 336}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 26647 | 100.0% |
| `p` | 26647 | 100.0% |
| `s` | 26647 | 100.0% |
| `g` | 20871 | 78.3% |
| `ipa` | 26510 | 99.5% |
| `ph` | 26510 | 99.5% |
| `fm` | 23698 | 88.9% |
| `ex` | 3902 | 14.6% |
| `ety` | 13130 | 49.3% |
| `rel` | 5648 | 21.2% |
| senses with an example | 4141 of 38248 | 10.8% |
| senses with tags | 13711 of 38248 | 35.8% |
| senses with synonyms | 6049 of 38248 | 15.8% |
| entries with any example (sense or Tatoeba) | 6018 | 22.6% |

Examples: {'pairs_read': 30708, 'pairs_blocked': 205, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 15, 'too many digits': 13, "the word 'tom'": 12, "the word 'tortured'": 12, "the word 'naked'": 9, "the phrase '\\\\bθελω (?:\\\\w+ ){0,2}(?:να πεθανω|να πεθανει|να πεθανεις)\\\\b'": 8, "the word 'email'": 6, "the word 'facebook'": 5, "the word 'μαλακιες'": 4, "the word 'αυτοκτονησε'": 4, "the word 'σεξ'": 4, "the word 'cd'": 3, "the word 'σκατα'": 3, "the word 'πεος'": 3, "the word 'yankev'": 3, "the word 'αρχιδια'": 2, "the word 'κατουρηθηκα'": 2, "the phrase '\\\\bpiss(?:es|ed|ing)? off\\\\b'": 2, "the word 'αυτοκτονησει'": 2, "the word 'e'": 2, "the word 'κατουρησε'": 2, "the word 'dick'": 2, "the word 'αυτοκτονια'": 2, "the word 'windows'": 2, "the phrase '\\\\b(hang|hangs|hanged|hanging|hung) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2}, 'pairs_in_length_range': 26684, 'pairs_linked_to_an_entry': 23105, 'links_dropped_translation_does_not_say_the_gloss': 58775, 'entries': 26647, 'entries_sensitive_without_tatoeba': 189, 'entries_with_tatoeba_examples': 3902, 'entries_with_a_wiktionary_sense_example': 3068, 'entries_with_any_example': 6018, 'share_entries_with_any_example': 0.2258, 'entries_by_number_of_tatoeba_examples': {'1': 1427, '2': 608, '3': 1867}}

Links to words the pack lacks, dropped: 9478.

## Skipped by the converter, by reason

* 75559: form dropped: not in the language's script (e.g. aetós, no-table-tags, el-nM-ος-οι-1, ostó, no-table-tags)
* 6134: form not kept: its base word is not an entry (e.g. χώρα -> χωρώ, χώρα -> χωρώ, κινέζικα -> κινέζικος, πινγκ-πονγκ -> πινγκ πονγκ, μουρμουρίσει -> the aorist subjunctive of μουρμουρίζω)
* 1162: record dropped: no usable sense (e.g. οστούν, βασιλεύς, εν, όχλος, κάλιον)
* 386: form dropped: the source marked it with an error- tag (e.g. in neuter gender: χρόνια, used with the preposition σε, φύομαι, φυόμουν, θα φύομαι)
* 383: sense dropped: tagged rare (e.g. αιγοβοσκός, σβύνω, τρελός, ιππότης, ότι)
* 248: sense dropped: tagged derogatory (e.g. σκύλος, ψάρι, καμήλα, όχλος, Τούρκος)
* 232: sense dropped: tagged katharevousa (e.g. οστούν, βασιλεύς, κάλιον, αλφάβητον, πατήρ)
* 228: example dropped: a blocked word, link or number (e.g. κόκαλο, δυτικός, κόσμος, είναι, γράμμα)
* 179: sense dropped: tagged archaic (e.g. εν, ευ, θείον, παν, τις)
* 165: sense dropped: tagged vulgar (e.g. μαλάκας, μουνί, μουνί, να, χύσι)
* 77: sense dropped: tagged obsolete (e.g. ιός, γαμβρός, κάθαρμα, δραχμή, τραπεζίτης)
* 70: sense dropped: tagged nonstandard (e.g. παππάς, α΄, ͵α, β΄, ͵β)
* 66: sense dropped: tagged offensive (e.g. μαλάκας, μουνί, γαμήσι, πούστης, γουρούνι)
* 45: sense dropped: tagged misspelling (e.g. γκρέϊπφρουτ, βιρύλλιο, ζιβελίνα, φιτίνη, μαστρωπός)
* 40: sense dropped: tagged polytonic (e.g. ἄλλος, ἐν, ἀνά, ἐρωμένος, τί)
* 38: sense dropped: tagged kaliarda (e.g. σκιά, φαλλού, νέρος, βαΐζω, μπλάκης)
* 35: sense dropped: tagged misconstruction (e.g. αρκτικολέξων, ξενοφοβίες, κέικς, αγυιοπαίδου, αγυιοπαίδου)
* 29: sense dropped: tagged euphemistic (e.g. μέρος, σπίτι, σβήνω, πράγμα, πουλί)
* 16: sense dropped: no gloss (e.g. μέχρι, κατηγορούμενος, οδοντιάτρων, μητρυιά, οπ)
* 15: sense tag removed: an error- tag (e.g. ακρίτης: error-lua-exec, ακρίτης: error-lua-exec, ακρίτης: error-lua-exec, γάτος: error-lua-exec, μάστορας: error-lua-exec)
* 8: sense dropped: tagged proscribed (e.g. βασανιστήριο, Ερυθρόδερμος, Ερυθρόδερμος, φιλμς, κοτών)
* 5: sense dropped: tagged early-modern-greek (e.g. γιάντα, γιάντα, πράματα, πράμα, ἐμπιστευτιός)
* 5: record dropped: headword not in the language's script (e.g. κώδικας QR, κώδικες QR, mlk, χωνί Büchner, χωνιά Büchner)
* 2: sense dropped: tagged impolite (e.g. γέρος, σκάω)
* 2: sense dropped: tagged pejorative (e.g. ζουμπάς, κουνέλα)
* 1: sense dropped: tagged ancient-greek (e.g. υγίεια)
* 1: sense dropped: tagged slur (e.g. αραπίνα)
* 1: gloss holds unparsed markup (e.g. αγουροθερίζω)

## Not covered by the engines

* 137: engine error: CannotRead (e.g. κατ' εξοχήν, ͵Α, 2η, Ϟ, Ϛ, Ϡ, ϛ, Α΄, Β΄, ͵Β)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
