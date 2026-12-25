/// What finding a language and saying why a course is explained as it is read
/// about the learner (wiki/Plan-Language-Selection.md): what is saved, or in
/// setup what is answered so far.
library;

import '../core/data/spoken_languages.dart';
import '../core/languages/language_skills.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'language_skills.dart';

abstract interface class LearnerReading {
  /// The language the app's screens are in.
  String get appLanguageCode;

  /// The languages with lessons.
  Set<String> get learningCodes;

  /// The languages known, in the learner's order.
  List<String> get spokenLanguages;

  /// Which scripts are read, by [SpokenLanguage.readKey].
  Map<String, bool> get scriptsRead;

  /// The levels kept for [code], by skill id, or null.
  Map<String, int>? languageLevelsOf(String code);

  /// How well [code] is read, or null when never asked.
  int? readLevelOf(String code);

  /// The language courses are explained in unless one has its own.
  String get usualExplaining;

  /// What explains [course], of those [offered] that can: what it is shown in
  /// already, else the rule.
  String? explaining(String course, Iterable<String> offered);

  /// Why [course] is explained in [use].
  ExplainWhy whyExplained(String course, String use);

  /// Whether the learner chose [use] for [course] alone.
  bool chose(String course, String use);

  /// The skills of [language] that lessons practise.
  Set<SkillKey> practisedOf(SpokenLanguage language);
}

/// The learner as saved.
class SavedReading implements LearnerReading {
  const SavedReading(this.state);

  final AppState state;

  @override
  String get appLanguageCode => state.appLanguageCode;

  @override
  Set<String> get learningCodes => state.learningCodes;

  @override
  List<String> get spokenLanguages => state.settings.spokenLanguages;

  @override
  Map<String, bool> get scriptsRead => state.settings.scriptsRead;

  @override
  Map<String, int>? languageLevelsOf(String code) =>
      state.settings.languageLevelsOf(code);

  @override
  int? readLevelOf(String code) => state.readLevelOf(code);

  @override
  String get usualExplaining => state.usualExplaining;

  @override
  String? explaining(String course, Iterable<String> offered) =>
      state.settings.courseUse(course) ?? state.explainByRule(course, offered);

  @override
  ExplainWhy whyExplained(String course, String use) =>
      state.whyExplained(course, use);

  @override
  bool chose(String course, String use) =>
      state.settings.courseNative(course) == use;

  @override
  Set<SkillKey> practisedOf(SpokenLanguage language) =>
      state.standingOf(language).practised;
}
