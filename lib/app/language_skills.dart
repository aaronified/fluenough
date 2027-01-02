import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback, listEquals;

import '../core/data/spoken_languages.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/review/review_pairs.dart';
import '../core/scheduling/lesson_rules.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'placement_recheck.dart';
import 'skill.dart';

/// What the Languages page reads and writes of the app (#907): each
/// language's skills, kept in Settings, and the older lists they stay in
/// step with, so that everything that reads "languages learned" or "languages
/// known" goes on working.
/// The per-language switch in Settings that [key]'s practice is kept in:
/// Understand's and Speak's. Null for every other skill, whose practice is
/// kept with what was said of it.
Skill? switchSkillOf(SkillKey key) => switch (key.kind) {
  SkillKind.hear => Skill.listening,
  SkillKind.speak => Skill.speaking,
  _ => null,
};

extension LanguageSkillsOnState on AppState {
  /// The scripts [language] has skills for, as decks name them: its own
  /// first. A sign language names none, so it has no Read or Write.
  List<String> skillScripts(SpokenLanguage language) => language.scripts;

  /// The rows of [language]'s skills.
  List<SkillKey> skillShape(SpokenLanguage language) => skillsOfLanguage(
    skillScripts(language),
    scriptOnly: language.scriptOnly,
    sign: language.isSign,
    typed: language.typed,
  );

  /// Where [script] of [language] is kept in `scripts_read`.
  String _readKey(SpokenLanguage language, String script) =>
      language.scripts.isEmpty ? language.code : language.readKey(script);

  /// The scripts [language] has an answer for in `scripts_read`: those it has
  /// skills for, or for a sign language one unnamed, `''`, kept under its
  /// code, so that "speaks it" is still an answer.
  List<String> _answered(SpokenLanguage language) =>
      language.scripts.isEmpty ? const <String>[''] : language.scripts;

  /// The skills of [language] never practised, with the app in [app] (setup's
  /// choice; null: the app's own): the app's own language in its own script
  /// ([lockedSkills]). A track a course already practises is not one, so that
  /// it can still be changed or stopped (wiki, Plan-English-Course).
  Set<SkillKey> untaughtKeys(SpokenLanguage language, {String? app}) {
    final own = lockedSkills(language.code, app ?? appLanguageCode);
    if (own.isEmpty) return own;
    final practised = learningCodes.contains(language.code)
        ? _savedSkills(language)
        : LanguageSkills();
    return <SkillKey>{
      for (final track in skillPairs(skillShape(language)))
        if (track.every(
          (key) =>
              own.contains(key) && practised.stateOf(key) != SkillState.learn,
        ))
          ...track,
    };
  }

  /// The Read and Write of the app's script in a language other than the
  /// app's: its letters are known with the app in them (owner, 2026-12-27).
  /// Their switches in lessons stay.
  Set<SkillKey> _appLetters(SpokenLanguage language, String app) =>
      language.code == app
      ? const <SkillKey>{}
      : <SkillKey>{
          for (final key in skillShape(language))
            if (key.script == scriptOfApp(app)) key,
        };

  /// The skills of [language] shown at "Know it" and not to be changed, with
  /// the app in [app]: those never practised ([untaughtKeys]) and, in every
  /// other language, the letters of the app's script.
  Set<SkillKey> lockedKeys(SpokenLanguage language, {String? app}) =>
      <SkillKey>{
        ...untaughtKeys(language, app: app),
        ..._appLetters(language, app ?? appLanguageCode),
      };

  /// Whether [language]'s course has lessons in the letters of [script]: one
  /// of its letter decks ([AppStateCourses.letterScriptOf]) is written in it.
  /// With no deck of the language on the phone, what the index says of its own
  /// script. Null where neither says.
  bool? teachesLetters(SpokenLanguage language, String script) {
    final code = language.code;
    final decks = decksOf(code);
    if (decks.isNotEmpty) {
      return decks.any((e) => letterScriptOf(e) == script);
    }
    final listed = deckDownloads?.index?.languages
        .where((l) => l.code == code)
        .firstOrNull;
    if (listed == null) return null;
    if (!listed.scriptDecks) return false;
    return listed.script == script ? true : null;
  }

  /// The switches of [language] that stay on while its letters are not known,
  /// with the app in [app]: the Read of English where it is learnt from
  /// another language, as its cards have no reading for a learner without the
  /// alphabet (wiki, Plan-English-Course).
  Set<SkillKey> heldKeys(SpokenLanguage language, {String? app}) =>
      language.code == englishCode && !assumesEnglish(app ?? appLanguageCode)
      ? <SkillKey>{const SkillKey(SkillKind.read, latinScript)}
      : const <SkillKey>{};

