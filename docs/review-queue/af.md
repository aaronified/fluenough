# Review queue: Afrikaans (af)

Facets a deck builder doubts, for an Afrikaans reviewer. See [README](README.md). Rows are removed when a reviewer settles the card.

## Unit-level, course-wide and non-card rows (moved out of the facet table)

| card id | unit | question for the reviewer | raised by | date |
|---|---|---|---|---|
| course-wide | all units | [meaning] Glosses and notes are read from the en.wiktionary (kaikki) entries by builders, not by a speaker; check each for the everyday learner sense | AF-wave1 | 2026-12-03 |
| course-wide | all word units | [example] Examples are composed from fixed frames of taught words (Ek koop X; Die X is Y; My X is hier) and are not from a corpus; several are odd for abstract or mass nouns; South African words (rand, braai, stoep) appear in examples and need a check | AF-wave1 | 2026-12-03 |
| course-wide | all units | [ipa] Every ipa comes from tools/transcribe.py af, with known limits: w after a consonant is written v, ek/lekker/perd are read with the dialect æ in the dump but written ɛ, and loan-word stress is read by a table; check each against the dump or a speaker | AF-wave1 | 2026-12-03 |
| course-wide | grammar units | [note] nie after niks, niemand and geen: the notes say a closing nie often follows; some sentences (Daar is niemand., Dit is niks.) are written without it, so check both forms; is besig om te is left out for lack of a read example | AF-wave1 | 2026-12-03 |
| course-wide | quantities, time | [meaning] Quantities is short because the dump has no lemmas for half, double, most, few, less or dozen; months and seasons are not built (candidates ready); add them with another source | AF-wave1 | 2026-12-03 |
| course-wide | recommendations | [meaning] Native check: titles, years, briefings and quiz answers are paraphrased/composed from English Wikipedia plot summaries, not from the works; confirm each is correct and a fair level | RECO-2 | 2026-12-17 |
| course-wide | units 32 to 45 | [meaning] Words, glosses and notes are read from the en.wiktionary (kaikki) Afrikaans entries; the gloss is the dump's first sense (a few overridden to the entry's own wording), so check the everyday learner sense, esp. fees, gif, kil, guur, stoor, wen, oefen, naai, treffer | AF-C-path-1 | 2026-12-17 |
| course-wide | units 32 to 45 | [example] Examples are real Tatoeba sentences or Wiktionary examples whose every word resolved to a Wiktionary or taught-card gloss; token glosses are the entry's first sense, so check them in context (is, hou, beste, seun, goed) | AF-C-path-1 | 2026-12-17 |
| course-wide | units 32 to 45 | [ipa] ipa is plain tools/transcribe.py af output; Wiktionary's own IPA was not compared for these cards; loan words and compounds may be mis-stressed | AF-C-path-1 | 2026-12-17 |
| unit-level | grammar | [af-grammar-separable-particle-verbs, note] The twelve verbs are those whose Wiktionary verb template marks a sep particle; check each present and participle form | AF-C-path-1 | 2026-12-17 |

| course-wide | word units 61 to 83 | [meaning] Each gloss is the kaikki.org first sense of the chosen entry, chosen by English keyword search of the glosses; the sense may not be the everyday one (kolf, sin, mag, beperking, krag, kwessie, eer), so check each for the learner sense | AF-gaps-1 | 2026-12-25 |
| course-wide | word units 61 to 83 | [meaning] Words are short of the planned counts because the kaikki.org dump has no everyday lemma for the theme (travel 17 of 62, services 8 of 51, careers 21 of 56, weddings 9 of 51, law 16 of 41); no word was composed to fill them | AF-gaps-1 | 2026-12-25 |
| course-wide | word units 61 to 83 | [ipa] Every ipa is tools/transcribe.py af output (the engine on main), not the dump's IPA; loan words and compounds may be mis-stressed | AF-gaps-1 | 2026-12-25 |

