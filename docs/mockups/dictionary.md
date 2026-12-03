# Dictionary: self-check, data design and notes

Companion to `dictionary.html`. Owner request (2026-12-02): "Also add a dictionary feature. Which will hold all words in the language's wiktionary and other open source resources with the meaning, example, notes, etc. It will have tag pills for learnt and mastered as well. Do a mockup (including where it will sit)."

Owner decisions (2026-12-02):
- "Separate dictionary tab and download (dictionaries will be generated procedurally by agents, like decks, but with much lesser input and strictly orchestration only)".
- First languages: "All 1st list ones. It should be code based. The pilot language (do spanish) will define the code, then another test (do Bengali) to see if the code works. Then an agent orchestrates all other languages."
- Sources: Wiktionary + Wikidata + Tatoeba; CC BY-SA 4.0 on the packs is acceptable.
- Inflected forms: rows in the base word only, with redirects: a form is searchable and lands on the base word; no separate entries.
- Pills: "Use the app's word: Known". The pills are **New, Learning and Known**.

**Decided by default (the owner may override):** the tab label "Dictionary" with the 10sp rule and a short-label fallback, after Progress; "Add to My words" is out of the first build; offline only apart from the browser link; no "Common first" sort in the first build; no storage cap, with the size shown per dictionary and Delete offered; quality gates are the validator plus a spot-check report for a native reviewer, as deck reviews have.

The full plan is `wiki/Plan-Dictionary.md`. Nothing is built. Example words, counts and sizes are illustrative, not read from a pack; the data tool measures the real ones.

Controls: theme, highlight (what is new on existing screens; the Dictionary screens are all new), tab label, tab order, sort, and which entry is shown. The pills and the search box on the two live home frames work.

## 1. Where it sits: its own tab

A fifth bottom tab, **Dictionary**, with a book icon (`ShellTab` gains `dictionary`; `NavigationBar` gets a fifth destination).

**Order: Today, Decks, Progress, Dictionary, Settings.** Why: Today, Decks and Progress are the learner's loop and keep their places and muscle memory; only Settings moves from fourth to fifth, and Settings stays last as the app's convention. Dictionary is a reference tool, so it sits after the loop and before the settings. The alternative (after Decks, tweak "After Decks") puts it next to the content it explains but moves Progress and Settings; not recommended.

**Language bar:** the tab shows the same language bar as Today, Decks and Progress, tied to the same current language. Switching language there switches the dictionary and the sheet says what each language's dictionary is: on this phone, update ready, still growing, coming soon, or not on this phone. Each language remembers its own search text and pill. Only languages the learner learns are listed (cross-language search is out of scope).

