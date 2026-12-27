/// How well each skill of a language is known, and which of them lessons
/// practise (wiki/Plan-Language-Selection.md, Skill sliders). Pure Dart.
///
/// A skill has a level from 0 to 3, one knob on a track, and apart from it
/// whether lessons practise it. Speak rides with Understand and Write with
/// Read, one pair of knobs to a track: the second of a pair is never further
/// along than the first.
library;

import 'language_skills.dart';

/// The levels of a skill, as `language_levels` keeps them.
abstract final class SkillLevel {
  static const int notYet = 0;
  static const int little = 1;
  static const int getBy = 2;
  static const int well = 3;
}

/// A track has a stop for each level, New (Not yet) to Know it (Well), for a
/// course as for a language only known.
const int levelStops = 4;

/// A check that found a skill lower than the learner said (`level_clash`):
/// the skill's id, the level said and the level found.
typedef LevelClash = ({String skill, int said, int found});

const SkillKey _hear = SkillKey(SkillKind.hear);
const SkillKey _speak = SkillKey(SkillKind.speak);
const SkillKey _gesture = SkillKey(SkillKind.gesture);

/// The skills of [shape] in the pairs that share a track, in the order the
/// page shows them: Understand with Speak, then each script's Read with
/// Write, then Sign. The first of a pair leads; a skill with no partner is
/// alone.
List<List<SkillKey>> skillPairs(Iterable<SkillKey> shape) {
  final has = shape.toSet();
  return <List<SkillKey>>[
    if (has.contains(_hear) || has.contains(_speak))
      <SkillKey>[
        if (has.contains(_hear)) _hear,
        if (has.contains(_speak)) _speak,
      ],
    for (final key in shape)
      if (key.kind == SkillKind.read)
        <SkillKey>[
          key,
          if (has.contains(SkillKey(SkillKind.write, key.script)))
            SkillKey(SkillKind.write, key.script),
        ],
    if (has.contains(_gesture)) <SkillKey>[_gesture],
  ];
}

/// The stored levels of one language, by skill id; anything that is not a
/// skill with a level from 0 to 3 is dropped.
Map<String, int> levelsFromStored(Map<Object?, Object?> stored) =>
    <String, int>{
      for (final MapEntry(:key, :value) in stored.entries)
        if (key is String && SkillKey.parse(key) != null)
          if (value is int &&
              value >= SkillLevel.notYet &&
              value <= SkillLevel.well)
            key: value,
    };

/// What the learner said of one language: the level of each skill they were
/// asked about, and the skills lessons practise (none for a language only
/// known). The two are apart: a skill known well can still be practised, and
/// a skill not practised keeps its level.
///
/// Read's and Write's level is how well the letters of a script are read and
/// formed; whether they are practised is whether lessons use the language's
/// words written in it. [auto] holds the Understand and Speak that lessons
/// stopped practising because the learner said "Know it": lowering the level
/// again practises them again.
class LanguageStanding {
  LanguageStanding({
    Map<SkillKey, int> levels = const <SkillKey, int>{},
    Set<SkillKey> practised = const <SkillKey>{},
    Set<SkillKey> auto = const <SkillKey>{},
  }) : levels = Map<SkillKey, int>.unmodifiable(levels),
       practised = Set<SkillKey>.unmodifiable(practised),
       auto = Set<SkillKey>.unmodifiable(auto);

  /// The standing of a language of [shape] whose held skills are [skills]
  /// (`learn` is practised) and whose kept levels are [stored], null where
  /// none were kept. A skill known with no level is "Well".
  factory LanguageStanding.read(
    LanguageSkills skills,
    Map<String, int>? stored,
    Iterable<SkillKey> shape, {
    Set<SkillKey> auto = const <SkillKey>{},
  }) {
    final levels = <SkillKey, int>{};
    final practised = <SkillKey>{};
    for (final key in shape) {
      final state = skills.stateOf(key);
      var level = stored?[key.id];
      if (level == null && state == SkillState.know) level = SkillLevel.well;
      if (state == SkillState.learn) {
        practised.add(key);
        level ??= SkillLevel.notYet;
      }
      if (level != null) levels[key] = level;
    }
    return LanguageStanding(levels: levels, practised: practised, auto: auto);
  }

  /// The level of each skill asked about; a skill missing was never asked.
  final Map<SkillKey, int> levels;

  /// The skills lessons practise.
  final Set<SkillKey> practised;

  /// The Understand and Speak that "Know it" took out of lessons.
  final Set<SkillKey> auto;

