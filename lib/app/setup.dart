/// Setup's answers (wiki/Plan-Language-Selection.md, Setup; the mockup
/// `language-selection`): what they start from, what they mean to the rest of
/// the app, and writing them at Start or, when setup is gone through again, at
/// Save. Before that nothing is written but the draft (`setup_draft`) and the
/// interface language its screens are shown in.
library;

import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../core/data/spoken_languages.dart';
import '../core/decks/deck_index.dart';
import '../core/languages/explaining.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/languages/setup_draft.dart';
import '../core/onboarding/intros.dart';
import '../core/onboarding/review_rules.dart';
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'invitations.dart';
import 'language_skills.dart';
import 'learner_reading.dart';
import 'skill.dart';

/// What holds the button of a step.
enum SetupWait {
  /// No app language tapped.
  app,

  /// The list of courses is coming, or could not be had.
  listing,
  listFailed,

  /// No language to explain lessons chosen.
  read,

  /// Every language is answered and none can explain: "Yes" is left.
  yes,

  /// A course's question is open.
  answer,

  /// Nothing to learn chosen.
  learn,
}

/// The languages offered to add on "Languages I know" without searching.
const List<String> setupSuggestions = <String>[
  'en', 'hi', 'bn', 'mr', 'ta', 'te', 'gu', 'kn', 'ml', 'pa', 'as', 'or', //
  'ne', 'es', 'fr', 'ar', 'de',
];

class SetupAnswers extends ChangeNotifier implements LearnerReading {
  SetupAnswers(this.state, {this.redo = false, SetupDraft? draft})
    : _given = draft,
      draft = draft?.copy() ?? SetupDraft();

  final AppState state;

  /// Setup gone through again: nothing is written until Save.
  final bool redo;

  final SetupDraft? _given;

  SetupDraft draft;

  /// The card open on "Languages I know", and whether it asks for a level.
  /// Not kept: a closed app comes back with every card shut.
  String? openCard;
  bool warnCard = false;

  /// What is saved, as a draft: what a redo marks changes against.
  SetupDraft before = SetupDraft();

  Map<String, SpokenLanguage> _byCode = const <String, SpokenLanguage>{};

  /// The catalog of languages, set by [begin].
  List<SpokenLanguage> all = const <SpokenLanguage>[];

  bool get begun => all.isNotEmpty;

  SpokenLanguage? language(String code) => _byCode[code];

  /// Starts from what is saved, or from the draft kept, once [catalog] is
  /// read. A first run picks [phone], the phone's language, where the app is
  /// written in it and no language was tapped.
  void begin(List<SpokenLanguage> catalog, {String? phone}) {
    if (begun) return;
    all = catalog;
    _byCode = <String, SpokenLanguage>{for (final l in catalog) l.code: l};
    before = _saved();
    final kept = redo
        ? null
        : _given ?? SetupDraft.fromJson(state.settings.setupDraft);
    // A tile tapped while the list was still being read stands.
    final early = draft.app;
    draft = kept?.copy() ?? before.copy();
    if (early != null) draft.app = early;
    if (!redo) draft.app ??= phone;
    _hold();
    notifyListeners();
  }

  /// What the settings hold, read as answers.
  SetupDraft _saved() {
    final settings = state.settings;
    final app = redo ? state.appLanguageCode : settings.appLocale?.languageCode;
    final saved = SetupDraft()
      ..app = app
      ..settledApp = redo ? app : null;
    final learning = state.learningCodes;
    final spoken = settings.spokenLanguages;
    final codes = <String>[?app, ...spoken, for (final l in all) l.code];
    for (final code in codes.toSet()) {
      final language = _byCode[code];
      if (language == null || learning.contains(code)) continue;
      final kept = settings.languageLevelsOf(code);
      // "Known by default" is not an answer: not about English, nor about
      // the app's language where the older lists do not hold it.
      if (kept == null &&
          settings.languageSkillsOf(code) == null &&
          assumedSkills(code, state.appLanguageCode) != null &&
          (code == englishCode || !spoken.contains(code))) {
        continue;
      }
      // One taken out of those known keeps an empty entry. The lock shows the
      // app's language as known all the same, which is not an answer either.
      if (kept == null &&
          (!state.listsLanguage(language) ||
              (settings.languageSkillsOf(code)?.isEmpty ?? false))) {
        continue;
      }
      // What was said, not what is shown: a locked skill is laid over it
      // where it is drawn, and never saved over it.
      saved.known[code] = state.savedStandingOf(language).toLevels();
    }
    final usual = redo
        ? state.usualExplaining
        : settings.explainingLanguage.isEmpty
        ? null
        : settings.explainingLanguage;
    saved
      ..explain = usual
      ..explainPicked = usual != null && usual != app
      ..explainTapped = redo
      ..learn.addAll(learning);
    for (final code in saved.learn) {
      final own = settings.courseNative(code);
      if (own != null) saved.natives[code] = own;
      final language = _byCode[code];
      if (language == null) continue;
      final scripts = <String>{
        for (final key in state.standingOf(language).practised) ?key.script,
      };
      if (scripts.isNotEmpty) saved.scripts[code] = scripts.toList();
    }
    return saved;
  }

