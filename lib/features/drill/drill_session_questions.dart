part of 'drill_session.dart';

/// Choices, clozes, matching and word tiles.
extension DrillSessionQuestions on DrillSession {
  /// The choice made on the current question, from 0, once it is made.
  int? get choice => _choice;

  /// The order the current question's choices are shown in, as their
  /// indices. Options are shuffled each time a question is shown, so the
  /// answer is not always in the same place (#148); true and false keep
  /// their order.
  List<int> get choiceOrder {
    final q = question?.question;
    if (q == null) return const <int>[];
    if (q.isTrueFalse) return const <int>[0, 1];
    return _choiceOrder ??= List<int>.generate(q.choiceCount, (i) => i)
      ..shuffle(_random);
  }

  /// The language the current question is shown in: the best the learner
  /// speaks of those it is written in (#53).
  String get questionLanguage =>
      question!.question.languageFor(_state.settings.spokenLanguages);

  /// Chooses [choice] and records it at once: right or wrong, there is no
  /// near miss to judge.
  void choose(int choice) {
    if (readOnly) return;
    final card = question;
    if (card == null || _showingPassage || _phase != DrillPhase.prompt) {
      return;
    }
    final q = card.question;
    if (choice < 0 || choice >= q.choiceCount) return;
    _choice = choice;
    _record(q.gradeFor(choice), answerGiven: q.logged(choice));
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// Whether the passage's text is showing: always when read; when heard,
  /// only once the question is answered.
  bool get showsPassageText =>
      item.mode != DrillMode.listening || _phase == DrillPhase.feedback;

  // ---------------------------------------------------------------------------
  // Choosing, matching and rearranging (ADR-0024)

  /// How the current item is asked. Grammar understood is only ever
  /// asked by choosing the meaning (DECK-FORMAT.md, Rules decks), whatever
  /// built the item, where the card's forms allow it ([chooseFormMeaningType]).
  Ask get ask {
    // A cloze with no sentence and known word to leave out after all (the
    // learner's answers moved on since the queue was made) is asked its usual
    // way.
    if (item.ask == Ask.cloze && cloze == null) {
      final card = item.card;
      if (card.rearranges) return Ask.rearrange;
      // Where the language is not typed, production is chosen.
      return !_state.isTyped(card) && _state.canChoose(card, Ask.chooseWord)
          ? Ask.chooseWord
          : Ask.own;
    }
    return item.mode == DrillMode.grammarUnderstood &&
            item.ask == Ask.own &&
            chooseFormMeaningType.eligible(
              item,
              QuestionContext(
                canChoose: (_) => true,
                siblingsOf: _state.siblingsOf,
              ),
            )
        ? Ask.chooseFormMeaning
        : item.ask;
  }

  /// The cloze of the current item, made when it is first asked for, or null
  /// where it is not asked as one, or has no sentence with a gap to offer.
  Cloze? get cloze => _run?.cloze;

  _ClozeRun? get _run {
    if (item.ask != Ask.cloze) return null;
    return _clozeRun ??= _makeCloze();
  }

  _ClozeRun _makeCloze() {
    try {
      final made = _state.clozeFor(item.card, random: _random);
      final first = made?.view(
        firstScript: deck.language.script,
        random: _random,
      );
      if (made != null && first != null) return _ClozeRun(made, first);
    } on Object catch (error, stack) {
      _state.log.error(
        describeError('Cloze of ${item.card.id} left out', error, stack),
      );
    }
    return _ClozeRun(null, null);
  }

  /// The current cloze as shown, in the script the learner writes in or in
  /// Latin letters, as the Script / Latin letters choice says (as the word
  /// order drill's tiles are): the language's first script where the
  /// sentence cannot be shown so. Null when there is no cloze.
  ClozeView? get clozeView {
    final run = _run;
    final made = run?.cloze;
    if (run == null || made == null) return null;
    final reading = transliterating;
    final script = inputScript;
    final key = '$reading|$script';
    if (run.viewKey != key) {
      run.viewKey = key;
      var shown = made.view(
        firstScript: deck.language.script,
        random: _random,
        script: script,
        reading: reading,
      );
      // Latin letters the sentence cannot show: its script.
      if (shown == null && reading) {
        shown = made.view(
          firstScript: deck.language.script,
          random: _random,
          script: script,
        );
      }
      run.view = shown;
    }
    return run.view ?? run.first;
  }

  /// Whether the learner can switch the cloze between scripts and Latin
  /// letters: they write in more than one script, or the sentence has a
  /// reading to show.
  bool get clozeSwitchable {
    final made = cloze;
    if (made == null) return false;
    final reading = made.source.reading;
    final hasReading =
        reading != null &&
        wordSpans(reading).length == made.source.spans.length;
    return (canTransliterate && hasReading) || writeScripts.length > 1;
  }

  /// The word the learner chose on the current cloze, once they have.
  String? get clozePicked => _run?.picked;

  /// The current match's items by their targets, and by their meanings,
  /// each in an order of its own.
  List<SessionItem> get matchTargets =>
      _matchTargets ??= <SessionItem>[...item.group]..shuffle(_random);
  List<SessionItem> get matchMeanings =>
      _matchMeanings ??= <SessionItem>[...item.group]..shuffle(_random);

  /// Whether [entry] of the current match is matched.
  bool isMatched(SessionItem entry) => _matched.contains(entry.card.id);

  /// Whether how [card] is read is kept from the learner now: a letter's or
  /// a digit's reading is what a question about it asks, so it shows only
  /// once the question is answered or, in a match, the letter is matched
  /// (#2392).
  bool hidesReading(Card card) =>
      card.isLetterOrDigit &&
      _phase == DrillPhase.prompt &&
      !_matched.contains(card.id);

  /// Whether the current card's words are put in order in Latin letters:
  /// while [transliterating], when they can be ([canRearrangeReading]).
  bool get rearrangesReading => transliterating && canRearrangeReading;

  /// Whether the current card's reading has words to put in order: two or
  /// more, whether or not they are as many as its script's (#2397), since
  /// 听不懂 is one word and its pinyin three.
  bool get canRearrangeReading {
    final reading = item.card.reading;
    return canTransliterate && reading != null && wordsOf(reading).length >= 2;
  }

  List<String> get _words => rearrangesReading
      ? tilesOf(item.card.reading!)
      : item.card.tilesOfSpelling(writtenTarget);

  /// The current card's words in the right order: what the learner is shown
  /// once the order is checked.
  List<String> get answerWords => _words;

  /// The current card's words to put in order, shuffled out of order where
  /// they can be, with its [extraTilesOf] mixed in (#348).
  List<String> get tiles => _tiles ??= _shuffledWords();

  List<String> _shuffledWords() {
    final words = _words;
    final tiles = <String>[...words, ...extraTilesOf(words)];
    // Shuffled until the needed tiles, the extras left out, are out of the
    // answer's order where they can be.
    for (var i = 0; i < 8; i++) {
      tiles.shuffle(_random);
      if (!listEquals(<String>[
        for (final tile in tiles)
          if (words.contains(tile)) tile,
      ], words)) {
        break;
      }
    }
    return tiles;
  }

  /// The wrong tiles the card adds to its [answerWords] (#348): its
  /// [Card.confusables], each written as a tile the way the answer's are
  /// (lowercase; in Latin letters its reading while the words are put in
  /// order in them; a confusable that names a card, that card's word). Never
  /// one the answer needs, one that is not a single word or mark, one given
  /// twice, nor one the card cannot show in the script it is put in order in
  /// (a word written out has one spelling only). Empty where the card has
  /// none, so the drill is as it was.
  List<String> extraTilesOf(List<String> answer) {
    final extras = <String>[];
    try {
      final card = item.card;
      final script = deck.language.script;
      final firstScript = writtenTarget == card.target;
      // A reading has no language's capitals to keep.
      final language = rearrangesReading ? null : deck.language.code;
      // A tile another accepted order needs is needed, too.
      final needed = <String>{
        ...answer,
        for (final other
            in rearrangesReading
                ? card.readings
                : card.acceptedAnswers(DrillMode.production))
          ...(rearrangesReading ? tilesOf(other) : card.tilesOfSpelling(other)),
      };
      for (final confusable in card.confusables) {
        String? text;
        final ref = confusable.ref;
        if (ref != null) {
          final other = _state.cardInCourseOf(card, ref);
          if (other != null) {
            final written = rearrangesReading
                ? other.reading
                : other.targetIn(inputScript, firstScript: script);
            // As a tile of the answer is written: a mark at its edge is
            // not part of it.
            final found = written == null
                ? null
                : tilesOf(written, language: language);
            text = found != null && found.length == 1 ? found.single : null;
          }
        } else if (rearrangesReading) {
          text = confusable.kind == 'mark'
              ? confusable.word
              : confusable.reading;
        } else if (firstScript) {
          text = confusable.word;
        }
        final tile = text == null
            ? null
            : tileWord(text.trim(), language: language);
        if (tile == null ||
            tile.isEmpty ||
            tile.contains(RegExp(r'\s')) ||
            needed.contains(tile) ||
            extras.contains(tile)) {
          continue;
        }
        extras.add(tile);
      }
    } on Object catch (error, stack) {
      _state.log.error(
        describeError('Extra tiles of ${item.card.id} left out', error, stack),
      );
      return const <String>[];
    }
    return extras;
  }

  /// The [tiles] placed so far, by index, in the order placed.
  List<int> get placed => List<int>.unmodifiable(_placed);

  /// Whether the order can be checked: as many tiles are placed as the
  /// answer has (#348). With extra tiles that is fewer than all of them, and
  /// more can be placed, which can only be wrong.
  bool get canCheck =>
      ask == Ask.rearrange &&
      _phase == DrillPhase.prompt &&
      _placed.length >= answerWords.length;
}
