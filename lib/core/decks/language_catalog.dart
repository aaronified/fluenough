import 'dart:math' as math;

import '../data/course_path.dart' show Milestone;
import '../languages/name_search.dart';
import 'deck_index.dart';
import 'notation.dart';

/// The languages a learner can choose to learn, as the language picker
/// shows them (#211, `docs/plans/language-picker.md`): read from the deck
/// index, or from the decks on the phone, and free of Flutter so that it is
/// tested in milliseconds.
///
/// Nothing here is stored. A course's completeness is worked out each time
/// from its path's B1 plan and the words its decks have, so it follows the
/// decks as they are written.

/// One unit of a course's B1 plan, as completeness counts it.
class B1Unit {
  const B1Unit({
    this.planned = false,
    this.words,
    this.milestone,
    this.grammar = const <String>[],
    this.has,
  });

  /// [unit] of the index, for a course taught from [native]. A unit with no
  /// words in it counts what the first of [others] that has some has, as the
  /// course teaches that language's deck (ADR-0064).
  factory B1Unit.fromIndex(
    IndexUnit unit,
    String native, {
    Iterable<String> others = const <String>[],
  }) => B1Unit(
    planned: unit.planned,
    words: unit.words,
    milestone: milestoneNamed(unit.milestone),
    grammar: unit.grammar,
    has: unit.planned
        ? null
        : _taughtCount(unit.has[native], others.map((c) => unit.has[c])),
  );

  /// Planned, and not written yet.
  final bool planned;

  /// Its planned size in words; null where the plan gives none.
  final int? words;

  /// The level that ends with it.
  final Milestone? milestone;

  /// Its grammar topics, taught or planned.
  final List<String> grammar;

  /// The words the course's decks have in it: distinct vocabulary cards,
  /// script decks and grammar tables left out. Null when the course has no
  /// deck in it: planned, or written only for other native languages.
  final int? has;

  /// Whether the course teaches it: it is written, with a deck in the
  /// course's native language.
  bool get written => !planned && has != null;
}

/// The words a course counts in a unit that has [own] in its own language and
/// [others] in those it borrows from, best first. It borrows where it has no
/// count of its own, or a count of zero: a language with the unit's sentences
/// and not its words, which the course then takes from another. Null when no
/// language has a deck in the unit.
int? _taughtCount(int? own, Iterable<int?> others) {
  if (own != null && own > 0) return own;
  final theirs = others.nonNulls;
  return theirs.where((n) => n > 0).firstOrNull ?? own ?? theirs.firstOrNull;
}

/// [units] with each one that has no words counting what the first of [others]
/// has there, as the course teaches that deck ([B1Unit.fromIndex]). Every
/// list is one path's, in the same order; a list of another length is left
/// out.
List<B1Unit> filledUnits(List<B1Unit> units, List<List<B1Unit>> others) {
  final same = <List<B1Unit>>[
    for (final list in others)
      if (list.length == units.length) list,
  ];
  return <B1Unit>[
    for (final (i, unit) in units.indexed)
      if (unit.planned || (unit.has ?? 0) > 0)
        unit
      else
        B1Unit(
          words: unit.words,
          milestone: unit.milestone,
          grammar: unit.grammar,
          has: _taughtCount(unit.has, same.map((list) => list[i].has)),
        ),
  ];
}

/// A course's stage of writing (owner, 2026-10-09): **Alpha** until every
/// A1 unit of its plan is written, **Beta** until the course is complete, and
/// [complete] once every word planned up to B1 is written, with all its grammar
/// and its culture part (owner, 2026-11-17), so that the tag never says more
/// than the bars beside it (#2435). A course whose path has no B1
/// plan cannot show that its A1 units are written, so it is Alpha; the
/// picker then says only that its levels are not mapped out, not that A1 is
/// unfinished ([B1Progress.hasPlan]). The IPA course has no levels (CEFR
/// does not fit it, owner, 2026-10-20), so it is Complete once every unit of
/// its path is written, else Alpha.
enum CourseStage { alpha, beta, complete }

/// [name], `A1`, `A2` or `B1`, as a [Milestone]; null for anything else.
Milestone? milestoneNamed(String? name) => switch (name) {
  'A1' => Milestone.a1,
  'A2' => Milestone.a2,
  'B1' => Milestone.b1,
  _ => null,
};

