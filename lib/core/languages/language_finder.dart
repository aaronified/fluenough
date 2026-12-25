/// Finding a language to add (wiki/Plan-Language-Selection.md, slice 5, and
/// the mockup `language-selection`): which languages the filters keep, in
/// what order, and what a search finds. Pure Dart.
library;

import '../data/spoken_languages.dart';
import 'name_search.dart';

/// What a language is, for the "Kind" filter.
enum LanguageKind { spoken, sign, ancient, invented, scripts }

/// The kind of [language]: a notation is a script or a sound system, a made
/// up language is invented, and only then is one no longer spoken ancient.
LanguageKind kindOf(SpokenLanguage language) {
  if (language.isNotation) return LanguageKind.scripts;
  if (language.isSign) return LanguageKind.sign;
  if (language.family == 'constructed') return LanguageKind.invented;
  return language.ancient ? LanguageKind.ancient : LanguageKind.spoken;
}

/// The "Explained in" filter's values that are no language's code: a
/// language the learner reads, and no filter.
const String explainedInMine = 'mine';
const String explainedInAny = 'any';

/// The "Script" filter: any, one the learner reads, or one new to them.
enum ScriptFilter { any, read, unread }

/// The "Where it is from" filter's values that are no [languageRegions] one:
/// no filter, and close to a language the learner knows.
const String anyRegion = 'any';
const String nearRegion = 'near';

/// The order of the list.
enum FinderOrder { popular, near, az }

/// A filter that is on, drawn as a chip that takes it off.
enum FinderFilter { explained, ready, script, region, kind, onPhone }

/// What the list is filtered and ordered by.
class FinderFilters {
  const FinderFilters({
    this.explained = explainedInAny,
    this.ready = 0,
    this.script = ScriptFilter.any,
    this.region = anyRegion,
    this.kind,
    this.order = FinderOrder.popular,
    this.onPhone = false,
  });

  /// [explainedInMine], [explainedInAny] or the code of a language.
  final String explained;

  /// The level the course is written up to, at least: 0 any, 1 A1, 2 A2,
  /// 3 B1.
  final int ready;
  final ScriptFilter script;

  /// [anyRegion], [nearRegion] or one of [languageRegions].
  final String region;

  /// Null for any kind.
  final LanguageKind? kind;
  final FinderOrder order;

  /// Only languages with decks on the phone.
  final bool onPhone;

  /// The filters that are on; the order is no filter.
  List<FinderFilter> get active => <FinderFilter>[
    if (explained != explainedInAny) FinderFilter.explained,
    if (ready > 0) FinderFilter.ready,
    if (script != ScriptFilter.any) FinderFilter.script,
    if (region != anyRegion) FinderFilter.region,
    if (kind != null) FinderFilter.kind,
    if (onPhone) FinderFilter.onPhone,
  ];

  /// These with [filter] off.
  FinderFilters without(FinderFilter filter) => switch (filter) {
    FinderFilter.explained => copyWith(explained: explainedInAny),
    FinderFilter.ready => copyWith(ready: 0),
    FinderFilter.script => copyWith(script: ScriptFilter.any),
    FinderFilter.region => copyWith(region: anyRegion),
    FinderFilter.kind => copyWith(kind: () => null),
    FinderFilter.onPhone => copyWith(onPhone: false),
  };

  FinderFilters copyWith({
    String? explained,
    int? ready,
    ScriptFilter? script,
    String? region,
    LanguageKind? Function()? kind,
    FinderOrder? order,
    bool? onPhone,
  }) => FinderFilters(
    explained: explained ?? this.explained,
    ready: ready ?? this.ready,
    script: script ?? this.script,
    region: region ?? this.region,
    kind: kind == null ? this.kind : kind(),
    order: order ?? this.order,
    onPhone: onPhone ?? this.onPhone,
  );
}

/// A language as the finder judges it.
class FinderEntry {
  const FinderEntry({
    required this.language,
    required this.shownName,
    this.names = const <String>[],
    this.explainedIn,
    this.ready = 0,
    this.onPhone = false,
  });

  final SpokenLanguage language;

  /// Its name in the app's language, which "A to Z" sorts by.
  final String shownName;

  /// Its names in the other interface languages, which a search reads too.
  final Iterable<String> names;

  /// The languages its course is explained in, never itself; null where it
  /// has no course.
  final Set<String>? explainedIn;

  /// How many levels of its course are written to their end, 0 to 3.
  final int ready;

  /// Whether decks of it are on the phone.
  final bool onPhone;

  String get code => language.code;
  bool get hasCourse => explainedIn != null;
}

/// What the finder knows of the learner.
class FinderReader {
  const FinderReader({
    required this.reads,
    this.readScripts = const <String>{},
    this.knownFamilies = const <String>{},
    this.usual,
  });

  /// Whether lessons explained in a language can be read.
  final bool Function(String code) reads;

  /// The scripts the learner reads.
  final Set<String> readScripts;

  /// The families of the languages the learner knows.
  final Set<String> knownFamilies;

  /// The language courses are explained in unless one has its own.
  final String? usual;
}

