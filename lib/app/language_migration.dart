/// The moves a learner from before is brought through, by `language_model`:
/// 1 the explaining language (ADR-0064), 2 the levels of each skill, 3 the
/// practice switches.
library;

import 'dart:math' as math;

import '../core/data/spoken_languages.dart' show readKeyLanguage;
import '../core/decks/language_summary.dart' show SummaryCourse;
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/logs/log_entry.dart' show describeError;
import '../core/data/course_path.dart' show Milestone;
import '../core/scheduling/ability.dart' show Abilities;
import 'app_state.dart';
import 'course_explaining.dart';
import 'language_skills.dart';

extension LanguageMigration on AppState {
  /// Brings a learner from before to the explaining language, then to the
  /// levels and the switches, changing nothing they see: each course they
  /// learn keeps the
  /// language it is shown in today, the most common of those becomes the
  /// usual one, and a course in another keeps it as the learner's own choice;
  /// each skill they listed gets its level. Run at launch, before anything is
  /// drawn or removed, and after a restore, before the restored languages
  /// download. Safe to run twice. Never throws: what fails is logged and
  /// tried again next launch, as is a course with neither an index nor decks
  /// on the phone to say what it is made in.
  void migrateLanguages() {
    if (settings.languageModel.isEmpty) {
      try {
        _toExplaining();
      } on Object catch (e, stack) {
        log.warning(
          describeError('Moving the language choices failed', e, stack),
        );
      }
    }
    if (settings.languageModel == '1') _toLevels();
    if (settings.languageModel == '2') _toSwitches();
    settleCourses();
  }

  /// The courses whose level the move to levels reads from their placed decks
  /// and path, which where one language is read at a time are to be read
  /// before it (ADR-0062).
  List<String> get coursesLevelledByPlacement => <String>[
    if (settings.languageModel != '2' && settings.languageModel != '3')
      for (final code in learningCodes)
        if (settings.languageLevelsOf(code) == null && _hasPlaced(code)) code,
  ];

  /// Whether a level check or the learner placed anything of [code].
  bool _hasPlaced(String code) =>
      settings.placedAtOf(code).isNotEmpty ||
      settings.placedDecks.any((id) => Abilities.languageOf(id) == code);

  /// Whether what [code]'s course has placed can be told now: its decks are
  /// read, or none are to come.
  bool _decksRead(String code) {
    if (summaryOf(code) != null) return languageLoad(code).isLoaded;
    final downloads = deckDownloads;
    if (downloads == null) return true;
    final index = downloads.index;
    return index != null && index.language(code) == null;
  }

  /// Gives a level to each skill of each language listed: known is "Well", a
  /// course learned is as far as its placed decks say, what was left out is
  /// "Not yet". English, where it is assumed ([assumesEnglish]), is "Well" in
  /// every skill. A language never listed is never asked about, and a new
  /// install has none.
  void _toLevels() {
    final codes = <String>{
      ...settings.languagesWithSkills,
      ...settings.spokenLanguages,
      ...learningCodes,
      for (final profile in profiles) ...?profile.languages,
      for (final MapEntry(:key, :value) in settings.scriptsRead.entries)
        if (value) readKeyLanguage(key),
    };
    var waiting = false;
    for (final code in codes) {
      try {
        if (!_giveLevels(code)) waiting = true;
      } on Object catch (e, stack) {
        log.warning(describeError('Giving $code levels failed', e, stack));
        waiting = true;
      }
    }
    if (!waiting) settings.languageModel = '2';
  }

