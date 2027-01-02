part of 'drill_session.dart';

/// Typed answers: the script asked for, and grading.
extension DrillSessionAnswers on DrillSession {
  /// Whether the script is expected of the learner now: they learn the
  /// alphabet and are past its script units. Until then answers start in
  /// Latin letters and count in full.
  bool get expectsScript {
    final code = deck.language.code;
    return learnsAlphabet &&
        _scriptLearned.putIfAbsent(code, () => _state.scriptLearned(code));
  }

  RomanisedSpelling get _spelling {
    final language = deck.language;
    return _spellings.putIfAbsent(
      language.code,
      () => RomanisedSpelling(
        _state.romanisationFor(language),
        language: language.code,
      ),
    );
  }

  /// A reading from another card of the deck, as it is typed, to show what
  /// typing in Latin letters looks like (#2396). Never one that would be
  /// taken for this card's answer, nor one a letter away from it; null where
  /// the deck has no other. Where the marks are asked for, it shows them, and
  /// how a plain keyboard types them.
  String? get exampleReading {
    final card = item.card;
    for (final other in deck.cards) {
      final reading = other.reading;
      if (other.id == card.id || reading == null || reading.trim().isEmpty) {
        continue;
      }
      if (_spelling.isNear(reading, card.readings)) continue;
      return requiresMarks
          ? _spelling.markedExample(reading)
          : _spelling.asTyped(reading);
    }
    return null;
  }

  /// Whether the current card's language is learned with its alphabet.
  bool get learnsAlphabet => _state.settings.learnsAlphabet(deck.language.code);

  /// Whether the current card shows its reading first: its language is
  /// learned in none of its scripts, and the learner reads none of them
  /// already (`AppState.readsFirst`), as placement shows it too.
  bool get readsFirst => _state.readsFirst(deck.language);

  /// The scripts the current card's language is learned in, one Write
  /// option each beside Latin letters (#623): those whose Write is on where
  /// any is, and the script it is written in where none is learned.
  ///
  /// A script with no keyboard ([LanguageInfo.noKeyboardScripts]) is left
  /// out: a learner who reads only sitelen pona is shown it and answers in
  /// the card's Latin letters, the deck's own script or, in a deck written in
  /// sitelen pona (the glyphs), its other one.
  List<String> get writeScripts {
    final learned = _state.learnedScripts(deck.language);
    final rules = _state.lessonRulesOf(deck.language.code);
    final written = learned.where(rules.writesIn);
    final typable = <String>[
      for (final script in written.isEmpty ? learned : written)
        if (!LanguageInfo.noKeyboardScripts.contains(script)) script,
    ];
    if (typable.isNotEmpty) return typable;
    return <String>[
      deck.language.allScripts.firstWhere(
        (script) => !LanguageInfo.noKeyboardScripts.contains(script),
        orElse: () => deck.language.script,
      ),
    ];
  }

  /// The script an answer is written in: as chosen, else the first learned
  /// that the current card has a spelling in.
  String get inputScript {
    final scripts = writeScripts;
    final chosen = _chosenScript;
    if (chosen != null && scripts.contains(chosen)) return chosen;
    for (final script in scripts) {
      if (_spellingIn(script) != null) return script;
    }
    return scripts.first;
  }

  String? _spellingIn(String script) =>
      item.card.targetIn(script, firstScript: deck.language.script);

  /// The current card spelled in [inputScript]: its target, where it has no
  /// spelling in it.
  String get writtenTarget => _spellingIn(inputScript) ?? item.card.target;

  /// The language an answer is typed in: its direction follows
  /// [inputScript]. The deck's own in Latin letters.
  LanguageInfo get inputLanguage =>
      transliterating || _spellingIn(inputScript) == null
      ? deck.language
      : deck.language.inScript(inputScript);

  /// Chooses to write in [script] (#623).
  void chooseScript(String script) {
    if (_phase != DrillPhase.prompt) return;
    _chosenScript = script;
    inputMode = InputMode.script;
    _tiles = null;
    _placed.clear();
    notifyListeners();
  }

  /// Script, or Latin letters: as chosen, or else the script once it is
  /// [expectsScript], and Latin letters before.
  InputMode get inputMode =>
      _chosenMode ?? (expectsScript ? InputMode.script : InputMode.translit);

  /// Whether the answer is being typed in Latin letters. Only ever true
  /// while [Feature.translitInput] is on.
  bool get transliterating =>
      canTransliterate &&
      inputMode == InputMode.translit &&
      _state.features.isAvailable(Feature.translitInput);

  set inputMode(InputMode mode) {
    if (mode == inputMode || _phase != DrillPhase.prompt) return;
    if (!_state.features.isAvailable(Feature.translitInput)) return;
    _chosenMode = mode;
    _askedForScript = false;
    // Words to put in order come in the other letters.
    _tiles = null;
    _placed.clear();
    notifyListeners();
  }

  /// Whether meanings are English, where the meaning rules apply.
  bool get _meaningIsEnglish => deck.deck.native.code == 'en';

  /// The card's `not_synonyms` in comparison form, for the grader.
  Set<String> get _notSynonymKeys => <String>{
    for (final text in item.card.notSynonyms) meaningKey(text),
  };

  /// What a typed answer to [card] is graded against: its meanings when
  /// [hearsMeaning], else what its mode accepts.
  List<String> _answersOf(Card card) =>
      hearsMeaning ? card.meanings : card.acceptedAnswers(item.mode);

