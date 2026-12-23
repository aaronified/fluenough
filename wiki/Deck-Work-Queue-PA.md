# Deck work queue: Punjabi A1 plan

Status (2026-12-03): owner order: Punjabi (`pa`, tracker #351) to the A1 mark of `pa-path.yaml` (unit 47, `pa-grammar-future`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks. One course with two scripts, Gurmukhi (the deck script) and Shahmukhi (`target_scripts: perso_arabic`), as Hindustani offers Devanagari or Perso-Arabic. Shape follows [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md), [Deck-Work-Queue-UK](Deck-Work-Queue-UK.md) and [Deck-Work-Queue-HI](Deck-Work-Queue-HI.md): engine PR to main, deck PRs to decks-live. Readings and IPA come from `tools/transcribe.py pa`, never by hand.

## 1. Audit (2026-12-03)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `pa`, `iso639_3: pan`, scripts gurmukhi and shahmukhi, Majhi standard. No new entry needed |
| Before | decks-live: `pa-phrasebook`, `pa-first-words` (hand-written `ipa`), English layers, `pa-path.yaml` with unit 1 built (121 units planned) |
| A1 mark | unit 47 (`pa-grammar-future`): 46 units before it to build; 3 are script units, 11 are grammar units |
| Engine | none for Gurmukhi: `BLOCKS` in `tools/transcribe.py` has no 0x0A00 block |
| Sources | kaikki.org Punjabi dump and en.wiktionary, Wikipedia "Punjabi phonology" and "Punjabi grammar" (CC BY-SA 4.0); no NC source |

## 2. Plan

1. Engine: `pa` in `tools/transcribe.py` (Gurmukhi block, tippi and bindi, addak gemination, tone from ਘ ਝ ਢ ਧ ਭ and ਹ, inherent-vowel deletion). PR to main.
2. Script decks: Gurmukhi letters, vowel signs, subjoined and nukta letters, tone spelling; Shahmukhi letters and shapes.
3. Word and grammar units 2 to 46 of the path, each with English layer; sentences decks for the grammar units.
4. `pa` entry in `tools/phonetic_languages.yaml` and `decks/pa/pa-phonetics.yaml`, then `phonetic` on every card.
5. `docs/review-queue/pa.md`.

## 3. Final state

A1 stops here by the owner's order. Every PR had CI green and one Sonnet review; none is merged by this session (the orchestrator merges). State on 2026-12-06: #1852, #1848, #1849 and #1851 are merged; #1847 (main), #1853, #1854 and #1858 (decks-live) are open. Punjabi A1 is one of the two running language sessions (owner, 2026-12-06: "Restart the deck works. 2 at a time."). Merge order: #1847 and #1852 to main first, then #1848, #1849, #1851, #1853, #1854, #1858 to decks-live in that order (each is stacked on the one before).

| PR | Base | What |
|---|---|---|
| #1847 | main | `pa` engine in `tools/transcribe.py` (Gurmukhi tokenizer, tippi/bindi/addak, tone marks ˥˩ low and ˥ high, hint-driven inherent vowel) and `tools/test_transcribe_pa.py` |
| #1852 | main | `pa` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1848 | decks-live | units 2 to 10: sounds, tones, questions, pronouns, family, Gurmukhi script decks, Shahmukhi letters, shapes and reading, numbers 1-20; ids pa-0031..0326 |
| #1849 | decks-live | units 11 to 19 word units; ids pa-1000..1214 |
| #1851 | decks-live | units 20 to 27 grammar (noun, genitive, case, pronoun, be, present, adjective, demonstrative tables and 161 sentences); ids pa-3000..3823 |
| #1853 | decks-live | units 28 to 38 (numbers 21-99, food, groceries, market, directions, needs, questions, likes, sentences, differences, continuous); ids pa-4000..4729 |
| #1854 | decks-live | units 39 to 47 (transport, body, places, things, home, articles, clothes, animals, future; A1 mark on unit 47); ids pa-5000.. |
| #1858 | decks-live | `decks/pa/pa-phonetics.yaml` (6 rules), `phonetic` on all 1,209 cards with a broad `ipa`, the 30 oldest cards' `ipa` regenerated from the engine |

Review findings repaired before merge: garbled notes and a wrong number rule (#1848); stale Shahmukhi readings and `ipa` punctuation found by CI (#1848); malformed noun-table rows (stray vowel signs), the missing number 96 and ਫਿਰਨਾ used for "turn" (#1853); the plural of ਤਸਵੀਰ (#1854); a nasal-vowel rule that never fired and six stored readings that disagreed with the spelling (#1858).

Left for the owner:
- A Punjabi speaker's review of `docs/review-queue/pa.md`: every composed example sentence, the tone marks and silent-ਹ vowel qualities, gender of ਦਹੀਂ, ਬੋਤਲ, ਸੂਚੀ, ਸਵੇਰ, ਦੁਪਹਿਰ, the dictionary spellings of 58, 69, 71, 75, 85, 94, 99, number 96 (spelled by pattern, not in the dictionary), ਦਾਲ (added without a dictionary entry), the rule-built case and plural forms (ਪਿੰਡੋਂ, ਸ਼ਹਿਰੋਂ, ਤਾਏ, ਰਸੋਈਏ, ਨੀਵਾਂ) and the tables' absent forms.
- The Shahmukhi decks (letters, shapes, reading) and the 160 attested word spellings: the letter notes and shape groupings are not checked by a Shahmukhi reader; cards without an attested spelling carry none (many common words, so Shahmukhi coverage is partial).
- A phonetician's review of the 6 narrow rules and the tone spelling (one fixed convention; Wiktionary's own marks vary).
- Words left out for lack of a dictionary entry or a sure gloss: ਮੁੜਨਾ, ਚੌਕ, ਮੋੜ, ਅੱਧਾ, ਹੌਲੀ, ਨੌਕਰੀ, ਡਰਾਈਵਰ, ਖੁੰਬ, ਕਿਲੋ and the items per unit in the review queue; planned sizes of groceries, market, directions, adverbs, quantities and work were not reached.
- Units 48 to 121 (A2, B1) and every genre deck are out of scope.
- Branches `tools/pa-transcribe`, `phonetics/pa-registry`, `decks/pa-a1-wave1`, `-wave2`, `-wave3`, `-wave4a`, `-wave4b` and `decks/pa-phonetics-wave1` are left to delete after their PRs merge.

Lessons: write the Shahmukhi-letter readings and drop punctuation from sentence `ipa` while writing (87 CI errors in the first wave); noun, adjective and verb tables must get a row for every word a later wave teaches; a script scan for vowel-sign pile-ups and Gurmukhi characters inside readings catches malformed forms the validator misses; a mid-stack branch should be re-merged before its PR; the old hand-written `ipa` of the first 30 cards differed from the engine and was regenerated.

## 4. Completion batches, 2026-12-06

Owner order 2026-12-04: continue Punjabi A1 to full completion. Each PR had CI green and one Sonnet review.

| PR | Base | What |
|---|---|---|
| #1970 | decks-live | `pa-facts.yaml` (37 sourced facts, Wikipedia CC BY-SA) and `pa-topics.yaml` (21 topics, two script topics) |
| #1971 | decks-live | sentences decks for word units 11 to 19 (150 cards, pa-6000..6149) |
| #1976 | decks-live | sentences decks for questions, pronouns, family, numbers 1-20, numbers 21-99, food, groceries, market, directions (145 cards, pa-7000..7144); review found four decks placed before the words they use, moved to the `pa-grammar-sentences` unit |
| #1977 | decks-live | sentences decks for transport, body, places, things, home, clothes, animals (109 cards, pa-8000..8108) |
| #1984 | decks-live | 21 gap-fill words (pa-9000..9020) from en.wiktionary, with table rows; units groceries, market, directions, adverbs, quantities and work reach their planned sizes |

Left out for want of a source (no en.wiktionary page or dump entry): ਚੌਕ, ਮੋੜ, ਡੇਢ, ਨੌਕਰੀ, ਮਜ਼ਦੂਰ, ਡਰਾਈਵਰ, ਕਿਲੋ, ਦਰਜਨ, ਸੈਂਕੜਾ, ਰਾਸ਼ਨ, ਕਰਿਆਨਾ, ਕਾਰ, ਸੋਫ਼ਾ, ਫ਼ਰਿੱਜ, ਸਾੜ੍ਹੀ, ਹੋਟਲ, ਸੁੰਦਰ; ਸੱਜੇ and ਖੱਬੇ are forms of existing cards, ਚੌਲ is ਚਾਵਲ, ਪਿਆਜ਼ is ਗੰਢਾ. The engine PR #1847 merged after the others had been built on its branch; main-side registry #1852 merged first.

## 5. Completion pass, 2026-12-22

Owner decision, relayed by the orchestrator (2026-12-22): asked "Do you want to allow sessions to use the official Wikimedia dumps when the API rate-limits them?", the owner answered "Yes". After a 429, the same content may be taken from dumps.wikimedia.org; the rate-limited API is left alone, no mirrors or other hosts, sources and licences as before.

#2306 (merged): units 48 to 120 from Wiktionary and Tatoeba, 1,115 word cards. Review dropped 509 cards (wrong sense, gender, form or theme). Units short of plan stay at their planned sizes; comparison, conditional, while, causative, concessive and passive stay planned (no usable sentences).

#2307 (merged): culture 10 of 72, proverbs 10, multi-word expressions 193, situations 14 sheets (one per icon), poets in `decks/creators/pa.yaml`. Modern translators' English was removed from culture (not public domain); Macauliffe 1909 on Wikisource could not be matched under the rate limit, and the archive.org scan servers are blocked here.

B1Progress for `pa`: 784/2875 words (27.3%) before, 1,898/2,913 (65.2%) after #2306, grammar 48/54.

#2311 (merged): second word pass, 761 words kept after review. B1Progress is now 2,659/2,913 words (91.3%), grammar 48/54, 115 of 121 units written.

Gaps:
- 254 planned words: the themes' everyday words have no usable Punjabi entry in the kaikki dump or the English-dump translation tables, or review dropped them (wrong or unconfirmed gender, very rare, unsuitable). Weakest: sports, cinema, arts, emergencies, careers.
- Grammar units comparison, conditional, while, causative, concessive and passive: too few Tatoeba or Wiktionary example sentences.
- Culture 10 of 72: needs public-domain English translations.
- No speaker has reviewed the new content. Many new word cards have no example sentence.

## 6. Culture pass, 2026-12-23

#2379 (to decks-live, **open**): `pa-culture-2` to `-8`, 161 cards (`pa-23000` to `pa-23162`, two dropped), Punjabi Wikipedia titles with the first sentence of the English article, from the official Wikimedia dumps of 1 December 2026 (the API returned 429). CI green on head `ff8f3bfd9`, one review, findings fixed. The session's merge was denied by its permission system; it needs merging.

Culture: 10 of 72 on decks-live today (proverbs do not count towards the bar), 171 once #2379 merges. Creators and recommendations already existed.

Left out: items already word cards; 89 candidates with no Punjabi article under the English title tried; a few with unusable source text or readings. 115 of the 161 carry Shahmukhi. No Punjabi speaker has reviewed them.
