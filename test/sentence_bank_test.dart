// The sentence bank and a course's answers (Plan-Sentence-Building, "File
// format"): the files are read tolerantly, an entry that cannot be read costs
// itself and is named, and an answer must be for a bank sentence and be built
// from tiles that make up its target.

import 'dart:io';

import 'package:fluenough/core/data/deck_parser.dart';
import 'package:fluenough/core/data/sentence_bank.dart';
import 'package:flutter_test/flutter_test.dart';

const _bankHead =
    'schema: 1\nkind: "sentence-bank"\nlanguage: "en"\nsentences:\n';

String _sentence(
  String id, {
  String text = 'The dog sleeps.',
  String types = '["statement", "present"]',
  String steps = '["present-simple"]',
  String difficulty = '1',
}) {
  return '  - id: "$id"\n    text: "$text"\n    types: $types\n'
      '    steps: $steps\n    difficulty: $difficulty\n';
}

SentenceBank _bank(List<String> sentences) {
  return parseSentenceBank(_bankHead + sentences.join());
}

const _answersHead =
    'schema: 1\nkind: "sentence-answers"\nlanguage: "te"\nbank: "en"\n'
    'answers:\n';

String _answer(
  String id, {
  String target = 'కుక్క నిద్రపోతోంది.',
  String reading = 'kukka nidrapōtōndi.',
  String tiles = '["కుక్క", "నిద్రపోతోంది"]',
  String orders = '',
}) {
  final extra = orders.isEmpty ? '' : '    orders: $orders\n';
  return '  - id: "$id"\n    target: "$target"\n    reading: "$reading"\n'
      '    tiles: $tiles\n$extra';
}

SentenceAnswers _answers(List<String> answers) {
  return parseSentenceAnswers(_answersHead + answers.join());
}

String _sample(String path) {
  return File('test/fixtures/sample-decks/decks/$path').readAsStringSync();
}

void main() {
  group('parseSentenceBank', () {
    test('reads the sample bank', () {
      final bank = parseSentenceBank(_sample('sentence-bank-en.yaml'));
      expect(bank.problems, isEmpty);
      expect(bank.ids, <String>{'sb-0001', 'sb-0002'});
      final first = bank.byId('sb-0001')!;
      expect(first.text, 'The dog is sleeping.');
      expect(first.types, contains('continuous'));
      expect(first.steps, <String>['present-continuous']);
      expect(first.difficulty, 1);
    });

    test('a sentence with no id is left out and named', () {
      final bank = _bank([
        _sentence('sb-0001'),
        '  - text: "No id."\n    types: ["statement"]\n'
            '    steps: ["x"]\n    difficulty: 1\n',
      ]);
      expect(bank.ids, <String>{'sb-0001'});
      expect(bank.problems.single, contains('sentences[1] has no id'));
    });

    test('a second sentence with the same id is left out', () {
      final bank = _bank([
        _sentence('sb-0001', text: 'First.'),
        _sentence('sb-0001', text: 'Second.'),
      ]);
      expect(bank.sentences.single.text, 'First.');
      expect(bank.problems.single, contains('sb-0001 is listed twice'));
    });

    test('a bad type, no steps or a bad difficulty cost the sentence', () {
      final bank = _bank([
        _sentence('sb-0001', types: '["statement", "shouting"]'),
        _sentence('sb-0002', steps: '[]'),
        _sentence('sb-0003', difficulty: '4'),
        _sentence('sb-0004'),
      ]);
      expect(bank.ids, <String>{'sb-0004'});
      expect(bank.problems, hasLength(3));
    });

    test('a file of another kind or a newer schema is refused whole', () {
      expect(
        () => parseSentenceBank('schema: 1\nkind: "themes"\n'),
        throwsA(isA<DeckParseException>()),
      );
      expect(
        () => parseSentenceBank(
          'schema: 2\nkind: "sentence-bank"\nsentences: []\n',
        ),
        throwsA(isA<DeckParseException>()),
      );
    });
  });

  group('parseSentenceAnswers', () {
    test('reads the sample answers, with the other order accepted', () {
      final answers = parseSentenceAnswers(
        _sample('te/te-sentence-answers.yaml'),
      );
      expect(answers.problems, isEmpty);
      expect(answers.language, 'te');
      final first = answers.byId('sb-0001')!;
      expect(first.tiles, hasLength(2));
      expect(first.accepts(<String>['కుక్క', 'నిద్రపోతోంది']), isTrue);
      expect(first.accepts(<String>['నిద్రపోతోంది', 'కుక్క']), isTrue);
      expect(first.accepts(<String>['కుక్క']), isFalse);
      expect(answers.byId('sb-0002')!.accepts(<String>['కుక్క']), isFalse);
    });

    test('tiles that do not make up the target cost the answer', () {
      final answers = _answers([
        _answer('sb-0001', tiles: '["కుక్క"]'),
        _answer('sb-0002'),
      ]);
      expect(answers.answers.map((a) => a.id), <String>['sb-0002']);
      expect(answers.problems.single, contains('do not make up the target'));
    });

    test('empty tiles cost the answer', () {
      final answers = _answers([_answer('sb-0001', tiles: '[]')]);
      expect(answers.answers, isEmpty);
      expect(answers.problems.single, contains('has no tiles'));
    });

    test('a missing id and a repeated id cost the entry', () {
      final answers = _answers([
        _answer('sb-0001'),
        _answer('sb-0001'),
        '  - target: "x"\n    reading: "x"\n    tiles: ["x"]\n',
      ]);
      expect(answers.answers, hasLength(1));
      expect(answers.problems, hasLength(2));
      expect(answers.problems.first, contains('listed twice'));
      expect(answers.problems.last, contains('has no id'));
    });

    test('an order that is no rearranging of the tiles costs the answer', () {
      final answers = _answers([
        _answer('sb-0001', orders: '[["కుక్క"]]'),
        _answer('sb-0002', orders: '[["కుక్క", "నిద్రపోతోంది"]]'),
      ]);
      expect(answers.answers, isEmpty);
      expect(answers.problems, hasLength(2));
    });

    test('forBank leaves out an answer for an id the bank lacks', () {
      final bank = _bank([_sentence('sb-0001')]);
      final answers = _answers([
        _answer('sb-0001'),
        _answer('sb-0009'),
      ]).forBank(bank);
      expect(answers.answers.map((a) => a.id), <String>['sb-0001']);
      expect(answers.problems.single, contains('sb-0009'));
      expect(answers.problems.single, contains('the bank does not have'));
    });

    test('a file with no language is refused whole', () {
      expect(
        () => parseSentenceAnswers(
          'schema: 1\nkind: "sentence-answers"\nanswers: []\n',
        ),
        throwsA(isA<DeckParseException>()),
      );
    });
  });
}
