# Build report: Greek (Modern) dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Greek/kaikki.org-dictionary-Greek.jsonl`, 221294549 bytes, Last-Modified Fri, 30 Oct 2026 23:26:03 GMT, fetched 2026-12-04; 85425 lines read, 81454 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 43232 sentences read, 30707 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 28.7 s | 99.4 MB |
| convert | 12.1 s | 543.2 MB |
| link examples | 13.1 s | 524.9 MB |
| normalise | 4.5 s | 511.1 MB |
| validate entries | 2.5 s | 23.5 MB |
| build | 8.1 s | 445.3 MB |

## Counts

* Entries: 26647; forms rows: 425690; search keys: 237285; English gloss words: 26178.
* From the converter: {'records_read': 81454, 'entries': 26647, 'form_rows_added_from_form_records': 2571, 'form_records_already_in_table': 59597, 'form_records_unresolved': 6134}

## Size

* Pack: 5626099 bytes in 37 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 283628}.
* By part (bytes): {'e': 4379603, 'i': 919091, 'NOTICE.md': 2392, 'manifest.json': 41049, 'g': 283628, 'LICENSE.txt': 336}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 26647 | 100.0% |
| `p` | 26647 | 100.0% |
| `s` | 26647 | 100.0% |
| `g` | 20871 | 78.3% |
| `ipa` | 26510 | 99.5% |
| `ph` | 26510 | 99.5% |
| `fm` | 23705 | 89.0% |
| `ex` | 3911 | 14.7% |
| `ety` | 13130 | 49.3% |
| `rel` | 5648 | 21.2% |
| senses with an example | 4231 of 38249 | 11.1% |
| senses with tags | 13719 of 38249 | 35.9% |
| senses with synonyms | 6049 of 38249 | 15.8% |
| entries with any example (sense or Tatoeba) | 6068 | 22.8% |

Examples: {'pairs_read': 30707, 'pairs_blocked': 100, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 15, 'too many digits': 13, "the phrase '\\\\bθελω (?:\\\\w+ ){0,2}(?:να πεθανω|να πεθανει|να πεθανεις)\\\\b'": 8, "the word 'μαλακιες'": 4, "the word 'αυτοκτονησε'": 4, "the word 'σεξ'": 4, "the word 'σκατα'": 3, "the word 'πεος'": 3, "the word 'αρχιδια'": 2, "the word 'κατουρηθηκα'": 2, "the word 'αυτοκτονησει'": 2, "the word 'κατουρησε'": 2, "the word 'dick'": 2, "the word 'αυτοκτονια'": 2, "the phrase '\\\\b(hang|hangs|hanged|hanging|hung) (yourself|himself|herself|themselves|myself|ourselves)\\\\b'": 2, "the word 'σεξι'": 2, "the word 'αρχιδι'": 2, "the word 'γαμησου'": 1, "the word 'χεστηκα'": 1, "the word 'τσιγγανους'": 1, "the word 'σεξουαλικοτητας'": 1, "the word 'γαμησω'": 1, "the word 'αυτοκτονησω'": 1, "the word 'αυτοκτονησεις'": 1, "the word 'κατουρησει'": 1}, 'pairs_in_length_range': 26772, 'pairs_linked_to_an_entry': 23172, 'links_dropped_translation_does_not_say_the_gloss': 58987, 'entries': 26647, 'entries_sensitive_without_tatoeba': 189, 'entries_with_tatoeba_examples': 3911, 'entries_with_a_wiktionary_sense_example': 3126, 'entries_with_any_example': 6068, 'share_entries_with_any_example': 0.2277, 'entries_by_number_of_tatoeba_examples': {'1': 1430, '2': 610, '3': 1871}}

Links to words the pack lacks, dropped: 9478.

## Skipped by the converter, by reason

* 75596: form dropped: not in the language's script (e.g. aetós, no-table-tags, el-nM-ος-οι-1, ostó, no-table-tags)
* 6134: form not kept: its base word is not an entry (e.g. χώρα -> χωρώ, χώρα -> χωρώ, κινέζικα -> κινέζικος, πινγκ-πονγκ -> πινγκ πονγκ, μουρμουρίσει -> the aorist subjunctive of μουρμουρίζω)
* 1162: record dropped: no usable sense (e.g. οστούν, βασιλεύς, εν, όχλος, κάλιον)
* 383: sense dropped: tagged rare (e.g. αιγοβοσκός, σβύνω, τρελός, ιππότης, ότι)
* 248: sense dropped: tagged derogatory (e.g. σκύλος, ψάρι, καμήλα, όχλος, Τούρκος)
* 232: sense dropped: tagged katharevousa (e.g. οστούν, βασιλεύς, κάλιον, αλφάβητον, πατήρ)
* 179: sense dropped: tagged archaic (e.g. εν, ευ, θείον, παν, τις)
* 165: sense dropped: tagged vulgar (e.g. μαλάκας, μουνί, μουνί, να, χύσι)
* 93: example dropped: a blocked word, link or number (e.g. ε, από, τρώω, κόμμα, φύλο)
* 77: sense dropped: tagged obsolete (e.g. ιός, γαμβρός, κάθαρμα, δραχμή, τραπεζίτης)
* 70: sense dropped: tagged nonstandard (e.g. παππάς, α΄, ͵α, β΄, ͵β)
* 66: sense dropped: tagged offensive (e.g. μαλάκας, μουνί, γαμήσι, πούστης, γουρούνι)
* 45: sense dropped: tagged misspelling (e.g. γκρέϊπφρουτ, βιρύλλιο, ζιβελίνα, φιτίνη, μαστρωπός)
* 40: sense dropped: tagged polytonic (e.g. ἄλλος, ἐν, ἀνά, ἐρωμένος, τί)
* 38: sense dropped: tagged kaliarda (e.g. σκιά, φαλλού, νέρος, βαΐζω, μπλάκης)
* 35: sense dropped: tagged misconstruction (e.g. αρκτικολέξων, ξενοφοβίες, κέικς, αγυιοπαίδου, αγυιοπαίδου)
* 29: sense dropped: tagged euphemistic (e.g. μέρος, σπίτι, σβήνω, πράγμα, πουλί)
* 16: sense dropped: no gloss (e.g. μέχρι, κατηγορούμενος, οδοντιάτρων, μητρυιά, οπ)
* 8: sense dropped: tagged proscribed (e.g. βασανιστήριο, Ερυθρόδερμος, Ερυθρόδερμος, φιλμς, κοτών)
* 5: sense dropped: tagged early-modern-greek (e.g. γιάντα, γιάντα, πράματα, πράμα, ἐμπιστευτιός)
* 5: record dropped: headword not in the language's script (e.g. κώδικας QR, κώδικες QR, mlk, χωνί Büchner, χωνιά Büchner)
* 2: sense dropped: tagged impolite (e.g. γέρος, σκάω)
* 2: sense dropped: tagged pejorative (e.g. ζουμπάς, κουνέλα)
* 1: sense dropped: tagged ancient-greek (e.g. υγίεια)
* 1: sense dropped: tagged slur (e.g. αραπίνα)

## Not covered by the engines

* 137: engine error: CannotRead (e.g. κατ' εξοχήν, ͵Α, 2η, Ϟ, Ϛ, Ϡ, ϛ, Α΄, Β΄, ͵Β)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
