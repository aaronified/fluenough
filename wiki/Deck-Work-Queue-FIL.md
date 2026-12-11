# Deck work queue: Filipino A1 plan

Status (2026-12-11): owner order: Filipino (`fil`, tracker #382) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md): one deck PR to decks-live, no engine. Deck PR: #2024 (`decks/fil-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `fil`, Latin script, `tts` fil-PH. No change |
| Before | decks-live: `fil-phrasebook` (21 cards), `fil-first-words` (10 cards), English layers, `fil-path.yaml` of 81 units with unit 1 built |
| Sources | The kaikki.org Wiktionary extract of Tagalog (fetched 2026-12-11) for senses, head lines, forms and IPA; Tatoeba `tgl` (79,740 sentences) was fetched for a frequency check only. The Filipino pack on decks-live carries glosses but no IPA, so it was not used |
| Engine | None for Filipino in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`fil-animals`), a hand-named list of lemmas, each checked to exist in Wiktionary with a usable sense (the Wiktionary category data for Tagalog is too thin to select by: Anatomy 268, Foods 212, Clothing 83). Every word is a Wiktionary lemma with a gloss; none was written by hand.
- **Dropped:** names, forms-of, dated, rare, vulgar, slang and regional senses, headwords whose first sense is another word's meaning (baka as "maybe", bago as "then", kaya as "ably", parang as "ligatured form"), definition-only glosses, and the case markers ang, ng, sa, si, ni, kay, nina, kina, which Wiktionary describes only by grammatical function (they belong to the planned grammar unit on markers).
- **Gloss:** the first usable Wiktionary sense (parentheses removed, cut at a comma, alternatives separated by a semicolon); a second sense joined where the first is only half the everyday meaning (araw: sun; day, buwan: moon; month, oras: time; hour, pulso: pulse; wrist, bubuyog: bumblebee; bee); another entry of the same spelling where the first is a different word (basa: wet, suka: vinegar, pulot: molasses; treacle). Where parentheses were removed the full Wiktionary gloss is kept in the card note.
- **IPA:** the Standard Tagalog phonemic IPA the entry gives, slashes removed.
- **Aspect and stem notes (owner: say when a word changes its stem):** verbs carry the complete, progressive and contemplative forms from the head line (kumain, kumakain, kakain) and Wiktionary's verb type; adjectives carry the plural and the root (maganda: plural magaganda, root ganda); an affix breakdown is given only where Wiktionary's etymology gives one.
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Hyphenated words dropped:** the validator splits a word at the hyphen and wants each part as a card, so kamag-anak, mag-asawa, labing-isa, labing-apat, labing-anim, mag-aral, mag-isip, mag-alala, madaling-araw and kulay-abo were left out (the teens 11, 14 and 16 are therefore missing; the other teens are single words).
- **Dropped after the review:** kanina and kailanman (Wiktionary's only sense is wrong or vague: "recently", "whenever"), rito and roon (allomorphs of dito and doon), lamang, kaagad, sumulat, tiyo, salapi, trabahador, suweldo, pamasahe (near-duplicates), panulat and gamit (rare or not the everyday sense). Colour words use the colour sense (kahel, lila); inclusive and exclusive "we" are marked on the glosses.
- **Not built:** examples, grammar units, sound and script decks (Baybayin is not in the language entry), units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

691 cards (`fil-0032` to `fil-0722`) in 25 word decks: questions 18, pronouns 38, family 30, numbers 1-20 23, about me 9, everyday verbs 38, adverbs 42, quantities 17, describing 59, time 18, location 18, more verbs 35, work 20, numbers big 13, food 69, groceries 12, market 10, directions 12, transport 16, body 34, places 35, things 45, home 16, clothes 26, animals 38.

Where the source ran out against the plan: pronouns and people words run over (38 of 36), the rest are at or under their plan; the plan's 690 words are exceeded (691 built).

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2024 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/fil.md` |

Left for the owner: a Filipino speaker's review of `docs/review-queue/fil.md`. Branch to delete after merge: `decks/fil-a1-wave1`.

Lesson: Wiktionary's Tagalog first sense is often a rare homograph (bata: robe, siya: saddle, tayo: act of standing, kilo: bent), so every word was resolved by part of speech and entry number and the result read before it was written.
