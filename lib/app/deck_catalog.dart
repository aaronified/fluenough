import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:yaml/yaml.dart';

import '../core/data/catalog_snapshot.dart';
import '../core/data/course_path.dart';
import '../core/data/deck_parser.dart';
import '../core/data/facts_parser.dart';
import '../core/data/situations_parser.dart';
import '../core/data/guide_layers.dart';
import '../core/data/script_guide_parser.dart';
import '../core/data/romanisation_parser.dart';
import '../core/data/creators.dart';
import '../core/data/recommendations.dart';
import '../core/data/sections.dart';
import '../core/data/sentence_bank.dart';
import '../core/data/topics.dart';
import '../core/data/sounds_parser.dart';
import '../core/models/script_guide.dart';
import '../core/models/romanisation.dart';
import '../core/models/sound_contrasts.dart';
import '../core/data/number_rules_parser.dart';
import '../core/data/pattern_expander.dart';
import '../core/data/rule_expander.dart';
import '../core/data/themes.dart';
import '../core/data/yaml_tree.dart';
import '../core/decks/sha256.dart';
import '../core/decks/language_unit.dart';
import '../core/decks/shared_data.dart';
import '../core/logs/log_entry.dart';
import '../core/decks/adult_gate.dart';
import '../core/models/fact.dart';
import '../core/models/creator.dart';
import '../core/models/recommendation.dart';
import '../core/models/situation.dart';
import '../core/models/topic.dart';
import '../core/models/card.dart';
import '../core/models/deck.dart';
import '../core/models/number_rules.dart';
import '../core/private/private_ids.dart';
import 'added_decks.dart';
import 'app_log.dart';
import 'catalog_set.dart';
import 'deck_files.dart';
import 'disk_deck_files.dart';
import 'language_unit_job.dart';
import 'private_store.dart';
import 'summary_store.dart';
import 'startup_marks.dart';

/// Where deck files come from: their paths, and each one's text.
///
/// [AssetDeckSource] reads what is bundled with the app, which is now only
/// `decks/themes.yaml`; the decks themselves are downloaded from the
/// repository (#210, ADR-0037) and read from `DownloadedDecks`, under the
/// same paths. [DeckSources] reads both as one; nothing above it changes.
abstract interface class DeckSource {
  /// Every deck file's path, sorted.
  Future<List<String>> list();

  Future<String> read(String path);
}

/// The decks bundled as Flutter assets under `decks/`.
///
/// Lists them through the [AssetManifest], so a new language directory needs
/// only its pubspec asset entry, not a code change.
class AssetDeckSource implements DeckSource {
  AssetDeckSource([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<String>> list() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    return manifest.listAssets().where(isDeckPath).toList()..sort();
  }

  @override
  Future<String> read(String path) async {
    // Decoded here rather than with AssetBundle.loadString, which hands files
    // over 50 KB to an isolate: a large deck would then stall a widget test.
    final data = await _bundle.load(path);
    return utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }

  /// Whether [path] is a deck file: YAML, somewhere under `decks/`.
  static bool isDeckPath(String path) =>
      path.startsWith('decks/') &&
      (path.endsWith('.yaml') || path.endsWith('.yml'));
}

/// Several sources read as one: every path of each, and a path two list read
/// from the first that lists it. The app reads its bundled theme list and
/// its downloaded decks so.
class DeckSources implements DeckSource, DiskLocated {
  DeckSources(this.sources);

  final List<DeckSource> sources;
  final Map<String, DeckSource> _owner = <String, DeckSource>{};

  @override
  Future<List<String>> list() async {
    _owner.clear();
    for (final source in sources) {
      for (final path in await source.list()) {
        _owner.putIfAbsent(path, () => source);
      }
    }
    return _owner.keys.toList()..sort();
  }

  @override
  Future<String> read(String path) {
    final source = _owner[path];
    if (source == null) throw StateError('no deck file at $path');
    return source.read(path);
  }

  @override
  String? locate(String path) => locateOn(_owner[path], path);
}

/// Deck files held in memory, keyed by path. For tests and the gallery.
class MemoryDeckSource implements DeckSource {
  MemoryDeckSource(Map<String, String> files)
    : _files = Map<String, String>.unmodifiable(files);

  final Map<String, String> _files;

  @override
  Future<List<String>> list() async => _files.keys.toList()..sort();

  @override
  Future<String> read(String path) async =>
      _files[path] ?? (throw StateError('no deck file at $path'));
}

/// One deck file in the catalog: a deck, or a file that could not be read.
sealed class CatalogEntry {
  const CatalogEntry(this.path);

  /// The file's path in its [DeckSource], like `decks/es/es-en-core-100.yaml`.
  final String path;

  /// The last segment of [path], like `es-en-core-100.yaml`.
  String get fileName => path.split('/').last;
}

/// A deck that parsed.
final class DeckEntry extends CatalogEntry {
  const DeckEntry({
    required String path,
    required this.deck,
    this.bundled = true,
    this.private = false,
  }) : super(path);

  final Deck deck;

  /// Whether the deck is one of the app's own, bundled or downloaded from
  /// the repository (#210), rather than added by the learner from a file.
  final bool bundled;

  /// Whether the deck is part of a private language package (#1017), read
  /// from under [privateDeckPrefix]. Such a deck is never [bundled].
  final bool private;

  String get id => deck.id;

  LanguageInfo get language => deck.language;

  List<Card> get cards => deck.cards;

  /// How many cards the deck has, as a deck row counts them. A grammar
  /// deck's are its expanded cells (#2).
  int get itemCount => deck.cards.length;

  /// Whether this deck teaches a writing system. There is no such deck kind:
  /// a script deck is a vocab deck tagged `script`, as both bundled script
  /// decks are.
  bool get isScript => deck.tags.contains('script');

  /// The one character a deck tile shows: the first grapheme of the first
  /// card's target, or of the first lemma for a grammar deck, or of the
  /// deck's name if it has neither.
  ///
  /// Taken from the deck rather than from a table of languages, because a
  /// language is data (AGENTS.md).
  String get glyph {
    final pattern = deck.pattern;
    final source = deck.cards.isNotEmpty
        ? deck.cards.first.target
        : pattern != null && pattern.entries.isNotEmpty
        ? pattern.entries.first.lemma
        : deck.name;
    final trimmed = source.trim();
    return trimmed.isEmpty ? '' : trimmed.characters.first;
  }

  @override
  String toString() => 'DeckEntry($path, ${deck.id})';
}

/// A deck file that failed to parse. Shown as a "couldn't read" row, with the
/// file, line and message; it never takes the app down.
final class BrokenDeck extends CatalogEntry {
  const BrokenDeck({required String path, required this.error}) : super(path);

  /// What is wrong and where. Its message is exception text (ADR-0006): it is
  /// shown verbatim, inside interface text that is tokenised.
  final DeckParseException error;

  @override
  String toString() => 'BrokenDeck($path: ${error.message})';
}

/// The loaded catalog: the decks that parsed, and the files that did not.
class Catalog {
  Catalog({
    required List<DeckEntry> decks,
    required List<BrokenDeck> broken,
    List<DeckEntry> hidden = const <DeckEntry>[],
    List<DeckTheme> themes = const <DeckTheme>[],
    this.sections = DeckSections.empty,
    Map<String, FactsFile> facts = const <String, FactsFile>{},
    Map<String, SituationsFile> situations = const <String, SituationsFile>{},
    Map<String, TopicsFile> topics = const <String, TopicsFile>{},
    Map<String, CreatorsFile> creators = const <String, CreatorsFile>{},
    Map<String, RecommendationsFile> recommendations =
        const <String, RecommendationsFile>{},
    List<String> dataProblems = const <String>[],
    Map<String, Set<String>> scriptFeatures = const <String, Set<String>>{},
    Map<String, NumberRules> numberRules = const <String, NumberRules>{},
    Map<String, CoursePath> paths = const <String, CoursePath>{},
    Map<String, LanguagePath> languagePaths = const <String, LanguagePath>{},
    Map<String, SoundContrasts> sounds = const <String, SoundContrasts>{},
    Map<String, Romanisation> romanisations = const <String, Romanisation>{},
    Map<String, ScriptGuide> scriptGuides = const <String, ScriptGuide>{},
    Map<String, SoundContrasts> soundLayers = const <String, SoundContrasts>{},
    Map<String, ScriptGuide> scriptGuideLayers = const <String, ScriptGuide>{},
  }) : decks = List<DeckEntry>.unmodifiable(decks),
       hidden = List<DeckEntry>.unmodifiable(hidden),
       broken = List<BrokenDeck>.unmodifiable(broken),
       themes = List<DeckTheme>.unmodifiable(themes),
       facts = Map<String, FactsFile>.unmodifiable(facts),
       situations = Map<String, SituationsFile>.unmodifiable(situations),
       topics = Map<String, TopicsFile>.unmodifiable(topics),
       creators = Map<String, CreatorsFile>.unmodifiable(creators),
       recommendations = Map<String, RecommendationsFile>.unmodifiable(
         recommendations,
       ),
       dataProblems = List<String>.unmodifiable(dataProblems),
       scriptFeatures = Map<String, Set<String>>.unmodifiable(scriptFeatures),
       numberRules = Map<String, NumberRules>.unmodifiable(numberRules),
       paths = Map<String, CoursePath>.unmodifiable(paths),
       languagePaths = Map<String, LanguagePath>.unmodifiable(languagePaths),
       sounds = Map<String, SoundContrasts>.unmodifiable(sounds),
       romanisations = Map<String, Romanisation>.unmodifiable(romanisations),
       scriptGuides = Map<String, ScriptGuide>.unmodifiable(scriptGuides),
       soundLayers = Map<String, SoundContrasts>.unmodifiable(soundLayers),
       scriptGuideLayers = Map<String, ScriptGuide>.unmodifiable(
         scriptGuideLayers,
       );

  /// Each language's daily facts (#48), by language code.
  final Map<String, FactsFile> facts;