/// The culture cards a language's culture part plans (72 items, the
/// Plan-Language-Completeness target): the culture bar is full at this many.
const int cultureCardTarget = 72;

/// How much of a course is written toward B1, from its path's B1 plan and
/// the words its decks have (`language-picker.md`, "What the data needs").
class B1Progress {
  const B1Progress._({
    required this.hasPlan,
    required this.plannedWords,
    required this.writtenWords,
    required this.courseWords,
    required this.grammarTopics,
    required this.grammarWritten,
    required this.stage,
    required this.levels,
    required this.culture,
    required this.builtLevel,
    required this.unitsWritten,
    required this.unitCount,
    required this._upToB1,
  });

  /// What [units], a course's path in order, say: completeness is
  /// Σ min(words a unit has, its planned words) ÷ Σ planned words, over the
  /// units up to the one marked B1. A unit not written counts 0.
  ///
  /// [isNotation] marks a notation's course, the IPA's or braille's, which
  /// has no milestones: its stage is [CourseStage.complete] once every unit
  /// of its path is written (ADR-0041, ADR-0043).
  ///
  /// [cultureCards] is how many cards the language's culture decks have
  /// (genre `culture`); they fill the culture part, up to
  /// [cultureCardTarget]. A language with no culture at all ([hasCulture])
  /// has no such part to complete.
  factory B1Progress.of(
    List<B1Unit> units, {
    bool isNotation = false,
    int cultureCards = 0,
    bool hasCulture = true,
  }) {
    int? at(Milestone m) {
      for (final (i, unit) in units.indexed) {
        if (unit.milestone == m) return i;
      }
      return null;
    }

    final b1 = at(Milestone.b1);
    final a1 = at(Milestone.a1);
    final a2 = at(Milestone.a2);
    final upToB1 = b1 == null ? const <B1Unit>[] : units.sublist(0, b1 + 1);
    var planned = 0;
    var written = 0;
    final topics = <String>{};
    final taught = <String>{};
    for (final unit in upToB1) {
      final words = unit.words ?? 0;
      planned += words;
      if (unit.written) {
        written += math.min(unit.has!, words);
        taught.addAll(unit.grammar);
      }
      topics.addAll(unit.grammar);
    }
    bool allWritten(int end) =>
        units.take(end + 1).every((u) => u.written || _unwritable(u));
    final hasPlan = b1 != null && planned > 0;
    // The highest level written to its end: a level counts once the path
    // marks it and no unit up to it is still to be written. A level the path
    // does not mark is skipped, not a stop (a path that gives B1 but no A2
    // mark is built to B1 once its units up to B1 are written); the first
    // marked level that is not written to its end is.
    var built = 0;
    if (!isNotation) {
      for (final (level, end) in <int?>[a1, a2, b1].indexed) {
        if (end == null) continue;
        if (!allWritten(end)) break;
        built = level + 1;
      }
    }
    final stage = isNotation
        ? (units.isNotEmpty && allWritten(units.length - 1)
              ? CourseStage.complete
              : CourseStage.alpha)
        : !hasPlan || a1 == null || !allWritten(a1)
        ? CourseStage.alpha
        : !allWritten(b1) ||
              written < planned ||
              !taught.containsAll(topics) ||
              (hasCulture && cultureCards < cultureCardTarget)
        ? CourseStage.beta
        : CourseStage.complete;
    return B1Progress._(
      levels: _levels(units, <int?>[a1, a2, b1]),
      culture: (cultureCards / cultureCardTarget).clamp(0.0, 1.0),
      builtLevel: built,
      unitsWritten: units.where((u) => u.written).length,
      unitCount: units.where((u) => !_unwritable(u)).length,
      hasPlan: hasPlan,
      plannedWords: planned,
      writtenWords: written,
      courseWords: units.fold(0, (sum, u) => sum + (u.has ?? 0)),
      grammarTopics: topics.length,
      grammarWritten: taught.intersection(topics).length,
      stage: stage,
      upToB1: upToB1,
    );
  }

