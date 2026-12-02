# Dictionary: self-check, data design and notes

Companion to `dictionary.html`. Owner request (2026-12-02): "Also add a dictionary feature. Which will hold all words in the language's wiktionary and other open source resources with the meaning, example, notes, etc. It will have tag pills for learnt and mastered as well. Do a mockup (including where it will sit)."

The page is a proposal: nothing is approved or built. Example words, counts and sizes are illustrative, not read from a pack; the data tool measures the real ones. Controls: theme, highlight (existing screens only, because the Dictionary screens are all new), the entry-point style, sort, and which entry is shown. The pills and the search box on frames 2a and 2b really work.

## 1. Where it sits

The app has four bottom tabs (`ShellTab`: Today, Decks, Progress, Settings). The Decks tab already holds the course, the search and the language bar.

| | Placement | Main downside |
|---|---|---|
| **A (recommended)** | A Dictionary row under the search on Decks (or an icon beside the search box, tweak A2), plus a **Dictionary tab in Decks search results**, plus the dictionary as its own download in Languages I'm learning | One more row above the path; two taps from Today |
| B | A "Your words" card on Progress | Progress is about the learner; most dictionary words are not theirs, so a language reference hides in a progress screen |
| C | A fifth bottom tab | A permanent tab for a lookup tool; "Dictionary" only just fits a fifth of 360 dp at 1.4x and wraps in longer app languages; the tab list grows for good |

Why A: the Decks tab is already "everything about this language", the language bar sets which dictionary opens, and search results are already planned as tabs by kind (`search-results-tabs.md`), so a dictionary is one more kind with no second search box. The dictionary page is a pushed route (back returns to Decks), so Today, Decks, Progress and Settings are unchanged. Switching language is done on Decks, as everywhere.

## 2. Screens

1. Placement frames (A, B, C, the search tab, the download row).
2. Home: search (script, romanisation, English), five filter pills with counts, sort, jump to a letter in the language's own order (a 4-column grid of 48 px cells, not a thin fast-scroll strip), a list with headword, reading and IPA, part of speech, a one-line gloss, a source badge, the status pill and a quiet "In a deck" or "Not in any deck" marker. An info button explains the pills.
3. Entry: headword, speaker (the app's TTS), reading and IPA with the info dot, part of speech, numbered meanings, examples (your decks first, then open sources), forms table, notes (including the deck card's stem-change note), origin, related words, the learner's standing with Open the card or Add to My words, a sources and licence footer and Report a problem.
4. States: not downloaded, downloading, stopped, opening, small dictionary, no results with a browser-only Wiktionary link, an inflected form pointing to its base word, the empty pill.
5. Light and dark pair, and a worst case at 1.4x.

## 3. What Learnt and Mastered mean (no new thresholds)

The app already has one rule of known, and the pills reuse it.