  /// Each language's situation sheets (#724), by language code. A language
  /// without a situations file has none.
  final Map<String, SituationsFile> situations;

  /// Each language's topics (deck-kinds plan, D6), by language code. A
  /// language without a topics file has none.
  final Map<String, TopicsFile> topics;

  /// Each language's creators (D5), by language code, from the shared
  /// `decks/creators/<code>.yaml`.
  final Map<String, CreatorsFile> creators;

  /// Each language's recommended works (D13), by language code, from the
  /// shared `decks/recommendations/<code>.yaml`.
  final Map<String, RecommendationsFile> recommendations;

  /// What in the topics, creators and recommendations files could not be read
  /// and was left out, one line each with its file, for the log.
  final List<String> dataProblems;

  /// The ids of each language's script guide features (`features[].id`), by
  /// language code, from the guides and from a guide's core alone: what a
  /// script topic's `script_units` name. A core with no layer has no
  /// [ScriptGuide] here but its features are known.
  final Map<String, Set<String>> scriptFeatures;

  /// Each language's rules for spelling a generated number (#54), by
  /// language code. A language without a numbers file has none.
  final Map<String, NumberRules> numberRules;

  /// Each course's curated path (#117, ADR-0013), by `CoursePath.course`,
  /// such as `hi/en`: its language's path as the course's learners are
  /// taught it (ADR-0036). A course whose language has no path has none.
  final Map<String, CoursePath> paths;

  /// Each language's path (ADR-0036), by language code, with its regions:
  /// one per language learnt, shared by every native language.
  final Map<String, LanguagePath> languagePaths;

  /// Each language's sound contrasts (#89, ADR-0015), by language code. A
  /// language without a sounds file has none.
  final Map<String, SoundContrasts> sounds;

  /// Each language's romanisation (#47), by language code. A language
  /// without a romanisation file has none.
  final Map<String, Romanisation> romanisations;

  /// Each script guide (#30, ADR-0016), by [ScriptGuide.key]: a language's
  /// code for its default guide, and for a guide of another of its scripts
  /// the code and the script, such as `hi-perso-arabic`. A language without
  /// one has none.
  final Map<String, ScriptGuide> scriptGuides;

  /// Each sounds file and script guide as each native language's layer words
  /// it (#498), by `<native>:<key>`, with the key of [sounds] or
  /// [scriptGuides]. Those hold the one shown where the language explaining a
  /// course has none.
  final Map<String, SoundContrasts> soundLayers;
  final Map<String, ScriptGuide> scriptGuideLayers;

  /// The guide for a deck in [script] (as its language block names it) of
  /// [language]: that script's own, else the language's default guide, or
  /// null if it has neither. Each is worded in [native], where it can be.
  ScriptGuide? scriptGuideFor(
    String language,
    String script, {
    String? native,
  }) {
    for (final key in <String>[scriptGuideKey(language, script), language]) {
      final guide = scriptGuideLayers['$native:$key'] ?? scriptGuides[key];
      if (guide != null) return guide;
    }
    return null;
  }

  /// [language]'s sound contrasts, worded in [native] where they can be, or
  /// null if it has no sounds file.
  SoundContrasts? soundsFor(String language, {String? native}) =>
      soundLayers['$native:$language'] ?? sounds[language];

  static final Catalog empty = Catalog(decks: const [], broken: const []);

  /// This catalog as a learner with adult content [adult] has it: with it
  /// off, the adult decks and the rude cards are gone (#628), and with it on
  /// or off, an adult deck no native speaker has rated (#630). The same
  /// catalog when nothing is left out, so that every screen reads one list.
  Catalog forAdult({required bool adult}) {
    var changed = false;
    List<DeckEntry> scoped(List<DeckEntry> entries) {
      final shown = <DeckEntry>[];
      for (final entry in entries) {
        final deck = deckForAdult(entry.deck, adult: adult);
        if (identical(deck, entry.deck)) {
          shown.add(entry);
          continue;
        }
        changed = true;
        if (deck != null) {
          shown.add(
            DeckEntry(
              path: entry.path,
              deck: deck,
              bundled: entry.bundled,
              private: entry.private,
            ),
          );
        }
      }
      return shown;
    }

    final shown = scoped(decks);
    final shownHidden = scoped(hidden);
    if (!changed) return this;
    return _with(decks: shown, hidden: shownHidden);
  }

  /// This catalog with the deck-owned data of [creators], [recommendations],
  /// [sections], [dataProblems] and [broken] replaced, all else the same.
  Catalog _withShared({
    required DeckSections sections,
    required Map<String, CreatorsFile> creators,
    required Map<String, RecommendationsFile> recommendations,
    required List<String> dataProblems,
    required List<BrokenDeck> broken,
  }) => Catalog(
    decks: decks,
    broken: broken,
    hidden: hidden,
    themes: themes,
    sections: sections,
    facts: facts,
    situations: situations,
    topics: topics,
    creators: creators,
    recommendations: recommendations,
    dataProblems: dataProblems,
    scriptFeatures: scriptFeatures,
    numberRules: numberRules,
    paths: paths,
    languagePaths: languagePaths,
    sounds: sounds,
    romanisations: romanisations,
    scriptGuides: scriptGuides,
    soundLayers: soundLayers,
    scriptGuideLayers: scriptGuideLayers,
  );

  /// This catalog with other [decks] and [hidden], all else the same.
  Catalog _with({
    required List<DeckEntry> decks,
    required List<DeckEntry> hidden,
  }) => Catalog(
    decks: decks,
    broken: broken,
    hidden: hidden,
    themes: themes,
    sections: sections,
    facts: facts,
    situations: situations,
    topics: topics,
    creators: creators,
    recommendations: recommendations,
    dataProblems: dataProblems,
    scriptFeatures: scriptFeatures,
    numberRules: numberRules,
    paths: paths,
    languagePaths: languagePaths,
    sounds: sounds,
    romanisations: romanisations,
    scriptGuides: scriptGuides,
    soundLayers: soundLayers,
    scriptGuideLayers: scriptGuideLayers,
  );

  /// This catalog without the decks at [paths], and with [extra] files told
  /// as broken, all else the same.
  Catalog _without(Set<String> paths, List<BrokenDeck> extra) => Catalog(
    decks: <DeckEntry>[
      for (final e in decks)
        if (!paths.contains(e.path)) e,
    ],
    broken: <BrokenDeck>[...broken, ...extra],
    hidden: <DeckEntry>[
      for (final e in hidden)
        if (!paths.contains(e.path)) e,
    ],
    themes: themes,
    sections: sections,
    facts: facts,
    situations: situations,
    topics: topics,
    creators: creators,
    recommendations: recommendations,
    dataProblems: dataProblems,
    scriptFeatures: scriptFeatures,
    numberRules: numberRules,
    paths: this.paths,
    languagePaths: languagePaths,
    sounds: sounds,
    romanisations: romanisations,
    scriptGuides: scriptGuides,
    soundLayers: soundLayers,
    scriptGuideLayers: scriptGuideLayers,
  );

  static int _rank(String path) => path.startsWith(addedDeckPrefix)
      ? 2
      : path.startsWith(privateDeckPrefix)
      ? 1
      : 0;

  static int _byRankAndPath(String a, String b) {
    final byRank = _rank(a).compareTo(_rank(b));
    return byRank != 0 ? byRank : a.compareTo(b);
  }

  /// The catalog of several language units read apart (ADR-0062): what
  /// [DeckCatalog.parseAll] gives for all their files together, except that
  /// a file's broken entry listed by each unit (the shared theme list) is
  /// told once, and that the order of the map entries is by unit. The decks
  /// keep the order of the whole read: file order, with each course's decks
  /// put in teaching order in the places its decks held.
  static Catalog compose(List<Catalog> units) {
    if (units.isEmpty) return Catalog.empty;
    final told = <String>{};
    final broken = <BrokenDeck>[];
    final slots = <(String, DeckEntry)>[];
    final hidden = <DeckEntry>[];
    for (final unit in units) {
      for (final b in unit.broken) {
        if (isSharedUnitPath(b.path) && !told.add(b.path)) continue;
        broken.add(b);
      }
      // Each deck in the place its unit's file order gave its course.
      final places = <String>[for (final e in unit.decks) e.path]
        ..sort(_byRankAndPath);
      for (final (i, e) in unit.decks.indexed) {
        slots.add((places[i], e));
      }
      hidden.addAll(unit.hidden);
    }
    slots.sort((a, b) => _byRankAndPath(a.$1, b.$1));
    hidden.sort((a, b) => _byRankAndPath(a.path, b.path));
    return Catalog(
      decks: <DeckEntry>[for (final slot in slots) slot.$2],
      hidden: hidden,
      broken: broken,
      themes: units.first.themes,
      sections: units.first.sections,
      facts: <String, FactsFile>{for (final u in units) ...u.facts},
      situations: <String, SituationsFile>{
        for (final u in units) ...u.situations,
      },
      topics: <String, TopicsFile>{for (final u in units) ...u.topics},
      creators: <String, CreatorsFile>{for (final u in units) ...u.creators},
      recommendations: <String, RecommendationsFile>{
        for (final u in units) ...u.recommendations,
      },
      dataProblems: <String>[for (final u in units) ...u.dataProblems],
      scriptFeatures: <String, Set<String>>{
        for (final u in units) ...u.scriptFeatures,
      },
      numberRules: <String, NumberRules>{
        for (final u in units) ...u.numberRules,
      },
      paths: <String, CoursePath>{for (final u in units) ...u.paths},
      languagePaths: <String, LanguagePath>{
        for (final u in units) ...u.languagePaths,
      },
      sounds: <String, SoundContrasts>{for (final u in units) ...u.sounds},
      romanisations: <String, Romanisation>{
        for (final u in units) ...u.romanisations,
      },
      scriptGuides: <String, ScriptGuide>{
        for (final u in units) ...u.scriptGuides,
      },
      soundLayers: <String, SoundContrasts>{
        for (final u in units) ...u.soundLayers,
      },
      scriptGuideLayers: <String, ScriptGuide>{
        for (final u in units) ...u.scriptGuideLayers,
      },
    );
  }