  /// Gives [code]'s skills their levels, unless it has some. False to try
  /// again: a course learned whose script neither a deck nor the index says,
  /// or one with decks placed that are not on the phone or not read yet.
  bool _giveLevels(String code) {
    if (settings.languageLevelsOf(code) != null) return true;
    final latin = assumesEnglish(appLanguageCode);
    if (code == englishCode && latin) {
      settings.setLanguageLevels(code, <String, int>{
        for (final key in englishKnownByDefault().held) key.id: SkillLevel.well,
      });
      return true;
    }
    final learned = learningCodes.contains(code) && settings.learningChosen;
    final known = settings.spokenLanguages.contains(code);
    final stored = settings.languageSkillsOf(code);
    var saved = stored == null ? null : LanguageSkills.fromStored(stored);
    // A profile that learns what the saved skills do not say it does.
    if (saved != null && learned && !saved.anyLearn) saved = null;
    final own = ownScriptOf(code);
    if (own == null && saved == null && learned) {
      final downloads = deckDownloads;
      if (downloads != null && downloads.index == null) return false;
    }
    final scripts = <String>{
      ?own,
      if (code == englishCode) latinScript,
      if (settings.hasScriptsChosen(code))
        ...settings.scriptsLearned(code, primary: own ?? latinScript),
      for (final key in settings.scriptsRead.keys)
        if (readKeyLanguage(key) == code && key.contains(':'))
          key.split(':').last,
      for (final key in saved?.held ?? const <SkillKey>[]) ?key.script,
    };
    String readKey(String script) => script == own ? code : '$code:$script';
    final sign =
        saved?.stateOf(const SkillKey(SkillKind.gesture)) != null &&
        saved?.stateOf(const SkillKey(SkillKind.gesture)) != SkillState.leave;
    LanguageSkills fromLists() {
      final read = skillsFromLegacy(
        scripts: scripts,
        learned: learned,
        known: known,
        learnedScripts: settings.scriptsLearned(
          code,
          primary: own ?? latinScript,
        ),
        readsScript: (s) => settings.scriptsRead[readKey(s)] ?? false,
      );
      return latin ? withLatinKnown(read, scripts) : read;
    }

    final skills = saved ?? fromLists();
    // Sent back to the pool, or never listed.
    if (skills.isAllLeave) return true;
    if (skills.anyLearn && _hasPlaced(code) && !_decksRead(code)) return false;
    final placed = skills.anyLearn ? _placedLevel(code) : SkillLevel.notYet;
    int level(SkillKey key) => switch (skills.stateOf(key)) {
      SkillState.know => SkillLevel.well,
      SkillState.learn => placed,
      // A language spoken and never asked about its script counts as read.
      SkillState.leave
          when saved == null &&
              known &&
              key.kind == SkillKind.read &&
              !settings.scriptsRead.containsKey(readKey(key.script!)) =>
        SkillLevel.well,
      SkillState.leave => SkillLevel.notYet,
    };
    settings.setLanguageLevels(code, <String, int>{
      for (final key in skillsOfLanguage(scripts, sign: sign))
        key.id: level(key),
    });
    return true;
  }

  /// Keeps each course as it was now that how well a skill is known and
  /// whether lessons practise it are two things. Only courses have switches;
  /// a language only known keeps its levels. Nothing is shown of it, and
  /// running it again, as after a restore of an older backup, changes
  /// nothing.
  void _toSwitches() {
    var waiting = false;
    final codes = <String>{
      ...settings.languagesWithSkills,
      if (settings.learningChosen) ...learningCodes,
    };
    for (final code in codes) {
      try {
        if (!_keepOlderSkills(code)) {
          waiting = true;
          continue;
        }
        _giveSwitches(code);
      } on Object catch (e, stack) {
        log.warning(describeError('Giving $code switches failed', e, stack));
        waiting = true;
      }
    }
    if (!waiting) settings.languageModel = '3';
  }

  /// Keeps what the older lists say of a course that has no stored skills and
  /// is learned in no script: its card shows Read and Write off, which lessons
  /// read only from stored skills. False to try again, as its own script is
  /// not known yet.
  bool _keepOlderSkills(String code) {
    if (settings.languageSkillsOf(code) != null ||
        settings.scriptsLearned(code, primary: latinScript).isNotEmpty) {
      return true;
    }
    final own = ownScriptOf(code);
    final downloads = deckDownloads;
    if (own == null && downloads != null && downloads.index == null) {
      return false;
    }
    // A sign course has no Read or Write to show off.
    if (own == 'signwriting') return true;
    String readKey(String script) => script == own ? code : '$code:$script';
    settings.setLanguageSkills(
      code,
      skillsFromLegacy(
        scripts: <String>{
          ?own,
          for (final key in settings.scriptsRead.keys)
            if (readKeyLanguage(key) == code && key.contains(':'))
              key.split(':').last,
        },
        learned: true,
        known: settings.spokenLanguages.contains(code),
        learnedScripts: const <String>{},
        readsScript: (s) => settings.scriptsRead[readKey(s)] ?? false,
      ).toStored(),
    );
    return true;
  }

