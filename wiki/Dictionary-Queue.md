# Dictionary: queue and status

Source of truth: this wiki page. Status table of the dictionary packs for every language of `assets/languages.yaml` beyond the first list (architect session 'Dictionaries: other languages', started 2026-12-04). First-list packs are tracked by the other dictionary session. Rules: [Plan-Dictionary](Plan-Dictionary) (owner orders of 2026-12-04: headword in the first script, every sourced script on the entry, English glosses, no native review, status 'Sourced: Wiktionary / Tatoeba'); recipe: [Dictionary-New-Language](Dictionary-New-Language).

Extract size is the kaikki.org JSONL `Content-Length` on 2026-12-04 (file names drop spaces: `kaikki.org-dictionary-AncientGreek.jsonl`). A 404 means no page at that name, not that none exists elsewhere. Script taken is the first script of the language's entry in `assets/languages.yaml`. Greek decks' three stages share one kaikki Ancient Greek extract.

States: queued, building, PR open, merged, skipped (with the reason).

| Language | Kaikki name | Extract | Script taken | State | Reason / note |
|---|---|---|---|---|---|
| **Second list** | | | | | |
| Tamil (`ta`) | Tamil | 89.4 MB | tamil | config #1880 merged; pack #1881 + guard config #1912 open | 9,720 entries, IPA 100%, 3.3 MB |
| Malayalam (`ml`) | Malayalam | 23.9 MB | malayalam | #1882 / #1883 open (ready) | 9,728 entries, IPA 100%, 0.8 MB |
| Santali (`sat`) | Santali | 1.7 MB | ol_chiki | #1884 / #1885 open (ready) | 852 entries, IPA 99.6%, 0.1 MB; Ol Chiki only; minimal block list (a speaker should extend it) |
| Korean (`ko`) | Korean | 207.6 MB | hangul | #1886 / #1887 open (ready) | 30,988 entries, IPA 99.8%, 5.9 MB; Hangul headwords, Hanja as sourced forms; collation.sort codepoint-nfc |
| Swahili (`sw`) | Swahili | 86.5 MB | latin | #1890 / #1891 open (draft) | 10,655 entries; held for the gloss-markup cleaner (first-list tool PR #1894) |
| Italian (`it`) | Italian | 779.4 MB | latin | #1892 / #1893 open (ready) | 140,434 entries, IPA 99.9%, 15.4 MB |
| German (`de`) | German | 1095.3 MB | latin | config #1895 merged; pack #1896 open | 81,714 entries, IPA 99.7%, 16.8 MB |
| Russian (`ru`) | Russian | 948.5 MB | cyrillic | #1897 / #1898 open (draft) | 51,547 entries; no IPA; held for the stress-mark lookup + IPA hint tool PR |
| Greek (Modern) (`el`) | Greek | 221.3 MB | greek | #1899 / #1900 open (ready) | 26,647 entries, IPA 99.5%, 5.6 MB |
| Polish (`pl`) | Polish | 897.5 MB | latin | #1904 / #1905 open (ready) | 69,497 entries, IPA 99.5%, 16.6 MB |
| Classical Sanskrit (`sa`) | Sanskrit | 148.0 MB | devanagari | #1902 / #1903 open (ready) | 10,255 entries, IPA 99.8%, 3.4 MB; Devanagari only |
| **Third list and other modern languages** | | | | | |
| Indonesian (`id`) | Indonesian | 70.0 MB | latin | #1906 / #1907 open (ready) | 30,883 entries; no IPA (engine disagrees with Wiktionary on 28% of words) |
| Persian (`fa`) | Persian | 95.8 MB | perso_arabic | #1910 / #1911 open (ready) | 13,493 entries; no IPA (short vowels unwritten; needs a reading hint) |
| Pashto (`ps`) | Pashto | 4.4 MB | perso_arabic | #1908 / #1909 open (ready) | 1,359 entries; sparse; no IPA (needs a reading hint) |
| Dutch (`nl`) | Dutch | 257.2 MB | latin | #1913 / #1914 open (ready) | 54,906 entries; no IPA (engine wrong on 31%) |
| Ukrainian (`uk`) | Ukrainian | 322.8 MB | cyrillic | building |  |
| Afrikaans (`af`) | Afrikaans | 13.8 MB | latin | building |  |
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