  /// How much of each level is written, 0–1, for A1, A2 and B1: the
  /// planned words of the units from after the level before it up to the one
  /// marked [ends], and how many of them are written. A level the path does
  /// not mark, or with no planned words, is 0.
  static List<double> _levels(List<B1Unit> units, List<int?> ends) {
    final shares = <double>[];
    var from = 0;
    for (final end in ends) {
      if (end == null || end < from) {
        shares.add(0);
        continue;
      }
      var planned = 0;
      var written = 0;
      for (final unit in units.sublist(from, end + 1)) {
        final words = unit.words ?? 0;
        planned += words;
        if (unit.written) written += math.min(unit.has!, words);
      }
      shares.add(planned == 0 ? 0 : written / planned);
      from = end + 1;
    }
    return List<double>.unmodifiable(shares);
  }

  // A written unit with no words counted and no deck in any native
  // language, such as one of the wildcard alone, is no unit to write.
  static bool _unwritable(B1Unit unit) =>
      !unit.planned && unit.has == null && unit.words == null;

  /// Whether the path has a B1 plan: a unit marked B1, and planned words
  /// before it. Without one the card shows the course's size instead
  /// ([courseWords]).
  final bool hasPlan;

  /// The words planned up to B1.
  final int plannedWords;

  /// The planned words written so far: each unit's words, at most its plan.
  final int writtenWords;

  /// Every word the course's decks have, plan or no plan: "Course size: 640
  /// words".
  final int courseWords;

  /// The grammar topics planned up to B1, and how many of them are taught.
  final int grammarTopics;
  final int grammarWritten;

  final CourseStage stage;

  /// How much of A1, A2 and B1 is written, each 0–1, in that order: the
  /// course line on a language's sheet draws one part for each, and a fourth
  /// for the culture part ([culture]).
  final List<double> levels;

  /// How much of the culture part is written, 0–1: the cards of the
  /// language's culture decks over [cultureCardTarget].
  final double culture;

  /// The highest level written to its end: 0 below A1, 1 for A1, 2 for A2,
  /// 3 for B1 (complete). A level counts when the path marks it and no unit
  /// up to it is still to be written; a level the path does not mark is
  /// passed over. Find my level offers only what
  /// this supports (wiki, Plan-Placement-V2, section 4.5).
  final int builtLevel;

  /// The units of the path written, planned ones counted in [unitCount]. The
  /// path's open last unit, for decks a learner adds, is in neither: there is
  /// nothing to write in it.
  final int unitsWritten;
  final int unitCount;

  final List<B1Unit> _upToB1;

  /// How much of B1 is written, 0–1.
  double get share => plannedWords == 0 ? 0 : writtenWords / plannedWords;

  /// [share] as a whole percent, rounded down so that 100% means all of it.
  int get percent => percentOf(share);

  /// How far a learner is toward B1, 0–1, from [learned], the words they
  /// have learned in each unit of the course's path, in order: the same
  /// sum as [share], each unit's words at most what the course has there,
  /// so that it never passes it.
  double learnedShare(List<int> learned) {
    if (plannedWords == 0) return 0;
    var sum = 0;
    for (final (i, unit) in _upToB1.indexed) {
      if (!unit.written || i >= learned.length) continue;
      final cap = math.min(unit.has!, unit.words ?? 0);
      sum += math.min(learned[i], cap);
    }
    return sum / plannedWords;
  }

  /// [share], 0–1, as a whole percent, rounded down.
  static int percentOf(double share) => (share * 100).floor().clamp(0, 100);
}

/// A native language a course is taught from, with how much of B1 its
/// decks have.
typedef CatalogNative = ({String code, String name, B1Progress progress});

/// A language the learner can choose to learn.
class CatalogLanguage {
  const CatalogLanguage({
    required this.code,
    required this.name,
    this.ownName,
    this.icon,
    this.script,
    this.scriptDecks = false,
    this.natives = const <CatalogNative>[],
    this.size = 0,
    this.needsApp,
    this.hasCulture = true,
  });

  final String code;

  /// Whether the language has culture at all, so its course line draws a
  /// culture bar (`culture: false` in `assets/languages.yaml`, set only for
  /// Proto-Indo-European and Morse code, #1629). Culture is then not
  /// applicable: the stage does not wait for it.
  final bool hasCulture;

  /// Names the entry in the list: its [code].
  String get key => code;

