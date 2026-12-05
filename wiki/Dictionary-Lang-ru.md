# Dictionary: Russian

Source of truth: this wiki page. The Russian dictionary pack, built with the pipeline of [Dictionary-New-Language](Dictionary-New-Language); format in [Dictionary-Pack-Format](Dictionary-Pack-Format); plan in [Plan-Dictionary](Plan-Dictionary). Status: **Sourced: Wiktionary / Tatoeba** (Wiktionary CC BY-SA 4.0 through kaikki.org; Tatoeba CC BY 2.0 FR). It is not shown as checked by a native speaker.

## Script taken

Cyrillic, the language's own script (owner, 2026-12-04: headwords in the language's first script, all meanings in English). `scripts: ["CYRILLIC"]`, `forms_in_script: true`, `engines.reading: false` (no romanised headword, form or search alias). Search folds `ё` to `е` and `й` to `и` and removes the stress mark, so a learner types none of them; the entry keeps its true headword and forms.

## Numbers (rebuilt 2026-12-05 with the tools of PRs 1925, 1931, 1936, 1939, 1940, 1944)

| | Before (2026-12-04) | After |
|---|---|---|
| Entries | 51,547 | 51,542 (from 437,020 Wiktionary records) |
| Forms rows | 886,645 | 1,210,513 |
| Search keys | 616,511 | 617,028 |
| English gloss words | 35,404 | 35,400 |
| IPA coverage | none (held back) | 51,527 of 51,542 (99.97%) |
| Entries with Tatoeba examples | 17,997 | 17,997 |
| Entries with any example | 22,307 | 22,306 (43.3%) |
| Pack size (gzip shards, index and manifest) | 12,283,674 bytes | 15,286,994 bytes in 72 files (about 15.3 MB) |
| Form-of records not resolved | 381,313 of 403,835 | 27,855 of 403,265 |

Pack: `dictionaries/ru/` on `decks-live` (branch `dict/ru-pack`); config `tools/dictionary_langs/ru.yaml` on `main` (branch `dict/ru-config`).

## What changed in this rebuild

* **IPA is shipped.** `engines.ipa_input: "stressed_form"` hands the engine the source's canonical form row that is the headword plus the stress mark (`большо́й`), a hint only, never shipped. 47,818 of 51,547 source entries carry such a row. A sample of 30 polysyllabic entries drawn at random (seed 6) was read: all 30 put the stress on the marked vowel (`большой` bɐlʲˈʂoj, `вода` vɐˈda, `военный` vɐˈjenːɨj, `голодать` ɡəlɐˈdatʲ, `консультировать` kənsʊlʲˈtʲirəvətʲ ...). IPA and the narrow `[ ]` form come only from `tools/transcribe.py` and `decks/ru/ru-phonetics.yaml`.
* **Form-of targets resolve.** The source writes targets with the stress mark (`вода́`). `filters.target_fold: "marks"` looks them up by the search key with the combining marks removed (lookup only, exact match first, a folded key taken only when it is one headword's): 353,456 lookups landed by the folded key, and the unresolved count fell from 381,313 to 27,855. A look at all folded matches found 251 links (45 distinct spellings) where the target differs from the headword by `ё`/`е` or `й`/`и` besides the stress mark. Most are the same word spelled either way (`бытиё`/`бытие`, `ио́д`/`йод`, `загружённость`); a handful may join two different words (`берёг`/`берег`, `склёп`/`склеп`, `шлёпок`/`шлепок`, `тёлок`/`телок`, `чём`/`чем`). That is 0.07% of the folded links.
* **Sexuality senses dropped.** `filters.drop_sense_topics: ["sexuality"]` removed 10 senses (a sexual act, a fetish, a porn genre, two sexual initialisms, a slang sense of `окончание`); five entries were left with no sense or sentence and went with them, hence 51,542 entries. The one ordinary-looking casualty is `внутриполовой` (intrasexual).
* A `большого -> большой` form check was added to the pack's test searches.

## Limits

* **Stress is guessed for a few entries.** 3,729 source entries have no stress-marked row; about 330 of them are polysyllabic and have no `ё` (phrases, a hundred single words such as `белый#phrase`, `молоток#intj`, `халиф#phrase`, mostly interjection and phrase pages). The engine guesses their stress and gets some wrong. A tool change would be needed to skip IPA when a polysyllabic word has no stress source; not requested yet.
* The narrow `[ ]` form is whatever the phonetic rules give; some quirks are the engine's (`хэштег` xɪˈʂtʲek). Not reviewed by a native speaker.
* 290,365 form rows were dropped as not in Cyrillic (the extract's romanisation rows); the pre-1918 spelling rows (`dated`, `ѣ`, a final `ъ`) are cut.
* Fifteen entries have no IPA (the engine cannot read `гвт/ч`, `Т9`, `с*кс`, ...).

## Examples and blocklist

Tatoeba `rus` (1,244,084 sentences): 3,728 pairs blocked, a sentence is linked only when its English translation says one of the entry's glosses, and a Russian sentence with a Latin letter is dropped (`[a-z]`). The audit (`dictionary_validate.py --audit-blocklist`) finds 0 shipped examples hitting the block lists. The list is hand-derived stems (mat, sex terms, self-harm phrases); a native reviewer should read a sample.

## Checks

The pack validator passes: 7 test searches (a headword, `ё` and its `е` spelling, a form on its base word, `большого` on `большой`, an English gloss), every entry has a gloss, no dropped tag or blocked word is left, size is far under the budget. `SPOTCHECK.md` beside the pack is a build aid, not a sign-off.
