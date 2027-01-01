part of 'drill_session.dart';

/// Moving through the items, and recording what was answered.
extension DrillSessionProgress on DrillSession {
  /// The clock of a [daily] session.
  DailyCountdown? get clock => daily?.clock;

  /// Today counts the minutes the clock ran, though a card's time is capped
  /// differently. They belong to the day the session started on: one that
  /// runs past midnight leaves the new day its own lesson (#2409).
  void _settleClock(DailyRun run, Duration used) {
    final target = run.spentAtStart + used;
    var spent = _state.dailySpent(run.language, on: startedAt);
    // The answers given after midnight are the new day's in the log.
    if (!isSameDay(startedAt, _state.now())) {
      spent += _state.dailySpent(run.language);
    }
    if (spent < target) {
      // Clock time is kept in whole milliseconds: rounded up, so that the
      // day reads the full time rather than a microsecond short of it.
      final gap = target - spent;
      _state.settings.addClockTime(
        run.language,
        startedAt,
        Duration(milliseconds: (gap.inMicroseconds / 1000).ceil()),
      );
    }
  }

  /// What the last answer did to a learn attempt, once: null when nothing.
  LearnNotice? takeLearnNotice() {
    final notice = _learnNotice;
    _learnNotice = null;
    return notice;
  }

  /// Whether the screen shows a card already left: it is as the learner
  /// answered it, read-only. Nothing on it is graded, recorded or changed,
  /// and going on returns toward the current card.
  bool get readOnly => _back > 0;

  /// Whether a swipe or the start-edge chevron goes back: a card taught, a
  /// set shown and a question once it is answered (owner, 2026-10-31); an
  /// unanswered question has nothing behind it to look at first.
  bool get canGoBack =>
      _back < _past.length &&
      (readOnly || ask.onlyShows || _phase != DrillPhase.prompt);

  _Frame _capture() => _Frame(
    index: _index,
    phase: _phase,
    answer: _answer,
    typedRomanised: _typedRomanised,
    choice: _choice,
    choiceOrder: _choiceOrder,
    options: _options,
    picked: _picked,
    matchTargets: _matchTargets,
    matchMeanings: _matchMeanings,
    matched: <String>{..._matched},
    missed: <String>{..._missed},
    tiles: _tiles,
    placed: <int>[..._placed],
    retried: _retried,
    retries: _retries,
    showingPassage: _showingPassage,
    clozeRun: _clozeRun,
  );

  void _restore(_Frame frame) {
    _index = frame.index;
    _phase = frame.phase;
    _answer = frame.answer;
    _typedRomanised = frame.typedRomanised;
    _choice = frame.choice;
    _choiceOrder = frame.choiceOrder;
    _options = frame.options;
    _picked = frame.picked;
    _matchTargets = frame.matchTargets;
    _matchMeanings = frame.matchMeanings;
    _matched
      ..clear()
      ..addAll(frame.matched);
    _missed
      ..clear()
      ..addAll(frame.missed);
    _tiles = frame.tiles;
    _placed
      ..clear()
      ..addAll(frame.placed);
    _retried = frame.retried;
    _retries = frame.retries;
    _showingPassage = frame.showingPassage;
    _clozeRun = frame.clozeRun;
    _unheard = null;
    _networkWhy = null;
    _selfFailure = null;
  }

  /// Lets go of whatever the screen was doing on its own: the voice, a
  /// listen, the learner's recording.
  void _quiet() {
    if (_playing) _state.stopSpeaking();
    if (_hearing) _state.stopListening();
    if (_hearingSelf != SelfTake.idle || _replaying) {
      _state.soundCheck.stop();
    }
    _playing = false;
    _playingSentence = null;
    _hearing = false;
    _hearingSelf = SelfTake.idle;
    _replaying = false;
  }

  /// On one card toward the current one, from a card gone back to.
  void _forward() {
    if (_back == 0) return;
    _quiet();
    _back--;
    if (_back == 0) {
      _restore(_live!);
      _live = null;
    } else {
      _restore(_past[_past.length - _back]);
    }
    notifyListeners();
  }

  /// The deck the current card comes from.
  DeckEntry get deck => _state.deckOf(item.card)!;

  Skill get skill => Skill.of(item.mode);

  /// The current card, 1-based, and how many the session has.
  int get position => _index + 1;
  int get total => items.length;

