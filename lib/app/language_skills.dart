import '../core/data/spoken_languages.dart';
import '../core/languages/language_skills.dart';
import '../core/review/review_pairs.dart';
import 'app_state.dart';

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

  /// What the learner said about [language]'s skills: what they set on the
  /// Languages page, else the older lists read as skills, so that nobody
  /// sees a change before they edit.
  LanguageSkills skillsOf(SpokenLanguage language) {
    final code = language.code;
    // English is fixed: Know in every skill, whatever was saved.
    if (code == englishCode) return englishKnownByDefault();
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
    // The Latin script is known for everyone.
    return withLatinKnown(legacy, skillScripts(language));
  }

  /// Makes English known in all four skills (#926; locked, owner,
  /// 2026-10-31): an install from before, or one just set up, and one whose
  /// English was changed or sent to the pool before it was locked. The older
  /// lists follow, so that everything reading "languages known" sees it.
  /// English goes last: the languages are in the learner's order. A first
  /// launch (no spoken language yet) is left to the setup, which calls this
  /// after it has saved the answers.
  void ensureEnglishKnown() {
    if (settings.spokenLanguages.isEmpty) return;
    if (learningCodes.contains('en')) return;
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
  /// still be chosen by hand afterwards, and is kept.
  void ensureLatinKnown() {
    if (settings.latinKnownDone) return;
    settings.latinKnownDone = true;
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
    final code = language.code;
    // English is fixed and never changed.
    if (code == englishCode) return;
    settings.setLanguageSkills(code, next.toStored());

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
  /// with no skills set there is read from the older lists, as before.
  ReviewerLanguages reviewerLanguages() => ReviewerLanguages(
    known: <String>{
      for (final code in settings.spokenLanguages)
        if (_knowsFully(code)) code,
    },
    readsScript: settings.scriptsRead,
  );

  bool _knowsFully(String code) {
    if (code == englishCode) return true;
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
      if (skills.isAllLeave) {
        settings.setLanguageSkills(code, null);
      }
    }
  }
}