  /// The answers the grader accepts, the canonical one first: while
  /// [transliterating], the reading, then the target, which is accepted too.
  List<String> get acceptedAnswers {
    final accepted = _writtenAnswers;
    final reading = item.card.reading;
    if (transliterating && reading != null) {
      return <String>[reading, ...accepted];
    }
    return accepted;
  }

  /// What a typed answer is graded against, apart from the reading: the
  /// card's answers, with, written in another script (#623), its spelling
  /// in it first.
  List<String> get _writtenAnswers {
    final accepted = _answersOf(item.card);
    if (!hearsMeaning && writtenTarget != item.card.target) {
      return <String>[writtenTarget, ...accepted];
    }
    return accepted;
  }

  /// Whether the answer is a number in digits: a generated number heard.
  bool get typesDigits =>
      item.card.heardAs != null && item.mode == DrillMode.listening;

  /// Whether the typed answer has to be a capital: a letter of a Latin
  /// alphabet deck that is a capital, asked for in writing. A letter only
  /// heard has no case.
  bool get _needsCapital =>
      item.mode != DrillMode.listening &&
      item.card.pos == 'letter' &&
      deck.language.script == latinScript &&
      item.card.target != item.card.target.toLowerCase() &&
      _state.needsAlphabet(deck);

  /// Whether the learner has just typed the current answer in Latin letters
  /// where its script is wanted, and is asked to type it again.
  bool get asksForScript => _askedForScript && _phase == DrillPhase.prompt;

  /// [typed] as the word of another card that means what the current card's
  /// prompt says ([AppStateSessions.sameMeaningAs]), or null. Only where the
  /// meaning is what is shown: a word heard is one word.
  ({GradedAnswer graded, bool romanised})? _gradeSameMeaning(
    String typed,
    AnswerGrader grader,
  ) {
    if (item.mode != DrillMode.production && item.mode != DrillMode.grammar) {
      return null;
    }
    bool right(GradedAnswer g) =>
        g.outcome == AnswerOutcome.exact ||
        g.outcome == AnswerOutcome.closeDiacritics;
    // Right, with the card's own answer shown and the other named.
    GradedAnswer named(GradedAnswer g) => g.outcome == AnswerOutcome.exact
        ? GradedAnswer(
            AnswerOutcome.exact,
            matched: writtenTarget,
            viaSynonym: true,
            synonym: g.matched,
          )
        : g;
    for (final other in _state.sameMeaningAs(item.card)) {
      // A small letter may be explained as its capital is, and is not one.
      if (_needsCapital && other.target == other.target.toLowerCase()) continue;
      final answers = <String>[
        other.targetIn(inputScript, firstScript: deck.language.script) ??
            other.target,
        ...other.acceptedAnswers(item.mode),
      ];
      final written = grader.grade(
        typed,
        answers.first,
        alternates: answers.sublist(1),
      );
      if (right(written)) return (graded: named(written), romanised: false);
      if (transliterating) {
        final roman = _spelling.grade(typed, other.readings);
        if (roman.outcome == AnswerOutcome.exact) {
          return (graded: named(roman), romanised: true);
        }
      }
    }
    return null;
  }

  /// Whether [typed] is exactly what another card of this deck accepts in
  /// this mode, or, [romanised], one of its readings: a different word or
  /// form, so never a typo.
  bool _answersAnother(String typed, {required bool romanised}) {
    final exact = AnswerGrader(
      articles: hearsMeaning
          ? deck.deck.native.articles
          : deck.language.articles,
      typoDistance: 0,
      longTypoDistance: 0,
      meaning: hearsMeaning && _meaningIsEnglish,
      lojban: !hearsMeaning && deck.language.isLojban,
    );
    final spelling = romanised ? _spelling : null;
    final key = spelling?.key(typed);
    for (final card in deck.cards) {
      if (card.id == item.card.id) continue;
      if (spelling != null) {
        if (card.readings.any((r) => spelling.key(r) == key)) return true;
        continue;
      }
      final answers = _answersOf(card);
      if (answers.isEmpty) continue;
      final graded = exact.grade(
        typed,
        answers.first,
        alternates: answers.sublist(1),
      );
      // Exact, or the same but for an accent or an article.
      if (graded.outcome != AnswerOutcome.wrong) return true;
    }
    return false;
  }

  /// The learner's verdict on a near miss: recorded, then on to the next.
  void judge(TypoJudgement judgement) {
    if (readOnly) return;
    final answer = _answer;
    if (answer == null || !answer.awaitsJudgement) return;
    _record(judgement.toGrade(), answerGiven: answer.typed);
    _advance();
  }

  // ---------------------------------------------------------------------------
  // Reading (#98, ADR-0019)

  /// The current card as a reading question, or null for any other card.
  QuestionCard? get question => switch (item.card) {
    final QuestionCard card => card,
    _ => null,
  };

  /// Whether the passage shows on its own, before its first question: once
  /// for the questions about it that come together, read or heard.
  bool get showsPassage => _showingPassage;

  /// How many questions about the current passage, from this one on, come
  /// one after another in this session in this mode.
  int get passageQuestionsLeft {
    var count = 0;
    for (var i = _index; i < items.length; i++) {
      if (!_samePassage(items[_index], items[i])) break;
      count++;
    }
    return count;
  }

  /// "Can you hear this?" was answered yes: the card under it is drawn, and
  /// its clock starts again, so that the question is not timed as an answer.
  void checkedSound() {
    _watch
      ..reset()
      ..start();
    notifyListeners();
  }
}