  /// The scripts a course of [language] starts with where [asked] are picked:
  /// those, else its first, or for Japanese both, as kana and kanji are each
  /// part of it. An [untaught] script, the app's own, is never one of them.
  Set<String> startingScripts(
    SpokenLanguage language,
    Set<String>? asked,
    Set<SkillKey> untaught,
  ) {
    final open = <String>[
      for (final script in language.scripts)
        if (!untaught.contains(SkillKey(SkillKind.read, script))) script,
    ];
    final picked = <String>{
      for (final script in asked ?? const <String>{})
        if (!untaught.contains(SkillKey(SkillKind.read, script))) script,
    };
    if (asked != null && (untaught.isEmpty || picked.isNotEmpty)) return picked;
    return (language.code == 'ja' ? open : open.take(1)).toSet();
  }

  /// Whether [script] of [language] (null: speaking and listening) is locked
  /// on the setup's pills: the app's own language in its own script.
  bool isLocked(SpokenLanguage language, [String? script]) =>
      language.code == appLanguageCode &&
      (script == null || script == language.script);

  /// Whether every skill of [language] is locked, so that there is nothing of
  /// it to learn: the app's language, written in one script.
  bool isWhollyLocked(SpokenLanguage language) =>
      language.code == appLanguageCode && language.scripts.length < 2;

  /// Whether the app's language counts as known where the languages known are
  /// read, for reviews and facts: its sliders are locked, so it cannot be said
  /// there, and switching the app records nothing. Nothing is saved for it.
  /// Not while a course practises it in its own script, which is not locked
  /// ([lockedKeys]).
  bool get appLanguageKnown {
    final app = appLanguageCode;
    if (!learningCodes.contains(app)) return true;
    final skills = LanguageSkills.fromStored(
      settings.languageSkillsOf(app) ?? const <String, String>{},
    );
    // A course that only the older lists hold practises its speech.
    return skills.anyLearn &&
        lockedSkills(app, app).every(
          (key) =>
              skills.stateOf(key) != SkillState.learn || _switchedOff(app, key),
        );
  }

  /// The languages the learner knows, by code, in their order, with the app's
  /// last where it is not among them ([appLanguageKnown]).
  List<String> get knownLanguages {
    final spoken = settings.spokenLanguages;
    final app = appLanguageCode;
    return spoken.contains(app) || !appLanguageKnown
        ? spoken
        : <String>[...spoken, app];
  }

  bool _switchedOff(String code, SkillKey key) {
    final skill = switchSkillOf(key);
    return skill != null && settings.isOffFor(skill, code);
  }

  /// [language]'s skills as they are shown: what the learner said of them
  /// ([_switchedSkills]), with the untaught ones ([untaughtKeys]) known
  /// whatever was said.
  LanguageSkills skillsOf(SpokenLanguage language) {
    var skills = _switchedSkills(language);
    for (final key in untaughtKeys(language)) {
      skills = skills.withState(key, SkillState.know);
    }
    return skills;
  }

  /// [_savedSkills], with a course's Understand and Speak learnt where their
  /// switch is on, and known or left as their level says where it is off.
  LanguageSkills _switchedSkills(SpokenLanguage language) {
    final code = language.code;
    var skills = _savedSkills(language);
    if (!learningCodes.contains(code) || !skills.anyLearn) return skills;
    final levels = settings.languageLevelsOf(code);
    for (final key in skillShape(language)) {
      if (switchSkillOf(key) == null) continue;
      skills = skills.withState(
        key,
        !_switchedOff(code, key)
            ? SkillState.learn
            : (levels?[key.id] ?? SkillLevel.notYet) >= SkillLevel.getBy
            ? SkillState.know
            : SkillState.leave,
      );
    }
    return skills;
  }

