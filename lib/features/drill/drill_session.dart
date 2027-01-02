import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../app/language_skills.dart';
import '../../app/app_state.dart';
import '../../app/daily_plan.dart' show DailyRun;
import '../../app/deck_catalog.dart';
import '../../app/features.dart';
import '../../app/memory_progress.dart';
import '../../app/session.dart';
import '../../app/skill.dart';
import '../../app/unlocks.dart' show UnlockState;
import '../../core/grading/answer_grader.dart';
import '../../core/grading/meaning_rules.dart' show meaningKey;
import '../../core/grading/romanised.dart';
import '../../core/grading/self_grade.dart';
import '../../core/languages/language_skills.dart' show latinScript;
import '../../core/logs/log_entry.dart' show describeError;
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/models/drill_mode.dart';
import '../../core/models/reading.dart';
import '../../core/models/sound_contrasts.dart';
import '../../core/network/network_probe.dart';
import '../../core/progress/cloze.dart';
import '../../core/scheduling/daily_timer.dart';
import '../../core/scheduling/look_alike_options.dart';
import '../../core/scheduling/picture_choice.dart';
import '../../core/scheduling/fsrs.dart';
import '../../core/scheduling/learn_sequence.dart';
import '../../core/scheduling/question_type.dart';
import '../../core/scheduling/session_queue.dart';
import '../../core/sound/sound_check.dart';
import '../../core/speech/speech_engine.dart';

part 'drill_session_answers.dart';
part 'drill_session_progress.dart';
part 'drill_session_questions.dart';
part 'drill_session_sound.dart';

/// Where the current card is: the design's `phase`.
enum DrillPhase {
  /// The card is shown and nothing has been answered.
  prompt,

  /// Recognition only: the meaning is shown and the learner rates recall.
  revealed,

  /// A typed answer is in, and the feedback is showing.
  feedback,
}

/// Where "Hear yourself" is, on an answered speaking card (#231).
enum SelfTake {
  /// Not recording or playing: the button is offered.
  idle,

  /// Recording the learner saying the word.
  recording,

  /// Playing the recording back, then the voice.
  playing,
}

/// What an answer to a learn question changed: a small notice for the
/// screen, shown once ([DrillSessionProgress.takeLearnNotice]).
enum LearnNotice {
  /// Both questions were right: the item is learned.
  learned,

  /// A question was missed: the item is not learned yet.
  notYet,
}

/// An answer to a question of a learn attempt, held until both are right.
class _Held {
  const _Held({
    required this.entry,
    required this.grade,
    required this.elapsed,
    required this.answerGiven,
    required this.script,
    required this.asked,
    required this.at,
  });

  /// When it was given.
  final DateTime at;
  final SessionItem entry;
  final int grade;
  final Duration elapsed;
  final String? answerGiven;
  final String? script;
  final Ask asked;
}

/// The cloze of the current item (#321), made once when it is first asked
/// for, and as it is shown: [cloze] is null where the item has none to offer,
/// so that it is asked its usual way.
class _ClozeRun {
  _ClozeRun(this.cloze, this.first);

  /// The sentence, its gap and the wrong words.
  final Cloze? cloze;

  /// The question in the language's first script: what is shown where the
  /// learner's script or Latin letters cannot show it. Non-null with [cloze].
  final ClozeView? first;

  /// The question as shown in the script and letters chosen, and which that
  /// was ([viewKey]), so that the words keep their places until the learner
  /// switches.
  ClozeView? view;
  String? viewKey;

  /// The word the learner chose, once they have.
  String? picked;
}

/// One card as the learner left it: kept so that a swipe back shows it
/// again, read-only (#509, phase 0). Only the parts a drill draws from.
class _Frame {
  _Frame({
    required this.index,
    required this.phase,
    required this.answer,
    required this.typedRomanised,
    required this.choice,
    required this.choiceOrder,
    required this.options,
    required this.picked,
    required this.matchTargets,
    required this.matchMeanings,
    required this.matched,
    required this.missed,
    required this.tiles,
    required this.placed,
    required this.retried,
    required this.retries,
    required this.showingPassage,
    required this.clozeRun,
  });

  final int index;
  final DrillPhase phase;
  final TypedAnswer? answer;
  final bool typedRomanised;
  final int? choice;
  final List<int>? choiceOrder;
  final List<Card>? options;
  final Card? picked;
  final List<SessionItem>? matchTargets;
  final List<SessionItem>? matchMeanings;
  final Set<String> matched;
  final Set<String> missed;
  final List<String>? tiles;
  final List<int> placed;
  final TypedAnswer? retried;
  final int retries;
  final bool showingPassage;
  final _ClozeRun? clozeRun;
}

/// How a typed answer is typed: in the language's own script, or in Latin
/// letters (#47, behind [Feature.translitInput]).
enum InputMode { script, translit }

/// A typed answer, once it is in.
class TypedAnswer {
  const TypedAnswer({
    required this.typed,
    required this.graded,
    required this.grade,
    this.contrast,
    this.heardCard,
    this.marksOff,
  });

