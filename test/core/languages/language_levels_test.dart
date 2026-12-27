/// The levels of a language's skills and the knobs on their tracks
/// (wiki/Plan-Language-Selection.md, Skill sliders): what each stop saves,
/// how the two knobs of a track push each other, and what starting and
/// stopping lessons keeps.
library;

import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/placement/assurance_model.dart';
import 'package:fluenough/core/placement/declaration_options.dart';
import 'package:flutter_test/flutter_test.dart';

const _speak = SkillKey(SkillKind.speak);
const _hear = SkillKey(SkillKind.hear);
const _read = SkillKey(SkillKind.read, 'telugu');
const _write = SkillKey(SkillKind.write, 'telugu');

final _shape = skillsOfLanguage(const <String>['telugu']);

/// [standing] as `(level, practised)` of [key].
(int, bool) _of(LanguageStanding standing, SkillKey key) =>
    (standing.level(key), standing.practises(key));

LanguageStanding _move(
  LanguageStanding from,
  SkillKey key,
  int stop, {
  bool course = true,
}) => from.atStop(key, stop, shape: _shape, course: course);

void main() {
  test('Understand shares a track with Speak, and Read with Write', () {
    expect(skillPairs(_shape), <List<SkillKey>>[
      <SkillKey>[_hear, _speak],
      <SkillKey>[_read, _write],
    ]);
    expect(
      skillPairs(skillsOfLanguage(const <String>['ipa'], typed: false)),
      <List<SkillKey>>[
        <SkillKey>[_hear, _speak],
        <SkillKey>[const SkillKey(SkillKind.read, 'ipa')],
      ],
    );
    expect(
      skillPairs(skillsOfLanguage(const <String>[], sign: true)),
      <List<SkillKey>>[
        <SkillKey>[const SkillKey(SkillKind.gesture)],
      ],
    );
  });

  test('each stop of a course saves its level and whether it is practised', () {
    const expected = <int, (int, bool)>{
      0: (SkillLevel.notYet, false),
      1: (SkillLevel.notYet, true),
      2: (SkillLevel.little, true),
      3: (SkillLevel.getBy, true),
      4: (SkillLevel.well, false),
    };
    for (final MapEntry(key: stop, value: want) in expected.entries) {
      final standing = _move(LanguageStanding(), _hear, stop);
      expect(_of(standing, _hear), want, reason: 'stop $stop');
      expect(standing.stopOf(_hear, course: true), stop, reason: 'stop $stop');
    }
  });

  test('each stop of a language only known is its level', () {
    for (var stop = 0; stop < knownStops; stop++) {
      final standing = _move(LanguageStanding(), _hear, stop, course: false);
      expect(_of(standing, _hear), (stop, false), reason: 'stop $stop');
      expect(standing.stopOf(_hear, course: false), stop);
      expect(standing.levels[_hear], stop, reason: '"Not yet" is kept');
    }
  });

  test('Skip keeps the level, and drops "Know it" to "Not yet"', () {
    final some = _move(LanguageStanding(), _hear, 3);
    expect(_of(_move(some, _hear, 0), _hear), (SkillLevel.getBy, false));
    final all = _move(LanguageStanding(), _hear, 4);
    expect(_of(_move(all, _hear, 0), _hear), (SkillLevel.notYet, false));
  });

  test('dragging the second knob forward pushes the first', () {
    final standing = _move(LanguageStanding(), _write, 3);
    expect(_of(standing, _write), (SkillLevel.getBy, true));
    expect(_of(standing, _read), (SkillLevel.getBy, true));

    final known = _move(LanguageStanding(), _speak, 4);
    expect(_of(known, _speak), (SkillLevel.well, false));
    expect(_of(known, _hear), (SkillLevel.well, false));
  });

  test('dragging the first knob back pulls the second', () {
    var standing = _move(LanguageStanding(), _write, 3);
    standing = _move(standing, _read, 0);
    expect(standing.practises(_read), isFalse);
    expect(standing.practises(_write), isFalse);

    var spoken = _move(LanguageStanding(), _speak, 3, course: false);
    spoken = _move(spoken, _hear, 1, course: false);
    expect(spoken.level(_speak), SkillLevel.little);
    expect(spoken.level(_hear), SkillLevel.little);
  });

  test('a first knob moved further leaves the second where it was', () {
    var standing = _move(LanguageStanding(), _speak, 1, course: false);
    standing = _move(standing, _hear, 3, course: false);
    expect(standing.level(_speak), SkillLevel.little);
    expect(standing.level(_hear), SkillLevel.well);
  });

  test('what changed along with a knob is told', () {
    final before = _move(LanguageStanding(), _write, 3);
    final after = _move(before, _read, 0);
    expect(after.changedFrom(before), containsAll(<SkillKey>[_read, _write]));
  });

  test('a course practises what is not known, in the scripts chosen', () {
    final shape = skillsOfLanguage(const <String>[
      'devanagari',
      'perso_arabic',
    ]);
    final standing = LanguageStanding(
      levels: <SkillKey, int>{_speak: 3, _hear: 3},
    ).learning(shape: shape, scripts: const <String>{'devanagari'});
    expect(standing.practised, <SkillKey>{
      const SkillKey(SkillKind.read, 'devanagari'),
      const SkillKey(SkillKind.write, 'devanagari'),
    });
    expect(
      standing.level(const SkillKey(SkillKind.read, 'perso_arabic')),
      SkillLevel.notYet,
    );
  });

  test('the Latin letters are known in a course added where they are read', () {
    final shape = skillsOfLanguage(const <String>['latin']);
    const read = SkillKey(SkillKind.read, 'latin');
    final standing = LanguageStanding().learning(
      shape: shape,
      known: <SkillKey>{read, const SkillKey(SkillKind.write, 'latin')},
    );
    expect(standing.practised, <SkillKey>{_speak, _hear});
    expect(standing.level(read), SkillLevel.well);

    final unread = LanguageStanding().learning(shape: shape);
    expect(unread.practised, contains(read));
    expect(unread.level(read), SkillLevel.notYet);
  });

  test('a course of a language all known still practises something', () {
    final standing = LanguageStanding(
      levels: <SkillKey, int>{_speak: 3, _hear: 3, _read: 3, _write: 3},
    ).learning(shape: _shape);
    expect(standing.practised, hasLength(4));
    expect(standing.level(_speak), SkillLevel.getBy);
  });

  test('stopping keeps the levels, and learning again the practice', () {
    final learned = _move(_move(LanguageStanding(), _speak, 2), _write, 3);
    final stopped = learned.stopped();
    expect(stopped.practised, isEmpty);
    expect(stopped.level(_write), SkillLevel.getBy);
    final again = stopped.practising(learned.practised);
    expect(again.practised, learned.practised);
    expect(again.level(_write), SkillLevel.getBy);
  });

  test('what is saved: practised is Learn, "I get by" or better is Know', () {
    final standing = LanguageStanding(
      levels: <SkillKey, int>{_speak: 1, _hear: 2, _read: 3, _write: 0},
      practised: <SkillKey>{_write},
    );
    expect(standing.toSkills().toStored(), <String, String>{
      _hear.id: 'know',
      _read.id: 'know',
      _write.id: 'learn',
    });
    expect(standing.toLevels(), <String, int>{
      _speak.id: 1,
      _hear.id: 2,
      _read.id: 3,
      _write.id: 0,
    });
  });

  test('a skill known with no level is "Well", one never asked has none', () {
    final standing = LanguageStanding.read(
      LanguageSkills(<SkillKey, SkillState>{_speak: SkillState.know}),
      null,
      _shape,
    );
    expect(standing.levels, <SkillKey, int>{_speak: SkillLevel.well});
  });

  test('stored levels that are no skill or no level are dropped', () {
    expect(
      levelsFromStored(const <Object?, Object?>{
        'speak': 2,
        'hear': 4,
        'read:telugu': 'two',
        'nothing': 1,
        7: 1,
      }),
      <String, int>{'speak': 2},
    );
  });

  test('a check\'s count of decks known is one of the four words', () {
    int at(int reached) => levelOfCheck(reached, total: 20, a1: 5);
    expect(at(0), SkillLevel.notYet);
    expect(at(4), SkillLevel.little);
    expect(at(5), SkillLevel.getBy);
    expect(at(19), SkillLevel.getBy);
    expect(at(20), SkillLevel.well);
    expect(levelOfCheck(6, total: 20), SkillLevel.little);
  });

  test('a check starts from the level said, capped to what is offered', () {
    final all = declarationOptionsFor(builtB1);
    expect(declarationForLevel(0, all), isNull);
    expect(declarationForLevel(1, all), PlacementDeclaration.amateur);
    expect(declarationForLevel(2, all), PlacementDeclaration.advanced);
    expect(declarationForLevel(3, all), PlacementDeclaration.expert);
    expect(
      declarationForLevel(3, declarationOptionsFor(builtA1)),
      PlacementDeclaration.amateur,
    );
  });
}
