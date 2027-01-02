part of 'settings.dart';

/// Where a Find my level run put one skill: the start unit, the unit range
/// it is 80% sure of, and its confidence word (the name of an
/// `AssuranceLabel`).
class PlacementRange {
  const PlacementRange({
    required this.start,
    required this.low,
    required this.high,
    required this.label,
  });

  final int start;
  final int low;
  final int high;
  final String label;

  /// The range [json] holds, or null for anything that is not one.
  static PlacementRange? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = json['start'];
    final low = json['low'];
    final high = json['high'];
    final label = json['label'];
    if (start is! int ||
        low is! int ||
        high is! int ||
        label is! String ||
        !RegExp(r'^[a-zA-Z]+$').hasMatch(label) ||
        start < 0 ||
        low < 0 ||
        high < low) {
      return null;
    }
    return PlacementRange(start: start, low: low, high: high, label: label);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'start': start,
    'low': low,
    'high': high,
    'label': label,
  };

  @override
  bool operator ==(Object other) =>
      other is PlacementRange &&
      other.start == start &&
      other.low == low &&
      other.high == high &&
      other.label == label;

  @override
  int get hashCode => Object.hash(start, low, high, label);
}

/// What the learner's language choices were, held for Undo
/// ([SettingsNotifier.languageChoices]).
class LanguageChoices {
  const LanguageChoices._({
    required this._skills,
    required this._levels,
    required this._stopped,
    required this._autoOff,
    required this._offFor,
    required this._clashes,
    required this._spoken,
    required this._learning,
    required this._learningChosen,
    required this._learnedScripts,
    required this._scriptsRead,
    required this._natives,
    required this._uses,
    required this._explaining,
    required this._appAsked,
  });

  final Map<String, Map<String, String>> _skills;
  final Map<String, Map<String, int>> _levels;
  final Map<String, Set<String>> _stopped;
  final Map<String, Set<String>> _autoOff;
  final Map<Skill, Set<String>> _offFor;
  final Map<String, LevelClash> _clashes;
  final List<String> _spoken;
  final List<String> _learning;
  final bool _learningChosen;
  final Map<String, Set<String>> _learnedScripts;
  final Map<String, bool> _scriptsRead;
  final Map<String, ({String native, Set<String> offered})> _natives;
  final Map<String, _CourseUse> _uses;
  final String _explaining;
  final String _appAsked;
}