**The bar at 1.4x on 360 dp (frame 1d).** A cell is 72 dp. Measured in Chromium at 1.4x, "Dictionary" is 75 px wide at the usual 11sp label, so it overflows its cell and touches "Progress". Proposed fix, three rules:
1. With five tabs, every label is set at 10sp (0.91 of the usual): "Dictionary" is then 68 px in a 72 px cell, "Progress" 61 px, with a visible gap, and nothing wraps or clips.
2. A translation whose label would need less than 0.85 of the size (Spanish "Diccionario" needs 0.81; German "Wörterbuch" about 0.78) uses a short label supplied with the translation (Palabras, Wörter). English could use the short label "Words" as well (tweak); the long label is kept because "Words" is also the name of the cards tab in search.
3. Cells stay 72 dp wide, the icon and its pill 48 dp, so every target is at least 48 px. The app is English only today (#46), so rule 2 is future-proofing; Hindi (शब्दकोश) fits without shrinking.
Checked in Chromium, light and dark, in English, Spanish, Hindi and the short English label: no label outside its cell, none clipped or wrapped, no overlap, no horizontal scroll.

Considered and not chosen (kept as small frames): a row under search on Decks (two taps from Today, and it would have shared Decks' download flow) and a card on Progress (Progress is about the learner, the dictionary about the language). Optional follow-up, not in the first build: a Dictionary kind in the Decks search results tabs.

## 2. Screens

1. Placement: the bar on Decks, the tab's first look, the language sheet, the bar in three languages, the two rejected placements.
2. Home: search (script, romanisation, English), five filter pills with counts, sort, jump to a letter in the language's own order (a 4-column grid of 48 px cells), a list with headword, reading and IPA, part of speech, a one-line gloss, a source badge, the status pill and a quiet "In a deck" or "Not in any deck" marker. The info button explains the pills.
3. Entry (opens over the tabs, like a unit page): headword, speaker (the app's TTS), reading and IPA with the info dot, part of speech, numbered meanings, examples (your decks first, then open sources), forms table, notes (including the deck card's stem-change note), origin, related words, the learner's standing with Open the card (a word in no deck has no label and no action in the first build), a sources and licence footer and Report a problem.
4. The tab's own states: first run (download with size, offline note, licence), downloading, stopped with Try again, opening, no dictionary for this language yet (Ask for it opens the mail app, as content reports do; nothing is sent from the app), a small dictionary offered, partial and "still growing", a newer pack (an "Update ready" pill and a banner, the old pack keeps working), no results with a browser-only Wiktionary link, an inflected form pointing to its base word.
5. Settings: a new row **Dictionaries** next to Languages I'm learning (`settings_page.dart` lists section rows: Languages, Activities, Look, and so on). The page lists every language with its size, words, version and date, an update pill and button, Delete (which asks first and says what stays), a check for updates and a link to Sources. There is no dictionary row in the Decks download flow or in Languages I'm learning: the two downloads are separate. There is no Wi-Fi-only switch: the owner decided the downloads are puny anyway.
6. Light and dark pair, and a worst case at 1.4x.

## 3. What the pills mean (no new thresholds)

The app already has one rule of known, and the pills reuse it.

- **Source of truth:** `MasteryLevel { fresh, learning, known }` in `lib/core/progress/recent_answers.dart`, read through `RecentAnswers.of(cardId)` (the unlock gate's `Unlocks.isWordKnown` is `level == known`). Deck and unit chips already show it through `masteryName` (`lib/features/decks/path_parts.dart`): New, Learning n%, Known.
- **Known** = `MasteryLevel.known`: every skill the card has been answered in is known, where a skill is known when its last review was right and FSRS predicted at least `kKnownRecall` (0.85) recall then (`leavesKnown`, `lib/core/progress/mastery.dart`). The info sheet reuses the text of `unitKnownMeans`.
- **Learning** = `MasteryLevel.learning`: answered at least once (`AppState.isTaught`), not yet known.
- **New** = `MasteryLevel.fresh` for a word that is in a deck. A word in no deck has no label.
- The three are exclusive, so New + Learning + Known = In my decks (996 + 214 + 96 = 1,306 in the Hindustani example). "In my decks" is a membership filter, not a standing.
- These are the app's own words, so the dictionary matches the deck and unit chips (the owner chose Known over Mastered).
- **Any deck counts** (owner, 2026-12-03): the join uses every deck's cards of the language (core, sentence, reading, culture, any kind), not only core decks, so New, Learning and Known and "In my decks" count a word that appears in any of them.
- Join: dictionary entry to card by language, then NFC-normalised headword equal to `card.target` or a `target_scripts` form (Hindustani's Urdu script). A word in several decks takes its best standing, and forms of one word are one word, as `Unlocks.baseOf` treats them. Computed on open from the review log; nothing new is stored.

**Hindustani is one pack for both scripts** (owner, 2026-12-03). An entry's headword forms list holds the Devanagari and the Perso-Arabic (Urdu) form; both are in the search index, so a search in either script finds the same entry (frame 2h: کتاب finds किताब). The list and the entry show the headword in the learner's script (tweak "Hindustani script") with the other form beside the reading; the reading is Latin by the deck convention, the jump letters follow the learner's script. The card join uses `card.target` or `target_scripts`.

## 4. How dictionaries are made: procedurally, by orchestration only

The owner's model: like decks, dictionaries are generated by agents, but with much less input, and the agents only orchestrate. **No agent writes or edits an entry.** An entry exists only if a deterministic tool produced it from an open source.

**The pipeline, per language (all tools in `tools/`, tested in CI like the deck tools):**
1. **Fetch** the open source extract named in the config (the Wiktionary wiktextract dump from kaikki.org, and any other open source), with its version and licence recorded.
2. **Convert**: the converter turns the extract into the normalised entry format (headword, script forms, part of speech, senses, forms, examples, notes, etymology, related words, source and licence per field).
3. **Normalise**: script, reading and IPA come from the existing engines (the transliteration and IPA tools the decks use), never by hand. Where an engine cannot give a reading, the field is left empty, not guessed.
4. **Validate** (see gates below).
5. **Build the pack**: one compact file per language, sorted in the language's collation, with a search index over script, folded romanisation and English glosses, and a size budget the build fails above.
6. **Index entry** on the dictionaries branch, then a pull request.

**Per-language config file** (small, reviewed like a deck's plan; the only "input" an agent supplies): source list with versions and licences; which parts of speech, senses and fields to keep; filters (drop archaic, rare, offensive unless the adult setting applies, proper nouns, misspellings, entries without a gloss); script and reading rules; whether inflected forms become entries or table rows; the size budget; the pack's `min_app`.

**What an orchestrating agent does:** runs the pipeline for a language with its config, reads the tools' reports, changes only the config and reruns, and opens the pull request with the reports attached. **What it must not do:** hand-type, edit or "fix" an entry; add a word the tools did not produce; change a tool to make a report pass (a tool bug is its own change, by a coder); translate or write examples. Anything unclear, malformed or low-confidence is **skipped by the pipeline and listed** in a skipped-items report; the agent does not patch it.

**How a language is added:** copy a config from a similar language, set its sources and filters, run the pipeline, read the reports, open the PR. This is a Haiku-sized orchestration task. A language with no usable source stays "coming soon" in the app.

**QA gates (CI, deterministic):** schema validity of every entry; every headword is in the language's script; no duplicate headword and part of speech; share with a gloss; licence and source present on every field; every redirect resolves to a base entry; size under budget; the pack opens and answers a fixed set of test searches; a report of what was skipped and why. **No IPA threshold:** source IPA (Wiktionary's) is never trusted or copied. Every IPA and reading in a pack comes from the app's own engines (`tools/transcribe.py` and the registered engines); an entry whose engine output cannot be produced ships without IPA and is listed in the build report.

**Review (decided, no question):** the reviewers are the same native-speaker reviewers who check the deck review queues. After each pack build they get a short spot-check sample sheet per language (about 50 random entries, each with its source link). If nobody has reviewed a language, its pack ships marked "not yet reviewed", as decks do. A problem found becomes a config or tool change.

**Update cadence:** rebuilt when a newer extract is wanted, about monthly at most, each pack versioned by source date. An unchanged language is not rebuilt. The app shows "Update ready" with the size of the new pack.

**Where packs live:** a `dictionaries/` path beside `decks/` on `decks-live`, with its own index (`dictionaries/index.json`: language, version, size, hash, word count, `min_app`, state `complete` or `partial`), generated by workflow like the deck index. Deck PRs and dictionary PRs are separate, and so are their downloads (ADR-0062 lazy loading, `DeckDownloads` as the model for a second, separate downloader).

**Sources (owner, 2026-12-02):** Wiktionary (kaikki.org wiktextract, CC BY-SA 4.0) is the base; Wikidata lexemes (CC0) add senses and links; Tatoeba (CC BY 2.0 FR) supplies example sentences after the language's own decks. Network (tested 2026-12-03): kaikki.org, dumps.wikimedia.org, wikidata.org and en.wiktionary.org are reachable from agent sessions, and Tatoeba after its hosts were allowed; see the plan. CC BY-SA 4.0 on the packs is acceptable. FreeDict, Apertium and Open English WordNet are not in the first build. **Forms** are rows in the base word's table, and each form is also in the search index as a redirect that lands on the base word: no entry of its own (frames 4j and 4k).

**Licensing duties:** every entry shows its source, licence, a link to the original page and an "adapted" note; the Sources screen carries the same line (as it does for `phonetic`); the **packs are published under CC BY-SA 4.0** (share-alike), apart from the app code and the deck licences, which are unaffected. Tatoeba sentences keep their credit and a link to the contributors.

**No network in the app** except the download itself: search is on the phone; "Search Wiktionary online" and "View the original" open the browser (`wiktionaryUrl`, `lib/core/decks/wiktionary_link.dart`). **Reports:** the entry's report uses the content report with a new `ContentSubject.entry`, the pack entry id, language and version; the sheet also says upstream fixes belong on Wiktionary.

**Size (illustrative):** about 600 bytes compressed per entry, so Hindustani (about 48 thousand entries) is roughly 30 MB and a small language about 2 MB. Real figures come from the tool.

**Out of scope for a first build:** editing entries, the learner's own notes, cross-language search, recordings, a Common first sort (it needs a frequency list), adding a word to a deck ("Add to My words"), an online fallback, a storage cap, search in the Decks results.

## 5. Build plan (small, independent PRs)

0. Pilot: Spanish defines the code, then Bengali proves it, then an agent orchestrates the rest of the first list (see `wiki/Plan-Dictionary.md`).
1. Entry format, validator and the per-language config schema (M, Sonnet).
2. Extractor and converter from the kaikki extract, with tests on a tiny sample (M, Sonnet), then the normaliser wiring to the existing reading and IPA engines (S).
3. Pack builder with the collation keys, search index and size budget (M, Sonnet).
4. `dictionaries/` on `decks-live`: index generator and workflow, then the first language by orchestration (S each, Haiku orchestration).
5. Pack reader and on-device search, pure Dart in `lib/core` (M, Sonnet).
6. Separate downloader and the Settings Dictionaries page (M).
7. The tab: `ShellTab.dictionary`, the five-tab bar and its label rules (S), then home with pills and the jump and info sheets (M), the entry page (M), the states (S).
8. Pill counts and per-entry standing from `RecentAnswers` (S).
9. Sources screen line, content report subject, wiki page and ADR (S).

## 6. Self-checks

Colours are the app's `ColorScheme.fromSeed` tokens the other mockups use, computed here (WCAG 2.1).

| Pair | Light | Dark | Needed |
|---|---|---|---|
| Body text on the screen | 16.3:1 | 14.3:1 | 4.5:1 |
| Muted text on the screen | 8.9:1 | 10.9:1 | 4.5:1 |
| Muted text on an example box (high container) | 7.6:1 | 8.5:1 | 4.5:1 |
| Link and selected text (primary) on the screen | 6.2:1 | 10.9:1 | 4.5:1 |
| Selected pill text on its container | 7.2:1 | 7.2:1 | 4.5:1 |
| Known label on primary | 6.5:1 | 7.7:1 | 4.5:1 |
| Learning label on its container | 7.2:1 | 7.2:1 | 4.5:1 |
| New label outline (`outline`) on the screen | 4.3:1 | 5.8:1 | 3:1 (graphic) |
| Notes icon (amber) on the high container | 4.8:1 | 6.6:1 | 3:1 (graphic) |

The "Update ready" pill (amber on its text colour) and the Delete text in the error colour use the same tokens as the topic-page mockup's amber tag and error text (5.9:1 and 7.7:1 on their backgrounds there). The source badge's border (`outlineVariant`, 1.6:1 and 2.0:1) is decoration only; its text is 8.9:1 and 10.9:1.
No cue is colour alone: every status is a word (New, Learning, Known, Partial, Update ready, In a deck, Not in any deck), the selected pill also has a tick, and the tab bar's selected tab has a pill and a bold label.

- **Text size:** every frame is drawn at 1.4x, the app's cap. Chromium at 360 dp, light and dark, found no horizontal overflow in any of the 38 phones and no page scroll. Long glosses and headwords wrap (worst-case frame); the pill row wraps to rows instead of scrolling.
- **Bar:** see section 1: five 72 dp cells, labels at 10sp inside them, no overlap in English, Spanish, Hindi or the short label.
- **Touch targets:** every control is at least 48 px. Pills are 32 px tall with a 48 px hit area (the Material chip pattern), 12 px apart; the jump grid cells, sort and jump buttons, settings rows, switch rows, speaker, info and link rows are 48 px or more; related-word chips are 40 px with a hit area to 48.
- **Semantics:** native `input type=search`, `nav`, buttons, `table` with `th scope` for forms, `ol` for meanings, `role=progressbar` for the download, a `status` line while opening; script text carries `lang`. Skeleton rows pause under `prefers-reduced-motion`.
- Checked in Chromium (Playwright), light and dark, and every section's screenshot was looked at; no screenshots are committed.

## 7. Open questions for the owner

Answered: placement (a separate tab), the separate download, the generation model, the first languages (by code, Spanish pilot, Bengali proof), the sources, inflected forms (rows with redirects), the pill names, Hindustani as one pack for both scripts, any deck counting for the pills, and no Wi-Fi-only switch. Defaults decided by the orchestrator are at the top (the tab label and order, no Add to My words, offline only, no Common first, no storage cap, reviewers and IPA as stated in section 4).

There is no open question that blocks the build.