  /// What the learner said about [language]'s skills: what they set on the
  /// Languages page, else the older lists read as skills, so that nobody
  /// sees a change before they edit.
  LanguageSkills _savedSkills(SpokenLanguage language) {
    final code = language.code;
    final app = appLanguageCode;
    final stored = settings.languageSkillsOf(code);
    if (stored != null) {
      // Skills are kept for the whole app, the learned lists per profile: a
      // profile whose own list disagrees with the stored Learn (another
      // profile edited it) reads its own list instead.
      final skills = LanguageSkills.fromStored(stored);
      if (skills.anyLearn == learningCodes.contains(code)) return skills;
    }
    final read = language.scriptsReadIn(settings.scriptsRead);
    final legacy = skillsFromLegacy(
      scripts: skillScripts(language),
      learned: learningCodes.contains(code) && settings.learningChosen,
      known: settings.spokenLanguages.contains(code),
      learnedScripts: settings.scriptsLearned(
        code,
        // A notation's one script is known before its decks are on the phone.
        primary: language.isNotation && language.script != null
            ? language.script!
            : primaryScript(code),
      ),
      readsScript: (s) =>
          read?.contains(language.scripts.isEmpty ? '' : s) ?? false,
      scriptOnly: language.scriptOnly,
      sign: language.isSign,
      typed: language.typed,
    );
    // A course's Latin letters are known where English is, and stay in its
    // lessons; [_levelsOf] says they are known.
    var skills = assumesEnglish(app) && !learningCodes.contains(code)
        ? withLatinKnown(legacy, skillScripts(language))
        : legacy;
    // The app's language, and English where it is assumed, are known until
    // the learner says otherwise.
    if (stored == null &&
        settings.languageLevelsOf(code) == null &&
        !learningCodes.contains(code)) {
      final assumed = assumedSkills(code, app);
      for (final key in assumed?.held ?? const <SkillKey>[]) {
        skills = skills.withState(key, SkillState.know);
      }
    }
    return skills;
  }

  /// Makes English known in all four skills (#926) for an install from
  /// before, as the migration does, where English is assumed: one that has
  /// levels for English keeps them, as the learner may have said them. The
  /// older lists follow, so that everything reading "languages known" sees it.
  /// English goes last: the languages are in the learner's order. A first
  /// launch (no spoken language yet) is left to the setup, which saves English
  /// with its answers.
  void ensureEnglishKnown() {
    if (settings.spokenLanguages.isEmpty) return;
    if (!assumesEnglish(appLanguageCode)) return;
    if (learningCodes.contains('en')) return;
    if (settings.languageLevelsOf(englishCode) != null) return;
    settings.setLanguageSkills('en', englishKnownByDefault().toStored());
    final spoken = settings.spokenLanguages;
    if (!spoken.contains('en')) {
      settings.spokenLanguages = <String>[...spoken, 'en'];
    }
    if (settings.scriptsRead['en'] != true) {
      settings.scriptsRead = <String, bool>{
        ...settings.scriptsRead,
        'en': true,
      };
    }
  }

  /// Once (owner, 2026-10-31): the Latin letters of a language that reads or
  /// writes them in lessons are known, because everyone who knows English
  /// knows them; lessons go on practising the words. Where English is not
  /// assumed, neither is the Latin script, and nothing saved is changed.
  void ensureLatinKnown() {
    if (settings.latinKnownDone) return;
    settings.latinKnownDone = true;
    if (!assumesEnglish(appLanguageCode)) return;
    for (final code in settings.languagesWithSkills.toList()) {
      if (code == englishCode) continue;
      final skills = LanguageSkills.fromStored(
        settings.languageSkillsOf(code) ?? const <String, String>{},
      );
      final levels = settings.languageLevelsOf(code);
      if (levels == null) continue;
      final next = Map<String, int>.of(levels);
      for (final kind in const <SkillKind>[SkillKind.read, SkillKind.write]) {
        final key = SkillKey(kind, latinScript);
        if (skills.stateOf(key) == SkillState.learn) {
          next[key.id] = SkillLevel.well;
        }
      }
      settings.setLanguageLevels(code, next);
    }
  }

  /// Takes out of the languages spoken each one whose skills, as set on the
  /// Languages page, say it is only read: an earlier version listed a language
  /// as spoken for its script alone (#2429). The scripts read stay.
  void dropUnspokenLanguages() {
    final spoken = settings.spokenLanguages;
    final kept = <String>[
      for (final code in spoken)
        if (!readsOnly(code)) code,
    ];
    if (kept.isEmpty || kept.length == spoken.length) return;
    settings.spokenLanguages = kept;
  }

  /// Adds [language] to the languages the learner speaks, as they asked. One
  /// whose skills are set on the Languages page is said to be spoken there
  /// too, so that [dropUnspokenLanguages] keeps it.
  void addSpokenLanguage(SpokenLanguage language) {
    if (settings.languageSkillsOf(language.code) != null) {
      applySkills(
        language,
        skillsOf(language).withSpokenLevel(SpokenLevel.hearSpeak),
      );
    }
    final spoken = settings.spokenLanguages;
    if (spoken.contains(language.code)) return;
    settings.spokenLanguages = <String>[...spoken, language.code];
  }

  /// Whether [key] of [code] is known, going by the [stored] skills and the
  /// levels: well, or at "I get by" and switched off, and the letters of the
  /// app's script in every other language.
  bool _knows(String code, SkillKey key, LanguageSkills stored) {
    if (stored.stateOf(key) == SkillState.know) return true;
    final app = appLanguageCode;
    if (code != app && key.script == scriptOfApp(app)) return true;
    final level = settings.languageLevelsOf(code)?[key.id];
    return level == SkillLevel.well ||
        (_switchedOff(code, key) && (level ?? 0) >= SkillLevel.getBy);
  }

