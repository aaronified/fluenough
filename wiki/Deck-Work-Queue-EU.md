# Deck work queue: Basque A1 plan

Status (2026-12-12): owner order: Basque (`eu`, tracker #372) to A1 wave 1, thin, everything from Wiktionary, nothing composed ("Thin is fine. Just complete all to the best of your ability (and without any made up content, as everything shall be from wiktionary)."). Shape follows [Deck-Work-Queue-HU](Deck-Work-Queue-HU.md) and [Deck-Work-Queue-CA](Deck-Work-Queue-CA.md): one deck PR to decks-live, no engine. Deck PR: #2030 (`decks/eu-a1-wave1` to `decks-live`).

## 1. Audit and decisions

| What | State |
|---|---|
| Language entry | `assets/languages.yaml`: `eu`, Latin script, `tts` eu-ES. No change |
| Before | decks-live: `eu-phrasebook` (20 cards), `eu-first-words` (10 cards), English layers, `eu-path.yaml` of 83 units with unit 1 built |
| Source | The kaikki.org Wiktionary dump of Basque, fetched 2026-12-12 (18,747 records, 5,189 nouns, 10,743 verb records of which most are inflected forms, 1,025 adjectives); read whole for lemma entries, senses, head templates, declension tables and IPA |
| Engine | None for Basque in `tools/`; no `phonetic` written |

Decisions made by the builder:

- **Which words:** per planned A1 unit up to the A1 mark (`eu-animals`), a hand-named list of everyday Basque lemmas per unit; each was kept only if Wiktionary has a lemma entry (not a form-of entry) with a usable sense. Wiktionary's Basque topic categories are sparse (Occupations 66, Anatomy 57, Fruits 27), so categories could not drive selection as they did for Hungarian. Not a graded A1 list and no frequency ranking: Tatoeba was not used.
- **Dropped:** inflected-form-only entries (the question words non, nora, nondik, noren, nork, zergatik and noiztik, and possessives such as nire, zure, gure, are forms of nor, zer or the personal pronouns in Wiktionary), names, dialect-only senses (gaur is tagged Southern but is kept: today is its first sense), rare, archaic and vulgar senses, hyphenated words, and words whose first sense is not the everyday one when no everyday sense is listed (kotxe, hari, gai, pisu).
- **Gloss:** the first acceptable Wiktionary sense (parentheses removed, cut at a comma); for eduki (to have; to keep), egon, ibili, utzi, zelai, lur and a few others the sense a learner needs, taken from the entry's other listed senses; alternatives separated by a semicolon.
- **No readings:** Basque is written as read. **IPA** only where the entry gives one (broad, slashes removed), with Wiktionary's apical and laminal s marks kept.
- **Declension and stem notes (owner: say when a word changes its stem):** nouns and adjectives carry the absolutive singular and plural, the ergative singular (flagged when it is spelled like the absolutive plural) and the genitive singular from Wiktionary's declension table, the definite article -a being part of the singular form, and animate or inanimate where the head line says so. No stem change was found in the 575 words that the table shows beyond the article.
- **Verbs: synthetic or periphrastic:** each verb note gives Wiktionary's head line (the auxiliary, imperfect and future participles, short form and verbal noun), the conjugation type (NOR, NOR-NORK and so on) and whether the entry's table lists single-word present forms (synthetic, such as joan: noa, hoa, doa) or none (periphrastic, such as ikusi with the auxiliary du).
- **Examples:** none. The validator wants a `bases` entry for every word of an example; Tatoeba sentences come without them and composing lemma data is not allowed.
- **Not built:** grammar units, sound and script decks, units after the A1 mark (A2 and B1 are outside the owner ceiling).

## 2. Built

575 cards (`eu-0032` to `eu-0606`) in 25 word decks: questions 6, pronouns 26, family 26, numbers 1-20 24, about me 15, everyday verbs 31, adverbs 34, quantities 5, describing 47, time 18, location 15, more verbs 43, work 22, numbers big 6, food 44, groceries 6, market 11, directions 10, transport 15, body 39, places 33, things 34, home 15, clothes 13, animals 37.

Shortfall against the plan's 690 words is 115 net. Where the source ran out: questions 6 of 12 (the rest are forms), quantities 6 of 33 (few lemmas; most are determiners that Wiktionary files with other parts of speech), numbers big 6 of 14 (no 30, 50, 70 or 90 lemmas), about me 15 of 8 over, pronouns 27 of 36, family 26 of 27, food 44 of 69, things 34 of 42, places 33 of 46, clothes 13 of 28, home 15 of 21, time 18 of 19, groceries 6 of 17, market 12 of 8 over, more verbs 43 of 35 over, everyday verbs 32 of 36, adverbs 34 of 54, describing 50 of 43 over. Wiktionary has about 5,000 Basque lemmas; the words an A1 list needs but Wiktionary has only as forms or compounds were not built.

## 3. Final state

| PR | Base | What |
|---|---|---|
| #2030 | decks-live | 25 word decks and English layers, the path, `docs/review-queue/eu.md` |

Left for the owner: a Basque speaker's review of `docs/review-queue/eu.md` (whether the hand-named words are A1 level, the question words that were dropped as forms, the glosses and the declension notes). Branch to delete after merge: `decks/eu-a1-wave1`.

The one Sonnet review found gloss and note defects; fixed on the branch: zintzo, zuhur, abegikor, ibili, kontu, guztiak (a plural form) and franko dropped; hor and han glosses distinguished; the animacy note now says "inanimate or animate" where Wiktionary lists both.

## 4. Non-word deliverables (2026-12-17)

Three PRs to decks-live, card ids from eu-3000 (one agent, Sonnet): #2216 `decks/eu-c-grammar`, #2217 `decks/eu-c-situations-topics`, #2218 `decks/eu-c-culture`. Everything is copied from the kaikki.org Wiktionary dump of 2026-12-12 and from Wikipedia and Wikiquote (CC BY-SA); nothing is composed.

| Deliverable | Built | Plan |
|---|---|---|
| Grammar units | 14 of 14, as 16 decks: sound differences 19 pairs, spelling 27 letters, to be 2 verbs, present tense 11, ergative and absolutive 31 nouns, auxiliaries present and past (izan, edun), case suffixes 20 nouns x 15 cases, past tense 13, commands 5, conditional 10 and conditional-result 10, subordinate clauses 6, participles 78 verbs, relative clauses 3, reported speech 7 | 14 |
| Culture | 72 of 72 (eu-culture-1 to 4) | 72 |
| Proverbs | 25 | 25 |
| Situations | 13 sheets | 14 icons max |
| Topics | 14 grammar and 22 word topics | |
| Multi-word verbs | 20 of the 96 Wiktionary has | |

Why anything is short or left out:

- Grammar sentences decks: none; Wiktionary's Basque entries carry few examples, none with word bases, and none may be composed.
- To be and the auxiliaries have two rows each: Wiktionary has two verbs for to be, and only izan has a table among the auxiliaries; the edun forms come from Wikipedia's Basque verbs table, assembled from its morphemes, each form having a Wiktionary entry.
- Present, past, conditional: only verbs with one-word forms have rows (izan, egon, joan, etorri and the transitives with a table); the rest take a participle and an auxiliary (the participles deck). ekarri, eraman and erabili have no ba- or -ke rows in Wiktionary.
- Feminine informal forms (daukan) are left out: Wiktionary splits them into pieces that cannot be joined without composing.
- Commands: only the one-word imperatives Wiktionary tags (hadi, zaitez, zatoz, zoaz, zaude, ezazu); other imperatives sit in tables without person labels.
- Subordinate clauses 6 and reported speech 7 rows: the examples of Wikipedia's table of subordinator affixes and the entries for -la and -n; -(e)nez and -(e)lako have one row each. bai(t)- is left out (the Wikipedia example is garbled).
- Relative clauses: 3 verbs (egon, joan, etorri), the only ones whose tables list -n forms.
- Spelling: Wiktionary has letter entries only; the digraphs tx, ts, tz, rr, ll are shown by the pairs of the sound-differences deck. Wikipedia's Basque alphabet page could not be fetched (rate limit).
- Proverbs: Wiktionary has no Basque proverb entries (three phrases); the 25 come from English Wikiquote's Basque proverbs page (Jon Aske's collection) out of 45 with a clean English line; the others have markup or several variants.
- Culture: cards need an eu.wikipedia article; Kokotxa, Txuleta, Gernika pepper, Bacalao al pil-pil, Txangurro and others have none linked, and first sentences with unremovable respellings were swapped for other items.
- Situations: no post sheet (no letter or stamp card in the A1 decks); 13 of 14 icons.
- Multi-word verbs: 20 everyday noun + izan, egin or eman verbs of 96; the rest are rare, dialectal or crude.
- Not done: creators file entries for culture (the cards cite Wikipedia articles, as the Afrikaans decks do).
