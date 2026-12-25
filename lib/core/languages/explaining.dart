/// Which language explains a course, and which fills in for a unit not
/// written in it (wiki/Plan-Language-Selection.md, ADR-0064). Pure Dart: the
/// app works out what a course is made in and how well each is read.
library;

import 'dart:math' as math;

import 'language_skills.dart' show englishCode;

/// How well a language is read: the Read level of its first script.
abstract final class ReadLevel {
  static const int notYet = 0;
  static const int little = 1;
  static const int getBy = 2;
  static const int well = 3;
}

/// The language that explains the course in [course], of those [offered]: the
/// ones it is made in. Never [course] itself. The first that applies wins:
///
/// 1. the learner's own [chosen] for this course;
/// 2. [usual], or the app's language, [app], while none is set, if the course
///    is made in it;
/// 3. the best-read that has it, from "A little" up;
/// 4. English, or where the course is not made in it (a private course,
///    explained in what its maker wrote), the first offered.
///
/// Null when no other language is offered. [readLevel] is null for a language
/// never asked about. The app's language counts as read while the app is in
/// it: above "I get by", below "Well". Ties go by [order], the learner's.
String? explainingLanguage({
  required String course,
  required Iterable<String> offered,
  required String app,
  required int? Function(String code) readLevel,
  String? chosen,
  String? usual,
  List<String> order = const <String>[],
}) {
  final can = <String>[
    for (final code in offered)
      if (code != course) code,
  ];
  if (can.isEmpty) return null;
  if (chosen != null && can.contains(chosen)) return chosen;
  final first = usual == null || usual.isEmpty ? app : usual;
  if (can.contains(first)) return first;
  String? best;
  var level = 0.0;
  for (final code in _inOrder(can, order)) {
    final read = _read(code, app, readLevel);
    if (read >= ReadLevel.little && read > level) {
      best = code;
      level = read;
    }
  }
  return best ?? (can.contains(englishCode) ? englishCode : can.first);
}

/// The language whose decks fill in for the units a course explained in [use]
/// has no deck of: the other language of those [offered], read "I get by" or
/// better, that covers the most [units], if more than [use] does; else
/// English.
String fallbackLanguage({
  required String course,
  required String use,
  required Iterable<String> offered,
  required String app,
  required int? Function(String code) readLevel,
  required int Function(String code) units,
  List<String> order = const <String>[],
}) {
  var best = englishCode;
  var most = units(use);
  var level = 0.0;
  for (final code in _inOrder(<String>[...offered], order)) {
    if (code == course || code == use) continue;
    final read = _read(code, app, readLevel);
    if (read < ReadLevel.getBy) continue;
    final covered = units(code);
    if (covered > most ||
        (covered == most && best != englishCode && read > level)) {
      best = code;
      most = covered;
      level = read;
    }
  }
  return best;
}

/// The languages a course's decks are taken from, one deck at a time, best
/// first: [use], then [fallback], then English, so that a unit written only in
/// English is not left out. [use] comes first even where the course is its own
/// language; after it, never [course].
List<String> explainingChain({
  required String course,
  required String use,
  required String fallback,
}) => <String>{
  use,
  if (fallback != course) fallback,
  if (englishCode != course) englishCode,
}.toList();

/// [codes] in the learner's [order], those it does not name after, as they
/// come.
List<String> _inOrder(List<String> codes, List<String> order) => <String>[
  for (final code in order)
    if (codes.contains(code)) code,
  for (final code in codes)
    if (!order.contains(code)) code,
];

double _read(String code, String app, int? Function(String code) readLevel) {
  final said = readLevel(code)?.toDouble() ?? -1;
  return code == app ? math.max(said, 2.5) : said;
}