  /// Keeps the draft, and shows setup in the language it chose.
  void _changed() {
    if (!redo) state.settings.setupDraft = draft.toJson();
    _hold();
    notifyListeners();
  }

  void _hold() {
    final app = draft.app;
    if (app != null) state.settings.heldLocale = Locale(app);
  }

  /// Lets go of the interface language setup held.
  void release() => state.settings.heldLocale = null;

  /// Moves to [step], kept so that a closed app comes back to it.
  void arrive(String step) {
    if (draft.step == step) return;
    draft.step = step;
    _changed();
  }

  // ---------------------------------------------------------------------------
  // What the answers mean (LearnerReading)

  @override
  String get appLanguageCode => draft.app ?? state.appLanguageCode;

  @override
  Set<String> get learningCodes => draft.learn.toSet();

  @override
  List<String> get spokenLanguages => <String>[
    for (final MapEntry(:key, :value) in draft.known.entries)
      if (value.values.any((level) => level >= SkillLevel.getBy)) key,
  ];

  @override
  Map<String, bool> get scriptsRead => <String, bool>{
    for (final MapEntry(:key, :value) in draft.known.entries)
      if (_byCode[key] case final language?)
        for (final entry in value.entries)
          if (SkillKey.parse(entry.key) case final skill?
              when skill.kind == SkillKind.read &&
                  entry.value >= SkillLevel.getBy)
            language.scripts.isEmpty
                    ? language.code
                    : language.readKey(skill.script!):
                true,
  };

  /// The learner as a reviewer, as these answers would leave them
  /// (wiki/Plan-Onboarding.md, section 6), before anything is saved.
  ReviewerLanguages get reviewer {
    final app = appLanguageCode;
    final script = scriptOfApp(app);
    final read = scriptsRead;
    final appScripts = <String, String>{};
    final known = <String, Map<String, int>>{};
    for (final MapEntry(key: code, value: levels) in draft.known.entries) {
      final language = _byCode[code];
      // A notation is not a language anyone reviews in.
      if (language == null || language.isNotation) continue;
      known[code] = levels;
      // The app's letters are read and written already in every language.
      if (code != app &&
          state.skillShape(language).any((key) => key.script == script)) {
        appScripts[code] = script;
        read[language.readKey(script)] = true;
      }
    }
    return reviewerFromAnswers(
      known: known,
      learning: draft.learn.toSet(),
      scriptsRead: read,
      app: app,
      appScripts: appScripts,
    );
  }

  @override
  Map<String, int>? languageLevelsOf(String code) =>
      draft.skills[code]?.levels ??
      draft.known[code] ??
      (draft.removed.contains(code)
          ? null
          : state.settings.languageLevelsOf(code));

  @override
  int? readLevelOf(String code) {
    final language = _byCode[code];
    final key = language == null ? null : state.readKeyOf(language);
    final held = draft.known[code];
    if (held != null) {
      final read = key == null ? null : held[key.id];
      // One said to be barely understood cannot explain lessons.
      final understood =
          code == appLanguageCode ||
          (held[const SkillKey(SkillKind.hear).id] ?? SkillLevel.little) >=
              SkillLevel.little;
      return read == null || understood ? read : ReadLevel.notYet;
    }
    if (draft.removed.contains(code)) return null;
    // A course learned keeps what was saved of it; anything else unsaid.
    return state.settings.languageLevelsOf(code) == null
        ? null
        : state.readLevelOf(code);
  }

  @override
  String get usualExplaining => draft.explain ?? appLanguageCode;

  /// Whether the answers change what explains lessons, or the app's
  /// language, from what is saved.
  bool get _explainingChanged =>
      usualExplaining != (before.explain ?? before.app);

  @override
  String? explaining(String course, Iterable<String> offered) {
    final own = draft.natives[course];
    if (own != null && offered.contains(own)) return own;
    // A redo keeps what each course is shown in while nothing of it changes.
    if (redo && !_explainingChanged && own == before.natives[course]) {
      final use = state.settings.courseUse(course);
      if (use != null) return use;
    }
    return explainingLanguage(
      course: course,
      offered: offered,
      app: appLanguageCode,
      readLevel: readLevelOf,
      chosen: own,
      usual: usualExplaining,
      order: spokenLanguages,
    );
  }

  @override
  ExplainWhy whyExplained(String course, String use) => explainWhy(
    course: course,
    use: use,
    chosen: draft.natives[course],
    usual: usualExplaining,
    madeInUsual: made[course]?.contains(usualExplaining) ?? false,
    readLevel: readLevelOf(use),
  );

