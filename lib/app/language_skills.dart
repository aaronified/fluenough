import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback, listEquals;

import '../core/data/spoken_languages.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'placement_recheck.dart';

/// What the Languages page reads and writes of the app (#907): each
/// language's skills, kept in Settings, and the older lists they stay in
/// step with, so that everything that reads "languages learned" or "languages
/// known" goes on working.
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

  /// The skills of [language] shown as known and not to be changed or taught:
  /// the app's own language in its own script ([lockedSkills]), with the app
  /// in [app] (setup's choice; null: the app's own). A track a course already
  /// practises is not locked, so that it can still be changed or stopped
  /// (wiki, Plan-English-Course).
  Set<SkillKey> lockedKeys(SpokenLanguage language, {String? app}) {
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

  /// The skills of [language] whose knob does not go to Skip, with the app in
  /// [app]: the Read of English where it is learnt from another language, as
  /// its cards have no reading for a learner who skips the alphabet (wiki,
  /// Plan-English-Course). Write may be skipped: the alphabet stays while Read
  /// is in lessons.
  Set<SkillKey> noSkipKeys(SpokenLanguage language, {String? app}) =>
      language.code == englishCode && !assumesEnglish(app ?? appLanguageCode)
      ? <SkillKey>{const SkillKey(SkillKind.read, latinScript)}
      : const <SkillKey>{};

  /// The scripts a course of [language] starts with where [asked] are picked:
  /// those, else its first, or for Japanese both, as kana and kanji are each
  /// part of it. A [locked] script, the app's own, is never one of them.
  Set<String> startingScripts(
    SpokenLanguage language,
    Set<String>? asked,
    Set<SkillKey> locked,
  ) {
    final open = <String>[
      for (final script in language.scripts)
        if (!locked.contains(SkillKey(SkillKind.read, script))) script,
    ];
    final picked = <String>{
      for (final script in asked ?? const <String>{})
        if (!locked.contains(SkillKey(SkillKind.read, script))) script,
    };
    if (asked != null && (locked.isEmpty || picked.isNotEmpty)) return picked;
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
        lockedSkills(
          app,
          app,
        ).every((key) => skills.stateOf(key) != SkillState.learn);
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

  /// [language]'s skills as they are shown: what the learner said of them
  /// ([_savedSkills]), with the locked ones ([lockedKeys]) known whatever
  /// was said.
  LanguageSkills skillsOf(SpokenLanguage language) {
    var skills = _savedSkills(language);
    for (final key in lockedKeys(language)) {
      skills = skills.withState(key, SkillState.know);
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
    var skills = assumesEnglish(app)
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

  /// Once (owner, 2026-10-31): a saved Learn of the Latin script's Read or
  /// Write becomes Know, because everyone who knows English knows the Latin
  /// script. The older default made it Learn for every language learned in
  /// Latin letters. A language whose only Learn skills are those is left
  /// alone, so that it is not turned into one that learns nothing. Learn can
  /// still be chosen by hand afterwards, and is kept. Where English is not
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
      var next = skills;
      for (final kind in const <SkillKind>[SkillKind.read, SkillKind.write]) {
        final key = SkillKey(kind, latinScript);
        if (next.stateOf(key) == SkillState.learn) {
          next = next.withState(key, SkillState.know);
        }
      }
      if (next == skills) continue;
      if (skills.anyLearn && !next.anyLearn) continue;
      settings.setLanguageSkills(code, next.toStored());
      settings.setScriptsLearned(code, next.scriptsIn(SkillState.learn));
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

  /// Whether the skills set for [code] know a script of it, but neither
  /// Speak, Hear nor Gestures.
  bool readsOnly(String code) {
    final stored = settings.languageSkillsOf(code);
    if (stored == null) return false;
    final skills = LanguageSkills.fromStored(stored);
    return knownScriptsOf(code).isNotEmpty &&
        !skills.spokenLevel.isKnow &&
        skills.stateOf(const SkillKey(SkillKind.gesture)) != SkillState.know;
  }

  /// The scripts of [code] whose Read is known, as set on the Languages page.
  Set<String> knownScriptsOf(String code) => LanguageSkills.fromStored(
    settings.languageSkillsOf(code) ?? const <String, String>{},
  ).scriptsIn(SkillState.know, kinds: const <SkillKind>{SkillKind.read});

  /// Whether a level was found for [code]: placement credited its words, or a
  /// finished check found it at the very beginning, which credits nothing.
  bool levelFound(String code) =>
      settings.placedAtOf(code).isNotEmpty ||
      settings.placementRangesOf(code).isNotEmpty ||
      settings.skillLabelsOf(code).isNotEmpty;

  /// Saves [next] as [language]'s skills and brings the older lists in step:
  /// a language with a Learn skill is learned, in the scripts whose Read or
  /// Write is Learn; one with Speak or Hear known is spoken; Read known is
  /// a script read, which alone does not make the language spoken (#2429). A language with every skill Leave is back in the pool.
  void applySkills(SpokenLanguage language, LanguageSkills next) {
    final locked = lockedKeys(language);
    var shown = next;
    for (final key in locked) {
      shown = shown.withState(key, SkillState.know);
    }
    _keepLevels(language, shown, locked);
    _applyLists(language, shown, locked);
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

  /// The levels [next] says of [language], keeping one already kept that says
  /// the same: Know is "Well", or "I get by" where kept; Learn keeps a level
  /// up to "I get by", else "New"; Leave keeps one up to "A little", else
  /// "Not yet". A language never listed and left out of everything stays
  /// unlisted, but not one assumed known ([assumedSkills]), which would read
  /// as known again.
  void _keepLevels(
    SpokenLanguage language,
    LanguageSkills next,
    Set<SkillKey> locked,
  ) {
    final code = language.code;
    final kept = settings.languageLevelsOf(code);
    if (kept == null &&
        next.isAllLeave &&
        assumedSkills(code, appLanguageCode) == null) {
      return;
    }
    int level(SkillKey key) {
      final at = kept?[key.id];
      return switch (next.stateOf(key)) {
        SkillState.know =>
          at != null && at >= SkillLevel.getBy ? at : SkillLevel.well,
        SkillState.learn =>
          at == null
              ? SkillLevel.notYet
              : (at > SkillLevel.getBy ? SkillLevel.getBy : at),
        SkillState.leave =>
          at != null && at <= SkillLevel.little ? at : SkillLevel.notYet,
      };
    }

    settings.setLanguageLevels(
      code,
      keepingLocked(language, <String, int>{
        for (final key in skillShape(language)) key.id: level(key),
      }, locked),
    );
  }

  /// How well [language]'s skills are known and which of them lessons
  /// practise, as they are shown with the app in [app] (setup's choice; null:
  /// the app's own): the locked ones ([lockedKeys]) known whatever was said.
  LanguageStanding standingOf(SpokenLanguage language, {String? app}) =>
      savedStandingOf(language).knowing(lockedKeys(language, app: app));

  /// What the learner said of [language], with nothing locked laid over it.
  /// A language nothing was ever said of starts with the scripts known from
  /// another language known here too (#2427).
  LanguageStanding savedStandingOf(SpokenLanguage language) {
    final code = language.code;
    final shape = skillShape(language);
    var skills = _savedSkills(language);
    final levels = settings.languageLevelsOf(code);
    if (levels == null &&
        settings.languageSkillsOf(code) == null &&
        !learningCodes.contains(code) &&
        !settings.spokenLanguages.contains(code)) {
      for (final key in autoKnownKeysOf(code, shape)) {
        skills = skills.withState(key, SkillState.know);
      }
    }
    return LanguageStanding.read(skills, levels, shape);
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
  /// its skills, and the older lists in step.
  void applyStanding(SpokenLanguage language, LanguageStanding standing) {
    // Read before anything is written: it follows what is practised now.
    final locked = lockedKeys(language);
    final shown = standing.knowing(locked);
    settings.setLanguageLevels(
      language.code,
      keepingLocked(language, shown.toLevels(), locked),
    );
    _applyLists(language, shown.toSkills(), locked);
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

  /// Saves that the learner reads [language] at [level]. As on the sliders,
  /// at least one skill stays in lessons: where [level] would leave none, the
  /// reading stays in them at "I get by".
  void setReadLevel(SpokenLanguage language, int level) {
    final key = readKeyOf(language);
    if (key == null) return;
    final shape = skillShape(language);
    final standing = standingOf(language);
    var next = standing.withLevel(key, level, shape: shape);
    if (standing.practised.isNotEmpty && next.practised.isEmpty) {
      next = standing.withLevel(key, SkillLevel.getBy, shape: shape);
    }
    applyStanding(language, next);
  }

  /// Starts lessons in [language]: what they practised before the learner
  /// stopped, else every skill not known well, its scripts' Read and Write
  /// only for [scripts] ([startingScripts]). A locked skill ([lockedKeys])
  /// is never practised.
  void learnLanguage(SpokenLanguage language, {Set<String>? scripts}) {
    final shape = skillShape(language);
    final standing = standingOf(language);
    final locked = lockedKeys(language);
    final stopped = <SkillKey>[
      for (final key in shape)
        if (settings.stoppedSkillsOf(language.code).contains(key.id) &&
            !locked.contains(key) &&
            standing.level(key) < SkillLevel.well &&
            (key.script == null || (scripts?.contains(key.script) ?? true)))
          key,
    ];
    settings.setStoppedSkills(language.code, null);
    applyStanding(
      language,
      stopped.isNotEmpty
          ? standing.practising(stopped)
          : standing.learning(
              shape: shape,
              scripts: startingScripts(language, scripts, locked),
              known: autoKnownKeysOf(language.code, shape),
              locked: locked,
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
    applyStanding(language, standing.stopped());
  }

  /// Takes [language] out of the languages known: no level, no skill, in no
  /// list. One assumed known keeps an empty entry, or it would read as known
  /// again.
  void forgetLanguage(SpokenLanguage language) {
    final code = language.code;
    settings.setStoppedSkills(code, null);
    settings.setLevelClash(code, null);
    _applyLists(language, LanguageSkills(), const <SkillKey>{});
    settings.setLanguageLevels(code, null);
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

  /// Saves [next] as [language]'s skills and brings the older lists in step.
  /// The [locked] skills keep what was stored of them, where the entry holds
  /// anything: an empty one, never said or taken out, says nothing of them.
  void _applyLists(
    SpokenLanguage language,
    LanguageSkills next,
    Set<SkillKey> locked,
  ) {
    final code = language.code;
    var stored = next;
    if (settings.languageSkillsOf(code) case final saved?
        when saved.isNotEmpty) {
      final said = LanguageSkills.fromStored(saved);
      for (final key in locked) {
        stored = stored.withState(key, said.stateOf(key));
      }
    }
    settings.setLanguageSkills(code, stored.toStored());

    // Learned.
    final learning = learningCodes;
    if (next.anyLearn) {
      if (!learning.contains(code)) {
        setLearningLanguages(<String>[...learning, code]);
      }
      settings.learningChosen = true;
      settings.setScriptsLearned(code, next.scriptsIn(SkillState.learn));
    } else if (learning.contains(code)) {
      setLearningLanguages(<String>[
        for (final c in learning)
          if (c != code) c,
      ]);
    }

    // Spoken, and the scripts read. The list is never left empty: that is
    // what sends a first launch to the setup screen.
    final spoken = <String>[...settings.spokenLanguages];
    final speaks =
        next.stateOf(const SkillKey(SkillKind.speak)) == SkillState.know ||
        next.stateOf(const SkillKey(SkillKind.hear)) == SkillState.know ||
        next.stateOf(const SkillKey(SkillKind.gesture)) == SkillState.know;
    final reads = next.scriptsIn(
      SkillState.know,
      kinds: const <SkillKind>{SkillKind.read},
    );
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
    if (skills.stateOf(const SkillKey(SkillKind.gesture)) == SkillState.know) {
      return true;
    }
    if (skills.stateOf(const SkillKey(SkillKind.speak)) != SkillState.know ||
        skills.stateOf(const SkillKey(SkillKind.hear)) != SkillState.know) {
      return false;
    }
    final reads = skills.scriptsIn(
      SkillState.know,
      kinds: const <SkillKind>{SkillKind.read},
    );
    final writes = skills.scriptsIn(
      SkillState.know,
      kinds: const <SkillKind>{SkillKind.write},
    );
    return reads.intersection(writes).isNotEmpty;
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
}
