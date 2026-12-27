# Plan: the English course, taught from Hindi and Bengali

Owner, 2026-12-27: "The ui language will determine which language and alphabet
is greyed out with know it. And we need english from hindi and bengali as well.
Build that too."

The language the app is shown in, and that language's alphabet, are what a
learner is taken to know. With the app in Hindi or Bengali, English is
learnable and the Latin alphabet is not assumed, though the learner can say
they know it. Today both are fixed as known in the app
([App changes](#app-changes)).

## Scope

To the A1 mark, as the other courses' A1: the path, core files with English
targets, a Hindi and a Bengali layer for each, grammar units, lessons for the
Latin alphabet and sound lessons. There is no English layer. A2 and B1 are
planned on the path and not written. No culture, situations, facts or reading
decks.

Built on the branch `decks/en-a1`, off `decks-live`, as one pull request.

## Decisions

Each was made with a sensible default (CLAUDE.md, "Do not stop for
confirmation"); the owner can change any of them.

| Point | Decision |
|---|---|
| Variety | British spelling; IPA is Received Pronunciation from English Wiktionary; `tts: "en-IN"`. A final r is often said in India: the letter lesson says so. |
| Alphabet first | The three alphabet units open the path, before the phrasebook, because an English word has no reading in the learner's script. They are in `alphabet`, so a learner who reads Latin skips them. |
| Saying a word | Every word and phrase card's note starts with the sound in the learner's script: `उच्चारण: थैंक यू।`, `উচ্চারণ: থ্যাংক ইউ।`. No new deck field. |
| Old apps | Every `en` core, the path, the script guide and the sounds file is in `decks/min_app.json` at `0.19.0` (layers inherit it). `en` is already a shipped language code, so it is gated file by file, not under `languages`. |
| Narrow IPA | None yet: `tools/phonetic_languages.yaml` has no `en`, and narrow IPA is never written by hand. A follow-up. |
| Pictures | Only emoji already in `assets/pictures/`. No `picture_ask` yet: the question-word emoji are not bundled. |
| Gender | `genders: []`. No regions. |

## The path to A1

`decks/en/en-path.yaml` is written and complete; **deck writers do not edit
it**. Units: `en-script-letters`, `en-script-capitals`, `en-script-reading`;
then `en-phrasebook` + `en-first-words`; `en-sound-differences`; then

questions, pronouns, *be-and-have*, family, numbers-1-20, *articles*,
about-me, everyday-verbs, *present-simple*, adverbs, quantities, describing,
*question-forms*, time, location, more-verbs, *negation*, work, numbers-big,
food, groceries, market, directions, transport, body, places, things, home,
clothes, animals (A1).

Names in italics are grammar units: `en-grammar-<name>` and
`en-grammar-<name>-sentences`. The rest are theme decks `en-<theme>`.

Written already, as the model: `en-script-letters`, `en-script-capitals`, the
script guide `en-script`, `en-phrasebook` and `en-first-words`, each with its
two layers, and the entries in `decks/min_app.json` for **every** A1 file,
written or not. A unit that is not delivered is turned back into a `planned`
unit and its `min_app.json` entries removed before the pull request.

## Writing a deck

Copy `en-first-words` and its layers exactly. Rules on top of
[Deck-Format](Deck-Format) and the Hindi and Bengali writing rules of
[Plan-Content-Translation](Plan-Content-Translation):

- **Words.** Exactly the words of the unit's list below, in that order; none
  added, none swapped. Set cards do not count.
- **Ids.** From the unit's range, in order. An unused id stays unused.
- **Core.** `target`, `ipa`, `pos` (`noun`, `verb`, `adj`, `adv`, `pronoun`,
  `other`; `other` for numbers, prepositions, conjunctions and determiners),
  `tags`, note `n1`, `bases: "self"`, two `examples` with `ipa` and `bases`.
  A target of two words lists each word in `bases` instead.
- **Examples.** Short (2 to 6 words), everyday, two different sentences per
  card. Prefer words already taught. Every word of every example has a
  `bases` entry, with its meaning in each layer.
- **Meaning.** The everyday sense only, as short as the other courses' glosses.
  Where Hindi or Bengali has two common words, one is `native` and the other
  `alt_native`.
- **Note.** The sound first, then one teaching point that is true and useful
  to a Hindi or Bengali reader (a silent letter, a plural, a confusable word,
  a sound their language lacks). Compare with Hindi or Bengali, not with
  anything else. No invented facts.
- **Sound spelling.** As an Indian learner's dictionary writes it. `æ` ऐ /
  অ্যা; `ɒ` ऑ / অ; `v` व / ভ; `w` व / ওয়; `f` फ़ / ফ; `z` ज़ / জ়; `θ` थ /
  থ; `ð` द / দ; final *-er* अर / আর.
- **IPA.** From Wiktionary (`https://kaikki.org/dictionary/English/`), never
  from memory: the first RP or UK broad form, without slashes, dots or
  `(ɹ)`. Check the form is the sense taught (`use`, `read`, `close`, `live`
  have two). A sentence's `ipa` is its words' forms joined by spaces.
- **Not to touch.** `en-path.yaml`, `decks/min_app.json`, `decks/themes.yaml`,
  `decks/index.json`, `docs/review-queue/en.md`, any file of another unit, any
  file under `tools/` or `lib/`. Report doubts in your final message.
- Tags `"unreviewed"` on every file. Quote every text value and key.

The helper the model files were written with is
`en_build.py` in the session scratchpad (`scratchpad/en/`): a data file
(`DECK`, `CARDS`, `GLOSS`, `IPA`) goes in, the three deck files come out,
with sentence IPA joined and missing words fetched from kaikki. It is a
convenience, not the format; if it is gone, write the YAML as the model files
have it.

## Word lists and id ranges

| Unit | Ids | Words |
|---|---|---|
| `en-questions` (11) | en-0201 | who, where, when, why, how, which, whose, how many, how much, or, maybe |
| `en-pronouns` (33) | en-0301 | me, him, her, us, them, your, his, its, our, their, mine, yours, hers, ours, theirs, that, these, those, someone, anyone, everyone, nobody, something, anything, everything, nothing, myself, yourself, people, person, friend, boy, girl |
| `en-family` (25) | en-0401 | family, parents, son, daughter, brother, sister, husband, wife, baby, grandmother, grandfather, uncle, aunt, cousin, nephew, niece, grandson, granddaughter, grandchild, married, elder, younger, relative, mum, dad |
| `en-numbers-1-20` (20) | en-0501 | zero, eleven, twelve, thirteen, fourteen, fifteen, sixteen, seventeen, eighteen, nineteen, twenty, first, second, third, number, half, count, plus, minus, dozen |
| `en-about-me` (7) | en-0601 | name, age, live, from, student, language, country |
| `en-everyday-verbs` (33) | en-0701 | be, have, do, go, come, eat, drink, sleep, wake, see, hear, speak, say, read, write, sit, stand, walk, run, give, take, get, make, want, like, love, know, understand, open, close, buy, play, help |
| `en-adverbs` (50) | en-0801 | very, too, also, not, again, now, today, tomorrow, yesterday, always, often, sometimes, never, usually, soon, later, early, late, already, still, yet, just, only, really, quite, almost, together, alone, quickly, slowly, well, badly, easily, carefully, suddenly, then, inside, outside, up, down, away, back, everywhere, somewhere, nowhere, anywhere, exactly, certainly, finally, instead |
| `en-quantities` (30) | en-0901 | all, some, any, many, much, few, little, more, less, most, enough, lot, both, each, every, none, whole, part, piece, pair, group, kilo, gram, litre, metre, bottle, packet, bit, amount, double |
| `en-describing` (40) | en-1001 | new, old, young, long, short, tall, hot, cold, warm, clean, dirty, full, empty, heavy, light, fast, slow, easy, difficult, cheap, expensive, happy, sad, angry, tired, hungry, thirsty, beautiful, ugly, strong, weak, rich, poor, sick, healthy, busy, free, quiet, loud, kind |
| `en-time` (18) | en-1101 | time, day, morning, afternoon, evening, night, week, month, hour, minute, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday, weekend |
| `en-location` (14) | en-1201 | on, in, under, over, behind, beside, between, near, far, left, right, middle, opposite, front |
| `en-more-verbs` (32) | en-1301 | ask, answer, tell, call, show, find, look, listen, wait, meet, think, remember, forget, learn, teach, start, stop, finish, try, use, put, bring, send, pay, sell, cook, wash, laugh, cry, sing, need, leave |
| `en-work` (19) | en-1401 | work, job, office, school, teacher, doctor, nurse, farmer, driver, police, shopkeeper, engineer, worker, boss, company, salary, holiday, meeting, business |
| `en-numbers-big` (13) | en-1501 | thirty, forty, fifty, sixty, seventy, eighty, ninety, hundred, thousand, lakh, crore, million, last |
| `en-food` (64) | en-1601 | rice, bread, roti, wheat, flour, lentil, bean, pea, egg, milk, curd, butter, ghee, cheese, oil, salt, sugar, spice, pepper, chilli, turmeric, ginger, garlic, onion, potato, tomato, carrot, cabbage, cauliflower, spinach, brinjal, cucumber, lemon, fruit, apple, banana, mango, grape, coconut, meat, chicken, fish, mutton, vegetable, soup, salad, sweet, cake, biscuit, honey, tea, coffee, juice, breakfast, lunch, dinner, meal, snack, taste, spicy, sour, bitter, salty, ripe |
| `en-groceries` (16) | en-1701 | shop, grocery, list, bag, box, tin, jar, soap, toothpaste, matches, candle, detergent, shampoo, tissue, noodles, pickle |
| `en-market` (7) | en-1801 | market, price, money, rupee, change, bill, discount |
| `en-directions` (12) | en-1901 | road, street, way, turn, straight, corner, signal, map, north, south, east, west |
| `en-transport` (8) | en-2001 | bus, train, car, auto, taxi, bicycle, station, ticket |
| `en-body` (28) | en-2101 | body, head, hair, face, eye, ear, nose, mouth, tooth, tongue, lip, neck, shoulder, arm, hand, finger, thumb, nail, chest, stomach, waist, leg, knee, foot, skin, heart, blood, bone |
| `en-places` (42) | en-2201 | place, village, town, city, park, garden, hospital, clinic, bank, library, temple, mosque, church, gurdwara, college, university, restaurant, hotel, cinema, theatre, museum, airport, mall, pharmacy, factory, farm, field, river, sea, lake, hill, mountain, forest, beach, island, bridge, building, playground, zoo, court, stadium, hostel |
| `en-things` (39) | en-2301 | thing, table, chair, bed, door, window, book, pen, pencil, paper, phone, computer, television, radio, clock, watch, key, lock, lamp, fan, mirror, comb, towel, plate, cup, glass, spoon, knife, bucket, broom, umbrella, toy, picture, newspaper, camera, battery, wallet, scissors, needle |
| `en-home` (19) | en-2401 | home, room, kitchen, bathroom, bedroom, wall, floor, roof, stairs, balcony, yard, gate, neighbour, rent, electricity, tap, stove, fridge, cupboard |
| `en-clothes` (26) | en-2501 | clothes, shirt, trousers, skirt, dress, sari, kurta, sweater, coat, shoe, sock, slipper, cap, hat, glove, belt, scarf, colour, red, blue, green, yellow, black, white, brown, pink |
| `en-animals` (30) | en-2601 | animal, dog, cat, cow, buffalo, goat, sheep, horse, elephant, tiger, lion, monkey, bear, deer, snake, bird, hen, duck, crow, parrot, peacock, pigeon, frog, rat, mouse, ant, bee, fly, mosquito, butterfly |

**Set cards** (closed groups), at the deck's id range plus 79 (en-0280, and so
on): questions, the question words (who, where, when, why, how, which, whose,
and `en-0133` what); pronouns, two sets, the object pronouns and the
possessives; time, the seven days; clothes, the colours.

## Grammar units

Each is a grammar core (`kind: "grammar"`, a `pattern` with `slots` and
`entries`, each entry `lemma`, `key`, `ipa`, `forms`, `ipas`) with its two
layers (`pattern`: `name`, `slot_name`, `slots`, `entries`, `notes`), and a
sentences deck (`pos: "phrase"`, 16 cards, each with a note and two
`confusables` with a `why`). Only words the path has taught by that unit.
Slots and keys are permanent. As built (#2605), some sentences of the
present-simple, question-forms, negation and sound units still use words the
path teaches later.

| Unit | Sentence ids | Slots | Rows |
|---|---|---|---|
| `be-and-have` | en-4001 | `I`, `you`, `he / she / it`, `we`, `they` | be (am, are, is, are, are); have (have, have, has, have, have) |
| `articles` | en-4101 | `a / an`, `the`, `more than one` | house, child, man, woman, uncle, aunt, family, baby, person (people), friend, boy, girl |
| `present-simple` | en-4201 | `I / you / we / they`, `he / she / it` | go, come, eat, drink, sleep, read, write, do, have, see, speak, want, like, know, play, buy, walk |
| `question-forms` | en-4301 | `you`, `he / she / it`, `they` (`Do you go?`, `Does he go?`) | go, come, eat, drink, read, like, want, know, speak, play, sleep, write; sentences also ask with what, where, who |
| `negation` | en-4401 | `I / you / we / they`, `he / she / it` (`don't go`, `doesn't go`) | the same twelve verbs; sentences also use `is not`, `are not`, `am not` |

## Sound lessons and reading

- **`en-sound-differences`** (`kind: "grammar"`, slots `first` and `second`,
  as `af-sound-differences`): pairs Hindi and Bengali speakers merge: vet/wet,
  fan/pan, zest/jest, sip/ship, ship/sheep, full/fool, bed/bad, cot/caught,
  tin/thin, den/then, and school (no vowel before sk). Plus
  `en-sound-differences-sentences` (en-4801, 16 sentences).
- **`en-sounds`** (`kind: "sounds"`): contrasts `v-w`, `p-f`, `z-j`, `s-sh`,
  `t-th`, `d-th`, `short-long` (`within_word`, `["i", "ee"]`, `["u", "oo"]`),
  `e-a`; each layer names them.
- **`en-script-reading`** (en-9301, tags `"script"`, `hears: "form"`): spelling
  patterns: bat, bake, pin, pine, hop, hope, cub, cube, ship, chip, thin, moon,
  feet, rain, boat, coin, high, photo, quick, knot, wrist, ring, star, fern.

## Shares for the deck writers

Five, about equal, no file in common.

| Share | Units |
|---|---|
| 1 | questions, pronouns, family, numbers-1-20, about-me, everyday-verbs, grammar be-and-have |
| 2 | adverbs, quantities, describing, time, grammar articles |
| 3 | location, more-verbs, work, numbers-big, groceries, market, directions, transport, grammar present-simple, grammar question-forms |
| 4 | food, body, places, script-reading, sounds |
| 5 | things, home, clothes, animals, sound-differences, grammar negation |

## App changes

Not part of the deck pull request. Line numbers are main at 0.18.0. One rule
replaces the fixed English: **the app's language, in its own script, is known
and locked.** With the app in English, that is English and the Latin script.
With the app in Hindi or Bengali, English and the Latin script are not assumed
known. With the app in any other language, which English is not yet taught
from, both stay known by default, as today, but can be changed.

| Where | Change |
|---|---|
| `lib/core/languages/language_skills.dart:418-470` | `englishCode`, `englishKnownByDefault`, `withLatinKnown`: take the app's language and script. |
| `lib/app/language_skills.dart:46-49, 77, 87-103, 110-130, 200, 331, 491` | The default "known" entry, `ensureEnglishKnown`, `ensureLatinKnown`, forget and clean-up follow the app's language. |
| `lib/app/language_migration.dart:98-104, 135` | The same for the migration. |
| `lib/app/app_state.dart:2158, 4530` | No Latin reader is assumed through `en` when the app is not in English. |
| `lib/app/setup.dart:460, 693-695`; `lib/app/placement_recheck.dart:170`; `lib/app/course_explaining.dart:34` | The same default. With no language read, lessons are explained in the app's language. |
| `lib/core/languages/language_levels.dart:215` | A Latin skill starts "Well" only if the learner reads Latin. |
| `lib/features/languages/language_page.dart:405`, `language_skills_sheet.dart:138`, `language_pick_list.dart:176, 199` | Lock and hide the app's language, not English; do not preset Latin. |
| `lib/app/deck_catalog.dart:1475` | A script guide and sounds file come from the layer of the language that explains the course. Today it is English's, else whichever loads first, so a Hindi learner of English can be shown the Bengali guide. |
| `lib/app/placement_plan.dart:52` | A Latin script check for a learner not known to read Latin. |
| Course script choice | For English from Hindi or Bengali, offer no "without the alphabet": the cards have no reading to fall back on. |

Tests to change or add are those of `test/english_latin_default_test.dart`,
`language_skills_test.dart`, `language_skills_profiles_test.dart`,
`language_levels_app_test.dart`, `languages_page_test.dart` and
`onboarding_test.dart`, checking behaviour: app in Hindi, a fresh install
offers English to learn with its alphabet units; saying "I read the Latin
script" drops them; app in English, English and its Latin script are greyed at
Know it; the Hindi learner sees the Hindi script guide.

As built (decided in the app pull request, the owner can change any of them):

- **The lock** is on the sliders (the language page and its sheet, and setup's
  "Languages I know" and summary) and on setup's pills: speaking, listening and
  the reading and writing of the app's own script are greyed at Know it. What
  was already saved of those skills is shown as known and not written over, and
  shows again with the app in another language. This holds for English with the
  app in English too.
- **Reviews and facts** count the app's language, its own script read, as
  known, though nothing is saved for it: its sliders cannot be moved to say so.
  Not while a course practises it in that script.
- **Setup's app-language card** no longer says "We start at I get by. Tap to
  change.": nothing on it can be changed.
- **A course already going** in the language the app is changed to is left as
  it is: the tracks it practises keep their lessons and can be changed. A track
  locks once it is stopped.
- **Read of English** stays on with the app in Hindi or Bengali while the
  Latin letters are below Know it: its switch is drawn disabled. Write can be
  switched off. Saying the letters are known leaves the alphabet decks out.
- **English said not to be read** (below "I get by") takes the Latin script's
  Read and Write out of what is assumed. A skill never asked about stays
  assumed.

Changed on 2026-12-27 with the skill switches
([Plan-Language-Selection](Plan-Language-Selection.md), "Skill sliders, levels
and switches"). Owner: "B. But use the dual tone aesthetics. Build."

- **The app's script is locked at Know it in every course's letters**, so an
  app in English shows the Latin letters of Spanish as known and not to be
  changed. The Read and Write switches of that course stay. This replaces "the
  Latin script of another course is not locked".
- **A letters card on the English course** says that lessons start with the
  alphabet, or, at Know it, that they skip it.
- **A course already going** in the language the app is switched to keeps the
  behaviour above.

## Follow-ups

- Narrow IPA: an `en` entry in `tools/phonetic_languages.yaml`, then
  `tools/import_phonetic.py en`.
- Question-word pictures, once their emoji are bundled.
- A2 and B1, only when the owner asks.