  /// In file order, which groups them by language directory, except that a
  /// course's decks come in teaching order, so that its new cards do too:
  /// its path's order, or without a path, its theme decks in the order of
  /// [themes] and then the rest. Never a hidden deck: those are in [hidden]
  /// (deck-kinds plan, D3), so that the Decks tab, Today, the path,
  /// placement and the counts, which all read this list, never see one.
  final List<DeckEntry> decks;

  /// The hidden decks on the phone (`hidden: true`): those a learner added
  /// from a search result, since a hidden deck is downloaded only then. Kept
  /// apart from [decks]; read only by what a learner chose to add: Today's
  /// reviews, the deck's own page and the "Added from search" group.
  final List<DeckEntry> hidden;

  final List<BrokenDeck> broken;

  /// The shared theme path, from `decks/themes.yaml` (ADR-0010).
  final List<DeckTheme> themes;

  /// The Decks tab's sections, the deck genres, the professions and the
  /// search kinds, from `decks/sections.yaml` (deck-kinds plan, D8): the file
  /// downloaded with the decks, else the copy bundled in the app, else none.
  final DeckSections sections;

  /// The theme with [id], or null if the path has none.
  DeckTheme? themeById(String? id) {
    for (final theme in themes) {
      if (theme.id == id) return theme;
    }
    return null;
  }

  /// The path of [entry]'s course, or null if it has none.
  CoursePath? pathOf(DeckEntry entry) =>
      paths['${entry.language.code}/${entry.deck.native.code}'];

  /// The path of [language]'s course explained in the first of [natives],
  /// each of its decks from the first of them that has it (ADR-0064), with
  /// the course's own decks the path leaves out put where its wildcards say,
  /// as [paths] has them. With one native it is that course's own path. Null
  /// if the language has none.
  CoursePath? coursePathOf(String language, List<String> natives) {
    if (natives.isEmpty) return null;
    final languagePath = languagePaths[language];
    if (languagePath == null || natives.length == 1) {
      return paths['$language/${natives.first}'];
    }
    return _borrowing['$language/${natives.join('/')}'] ??= _borrowedPath(
      languagePath,
      natives,
    );
  }

  /// The paths [coursePathOf] has worked out, by language and natives.
  final Map<String, CoursePath> _borrowing = <String, CoursePath>{};

  CoursePath _borrowedPath(LanguagePath languagePath, List<String> natives) {
    final byId = <String, DeckEntry>{
      for (final e in decks)
        if (e.language.code == languagePath.language) e.id: e,
    };
    final path = languagePath.forCourse(natives, exists: byId.containsKey);
    return path.placing(<({String id, String? theme})>[
      for (final e in byId.values)
        if (e.deck.native.code == natives.first &&
            path.unitOf(e.id) == null &&
            e.deck.genre == null)
          (id: e.id, theme: e.deck.theme),
    ], (id) => byId[id]?.deck.theme);
  }

  /// The deck with [id], one a learner added from a search included.
  DeckEntry? byId(String id) => _byId[id];

  /// Every deck by its id, made the first time one is asked for: [decks]
  /// first, then [hidden], and of two with one id the first, as a walk of
  /// the two lists finds them. Both lists are fixed once the catalog is
  /// made, so the map is never stale. A queue asks once per card, and the
  /// walk was the largest single cost of Today's first drawing
  /// (wiki Plan-Refactor, batch 1).
  late final Map<String, DeckEntry> _byId = <String, DeckEntry>{
    for (final entry in hidden.reversed) entry.id: entry,
    for (final entry in decks.reversed) entry.id: entry,
  };

  /// What in the decks' kind fields could not be read and was left out, one
  /// line each with its deck, for the log (hidden decks too).
  List<String> get kindProblems => <String>[
    for (final entry in <DeckEntry>[...decks, ...hidden])
      for (final problem in entry.deck.kindProblems) '${entry.id}: $problem',
  ];

  /// Every target language the decks teach, one per BCP-47 code, in the
  /// order the decks list them.
  List<LanguageInfo> get languages {
    final seen = <String, LanguageInfo>{};
    for (final entry in decks) {
      seen.putIfAbsent(entry.language.code, () => entry.language);
    }
    return List<LanguageInfo>.unmodifiable(seen.values);
  }
}

/// Parses deck files, keyed by path, into a [Catalog].
typedef CatalogParser = Future<Catalog> Function(Map<String, String> files);

/// [DeckCatalog.parseAll] in place, on the calling isolate.
Future<Catalog> parseInPlace(Map<String, String> files) async =>
    DeckCatalog.parseAll(files);

/// [DeckCatalog.parseAll] on an isolate of its own (#875): parsing every
/// downloaded deck's YAML takes seconds on a phone, which on the UI isolate
/// is the first screens frozen. The files are text and the catalog is plain
/// data, so both cross without copying the catalog back. Where an isolate
/// cannot run (the web) or the catalog cannot cross, it parses in place, so
/// the result is the same either way.
///
/// When it falls back, [onFallback] hears why, so that the log says the
/// parsing moved to the UI isolate (#1699); the fallback itself is kept.
Future<Catalog> parseInIsolate(
  Map<String, String> files, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await _parseOnIsolate(files);
  } catch (e, stack) {
    tellFallback(
      onFallback,
      'Parsing the decks on an isolate failed',
      e,
      stack,
    );
    return DeckCatalog.parseAll(files);
  }
}

// The closures sent to an isolate are made in functions of their own, with
// only the data they need in scope: a closure carries the whole context it is
// made in, and one made beside a log callback could not be sent (#1699).
Future<Catalog> _parseOnIsolate(Map<String, String> files) =>
    Isolate.run(() => DeckCatalog.parseAll(files));

Future<CatalogOutcome> _runOnIsolate(CatalogJob job) =>
    Isolate.run(() => runCatalogJob(job));

/// Tells [onFallback], if given, that [what] failed and the work moved to the
/// UI isolate. Never throws.
void tellFallback(
  void Function(String message)? onFallback,
  String what,
  Object error,
  StackTrace stack,
) {
  try {
    onFallback?.call(
      describeError('$what; it runs on the UI isolate', error, stack),
    );
  } on Object {
    // Telling the log must not stop the fallback.
  }
}

/// Where the catalog's snapshot (#875, ADR-0048) is kept between launches.
/// Native only: the web build has no store and parses as before.
abstract interface class SnapshotStore {
  /// The snapshot's text, or null if there is none.
  Future<String?> read();

  /// Replaces the snapshot, whole or not at all.
  Future<void> write(String text);
}

/// A [SnapshotStore] in memory. For tests.
class MemorySnapshotStore implements SnapshotStore {
  MemorySnapshotStore([this.text]);

  String? text;

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String text) async => this.text = text;
}

/// What a catalog load hands [runCatalogJob]: the files, their SHA-256s, and
/// the snapshot the last launch left, if any. Text only, so that it crosses
/// to an isolate as it is.
class CatalogJob {
  const CatalogJob({
    required this.files,
    required this.shas,
    required this.snapshot,
    required this.app,
    this.disk,
  });

  /// The deck files' text read already, by path.
  final Map<String, String> files;

  /// The files the job reads for itself, on its own isolate, so that their
  /// text is never on the UI isolate (ADR-0062); null for none.
  final DeckFiles? disk;

  /// The SHA-256 of the files the phone already knows by path, such as the
  /// downloads' manifest. A file it lacks is hashed by the job.
  final Map<String, String> shas;

  /// The stored snapshot's text, or null.
  final String? snapshot;

  /// The running app's version: a snapshot of another one is not used.
  final String app;
}

/// What [runCatalogJob] finds: the catalog, and the snapshot to store when
/// it differs from the one the job was given.
class CatalogOutcome {
  const CatalogOutcome(
    this.catalog,
    this.snapshot, {
    this.filesRead = 0,
    this.bytesRead = 0,
    this.hashed = 0,
    this.unreadable = const <String>[],
    this.reused = 0,
  });

  final Catalog catalog;

  /// How many files the job read itself, their bytes, how many it had to
  /// hash, those it could not read, and how many kept trees it reused.
  final int filesRead;
  final int bytesRead;
  final int hashed;
  final List<String> unreadable;
  final int reused;

  /// The text of a snapshot to write, or null when the stored one is still
  /// right (or none can be made).
  final String? snapshot;
}

/// Parses [job]'s files into a catalog, reading the YAML of only those the
/// snapshot cannot vouch for, and says what the next snapshot is.
///
/// A file's kept tree is used only if its SHA-256 matches. If a file that
/// used one then fails to parse, the whole job is parsed again from YAML, so
/// that the error names the line it is on. Pure: no storage, no Flutter.
CatalogOutcome runCatalogJob(CatalogJob job) {
  final unreadable = <String>[];
  final read = job.disk?.readAll(unreadable) ?? const <String, String>{};
  final files = read.isEmpty
      ? job.files
      : <String, String>{...job.files, ...read};
  var bytes = 0;
  for (final text in read.values) {
    bytes += text.length;
  }
  final outcome = parseWithSnapshot(
    files: files,
    knownShas: job.shas,
    snapshot: job.snapshot,
    app: job.app,
    parse: DeckCatalog.parseAll,
  );
  return CatalogOutcome(
    outcome.catalog,
    outcome.snapshot,
    filesRead: read.length,
    bytesRead: bytes,
    hashed: outcome.hashed,
    unreadable: unreadable,
    reused: outcome.reused,
  );
}

/// What [parseWithSnapshot] found.
class SnapshotParse {
  const SnapshotParse(
    this.catalog,
    this.snapshot,
    this.hashed,
    this.reused,
    this.shas, {
    this.files = 0,
    this.filesRead = 0,
    this.bytesRead = 0,
  });

  final Catalog catalog;

  /// The text of a snapshot to write, or null when the stored one is still
  /// right (or none can be made).
  final String? snapshot;