  /// How far the wave shows: the cards finished, plus half a card once the
  /// current one is answered, as the design draws it.
  double get progress =>
      (_index + (_phase == DrillPhase.prompt ? 0 : 0.5)) / items.length;

  DrillPhase get phase => _phase;

  bool get hasAnswers => _answers.isNotEmpty;

  /// Whether the last card has been answered.
  bool get finished => _endedAt != null;

  /// What the summary shows.
  SessionResult get result => SessionResult(
    answers: _answers,
    startedAt: startedAt,
    endedAt: _endedAt ?? _state.now(),
  );

  // ---------------------------------------------------------------------------

  void _record(int grade, {String? answerGiven}) =>
      _recordItem(item, grade, answerGiven: answerGiven);

  void _recordItem(SessionItem entry, int grade, {String? answerGiven}) {
    if ((recorded || recordsRevision) && !_state.keepsOutOfLog(entry)) {
      final held = _Held(
        entry: entry,
        grade: grade,
        elapsed: _watch.elapsed,
        answerGiven: answerGiven,
        script: answerScript(entry, typed: answerGiven),
        asked: ask,
        at: _state.now(),
      );
      final tag = entry.learn;
      if (tag == null || tag.step == LearnStep.show) {
        _write(held);
      } else {
        _learnAnswer(tag, held);
      }
    }
    _answers.add(
      SessionAnswer(
        skill: Skill.of(entry.mode),
        grade: grade,
        time: _watch.elapsed,
      ),
    );
  }

  void _write(_Held held) => _state.record(
    held.entry,
    held.grade,
    elapsed: held.elapsed,
    answerGiven: held.answerGiven,
    script: held.script,
    asked: held.asked,
  );

  /// The learner leaves before the end: the answers still held are logged, and
  /// the day's clock keeps the time used, so that Continue goes on from it.
  void leave() {
    _learn.end();
    if (daily case final run? when !finished) {
      _settleClock(run, run.clock.usedAt(_state.now()));
    }
  }