  /// Its English name.
  final String name;

  /// Its name for itself, where known: "తెలుగు".
  final String? ownName;

  /// What its chip shows, the first letter of its own name (ADR-0027).
  final String? icon;

  /// Its script, as the decks name it: `telugu`, `latin`.
  final String? script;

  /// Whether its course has decks that teach the script.
  final bool scriptDecks;

  /// The native languages its decks teach from, each with its coverage.
  final List<CatalogNative> natives;

  /// What its files take, in bytes, for the native languages it would be
  /// learned from.
  final int size;

  /// The app version this app must be updated to before it can download the
  /// language (`min_app`, ADR-0052); null when it can.
  final String? needsApp;

  /// The native language [spoken], best known first, would learn it from:
  /// the first of them it is taught from, else English, else its first
  /// (ADR-0037, as [IndexLanguage.nativesFor]).
  CatalogNative? nativeFor(List<String> spoken) {
    for (final code in spoken) {
      for (final native in natives) {
        if (native.code == code) return native;
      }
    }
    for (final native in natives) {
      if (native.code == 'en') return native;
    }
    return natives.firstOrNull;
  }

  /// The native languages it is taught from that [spoken] has, in the
  /// learner's order: those a choice is offered among.
  List<CatalogNative> spokenNatives(List<String> spoken) => <CatalogNative>[
    for (final code in spoken) ...natives.where((n) => n.code == code),
  ];

  /// How many levels are written to their end in the most written of the
  /// courses a learner who speaks [spoken] could take: those taught from a
  /// language they speak, or where there is none, the one it falls back to
  /// ([nativeFor]).
  int mostBuiltFor(List<String> spoken) {
    final mine = spokenNatives(spoken);
    var most = 0;
    for (final native in mine.isEmpty ? [?nativeFor(spoken)] : mine) {
      if (native.progress.builtLevel > most) most = native.progress.builtLevel;
    }
    return most;
  }

  /// Its natives, those the learner speaks first in their order, the rest
  /// after by name, as [nameOf] shows it: the English one without it.
  List<CatalogNative> nativesInOrder(
    List<String> spoken, {
    String Function(CatalogNative native)? nameOf,
  }) {
    String shown(CatalogNative n) => nameOf?.call(n) ?? n.name;
    final mine = spokenNatives(spoken);
    final rest = natives.where((n) => !spoken.contains(n.code)).toList()
      ..sort((a, b) => shown(a).compareTo(shown(b)));
    return <CatalogNative>[...mine, ...rest];
  }

  /// Whether it is taught from a language the learner speaks.
  bool taughtFromSpoken(List<String> spoken) =>
      natives.any((n) => spoken.contains(n.code));

  /// The course's progress, as a learner who speaks [spoken] would take it.
  B1Progress? progressFor(List<String> spoken, {String? native}) {
    if (native != null) {
      for (final n in natives) {
        if (n.code == native) return n.progress;
      }
    }
    return nativeFor(spoken)?.progress;
  }

  /// [index]'s entry for a language: its own name from the index, else
  /// from [ownNames], and each native's progress from its units. [size] is
  /// what it would download, else what every layer of the languages
  /// [spoken] comes to. [chain] gives the languages a
  /// course taught from a native takes its decks from, so that its progress
  /// counts the borrowed ones too (ADR-0064).
  factory CatalogLanguage.fromIndex(
    IndexLanguage index, {
    List<String> spoken = const <String>['en'],
    Map<String, String> ownNames = const <String, String>{},
    bool hasCulture = true,
    List<String> Function(String native)? chain,
    int? size,
  }) => CatalogLanguage(
    hasCulture: hasCulture,
    code: index.code,
    name: index.name,
    ownName: index.ownName ?? ownNames[index.code],
    icon: index.icon,
    script: index.script,
    scriptDecks: index.scriptDecks,
    natives: <CatalogNative>[
      for (final native in index.natives)
        (
          code: native.code,
          name: native.name,
          progress: B1Progress.of(
            <B1Unit>[
              for (final unit in index.units)
                B1Unit.fromIndex(
                  unit,
                  native.code,
                  others: chain?.call(native.code) ?? const <String>[],
                ),
            ],
            // Before its decks are on the phone too (ADR-0043).
            isNotation: notationScripts.contains(index.script),
            cultureCards: index.shelves
                .where((s) => s.isCore && s.genre == 'culture')
                .fold(0, (sum, s) => sum + s.cards),
            hasCulture: hasCulture,
          ),
        ),
    ],
    size:
        size ??
        index
            .filesFor(index.nativesFor(spoken))
            .fold<int>(0, (sum, file) => sum + file.size),
    needsApp: index.appTooOld ? index.minApp : null,
  );
}