  @override
  bool chose(String course, String use) => draft.natives[course] == use;

  @override
  Set<SkillKey> practisedOf(SpokenLanguage language) =>
      draft.learn.contains(language.code)
      ? courseStanding(language).practised
      : const <SkillKey>{};

  // ---------------------------------------------------------------------------
  // What courses are made in

  /// Whether the list of courses is still to be had.
  bool get needsListing =>
      state.deckDownloads != null && state.deckDownloads!.index == null;

  Object? _madeFor;
  Map<String, List<String>> _made = const <String, List<String>>{};

  /// The languages each course is made in, itself left out.
  Map<String, List<String>> get made {
    final index = state.deckDownloads?.index;
    final key = (index, state.languages.length);
    if (key == _madeFor) return _made;
    _madeFor = key;
    final codes = <String>{
      for (final l in index?.languages ?? const <IndexLanguage>[]) l.code,
      for (final l in state.languages) l.code,
    };
    return _made = <String, List<String>>{
      for (final code in codes)
        if (<String>[
              for (final option in state.madeIn(code))
                if (option.native.code != code) option.native.code,
            ]
            case final natives when natives.isNotEmpty)
          code: natives,
    };
  }

  /// Every language a course is made in, the app's and English first.
  List<String> get teaching {
    final app = appLanguageCode;
    int rank(String code) => code == app
        ? 0
        : code == englishCode
        ? 1
        : 2;
    return <String>{for (final natives in made.values) ...natives}.toList()
      ..sort((a, b) {
        final by = rank(a).compareTo(rank(b));
        return by != 0 ? by : a.compareTo(b);
      });
  }

  /// How many courses are made in [code].
  int courseCount(String code) =>
      made.values.where((natives) => natives.contains(code)).length;

  /// Whether the learner said how well they read [code]; the app's own
  /// counts as read.
  bool said(String code) =>
      code == appLanguageCode || readLevelOf(code) != null;

  /// What may explain lessons instead of the app's language: read at least a
  /// little, the best read first; in a redo, also the one in use.
  List<String> get canExplain {
    final app = appLanguageCode;
    int read(String code) => readLevelOf(code) ?? ReadLevel.notYet;
    final can = <String>[
      for (final code in teaching)
        if (code != app &&
            (read(code) >= ReadLevel.little ||
                (redo && before.explain == code)))
          code,
    ];
    // A stable sort: ties keep the order above.
    final order = <String, int>{for (final (i, c) in can.indexed) c: i};
    return can..sort((a, b) {
      final by = read(b).compareTo(read(a));
      return by != 0 ? by : order[a]!.compareTo(order[b]!);
    });
  }

  // ---------------------------------------------------------------------------
  // Step 1

  void chooseApp(String code) {
    draft.app = code;
    _changed();
  }

  /// Settles what follows from the app language, on leaving step 1: it is
  /// known well, and lessons follow it unless another language was chosen.
  /// Nothing is written for a tile only tried.
  void leaveApp() {
    final app = draft.app;
    if (app == null || app == draft.settledApp) return;
    draft.settledApp = app;
    openCard = app;
    final auto = draft.autoKnown;
    if (auto != null && auto != app) {
      draft.known.remove(auto);
      // So that a second Start forgets what the first saved of it.
      if (!draft.learn.contains(auto)) draft.removed.add(auto);
      draft.autoKnown = null;
    }
    final language = _byCode[app];
    // A course of the app's language in its one script has nothing to teach,
    // unless it was learned before this setup.
    if (language != null &&
        language.scripts.length < 2 &&
        !before.learn.contains(app) &&
        draft.learn.contains(app)) {
      unlearn(app);
    }
    final held = draft.known[app] ?? const <String, int>{};
    if (language != null &&
        !draft.learn.contains(app) &&
        !held.values.any((level) => level > SkillLevel.notYet)) {
      draft.known[app] = <String, int>{
        for (final key in _spokenAndFirstScript(language))
          key.id: SkillLevel.well,
        ...held,
      };
      draft.removed.remove(app);
      draft.autoKnown = app;
    }
    final count = courseCount(app);
    if (!draft.explainPicked) {
      draft
        ..answer = count > 0 ? SetupAnswer.yes : null
        ..explain = count > 0 ? app : canExplain.firstOrNull;
    } else {
      draft.answer = count > 0
          ? (draft.explain == app ? SetupAnswer.yes : SetupAnswer.other)
          : canExplain.isNotEmpty
          ? null
          : draft.answer;
    }
    _changed();
  }

  /// The skills the app's language starts with: speaking, listening, and its
  /// first script's reading and writing.
  List<SkillKey> _spokenAndFirstScript(SpokenLanguage language) {
    final script = language.scripts.firstOrNull;
    return <SkillKey>[
      for (final key in state.skillShape(language))
        if (key.script == null || key.script == script) key,
    ];
  }