- **Source of truth:** `MasteryLevel { fresh, learning, known }` in `lib/core/progress/recent_answers.dart`, read through `RecentAnswers.of(cardId)` (the unlock gate's `Unlocks.isWordKnown` is `level == known`). The deck and unit chips already show it through `masteryName` (`lib/features/decks/path_parts.dart`): New, Learning n%, Known.
- **Mastered** = `MasteryLevel.known`: every skill the card has been answered in is known, where a skill is known when its last review was right and FSRS predicted at least `kKnownRecall` (0.85) recall then (`leavesKnown`, `lib/core/progress/mastery.dart`). The info sheet reuses the existing text of `unitKnownMeans`.
- **Learnt** = `MasteryLevel.learning`: answered at least once (`AppState.isTaught`), not yet known.
- **New** = `MasteryLevel.fresh` for a word that is in a deck. A word in no deck has no label.
- The three are exclusive, so New + Learnt + Mastered = In my decks (996 + 214 + 96 = 1,306 in the Hindustani example). "In my decks" is a membership filter, not a standing.
- Naming: the app says **Known** everywhere; the owner asked for **Mastered**. Open question below.
- Join: dictionary entry to card by language, then NFC-normalised headword equal to `card.target` or a `target_scripts` form (Hindustani's Urdu script). Where a word has several cards (different decks, or forms of one word), the entry takes the best standing, and two forms of one word are one word, as `Unlocks.baseOf` already treats them. Computed on open from the review log; nothing new is stored.

## 4. Data design in plain words

- **Source.** The open Wiktionary extracts (kaikki.org's wiktextract JSON, CC BY-SA 4.0) are the base: meanings, parts of speech, forms, pronunciations, etymology, related words and some examples. The deck tools already read kaikki.org (`wiki/Sources-and-Attributions.md`). Other open sources to confirm with the owner: Tatoeba for example sentences (CC BY 2.0 FR, already credited), Wikidata lexemes (CC0), FreeDict and Apertium dictionaries (GPL or CC, per file), Open English WordNet for English glosses (CC BY 4.0). Anything with a licence incompatible with CC BY-SA packs stays out.
- **How it ships.** One downloadable pack per language on `decks-live`, listed in its index with a size, a version and a minimum app version, lazy loaded like decks (ADR-0062, `DeckDownloads`), updated and removed from Languages I'm learning. A pack is one compact file: entries sorted in the language's collation, plus a search index over script, folded romanisation and English glosses, so the phone opens it in under a second without unpacking it into the database. Sort keys are built by the tool (ICU/CLDR for `hi` and `bn`), not hand-ordered; the sample list in the mockup is hand-ordered and may differ in edge cases (anusvara, nukta, conjuncts).
- **Size.** Illustrative: about 600 bytes compressed an entry, so Hindustani (about 48 thousand entries) is roughly 30 MB and a small one (Assamese, a few thousand) about 2 MB. Real figures come from the tool; a cap per language is an open question.
- **Licensing duties.** Wiktionary text is CC BY-SA 4.0: every entry shows its source, licence, a link to the original page and an "adapted" note; the Sources screen carries the same line (as it already does for `phonetic`); the **packs are published under CC BY-SA 4.0** (share-alike), kept apart from the app code and from the deck licences, which are unaffected. Tatoeba sentences keep their CC BY 2.0 FR credit and a link to the contributors.
- **No network in the app.** Search is on the phone. "Search Wiktionary online" and "View the original" are links that open the browser; the app makes no request (`wiktionaryUrl` in `lib/core/decks/wiktionary_link.dart` already builds such addresses).
- **Reports.** The entry's bug action uses the content report (`ContentTarget`, a new `ContentSubject.entry`), mailed with the pack entry id, the language and the pack version; the sheet also says the fix belongs upstream on Wiktionary.
- **Out of scope for a first build:** editing entries, the learner's own notes, cross-language search, audio recordings, frequency ranking (the Common first sort needs a frequency list, so it is a tweak to decide), offline search by sound.

## 5. Build plan (small, independent PRs)

1. Wiktionary extract tool: kaikki JSON to a normalised entry file, with per-language tests on a tiny sample (S to M, Haiku-sized once specified).
2. Pack format, builder and validator, including collation keys and the licence fields (M, Sonnet).
3. Pack reader and on-device search, pure Dart in `lib/core` (M, Sonnet).
4. Join to progress: pill counts and per-entry standing from `RecentAnswers` (S, Sonnet).
5. Download and settings: pack in the deck index, `DeckDownloads` rows, Languages I'm learning row (M).
6. UI: home, pills, jump sheet, info sheet (M, split in two), then the entry page (M), then states (S).
7. Decks entry row and the Dictionary search tab (S, after #1140's tabs).
8. Sources screen line, content report subject, wiki page and ADR (S).
First pack to ship with the first languages chosen by the owner; deck work is not blocked.

## 6. Self-checks

Colours are the app's `ColorScheme.fromSeed` tokens used by the other mockups, computed here (WCAG 2.1).

| Pair | Light | Dark | Needed |
|---|---|---|---|
| Body text on the screen | 16.3:1 | 14.3:1 | 4.5:1 |
| Muted text on the screen | 8.9:1 | 10.9:1 | 4.5:1 |
| Muted text on an example box (high container) | 7.6:1 | 8.5:1 | 4.5:1 |
| Link and selected text (primary) on the screen | 6.2:1 | 10.9:1 | 4.5:1 |
| Selected pill text on its container | 7.2:1 | 7.2:1 | 4.5:1 |
| Mastered label on primary | 6.5:1 | 7.7:1 | 4.5:1 |
| Learnt label on its container | 7.2:1 | 7.2:1 | 4.5:1 |
| New label outline (`outline`) on the screen | 4.3:1 | 5.8:1 | 3:1 (graphic) |
| Notes icon (amber) on the high container | 4.8:1 | 6.6:1 | 3:1 (graphic) |

The source badge's border (`outlineVariant`, 1.6:1 and 2.0:1) is decoration only: its text is 8.9:1 and 10.9:1.
No cue is colour alone: every status is a word (New, Learnt, Mastered, In a deck, Not in any deck), the selected pill also has a tick, the recommended placement is marked with a tick and the word "Recommended".

- **Text size:** every frame is drawn at 1.4x, the app's cap; Chromium check at 360 dp found no horizontal overflow in any of the 28 phones, light and dark, and no page scroll. Long glosses and headwords wrap (worst-case frame); the pill row wraps to rows instead of scrolling.
- **Touch targets:** every control is at least 48 px. Pills are 32 px tall with a 48 px hit area (the Material chip pattern), 12 px apart; the jump grid cells, the sort and jump buttons, related-word chips (40 px, hit area to 48), speaker, info and link rows are 48 px.
- **Semantics:** native `input type=search`, native buttons, `table` with `th scope` for forms, `ol` for meanings, `role=progressbar` for the download, a `status` line while opening; script text carries `lang`. Skeleton rows pause under `prefers-reduced-motion`.
- Checked in Chromium (Playwright), light and dark; no screenshots are committed.

## 7. Open questions for the owner

1. **Placement:** A (Decks row plus a search tab, recommended), B or C? Row under search or icon beside it?
2. **Which languages first**, and is the Hindustani dictionary one pack for both scripts (Devanagari and Perso-Arabic headwords)?
3. **Which sources** beyond Wiktionary (Wikidata lexemes, FreeDict, Apertium, Tatoeba, Open English WordNet)? Is a CC BY-SA 4.0 pack licence acceptable for all of them?
4. **Inflected forms:** separate entries (search finds किताबों directly) or only rows in the base word's table (smaller, as drawn, with the "form of" pointer)?
5. **Learnt:** exclusive of Mastered as drawn, or nested (Learnt includes Mastered)? Should a word seen only in sentence decks count?
6. **Name:** Mastered (asked for) or Known (what the app says everywhere else)?
7. **Add to a deck:** a private "My words" deck built on private decks (#1017), or not offered in the first build?
8. **Storage cap** per language and in total, and a Wi-Fi-only download default?
9. **Offline only, or an optional online fallback** for missing words (the mockup has only a browser link)?
10. **Common first sort:** worth sourcing a frequency list, or drop it?
