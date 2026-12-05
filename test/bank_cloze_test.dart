// Cloze from the sentence bank's answers (Plan-Sentence-Building): a word card
// is also asked on a bank sentence, with its own word as the gap, once every
// word of the sentence is known. No schedule of its own: the card's Write pair
// decides when.
import 'dart:math';

import 'package:fluenough/app/unlocks.dart'
    show BankSourcesMemo, bankClozeSourcesFor;
import 'package:fluenough/core/data/sentence_bank.dart';
import 'package:fluenough/core/decks/shared_data.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/progress/cloze.dart';
import 'package:flutter_test/flutter_test.dart';

Card _word(String id, String target, String pos) => Card(
  id: id,
  deckId: 'te-words',
  target: target,
  native: 'native $id',
  pos: pos,
  reading: 'r-$target',
);

final List<Card> _cards = <Card>[
  _word('w-nenu', 'నేను', 'pronoun'),
  _word('w-intlo', 'ఇంట్లో', 'noun'),
  _word('w-unnanu', 'ఉన్నాను', 'verb'),
  _word('w-bad', 'బడి', 'noun'),
  _word('w-pustakam', 'పుస్తకం', 'noun'),
  _word('w-illu', 'ఇల్లు', 'noun'),
  _word('w-chettu', 'చెట్టు', 'noun'),
];

const String _bankText = '''
schema: 1
kind: "sentence-bank"
language: "en"
license: "CC-BY-SA-4.0"
sentences:
  - id: "sb-0001"
    text: "I am at home."
    types: ["statement", "present", "active"]
    steps: ["be"]
    difficulty: 1
''';

const String _answersText = '''
schema: 1
kind: "sentence-answers"
language: "te"
bank: "en"
license: "CC-BY-SA-4.0"
answers:
  - id: "sb-0001"
    target: "నేను ఇంట్లో ఉన్నాను."
    reading: "nēnu iṇṭlō unnānu."
    tiles: ["నేను", "ఇంట్లో", "ఉన్నాను"]
  - id: "sb-0099"
    target: "నేను ఇంట్లో."
    reading: "nēnu iṇṭlō."
    tiles: ["నేను", "ఇంట్లో"]
''';

List<ClozeSource> _sources() {
  final bank = parseSentenceBank(_bankText);
  final answers = parseSentenceAnswers(_answersText).forBank(bank);
  return bankClozeSources(bank, answers);
}

ClozeBank _bankOf(Set<String> known) => ClozeBank(
  cards: _cards,
  isKnown: known.contains,
  bankSources: _sources(),
);

const Set<String> _all = <String>{
  'w-nenu',
  'w-intlo',
  'w-unnanu',
  'w-bad',
  'w-pustakam',
  'w-illu',
  'w-chettu',
};