  int level(SkillKey key) => levels[key] ?? SkillLevel.notYet;

  bool practises(SkillKey key) => practised.contains(key);

  /// Whether [key] counts as known: well, or at "I get by" and not practised.
  bool knows(SkillKey key) =>
      level(key) == SkillLevel.well ||
      (!practises(key) && level(key) >= SkillLevel.getBy);

  /// This standing with [key]'s knob moved to [level]: the knob it shares a
  /// track with is pushed or pulled, so that the second is never further
  /// along than the first.
  ///
  /// In a course (something is practised), "Know it" on Understand or Speak
  /// stops lessons practising it, and lowering it again practises it again,
  /// unless it was switched off by hand. Lessons keep at least one skill:
  /// where "Know it" would leave none, the skill stays and [keptOn] says so.
  /// Read and Write levels never change what is practised.
  ({LanguageStanding standing, bool keptOn}) moved(
    SkillKey key,
    int level, {
    required Iterable<SkillKey> shape,
  }) {
    final next = Map<SkillKey, int>.of(levels);
    _setLevel(next, key, level, shape.toSet());
    final kept = Set<SkillKey>.of(practised);
    final off = Set<SkillKey>.of(auto);
    var keptOn = false;
    if (practised.isNotEmpty) {
      final changed = <SkillKey>[
        key,
        for (final other in next.keys)
          if (other != key && next[other] != levels[other]) other,
      ];
      for (final skill in changed) {
        if (skill.kind != SkillKind.hear && skill.kind != SkillKind.speak) {
          continue;
        }
        final now = next[skill] ?? SkillLevel.notYet;
        final was = this.level(skill);
        if (now == SkillLevel.well && was != SkillLevel.well) {
          if (!kept.contains(skill)) continue;
          if (kept.length > 1) {
            kept.remove(skill);
            off.add(skill);
          } else {
            keptOn = true;
          }
        } else if (now < SkillLevel.well &&
            was == SkillLevel.well &&
            off.remove(skill)) {
          kept.add(skill);
        }
      }
    }
    return (
      standing: LanguageStanding(levels: next, practised: kept, auto: off),
      keptOn: keptOn,
    );
  }

  /// [moved], without what it says of "Know it".
  LanguageStanding withLevel(
    SkillKey key,
    int level, {
    required Iterable<SkillKey> shape,
  }) => moved(key, level, shape: shape).standing;

  /// This standing with lessons practising [key] or not, as its switch says.
  /// A switch set by hand stays as set, whatever the level does after.
  /// [refused] where it would leave lessons without a skill, or where [key]
  /// is one of the [held] and not yet known well.
  ({LanguageStanding standing, bool refused}) flipped(
    SkillKey key, {
    Set<SkillKey> held = const <SkillKey>{},
  }) {
    if (practises(key) &&
        (practised.length == 1 ||
            (held.contains(key) && level(key) < SkillLevel.well))) {
      return (standing: this, refused: true);
    }
    final kept = Set<SkillKey>.of(practised);
    if (!kept.remove(key)) kept.add(key);
    return (
      standing: LanguageStanding(
        levels: levels,
        practised: kept,
        auto: auto.difference(<SkillKey>{key}),
      ),
      refused: false,
    );
  }

  /// Sets [key] to [level], and what that says of its partner: whoever speaks
  /// this well understands as well, and cannot speak better than they
  /// understand; writing and reading likewise.
  static void _setLevel(
    Map<SkillKey, int> levels,
    SkillKey key,
    int level,
    Set<SkillKey> shape,
  ) {
    levels[key] = level;
    final (SkillKey? other, bool raises) = switch (key.kind) {
      SkillKind.speak => (_hear, true),
      SkillKind.hear => (_speak, false),
      SkillKind.write => (SkillKey(SkillKind.read, key.script), true),
      SkillKind.read => (SkillKey(SkillKind.write, key.script), false),
      SkillKind.gesture => (null, false),
    };
    if (other == null || !shape.contains(other)) return;
    final now = levels[other] ?? SkillLevel.notYet;
    if (raises ? now < level : now > level) levels[other] = level;
  }

  /// The skills whose level or practice differ from [other]'s.
  List<SkillKey> changedFrom(LanguageStanding other) => <SkillKey>[
    for (final key in <SkillKey>{...levels.keys, ...other.levels.keys})
      if (level(key) != other.level(key) ||
          practises(key) != other.practises(key))
        key,
  ];