  /// A learn question's answer: held until both of the item's are right, then
  /// both are written together, so that its first FSRS review is from that
  /// moment. A miss, or a gap or a sitting that broke the rule, leaves the
  /// item unlearnt, its answers only learn attempts ([_writeAttempt]).
  void _learnAnswer(LearnTag tag, _Held held) {
    final result = _learn.answer(
      tag.id,
      tag.step,
      held.grade >= Fsrs.passingGrade,
      held,
    );
    switch (result.outcome) {
      case LearnOutcome.learned:
        // One first review for each pair ([AppState.recordAll]): of two
        // answers in one pair, the earlier is kept as an attempt.
        final [first, second] = result.held;
        if (first.entry.mode == second.entry.mode) _writeAttempt(first);
        _state.recordAll(<AnswerRecord>[
          for (final a in result.held)
            (
              item: a.entry,
              grade: a.grade,
              elapsed: a.elapsed,
              answerGiven: a.answerGiven,
              script: a.script,
              asked: a.asked,
            ),
        ]);
        _learnNotice = LearnNotice.learned;
      case LearnOutcome.failed:
        _learnNotice = LearnNotice.notYet;
      case LearnOutcome.pending:
      case LearnOutcome.dropped:
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // Can't speak now, can't listen now (#89)

  /// "Can't speak now" or "Can't listen now": the current card's skill is
  /// not for the rest of this session, in its language only when
  /// [onlyLanguage] is set. The card, and every later one the choice
  /// reaches, is skipped unrecorded. What it means beyond the session (a
  /// pause, or switching the skill off) is the caller's, in the settings.
  void skipSkill({String? onlyLanguage}) {
    if (readOnly) return;
    if (_phase != DrillPhase.prompt) return;
    if (_hearing) _state.stopListening();
    _hearing = false;
    _notNow.add((skill, onlyLanguage));
    _advance();
  }

  /// Whether [item] can still be drilled: not set aside on this drill, its
  /// skill not paused since the session was built, not a listening card
  /// while sound is off, and not a speaking card in a language found not to
  /// be heard at all, or whose online question the learner declined and has
  /// not since allowed.
  bool _drillable(SessionItem item) {
    // A word is taught, and a set shown, whatever comes of its questions.
    if (item.ask.onlyShows) return true;
    if (item.mode == DrillMode.listening && !soundOn) return false;
    final itemSkill = Skill.of(item.mode);
    final language = _state.deckOf(item.card)?.language;
    final code = language?.code;
    if (_notNow.contains((itemSkill, null)) ||
        _notNow.contains((itemSkill, code))) {
      return false;
    }
    if (_state.settings.isPaused(itemSkill, _state.now())) return false;
    if (item.mode != DrillMode.speaking || language == null) return true;
    return switch (_state.speechStatus(language)) {
      SpeechStatus.missing => false,
      SpeechStatus.onlineOnly => !_declinedOnline.contains(language.code),
      _ => true,
    };
  }

  /// A question passed over unasked ends its learn attempt: the gap it was
  /// laid out with is broken.
  void _skipped(SessionItem item) {
    final tag = item.learn;
    if (tag != null && tag.step != LearnStep.show) _learn.dropAttempt(tag.id);
  }

  void _advance() {
    // A question left behind, answered or not, is one more between the
    // questions of the learn attempts open; a learn question left
    // unanswered ends its attempt.
    if (!ask.onlyShows) {
      final tag = item.learn;
      _learn.left(id: tag?.id, step: tag?.step);
    }
    if (_playing) _state.stopSpeaking();
    // Going on while a "Try again" listens: what it hears is dropped.
    if (_hearing) _state.stopListening();
    // Going on while "Hear yourself" records or plays: the recording is
    // cut short, never played over the next card, and the microphone is
    // free for it. The voice after it is stopped above, or never starts.
    if (_hearingSelf != SelfTake.idle || _replaying) _state.soundCheck.stop();
    _playing = false;
    _playingSentence = null;
    _replaying = false;
    var next = _index + 1;
    while (next < items.length && !_drillable(items[next])) {
      _skipped(items[next]);
      next++;
    }
    final run = daily;
    if (run != null) {
      if (run.clock.expiredAt(_state.now())) {
        next = items.length;
        // Before the clock is settled, which counts the answers' own time.
        _learn.end();
        _settleClock(run, run.clock.budget);
      } else {
        // The round is done: the next is built on the time left. A round of
        // cards none can be drilled is passed over for the next. Each
        // round's cards are marked asked, so this ends by itself; the cap
        // is only a cheap guard, as a round builds two queues, against a
        // long run of rounds none can be drilled (listening cards with
        // sound off). It is far above any real pool, so the session still
        // never ends with time left and cards waiting (#1007).
        for (var tries = 0; next >= items.length && tries < 50; tries++) {
          final more = _state.nextDailyRound(run);
          if (more.isEmpty) break;
          final from = items.length;
          _items.addAll(more);
          next = from;
          while (next < items.length && !_drillable(items[next])) {
            _skipped(items[next]);
            next++;
          }
        }
      }
    }
    if (next >= items.length) {
      // The day's session has ended: Today reads done and offers nothing
      // pending (#1007), with the minutes really used (#2403).
      _learn.end();
      if (run != null) {
        final used = run.clock.usedAt(_state.now());
        final budget = run.clock.budget;
        _settleClock(run, used < budget ? used : budget);
        if (!run.keepGoing) {
          _state.settings.finishDay(run.language, startedAt, run.dayMinutes);
        }
      }
      _endedAt = _state.now();
      _watch.stop();
      notifyListeners();
      return;
    }
    // A passage shows once for its questions that come together, and again
    // when it comes back in the other mode.
    // The card as it is left, for a swipe back to show again, unless it was
    // set aside unanswered; the learner's recording of it is dropped with it
    // (ADR-0054).
    if (_phase != DrillPhase.prompt || ask.onlyShows) _past.add(_capture());
    _take = null;
    _takeLength = null;
    _showingPassage =
        items[next].card is QuestionCard &&
        !_samePassage(items[_index], items[next]);
    _index = next;
    _phase = DrillPhase.prompt;
    _answer = null;
    _askedForScript = false;
    _typedRomanised = false;
    _choice = null;
    _choiceOrder = null;
    _options = null;
    _picked = null;
    _matchTargets = null;
    _matchMeanings = null;
    _matched.clear();
    _missed.clear();
    _tiles = null;
    _placed.clear();
    _clozeRun = null;
    _hearing = false;
    _unheard = null;
    _networkWhy = null;
    _retried = null;
    _retries = 0;
    _hearingSelf = SelfTake.idle;
    _selfFailure = null;
    _watch
      ..reset()
      ..start();
    notifyListeners();
  }
}