void main() {
  group('bankClozeSources', () {
    test('an answer is a source: its sentence, tiles, reading, English', () {
      final sources = _sources();
      expect(sources, hasLength(1));
      expect(sources.single.target, 'నేను ఇంట్లో ఉన్నాను.');
      expect(sources.single.native, 'I am at home.');
      expect(sources.single.reading, 'nēnu iṇṭlō unnānu.');
      expect(sources.single.words, <String>['నేను', 'ఇంట్లో', 'ఉన్నాను']);
    });

    test('an answer for a sentence the bank lacks is left out', () {
      expect(_sources().map((s) => s.target), isNot(contains('నేను ఇంట్లో.')));
    });
  });

  group('a word card is asked on a bank sentence', () {
    test('when every word is known, the card own word is the gap', () {
      final bank = _bankOf(_all);
      final card = _cards[1];
      expect(bank.canAsk(card), isTrue);
      final cloze = bank.make(card, random: Random(1))!;
      expect(cloze.source.native, 'I am at home.');
      expect(cloze.gap.word.id, 'w-intlo');
      final view = cloze.view(firstScript: 'telugu', random: Random(1))!;
      expect(view.answer, 'ఇంట్లో');
      expect(view.options, contains('ఇంట్లో'));
      expect(view.options.length, greaterThanOrEqualTo(kClozeMinOptions));
      expect(view.isRight('ఇంట్లో'), isTrue);
    });

    test('not while one word of the sentence is still unknown', () {
      final bank = _bankOf(<String>{..._all}..remove('w-unnanu'));
      expect(bank.canAsk(_cards[1]), isFalse);
      expect(bank.make(_cards[1], random: Random(1)), isNull);
    });

    test('not for a word that is no word of the sentence', () {
      final bank = _bankOf(_all);
      expect(bank.canAsk(_cards[4]), isFalse);
    });

    test('without bank sources a bank-only word asks nothing, as before', () {
      final bank = ClozeBank(cards: _cards, isKnown: _all.contains);
      expect(bank.canAsk(_cards[1]), isFalse);
    });
  });

  group('the bank files are deck-owned shared files', () {
    test('their paths are read as their kinds', () {
      expect(sharedKindOf('decks/sentence-bank-en.yaml'), 'sentence-bank');
      expect(
        sharedKindOf('decks/te/te-sentence-answers.yaml'),
        'sentence-answers',
      );
      expect(sharedKindOf('decks/te/hi-sentence-answers.yaml'), isNull);
    });

    test('a file passes the check as its own language, not another', () {
      expect(
        checkSharedText('decks/sentence-bank-en.yaml', _bankText),
        isNull,
      );
      expect(
        checkSharedText('decks/sentence-bank-hi.yaml', _bankText),
        isNotNull,
      );
      expect(
        checkSharedText('decks/te/te-sentence-answers.yaml', _answersText),
        isNull,
      );
      expect(
        checkSharedText('decks/hi/hi-sentence-answers.yaml', _answersText),
        isNotNull,
      );
    });

    test('the index entry waits for the app that reads it (0.15.0)', () {
      final json = <Map<String, Object?>>[
        <String, Object?>{
          'path': 'decks/sentence-bank-en.yaml',
          'size': 100,
          'sha256': 'a' * 64,
          'kind': 'sentence-bank',
          'schema': 1,
          'min_app': '0.15.0',
        },
      ];
      final old = parseSharedFiles(json, appVersion: '0.14.0');
      expect(old.files.single.appTooOld, isTrue);
      expect(old.files.single.unusableReason, contains('0.15.0'));
      final next = parseSharedFiles(json, appVersion: '0.15.0');
      expect(next.files.single.unusableReason, isNull);
    });
  });

  group('reading the downloaded bank files', () {
    const answersPath = 'decks/te/te-sentence-answers.yaml';
    const bankPath = 'decks/sentence-bank-en.yaml';

    List<ClozeSource> read(
      Map<String, String>? texts,
      Map<String, BankSourcesMemo> memo,
      List<String> told,
    ) => bankClozeSourcesFor('te', texts, memo: memo, log: told.add);

    test('no downloaded files, or no answers: no sources, nothing told', () {
      final told = <String>[];
      expect(read(null, {}, told), isEmpty);
      expect(read(<String, String>{bankPath: _bankText}, {}, told), isEmpty);
      expect(told, isEmpty);
    });

    test('answers without their bank: no sources', () {
      final told = <String>[];
      final texts = <String, String>{answersPath: _answersText};
      expect(read(texts, {}, told), isEmpty);
      expect(told, isEmpty);
    });

    test('both files: the sources, and what is left out told once', () {
      final told = <String>[];
      final memo = <String, BankSourcesMemo>{};
      final texts = <String, String>{
        answersPath: _answersText,
        bankPath: _bankText,
      };
      expect(read(texts, memo, told), hasLength(1));
      expect(told, hasLength(1));
      expect(told.single, contains('sb-0099'));
      // Asked again with the same texts: the same sources, nothing told.
      expect(read(texts, memo, told), hasLength(1));
      expect(told, hasLength(1));
    });

    test('a file that cannot be read: no sources, told once', () {
      final told = <String>[];
      final memo = <String, BankSourcesMemo>{};
      final texts = <String, String>{
        answersPath: 'kind: "not-answers"',
        bankPath: _bankText,
      };
      expect(read(texts, memo, told), isEmpty);
      expect(read(texts, memo, told), isEmpty);
      expect(told, hasLength(1));
    });

    test('a changed bank is read again', () {
      final told = <String>[];
      final memo = <String, BankSourcesMemo>{};
      final texts = <String, String>{
        answersPath: _answersText,
        bankPath: 'kind: "not-a-bank"',
      };
      expect(read(texts, memo, told), isEmpty);
      texts[bankPath] = _bankText;
      expect(read(texts, memo, told), hasLength(1));
    });
  });
}