  /// Switches [code]'s course as its stored skills had it: a Read, Write or
  /// Gesture at "Know it" is practised and one skipped stays off; an
  /// Understand or Speak not practised is switched off, one at "Know it"
  /// among those "Know it" switched off; one switched off in Settings stays
  /// off. A course is never left with nothing practised.
  void _giveSwitches(String code) {
    // A check's reading is of the language, never of the letters: one kept
    // from before is not offered for them.
    if (SkillKey.parse(settings.levelClashOf(code)?.skill ?? '')
        case final SkillKey key when key.kind.isScript) {
      settings.setLevelClash(code, null);
    }
    final stored = settings.languageSkillsOf(code);
    if (stored == null) return;
    final before = LanguageSkills.fromStored(stored);
    if (!before.anyLearn) return;
    var skills = before;
    final levels = <String, int>{...?settings.languageLevelsOf(code)};
    final auto = <String>{...settings.autoOffOf(code)};
    // The app's own language in its script is never practised, and what was
    // said of it is not written over.
    final keys = <SkillKey>{
      ...skills.held,
      for (final id in levels.keys) ?SkillKey.parse(id),
    }.difference(lockedSkills(code, appLanguageCode));

    for (final key in keys) {
      final state = skills.stateOf(key);
      final level = levels[key.id];
      final knowIt =
          state != SkillState.learn &&
          (level == SkillLevel.well ||
              (level == null && state == SkillState.know));
      if (switchSkillOf(key) case final skill?) {
        // Lessons keep the skill; its switch is Settings' for the language.
        if (state != SkillState.learn) {
          settings.setOffFor(skill, code, true);
          if (knowIt) auto.add(key.id);
        }
        skills = skills.withState(key, SkillState.learn);
      } else if (knowIt) {
        skills = skills.withState(key, SkillState.learn);
      }
      if (knowIt) levels[key.id] = SkillLevel.well;
    }

    // No letters were taught of a script with neither Read nor Write in
    // lessons. Where one of the two is "Know it", so is the other, or the
    // switch now on would bring the letter decks back.
    for (final script in <String>{for (final key in keys) ?key.script}) {
      final letters = before.keysOfScript(script);
      if (letters.every((k) => before.stateOf(k) != SkillState.learn) &&
          letters.any((k) => levels[k.id] == SkillLevel.well)) {
        for (final key in letters) {
          levels[key.id] = SkillLevel.well;
        }
      }
    }

    bool on(SkillKey key) {
      if (skills.stateOf(key) != SkillState.learn) return false;
      final skill = switchSkillOf(key);
      return skill == null || !settings.isOffFor(skill, code);
    }

    if (keys.isNotEmpty && !keys.any(on)) {
      // Read of the first script, else Gestures, else Understand.
      final own = ownScriptOf(code);
      Iterable<SkillKey> of(SkillKind kind) =>
          keys.where((k) => k.kind == kind);
      final key = <SkillKey>[
        ...of(SkillKind.read).where((k) => k.script == own),
        ...of(SkillKind.read),
        ...of(SkillKind.gesture),
        ...of(SkillKind.hear),
        ...keys,
      ].first;
      if (switchSkillOf(key) case final skill?) {
        settings.setOffFor(skill, code, false);
        auto.remove(key.id);
      }
      skills = skills.withState(key, SkillState.learn);
    }

    settings.setLanguageSkills(code, skills.toStored());
    if (levels.isNotEmpty) settings.setLanguageLevels(code, levels);
    settings.setAutoOff(code, auto);
    // The scripts shown: those practised, "Know it" ones now among them.
    final scripts = <String>{
      for (final key in skills.held)
        if (skills.stateOf(key) == SkillState.learn) ?key.script,
    };
    if (scripts.isNotEmpty) settings.setScriptsLearned(code, scripts);
  }

