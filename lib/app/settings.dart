import 'dart:convert';
import 'dart:math' show max;

import 'package:flutter/material.dart' show Locale, ThemeMode, TimeOfDay;
import 'package:flutter/foundation.dart';

import '../core/placement/outcome_log.dart';
import '../core/data/spoken_languages.dart';
import '../core/decks/font_check.dart';
import '../core/decks/culture_options.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/onboarding/intros.dart';
import '../core/progress/practice_week.dart' show dayKeyOf;
import '../core/review/deck_review.dart';
import '../core/review/question_log.dart';
import '../core/review/rater_code.dart';
import '../core/review/review_pairs.dart';
import '../core/scheduling/ability.dart' show Abilities;
import '../core/scheduling/placed_review.dart';
import '../core/scheduling/daily_budget.dart';
import '../core/scheduling/study_hours.dart';
import '../core/updates/release_check.dart';
import 'language_choice.dart';
import 'skill.dart';

/// The colour seeds the Appearance screen offers. [forest] is the repository's
/// seed, and the default; the others are extras behind `Feature.colourSeeds`.
///
/// The colours are the tonal-spot primaries the design shows for each seed,
/// which `ColorScheme.fromSeed` turns back into the same hue.
enum ThemeSeed {
  forest(0xFF3F6C51),
  ocean(0xFF35618E),
  clay(0xFF8F4C36),
  iris(0xFF65558F);

  const ThemeSeed(this.argb);

  final int argb;
}

/// What a course is shown in: [use] now, [next] once it has downloaded, and
/// [offered], the languages it was made in when [use] was set.
typedef _CourseUse = ({String use, String? next, Set<String> offered});

/// The learner's settings. `StoredSettings` keeps them in the profile's
/// database ([toStored], [restore]).
///
/// Read through `AppState.settings` inside a `ListenableBuilder`, so that a
/// change rebuilds only what shows it. Every setter notifies only when the
/// value actually changes.
class SettingsNotifier extends ChangeNotifier {
  /// When the daily reminder comes unless the learner changes it.
  static const TimeOfDay defaultReminderTime = TimeOfDay(hour: 19, minute: 30);

  SettingsNotifier({
    Set<Skill>? enabledSkills,
    this._showRomanisation = true,
    this._showIpa = true,
    this._ipaReplacesReading = false,
    this._soundOn = true,
    this._autoplay = false,
    this._matchTapToHear = true,
    this._speechRate = 1.0,
    this._themeMode = ThemeMode.system,
    this._appLocale,
    this._seed = ThemeSeed.forest,
    this._dynamicColour = false,
    this._highContrast = false,
    this._pureBlack = false,
    this._haptics = true,
    this._cardTextScale = 1.0,
    this._reminder = false,
    this._reminderTime = defaultReminderTime,
    this._autoUpdateCheck = false,
    this._autoAdjust = true,
    List<String> spokenLanguages = const <String>[],
    List<String> learningLanguages = const <String>[],
    Set<String> placedDecks = const <String>{},
    this._learningChosen = false,
    Set<String> speechOnline = const <String>{},
    Set<String> noAlphabet = const <String>{},
    Map<String, Set<String>> scriptsLearned = const <String, Set<String>>{},
    this._languageChoice,
    this._progressAll = false,
    Set<String>? factLanguages,
  }) : _enabledSkills = Set<Skill>.unmodifiable(
         enabledSkills ?? <Skill>{...Skill.values.where((s) => s.onByDefault)},
       ),
       _factLanguages = factLanguages == null
           ? null
           : Set<String>.unmodifiable(factLanguages),
       _spokenLanguages = List<String>.unmodifiable(spokenLanguages),
       _learningLanguages = List<String>.unmodifiable(learningLanguages),
       _placedDecks = Set<String>.unmodifiable(placedDecks),
       _speechOnline = Set<String>.unmodifiable(speechOnline),
       _noAlphabet = Set<String>.unmodifiable(noAlphabet),
       _scriptsLearned = <String, Set<String>>{
         for (final MapEntry(:key, :value) in scriptsLearned.entries)
           key: Set<String>.unmodifiable(value),
       };

  /// The speech-rate slider's range and step, as a multiple of normal speed.
  static const double minSpeechRate = 0.5;
  static const double maxSpeechRate = 1.5;
  static const double speechRateStep = 0.1;

  /// The listening drill's "Slower" button, as a multiple of [speechRate].
  static const double slowerFactor = 0.7;

  /// The card-text-size slider's range and step.
  static const double minCardTextScale = 0.8;
  static const double maxCardTextScale = 1.4;

  Set<Skill> _enabledSkills;
  bool _showRomanisation;
  bool _showIpa;
  bool _ipaReplacesReading;
  bool _soundOn;
  bool _autoplay;
  bool _matchTapToHear;
  int _speakerTaps = 0;
  double _speechRate;
  ThemeMode _themeMode;
  Locale? _appLocale;
  ThemeSeed _seed;
  bool _dynamicColour;
  bool _highContrast;
  bool _pureBlack;
  bool _haptics;
  double _cardTextScale;
  bool _reminder;
  TimeOfDay _reminderTime;
  bool _autoUpdateCheck;
  bool _autoAdjust;
  DateTime? _lastUpdateCheck;
  String? _latestRelease;
  String? _pendingUpdate;
  String? _lastSeenVersion;
  // Today's last numbers (#875). Its own notifier: saved quietly, so that no
  // screen rebuilds and nothing is recomputed because a cache was written.
  final ValueNotifier<String?> _todaySummary = ValueNotifier<String?>(null);
  // Unfinished setup (ADR-0064): its own notifier for the same reason, and
  // because only the home reads it.
  final ValueNotifier<String?> _setupDraft = ValueNotifier<String?>(null);
  Locale? _heldLocale;
  List<String> _spokenLanguages;
  List<String> _learningLanguages;
  String? _languageChoice;
  bool _progressAll;
  Set<String> _placedDecks;
  bool _learningChosen;
  Set<String> _speechOnline;
  Set<String> _noAlphabet;
  Map<String, Set<String>> _scriptsLearned;
  Map<String, FontChoice> _fontChoices = const <String, FontChoice>{};
  Set<String> _speechNotOnDevice = const <String>{};
  Set<String> _speechUnsupported = const <String>{};
  Set<String> _speechAlerted = const <String>{};
  Set<String> _scriptGuidesSeen = const <String>{};
  Set<String> _resourcesHidden = const <String>{};
  Map<String, Set<String>> _collapsedLevels = const <String, Set<String>>{};
  Map<String, List<String>> _situationsShown = const <String, List<String>>{};
  Map<String, Map<String, DateTime>> _achievementsEarned =
      const <String, Map<String, DateTime>>{};
  Map<String, Set<String>> _achievementsSeen = const <String, Set<String>>{};
  Map<String, PlacedReview> _placedReview = const <String, PlacedReview>{};
  Map<String, Set<int>> _placedAt = const <String, Set<int>>{};
  Map<String, Map<int, int>> _placedBy = const <String, Map<int, int>>{};
  Map<String, Set<int>> _placementKept = const <String, Set<int>>{};
  Map<String, Set<String>> _verifiedSkills = const <String, Set<String>>{};
  Map<String, Map<String, String>> _skillLabels =
      const <String, Map<String, String>>{};
  Map<String, Map<String, PlacementRange>> _placementRanges =
      const <String, Map<String, PlacementRange>>{};
  Map<String, int> _placementProfiles = const <String, int>{};
  Map<String, List<PlacementOutcome>> _placementOutcomes =
      const <String, List<PlacementOutcome>>{};
  Map<String, double> _placementCorrection = const <String, double>{};
  Map<String, String> _placementRuns = const <String, String>{};
  Map<String, String> _reviewTestRuns = const <String, String>{};
  Set<String> _waitingOpen = const <String>{};
  Map<Skill, DateTime> _pausedUntil = const <Skill, DateTime>{};
  Map<Skill, Set<String>> _offFor = const <Skill, Set<String>>{};
  Map<String, DateTime> _factsShown = const <String, DateTime>{};
  Map<String, DateTime> _lessonsDone = const <String, DateTime>{};
  bool _reviewDecks = false;
  bool _adultContent = false;
  String? _catalogMode;
  Map<String, CultureOptions> _culture = const <String, CultureOptions>{};
  Map<String, String> _voices = const <String, String>{};
  String? _raterCode;
  String? _reviewerKey;
  bool _reviewIntroShown = false;
  bool _reviewWish = false;
  Map<String, ReviewTestRecord> _reviewTests =
      const <String, ReviewTestRecord>{};
  Intros _intros = const Intros();
  String? _reviewRun;
  String? _reviewerChecks;
  Reviews _reviews = const Reviews();
  int _questionsPerDay = defaultQuestionsPerDay;
  QuestionLog _questions = const QuestionLog();
  Set<String>? _reviewLanguages;
  Set<String>? _reviewPairs;
  Set<String>? _factLanguages;
  Map<String, bool> _scriptsRead = const <String, bool>{};
  Map<String, Map<String, String>> _languageSkills =
      const <String, Map<String, String>>{};
  Map<String, Map<String, int>> _languageLevels =
      const <String, Map<String, int>>{};
  Map<String, Set<String>> _stoppedCourses = const <String, Set<String>>{};
  Map<String, Set<String>> _autoOff = const <String, Set<String>>{};
  Map<String, LevelClash> _levelClashes = const <String, LevelClash>{};
  bool _latinKnownDone = false;
  List<String> _placementOffers = const <String>[];

  /// The languages chosen to Learn on the first launch that have not yet been
  /// offered "Find my level", in the order they were set (owner, 2026-11-02:
  /// "It should be offered, and skippable to start at the beginning"). The
  /// app places each in turn; a language leaves the list as the learner goes
  /// on from its result or starts it at the beginning (Start at the
  /// beginning), which saves nothing for it. It is empty after that, and for
  /// an install from before.
  List<String> get placementOffers => _placementOffers;
  set placementOffers(List<String> codes) {
    final next = List<String>.unmodifiable(codes);
    if (listEquals(next, _placementOffers)) return;
    _placementOffers = next;
    notifyListeners();
  }

  /// Whether the one-time change of a saved Learn of the Latin script to
  /// Know has run (owner, 2026-10-31).
  bool get latinKnownDone => _latinKnownDone;
  set latinKnownDone(bool value) =>
      _set(_latinKnownDone, value, (v) => _latinKnownDone = v);

  /// What the learner said about each skill of [language] on the Languages
  /// page (#907): skill id to `know` or `learn`, Leave not held. Null until
  /// they edit the language there; its skills are then read from the older
  /// lists (`skillsFromLegacy`). Empty is a language sent back to the pool,
  /// kept until its decks are removed at the next app open.
  Map<String, String>? languageSkillsOf(String language) =>
      _languageSkills[language];

  /// The languages with skills held, by code.
  Iterable<String> get languagesWithSkills => _languageSkills.keys;

  /// The languages with levels held, by code.
  Iterable<String> get languagesWithLevels => _languageLevels.keys;

  /// Keeps [skills] for [language], or with null forgets them (the language
  /// is back to the pool, or never edited).
  void setLanguageSkills(String language, Map<String, String>? skills) {
    final next = Map<String, Map<String, String>>.of(_languageSkills);
    if (skills == null) {
      if (next.remove(language) == null) return;
    } else {
      if (mapEquals(next[language], skills)) return;
      next[language] = Map<String, String>.unmodifiable(skills);
    }
    _languageSkills = Map<String, Map<String, String>>.unmodifiable(next);
    notifyListeners();
  }

  /// How well each skill of [language] is known, by skill id, from 0 to 3
  /// (`language_levels`; [LanguageStanding]), or null for a language never
  /// listed.
  Map<String, int>? languageLevelsOf(String language) =>
      _languageLevels[language];

  /// Keeps [levels] for [language], or with null forgets them.
  void setLanguageLevels(String language, Map<String, int>? levels) {
    final next = Map<String, Map<String, int>>.of(_languageLevels);
    if (levels == null) {
      if (next.remove(language) == null) return;
    } else {
      if (mapEquals(next[language], levels)) return;
      next[language] = Map<String, int>.unmodifiable(levels);
    }
    _languageLevels = Map<String, Map<String, int>>.unmodifiable(next);
    notifyListeners();
  }

  /// The skills, by id, lessons practised in a course the learner stopped
  /// (`stopped_courses`), to practise again if they learn it again.
  Set<String> stoppedSkillsOf(String language) =>
      _stoppedCourses[language] ?? const <String>{};

  void setStoppedSkills(String language, Set<String>? skills) {
    final next = Map<String, Set<String>>.of(_stoppedCourses);
    if (skills == null || skills.isEmpty) {
      if (next.remove(language) == null) return;
    } else {
      if (setEquals(next[language], skills)) return;
      next[language] = Set<String>.unmodifiable(skills);
    }
    _stoppedCourses = Map<String, Set<String>>.unmodifiable(next);
    notifyListeners();
  }

  /// The Understand and Speak, by id, that "Know it" switched off in
  /// [language] (`auto_off`): saying less switches them on again.
  Set<String> autoOffOf(String language) =>
      _autoOff[language] ?? const <String>{};

  void setAutoOff(String language, Set<String> skills) {
    final next = _withSkills(_autoOff, language, skills);
    if (next == null) return;
    _autoOff = next;
    notifyListeners();
  }

  /// [all] with [skills] kept for [language], none for an empty set; null
  /// where that changes nothing.
  static Map<String, Set<String>>? _withSkills(
    Map<String, Set<String>> all,
    String language,
    Set<String> skills,
  ) {
    if (setEquals(all[language] ?? const <String>{}, skills)) return null;
    final next = Map<String, Set<String>>.of(all);
    skills.isEmpty
        ? next.remove(language)
        : next[language] = Set<String>.unmodifiable(skills);
    return Map<String, Set<String>>.unmodifiable(next);
  }

  /// The skills of each language in [stored], as [toStored] wrote it.
  static Map<String, Set<String>> _skillsIn(Map<String, Object?> stored) =>
      Map<String, Set<String>>.unmodifiable(<String, Set<String>>{
        for (final MapEntry(:key, :value) in stored.entries)
          if (_languageCode.hasMatch(key) && value is List)
            key: Set<String>.unmodifiable(<String>{
              for (final id in value)
                if (id is String && SkillKey.parse(id) != null) id,
            }),
      });