  /// What the learner typed; empty after "Don't know".
  final String typed;

  /// The grader's verdict, or null when the learner chose "Don't know".
  final GradedAnswer? graded;

  /// The grade recorded, or null while a near miss waits for the
  /// learner's judgement.
  final int? grade;

  /// For a spoken answer that was wrong: the sound contrast the word heard
  /// differs from the answer by, if one does (#89, ADR-0015).
  final SoundContrast? contrast;

  /// The card whose target is the word heard instead, to say what it means.
  final Card? heardCard;

  /// For an answer in Latin letters that is the reading but for its vowel
  /// lengths or its tones (#2393): which of them. Null otherwise.
  final MarksOff? marksOff;

  bool get gaveUp => graded == null;

  /// Whether the answer is marked wrong, as one given up is.
  bool get isWrong => gaveUp || graded!.outcome == AnswerOutcome.wrong;

  bool get awaitsJudgement => grade == null;
}

/// One drill session: the queue, where the learner is in it, and what has
/// been answered (ADR-0007). The drill page's `State` owns it and disposes it
/// with the route.
///
/// Every answer is recorded through [AppStateSessions.record] the moment it is
/// given: a rating, a checked answer, "Don't know", the verdict on a near
/// miss, or a reading question's choice. Nothing waits for the end of the
/// session, so ending part-way loses nothing. A session that is not
/// [recorded], number practice (#54) or [revising] a finished deck, records
/// nothing and only counts its answers for the summary.
class DrillSession extends ChangeNotifier {
  DrillSession({
    required AppState state,
    required List<SessionItem> items,
    InputMode? inputMode,
    this.recorded = true,
    this.revising = false,
    this.recordsRevision = false,
    this.daily,
    math.Random? random,
  }) : assert(items.isNotEmpty, 'an empty queue shows the empty state'),
       assert(
         !revising || !recorded,
         'a revision records through recordsRevision, not recorded',
       ),
       _state = state,
       _chosenMode = inputMode,
       _random = random ?? state.random,
       _items = List<SessionItem>.of(items),
       startedAt = state.now(),
       _showingPassage = items.first.card is QuestionCard {
    _watch.start();
    state.warmSynonyms();
  }

  final AppState _state;

  /// Shuffles the options of a multiple-choice question (#148).
  final math.Random _random;

  /// The session in the order it is drilled: all of it from the start, or,
  /// in a [daily] session, the rounds so far, a round more added when the
  /// last is done.
  List<SessionItem> get items => _items;
  final List<SessionItem> _items;

  /// The day's session, run on a clock (#886), or null for one of a fixed
  /// set of cards. It ends when the clock runs out, and the next round is
  /// built only when the last is done.
  final DailyRun? daily;

  (int, DrillPhase)? _screen;

  @override
  void notifyListeners() {
    // A new screen shows the learner is there: the clock runs again. A
    // notice that shows no new screen (a voice finishing, say) is not the
    // learner coming back.
    final screen = (_index, _phase);
    if (_screen != screen) {
      _screen = screen;
      daily?.clock.screenShown(_state.now());
    }
    super.notifyListeners();
  }

  final DateTime startedAt;

  /// Whether answers go to the review log. False for number practice, which
  /// has no schedule, and for [revising], which [recordsRevision] records
  /// instead.
  final bool recorded;

  /// Revising cards ahead of their dates: a finished deck's, titled with the
  /// deck, or a tag's. Never [recorded], but see [recordsRevision].
  final bool revising;

  /// Whether answers are recorded although the session is not: every
  /// revision (ADR-0029, as ADR-0033 amends it). FSRS takes an early review
  /// for what it is, so a right answer stretches the interval only a little,
  /// and a miss brings the card back sooner.
  final bool recordsRevision;

  final List<SessionAnswer> _answers = <SessionAnswer>[];
  final Stopwatch _watch = Stopwatch();

  /// The learn attempts of this sitting (owner, 2026-11-16): an item's two
  /// answers are held here and reach FSRS only when both are right, in this
  /// one sitting. The answers of an item not learned are logged as learn
  /// attempts, which FSRS skips (#2402).
  late final LearnTracker<_Held> _learn = LearnTracker<_Held>(
    now: () => _state.now(),
    onUnlearnt: _writeAttempt,
  );

  LearnNotice? _learnNotice;

  int _index = 0;
  DrillPhase _phase = DrillPhase.prompt;
  TypedAnswer? _answer;

  /// The input mode the learner, or a preset, chose; null for the
  /// language's own: [InputMode.translit] without its alphabet.
  InputMode? _chosenMode;

