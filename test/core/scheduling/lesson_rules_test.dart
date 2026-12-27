/// What a learner is asked, from the skill switches and how well each
/// script's letters are known (wiki/Plan-Language-Selection.md).
library;

import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/scheduling/lesson_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The drills asked of a card of words, or of a letter card of [letters].
Set<DrillMode> _asked(
  LessonRules rules, {
  String? letters,
  bool studying = false,
}) => <DrillMode>{
  for (final mode in DrillMode.drills)
    if (rules.allows(mode, letters: letters, studying: studying)) mode,
};

const Set<DrillMode> _grammar = <DrillMode>{
  DrillMode.grammarUnderstood,
  DrillMode.grammar,
};

const Set<String> _telugu = <String>{'telugu'};

void main() {
  test('with everything on, a card of words is asked every way', () {
    expect(_asked(const LessonRules()), DrillMode.drills.toSet());
  });

  test('Understand and Speak off leave out what is heard and said', () {
    expect(
      _asked(const LessonRules(understand: false, speak: false)),
      DrillMode.drills.toSet()
        ..removeAll(<DrillMode>{DrillMode.listening, DrillMode.speaking}),
    );
  });

  test('Read off leaves out seen words and passages, Write off written '
      'words', () {
    const noRead = LessonRules(
      scripts: _telugu,
      switchedOff: <String>{'read:telugu'},
    );
    expect(_asked(noRead), isNot(contains(DrillMode.recognition)));
    expect(_asked(noRead), isNot(contains(DrillMode.reading)));
    expect(_asked(noRead), contains(DrillMode.production));

    const noWrite = LessonRules(
      scripts: _telugu,
      switchedOff: <String>{'write:telugu'},
    );
    expect(_asked(noWrite), isNot(contains(DrillMode.production)));
    expect(_asked(noWrite), contains(DrillMode.recognition));
  });

  test('a language in two scripts is read while either is on', () {
    const rules = LessonRules(
      scripts: <String>{'devanagari', 'perso_arabic'},
      switchedOff: <String>{'read:perso_arabic', 'write:perso_arabic'},
    );
    expect(_asked(rules), DrillMode.drills.toSet());
    expect(rules.teaches('devanagari'), isTrue);
    expect(rules.teaches('perso_arabic'), isFalse);
  });

  test('a letter card is asked only what of the letters is not known', () {
    const reads = LessonRules(scripts: _telugu, readKnown: _telugu);
    expect(_asked(reads, letters: 'telugu'), contains(DrillMode.production));
    expect(
      _asked(reads, letters: 'telugu'),
      isNot(contains(DrillMode.recognition)),
    );
    // Words are still read.
    expect(_asked(reads), contains(DrillMode.recognition));

    const both = LessonRules(
      scripts: _telugu,
      readKnown: _telugu,
      writeKnown: _telugu,
    );
    expect(_asked(both, letters: 'telugu'), isEmpty);
    // Opened by hand, the deck is asked all the same.
    expect(
      _asked(both, letters: 'telugu', studying: true),
      containsAll(<DrillMode>[DrillMode.recognition, DrillMode.production]),
    );
  });

  test('letters are not taught in a script neither read nor written', () {
    const rules = LessonRules(
      scripts: _telugu,
      switchedOff: <String>{'read:telugu', 'write:telugu'},
    );
    expect(_asked(rules, letters: 'telugu'), isEmpty);
    expect(_asked(rules), <DrillMode>{
      ..._grammar,
      DrillMode.listening,
      DrillMode.speaking,
    });
  });

  test('a language never typed in keeps its choosing with no Write to '
      'switch', () {
    const rules = LessonRules(scripts: <String>{'ipa'}, typed: false);
    expect(rules.write, isTrue);
    expect(rules.teaches('ipa'), isTrue);
    expect(
      const LessonRules(
        scripts: <String>{'ipa'},
        typed: false,
        readKnown: <String>{'ipa'},
      ).teaches('ipa'),
      isFalse,
    );
  });
}
