# Dictionary: queue and status

Source of truth: this wiki page. **Final status (2026-12-06): the dictionary sessions finished and are archived. 66 packs are live on `decks-live` under `dictionaries/` (counted from `dictionaries/index.json`); every pack row below that was queued or in an open pull request has merged.** Status table of the dictionary packs for every language of `assets/languages.yaml` beyond the first list (architect session 'Dictionaries: other languages', started 2026-12-04). First-list packs (Spanish, Bengali, Hindustani, Marathi, Telugu, Kannada, Assamese, Gujarati, Chinese, Japanese, French) were built by the other dictionary session and have their own pages, `Dictionary-Lang-<code>`. Rules: [Plan-Dictionary](Plan-Dictionary) (owner orders of 2026-12-04: headword in the first script, every sourced script on the entry, English glosses, no native review, status 'Sourced: Wiktionary / Tatoeba'); recipe: [Dictionary-New-Language](Dictionary-New-Language).

Extract size is the kaikki.org JSONL `Content-Length` on 2026-12-04 (file names drop spaces: `kaikki.org-dictionary-AncientGreek.jsonl`). A 404 means no page at that name, not that none exists elsewhere. Script taken is the first script of the language's entry in `assets/languages.yaml`. Greek decks' three stages share one kaikki Ancient Greek extract.

States: queued, building, PR open, merged, skipped (with the reason).