  /// Whether the skills set for [code] know a script of it, but neither
  /// Speak, Hear nor Gestures.
  bool readsOnly(String code) {
    final stored = settings.languageSkillsOf(code);
    if (stored == null) return false;
    final skills = LanguageSkills.fromStored(stored);
    return knownScriptsOf(code).isNotEmpty &&
        !_knows(code, const SkillKey(SkillKind.speak), skills) &&
        !_knows(code, const SkillKey(SkillKind.hear), skills) &&
        !_knows(code, const SkillKey(SkillKind.gesture), skills);
  }

  /// The scripts of [code] whose Read is known, as set on the Languages page.
  Set<String> knownScriptsOf(String code) {
    final levels = settings.languageLevelsOf(code);
    return <String>{
      ...LanguageSkills.fromStored(
        settings.languageSkillsOf(code) ?? const <String, String>{},
      ).scriptsIn(SkillState.know, kinds: const <SkillKind>{SkillKind.read}),
      for (final MapEntry(:key, :value)
          in (levels ?? const <String, int>{}).entries)
        if (value == SkillLevel.well)
          if (SkillKey.parse(key) case SkillKey(
            kind: SkillKind.read,
            :final script?,
          ))
            script,
    };
  }

  /// Whether a level was found for [code]: placement credited its words, or a
  /// finished check found it at the very beginning, which credits nothing.
  bool levelFound(String code) =>
      settings.placedAtOf(code).isNotEmpty ||
      settings.placementRangesOf(code).isNotEmpty ||
      settings.skillLabelsOf(code).isNotEmpty;

  /// Saves [next] as [language]'s skills and brings the older lists in step:
  /// a language with a Learn skill is learned, in the scripts whose Read or
  /// Write is Learn; one with Speak or Hear known is spoken; Read known is
  /// a script read, which alone does not make the language spoken (#2429). A
  /// language with every skill Leave is back in the pool.
  void applySkills(SpokenLanguage language, LanguageSkills next) {
    final code = language.code;
    final kept = settings.languageLevelsOf(code);
    final before = standingOf(language);
    // A language never listed and left out of everything stays unlisted, but
    // not one assumed known ([assumedSkills]), which would read as known
    // again.
    final unlisted =
        kept == null &&
        next.isAllLeave &&
        assumedSkills(code, appLanguageCode) == null;
    // The level each state says, keeping one already kept that says the same:
    // Know is "Well", or "I get by" where kept; Learn keeps the level, else
    // "New"; Leave keeps one up to "A little", else "Not yet".
    int level(SkillKey key) {
      final at = kept?[key.id];
      return switch (next.stateOf(key)) {
        SkillState.know =>
          at != null && at >= SkillLevel.getBy ? at : SkillLevel.well,
        SkillState.learn => at ?? SkillLevel.notYet,
        SkillState.leave =>
          at != null && at <= SkillLevel.little ? at : SkillLevel.notYet,
      };
    }

    final shape = skillShape(language);
    final levels = <SkillKey, int>{for (final key in shape) key: level(key)};
    final practised = <SkillKey>{
      for (final key in shape)
        if (next.stateOf(key) == SkillState.learn) key,
    };
    _apply(
      language,
      LanguageStanding(
        levels: levels,
        practised: practised,
        auto: <SkillKey>{
          ...before.auto.difference(practised),
          for (final key in before.practised.difference(practised))
            if (switchSkillOf(key) != null && levels[key] == SkillLevel.well)
              key,
        },
      ),
      writeLevels: !unlisted,
      // One left out of everything reads nothing, the app's letters too.
      letters: !next.isAllLeave,
    );
  }

  /// [levels] to be saved for [language], with what was already said of its
  /// [locked] skills left as it was: what is shown of them is never written
  /// over it.
  Map<String, int> keepingLocked(
    SpokenLanguage language,
    Map<String, int> levels,
    Set<SkillKey> locked,
  ) {
    final kept = settings.languageLevelsOf(language.code);
    return <String, int>{
      ...levels,
      for (final key in locked) key.id: ?kept?[key.id],
    };
  }

  /// How well [language]'s skills are known and which of them lessons
  /// practise, as they are shown with the app in [app] (setup's choice; null:
  /// the app's own): the locked ones ([lockedKeys]) known whatever was said.
  LanguageStanding standingOf(SpokenLanguage language, {String? app}) =>
      savedStandingOf(language).knowing(
        lockedKeys(language, app: app),
        untaught: untaughtKeys(language, app: app),
      );

