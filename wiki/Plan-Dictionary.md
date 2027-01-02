# Plan: the Dictionary

Source of truth: this wiki page. Final state (2026-12-06): the dictionary rollout is done and its sessions are archived; about 66 packs are live on `decks-live` under `dictionaries/`, shipped in 0.14.0 (Words tab) and 0.15.0 (alphabet rail, Matched in decks). Per-language status, skipped languages and open items are on [Dictionary-Queue](Dictionary-Queue). Status at the pilot: **the pipeline and the pack format are built (Spanish pilot, 2026-12-03; format in [Dictionary-Pack-Format](Dictionary-Pack-Format), tools `tools/dictionary_*.py`, config `tools/dictionary_langs/es.yaml`); the app side is built (core reader and installer in `lib/core/dictionary/`, PR 1; the Words tab, entry page and Settings, Dictionaries page, PR 2).** The mockup (`docs/mockups/dictionary.html` and `dictionary.md`, PR #1826) is removed now that the feature is built. Defaults chosen in the build: the list has one order (the language's own, A to Z), with no sort control and no source badge; "jump to a letter" starts the list from that letter; the list and entry show a deck's standing through the card join of every deck; the entry page lists the learner's deck cards by meaning only.

## Owner's decisions (2026-12-02)

Request: "Also add a dictionary feature. Which will hold all words in the language's wiktionary and other open source resources with the meaning, example, notes, etc. It will have tag pills for learnt and mastered as well. Do a mockup (including where it will sit)."

1. Tab and download: "Separate dictionary tab and download (dictionaries will be generated procedurally by agents, like decks, but with much lesser input and strictly orchestration only)".
2. First languages: "All 1st list ones. It should be code based. The pilot language (do spanish) will define the code, then another test (do Bengali) to see if the code works. Then an agent orchestrates all other languages."
3. Sources: Wiktionary + Wikidata + Tatoeba. CC BY-SA 4.0 on the packs is acceptable.
4. Inflected forms: rows in the base word only, with redirects. A form is searchable and lands on the base word; no separate entries.
5. Pills: "Use the app's word: Known". The status pills are **New, Learning and Known** (the earlier Learnt and Mastered are dropped).

### More owner answers (2026-12-03)

6. Hindustani is **one pack for both scripts** (Devanagari and Perso-Arabic headwords). Each entry has a headword forms list holding both; both scripts are in the search index, so a search in either finds the entry; the list and entry show the headword in the learner's script with the other form beside the reading, and the reading follows the deck convention (Latin).
7. Known and Learning count a word if it appears in **any deck** of that language (core, sentence, reading, culture, any kind), not only core decks: the join to cards uses every deck's cards of the language.
8. **No Wi-Fi-only switch.** Owner: "The downloads are puny anyway." Download, progress and stopped with Try again stay.
9. **Reviewers and IPA** (decided default, no question): the reviewers are the same native-speaker reviewers who check the deck review queues, shown a short spot-check sample sheet per language (about 50 random entries) after each pack build; a language nobody has reviewed ships marked "not yet reviewed", as decks do. There is **no IPA threshold**: source IPA (Wiktionary's) is never trusted or copied; every IPA and reading in a pack comes from the app's own engines (`tools/transcribe.py` and the registered engines), and an entry whose engine output cannot be produced ships without IPA and is listed in the build report.
10. **Tab label "Words" in every language** (not "Dictionary"). The 10sp label rule and the short-label fallback are dropped: "Words" fits at the normal size. The tab's icon stays a book; page titles inside the tab may still say Dictionary.
11. **Order: Today, Decks, Words, Progress, Settings.**
12. Owner, verbatim: "only change: the language will be the ratchet already available in the app." **Interpreted as** (the owner may correct): the Words tab uses the app's existing language bar, the detent wheel at the top of Today, Decks and Progress (`lib/ui/widgets/language_bar.dart`, `LanguageBar`), exactly as it is, with its tap menu; no new or custom language control. "Ratchet" is not a word in the repo; the wheel clicks from language to language at detents with a haptic tick, which is the closest match.
13. **Timing:** the dictionary tool pipeline starts **after the bug-fix PRs have merged** (owner decision). Nothing in the build phases below starts before that.

### Decided by default (the owner may override)

- "Add to My words" is out of the first build.
- Offline only: no online fallback beyond a link that opens the browser.
- No "Common first" sort in the first build.
- No storage cap: each dictionary's size is shown and the learner can delete it.
- Quality gate: the validator plus the spot-check sheet described in answer 9.

### Owner order: first-list dictionaries, own script only (2026-12-04)

Owner, 2026-12-04, verbatim: "Stop deck work after the current ones complete. Instead do the dictionaries of all first list languages first. And remember, even when script is not learnt, the dictionary will be in the language's script only. All meanings in english. If a language has two scripts, the dictionary will be in the first script (like devnagari for Hindustani)."

Rules that follow (the ordering below, and the pause of deck work it set, were replaced on 2026-12-06: the dictionaries are built and deck work restarted, see [Owner-Decisions-History](Owner-Decisions-History)):

- **Order:** Hindustani, Marathi, Telugu, Kannada, Assamese, Gujarati, Chinese (Mandarin), Japanese, French; then a Bengali follow-up (`block_words` and `require_gloss_match` as Spanish has, rebuilt so example sentences are precise; the pack stays "Not yet checked by a native speaker" until a reviewer signs). Spanish and Bengali packs already exist. Deck work stopped once the current decks completed (until 2026-12-06).
- **Own script only.** Headwords and forms are in the language's own script, whether or not the learner has learnt it. No romanised headword and no romanised search-only entry. Glosses and part-of-speech labels are in English.
- **Two scripts: the first script** of the language entry in `assets/languages.yaml` (Hindustani: Devanagari; the Perso-Arabic (Urdu) script is not a headword or a form). **This replaces answer 6 above** (one pack holding both scripts) for the Hindustani pack. Chinese: the first listed script only (Simplified); Traditional is not a headword. Japanese: standard orthography (kanji and kana mixed) with the kana reading as the reading field; no romaji.
- **All scripts on the entry** (owner, 2026-12-04, relayed by the orchestrator session: "Dictionary entries will have all scripts, btw."). The headword stays in the first script; each entry also carries its spelling in every other script of the language entry in `assets/languages.yaml` as other forms (Hindustani: the Perso-Arabic (Urdu) spelling; Chinese: the other of Simplified and Traditional). Search matches any of them. The other-script spelling must be sourced (Wiktionary data), never transliterated or generated; where none is sourced the entry has none. Romanisation is not a script and is not added. This corrects the "Perso-Arabic is not a form" and "Traditional is not a headword" wording above: those scripts are not the headword, but they are forms. Glosses stay English.
- Each language's page says which script was taken and why. Sources, licences, and the no-invention rule are unchanged: nothing is invented; what cannot be sourced is dropped with a one-line reason.
- Open question (reported to the orchestrator): the Latin reading field `rd` of the pack format is a derived field, not a headword; the order says reading fields are in the language's own script, so new packs set `reading: false` unless the owner confirms the Latin reading stays.

### Owner order: dictionary packs need no review (2026-12-04)

Owner, 2026-12-04, verbatim (relayed by the orchestrator session): "And since the dictionary is basically wikitionary with tatoeba content, it need not be checked or verified and related info in the decks can also be marked verified (with source as wiki or tatoeba)."

- Dictionary packs need no native-speaker or reviewer check. A pack's status is **Sourced: Wiktionary / Tatoeba**, shown with its licence and attribution; it is never shown as "checked by a native speaker", and no page claims a check that did not happen. This replaces the "not yet reviewed" marking of answer 9 for packs (the spot-check sheet stays as a build aid, not a sign-off).
- Sourced does not mean unfiltered: the block lists, `require_gloss_match`, once-preference and the safety tag sets stay.
- Related deck fields exactly backed by a pack entry may be marked verified with source `wiktionary` or `tatoeba`: its design page `Plan-Dictionary-Verified-Decks` does not exist yet (the link was broken, removed 2026-12-06); no tool is built until the owner says.

### Owner order: an English dictionary, and other meaning languages later (2027-01-01)

Owner: "Add an english dictionary as well." then "The dictionary will have english meanings for now." and "Later, we will populate other languages as well, but not translations. Only whatever exists officially on Wiktionary (e.g. english words in hindi/bengali or whatever). Or we will have separate open sources for x to y dictionaries." and "Add these as issues. We will close as PRs merge (which will happen much later)."

- English dictionary with English meanings: #2625.
- Meanings in other languages only where Wiktionary itself has them, with no translating of our own: #2626 (after #2625).
- Open sources for dictionaries from one language to another: #2627. Its research is reviewed by the owner before it goes in.

**How the English pack is built** (`tools/dictionary_langs/en.yaml`, choices of the build, the owner may override): the most common words of English ("Which words go in" below), not the whole of Wiktionary, so that the download stays with the other large packs; meanings and usage examples from English Wiktionary; example sentences from Tatoeba by contributors who say they are native speakers; no proper nouns except the month names, and no multi-word entries; a short list of slurs and obscenities left out whole (`filters.drop_words`); no pronunciation, because `tools/transcribe.py` has no English engine and source IPA is never copied. The format's monolingual and word-list options are in [Dictionary-Pack-Format](Dictionary-Pack-Format).

### Which words go in (owner, 2027-01-02)

The first English pack (2027-01-01) chose its words with the word list of the wordfreq 3.1.1 release. wordfreq's current repository says it must not be used in projects developed with generative AI, and Fluenough is developed with generative AI. Asked "Should I replace wordfreq and republish the rebuilt English dictionary?", the owner answered: **"Yes. Then release."** (2027-01-02). The word list was replaced and the pack rebuilt; nothing is taken from wordfreq any more.

Two lists are ranked together, by the product of a word's two counts, so that neither alone decides: one of everyday speech and one of writing.

`sources.frequency.also` keeps words by name: contractions, a few abbreviations, and everyday words, taken from lists written by category and from base words whose inflected forms rank high. No word is added there because the first pack had it: that would bring wordfreq's choice back in.

| List | What it counts | Licence, read at its publisher's page | Version used |
|---|---|---|---|
| [FrequencyWords](https://github.com/hermitdave/FrequencyWords) by Hermit Dave | Film and television subtitles: OpenSubtitles 2018 of the OPUS collection | "MIT License for code. CC-by-sa-4.0 for content." ([README](https://github.com/hermitdave/FrequencyWords/blob/525f9b560de45753a5ea01069454e72e9aa541c6/README.md)) | `content/2018/en/en_full.txt` at commit `525f9b560de45753a5ea01069454e72e9aa541c6` (2022-02-07) |
| [Google Books Ngram datasets](https://storage.googleapis.com/books/ngrams/books/datasetsv3.html) by Google | English books, 1-grams, the years 2000 to 2019 | "licensed under a Creative Commons Attribution 3.0 Unported License" | version 20200217, 1-gram files 6 to 23 of 24 (files 0 to 5 have no word in Latin letters) |

Neither publisher's page or repository says anything against use in AI-developed projects (read 2027-01-02). OPUS gives the subtitles the licence of their source and asks for a link to <http://www.opensubtitles.org/> ([its release notes](https://github.com/Helsinki-NLP/OPUS/blob/master/corpus/OpenSubtitles/v2018/README)); the pack's notice has the link and the paper OPUS asks to have cited. opensubtitles.org and opus.nlpl.eu could not be read from the build environment, so the subtitle site's own terms have not been read. Only the ranking is used: no count is in the pack.

Not used: the Leipzig corpora and the New General Service List (their sites could not be read, so the licences are unchecked); SUBTLEX (no licence found at its publisher); Wikipedia counts (encyclopaedic words); English Fiction 1-grams or subtitles alone (too few formal and modern words); Tatoeba counts (too small); lists under non-commercial or no-derivatives licences.

## Design summary

- **A fifth bottom tab, Words** (`ShellTab` gains a `words` value; a book icon), between Decks and Progress: Today, Decks, Words, Progress, Settings. The language is the app's own language bar, unchanged: the wheel with its centre pill, turning at detents with a tick, and its tap menu of every language; `LanguageBarScreen` gains `words`. It switches the learning language for all tabs, and each language keeps its own search and pill on this tab. The bar says nothing about dictionaries: a language's dictionary state (not downloaded, downloading, coming soon, still growing, update ready) is on the tab's own first-run states and in Settings, Dictionaries. At 1.4x on 360 dp a cell is 72 dp and the longest label, "Progress", is 67 px, so every label fits at the normal size with at least 8 px between neighbours; checked in Chromium in the mockup. The page inside the tab is titled Dictionary.
- **Home:** search (script, romanisation, English), pills All, In my decks, New, Learning, Known, each with a count, sort (A to Z, Your words first), jump to a letter in the language's own order, and a list with headword, reading and IPA, part of speech, a gloss, a source badge, the status pill and a quiet "In a deck" or "Not in any deck" marker.
- **Pills reuse the app's rule, no new thresholds.** `MasteryLevel { fresh, learning, known }` in `lib/core/progress/recent_answers.dart`, read through `RecentAnswers.of(cardId)`: New is `fresh` (in a deck, never answered), Learning is `learning` (answered, not every skill known), Known is `known` (every answered skill's last review right with FSRS recall at least `kKnownRecall`, 0.85, `lib/core/progress/mastery.dart`). They are exclusive: New + Learning + Known = In my decks. A word in no deck has no pill. The entry joins to cards by language and NFC-normalised headword (`card.target` or a `target_scripts` form); the join uses every deck's cards of the language, whatever the deck kind; a word in several decks takes its best standing, and forms of one word are one word (`Unlocks.baseOf`). Computed on open from the review log; nothing new is stored.
- **Entry** (opens over the tabs like a unit page): headword, speaker (the app's TTS), reading and IPA, part of speech, numbered senses, examples, forms table, notes (including a deck card's stem-change note), origin, related words, the learner's standing with Open the card, a sources and licence footer, and Report a problem.
- **Separate download.** The first run of the tab offers "Download the language dictionary (about N MB)" with size, offline note, progress and retry. There is no dictionary row in the Decks download flow.
- **Settings, Dictionaries:** a new row next to Languages I'm learning, and a page listing each language's dictionary with size, words, version and date, "Update ready", Delete (asks first, says what stays), and a check for updates. States: no dictionary yet ("Ask for it" opens the mail app), partial ("N words, still growing"), outdated pack, failed with Try again.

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

### Network: tested and verified (2026-12-03)

The owner asked "Test it". From an agent session on 2026-12-03:

| Source | Result |
|---|---|
| kaikki.org | HTTP 200. Spanish JSONL extract 1,119,672,965 bytes (1.1 GB); Bengali 40,392,785 bytes (40 MB). Last-Modified for Spanish 2026-10-30 (kaikki regenerates the dumps monthly). |
| dumps.wikimedia.org | HTTP 200. Wikidata lexemes `latest-lexemes.json.bz2`: 497,650,322 bytes (498 MB). |
| www.wikidata.org, en.wiktionary.org, raw.githubusercontent.com | HTTP 200. |
| Wikidata query API | HTTP 429 (rate-limited) on a probe: **use the bulk dumps, not the live API**. |
| Tatoeba | **Blocked** by the agent network allowlist (403 "no rule allows this host"). The orchestrator added `tatoeba.org` and `downloads.tatoeba.org` to the environment's allowed hosts; `downloads.tatoeba.org/exports/sentences.tar.bz2` then answered 200 (220,214,759 bytes, 220 MB). |

The earlier assumption that only GitHub is reachable is **replaced: the network assumption is verified.** Consequences:

- The fetch step can run **inside an agent session or in a GitHub Actions run** (`workflow_dispatch`, language as input): both reach the sources.
- **Tatoeba needs the environment change.** It was done for the owner's personal environment; any other environment, and any CI runner that fetches Tatoeba, needs `tatoeba.org` and `downloads.tatoeba.org` allowed too.
- **Stream, never store.** The Spanish file is 1.1 GB and the working disk is limited: `dictionary_fetch.py` streams each download through the converter and keeps only the extracted per-language subset. A whole dump is never committed to the repo or kept on disk.
- The Spanish pilot must **measure converter time and memory** on the full file (line by line, constant memory) before the other languages are planned.
- **Record the dump date in the pack** (the `Last-Modified` or dump date of each source) and in the index entry. Dumps regenerate monthly, so a pack's source date says how fresh it is and drives the update cadence; the fetch step can skip a rebuild when the date has not changed.
- Wikidata and Tatoeba are bulk files too (498 MB and 220 MB): stream them once and keep only the rows for the languages being built.

## Language roll-out

1. **Pilot: Spanish** defines the code: the entry format, the pipeline, the config schema and the gates.
2. **Proof: Bengali** is run with only a new config. If it needs code changes, those go back into the pipeline and Spanish is rebuilt.
3. **Then an orchestrating agent runs every other first-list language**, one config each: Telugu, Marathi, Kannada, Assamese, Chinese, Hindustani, Japanese, French and Gujarati. Hindustani's packs and scripts are an open question (below). Languages with no usable source stay "coming soon".

## CI gates

Schema validity of every entry; every headword in the language's script; no duplicate headword plus part of speech; share with a gloss; every field has its source and licence; redirects all resolve to a base entry; size under budget; the pack opens and answers a fixed set of test searches (including a form that lands on its base); a report of what was skipped and why. There is no IPA threshold: source IPA is never copied, and an entry whose engine gives none ships without and is listed in the report. A native reviewer reads the spot-check sheet (about 50 entries) as deck reviews do; problems become config or tool changes.

## Update cadence

Rebuilt when a newer extract is wanted, about monthly at most; each pack is versioned by source date; an unchanged language is not rebuilt. The app shows "Update ready" with the new size; the old pack keeps working until updated.

## Build phases

Start: after the bug-fix PRs have merged (answer 13).

| # | Work | Size | Owner |
|---|---|---|---|
| 1 | Entry format, config schema, validator | M | Sonnet |
| 2 | The streaming fetch step (agent session or a GitHub Actions workflow); measure converter time and memory on the full Spanish file | S to M | Sonnet |
| 3 | Convert and normalise (existing IPA and reading engines) | M | Sonnet |
| 4 | Pack builder, collation keys, search index, redirects, size budget | M | Sonnet |
| 5 | `dictionaries/` on `decks-live`, index generator workflow | S | Sonnet |
| 6 | Spanish pilot run, reports, native review | S | Haiku orchestration |
| 7 | Bengali proof run; fix the code if needed | S to M | Haiku orchestration, Sonnet for fixes |
| 8 | Pack reader and on-device search (pure Dart in `lib/core`) | M | Sonnet |
| 9 | Separate downloader (on the `DeckDownloads` model), Settings Dictionaries page | M | Sonnet |
| 10 | The tab: `ShellTab.words`, the fifth destination and `LanguageBarScreen.words`; home with pills, jump and info sheets; the entry page; the states | M, split in several PRs | Sonnet, simple pieces Haiku |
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

- The Spanish file (1.1 GB) is slow or memory-hungry to convert; measured in the pilot, with streaming as the design.
- Tatoeba is blocked in any environment that has not allowed its hosts.
- Source quality varies by language: some have few entries, little IPA or no senses; the partial state and the thresholds exist for this, but a language may stay "coming soon".
- Wiktionary's structure differs by language and by edition (Hindustani is "Hindi" there); the converter needs per-language rules in the config, and Bengali may reveal gaps.
- Pack size and open time on low-end phones (the budget and the search index are the answer; measured in the pilot).
- Collation of Indic scripts (anusvara, nukta, conjuncts) must be right in the sort keys, or the jump list and the order look wrong.
- A share-alike licence on the packs must never leak into app code or deck content; they stay separate files and paths.

## Open questions

None blocks the build. The defaults above stand unless the owner overrides them (and the reading of "ratchet" in answer 12).

See also: [Plan-Deck-Owned-Data](Plan-Deck-Owned-Data) · [Plan-Lazy-Language-Loading](Plan-Lazy-Language-Loading) · [Sources-and-Attributions](Sources-and-Attributions) · [Deck-Tools](Deck-Tools).
