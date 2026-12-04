# Build report: Esperanto dictionary, version 2026-12-04

Format 1, licence CC BY-SA 4.0, `min_app` 0.14.0 (placeholder until the Words tab ships), reviewed: not yet.

## Sources

* Wiktionary through kaikki.org: `None`, None bytes, Last-Modified None, fetched None; None lines read, None kept for their part of speech and language.
* Pronunciation: the app's engines only (`tools/transcribe.py`, the language's phonetic rules); Wiktionary's own is not read.

## Measured

| Step | Wall time | Peak memory |
|---|---|---|

## Counts

* Entries: 17889; forms rows: 183904; search keys: 192887; English gloss words: 15551.
* From the converter: None

## Size

* Pack: None bytes in None files; largest file None.
* By part (bytes): None.

## Coverage (entries with the field)

| Field | Entries | Share |
|---|---|---|

Links to words the pack lacks, dropped: None.

## Skipped by the converter, by reason


## Not covered by the engines

* None: every entry has `ipa`.

## Gates

* Entry gates: not run errors; share with a gloss None.
* Pack gates and the test searches: run by `tools/dictionary_validate.py --all dictionaries` in decks-live CI.