  /// What the learner said of [language], with nothing locked laid over it.
  /// A language nothing was ever said of starts with the scripts known from
  /// another language known here too (#2427).
  LanguageStanding savedStandingOf(SpokenLanguage language) {
    final code = language.code;
    final shape = skillShape(language);
    var skills = _switchedSkills(language);
    final levels = settings.languageLevelsOf(code);
    if (levels == null &&
        settings.languageSkillsOf(code) == null &&
        !learningCodes.contains(code) &&
        !settings.spokenLanguages.contains(code)) {
      for (final key in autoKnownKeysOf(code, shape)) {
        skills = skills.withState(key, SkillState.know);
      }
    }
    return LanguageStanding.read(
      skills,
      _levelsOf(language),
      shape,
      auto: <SkillKey>{
        for (final id in settings.autoOffOf(code)) ?SkillKey.parse(id),
      },
    );
  }

  /// The levels kept of [language]; for a course from before levels, where
  /// English is assumed, its Latin letters known.
  Map<String, int>? _levelsOf(SpokenLanguage language) {
    final code = language.code;
    final levels = settings.languageLevelsOf(code);
    if (levels != null ||
        code == englishCode ||
        !learningCodes.contains(code) ||
        !assumesEnglish(appLanguageCode)) {
      return levels;
    }
    return <String, int>{
      for (final key in skillShape(language))
        if (key.script == latinScript) key.id: SkillLevel.well,
    };
  }

  /// Whether [language] is one of the learner's: learned, known at "I get by"
  /// or better, or known a little and not stopped. One given only "Not yet",
  /// or stopped below "I get by", is not listed, though its levels are kept.
  bool listsLanguage(SpokenLanguage language) {
    if (!skillsOf(language).isAllLeave) return true;
    final code = language.code;
    final levels = settings.languageLevelsOf(code);
    return settings.stoppedSkillsOf(code).isEmpty &&
        (levels?.values.any((level) => level > SkillLevel.notYet) ?? false);
  }

  /// Saves [standing] as what the learner says of [language]: its levels,
  /// its skills and switches, and the older lists in step.
  void applyStanding(SpokenLanguage language, LanguageStanding standing) =>
      _apply(language, standing);

  /// [applyStanding]; with [stop], the language leaves lessons. It also
  /// leaves them where nothing is left practised of what was. Without
  /// [letters], the app's letters are not laid over [standing].
  void _apply(
    SpokenLanguage language,
    LanguageStanding standing, {
    bool stop = false,
    bool writeLevels = true,
    bool letters = true,
  }) {
    final code = language.code;
    // Read before anything is written: they follow what is practised now.
    final untaught = untaughtKeys(language);
    final locked = lockedKeys(language);
    final shown = standing.knowing(
      letters ? locked : untaught,
      untaught: untaught,
    );
    final leaving =
        shown.practised.isEmpty &&
        (stop || standingOf(language).practised.isNotEmpty);
    // A course every switch of which Settings turned off stays a course.
    final course =
        !leaving &&
        (shown.practised.isNotEmpty || learningCodes.contains(code));
    if (writeLevels) {
      final kept = settings.languageLevelsOf(code);
      final levels = keepingLocked(language, shown.toLevels(), locked);
      if (!course) {
        // Nothing to keep of letters never said of a language only known.
        for (final key in _appLetters(language, appLanguageCode)) {
          if (kept?[key.id] == null) levels.remove(key.id);
        }
      }
      settings.setLanguageLevels(code, levels);
    }
    _applyLists(language, shown, course: course, untaught: untaught);
  }

  /// The Read of [language]'s first script: what says whether it can explain
  /// lessons. Null for a language with no script to read.
  SkillKey? readKeyOf(SpokenLanguage language) {
    final reads = <SkillKey>[
      for (final key in skillShape(language))
        if (key.kind == SkillKind.read) key,
    ];
    final own = ownScriptOf(language.code);
    return reads.where((k) => k.script == own).firstOrNull ?? reads.firstOrNull;
  }

  /// Saves that the learner reads [language] at [level]; what lessons
  /// practise stays.
  void setReadLevel(SpokenLanguage language, int level) {
    final key = readKeyOf(language);
    if (key == null) return;
    applyStanding(
      language,
      standingOf(language).withLevel(key, level, shape: skillShape(language)),
    );
  }

  /// The Understand and Speak of [language] switched off by hand, in the
  /// language's card or in Settings: lessons leave them off. One "Know it"
  /// switched off is not among them: it follows the level.
  Set<SkillKey> handOffKeys(SpokenLanguage language) {
    final code = language.code;
    final auto = settings.autoOffOf(code);
    return <SkillKey>{
      for (final key in skillShape(language))
        if (_switchedOff(code, key) && !auto.contains(key.id)) key,
    };
  }

