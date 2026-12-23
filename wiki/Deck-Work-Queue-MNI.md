# Deck work queue: Manipuri A1 plan

Status (2026-12-06): owner order: Manipuri (`mni`, tracker #1176) to the A1 mark of `mni-path.yaml` (`mni-animals`), then stop. Script decks, word units and the path; no A2/B1, no genre decks. Written in Meitei Mayek (the deck script of every new deck); the older first words and phrasebook are in Bengali script with their Meitei Mayek spellings. Shape follows [Deck-Work-Queue-KOK](Deck-Work-Queue-KOK.md) and [Deck-Work-Queue-SD](Deck-Work-Queue-SD.md): deck PRs to decks-live. No engine was written: Wiktionary's romanisation is the reading, so no `transcribe.py` function and no narrow IPA exist for Manipuri.

## 1. Audit and decisions (2026-12-06)

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `mni`, `iso639_3: mni`, scripts bengali and meitei_mayek (the order is the open decision below; PR `tools/mni-script-order` swaps them) |
| Before | decks-live: `mni-phrasebook` (15 cards, mni-9001..9015), `mni-first-words` (35 cards, mni-0001..0035), English layers, `mni-path.yaml` of 121 units with unit 1 built; all 50 cards headed in Bengali script, derived from the Meitei Mayek spelling and marked doubtful. No Manipuri dictionary pack (Bengali headwords: 0; Meitei Mayek: 611) |
| Sources | The Wiktionary extract (kaikki.org, 898 records, read 2026-12-06): 514 narrow `[ ]` IPA forms (many with tone marks), 29 broad `/ /` forms, 0 usage examples; en.wikipedia "Meitei script" (letters, IPA, names, lonsum, vowel signs, digits) and "Meitei language" (phonemes, number words, plural and compound-verb tables); Wiktionary character entries for the loanword letters (ꯒ ꯓ ꯕ ꯘ ꯙ ꯚ; the entries of ꯔ ꯖ ꯗ returned a server error); Unicode character names. Tatoeba has 5 Manipuri sentences (contributor translations, not used) and Primrose 1888 was not readable. No NC source |
| Engine | None. The reading is the extract's romanisation with the glottal mark ʼ written as an apostrophe. IPA is the extract's broad `/ /` form with syllable dots removed, only where it has no tone mark and every character passes the validator |

Decisions made by the builder:

- **Candidates come from the extract by field.** Parts of speech noun, verb, adj, num, pron, adv; names, characters, suffixes, prefixes, punctuation, interjections (all vulgar anatomy), conjunctions and particles are out; so are entries whose senses are "form of", "alternative", letter names, offensive or vulgar. A Wiktionary record is one entry; its senses are its meanings.
- **Theme assignment is by keyword on the extract's own glosses** (the lists are in `gen.py`, summarised here): family (father, mother, wife, husband, grandfather, child); body (head, eye, ear, nose, mouth, tongue, tooth, hand, leg, neck, belly, heart, bone, skin, hair, tail, horn and so on); animals (tiger, bear, elephant, horse, dog, cat, cow, deer, monkey, fish, bird, duck, snake, frog, ant and so on); food (egg, fruit, vegetables, tea, rice dishes); groceries (garlic, ginger, salt, spices, oil, uncooked rice, oats); home; places; things; time (day, night, morning, week, year, month, the weekdays); describing (adjectives only: size, age, taste, colour, wet, thick, straight and so on); everyday and more verbs (a list of basic verbs by their "to X" gloss); pronouns (pos pron and the people words). A sense goes to the first theme whose list matches; a word whose records match two themes is dropped, never guessed.
- **A headword with several entries is kept only when one entry matches a theme.** The card teaches the matched sense only; the other senses and entries are named in a note and the card is flagged in the review queue. Where two entries match, the word is dropped and listed (27 words, including the basic verbs ꯆꯥ eat, ꯂꯥꯛ come, ꯁꯤ die, ꯇꯧ do).
- **Cards the first words already teach are not written again** (17, for example ꯑꯩ, ꯃꯍꯥꯛ, ꯃꯤꯡ, ꯏꯁꯤꯡ), and the variants of taught numbers (ꯑꯃ, ꯅꯤꯄꯥꯜ) are left out. Sets and bases may `ref` the old cards.
- **Alternative spellings the extract links** (ꯈꯨꯟ and ꯈꯨꯜ village, ꯆꯤꯟ and ꯆꯤꯜ mouth, ꯐꯨꯟ and ꯐꯨꯜ zero, ꯇꯨꯔꯦꯟ and ꯇꯨꯔꯦꯜ river, ꯃꯈꯨꯖꯤꯟ and ꯃꯈꯨꯖꯤꯜ nail, and the Thursday forms) are one card with an `alt_target`.
- **Bengali spellings** go in `target_scripts: { bengali: ... }` only where the extract tags a form Bengali (ꯁꯃꯨꯗ꯭ꯔ sea, ꯅꯨꯡ stone, ꯑꯦꯂꯥꯏꯆꯤ cardamom; ꯏꯁꯤꯡ water is an old card); none is derived.
- **Readings** keep the extract's romanisation (c for ch, a macron for a long a, kh͟ for a conjunct) with the glottal mark ʼ (U+02BC) written as `'`, so every reading passes the validator's ASCII and ISO 15919 letters. The numbers 11 to 19 and the hundreds come from the Wikipedia table with the hyphens and accent marks removed and aa written as ā (the extract's own convention); 30 (starred as a reconstruction), 10,000 and the numbers from a million are left out.
- **IPA**: 5 word cards have one (ꯅꯨꯃꯤꯠ, ꯄꯦꯡꯕ, ꯌꯦꯟ, ꯁꯑꯣꯝ, ꯌꯦꯔꯨꯝ); 24 of the 27 letters and the 8 vowel-sign cards carry the IPA of the Wikipedia and Wiktionary tables. The 514 narrow Wiktionary forms are not used: `tools/import_phonetic.py` is the follow-up. No `phonetic` field was written by hand.
- **No examples and no `bases`**: no source gives a plain sentence for these words, so none was composed (the language is not in `FILLED_LANGUAGES`), and a word's root is not sourced, so `bases` is left out.

## 2. What was learned

- **The pack is thin.** 898 records give 265 safe word cards: of 164 unassigned glosses most are weather, nature, religion, abstract nouns and the long Wiktionary entries that start with ꯑ (nominalised phrases).
- **Wiktionary entries are polysemous and homographic.** Many monosyllables have 3 to 9 entries (ꯂꯩ, ꯆꯥ, ꯁꯤꯠ, ꯇꯥ). The basic verbs of an A1 course are the most affected.
- **Sources disagree.** Wikipedia names the letter ꯆ chil "lips", Wiktionary glosses ꯆꯤꯜ "mouth"; ꯂ lai is "God" in one table and "forehead" in the prose; the digit 8 and 9 have two names (nipān or nipāl, māpan or mapāl); the vowel of ꯑ is /ɐ/ in one table and /ə/ in another. Each is a row in the review queue.
- **Dropped words and why:** 27 words with unrelated entries; 8 by hand (ꯍꯥꯟ, ꯅꯤꯡꯇꯝ, ꯑꯛꯂꯥ, ꯂꯥ, ꯃꯌꯥꯡ, ꯊꯣꯛ, ꯊꯥꯅꯤꯜ, ꯂꯥꯏ); 3 with a long or messy gloss (ꯁꯟꯅꯤꯡꯍꯟꯕ, ꯁꯣꯏꯕꯨꯝ, ꯑꯇꯣꯡꯕ).
- **Several words share a gloss** (three birds, three words for direction, ꯃꯄꯥ and ꯄꯟꯊꯧ father): each is flagged and its note names the others.
- **The Wikipedia lonsum-I** in the sample sentence (ꯆꯥꯢ) is spelled with U+ABE2, a dictionary would write ꯆꯥꯏ; the lonsum card quotes it and is flagged.

Not built, with the reason:

| Unit | Why |
|---|---|
| sound-differences | no minimal-pair or contrast list is sourced; Wikipedia gives only the phoneme tables |
| questions | 2 safe words (ꯀꯗꯧꯉꯩ when, ꯀꯔꯝꯅ how); who, what and where are already in the first words |
| about-me | 1 safe word (ꯌꯨꯝꯅꯥꯛ surname) |
| adverbs | 1 safe word; quantities 5; location 0; work 3; market 5; directions 5 (three of them "direction"); transport 3; home 6; clothes 0 |
| script conjuncts (Bengali) | replaced by the Meitei Mayek decks |
| grammar: word order, pronouns and number, case markers, present tense | a unit needs forms or a table. Wikipedia gives SOV with one sentence (ꯑꯩ ꯆꯥꯛ ꯆꯥꯢ, I eat rice, spelling doubtful), the plural suffixes -ꯁꯤꯡ (-sing) and -ꯈꯣꯏ (-khoʼi) with one Roman-only pair (angaang, angaangsing) and three adjective examples in Roman only, and two compound-verb suffixes (-thok, -ning) with one aspect marker. No Meitei-script forms, so every table cell would be composed |

## 3. Final state, 2026-12-06

A1 stops here by the owner's order. State read from GitHub on 2026-12-06.

| PR | Base | What |
|---|---|---|
| #1992 | main | Meitei Mayek first in the `mni` language entry and a `meitei_mayek` script plan in `tools/gen_planned_paths.py`. Merged |
| #1996 | decks-live | Wave 1: four Meitei Mayek script decks (letters 27, final letters 8, vowel signs 8, numerals 10), 14 word units (265 cards, 8 sets: pronouns 8, family 9, numbers 1 to 20 11, everyday verbs 17, describing 38, time 16, more verbs 25, tens and big numbers 13, food 12, groceries 12, body 28, places 15, things 17, animals 44), the path to the A1 mark, `docs/review-queue/mni.md` (128 card rows). Ids: words mni-1100 to mni-2443, scripts mni-5000 to mni-5309 |

Left for the owner:

- **The open decision below.**
- A Manipuri speaker's review of `docs/review-queue/mni.md`: the gloss of every word card, the conflicts listed in section 2, the 27 dropped homographs, and the readings convention (c or ch, ʼ or none).
- A phonetician's check of the IPA of the script decks (ꯑ ɐ or ə, ꯎ and ꯏ length, the sign ꯪ əŋ) and of the sound of the loanword letters ꯔ ꯖ ꯗ (no source).
- Example sentences, `bases`, the thin units (section 2), and the grammar units: all need a second source (a published grammar such as Chelliah 1997, or a speaker).
- Narrow IPA: run `tools/import_phonetic.py` on the extract for the 514 narrow forms (its tone marks need a decision first).
- Branches to delete after merge: `decks/mni-a1-wave1`.

Lessons: the validator exempts Meitei Mayek from "script in prose" but the notes carry readings anyway; every deck of a language must share one `icon` (so the new decks keep মৈ until the script order is decided); decks-live and main share a working tree in a session, so build in a git worktree; a kaikki record's senses are one entry's meanings, while the same spelling in another record is a homograph; take word candidates from the extract by field and drop any word whose theme is not unique.

## DECIDED 2026-12-12: Meitei Mayek first (applied in PR #2052)

Owner: "Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)"; Meitei Mayek is the headword script, Bengali second. PR #2052 (decks-live) makes the 35 first words and 15 phrasebook cards Meitei-headed (ids unchanged), drops the tool-derived Bengali spellings (kept only for ꯏꯁꯤꯡ, tagged Bengali in Wiktionary) and sets icon ꯃꯩ on every deck. Font support exists (Noto Sans Meetei Mayek download, `font_check.dart`, validator). No new word cards: the Wiktionary extract is exhausted for safe A1 words (section 2). Open: the phrasebook is unsourced (recalled usage, Bengali/Hindi loans) and should be removed, which needs `mni` in `PHRASEBOOK_PENDING` in `tools/validate_decks.py` (a code change on main); the dictionary pack (611 Meitei Mayek entries) is now unblocked.

The original question, kept for the record:

### Bengali-first or Meitei Mayek-first (old)

The language entry lists `bengali` first and `meitei_mayek` second. The validator's script rules, the icon, the dictionary pack and every old card follow that order today; the new decks follow the other. A choice is needed.

| | Meitei Mayek first | Bengali first |
|---|---|---|
| What it means | The headword is Meitei Mayek (the script the Wiktionary extract, Unicode, Wikipedia and the Manipur government use for Manipuri), Bengali is the second script as a `target_scripts` spelling | Bengali script is the headword, as the 35 first words and 15 phrases are now; Meitei Mayek is the second script |
| Main downside | The 50 old cards must be rewritten (card ids stay): their `target` becomes the Meitei Mayek spelling they already carry, and their Bengali spelling (derived by a tool from the Meitei form and marked doubtful) moves to `target_scripts`; their language header changes | Almost nothing sourced is in Bengali: the dictionary has 0 Bengali headwords, every new card here has no Bengali spelling (only 3 have one tagged in the extract), so the 265 new cards and the script decks would be rewritten in the other direction with spellings nobody has sourced |

What changes with each choice:

- **The language entry order** is changed by a separate PR to main (branch `tools/mni-script-order`, commit cccbcc4); this branch needs it for Meitei-first and nothing for Bengali-first.
- **The Manipuri dictionary pack** (wiki/Dictionary-Queue.md: "skipped: owner decision pending (headword script)") waits on it: Meitei Mayek gives 611 entries, Bengali 0. Decks and dictionary follow the same first script.
- **The old decks** `mni-first-words` and `mni-phrasebook` keep `script: "bengali"` in this wave. Until the decision, the path mixes two decks of each script, which the app may draw with two scripts for one language.
- **The icon** is মৈ on every deck (the validator requires one icon per language). Meitei-first would use ꯃꯩ and change every deck's header.
- **Recommendation of the builder, not a decision:** Meitei Mayek first, because every source is in it and the Bengali forms are derived. The owner decides.

## 4. Completion pass, 2026-12-23

Deck PR [#2334](https://github.com/aaronified/fluenough/pull/2334) (decks-live): **open, not merged**. CI is green on its head and its one Sonnet review's findings are applied; the merge was refused by the session's permission system.

| Added | Source |
|---|---|
| 288 word cards | Wiktionary (kaikki.org extract) |
| 72 culture cards (3 decks) | English Wikipedia: Meitei-script name and first sentence (official dump) |
| 31 proverbs (2 decks) | English Wikipedia, "Meitei proverbs" table (most cite Primrose 1888; the book was not read) |
| 12 situation sheets | card ids only |
| Path | planned word counts restored to the original plan where the A1 wave had cut them |

| B1Progress for `mni` | Before (decks-live index) | With #2334 (computed from its head) |
|---|---|---|
| Planned words written | 296 / 2618 (11.3%) | 584 / 2837 (20.6%) |
| Grammar topics | 0 / 17 | 0 / 17 |
| Culture | 0 / 72 | 72 / 72 |
| Stage | alpha | alpha |

Gaps:

- **Words.** Wiktionary is used up for this pass. Left out: personal and clan names, letter names, vulgar words; 48 compound headwords whose parts no source glosses (the validator needs a `bases` entry for each part); 2 Tatoeba sentences, for the same reason.
- **Grammar.** The English Wikipedia "Meitei grammar" article gives only a handful of Meitei-script forms (plural -ꯁꯤꯡ, two gender markers), too few for a table.
- **Proverbs.** Meitei Wikipedia lists about 90 more, with no meanings, so they are not carded.
- **Unreviewed.** No Manipuri speaker has checked the cards. Three culture sources tagged as AI-generated on Wikipedia were replaced.
- **Branch to delete after merge:** `decks/mni-c-words`.