  /// How many files had no known SHA-256 and were hashed.
  final int hashed;

  /// How many files' kept trees were used in place of reading their YAML.
  final int reused;

  /// The SHA-256 of every file, as the phone knew it or as it was hashed.
  final Map<String, String> shas;

  /// How many files were parsed, from a kept tree or from their YAML.
  final int files;

  /// How many files were read from the disk it was given, and the length of
  /// their text.
  final int filesRead;
  final int bytesRead;
}

/// Parses [files] with [parse], reading the YAML of only those the
/// [snapshot] cannot vouch for, and says what the next snapshot is. A file
/// whose SHA-256 [knownShas] lacks is hashed. With [forceWrite] a snapshot is
/// returned even when the stored one lists the same files, as when it was
/// only a seed taken from another file. Pure but for the reads [disk] makes:
/// no storage, no Flutter.
///
/// [disk] holds files whose text is not read yet (Plan-Refactor, batch 4).
/// One of them is not read at all when the snapshot has its tree under the
/// SHA-256 that [knownShas] holds for it and the file is still there, with
/// the size [knownSizes] holds for it if it holds one: its parsers are given
/// the kept tree, found by the file's path, which is all they would have
/// read its text for. Every other one is read, and hashed if its SHA-256 is
/// not known, as before: a file with no known SHA-256 (a deck the learner
/// added, a private package), one whose SHA-256 is not the snapshot's (a
/// changed file), one the snapshot lacks, and one whose size is not the
/// known one. If the kept trees cannot be parsed, every file is read, and
/// all are parsed from their YAML. A file that cannot be read is left out
/// and its path is added to [unreadable].
SnapshotParse parseWithSnapshot({
  required Map<String, String> files,
  required Map<String, String> knownShas,
  required String? snapshot,
  required String app,
  required Catalog Function(Map<String, String> files) parse,
  bool forceWrite = false,
  DeckFiles? disk,
  Map<String, int> knownSizes = const <String, int>{},
  List<String>? unreadable,
}) {
  final failed = unreadable ?? <String>[];
  final stored = CatalogSnapshot.tryDecode(snapshot);
  // The text at hand, by path: what was given, then what the disk holds,
  // which replaces a given text of the same path when it can be read.
  final texts = <String, String>{...files};
  // The files of the disk that are not read: the snapshot vouches for each.
  final unread = <String>{};
  var filesRead = 0;
  var bytesRead = 0;
  void take(Map<String, String> read) {
    filesRead += read.length;
    for (final text in read.values) {
      bytesRead += text.length;
    }
    texts.addAll(read);
  }

  final order = <String>[...files.keys];
  if (disk != null) {
    final wanted = <String>[];
    for (final path in <String>{...disk.paths}) {
      if (!files.containsKey(path)) order.add(path);
      final known = knownShas[path];
      if (stored != null &&
          known != null &&
          stored.files[path]?.sha == known &&
          disk.holds(path, size: knownSizes[path])) {
        unread.add(path);
      } else {
        wanted.add(path);
      }
    }
    take(disk.readPaths(wanted, failed));
  }
  // The files there are, in the order they were given: those with a text,
  // and those left unread.
  List<String> present() => <String>[
    for (final path in order)
      if (unread.contains(path) || texts.containsKey(path)) path,
  ];
  var paths = present();
  var hashed = 0;
  final shas = <String, String>{};
  for (final path in paths) {
    final known = knownShas[path];
    if (known != null) {
      shas[path] = known;
      continue;
    }
    hashed++;
    shas[path] = sha256Hex(utf8.encode(texts[path]!));
  }
  final reusable = stored?.reusable(shas) ?? const <String, Object?>{};
  // A file whose tree is kept is parsed from the tree, found by its path:
  // its text, read or not, is not looked at.
  final kept = <String, Object?>{
    for (final path in reusable.keys) keptTreeText(path): reusable[path],
  };
  var scope = YamlTreeScope(kept);
  var used = reusable;
  Catalog? fromKept;
  // Whether a kept tree was found not to be one: the stored snapshot is
  // then written again, though it lists the same files.
  var damaged = false;
  if (kept.isNotEmpty) {
    try {
      final parsed = scope.run(
        () => parse(<String, String>{
          for (final path in paths)
            path: reusable.containsKey(path)
                ? keptTreeText(path)
                : texts[path]!,
        }),
      );
      if (!scope.damaged &&
          !parsed.broken.any((b) => reusable.containsKey(b.path))) {
        fromKept = parsed;
      }
    } on Object {
      fromKept = null;
    }
    damaged = scope.damaged;
  }
  final Catalog catalog;
  if (fromKept != null) {
    catalog = fromKept;
  } else {
    // The YAML is the truth: the files left unread are read now, and one
    // that cannot be read is left out, as it would have been.
    if (disk != null && unread.isNotEmpty) {
      take(disk.readPaths(unread.toList(), failed));
      unread.clear();
      paths = present();
      shas.removeWhere((path, _) => !texts.containsKey(path));
    }
    scope = YamlTreeScope(const <String, Object?>{});
    used = const <String, Object?>{};
    catalog = scope.run(
      () =>
          parse(<String, String>{for (final path in paths) path: texts[path]!}),
    );
  }
  SnapshotParse found(String? snapshot) => SnapshotParse(
    catalog,
    snapshot,
    hashed,
    used.length,
    shas,
    files: paths.length,
    filesRead: filesRead,
    bytesRead: bytesRead,
  );
  try {
    final brokenPaths = <String>{for (final b in catalog.broken) b.path};
    final next = <String, SnapshotFile>{};
    for (final path in paths) {
      if (brokenPaths.contains(path)) continue;
      final sha = shas[path];
      if (sha == null) continue;
      final Object? tree;
      if (used.containsKey(path)) {
        tree = used[path];
      } else {
        final text = texts[path];
        if (text == null) continue;
        final node = scope.parsed[withoutBom(text)] ?? scope.parsed[text];
        if (node == null) continue;
        tree = treeToJson(plainTree(node));
      }
      next[path] = SnapshotFile(sha: sha, tree: tree);
    }
    final snap = CatalogSnapshot(app: app, files: next);
    if (!forceWrite && !damaged && stored != null && stored.sameFilesAs(snap)) {
      return found(null);
    }
    return found(snap.encode());
  } on Object {
    return found(null);
  }
}

/// Runs a [CatalogJob] somewhere.
typedef CatalogJobRunner = Future<CatalogOutcome> Function(CatalogJob job);

/// [runCatalogJob] in place, on the calling isolate.
Future<CatalogOutcome> runJobInPlace(CatalogJob job) async =>
    runCatalogJob(job);

/// [runCatalogJob] on an isolate of its own, as [parseInIsolate] parses:
/// reading the snapshot's JSON is off the UI isolate too. In place where an
/// isolate cannot run.
Future<CatalogOutcome> runJobInIsolate(
  CatalogJob job, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await _runOnIsolate(job);
  } catch (e, stack) {
    tellFallback(
      onFallback,
      'Reading the decks on an isolate failed',
      e,
      stack,
    );
    return runCatalogJob(job);
  }
}

/// The snapshot a [DeckCatalog] keeps and reads (#875, ADR-0048).
class CatalogSnapshots {
  CatalogSnapshots({
    required this.store,
    required this.app,
    this.knownShas,
    this.runner = runJobInPlace,
  });

  final SnapshotStore store;

  /// The app's version (`AppInfo.version`).
  final String app;

  /// The SHA-256 of each file the phone already knows by path, such as the
  /// downloads' manifest. Files it lacks are hashed here.
  final Future<Map<String, String>> Function()? knownShas;

  final CatalogJobRunner runner;
}

/// Lists and parses every deck file in a [DeckSource].
///
/// A stand-in for the deck repository (#4). It reads the files that live
/// beside the decks but are not decks: facts (#48), number rules (#54), the
/// theme path (#52) and each course's path (#117). It expands grammar decks
/// into cards (#2), and turns a file that fails to parse into a [BrokenDeck]
/// rather than an exception.
class DeckCatalog {
  DeckCatalog(
    this.source, {
    this.added,
    this.parser = parseInPlace,
    this.snapshots,
    this.privateStore,
    this.log,
    this.marks,
    this.mode = CatalogMode.whole,
    this.languageSnapshots,
    this.summaries,
    this.languageRunner = runLanguageJobInPlace,
    this.languageVerifier = verifyInPlace,
  });

  final DeckSource source;

  /// Whether the catalog is read as one unit of every language, as it always
  /// was, or one language at a time (ADR-0062). Whole unless told: the phone
  /// app passes `catalogModeFor(setting)`, which holds [kLazyCatalogDefault],
  /// and the tests, the gallery and the web build read whole.
  final CatalogMode mode;

  /// Where each language's snapshot is kept, in lazy mode.
  final LanguageSnapshots? languageSnapshots;

  /// Where the language summaries are kept, in lazy mode.
  final SummaryBook? summaries;

  /// How a language's job runs in lazy mode: in place by default, on an
  /// isolate in the app.
  final LanguageJobRunner languageRunner;

  /// How the caches are checked in lazy mode: in place by default, on an
  /// isolate in the app.
  final CacheVerifier languageVerifier;

  /// The catalog as one unit per language (ADR-0062), whatever [mode] is.
  /// In lazy mode [load] is this set's composed catalog.
  late final CatalogSet catalogSet = CatalogSet(
    source: source,
    added: added,
    privateStore: privateStore,
    log: log,
    marks: marks,
    snapshots: languageSnapshots,
    summaries: summaries,
    app: languageSnapshots?.app ?? '',
    runner: languageRunner,
    verifier: languageVerifier,
  );

  /// Start-up timing marks (#1699), or null (tests).
  final StartupMarks? marks;

  /// Where decks a learner adds are kept (#22), or null where none can be.
  final DeckStore? added;

  /// Where the private language packages are kept (#1017), or null where
  /// none can be. Only its active packages are read.
  final PrivateStore? privateStore;

