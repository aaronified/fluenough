# Plan: courses taught from Hindi and Bengali

Deck meanings, notes and titles in Hindi and Bengali, so a course can be learnt from either.

## Owner's brief (2026-12-24)

> "Next we need content translations. Telugu, kannada, marathi, tamil, and malayalam from Hindi and Bengali. Then all languages from Hindi and Bengali. After the fixes. Put one opus session for each (3 together)."

## Order

| Step | What |
|---|---|
| 0 | The app review's fixes are merged |
| 1 | Telugu, Kannada, Marathi, Tamil, Malayalam from Hindi and Bengali |
| 2 | Every other course from Hindi and Bengali |

One Opus session per course, three at a time. A session writes both languages of its course.

## How

These are defaults, taken without asking; the owner can change any of them.

| Question | Default |
|---|---|
| Where | `decks/<language>/hi/` and `decks/<language>/bn/` layers on `decks-live`; cores do not change ([Core and layer files](Deck-Format#core-and-layer-files)) |
| Source | The English layer, read beside the word being taught. A card's meaning does not change |
| Pull requests | One per course, both languages, one Sonnet review |
| Partial courses | None. A card a layer does not translate is not taught, so a course is merged only when its layers are complete |
| Checked | Tagged `unreviewed`; no native speaker |
| Readings | Stay in Latin letters, as in the cores |

## Before the first course

- List the text outside the layers that is keyed by language: reading decks, the path, situations, topics, the sentence bank. Facts files already have Bengali and Hindi.
- Check that the released app offers a second language for a course as planned.
- Before step 2 reaches them, split the single-file word decks of Gujarati (157) and Japanese (51) into cores and layers.

## Size

| Course | English words in its layers |
|---|---|
| Tamil | 130,000 |
| Telugu | 106,000 |
| Marathi | 101,000 |
| Kannada | 69,000 |
| Malayalam | 44,000 |

The five come to about 450,000 words, so 900,000 to write in two languages. The layers of all courses are about 12 times as large as those of the five.
