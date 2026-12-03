# Plan: the Dictionary

Source of truth: this wiki page. Status: **Proposed, nothing built.** The mockup is `docs/mockups/dictionary.html` with its notes `dictionary.md` (PR #1826), which stay until the feature is built.

## Owner's decisions (2026-12-02)

Request: "Also add a dictionary feature. Which will hold all words in the language's wiktionary and other open source resources with the meaning, example, notes, etc. It will have tag pills for learnt and mastered as well. Do a mockup (including where it will sit)."

1. Tab and download: "Separate dictionary tab and download (dictionaries will be generated procedurally by agents, like decks, but with much lesser input and strictly orchestration only)".
2. First languages: "All 1st list ones. It should be code based. The pilot language (do spanish) will define the code, then another test (do Bengali) to see if the code works. Then an agent orchestrates all other languages."
3. Sources: Wiktionary + Wikidata + Tatoeba. CC BY-SA 4.0 on the packs is acceptable.
4. Inflected forms: rows in the base word only, with redirects. A form is searchable and lands on the base word; no separate entries.
5. Pills: "Use the app's word: Known". The status pills are **New, Learning and Known** (the earlier Learnt and Mastered are dropped).

### Decided by default (the owner may override)

- Tab label "Dictionary", with the 10sp label rule and a short-label fallback per language; the tab goes after Progress (Today, Decks, Progress, Dictionary, Settings).
- "Add to My words" is out of the first build.
- Wi-Fi-only download is on by default (a new setting).
- Offline only: no online fallback beyond a link that opens the browser.
- No "Common first" sort in the first build.
- No storage cap: each dictionary's size is shown and the learner can delete it.
- Quality gate: the validator plus a spot-check report for a native reviewer, as deck reviews have.

## Design summary

- **A fifth bottom tab, Dictionary** (`ShellTab.dictionary`), after Progress. The language bar is the same as on Today, Decks and Progress and switches the dictionary; each language remembers its search and pill. At 1.4x on 360 dp a cell is 72 dp and "Dictionary" is 75 px at 11sp, so with five tabs every label is 10sp (68 px); a translation needing under 0.85 of that uses its short label. Checked in Chromium in the mockup.
- **Home:** search (script, romanisation, English), pills All, In my decks, New, Learning, Known, each with a count, sort (A to Z, Your words first), jump to a letter in the language's own order, and a list with headword, reading and IPA, part of speech, a gloss, a source badge, the status pill and a quiet "In a deck" or "Not in any deck" marker.
- **Pills reuse the app's rule, no new thresholds.** `MasteryLevel { fresh, learning, known }` in `lib/core/progress/recent_answers.dart`, read through `RecentAnswers.of(cardId)`: New is `fresh` (in a deck, never answered), Learning is `learning` (answered, not every skill known), Known is `known` (every answered skill's last review right with FSRS recall at least `kKnownRecall`, 0.85, `lib/core/progress/mastery.dart`). They are exclusive: New + Learning + Known = In my decks. A word in no deck has no pill. The entry joins to cards by language and NFC-normalised headword (`card.target` or a `target_scripts` form); a word in several decks takes its best standing, and forms of one word are one word (`Unlocks.baseOf`). Computed on open from the review log; nothing new is stored.
- **Entry** (opens over the tabs like a unit page): headword, speaker (the app's TTS), reading and IPA, part of speech, numbered senses, examples, forms table, notes (including a deck card's stem-change note), origin, related words, the learner's standing with Open the card, a sources and licence footer, and Report a problem.
- **Separate download.** The first run of the tab offers "Download the language dictionary (about N MB)" with size, offline note, the Wi-Fi-only switch, progress and retry. There is no dictionary row in the Decks download flow.
- **Settings, Dictionaries:** a new row next to Languages I'm learning, and a page listing each language's dictionary with size, words, version and date, "Update ready", Delete (asks first, says what stays), the Wi-Fi switch and a check for updates. States: no dictionary yet ("Ask for it" opens the mail app), partial ("N words, still growing"), outdated pack, waiting for Wi-Fi, failed with Try again.

## Data model

One pack per language, built by tools, never typed by hand.