  // ---------------------------------------------------------------------------
  // Step 2

  /// Answers "Yes" once the courses are known, where nothing was answered:
  /// the list may arrive after step 1 was left.
  void settleExplaining() {
    final app = draft.app;
    if (app == null || draft.answer != null || needsListing) return;
    if (courseCount(app) == 0) return;
    if (!draft.explainPicked) {
      draft
        ..answer = SetupAnswer.yes
        ..explain = app;
    } else {
      draft.answer = draft.explain == app ? SetupAnswer.yes : SetupAnswer.other;
    }
    _changed();
  }

  void chooseYes() {
    draft
      ..answer = SetupAnswer.yes
      ..explain = appLanguageCode
      ..explainPicked = false;
    _changed();
  }

  void chooseOther() {
    final can = canExplain;
    draft
      ..answer = SetupAnswer.other
      ..explain = can.firstOrNull ?? appLanguageCode
      ..explainPicked = can.isNotEmpty;
    _changed();
  }

  /// "I read none of these", ticked or unticked.
  void chooseNone() {
    if (draft.answer == SetupAnswer.none) {
      draft.answer = null;
    } else {
      draft.answer = SetupAnswer.none;
      for (final code in teaching) {
        if (code != appLanguageCode) _setRead(code, ReadLevel.notYet);
      }
      draft
        ..explain = englishCode
        ..explainPicked = false;
    }
    _changed();
  }

  /// How well [code] is read, said on step 2: which language explains
  /// follows the answer.
  void sayRead(String code, int level) {
    _setRead(code, level);
    if (draft.answer == SetupAnswer.none) draft.answer = null;
    final can = canExplain;
    final explain = draft.explain;
    final better =
        !draft.explainTapped &&
        can.isNotEmpty &&
        (readLevelOf(can.first) ?? 0) >
            (explain == null ? 0 : readLevelOf(explain) ?? 0);
    if (explain == null || !can.contains(explain) || better) {
      draft
        ..explain =
            can.firstOrNull ??
            (courseCount(appLanguageCode) > 0 ? appLanguageCode : englishCode)
        ..explainPicked = can.isNotEmpty;
    }
    _changed();
  }

  void _setRead(String code, int level) {
    final language = _byCode[code];
    final key = language == null ? null : state.readKeyOf(language);
    if (language == null || key == null) return;
    final next = knownStanding(language)
        .withLevel(key, level, shape: state.skillShape(language));
    draft.known[code] = next.toLevels();
    draft.removed.remove(code);
  }

  void chooseExplain(String code) {
    draft
      ..explain = code
      ..explainPicked = code != appLanguageCode
      ..explainTapped = true;
    _changed();
  }

  // ---------------------------------------------------------------------------
  // Step 3

  /// The languages known, the app's first: those with a card.
  List<String> get knownCodes {
    final app = appLanguageCode;
    return <String>{app, ...draft.known.keys}
        .where(
          (code) =>
              _byCode.containsKey(code) &&
              (code == app || !draft.learn.contains(code)),
        )
        .toList();
  }

  /// What is said of [language], as one only known.
  LanguageStanding knownStanding(SpokenLanguage language) =>
      _standing(draft.known[language.code] ?? const <String, int>{});

  LanguageStanding _standing(
    Map<String, int> levels, [
    Iterable<String> practised = const <String>[],
    Iterable<String> auto = const <String>[],
  ]) => LanguageStanding(
    levels: <SkillKey, int>{
      for (final MapEntry(:key, :value) in levels.entries)
        ?SkillKey.parse(key): value,
    },
    practised: <SkillKey>{for (final id in practised) ?SkillKey.parse(id)},
    auto: <SkillKey>{for (final id in auto) ?SkillKey.parse(id)},
  );

  void setKnown(String code, LanguageStanding next) {
    draft.known[code] = next.toLevels();
    draft.removed.remove(code);
    if (next.toLevels().isNotEmpty) warnCard = false;
    _changed();
  }

  /// Opens the card of [code], or shuts it for null.
  void openKnown(String? code, {bool warn = false}) {
    openCard = code;
    warnCard = warn;
    notifyListeners();
  }

  /// Adds [code] to the languages known and opens its card; a language with
  /// lessons is left as it is.
  void addKnown(String code) {
    if (draft.learn.contains(code)) return;
    draft.known.putIfAbsent(code, () => <String, int>{});
    draft.removed.remove(code);
    openCard = code;
    warnCard = false;
    _changed();
  }

  void removeKnown(String code) {
    draft.known.remove(code);
    draft.removed.add(code);
    draft.skills.remove(code);
    if (draft.autoKnown == code) draft.autoKnown = null;
    if (openCard == code) openCard = null;
    _changed();
  }

