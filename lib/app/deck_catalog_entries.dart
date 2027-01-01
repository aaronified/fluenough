part of 'deck_catalog.dart';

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
