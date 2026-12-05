# Build report: Ancient Greek dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Ancient%20Greek/kaikki.org-dictionary-AncientGreek.jsonl`, 409139720 bytes, Last-Modified Fri, 30 Oct 2026 23:03:13 GMT, fetched 2026-12-05; 69171 lines read, 62021 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-11-28, licence CC BY 2.0 FR; 1777 sentences read, 1492 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 35.9 s | 81.3 MB |
| convert | 26.0 s | 1140.3 MB |
| link examples | 14.2 s | 1093.4 MB |
| normalise | 7.2 s | 1083.9 MB |
| validate entries | 1.9 s | 22.2 MB |
| build | 17.5 s | 1033.7 MB |

## Counts

* Entries: 16616; forms rows: 1122248; search keys: 817624; English gloss words: 17770.
* From the converter: {'records_read': 62021, 'entries': 16616, 'form_rows_added_from_form_records': 8825, 'form_records_already_in_table': 12701, 'form_records_unresolved': 27661, 'senses_bare_form_pointer': 9}

## Size

* Pack: 9684641 bytes in 42 files; largest file {'name': 'e0001.jsonl.gz', 'bytes': 551694}.
* By part (bytes): {'i': 2534716, 'e': 6836526, 'NOTICE.md': 2396, 'manifest.json': 81295, 'g': 229373, 'LICENSE.txt': 335}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 16616 | 100.0% |
| `p` | 16616 | 100.0% |
| `s` | 16616 | 100.0% |
| `g` | 3722 | 22.4% |
| `fm` | 15150 | 91.2% |
| `ex` | 495 | 3.0% |
| `ety` | 15191 | 91.4% |
| `rel` | 1883 | 11.3% |
| senses with an example | 168 of 33897 | 0.5% |
| senses with tags | 26037 of 33897 | 76.8% |
| senses with synonyms | 1484 of 33897 | 4.4% |
| entries with any example (sense or Tatoeba) | 612 | 3.7% |

Examples: {'pairs_read': 1492, 'pairs_blocked': 29, 'pairs_blocked_by_reason': {"the word 'tι'": 3, "the word 'tον'": 1, "the word 'oιδα'": 1, "the word 'tα'": 1, "the word 'oυκ'": 1, "the word 'oινοη'": 1, "the word 'tυχη'": 1, "the word 'πεισηs'": 1, "the word 'zευ'": 1, "the word 'tροιας'": 1, "the word 'nεοπτολεμος'": 1, "the word 'nηλεως'": 1, "the word 'mεγαλων'": 1, "the word 'zηνος'": 1, "the word 'tεθνασι'": 1, "the word 'oυτος'": 1, "the word 'oυδεν'": 1, "the word 'nεοις'": 1, "the word 'mωρια'": 1, "the word 'oυποτε'": 1, "the word 'nυν'": 1, "the word 'oυδενα'": 1, "the word 'tοιουτους'": 1, "the word 'tων'": 1, "the word 'oυδʼ'": 1}, 'pairs_in_length_range': 1265, 'pairs_linked_to_an_entry': 840, 'links_dropped_translation_does_not_say_the_gloss': 1070, 'entries': 16616, 'entries_sensitive_without_tatoeba': 33, 'entries_with_tatoeba_examples': 495, 'entries_with_a_wiktionary_sense_example': 136, 'entries_with_any_example': 612, 'share_entries_with_any_example': 0.0368, 'entries_by_number_of_tatoeba_examples': {'1': 287, '2': 97, '3': 111}}

Links to words the pack lacks, dropped: 20179.

## Skipped by the converter, by reason

* 106541: form dropped: not in the language's script (e.g. skŭ́los, Attic declension-3, grc-decl, Third declension, skŭ́lesĭ)
* 27661: form not kept: its base word is not an entry (e.g. κύων -> κῠ́ω, δημοκρατία -> δημοκρᾰτῐ́ᾱ, δημοκρατία -> δημοκρᾰτῐ́ᾱ, φῶς -> φᾰ́ος, ὑποκρίσει -> ῠ̔πόκρῐσῐς)
* 39: record dropped: no usable sense (e.g. ἀλέκτωρ, πανοῦργος, λοπαδο­τεμαχο­σελαχο­γαλεο­κρανιο­λειψανο­δριμυ­ποτριμματο­σιλφιο­καραβο­μελιτο­κατακεχυμενο­κιχλε­πικοσσυφο­φαττο­περιστερα­λεκτρυο­νοπτο­κεφαλλιο­κιγκλο­πελειο­λαγῳο­σιραιο­βαφητραγανοπτερύγων, οἴφω, ἀδευκής)
* 32: sense dropped: tagged euphemistic (e.g. νέος, ἀριστερός, γαμέω, ἐσθίω, εὐλογέω)
* 22: record dropped: headword not in the language's script (e.g. 𐠀𐠰𐠦𐠡𐠩, 𐠲𐠙𐠨, 𐠃, 𐠞𐠪𐠐𐠵𐠩, 𐠰𐠜)
* 14: sense dropped: tagged vulgar (e.g. οἴφω, οἴφω, κέντρον, ὄρρος, χοῖρος)
* 11: sense dropped: tagged derogatory (e.g. κύων, ἄνθρωπος, βάρβαρος, πανοῦργος, σοφιστής)
* 10: form dropped: the source marked it with an error- tag (e.g. ἐρέβεσφῐ, ἐρέβευσφῐ, αἰσχρήμων, αἰσχρῆμον, αἰσχρήμονος)
* 6: sense dropped: tagged reconstruction (e.g. ϝαῦ, φυλακέω, λῆθος, -ϳων, σάμβατον)
* 5: sense dropped: tagged no-gloss (e.g. μέση, μέσον, αἴρω, συσσίτιον, θεωρέειν)
* 4: sense dropped: tagged nonce-word (e.g. λοπαδο­τεμαχο­σελαχο­γαλεο­κρανιο­λειψανο­δριμυ­ποτριμματο­σιλφιο­καραβο­μελιτο­κατακεχυμενο­κιχλε­πικοσσυφο­φαττο­περιστερα­λεκτρυο­νοπτο­κεφαλλιο­κιγκλο­πελειο­λαγῳο­σιραιο­βαφητραγανοπτερύγων, κυμινοπριστοκαρδαμογλύφος, ἀποκολοκύντωσις, ὀρθροφοιτοσυκοφαντοδικοταλαίπωρος)
* 4: example dropped: a blocked word, link or number (e.g. ἴσος, γλεῦκος, ἀπολογητικῶς, πομφός)
* 4: sense dropped: tagged empty-gloss (e.g. ἀδευκής, ἀνεκλητέω, κιλάριος, Δήλια)
* 3: gloss holds unparsed markup (e.g. ἐπίγνωσις, πρόειμι, ἐκβήσεσθαι)
* 2: sense dropped: tagged archaic (e.g. ἐπιδορπίς, ϙόρος)
* 1: sense tag removed: an error- tag (e.g. κοινών: error-unknown-tag)
* 1: sense dropped: tagged obsolete (e.g. κάτα)
* 1: sense dropped: tagged offensive (e.g. λαικάζω)
* 1: sense dropped: tagged proscribed (e.g. ἀπιστεύω)
* 1: form not kept: its sense is tagged hypercorrect (filters.drop_form_tags) (e.g. διϋλίζω -> διυλίζω)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