  /// The script the learner chose to write in, or null for the first they
  /// learn (#623).
  String? _chosenScript;
  bool _slower = false;
  bool _playing = false;
  bool _hearing = false;
  SpeechFailure? _unheard;
  NetworkDiagnosis? _networkWhy;
  DateTime? _endedAt;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Going back (#509, phase 0)

  /// The cards left behind, oldest first, each as it was left.
  final List<_Frame> _past = <_Frame>[];

  /// The card the session is on, while an earlier one is shown.
  _Frame? _live;

  /// How many cards back the screen is: 0 on the current card.
  int _back = 0;

  /// Back one card, read-only.
  void back() {
    if (!canGoBack) return;
    _quiet();
    if (_back == 0) _live = _capture();
    _back++;
    _restore(_past[_past.length - _back]);
    notifyListeners();
  }

  SessionItem get item => items[_index];

  /// The typed answer for the current card, once it is in.
  TypedAnswer? get answer => _answer;

  /// Every answer recorded so far, oldest first.
  List<SessionAnswer> get answers => List<SessionAnswer>.unmodifiable(_answers);

  // ---------------------------------------------------------------------------
  // Recognition

  void reveal() {
    if (readOnly) return;
    if (item.mode != DrillMode.recognition ||
        ask != Ask.own ||
        _phase != DrillPhase.prompt) {
      return;
    }
    _phase = DrillPhase.revealed;
    notifyListeners();
  }

  /// What [grade] would schedule the card for, in days: the label under each
  /// rating button.
  int intervalFor(SelfGrade grade) {
    final card = item.card;
    return _state.progress
        .preview(card.id, item.mode, grade.toGrade(), now: _state.now())
        .intervalDays;
  }

  /// Records the learner's rating and moves on.
  void rate(SelfGrade grade) {
    if (readOnly) return _forward();
    if (_phase != DrillPhase.revealed) return;
    _record(grade.toGrade());
    _advance();
  }

  // ---------------------------------------------------------------------------
  // Typed answers: production and listening

  /// Whether this card can be typed as a transliteration (#47): a
  /// production, listening or grammar card with a reading, in a script that
  /// needs one. Not on a deck that teaches the alphabet itself, whose
  /// prompts give the reading away ("k (ka)").
  bool get canTransliterate =>
      _typedModes.contains(item.mode) &&
      !hearsMeaning &&
      !item.card.practiceOnly &&
      item.card.reading != null &&
      deck.language.needsReading &&
      !_state.needsAlphabet(deck);

  static const Set<DrillMode> _typedModes = <DrillMode>{
    DrillMode.production,
    DrillMode.listening,
    DrillMode.grammar,
  };

  /// The grade a right answer in Latin letters records (#47) for a learner
  /// learning the alphabet who is past its script units: they recalled the
  /// word but not how it is written. Before the script, or without the
  /// alphabet, it counts in full.
  static const int romanisedGrade = 3;

  /// Whether each language's script units are behind the learner, found
  /// once a session.
  final Map<String, bool> _scriptLearned = <String, bool>{};

  /// Each language's romanised spelling, made once it is needed.
  final Map<String, RomanisedSpelling> _spellings =
      <String, RomanisedSpelling>{};

  /// Whether the current card's deck teaches vowel length or tone, where a
  /// Latin-letter answer must show them (#2393): the sound differences and
  /// the tones units, by their theme or the id every course gives them.
  bool get requiresMarks =>
      _markThemes.contains(deck.deck.theme) || _marksDeck.hasMatch(deck.id);

  static const Set<String> _markThemes = <String>{'sound-differences', 'tones'};

  /// The unit's word, grammar or sentence deck.
  static final RegExp _marksDeck = RegExp(
    r'-(sound-differences|tones)(-sentences)?$',
  );

  /// Whether the current card is heard and its meaning typed: Hear's recall
  /// grade (ADR-0034). Not in script practice, nor for a generated number
  /// or a reading question, where what is heard is typed or chosen as it is.
  bool get hearsMeaning =>
      item.mode == DrillMode.listening &&
      ask == Ask.own &&
      item.card is! QuestionCard &&
      !_state.hearsForm(item.card);

  /// Grades [typed]. A near miss waits for [judge]; every other outcome is
  /// recorded now.
  ///
  /// Digits are right or wrong, never a typo: 2021 is not a slip for 2020.
  /// Spaces and commas in them are ignored, so 2,020 is 2020.
  void check(String typed) {
    if (readOnly) return;
    if (_phase != DrillPhase.prompt || typed.trim().isEmpty) return;
    if (item.mode == DrillMode.recognition || question != null) return;
    if (ask != Ask.own) return;
    if (_wrongLetters(typed)) {
      _askedForScript = true;
      notifyListeners();
      return;
    }
    final accepted = _writtenAnswers;
    final grader = typesDigits
        ? const AnswerGrader(typoDistance: 0, longTypoDistance: 0)
        : AnswerGrader(
            articles: hearsMeaning
                ? deck.deck.native.articles
                : deck.language.articles,
            meaning: hearsMeaning && _meaningIsEnglish,
            lojban: !hearsMeaning && deck.language.isLojban,
            capitals: _needsCapital,
            synonyms: _state.synonyms,
          );
    var graded = grader.grade(
      typesDigits ? typed.replaceAll(RegExp(r'[\s,]'), '') : typed,
      accepted.first,
      alternates: accepted.sublist(1),
      notSynonyms: _notSynonymKeys,
    );
    // In Latin letters, the reading in the language's scheme (#47). The
    // script is still accepted, and counts in full.
    var romanised = false;
    MarksOff? marksOff;
    if (transliterating && graded.outcome != AnswerOutcome.exact) {
      final roman = _spelling.grade(typed, item.card.readings);
      if (roman.outcome.index < graded.outcome.index) {
        graded = roman;
        romanised = true;
        if (roman.outcome == AnswerOutcome.exact) {
          marksOff = _spelling.marksOff(typed, item.card.readings);
        }
      }
    }
    // The length or the tone is what these units teach (#2393).
    if (marksOff != null && requiresMarks) {
      graded = const GradedAnswer(AnswerOutcome.wrong, matched: null);
    } else if (graded.outcome == AnswerOutcome.closeTypo ||
        graded.outcome == AnswerOutcome.wrong) {
      // Another word of the same meaning answers the prompt too (#2391).
      final other = _gradeSameMeaning(typed, grader);
      if (other != null) {
        graded = other.graded;
        romanised = other.romanised;
      }
    }
    // A near miss that is word for word another card's answer is that
    // other word, not a slip: చేస్తావు for చేస్తాను is the wrong person.
    if (graded.outcome == AnswerOutcome.closeTypo &&
        _answersAnother(typed, romanised: romanised)) {
      graded = const GradedAnswer(AnswerOutcome.wrong, matched: null);
    }
    final grade = graded.outcome == AnswerOutcome.closeTypo
        ? null
        : romanised && graded.outcome.isCorrect && expectsScript
        ? romanisedGrade
        : graded.outcome.toGrade();
    _answer = TypedAnswer(
      typed: typed,
      graded: graded,
      grade: grade,
      marksOff: marksOff,
    );
    _typedRomanised = romanised;
    if (grade != null) _record(grade, answerGiven: typed);
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// Whether [typed] is in Latin letters where the answer is asked in
  /// another script (#2395): not a mistake about the word, so not graded.
  bool _wrongLetters(String typed) =>
      !transliterating &&
      !hearsMeaning &&
      !typesDigits &&
      deck.language.needsReading &&
      _latinLetter.hasMatch(typed) &&
      !_otherLetter.hasMatch(typed) &&
      !_writtenAnswers.any(_latinLetter.hasMatch);

  bool _askedForScript = false;

  /// "Don't know": shows the answer and records a failure.
  void dontKnow() {
    if (readOnly) return;
    if (_phase != DrillPhase.prompt ||
        item.mode == DrillMode.recognition ||
        question != null ||
        ask.chooses ||
        ask == Ask.cloze ||
        ask == Ask.matchPairs) {
      return;
    }
    const grade = 1;
    _answer = const TypedAnswer(typed: '', graded: null, grade: grade);
    _record(grade);
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// "Continue", once the feedback is showing and the answer is recorded.
  void next() {
    if (readOnly) return _forward();
    if (_phase != DrillPhase.feedback) return;
    if (_choice == null &&
        _picked == null &&
        ask != Ask.matchPairs &&
        _answer?.awaitsJudgement != false) {
      return;
    }
    _advance();
  }

  bool _showingPassage;

  /// From the passage to its first question. The clock starts again, so
  /// that reading the passage is not timed as the first answer.
  void toQuestions() {
    if (!_showingPassage) return;
    _showingPassage = false;
    _watch
      ..reset()
      ..start();
    notifyListeners();
  }

  int? _choice;

  List<int>? _choiceOrder;

  int? _playingSentence;

  int _speaking = 0;

  /// Speaks the current card's target at the learner's rate, or slower: for
  /// a reading question, its whole passage, a sentence at a time. Every
  /// card's speaker plays through this, whatever its mode.
  Future<void> play() async {
    if (question case final card?) {
      return _speakPassage(<String>[
        for (final sentence in card.passage.sentences) sentence.text,
      ], null);
    }
    final playingIndex = _index;
    _playing = true;
    notifyListeners();
    try {
      await _state.speakCard(item.card, deck.language, slower: _slower);
    } finally {
      if (!_disposed && _index == playingIndex && _playing) {
        _playing = false;
        notifyListeners();
      }
    }
  }

  /// Speaks [card]'s target once, at the learner's rate, in its own
  /// recording where it has one (#518): a word tile of a match, tapped
  /// while its speaker button is on (ADR-0032).
  Future<void> playCard(Card card) => _state.speakCard(
    card,
    _state.deckOf(card)?.language ?? deck.language,
    slower: _slower,
  );

  // ---------------------------------------------------------------------------
  // Speaking (#89, ADR-0014)

  /// The confidence a reading other than the recogniser's best needs to be
  /// taken as what the learner said. One with no confidence given is not.
  static const double speechConfidence = 0.5;

  /// Listens for the current card's target and grades what was heard.
  Future<void> listen() async {
    if (readOnly) return;
    if (item.mode != DrillMode.speaking ||
        _phase != DrillPhase.prompt ||
        _hearing) {
      return;
    }
    final listeningIndex = _index;
    _hearing = true;
    _unheard = null;
    _networkWhy = null;
    notifyListeners();
    final heard = await _state.listenFor(deck.language);
    if (_disposed || _index != listeningIndex) return;
    _hearing = false;
    if (heard.failed) {
      _unheard = heard.failure ?? SpeechFailure.noMatch;
      notifyListeners();
      if (_unheard == SpeechFailure.network) unawaited(_diagnose());
      return;
    }
    _keepAudio(heard.ownAudio);
    checkSpoken(heard.alternatives);
  }

  /// Stops listening early; what was said so far is graded.
  Future<void> stopListening() => _state.stopListening();

  /// What [alternatives], best first, say as an answer to the current card:
  /// graded, and for a wrong word, the sound it differs by. Records nothing.
  TypedAnswer _gradeSpoken(List<SpeechAlternative> alternatives) {
    final accepted = acceptedAnswers;
    // No typo allowed, a slip being another word in speech; and no
    // punctuation, which a recogniser writes as it pleases.
    final grader = AnswerGrader(
      articles: deck.language.articles,
      typoDistance: 0,
      longTypoDistance: 0,
      ignorePunctuation: true,
    );
    GradedAnswer gradeOf(SpeechAlternative a) =>
        grader.grade(a.text, accepted.first, alternates: accepted.sublist(1));
    var said = alternatives.first;
    var graded = gradeOf(said);
    if (!graded.outcome.isCorrect) {
      for (final other in alternatives.skip(1)) {
        final confidence = other.confidence;
        if (confidence == null || confidence < speechConfidence) continue;
        final g = gradeOf(other);
        if (g.outcome.isCorrect) {
          said = other;
          graded = g;
          break;
        }
      }
    }
    // A wrong word that is the answer with one sound changed: the feedback
    // names the sound (ADR-0014's rule: only a slip that changes the word).
    final sounds = graded.outcome.isCorrect
        ? null
        : _state.soundsFor(deck.language);
    (SoundContrast, String)? contrastOf(SpeechAlternative a) {
      if (sounds == null) return null;
      for (final answer in accepted) {
        final found = sounds.between(a.text, answer);
        if (found != null) return (found, answer);
      }
      return null;
    }

    SoundContrast? contrast;
    Card? heardCard;
    if (!graded.outcome.isCorrect) {
      var found = contrastOf(said);
      // A recogniser cannot reliably tell a short vowel from a long one and
      // returns the dictionary spelling, so a word that differs from the
      // answer only in vowel length is "almost", not wrong: no red, and the
      // feedback shows the contrast as a hint. Speech only. Any reading the
      // recogniser was fairly sure of counts, not only the best.
      if (found == null || !found.$1.isVowelLength) {
        for (final other in alternatives) {
          final confidence = other.confidence;
          if (!identical(other, alternatives.first) &&
              (confidence == null || confidence < speechConfidence)) {
            continue;
          }
          final length = contrastOf(other);
          if (length != null && length.$1.isVowelLength) {
            said = other;
            found = length;
            break;
          }
        }
      }
      contrast = found?.$1;
      // The word heard, for its meaning and its IPA, whether or not it
      // differs from the answer by a named sound.
      heardCard = _state.cardSaying(deck.language, said.text);
      if (found != null && found.$1.isVowelLength) {
        graded = GradedAnswer(AnswerOutcome.closeDiacritics, matched: found.$2);
      }
    }
    return TypedAnswer(
      typed: said.text,
      graded: graded,
      grade: graded.outcome.toGrade(),
      contrast: contrast,
      heardCard: heardCard,
    );
  }

  // ---------------------------------------------------------------------------
  // Trying a pronunciation again (#231)

  TypedAnswer? _retried;

  int _retries = 0;

  /// "Try again": listens once more and shows what was heard, graded as
  /// the first answer was, but records nothing. Nothing heard says why, as
  /// the first listen does ([unheard]).
  Future<void> retry() async {
    if (readOnly || !canRetry || _hearing || _hearingSelf != SelfTake.idle) {
      return;
    }
    final listeningIndex = _index;
    _hearing = true;
    _unheard = null;
    _networkWhy = null;
    notifyListeners();
    final heard = await _state.listenFor(deck.language);
    // Continue was tapped while it listened, here or on the last card.
    if (_disposed || _index != listeningIndex || !_hearing || finished) {
      return;
    }
    _hearing = false;
    if (heard.failed) {
      _unheard = heard.failure ?? SpeechFailure.noMatch;
    } else {
      _retried = _gradeSpoken(heard.alternatives);
      _keepAudio(heard.ownAudio);
      _retries++;
    }
    notifyListeners();
    if (_unheard == SpeechFailure.network) unawaited(_diagnose());
  }

  // ---------------------------------------------------------------------------
  // Hearing yourself, then the voice (#231)

  /// How long "Hear yourself" records: a word or a short phrase.
  static const Duration selfTakeLength = Duration(seconds: 3);

  SelfTake _hearingSelf = SelfTake.idle;
  RecordFailure? _selfFailure;

  // The learner's own take, for "Your recording" (#509, ADR-0054).

  /// The take kept for replay: the audio of the last listen when the engine
  /// kept it, or the last "Hear yourself" recording. In memory only, never
  /// stored or sent, and dropped when the card is left. Null before there is
  /// one.
  Recording? _take;
  Duration? _takeLength;
  bool _replaying = false;

  /// "Hear yourself": records the learner saying the word, after the
  /// recogniser has let go of the microphone, plays it back, then plays the
  /// voice. The recording stays in memory and is dropped once played, as
  /// in the first launch's sound check. Records nothing in the review log.
  Future<void> hearSelf() async {
    if (readOnly ||
        !canHearSelf ||
        _hearing ||
        _replaying ||
        _hearingSelf != SelfTake.idle) {
      return;
    }
    final index = _index;
    bool stale() => _disposed || _index != index || finished;
    if (_playing) await _state.stopSpeaking();
    _hearingSelf = SelfTake.recording;
    _selfFailure = null;
    notifyListeners();
    final take = await _state.soundCheck.record(selfTakeLength);
    if (stale()) return;
    if (!take.ok) {
      _hearingSelf = SelfTake.idle;
      _selfFailure = take.failure;
      notifyListeners();
      return;
    }
    _take = take;
    _takeLength = selfTakeLength;
    _hearingSelf = SelfTake.playing;
    notifyListeners();
    final played = await _state.soundCheck.play(take);
    if (stale()) return;
    if (!played) {
      _hearingSelf = SelfTake.idle;
      _selfFailure = RecordFailure.failed;
      notifyListeners();
      return;
    }
    if (canPlay) await play();
    if (stale()) return;
    _hearingSelf = SelfTake.idle;
    notifyListeners();
  }

  /// Moves on without recording anything, for a card that cannot be heard
  /// now. Declining to go online, when the phone cannot recognise the
  /// language by itself, holds for the language's other speaking cards in
  /// this session, so the question is not asked again on each.
  void skipUnheard() {
    if (readOnly) return;
    if (item.mode != DrillMode.speaking || _phase != DrillPhase.prompt) return;
    if (_unheard == SpeechFailure.notOnDevice) {
      _declinedOnline.add(deck.language.code);
    }
    _advance();
  }

  /// Languages whose online question the learner declined in this session.
  final Set<String> _declinedOnline = <String>{};

  /// On from a card being taught, or a set shown. Nothing is recorded: its
  /// questions are.
  void learnt() {
    if (readOnly) return _forward();
    if (!ask.onlyShows) return;
    // A teach card is timed like an answer (#886): its time counts toward
    // the day's minutes and the hours, kept beside the log.
    if (recorded || recordsRevision) {
      _state.settings.addTeachTime(
        deck.language.code,
        _state.now(),
        _watch.elapsed,
      );
    }
    final tag = item.learn;
    if (tag != null && tag.step == LearnStep.show) {
      _learn.shown(tag.id, gap: tag.gap);
    }
    _advance();
  }

  _ClozeRun? _clozeRun;

  /// Chooses [option], a word of [clozeView]'s options, and records it at
  /// once: Hard (3) if it is the word that fills the gap, as every right
  /// choice in Write is ([scheduledChoiceGrade], ADR-0034), else 1. Graded by
  /// the exact word, nothing nearer.
  void pickCloze(String option) {
    if (readOnly) return;
    final view = clozeView;
    final run = _run;
    if (ask != Ask.cloze ||
        view == null ||
        run == null ||
        _phase != DrillPhase.prompt ||
        !view.options.contains(option)) {
      return;
    }
    final right = view.isRight(option);
    final grade = right ? scheduledChoiceGrade : AnswerOutcome.wrong.toGrade();
    run.picked = option;
    _answer = TypedAnswer(
      typed: option,
      graded: right
          ? GradedAnswer(AnswerOutcome.exact, matched: option)
          : const GradedAnswer(AnswerOutcome.wrong, matched: null),
      grade: grade,
    );
    _record(grade, answerGiven: option);
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// How many options a choice question offers at most.
  static const int optionCount = 4;

  /// The grade a right match, or a right choice of a meaning seen, records:
  /// right, but picked from a few rather than recalled. Recognition's
  /// choice, its easiest way of asking (ADR-0034), and grammar
  /// understood's ([Ask.rightChoiceGrade]).
  static const int choiceGrade = 4;

  /// The grade a right choice records in Hear, Write or grammar produced:
  /// Hard, since a right choice counts for less than a right recall
  /// (ADR-0034).
  static const int scheduledChoiceGrade = 3;

  List<Card>? _options;

  /// The current choice question's options, the card itself among them, in
  /// the order shown: up to [optionCount], each showing something different.
  /// In Hear, the word's minimal-pair partner is the first of the others
  /// where it has one ([AppStateSessions.pairOf], ADR-0034). Then come the
  /// card's hand-picked wrong alternatives, its [Card.confusables] that name a
  /// card of the course, in random order (a confusable written out as a word is
  /// not a card, so it is not used here). The rest are drawn from
  /// [AppStateSessions.choicePool], those sharing most with the card (its word
  /// family, part of speech, tags) first.
  List<Card> get options => _options ??= _pickOptions();

  List<Card> _pickOptions() {
    final card = item.card;
    // A picture choice: four pictures of the deck's own, never two alike
    // (#91). Where the deck cannot offer them the question was not asked as
    // one, so the card itself is all there is.
    if (ask.choosesPicture) {
      final deckCards = _state.deckOf(card)?.cards ?? const <Card>[];
      return pictureOptions(card, deckCards, seed: _random.nextInt(1 << 30)) ??
          <Card>[card];
    }
    // The pool by what its cards share with this one, made by code from the
    // cards that exist: those that look most like it (one length band, its
    // word class, shared tags, the nearest by edit distance) come first
    // (rankLookAlikes), the likelier mistakes before the rest.
    final pool = rankLookAlikes(
      card,
      _state.choicePool(card, ask),
      textOf: ask.optionOf,
      random: _random,
    );
    final shown = <String>{ask.optionOf(card)};
    final picked = <Card>[card];
    // Two options of one meaning would both be right (#2391).
    final same = SameMeaning(card);
    final partner = ask == Ask.hearMeaning ? _state.pairOf(card) : null;
    if (partner != null &&
        !same.overlaps(partner) &&
        shown.add(ask.optionOf(partner))) {
      picked.add(partner);
    }
    final curated = <Card>[
      for (final item in card.confusables)
        if (item.ref case final id?) ?_state.cardInCourseOf(card, id),
    ]..shuffle(_random);
    for (final other in <Card>[...curated, ...pool]) {
      if (picked.length == optionCount) break;
      if (same.overlaps(other)) continue;
      if (shown.add(ask.optionOf(other))) picked.add(other);
    }
    return picked..shuffle(_random);
  }

  Card? _picked;

  /// The option picked on the current question, once it is.
  Card? get picked => _picked;

  /// Whether [option] is right: it shows what the card does.
  bool isRight(Card option) => ask.optionOf(option) == ask.optionOf(item.card);

  /// Picks [option] and records it at once: [Ask.rightChoiceGrade] if
  /// right, 1 if not.
  void pick(Card option) {
    if (readOnly) return;
    if (!ask.chooses || _phase != DrillPhase.prompt) return;
    _picked = option;
    _record(
      isRight(option) ? ask.rightChoiceGrade(item.mode) : 1,
      answerGiven: ask.optionOf(option),
    );
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  List<SessionItem>? _matchTargets;
  List<SessionItem>? _matchMeanings;

  final Set<String> _matched = <String>{};
  final Set<String> _missed = <String>{};

  /// Whether [entry]'s target was matched with a wrong meaning before.
  bool wasMissed(SessionItem entry) => _missed.contains(entry.card.id);

  /// Matches [target]'s target with [meaning]'s meaning, and returns
  /// whether that is right. A right match is recorded for [target] at
  /// once: [choiceGrade], or 1 if its target was matched wrongly before. A
  /// wrong one records nothing yet. Once all are matched, the feedback
  /// shows.
  bool match(SessionItem target, SessionItem meaning) {
    if (readOnly) return false;
    if (ask != Ask.matchPairs ||
        _phase != DrillPhase.prompt ||
        isMatched(target) ||
        isMatched(meaning)) {
      return false;
    }
    if (target.card.id != meaning.card.id) {
      _missed.add(target.card.id);
      notifyListeners();
      return false;
    }
    _matched.add(target.card.id);
    _recordItem(
      target,
      wasMissed(target) ? 1 : choiceGrade,
      answerGiven: meaning.card.native,
    );
    _watch
      ..reset()
      ..start();
    if (_matched.length == item.group.length) _phase = DrillPhase.feedback;
    notifyListeners();
    return true;
  }

  List<String>? _tiles;

  final List<int> _placed = <int>[];

  /// Places tile [index] next in the answer.
  void place(int index) {
    if (readOnly) return;
    if (ask != Ask.rearrange ||
        _phase != DrillPhase.prompt ||
        index < 0 ||
        index >= tiles.length ||
        _placed.contains(index)) {
      return;
    }
    _placed.add(index);
    notifyListeners();
  }

  /// Takes tile [index] out of the answer, back among the others.
  void unplace(int index) {
    if (readOnly) return;
    if (_phase != DrillPhase.prompt || !_placed.remove(index)) return;
    notifyListeners();
  }

  /// Checks the words placed, once as many are as the answer has: right,
  /// recorded 5, if they read as the card's target or another it accepts, in
  /// Latin letters its readings, so with none of the extra tiles; else 1.
  void checkOrder() {
    if (readOnly || !canCheck) return;
    final given = <String>[for (final i in _placed) tiles[i]].join(' ');
    final card = item.card;
    final accepted = rearrangesReading
        ? card.readings
        : <String>[
            if (writtenTarget != card.target) writtenTarget,
            ...card.acceptedAnswers(DrillMode.production),
          ];
    final right = accepted.any(
      (a) =>
          (rearrangesReading ? tilesOf(a) : card.tilesOfSpelling(a)).join(
            ' ',
          ) ==
          given,
    );
    final grade = right
        ? AnswerOutcome.exact.toGrade()
        : AnswerOutcome.wrong.toGrade();
    _answer = TypedAnswer(
      typed: given,
      graded: right
          ? GradedAnswer(AnswerOutcome.exact, matched: given)
          : const GradedAnswer(AnswerOutcome.wrong, matched: null),
      grade: grade,
    );
    _record(grade, answerGiven: given);
    _phase = DrillPhase.feedback;
    notifyListeners();
  }

  /// Logs an answer that did not make its item learned, as what it is.
  void _writeAttempt(_Held held) => _state.record(
    held.entry,
    held.grade,
    elapsed: held.elapsed,
    answerGiven: held.answerGiven,
    script: held.script,
    asked: held.asked,
    attempt: true,
    at: held.at,
  );

  /// Whether the current typed answer was graded as its reading, in Latin
  /// letters (#47): set by [check], for [judge] to record.
  bool _typedRomanised = false;

  static final RegExp _latinLetter = RegExp(
    r'[A-Za-z\u00C0-\u024F\u1E00-\u1EFF]',
  );

  /// A letter of any other script.
  static final RegExp _otherLetter = RegExp(
    r'(?![A-Za-z\u00C0-\u024F\u1E00-\u1EFF])\p{L}',
    unicode: true,
  );

  /// The script [entry] was shown in, or its answer [typed] or put in
  /// order in, for the script skills (#653): one the learner learns, in
  /// which the language needs a reading, or the Latin letters an alphabet
  /// deck teaches. Null for an answer typed, or put in order, in Latin
  /// letters in place of another script; for a card shown in a script the
  /// learner does not learn; and where nothing is shown in the script: said,
  /// heard for its meaning, a number's digits, or a reading question. With
  /// two scripts learned, the one the card is shown in first.
  @visibleForTesting
  String? answerScript(SessionItem entry, {String? typed}) {
    final language = _state.deckOf(entry.card)?.language;
    if (language == null) return null;
    final mode = entry.mode;
    if (mode == DrillMode.speaking ||
        mode == DrillMode.reading ||
        entry.card is QuestionCard ||
        ask == Ask.hearMeaning ||
        ask == Ask.hearPicture ||
        (identical(entry, item) && (hearsMeaning || typesDigits))) {
      return null;
    }
    final String script;
    if (ask == Ask.cloze) {
      // Chosen among words in the script, or in Latin letters.
      final view = clozeView;
      if (view == null || view.reading) return null;
      script = view.script;
    } else if (ask == Ask.rearrange) {
      if (rearrangesReading) return null;
      script = inputLanguage.script;
    } else if (ask == Ask.own && _typedModes.contains(mode)) {
      // In Latin letters the script is still accepted (#47): typed in it,
      // it counts.
      if (transliterating &&
          (typed == null ||
              typed.trim().isEmpty ||
              _typedRomanised ||
              _latinLetter.hasMatch(typed))) {
        return null;
      }
      script = inputLanguage.script;
    } else {
      script = _state.targetShown(entry.card, language).language.script;
    }
    final learned = _state.learnedScripts(language);
    if (!learned.contains(script)) return null;
    // Latin letters have no reading to go by, but where an alphabet deck of a
    // course written in them teaches them (English), a letter learnt there
    // counts.
    final taught =
        language.inScript(script).needsReading ||
        (script == latinScript &&
            language.script == latinScript &&
            _state.needsAlphabet(_state.deckOf(entry.card)!));
    return taught ? script : null;
  }

  final Set<(Skill, String?)> _notNow = <(Skill, String?)>{};

  @override
  void dispose() {
    _disposed = true;
    if (_playing) _state.stopSpeaking();
    if (_hearing) _state.stopListening();
    if (_hearingSelf != SelfTake.idle || _replaying) _state.soundCheck.stop();
    _take = null;
    super.dispose();
  }
}

/// Whether [a] and [b] ask about the same passage, in the same mode.
bool _samePassage(SessionItem a, SessionItem b) =>
    a.mode == b.mode &&
    a.card is QuestionCard &&
    (a.card as QuestionCard).sharesPassage(b.card);