/// The filters the finder opens with: "A language I read", where some course
/// is explained in one the learner reads, so that the list is never empty on
/// opening.
FinderFilters initialFilters(
  Iterable<FinderEntry> entries,
  FinderReader reader,
) => FinderFilters(
  explained: entries.any((e) => e.explainedIn?.any(reader.reads) ?? false)
      ? explainedInMine
      : explainedInAny,
);

/// Whether [entry] passes [filters]; [ignoreExplained] leaves "Explained in"
/// out, to count what that filter alone hides.
bool finderPasses(
  FinderEntry entry,
  FinderFilters filters,
  FinderReader reader, {
  bool ignoreExplained = false,
}) {
  final language = entry.language;
  if (!ignoreExplained && filters.explained != explainedInAny) {
    final explained = entry.explainedIn;
    if (explained == null) return false;
    final passes = filters.explained == explainedInMine
        ? explained.any(reader.reads)
        : explained.contains(filters.explained);
    if (!passes) return false;
  }
  if (filters.ready > 0 && (!entry.hasCourse || entry.ready < filters.ready)) {
    return false;
  }
  if (filters.script != ScriptFilter.any) {
    final read = language.scripts.any(reader.readScripts.contains);
    if (read != (filters.script == ScriptFilter.read)) return false;
  }
  if (filters.region == nearRegion) {
    if (!reader.knownFamilies.contains(language.family)) return false;
  } else if (filters.region != anyRegion && language.region != filters.region) {
    return false;
  }
  if (filters.kind != null && kindOf(language) != filters.kind) return false;
  return !filters.onPhone || entry.onPhone;
}

/// The entries [filters] keep, in their order. "Popular first" lists the
/// courses first, then those explained in the usual language, then the
/// popular ones in the list's order; "Closest to mine" the families known
/// first, then the popular ones. Ties keep the order of [entries].
List<FinderEntry> finderResults(
  List<FinderEntry> entries,
  FinderFilters filters,
  FinderReader reader,
) {
  final popular = <String>[
    for (final entry in entries)
      if (entry.language.popular) entry.code,
  ];
  int rank(FinderEntry e) {
    final at = popular.indexOf(e.code);
    return at < 0 ? popular.length : at;
  }

  final byName = <String, String>{
    if (filters.order == FinderOrder.az)
      for (final e in entries) e.code: NameSearch.fold(e.shownName),
  };
  int known(FinderEntry e) =>
      reader.knownFamilies.contains(e.language.family) ? 0 : 1;
  int course(FinderEntry e) => e.hasCourse ? 0 : 1;
  int usual(FinderEntry e) =>
      (e.explainedIn?.contains(reader.usual) ?? false) ? 0 : 1;
  final Comparator<FinderEntry> compare = switch (filters.order) {
    FinderOrder.az => (a, b) {
      final by = byName[a.code]!.compareTo(byName[b.code]!);
      return by != 0 ? by : a.code.compareTo(b.code);
    },
    FinderOrder.near => (a, b) => _first(<int>[
      known(a) - known(b),
      rank(a) - rank(b),
    ]),
    FinderOrder.popular => (a, b) => _first(<int>[
      course(a) - course(b),
      usual(a) - usual(b),
      rank(a) - rank(b),
    ]),
  };

  return _sorted(<FinderEntry>[
    for (final entry in entries)
      if (finderPasses(entry, filters, reader)) entry,
  ], compare);
}

/// The entries [query] finds, whatever the filters say: by English name, own
/// name, another name or a name in an interface language. Those whose name
/// starts with it come first.
List<FinderEntry> finderSearch(List<FinderEntry> entries, String query) {
  final start = NameSearch.fold(query.trim());
  int later(FinderEntry e) =>
      NameSearch.fold(e.shownName).startsWith(start) ||
          NameSearch.fold(e.language.name).startsWith(start)
      ? 0
      : 1;
  return _sorted(<FinderEntry>[
    for (final entry in entries)
      if (entry.language.matches(query, names: entry.names)) entry,
  ], (a, b) => later(a) - later(b));
}

/// How many courses "A language I read" hides that the other filters keep.
int finderHiddenCount(
  List<FinderEntry> entries,
  FinderFilters filters,
  FinderReader reader,
) => filters.explained != explainedInMine
    ? 0
    : entries
          .where(
            (e) =>
                e.hasCourse &&
                finderPasses(e, filters, reader, ignoreExplained: true) &&
                !finderPasses(e, filters, reader),
          )
          .length;

/// The first of [differences] that is one, else 0.
int _first(List<int> differences) =>
    differences.firstWhere((d) => d != 0, orElse: () => 0);

/// [entries] by [compare], ties in the order they had.
List<FinderEntry> _sorted(
  List<FinderEntry> entries,
  Comparator<FinderEntry> compare,
) {
  final numbered = entries.indexed.toList()
    ..sort((a, b) {
      final by = compare(a.$2, b.$2);
      return by != 0 ? by : a.$1.compareTo(b.$1);
    });
  return <FinderEntry>[for (final (_, entry) in numbered) entry];
}
