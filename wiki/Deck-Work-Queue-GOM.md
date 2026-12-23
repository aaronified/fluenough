# Deck work queue: Goan Konkani (`gom`)

Completion pass, 2026-12-23. Target: the Wiktionary and Tatoeba maximum, plus culture. Nothing composed.

## Sources

| Source | Gives |
|---|---|
| en.wiktionary Konkani (`kok`) entries, kaikki.org extract | Words: the "Latin script" (Romi) spelling in each entry's headword line, with its English gloss |
| Goan Konkani Wikipedia (dumps.wikimedia.org) | Proverbs with English meanings; culture card titles |
| English Wikipedia (dump) | Culture card meanings (first sentence) |

The 2026-12-11 check ([Deck-Work-Queue-KOK](Deck-Work-Queue-KOK.md), section 4) counted only Latin headwords (4) and missed the Romi spellings on about 1,100 entries. Wiktionary has one Konkani code, so the words are not marked as Goan in particular.

## B1Progress

| Measure | Before | After both PRs (computed from the branch) |
|---|---|---|
| B1 planned words | 27 of 2,817 | 954 of 2,817 |
| Grammar topics | 0 of 17 | 0 of 17 |
| Culture cards | 0 of 72 | 75 (bar full) |

## PRs (into decks-live)

| Order | PR | What | State |
|---|---|---|---|
| 1 | [#2354](https://github.com/aaronified/fluenough/pull/2354) | About 1,000 Wiktionary words | All checks green, review applied; **open**: this session's merge was refused by its permission check |
| 2 | [#2357](https://github.com/aaronified/fluenough/pull/2357) | 4 culture decks, 27 proverbs, creators, recommendations, situation sheets | Stacked on #2354; all checks green, review applied; **open**, merge after #2354 |

## Gaps

| Gap | Reason |
|---|---|
| Words | Every usable Romi spelling is carded. About 120 entries behind `kok` cards have no Romi spelling; vulgar, slur and inflected-form entries are left out |
| Sentences | Tatoeba has 10 `gom` sentences; the one in Latin script has no English translation in the export |
| Grammar | No full Roman-script table found: Wiktionary gives scattered verb forms only, English Wikipedia's tables are IPA suffixes |
| Situations | Sheets follow the `kok` sheets; only the icons the app draws count |

## Left for the owner

- Merge #2354, then #2357, then delete `decks/gom-c-words` and `decks/gom-c-culture`.
- The Goan Konkani Wikipedia has Roman-script Konkani–English vocabulary pages ("Utravoll", A to W). Not used, because word cards come from Wiktionary or Tatoeba only.
- A Konkani speaker's review: the cards are tagged `unreviewed`.