  /// Where a private file that cannot be read is told, if anywhere.
  final AppLog? log;

  /// How the files are parsed: in place by default, which is what tests and
  /// the web build want; the app passes [parseInIsolate], so that reading
  /// every deck's YAML never holds up the first frames (#875).
  final CatalogParser parser;

  /// Where the YAML trees of the files are kept between launches, so that
  /// only a changed file's YAML is read again (#875), or null to read it all
  /// every time, as the web build does. Then [parser] is not used.
  final CatalogSnapshots? snapshots;

  Future<Catalog>? _loading;

  /// Loads the catalog, once. Later calls return the same result, so several
  /// states in the gallery can share one catalog without parsing it again.
  Future<Catalog> load() => _loading ??= _load();

  /// Forgets the loaded catalog, so the next [load] reads the source again.
  void invalidate() {
    _loading = null;
    if (mode == CatalogMode.lazy) catalogSet.invalidate();
  }

  /// Hears that the files of [language] changed (null: shared ones), so that
  /// in lazy mode its unit and summary are made again. Whole mode reads
  /// everything again through [invalidate] and has nothing to do here.
  Future<void> languageChanged(String? language) async {
    if (mode != CatalogMode.lazy) return;
    try {
      await catalogSet.languageChanged(language);
    } on Object catch (e, stack) {
      log?.warning(describeError('Reading a language again failed', e, stack));
    }
  }

  /// Whether the files of the last read included a private package's, whose
  /// creators and recommendations merge with the shared ones.
  bool _readPrivate = false;

  static const Set<String?> _patchable = <String?>{
    'creators',
    'recommendations',
    'sections',
  };

  /// Makes [catalog] what [load] returns, without reading the source again.
  void replaceLoaded(Catalog catalog) {
    if (mode == CatalogMode.lazy) return;
    _loading = Future<Catalog>.value(catalog);
  }

  /// [current] with the deck-owned files [changed] (path to text: the
  /// creators, the recommendations and the sections) read again, and nothing
  /// else (#1699): the small files are parsed, the decks are not, so that a
  /// bot's daily change to a creators file never costs a second full load.
  /// Null when a patch cannot be made as the full load would make it: a
  /// file of another kind (the themes order the decks), a private package
  /// read (its data merges with these), or a file that does not parse. The
  /// caller then loads in full.
  Catalog? patchShared(Catalog current, Map<String, String> changed) {
    try {
      if (mode == CatalogMode.lazy || _readPrivate || changed.isEmpty) {
        return null;
      }
      for (final path in changed.keys) {
        final kind = sharedKindOf(path);
        if (!_patchable.contains(kind)) return null;
      }
      final mini = parseAll(changed);
      if (mini.broken.isNotEmpty) return null;
      final creators = Map<String, CreatorsFile>.of(current.creators);
      final recommendations = Map<String, RecommendationsFile>.of(
        current.recommendations,
      );
      var sections = current.sections;
      final sources = <String>{};
      for (final path in changed.keys) {
        final name = path.split('/').last;
        sources.add('$name: ');
        final code = name.endsWith('.yaml')
            ? name.substring(0, name.length - '.yaml'.length)
            : name;
        switch (sharedKindOf(path)) {
          case 'creators':
            creators.remove(code);
          case 'recommendations':
            recommendations.remove(code);
          case 'sections':
            sections = mini.sections;
        }
      }
      creators.addAll(mini.creators);
      recommendations.addAll(mini.recommendations);
      return current._withShared(
        sections: sections,
        creators: creators,
        recommendations: recommendations,
        dataProblems: <String>[
          for (final problem in current.dataProblems)
            if (!sources.any(problem.startsWith)) problem,
          ...mini.dataProblems,
        ],
        broken: current.broken,
      );
    } on Object catch (e, stack) {
      log?.warning(describeError('Patching the shared files failed', e, stack));
      return null;
    }
  }

  Future<Catalog> _load() async {
    if (mode == CatalogMode.lazy) return catalogSet.loadAll();
    final files = <String, String>{};
    // With a snapshot the job reads the deck files on its own isolate, so
    // that their text never passes through the UI isolate (ADR-0062).
    final snapshots = this.snapshots;
    final defer = snapshots != null;
    final disk = <String, String>{};
    final readWatch = Stopwatch()..start();
    final paths = await source.list();
    marks?.record(
      'catalog: list',
      readWatch.elapsedMilliseconds,
      extra: <String, Object?>{'files': paths.length},
    );
    for (final path in paths) {
      final at = defer ? locateOn(source, path) : null;
      if (at != null) {
        disk[path] = at;
      } else {
        files[path] = await source.read(path);
      }
    }
    final added = this.added;
    if (added != null) {
      for (final path in await added.list()) {
        try {
          final at = defer ? locateOn(added, path) : null;
          if (at != null) {
            disk[path] = at;
          } else {
            files[path] = await added.read(path);
          }
        } on Object catch (e, stack) {
          // One that cannot be read is left out, and told: the rest of the
          // catalog still loads.
          log?.error(describeError('Added deck $path', e, stack));
        }
      }
    }
    final privateStore = this.privateStore;
    if (privateStore != null) {
      try {
        for (final path in await privateStore.list()) {
          try {
            final at = defer ? locateOn(privateStore, path) : null;
            if (at != null) {
              disk[path] = at;
            } else {
              files[path] = await privateStore.read(path);
            }
          } on Object catch (e, stack) {
            // A file that cannot be read is left out, and told: the rest of
            // the catalog still loads.
            log?.error(describeError('A private deck file', e, stack));
          }
        }
      } on Object catch (e, stack) {
        log?.error(describeError('The private decks', e, stack));
      }
    }
    _readPrivate =
        files.keys.any((path) => path.startsWith(privateDeckPrefix)) ||
        disk.keys.any((path) => path.startsWith(privateDeckPrefix));
    var bytes = 0;
    for (final text in files.values) {
      bytes += text.length;
    }
    marks?.record(
      'catalog: read files',
      readWatch.elapsedMilliseconds,
      extra: <String, Object?>{
        'count': files.length + disk.length,
        'bytes': bytes,
        'disk': disk.length,
      },
    );
    if (snapshots == null) return parser(files);
    try {
      return await _fromSnapshot(snapshots, files, disk);
    } on Object catch (e, stack) {
      // Whatever went wrong with the snapshot, the YAML is the truth.
      log?.warning(
        describeError(
          'The catalog snapshot failed; parsing the files in place',
          e,
          stack,
        ),
      );
      final rest = await _readDisk(disk);
      return parser(<String, String>{...files, ...rest});
    }
  }

  /// The files at [disk] (catalog path to place on disk) read on this
  /// isolate: only for the fallback after the snapshot's job failed.
  Future<Map<String, String>> _readDisk(Map<String, String> disk) async {
    final texts = <String, String>{};
    for (final path in disk.keys) {
      try {
        texts[path] = await _sourceOf(path).read(path);
      } on Object catch (e, stack) {
        log?.warning(describeError('Deck file $path', e, stack));
      }
    }
    return texts;
  }

  DeckSource _sourceOf(String path) {
    final addedStore = added;
    if (path.startsWith(addedDeckPrefix) && addedStore != null) {
      return addedStore;
    }
    final privates = privateStore;
    if (path.startsWith(privateDeckPrefix) && privates != null) return privates;
    return source;
  }

  Future<Catalog> _fromSnapshot(
    CatalogSnapshots snapshots,
    Map<String, String> files,
    Map<String, String> disk,
  ) async {
    String? stored;
    final storeWatch = Stopwatch()..start();
    try {
      stored = await snapshots.store.read();
    } on Object {
      stored = null;
    }
    marks?.record(
      'catalog: snapshot read',
      storeWatch.elapsedMilliseconds,
      extra: <String, Object?>{'bytes': stored?.length ?? 0},
    );
    var known = const <String, String>{};
    try {
      known = await snapshots.knownShas?.call() ?? known;
    } on Object {
      known = const <String, String>{};
    }
    final jobWatch = Stopwatch()..start();
    final outcome = await snapshots.runner(
      CatalogJob(
        files: files,
        disk: disk.isEmpty ? null : DiskDeckFiles(disk),
        shas: known,
        snapshot: stored,
        app: snapshots.app,
      ),
    );
    marks?.record(
      'catalog: isolate round trip',
      jobWatch.elapsedMilliseconds,
      isolate: 'worker',
      extra: <String, Object?>{
        'read': outcome.filesRead,
        'bytes': outcome.bytesRead,
        'hashed': outcome.hashed,
        'reused': outcome.reused,
      },
    );
    for (final path in outcome.unreadable) {
      log?.warning('Deck file $path could not be read');
    }
    final text = outcome.snapshot;
    if (text != null) {
      // Not waited for: the first screens do not need it written.
      final writeWatch = Stopwatch()..start();
      unawaited(
        snapshots.store
            .write(text)
            .then<void>(
              (_) => marks?.record(
                'catalog: snapshot write',
                writeWatch.elapsedMilliseconds,
                extra: <String, Object?>{'bytes': text.length},
              ),
              onError: (Object _) {},
            ),
      );
    }
    return outcome.catalog;
  }

  /// Parses the files of one language unit (ADR-0062): [files] are that
  /// language's together with the shared theme list and sections. As
  /// [parseAll], and a deck in the folder of one language that teaches
  /// another is told as broken, not shown. Pure: no source, no IO.
  static Catalog parseLanguage(String code, Map<String, String> files) {
    final parsed = parseAll(files);
    final misfiled = <String>{};
    final told = <BrokenDeck>[];
    for (final entry in <DeckEntry>[...parsed.decks, ...parsed.hidden]) {
      final folder = languageFolderOf(entry.path);
      if (folder == null || folder == entry.language.code) continue;
      misfiled.add(entry.path);
      told.add(
        BrokenDeck(
          path: entry.path,
          error: DeckParseException(
            'filed under $folder but teaches ${entry.language.code}',
            source: entry.fileName,
          ),
        ),
      );
    }
    return misfiled.isEmpty ? parsed : parsed._without(misfiled, told);
  }

