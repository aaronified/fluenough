/// What setup holds before anything is saved (wiki/Plan-Language-Selection.md,
/// Setup): the answers so far and the step the learner is on. Kept as JSON in
/// `setup_draft` until Start, so that a closed app comes back to the same
/// step. Pure Dart.
library;

import 'dart:convert';

/// The steps of setup, by id. The first run asks [app] and [learn], and
/// [explain] only where no course is made in the app's language; [known] and
/// [check] are for setup gone through again, and [download] comes after Start
/// (wiki/Plan-Onboarding.md, section 5).
abstract final class SetupSteps {
  static const String app = 'app';
  static const String explain = 'explain';
  static const String known = 'known';
  static const String learn = 'learn';
  static const String check = 'check';
  static const String download = 'download';

  static const List<String> numbered = <String>[
    app,
    explain,
    known,
    learn,
    check,
  ];
}

/// "Should lessons be explained in X too?": yes, in another language I read,
/// or, where no course is made in the app's, "I read none of these".
enum SetupAnswer { yes, other, none }

/// A course's skills as set on the last step: the levels, the skills lessons
/// practise, and those "Know it" switched off, all by skill id.
typedef DraftSkills = ({
  Map<String, int> levels,
  List<String> practised,
  List<String> auto,
});

/// The answers so far. Changed in place; [copy] takes a snapshot.
class SetupDraft {
  SetupDraft();

  String step = SetupSteps.app;

  /// The app language chosen on step 1, null before a tile is.
  String? app;

  /// The app language the later answers were last settled for, on leaving
  /// step 1.
  String? settledApp;

  /// The language known that setup added itself: the app's, known well.
  String? autoKnown;

  SetupAnswer? answer;

  /// The language lessons are usually explained in.
  String? explain;

  /// Whether [explain] was chosen by the learner rather than following the
  /// app's language.
  bool explainPicked = false;

  /// Whether a language under "Explain lessons in" was tapped.
  bool explainTapped = false;

  /// The levels of each language known or asked about, by skill id, in the
  /// order added.
  final Map<String, Map<String, int>> known = <String, Map<String, int>>{};

  /// Languages taken off those known.
  final Set<String> removed = <String>{};

  /// The languages to learn, in the order picked.
  final List<String> learn = <String>[];

  /// The scripts picked for a language to learn that has several.
  final Map<String, List<String>> scripts = <String, List<String>>{};

  /// The scripts of a language to learn ticked as read and written already.
  final Map<String, List<String>> readScripts = <String, List<String>>{};

  /// The skills a Start marked known for a tick in [readScripts], by id, so
  /// that the next Start can take them back.
  final Map<String, List<String>> marked = <String, List<String>>{};

  /// What explains one course, where the learner chose it for that course.
  final Map<String, String> natives = <String, String>{};

  /// Minutes a day of a course, where changed.
  final Map<String, int> minutes = <String, int>{};

  /// The skills of a course, where changed on the last step.
  final Map<String, DraftSkills> skills = <String, DraftSkills>{};

  /// What a sound check found, from a setup begun before it left setup.
  Map<String, Object?>? sound;

  String toJson() => jsonEncode(<String, Object?>{
    'step': step,
    'app': app,
    'settled': settledApp,
    'auto': autoKnown,
    'answer': answer?.name,
    'explain': explain,
    'picked': explainPicked,
    'tapped': explainTapped,
    'known': known,
    'removed': removed.toList(),
    'learn': learn,
    'scripts': scripts,
    'read': readScripts,
    'marked': marked,
    'natives': natives,
    'minutes': minutes,
    'skills': <String, Object?>{
      for (final MapEntry(:key, :value) in skills.entries)
        key: <String, Object?>{
          'levels': value.levels,
          'practised': value.practised,
          'auto': value.auto,
        },
    },
    'sound': sound,
  });

  SetupDraft copy() => fromJson(toJson())!;

  /// The draft in [text], or null where there is none or it cannot be read.
  /// What is of the wrong kind is left at its default.
  static SetupDraft? fromJson(String? text) {
    if (text == null || text.isEmpty) return null;
    final Object? read;
    try {
      read = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (read is! Map<String, Object?>) return null;
    final map = read;
    String? string(String key) => switch (map[key]) {
      final String value => value,
      _ => null,
    };
    List<String> strings(Object? value) => <String>[
      if (value is List<Object?>)
        for (final item in value)
          if (item is String) item,
    ];
    Map<String, int> numbers(Object? value) => <String, int>{
      if (value is Map<String, Object?>)
        for (final MapEntry(:key, :value) in value.entries)
          if (value is int) key: value,
    };
    Iterable<MapEntry<String, Object?>> entries(String key) =>
        switch (map[key]) {
          final Map<String, Object?> value => value.entries,
          _ => const <MapEntry<String, Object?>>[],
        };
    final draft = SetupDraft()
      ..step = string('step') ?? SetupSteps.app
      ..app = string('app')
      ..settledApp = string('settled')
      ..autoKnown = string('auto')
      ..answer = SetupAnswer.values.asNameMap()[string('answer')]
      ..explain = string('explain')
      ..explainPicked = read['picked'] == true
      ..explainTapped = read['tapped'] == true
      ..removed.addAll(strings(read['removed']))
      ..learn.addAll(strings(read['learn']));
    for (final MapEntry(:key, :value) in entries('known')) {
      draft.known[key] = numbers(value);
    }
    for (final MapEntry(:key, :value) in entries('scripts')) {
      draft.scripts[key] = strings(value);
    }
    for (final MapEntry(:key, :value) in entries('read')) {
      draft.readScripts[key] = strings(value);
    }
    for (final MapEntry(:key, :value) in entries('marked')) {
      draft.marked[key] = strings(value);
    }
    for (final MapEntry(:key, :value) in entries('natives')) {
      if (value is String) draft.natives[key] = value;
    }
    for (final MapEntry(:key, :value) in entries('minutes')) {
      if (value is int) draft.minutes[key] = value;
    }
    for (final MapEntry(:key, :value) in entries('skills')) {
      if (value is Map<String, Object?>) {
        draft.skills[key] = (
          levels: numbers(value['levels']),
          practised: strings(value['practised']),
          auto: strings(value['auto']),
        );
      }
    }
    if (read['sound'] case final Map<String, Object?> sound) {
      draft.sound = sound;
    }
    return draft;
  }
}