  /// The first language added that has no level, or null: it keeps the step.
  String? get needsLevel {
    final app = appLanguageCode;
    for (final code in knownCodes) {
      if (code != app && (draft.known[code]?.isEmpty ?? true)) return code;
    }
    return null;
  }

  /// The languages offered to add without searching.
  List<String> get suggestions => <String>[
    for (final code in setupSuggestions)
      if (_byCode.containsKey(code) &&
          !knownCodes.contains(code) &&
          !draft.learn.contains(code))
        code,
  ];

  // ---------------------------------------------------------------------------
  // Step 4

  void learn(String code, {Set<String>? scripts}) {
    if (draft.learn.contains(code)) return;
    draft.learn.add(code);
    if (scripts != null) draft.scripts[code] = scripts.toList();
    draft.removed.remove(code);
    _changed();
  }

  void unlearn(String code) {
    draft.learn.remove(code);
    draft.natives.remove(code);
    draft.skills.remove(code);
    draft.minutes.remove(code);
    draft.readScripts.remove(code);
    _changed();
  }

  /// Whether [script] of the course [code] was ticked as read and written
  /// already.
  bool ticked(String code, String script) =>
      draft.readScripts[code]?.contains(script) ?? false;

  /// Whether an earlier Start marked [script] of [code] known for a tick,
  /// which the next Start takes back: what is saved of it is no answer.
  bool markedByStart(String code, String script) =>
      draft.marked[code]?.any((id) => SkillKey.parse(id)?.script == script) ??
      false;

  /// Ticks or unticks [script] of the course [code]: its letters are not
  /// taught to one who reads and writes them.
  void tickScript(String code, String script) {
    final held = <String>[...?draft.readScripts[code]];
    if (!held.remove(script)) held.add(script);
    held.isEmpty
        ? draft.readScripts.remove(code)
        : draft.readScripts[code] = held;
    // Skills set on the summary were worked out without it.
    draft.skills.remove(code);
    _changed();
  }

  /// Read and Write of the scripts ticked for [language].
  Set<SkillKey> _tickedKeys(SpokenLanguage language) {
    final shape = state.skillShape(language);
    return <SkillKey>{
      for (final script in draft.readScripts[language.code] ?? const <String>[])
        for (final kind in const <SkillKind>[SkillKind.read, SkillKind.write])
          if (shape.contains(SkillKey(kind, script))) SkillKey(kind, script),
    };
  }

  /// Undoes [unlearn] of a course that was learned before a redo.
  void putBack(String code) {
    if (draft.learn.contains(code)) return;
    draft.learn.add(code);
    final own = before.natives[code];
    if (own != null) draft.natives[code] = own;
    final scripts = before.scripts[code];
    if (scripts != null) draft.scripts[code] = List<String>.of(scripts);
    _changed();
  }

  /// The languages to ask about for [course]: what it is made in that was
  /// never answered, when what explains it is one of them.
  List<String> unasked(String course) {
    final offered = made[course] ?? const <String>[];
    final use = explaining(course, offered);
    // One the learner chose for the course needs no question.
    if (use == null || said(use) || draft.natives[course] == use) {
      return const <String>[];
    }
    return <String>[
      for (final code in offered)
        if (!said(code) && _byCode.containsKey(code)) code,
    ];
  }

  /// The course whose question holds the step, or null. A redo asks only
  /// about a course added.
  String? get openQuestion => draft.learn
      .where(
        (code) =>
            !(redo && before.learn.contains(code)) && unasked(code).isNotEmpty,
      )
      .firstOrNull;

  /// How well each of [codes] is read, as the question under a course asks.
  void answer(List<String> codes, int level) {
    for (final code in codes) {
      _setRead(code, level);
    }
    _changed();
  }

  // ---------------------------------------------------------------------------
  // Step 5

  void chooseCourseNative(String course, String? code) {
    if (code == null) {
      draft.natives.remove(course);
    } else {
      draft.natives[course] = code;
    }
    _changed();
  }

  int minutesOf(String course) =>
      draft.minutes[course] ?? state.settings.dailyMinutesFor(course);

  void setMinutes(String course, int minutes) {
    draft.minutes[course] = minutes;
    _changed();
  }

