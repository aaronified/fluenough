# Dictionary: Spanish

Source of truth: this wiki page. The Spanish dictionary pack, the pilot of the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Latin, the script of the Spanish entry in `assets/languages.yaml`: `scripts: ["LATIN"]`, `search.strip_marks: true` (so `nino` finds `niño`), `engines.reading: false`. Headwords in another script or with symbols (`&`, `24/7`, `1º`) are skipped and counted. IPA from `tools/transcribe.py` with `decks/es/es-phonetics.yaml` (the decks' variety: Castilian, with distinción).

## Numbers (rebuilt 2026-12-05)

| | |
|---|---|
| Entries | 105,533 (from 803,787 Wiktionary records) |
| Forms rows | 1,509,685 |
| Search keys | 1,030,032 |
| English gloss words | 68,251 |
| IPA coverage | 105,533 of 105,533 (100%) |
| Entries with Tatoeba examples | 14,986 |
| Entries with any example (Wiktionary or Tatoeba) | 16,484 (15.6%) |
| Pack size (gzip shards, index and manifest) | 17,169,255 bytes in 137 files (about 16.4 MB) |
| Wiktionary pack | `dictionaries/es/` on `decks-live`; config `tools/dictionary_langs/es.yaml` on `main` |

## Rebuild with the 2026-12-05 tools (before and after)

Rebuilt with main's tools after tool PRs 1925 and 1931 (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the eight-step fold), with the unchanged `es.yaml`. The audit (`dictionary_validate.py --audit-blocklist`) found 73 shipped example hits (words such as drowned, piss, naked, virgin in the English translation); the rebuilt pack has 0.

| | Before (2026-12-04) | After (rebuild 2026-12-05) |
|---|---|---|
| Entries | 105,533 | 105,533 |
| Forms rows | 1,509,921 | 1,509,685 |
| Search keys | 1,030,162 | 1,030,032 |
| IPA coverage | 105,533 (100%) | 105,533 (100%) |
| Examples (in all) | 38,441 on 16,506 entries | 38,388 on 16,484 entries |
| Pack size | 17,172,191 bytes | 17,169,255 bytes |
| Audit hits | 73 | 0 |

78 example sentences on 57 entries are gone from the pack (the block lists; some entries got another Tatoeba sentence instead, so the net change is 53); 236 forms rows fewer (the convert report counts 422 rows dropped for an `error-` tag and 12 `error-unknown-tag` sense tags removed).

## Skipped, and why

| Count | Reason |
|---|---|
| 68,774 | form not kept: its base word is not an entry |
| 4,173 | record dropped: no usable sense |
| 1,713 / 918 / 787 / 737 / 624 / 281 / 191 / 138 / 75 / 8 / 4 | senses dropped: tagged obsolete / vulgar / derogatory / archaic / rare / misspelling / nonstandard / proscribed / offensive / slur / pejorative |
| 422 | form dropped: the source marked it with an error- tag |
| 191 | record dropped: headword not in the script (`&`, `24/7`, ordinals) |
| 135 | sense dropped: no gloss |
| 89 | example dropped: a blocked word, link or number |

`filters.target_fold` was considered for the 68,774 unresolved form-of targets and not set: only 936 of 69,357 unresolved targets would resolve by removing marks, and several of those are wrong (`puño` to `punir` through `puñir`). Most are targets that are not Spanish headwords (`substantive`, `fa`) or have a capital or a trailing full stop.

## Tatoeba examples and the limits of the blocklist

Tatoeba `spa`: 443,958 sentences, 257,142 pairs kept, 217,497 linked to an entry; `require_gloss_match` is on. 1,775 pairs are blocked by the shared English list and the Spanish list (sexual and explicit words, slurs, suicide and self-harm phrases, the word Tatoeba). The limit: a Spanish-only obscenity whose English translation is clean is caught only if listed; a reader should check a sample of the sentences.

## Checks

The pack validator passes: 7 test searches (headwords, a form landing on its base word, an English gloss), every entry has a gloss, no dropped tag or blocked word is left in the pack, size is under the budget. The spot-check sheet (`SPOTCHECK.md` beside the pack) is a build aid, not a sign-off.

See also: [Plan-Dictionary](Plan-Dictionary) · [Dictionary-New-Language](Dictionary-New-Language) · [Dictionary-Pack-Format](Dictionary-Pack-Format).

## Batch 4 rebuild (2026-12-05, tool PR #1936)

Rebuilt with main's tools after tool PR #1936; pack on branch `dict/es-pack4`, config on `dict/es-config4`. Config change: `filters.drop_sense_topics: ["sexuality"]`. The Kaikki data has 28 senses with that topic (`vibrador`, `arnés`, `hacer el amor`, `cabalgar` (to ride a person), `marcha atrás`, `varita`...); 27 are dropped in the convert (the other is a form-of sense of a dropped one). They are sexual senses (sex acts, toys, slang); the ordinary senses of the same words stay (`juego`, `duro` and `blando` keep every other sense). 16 entries had no other sense and are gone (`parafilia`, `erógeno`, `punto G`...); the sacrifice is a few plain terms (`erógeno`, `parafilia`).

| | Before (batch 2 rebuild) | After (batch 4) |
|---|---|---|
| Entries | 105,533 | 105,517 |
| Forms rows | 1,509,685 | 1,509,655 |
| Index keys | 1,030,032 | 1,029,994 |
| Gloss words | 68,251 | 68,246 |
| IPA | 105,533 (100%) | 105,517 (100%) |
| Examples (in all) | 38,388 on 16,484 entries (Tatoeba on 14,986) | 38,374 on 16,481 entries (Tatoeba 33,448 sentences on 14,983) |
| Pack size | 17,169,255 bytes | 17,169,272 bytes (137 files, largest 486,683) |
| Audit hits | 0 | 0 |

Residue cleaners (tool PR #1936): 3 glosses were cleaned (`bosníaco` and `guaireño` lost a `<region ...>` note and a stray `>`), and the `apertura` etymology (more than half template remnants) is dropped whole; the pack has no `<` or `>` in any gloss (the `<` of an etymology arrow stays). Blocked pairs: 1,829 (batch 2: 1,775).
