# Dictionary: Bengali (`bn`)

Source of truth: this wiki page. Build notes of the Bengali dictionary pack. First built 2026-12-03 as the proof run of the pipeline ([Dictionary-New-Language](Dictionary-New-Language)); rebuilt 2026-12-04 with a tighter example filter, config only, and again 2026-12-05 with main's current tools ([tools/dictionary_langs/bn.yaml](https://github.com/aaronified/fluenough/blob/dict/bn-config2/tools/dictionary_langs/bn.yaml), branch `dict/bn-config2`: main's `bn.yaml` plus the 2026-12-04 changes of `dict/bn-config`; pack on branch `dict/bn-pack2`, no pull request opened yet; the 2026-12-04 build is on `dict/bn-pack`). Rules: [Plan-Dictionary](Plan-Dictionary), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

BENGALI script (`scripts: ["BENGALI"]`), the first and only script of the `bn` entry in `assets/languages.yaml`. `filters.forms_in_script: true` drops a form with a letter outside Bengali script. `engines.reading: false` (orchestrator decision, 2026-12-04, from the owner's order that reading fields are in the own script only): the pack has no Latin reading `rd`, so there is no romanised search key. The IPA and the narrow `[ ]` form (from the app's engines) are kept. The test searches that used the Latin reading (`bhāt`, `bhat`) were replaced by form searches (`রাস্তার`, `রাস্তায়` to `রাস্তা`).

## Rebuild of 2026-12-05 (tool PRs #1925 and #1931)

Rebuilt with the current tools (wikitext gloss cleaning, redirect rows through `drop_form_tags`, `error-` rules, block lists applied at build time, the 8-step key fold). The config is main's `bn.yaml` with the changes below of the 2026-12-04 build (`engines.reading: false`, the block list, gloss match, extra drop form tags, form checks); no further change.

