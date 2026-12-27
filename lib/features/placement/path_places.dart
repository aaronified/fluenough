import '../../app/app_state.dart';
import '../../app/placement_plan.dart';
import '../../app/placement_run_setup.dart';
import '../../core/languages/language_skills.dart' show latinScript;
import '../../l10n/app_localizations.dart';
import '../decks/path_model.dart' show unitTitle;

/// One unit of a course's path, as the Decks tab numbers and names it.
typedef PathPlace = ({int number, String? name});

/// Where on the learner's path a level check's result starts (#2421). A
/// result counts the word decks a skill starts after, up to B1; the learner
/// sees units, which also hold decks of letters, sentences and grammar, so
/// the two numbers are not the same.
class PathPlaces {
  const PathPlaces(this._places, {this.letters});

  /// For a result with no course to read: the count itself, with no name.
  static const PathPlaces none = PathPlaces(<PathPlace>[]);

  /// [code]'s course as it is on the phone now; [none] while its decks are
  /// not read.
  factory PathPlaces.of(AppState state, String code, {String? native}) {
    final decks = state.placementDecks(code, native: native);
    if (decks.isEmpty) return none;
    final byDeck = <String, PathPlace>{
      for (final (i, unit) in state.courseUnits(code, native: native).indexed)
        for (final entry in unit)
          entry.id: (number: i + 1, name: unitTitle(state, unit)),
    };
    final words = state.walkDecks(code, native: native);
    final after = words.indexWhere((e) => e.id == decks.last.id) + 1;
    final next = <String>[
      for (final entry in decks) entry.id,
      // Past the last deck asked about: the unit after it, if there is one.
      if (after < words.length) words[after].id,
    ];
    final places = <PathPlace>[];
    for (var known = 0; known <= decks.length; known++) {
      final place =
          (known < next.length ? byDeck[next[known]] : null) ??
          places.lastOrNull;
      if (place == null) return none;
      places.add(place);
    }
    // The first Latin letters still to learn, where the learner is not taken
    // to know them: they have no letter check, so a result that read no words
    // starts there.
    final letters = <PathPlace>[
      for (final script in state.placementScripts(code, native: native))
        if (script.script == latinScript)
          for (final entry in script.decks)
            if (!state.isFinished(entry)) ?byDeck[entry.id],
    ];
    return PathPlaces(
      List<PathPlace>.unmodifiable(places),
      letters: letters.firstOrNull,
    );
  }

  /// The unit of the letters a result starts at when it read no words
  /// ([V3Result.readsWords]); null where no such letters are left.
  final PathPlace? letters;

  /// For each count of word decks known, from 0, the unit the learner starts
  /// at.
  final List<PathPlace> _places;

  bool get isEmpty => _places.isEmpty;

  /// The unit a learner who knows the first [known] word decks starts at.
  PathPlace at(int known) => _places.isEmpty
      ? (number: known, name: null)
      : _places[known.clamp(0, _places.length - 1)];

  /// The counts a start can be moved to, one for each unit in turn: 0, then
  /// the first deck of every later unit. [decks] is how many there are when
  /// there is no course to read.
  List<int> steps(int decks) => _places.isEmpty
      ? <int>[for (var known = 0; known <= decks; known++) known]
      : <int>[
          for (var known = 0; known < _places.length; known++)
            if (known == 0 ||
                _places[known].number != _places[known - 1].number)
              known,
        ];

  /// "unit 14, Food", or "unit 14" when it has no name.
  String text(AppLocalizations l10n, int known) => textOf(l10n, at(known));

  /// [text] for [place].
  static String textOf(AppLocalizations l10n, PathPlace place) =>
      switch (place) {
        (:final number, name: final name?) => l10n.findLevelUnitNamed(
          number,
          name,
        ),
        (:final number, name: null) => l10n.findLevelCompareUnit(number),
      };
}