  /// The skills a course starts with, or has: set on the last step, else what
  /// is saved for one already learned, else what [AppState.learnLanguage]
  /// would start it with.
  LanguageStanding courseStanding(SpokenLanguage language) {
    final code = language.code;
    final added = !before.learn.contains(code);
    final locked = lockedKeys(language);
    final untaught = state.untaughtKeys(language, app: appLanguageCode);
    if (draft.skills[code] case final set?) {
      final said = _standing(set.levels, set.practised, set.auto);
      // The app's language may have changed since this was set.
      return added ? said.knowing(locked, untaught: untaught) : said;
    }
    if (!added) return state.standingOf(language, app: appLanguageCode);
    final shape = state.skillShape(language);
    final base = knownStanding(language);
    final off = state.handOffKeys(language);
    final stopped = <SkillKey>[
      for (final key in shape)
        if (state.settings.stoppedSkillsOf(code).contains(key.id) &&
            !untaught.contains(key) &&
            !off.contains(key))
          key,
    ];
    if (stopped.isNotEmpty) {
      return base.practising(stopped).knowing(locked, untaught: untaught);
    }
    final scripts = state.startingScripts(
      language,
      draft.scripts[code]?.toSet(),
      untaught,
    );
    final app = appLanguageCode;
    final others = <String, LanguageSkills>{
      for (final other in draft.known.keys)
        if (_byCode[other] != null && draft.known[other]!.isNotEmpty)
          other: knownStanding(_byCode[other]!).toSkills(),
      // Over what was said of English: a skill never asked about stays known.
      if (assumesEnglish(app))
        englishCode: assumedLess(englishKnownByDefault(), <String, int>{
          ...?state.settings.languageLevelsOf(englishCode),
          ...?draft.known[englishCode],
        }),
      // The app's language is known whatever is said of it.
      app: assumedSkills(app, app)!,
    }..remove(code);
    final known = autoKnownFrom(
      scripts: <String>{for (final key in shape) ?key.script},
      others: others,
    ).keys.toSet();
    return base
        .learning(
          shape: shape,
          scripts: scripts,
          known: known,
          locked: untaught,
          off: off,
        )
        .knowing(locked, untaught: untaught)
        // Ticked letters are known, and their words still read and typed.
        .knowing(_tickedKeys(language), untaught: const <SkillKey>{});
  }

  /// The skills of [language] shown as known and not to be changed, with the
  /// app as setup has it.
  Set<SkillKey> lockedKeys(SpokenLanguage language) =>
      state.lockedKeys(language, app: appLanguageCode);

  /// What is shown of [language] as one known: what is said of it, the locked
  /// skills known whatever that is.
  LanguageStanding shownKnown(SpokenLanguage language) =>
      knownStanding(language).knowing(
        lockedKeys(language),
        untaught: state.untaughtKeys(language, app: appLanguageCode),
      );

  void setCourseSkills(String code, LanguageStanding next) {
    draft.skills[code] = (
      levels: next.toLevels(),
      practised: <String>[for (final key in next.practised) key.id],
      auto: <String>[for (final key in next.auto) key.id],
    );
    _changed();
  }

  // ---------------------------------------------------------------------------
  // Gates

  SetupWait? waitFor(String step) {
    switch (step) {
      case SetupSteps.app:
        return draft.app == null ? SetupWait.app : null;
      case SetupSteps.explain:
        if (needsListing) return _listing;
        final app = appLanguageCode;
        final all = teaching.every(said);
        if (courseCount(app) > 0) {
          return draft.answer == SetupAnswer.yes ||
                  canExplain.contains(draft.explain)
              ? null
              : all
              ? SetupWait.yes
              : SetupWait.read;
        }
        return draft.answer == SetupAnswer.none || canExplain.isNotEmpty || all
            ? null
            : SetupWait.read;
      case SetupSteps.learn || SetupSteps.check:
        if (openQuestion != null) return SetupWait.answer;
        if (draft.learn.isNotEmpty) return null;
        if (needsListing) return _listing;
        return redo ? null : SetupWait.learn;
    }
    return null;
  }

  SetupWait get _listing => state.deckDownloads?.indexFailure == null
      ? SetupWait.listing
      : SetupWait.listFailed;

