# Dictionary: queue and status

Source of truth: this wiki page. Status table of the dictionary packs for every language of `assets/languages.yaml` beyond the first list (architect session 'Dictionaries: other languages', started 2026-12-04). First-list packs are tracked by the other dictionary session. Rules: [Plan-Dictionary](Plan-Dictionary) (owner orders of 2026-12-04: headword in the first script, every sourced script on the entry, English glosses, no native review, status 'Sourced: Wiktionary / Tatoeba'); recipe: [Dictionary-New-Language](Dictionary-New-Language).

Extract size is the kaikki.org JSONL `Content-Length` on 2026-12-04 (file names drop spaces: `kaikki.org-dictionary-AncientGreek.jsonl`). A 404 means no page at that name, not that none exists elsewhere. Script taken is the first script of the language's entry in `assets/languages.yaml`. Greek decks' three stages share one kaikki Ancient Greek extract.

States: queued, building, PR open, merged, skipped (with the reason).

| Language | Kaikki name | Extract | Script taken | State | Reason / note |
|---|---|---|---|---|---|
| **Second list** | | | | | |
| Tamil (`ta`) | Tamil | 89.4 MB | tamil | building | |
| Malayalam (`ml`) | Malayalam | 23.9 MB | malayalam | queued | |
| Santali (`sat`) | Santali | 1.7 MB | ol_chiki | queued | |
| Korean (`ko`) | Korean | 207.6 MB | hangul | queued | |
| Swahili (`sw`) | Swahili | 86.5 MB | latin | queued | |
| Italian (`it`) | Italian | 779.4 MB | latin | queued | |
| German (`de`) | German | 1095.3 MB | latin | queued | |
| Russian (`ru`) | Russian | 948.5 MB | cyrillic | queued | |
| Greek (Modern) (`el`) | Greek | 221.3 MB | greek | queued | |
| Polish (`pl`) | Polish | 897.5 MB | latin | queued | |
| Classical Sanskrit (`sa`) | Sanskrit | 148.0 MB | devanagari | queued | |
| **Third list and other modern languages** | | | | | |
| Indonesian (`id`) | Indonesian | 70.0 MB | latin | queued | |
| Persian (`fa`) | Persian | 95.8 MB | perso_arabic | queued | |
| Pashto (`ps`) | Pashto | 4.4 MB | perso_arabic | queued | |
| Dutch (`nl`) | Dutch | 257.2 MB | latin | queued | |
| Ukrainian (`uk`) | Ukrainian | 322.8 MB | cyrillic | queued | |
| Afrikaans (`af`) | Afrikaans | 13.8 MB | latin | queued | |
| Nepali (`ne`) | Nepali | 18.4 MB | devanagari | queued | |
| Arabic (`ar`) | Arabic | 868.1 MB | arabic | queued | |
| Portuguese (`pt`) | Portuguese | 610.1 MB | latin | queued | |
| Odia (`or`) | Odia | 4.6 MB | odia | queued | |
| Punjabi (`pa`) | Punjabi | 38.1 MB | gurmukhi | queued | |
| Sindhi (`sd`) | Sindhi | 4.5 MB | perso_arabic | queued | |
| Kashmiri (`ks`) | Kashmiri | 4.7 MB | perso_arabic | queued | |
| Konkani (`kok`) | Konkani | 3.0 MB | devanagari | queued | |
| Manipuri (`mni`) | Manipuri | 1.0 MB | bengali | queued | |
| Mizo (`lus`) | Mizo | 0.8 MB | latin | queued | |
| Magahi (`mag`) | Magahi | 1.2 MB | devanagari | queued | |
| Catalan (`ca`) | Catalan | 247.2 MB | latin | queued | |
| Swedish (`sv`) | Swedish | 360.0 MB | latin | queued | |
| Norwegian (Bokmål) (`nb`) | Norwegian Bokmål | 93.4 MB | latin | queued | |
| Yiddish (`yi`) | Yiddish | 30.4 MB | hebrew | queued | |
| Serbo-Croatian (`hbs`) | Serbo-Croatian | no page (404) | latin | probe: no extract | |
| Hebrew (`he`) | Hebrew | 60.2 MB | hebrew | queued | |
| Finnish (`fi`) | Finnish | 4657.0 MB | latin | queued | |
| Hungarian (`hu`) | Hungarian | 590.5 MB | latin | queued | |
| Turkish (`tr`) | Turkish | 462.9 MB | latin | queued | |
| Basque (`eu`) | Basque | 61.6 MB | latin | queued | |
| Irish (`ga`) | Irish | 112.2 MB | latin | queued | |
| Cantonese (`yue`) | Cantonese | 9.5 MB | han_traditional | queued | |
| Thai (`th`) | Thai | 51.1 MB | thai | queued | |
| Vietnamese (`vi`) | Vietnamese | 83.4 MB | latin | queued | |
| Filipino (`fil`) | Tagalog | 153.4 MB | latin | queued | |
| Malay (`ms`) | Malay | 28.9 MB | latin | queued | |
| Hausa (`ha`) | Hausa | 2.9 MB | latin | queued | |
| Somali (`so`) | Somali | 1.7 MB | latin | queued | |
| Quechua (`qu`) | Quechua | 32.0 MB | latin | queued | |
| Esperanto (`eo`) | Esperanto | 173.6 MB | latin | queued | |
| **Ancient languages (own script versus transliteration: the extract decides)** | | | | | |
| Latin (`la`) | Latin | 1250.2 MB | latin | queued | |
| Old English (`ang`) | Old English | 140.6 MB | latin | queued | |
| Middle English (`enm`) | Middle English | 72.2 MB | latin | queued | |
| Classical Greek (`grc`) | Ancient Greek | 409.1 MB | greek | queued | |
| Archaic Greek (`qgh`) | Ancient Greek | 409.1 MB | greek | queued | |
| Koine Greek (`qgk`) | Ancient Greek | 409.1 MB | greek | queued | |
| Pali (`pli`) | Pali | 36.8 MB | devanagari | queued | |
| Aramaic (Imperial) (`arc`) | Aramaic | 4.5 MB | hebrew | queued | |
| Ashokan Prakrit (`qap`) | Prakrit | 16.6 MB | devanagari | queued | |
| Mycenaean Greek (`gmy`) | Mycenaean Greek | 0.8 MB | linear_b | queued | |
| Sumerian (`sux`) | Sumerian | 2.3 MB | cuneiform | queued | |
| Egyptian (`egy`) | Egyptian | 17.6 MB | egyptian_hieroglyphs | queued | |
| Proto-Indo-European (`ine`) | Proto-Indo-European | no page (404) | latin | probe: no extract | |
| Vedic Sanskrit (`vsn`) | Vedic Sanskrit | no page (404) | devanagari | probe: no extract | |
| **No Wiktionary extract found at the probed name (one alternate-name probe done 2026-12-04; a main-Wiktionary category is the next and last attempt)** | | | | | |
| Bodo (`brx`) | Bodo (India) | no page (404) | devanagari | probe: no extract | |
| Dogri (`doi`) | Dogri | no page (404) | devanagari | probe: no extract | |
| Maithili (`mai`) | Maithili | no page (404) | devanagari | probe: no extract | |
| Bhojpuri (`bho`) | Bhojpuri | no page (404) | devanagari | probe: no extract | |
| Tulu (`tcy`) | Tulu | no page (404) | kannada | probe: no extract | |
| Rajasthani (`raj`) | Rajasthani | no page (404) | devanagari | probe: no extract | |
| Chhattisgarhi (`hne`) | Chhattisgarhi | no page (404) | devanagari | probe: no extract | |
| Awadhi (`awa`) | Awadhi | no page (404) | devanagari | probe: no extract | |
| Haryanvi (`bgc`) | Haryanvi | no page (404) | devanagari | probe: no extract | |
| Kumaoni (`kfy`) | Kumaoni | no page (404) | devanagari | probe: no extract | |
| Garhwali (`gbm`) | Garhwali | no page (404) | devanagari | probe: no extract | |
| Khasi (`kha`) | Khasi | no page (404) | latin | probe: no extract | |
| Goan Konkani (`gom`) | Konkani | 3.0 MB | latin | queued | |
| Toki Pona (`tok`) | Toki Pona | no page (404) | latin | probe: no extract | |
| Lojban (`jbo`) | Lojban | no page (404) | latin | probe: no extract | |
| Interslavic (`isv`) | Interslavic | no page (404) | latin | probe: no extract | |
| Indian Sign Language (`ins`) | Indian Sign Language | no dump name | - | probe: no extract | |
| American Sign Language (`ase`) | American Sign Language | no dump name | - | probe: no extract | |
| Klingon (`tlh`) | Klingon | no page (404) | latin | probe: no extract | |
| Sindarin (`sjn`) | Sindarin | no page (404) | latin | probe: no extract | |
| Quenya (`qya`) | Quenya | no page (404) | latin | probe: no extract | |
| Dothraki (`qdo`) | Dothraki | no page (404) | latin | probe: no extract | |
| High Valyrian (`qhv`) | High Valyrian | no page (404) | latin | probe: no extract | |
| IPA (`ipa`) | IPA | no page (404) | ipa | probe: no extract | |
| English Braille (`qbe`) | English Braille | no page (404) | braille | probe: no extract | |
| Morse Code (`qmo`) | Morse Code | no page (404) | morse | probe: no extract | |

Not applicable: English (the glossing language, not a dictionary language here), IPA, English Braille and Morse Code (notations), Indian and American Sign Language (no dump).