  /// Starts lessons in [language]: what they practised before the learner
  /// stopped, else every skill not known well, its scripts' Read and Write
  /// only for [scripts] ([startingScripts]). An untaught skill
  /// ([untaughtKeys]) is never practised.
  void learnLanguage(SpokenLanguage language, {Set<String>? scripts}) {
    final code = language.code;
    final shape = skillShape(language);
    final standing = standingOf(language);
    final untaught = untaughtKeys(language);
    final off = handOffKeys(language);
    final stopped = <SkillKey>[
      for (final key in shape)
        if (settings.stoppedSkillsOf(code).contains(key.id) &&
            !untaught.contains(key) &&
            !off.contains(key) &&
            (key.script == null || (scripts?.contains(key.script) ?? true)))
          key,
    ];
    settings.setStoppedSkills(code, null);
    applyStanding(
      language,
      stopped.isNotEmpty
          ? standing.practising(stopped)
          : standing.learning(
              shape: shape,
              scripts: startingScripts(language, scripts, untaught),
              known: autoKnownKeysOf(code, shape),
              locked: untaught,
              off: off,
            ),
    );
  }

  /// Takes [language] out of lessons, keeping its levels and what was
  /// practised, for a later [learnLanguage].
  void stopLearning(SpokenLanguage language) {
    final standing = standingOf(language);
    settings.setStoppedSkills(language.code, <String>{
      for (final key in standing.practised) key.id,
    });
    _apply(language, standing.stopped(), stop: true);
  }

  /// Takes [language] out of the languages known: no level, no skill, no
  /// switch, in no list. One assumed known keeps an empty entry, or it would
  /// read as known again.
  void forgetLanguage(SpokenLanguage language) {
    final code = language.code;
    settings.setStoppedSkills(code, null);
    settings.setLevelClash(code, null);
    _applyLists(
      language,
      LanguageStanding(),
      course: false,
      untaught: const <SkillKey>{},
      forget: true,
    );
    settings.setLanguageLevels(code, null);
    settings.setAutoOff(code, const <String>{});
    for (final skill in const <Skill>[Skill.listening, Skill.speaking]) {
      settings.setOffFor(skill, code, false);
    }
    if (assumedSkills(code, appLanguageCode) == null) {
      settings.setLanguageSkills(code, null);
    }
  }

  /// What puts the learner's language choices back as they are now, for
  /// Undo.
  VoidCallback languageUndo() {
    final choices = settings.languageChoices;
    final learning = learningCodes.toList();
    return () {
      settings.restoreLanguageChoices(choices);
      if (!listEquals(learningCodes.toList(), learning)) {
        setLearningLanguages(learning);
      }
      unawaited(settleDownloads());
    };
  }

  /// What `language_skills` holds of [shown]. A course's Understand and Speak
  /// are held learnt whatever their switch says, which Settings keeps; its
  /// other skills are learnt where practised. A skill not practised is known
  /// from "I get by" up. What was said of a locked skill stays, where the
  /// entry holds anything: an empty one, never said or taken out, says nothing.
  LanguageSkills _storedSkills(
    SpokenLanguage language,
    LanguageStanding shown, {
    required bool course,
    required Set<SkillKey> untaught,
    required bool forget,
  }) {
    final code = language.code;
    final entry = settings.languageSkillsOf(code);
    final saved = entry != null && entry.isNotEmpty
        ? LanguageSkills.fromStored(entry)
        : null;
    final locked = forget ? const <SkillKey>{} : lockedKeys(language);
    var stored = LanguageSkills();
    for (final key in skillShape(language)) {
      final known = shown.knows(key) ? SkillState.know : SkillState.leave;
      SkillState state;
      if (untaught.contains(key) ||
          (locked.contains(key) && !shown.practises(key))) {
        final said = saved?.stateOf(key);
        state =
            said ??
            (course || untaught.contains(key) ? known : SkillState.leave);
        if (state == SkillState.learn) state = SkillState.know;
      } else if (course &&
          (switchSkillOf(key) != null || shown.practises(key))) {
        state = SkillState.learn;
      } else {
        state = known;
      }
      stored = stored.withState(key, state);
    }
    return stored;
  }

