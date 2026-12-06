# Build report: Dutch dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Dutch/kaikki.org-dictionary-Dutch.jsonl`, 257235436 bytes, Last-Modified Fri, 30 Oct 2026 23:04:30 GMT, fetched 2026-12-05; 146790 lines read, 133759 kept for their part of speech and language.
* Tatoeba: `https://downloads.tatoeba.org/exports/per_language` (per-language exports), dump 2026-12-05, licence CC BY 2.0 FR; 201728 sentences read, 147404 with a translation and short enough.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 34.8 s | 160.0 MB |
| convert | 18.8 s | 488.2 MB |
| link examples | 77.3 s | 567.5 MB |
| normalise | 3.7 s | 442.0 MB |
| validate entries | 5.0 s | 25.7 MB |
| build | 8.4 s | 396.1 MB |

## Counts

* Entries: 54906; forms rows: 303830; search keys: 186882; English gloss words: 35440.
* From the converter: {'records_read': 133759, 'entries': 54906, 'form_rows_added_from_form_records': 4668, 'form_records_already_in_table': 77892, 'form_records_unresolved': 14355, 'senses_bare_form_pointer': 22}

## Size

* Pack: 6956482 bytes in 64 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 535840}.
* By part (bytes): {'e': 5511961, 'i': 881724, 'NOTICE.md': 2267, 'manifest.json': 24363, 'g': 535840, 'LICENSE.txt': 327}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 54906 | 100.0% |
| `p` | 54906 | 100.0% |
| `s` | 54906 | 100.0% |
| `g` | 33289 | 60.6% |
| `fm` | 43295 | 78.9% |
| `ex` | 11490 | 20.9% |
| `ety` | 47159 | 85.9% |
| `rel` | 6017 | 11.0% |
| senses with an example | 5784 of 69892 | 8.3% |
| senses with tags | 35588 of 69892 | 50.9% |
| senses with synonyms | 13044 of 69892 | 18.7% |
| entries with any example (sense or Tatoeba) | 14021 | 25.5% |

Examples: {'pairs_read': 147404, 'pairs_blocked': 975, 'pairs_blocked_by_reason': {"the word 'tatoeba'": 224, 'too many digits': 105, "the word 'zelfmoord'": 61, "the word 'naked'": 43, "the word 'fuck'": 40, "the word 'drowned'": 28, "the phrase '\\\\b(?:zich|me|mij|je|zichzelf|mezelf|jezelf|onszelf) (?:\\\\w+ ){0,2}(?:doodschieten|doodschoot|doodgeschoten|neerschieten|neergeschoten|doodsteken|doodstak|doodgestoken|vergiftigen|vergiftigde|vergiftigd|verdrinken|verdronk|verdronken|ombrengen|omgebracht|doden|doodde|gedood|opblazen|opgeblazen)\\\\b'": 27, "the word 'seks'": 27, "the word 'shit'": 23, "the word 'sexy'": 18, "the word 'breasts'": 15, "the word 'virgin'": 14, "the word 'ass'": 13, "the word 'bitch'": 13, "the word 'condoom'": 12, "the word 'klootzak'": 12, "the word 'fucking'": 11, "the word 'dick'": 11, "the word 'sex'": 11, "the word 'penis'": 10, "the word 'klote'": 10, "the word 'nude'": 8, "the word 'seksueel'": 7, "the word 'bastard'": 7, "the word 'condooms'": 7}, 'pairs_in_length_range': 138379, 'pairs_linked_to_an_entry': 121092, 'links_dropped_translation_does_not_say_the_gloss': 393523, 'entries': 54906, 'entries_sensitive_without_tatoeba': 253, 'entries_with_tatoeba_examples': 11490, 'entries_with_a_wiktionary_sense_example': 4429, 'entries_with_any_example': 14021, 'share_entries_with_any_example': 0.2554, 'entries_by_number_of_tatoeba_examples': {'1': 3739, '2': 1720, '3': 6031}}

Links to words the pack lacks, dropped: 15354.

## Skipped by the converter, by reason

* 14355: form not kept: its base word is not an entry (e.g. pies -> pis, google -> googlen, google -> googlen, google -> googlen, google -> googlen)
* 6026: form dropped: not in the language's script (e.g. -, -, -, -, -)
* 4714: sense dropped: tagged archaic (e.g. name, te, port, last, blood)
* 3553: record dropped: no usable sense (e.g. raven, name, en, te, dies)
* 2078: sense dropped: tagged obsolete (e.g. raven, name, en, dies, dies)
* 662: sense dropped: tagged derogatory (e.g. nicht, johnny's en marina's, bal, woke, nazi)
* 577: form dropped: the source marked it with an error- tag (e.g. hen, -, hen, -, hun)
* 437: form not kept: its sense is tagged abbreviation (filters.drop_form_tags) (e.g. o -> onzijdig, bio -> biologie, DNA -> desoxyribonucleïnezuur, lama -> laat maar, OK -> operatiekamer)
* 398: sense dropped: tagged rare (e.g. citrus, polyglot, hazel, gram, gram)
* 343: sense dropped: tagged dialectal (e.g. en, beer, is, toe, toe)
* 216: sense dropped: tagged vulgar (e.g. mars, fuck, pot, pis, pis)
* 105: example dropped: a blocked word, link or number (e.g. shit, shit, shit, mijn, lekker)
* 100: sense dropped: tagged brabant (e.g. deem, wilde, eigen, doen, zagen)
* 91: sense dropped: tagged nonstandard (e.g. amber, k, m, t, das)
* 68: sense dropped: tagged misspelling (e.g. SMS, he, he, nix, tog)
* 60: sense dropped: tagged offensive (e.g. boy, zak, blond, homo, neger)
* 59: sense dropped: tagged proscribed (e.g. hun, sex, PIN, proeven, als)
* 39: sense dropped: tagged regional (e.g. hit, moi, moi, tuin, piel)
* 11: sense dropped: no gloss (e.g. management, pats, kiekje, kluts, repen)
* 7: sense dropped: tagged limburg (e.g. schwul, extra, aan, afwachten, miljaar)
* 5: sense dropped: tagged twente (e.g. otto, kats, de paling inpakken, heanig, heanig)
* 4: sense dropped: tagged the-hague (e.g. zalf, pleur, kniftig, pretpaal)
* 3: sense dropped: tagged brabantian (e.g. boejemer, metteko, metteko)
* 2: sense dropped: tagged limburgish (e.g. sleeptoon, stoottoon)
* 1: sense dropped: tagged slur (e.g. blauwe)
* 1: sense dropped: tagged groningen (e.g. appelhof)
* 1: sense dropped: tagged impolite (e.g. zoek het uit)

## Not covered by the engines

* No IPA engine configured: no entry has `ipa`.

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