/// Searching the languages: by the name shown, English name, own name and
/// code, as [NameSearch] reads them. "espanol" finds Español, "hi" Hindi and
/// Marathi.
abstract final class LanguageSearch {
  /// Whether [language] matches [query], [names] being its other names: those
  /// in the interface languages, and its aliases. An empty query matches all.
  static bool matches(
    CatalogLanguage language,
    String query, {
    Iterable<String> names = const <String>[],
  }) =>
      query.trim().isEmpty ||
      NameSearch.matches(query, <String?>[
        language.name,
        language.ownName,
        language.code,
        ...names,
      ]);
}

/// How a list of languages names each, to sort by: the name the learner
/// sees, in the interface language.
typedef ShownName = String Function(CatalogLanguage language);

/// [a] and [b] by the names [nameOf] shows, else by their English names.
int _byShownName(CatalogLanguage a, CatalogLanguage b, ShownName? nameOf) =>
    (nameOf?.call(a) ?? a.name).compareTo(nameOf?.call(b) ?? b.name);

/// [languages] in the picker's order (`language-picker.md`, "Two groups"):
/// those taught from a language in [spoken] first, then the rest, each
/// part A to Z by the name shown ([nameOf]).
List<CatalogLanguage> pickerOrder(
  Iterable<CatalogLanguage> languages,
  List<String> spoken, {
  ShownName? nameOf,
}) {
  final sorted = languages.toList()
    ..sort((a, b) {
      final mine =
          (a.taughtFromSpoken(spoken) ? 0 : 1) -
          (b.taughtFromSpoken(spoken) ? 0 : 1);
      return mine != 0 ? mine : _byShownName(a, b, nameOf);
    });
  return sorted;
}

/// Popular (owner, 2026-10-18, #626): the most complete courses, at most
/// [limit], that have at least A1 written: Beta or Complete, never Alpha, and
/// with a B1 plan to say so. Most written first, then by the name shown
/// ([nameOf]). The learner has [spoken] languages, which the course's native
/// is chosen from.
List<CatalogLanguage> popularOf(
  Iterable<CatalogLanguage> languages,
  List<String> spoken, {
  int limit = 5,
  ShownName? nameOf,
}) {
  double share(CatalogLanguage l) => l.progressFor(spoken)?.share ?? 0;
  final popular =
      <CatalogLanguage>[
        for (final language in languages)
          if (language.progressFor(spoken) case final progress?
              when progress.hasPlan && progress.stage != CourseStage.alpha)
            language,
      ]..sort((a, b) {
        final by = share(b).compareTo(share(a));
        return by != 0 ? by : _byShownName(a, b, nameOf);
      });
  return popular.take(limit).toList();
}

/// A language family and the courses in it.
typedef FamilyGroup = ({String id, List<CatalogLanguage> languages});

/// [languages] grouped by family, as Languages you know groups its own
/// (#626): the families in [order], then `other` for a course in none, each
/// listed only when it holds a course, the languages in it by the name shown
/// ([nameOf]). [familyOf] gives a language's family by code.
List<FamilyGroup> groupByFamily(
  Iterable<CatalogLanguage> languages, {
  required List<String> order,
  required Map<String, String> familyOf,
  ShownName? nameOf,
}) {
  final ids = <String>[
    for (final id in order)
      if (id != 'other') id,
    'other',
  ];
  return <FamilyGroup>[
    for (final id in ids)
      if (<CatalogLanguage>[
            for (final language in languages)
              if ((familyOf[language.code] ?? 'other') == id) language,
          ]
          case final members when members.isNotEmpty)
        (
          id: id,
          languages: members..sort((a, b) => _byShownName(a, b, nameOf)),
        ),
  ];
}
