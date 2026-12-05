# Dictionary: Swahili

Source of truth: this wiki page. The Swahili dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Latin, the language's own script (headwords, forms and glosses; all meanings in English). `scripts: ["LATIN"]`, `forms_in_script: true`, `engines.reading: false`.

## Numbers (rebuilt 2026-12-05 with the tools of PRs 1925, 1931, 1936, 1939, 1940, 1944)

| | Before (2026-12-04) | After |
|---|---|---|
| Entries | 10,655 | 10,654 (from 20,690 Wiktionary records) |
| Forms rows | 151,254 | 149,598 |
| Search keys | 124,611 | 123,709 |
| English gloss words | 9,553 | 9,551 |
| IPA coverage | 10,638 | 10,637 of 10,654 (99.84%) |
| Entries with Tatoeba examples | 1,541 | 1,541 |
| Entries with any example | 1,745 | 1,745 |
| Pack size (gzip shards, index and manifest) | 1,841,166 bytes | 1,823,707 bytes in 19 files (about 1.8 MB) |

Pack: `dictionaries/sw/` on `decks-live` (branch `dict/sw-pack`); config `tools/dictionary_langs/sw.yaml` on `main` (branch `dict/sw-config`).

## What changed in this rebuild

* **Wikitext residue in glosses is gone.** The old pack had it in the glosses of 556 senses (`[[Appendix:Swahili_noun_classes#...|ki class_((VII))]] inflected form of -a`); the converter's gloss cleaner now handles it (526 source records carried it). Glosses holding `[[`, `]]`, `_((` or `((` in the built pack: 0. Cleaned text reads for example `m class (I)/m class (III)/u class (XI) inflected form of -kubwa` and `ku class subject inflected/ku locative class subject inflected subjunctive of -hasiri`.
* **Slash forms split.** `filters.form_split: {separator: "/"}` turns the 42 form rows that join two spellings without spaces (`-likuwako/-likuwa`, `kawako/kawa`; the locative verbs `wako`, `wapo`, `wamo`) into two rows each with the same tags. Forms containing `/` in the pack: 0.
* **Sexuality senses dropped.** `filters.drop_sense_topics: ["sexuality"]` removed 2 senses (`simikwa`, `simika`: "to have an erection", "to give an erection"); one entry was left with no sense and went with them.
* **Tatoeba code confirmed.** The pack used `swh`, which exists on Tatoeba (4,588 sentences read); `swa` answers 404, so no change.
* `error-` form rows (1,494) are dropped by the always-on rule.

## Limits

* **Form-of targets are bound verb stems with a leading hyphen** (`take -> -taka`, `one -> -ona`): the headword is `taka`, `ona`. 5,955 form records stay unresolved. About 3,500 of them would resolve (and 34 more to a wrong part of speech) if a leading hyphen could be ignored in the lookup, which `target_fold` and `target_equiv` cannot do (equivalent text must be non-empty). Tool change needed for sw (optional): a hyphen-insensitive target lookup, with a same-part-of-speech rule.
* Tatoeba is small (4,079 usable pairs), so only 16% of the entries have an example.
* IPA and the narrow `[ ]` form come only from `tools/transcribe.py` and `decks/sw/sw-phonetics.yaml`; 17 entries have none. Not reviewed by a native speaker.
* The blocklist is hand-written Swahili stems plus the shared English list; a native reviewer should read a sample.

## Examples and checks

Tatoeba `swh`: 38 of 4,079 pairs blocked, 2,687 linked to an entry, kept only when the English translation says one of the entry's glosses. The audit (`dictionary_validate.py --audit-blocklist`) finds 0 shipped examples hitting the block lists. The pack validator passes with 8 test searches (headwords, a plural form and an infinitive form on their base word, English glosses).