  /// This standing with lessons started, as for a course added: Read, Write
  /// and Sign are practised for the [scripts] chosen (null: all), whatever
  /// the level, and Understand and Speak where not known well; one known well
  /// is left out, as "Know it" leaves it, and one in [off] is left out as
  /// the learner had it. A skill never asked about starts "New", one in
  /// [known] (a script read through another language) or [locked] well. The
  /// [locked] skills are never practised. Where nothing is left to practise,
  /// every chosen skill is.
  LanguageStanding learning({
    required Iterable<SkillKey> shape,
    Set<String>? scripts,
    Set<SkillKey> known = const <SkillKey>{},
    Set<SkillKey> locked = const <SkillKey>{},
    Set<SkillKey> off = const <SkillKey>{},
  }) {
    bool chosen(SkillKey key) =>
        !locked.contains(key) &&
        (!key.kind.isScript || scripts == null || scripts.contains(key.script));
    final next = Map<SkillKey, int>.of(levels);
    final kept = <SkillKey>{};
    final left = Set<SkillKey>.of(auto);
    for (final key in shape) {
      final level = next.putIfAbsent(
        key,
        () => known.contains(key) || locked.contains(key)
            ? SkillLevel.well
            : SkillLevel.notYet,
      );
      if (!chosen(key)) continue;
      if (key.kind == SkillKind.hear || key.kind == SkillKind.speak) {
        if (off.contains(key)) continue;
        if (level == SkillLevel.well) {
          left.add(key);
          continue;
        }
        left.remove(key);
      }
      kept.add(key);
    }
    if (kept.isEmpty) {
      kept.addAll(shape.where(chosen));
      left.removeAll(kept);
    }
    return LanguageStanding(levels: next, practised: kept, auto: left);
  }

  /// This standing with lessons practising [skills] again.
  LanguageStanding practising(Iterable<SkillKey> skills) => LanguageStanding(
    levels: <SkillKey, int>{
      ...levels,
      for (final key in skills) key: level(key),
    },
    practised: skills.toSet(),
    auto: auto.difference(skills.toSet()),
  );

  /// This standing with no lessons: the levels stay.
  LanguageStanding stopped() => LanguageStanding(levels: levels, auto: auto);

  /// This standing as it is shown where [skills] are locked: each known well.
  /// Those of them in [untaught] (all of them where null) are not practised
  /// either. Only what is shown: what was said of them is kept.
  LanguageStanding knowing(Set<SkillKey> skills, {Set<SkillKey>? untaught}) =>
      skills.isEmpty
      ? this
      : LanguageStanding(
          levels: <SkillKey, int>{
            ...levels,
            for (final key in skills) key: SkillLevel.well,
          },
          practised: practised.difference(untaught ?? skills),
          auto: auto.difference(untaught ?? skills),
        );

  /// What `language_skills` holds of this: `learn` where practised, `know`
  /// where not and at "I get by" or better, nothing else.
  LanguageSkills toSkills() => LanguageSkills(<SkillKey, SkillState>{
    for (final MapEntry(:key, :value) in levels.entries)
      if (value >= SkillLevel.getBy) key: SkillState.know,
    for (final key in practised) key: SkillState.learn,
  });

  /// What `language_levels` holds of this.
  Map<String, int> toLevels() => <String, int>{
    for (final MapEntry(:key, :value) in levels.entries) key.id: value,
  };
}

/// [assumed] less what [said], levels by skill id, says is not known: a skill
/// given a level below "I get by", and with it the one that rides with it, as
/// Speak never goes further than Understand nor Write than Read. A skill
/// never asked about stays known.
LanguageSkills assumedLess(LanguageSkills assumed, Map<String, int> said) {
  bool low(SkillKey key) =>
      (said[key.id] ?? SkillLevel.getBy) < SkillLevel.getBy;
  var left = assumed;
  for (final key in assumed.held) {
    final lead = switch (key.kind) {
      SkillKind.speak => _hear,
      SkillKind.write => SkillKey(SkillKind.read, key.script),
      _ => null,
    };
    if (low(key) || (lead != null && low(lead))) {
      left = left.withState(key, SkillState.leave);
    }
  }
  return left;
}

/// The level a finished check found: [reached] word decks of the course's
/// [total] are known, and A1 ends after [a1] of them (null: the path marks
/// none). Nothing passed is "Not yet", below A1 "A little", A1 passed "I get
/// by", everything written "Well".
int levelOfCheck(int reached, {required int total, int? a1}) {
  if (reached <= 0) return SkillLevel.notYet;
  if (reached >= total) return SkillLevel.well;
  if (a1 != null && reached >= a1) return SkillLevel.getBy;
  return SkillLevel.little;
}
