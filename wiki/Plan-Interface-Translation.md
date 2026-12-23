# Plan: the app's interface in Indian languages

The app's own text (not deck content) in Hindi, Bengali, Gujarati, Tamil and Telugu.

## State

All five are on main (#2386, #2387), with every message translated. Not yet released.

## Owner's brief (2026-12-23)

> "Before app review, put opus agents to do app translations (ui, not content). The most easiest indic languages only. Hindi, bengali are must. Pick at least a couple between tamil, telugu, kannada, malayalam, and gujarati (based on your expertise, more than 2 is also fine, but you must be expert in those languages)."

> "Focus will be on practical (no obscure word to avoid common loanwords) and natural (bengali localisations are often horrible because they are not natural, check tippani repo to understand how to do Bengali)."

## Decisions

| Question | Decision |
|---|---|
| Languages | Hindi, Bengali, Gujarati, Tamil, Telugu. Kannada and Malayalam are left out: less confidence in natural wording |
| Method | One translator per language, following a style sheet; one review per pull request; a CI check on placeholders and plurals |
| Picker | The app-language picker (#46) is enabled, with "Phone language" as its first entry |
| Fallback | A phone in any other language gets English |
| Digits | Western digits in every language, Bengali included (as in Tippani) |
| Language names | Translated (`languageName`, `dialectName`), so a sentence does not carry an English name |
| Left in English | Release notes, What's New, error details, report labels, deck content |

## Style sheets

- [Core terms](Translation-Terms)
- [Bengali](Translation-Style-Bengali)
- [Hindi](Translation-Style-Hindi)
- [Gujarati](Translation-Style-Gujarati)
- [Tamil](Translation-Style-Tamil)
- [Telugu](Translation-Style-Telugu)

## Limits

- No native speaker has checked any translation. Confidence: high for register and grammar in Hindi and Bengali, medium for Gujarati, Tamil and Telugu, low for the IPA symbol names in all five.
- Bengali uses ঝালাই for review and অনুশীলন for practice, the reverse of Tippani, because the two mean different things here.
- Label lengths have not been seen on a screen; the app review does that.
- Language search matches the name exactly as shown: Telugu names that contain a zero-width non-joiner, and Hindi names with a nukta, must be typed with it.