  /// Asks for the list of courses, where there is none.
  Future<void> fetchListing() async {
    final downloads = state.deckDownloads;
    if (downloads == null || downloads.index != null) return;
    try {
      await downloads.refreshIndex();
    } on Object catch (e) {
      state.log.warning('Setup: could not read the list of courses: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // What a redo changes

  /// The courses learned before and taken off now.
  List<String> get dropped => <String>[
    for (final code in before.learn)
      if (!draft.learn.contains(code)) code,
  ];

  bool get appChanged => draft.app != before.app;

  bool get explainChanged => _explainingChanged;

  bool knownAdded(String code) => !before.known.containsKey(code);

  bool knownLevelsChanged(String code) =>
      !knownAdded(code) &&
      !mapEquals(before.known[code], draft.known[code] ?? before.known[code]);

  bool courseAdded(String code) => !before.learn.contains(code);

  /// What was said of [language] before, as one known.
  LanguageStanding standingBefore(SpokenLanguage language) =>
      _standing(before.known[language.code] ?? const <String, int>{});

  /// What explained [course] before, where that changes.
  String? explainedBefore(String course) {
    if (courseAdded(course)) return null;
    final was = state.settings.courseUse(course);
    final now = explaining(course, made[course] ?? const <String>[]);
    return was == null || was == now ? null : was;
  }

  bool skillsChanged(String code) {
    final set = draft.skills[code];
    final language = _byCode[code];
    if (set == null || language == null || courseAdded(code)) return false;
    final was = state.standingOf(language, app: appLanguageCode);
    return _standing(set.levels, set.practised).changedFrom(was).isNotEmpty;
  }

  bool get changed =>
      appChanged ||
      explainChanged ||
      dropped.isNotEmpty ||
      draft.learn.any(
        (c) =>
            courseAdded(c) ||
            explainedBefore(c) != null ||
            skillsChanged(c) ||
            draft.natives[c] != before.natives[c] ||
            (draft.minutes[c] != null &&
                draft.minutes[c] != state.settings.dailyMinutesFor(c)),
      ) ||
      before.known.keys.any(
        (c) => !draft.known.containsKey(c) && !draft.learn.contains(c),
      ) ||
      draft.known.entries.any(
        (e) =>
            !draft.learn.contains(e.key) &&
            e.value.isNotEmpty &&
            !mapEquals(before.known[e.key], e.value),
      );

  // ---------------------------------------------------------------------------
  // Writing

  /// Writes a first setup's answers and starts the downloads. The draft then
  /// waits on the download screen ([SetupSteps.download]) until [finish].
  void save() {
    final settings = state.settings;
    draft.step = SetupSteps.download;
    settings.setupDraft = draft.toJson();
    _saveSound();
    final app = appLanguageCode;
    settings
      ..appLocale = Locale(app)
      ..explainingLanguage = usualExplaining == app ? '' : usualExplaining
      ..explainingAppAsked = app;
    release();
    _unmark();
    _stopDropped();
    _saveKnown();
    // After the others are saved: the spoken list is never left empty.
    _forgetRemoved();
    // Not asked is not "Well": English is known only if it was said (ADR-0064).
    // Where it is not assumed, there is no default to write over.
    if (assumesEnglish(app) &&
        !draft.known.containsKey(englishCode) &&
        !draft.learn.contains(englishCode) &&
        settings.languageLevelsOf(englishCode) == null) {
      settings.setLanguageSkills(englishCode, const <String, String>{});
    }
    if (settings.spokenLanguages.isEmpty) {
      settings.spokenLanguages = <String>[app];
    }
    for (final code in draft.learn) {
      _start(code);
    }
    // With what the courses' ticks marked.
    settings.setupDraft = draft.toJson();
    settings.learningChosen = true;
    _download(draft.learn);
  }

  /// Takes back what an earlier Start marked known for a tick, before the
  /// courses are started again and [_start] marks what is still ticked: a
  /// tick since taken off, or a course taken out, leaves its letters to be
  /// taught.
  void _unmark() {
    for (final MapEntry(key: code, value: ids) in draft.marked.entries) {
      final language = _byCode[code];
      if (language == null) continue;
      final standing = state.standingOf(language);
      state.applyStanding(
        language,
        LanguageStanding(
          levels: <SkillKey, int>{
            ...standing.levels,
            for (final id in ids) ?SkillKey.parse(id): SkillLevel.notYet,
          },
          practised: standing.practised,
          auto: standing.auto,
        ),
      );
    }
    draft.marked.clear();
  }

  /// After "Change my answers", stops the courses an earlier Start wrote and
  /// the answers no longer hold.
  void _stopDropped() {
    var stopped = false;
    for (final code in state.learningCodes.toList()) {
      final language = _byCode[code];
      if (language == null || draft.learn.contains(code)) continue;
      state.stopLearning(language);
      stopped = true;
    }
    if (stopped) unawaited(state.removeUnneededDecks());
  }

  /// The same for the languages taken off those known.
  void _forgetRemoved() {
    for (final code in draft.removed) {
      final language = _byCode[code];
      if (language == null || state.settings.languageLevelsOf(code) == null) {
        continue;
      }
      if (draft.known.containsKey(code) || draft.learn.contains(code)) continue;
      state.forgetLanguage(language);
    }
  }

  /// Writes what a redo changed, and nothing else. Returns what undoes it.
  VoidCallback saveChanges() {
    final settings = state.settings;
    final undo = _undo();
    final learningBefore = state.learningCodes.toSet();
    final app = appLanguageCode;
    final explain = explainChanged;
    final usual = usualExplaining;
    final kept = <String>[
      for (final code in draft.learn)
        if (learningBefore.contains(code)) code,
    ];
    if (appChanged) settings.appLocale = Locale(app);
    release();
    for (final code in before.known.keys) {
      final language = _byCode[code];
      if (language == null) continue;
      if (draft.known.containsKey(code) || draft.learn.contains(code)) continue;
      state.forgetLanguage(language);
    }
    _saveKnown(changedOnly: true);
    for (final code in dropped) {
      final language = _byCode[code];
      if (language != null) state.stopLearning(language);
    }
    if (explain) {
      if (usual == app) {
        settings
          ..explainingLanguage = ''
          ..explainingAppAsked = app;
        for (final code in state.learningCodes) {
          if (draft.natives[code] == null) state.followUsualExplaining(code);
        }
      } else {
        state.chooseUsualExplaining(usual);
      }
    }
    final added = <String>[
      for (final code in draft.learn)
        if (!learningBefore.contains(code)) code,
    ];
    for (final code in added) {
      _start(code);
    }
    for (final code in kept) {
      final own = draft.natives[code];
      if (own != before.natives[code]) {
        own == null
            ? state.followUsualExplaining(code)
            : state.chooseNative(code, own);
      }
      final language = _byCode[code];
      if (language != null && skillsChanged(code)) {
        settings.setStoppedSkills(code, null);
        state.applyStanding(language, courseStanding(language));
      }
      final minutes = draft.minutes[code];
      if (minutes != null) state.changeDailyMinutes(code, minutes);
    }
    settings
      ..placementOffers = <String>[
        ...settings.placementOffers,
        for (final code in added)
          if (_byCode[code] case final l? when !l.isNotation) code,
      ]
      ..learningChosen = true;
    // A dropped course's decks leave the phone at the next open, not here,
    // so that Undo still has them.
    _download(added);
    unawaited(state.settleDownloads());
    return undo;
  }

  /// Puts back what [saveChanges] wrote.
  VoidCallback _undo() {
    final back = state.languageUndo();
    final settings = state.settings;
    final locale = settings.appLocale;
    final offers = settings.placementOffers.toList();
    final minutes = <String, int>{
      for (final code in draft.learn) code: settings.dailyMinutesFor(code),
    };
    return () {
      settings
        ..appLocale = locale
        ..placementOffers = offers;
      for (final MapEntry(:key, :value) in minutes.entries) {
        settings.setDailyMinutes(key, value);
      }
      back();
    };
  }

  /// Setup is over: the home takes its place.
  void finish() {
    release();
    state.settings.setupDraft = null;
  }

  /// A setup begun while it still checked the sound keeps what the check
  /// found, and its questions are not asked again.
  void _saveSound() {
    final check = draft.sound;
    if (check == null) return;
    final settings = state.settings;
    settings
      ..setSkillEnabled(Skill.speaking, check['speaks'] == true)
      ..intros = settings.intros.ended(IntroId.speaking, IntroOutcome.done);
    if (check['hears'] case final bool hears) {
      settings
        ..setSkillEnabled(Skill.listening, hears)
        ..intros = settings.intros.ended(IntroId.sound, IntroOutcome.done);
    }
  }

  void _saveKnown({bool changedOnly = false}) {
    for (final MapEntry(key: code, value: levels) in draft.known.entries) {
      final language = _byCode[code];
      if (language == null || levels.isEmpty || draft.learn.contains(code)) {
        continue;
      }
      if (changedOnly && mapEquals(before.known[code], levels)) continue;
      state.applyStanding(language, _standing(levels));
    }
  }

  /// Starts lessons in [code] as answered.
  void _start(String code) {
    final language = _byCode[code];
    if (language == null) return;
    final settings = state.settings;
    // What the last step shows, read before anything of the course is written.
    final offered = made[code] ?? const <String>[];
    final use = explaining(code, offered);
    // What was said of a course learned, such as how well it is read.
    if (draft.known[code] case final levels? when levels.isNotEmpty) {
      settings.setLanguageLevels(
        code,
        state.keepingLocked(language, levels, state.lockedKeys(language)),
      );
    }
    if (draft.natives[code] case final own?) {
      settings.setCourseNative(code, own, offered: offered);
    } else if (settings.courseNative(code) != null) {
      state.followUsualExplaining(code);
    }
    if (draft.skills[code] != null) {
      settings.setStoppedSkills(code, null);
      state.applyStanding(language, courseStanding(language));
    } else {
      state.learnLanguage(language, scripts: draft.scripts[code]?.toSet());
      final ticked = _tickedKeys(language);
      if (ticked.isNotEmpty) {
        final standing = state.standingOf(language);
        // What the tick alone makes known.
        draft.marked[code] = <String>[
          for (final key in ticked)
            if (standing.level(key) != SkillLevel.well) key.id,
        ];
        state.applyStanding(
          language,
          standing.knowing(ticked, untaught: const {}),
        );
      }
    }
    final minutes = draft.minutes[code];
    if (minutes != null) state.changeDailyMinutes(code, minutes);
    // A course recorded before, by an earlier Start or when it was last
    // learned, keeps its language until moved.
    if (use != null &&
        (use != settings.courseUse(code) ||
            settings.courseNext(code) != null)) {
      state.showCourseIn(code, use, offered: offered);
    }
  }

  void _download(Iterable<String> codes) {
    if (state.deckDownloads == null) return;
    for (final code in codes) {
      unawaited(state.downloadLanguage(code));
    }
  }
}