  /// A check of [language]'s course that found a skill lower than the learner
  /// said and has not been answered (`level_clash`).
  LevelClash? levelClashOf(String language) => _levelClashes[language];

  void setLevelClash(String language, LevelClash? clash) {
    if (_levelClashes[language] == clash) return;
    final next = Map<String, LevelClash>.of(_levelClashes);
    clash == null ? next.remove(language) : next[language] = clash;
    _levelClashes = Map<String, LevelClash>.unmodifiable(next);
    notifyListeners();
  }

  /// Settings' "Review decks" (docs/plans/deck-browser.md): whether this
  /// profile checks decks and sends its reviews by mail. Turning it off
  /// keeps the [raterCode] and the [reviews].
  bool get reviewDecks => _reviewDecks;
  set reviewDecks(bool value) =>
      _set(_reviewDecks, value, (v) => _reviewDecks = v);

  /// Settings' "Adult content (18+)" (#96): whether rude words show where
  /// a sound-alike or look-alike warning would hide them, and offensive
  /// cards, with their rating for a reviewer, are shown. Off by default;
  /// Settings asks the learner to confirm their age before switching it on.
  /// Per profile, like every setting.
  bool get adultContent => _adultContent;
  set adultContent(bool value) =>
      _set(_adultContent, value, (v) => _adultContent = v);

  /// How the deck catalog is read (ADR-0062), a hidden diagnostics setting
  /// read once at launch: `lazy` (one language at a time, from the cache),
  /// `whole` (every language together), or null for the app's own default.
  String? get catalogMode => _catalogMode;
  set catalogMode(String? value) {
    if (value != null && value != 'lazy' && value != 'whole') return;
    _set(_catalogMode, value, (v) => _catalogMode = v);
  }

  /// [language]'s culture options (the approved mockup `culture-in-decks`):
  /// whether culture items are in its path, Today and reviews, what to do with
  /// those above the learner's level, whether they count toward path progress
  /// and whether the creator shows. Each language keeps its own, chosen in its
  /// details; a language that has not chosen has [CultureOptions.defaults].
  CultureOptions cultureFor(String language) =>
      _culture[language] ?? CultureOptions.defaults;

  /// Sets [language]'s culture options; the other languages keep theirs.
  void setCultureFor(String language, CultureOptions options) {
    if (cultureFor(language) == options) return;
    _culture = Map<String, CultureOptions>.unmodifiable(
      <String, CultureOptions>{..._culture, language: options},
    );
    notifyListeners();
  }

  /// The rater code the phone made when reviewing was first turned on,
  /// written `FL-XXXX-XXXX-C`, or null before. Kept when reviewing is
  /// turned off, so that turning it on again gives the same code.
  String? get raterCode => _raterCode;
  set raterCode(String? value) =>
      _set(_raterCode, value, (v) => _raterCode = v);

  /// The signed reviewer key the owner gave the reviewer (ADR-0058, W7),
  /// pasted in Settings > Reviewing, or null. **A secret**: it goes only into
  /// the review files of the reviewer's own mail, as proof, and never into a
  /// log, a report or a screen. Kept as pasted, with no whitespace.
  String? get reviewerKey => _reviewerKey;
  set reviewerKey(String? value) =>
      _set(_reviewerKey, value, (v) => _reviewerKey = v);

  /// Whether "How reviewing works" has opened by itself, which it does
  /// once, at the first review of cards.
  bool get reviewIntroShown => _reviewIntroShown;
  set reviewIntroShown(bool value) =>
      _set(_reviewIntroShown, value, (v) => _reviewIntroShown = v);

  /// Whether this person wants to review (`review_wish`,
  /// wiki/Plan-Onboarding.md, section 7): they turned "Review decks" on, or
  /// a restore left reviewing on with no code. Turning it off takes it back.
  bool get reviewWish => _reviewWish;
  set reviewWish(bool value) =>
      _set(_reviewWish, value, (v) => _reviewWish = v);

  /// The review tests taken, by the language tested (`review_tests`).
  Map<String, ReviewTestRecord> get reviewTests => _reviewTests;
  set reviewTests(Map<String, ReviewTestRecord> value) => _set(
    reviewTestsToStored(_reviewTests),
    reviewTestsToStored(value),
    (_) => _reviewTests = Map<String, ReviewTestRecord>.unmodifiable(value),
  );

  /// What the app has offered and what became of it (`intros`, section 8),
  /// by permanent id.
  Intros get intros => _intros;
  set intros(Intros value) =>
      _set(_intros.toStored(), value.toStored(), (_) => _intros = value);

  /// The review queue's runs, a JSON object of `ReviewRun.toJson` by course
  /// (ADR-0058, W3): the session or pool group the reviewer is in in each, so that a closed review
  /// resumes where it stopped. Null when there is none. Answers are not in
  /// it: they are kept in [reviews] as they are given.
  String? get reviewRun => _reviewRun;
  set reviewRun(String? value) =>
      _set(_reviewRun, value, (v) => _reviewRun = v);

  /// What the reviewer check left on this phone, a JSON object of
  /// `ReviewerCheckRecord.toJson` by language code (ADR-0058, W6): the facets
  /// passed, when the check was last taken, whether it was offered. Never a
  /// score. Read and written through `reviewerCheckOf`.
  String? get reviewerChecks => _reviewerChecks;
  set reviewerChecks(String? value) =>
      _set(_reviewerChecks, value, (v) => _reviewerChecks = v);

  /// Every deck's review on this phone, sent or not. Not something the
  /// learner sets here: the review screens change it.
  Reviews get reviews => _reviews;
  set reviews(Reviews value) {
    if (identical(value, _reviews)) return;
    _reviews = value;
    notifyListeners();
  }

  /// How many daily questions the reviewer wants a day (#519): chosen
  /// in reviewer onboarding and changed in Settings > Reviewing, 10 until
  /// then, and 0 for none. What is not answered waits for the next day.
  int get reviewQuestionsPerDay => _questionsPerDay;
  set reviewQuestionsPerDay(int value) {
    final next = value < 0 ? 0 : value;
    _set(_questionsPerDay, next, (v) => _questionsPerDay = v);
  }

  /// The daily questions answered on this phone, and those put off today.
  /// Not something the reviewer sets here: the questions screen changes it.
  QuestionLog get reviewQuestions => _questions;
  set reviewQuestions(QuestionLog value) {
    if (identical(value, _questions)) return;
    _questions = value;
    notifyListeners();
  }

  /// The languages this reviewer reviews, by code, as they chose them in
  /// Settings (docs/plans/deck-browser.md, "What is waiting for review"),
  /// or null before they chose: then the languages they speak that the
  /// app teaches.
  Set<String>? get reviewLanguages => _reviewLanguages;
  set reviewLanguages(Set<String>? codes) {
    final next = codes == null ? null : Set<String>.unmodifiable(codes);
    final now = _reviewLanguages;
    if (next == null ? now == null : now != null && setEquals(next, now)) {
      return;
    }
    _reviewLanguages = next;
    notifyListeners();
  }

  /// The target–native pairs this reviewer reviews (#462), each written
  /// `bn/en`, as they ticked them in Languages you review, or null before
  /// they ticked any: then [reviewLanguages], an earlier choice by
  /// language, stands, turned into its pairs. Kept apart from
  /// [reviewLanguages], so an older version still reads that.
  Set<String>? get reviewPairs => _reviewPairs;
  set reviewPairs(Set<String>? keys) {
    final next = keys == null ? null : Set<String>.unmodifiable(keys);
    final now = _reviewPairs;
    if (next == null ? now == null : now != null && setEquals(next, now)) {
      return;
    }
    _reviewPairs = next;
    notifyListeners();
  }

  /// The languages Today's fact is shown in (#926), a choice among the
  /// languages the learner knows, or null while they have not chosen: every
  /// language they know. Per profile, like every setting.
  Set<String>? get factLanguages => _factLanguages;
  set factLanguages(Set<String>? codes) {
    final next = codes == null ? null : Set<String>.unmodifiable(codes);
    final now = _factLanguages;
    if (next == null ? now == null : now != null && setEquals(next, now)) {
      return;
    }
    _factLanguages = next;
    notifyListeners();
  }

  /// Whether the learner reads each language's scripts, as they said in
  /// Languages you know (#462, #551): its own script under its code, as
  /// every answer before #551 was kept, and any other under `code:script`
  /// (`SpokenLanguage.readKey`). A language they know but have not
  /// answered for is missing; until every one is answered, no pair can be
  /// reviewed.
  Map<String, bool> get scriptsRead => _scriptsRead;
  set scriptsRead(Map<String, bool> answers) {
    if (mapEquals(answers, _scriptsRead)) return;
    _scriptsRead = Map<String, bool>.unmodifiable(answers);
    notifyListeners();
  }

  Map<String, ({String native, Set<String> offered})> _courseNatives =
      const <String, ({String native, Set<String> offered})>{};

  /// When a lesson in [language] was last finished (ADR-0024), so that
  /// Today offers the day's lesson, then "Another lesson". Like
  /// [factShownAt], not something the learner sets.
  DateTime? lessonDoneAt(String language) => _lessonsDone[language];

  /// Records that a lesson in [language] was finished at [at].
  void markLessonDone(String language, DateTime at) {
    _lessonsDone = Map<String, DateTime>.unmodifiable(<String, DateTime>{
      ..._lessonsDone,
      language: at,
    });
    notifyListeners();
  }

  Map<String, int> _dailyMinutes = const <String, int>{};

  /// Minutes a day the learner gives [language] (#485): 15 until they
  /// choose, from 5 to 60.
  int dailyMinutesFor(String language) =>
      _dailyMinutes[language] ?? DailyBudget.defaultMinutes;

  Map<String, ({DateTime day, int minutes})> _dailyExtra =
      const <String, ({DateTime day, int minutes})>{};

  /// Minutes added to [language]'s day today with "+ 5 min" or "Keep going"
  /// (#521), negative when taken off: 0 once the day has changed.
  int dailyExtraFor(String language, DateTime now) {
    final extra = _dailyExtra[language];
    if (extra == null || !_sameDay(extra.day, now)) return 0;
    return extra.minutes;
  }