- **Entry = a base word** (lemma) with: headword and its script forms; reading and IPA (from the existing engines); part of speech and gender; **senses** (numbered, each with a gloss and optional tags); **forms table** (the inflections, as rows of the base word); **examples** (the language's own decks first, then Tatoeba, each with translation and its source); **notes** (usage notes; a deck card's stem-change note where one exists); **etymology**; **related words** (synonyms, derived and see-also, as links to other entries); **sources**: per field, the source, its licence, the page link and an "adapted" flag.
- **No entries for inflected forms.** Each form is a row in its base word's table and is also in the search index as a **redirect** (form to base entry): searching a form lands on the base word and says "X is a form of Y".
- **Pack file:** one compact file, entries sorted by the language's collation (sort keys built by the tool, ICU/CLDR), with a **search index** over script, folded romanisation and English glosses plus the redirects, built for the phone to open in under a second without unpacking into the database. A size budget per language fails the build when exceeded.
- **Index entry:** `dictionaries/index.json` beside `decks/` on `decks-live`: language, version (source date), size, hash, word count, state (`complete` or `partial`), its own `min_app`. Generated by a workflow, as the deck index is.
- Entries link to a deck card only through the join above; the pack holds no learner data.

## The code-based pipeline

All tools live in `tools/` as `dictionary_*.py`, with tests in CI. An agent only orchestrates: it runs them, reads their reports, changes the config and reruns. **No agent writes or edits an entry**; unclear or low-confidence items are skipped by the pipeline and listed in a report.

