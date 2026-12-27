/// How well each skill of a language is known, and which of them lessons
/// practise (wiki/Plan-Language-Selection.md, Skill sliders). Pure Dart.
///
/// A skill has a level from 0 to 3 and one knob on a track. Speak rides with
/// Understand and Write with Read, one pair of knobs to a track: the second
/// of a pair is never further along than the first.
library;

import 'dart:math' as math;

import 'language_skills.dart';

/// The levels of a skill, as `language_levels` keeps them.
abstract final class SkillLevel {
  static const int notYet = 0;
  static const int little = 1;
  static const int getBy = 2;
  static const int well = 3;
}

/// A course's track has five stops, Skip, New, A little, I get by, Know it;
/// the track of a language only known has four, the levels themselves.
const int courseStops = 5;
const int knownStops = 4;
const int skipStop = 0;
const int knowItStop = 4;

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
/// known). A practised skill is below [SkillLevel.well].
class LanguageStanding {
  LanguageStanding({
    Map<SkillKey, int> levels = const <SkillKey, int>{},
    Set<SkillKey> practised = const <SkillKey>{},
  }) : levels = Map<SkillKey, int>.unmodifiable(levels),
       practised = Set<SkillKey>.unmodifiable(practised);

  /// The standing of a language of [shape] whose held skills are [skills]
  /// (`learn` is practised) and whose kept levels are [stored], null where
  /// none were kept. A skill known with no level is "Well".
  factory LanguageStanding.read(
    LanguageSkills skills,
    Map<String, int>? stored,
    Iterable<SkillKey> shape,
  ) {
    final levels = <SkillKey, int>{};
    final practised = <SkillKey>{};
    for (final key in shape) {
      final state = skills.stateOf(key);
      var level = stored?[key.id];
      if (level == null && state == SkillState.know) level = SkillLevel.well;
      if (state == SkillState.learn) {
        practised.add(key);
        level = math.min(level ?? SkillLevel.notYet, SkillLevel.getBy);
      }
      if (level != null) levels[key] = level;
    }
    return LanguageStanding(levels: levels, practised: practised);
  }

  /// The level of each skill asked about; a skill missing was never asked.
  final Map<SkillKey, int> levels;

  /// The skills lessons practise.
  final Set<SkillKey> practised;

  int level(SkillKey key) => levels[key] ?? SkillLevel.notYet;

  bool practises(SkillKey key) => practised.contains(key);

  /// Where [key]'s knob is on the track of a [course], or of a language only
  /// known.
  int stopOf(SkillKey key, {required bool course}) {
    if (!course) return level(key);
    if (practises(key)) return level(key) + 1;
    return level(key) == SkillLevel.well ? knowItStop : skipStop;
  }

  /// This standing with [key]'s knob moved to [stop]: the knob it shares a
  /// track with is pushed or pulled, so that the second is never further
  /// along than the first, and the levels raise and lower each other. On a
  /// [course] the stop also says whether lessons practise the skill: Skip
  /// keeps the level ("Know it" drops to "Not yet").
  LanguageStanding atStop(
    SkillKey key,
    int stop, {
    required Iterable<SkillKey> shape,
    required bool course,
  }) {
    final has = shape.toSet();
    final pair = skillPairs(shape)
        .firstWhere((p) => p.contains(key), orElse: () => <SkillKey>[key]);
    final moves = <SkillKey, int>{key: stop};
    if (pair.length == 2) {
      final leads = pair.first == key;
      final partner = leads ? pair.last : pair.first;
      final was = stopOf(partner, course: course);
      final to = leads ? math.min(was, stop) : math.max(was, stop);
      if (to != was) moves[partner] = to;
    }
    final next = Map<SkillKey, int>.of(levels);
    final kept = Set<SkillKey>.of(practised);
    for (final MapEntry(key: moved, value: to) in moves.entries) {
      course && to > skipStop && to < knowItStop
          ? kept.add(moved)
          : kept.remove(moved);
      final now = next[moved];
      final int? want;
      if (!course) {
        want = to;
      } else if (to == knowItStop) {
        want = SkillLevel.well;
      } else if (to > skipStop) {
        want = to - 1;
      } else {
        want = now == SkillLevel.well ? SkillLevel.notYet : null;
      }
      if (want != null && want != now) _setLevel(next, moved, want, has);
    }
    kept.removeWhere((k) => next[k] == SkillLevel.well);
    return LanguageStanding(levels: next, practised: kept);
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

  /// This standing with lessons started, as for a course added: every skill
  /// below "Well" is practised, from the level known, else "New". Of the
  /// scripts, only [scripts]' Read and Write are practised (null: all).
  /// [known] (skills read through another language, the Latin letters among
  /// them where the learner reads them) are known where nothing was said of
  /// them. The [locked] skills are known too, and never practised, though a
  /// level already said of one is left as it is. Where that leaves nothing to
  /// practise, the chosen skills are practised from "I get by".
  LanguageStanding learning({
    required Iterable<SkillKey> shape,
    Set<String>? scripts,
    Set<SkillKey> known = const <SkillKey>{},
    Set<SkillKey> locked = const <SkillKey>{},
  }) {
    bool chosen(SkillKey key) =>
        !locked.contains(key) &&
        (!key.kind.isScript || scripts == null || scripts.contains(key.script));
    final next = Map<SkillKey, int>.of(levels);
    final kept = <SkillKey>{};
    for (final key in shape) {
      final level = next.putIfAbsent(
        key,
        () => known.contains(key) || locked.contains(key)
            ? SkillLevel.well
            : SkillLevel.notYet,
      );
      if (chosen(key) && level < SkillLevel.well) kept.add(key);
    }
    if (kept.isEmpty) {
      for (final key in shape.where(chosen)) {
        next[key] = math.min(next[key]!, SkillLevel.getBy);
        kept.add(key);
      }
    }
    return LanguageStanding(levels: next, practised: kept);
  }

  /// This standing with lessons practising [skills] again, those still below
  /// "Well".
  LanguageStanding practising(Iterable<SkillKey> skills) => LanguageStanding(
    levels: <SkillKey, int>{
      ...levels,
      for (final key in skills) key: math.min(level(key), SkillLevel.getBy),
    },
    practised: skills.toSet(),
  );

  /// This standing with no lessons: the levels stay.
  LanguageStanding stopped() => LanguageStanding(levels: levels);

  /// This standing as it is shown where [skills] are locked: each known well
  /// and not practised. Only what is shown: what was said of them is kept.
  LanguageStanding knowing(Set<SkillKey> skills) => skills.isEmpty
      ? this
      : LanguageStanding(
          levels: <SkillKey, int>{
            ...levels,
            for (final key in skills) key: SkillLevel.well,
          },
          practised: practised.difference(skills),
        );

  /// This standing with [key] at [level], the practice unchanged.
  LanguageStanding withLevel(
    SkillKey key,
    int level, {
    required Iterable<SkillKey> shape,
  }) {
    final next = Map<SkillKey, int>.of(levels);
    _setLevel(next, key, level, shape.toSet());
    return LanguageStanding(
      levels: next,
      practised: <SkillKey>{
        for (final k in practised)
          if (next[k] != SkillLevel.well) k,
      },
    );
  }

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
