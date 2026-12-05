# Build report: Thai dictionary, version 2026-10-30

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `https://kaikki.org/dictionary/Thai/kaikki.org-dictionary-Thai.jsonl`, 51094749 bytes, Last-Modified Fri, 30 Oct 2026 23:11:02 GMT, fetched 2026-12-04; 21085 lines read, 19295 kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|
| fetch (streams the dump) | 4.5 s | 27.2 MB |
| convert | 1.5 s | 89.2 MB |
| normalise | 0.7 s | 69.4 MB |
| validate entries | 0.5 s | 21.0 MB |
| build | 1.4 s | 76.0 MB |

## Counts

* Entries: 17110; forms rows: 1681; search keys: 16206; English gloss words: 16336.
* From the converter: {'records_read': 19295, 'entries': 17110, 'form_rows_added_from_form_records': 80, 'form_records_already_in_table': 225, 'form_records_unresolved': 45}

## Size

* Pack: 1501151 bytes in 23 files; largest file {'name': 'g0000.tsv.gz', 'bytes': 205826}.
* By part (bytes): {'e': 1161270, 'NOTICE.md': 1504, 'manifest.json': 6334, 'g': 205826, 'i': 125891, 'LICENSE.txt': 326}.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|
| `h` | 17110 | 100.0% |
| `p` | 17110 | 100.0% |
| `s` | 17110 | 100.0% |
| `g` | 6 | 0.0% |
| `fm` | 1193 | 7.0% |
| `ety` | 14107 | 82.4% |
| `rel` | 1498 | 8.8% |
| senses with an example | 1461 of 23128 | 6.3% |
| senses with tags | 6802 of 23128 | 29.4% |
| senses with synonyms | 1303 of 23128 | 5.6% |
| entries with any example (sense or Tatoeba) | 1137 | 6.6% |

Links to words the pack lacks, dropped: 9925.

## Skipped by the converter, by reason

* 17400: form dropped: not in the language's script (e.g. tai, tai-yá-, mǎi, mǎi, paa-sǎa)
* 1309: record dropped: no usable sense (e.g. ไทย, ไหม, ไหม, ลาว, รูป)
* 912: sense dropped: tagged archaic (e.g. ไทย, ไทย, ไหม, ไหม, ไหม)
* 307: sense dropped: tagged obsolete (e.g. ซ่อม, ทะเล, มังกร, มังกร, ทองคำ)
* 260: sense dropped: tagged derogatory (e.g. ไทย, ลาว, ลาว, ลาว, ลาว)
* 240: sense dropped: tagged misspelling (e.g. ตุ๊กตุ๊ก, วันพฤหัส, ตุลย์, ฅน, หมี)
* 149: sense dropped: tagged abbreviation (e.g. ดี, ม้า, ม้า, ม้า, กันยา)
* 90: sense dropped: tagged vulgar (e.g. เย็ด, ควย, ควย, ควย, กระดอ)
* 61: sense dropped: tagged offensive (e.g. วะ, วะ, ว่ะ, ว่ะ, ประสาท)
* 45: form not kept: its base word is not an entry (e.g. เวทย์ -> วิทย์, ฉลาด -> สลาด, วิสาข -> วิสาขะ, ช็อคโกแลต -> ช็อกโกแล็ต, เสร็จนาฆ่าโคถึกเสร็จศึกฆ่าขุนพล -> เสร็จนาฆ่าโคถึก เสร็จศึกฆ่าขุนพล)
* 34: sense dropped: tagged rare (e.g. เรียก, ชาเย็น, ฤณ, ฤณ, ฤกษณะ)
* 25: record dropped: headword not in the language's script (e.g. ๑, ๕, ๒, ๓, ๔)
* 24: sense dropped: tagged nonstandard (e.g. ปฏิวัติ, ปฏิวัติ, โรฮิงยา, โรฮิงญา, เลสเบี้ยน)
* 20: example dropped: a blocked word, link or number (e.g. ชน, นอน, ธนาคาร, เสพ, แตก)
* 11: sense dropped: no gloss (e.g. ครั้งนั้น, ร่าย, ครุ, ครุ, ผวา)
* 9: sense dropped: tagged proscribed (e.g. วุฒิสมาชิก, ฯพณฯ, ออเดอร์, ออเดอร์, ศาลอุทธรณ์)
* 1: sense dropped: tagged slur (e.g. รถเจ๊ก)

## Not covered by the engines

* 17110: no ipa engine configured (e.g. ไทย, ไทย, ไหม, ไหม, ฝรั่ง, ฝรั่ง, ภาษา, วัด, วัด, รัก)

## Gates

* Entry gates: 0 errors; share with a gloss 1.0.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
