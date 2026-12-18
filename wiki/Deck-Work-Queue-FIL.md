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

## Completion pass 2026-12-18

Owner order: take Filipino to Complete (Wiktionary and Tatoeba maximum, or the B1 plan and 72 culture cards, whichever is smaller). Everything is sourced; nothing was composed. Sources: the kaikki.org English Wiktionary Tagalog extract (fetched 2026-12-18), Tatoeba `tgl` with English translations (downloads.tatoeba.org, 2026-12-18), Project Gutenberg (Bloomfield 1917), English Wikipedia and Wikidata. 429s from Wikimedia hosts were honoured (Retry-After); nothing was blocked.

B1Progress (language_catalog.dart, from the decks-live index): before 701 of 2,801 planned words (25.0%), grammar 0/12, culture 0/72, stage Alpha (the A1 grammar units were unwritten). After: 2,801 of 2,801 (100.0%), grammar 12/12, culture 72/72, stage Complete. The index at `13714b40` already showed 100.0% and 12/12; the culture count is read from the decks (72 cards in `fil-culture-1..4`).

| PR | What |
|---|---|
| #2254 | 20 A2 word units (fil-1000 to fil-1828) |
| #2256 | 22 B1 word units (the review replaced about 50 wrong-sense glosses and deleted 3 cards) |
| #2255 | culture 72 cards, 28 proverbs, 7 creators ([Plan-Culture-Filipino](Plan-Culture-Filipino.md)) |
| #2260 | 12 grammar decks (186 entries) and 11 sentence decks (407 sentences) |
| #2263 | `fil-topics.yaml` (32 topics) and four word cards to bring cooking, news, services and weddings to plan |
| #2262 | 67 sentence decks (1,487 Tatoeba sentences), `fil-situations.yaml` (14 situations), a situations topic |
| #2257 | tools PR to main, NOT merged: the merge was refused; superseded because the cards it allowed were dropped (see below). Close it |

Method for the word units: lemmas chosen by tool from the dump by Wiktionary topical category (only where the page's category weights point at the sense), by gloss head match with the unit theme, ranked by Tatoeba and Tagalog Wikipedia frequency (the Wikipedia dump was used only to rank), about 900 wrong lemmas denied by hand after reading the printed lists; verbatim first usable gloss or another verbatim sense where the first is a rare homograph. verbs-3, verbs-4 and adjectives-2 are frequency lists (no theme).

Grammar: 12 topics (sound-differences, ang-ng-sa-markers, word-order, negation, focus-system, aspect-affixes, linkers, imperative, comparison, code-switching, subordinate-clauses, reported-speech). Aspect forms are the head lines of Wiktionary's verb entries; the linkers na and nang and the grammar words ang, ng, sa, ay are inline bases with their Wiktionary gloss because they are not cards.

Gaps and reasons:
- Words: all units reach plan. Wiktionary's Tagalog entries are thin per theme, so the last third of many units is weak filler; a Filipino reader should review `docs/review-queue/fil.md`.
- Culture: Florante at Laura, Bonifacio's works, the Kartilya, Liwanag at Dilim, Rizal's Malolos letter and Mabini exist only in Tagalog (tl.wikisource, Gutenberg #15845 and #17116); no source gives an English translation, and none was written, so no cards. Gutenberg #6737 and #10676 translate the Spanish originals, not the Tagalog. Marangal na Dalit (Nakpil d. 1960) and Lupang Hinirang (1956 government text) fail the 70-year floor. 55 of the 72 cards are Bloomfield 1917 sentences in his phonetic spelling (public domain, his own English): the spelling is not today's standard. The Wikiquote proverb pages were throttled (429) and left unfetched, so proverbs are 28 (six explanation-only glosses were deleted in review).
- Two culture cards (fil-12000, fil-12007) were replaced by two Sitsiritsit couplets (fil-12072, fil-12073) because their English had two sentences, which the validator rejects; ids are not reused.
- Grammar: no sentence deck for sound-differences (single words; no sourced sentence shows the contrast). Imperative verb-form table not built (Wiktionary's imperative forms are informal or dialectal). Entries dropped for lack of a Wiktionary entry or a qualifying example: rin, hindi ba, nag-, mapa-, ngunit, subalit, saka, samantala, pag-, parang, tulad, labis, mahigit, kasi, habang, bago, sapagkat, raw, ani, and 25 loanwords. Code-switching teaches loanwords, not Taglish mixing (no sourced sentences). 27 grammar sentences with wrong-sense card references were deleted in review.
- Sentences: only about 4,300 of 40,112 Tatoeba pairs map fully onto course cards (unknown word 21,116, sense mismatch 9,427, length 2,674, multi-sentence meaning 511). fil-numbers-big has no sentence deck (one qualifying sentence; digits excluded). Small decks: directions 3, phrasebook 5, questions 5, groceries 6, daily-life 7, geography 7, services 9, travel 9. Some sentences have no IPA because Wiktionary gives none for inflected forms. Borderline cards left for the native reviewer: kapag as "when", pa/pang as "another", dapat as "should".
- Situations: 14 sheets, one per icon the app draws (the maximum, each icon once per file); phrases come from the 21 phrasebook cards; post is thin (4 cards). Nine of the icons need a newer app than the released one (the validator sets the minimum version).
- Not built: script decks (Baybayin is not in the language entry), recommendations and creators beyond what is on decks-live, anything beyond B1.

Lesson: a sentence deck takes no `theme` (the word deck owns it); an entry key may not be the word `ipa`; a layer meaning with two sentences needs `;` or a MEANING_ALL_REQUIRED entry, so build such pairs out. Stacked PRs whose base was squash-merged need `git merge origin/decks-live` with the earlier files taken from decks-live.
