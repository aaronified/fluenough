# Deck work queue: Arabic A1 plan

Status (2026-12-04): owner order: Arabic (`ar`, tracker #374) to the A1 mark of `ar-path.yaml` (unit 34, `ar-animals`), then stop. First words, phrasebook, A1 word and grammar units, script decks; no A2/B1, no genre decks; a facts file only if cheap. Rules 1 to 15 and 17 of the [Deck-Work-Queue](Deck-Work-Queue.md) apply. Shape follows [Deck-Work-Queue-FA](Deck-Work-Queue-FA.md) (Perso-Arabic script, engine reads the reading), [Deck-Work-Queue-ID](Deck-Work-Queue-ID.md) and [Deck-Work-Queue-EL](Deck-Work-Queue-EL.md): engine PR to main, deck PRs to decks-live. Readings are written by the deck author from the dictionary; IPA comes from the engine in `tools/transcribe.py`, never by hand.

## 1. Audit (2026-12-04)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `ar`, `iso639_3: arb`, Arabic, own name العربية, script `arabic` (right to left), family `afroasiatic`, TTS `ar-SA`. No new entry or font needed. Card ids `ar-NNNN` are permanent |
| Before | decks-live: `ar-phrasebook`, `ar-first-words` (hand-written `ipa`), English layers, `ar-path.yaml` with unit 1 built (91 units planned) |
| A1 mark | unit 34 (`ar-animals`, `milestone: A1`): 33 units to build, 3 script units and 5 grammar units |
| Engine | none: `tools/transcribe.py` has no Arabic reader (Perso-Arabic tables serve Urdu and Persian only) |
| Sources | kaikki.org Arabic dump and en.wiktionary, Wikipedia "Arabic phonology" and "Modern Standard Arabic" (CC BY-SA 4.0); no NC source |

## 2. Decisions

- **Dialect: Modern Standard Arabic is the course standard** (owner order, 2026-12-04). The path file's scheme note ("choose dialect (Egyptian/Levantine) for speaking") is not followed at A1: the words and the readings are MSA, the form every Arabic speaker reads and writes. Where a very common spoken word differs sharply (for example Egyptian إزيك, Levantine شو, Gulf وش for "what"), the card's note says so in one line; no dialect has its own cards at A1. A dialect course would be its own course and is out of scope.
- **Pausal readings.** Beginners are taught MSA without case and mood endings: readings write كتاب as `kitāb`, not `kitābun`; accusative tanwin on adverbs stays (`shukran`); ta marbuta is `-a`.
- **Unvocalised script, reading carries the vowels.** Like Persian, the card's `reading` is the engine's source; no tashkeel on targets except where a note teaches it (the vowel-marks deck).
- Readings are *based on* a DIN 31635-style scheme (ā ī ū, ʿ ʾ, ṣ ḍ ṭ ẓ ḥ), never claimed to follow it.

## 3. Plan

1. Engine: `arabic_ipa(reading)` in `tools/transcribe.py` (PR to main), then the `ar` rules-only entry in `tools/phonetic_languages.yaml` (separate PR to main).
2. Script decks: letters (28), letter forms (initial, medial, final, isolated), vowel marks and the other signs.
3. Word and grammar units 2 to 34 of the path, each with English layer; sentences decks for the grammar units.
4. `decks/ar/ar-phonetics.yaml` and `phonetic` on every card.
5. `docs/review-queue/ar.md` for a native speaker.

## 4. Final state

A1 stops here by the owner's order. Every PR had CI green and one Sonnet review; none is merged by this session (the orchestrator merges). Merge order: #1860 and #1863 to main, then #1864, #1866, #1868 to decks-live in that order (each is stacked on the one before).

| PR | Base | What |
|---|---|---|
| #1860 | main | `arabic_ipa(reading)` engine in `tools/transcribe.py` and its tests (reading is the source; no stress marked) |
| #1863 | main | `ar` entry in `tools/phonetic_languages.yaml` (rules only) |
| #1864 | decks-live | 3 script decks (28 letters, letter forms, vowel marks and signs), `ar-sound-differences`, 5 grammar units (sounds and emphatics, root and pattern, gender agreement, nominal sentences, present tense) with sentences decks; ids ar-0300..0446, ar-4000..4167 |
| #1866 | decks-live | 25 word units to the A1 mark (616 cards, ids ar-1000..3430), English layers, path units written |
| #1868 | decks-live | `decks/ar/ar-phonetics.yaml` (8 rules), `phonetic` on 818 cards, the 30 oldest cards made pausal with `ipa` regenerated from the engine |

Review findings repaired before merge: #1860 none; #1864 four false or ungrammatical notes (laysa agreement, emphatic letter shapes, tāʾ vs tāʾ marbūṭa, an English article); #1866 about 60 defects: `aḥabba` (past) used for "I like" in 57 examples, tanwin and case endings left in pausal readings, wrong broken plurals (madāris, jusūr, manāṭiq, tadhākir and others), a wrong gender (sullam), a wrong reading (makhbaz), missing English articles; the missing question words and pronouns were then added; #1868 none.

Left for the owner:
- A native Arabic speaker's review of `docs/review-queue/ar.md`: about 22 readings and genders written without a vowelled dictionary entry (collectives such as دجاج, سمك, تفاح; عروس, ملابس), the glosses that differ from the dictionary's first sense (وردي, ثم, حقاً, لبن), composed example sentences from fixed frames (some plain or odd), the counting-form readings of 11 to 19, the nisba readings shortened to -ī, dialect remarks in the notes (th, qāf in Cairo, Damascus, the Gulf), and the pausal convention itself.
- A phonetician's review of the 8 narrow rules: the retraction of a next to q and the reach of emphasis spread are the least certain; aspiration of t and k is light in Arabic.
- Gaps: pronouns 34 of 36 planned, questions 11 of 12, adverbs 30 of 54, food 53 of 69, places 35 of 46, quantities 27 of 33; ordinals, dual forms, set cards for closed groups, Allāh and hamzat al-wasl elision (the engine reads each word alone).
- The 30 oldest cards keep their ids; their readings were made pausal. Homographs ذهب and عمل (verb and noun) and من (who, from) are separate cards with notes.
- Dialects: none taught at A1; a dialect course would be a separate course.
- Units 35 onward (A2, B1) and every genre deck are out of scope. A facts file was not built.
- Branches `tools/ar-transcribe`, `phonetics/ar-registry`, `decks/ar-a1-wave1`, `decks/ar-a1-wave2` and `decks/ar-phonetics-wave1` are left to delete after their PRs merge.

Lessons: a Latin reading that starts with ʿ or ʾ after Arabic script in English-layer prose is rejected by the validator (write the reading with a leading letter or a gloss); dump romanisations carry case endings, so a sweep for -u, -i, -in endings and for past-tense lemmas used as present is needed; Haiku fixers stop on unmatched quoted text, so give them exact locations; a review of the wave caught plurals the dump had not given and the builder had derived by pattern.

## 5. Completion session (2026-12-17)

Owner order: Arabic to Complete (Wiktionary and Tatoeba maximum, or the B1 plan plus 72 culture cards, whichever is smaller); nothing composed. Method: kaikki.org Wiktionary dump (fetched 2026-12-17) and Tatoeba's Arabic sentences; words picked from Wiktionary's own category for each theme, sense-level match required, frequency in Tatoeba at least 1, homographs of verb forms dropped; reading is Wiktionary's romanisation, `ipa` from `tools/transcribe.py`.

Baseline B1Progress (decks-live index before): planned words 2,753, written 653 (23.7%), units written 35 of 91, grammar 6 of 20, culture 0 of 72.

B1Progress after (decks-live index, all four PRs merged): written words 1,064 of 2,753 (38.6%), units written 78 of 91, grammar 12 of 20, culture 0 of 72.

| PR | What | Review |
|---|---|---|
| #2224 (merged) | 21 A2 word units, `ar-5000..5497`, 270 of 498 cards kept | dropped 228 (wrong or rare sense, off theme) |
| #2225 (merged) | grammar: past tense, imperative, passive, dual, plural forms, verb patterns, from Wiktionary tables | 19 entries dropped, prose fixed |
| #2227 (merged) | 16 B1 word units, `ar-6000..6317`, 141 of 317 cards kept | dropped 176; agriculture left planned |
| #2228 (merged) | `ar-situations.yaml`, 12 of the 14 icon sheets, existing card ids only | own check, ids validated by CI |

Gaps and reasons:
- Calendar 0 of 15: Wiktionary's day and month words are already in `ar-time`. Opinions and travel: no Wiktionary category entries. Agriculture: nothing survived review. Weather 3, cooking 1, eating-out 1, geography 2, shopping 3, cinema 1, careers 1, environment 1, housing 1, relationships 1, sports 1: Wiktionary's Arabic categories are sparse, and the review dropped specialist and wrong-sense entries.
- Grammar not built: future, comparison, pronoun suffixes, relative clauses, conditional clauses, reported speech, number-noun agreement (Wiktionary has no table; would need Wikibooks or Wikipedia prose), construct state (unvocalised targets of the indefinite and construct forms are identical).
- Situations: post and emergency sheets wait for services and emergencies words.
- Still open, with the reason: culture 0 of 72 (needs Arabic Wikisource passages with rights data and a creator registry; no tool built yet), proverbs (Wiktionary has 38 multi-word Arabic proverbs; each needs per-word bases), sentence decks (each Tatoeba word needs a base card), topics.
- Lessons: a Wiktionary gloss is often a homograph's rare sense, so every batch needs the review; grammar deck ids must be `ar-grammar-<path topic>`; a reading starting with ʿ or ʾ in prose needs the word "reading" before it; a gloss with `!`, `?` or a full stop is refused.

## 6. Completion session, non-word deliverables (2026-12-17)

Merged #2229 (`decks/ar-c-sentences`): `ar-sentences-1` (7 sentences, `ar-7000`..), `ar-proverbs-1` (14 proverbs, `ar-7100`..), `ar-topics.yaml` (6 grammar and 62 word topics). The one review found no card to drop and five proverb readings with leftover case endings, fixed. Everything is from the kaikki.org Wiktionary dump (2026-12-17); nothing is composed.

- **Sentences: 7.** Tatoeba's Arabic sentences are unvocalised and an Arabic card needs a reading, so none can be used without composing a reading. Wiktionary's usage examples carry vocalised text and a romanisation: 5,283 examples, 11 with a full sentence, 3 to 9 words, every word an existing card; 4 dropped as near-duplicates or with a case ending left. Source exhausted at the current word set; more words taught means more sentences qualify.
- **Proverbs: 14 of Wiktionary's 35.** Proverb entries without a romanisation (21) cannot give a reading and are left out. Jurisdiction is recorded as `SA` (an arbitrary choice for a pan-Arab saying; change it if the owner prefers another code).
- **Topics:** grammar topics only for the six decks built this session; the older grammar units (sound differences, emphatics, root and pattern, gender, nominal sentences, present) have no topic yet.
- **Culture: 0 of 72, blocked.** A culture card needs the Arabic text with all its vowels, because the reading is the source of the IPA and may not be composed. Arabic Wikipedia text has no vowels; Arabic Wikisource's classical poems are only partly vowelled (checked: Imru' al-Qais, Mu'allaqa); the one fully vowelled text on Wikisource is the Qur'an, not suitable as 72 "culture" cards. Wikimedia's API also rate-limited this container (HTTP 429, retry-after 35 s, honoured; the query then succeeded). A route would be a vowelled Wikisource work, found and checked by a person.
- **Situations: 12 of 14.** `post` and `emergency` wait for the services and emergencies words to be reviewed in.
- **Grammar still not built** (no Wiktionary table): future, comparison, pronoun suffixes, relative clauses, conditional clauses, reported speech, number-noun agreement; construct state (unvocalised indefinite and construct forms are the same string).

## 7. Culture pass (2026-12-23)

Culture 0 to 87 of 72. Merged #2367 (`decks/ar-c-culture`): `ar-culture-1..4` (`ar-8000..8086`): stories and writers, music, dress and craft, food, festivals, customs and places. One Sonnet review.

- Method: English Wikipedia's own articles (official dump of 2026-12-01, multistream by byte range; owner's "Yes" to dumps, 2026-12-22) give the Arabic name and the English opening sentence; the reading is from the Wiktionary entry (kaikki.org dump) or the article's own romanisation, made pausal; `ipa` from the engine. This replaces the "vowelled text needed" blocker of section 6: a published romanisation carries the vowels.
- The Wikipedia API returned HTTP 429 once; it was not called again.
- Left out: items with no published romanisation (among them dabke, mansaf and qatayef) and 13 whose Arabic name is already a card.
- For a native speaker: the romanisations made pausal and converted to the course's letters (`docs/review-queue/ar.md`).
- Proverbs, creators and recommendations already existed; nothing added.

## Gap fill, 2026-12-25 (deck audit group C)

#2578 (merged): 55 words (opinions, travel, agriculture, help) and the future tense. Not built: comparison, pronoun suffixes, relative clauses, conditional clauses, reported speech, number-noun agreement (each needs composed phrase tables). About 1,600 planned words in the other short units were not attempted.