  /// Brings the stored skills, the switches and the older lists in step with
  /// [shown]; [course] says whether lessons take [language].
  void _applyLists(
    SpokenLanguage language,
    LanguageStanding shown, {
    required bool course,
    required Set<SkillKey> untaught,
    bool forget = false,
  }) {
    final code = language.code;
    final shape = skillShape(language);
    final stored = _storedSkills(
      language,
      shown,
      course: course,
      untaught: untaught,
      forget: forget,
    );
    if (course) {
      for (final key in shape) {
        final skill = switchSkillOf(key);
        if (skill == null || untaught.contains(key)) continue;
        settings.setOffFor(skill, code, !shown.practises(key));
      }
    }
    settings.setAutoOff(code, <String>{
      for (final key in shown.auto)
        if (switchSkillOf(key) != null) key.id,
    });
    settings.setLanguageSkills(code, stored.toStored());

    // Learned, in the scripts practised, else those whose letters are known.
    final learning = learningCodes;
    if (course) {
      if (!learning.contains(code)) {
        setLearningLanguages(<String>[...learning, code]);
      }
      settings.learningChosen = true;
      var scripts = <String>{
        for (final key in shape)
          if (shown.practises(key)) ?key.script,
      };
      if (scripts.isEmpty) {
        scripts = <String>{
          for (final key in shape)
            if (key.kind == SkillKind.read &&
                shown.level(key) == SkillLevel.well)
              key.script!,
        };
      }
      settings.setScriptsLearned(code, scripts);
    } else if (learning.contains(code)) {
      setLearningLanguages(<String>[
        for (final c in learning)
          if (c != code) c,
      ]);
    }

    // Spoken, and the scripts read. The list is never left empty: that is
    // what sends a first launch to the setup screen.
    final spoken = <String>[...settings.spokenLanguages];
    final speaks = shape.any((k) => k.script == null && shown.knows(k));
    final reads = <String>{
      for (final key in shape)
        if (key.kind == SkillKind.read && shown.knows(key)) key.script!,
    };
    final answers = Map<String, bool>.of(settings.scriptsRead);
    if (language.isNotation) {
      // A notation (the IPA, braille) is not a language the learner speaks or
      // reads through: it stays out of both lists, and its skills are kept as
      // set. An older list that holds it is left as it was.
    } else {
      if (speaks) {
        if (!spoken.contains(code)) spoken.add(code);
      } else if (spoken.length > 1) {
        spoken.remove(code);
      }
      // The sole spoken language stays listed, but reads only what the page
      // says.
      if (reads.isNotEmpty || spoken.contains(code)) {
        for (final script in _answered(language)) {
          answers[_readKey(language, script)] = reads.contains(script);
        }
      } else {
        answers.removeWhere((key, _) => readKeyLanguage(key) == code);
      }
    }
    settings.spokenLanguages = spoken;
    settings.scriptsRead = answers;
  }

  /// Whether any profile learns [code], by its own list or the one a profile
  /// without its own follows.
  bool _anyProfileLearns(String code) {
    if (learningCodes.contains(code)) return true;
    for (final profile in profiles) {
      if ((profile.languages ?? settings.learningLanguages).contains(code)) {
        return true;
      }
    }
    return false;
  }

  /// What this reviewer has said about themselves: the languages they know
  /// and whether they read each one's script (#462). Know means hear, say
  /// and read and write in at least one script (owner, 2026-11-05): a language
  /// with skills set on the Languages page that does not have all of those
  /// is not known here, even when it is in the older spoken list. A language
  /// with no skills set there is read from the older lists, as before. The
  /// app's language is known, its own script read, whatever is saved of it
  /// ([appLanguageKnown]).
  ReviewerLanguages reviewerLanguages() {
    final app = appLanguageKnown ? appLanguageCode : null;
    return ReviewerLanguages(
      known: <String>{
        for (final code in settings.spokenLanguages)
          if (_knowsFully(code)) code,
        ?app,
      },
      readsScript: <String, bool>{...settings.scriptsRead, ?app: true},
    );
  }

  bool _knowsFully(String code) {
    final stored = settings.languageSkillsOf(code);
    if (stored == null) return true;
    final skills = LanguageSkills.fromStored(stored);
    bool knows(SkillKey key) => _knows(code, key, skills);
    if (knows(const SkillKey(SkillKind.gesture))) return true;
    if (!knows(const SkillKey(SkillKind.speak)) ||
        !knows(const SkillKey(SkillKind.hear))) {
      return false;
    }
    final scripts = <String>{
      for (final key in skills.held) ?key.script,
      for (final id in settings.languageLevelsOf(code)?.keys ?? <String>[])
        ?SkillKey.parse(id)?.script,
    };
    return scripts.any(
      (script) =>
          knows(SkillKey(SkillKind.read, script)) &&
          knows(SkillKey(SkillKind.write, script)),
    );
  }

