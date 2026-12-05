# Dictionary: Assamese

Source of truth: this wiki page. The Assamese dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

The Bengali-Assamese script, the only script of Assamese in `assets/languages.yaml` (`scripts: ["bengali"]`), so `scripts: ["BENGALI"]` (Unicode names, ৰ and ৱ included). Kaikki's `Assamese` extract uses it for headwords; its forms rows also hold Latin romanisations (dropped by `forms_in_script`) and 13 Ahom-script letters in forms (dropped; Ahom is not in the language entry). One Ahom headword is skipped and counted.

## Numbers (rebuilt 2026-12-05; first build 2026-12-04, see the rebuild section)

| | |
|---|---|
| Entries | 3,928 (from 4,234 Wiktionary records) |
| Forms rows | 88,700 |
| Search keys | 80,056 |
| English gloss words | 4,058 |
| IPA coverage | 3,928 of 3,928 (100%) |
| Other-script spellings | none: Assamese has one script in `assets/languages.yaml` (`bengali`, the Bengali-Assamese script with ৰ and ৱ) |
| Entries with Tatoeba examples | 1,016 |
| Entries with any example (Wiktionary or Tatoeba) | 1,480 (37.7%) |
| Pack size (gzip shards, index and manifest) | 1,199,918 bytes in 11 files (about 1.1 MB) |
| Wiktionary pack | `dictionaries/as/` on `decks-live`; config `tools/dictionary_langs/as.yaml` on `main` |

IPA comes only from `tools/transcribe.py` and the rules file `decks/as/as-phonetics.yaml`; no reading field (the dictionary is in the language's own script). The rules file `decks/as/as-phonetics.yaml` is on `decks-live`; `main` does not carry it yet.

## Skipped, and why

| Count | Reason |
|---|---|
| 15,429 | form dropped: not in the language's script (romanisations, table markers) |
| 9 | record dropped: no usable sense (the vulgar words below) |
| 7 | sense dropped: tagged vulgar |
| 7 | example dropped: a blocked word, link or number |
| 5 / 1 / 1 | senses dropped: obsolete / rare / archaic |
| 2 | form not kept: its base word is not an entry |
| 1 | record dropped: headword not in the script (Ahom) |
| 1 | sense dropped: no gloss |

42,420 `error-unrecognized-form` rows are dropped by tag.

## Tatoeba examples and the limits of the blocklist

Tatoeba `asm`: 14,804 sentences, 14,172 with an English pair, 6,328 linked to an entry; `require_gloss_match` is on. 345 pairs are blocked. Tatoeba's Assamese set holds many crude sentences, so the Assamese list is derived from the data and **read**: for each candidate word the sentences and their English were read before it was listed. Exact words where the prefix is an ordinary word (`বাল`, which also starts `বালক` boy; `বাৰি`, also garden; `কেলা`, `গূ`, `কটি`, `ধেৎ`, `চালা`), prefixes elsewhere (ছেক্স, চুদ-, চোদ-, চেলেক-, হাগ-, গিদা-, আত্মহত্যা, ধৰ্ষণ, ৰণ্ডা and a few standard terms). The limit: a small set, built from what the data showed; crude words whose sentences Tatoeba lacks are not on it. Sentences with a Latin letter are blocked.

## Checks

The pack validator passes: 7 test searches (headwords, a verb, forms landing on their base word, English glosses), every entry has a gloss, no dropped tag or blocked word is left in the pack, size is far under the budget. The spot-check sheet (`SPOTCHECK.md` beside the pack) is a build aid, not a sign-off.

## Rebuild with the 2026-12-05 tools (before and after)

Rebuilt with main's tools after tool PRs 1925 and 1931 (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the eight-step fold), with the unchanged `as.yaml`. The audit (`dictionary_validate.py --audit-blocklist`) found 8 shipped example hits (4 sentences, counted at entry and sense level; the words naked, copulation, butt); the rebuilt pack has 0.

| | Before (2026-12-04) | After (rebuild 2026-12-05) |
|---|---|---|
| Entries | 3,928 | 3,928 |
| Forms rows | 88,700 | 88,700 |
| Search keys | 80,056 | 80,056 |
| IPA coverage | 3,928 (100%) | 3,928 (100%) |
| Examples (in all) | 3,310 on 1,481 entries | 3,306 on 1,480 entries |
| Pack size | 1,200,216 bytes | 1,199,918 bytes |
| Audit hits | 8 | 0 |

Changes: 4 examples dropped by the block lists; nothing else moved. The convert report now counts the `error-` rows (42,340 here) under their own reason; they were dropped before as well. Config unchanged.

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-New-Language](Dictionary-New-Language) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