| unit-level | grammar units 61, 66, 80 | [meaning] The rules are paraphrased from Afrikaanse taalleer and Werkwoordstyd in Afrikaans (af.wikipedia dump, 2026-12) into English by a builder; check each rule text. Sentences are Tatoeba pairs only, using only words taught before the unit: 8 subordinate, 3 passive, 2 reported; the yield is small, and some sentences are not clearly in the pattern (Ek het nooit kon dink dat ... is thought, not speech) | AF-gaps-1 | 2026-12-25 |
| unit-level | grammar units 70, 75 | [meaning] Relative clauses and conditional clauses stay planned: no read source here gives their rules (af.wikipedia Afrikaanse taalleer has one line on betreklike voornaamwoord; English Wikipedia's Afrikaans grammar page was rate-limited, HTTP 429, and its dump is too large) | AF-gaps-1 | 2026-12-25 |

## Full text of shortened or merged concerns

- af-2504 meaning (2026-12-03): robot: gloss traffic light (South African); is this the learner's sense, and is the loan-word stress right?
- af-2913 meaning (2026-12-03): jas: coat only; the dump also lists jas as crazy, which is not taught; is coat the usual sense?
- af-2741 ipa (2026-12-03): kamer: ˈkɑːmər with the long aa of the dump; engine gives a short a (kamər); also slaapkamer (af-2841) and sitkamer (af-2742)
- af-1383 note (2026-12-03): niemand: is a closing nie needed in Ek sien niemand (nie)? the examples use it without one
- af-1796 note (2026-12-03): geen: Hy het geen kinders; is a closing nie needed? no read source / geen, niemand, niks: a closing nie often follows (ek het geen idee nie); check how often the short form without nie is used
- af-1675 meaning (2026-12-03): bly: to live (somewhere) only; the adjective bly (happy) is covered by gelukkig; is this the right split?
- af-1690 meaning (2026-12-03): braai: built as a verb (to barbecue); is the South African noun use covered by the note?
- af-1942 meaning (2026-12-03): klok: clock; the dump has other senses (bell); is clock the learner's sense?
- af-4465 meaning (2026-12-17): Month names are written with a capital as Wiktionary lemmatises them; the A1 time deck writes the days in lower case; check which the course should use

## Facet rows (add new rows to this table)

| card id | unit | facet | concern (optional) | raised by | date |
|---|---|---|---|---|---|
| af-0103 | first-words | ipa | ek: written ɛk (standard); the dump has /æk/ in the dialect reading | AF-wave1 | 2026-12-03 |
| af-1738 | adverbs | ipa | lekker: ˈlɛkər against the dump /ˈlækər/ (dialect æ); also check the register of the gloss nice; tasty | AF-wave1 | 2026-12-03 |
| af-2983 | animals | ipa | perd: pɛrt against the dump /pæːrt/ (dialect æ) | AF-wave1 | 2026-12-03 |
| af-2996 | animals | ipa | kameelperd: stress and the vowel of perd; engine ˈkɑːmiəlpərt, the word may be kaˈmiəlpɛrt | AF-wave1 | 2026-12-03 |
| af-2995 | animals | ipa | olifant: engine ˈuələfant against the dump /ˈʊə̯.liˌfant/ (second vowel) | AF-wave1 | 2026-12-03 |
| af-2297 | food | ipa | jogurt: engine ˈjuəxœrt against the dump /ˈjo.xœrt/ | AF-wave1 | 2026-12-03 |
| af-2282 | food | ipa | aandete: engine ˈɑːndətə against the dump /ˈɑːntˌɪə̯.tə/ (ete read as iə.tə) | AF-wave1 | 2026-12-03 |
| af-2318 | food | ipa | pampoen: stress on the first syllable (engine) against the dump /pamˈpun/ | AF-wave1 | 2026-12-03 |
| af-2333 | food | note | koek: cake sense only; the dump flags a slang sense that is not taught; check the note and the examples | AF-wave1 | 2026-12-03 |
| af-2339 | food | ipa | sjokolade: engine ˈʃuəkɔladə against the dump /ˌʃu(ə̯).kuˈlɑː.də/ (stress and vowels) | AF-wave1 | 2026-12-03 |
| af-2356 | groceries | ipa | papier: engine ˈpɑːpir against the dump /paˈpiːr/ (stress and vowel length) | AF-wave1 | 2026-12-03 |
| af-2353 | groceries | ipa | beker: bəˈkɛr has no dump ipa; the word may be said with first-syllable stress (BEE-ker); check | AF-wave1 | 2026-12-03 |
| af-2565 | transport | ipa | motor: r after an unstressed schwa; engine ˈmuətɔr against the dump /ˈmʊə̯.tər/ | AF-wave1 | 2026-12-03 |
| af-2504 | directions | meaning | robot is glossed traffic light (South African); confirm this is the learner's sense and the loan-word stress | AF-wave1 | 2026-12-03 |
| af-2918 | clothes | ipa | onderbroek: d dropped in the dump /ˈɔnərˌbruk/; engine ˈɔndərbruk keeps the d | AF-wave1 | 2026-12-03 |
| af-2920 | clothes | ipa | aandrok: dump /ɑːnt.rɔk/ against engine ˈɑːndrɔk (d vs t) | AF-wave1 | 2026-12-03 |
| af-2910 | clothes | ipa | kleding: engine ˈkliədəŋ against the dump /ˈklɪø.dəŋ/, which may be wrong; check the first vowel | AF-wave1 | 2026-12-03 |
| af-2913 | clothes | meaning | jas: coat only; the dump's other sense, crazy, is not taught; confirm coat is the usual sense | AF-wave1 | 2026-12-03 |
| af-2741 | places | ipa | kamer: ˈkɑːmər with the long aa of the dump; engine gives a short a (kamər); also slaapkamer and sitkamer | AF-wave1 | 2026-12-03 |
| af-2846 | home | ipa | vloer: engine fluːr against the dump /flur/ (vowel length) | AF-wave1 | 2026-12-03 |
| af-2857 | home | meaning | mes: tableware card (knife) built in the home unit; check the examples fit | AF-wave1 | 2026-12-03 |
| af-2783 | things | ipa | horlosie: engine ˈɦɔrlɔsi against the dump /ɦɔrˈlʊə̯si/ (stress on the second syllable) | AF-wave1 | 2026-12-03 |
| af-2791 | things | ipa | koerant: engine ˈkuːrant against the dump /kuˈrant/ (stress on the second syllable) | AF-wave1 | 2026-12-03 |
| af-2788 | things | ipa | sambreel: engine ˈsambriəl against the dump /samˈbrɪəl/ (stress on the second syllable) | AF-wave1 | 2026-12-03 |
| af-2781 | things | ipa | skootrekenaar: engine ˈskuətrəkənɑːr against the dump /ˈskʊət.rɪə̯.kə.nɑːr/ (the re of rekenaar) | AF-wave1 | 2026-12-03 |
| af-2777 | things | ipa | foto: engine ˈfuətuə; check the second vowel | AF-wave1 | 2026-12-03 |
| af-2147 | work | ipa | boer: engine buːr, Wikipedia /ˈbur/ (vowel length) | AF-wave1 | 2026-12-03 |
| af-2634 | body | ipa | neus: engine niøs; Wikipedia /ˈnʏəs/; sources and engine disagree on eu | AF-wave1 | 2026-12-03 |
| af-1447 | family | ipa | seun: engine siøn against the dump /syœn/ (eu) | AF-wave1 | 2026-12-03 |
| af-1879 | describing | ipa | mooi: engine moːi against the dump /ˈmoːi̯ ~ muə̯j/ (two readings) | AF-wave1 | 2026-12-03 |
| af-1871 | describing | meaning | kort: also check the dialect vowel and whether short is the first sense for a learner | AF-wave1 | 2026-12-03 |
| af-1383 | pronouns | note | niemand: check whether a closing nie is needed in Ek sien niemand (nie); the examples have none | AF-wave1 | 2026-12-03 |
| af-1384 | pronouns | note | niks: same question about a closing nie; the examples use it without one | AF-wave1 | 2026-12-03 |
| af-1796 | quantities | note | geen, niemand, niks: a closing nie often follows; check how often the form without nie is used (no source read) | AF-wave1 | 2026-12-03 |
| af-0641 | grammar | note | moenie: Moenie huil nie; the closing nie is not in the Wiktionary entry, only the gloss; standard form, speaker check | AF-wave1 | 2026-12-03 |
| af-1304 | questions | ipa | wanneer: ˈvaniər from the engine; check the second syllable (dump reading) | AF-wave1 | 2026-12-03 |
| af-1675 | everyday-verbs | meaning | bly: only to live (somewhere); adjective bly (happy) is covered by gelukkig; confirm the split | AF-wave1 | 2026-12-03 |
| af-1651 | everyday-verbs | meaning | kom: verb to come only; the noun kom (bowl) is not built | AF-wave1 | 2026-12-03 |
| af-1690 | everyday-verbs | meaning | braai is built as a verb (to barbecue); check the note covers the South African noun use | AF-wave1 | 2026-12-03 |
| af-1674 | everyday-verbs | ipa | werk: engine vɛrk against the dump /ʋɛːrk/ (known limit of the engine) | AF-wave1 | 2026-12-03 |
| af-0106 | first-words | note | sy: she; the possessive sy (his) is not taught and the examples only use she | AF-wave1 | 2026-12-03 |
| af-2009 | location | meaning | ver: far; check the examples and the dump gloss | AF-wave1 | 2026-12-03 |
| af-1942 | time | meaning | klok: clock; the dump has other senses (bell); confirm clock is the learner's sense | AF-wave1 | 2026-12-03 |

## Words left out of the A1 build

Each unit's dropped words with the reason, so a reviewer can add them later. Words already built in another unit are not listed.

**about-me:** leeftyd (formal, no plural in the dump); ou, landsnaam, verhoognaam, nooiensvan, aftands, ou-ou, set (informal, not A1 or not a word); nooi (mistress, girlfriend senses, unsafe); grys, grou (describing unit).
**pronouns:** mens (generic one, grammar); elk, ieder, elkeen (literary or same as iedereen); enigste; fokkol (vulgar); ekke (emphatic, no IPA); die.
**questions:** waarnatoe, waarheen, waarvan (formal or relative); kwessie (matter); as, toe (grammar).
**family:** niggie (niece or cousin, check use); eggenoot, eggenote (formal); oorgrootvader, oumagrootjie (long chain); weduwee, wewenaar (not A1).
**adverbs:** bietjie (needs 'n, which a card base cannot hold); maar, veral, toe, tog, mos, sommer, darem, nes, juis, danig, fel, eg (several senses or particles); hyphenated or multi-word idioms (af en toe, nou-nou, op pad, as't ware and others); formal or literary (daarheen, hiernamaals, sodoende, kortliks and others); doubtful or vulgar (fokkol, rêrag, omsons).
**location:** aan, bo, bokant, boonste, boonop, onder, oor (separable particle or many senses, no natural frame); doer (no IPA); linkerkant, regterkant (need aan); hiernatoe, daarnatoe, soontoe, daarheen (formal); hyphenated or multi-word (op pad, plek-plek).
**directions:** adres (to places or home); stad, dorp, weg (places, two senses); juis, korrek, skeef, skoon (describing); nè (grammar); Noord-Masedonies and other hyphenated nationalities; soutpiel, rooinek, Engelsman (derogatory).
**time:** Januarie to Desember and somer, winter, herfs, lente, seisoen (left out for the count, candidates ready); laas, toe, gisteraand, laasnag, vannag, laatmiddag (need the past tense or ambiguous); ordinals such as tweede and hyphenated compounds; nou-nou, nou die dag, af en toe (multi-word).
**quantities:** al (same word as the adverb); bietjie, paar, massa, klomp (need 'n); enkel (unrelated senses); half, helfte, dubbel, meeste, minder, weinig, dosyn (no dump lemma with a usable gloss); honderd, duisend (numbers-big); fokkol (vulgar).
**numbers:** seshonderd, sewehonderd, agthonderd, negehonderd (same pattern as the built hundreds); neëntig (variant, no IPA).
**everyday-verbs and more-verbs:** separable compounds (aangaan, afgaan, opgaan, ingaan, weggaan, aankom, uitvind and similar, a grammar topic); hardloop, vat, sluit, leef, hou van (trimmed, overlap or two words); was (past of wees or to wash); laat, mag (auxiliary or causative); haat, gooi, werp, knip, klim (trimmed); herinner (two directions, onthou covers it); toon, beskryf, bekostig (formal); jok, piemp, skel, tjoef, tik, parra (slang or vulgar); idioms and multi-word entries.
**work:** werk, braai (same word as a built verb); leraar (reverend or teacher), onnie, bediende (servant), amp, buro, staf, staking (ambiguous or abstract); long compounds (bankbestuurder, mynwerker, werksverlies); shop types (klerewinkel, koffiewinkel, cuca-winkel); dok, gatta, sangoma (informal or slang); verpleegkundige, verpleër (synonyms of nurse).
**places:** boekery, siekehuis (second words for library and hospital); klerewinkel, stadsaal, sportveld, boereplaas, tempel (rarer places); inhabitants of cities (Brusselaar, Luxemburger, Vatikaner); cuca-winkel, huisie-huisie (hyphenated); compounds and technical words (polisiestasie, plaasmoord, lughawe terminal).
**home:** leunstoel, stoof, plafon, verdieping (could follow); afdak, dakpan, hok, kooi, lapa, stoep-type regional words; science and nationality matches (halogeen, Tadjik); two-word entries (periodieke tabel, oopplan kombuis).
**body:** hoof (formal, kop built); wang, kies (cheek, no IPA); keel, enkel, pols, nier, lewer, nael (trimmed, could follow); lyf, lyk (corpse senses); bek, snawel, boepens, boep (derogatory or slang); medical compounds; koek (vulgar sense); idioms and verbs (abba, dophou, spoeg).
**clothes:** T-hemp (hyphenated); das (badger, hyrax, tie: clothing sense not first); pels, mantel, hoëhakskoen, klomp, skoensool (rare); boks, strik (verbs); jas other sense (crazy).
**describing:** bly (same word as the verb), maklik, nou, waar, lekker, juis, eg, ruim, al (same as a built card); lig, dig, reg (unrelated senses); kil, lief, helder, guur, maer, wyd, dik (trimmed, maer and dik sensitive); gaaf, kief, kliphard, slimjan (slang); intensive, comparative and attributive forms of oud (not lemmas); Kaaps and other nationality or hyphenated adjectives; rare or technical colours (smaraggroen, vlootblou).
**food and groceries:** brekfis (ontbyt covers it); voedsel, voeding, kitskos (nutrition and compounds); skottel, mes, vurk, glas (tableware, home); lam (plural lammers looks odd, check); pruim (plum or tobacco quid); oranje (describing); rare or regional dishes (hertzoggie, sosatie, waterblommetjiebredie, bokkom); heerlik, lepel, bord, kook, proe, peper, pasta, kerrie, pizza (not read as Afrikaans lemmas in the dump); koppie (diminutive, no IPA); kardoes, woefkardoes, kossak (rare).
**things:** hyphenated e-boek, e-leser, kiek (rare); compounds and technical words (kookboek, resepteboek, speelkaart, foonnommer); doos, deurtrekker (vulgar or derogatory senses); halssnoer (ketting covers it); keyword matches through other senses (klip, hamer, kis, munt, pas).
**animals:** esel, donkie, uil, arend, akkedis, rot, mug, buffel, kwagga, tier (ambiguous: tiger or leopard), beer (bear or boar), haas (hare or rabbit meat), ot, swyn (pig words), teef, reun, woef (trimmed or baby talk); specific species and compounds (aasvoël, hamerkop, kameel, likkewaan, vlermuis); bek (derogatory), kikvors (dated).
**market and transport:** botjie, dokgeld, lobôla, vlooimark, prysverhoging (rare or cultural); idioms (tyd is geld); halte, bushalte (no IPA); kar, wa, kombi (loan-word stress), vragmotor, trem, sloep (other vehicles, trimmed); drywer, busbestuurder, vlieënier (work unit); compounds and technical words (grootpad, karwassery, spaarwiel).
| af-2722 | places | ipa | teater: engine writes first-syllable stress, Wiktionary has final stress | AF-wave1 | 2026-12-03 |
| af-2711 | places | ipa | moskee: engine writes first-syllable stress, Wiktionary has final stress | AF-wave1 | 2026-12-03 |
| af-2709 | places | ipa | universiteit: engine writes first-syllable stress, Wiktionary has final stress | AF-wave1 | 2026-12-03 |
| af-2729 | places | ipa | oseaan: engine writes first-syllable stress, Wiktionary has final stress | AF-wave1 | 2026-12-03 |
| af-2158 | work | ipa | salaris: engine writes first-syllable stress, Wiktionary has final stress | AF-wave1 | 2026-12-03 |
| af-2861 | home | ipa | spieël: ipa comes from the engine; check the vowel and length | AF-wave1 | 2026-12-03 |
| af-9004 | culture | meaning | English cut at nested brackets in the article's first sentence; the words left are the article's own | AF-culture | 2026-12-17 |
| af-9012 | culture | meaning | English cut at a respelling of the name in the article's first sentence; check the pairing | AF-culture | 2026-12-17 |
| af-9017 | culture | meaning | English cut at an IPA respelling in the article's first sentence; check the pairing | AF-culture | 2026-12-17 |
| af-9105 | culture | meaning | English cut at a bracketed Portuguese name in the article's first sentence; check the pairing | AF-culture | 2026-12-17 |
| af-9316 | culture | meaning | Anthem line with Wiktionary's own English; the date 1921 is the date in Wiktionary's citation, not checked elsewhere | AF-culture | 2026-12-17 |
| af-9002 | culture | ipa | Name read by the engine; check the stress and the vowels of boerewors | AF-culture | 2026-12-17 |
| af-9010 | culture | ipa | Cape Malay loan name read by the engine; check stress and vowels of sosatie | AF-culture | 2026-12-17 |
| af-9013 | culture | ipa | Loan-like name read by the engine; check stress and vowels of skilpadjies | AF-culture | 2026-12-17 |
| af-4465 | calendar | meaning | month names are capitalised as in Wiktionary, the A1 time deck writes days lower case; check which to use | AF-C-path-1 | 2026-12-17 |
