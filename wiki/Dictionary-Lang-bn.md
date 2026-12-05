# Dictionary: Bengali (`bn`)

Source of truth: this wiki page. Build notes of the Bengali dictionary pack. First built 2026-12-03 as the proof run of the pipeline ([Dictionary-New-Language](Dictionary-New-Language)); rebuilt 2026-12-04 with a tighter example filter, config only ([tools/dictionary_langs/bn.yaml](https://github.com/aaronified/fluenough/blob/dict/bn-config/tools/dictionary_langs/bn.yaml), branch `dict/bn-config`; pack on branch `dict/bn-pack`, no pull request opened yet). Rules: [Plan-Dictionary](Plan-Dictionary), format [Dictionary-Pack-Format](Dictionary-Pack-Format).

**Status: Sourced: Wiktionary / Tatoeba.** No native review (owner, 2026-12-04: the pack is Wiktionary with Tatoeba content and needs no check).

## Script taken and why

BENGALI script (`scripts: ["BENGALI"]`), the first and only script of the `bn` entry in `assets/languages.yaml`. `filters.forms_in_script: true` drops a form with a letter outside Bengali script. `engines.reading: false` (orchestrator decision, 2026-12-04, from the owner's order that reading fields are in the own script only): the pack has no Latin reading `rd`, so there is no romanised search key. The IPA and the narrow `[ ]` form (from the app's engines) are kept. The test searches that used the Latin reading (`bhāt`, `bhat`) were replaced by form searches (`রাস্তার`, `রাস্তায়` to `রাস্তা`).

## What changed on 2026-12-04

* `examples.tatoeba.require_gloss_match: true`: a Tatoeba sentence is linked to an entry only when its English translation holds a content word of one of the entry's glosses. This removes links to a wrong homograph or sense (see below).
* `examples.block_words` (155 Bengali words), **derived from this data, not invented**: headwords of the Wiktionary extract whose senses are mostly (more than half) tagged vulgar, slur, ethnic-slur or offensive (23 headwords), with their forms; and Bengali tokens that occur at least three times in Tatoeba sentences whose English the shared list refuses and in at least half of their sentences (18 tokens; `অপরাধ` crime, `স্বামীর` husband's and `দুধগুলো` the milks were left out as ordinary words).
* `block_patterns: ["[a-z]", "^tatoeba"]`: a native-side example with a Latin letter is dropped, so every example sentence is in Bengali script only.
* `block_phrases: ["please add the primary text"]` (a Tatoeba placeholder), `skip_pos` as for Telugu (a one-word interjection, particle, determiner, phrase, contraction or postposition is not linked by itself), `sensitive_tags`, `link_tlds`, and the drop form tags `misspelling`, `error-unrecognized-form`, `error-unknown-tag`, `hypercorrect`, `pronunciation-spelling` (all lower case).

## Numbers

| | before (decks-live, 2026-10-30 extract) | after |
|---|---|---|
| Entries | 8,566 | 8,566 |
| Forms rows | 58,672 | 58,655 |
| Index keys | 68,731 | 54,320 |
| Gloss words | 9,864 | 9,864 |
| IPA coverage | 100% | 8,566 of 8,566 (100%), narrow `[ ]` on all; no reading field |
| Tatoeba examples | 3,796 on 1,698 entries | 2,470 on 1,176 entries (2,459 entries with any example) |
| Pack size | 1,664,914 bytes | 1,460,857 bytes (1.39 MiB), 15 files, largest 168,935 bytes |

## Example precision, before and after

I read 40 random Tatoeba examples of each pack (the same shuffle seed) and judged whether the sentence really uses the entry's word in a sense the entry gives.

* **Before (decks-live pack): 4 of 40 wrong, 1 doubtful.** `মত` (opinion) linked to "I want to be as rich as Tom" (the word means "like" there, a sense the entry does not give); `নেশা` (intoxication) to "My hobby is listening to music"; `চর` (a river island) to "Tom slapped Mary" (a different word, `চড়`, slap); `মাইক` (microphone) to "Mike and Ken are friends" (the name Mike). Doubtful: `চিন্তা` (thought, worry) for "plans".
* **After: 0 of 40 wrong.** Every sentence holds the word, and its English says a gloss word.

A sample of 40 is a spot check, not a measure: wrong links remain possible where the English happens to hold a gloss word of another sense.

## What is dropped, and why

| Reason | Count | Examples |
|---|---|---|
| form dropped: not in the language's script | 16978 | baṅla, bhalōbaśa, no-table-tags |
| record dropped: no usable sense | 161 | দুগ্ধ, আর্দ্র, পুটকি |
| sense dropped: tagged rare | 68 | সে, দুধ, দুগ্ধ |
| sense dropped: tagged derogatory | 56 | বাঁদর, গোরু, কুত্তা |
| form not kept: its base word is not an entry | 54 | নয় -> নহে, মই -> মুই |
| sense dropped: tagged obsolete | 45 | কেন, বাঙালি |
| sense dropped: tagged archaic | 40 | আমি, তুমি, তুই |
| sense dropped: tagged vulgar | 34 | ধন, পুটকি |
| example dropped: a blocked word, link or number | 13 | ডিলডো, হাত মারা, বাল |
| sense dropped: tagged misspelling | 5 | কিভাবে, অগ্রনী |
| sense dropped: no gloss | 4 | কুলাঙ্গার, আসিব |
| sense dropped: tagged nonstandard | 3 | মিনিড |
| record dropped: headword not in the language's script | 2 | ॐ, SN |
| sense dropped: tagged offensive | 2 | কালা |
| sense dropped: tagged proscribed | 1 | ইতিমধ্যে |

## Limits and odd things

* The block list knows only what Wiktionary tagged and what the English filter caught; it is not a profanity list for Bengali. A speaker should extend it before examples are shown without review.
* Some forms rows are wrong in the source (the pronoun `তিনি` lists `তিন`, "three", as a form); kept as sourced.

See also: [Dictionary-Queue](Dictionary-Queue) · [Plan-Dictionary](Plan-Dictionary) · [Dictionary-Pack-Format](Dictionary-Pack-Format).