| Language | Kaikki name | Extract | Script taken | State | Reason / note |
|---|---|---|---|---|---|
| **Second list** | | | | | |
| Tamil (`ta`) | Tamil | 89.4 MB | tamil | merged (#1880, #1881, #1912); block-list rebuild #1950 merged (audit hits 2 → 0) | 9,720 entries |
| Malayalam (`ml`) | Malayalam | 23.9 MB | malayalam | merged in integration PR #1930 | 9,728 entries, IPA 100% |
| Santali (`sat`) | Santali | 1.7 MB | ol_chiki | merged in integration PR #1930 | 852 entries; minimal block list |
| Korean (`ko`) | Korean | 207.6 MB | hangul | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 9 → 0) | 30,988 entries, codepoint-nfc collation |
| Swahili (`sw`) | Swahili | 86.5 MB | latin | rebuilt 2026-12-05, PRs #1890/#1891 merged | 10,654 entries, IPA 99.8%; see Dictionary-Lang-sw. Owned by the first-list session (removed from #1953/#1954) |
| Italian (`it`) | Italian | 779.4 MB | latin | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 73 → 0) | 140,434 entries |
| German (`de`) | German | 1095.3 MB | latin | merged (#1895, #1896); block-list rebuild #1950 merged (audit hits 70 → 0) | 81,714 entries |
| Russian (`ru`) | Russian | 948.5 MB | cyrillic | rebuilt 2026-12-05, PRs #1897/#1898 merged | 51,542 entries, IPA 99.97% (stress-marked input); see Dictionary-Lang-ru. Owned by the first-list session (removed from #1953/#1954) |
| Greek (Modern) (`el`) | Greek | 221.3 MB | greek | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 25 → 0) | 26,647 entries |
| Polish (`pl`) | Polish | 897.5 MB | latin | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 49 → 0) | 69,497 entries |
| Classical Sanskrit (`sa`) | Sanskrit | 148.0 MB | devanagari | merged in integration PR #1930 | 10,255 entries; Devanagari only |
| **Third list and other modern languages** | | | | | |
| Indonesian (`id`) | Indonesian | 70.0 MB | latin | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 10 → 0) | 30,883 entries, no IPA |
| Persian (`fa`) | Persian | 95.8 MB | perso_arabic | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 12 → 0) | 13,493 entries, no IPA |
| Pashto (`ps`) | Pashto | 4.4 MB | perso_arabic | merged in integration PR #1930 | 1,359 entries (sparse) |
| Dutch (`nl`) | Dutch | 257.2 MB | latin | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 70 → 0) | 54,906 entries |
| Ukrainian (`uk`) | Ukrainian | 322.8 MB | cyrillic | merged in integration PR #1930; block-list rebuild #1950 merged (audit hits 11 → 0) | 25,684 entries |
| Afrikaans (`af`) | Afrikaans | 13.8 MB | latin | merged in integration PR #1930 | 5,169 entries |
| Nepali (`ne`) | Nepali | 18.4 MB | devanagari | merged in integration PR #1930 | 1,753 entries; pronoun table defect noted |
| Arabic (`ar`) | Arabic | 868.1 MB | arabic | merged in integration 2 #1932 | 21,246 entries |
| Portuguese (`pt`) | Portuguese | 610.1 MB | latin | merged 2026-12-05/06 (live on decks-live); block-list rebuild #1950 merged (audit hits 66 → 0) | 67,151 entries; used for the Portuguese A1 thin wave 1 (2026-12-11, decks-live #2019, [Deck-Work-Queue-PT](Deck-Work-Queue-PT.md)): lemmas and glosses, with sense categories and Brazilian IPA from the kaikki dump and Tatoeba token counts for ranking |
| Odia (`or`) | Odia | 4.6 MB | odia | merged 2026-12-05/06 (live on decks-live) | 1,960 entries |
| Punjabi (`pa`) | Punjabi | 38.1 MB | gurmukhi | merged 2026-12-05/06 (live on decks-live) | 5,303 entries |
| Sindhi (`sd`) | Sindhi | 4.5 MB | perso_arabic | merged 2026-12-05/06 (live on decks-live) | 1,183 entries |
| Kashmiri (`ks`) | Kashmiri | 4.7 MB | perso_arabic | merged 2026-12-05/06 (live on decks-live) | 1,487 entries; Devanagari forms carried |
| Konkani (`kok`) | Konkani | 3.0 MB | devanagari | merged 2026-12-05/06 (live on decks-live) | 1,135 entries; Kannada forms carried |
| Manipuri (`mni`) | Manipuri | 1.0 MB | meitei_mayek (entry reordered, #1992) | unblocked 2026-12-12 (owner: Meitei Mayek first); pack not yet built, see [Deck-Work-Queue-MNI](Deck-Work-Queue-MNI.md) | Bengali 0 entries; Meitei Mayek would give 611 |
| Mizo (`lus`) | Mizo | 0.8 MB | latin | merged 2026-12-05/06 (live on decks-live) | 742 entries; its Wiktionary entries also fed 13 word units in the decks (see [Deck-Work-Queue-LUS](Deck-Work-Queue-LUS.md)) |
| Magahi (`mag`) | Magahi | 1.2 MB | devanagari | merged 2026-12-05/06 (live on decks-live) | 803/821 records are Kaithi, not a listed script (owner decision: Kaithi headwords); extract is 805 Kaithi, 18 Devanagari |
| Catalan (`ca`) | Catalan | 247.2 MB | latin | merged 2026-12-05/06 (live on decks-live); block-list rebuild #1950 merged (audit hits 5 → 0) | 31,590 entries; used for the Catalan A1 thin wave 1 (2026-12-11, decks-live #2022, [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md)): lemmas, glosses, gender and Central IPA from the kaikki dump |
| Swedish (`sv`) | Swedish | 360.0 MB | latin | merged in integration 2 #1932 | 55,195 entries; used for the Swedish A1 thin wave 1 (2026-12-12, decks-live #2032, [Deck-Work-Queue-SV](Deck-Work-Queue-SV.md)): lemmas, glosses, gender, forms and IPA from the kaikki dump |
| Norwegian (Bokmål) (`nb`) | Norwegian Bokmål | 93.4 MB | latin | merged in integration 2 #1932 | 21,745 entries; used for the Norwegian Bokmål A1 thin wave 1 (2026-12-12, decks-live #2034, [Deck-Work-Queue-NB](Deck-Work-Queue-NB.md)): lemmas, glosses, gender, forms and IPA from the kaikki dump |
| Yiddish (`yi`) | Yiddish | 30.4 MB | hebrew | merged in integration 2 #1932 | 8,860 entries. Used for the Yiddish A1 thin wave 1 (2026-12-11, decks-live #2027, [Deck-Work-Queue-YI](Deck-Work-Queue-YI.md)): the kaikki dump itself supplied lemmas, head lines, romanisation and IPA |
| Serbo-Croatian (`hbs`) | Serbo-Croatian | see note | latin | merged 2026-12-05/06 (live on decks-live) | 27,842 Latin headwords with sourced Cyrillic forms; Latin-first, Tatoeba via srp. Used for the Serbo-Croatian A1 thin wave 1 (2026-12-11, decks-live #2025, [Deck-Work-Queue-HBS](Deck-Work-Queue-HBS.md)): the kaikki dump supplied senses, forms, Cyrillic spellings and IPA. Correction (2026-12-06): a kaikki extract exists (file names drop the hyphen), so this is no longer a probe miss |
| Hebrew (`he`) | Hebrew | 60.2 MB | hebrew | merged in integration 2 #1932 | 11,757 entries. Used for the Hebrew A1 thin wave 1 (2026-12-12, decks-live #2037, [Deck-Work-Queue-HE](Deck-Work-Queue-HE.md)): the kaikki dump itself supplied lemmas, pointed spelling, romanisation, forms and Modern Israeli IPA |
| Finnish (`fi`) | Finnish | 4657.0 MB | latin | merged 2026-12-05/06 (live on decks-live) | 162,043 entries; 2.93M index rows, 31.8 MB (95%→79% of the 40 MiB budget). Owner decision (2026-12-06, orchestrator): ship as is; lookup coverage of common case forms outranks size. Caps applied: max_forms_by_pos {noun 21, adj 21, verb 52, pron 40, det 30}; possessive and periphrastic rows dropped; no further cap. Needs ~4 GB to build. Used for the Finnish A1 thin wave 1 (2026-12-12, decks-live #2033, [Deck-Work-Queue-FI](Deck-Work-Queue-FI.md)): the deck words were read from the kaikki.org dump, not the pack |
| Hungarian (`hu`) | Hungarian | 590.5 MB | latin | merged 2026-12-05/06 (live on decks-live) | 29,503 entries (the 35,155-entry build was held for gloss_form_of, tool PR 2: 16% form-only entries); branches dict/hu-*. Used for the Hungarian A1 thin wave 1 (2026-12-11, decks-live #2020, [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md)): the pack has no forms or categories, so the kaikki dump supplied the sense categories, declension and conjugation tables and IPA, with Tatoeba token counts for ranking |
| Turkish (`tr`) | Turkish | 462.9 MB | latin | merged in integration 2 #1932 | 21,967 entries; used for the Turkish A1 thin wave 1 (2026-12-12, decks-live #2035, [Deck-Work-Queue-TR](Deck-Work-Queue-TR.md)): the pack has no categories, so the kaikki dump supplied glosses, IPA and declension and conjugation tables, with Tatoeba token counts for ranking |
| Basque (`eu`) | Basque | 61.6 MB | latin | merged in integration 2 #1932 | 4,694 entries; used for the Basque A1 thin wave 1 (2026-12-12, decks-live #2030, [Deck-Work-Queue-EU](Deck-Work-Queue-EU.md)): the deck words were read from the kaikki.org dump, not the pack |
| Irish (`ga`) | Irish | 112.2 MB | latin | merged in integration 2 #1932 | 19,988 entries; the same Wiktionary dump fed the 739 A1 word cards (see [Deck-Work-Queue-GA](Deck-Work-Queue-GA.md)) |
| Cantonese (`yue`) | Cantonese | 9.5 MB | han_traditional | merged 2026-12-05/06 (live on decks-live) | 8,205 entries; Traditional headwords, Simplified as sourced forms. Earlier build: 1 entry, blocked on tool PR 2 (keep_sense_tags): kaikki Cantonese page nearly empty; the Chinese dump has ~10k Cantonese entries Used for the Cantonese A1 thin wave 1 (2026-12-12, decks-live #2029, [Deck-Work-Queue-YUE](Deck-Work-Queue-YUE.md)): the pack ships no pronunciation, so readings came from the kaikki Chinese dump. |
| Thai (`th`) | Thai | 51.1 MB | thai | merged in integration 2 #1932 | 17,110 entries; no Tatoeba (no word spaces) Used for the Thai A1 thin wave 1 (2026-12-12, decks-live #2031, [Deck-Work-Queue-TH](Deck-Work-Queue-TH.md)): the pack ships no pronunciation, so Paiboon readings and IPA came from the raw kaikki Thai dump. |
| Vietnamese (`vi`) | Vietnamese | 83.4 MB | latin | merged 2026-12-05/06 (live on decks-live) | 28,596 entries, Latin only; Nôm build restorable at dict/vi-pack-withscript. Used for the Vietnamese A1 thin wave 1 (2026-12-11, decks-live #2023, [Deck-Work-Queue-VI](Deck-Work-Queue-VI.md)): the pack carries no IPA or categories, so the full kaikki dump supplied the Hà Nội IPA and classifiers, with Tatoeba `vie` token counts as a check |
| Filipino (`fil`) | Tagalog | 153.4 MB | latin | merged 2026-12-05/06 (live on decks-live) | 25,956 entries, Latin only; Baybayin build at dict/fil-pack-withscript. Used for the Filipino A1 thin wave 1 (2026-12-11, decks-live #2024, [Deck-Work-Queue-FIL](Deck-Work-Queue-FIL.md)): the pack carries no IPA, so the full kaikki dump supplied the Standard Tagalog IPA, aspect forms and roots |
| Malay (`ms`) | Malay | 28.9 MB | latin | merged 2026-12-05/06 (live on decks-live) | 10,129 entries, Latin only; Jawi build at dict/ms-pack-withscript. Used for the Malay A1 thin wave 1 (2026-12-11, decks-live #2026, [Deck-Work-Queue-MS](Deck-Work-Queue-MS.md)): the pack has no categories or forms, so the kaikki dump supplied the senses, forms, etymology and IPA, with Tatoeba token counts for ranking |
| Hausa (`ha`) | Hausa | 2.9 MB | latin | merged 2026-12-05/06 (live on decks-live) | 1,686 entries. Used for the Hausa A1 thin wave 1 (2026-12-12, decks-live #2028, [Deck-Work-Queue-HA](Deck-Work-Queue-HA.md)): the kaikki dump itself supplied lemmas, head lines, tone-marked forms and IPA |
| Somali (`so`) | Somali | 1.7 MB | latin | merged 2026-12-05/06 (live on decks-live) | 966 entries. Used for the Somali A1 thin wave 1 (2026-12-12, decks-live #2039, [Deck-Work-Queue-SO](Deck-Work-Queue-SO.md)): the kaikki dump itself supplied lemmas, head lines, tone-marked forms and IPA |
| Quechua (`qu`) | Quechua | 32.0 MB | latin | merged 2026-12-05/06 (live on decks-live) | 2,231 entries. Used for the Quechua A1 thin wave 1 (2026-12-12, decks-live #2041, [Deck-Work-Queue-QU](Deck-Work-Queue-QU.md)): the pack's lemmas, glosses and verb forms supplied the 345 cards; the source mixes varieties and gives no IPA |
| Esperanto (`eo`) | Esperanto | 173.6 MB | latin | merged 2026-12-05/06 (live on decks-live) | 17,889 entries; used for the Esperanto A1 thin wave 1 (2026-12-11, decks-live #2018, [Deck-Work-Queue-EO](Deck-Work-Queue-EO.md)): lemmas, glosses and Tatoeba sentences, with IPA and basic-word categories from the kaikki dump |
| **Ancient languages (own script versus transliteration: the extract decides)** | | | | | |
| Latin (`la`) | Latin | 1250.2 MB | latin | merged 2026-12-05/06 (live on decks-live) | 32,929 entries (the 37,735-entry build was held for drop_gloss_patterns, tool PR 1: 11.5% junk entries); used for the Latin A1 thin wave 1 (2026-12-12, decks-live #2036, [Deck-Work-Queue-LA](Deck-Work-Queue-LA.md)): the pack has no IPA or head lines, so the full kaikki dump supplied the Classical IPA, principal parts, genitives and genders |
| Old English (`ang`) | Old English | 140.6 MB | latin | merged 2026-12-05/06 (live on decks-live) | 13,626 entries; used for the Old English A1 thin wave 1 (2026-12-12, decks-live #2043, [Deck-Work-Queue-ANG](Deck-Work-Queue-ANG.md)): the pack carries no IPA or head lines, so the full kaikki dump (140 MB) supplied senses, genitives, verb classes, past forms and IPA |
| Middle English (`enm`) | Middle English | 72.2 MB | latin | merged 2026-12-05/06 (live on decks-live) | 8,695 entries; used for the Middle English A1 thin wave 1 (2026-12-12, decks-live #2045, [Deck-Work-Queue-ENM](Deck-Work-Queue-ENM.md)): the pack carries no IPA or head lines, so the full kaikki dump (72 MB) supplied senses, other spellings, descendants and IPA |
| Classical Greek (`grc`) | Ancient Greek | 409.1 MB | greek | merged 2026-12-05/06 (live on decks-live) | 16,616 entries; qgh/qgk not cut; used for the Classical Greek A1 thin wave 1 (2026-12-12, decks-live #2042, [Deck-Work-Queue-GRC](Deck-Work-Queue-GRC.md)): the pack has no IPA or head lines, so the full kaikki dump supplied the Classical Attic IPA, romanisation, genitives, genders and verb forms |
| Archaic Greek (`qgh`) | Ancient Greek | 409.1 MB | greek | skipped: slice of grc | ~660 entries; grc covers them. Not used for the Archaic Greek A1 thin wave 1 (2026-12-12, decks-live #2050, [Deck-Work-Queue-QGH](Deck-Work-Queue-QGH.md)), which read the kaikki.org Ancient Greek dump directly: Wiktionary has no separate Archaic lemma set, so the wave took words whose every sense is tagged Epic only |
| Koine Greek (`qgk`) | Ancient Greek | 409.1 MB | greek | skipped: slice of grc | ~504 entries; grc covers them. Not used for the Koine Greek A1 thin wave 1 (2026-12-12, decks-live #2053, [Deck-Work-Queue-QGK](Deck-Work-Queue-QGK.md)), which read the kaikki.org Ancient Greek dump directly: Wiktionary has no separate Koine lemma set, so the wave took words whose every sense is tagged Koine only |
| Pali (`pli`) | Pali | 36.8 MB | devanagari | skipped: owner decision (headword script) | Devanagari gives 96 entries (59 junk); Latin would give 2,744 |
| Aramaic (Imperial) (`arc`) | Aramaic | 4.5 MB | hebrew | merged 2026-12-05/06 (live on decks-live) | 1,874 entries; Hebrew-script Aramaic (not Imperial script). Used for the Imperial Aramaic A1 thin wave 1 (2026-12-12, decks-live #2044, [Deck-Work-Queue-ARC](Deck-Work-Queue-ARC.md)): the kaikki dump supplied lemmas, pointed spelling and romanisation; only about 1,030 of its 2,396 entries carry a romanisation |
| Ashokan Prakrit (`qap`) | Prakrit | 16.6 MB | devanagari | skipped: owner decision (headword script) | Devanagari 5 entries; Brahmi would give 1,648; Wiktionary Prakrit is not Ashokan-specific; confirmed on the Ashokan Prakrit A1 wave 1 attempt (2026-12-12, [Deck-Work-Queue-QAP](Deck-Work-Queue-QAP.md)): the `pra` lemmas are Māhārāṣṭrī and Śaurasenī, and Ashokan forms (120) appear only in etymology lines, in Brahmi |
| Mycenaean Greek (`gmy`) | Mycenaean Greek | 0.8 MB | linear_b | merged 2026-12-05/06 (live on decks-live) | 329 entries, Linear B; the pack was not used for the Mycenaean A1 thin wave 1 (2026-12-12, decks-live #2048, [Deck-Work-Queue-GMY](Deck-Work-Queue-GMY.md)), which read the kaikki.org Wiktionary dump directly (it also holds the Linear B sign entries) |
| Sumerian (`sux`) | Sumerian | 2.3 MB | cuneiform | merged 2026-12-05/06 (live on decks-live) | 792 entries, cuneiform; used for the Sumerian A1 thin wave 1 (2026-12-12, decks-live #2047, [Deck-Work-Queue-SUX](Deck-Work-Queue-SUX.md)): the pack carries no IPA, so the full kaikki dump (2.3 MB) supplied senses, transliterations, Wiktionary's phonemic transcription and the other entries of each sign |
| Egyptian (`egy`) | Egyptian | 17.6 MB | egyptian_hieroglyphs | skipped: hieroglyph-only rule gives 1 entry | Latin transliteration would give 3,693 entries; the Egyptian A1 thin wave 1 (2026-12-12, decks-live #2056, [Deck-Work-Queue-EGY](Deck-Work-Queue-EGY.md)) read the kaikki dump directly: 4,264 of 5,459 entries have a headword code that converts to Unicode signs, no pack was built |
| Proto-Indo-European (`ine`) | Proto-Indo-European | see note | latin | merged 2026-12-05/06 (live on decks-live) | 1,675 entries. Correction (2026-12-06): a kaikki extract exists (file names drop the hyphen), so this is no longer a probe miss. Used for the Proto-Indo-European A1 thin wave 1 (2026-12-12, decks-live #2046, [Deck-Work-Queue-INE](Deck-Work-Queue-INE.md)): the pack's lemmas, glosses, genders and etymology lines supplied the 278 cards; no descendants are in the pack |
| Vedic Sanskrit (`vsn`) | Vedic Sanskrit | no page (404) | devanagari | skipped: sa covers it | ~244 tagged entries; sa covers them |
| **No Wiktionary extract found at the probed name (one alternate-name probe done 2026-12-04; a main-Wiktionary category is the next and last attempt)** | | | | | |
| Bodo (`brx`) | Bodo (India) | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Dogri (`doi`) | Dogri | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Maithili (`mai`) | Maithili | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Bhojpuri (`bho`) | Bhojpuri | no page (404) | devanagari | probe: no extract | no kaikki extract; 433 members of Category:Bhojpuri lemmas on en.wiktionary (about 300 in Devanagari, the rest Kaithi); no pack: the repo has no importer for raw Wiktionary wikitext, and the entries carry no readings or examples |
| Tulu (`tcy`) | Tulu | no page (404) | kannada | probe: no extract | no kaikki extract; 383 lemmas on en.wiktionary (276 Kannada-script); no pack: the repo has no importer for raw Wiktionary wikitext (2026-12-08) |
| Rajasthani (`raj`) | Rajasthani | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Chhattisgarhi (`hne`) | Chhattisgarhi | no page (404) | devanagari | probe: no extract | no kaikki extract; 16 members of Category:Chhattisgarhi lemmas on en.wiktionary (checked 2026-12-08, all read); no pack: too few entries and no raw-wikitext importer; the 13 usable words went into decks (see [Deck-Work-Queue-HNE](Deck-Work-Queue-HNE.md)) |
| Awadhi (`awa`) | Awadhi | no page (404) | devanagari | probe: no extract | no kaikki extract; 94 members of Category:Awadhi lemmas on en.wiktionary (checked 2026-12-10, 93 read); no pack: too few entries and no raw-wikitext importer; 56 usable words went into decks (see [Deck-Work-Queue-AWA](Deck-Work-Queue-AWA.md)) |
| Haryanvi (`bgc`) | Haryanvi | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05); 215 members of Category:Haryanvi lemmas on en.wiktionary (checked 2026-12-10, all read); no pack: no raw-wikitext importer; the 42 usable words went into decks (see [Deck-Work-Queue-BGC](Deck-Work-Queue-BGC.md)) |
| Kumaoni (`kfy`) | Kumaoni | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05); 11 members of Category:Kumaoni lemmas on en.wiktionary (read 2026-12-11), too few for a pack; 9 usable words went into decks (see [Deck-Work-Queue-KFY](Deck-Work-Queue-KFY.md)) |
| Garhwali (`gbm`) | Garhwali | no page (404) | devanagari | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05); only 54 lemmas in Category:Garhwali lemmas on en.wiktionary (2026-12-11): too few for a pack; 42 usable words went into decks (see [Deck-Work-Queue-GBM](Deck-Work-Queue-GBM.md)) |
| Khasi (`kha`) | Khasi | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05); 212 lemmas in Category:Khasi lemmas on en.wiktionary (2026-12-11): too few and too thin for a pack; 102 usable words went into decks (see [Deck-Work-Queue-KHA](Deck-Work-Queue-KHA.md)) |
| Goan Konkani (`gom`) | Konkani | 3.0 MB | latin | skipped: kok has its pack | 4 Latin entries; kok (Konkani) has its pack; thin A1 re-checked 2026-12-11, nothing sourceable (see [Deck-Work-Queue-KOK](Deck-Work-Queue-KOK.md)) |
| Toki Pona (`tok`) | Toki Pona | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Lojban (`jbo`) | Lojban | no page (404) | latin | probe: no extract | no kaikki extract; 2,260 (count as probed). Used for the Lojban A1 thin wave 1 (2026-12-12, decks-live #2040, [Deck-Work-Queue-JBO](Deck-Work-Queue-JBO.md)) without a pack: the lemmas live in Wiktionary's `Appendix:Lojban/` namespace, read page by page (raw wikitext) |
| Interslavic (`isv`) | Interslavic | no page (404) | latin | probe: no extract | no kaikki extract; 70 (count as probed) |
| Indian Sign Language (`ins`) | Indian Sign Language | no dump name | - | probe: no extract | |
| American Sign Language (`ase`) | American Sign Language | no dump name | - | probe: no extract | |
| Klingon (`tlh`) | Klingon | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Sindarin (`sjn`) | Sindarin | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Quenya (`qya`) | Quenya | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| Dothraki (`qdo`) | Dothraki | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| High Valyrian (`qhv`) | High Valyrian | no page (404) | latin | probe: no extract | no kaikki extract (kaikki index of 473 languages, 2026-12-05) |
| IPA (`ipa`) | IPA | no page (404) | ipa | probe: no extract | |
| English Braille (`qbe`) | English Braille | no page (404) | braille | probe: no extract | |
| Morse Code (`qmo`) | Morse Code | no page (404) | morse | probe: no extract | |

Not applicable: IPA, English Braille and Morse Code (notations), Indian and American Sign Language (no dump). English, the glossing language, was left out here too; the owner asked for its pack on 2027-01-01 (see "English pack" below).


## Restore points (2026-12-05)

Vietnamese, Malay and Filipino were rebuilt Latin-only (their language entries list only Latin). The earlier builds with sourced Chữ Nôm, Jawi and Baybayin spellings are kept: pack branches `dict/vi-pack-withscript` (7c6227df7), `dict/ms-pack-withscript` (f2df3cb4c), `dict/fil-pack-withscript` (6eed70039); config history on `dict/{vi,ms,fil}-config` (parents of the Latin-only heads 8a4ab70f2, 28ca7a7f2, 123230881). Restore by adding the script to the language's `scripts` in assets/languages.yaml and re-adding `filters.script_forms`.

## Owner decisions open

- Headword script: Manipuri (Bengali listed first, extract is Meitei Mayek), Magahi (Devanagari listed, extract is Kaithi), Pali (Devanagari listed, Wiktionary is Latin), Ashokan Prakrit (Devanagari listed, Brahmi has the data), Egyptian (hieroglyphs listed, Wiktionary uses transliteration).
- Native review wanted for block lists written from the agents' own knowledge: Odia, Sindhi, Somali, Mizo, Quechua, Hausa, Santali, Konkani, Kashmiri, Punjabi collation.

## Session 2026-12-05/06

- **Merged:** integration PR 1 #1930 (19 languages); integration 2 #1932 (ar, sv, nb, yi, he, tr, eu, ga, th); index workflow #1933.
- **Pali (`pli`, no pack):** the Pali A1 thin wave 1 (2026-12-12, decks-live #2051, [Deck-Work-Queue-PLI](Deck-Work-Queue-PLI.md)) used the kaikki Wiktionary Pali dump directly: 10,706 rows, of which 1,410 Devanagari pages are "script form of" a Latin IAST lemma that carries the sense. A Devanagari-first Pali pack (headword Devanagari, IAST as sourced form) would hold about 1,222 resolvable entries; none was built.
- **Merged by 2026-12-06 (config first, then pack):** #1947→#1948 (vi, fil, ms, so, ha, qu, eo, lus, kok, ks, ang, enm, grc, arc, gmy, sux, mag); #1950 (block-list rebuild of nl, it, de, pt, pl, el, id, uk, fa, ko, ca, ta: audit hits 70, 73, 70, 66, 49, 25, 10, 11, 12, 9, 5, 2 → 0); #1953→#1954 (la 32,929 entries, hu 29,503); #1957→#1958 (hbs 27,842, ine 1,675, fi 162,043); #1961→#1962 (yue 8,205).
- **Finnish:** 2.93M index rows, 31.8 MB (95%→79% of the 40 MiB budget). Shipped as is (owner decision 2026-12-06, orchestrator); caps applied as in its row; needs ~4 GB to build.
- **Ru and sw:** owned by the first-list session and removed from #1953/#1954.
- **Held or skipped, without a table row:** Nynorsk (not in `assets/languages.yaml`). The other held and skipped languages carry their reasons in their rows.
- **Corrections:** Serbo-Croatian (hbs) and Proto-Indo-European (ine) do have kaikki extracts. The earlier 404 was the hyphenated file name; kaikki file names drop hyphens and spaces. Both are built (hbs Latin-first, Tatoeba via srp).
- **Final (2026-12-06):** all of the above merged; tool pull requests 1 to 13 are merged (#1960 and #1963 were the last; the opt-in filters `etymology_sub`, `synonyms_script_only`, `script_form_drop` and `form_drop_rows` are in [Dictionary-Pack-Format](Dictionary-Pack-Format)). The NOTICE pronunciation line is now written only when a pack ships `ipa`, `ph` or `rd`, so about 44 packs will show a NOTICE difference on their next rebuild; none is rebuilt for that alone. Finnish ships with no cap beyond `max_forms_by_pos` (noun 21, adj 21, verb 52, pron 40, det 30) (owner decision, 2026-12-06: lookup coverage over size).
- **Known residuals, not blocking:** Japanese and Chinese packs: about 6 Cantonese or Wu glosses, about 10 inline "(archaic)" glosses, about 9 Japanese senses the label drop missed, 35 placeholder examples (counts approximate). Not yet done app-side: the search fold mirroring the builder (kana_fold, fold_map, drop_chars, ignore_star), the `char` part-of-speech label, Urdu and Persian letter sets for the alphabet rail, and the "More about this word" link.
- **Tool gaps open at the time of writing (the first-list session owned the tools; some are closed by the tool pull requests above):** Jyutping in etymology text and syn lists; per-entry hf removal and script_forms rejecting U+2FF0–2FFF; 積 reaching 仄, 則 and 唧 via forms.


## Session 2026-12-16 (owner: "double check if dictionary is available everywhere ... where thin, check for alternative open sources")

Audit: 66 packs, 34 languages without one. Two sources added by tool PRs #2115 and #2121 (Wiktionary translation tables `x`, Wikidata lexemes `d`; see [Dictionary-Pack-Format](Dictionary-Pack-Format)); the raw wiktextract dump (kaikki `raw-wiktextract-data.jsonl.gz`) also gave languages with no per-language extract. Pack PRs: #2116 (thin) and #2117 (new).

| Pack | Before | After | Note |
|---|---|---|---|
| kn | 2,298 | 3,599 | the kaikki Kannada extract itself has only 2,747 records |
| ne | 1,753 | 2,862 | |
| or | 1,960 | 2,646 | |
| sd | 1,183 | 1,622 | |
| ks | 1,487 | 1,765 | |
| kok | 1,135 | 1,226 | |
| sat | 852 | 881 | |
| ps | 1,359 | 4,398 | |
| ha | 1,686 | 1,963 | |
| so | 966 | 1,456 | |
| qu | 2,231 | 2,894 | |
| lus | 742 | 868 | |
| mag | 17 | 17 | Kaithi headwords, not a listed script |
| arc | 1,874 | 2,068 | |
| gmy | 329 | 333 | |
| sux | 792 | 8,134 | 7,305 Wikidata lexemes (cuneiform, Latin transliteration in `rd`) |
| New: mai 155, awa 100, bgc 224, brx 66, doi 41, gbm 57, bho 462 (translation tables only), kha 232, tcy 296, mni 620 (Meitei Mayek), tok 168 (Wikidata), egy 8,297 (Wikidata, hieroglyph lemmas) | | | no IPA engine for these |

Still without a pack: `hne` (19 + 4 records), `kfy` (15 + 4): too few. `raj`, `gom`, `isv`, `jbo`, `pli`, `qap`, `vsn`, `qgh`, `qgk`, `ine` additions: unchanged (see rows). Not applicable: ipa, qbe, qmo, ins, ase (en has had a pack since 2027-01-01, below); the fictional languages dropped for licence reasons (tlh, sjn, qya, qdo, qhv).

Not used: DSAL dictionaries (Kittel's Kannada-English text there is the 1968-71 revised edition, no open licence stated); FreeDict and Apertium (hosts refused from the build environment); public-domain scans on archive.org (Indic-script OCR is not reliable enough, never guessed). Wikidata lexemes add under 300 words for the thin Indic languages (kn 29, ne 23, or 286 with few English glosses), so only sux, egy and tok use them.

Known limits of `x` entries: a translation table pairs a word with the English page's sense, so a few pairs are wrong (kn ಅಂಡಾಶಯ glossed "scrotum"); parts of speech follow the English entry; they have no forms. Native review would help for kn, ne, ps, or.

## English pack (2027-01-01, rebuilt 2027-01-02, #2625)

Owner: "Add an english dictionary as well." and "The dictionary will have english meanings for now." (#2625). For learners of English, who use the app in Hindi or Bengali. No meanings in other languages (#2626, #2627). Config `tools/dictionary_langs/en.yaml`; how it differs from the other packs is in [Dictionary-Pack-Format](Dictionary-Pack-Format), "A monolingual config, and a word list".

| Measure | Value |
|---|---|
| Version | `2026-10-30-2` (`pack.revision`); a phone that has the first pack, `2026-10-30`, is offered it |
| Entries | 36,510 (77,060 form rows, 71,892 search keys) |
| Download | 9,511,155 bytes in 43 files |
| Words | Records of the 38,000 highest ranked words of two lists taken together, [FrequencyWords](https://github.com/hermitdave/FrequencyWords) (film and television subtitles, CC BY-SA 4.0) and the English [Google Books Ngram](https://storage.googleapis.com/books/ngrams/books/datasetsv3.html) 1-grams of 2000 to 2019 (CC BY 3.0), and of the words named in `sources.frequency.also` (contractions and everyday words); inflected forms fold into their base word ([Plan-Dictionary](Plan-Dictionary), "Which words go in") |
| Meanings | English Wiktionary through kaikki.org, dump of 2026-10-30 (3.4 GB) |
| Sentences | Tatoeba, dump of 2027-01-02, by self-declared native speakers only; 22,437 entries have some; 26,525 (73%) have a sentence or a usage example |
| Pronunciation | none: the app has no English engine, and Wiktionary's is not read |

**Left out:** proper nouns (the month names are kept), multi-word entries, senses tagged archaic, obsolete, rare, offensive, derogatory, pejorative, vulgar, slur, nonstandard, poetic or dialectal, the sexuality topic, names of other alphabets' letters, and a few slur and obscenity headwords whole.

**Against the first pack** (the word list was replaced, [Plan-Dictionary](Plan-Dictionary)): 23,289 of its 25,426 headwords are kept (92%) and 2,217 are new; of its 36,356 entries 33,696 are kept. Lost are mostly newer and specialist words (desalination, supercomputer, Pleistocene, mariachi), with some everyday ones (hijab, typo, screenshot, whiteboard, ukulele); gained are words of speech and stories (scrawny, larder, grown-up, mother-in-law, a.m.). Of 1,450 everyday words checked, one cannot be looked up (seatbelt, which Wiktionary files as two words); in the first pack 25 could not (aubergine, chopstick, lentil, stapler, t-shirt and wifi among them).

**Checks:** the pipeline's entry and pack gates, 0 errors, 11 test searches answered; `--audit-blocklist`: 0 example sentences hit the block lists. A random sample of 50 entries is in the pack's `SPOTCHECK.md`; no native speaker has reviewed it.

**Lookups** (`python3 tools/dictionary_pack.py dictionaries/en <query>`, first result or two): water → water (noun, verb); went → go; children → child; mice → mice (verb), mouse; better → better (noun, verb; good and well follow); January → January; colour → colour, color; teeth → teeth, tooth; happiest → happy; knives → knife; tv → television.

**Known noise, from the sources:** a few dialect senses tagged only with a place ("tak: to take, Durham"); rare uses listed first ("teeth" as a noun before "tooth"; "Rules", the football code, before "rule"; "ai", the sloth, before "AI"); proper-name frequency lets in some capitalised nouns. No phrasal verbs.

**Known noise, from linking:** a few sentences still reach a word through part of a number or a short form ("1990s" to the numeral "s", "'til" to "til"), and a capital after a full stop is read as a name ("I'm cold. May I..." to the month May). A noun and a verb that both reach the 12-sense cap give their sentences to the verb ("bank").

