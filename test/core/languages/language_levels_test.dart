/// The levels of a language's skills and the knobs on their tracks
/// (wiki/Plan-Language-Selection.md, Skill sliders): how the two knobs of a
/// track push each other, what "Know it" does to lessons, what a switch does,
/// and what starting and stopping lessons keeps.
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

LanguageStanding _move(LanguageStanding from, SkillKey key, int level) =>
    from.withLevel(key, level, shape: _shape);

LanguageStanding _flip(LanguageStanding from, SkillKey key) =>
    from.flipped(key).standing;

/// A course added with nothing said: every skill practised from "New".
LanguageStanding _course() => LanguageStanding().learning(shape: _shape);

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

  test('a skill can be known well and still be practised', () {
    var standing = _move(_course(), _hear, SkillLevel.well);
    standing = _flip(standing, _hear);
    expect(_of(standing, _hear), (SkillLevel.well, true));
  });

  test('a level moved in lessons never takes a skill out, short of "Know '
      'it"', () {
    var standing = _move(_course(), _speak, SkillLevel.getBy);
    expect(_of(standing, _speak), (SkillLevel.getBy, true));
    expect(_of(standing, _hear), (SkillLevel.getBy, true));
    standing = _move(standing, _hear, SkillLevel.notYet);
    expect(standing.practised, _course().practised);
  });

  test('dragging the second knob forward pushes the first', () {
    final standing = _move(_course(), _write, SkillLevel.getBy);
    expect(standing.level(_write), SkillLevel.getBy);
    expect(standing.level(_read), SkillLevel.getBy);
  });

  test('dragging the first knob back pulls the second', () {
    var standing = _move(LanguageStanding(), _speak, SkillLevel.getBy);
    standing = _move(standing, _hear, SkillLevel.little);
    expect(standing.level(_speak), SkillLevel.little);
    expect(standing.level(_hear), SkillLevel.little);
  });

  test('a first knob moved further leaves the second where it was', () {
    var standing = _move(LanguageStanding(), _speak, SkillLevel.little);
    standing = _move(standing, _hear, SkillLevel.well);
    expect(standing.level(_speak), SkillLevel.little);
    expect(standing.level(_hear), SkillLevel.well);
  });

  test('"Know it" takes Understand and Speak out of lessons, and saying less '
      'brings them back', () {
    final known = _move(_course(), _speak, SkillLevel.well);
    expect(known.practised, <SkillKey>{_read, _write});
    final less = _move(known, _hear, SkillLevel.getBy);
    expect(less.practised, _course().practised);
    expect(less.auto, isEmpty);
  });

  test('a switch turned off by hand stays off whatever is said after', () {
    var standing = _flip(_course(), _speak);
    standing = _move(standing, _speak, SkillLevel.well);
    standing = _move(standing, _speak, SkillLevel.little);
    expect(standing.practises(_speak), isFalse);
  });

  test('"Know it" on the only skill in lessons leaves it there, and says '
      'so', () {
    var standing = _course();
    for (final key in <SkillKey>[_speak, _read, _write]) {
      standing = _flip(standing, key);
    }
    final moved = standing.moved(_hear, SkillLevel.well, shape: _shape);
    expect(moved.keptOn, isTrue);
    expect(_of(moved.standing, _hear), (SkillLevel.well, true));
  });

  test('a Read or Write level never changes what lessons practise', () {
    final standing = _move(_course(), _write, SkillLevel.well);
    expect(standing.practised, _course().practised);
    expect(standing.level(_read), SkillLevel.well);
  });

  test('the last skill in lessons cannot be switched off', () {
    var standing = _course();
    for (final key in <SkillKey>[_speak, _hear, _read]) {
      standing = _flip(standing, key);
    }
    final last = standing.flipped(_write);
    expect(last.refused, isTrue);
    expect(last.standing.practised, <SkillKey>{_write});
  });

  test('a language only known keeps its levels and practises nothing', () {
    var standing = _move(LanguageStanding(), _speak, SkillLevel.well);
    standing = _move(standing, _speak, SkillLevel.little);
    expect(standing.practised, isEmpty);
    expect(standing.level(_hear), SkillLevel.well);
  });

  test('what changed along with a knob is told', () {
    final before = _move(_course(), _speak, SkillLevel.getBy);
    final after = _move(before, _hear, SkillLevel.well);
    expect(after.changedFrom(before), contains(_hear));
  });

  test('a course practises the scripts chosen, and not Understand or Speak '
      'already known well', () {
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

  test('a script already read starts at "Know it", and stays in lessons', () {
    final shape = skillsOfLanguage(const <String>['latin']);
    const read = SkillKey(SkillKind.read, 'latin');
    const write = SkillKey(SkillKind.write, 'latin');
    final standing = LanguageStanding().learning(
      shape: shape,
      known: <SkillKey>{read, write},
    );
    expect(standing.practised, <SkillKey>{_speak, _hear, read, write});
    expect(standing.level(read), SkillLevel.well);
  });

  test('a course of a language all known still practises something', () {
    final standing = LanguageStanding(
      levels: <SkillKey, int>{_speak: 3, _hear: 3},
    ).learning(shape: skillsOfLanguage(const <String>[]));
    expect(standing.practised, <SkillKey>{_hear, _speak});
    expect(standing.level(_speak), SkillLevel.well);
  });

  test('stopping keeps the levels, and learning again the practice', () {
    var learned = _move(_course(), _speak, SkillLevel.little);
    learned = _flip(learned, _read);
    final stopped = learned.stopped();
    expect(stopped.practised, isEmpty);
    expect(stopped.level(_speak), SkillLevel.little);
    final again = stopped.practising(learned.practised);
    expect(again.practised, learned.practised);
    expect(again.level(_speak), SkillLevel.little);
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