* Entries 8,566 (unchanged), forms 58,655 to 58,405, index keys 54,320 to 54,073, Tatoeba examples 2,470 to 2,468 on 1,180 entries (was 1,176), entries with any example 2,459 to 2,455, pack 1,460,857 to 1,460,439 bytes, 15 files, largest 168,625. The fewer forms follow the new "combining mark after a space" rule (255 notation fragments such as `মুখ ে`, `শিশ্ন ে`, now dropped and counted). Redirect rows now go through `drop_form_tags` too: 25 `pronunciation-spelling` and 2 `hypercorrect` redirects (`কেও -> কেউ`, `গরু -> গোরু`) are dropped and counted.
* New skip reasons: "form dropped: a combining mark after a space (notation fragment)" (255), "form not kept: its sense is tagged pronunciation-spelling / hypercorrect" (25 and 2), "sense tag removed: an error- tag" (14: `আজি: error-unknown-tag`, `কালি: error-unknown-tag`), "example dropped: a blocked word, link or number" (16, Wiktionary's own examples, such as `ডিলডো`, `কন্ডম`, `হাত মারা`). No "gloss holds unparsed markup".
* "form not kept: its base word is not an entry": 54, as before; no `target_fold` needed.
* `--audit-blocklist` on the new pack: 0 examples hit the block lists. All 7 test searches pass.

## What changed on 2026-12-04

* `examples.tatoeba.require_gloss_match: true`: a Tatoeba sentence is linked to an entry only when its English translation holds a content word of one of the entry's glosses. This removes links to a wrong homograph or sense (see below).
* `examples.block_words` (155 Bengali words), **derived from this data, not invented**: headwords of the Wiktionary extract whose senses are mostly (more than half) tagged vulgar, slur, ethnic-slur or offensive (23 headwords), with their forms; and Bengali tokens that occur at least three times in Tatoeba sentences whose English the shared list refuses and in at least half of their sentences (18 tokens; `অপরাধ` crime, `স্বামীর` husband's and `দুধগুলো` the milks were left out as ordinary words).
* `block_patterns: ["[a-z]", "^tatoeba"]`: a native-side example with a Latin letter is dropped, so every example sentence is in Bengali script only.
* `block_phrases: ["please add the primary text"]` (a Tatoeba placeholder), `skip_pos` as for Telugu (a one-word interjection, particle, determiner, phrase, contraction or postposition is not linked by itself), `sensitive_tags`, `link_tlds`, and the drop form tags `misspelling`, `error-unrecognized-form`, `error-unknown-tag`, `hypercorrect`, `pronunciation-spelling` (all lower case).

## Numbers

| | before (decks-live, 2026-10-30 extract) | after |
|---|---|---|
| Entries | 8,566 | 8,566 |
| Forms rows | 58,672 | 58,655 (2026-12-05: 58,405) |
| Index keys | 68,731 | 54,320 (2026-12-05: 54,073) |
| Gloss words | 9,864 | 9,864 |
| IPA coverage | 100% | 8,566 of 8,566 (100%), narrow `[ ]` on all; no reading field |
| Tatoeba examples | 3,796 on 1,698 entries | 2,470 on 1,176 entries (2,459 entries with any example); 2026-12-05: 2,468 on 1,180 (2,455 with any example) |
| Pack size | 1,664,914 bytes | 1,460,857 bytes (1.39 MiB), 15 files, largest 168,935 bytes; 2026-12-05 rebuild: 1,460,439 bytes, largest 168,625 |

## Example precision, before and after

I read 40 random Tatoeba examples of each pack (the same shuffle seed) and judged whether the sentence really uses the entry's word in a sense the entry gives.

* **Before (decks-live pack): 4 of 40 wrong, 1 doubtful.** `মত` (opinion) linked to "I want to be as rich as Tom" (the word means "like" there, a sense the entry does not give); `নেশা` (intoxication) to "My hobby is listening to music"; `চর` (a river island) to "Tom slapped Mary" (a different word, `চড়`, slap); `মাইক` (microphone) to "Mike and Ken are friends" (the name Mike). Doubtful: `চিন্তা` (thought, worry) for "plans".
* **After: 0 of 40 wrong.** Every sentence holds the word, and its English says a gloss word.

A sample of 40 is a spot check, not a measure: wrong links remain possible where the English happens to hold a gloss word of another sense.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 16978 | baṅla, bhalōbaśa, no-table-tags, bn-conj-cac-cec |
| form dropped: a combining mark after a space (notation fragment) | 255 | মুখ ে, জন্মদিন ে, ছাত্র ী, শিশ্ন ে |
| record dropped: no usable sense | 161 | দুগ্ধ, আর্দ্র, পুটকি, পুটকিচুদা |
| sense dropped: tagged rare | 68 | সে, দুধ, দুধ, দুগ্ধ |
| sense dropped: tagged derogatory | 56 | বাঁদর, গোরু, কুত্তা, শয়তান |
| form not kept: its base word is not an entry | 54 | নয় -> নহে, খ্রিস্ট ধর্ম -> খ্রিস্টধর্ম, মই -> মুই, মোক -> মুই |
| sense dropped: tagged obsolete | 45 | কেন, বাঙালি, বাঙালি, মূত্রনালী |
| sense dropped: tagged archaic | 40 | আমি, তুমি, তুই, পহু |
| sense dropped: tagged vulgar | 34 | ধন, পুটকি, পুটকিচুদা, পুটকিচুদা |
| form not kept: its sense is tagged pronunciation-spelling (filters.drop_form_tags) | 25 | কেও -> কেউ, ঠ্যাং -> ঠেং, খীর -> ক্ষীর, পায়েস -> পায়স |
| example dropped: a blocked word, link or number | 16 | ডিলডো, কন্ডম, হাত মারা, মাল ফেলা |
| sense tag removed: an error- tag | 14 | আজি: error-unknown-tag, কালি: error-unknown-tag, কালি: error-unknown-tag, বাহির: error-unknown-tag |
| sense dropped: tagged misspelling | 5 | কিভাবে, অন্ডকোষ, অগ্রনী, অগ্রনী |
| sense dropped: no gloss | 4 | কুলাঙ্গার, আসিব, রাহাত, নগদ |
| sense dropped: tagged nonstandard | 3 | মিনিড, মিথ্যুক, মিথ্যুক |
| record dropped: headword not in the language's script | 2 | ॐ, SN |
| sense dropped: tagged offensive | 2 | কালা, গলাত দাও দেওয়া |
| form not kept: its sense is tagged hypercorrect (filters.drop_form_tags) | 2 | গরু -> গোরু, মতি -> মোতি |
| sense dropped: tagged proscribed | 1 | ইতিমধ্যে |

## Limits and odd things

* The block list knows only what Wiktionary tagged and what the English filter caught; it is not a profanity list for Bengali. A speaker should extend it before examples are shown without review.
* Some forms rows are wrong in the source (the pronoun `তিনি` lists `তিন`, "three", as a form); kept as sourced.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).

## Batch 4 rebuild (2026-12-05, tool PR #1936)

Rebuilt with main's tools after tool PR #1936 (template-leak rows, residue cleaners), config unchanged (still `dict/bn-config2`, [PR #1934](https://github.com/aaronified/fluenough/pull/1934)); pack on branch `dict/bn-pack4`, no pull request.

| | Before (batch 2 rebuild) | After (batch 4) |
|---|---|---|
| Entries | 8,566 | 8,566 |
| Forms rows | 58,405 | 58,359 |
| Index keys | 54,073 | 54,030 |
| Tatoeba examples | 2,468 on 1,180 entries (2,455 with any example) | 2,468 on 1,180 entries (2,455 with any example) |
| IPA | 8,566 of 8,566 (100%) | 8,566 of 8,566 (100%) |
| Pack size | 1,460,439 bytes | 1,459,644 bytes (15 files, largest 168,541) |
| Audit hits | 0 | 0 |

What changed: 62 form rows with a template leak (`চেষ্টা {{{3}}}ো`, `{{{3}}}ে`, in the entries of the verb noun `চেষ্টা` and 17 more) are dropped and counted ("form dropped: a template leak"); the pack holds no `{{` or `}}` any more. One etymology (`ডাল`) was cleaned of template remnants. Nothing else moved.