  /// The level a course learned starts at: "I get by" with every deck of its
  /// A1 placed, "A little" with some placed, else "New".
  int _placedLevel(String code) {
    final path = coursePathOf(code);
    final end = path?.milestoneIndex(Milestone.a1);
    if (path != null && end != null) {
      final decks = <String>[
        for (final unit in path.plan.take(end + 1)) ...unit.decks,
      ];
      bool placed(String id) {
        final entry = deckById(id);
        return entry != null && isPlaced(entry);
      }

      if (decks.isNotEmpty && decks.every(placed)) return SkillLevel.getBy;
    }
    return _hasPlaced(code) ? SkillLevel.little : SkillLevel.notYet;
  }

  void _toExplaining() {
    // A new install has nothing to keep, and English is not taken as known.
    if (settings.spokenLanguages.isEmpty && learningCodes.isEmpty) {
      settings.languageModel = '1';
      return;
    }
    // What launch makes of the saved lists, which today's choice reads.
    ensureEnglishKnown();
    dropUnspokenLanguages();
    final learning = learningCodes;
    final codes = learning.isNotEmpty
        ? learning
        : <String>{for (final l in languages) l.code};
    final uses = <String, String>{};
    var waiting = false;
    for (final code in codes) {
      try {
        final use = settings.courseUse(code) ?? _shownToday(code);
        if (use == null) {
          // No decks and no index yet: it can be said next time.
          final downloads = deckDownloads;
          if (downloads != null && downloads.index == null) waiting = true;
          continue;
        }
        uses[code] = use;
        settings.setCourseUse(code, use, offered: _codesOf(code));
      } on Object catch (e, stack) {
        log.warning(describeError('Moving $code failed', e, stack));
        waiting = true;
      }
    }
    if (uses.isNotEmpty) {
      if (settings.explainingLanguage.isEmpty) {
        settings.explainingLanguage = _mostCommon(uses.values);
      }
      final usual = settings.explainingLanguage;
      for (final MapEntry(key: code, value: use) in uses.entries) {
        if (use != usual && settings.courseNative(code) == null) {
          settings.setCourseNative(code, use, offered: _codesOf(code));
        }
      }
    }
    if (!waiting) settings.languageModel = '1';
  }

  List<String> _codesOf(String code) => <String>[
    for (final option in madeIn(code)) option.native.code,
  ];

  /// What [code]'s course showed before ADR-0064: the language chosen for it
  /// while a deck teaches it from it, else the one that covers the most of its
  /// units, ties going to the best known; among those the learner speaks, else
  /// all. Read from the phone's decks, else from the index.
  String? _shownToday(String code) {
    var options = <({String code, int covered})>[
      for (final course in summaryOf(code)?.courses ?? const <SummaryCourse>[])
        (
          code: course.native,
          covered: course.hasPath ? course.coveredUnits : 0,
        ),
    ];
    if (options.isEmpty) {
      options = <({String code, int covered})>[
        for (final option in madeIn(code))
          (code: option.native.code, covered: option.covered ?? 0),
      ];
    }
    final spoken = <({String code, int covered})>[
      for (final option in options)
        if (settings.rankOf(option.code) != null) option,
    ];
    if (spoken.isNotEmpty) options = spoken;
    if (options.isEmpty) return null;
    final chosen = settings.courseNative(code);
    if (chosen != null && options.any((o) => o.code == chosen)) return chosen;
    int rank(String native) =>
        settings.rankOf(native) ?? settings.spokenLanguages.length;
    return options.reduce((best, o) {
      final more = o.covered.compareTo(best.covered);
      if (more != 0) return more > 0 ? o : best;
      return rank(o.code) < rank(best.code) ? o : best;
    }).code;
  }

  /// The language most of [codes] are; of several as common, the app's, else
  /// English, else the first.
  String _mostCommon(Iterable<String> codes) {
    final counts = <String, int>{};
    for (final code in codes) {
      counts[code] = (counts[code] ?? 0) + 1;
    }
    final most = counts.values.reduce(math.max);
    final tied = <String>[
      for (final MapEntry(:key, :value) in counts.entries)
        if (value == most) key,
    ];
    if (tied.contains(appLanguageCode)) return appLanguageCode;
    return tied.contains(englishCode) ? englishCode : tied.first;
  }
}
