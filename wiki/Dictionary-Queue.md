# Dictionary: queue and status

Source of truth: this wiki page. Status table of the dictionary packs for every language of `assets/languages.yaml` beyond the first list (architect session 'Dictionaries: other languages', started 2026-12-04). First-list packs are tracked by the other dictionary session. Rules: [Plan-Dictionary](Plan-Dictionary) (owner orders of 2026-12-04: headword in the first script, every sourced script on the entry, English glosses, no native review, status 'Sourced: Wiktionary / Tatoeba'); recipe: [Dictionary-New-Language](Dictionary-New-Language).

Extract size is the kaikki.org JSONL `Content-Length` on 2026-12-04 (file names drop spaces: `kaikki.org-dictionary-AncientGreek.jsonl`). A 404 means no page at that name, not that none exists elsewhere. Script taken is the first script of the language's entry in `assets/languages.yaml`. Greek decks' three stages share one kaikki Ancient Greek extract.

States: queued, building, PR open, merged, skipped (with the reason).

| Language | Kaikki name | Extract | Script taken | State | Reason / note |
|---|---|---|---|---|---|
| **Second list** | | | | | |
| Tamil (`ta`) | Tamil | 89.4 MB | tamil | merged (#1880, #1881, #1912) | 9,720 entries |
| Malayalam (`ml`) | Malayalam | 23.9 MB | malayalam | in integration PR #1930 | 9,728 entries, IPA 100% |
| Santali (`sat`) | Santali | 1.7 MB | ol_chiki | in integration PR #1930 | 852 entries; minimal block list |
| Korean (`ko`) | Korean | 207.6 MB | hangul | in integration PR #1930 | 30,988 entries, codepoint-nfc collation |
| Swahili (`sw`) | Swahili | 86.5 MB | latin | rebuilt 2026-12-05, PRs #1890/#1891 updated | 10,654 entries, IPA 99.8%; see Dictionary-Lang-sw |
| Italian (`it`) | Italian | 779.4 MB | latin | in integration PR #1930 | 140,434 entries |
| German (`de`) | German | 1095.3 MB | latin | merged (#1895, #1896) | 81,714 entries |
| Russian (`ru`) | Russian | 948.5 MB | cyrillic | rebuilt 2026-12-05, PRs #1897/#1898 updated | 51,542 entries, IPA 99.97% (stress-marked input); see Dictionary-Lang-ru |
| Greek (Modern) (`el`) | Greek | 221.3 MB | greek | in integration PR #1930 | 26,647 entries |
| Polish (`pl`) | Polish | 897.5 MB | latin | in integration PR #1930 | 69,497 entries |
| Classical Sanskrit (`sa`) | Sanskrit | 148.0 MB | devanagari | in integration PR #1930 | 10,255 entries; Devanagari only |
| **Third list and other modern languages** | | | | | |
| Indonesian (`id`) | Indonesian | 70.0 MB | latin | in integration PR #1930 | 30,883 entries, no IPA |
| Persian (`fa`) | Persian | 95.8 MB | perso_arabic | in integration PR #1930 | 13,493 entries, no IPA |
| Pashto (`ps`) | Pashto | 4.4 MB | perso_arabic | in integration PR #1930 | 1,359 entries (sparse) |
| Dutch (`nl`) | Dutch | 257.2 MB | latin | in integration PR #1930 | 54,906 entries |
| Ukrainian (`uk`) | Ukrainian | 322.8 MB | cyrillic | in integration PR #1930 | 25,684 entries |
| Afrikaans (`af`) | Afrikaans | 13.8 MB | latin | in integration PR #1930 | 5,169 entries |
| Nepali (`ne`) | Nepali | 18.4 MB | devanagari | in integration PR #1930 | 1,753 entries; pronoun table defect noted |
| Arabic (`ar`) | Arabic | 868.1 MB | arabic | batch 2 PRs #1926/#1927 | 21,246 entries |
| Portuguese (`pt`) | Portuguese | 610.1 MB | latin | queued | |
| Odia (`or`) | Odia | 4.6 MB | odia | queued | |
| Punjabi (`pa`) | Punjabi | 38.1 MB | gurmukhi | queued | |
| Sindhi (`sd`) | Sindhi | 4.5 MB | perso_arabic | queued | |
| Kashmiri (`ks`) | Kashmiri | 4.7 MB | perso_arabic | built, reviewed; waits for index workflow | 1,487 entries; Devanagari forms carried |
| Konkani (`kok`) | Konkani | 3.0 MB | devanagari | built, reviewed; waits for index workflow | 1,135 entries; Kannada forms carried |
| Manipuri (`mni`) | Manipuri | 1.0 MB | bengali | skipped: owner decision (headword script) | Bengali 0 entries; Meitei Mayek would give 611 |
| Mizo (`lus`) | Mizo | 0.8 MB | latin | built, reviewed; waits for index workflow | 742 entries |
| Magahi (`mag`) | Magahi | 1.2 MB | devanagari | built (17 entries): owner decision: Kaithi headwords | extract is 805 Kaithi, 18 Devanagari |
| Catalan (`ca`) | Catalan | 247.2 MB | latin | queued | |
| Swedish (`sv`) | Swedish | 360.0 MB | latin | batch 2 PRs #1926/#1927 | 55,195 entries |
| Norwegian (Bokmål) (`nb`) | Norwegian Bokmål | 93.4 MB | latin | batch 2 PRs #1926/#1927 | 21,745 entries |
| Yiddish (`yi`) | Yiddish | 30.4 MB | hebrew | batch 2 PRs #1926/#1927 | 8,860 entries |
| Serbo-Croatian (`hbs`) | Serbo-Croatian | no page (404) | latin | probe: no extract | |
| Hebrew (`he`) | Hebrew | 60.2 MB | hebrew | batch 2 PRs #1926/#1927 | 11,757 entries |
| Finnish (`fi`) | Finnish | 4657.0 MB | latin | queued | |
| Hungarian (`hu`) | Hungarian | 590.5 MB | latin | built, held: gloss_form_of (tool PR 2): 16% form-only entries | 35,155 entries; branches dict/hu-* |
| Turkish (`tr`) | Turkish | 462.9 MB | latin | batch 3 PRs #1929/#1928 | 21,967 entries |
| Basque (`eu`) | Basque | 61.6 MB | latin | batch 3 PRs #1929/#1928 | 4,694 entries |
| Irish (`ga`) | Irish | 112.2 MB | latin | batch 3 PRs #1929/#1928 | 19,988 entries |
| Cantonese (`yue`) | Cantonese | 9.5 MB | han_traditional | blocked on tool PR 2 (keep_sense_tags): kaikki Cantonese page nearly empty | 1 entry; the Chinese dump has ~10k Cantonese entries |
| Thai (`th`) | Thai | 51.1 MB | thai | batch 3 PRs #1929/#1928 | 17,110 entries; no Tatoeba (no word spaces) |
| Vietnamese (`vi`) | Vietnamese | 83.4 MB | latin | built, reviewed; waits for index workflow | 28,596 entries, Latin only; Nôm build restorable at dict/vi-pack-withscript |
| Filipino (`fil`) | Tagalog | 153.4 MB | latin | built, reviewed; waits for index workflow | 25,956 entries, Latin only; Baybayin build at dict/fil-pack-withscript |
| Malay (`ms`) | Malay | 28.9 MB | latin | built, reviewed; waits for index workflow | 10,129 entries, Latin only; Jawi build at dict/ms-pack-withscript |
| Hausa (`ha`) | Hausa | 2.9 MB | latin | built, reviewed; waits for index workflow | 1,686 entries |
| Somali (`so`) | Somali | 1.7 MB | latin | built, reviewed; waits for index workflow | 966 entries |
| Quechua (`qu`) | Quechua | 32.0 MB | latin | built, reviewed; waits for index workflow | 2,231 entries |
| Esperanto (`eo`) | Esperanto | 173.6 MB | latin | built, reviewed; waits for index workflow | 17,889 entries |
| **Ancient languages (own script versus transliteration: the extract decides)** | | | | | |
| Latin (`la`) | Latin | 1250.2 MB | latin | built, held: drop_gloss_patterns (tool PR 1): 11.5% junk entries | 37,735 entries |
| Old English (`ang`) | Old English | 140.6 MB | latin | built; in the ancient group review | 13,626 entries |
| Middle English (`enm`) | Middle English | 72.2 MB | latin | built; in the ancient group review | 8,695 entries |
| Classical Greek (`grc`) | Ancient Greek | 409.1 MB | greek | built; in the ancient group review | 16,616 entries; qgh/qgk not cut |
| Archaic Greek (`qgh`) | Ancient Greek | 409.1 MB | greek | queued | |
| Koine Greek (`qgk`) | Ancient Greek | 409.1 MB | greek | queued | |
| Pali (`pli`) | Pali | 36.8 MB | devanagari | skipped: owner decision (headword script) | Devanagari gives 96 entries (59 junk); Latin would give 2,744 |
| Aramaic (Imperial) (`arc`) | Aramaic | 4.5 MB | hebrew | built; in the ancient group review | 1,874 entries; Hebrew-script Aramaic (not Imperial script) |
| Ashokan Prakrit (`qap`) | Prakrit | 16.6 MB | devanagari | skipped: owner decision (headword script) | Devanagari 5 entries; Brahmi would give 1,648; Wiktionary Prakrit is not Ashokan-specific |
| Mycenaean Greek (`gmy`) | Mycenaean Greek | 0.8 MB | linear_b | built; in the ancient group review | 329 entries, Linear B |
| Sumerian (`sux`) | Sumerian | 2.3 MB | cuneiform | built; in the ancient group review | 792 entries, cuneiform |
| Egyptian (`egy`) | Egyptian | 17.6 MB | egyptian_hieroglyphs | skipped: hieroglyph-only rule gives 1 entry | Latin transliteration would give 3,693 entries |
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


## Restore points (2026-12-05)

Vietnamese, Malay and Filipino were rebuilt Latin-only (their language entries list only Latin). The earlier builds with sourced Chữ Nôm, Jawi and Baybayin spellings are kept: pack branches `dict/vi-pack-withscript` (7c6227df7), `dict/ms-pack-withscript` (f2df3cb4c), `dict/fil-pack-withscript` (6eed70039); config history on `dict/{vi,ms,fil}-config` (parents of the Latin-only heads 8a4ab70f2, 28ca7a7f2, 123230881). Restore by adding the script to the language's `scripts` in assets/languages.yaml and re-adding `filters.script_forms`.

## Owner decisions open

- Headword script: Manipuri (Bengali listed first, extract is Meitei Mayek), Magahi (Devanagari listed, extract is Kaithi), Pali (Devanagari listed, Wiktionary is Latin), Ashokan Prakrit (Devanagari listed, Brahmi has the data), Egyptian (hieroglyphs listed, Wiktionary uses transliteration).
- Native review wanted for block lists written from the agents' own knowledge: Odia, Sindhi, Somali, Mizo, Quechua, Hausa, Santali, Konkani, Kashmiri, Punjabi collation.