  /// Sets what is added to [language]'s day today.
  void setDailyExtra(String language, int minutes, DateTime now) {
    _dailyExtra = Map<String, ({DateTime day, int minutes})>.unmodifiable(
      <String, ({DateTime day, int minutes})>{
        ..._dailyExtra,
        language: (day: now, minutes: minutes),
      },
    );
    notifyListeners();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Time on teach cards, which the review log does not hold (#886): by
  /// language and day (`yyyy-mm-dd`), the milliseconds and the cards. The
  /// log is append-only and keeps its meaning; this is read beside it.
  Map<String, Map<String, List<int>>> _teachTime =
      const <String, Map<String, List<int>>>{};

  /// Clock time no card took, by language and day: the milliseconds.
  Map<String, Map<String, int>> _clockTime = const <String, Map<String, int>>{};

  /// The days whose session ran to its end, by language and day: the minutes
  /// the day was for. A day can end before its minutes are spent, with
  /// nothing left to ask (#2403), and stays ended after a restart (#2404).
  Map<String, Map<String, int>> _finishedDays =
      const <String, Map<String, int>>{};

  /// The days a course's daily session was opened, by language and day: the
  /// minutes the day was for then (wiki/Plan-Onboarding.md, "Make the day
  /// shorter?"). Only the last few are kept.
  Map<String, Map<String, int>> _openedDays =
      const <String, Map<String, int>>{};

  /// How many opened days are kept for a language: enough to look at the last
  /// three before today.
  static const int _openedDaysKept = 6;

  /// The days [language]'s daily session was opened, by day as `yyyy-mm-dd`,
  /// with the minutes the day was for.
  Map<String, int> openedDaysOf(String language) =>
      _openedDays[language] ?? const <String, int>{};

  /// Records that [language]'s daily session was opened on [day], a day of
  /// [minutes]; the day's first opening stands.
  void noteDayOpened(String language, DateTime day, int minutes) {
    final days = openedDaysOf(language);
    final key = _dayKey(day);
    if (days.containsKey(key)) return;
    final kept = <String>[...days.keys, key]..sort();
    final next = <String, int>{
      for (final k in kept.skip(max(0, kept.length - _openedDaysKept)))
        k: days[k] ?? minutes,
    };
    _openedDays = Map<String, Map<String, int>>.unmodifiable(
      <String, Map<String, int>>{..._openedDays, language: next},
    );
    notifyListeners();
  }

  /// How many times the study time or the finished days have changed: what a
  /// screen that shows them is kept by.
  int get studyTimeVersion => _studyTimeVersion;
  int _studyTimeVersion = 0;

  static String _dayKey(DateTime day) => dayKeyOf(day);

  /// Records that [language]'s session of [day], a day of [minutes], ran to
  /// its end.
  void finishDay(String language, DateTime day, int minutes) {
    final days = _finishedDays[language] ?? const <String, int>{};
    _finishedDays = Map<String, Map<String, int>>.unmodifiable(
      <String, Map<String, int>>{
        ..._finishedDays,
        language: <String, int>{...days, _dayKey(day): minutes},
      },
    );
    _studyTimeVersion++;
    notifyListeners();
  }

  /// Whether [language]'s session of [day] ran to its end, for a day of
  /// [minutes]: a day given more minutes since is open again.
  bool isDayFinished(String language, DateTime day, int minutes) {
    final finished = _finishedDays[language]?[_dayKey(day)];
    return finished != null && minutes <= finished;
  }

  /// The days, as `yyyy-mm-dd`, whose session ran to its end, in [language]
  /// or in any language when null.
  Set<String> finishedDays({String? language}) => <String>{
    for (final MapEntry(key: code, value: days) in _finishedDays.entries)
      if (language == null || language == code) ...days.keys,
  };

  /// The time kept beside the review log, teach cards and the clock
  /// together, by day as `yyyy-mm-dd`, in [language] or in every language
  /// when null.
  Map<String, Duration> studyTimeByDay({String? language}) {
    final ms = <String, int>{};
    for (final MapEntry(key: code, value: days) in _teachTime.entries) {
      if (language != null && language != code) continue;
      for (final MapEntry(key: day, value: tally) in days.entries) {
        ms[day] = (ms[day] ?? 0) + tally[0];
      }
    }
    for (final MapEntry(key: code, value: days) in _clockTime.entries) {
      if (language != null && language != code) continue;
      for (final MapEntry(key: day, value: time) in days.entries) {
        ms[day] = (ms[day] ?? 0) + time;
      }
    }
    return <String, Duration>{
      for (final MapEntry(key: day, value: time) in ms.entries)
        day: Duration(milliseconds: time),
    };
  }

  /// Records that a teach card of [language] took [time] on [day], capped
  /// as an answer is ([StudyHours.capped]).
  void addTeachTime(String language, DateTime day, Duration time) =>
      _addTime(language, day, StudyHours.capped(time), 1);

  /// Records [time] of [language]'s clock on [day] that no card took, so
  /// that the minutes Today counts are the minutes the session's clock ran
  /// (#886). It is kept apart from the teach time, so it changes neither
  /// the time a teach card takes nor the hours spent.
  void addClockTime(String language, DateTime day, Duration time) {
    if (time <= Duration.zero) return;
    final key = _dayKey(day);
    final days = _clockTime[language] ?? const <String, int>{};
    _clockTime = Map<String, Map<String, int>>.unmodifiable(
      <String, Map<String, int>>{
        ..._clockTime,
        language: <String, int>{
          ...days,
          key: (days[key] ?? 0) + time.inMilliseconds,
        },
      },
    );
    _studyTimeVersion++;
    notifyListeners();
  }

  /// The clock time on [day] that no card took, in [language] or in every
  /// language when null ([addClockTime]).
  Duration clockTimeOn(DateTime day, {String? language}) {
    final key = _dayKey(day);
    var ms = 0;
    for (final MapEntry(key: code, value: days) in _clockTime.entries) {
      if (language == null || language == code) ms += days[key] ?? 0;
    }
    return Duration(milliseconds: ms);
  }

  void _addTime(String language, DateTime day, Duration capped, int cards) {
    final key = _dayKey(day);
    final days = _teachTime[language] ?? const <String, List<int>>{};
    final before = days[key] ?? const <int>[0, 0];
    _teachTime = Map<String, Map<String, List<int>>>.unmodifiable(
      <String, Map<String, List<int>>>{
        ..._teachTime,
        language: <String, List<int>>{
          ...days,
          key: <int>[before[0] + capped.inMilliseconds, before[1] + cards],
        },
      },
    );
    _studyTimeVersion++;
    notifyListeners();
  }

  /// The time teach cards took on [day], in [language] or in every language
  /// when null.
  Duration teachTimeOn(DateTime day, {String? language}) {
    final key = _dayKey(day);
    var ms = 0;
    for (final MapEntry(key: code, value: days) in _teachTime.entries) {
      if (language == null || language == code) ms += days[key]?[0] ?? 0;
    }
    return Duration(milliseconds: ms);
  }

  /// All the time teach cards took, in [language] or in every language when
  /// null, and how many cards that was.
  ({Duration time, int cards}) teachTimeTotal({String? language}) {
    var ms = 0;
    var cards = 0;
    for (final MapEntry(key: code, value: days) in _teachTime.entries) {
      if (language != null && language != code) continue;
      for (final tally in days.values) {
        ms += tally[0];
        cards += tally[1];
      }
    }
    return (time: Duration(milliseconds: ms), cards: cards);
  }

  /// Sets [language]'s minutes a day, held between 5 and 60.
  void setDailyMinutes(String language, int minutes) {
    final next = DailyBudget.clampMinutes(minutes);
    if (dailyMinutesFor(language) == next) return;
    _dailyMinutes = Map<String, int>.unmodifiable(<String, int>{
      ..._dailyMinutes,
      language: next,
    });
    notifyListeners();
  }

  /// When each daily fact was last shown (#48), by `<language>/<fact id>`.
  /// Not something the learner sets: kept here because it is small, per
  /// profile, and read synchronously, and the settings table stores it.
  DateTime? factShownAt(String language, String factId) =>
      _factsShown['$language/$factId'];

  /// When [language]'s facts were last shown, by fact id.
  Map<String, DateTime> factsShownFor(String language) => <String, DateTime>{
    for (final MapEntry(:key, :value) in _factsShown.entries)
      if (key.startsWith('$language/'))
        key.substring(language.length + 1): value,
  };

  /// Records that [factId] about [language] was shown at [at].
  void markFactShown(String language, String factId, DateTime at) {
    _factsShown = Map<String, DateTime>.unmodifiable(<String, DateTime>{
      ..._factsShown,
      '$language/$factId': at,
    });
    _notifyOwnRecord();
  }

  /// The languages the learner speaks, by code, best known first (#53).
  /// Empty until they have said, which is what sends a first launch to the
  /// setup screen. Kept apart from the interface language (#46).
  List<String> get spokenLanguages => _spokenLanguages;
  set spokenLanguages(List<String> codes) {
    final next = List<String>.unmodifiable(<String>{...codes});
    if (listEquals(next, _spokenLanguages)) return;
    _spokenLanguages = next;
    notifyListeners();
  }

  /// The languages the learner has chosen to learn, by code (#117). Empty
  /// until they have chosen, when the profile learns every language.
  List<String> get learningLanguages => _learningLanguages;
  set learningLanguages(List<String> codes) {
    final next = List<String>.unmodifiable(<String>{...codes});
    if (listEquals(next, _learningLanguages)) return;
    _learningLanguages = next;
    // A language no longer learned is no longer shown (#461): back to the
    // default, All, or the one language left.
    final chosen = _languageChoice;
    if (chosen != null &&
        chosen != LanguageChoice.all &&
        next.isNotEmpty &&
        !next.contains(chosen)) {
      _languageChoice = null;
    }
    notifyListeners();
  }

  /// The language the whole app shows (#461), as the language bar at the
  /// top of Today, Decks and Progress chose it (#528): a code, or null
  /// before the learner has chosen, which shows the first language. All,
  /// stored before #528, is read as null with [progressAll] on.
  /// `AppState.shownLanguage` says what is shown.
  String? get languageChoice => _languageChoice;
  set languageChoice(String? value) {
    if (value != null && !LanguageChoice.isValid(value)) return;
    _set(_languageChoice, value, (v) => _languageChoice = v);
  }

  /// Whether Progress counts every language's reviews together, its All
  /// button in the language bar (#528). Today and Decks always show the
  /// [languageChoice]'s language; All is Progress's alone.
  bool get progressAll => _progressAll;
  set progressAll(bool value) =>
      _set(_progressAll, value, (v) => _progressAll = v);

  /// The decks placement found the learner already knows (#117,
  /// ADR-0013), by id. A placed deck reads Done and is not taught by Today,
  /// though it can still be studied; nothing is recorded as learned.
  Set<String> get placedDecks => _placedDecks;
  set placedDecks(Set<String> ids) {
    final next = Set<String>.unmodifiable(ids);
    if (setEquals(next, _placedDecks)) return;
    _placedDecks = next;
    notifyListeners();
  }

  bool isPlaced(String deckId) => _placedDecks.contains(deckId);

  /// Whether the learner has been through choosing what to learn and
  /// placement (#117). Until then the first launch, or the first after an
  /// update, asks.
  bool get learningChosen => _learningChosen;
  set learningChosen(bool value) =>
      _set(_learningChosen, value, (v) => _learningChosen = v);

  /// The languages, by code, whose speech the learner allows to be
  /// recognised online, where the phone cannot recognise them itself
  /// (ADR-0014). Audio then leaves the phone, so it is asked per language.
  Set<String> get speechOnline => _speechOnline;

  bool allowsOnlineSpeech(String code) => _speechOnline.contains(code);

  void allowOnlineSpeech(String code, bool allowed) {
    final next = Set<String>.of(_speechOnline);
    allowed ? next.add(code) : next.remove(code);
    if (setEquals(next, _speechOnline)) return;
    _speechOnline = Set<String>.unmodifiable(next);
    notifyListeners();
  }

  /// The voice the learner chose for [code]'s language on the Voices page
  /// (#123), by the engine's name for it, or null for the phone's default.
  String? voiceFor(String code) => _voices[code];

  /// Chooses [voice] for [code]'s language; null goes back to the phone's
  /// default.
  void chooseVoice(String code, String? voice) {
    if (_voices[code] == voice) return;
    _voices = Map<String, String>.unmodifiable(<String, String>{
      for (final MapEntry(:key, :value) in _voices.entries)
        if (key != code) key: value,
      code: ?voice,
    });
    notifyListeners();
  }

  /// The native language the learner chose to learn [language] from, by
  /// code, or null if they have not chosen (ADR-0036). Kept per course,
  /// with the native languages offered when they chose, so that a native
  /// language that starts teaching the course later is asked about once.
  String? courseNative(String language) => _courseNatives[language]?.native;

  /// The native languages offered when the learner chose [language]'s.
  Set<String> nativesOffered(String language) =>
      _courseNatives[language]?.offered ?? const <String>{};

  /// Records that [language] is learned from [native], chosen among
  /// [offered].
  void setCourseNative(
    String language,
    String native, {
    Iterable<String> offered = const <String>[],
  }) {
    final next = Set<String>.unmodifiable(<String>{...offered, native});
    final now = _courseNatives[language];
    if (now != null && now.native == native && setEquals(now.offered, next)) {
      return;
    }
    _courseNatives =
        Map<String, ({String native, Set<String> offered})>.unmodifiable(
          <String, ({String native, Set<String> offered})>{
            ..._courseNatives,
            language: (native: native, offered: next),
          },
        );
    notifyListeners();
  }

  /// The language choices held now, for [restoreLanguageChoices]. Every map
  /// here is replaced on a change, never changed in place.
  LanguageChoices get languageChoices => LanguageChoices._(
    skills: _languageSkills,
    levels: _languageLevels,
    stopped: _stoppedCourses,
    autoOff: _autoOff,
    offFor: _offFor,
    clashes: _levelClashes,
    spoken: _spokenLanguages,
    learning: _learningLanguages,
    learningChosen: _learningChosen,
    learnedScripts: _scriptsLearned,
    scriptsRead: _scriptsRead,
    natives: _courseNatives,
    uses: _courseUses,
    explaining: _explainingLanguage,
    appAsked: _explainingAppAsked,
  );

  /// Puts back [choices], as Undo does.
  void restoreLanguageChoices(LanguageChoices choices) {
    _languageSkills = choices._skills;
    _languageLevels = choices._levels;
    _stoppedCourses = choices._stopped;
    _autoOff = choices._autoOff;
    _offFor = choices._offFor;
    _levelClashes = choices._clashes;
    _spokenLanguages = choices._spoken;
    _learningLanguages = choices._learning;
    _learningChosen = choices._learningChosen;
    _scriptsLearned = choices._learnedScripts;
    _scriptsRead = choices._scriptsRead;
    _courseNatives = choices._natives;
    _courseUses = choices._uses;
    _explainingLanguage = choices._explaining;
    _explainingAppAsked = choices._appAsked;
    notifyListeners();
  }

  /// Forgets the learner's own choice for [language]'s course: it follows
  /// the usual language again.
  void removeCourseNative(String language) {
    if (!_courseNatives.containsKey(language)) return;
    _courseNatives =
        Map<String, ({String native, Set<String> offered})>.unmodifiable(
          <String, ({String native, Set<String> offered})>{..._courseNatives}
            ..remove(language),
        );
    notifyListeners();
  }

  String _explainingLanguage = '';

  /// The language courses are explained in unless a course has its own choice
  /// (`explaining_language`, ADR-0064), by code; empty until the migration or
  /// the learner sets it, when the app's own language is used.
  String get explainingLanguage => _explainingLanguage;
  set explainingLanguage(String code) {
    if (code.isNotEmpty && !_languageCode.hasMatch(code)) return;
    _set(_explainingLanguage, code, (v) => _explainingLanguage = v);
  }

  static final RegExp _languageCode = RegExp(r'^[a-z]{2,3}$');

  String _explainingAppAsked = '';

  /// The app language whose "Move lessons too?" card was answered
  /// (`explaining_app_asked`), by code; empty until a course is recorded, when
  /// the app's language then is taken.
  String get explainingAppAsked => _explainingAppAsked;
  set explainingAppAsked(String code) {
    if (code.isNotEmpty && !_languageCode.hasMatch(code)) return;
    _set(_explainingAppAsked, code, (v) => _explainingAppAsked = v);
  }

  Map<String, _CourseUse> _courseUses = const <String, _CourseUse>{};

  /// The language [language]'s course is shown in now (`course_explaining`,
  /// ADR-0064), or null before it has been set. Changed by the learner's own
  /// choice, never by a new app language or a language newly offered.
  String? courseUse(String language) => _courseUses[language]?.use;

  /// The languages the course in [language] was made in when [courseUse]
  /// was set.
  Set<String> useOffered(String language) =>
      _courseUses[language]?.offered ?? const <String>{};

  /// Records that the course in [language] is shown in [use], one of
  /// [offered]. It then waits for no other language ([courseNext]).
  void setCourseUse(
    String language,
    String use, {
    Iterable<String> offered = const <String>[],
  }) {
    final all = Set<String>.unmodifiable(<String>{...offered, use});
    final now = _courseUses[language];
    if (now != null &&
        now.use == use &&
        now.next == null &&
        setEquals(now.offered, all)) {
      return;
    }
    _keepUse(language, (use: use, next: null, offered: all));
  }

  /// Records that [offered] were among the languages the course in [language]
  /// was made in when the learner was last asked, and changes nothing else:
  /// what it is shown in and what it waits for stay. Nothing before
  /// [courseUse] is set.
  void setCourseOffered(String language, Iterable<String> offered) {
    final now = _courseUses[language];
    if (now == null) return;
    final all = Set<String>.unmodifiable(<String>{...now.offered, ...offered});
    if (setEquals(all, now.offered)) return;
    _keepUse(language, (use: now.use, next: now.next, offered: all));
  }

  /// The language the course in [language] is to be shown in once it is on
  /// the phone (`course_explaining`, ADR-0064), or null when it waits for
  /// none. [courseUse] stays until then.
  String? courseNext(String language) => _courseUses[language]?.next;

  /// Records that the course in [language] waits for [next] to download, or
  /// with null, or the language it is shown in, that it waits for none.
  /// Nothing to wait with before [courseUse] is set.
  void setCourseNext(String language, String? next) {
    final now = _courseUses[language];
    if (now == null) return;
    final waiting = next == now.use ? null : next;
    if (now.next == waiting) return;
    _keepUse(language, (use: now.use, next: waiting, offered: now.offered));
  }

  void _keepUse(String language, _CourseUse kept) {
    _courseUses = Map<String, _CourseUse>.unmodifiable(<String, _CourseUse>{
      ..._courseUses,
      language: kept,
    });
    notifyListeners();
  }

  /// The stored `course_explaining`, in place of the one held: a backup that
  /// has none leaves none, so that the migration runs on what it brings.
  void _restoreUses(Map<String, Object?> stored) {
    final restored = <String, _CourseUse>{
      for (final MapEntry(:key, :value) in stored.entries)
        if (_languageCode.hasMatch(key) && value is Map)
          if (value['use'] case final String use
              when _languageCode.hasMatch(use))
            key: (
              use: use,
              next: switch (value['next']) {
                final String next
                    when next != use && _languageCode.hasMatch(next) =>
                  next,
                _ => null,
              },
              offered: Set<String>.unmodifiable(<String>{
                use,
                if (value['offered'] case final List<Object?> offered)
                  for (final c in offered)
                    if (c is String && _languageCode.hasMatch(c)) c,
              }),
            ),
    };
    if (restored.isEmpty && _courseUses.isEmpty) return;
    _courseUses = Map<String, _CourseUse>.unmodifiable(restored);
    notifyListeners();
  }

  String _languageModel = '';

  /// Which migration of the language choices has run (`language_model`,
  /// ADR-0064): empty for none, `1` since the explaining language.
  String get languageModel => _languageModel;
  set languageModel(String value) =>
      _set(_languageModel, value, (v) => _languageModel = v);

  /// The languages, by code, learned without their alphabet: their path
  /// leaves out the decks that need it, cards show the romanisation first,
  /// and answers are typed in Latin letters, in full credit. Asked per
  /// language when it is chosen.
  Set<String> get noAlphabet => _noAlphabet;

  /// Whether [code] is learned with any of its scripts: false when it is in
  /// [noAlphabet], which is also when [scriptsLearned] is empty.
  bool learnsAlphabet(String code) => !_noAlphabet.contains(code);

  void setLearnsAlphabet(String code, bool learns) {
    final next = Set<String>.of(_noAlphabet);
    learns ? next.remove(code) : next.add(code);
    final scripts = Map<String, Set<String>>.of(_scriptsLearned)..remove(code);
    if (setEquals(next, _noAlphabet) &&
        scripts.length == _scriptsLearned.length) {
      return;
    }
    _noAlphabet = Set<String>.unmodifiable(next);
    _scriptsLearned = scripts;
    notifyListeners();
  }

  /// What the learner said in the font check of [script] (#611), or null
  /// before they were asked.
  FontChoice? fontChoice(String script) => _fontChoices[script];

  /// Records the font check's answer for [script]; null forgets it.
  void setFontChoice(String script, FontChoice? choice) {
    if (_fontChoices[script] == choice) return;
    final next = Map<String, FontChoice>.of(_fontChoices);
    choice == null ? next.remove(script) : next[script] = choice;
    _fontChoices = Map<String, FontChoice>.unmodifiable(next);
    notifyListeners();
  }

  /// The scripts the learner learns [code] in (#623), such as Devanagari
  /// and Perso-Arabic for Hindustani. What was chosen; before a choice, the
  /// [primary] script when [learnsAlphabet], else none, as the one
  /// per-language setting was before there were several scripts.
  Set<String> scriptsLearned(String code, {required String primary}) =>
      _scriptsLearned[code] ??
      (learnsAlphabet(code) ? <String>{primary} : const <String>{});

  /// Whether the learner chose [code]'s scripts, rather than the default.
  bool hasScriptsChosen(String code) => _scriptsLearned.containsKey(code);

  /// Records the [scripts] [code] is learned in. None is learning it
  /// without its alphabet.
  void setScriptsLearned(String code, Set<String> scripts) {
    final next = Set<String>.unmodifiable(scripts);
    final none = Set<String>.of(_noAlphabet);
    next.isEmpty ? none.add(code) : none.remove(code);
    if (_scriptsLearned[code] case final old?
        when setEquals(old, next) && setEquals(none, _noAlphabet)) {
      return;
    }
    _scriptsLearned = <String, Set<String>>{..._scriptsLearned, code: next};
    _noAlphabet = Set<String>.unmodifiable(none);
    notifyListeners();
  }

  /// The languages, by code, that a listen found the phone cannot
  /// recognise by itself, and those that online recognition does not
  /// support either (ADR-0014). Like [factShownAt], not something the
  /// learner sets: kept so that a restart does not find them out again at
  /// the cost of a spoken word. Check again on the Voices page forgets them.
  Set<String> get speechNotOnDevice => _speechNotOnDevice;
  Set<String> get speechUnsupported => _speechUnsupported;

  /// Records that a listen found [code] not on the device, or with
  /// [unsupported], not online either.
  void foundSpeech(String code, {bool unsupported = false}) {
    final notOnDevice = <String>{..._speechNotOnDevice, code};
    final none = <String>{..._speechUnsupported, if (unsupported) code};
    if (setEquals(notOnDevice, _speechNotOnDevice) &&
        setEquals(none, _speechUnsupported)) {
      return;
    }
    _speechNotOnDevice = Set<String>.unmodifiable(notOnDevice);
    _speechUnsupported = Set<String>.unmodifiable(none);
    notifyListeners();
  }

  /// Whether the learner has seen a script guide (#30, ADR-0016), by its
  /// `ScriptGuide.key`: a language's code, or the code and a script, such as
  /// `hi-perso-arabic`. The drill shows each once, before the first card in
  /// its script.
  bool hasSeenScriptGuide(String key) => _scriptGuidesSeen.contains(key);

  void markScriptGuideSeen(String key) {
    if (_scriptGuidesSeen.contains(key)) return;
    _scriptGuidesSeen = Set<String>.unmodifiable(<String>{
      ..._scriptGuidesSeen,
      key,
    });
    notifyListeners();
  }

  /// The ids of the learning resources the learner hid for good, on
  /// Languages I'm learning (#832).
  Set<String> get hiddenResources => _resourcesHidden;

  void hideResource(String id) {
    if (_resourcesHidden.contains(id)) return;
    _resourcesHidden = Set<String>.unmodifiable(<String>{
      ..._resourcesHidden,
      id,
    });
    notifyListeners();
  }

  /// Whether the learner folded [level] (its label, such as "A1") on
  /// [language]'s path on Decks (#465). Remembered per language.
  bool isLevelCollapsed(String language, String level) =>
      _collapsedLevels[language]?.contains(level) ?? false;

  void setLevelCollapsed(String language, String level, bool collapsed) {
    final was = _collapsedLevels[language] ?? const <String>{};
    if (was.contains(level) == collapsed) return;
    final next = Set<String>.of(was);
    collapsed ? next.add(level) : next.remove(level);
    _collapsedLevels = Map<String, Set<String>>.unmodifiable(
      <String, Set<String>>{
        ..._collapsedLevels,
        language: Set<String>.unmodifiable(next),
      }..removeWhere((_, levels) => levels.isEmpty),
    );
    notifyListeners();
  }

  /// The situations the learner chose for Today's card on [language] (#1145),
  /// by id, in the order they chose; the card shows the first six. Null until
  /// they choose: the card then shows the file's first six.
  List<String>? situationsShownOf(String language) =>
      _situationsShown[language];

  /// Keeps [ids] as [language]'s chosen situations, or with null forgets
  /// the choice (back to the default).
  void setSituationsShown(String language, List<String>? ids) {
    if (listEquals(_situationsShown[language], ids)) return;
    _situationsShown = Map<String, List<String>>.unmodifiable(
      <String, List<String>>{
        for (final MapEntry(:key, :value) in _situationsShown.entries)
          if (key != language) key: value,
        if (ids != null) language: List<String>.unmodifiable(ids),
      },
    );
    notifyListeners();
  }

  /// The badges earned in [scope] (a language code, or `*` for the app-wide
  /// ones) and the date each was first earned (#323). Kept so that an earned
  /// badge is never lost when a deck grows: the evaluator is given them as
  /// `earnedBefore`. Only ever added to, never taken away.
  Map<String, DateTime> achievementsEarnedOf(String scope) =>
      _achievementsEarned[scope] ?? const <String, DateTime>{};

  /// Adds the badges of [earned] to what [scope] keeps: a new id is added, a
  /// known one keeps the earlier of the two dates, and none is removed.
  void rememberAchievements(String scope, Map<String, DateTime> earned) {
    final kept = achievementsEarnedOf(scope);
    final next = Map<String, DateTime>.of(kept);
    for (final MapEntry(:key, :value) in earned.entries) {
      final at = value.toUtc();
      final before = next[key];
      if (before == null || at.isBefore(before)) next[key] = at;
    }
    if (mapEquals(next, kept)) return;
    _achievementsEarned = Map<String, Map<String, DateTime>>.unmodifiable(
      <String, Map<String, DateTime>>{
        ..._achievementsEarned,
        scope: Map<String, DateTime>.unmodifiable(next),
      },
    );
    _notifyOwnRecord();
  }

  /// The badges of [scope] the learner has been shown (#323), or null before
  /// they were first looked at: the badges already earned then are the past
  /// reviews' (decision 4), celebrated once and quietly.
  Set<String>? achievementsSeenOf(String scope) => _achievementsSeen[scope];

  /// Marks [ids] as shown in [scope]. An empty list still marks the scope as
  /// looked at.
  void markAchievementsSeen(String scope, Iterable<String> ids) {
    final kept = _achievementsSeen[scope];
    final next = <String>{...?kept, ...ids};
    if (kept != null && setEquals(kept, next)) return;
    _achievementsSeen = Map<String, Set<String>>.unmodifiable(
      <String, Set<String>>{
        ..._achievementsSeen,
        scope: Set<String>.unmodifiable(next),
      },
    );
    notifyListeners();
  }

  /// How [language]'s course reviews the words placement credited (#761),
  /// [PlacedReview.fallback] until the learner chooses.
  PlacedReview placedReviewOf(String language) =>
      _placedReview[language] ?? PlacedReview.fallback;

  void setPlacedReview(String language, PlacedReview choice) {
    if (placedReviewOf(language) == choice &&
        _placedReview.containsKey(language)) {
      return;
    }
    _placedReview = Map<String, PlacedReview>.unmodifiable(
      <String, PlacedReview>{..._placedReview, language: choice},
    );
    notifyListeners();
  }

  /// The moments, in whole seconds since the epoch, at which placement
  /// credited [language]'s words, as placement writes all its credit at once.
  Set<int> placedAtOf(String language) => _placedAt[language] ?? const <int>{};

  void addPlacedAt(String language, int seconds) {
    final was = _placedAt[language] ?? const <int>{};
    if (was.contains(seconds)) return;
    _placedAt = Map<String, Set<int>>.unmodifiable(<String, Set<int>>{
      ..._placedAt,
      language: Set<int>.unmodifiable(<int>{...was, seconds}),
    });
    notifyListeners();
  }

  /// The moments of [language]'s credit that carry a model stamp
  /// (`placed_by`): every credit Find my level writes from 0.9.2 on is
  /// stamped with the model that made it. Whether a stamp confirms the credit
  /// is `isConfirmedModel` (V3's and the older test's do; the model before V3
  /// does not), not the mere presence of a stamp.
  Set<int> placedByOf(String language) =>
      (_placedBy[language] ?? const <int, int>{}).keys.toSet();

  /// The model of each stamped moment of [language]'s credit
  /// (`kPlacementModel`, `kOlderPlacementModel`).
  Map<int, int> placedModelsOf(String language) =>
      _placedBy[language] ?? const <int, int>{};

  /// Stamps the credit of [language] made at [seconds] as made by [model]
  /// (`kPlacementModel`). `placed_at` keeps its own format, and an older app
  /// ignores this key.
  void stampPlacedBy(String language, int seconds, int model) {
    final was = _placedBy[language] ?? const <int, int>{};
    if (was[seconds] == model) return;
    _placedBy = Map<String, Map<int, int>>.unmodifiable(<String, Map<int, int>>{
      ..._placedBy,
      language: Map<int, int>.unmodifiable(<int, int>{...was, seconds: model}),
    });
    notifyListeners();
  }

  /// The moments of [language]'s credit the learner chose to keep at a Check
  /// again (`placement_kept`).
  Set<int> placementKeptOf(String language) =>
      _placementKept[language] ?? const <int>{};

  void keepPlacementMoments(String language, Iterable<int> seconds) {
    final was = _placementKept[language] ?? const <int>{};
    final next = <int>{...was, ...seconds};
    if (next.length == was.length) return;
    _placementKept = Map<String, Set<int>>.unmodifiable(<String, Set<int>>{
      ..._placementKept,
      language: Set<int>.unmodifiable(next),
    });
    notifyListeners();
  }

  /// The skills of [language] that Find my level has verified, by their names
  /// in a run (`read`, `hear`, `say`, `write`, `script`, `secondScript`):
  /// the learner showed the whole course up to B1 in each (wiki,
  /// Plan-Placement-V2, section 4.3). Never changes a skill's Leave, Know or
  /// Learn.
  Set<String> verifiedSkillsOf(String language) =>
      _verifiedSkills[language] ?? const <String>{};

  /// How sure the last Find my level run was of each skill it tested, by the
  /// skill's name in a run and the name of the label (`notSureYet`,
  /// `fairlySure`, `sure`, `verySure`, `verified`); empty until a run has
  /// been done. The learner sees words, never a number (wiki,
  /// Plan-Placement-V2, section 5.5).
  Map<String, String> skillLabelsOf(String language) =>
      _skillLabels[language] ?? const <String, String>{};

  /// Where the last Find my level run put each skill it placed in [language],
  /// by the skill's name in a run: the start unit, the 80% range and the
  /// confidence word. Empty until a V3 run has been done (an older run left
  /// only [skillLabelsOf]).
  Map<String, PlacementRange> placementRangesOf(String language) =>
      _placementRanges[language] ?? const <String, PlacementRange>{};

  /// Sets [language]'s placement ranges to [ranges].
  void setPlacementRanges(String language, Map<String, PlacementRange> ranges) {
    final was = _placementRanges[language] ?? const <String, PlacementRange>{};
    if (mapEquals(was, ranges)) return;
    final next = <String, Map<String, PlacementRange>>{..._placementRanges};
    if (ranges.isEmpty) {
      next.remove(language);
    } else {
      next[language] = Map<String, PlacementRange>.unmodifiable(ranges);
    }
    _placementRanges = Map<String, Map<String, PlacementRange>>.unmodifiable(
      next,
    );
    notifyListeners();
  }

  /// The version of the calibration profile ([PlacementProfile.version]) the
  /// last Find my level of [language] was made with, or null before one (and
  /// for a placement of an earlier version of the app): kept so that a
  /// placement can be told from the constants that made it.
  int? placementProfileOf(String language) => _placementProfiles[language];

  /// Records that [language]'s placement was made with profile [version].
  void setPlacementProfile(String language, int version) {
    if (_placementProfiles[language] == version) return;
    _placementProfiles = Map<String, int>.unmodifiable(<String, int>{
      ..._placementProfiles,
      language: version,
    });
    notifyListeners();
  }

  /// The outcome records of [language]'s placements (the last
  /// [kMaxOutcomes]), oldest first: what the corrections and the opt-in export
  /// read. Local only.
  List<PlacementOutcome> placementOutcomesOf(String language) =>
      _placementOutcomes[language] ?? const <PlacementOutcome>[];

  /// Every language's outcome records.
  Iterable<PlacementOutcome> get allPlacementOutcomes =>
      _placementOutcomes.values.expand((o) => o);

  /// Replaces [language]'s outcome records with [outcomes] (the last
  /// [kMaxOutcomes] are kept).
  void setPlacementOutcomes(String language, List<PlacementOutcome> outcomes) {
    final kept = outcomes.length > kMaxOutcomes
        ? outcomes.sublist(outcomes.length - kMaxOutcomes)
        : outcomes;
    final next = <String, List<PlacementOutcome>>{..._placementOutcomes};
    if (kept.isEmpty) {
      next.remove(language);
    } else {
      next[language] = List<PlacementOutcome>.unmodifiable(kept);
    }
    _placementOutcomes = Map<String, List<PlacementOutcome>>.unmodifiable(next);
    notifyListeners();
  }

  /// How far [language]'s profile has been moved by the learner's own
  /// reviews, from the default (0) toward the language's gated edge (1).
  /// Applied only after enough evidence, reversible by lowering it, never
  /// shown. 0 when there is none.
  double placementCorrectionOf(String language) =>
      _placementCorrection[language] ?? 0;

  void setPlacementCorrection(String language, double carefulness) {
    final c = carefulness.clamp(0.0, 1.0);
    if (placementCorrectionOf(language) == c) return;
    final next = <String, double>{..._placementCorrection};
    if (c == 0) {
      next.remove(language);
    } else {
      next[language] = c;
    }
    _placementCorrection = Map<String, double>.unmodifiable(next);
    notifyListeners();
  }

  /// Sets [language]'s skill labels to [labels].
  void setSkillLabels(String language, Map<String, String> labels) {
    final was = _skillLabels[language] ?? const <String, String>{};
    if (mapEquals(was, labels)) return;
    final next = <String, Map<String, String>>{..._skillLabels};
    if (labels.isEmpty) {
      next.remove(language);
    } else {
      next[language] = Map<String, String>.unmodifiable(labels);
    }
    _skillLabels = Map<String, Map<String, String>>.unmodifiable(next);
    notifyListeners();
  }

  /// Sets [language]'s verified skills to [skills].
  void setVerifiedSkills(String language, Set<String> skills) {
    final was = _verifiedSkills[language] ?? const <String>{};
    if (setEquals(was, skills)) return;
    final next = <String, Set<String>>{..._verifiedSkills};
    if (skills.isEmpty) {
      next.remove(language);
    } else {
      next[language] = Set<String>.unmodifiable(skills);
    }
    _verifiedSkills = Map<String, Set<String>>.unmodifiable(next);
    notifyListeners();
  }

  /// [language]'s paused Find my level run as the JSON `SavedPlacementRun`
  /// writes it, or null. Kept until the run ends or it is a week old.
  String? placementRunOf(String language) => _placementRuns[language];

  /// Saves [json] as [language]'s paused run, or drops it when null.
  void setPlacementRun(String language, String? json) {
    if (_placementRuns[language] == json) return;
    final next = <String, String>{..._placementRuns};
    if (json == null) {
      next.remove(language);
    } else {
      next[language] = json;
    }
    _placementRuns = Map<String, String>.unmodifiable(next);
    notifyListeners();
  }

  /// [language]'s paused review test as the JSON `SavedV3Run` writes it, or
  /// null (`review_runs`, wiki/Plan-Onboarding.md, section 7). It has a
  /// setting of its own so that it never meets a level test of the same
  /// language. Kept until the test ends or it is a week old.
  String? reviewTestRunOf(String language) => _reviewTestRuns[language];

  /// Saves [json] as [language]'s paused review test, or drops it when null.
  void setReviewTestRun(String language, String? json) {
    if (_reviewTestRuns[language] == json) return;
    final next = <String, String>{..._reviewTestRuns};
    if (json == null) {
      next.remove(language);
    } else {
      next[language] = json;
    }
    _reviewTestRuns = Map<String, String>.unmodifiable(next);
    notifyListeners();
  }

  /// Forgets what placement found for [language] (#861): the moments it
  /// credited words and their model stamps and kept moments, the skills it verified and their labels, a paused run,
  /// and the decks it marked placed. The course then asks for placement
  /// again ([placedAtOf] is empty). Other languages are not touched.
  void clearPlacement(String language) {
    _placedAt = _without(_placedAt, language);
    _placedBy = _without(_placedBy, language);
    _placementKept = _without(_placementKept, language);
    _verifiedSkills = _without(_verifiedSkills, language);
    _skillLabels = _without(_skillLabels, language);
    _placementRanges = _without(_placementRanges, language);
    _placementProfiles = _without(_placementProfiles, language);
    _placementOutcomes = _without(_placementOutcomes, language);
    _placementCorrection = _without(_placementCorrection, language);
    _placementRuns = _without(_placementRuns, language);
    _levelClashes = _without(_levelClashes, language);
    _placedDecks = Set<String>.unmodifiable(<String>{
      for (final id in _placedDecks)
        if (Abilities.languageOf(id) != language) id,
    });
    notifyListeners();
  }

  /// Puts [language]'s own settings back to what a language not yet set up
  /// has (#861): minutes a day, the scripts chosen, how credited words are
  /// reviewed, folded levels, facts shown, its voice. Which skills are
  /// learned, known or left is not a setting here and stays.
  void clearLanguageSettings(String language) {
    _dailyMinutes = _without(_dailyMinutes, language);
    _culture = _without(_culture, language);
    _dailyExtra = _without(_dailyExtra, language);
    _scriptsLearned = _without(_scriptsLearned, language);
    _collapsedLevels = _without(_collapsedLevels, language);
    _situationsShown = _without(_situationsShown, language);
    _placedReview = _without(_placedReview, language);
    _voices = _without(_voices, language);
    // The switches "Know it" turned off, and the ones off for it.
    _autoOff = _without(_autoOff, language);
    _offFor = Map<Skill, Set<String>>.unmodifiable(<Skill, Set<String>>{
      for (final MapEntry(:key, :value) in _offFor.entries)
        key: Set<String>.unmodifiable(<String>{
          for (final code in value)
            if (code != language) code,
        }),
    });
    _speechAlerted = Set<String>.unmodifiable(<String>{
      for (final code in _speechAlerted)
        if (code != language) code,
    });
    _noAlphabet = Set<String>.unmodifiable(<String>{
      for (final code in _noAlphabet)
        if (code != language) code,
    });
    _factsShown = Map<String, DateTime>.unmodifiable(<String, DateTime>{
      for (final MapEntry(:key, :value) in _factsShown.entries)
        if (!key.startsWith('$language/')) key: value,
    });
    notifyListeners();
  }

  /// Forgets the study time kept beside the review log for [language] on
  /// the days from [from] to [to], both included (all days when null), and
  /// the day of its last lesson when that falls in them (#861). The log's
  /// own hours go with its reviews.
  void clearStudyTime(String language, {DateTime? from, DateTime? to}) {
    final first = from == null ? null : _dayKey(from);
    final last = to == null ? null : _dayKey(to);
    bool inside(String day) =>
        (first == null || day.compareTo(first) >= 0) &&
        (last == null || day.compareTo(last) <= 0);
    Map<String, Map<String, V>> trimmed<V>(Map<String, Map<String, V>> all) {
      final days = all[language];
      if (days == null) return all;
      final kept = <String, V>{
        for (final MapEntry(:key, :value) in days.entries)
          if (!inside(key)) key: value,
      };
      final next = <String, Map<String, V>>{...all};
      kept.isEmpty ? next.remove(language) : next[language] = kept;
      return Map<String, Map<String, V>>.unmodifiable(next);
    }

    _teachTime = trimmed(_teachTime);
    _clockTime = trimmed(_clockTime);
    _finishedDays = trimmed(_finishedDays);
    _openedDays = trimmed(_openedDays);
    _studyTimeVersion++;
    final lesson = _lessonsDone[language];
    if (lesson != null && inside(_dayKey(lesson))) {
      _lessonsDone = _without(_lessonsDone, language);
    }
    notifyListeners();
  }

  static Map<String, V> _without<V>(Map<String, V> map, String key) =>
      map.containsKey(key)
      ? Map<String, V>.unmodifiable(<String, V>{...map}..remove(key))
      : map;

  /// Whether the reviewer unfolded [language] on Waiting for review (#471).
  /// Folded by default; what is unfolded is remembered.
  bool isWaitingLanguageOpen(String language) =>
      _waitingOpen.contains(language);

  void setWaitingLanguageOpen(String language, bool open) {
    if (_waitingOpen.contains(language) == open) return;
    final next = Set<String>.of(_waitingOpen);
    open ? next.add(language) : next.remove(language);
    _waitingOpen = Set<String>.unmodifiable(next);
    notifyListeners();
  }

  /// The languages, by code, whose "speech works only online" alert Today
  /// has shown (#233): it shows once per language.
  Set<String> get speechAlerted => _speechAlerted;

  bool hasSpeechAlert(String code) => _speechAlerted.contains(code);

  /// Records that the alert for [code] was shown.
  void markSpeechAlerted(String code) {
    if (_speechAlerted.contains(code)) return;
    _speechAlerted = Set<String>.unmodifiable(<String>{
      ..._speechAlerted,
      code,
    });
    notifyListeners();
  }

  /// Forgets what listens found, so that the next ones find out again.
  void forgetFoundSpeech() {
    if (_speechNotOnDevice.isEmpty && _speechUnsupported.isEmpty) return;
    _speechNotOnDevice = const <String>{};
    _speechUnsupported = const <String>{};
    notifyListeners();
  }

  /// When [skill] comes back after "Can't speak now" or "Can't listen now"
  /// (#89), or null if it is not paused.
  DateTime? pausedUntil(Skill skill) => _pausedUntil[skill];

  /// Whether [skill] is paused at [now].
  bool isPaused(Skill skill, DateTime now) =>
      _pausedUntil[skill]?.isAfter(now) ?? false;

  /// Pauses [skill] until [until]: an hour, from a drill's "Can't speak now"
  /// or "Can't listen now", or from Settings.
  void pause(Skill skill, {required DateTime until}) {
    _pausedUntil = Map<Skill, DateTime>.unmodifiable(<Skill, DateTime>{
      ..._pausedUntil,
      skill: until,
    });
    notifyListeners();
  }

  /// Ends a pause early.
  void resume(Skill skill) {
    if (!_pausedUntil.containsKey(skill)) return;
    _pausedUntil = Map<Skill, DateTime>.unmodifiable(
      Map<Skill, DateTime>.of(_pausedUntil)..remove(skill),
    );
    notifyListeners();
  }

  /// The languages, by code, [skill] is switched off for, while it stays on
  /// for the others (#89).
  Set<String> offFor(Skill skill) => _offFor[skill] ?? const <String>{};

  bool isOffFor(Skill skill, String code) => offFor(skill).contains(code);

  void setOffFor(Skill skill, String code, bool off) {
    final next = Set<String>.of(offFor(skill));
    off ? next.add(code) : next.remove(code);
    if (setEquals(next, offFor(skill))) return;
    _offFor = Map<Skill, Set<String>>.unmodifiable(<Skill, Set<String>>{
      ..._offFor,
      skill: Set<String>.unmodifiable(next),
    });
    notifyListeners();
  }

  /// Urdu is part of Hindustani since #623: a learner who said they know
  /// `ur` knows `hi` with its Perso-Arabic script read, at the rank Urdu
  /// had (or Hindustani's own, if that is better). Their answer for Urdu
  /// is dropped. Reading the stored `ur` again after this is a no-op.
  void _foldUrduIntoHindustani() {
    final urdu = _spokenLanguages.indexOf('ur');
    final answered = _scriptsRead.containsKey('ur');
    if (urdu < 0 && !answered) return;
    if (urdu >= 0) {
      final hindustani = _spokenLanguages.indexOf('hi');
      final next = List<String>.of(_spokenLanguages);
      if (hindustani < 0) {
        next[urdu] = 'hi';
      } else {
        next.removeAt(urdu);
        if (urdu < hindustani) {
          next.remove('hi');
          next.insert(urdu, 'hi');
        }
      }
      spokenLanguages = next;
    }
    final answers = Map<String, bool>.of(_scriptsRead);
    // Urdu's answer becomes the Perso-Arabic one; someone who knew Urdu has
    // not said they read Devanagari.
    final readUrdu = answers.remove('ur');
    answers.putIfAbsent('hi', () => false);
    if (readUrdu != null) answers['hi:perso_arabic'] = readUrdu;
    scriptsRead = answers;
  }

  /// Kashmiri and Sindhi name their script `perso_arabic`, not `arabic`
  /// (#959), which is their own, first script, so its answer is kept under
  /// the bare code (`SpokenLanguage.readKey`). An answer saved as `ks:arabic`
  /// or `sd:arabic` is read as that answer, unless one is kept already.
  /// Reading the stored answers again after this is a no-op.
  void _renameArabicOfKashmiriAndSindhi() {
    const codes = <String>['ks', 'sd'];
    if (!codes.any((code) => _scriptsRead.containsKey('$code:arabic'))) return;
    final answers = Map<String, bool>.of(_scriptsRead);
    for (final code in codes) {
      final old = answers.remove('$code:arabic');
      if (old != null) answers.putIfAbsent(code, () => old);
    }
    scriptsRead = answers;
  }

  /// Where [code] ranks among [spokenLanguages], from 0, or null.
  int? rankOf(String code) {
    final i = _spokenLanguages.indexOf(code);
    return i < 0 ? null : i;
  }

  /// The skills the learner has switched on. A skill that is switched on but
  /// whose feature is incoming still never enters a session.
  Set<Skill> get enabledSkills => _enabledSkills;

  bool isEnabled(Skill skill) => _enabledSkills.contains(skill);

  void setSkillEnabled(Skill skill, bool enabled) {
    final next = Set<Skill>.of(_enabledSkills);
    enabled ? next.add(skill) : next.remove(skill);
    if (setEquals(next, _enabledSkills)) return;
    _enabledSkills = Set<Skill>.unmodifiable(next);
    notifyListeners();
  }

  /// Whether the reading line shows under a non-Latin target.
  bool get showRomanisation => _showRomanisation;
  set showRomanisation(bool value) =>
      _set(_showRomanisation, value, (v) => _showRomanisation = v);

  /// Whether a word's IPA line, `/paːlu/`, shows where the deck gives one:
  /// on the teach card, under a word the question shows, with the answer
  /// once it is in, in passages and on the word sheet (ADR-0025, #533).
  bool get showIpa => _showIpa;
  set showIpa(bool value) => _set(_showIpa, value, (v) => _showIpa = v);

  /// Whether, with [showIpa] on, a word's IPA shows in the place of its
  /// transliteration, which then is not shown (#697). Has no effect while
  /// [showIpa] is off, and does not change what [showIpa] does.
  bool get ipaReplacesReading => _ipaReplacesReading;
  set ipaReplacesReading(bool value) =>
      _set(_ipaReplacesReading, value, (v) => _ipaReplacesReading = v);

  /// Sound for the whole app. Off, nothing is spoken, every speaker is
  /// greyed out, and listening is not drilled, as on a phone with no voice.
  bool get soundOn => _soundOn;
  set soundOn(bool value) => _set(_soundOn, value, (v) => _soundOn = v);

  /// Whether a card's word plays by itself as its speaker appears: as the
  /// card shows, or once it is answered where hearing it would give the
  /// answer away. Off by default; a long press on any speaker switches it.
  bool get autoplay => _autoplay;
  set autoplay(bool value) => _set(_autoplay, value, (v) => _autoplay = v);

  /// Whether a word tile of match pairs says its word when it is tapped
  /// (ADR-0032). Its own switch, on the match-pairs screen, and on by
  /// default: a match has no speaker, and early learners cannot tell
  /// minimal pairs apart by script or ISO letters. Independent of
  /// [autoplay]; [soundOn] still wins.
  bool get matchTapToHear => _matchTapToHear;
  set matchTapToHear(bool value) =>
      _set(_matchTapToHear, value, (v) => _matchTapToHear = v);

  /// How many times a speaker has been tapped to play while [autoplay] was
  /// off: every tenth says that a long press plays words automatically, so
  /// that those who tap it most hear of it. Not something the learner sets.
  int get speakerTaps => _speakerTaps;

  /// Counts a tap on a speaker, and returns the count.
  int countSpeakerTap() {
    _speakerTaps++;
    notifyListeners();
    return _speakerTaps;
  }

  /// Speech speed as a multiple of normal, 0.5–1.5, shown as "1.0×".
  double get speechRate => _speechRate;
  set speechRate(double value) => _set(
    _speechRate,
    value.clamp(minSpeechRate, maxSpeechRate).toDouble(),
    (v) => _speechRate = v,
  );

  /// [speechRate] in the units `TtsEngine.speak` takes: 0.0–1.0, where the
  /// engines treat 0.5 as normal speed. [slower] applies [slowerFactor].
  double ttsRate({bool slower = false}) =>
      (0.5 * _speechRate * (slower ? slowerFactor : 1)).clamp(0.0, 1.0);

  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) =>
      _set(_themeMode, value, (v) => _themeMode = v);

  /// The interface language the learner chose, or null to follow the phone's.
  Locale? get appLocale => _appLocale;
  set appLocale(Locale? value) =>
      _set(_appLocale, value, (v) => _appLocale = v);

  /// The interface language setup shows its screens in while it has not
  /// saved: what its first step chose. Never stored; the draft holds it.
  Locale? get heldLocale => _heldLocale;
  set heldLocale(Locale? value) =>
      _set(_heldLocale, value, (v) => _heldLocale = v);

  ThemeSeed get seed => _seed;
  set seed(ThemeSeed value) => _set(_seed, value, (v) => _seed = v);

  /// Wallpaper colours (Material You): the app's colours follow the phone's
  /// wallpaper where the phone gives a palette (Android 12 and later). Off by
  /// default, saved per profile and in the backup; a backup without it
  /// restores as off. It only applies while `AppState.wallpaper.available`.
  bool get dynamicColour => _dynamicColour;
  set dynamicColour(bool value) =>
      _set(_dynamicColour, value, (v) => _dynamicColour = v);

  bool get highContrast => _highContrast;
  set highContrast(bool value) =>
      _set(_highContrast, value, (v) => _highContrast = v);

  /// Black backgrounds whenever the app is dark: Dark, or System when the
  /// phone is dark. For OLED screens. Light ignores it.
  bool get pureBlack => _pureBlack;
  set pureBlack(bool value) => _set(_pureBlack, value, (v) => _pureBlack = v);

  /// "Vibrate on touch": buttons, pills and answers buzz a little. On by
  /// default (Plan-Haptics), and never drawn where the phone cannot vibrate.
  /// Per profile, like every setting, and in the backup: one saved before it
  /// existed has no key and restores as on.
  bool get haptics => _haptics;
  set haptics(bool value) => _set(_haptics, value, (v) => _haptics = v);

  /// A multiplier on target text in drills, 0.8–1.4. Menus follow the phone's
  /// own font size instead. Drills draw it no larger than keeps a card within
  /// a 1.4x total with the phone's own size (`cardTextScaleOf`, #505), and
  /// leave this value as saved.
  double get cardTextScale => _cardTextScale;
  set cardTextScale(double value) => _set(
    _cardTextScale,
    value.clamp(minCardTextScale, maxCardTextScale).toDouble(),
    (v) => _cardTextScale = v,
  );

  bool get reminder => _reminder;
  set reminder(bool value) => _set(_reminder, value, (v) => _reminder = v);

  TimeOfDay get reminderTime => _reminderTime;
  set reminderTime(TimeOfDay value) =>
      _set(_reminderTime, value, (v) => _reminderTime = v);

  /// Whether the app asks GitHub for a newer version once a day, at launch
  /// (ADR-0017). Off until the learner turns it on, since each check is a
  /// request to GitHub.
  bool get autoUpdateCheck => _autoUpdateCheck;
  set autoUpdateCheck(bool value) =>
      _set(_autoUpdateCheck, value, (v) => _autoUpdateCheck = v);

  /// Whether a skill is fitted again, in the background, once it has 10%
  /// more answers than at its last fit (ADR-0035). On
  /// by default (owner, 2026-10-09).
  bool get autoAdjust => _autoAdjust;
  set autoAdjust(bool value) =>
      _set(_autoAdjust, value, (v) => _autoAdjust = v);

  /// When a check last reached GitHub, and the newest version it found
  /// there, such as `0.2.0`. Like [factShownAt], not something the learner
  /// sets: kept so that a restart neither asks again within the day nor
  /// forgets that a newer version is out.
  DateTime? get lastUpdateCheck => _lastUpdateCheck;
  set lastUpdateCheck(DateTime? value) =>
      _setOwnRecord(_lastUpdateCheck, value, (v) => _lastUpdateCheck = v);

  String? get latestRelease => _latestRelease;
  set latestRelease(String? value) =>
      _setOwnRecord(_latestRelease, value, (v) => _latestRelease = v);

  /// The version whose APK was last downloaded to install, until a launch
  /// finds it installed and deletes the download. Not something the learner
  /// sets.
  String? get pendingUpdate => _pendingUpdate;
  set pendingUpdate(String? value) =>
      _setOwnRecord(_pendingUpdate, value, (v) => _pendingUpdate = v);

  /// The app version whose "What's new" the learner last had a chance to see
  /// (#944), such as `0.7.0`: written silently on a fresh install, and when
  /// the sheet is shown or skipped after an update. Null until then. Not
  /// something the learner sets. Kept per profile, like every setting.
  String? get lastSeenVersion => _lastSeenVersion;
  set lastSeenVersion(String? value) =>
      _setOwnRecord(_lastSeenVersion, value, (v) => _lastSeenVersion = v);

  /// Today's last skill-tile numbers as text, kept for the next launch
  /// (#875); see `TodaySummaries`. A cache, not a setting: it notifies
  /// [todaySummaryChanges] only, and [toStored] and a backup leave it out:
  /// the store keeps it in its own row.
  String? get todaySummary => _todaySummary.value;
  set todaySummary(String? value) => _todaySummary.value = value;

  /// Told when [todaySummary] changes, for the store to save it.
  Listenable get todaySummaryChanges => _todaySummary;

  /// The stored name of [todaySummary].
  static const String todaySummaryKey = 'today_summary';

  /// Setup not yet finished, as JSON ([SetupDraft]), or null. Like
  /// [todaySummary], it notifies [setupDraftChanges] only, and [toStored] and
  /// a backup leave it out: the store keeps it in its own row.
  String? get setupDraft => _setupDraft.value;
  set setupDraft(String? value) => _setupDraft.value = value;

  /// Told when [setupDraft] changes, for the store to save it and the home
  /// to follow it.
  Listenable get setupDraftChanges => _setupDraft;

  /// The stored name of [setupDraft].
  static const String setupDraftKey = 'setup_draft';

  /// Every setting as text, by its stored name. The names are permanent:
  /// renaming one resets it for everyone.
  Map<String, String> toStored() => <String, String>{
    // Every skill, a switched-off one marked with a !, so that a skill
    // added later can tell it was not known here (#98).
    // + says every skill this version knows is listed, on or marked !, so
    // that a skill added later reads as absent and keeps its default.
    'enabled_skills': [
      '+',
      for (final s in Skill.values) isEnabled(s) ? s.name : '!${s.name}',
    ].join(','),
    'show_romanisation': '$_showRomanisation',
    'show_ipa': '$_showIpa',
    'ipa_replaces_reading': '$_ipaReplacesReading',
    'sound_on': '$_soundOn',
    'autoplay': '$_autoplay',
    'match_tap_to_hear': '$_matchTapToHear',
    'speaker_taps': '$_speakerTaps',
    'speech_rate': '$_speechRate',
    'theme_mode': _themeMode.name,
    // Empty follows the phone.
    'app_locale': _appLocale?.languageCode ?? '',
    'seed': _seed.name,
    'dynamic_colour': '$_dynamicColour',
    'high_contrast': '$_highContrast',
    'pure_black': '$_pureBlack',
    'haptics': '$_haptics',
    'card_text_scale': '$_cardTextScale',
    'reminder': '$_reminder',
    'reminder_time': '${_reminderTime.hour}:${_reminderTime.minute}',
    'auto_update_check': '$_autoUpdateCheck',
    'auto_adjust': '$_autoAdjust',
    'last_update_check': '${_lastUpdateCheck?.millisecondsSinceEpoch ?? ''}',
    'latest_release': _latestRelease ?? '',
    'pending_update': _pendingUpdate ?? '',
    'last_seen_version': _lastSeenVersion ?? '',
    'spoken_languages': _spokenLanguages.join(','),
    'learning_languages': _learningLanguages.join(','),
    // Not chosen yet is empty, which an older version never wrote and
    // reads as All languages.
    'language_choice': _languageChoice ?? '',
    'progress_all': '$_progressAll',
    'placed_decks': (_placedDecks.toList()..sort()).join(','),
    'learning_chosen': '$_learningChosen',
    'speech_online': (_speechOnline.toList()..sort()).join(','),
    'no_alphabet': (_noAlphabet.toList()..sort()).join(','),
    'font_choices': jsonEncode(<String, String>{
      for (final MapEntry(:key, :value) in _fontChoices.entries)
        key: value.stored,
    }),
    'scripts_learned': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _scriptsLearned.entries)
        key: value.toList()..sort(),
    }),
    'speech_not_on_device': (_speechNotOnDevice.toList()..sort()).join(','),
    'speech_unsupported': (_speechUnsupported.toList()..sort()).join(','),
    'speech_alerted': (_speechAlerted.toList()..sort()).join(','),
    'script_guides_seen': (_scriptGuidesSeen.toList()..sort()).join(','),
    'resources_hidden': (_resourcesHidden.toList()..sort()).join(','),
    'placed_review': jsonEncode(<String, String>{
      for (final MapEntry(:key, :value) in _placedReview.entries)
        key: value.name,
    }),
    'placed_at': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _placedAt.entries)
        key: value.toList()..sort(),
    }),
    'placed_by': jsonEncode(<String, Map<String, int>>{
      for (final MapEntry(:key, :value) in _placedBy.entries)
        key: <String, int>{
          for (final MapEntry(key: second, value: model) in value.entries)
            '$second': model,
        },
    }),
    'placement_kept': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _placementKept.entries)
        key: value.toList()..sort(),
    }),
    'verified_skills': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _verifiedSkills.entries)
        key: value.toList()..sort(),
    }),
    'skill_labels': jsonEncode(_skillLabels),
    'placement_profile': jsonEncode(_placementProfiles),
    'placement_outcomes': jsonEncode(<String, Object?>{
      for (final e in _placementOutcomes.entries)
        e.key: <Object?>[for (final o in e.value) o.toJson()],
    }),
    'placement_correction': jsonEncode(_placementCorrection),
    'skill_ranges': jsonEncode(<String, Map<String, Object?>>{
      for (final MapEntry(:key, :value) in _placementRanges.entries)
        key: <String, Object?>{
          for (final MapEntry(key: skill, value: range) in value.entries)
            skill: range.toJson(),
        },
    }),
    'placement_runs': jsonEncode(_placementRuns),
    'review_runs': jsonEncode(_reviewTestRuns),
    'collapsed_levels': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _collapsedLevels.entries)
        key: value.toList()..sort(),
    }),
    'situations_shown': jsonEncode(_situationsShown),
    'achievements_earned': jsonEncode(<String, Map<String, String>>{
      for (final MapEntry(:key, :value) in _achievementsEarned.entries)
        key: <String, String>{
          for (final MapEntry(key: id, value: at) in value.entries)
            id: at.toUtc().toIso8601String(),
        },
    }),
    'achievements_seen': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _achievementsSeen.entries)
        key: value.toList()..sort(),
    }),
    'waiting_open': (_waitingOpen.toList()..sort()).join(','),
    'paused_until': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _pausedUntil.entries)
        key.name: value.millisecondsSinceEpoch,
    }),
    'off_for': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _offFor.entries)
        if (value.isNotEmpty) key.name: value.toList()..sort(),
    }),
    'facts_shown': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _factsShown.entries)
        key: value.millisecondsSinceEpoch,
    }),
    'lessons_done': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _lessonsDone.entries)
        key: value.millisecondsSinceEpoch,
    }),
    'daily_minutes': jsonEncode(_dailyMinutes),
    'daily_extra': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _dailyExtra.entries)
        key: <int>[value.day.millisecondsSinceEpoch, value.minutes],
    }),
    'teach_time': jsonEncode(_teachTime),
    'clock_time': jsonEncode(_clockTime),
    'finished_days': jsonEncode(_finishedDays),
    'opened_days': jsonEncode(_openedDays),
    'review_decks': '$_reviewDecks',
    'adult_content': '$_adultContent',
    'catalog_mode': _catalogMode ?? '',
    'culture_by_language': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _culture.entries)
        key: value.toJson(),
    }),
    'tts_voices': jsonEncode(_voices),
    'rater_code': _raterCode ?? '',
    'reviewer_key': _reviewerKey ?? '',
    'review_intro_shown': '$_reviewIntroShown',
    'review_wish': '$_reviewWish',
    'review_tests': reviewTestsToStored(_reviewTests),
    'intros': _intros.toStored(),
    'review_run': _reviewRun ?? '',
    'reviewer_checks': _reviewerChecks ?? '',
    'reviews': _reviews.toJson(),
    'review_questions_per_day': '$_questionsPerDay',
    'review_questions': _questions.toJson(),
    // Not chosen yet is "default"; chosen, the codes, which may be none.
    'review_languages': switch (_reviewLanguages) {
      null => 'default',
      final codes => (codes.toList()..sort()).join(','),
    },
    // Not chosen yet is "default", like review_languages.
    'review_pairs': switch (_reviewPairs) {
      null => 'default',
      final keys => (keys.toList()..sort()).join(','),
    },
    // Not chosen yet is "default", like review_pairs.
    'fact_languages': switch (_factLanguages) {
      null => 'default',
      final codes => (codes.toList()..sort()).join(','),
    },
    'scripts_read': jsonEncode(_scriptsRead),
    'language_skills': jsonEncode(_languageSkills),
    'language_levels': jsonEncode(_languageLevels),
    'stopped_courses': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _stoppedCourses.entries)
        key: value.toList()..sort(),
    }),
    'auto_off': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _autoOff.entries)
        key: value.toList()..sort(),
    }),
    'level_clash': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _levelClashes.entries)
        key: <String, Object>{
          'skill': value.skill,
          'said': value.said,
          'found': value.found,
        },
    }),
    'latin_known_done': '$_latinKnownDone',
    'placement_offers': _placementOffers.join(','),
    'course_natives': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _courseNatives.entries)
        key: <String, Object>{
          'native': value.native,
          'offered': value.offered.toList()..sort(),
        },
    }),
    'explaining_language': _explainingLanguage,
    'course_explaining': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _courseUses.entries)
        key: <String, Object>{
          'use': value.use,
          'next': ?value.next,
          'offered': value.offered.toList()..sort(),
        },
    }),
    'language_model': _languageModel,
    'explaining_app_asked': _explainingAppAsked,
  };

  /// Applies [stored], as [toStored] wrote it, through the setters, so that
  /// ranges are clamped. A missing or unreadable value keeps its current
  /// setting.
  void restore(Map<String, String> stored) {
    T? pick<T>(String name, T? Function(String) parse) {
      final text = stored[name];
      return text == null ? null : parse(text);
    }

    bool? flag(String t) => bool.tryParse(t);
    E? named<E extends Enum>(List<E> values, String t) => values.asNameMap()[t];

    if (pick('enabled_skills', (t) => t.split(',')) case final names?) {
      // A skill added since these were stored keeps its default, rather
      // than reading as switched off. Each skill is listed, a switched-off
      // one marked !, after a +. A list with neither is from before reading
      // (#98), and knew every skill but reading.
      final marked = names.any((name) => name == '+' || name.startsWith('!'));
      for (final skill in Skill.values) {
        if (names.contains(skill.name)) {
          setSkillEnabled(skill, true);
        } else if (skill.hasSwitch &&
            (names.contains('!${skill.name}') ||
                (!marked && skill != Skill.reading))) {
          // An activity with no switch is always asked (#243, Decision 9):
          // a stored off for it reads as on.
          setSkillEnabled(skill, false);
        }
      }
    }
    if (pick('show_romanisation', flag) case final v?) showRomanisation = v;
    if (pick('show_ipa', flag) case final v?) showIpa = v;
    if (pick('ipa_replaces_reading', flag) case final v?) {
      ipaReplacesReading = v;
    }
    // Settings has no Sound switch any more (#243, Decision 9): Sound off was
    // a way to skip listening, so a stored off reads as Heard words off. The
    // key stays readable and is written as on from now.
    if (pick('sound_on', flag) case false) {
      setSkillEnabled(Skill.listening, false);
    }
    if (pick('autoplay', flag) case final v?) autoplay = v;
    if (pick('match_tap_to_hear', flag) case final v?) matchTapToHear = v;
    if (pick('speaker_taps', int.tryParse) case final v? when v >= 0) {
      _set(_speakerTaps, v, (n) => _speakerTaps = n);
    }
    if (pick('speech_rate', _parseFinite) case final v?) speechRate = v;
    if (pick('theme_mode', (t) => named(ThemeMode.values, t)) case final v?) {
      themeMode = v;
    }
    if (pick('app_locale', (t) => t) case final v?) {
      appLocale = v.isEmpty ? null : Locale(v);
    }
    if (pick('seed', (t) => named(ThemeSeed.values, t)) case final v?) {
      seed = v;
    }
    if (pick('dynamic_colour', flag) case final v?) dynamicColour = v;
    if (pick('high_contrast', flag) case final v?) highContrast = v;
    if (pick('pure_black', flag) case final v?) pureBlack = v;
    if (pick('haptics', flag) case final v?) haptics = v;
    if (pick('card_text_scale', _parseFinite) case final v?) {
      cardTextScale = v;
    }
    if (pick('reminder', flag) case final v?) reminder = v;
    if (pick('reminder_time', _parseTime) case final v?) reminderTime = v;
    if (pick('auto_update_check', flag) case final v?) autoUpdateCheck = v;
    if (pick('auto_adjust', flag) case final v?) autoAdjust = v;
    if (pick('last_update_check', int.tryParse) case final v?) {
      lastUpdateCheck = DateTime.fromMillisecondsSinceEpoch(v);
    }
    if (pick('latest_release', (t) => parseVersion(t) == null ? null : t)
        case final v?) {
      latestRelease = v;
    }
    if (pick('pending_update', (t) => parseVersion(t) == null ? null : t)
        case final v?) {
      pendingUpdate = v;
    }
    if (pick('last_seen_version', (t) => parseVersion(t) == null ? null : t)
        case final v?) {
      lastSeenVersion = v;
    }
    if (pick(todaySummaryKey, (t) => t.isEmpty ? null : t) case final v?) {
      _todaySummary.value = v;
    }
    if (pick(setupDraftKey, (t) => t.isEmpty ? null : t) case final v?) {
      _setupDraft.value = v;
    }
    if (pick('facts_shown', _parseShown) case final v?) {
      _factsShown = Map<String, DateTime>.unmodifiable(v);
      notifyListeners();
    }
    if (pick('lessons_done', _parseShown) case final v?) {
      _lessonsDone = Map<String, DateTime>.unmodifiable(v);
      notifyListeners();
    }
    if (pick('daily_minutes', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) && value is int) {
          setDailyMinutes(key, value);
        }
      }
    }
    if (pick('daily_extra', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) &&
            value is List &&
            value.length == 2 &&
            value[0] is int &&
            value[1] is int) {
          setDailyExtra(
            key,
            value[1] as int,
            DateTime.fromMillisecondsSinceEpoch(value[0] as int),
          );
        }
      }
    }
    if (pick('teach_time', _parseJsonMap) case final v?) {
      final read = <String, Map<String, List<int>>>{};
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        final days = <String, List<int>>{};
        for (final MapEntry(key: day, value: tally) in value.entries) {
          if (day is String &&
              tally is List &&
              tally.length == 2 &&
              tally[0] is int &&
              tally[1] is int) {
            days[day] = <int>[tally[0] as int, tally[1] as int];
          }
        }
        read[key] = days;
      }
      _teachTime = Map<String, Map<String, List<int>>>.unmodifiable(read);
      notifyListeners();
    }
    // By language and day, a whole number each.
    Map<String, Map<String, int>> byDay(Map<String, Object?> stored) {
      final read = <String, Map<String, int>>{};
      for (final MapEntry(:key, :value) in stored.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        read[key] = <String, int>{
          for (final MapEntry(key: day, value: count) in value.entries)
            if (day is String && count is int) day: count,
        };
      }
      return Map<String, Map<String, int>>.unmodifiable(read);
    }

    if (pick('clock_time', _parseJsonMap) case final v?) {
      _clockTime = byDay(v);
      _studyTimeVersion++;
      notifyListeners();
    }
    if (pick('finished_days', _parseJsonMap) case final v?) {
      _finishedDays = byDay(v);
      _studyTimeVersion++;
      notifyListeners();
    }
    if (pick('opened_days', _parseJsonMap) case final v?) {
      _openedDays = byDay(v);
      notifyListeners();
    }
    if (pick('spoken_languages', (t) => t) case final v?) {
      spokenLanguages = <String>[
        for (final code in v.split(','))
          if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) code,
      ];
    }
    if (pick('learning_languages', (t) => t) case final v?) {
      learningLanguages = <String>[
        for (final code in v.split(','))
          if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) code,
      ];
    }
    // After the languages learned, so that one no longer learned is not
    // shown. Missing, as from before #461, it is unchosen: the first.
    if (pick('language_choice', (t) => t) case final v?) {
      final learning = _learningLanguages;
      if (v == LanguageChoice.all) {
        // All chosen before #528, when it was every screen's: the bar
        // shows the first language, and Progress's All starts on (owner,
        // 2026-10-16: "On for them"). A stored progress_all, read below,
        // wins.
        languageChoice = null;
        progressAll = true;
      } else {
        languageChoice =
            v.isEmpty ||
                !LanguageChoice.isValid(v) ||
                (learning.isNotEmpty && !learning.contains(v))
            ? null
            : v;
      }
    }
    if (pick('learning_chosen', flag) case final v?) learningChosen = v;
    if (pick('progress_all', flag) case final v?) progressAll = v;
    if (pick('paused_until', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        final skill = Skill.values.asNameMap()[key];
        if (skill != null && value is int) {
          pause(skill, until: DateTime.fromMillisecondsSinceEpoch(value));
        }
      }
    }
    if (pick('off_for', _parseJsonMap) case final v?) {
      // In place of what is held: a backup with none switched off switches
      // none off.
      for (final skill in Skill.values) {
        final codes = v[skill.name];
        final off = <String>{
          if (codes is List)
            for (final code in codes)
              if (code is String && _languageCode.hasMatch(code)) code,
        };
        for (final code in <String>{...offFor(skill), ...off}) {
          setOffFor(skill, code, off.contains(code));
        }
      }
    }
    if (pick('speech_online', (t) => t) case final v?) {
      for (final code in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
          allowOnlineSpeech(code, true);
        }
      }
    }
    if (pick('speech_alerted', (t) => t) case final v?) {
      for (final code in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) markSpeechAlerted(code);
      }
    }
    if (pick('no_alphabet', (t) => t) case final v?) {
      for (final code in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
          setLearnsAlphabet(code, false);
        }
      }
    }
    // After no_alphabet: a backup from before several scripts has only that,
    // and the default follows from it.
    if (pick('scripts_learned', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) && value is List) {
          setScriptsLearned(key, <String>{
            for (final script in value)
              if (script is String && RegExp(r'^[a-z_]+$').hasMatch(script))
                script,
          });
        }
      }
    }
    if (pick('font_choices', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        final choice = value is String ? FontChoice.parse(value) : null;
        if (RegExp(r'^[a-z]+(?:_[a-z]+)*$').hasMatch(key) && choice != null) {
          setFontChoice(key, choice);
        }
      }
    }
    if (pick('script_guides_seen', (t) => t) case final v?) {
      for (final key in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}(?:-[a-z]+)*$').hasMatch(key)) {
          markScriptGuideSeen(key);
        }
      }
    }
    if (pick('resources_hidden', (t) => t) case final v?) {
      for (final id in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}-res-[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(id)) {
          hideResource(id);
        }
      }
    }
    if (pick('waiting_open', (t) => t) case final v?) {
      for (final code in v.split(',')) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
          setWaitingLanguageOpen(code, true);
        }
      }
    }
    if (pick('placed_review', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! String) {
          continue;
        }
        if (PlacedReview.parse(value) case final choice?) {
          setPlacedReview(key, choice);
        }
      }
    }
    if (pick('placed_at', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        for (final seconds in value) {
          if (seconds is int) addPlacedAt(key, seconds);
        }
      }
    }
    if (pick('placed_by', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        for (final MapEntry(key: second, value: model) in value.entries) {
          final seconds = second is String ? int.tryParse(second) : null;
          if (seconds != null && model is int) {
            stampPlacedBy(key, seconds, model);
          }
        }
      }
    }
    if (pick('placement_kept', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        keepPlacementMoments(key, <int>[
          for (final seconds in value)
            if (seconds is int) seconds,
        ]);
      }
    }
    if (pick('verified_skills', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        setVerifiedSkills(key, <String>{
          for (final name in value)
            if (name is String && RegExp(r'^[a-zA-Z]+$').hasMatch(name)) name,
        });
      }
    }
    if (pick('skill_labels', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        setSkillLabels(key, <String, String>{
          for (final MapEntry(key: name, value: label) in value.entries)
            if (name is String &&
                label is String &&
                RegExp(r'^[a-zA-Z]+$').hasMatch(name) &&
                RegExp(r'^[a-zA-Z]+$').hasMatch(label))
              name: label,
        });
      }
    }
    // Read tolerantly: anything that is not a range is skipped, and a
    // settings map without the key (an older backup) has no ranges.
    if (pick('skill_ranges', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        final ranges = <String, PlacementRange>{};
        for (final MapEntry(key: name, value: raw) in value.entries) {
          final range = PlacementRange.fromJson(raw);
          if (name is String &&
              RegExp(r'^[a-zA-Z]+$').hasMatch(name) &&
              range != null) {
            ranges[name] = range;
          }
        }
        setPlacementRanges(key, ranges);
      }
    }
    if (pick('placement_profile', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) &&
            value is int &&
            value > 0) {
          setPlacementProfile(key, value);
        }
      }
    }
    // Read tolerantly: a record that is not one is skipped.
    if (pick('placement_outcomes', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        setPlacementOutcomes(key, <PlacementOutcome>[
          for (final o in value) ?PlacementOutcome.fromJson(o),
        ]);
      }
    }
    if (pick('placement_correction', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) && value is num) {
          setPlacementCorrection(key, value.toDouble());
        }
      }
    }
    if (pick('placement_runs', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) && value is String) {
          setPlacementRun(key, value);
        }
      }
    }
    if (pick('review_runs', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) && value is String) {
          setReviewTestRun(key, value);
        }
      }
    }
    if (pick('collapsed_levels', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        for (final level in value) {
          if (level is String && level.isNotEmpty) {
            setLevelCollapsed(key, level, true);
          }
        }
      }
    }
    if (pick('situations_shown', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! List) continue;
        final ids = <String>[
          for (final id in value)
            if (id is String && id.isNotEmpty) id,
        ];
        // An empty list is no choice: the card would have no buttons.
        if (ids.isNotEmpty) setSituationsShown(key, ids);
      }
    }
    final achievementScope = RegExp(r'^([a-z]{2,3}|\*)$');
    final achievementId = RegExp(r'^[a-z0-9-]+$');
    if (pick('achievements_earned', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!achievementScope.hasMatch(key) || value is! Map) continue;
        final earned = <String, DateTime>{};
        for (final MapEntry(key: id, value: text) in value.entries) {
          if (id is! String || !achievementId.hasMatch(id)) continue;
          if (text is! String) continue;
          final at = DateTime.tryParse(text);
          if (at != null) earned[id] = at;
        }
        rememberAchievements(key, earned);
      }
    }
    if (pick('achievements_seen', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!achievementScope.hasMatch(key) || value is! List) continue;
        markAchievementsSeen(key, <String>[
          for (final id in value)
            if (id is String && achievementId.hasMatch(id)) id,
        ]);
      }
    }
    for (final (name, unsupported) in <(String, bool)>[
      ('speech_not_on_device', false),
      ('speech_unsupported', true),
    ]) {
      if (pick(name, (t) => t) case final v?) {
        for (final code in v.split(',')) {
          if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
            foundSpeech(code, unsupported: unsupported);
          }
        }
      }
    }
    if (pick('review_decks', flag) case final v?) reviewDecks = v;
    if (pick('adult_content', flag) case final v?) adultContent = v;
    if (pick('catalog_mode', (t) => t) case final v?) {
      catalogMode = v.isEmpty ? null : v;
    }
    if (pick('tts_voices', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(key) &&
            value is String &&
            value.isNotEmpty) {
          chooseVoice(key, value);
        }
      }
    }
    if (pick('rater_code', RaterCode.tryParse) case final v?) {
      raterCode = '$v';
    }
    if (pick('reviewer_key', (t) => t) case final v?) {
      reviewerKey = v.isEmpty ? null : v;
    }
    if (pick('review_intro_shown', flag) case final v?) reviewIntroShown = v;
    if (pick('review_wish', flag) case final v?) reviewWish = v;
    if (pick('review_tests', tryParseReviewTests) case final v?) {
      reviewTests = v;
    }
    if (pick('intros', Intros.tryParse) case final v?) intros = v;
    if (pick('review_run', (t) => t) case final v?) {
      reviewRun = v.isEmpty ? null : v;
    }
    if (pick('reviewer_checks', (t) => t) case final v?) {
      reviewerChecks = v.isEmpty ? null : v;
    }
    if (pick('reviews', Reviews.fromJson) case final v?) reviews = v;
    if (pick('review_questions_per_day', int.tryParse) case final v?) {
      reviewQuestionsPerDay = v;
    }
    if (pick('review_questions', QuestionLog.fromJson) case final v?) {
      reviewQuestions = v;
    }
    if (pick('review_languages', (t) => t) case final v?) {
      final code = RegExp(r'^[a-z]{2,3}$');
      reviewLanguages = v == 'default'
          ? null
          : <String>{
              for (final c in v.split(','))
                if (code.hasMatch(c)) c,
            };
    }
    if (pick('review_pairs', (t) => t) case final v?) {
      reviewPairs = v == 'default'
          ? null
          : <String>{
              for (final k in v.split(','))
                if (ReviewPair.parse(k) != null) k,
            };
    }
    if (pick('fact_languages', (t) => t) case final v?) {
      final code = RegExp(r'^[a-z]{2,3}$');
      final codes = <String>{
        for (final c in v.split(','))
          if (code.hasMatch(c)) c,
      };
      factLanguages = v == 'default' || codes.isEmpty ? null : codes;
    }
    if (pick('scripts_read', _parseJsonMap) case final v?) {
      scriptsRead = <String, bool>{
        for (final MapEntry(:key, :value) in v.entries)
          if (readKeyPattern.hasMatch(key) && value is bool) key: value,
      };
    }
    if (pick('language_skills', _parseJsonMap) case final v?) {
      for (final MapEntry(:key, :value) in v.entries) {
        if (!RegExp(r'^[a-z]{2,3}$').hasMatch(key) || value is! Map) continue;
        final skills = LanguageSkills.fromStored(<String, Object?>{
          for (final e in value.entries)
            if (e.key is String) e.key as String: e.value,
        }).toStored();
        // An entry that reads as nothing but held keys is unreadable: it is
        // not restored as Leave.
        if (skills.isEmpty && value.isNotEmpty) continue;
        setLanguageSkills(key, skills);
      }
    }
    if (pick('language_levels', _parseJsonMap) case final v?) {
      _restoreLevels(v);
    }
    if (pick('stopped_courses', _parseJsonMap) case final v?) {
      final code = RegExp(r'^[a-z]{2,3}$');
      _stoppedCourses = Map<String, Set<String>>.unmodifiable(
        <String, Set<String>>{
          for (final MapEntry(:key, :value) in v.entries)
            if (code.hasMatch(key) && value is List)
              key: Set<String>.unmodifiable(<String>{
                for (final id in value)
                  if (id is String && SkillKey.parse(id) != null) id,
              }),
        },
      );
      notifyListeners();
    }
    if (pick('auto_off', _parseJsonMap) case final v?) {
      _autoOff = _skillsIn(v);
      notifyListeners();
    }
    if (pick('level_clash', _parseJsonMap) case final v?) {
      final code = RegExp(r'^[a-z]{2,3}$');
      bool level(Object? n) => n is int && n >= 0 && n <= 3;
      _levelClashes = Map<String, LevelClash>.unmodifiable(<String, LevelClash>{
        for (final MapEntry(:key, :value) in v.entries)
          if (code.hasMatch(key) && value is Map)
            if (value['skill'] case final String skill
                when SkillKey.parse(skill) != null &&
                    level(value['said']) &&
                    level(value['found']))
              key: (
                skill: skill,
                said: value['said'] as int,
                found: value['found'] as int,
              ),
      });
      notifyListeners();
    }
    if (pick('latin_known_done', flag) case final v?) latinKnownDone = v;
    if (pick('placement_offers', (t) => t) case final v?) {
      placementOffers = <String>[
        for (final code in v.split(','))
          if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) code,
      ];
    }
    _foldUrduIntoHindustani();
    _renameArabicOfKashmiriAndSindhi();
    if (pick('course_natives', _parseJsonMap) case final v?) {
      final code = RegExp(r'^[a-z]{2,3}$');
      for (final MapEntry(:key, :value) in v.entries) {
        if (!code.hasMatch(key) || value is! Map) continue;
        final native = value['native'];
        final offered = value['offered'];
        if (native is! String || !code.hasMatch(native)) continue;
        setCourseNative(
          key,
          native,
          offered: <String>[
            if (offered is List)
              for (final c in offered)
                if (c is String && code.hasMatch(c)) c,
          ],
        );
      }
    }
    if (pick('explaining_language', (t) => t) case final v?) {
      explainingLanguage = v;
    }
    if (pick('course_explaining', _parseJsonMap) case final v?) {
      _restoreUses(v);
    }
    if (pick('language_model', (t) => t) case final v?) languageModel = v;
    if (pick('explaining_app_asked', (t) => t) case final v?) {
      explainingAppAsked = v;
    }
    if (pick('placed_decks', (t) => t) case final v?) {
      placedDecks = <String>{
        for (final id in v.split(','))
          if (RegExp(r'^[a-z0-9-]+$').hasMatch(id)) id,
      };
    }
    _restoreCulture(stored);
  }

  /// The stored `language_levels`, in place of those held: a backup that has
  /// none leaves none, so that the migration runs on what it brings.
  void _restoreLevels(Map<String, Object?> stored) {
    final restored = <String, Map<String, int>>{
      for (final MapEntry(:key, :value) in stored.entries)
        if (_languageCode.hasMatch(key) && value is Map)
          key: Map<String, int>.unmodifiable(levelsFromStored(value)),
    };
    if (restored.isEmpty && _languageLevels.isEmpty) return;
    _languageLevels = Map<String, Map<String, int>>.unmodifiable(restored);
    notifyListeners();
  }

  /// Restores the per-language culture options. A store that has the map reads
  /// it, each entry tolerant of a missing key. One from before they were per
  /// language holds the global values: they are copied to every language
  /// the profile has (one with skills, or one it learns), and a language added
  /// later starts from the defaults. The old keys are never written again, and
  /// the old `hide_above_level`, `culture_above_support` and
  /// `culture_per_unit` are ignored.
  void _restoreCulture(Map<String, String> stored) {
    final code = RegExp(r'^[a-z]{2,3}$');
    final text = stored['culture_by_language'];
    final map = text == null ? null : _parseJsonMap(text);
    if (map != null) {
      for (final MapEntry(:key, :value) in map.entries) {
        if (code.hasMatch(key) && value is Map) {
          setCultureFor(key, CultureOptions.fromJson(value));
        }
      }
      return;
    }
    bool? old(String name) => bool.tryParse(stored[name] ?? '');
    final items = old('culture_items');
    final counts = old('culture_counts');
    final creators = old('culture_creators');
    if (items == null && counts == null && creators == null) return;
    const base = CultureOptions.defaults;
    final carried = CultureOptions(
      items: items ?? base.items,
      counts: counts ?? base.counts,
      creators: creators ?? base.creators,
    );
    for (final language in <String>{
      ...languagesWithSkills,
      ..._learningLanguages,
    }) {
      setCultureFor(language, carried);
    }
  }

  static TimeOfDay? _parseTime(String text) {
    final parts = text.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  static Map<String, DateTime>? _parseShown(String text) {
    try {
      final map = jsonDecode(text);
      if (map is! Map) return null;
      return <String, DateTime>{
        for (final MapEntry(:key, :value) in map.entries)
          if (key is String && value is int)
            key: DateTime.fromMillisecondsSinceEpoch(value),
      };
    } on FormatException {
      return null;
    }
  }

  static Map<String, Object?>? _parseJsonMap(String text) {
    try {
      final map = jsonDecode(text);
      return map is Map<String, Object?> ? map : null;
    } on FormatException {
      return null;
    }
  }

  static double? _parseFinite(String text) {
    final value = double.tryParse(text);
    return value != null && value.isFinite ? value : null;
  }

  void _set<T>(T current, T next, void Function(T) assign) {
    if (current == next) return;
    assign(next);
    notifyListeners();
  }

  /// Whether the notification being sent is of one of the app's own records:
  /// the day a fact was shown ([markFactShown]), the badges earned
  /// ([rememberAchievements]), the update check's answers
  /// ([lastUpdateCheck], [latestRelease], [pendingUpdate]) and the version
  /// whose news was seen ([lastSeenVersion]). The learner sets none of them
  /// and no practice queue, count or path reads one, so what is kept of
  /// those stays good (wiki Plan-Refactor, batch 2). It is stored and told
  /// to every listener like any other setting.
  ///
  /// Only a setting read by nothing that `AppState` keeps for a queue may
  /// notify this way: a value kept too long would show a stale count.
  bool get notifyingOwnRecord => _notifyingOwnRecord;
  bool _notifyingOwnRecord = false;
  bool _ownRecordNext = false;

  void _notifyOwnRecord() {
    _ownRecordNext = true;
    notifyListeners();
  }

  /// Every notification passes here, so that [notifyingOwnRecord] is true
  /// only while an own record's is sent: a setting a listener changes
  /// meanwhile notifies as any setting does, and the record's own
  /// notification then carries on as it was.
  @override
  void notifyListeners() {
    final outer = _notifyingOwnRecord;
    _notifyingOwnRecord = _ownRecordNext;
    _ownRecordNext = false;
    try {
      super.notifyListeners();
    } finally {
      _notifyingOwnRecord = outer;
    }
  }

  void _setOwnRecord<T>(T current, T next, void Function(T) assign) {
    if (current == next) return;
    assign(next);
    _notifyOwnRecord();
  }
}

/// How many placements' outcome records a language keeps.
const int kMaxOutcomes = 20;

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
