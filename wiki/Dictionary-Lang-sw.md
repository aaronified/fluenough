# Dictionary: Swahili

Source of truth: this wiki page. The Swahili dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Latin, the language's own script (headwords, forms and glosses; all meanings in English). `scripts: ["LATIN"]`, `forms_in_script: true`, `engines.reading: false`.

## Numbers (rebuilt 2026-12-06 with the tools of #1951, batch 9 config)

| | Before (batch 8 pack) | After |
|---|---|---|
| Entries | 10,654 | 10,654 (from 20,690 Wiktionary records) |
| Forms rows | 149,598 | 151,241 |
| Search keys | 123,709 | 125,272 |
| English gloss words | 9,551 | 9,551 |
| IPA coverage | 10,637 of 10,654 | 10,637 of 10,654 (99.84%) |
| Entries with Tatoeba examples | 1,541 | 1,543 |
| Entries with any example | 1,745 | 1,746 |
| Pack size (gzip shards, index and manifest) | 1,823,707 bytes | 1,839,341 bytes in 19 files (about 1.8 MB) |
| Form-of records not resolved | 5,955 | 2,423 |

Pack: `dictionaries/sw/` on `decks-live` (branch `dict/sw-pack`); config `tools/dictionary_langs/sw.yaml` on `main` (branch `dict/sw-config`).

## Batch 9 (2026-12-06): data fixes from the review

* **Bare stem targets resolve.** `filters.target_hyphen: true`: a form-of record whose target is a bound stem with a leading hyphen (`take -> -taka`) is looked up as the headword without the hyphen (`taka`), taken only when that entry has the form record's part of speech. 3,532 form records now resolve (the page said about 3,500); unresolved form records fell from 5,955 to 2,423, and the table gained 1,702 rows that were new to their entry (the rest were already in the table). Twenty rows drawn at random (seed 5) were read and all are correct derived verb forms: `kandamizana` (reciprocal of `kandamiza`), `wekezeka` (stative of `wekeza`), `nyunyia` (applicative of `nyunya`), `nyonywa` (passive of `nyonya`), `daatharika`, `tuhumia`, `staajabisha`, `zindisha`, `hubiriwa`, `temeka`, `malizia`, `dhilia`, `nunulisha`, `fananisha`, `pitika`, `buniana`, `tendesha`, `ozea`, `panganyisha`, `funguliwa`. A test search was added: `kandamizana` finds `kandamiza#verb`.
* **The `X` plural rows are gone.** 59 noun entries (64 source rows: `mama`, `baba`, `malaya`, `Papa`, `ahi`, `mathe`, `kore` ...) carried a plural form row with the literal text `X`, a placeholder. `^X$` in `form_strip` cuts it whole. Rows exactly `X` in the pack: 59 before, 0 after; a search for `x` finds nothing.
* `form_split` for slashes is unchanged (0 forms with `/`).

## What changed in the batch 8 rebuild (2026-12-05)

* **Wikitext residue in glosses is gone.** The old pack had it in the glosses of 556 senses (`[[Appendix:Swahili_noun_classes#...|ki class_((VII))]] inflected form of -a`); the converter's gloss cleaner now handles it (526 source records carried it). Glosses holding `[[`, `]]`, `_((` or `((` in the built pack: 0. Cleaned text reads for example `m class (I)/m class (III)/u class (XI) inflected form of -kubwa` and `ku class subject inflected/ku locative class subject inflected subjunctive of -hasiri`.
* **Slash forms split.** `filters.form_split: {separator: "/"}` turns the 42 form rows that join two spellings without spaces (`-likuwako/-likuwa`, `kawako/kawa`; the locative verbs `wako`, `wapo`, `wamo`) into two rows each with the same tags. Forms containing `/` in the pack: 0.
* **Sexuality senses dropped.** `filters.drop_sense_topics: ["sexuality"]` removed 2 senses (`simikwa`, `simika`: "to have an erection", "to give an erection"); one entry was left with no sense and went with them.
* **Tatoeba code confirmed.** The pack used `swh`, which exists on Tatoeba (4,588 sentences read); `swa` answers 404, so no change.
* `error-` form rows (1,494) are dropped by the always-on rule.

## Limits

* Form-of records that still do not resolve (2,423): targets that are phrases or other words (`si -> or -wamo`, `fara -> fala`, `zuo -> plural of chuo`).
* Tatoeba is small (4,079 usable pairs), so only 16% of the entries have an example.
* IPA and the narrow `[ ]` form come only from `tools/transcribe.py` and `decks/sw/sw-phonetics.yaml`; 17 entries have none. Not reviewed by a native speaker.
* The blocklist is hand-written Swahili stems plus the shared English list; a native reviewer should read a sample.

## Examples and checks

Tatoeba `swh`: 38 of 4,079 pairs blocked, 2,702 linked to an entry, kept only when the English translation says one of the entry's glosses. The audit (`dictionary_validate.py --audit-blocklist`) finds 0 shipped examples hitting the block lists. The pack validator passes with 9 test searches (headwords, a plural form, an infinitive form and a derived verb form on their base word, English glosses).
