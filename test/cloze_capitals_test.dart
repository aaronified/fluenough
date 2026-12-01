// A cloze shows a word as it is written, so that a German noun keeps its
// capital, and takes an answer in any case (APP-CORE-007). A word that
// starts a sentence is still lowercased where its own card is, so that the
// position does not give the gap away.
import 'dart:math';

import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/progress/cloze.dart';
import 'package:flutter_test/flutter_test.dart';

Card _word(String lang, String id, String target, String pos) => Card(
  id: id,
  deckId: '$lang-words',
  target: target,
  native: 'native $id',
  pos: pos,
);

Card _sentence(String lang, String id, String target, List<CardBase> bases) =>
    Card(
      id: id,
      deckId: '$lang-sentences',
      target: target,
      native: 'native $id',
      pos: 'phrase',
      bases: bases,
    );

ClozeBank _bank(List<Card> cards) => ClozeBank(
  cards: cards,
  isKnown: (id) => true,
  minKnown: kClozeMinKnown,
);

void main() {
  final german = <Card>[
    _word('de', 'de-ich', 'ich', 'pronoun'),
    _word('de', 'de-habe', 'habe', 'verb'),
    _word('de', 'de-einen', 'einen', 'adj'),
    _word('de', 'de-hund', 'Hund', 'noun'),
    _word('de', 'de-katze', 'Katze', 'noun'),
    _word('de', 'de-haus', 'Haus', 'noun'),
    _word('de', 'de-buch', 'Buch', 'noun'),
  ];

  test('a German noun keeps its capital in the options and the sentence', () {
    final sentence = _sentence('de', 'de-s1', 'Ich habe einen Hund.', const [
      CardBase(word: 'Hund', ref: 'de-hund'),
    ]);
    final bank = _bank(german);
    var asked = 0;
    for (var seed = 0; seed < 20; seed++) {
      final cloze = bank.make(sentence, random: Random(seed));
      if (cloze == null || cloze.gap.word.id != 'de-hund') continue;
      final view = cloze.view(firstScript: 'latin', random: Random(seed))!;
      asked++;
      expect(view.answer, 'Hund');
      expect(view.options, contains('Hund'));
      for (final option in view.options) {
        expect(option[0], option[0].toUpperCase(), reason: option);
      }
      expect(view.filled(view.answer), 'Ich habe einen Hund.');
      // The answer is taken in any case, and no other word is.
      expect(view.isRight('Hund'), isTrue);
      expect(view.isRight('hund'), isTrue);
      expect(view.isRight('Katze'), isFalse);
    }
    expect(asked, greaterThan(0));
  });

  test('a lowercase language and a sentence-first word stay lowercase, '
      'whatever opens the sentence', () {
    final spanish = <Card>[
      _word('es', 'es-tengo', 'tengo', 'verb'),
      _word('es', 'es-quiero', 'quiero', 'verb'),
      _word('es', 'es-como', 'como', 'verb'),
      _word('es', 'es-un', 'un', 'adj'),
      _word('es', 'es-perro', 'perro', 'noun'),
    ];
    final bank = _bank(spanish);
    for (final text in <String>[
      'Tengo un perro.',
      '¿Tengo un perro?',
      '"Tengo un perro."',
      '«Tengo un perro».',
    ]) {
      final sentence = _sentence('es', 'es-s1', text, const [
        CardBase(word: 'Tengo', ref: 'es-tengo'),
      ]);
      var first = 0;
      for (var seed = 0; seed < 20; seed++) {
        final cloze = bank.make(sentence, random: Random(seed));
        if (cloze == null) continue;
        final view = cloze.view(firstScript: 'latin', random: Random(seed))!;
        if (view.before.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '') !=
            '') {
          continue;
        }
        first++;
        expect(view.answer, 'tengo', reason: text);
        for (final option in view.options) {
          expect(option, option.toLowerCase(), reason: text);
        }
        expect(view.isRight('Tengo'), isTrue, reason: text);
      }
      expect(first, greaterThan(0), reason: text);
    }
  });
}
