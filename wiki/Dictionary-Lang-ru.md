# Dictionary: Russian

Source of truth: this wiki page. The Russian dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Cyrillic, the language's own script (owner, 2026-12-04: headwords in the language's first script, all meanings in English). `scripts: ["CYRILLIC"]`, `forms_in_script: true`, `engines.reading: false` (no romanised headword, form or search alias). Search folds `ё` to `е` and `й` to `и` and removes the stress mark, so a learner types none of them; the entry keeps its true headword and forms.

## Numbers (rebuilt 2026-12-06 with the tools of #1951, #1956 and #1959, batch 9 config)

Reproducibility: build with `python3.12` (CI's Python, Unicode 15.0), on the tools of origin/main, as `python3.12 tools/dictionary_run.py ru --work W --out O`; the pack must pass `python3.12 tools/dictionary_validate.py --all dictionaries --index skip`. The packs under `dictionaries/` are built that way.

| | Before (batch 8 pack) | After |
|---|---|---|
| Entries | 51,542 | 51,529 (from 437,020 Wiktionary records) |
| Forms rows | 1,210,513 | 873,602 |
| Search keys | 617,028 | 616,794 |
| English gloss words | 35,400 | 35,392 |
| IPA coverage | 51,527 of 51,542 | 51,515 of 51,529 (99.97%) |
| Entries with Tatoeba examples | 17,997 | 19,549 |
| Entries with any example | 22,306 (43.3%) | 23,451 (45.5%) |
| Pack size (gzip shards, index and manifest) | 15,286,994 bytes | 14,195,926 bytes in 72 files (about 14.2 MB) |
| Form-of records not resolved | 27,855 | 27,925 |

Pack: `dictionaries/ru/` on `decks-live` (branch `dict/ru-pack`); config `tools/dictionary_langs/ru.yaml` on `main` (branch `dict/ru-config`).

## Batch 9 (2026-12-06): data fixes from the review

* **Stressed and unstressed copies are one row.** `filters.forms_dedupe_marks: true` merges a form row that differs from another only by the acute or grave stress mark into the marked row (tags united, the marked row takes the group's place). 335,944 rows were merged in 32,631 entries; entries holding such a pair fell from 32,870 to 2,654 (the rest are rows with two different stress placements, both marked, kept on purpose). The old pack had 337,809 such pairs.
* **A personal pronoun holds only its own forms.** The source gives each of `я ты он она оно мы вы они себя` the one shared table of all of them (about 70 rows tagged `personal`), so a search for `меня`, `ему` or `вам` found eight to ten pronouns. `personal` is now in `filters.drop_form_tags`; the form-of records (`меня`: genitive and accusative of `я`; `ему`: dative of `он` and `оно`) carry no `personal` tag and stay as redirect rows, so nothing the redirects know is lost. Tried and rejected: `no_forms_pos: ["pron"]` drops those redirect rows too and loses `меня` to `я`. Checked on the built pack: `меня` finds `я`; `ему` finds `он` and `оно`; `вам` finds `вы`; `нас` finds `мы`; `тебе` finds `ты`; `мне` finds `я`; `ей` finds `она`. Pronoun entries with 40 or more forms fell from 12 to 0 (`я` now 3 forms, `ты` 4, `мы` 3, `вы` 4, `они` 10). The pre-1918 `ея̈` is dropped by `headword_drop`.
* **Thirteen untagged obscene or slur headwords removed** (`filters.headword_drop`, anchored exact words; 15 source records, two being form-of records): `пиздун`, `пидорский`, `блядство`, `дрочила`, `аид` (the slur for a Jew), `жид` (its tagged slur sense was dropped already, and what was left, "niggard; miser", is the same slur), `даун`, `наебнуться`, `засрать`, `засирать`, `шлюха`, `лярва` (two entries, the common sense is "whore"; its rare mythological sense goes with it), `ея̈`. Kept as ordinary words: everything else of the list.
* **Two examples blocked** with `examples.block_phrases` on the Russian side (`фетиш мочи`, `ранобэ это тормоз`: "pee fetish", "is a retard"). The English side is covered by the shared `tools/dictionary_block_en.yaml`, which now also holds `retard` and `retards` (#1956, #1955).
* **One more example pair blocked** (owner, 2026-12-06): "Elon Musk is a Nazi", a political claim about a real person; ordinary Nazi examples stay. Config phrases read the Russian side only, so `\\bилон маск (?:нацист|наци)\\b` names its two Russian sentences (one is in the pack, under `наци`). Removing it shifted one other pick: `нацист` shows `Что ты знаешь о нацистах?` in place of `Я не нацист!`.
* **Leading `*` cut from forms** (`^\\*+` in `form_strip`): 61 rows such as `*мошки́` are now `мошки́` (0 left).
* New test searches: `меня`, `ему`, `вам`.

## What changed in the batch 8 rebuild (2026-12-05)

* **IPA is shipped.** `engines.ipa_input: "stressed_form"` hands the engine the source's canonical form row that is the headword plus the stress mark (`большо́й`), a hint only, never shipped. 47,818 of 51,547 source entries carry such a row. A sample of 30 polysyllabic entries drawn at random (seed 6) was read: all 30 put the stress on the marked vowel (`большой` bɐlʲˈʂoj, `вода` vɐˈda, `военный` vɐˈjenːɨj, `голодать` ɡəlɐˈdatʲ, `консультировать` kənsʊlʲˈtʲirəvətʲ ...). IPA and the narrow `[ ]` form come only from `tools/transcribe.py` and `decks/ru/ru-phonetics.yaml`.
* **Form-of targets resolve.** The source writes targets with the stress mark (`вода́`). `filters.target_fold: "marks"` looks them up by the search key with the combining marks removed (lookup only, exact match first, a folded key taken only when it is one headword's): 353,456 lookups landed by the folded key, and the unresolved count fell from 381,313 to 27,855. A look at all folded matches found 251 links (45 distinct spellings) where the target differs from the headword by `ё`/`е` or `й`/`и` besides the stress mark. Most are the same word spelled either way (`бытиё`/`бытие`, `ио́д`/`йод`, `загружённость`); a handful may join two different words (`берёг`/`берег`, `склёп`/`склеп`, `шлёпок`/`шлепок`, `тёлок`/`телок`, `чём`/`чем`). That is 0.07% of the folded links.
* **Sexuality senses dropped.** `filters.drop_sense_topics: ["sexuality"]` removed 10 senses (a sexual act, a fetish, a porn genre, two sexual initialisms, a slang sense of `окончание`); five entries were left with no sense or sentence and went with them, hence 51,542 entries. The one ordinary-looking casualty is `внутриполовой` (intrasexual).
* A `большого -> большой` form check was added to the pack's test searches.

## Limits

* **Stress marks and examples (fixed by #1956).** `forms_dedupe_marks` removes the unstressed twin rows, and the example linker used to key form rows with the stress mark kept, so 4,488 entries lost their Tatoeba examples (13,515 entries). With the linker fix (form rows are also indexed under their stress-stripped key when `forms_dedupe_marks` and `search.strip_marks` are on) the pack has 19,549 entries with Tatoeba examples and 23,451 with any example. A form held by two entries stays unlinked on purpose (`ему`, of `он` and `оно`).
* Form-of rows reach the table without `form_strip`: 37 pre-1918 forms (`ихъ`, `нёмъ`, `большимъ`, `словамъ`) that come from form-of records remain, since the strip patterns run on table rows only.
* A few untagged coarse words stay as ordinary dictionary entries (no tag marks them, and a learner meets them): for example `дрочить`, `манду`, `писька`, `пердун`, `ублюдок`, `трахать`, `педераст`, `говнистость`. Their example sentences are blocked by the lists; say if they should go too.
* The eight glosses holding a literal `((` are left as the source writes them.
* **Stress is guessed for a few entries.** 3,729 source entries have no stress-marked row; about 330 of them are polysyllabic and have no `ё` (phrases, a hundred single words such as `белый#phrase`, `молоток#intj`, `халиф#phrase`, mostly interjection and phrase pages). The engine guesses their stress and gets some wrong. A tool change would be needed to skip IPA when a polysyllabic word has no stress source; not requested yet.
* The narrow `[ ]` form is whatever the phonetic rules give; some quirks are the engine's (`хэштег` xɪˈʂtʲek). Not reviewed by a native speaker.
* 290,243 form rows were dropped as not in Cyrillic (the extract's romanisation rows); the pre-1918 spelling rows (`dated`, `ѣ`, a final `ъ`) are cut.
* Fourteen entries have no IPA (the engine cannot read `гвт/ч`, `Т9`, `с*кс`, ...).

## Examples and blocklist

Tatoeba `rus` (1,244,084 sentences): 3,790 pairs blocked (the shared block list now holds `retard`, `retards` and more; only one Tatoeba pair mentions a retard, and the Russian-side phrase already blocked it), a sentence is linked only when its English translation says one of the entry's glosses, and a Russian sentence with a Latin letter is dropped (`[a-z]`). The audit (`dictionary_validate.py --audit-blocklist`) finds 0 shipped examples hitting the block lists. The list is hand-derived stems (mat, sex terms, self-harm phrases); a native reviewer should read a sample.

## Checks

The pack validator passes: 10 test searches (a headword, `ё` and its `е` spelling, a form on its base word, `большого` on `большой`, `меня`, `ему` and `вам` on their pronouns, an English gloss), every entry has a gloss, no dropped tag or blocked word is left, size is far under the budget. `SPOTCHECK.md` beside the pack is a build aid, not a sign-off.