1. `dictionary_fetch.py`: fetch the sources named in the language's config (the Wiktionary wiktextract dump from kaikki.org, Wikidata lexemes, Tatoeba sentences) and record each source's version and licence.
2. `dictionary_convert.py`: convert the extracts to the normalised entry format, applying the config's filters (parts of speech, senses and fields to keep; drop archaic, rare, offensive unless adult content applies, proper nouns, misspellings, entries without a gloss). Forms become rows of the base word and redirects.
3. `dictionary_normalise.py`: script, reading and IPA come from the existing engines (`tools/transcribe.py` for IPA, the language's readings and phonetic rules as `derive_phonetic.py` and `import_phonetic.py` use them), never by hand. Where an engine gives nothing, the field is left empty.
4. `dictionary_validate.py`: the gates (below).
5. `dictionary_build.py`: the pack, its compact search index and the redirects; fails above the size budget.
6. `dictionary_index.py`: the index entry; and a spot-check report (a seeded random sample of entries with source links) for the native reviewer.

**Per-language config** (the only input an agent supplies, reviewed like a deck plan): sources with versions and licences; kept parts of speech, senses and fields; filters; script and reading rules; collation; the size budget; `min_app`.

**Orchestrating agent, must not:** hand-type, edit or "fix" an entry; add a word the tools did not produce; change a tool to make a report pass (a tool bug is its own coder PR); write translations or examples.

### Network constraint (assumption to verify in the pilot)

Agent sessions can reach only GitHub. The source extracts (kaikki.org wiktextract dumps, Wikidata, Tatoeba) are **not reachable from agent sessions**. So the fetch step must run in a **GitHub Actions workflow** (`workflow_dispatch`, input: the language code; the runner has network access) that runs the pipeline and commits or uploads the built pack and its reports as a workflow artifact or a commit on a dictionaries branch, and the agent then reads the reports from GitHub and opens the PR. **This is an assumption**: the pilot must confirm that the runner can download the dumps, that their size fits the runner's time and disk, and where the built pack is stored. If it does not hold, the fallback is the owner running the fetch step and committing the extract's filtered subset, which breaks "agents orchestrate everything" and is to be decided then.

## Language roll-out

1. **Pilot: Spanish** defines the code: the entry format, the pipeline, the config schema and the gates.
2. **Proof: Bengali** is run with only a new config. If it needs code changes, those go back into the pipeline and Spanish is rebuilt.
3. **Then an orchestrating agent runs every other first-list language**, one config each: Telugu, Marathi, Kannada, Assamese, Chinese, Hindustani, Japanese, French and Gujarati. Hindustani's packs and scripts are an open question (below). Languages with no usable source stay "coming soon".

## CI gates

Schema validity of every entry; every headword in the language's script; no duplicate headword plus part of speech; share of entries with a reading and an IPA at or above a per-language threshold; share with a gloss; every field has its source and licence; redirects all resolve to a base entry; size under budget; the pack opens and answers a fixed set of test searches (including a form that lands on its base); a report of what was skipped and why. A native reviewer reads the spot-check report, as deck reviews do; problems become config or tool changes.

## Update cadence

Rebuilt when a newer extract is wanted, about monthly at most; each pack is versioned by source date; an unchanged language is not rebuilt. The app shows "Update ready" with the new size; the old pack keeps working until updated.

## Build phases

| # | Work | Size | Owner |
|---|---|---|---|
| 1 | Entry format, config schema, validator | M | Sonnet |
| 2 | The GitHub Actions workflow and the fetch step; verify the network assumption on Spanish | S to M | Sonnet |
| 3 | Convert and normalise (existing IPA and reading engines) | M | Sonnet |
| 4 | Pack builder, collation keys, search index, redirects, size budget | M | Sonnet |
| 5 | `dictionaries/` on `decks-live`, index generator workflow | S | Sonnet |
| 6 | Spanish pilot run, reports, native review | S | Haiku orchestration |
| 7 | Bengali proof run; fix the code if needed | S to M | Haiku orchestration, Sonnet for fixes |
| 8 | Pack reader and on-device search (pure Dart in `lib/core`) | M | Sonnet |
| 9 | Separate downloader (on the `DeckDownloads` model), Wi-Fi-only setting, Settings Dictionaries page | M | Sonnet |
| 10 | The tab: `ShellTab.dictionary`, five-tab bar and its label rules; home with pills, jump and info sheets; the entry page; the states | M, split in several PRs | Sonnet, simple pieces Haiku |
| 11 | Pill counts and per-entry standing from `RecentAnswers` | S | Sonnet |
| 12 | Sources screen line, a content report subject `entry`, wiki pages, an ADR | S | Sonnet |
| 13 | Roll out the other first-list languages, one config each | S each | Haiku orchestration |

Code PRs go through the usual pull request, CI and one Sonnet review; tests run only in CI. A dictionary PR is separate from deck PRs. Haiku code is guarded and logged as the project rule says.

## Licensing duties

- The packs are published under **CC BY-SA 4.0** (share-alike), kept apart from the app code and the deck licences, which are unaffected. Wikidata lexemes are CC0; Tatoeba is CC BY 2.0 FR and keeps its credit and a link to the contributors.
- Every entry shows source, licence, a link to the original page and an "adapted" note; the Sources screen (`lib/features/settings/sources_page.dart`) and `Sources-and-Attributions` carry the same lines, as they do for `phonetic`.
- The app makes no network call for searching. "Search Wiktionary online" and "View the original" open the browser (`wiktionaryUrl`, `lib/core/decks/wiktionary_link.dart`).

## Out of scope for a first build

Editing entries, the learner's own notes, cross-language search, recordings, a Common first sort (needs a frequency list), adding a word to a deck ("Add to My words", would need private decks), an online fallback, a storage cap, a Dictionary kind in the Decks search results.

## Risks

- The network assumption above does not hold in the runner (size, time, access).
- Source quality varies by language: some have few entries, little IPA or no senses; the partial state and the thresholds exist for this, but a language may stay "coming soon".
- Wiktionary's structure differs by language and by edition (Hindustani is "Hindi" there); the converter needs per-language rules in the config, and Bengali may reveal gaps.
- Pack size and open time on low-end phones (the budget and the search index are the answer; measured in the pilot).
- Collation of Indic scripts (anusvara, nukta, conjuncts) must be right in the sort keys, or the jump list and the order look wrong.
- A share-alike licence on the packs must never leak into app code or deck content; they stay separate files and paths.

## Open questions

1. Is Hindustani one pack for both scripts (Devanagari and Perso-Arabic headwords)?
2. Should a word seen only in sentence decks count towards Learning and Known?
3. Who is the native reviewer of each language's spot-check report, and what share of entries lacking an IPA is acceptable?
4. Should the Wi-Fi-only switch also cover decks?
5. Confirm the defaults above, in particular the tab label and order.

See also: [Plan-Deck-Owned-Data](Plan-Deck-Owned-Data) · [Plan-Lazy-Language-Loading](Plan-Lazy-Language-Loading) · [Sources-and-Attributions](Sources-and-Attributions) · [Deck-Tools](Deck-Tools).