  /// Parses [files], keyed by path, into a catalog. Pure: no source, no IO.
  /// A deck whose path starts with [addedDeckPrefix] was added by the
  /// learner, not bundled.
  static Catalog parseAll(Map<String, String> files) {
    final decks = <DeckEntry>[];
    final broken = <BrokenDeck>[];
    var themes = const <DeckTheme>[];
    var sections = DeckSections.empty;
    final facts = <String, FactsFile>{};
    final situations = <String, SituationsFile>{};
    final topics = <String, TopicsFile>{};
    final creators = <String, CreatorsFile>{};
    final recommendations = <String, RecommendationsFile>{};
    final dataProblems = <String>[];
    final numberRules = <String, NumberRules>{};
    final languagePaths = <String, LanguagePath>{};
    // A private package's path (#1017), by language: it replaces the built-in
    // path of that language while the package is read, and nothing else.
    final privatePaths = <String, LanguagePath>{};
    final sounds = <String, SoundContrasts>{};
    final romanisations = <String, Romanisation>{};
    final scriptGuides = <String, ScriptGuide>{};
    final soundLayers = <String, SoundContrasts>{};
    final scriptGuideLayers = <String, ScriptGuide>{};
    final firstPath = <String, String>{};
    // Added decks after the bundled ones: a bundled deck keeps its id, and
    // the card a ref finds, when an added deck has them too.
    bool isAdded(String path) => path.startsWith(addedDeckPrefix);
    // Private packages (#1017) come after the bundled decks and before the
    // single files a learner added.
    int rank(String path) => isAdded(path)
        ? 2
        : path.startsWith(privateDeckPrefix)
        ? 1
        : 0;
    final paths = files.keys.toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : a.compareTo(b);
      });
    final headers = <String, ({String? kind, String? part, String? core})>{
      for (final path in paths) path: _headerOf(files[path]!),
    };
    // A file a learner added is single-file (DECK-FORMAT.md, Adding your own
    // deck): DeckParser.parse refuses a core or a layer among them.
    bool isLayer(String path) =>
        !isAdded(path) && headers[path]!.kind == 'layer';
    // A script guide or sounds file split into a core and layers (#498).
    bool isGuide(String path) =>
        !isAdded(path) && _guideKinds.contains(headers[path]!.kind);
    bool isGuideLayer(String path) =>
        isLayer(path) && isGuideCoreId(headers[path]!.core);
    bool isCore(String path) =>
        !isAdded(path) &&
        !isLayer(path) &&
        !isGuide(path) &&
        headers[path]!.part == 'core';
    // Cores first, so that a layer finds its core wherever the two sort
    // (DECK-FORMAT.md, Core and layer files). A core is not shown: each of its
    // layers is, merged with it.
    final cores = <String, DeckCore>{};
    final brokenCores = <String>{};
    for (final path in paths.where(isCore)) {
      try {
        final core = DeckParser.parseCore(
          files[path]!,
          source: path.split('/').last,
        );
        _requirePrivateIds(path, core.id, const <Card>[]);
        cores[path] = core;
      } on DeckParseException catch (e) {
        broken.add(BrokenDeck(path: path, error: e));
        brokenCores.add(path);
      }
    }
    final guideCores = <String, Object>{};
    for (final path in paths.where(
      (p) => isGuide(p) && headers[p]!.part == 'core',
    )) {
      final source = path.split('/').last;
      try {
        guideCores[path] = headers[path]!.kind == 'script'
            ? parseScriptGuideCore(files[path]!, source: source)
            : parseSoundsCore(files[path]!, source: source);
      } on DeckParseException catch (e) {
        broken.add(BrokenDeck(path: path, error: e));
        brokenCores.add(path);
      }
    }
    // Which native language's guide a language shows where the language
    // explaining the course has none: English where there is one, as every
    // guide was English before the split (#498).
    final guideNative = <String, String>{};
    for (final path in paths) {
      final text = files[path]!;
      final kind = headers[path]!.kind;
      if (isCore(path)) continue;
      if (isGuide(path) && headers[path]!.part == 'core') continue;
      if (isGuideLayer(path)) {
        try {
          final source = path.split('/').last;
          final layer = parseGuideLayer(text, source: source);
          final folders = path.split('/')..removeLast();
          final above = folders.isEmpty
              ? ''
              : (folders..removeLast()).join('/');
          final corePath =
              '${above.isEmpty ? '' : '$above/'}${layer.core}.yaml';
          final core = guideCores[corePath];
          if (core == null) {
            throw DeckParseException(
              brokenCores.contains(corePath)
                  ? 'its core, ${layer.core}.yaml, could not be read'
                  : 'no core file ${layer.core}.yaml with part: "core" in '
                        "${above.isEmpty ? '.' : above}; a layer's core is in "
                        'the folder above it',
              source: source,
            );
          }
          final (String language, Object merged) = switch (core) {
            ScriptGuide() => (
              core.language,
              mergeScriptGuide(core, layer, source: source),
            ),
            SoundContrasts() => (
              core.language,
              mergeSounds(core, layer, source: source),
            ),
            _ => throw StateError('not a guide core'),
          };
          _requirePrivateLanguage(path, language);
          // A private file never replaces a built-in guide of the same
          // language: it only fills a place nothing else holds.
          final private = path.startsWith('private/');
          switch (merged) {
            case ScriptGuide():
              final at = '${layer.native}:${merged.key}';
              if (!private || !scriptGuideLayers.containsKey(at)) {
                scriptGuideLayers[at] = merged;
              }
            case SoundContrasts():
              final at = '${layer.native}:$language';
              if (!private || !soundLayers.containsKey(at)) {
                soundLayers[at] = merged;
              }
          }
          final key = '${layer.core}:$language';
          final earlier = guideNative[key];
          if (earlier == null || earlier != 'en' && layer.native == 'en') {
            guideNative[key] = layer.native;
            switch (merged) {
              case ScriptGuide():
                if (private) {
                  scriptGuides.putIfAbsent(merged.key, () => merged);
                } else {
                  scriptGuides[merged.key] = merged;
                }
              case SoundContrasts():
                if (private) {
                  sounds.putIfAbsent(language, () => merged);
                } else {
                  sounds[language] = merged;
                }
            }
          }
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'facts') {
        try {
          final file = parseFacts(text, source: path.split('/').last);
          _requirePrivateLanguage(path, file.languageCode);
          facts.putIfAbsent(file.languageCode, () => file);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      // The sentence bank and a course's answers to it hold no deck: the
      // cloze reads them from the downloaded files (Plan-Sentence-Building).
      if (kind == 'sentence-bank' || kind == 'sentence-answers') continue;
      if (kind == 'situations') {
        try {
          final file = parseSituations(text, source: path.split('/').last);
          _requirePrivateLanguage(path, file.languageCode);
          situations.putIfAbsent(file.languageCode, () => file);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'numbers') {
        try {
          final rules = parseNumberRules(text, source: path.split('/').last);
          _requirePrivateLanguage(path, rules.language.code);
          numberRules.putIfAbsent(rules.language.code, () => rules);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'path') {
        // One path per language learnt (ADR-0036): a second is broken.
        try {
          final source = path.split('/').last;
          final languagePath = parseLanguagePath(text, source: source);
          _requirePrivateLanguage(path, languagePath.language);
          // A private path is kept apart: where the language has a built-in
          // path, the private one replaces it (below); two private paths of
          // one package, or two built-in ones, are still a mistake.
          final into = path.startsWith(privateDeckPrefix)
              ? privatePaths
              : languagePaths;
          final earlier = into[languagePath.language];
          if (earlier != null) {
            throw DeckParseException(
              '${languagePath.language} already has a path, ${earlier.id}; '
              'a language has one',
              source: source,
            );
          }
          into[languagePath.language] = languagePath;
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'romanisation') {
        try {
          final file = parseRomanisation(text, source: path.split('/').last);
          _requirePrivateLanguage(path, file.language);
          romanisations.putIfAbsent(file.language, () => file);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'sounds') {
        try {
          final file = parseSounds(text, source: path.split('/').last);
          _requirePrivateLanguage(path, file.language);
          sounds.putIfAbsent(file.language, () => file);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'script') {
        try {
          final guide = parseScriptGuide(text, source: path.split('/').last);
          _requirePrivateLanguage(path, guide.language);
          scriptGuides.putIfAbsent(guide.key, () => guide);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'themes') {
        try {
          if (path.startsWith(privateDeckPrefix)) {
            // The theme list is the app's own; a package cannot replace it.
            throw DeckParseException(
              'a private package cannot have its own themes yet',
              source: path.split('/').last,
            );
          }
          themes = parseThemes(text, source: path.split('/').last);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      // The topics, creators and recommendations files hold no deck (D5, D6,
      // D13). A file that cannot be read at all is shown as broken; an entry
      // that cannot costs itself and is named for the log.
      if (kind == 'topics') {
        try {
          final source = path.split('/').last;
          var file = parseTopics(text, source: source);
          _requirePrivateLanguage(path, file.languageCode);
          final code = _privateCode(path);
          if (code != null) {
            // A package's topics sit beside the built-in ones, in its own
            // id namespace (D14, T27).
            file = TopicsFile(
              languageCode: file.languageCode,
              topics: _privateOnly(
                source,
                code,
                file.topics,
                (t) => t.id,
                dataProblems,
              ),
              problems: file.problems,
            );
            final earlier = topics[file.languageCode];
            if (earlier != null) {
              file = TopicsFile(
                languageCode: file.languageCode,
                topics: <Topic>[...earlier.topics, ...file.topics],
                problems: <String>[...earlier.problems, ...file.problems],
              );
              topics[file.languageCode] = file;
            }
          }
          topics.putIfAbsent(file.languageCode, () => file);
          dataProblems.addAll(<String>[
            for (final p in file.problems) '$source: $p',
          ]);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'creators') {
        try {
          final source = path.split('/').last;
          var file = parseCreators(text, source: source);
          _requirePrivateLanguage(path, file.languageCode);
          final code = _privateCode(path);
          if (code != null) {
            final earlier = creators[file.languageCode];
            final own = _privateOnly(
              source,
              code,
              file.creators,
              (c) => c.id,
              dataProblems,
            );
            file = CreatorsFile(
              languageCode: file.languageCode,
              eras: <CreatorEra>[
                ...?earlier?.eras,
                for (final era in file.eras)
                  if (earlier?.eraById(era.id) == null) era,
              ],
              creators: <Creator>[...?earlier?.creators, ...own],
              problems: <String>[...?earlier?.problems, ...file.problems],
            );
            creators[file.languageCode] = file;
          }
          creators.putIfAbsent(file.languageCode, () => file);
          dataProblems.addAll(<String>[
            for (final p in file.problems) '$source: $p',
          ]);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'recommendations') {
        try {
          final source = path.split('/').last;
          var file = parseRecommendations(text, source: source);
          _requirePrivateLanguage(path, file.languageCode);
          final code = _privateCode(path);
          if (code != null) {
            final earlier = recommendations[file.languageCode];
            file = RecommendationsFile(
              languageCode: file.languageCode,
              recommendations: <Recommendation>[
                ...?earlier?.recommendations,
                ..._privateOnly(
                  source,
                  code,
                  file.recommendations,
                  (r) => r.id,
                  dataProblems,
                ),
              ],
              problems: <String>[...?earlier?.problems, ...file.problems],
            );
            recommendations[file.languageCode] = file;
          }
          recommendations.putIfAbsent(file.languageCode, () => file);
          dataProblems.addAll(<String>[
            for (final p in file.problems) '$source: $p',
          ]);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      if (kind == 'sections') {
        try {
          if (path.startsWith(privateDeckPrefix)) {
            // The genres, professions and search kinds are the app's own;
            // a package uses them and cannot replace them (D14).
            throw DeckParseException(
              'a private package cannot have its own sections',
              source: path.split('/').last,
            );
          }
          sections = parseSections(text, source: path.split('/').last);
        } on DeckParseException catch (e) {
          broken.add(BrokenDeck(path: path, error: e));
        }
        continue;
      }
      Deck deck;
      try {
        deck = isLayer(path)
            ? _merged(path, text, files, cores, brokenCores)
            : DeckParser.parse(text, source: path.split('/').last);
        _requirePrivateIds(path, deck.id, deck.cards);
      } on DeckParseException catch (e) {
        broken.add(BrokenDeck(path: path, error: e));
        continue;
      }
      final earlier = firstPath[deck.id];
      if (earlier != null) {
        broken.add(
          BrokenDeck(
            path: path,
            error: DeckParseException(
              'deck id "${deck.id}" is already used by $earlier',
              source: path.split('/').last,
            ),
          ),
        );
        continue;
      }
      firstPath[deck.id] = path;
      // A grammar deck becomes cards here (#2), so that nothing after the
      // catalog needs to know which kind of deck a card came from.
      if (deck.kind == DeckKind.grammar) {
        deck = deck.withCards(expandPattern(deck));
      }
      decks.add(
        DeckEntry(
          path: path,
          deck: deck,
          bundled:
              !path.startsWith(addedDeckPrefix) &&
              !path.startsWith(privateDeckPrefix),
          private: path.startsWith(privateDeckPrefix),
        ),
      );
    }
    final everything = _withRules(_withRefs(decks));
    // A hidden deck is kept out of the path and of every list a learner is
    // given (D3): it is in [Catalog.hidden] when it is on the phone.
    final resolved = <DeckEntry>[
      for (final entry in everything)
        if (!entry.deck.hidden) entry,
    ];
    final added = <DeckEntry>[
      for (final entry in everything)
        if (entry.deck.hidden) entry,
    ];
    // A private path replaces the built-in path of its language, and is
    // marked as privately modified when the language is one the app teaches
    // (its code is not a free private-use code).
    for (final MapEntry(key: language, value: path) in privatePaths.entries) {
      languagePaths[language] = isPrivateCode(language)
          ? path
          : path.asPrivatelyModified();
    }
    final placed = _placed(_coursePaths(languagePaths, resolved), resolved);
    final scriptFeatures = <String, Set<String>>{};
    for (final guide in <Object>[
      ...guideCores.values,
      ...scriptGuides.values,
    ]) {
      if (guide is! ScriptGuide) continue;
      (scriptFeatures[guide.language] ??= <String>{}).addAll(<String>[
        for (final feature in guide.features) feature.id,
      ]);
    }
    return Catalog(
      decks: _inTeachingOrder(resolved, themes, placed),
      hidden: added,
      broken: broken,
      themes: themes,
      sections: sections,
      facts: facts,
      situations: situations,
      topics: topics,
      creators: creators,
      recommendations: recommendations,
      dataProblems: dataProblems,
      scriptFeatures: scriptFeatures,
      numberRules: numberRules,
      paths: placed,
      languagePaths: languagePaths,
      sounds: sounds,
      romanisations: romanisations,
      scriptGuides: scriptGuides,
      soundLayers: soundLayers,
      scriptGuideLayers: scriptGuideLayers,
    );
  }

  /// The language code of the private package [path] is in, or null when
  /// [path] is not under [privateDeckPrefix]. Throws when the package folder
  /// is not named `fnpd-<code>`.
  static String? _privateCode(String path) {
    if (!path.startsWith(privateDeckPrefix)) return null;
    final folder = path.substring(privateDeckPrefix.length).split('/').first;
    final code = packageCode('$folder-x');
    if (code == null || folder != packageIdFor(code)) {
      throw DeckParseException(
        'a private package folder is named fnpd- and the language code, such '
        'as fnpd-qaa, got "$folder"',
        source: path.split('/').last,
      );
    }
    return code;
  }

  /// Refuses a file of a private package that is about another language than
  /// the package's, so that a package never takes over a built-in course's
  /// path, facts or sounds.
  static void _requirePrivateLanguage(String path, String language) {
    final code = _privateCode(path);
    if (code != null && language != code) {
      throw DeckParseException(
        'this file is about $language, but its package is for $code',
        source: path.split('/').last,
      );
    }
  }

  /// The [items] of a private package's data file whose id starts with the
  /// package's `fnpd-<code>-`; each other is left out and told in [problems],
  /// so that a package's topic, creator or recommendation never reaches a
  /// built-in id (D14, T27).
  static List<T> _privateOnly<T>(
    String source,
    String code,
    Iterable<T> items,
    String Function(T) idOf,
    List<String> problems,
  ) {
    final kept = <T>[];
    for (final item in items) {
      try {
        final id = idOf(item);
        if (hasPrivatePrefix(id, code)) {
          kept.add(item);
        } else {
          problems.add(
            '$source: "$id" must start with ${packageIdFor(code)}-, left out',
          );
        }
      } on Object catch (e) {
        // parseAll is pure and may run in an isolate: the problem is told in
        // the catalog's data problems, which the app logs.
        problems.add('$source: an entry could not be checked ($e)');
      }
    }
    return kept;
  }

  /// Refuses a deck of a private package (a file under [privateDeckPrefix])
  /// whose id, or one of whose own cards' ids, does not start with the
  /// package's `fnpd-<code>-` (#1017), so that a private file can never
  /// reach a built-in id. A file elsewhere is not checked.
  static void _requirePrivateIds(
    String path,
    String deckId,
    Iterable<Card> cards,
  ) {
    final code = _privateCode(path);
    if (code == null) return;
    final source = path.split('/').last;
    if (!hasPrivatePrefix(deckId, code)) {
      throw DeckParseException(
        'deck id "$deckId" must start with ${packageIdFor(code)}-: every id '
        'of a private package does',
        source: source,
      );
    }
    for (final card in cards) {
      if (!hasPrivatePrefix(card.id, code)) {
        throw DeckParseException(
          'card id "${card.id}" must start with ${packageIdFor(code)}-: every '
          'id of a private package does',
          source: source,
        );
      }
    }
  }

  /// The layer at [path], whose text is [text], merged with its core: the
  /// file `<core>.yaml` in the folder above the layer's (DECK-FORMAT.md, Core
  /// and layer files).
  static Deck _merged(
    String path,
    String text,
    Map<String, String> files,
    Map<String, DeckCore> cores,
    Set<String> brokenCores,
  ) {
    final source = path.split('/').last;
    final layer = DeckParser.parseLayer(text, source: source);
    final folders = path.split('/')..removeLast();
    final above = folders.isEmpty ? '' : (folders..removeLast()).join('/');
    final corePath = '${above.isEmpty ? '' : '$above/'}${layer.core}.yaml';
    final core = cores[corePath];
    if (core != null) return mergeLayer(core, layer, source: source);
    throw DeckParseException(
      brokenCores.contains(corePath)
          ? 'its core, ${layer.core}.yaml, could not be read'
          : files.containsKey(corePath)
          ? '${layer.core}.yaml is not a core: it has no part: "core"'
          : "no core file ${layer.core}.yaml in ${above.isEmpty ? '.' : above}; "
                "a layer's core is in the folder above it",
      source: source,
    );
  }

  /// [decks] with each rules deck's table expanded into its cells (spec
  /// 4.6), once refs are resolved: a row's word is its card as a vocab deck
  /// of the same native language teaches it, and a row with none is left
  /// out.
  static List<DeckEntry> _withRules(List<DeckEntry> decks) {
    if (!decks.any((e) => e.deck.kind == DeckKind.rules)) return decks;
    final taught = <String, Map<String, Card>>{};
    for (final entry in decks) {
      if (entry.deck.kind != DeckKind.vocab) continue;
      final words = taught[entry.deck.native.code] ??= <String, Card>{};
      for (final card in entry.deck.cards) {
        words.putIfAbsent(card.id, () => card);
      }
    }
    return <DeckEntry>[
      for (final entry in decks)
        if (entry.deck.kind != DeckKind.rules)
          entry
        else
          DeckEntry(
            path: entry.path,
            deck: entry.deck.withCards(
              expandRules(
                entry.deck,
                wordOf: (id) => taught[entry.deck.native.code]?[id],
              ),
            ),
            bundled: entry.bundled,
            private: entry.private,
          ),
    ];
  }

  /// Each course's path, by `CoursePath.course`: its language's path as a
  /// learner from the course's native language is taught it, for every
  /// course that has a deck. A core id becomes the course's deck where the
  /// catalog holds it, merged or single-file, bundled or added.
  static Map<String, CoursePath> _coursePaths(
    Map<String, LanguagePath> paths,
    List<DeckEntry> decks,
  ) {
    final ids = <String>{for (final e in decks) e.id};
    final courses = <String, (String, String)>{
      for (final e in decks)
        '${e.language.code}/${e.deck.native.code}': (
          e.language.code,
          e.deck.native.code,
        ),
    };
    return <String, CoursePath>{
      for (final MapEntry(key: course, value: (language, native))
          in courses.entries)
        if (paths[language] case final path?)
          course: path.forNative(native, exists: ids.contains),
    };
  }

  /// Each course's path with the course's decks it does not list put where
  /// its wildcards say (`CoursePath.placing`): an added deck at the bottom
  /// of its theme's unit, or at the end.
  static Map<String, CoursePath> _placed(
    Map<String, CoursePath> paths,
    List<DeckEntry> decks,
  ) {
    final themeOf = <String, String?>{
      for (final e in decks) e.id: e.deck.theme,
    };
    return <String, CoursePath>{
      for (final MapEntry(key: course, value: path) in paths.entries)
        course: path.placing(<({String id, String? theme})>[
          for (final e in decks)
            // A deck with a genre is not a path deck (D7): the wildcard does
            // not take it, and a path places it only by naming it.
            if ('${e.language.code}/${e.deck.native.code}' == course &&
                path.unitOf(e.id) == null &&
                e.deck.genre == null)
              (id: e.id, theme: e.deck.theme),
        ], (id) => themeOf[id]),
    };
  }

  /// [decks] with each ref folded into its deck's cards, in its place
  /// (ADR-0018): the card as its own deck writes it, with what the ref
  /// gives. A ref to a card no deck writes, or from a deck taught from
  /// another language that gives no native, is left out; the validator
  /// refuses both.
  static List<DeckEntry> _withRefs(List<DeckEntry> decks) {
    final written = cardsWrittenIn(<Deck>[for (final e in decks) e.deck]);
    return <DeckEntry>[
      for (final entry in decks)
        if (entry.deck.refs.isEmpty)
          entry
        else
          DeckEntry(
            path: entry.path,
            deck: entry.deck.withCards(_resolved(entry.deck, written)),
            bundled: entry.bundled,
            private: entry.private,
          ),
    ];
  }

  static List<Card> _resolved(
    Deck deck,
    Map<String, Map<String, Card>> written,
  ) {
    final refAt = <int, CardRef>{
      for (final ref in deck.refs) ref.position: ref,
    };
    final cards = <Card>[];
    var next = 0;
    for (var i = 0; i < deck.cards.length + deck.refs.length; i++) {
      final ref = refAt[i];
      if (ref == null) {
        cards.add(deck.cards[next++]);
        continue;
      }
      if (resolveCardRef(ref, deck, written) case final listed?) {
        cards.add(listed);
      }
    }
    return List<Card>.unmodifiable(cards);
  }

  /// [decks] with each course's put in teaching order, in the places that
  /// course's decks held, so that courses keep their file order.
  ///
  /// With a path, that is the path's order, and a deck the path leaves out,
  /// which the validator refuses, comes after it. Without one, it is the
  /// theme decks in [themes] order, a theme the list lacks last, and then
  /// the course's other decks, such as grammar, in file order (#80). A
  /// course with neither theme decks nor a path keeps its file order.
  static List<DeckEntry> _inTeachingOrder(
    List<DeckEntry> decks,
    List<DeckTheme> themes,
    Map<String, CoursePath> paths,
  ) {
    final themeRank = <String, int>{
      for (final (i, theme) in themes.indexed) theme.id: i,
    };
    final byCourse = <String, List<int>>{};
    for (final (i, entry) in decks.indexed) {
      final course = '${entry.language.code}/${entry.deck.native.code}';
      (byCourse[course] ??= <int>[]).add(i);
    }
    final ordered = List<DeckEntry>.of(decks);
    for (final MapEntry(key: course, value: slots) in byCourse.entries) {
      final path = paths[course];
      final pathRank = <String, int>{
        if (path != null)
          for (final (i, id) in path.deckIds.indexed) id: i,
      };
      // Decks a path or the theme list does not rank go last, in file order.
      final unranked = pathRank.length + themeRank.length + 1;
      int rankOf(DeckEntry e) => path != null
          ? pathRank[e.id] ?? unranked
          : e.deck.theme == null
          ? unranked
          : themeRank[e.deck.theme] ?? themeRank.length;
      final inOrder = slots.indexed.toList()
        ..sort((a, b) {
          final byRank = rankOf(decks[a.$2]).compareTo(rankOf(decks[b.$2]));
          return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
        });
      for (final (n, (_, from)) in inOrder.indexed) {
        ordered[slots[n]] = decks[from];
      }
    }
    return ordered;
  }

  /// A file's `kind`, such as `facts` or `themes` for the files beside the
  /// decks that are not decks, or null. Decided by the file's `kind`, not
  /// its name. Text that is not a YAML mapping has none; the parser then
  /// reports what is wrong.
  static String? kindOf(String text) => _headerOf(text).kind;

  /// A file's `kind` and `part`, each null when it has none: a layer is
  /// `kind: "layer"`, a core `part: "core"` (DECK-FORMAT.md, Core and layer
  /// files).
  static ({String? kind, String? part, String? core}) _headerOf(String text) {
    try {
      final root = loadYamlTree(withoutBom(text)).value;
      final kind = root is YamlMap ? root['kind'] : null;
      final part = root is YamlMap ? root['part'] : null;
      final core = root is YamlMap ? root['core'] : null;
      return (
        kind: kind is String ? kind : null,
        part: part is String ? part : null,
        core: core is String ? core : null,
      );
    } catch (_) {
      return (kind: null, part: null, core: null);
    }
  }

  /// The kinds of language file that may be split into a core and layers
  /// (#498).
  static const _guideKinds = {'script', 'sounds'};

  /// What is wrong with [text], the file at [path], read on its own as its
  /// `kind` says, or null if nothing is. A downloaded file is checked so
  /// before it replaces one on the phone (ADR-0037). A layer is read without
  /// its core, which the catalog merges it with.
  static String? checkFile(String path, String text) {
    final source = path.split('/').last;
    final header = _headerOf(text);
    final ids = <String>[];
    try {
      switch (header.kind) {
        case 'layer' when isGuideCoreId(header.core):
          parseGuideLayer(text, source: source);
        case 'layer':
          ids.add(DeckParser.parseLayer(text, source: source).id);
        case 'facts':
          parseFacts(text, source: source);
        case 'situations':
          parseSituations(text, source: source);
        case 'numbers':
          parseNumberRules(text, source: source);
        case 'path':
          parseLanguagePath(text, source: source);
        case 'romanisation':
          parseRomanisation(text, source: source);
        case 'sounds':
          header.part == 'core'
              ? parseSoundsCore(text, source: source)
              : parseSounds(text, source: source);
        case 'script':
          header.part == 'core'
              ? parseScriptGuideCore(text, source: source)
              : parseScriptGuide(text, source: source);
        case 'themes':
          parseThemes(text, source: source);
        case 'sections':
          parseSections(text, source: source);
        case 'topics':
          parseTopics(text, source: source);
        case 'creators':
          parseCreators(text, source: source);
        case 'recommendations':
          parseRecommendations(text, source: source);
        case 'sentence-bank':
          parseSentenceBank(text, source: source);
        case 'sentence-answers':
          parseSentenceAnswers(text, source: source);
        default:
          if (header.part == 'core') {
            ids.add(DeckParser.parseCore(text, source: source).id);
          } else {
            final deck = DeckParser.parse(text, source: source);
            ids
              ..add(deck.id)
              ..addAll(deck.cards.map((c) => c.id));
          }
      }
      // Private ids live only in a private package, under private/.
      if (ids.any(isPrivateId)) {
        return '$source: ids starting fnpd- belong to private packages only';
      }
      return null;
    } on DeckParseException catch (e) {
      return e.toString();
    } on Object catch (e) {
      return '$source: $e';
    }
  }

  /// Whether [text] is a facts file (`kind: facts`), which is valid beside
  /// the decks but is read by the facts loader, not `DeckParser`.
  static bool isFactsFile(String text) => kindOf(text) == 'facts';
}

/// Each card of [decks] by its id, as each native language's decks write it: a
/// core card is written once per layer that translates it, and a ref resolves
/// through the one of its own native language when there is one
/// (DECK-FORMAT.md, Core and layer files).
Map<String, Map<String, Card>> cardsWrittenIn(Iterable<Deck> decks) {
  final written = <String, Map<String, Card>>{};
  for (final deck in decks) {
    if (deck.kind != DeckKind.vocab) continue;
    for (final card in deck.cards) {
      (written[card.id] ??= <String, Card>{}).putIfAbsent(
        deck.native.code,
        () => card,
      );
    }
  }
  return written;
}

/// The card [ref] lists in [deck], from [written] ([cardsWrittenIn]), or null
/// when it is left out: no deck writes it, or the ones that do are taught from
/// another language and the ref gives no meaning.
Card? resolveCardRef(
  CardRef ref,
  Deck deck,
  Map<String, Map<String, Card>> written,
) {
  final homes = written[ref.id];
  if (homes == null) return null;
  final own = homes[deck.native.code];
  return ref.resolve(
    own ?? homes.values.first,
    deckId: deck.id,
    sameNative: own != null,
  );
}
