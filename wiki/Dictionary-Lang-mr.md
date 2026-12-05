# Dictionary: Marathi

Source of truth: this wiki page. The Marathi dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Devanagari, the only script of Marathi in `assets/languages.yaml`. `scripts: ["DEVANAGARI"]`, `forms_in_script: true`, `engines.reading: false`, no other-script forms. The extract's 15 Modi-script headwords (a historical script, not in the language entry) are skipped and counted, and its Latin romanisation form rows are dropped.

## Numbers (built 2026-12-04)

| | |
|---|---|
| Entries | 4,939 (from 5,369 Wiktionary records) |
| Forms rows | 28,985 |
| Search keys | 23,757 |
| English gloss words | 7,400 |
| IPA coverage | 4,937 of 4,939 (99.96%); the two without are the headword `ॐ` |
| Other-script spellings | none: Marathi has one script in `assets/languages.yaml` |
| Entries with Tatoeba examples | 1,570 |
| Entries with any example (Wiktionary or Tatoeba) | 2,074 (42.0%) |
| Pack size (gzip shards, index and manifest) | 979,318 bytes in 10 files (about 0.96 MB) |
| Wiktionary pack | `dictionaries/mr/` on `decks-live`; config `tools/dictionary_langs/mr.yaml` on `main` |

IPA comes only from `tools/transcribe.py` and the rules file `decks/mr/mr-phonetics.yaml`; no reading field (the dictionary is in the language's own script). The rules file `decks/mr/mr-phonetics.yaml` is on `decks-live`; `main` does not carry it yet (see the pull request).

## Skipped, and why

| Count | Reason |
|---|---|
| 27,459 | form dropped: not in the language's script (romanisations, table markers) |
| 131 | sense dropped: tagged rare |
| 84 | record dropped: no usable sense |
| 33 / 26 / 8 / 7 / 3 | senses dropped: obsolete / archaic / derogatory / vulgar / offensive |
| 20 | form not kept: its base word is not an entry |
| 15 | record dropped: headword not in the script (Modi script) |
| 8 | example dropped: a blocked word, link or number |
| 3 | sense dropped: no gloss |

The verb tables of the extract hold their row and column labels as untagged forms (`धातू`, `एकवचन`, `अनेकवचन`, the pronouns `मी तू तो ती ते त्या हा ही हे तुम्ही ह्या या`): about 3,500 rows, cut by `form_strip` (a form that is only such a label is dropped). 59,369 `error-unrecognized-form` rows are dropped by tag.

## Tatoeba examples and the limits of the blocklist

Tatoeba `mar`: 88,841 sentences, 87,626 with an English pair, 44,930 linked to an entry; `require_gloss_match` is on. 1,496 pairs are blocked, a large share because Tatoeba's Marathi set holds many sexual sentences. The Devanagari list is derived from the data: Marathi words occurring in at least 4 sentences whose English the shared list refuses, over half of that word's occurrences (सेक्स, संभोग, बलात्कार, आत्महत्या, वेश्या, पॉर्न, शिश्न, स्तन, लंड, लवड-, गांड, लैंगिक, मैथुन, झव-, योनी, वीर्य, छळ, लिंग and the site's own name in Devanagari), applied as prefixes; `लंड` excludes `लंडन` (London). The limit: a few ordinary words sharing a prefix lose their example only, and a Marathi-only slur whose English is clean is caught only if listed. Sentences with a Latin letter are blocked.

## Checks

The pack validator passes: 6 test searches (headwords, a conjunct, a verb, a form landing on its base word, an English gloss), every entry has a gloss, no dropped tag or blocked word is left in the pack, size is far under the budget. The spot-check sheet (`SPOTCHECK.md` beside the pack) is a build aid, not a sign-off.

## Rebuild with the 2026-12-05 tools (before and after)

Rebuilt with main's tools after tool PRs 1925 and 1931 (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the eight-step fold), with the unchanged `mr.yaml`. The audit (`dictionary_validate.py --audit-blocklist`) found 1 shipped example hit; the rebuilt pack has 0.

| | Before (2026-12-04) | After (rebuild 2026-12-05) |
|---|---|---|
| Entries | 4,939 | 4,939 |
| Forms rows | 29,008 | 28,985 |
| Search keys | 23,780 | 23,757 |
| IPA coverage | 4,937 (99.96%) | 4,937 (99.96%) |
| Examples (in all) | 4,952 on 2,074 entries | 4,951 on 2,073 entries |
| Pack size | 979,761 bytes | 979,318 bytes |
| Audit hits | 1 | 0 |

Changes: 1 example dropped; 23 fewer forms rows (31 notation-fragment rows dropped by rule). The convert report counts the `error-` rows (56,044) under their own reason. Config unchanged.

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-New-Language](Dictionary-New-Language) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