  /// Whether a course taught in [code] is ticked in Languages you review and
  /// can be reviewed (both languages known, both scripts read). Ticking is
  /// the review flag (owner, 2026-11-05): it keeps the course's decks, which
  /// are neither marked for removal nor removed while it is ticked. A known
  /// language with no tick keeps none, and nothing is reviewed until a
  /// course is ticked.
  bool reviewsLanguage(String code) => reviewedPairs(
    chosenPairs: settings.reviewPairs,
    chosenLanguages: settings.reviewLanguages,
    offered: <ReviewPair>{
      for (final deck in decks)
        ReviewPair(deck.language.code, deck.deck.native.code),
    },
    reviewer: reviewerLanguages(),
  ).any((pair) => pair.target == code);

  /// At an app open: removes the decks of every language the Languages page
  /// edited and left with no Learn skill. Know needs no decks, and a
  /// language back in the pool needs none either; progress stays in the
  /// review log, by card id. A language never edited there is untouched.
  Future<void> removeUnneededDecks() async {
    final downloads = deckDownloads;
    if (downloads == null) return;
    for (final code in settings.languagesWithSkills.toList()) {
      final stored =
          settings.languageSkillsOf(code) ?? const <String, String>{};
      final skills = LanguageSkills.fromStored(stored);
      if (skills.anyLearn) continue;
      // An entry that holds keys but reads as nothing is unreadable, not
      // Leave: keep it and its decks.
      if (skills.isAllLeave && stored.isNotEmpty) continue;
      // Skills are kept for the whole app: another profile that still learns
      // the language keeps its decks.
      if (_anyProfileLearns(code)) continue;
      // A course the learner reviews uses the decks.
      if (reviewsLanguage(code)) continue;
      if (downloads.hasDecks(code)) await downloads.remove(code);
      // One with levels stays listed, so it keeps its entry. So does one
      // assumed known, or it would read as known again ([forgetLanguage]).
      if (assumedSkills(code, appLanguageCode) == null &&
          skills.isAllLeave &&
          settings.languageLevelsOf(code) == null) {
        settings.setLanguageSkills(code, null);
      }
    }
  }

  /// What [code]'s lessons ask: its switches and how well its letters are
  /// known ([LessonRules]). The Read and Write switches and the letters say
  /// nothing of a language not learned.
  LessonRules lessonRulesOf(String code) =>
      keptFor<LessonRules>(code, 'lessonRules', () => _lessonRules(code));

  LessonRules _lessonRules(String code) {
    var understand = !settings.isOffFor(Skill.listening, code);
    var speak = !settings.isOffFor(Skill.speaking, code);
    if (!learningCodes.contains(code)) {
      return LessonRules(understand: understand, speak: speak);
    }
    final app = appLanguageCode;
    final appScript = scriptOfApp(app);
    final stored = LanguageSkills.fromStored(
      settings.languageSkillsOf(code) ?? const <String, String>{},
    );
    final levels = settings.languageLevelsOf(code);
    // The app's own language is not heard or said in lessons of it.
    bool untaught(SkillKey key) =>
        code == app &&
        stored.anyLearn &&
        stored.stateOf(key) != SkillState.learn;
    understand &= !untaught(const SkillKey(SkillKind.hear));
    speak &= !untaught(const SkillKey(SkillKind.speak));
    final scripts = <String>{
      primaryScript(code),
      for (final key in stored.held) ?key.script,
      for (final id in levels?.keys ?? const <String>[])
        ?SkillKey.parse(id)?.script,
    };
    // With no skills stored, a course practises the scripts it is learned in,
    // as its card shows.
    final older = settings.languageSkillsOf(code) == null
        ? settings.scriptsLearned(code, primary: primaryScript(code))
        : const <String>{};
    bool well(SkillKey key) {
      final practised =
          stored.stateOf(key) == SkillState.learn || older.contains(key.script);
      if (key.script == appScript && (code != app || !practised)) return true;
      if (levels?[key.id] case final level?) return level == SkillLevel.well;
      if (stored.stateOf(key) == SkillState.know) return true;
      return levels == null &&
          key.script == latinScript &&
          code != englishCode &&
          assumesEnglish(app);
    }

    return LessonRules(
      understand: understand,
      speak: speak,
      scripts: scripts,
      typed: languageByCode(code)?.typed ?? true,
      switchedOff: <String>{
        // A course only the older lists hold has no switch off.
        if (stored.anyLearn)
          for (final script in scripts)
            for (final kind in const <SkillKind>[
              SkillKind.read,
              SkillKind.write,
            ])
              if (stored.stateOf(SkillKey(kind, script)) != SkillState.learn)
                SkillKey(kind, script).id,
      },
      readKnown: <String>{
        for (final script in scripts)
          if (well(SkillKey(SkillKind.read, script))) script,
      },
      writeKnown: <String>{
        for (final script in scripts)
          if (well(SkillKey(SkillKind.write, script))) script,
      },
    );
  }
}
