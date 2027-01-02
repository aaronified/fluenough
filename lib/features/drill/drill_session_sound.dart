part of 'drill_session.dart';

/// Playing, listening and the learner hearing themselves.
extension DrillSessionSound on DrillSession {
  /// The sentence playing now, or null while nothing is, or the whole
  /// passage is.
  int? get playingSentence => _playingSentence;

  /// Plays sentence [index] of the current passage.
  Future<void> playSentence(int index) async {
    final card = question;
    if (card == null || index < 0 || index >= card.passage.sentences.length) {
      return;
    }
    await _speakPassage(<String>[card.passage.sentences[index].text], index);
  }

  /// Speaks [texts] in turn, stopping at a newer call or another card.
  Future<void> _speakPassage(List<String> texts, int? sentence) async {
    final call = ++_speaking;
    if (_playing) await _state.stopSpeaking();
    if (_disposed || call != _speaking) return;
    final at = _index;
    _playing = true;
    _playingSentence = sentence;
    notifyListeners();
    try {
      for (final text in texts) {
        if (_disposed || call != _speaking || _index != at) break;
        await _state.speak(text, deck.language, slower: _slower);
      }
    } finally {
      if (!_disposed && call == _speaking && _index == at) {
        _playing = false;
        _playingSentence = null;
        notifyListeners();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Listening

  /// Whether "Slower" is on: the word plays at 0.7 times the speech rate.
  bool get slower => _slower;

  void toggleSlower() {
    _slower = !_slower;
    notifyListeners();
  }

  /// Whether the word is playing now.
  bool get playing => _playing;

  /// Whether the recogniser is listening now.
  bool get hearing => _hearing;

  /// Why the last listen gave nothing to grade, or null. Nothing is recorded
  /// for it: the learner can say it again.
  SpeechFailure? get unheard => _unheard;

  /// Why the network failed, after an [unheard] of [SpeechFailure.network]
  /// and a probe of two hosts; null until it answers, and when not asked.
  NetworkDiagnosis? get networkWhy => _networkWhy;

  /// After a network failure, asks the probe why, once, and shows it.
  Future<void> _diagnose() async {
    final failure = _unheard;
    final why = await _state.networkProbe.diagnose();
    if (_disposed || _unheard != failure) return;
    _networkWhy = why;
    notifyListeners();
  }

  /// Grades what the recogniser heard, [alternatives] best first.
  ///
  /// The attempt counts if its best reading, or another the recogniser said
  /// it was fairly sure of, is an accepted answer: one noisy guess does not
  /// fail a learner, and an unscored one does not pass them. Matching is exact once normalised: a near miss in speech is a
  /// different word, not a typo.
  void checkSpoken(List<SpeechAlternative> alternatives) {
    if (readOnly) return;
    if (_phase != DrillPhase.prompt ||
        item.mode != DrillMode.speaking ||
        alternatives.isEmpty) {
      return;
    }
    final answer = _gradeSpoken(alternatives);
    _unheard = null;
    _networkWhy = null;
    _answer = answer;
    _record(answer.grade!, answerGiven: answer.typed);
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// What the last "Try again" heard, graded, or null before one. Never
  /// recorded: the first answer is the one that counts for the schedule,
  /// so a word that needed a retry comes back sooner.
  TypedAnswer? get retried => _retried;

  /// How many tries again on this card were heard and graded.
  int get retries => _retries;

  /// Whether the recorded first answer on this card failed (FSRS's Again),
  /// so that the word comes back sooner. Only then does a try again that
  /// passes say so: an almost-right first answer is scheduled as a pass.
  bool get firstTryFailed {
    final grade = _answer?.grade;
    return grade != null && grade < Fsrs.passingGrade;
  }

  /// Whether "Try again" is offered: a speaking card whose recorded answer
  /// was wrong, almost right, or "Don't know". Once offered it stays, for
  /// as many tries as the learner likes.
  bool get canRetry {
    final answer = _answer;
    if (item.mode != DrillMode.speaking ||
        _phase != DrillPhase.feedback ||
        answer == null ||
        answer.awaitsJudgement) {
      return false;
    }
    return answer.graded?.outcome != AnswerOutcome.exact;
  }

  /// Where "Hear yourself" is: recording, playing, or neither.
  SelfTake get hearingSelf => _hearingSelf;

  /// Why the last "Hear yourself" had nothing to play, or null.
  RecordFailure? get selfFailure => _selfFailure;

  /// Whether a take is kept, so that "Your recording" replays it. Without
  /// one, the control records one, as "Hear yourself" does.
  bool get hasOwnTake => !readOnly && _take != null;

  /// How long the kept take is, or null when it is not known.
  Duration? get ownTakeLength => readOnly ? null : _takeLength;

  /// Whether the learner's own take is playing.
  bool get replaying => _replaying;

  /// Keeps [audio], the audio of a listen, as the card's take, replacing the
  /// last one (a "Try again" take replaces the first). An engine that kept
  /// none leaves the take as it is.
  void _keepAudio(OwnAudio? audio) {
    if (audio == null || audio.pcm16.isEmpty) return;
    _take = Recording(wavFromPcm16(audio.pcm16, sampleRate: audio.sampleRate));
    _takeLength = audio.length;
  }

  /// "Your recording": plays the kept take; while it plays, stops it.
  /// Without a kept take, the engine having none to give (ADR-0054's
  /// fallback), it is "Hear yourself": the learner says the word again, and
  /// that second take is played back, then the voice, and kept.
  Future<void> replayOwn() async {
    if (readOnly || !canHearSelf || _hearing) return;
    if (_replaying) {
      _replaying = false;
      notifyListeners();
      await _state.soundCheck.stop();
      return;
    }
    if (_hearingSelf != SelfTake.idle) return;
    final take = _take;
    if (take == null) return hearSelf();
    final index = _index;
    if (_playing) await _state.stopSpeaking();
    _selfFailure = null;
    _replaying = true;
    notifyListeners();
    final played = await _state.soundCheck.play(take);
    if (_disposed || _index != index || finished || !_replaying) return;
    _replaying = false;
    if (!played) _selfFailure = RecordFailure.failed;
    notifyListeners();
  }

  /// Whether "Hear yourself" is offered: once a speaking card is answered.
  bool get canHearSelf =>
      item.mode == DrillMode.speaking && _phase == DrillPhase.feedback;

  // ---------------------------------------------------------------------------
  // Teaching (ADR-0024)

  /// Whether the phone has a voice for the current card's language: whether
  /// its speaker shows. With sound off in Settings it still shows, greyed
  /// out ([soundOn]).
  bool get canPlay => _state.hasVoice(deck.language);

  /// Whether sound is on in Settings.
  bool get soundOn => _state.settings.soundOn;
}
