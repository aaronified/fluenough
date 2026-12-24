import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/core/data/deck_parser.dart' show DeckParseException;
import 'package:fluenough/core/data/themes.dart';
import 'package:fluenough/core/search/fuzzy.dart';
import 'package:fluenough/core/search/query.dart';
import 'package:fluenough/core/search/romanised.dart';
import 'package:fluenough/core/search/script_of.dart';

void main() {
  group('typo-tolerant matching (#527)', () {
    test('travl and numbrs still find the travel and numbers decks', () {
      expect(matchWord('travl', <String>['travel']), MatchQuality.close);
      expect(matchWord('numbrs', <String>['numbers 1–20']), MatchQuality.close);
    });

    test('a swapped pair of letters is one typo: yuo finds you', () {
      expect(editDistance('yuo', 'you'), 1);
      expect(matchWord('yuo', <String>['you']), MatchQuality.close);
    });

    test('an exact word ranks above a start, above inside, above a typo', () {
      expect(
        matchWord('you', <String>['you (respectful)']),
        MatchQuality.whole,
      );
      expect(matchWord('you', <String>['your']), MatchQuality.start);
      expect(matchWord('you', <String>['thank you']), MatchQuality.whole);
      expect(matchWord('ank', <String>['thank']), MatchQuality.inside);
      expect(MatchQuality.whole.index < MatchQuality.close.index, isTrue);
    });

    test(
      'a word with nothing close finds nothing, and a short one is exact',
      () {
        expect(matchWord('helicoptr', <String>['bus, auto, cab']), isNull);
        expect(matchWord('xq', <String>['ab']), isNull);
        // Two letters are not corrected: "ye" is not "you".
        expect(matchWord('yo', <String>['you']), MatchQuality.start);
        expect(matchWord('ya', <String>['you']), isNull);
      },
    );

    test('a word in another script is matched exactly, never corrected', () {
      expect(matchWord('पानी', <String>['पानी']), MatchQuality.whole);
      expect(matchWord('पाना', <String>['पानी']), isNull);
    });

    test('a typo is put right with the nearest word, bare', () {
      String? right(String typed, List<String> fields) =>
          correctionOf(<String>[typed], <List<String>>[fields])?.text;
      expect(right('yuo', <String>['yes', 'you']), 'you');
      expect(right('you', <String>['you']), isNull);
      expect(right('watter', <String>['later, soon', 'water']), 'water');
      expect(right('hosue', <String>['jose', 'house (home)']), 'house');
      expect(right('grasias', <String>['(muchas gracias)']), 'gracias');
      expect(right('qzxvbnm', <String>['water']), isNull);
    });

    test('of several words as near, the one most things hold is meant', () {
      expect(
        correctionOf(
          <String>['thank', 'yau'],
          <List<String>>[
            <String>['thank yaw'],
            <String>['thank you'],
            <String>['thank you'],
          ],
        )?.text,
        'thank you',
      );
    });
  });

  group('a reading typed the everyday way (#2444)', () {
    MatchQuality? of(String typed, String reading) =>
        matchLoose(typed, looseReadings(<String>[reading]));

    test('finds a long vowel written short or doubled', () {
      expect(of('sayonara', 'sayounara'), isNotNull);
      expect(of('neellu', 'nillu'), isNotNull);
      expect(of('poolu', 'pulu'), isNotNull);
      expect(of('onesan', 'oneesan'), isNotNull);
      expect(of('okii', 'ookii'), isNotNull);
    });

    test('takes pinyin with tone numbers, run together, or v for u', () {
      expect(of('nihao', 'ni hao'), isNotNull);
      expect(of('ni3hao3', 'ni hao'), isNotNull);
      expect(of('lv', 'lu'), isNotNull);
      expect(of('lv', 'luse'), isNull);
    });

    test('is a weaker match than the word as it is, and never a guess', () {
      expect(of('sayonara', 'sayounara'), isNot(MatchQuality.whole));
      expect(of('sayonada', 'sayounara'), isNull);
      expect(of('పాలు', 'palu'), isNull);
    });
  });

  group('the tokens', () {
    test('kind:grammar with text is a chip and the text', () {
      final p = parseSearch('kind:grammar you');
      expect(p.kind, SearchKind.grammar);
      expect(p.text, 'you');
      expect(p.pending, isNull);
    });

    test('the culture tokens are chips that narrow the culture part', () {
      final p = parseSearch('kind:film creator:tagore year:1900-1950 ');
      expect(p.chips[SearchToken.kind], 'film');
      expect(p.chips[SearchToken.creator], 'tagore');
      expect(p.chips[SearchToken.year], '1900-1950');
      // kind:film is not a deck kind: the deck part is never narrowed by it.
      expect(p.kind, isNull);
      expect(cultureChipsOf(p.chips), hasLength(3));
      expect(deckChipsOf(p.chips), isEmpty);
      final f = CultureFilter.fromChips(p.chips);
      expect(
        (f.kind, f.creator, f.yearFrom, f.yearTo),
        ('film', 'tagore', 1900, 1950),
      );
    });

    test('status:done and kind:proverb are culture, status:learnt is not', () {
      final p = parseSearch('status:done kind:proverb ');
      expect(CultureFilter.fromChips(p.chips).done, isTrue);
      expect(CultureFilter.fromChips(p.chips).kind, 'proverb');
      final q = parseSearch('status:learnt kind:words ');
      expect(cultureChipsOf(q.chips), isEmpty);
      expect(deckChipsOf(q.chips), hasLength(2));
    });

    test('a year takes BCE years and a bad year stays text', () {
      final f = CultureFilter.fromChips(<SearchToken, String>{
        SearchToken.year: '-500--400',
      });
      expect((f.yearFrom, f.yearTo), (-500, -400));
      expect(parseSearch('year:abc ').text, 'year:abc');
      expect(parseSearch('year:-500 ').chips[SearchToken.year], '-500');
    });

    test('a token being typed opens its values and makes no chip yet', () {
      final p = parseSearch('kind:gr');
      expect(p.chips, isEmpty);
      expect(p.pending, SearchToken.kind);
      expect(p.pendingPrefix, 'gr');
    });

    test('a space after a whole value makes the chip, and a theme must be '
        'one the course teaches', () {
      final p = parseSearch(
        'status:not-learnt theme:market ',
        themes: <String>['market'],
      );
      expect(p.status, CardStatus.notLearnt);
      expect(p.theme, 'market');
      expect(parseSearch('theme:market ').chips, isEmpty);
    });

    test('writing a search back puts the chips first, in token order', () {
      expect(
        writeSearch(<SearchToken, String>{
          SearchToken.theme: 'market',
          SearchToken.kind: 'words',
        }, 'tea'),
        'kind:words theme:market tea',
      );
    });
  });

  group('a card status', () {
    CardStatus of(List<SkillState> skills, {bool setAside = false}) =>
        cardStatusOf(setAside: setAside, skills: skills);

    test('no schedule is not learnt; every skill 21 days out is learnt', () {
      expect(
        of(const <SkillState>[SkillState(scheduled: false)]),
        CardStatus.notLearnt,
      );
      expect(
        of(const <SkillState>[
          SkillState(scheduled: true, intervalDays: 21),
          SkillState(scheduled: true, intervalDays: 40),
        ]),
        CardStatus.learnt,
      );
    });

    test('a skill short of 21 days or unscheduled leaves a card learning', () {
      expect(
        of(const <SkillState>[
          SkillState(scheduled: true, intervalDays: 40),
          SkillState(scheduled: true, intervalDays: 20),
        ]),
        CardStatus.learning,
      );
      expect(
        of(const <SkillState>[
          SkillState(scheduled: true, intervalDays: 40),
          SkillState(scheduled: false),
        ]),
        CardStatus.learning,
      );
    });

    test('forgetting wins over learning, struggling over forgetting, and '
        'set aside over all', () {
      const due = SkillState(scheduled: true, intervalDays: 3, due: true);
      expect(of(const <SkillState>[due]), CardStatus.forgetting);
      expect(
        of(const <SkillState>[
          SkillState(scheduled: true, due: true, lapses: 5),
        ]),
        CardStatus.struggling,
      );
      expect(of(const <SkillState>[due], setAside: true), CardStatus.setAside);
    });
  });

  group('the script of a query', () {
    test('every letter has a script, and the most common one wins', () {
      expect(scriptOf('पानी'), 'devanagari');
      expect(scriptOf('জল'), 'bengali');
      expect(scriptOf('ఎందుకు'), 'telugu');
      expect(scriptOf('water 2'), 'latin');
      expect(scriptOf('123 ?'), isNull);
    });

    test('the ancient, Arabic, Odia and Thai scripts are told apart', () {
      expect(scriptOf('العربية'), 'arabic');
      expect(scriptOf('ଓଡ଼ିଆ'), 'odia');
      expect(scriptOf('ภาษาไทย'), 'thai');
      expect(scriptOf('שלום'), 'hebrew');
      expect(scriptOf('ᱥᱟᱱᱛᱟᱲᱤ'), 'ol_chiki');
      expect(scriptOf('\u{10000}\u{10001}'), 'linear_b');
      expect(scriptOf('\u{12000}\u{12001}'), 'cuneiform');
      expect(scriptOf('\u{13000}\u{13001}'), 'egyptian_hieroglyphs');
    });

    test('Arabic letters read as any Arabic-script course', () {
      for (final course in ['arabic', 'perso_arabic', 'shahmukhi']) {
        expect(scriptBelongsTo('arabic', <String>[course]), isTrue);
      }
      expect(scriptBelongsTo('arabic', <String>['hebrew']), isFalse);
      expect(scriptBelongsTo('odia', <String>['odia']), isTrue);
    });

    test('a Chinese variant reads Han', () {
      expect(scriptBelongsTo('han', <String>['han_traditional']), isTrue);
      expect(scriptBelongsTo('han', <String>['han_simplified']), isTrue);
      expect(scriptBelongsTo('latin', <String>['devanagari']), isFalse);
    });
  });

  group('theme tags', () {
    test('the transport theme carries the travel tag, others none', () {
      final themes = parseThemes(File('decks/themes.yaml').readAsStringSync());
      expect(themes.firstWhere((t) => t.id == 'transport').tags, <String>[
        'travel',
      ]);
      expect(themes.firstWhere((t) => t.id == 'first-words').tags, isEmpty);
    });

    test('tags must be a list of words', () {
      const bad =
          'schema: 1\nkind: themes\nthemes:\n'
          '  - { id: a, name: "A", tags: "x" }\n';
      expect(() => parseThemes(bad), throwsA(isA<DeckParseException>()));
    });
  });
}
