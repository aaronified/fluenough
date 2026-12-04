# Deck work queue: Odia A1 plan

Status (2026-12-04): owner order: Odia (`or`, tracker #352) to the A1 mark of `or-path.yaml` (unit `or-grammar-future`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks; a facts file only if cheap. Shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), [Deck-Work-Queue-NE](Deck-Work-Queue-NE.md) and [Deck-Work-Queue-PA](Deck-Work-Queue-PA.md): engine PR to main, deck PRs to decks-live. Readings and IPA come from `tools/transcribe.py or`, never by hand.

## 1. Audit (2026-12-04)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `or`, `iso639_3: ory`, Odia script. No new entry needed |
| Before | decks-live: `or-phrasebook` (20 cards, or-0011..0030), `or-first-words` (10, or-0001..0010), English layers, `or-path.yaml` with unit 1 built |
| A1 mark | `or-grammar-future`: about 45 units to build, 3 of them script and sound units |
| Engine | none: `BLOCKS` in `tools/transcribe.py` has no 0x0B00 block; no `or` entry in `tools/phonetic_languages.yaml` |
| Sources | kaikki.org Odia dump (2,284 entries); en.wiktionary rate-limited (429), so only the dump was checked; CC BY-SA, no NC source |

## 2. Plan

1. Engine: `or` in `tools/transcribe.py`. PR to main.
2. Script decks and sound differences.
3. Word and grammar units, each with English layer; sentences decks for grammar units.
4. `or` entry in `tools/phonetic_languages.yaml`, `decks/or/or-phonetics.yaml`, `phonetic` on every card.
5. `docs/review-queue/or.md`.

Card id ranges: wave 1 or-0031..0999, wave 2 or-1000.., wave 3 (grammar) or-3000.., wave 4 or-4000.., wave 5 (A1 mark) or-5000..; or-2000..2999 held back.

## 3. Research notes

- The Odia dump is small: pronouns 24 of 30, and କିଏ, କଣ, କେମିତି, ପରିବା, ଡାଲି, ଦହି, କିନ୍ତୁ, ତେଣୁ, ତେବେ are not headwords.
- Several dump glosses are wrong (ଆସିବା, ସକାଳ, ଯୁବା, ଘାଟ, ଘଡ଼ି); its example sentences contain slips and are not copied.
- Traps: କଳା is banana, କଲା is black; ଡ଼ ଢ଼ are ଡ ଢ plus nukta U+0B3C; ୟ is ya, ଯ is ja.
- Caste-linked occupation names are left out of `or-work` on purpose.
- Grammar paradigms are mostly not source-verified: they need a native speaker.

(Final state is added when A1 is complete.)
