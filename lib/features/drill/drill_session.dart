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
/// screen, shown once ([DrillSession.takeLearnNotice]).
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
/// Every answer is recorded through [AppState.record] the moment it is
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

  /// The clock of a [daily] session.
  DailyCountdown? get clock => daily?.clock;

  /// What the clock shows: the time left now.
  Duration get timeLeft =>
      daily?.clock.remainingAt(_state.now()) ?? Duration.zero;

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

  /// What the last answer did to a learn attempt, once: null when nothing.
  LearnNotice? takeLearnNotice() {
    final notice = _learnNotice;
    _learnNotice = null;
    return notice;
  }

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

  /// Back one card, read-only.
  void back() {
    if (!canGoBack) return;
    _quiet();
    if (_back == 0) _live = _capture();
    _back++;
    _restore(_past[_past.length - _back]);
    notifyListeners();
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

  SessionItem get item => items[_index];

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

  /// The typed answer for the current card, once it is in.
  TypedAnswer? get answer => _answer;

  /// Every answer recorded so far, oldest first.
  List<SessionAnswer> get answers => List<SessionAnswer>.unmodifiable(_answers);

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

  /// Whether the script is expected of the learner now: they learn the
  /// alphabet and are past its script units. Until then answers start in
  /// Latin letters and count in full.
  bool get expectsScript {
    final code = deck.language.code;
    return learnsAlphabet &&
        _scriptLearned.putIfAbsent(code, () => _state.scriptLearned(code));
  }

  /// Each language's romanised spelling, made once it is needed.
  final Map<String, RomanisedSpelling> _spellings =
      <String, RomanisedSpelling>{};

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

  /// Whether the current card is heard and its meaning typed: Hear's recall
  /// grade (ADR-0034). Not in script practice, nor for a generated number
  /// or a reading question, where what is heard is typed or chosen as it is.
  bool get hearsMeaning =>
      item.mode == DrillMode.listening &&
      ask == Ask.own &&
      item.card is! QuestionCard &&
      !_state.hearsForm(item.card);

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

  /// Whether the typed answer has to be a capital: a letter of a Latin
  /// alphabet deck that is a capital, asked for in writing. A letter only
  /// heard has no case.
  bool get _needsCapital =>
      item.mode != DrillMode.listening &&
      item.card.pos == 'letter' &&
      deck.language.script == latinScript &&
      item.card.target != item.card.target.toLowerCase() &&
      _state.needsAlphabet(deck);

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

  /// Whether the learner has just typed the current answer in Latin letters
  /// where its script is wanted, and is asked to type it again.
  bool get asksForScript => _askedForScript && _phase == DrillPhase.prompt;

  /// [typed] as the word of another card that means what the current card's
  /// prompt says ([AppState.sameMeaningAs]), or null. Only where the meaning
  /// is what is shown: a word heard is one word.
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

  /// The learner's verdict on a near miss: recorded, then on to the next.
  void judge(TypoJudgement judgement) {
    if (readOnly) return;
    final answer = _answer;
    if (answer == null || !answer.awaitsJudgement) return;
    _record(judgement.toGrade(), answerGiven: answer.typed);
    _advance();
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

  // ---------------------------------------------------------------------------
  // Reading (#98, ADR-0019)

  /// The current card as a reading question, or null for any other card.
  QuestionCard? get question => switch (item.card) {
    final QuestionCard card => card,
    _ => null,
  };

  bool _showingPassage;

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

  /// "Can you hear this?" was answered yes: the card under it is drawn, and
  /// its clock starts again, so that the question is not timed as an answer.
  void checkedSound() {
    _watch
      ..reset()
      ..start();
    notifyListeners();
  }

  int? _choice;

  /// The choice made on the current question, from 0, once it is made.
  int? get choice => _choice;

  List<int>? _choiceOrder;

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

  int? _playingSentence;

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

  int _speaking = 0;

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

  /// What the last "Try again" heard, graded, or null before one. Never
  /// recorded: the first answer is the one that counts for the schedule,
  /// so a word that needed a retry comes back sooner.
  TypedAnswer? get retried => _retried;

  int _retries = 0;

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

  /// Where "Hear yourself" is: recording, playing, or neither.
  SelfTake get hearingSelf => _hearingSelf;

  /// Why the last "Hear yourself" had nothing to play, or null.
  RecordFailure? get selfFailure => _selfFailure;

  // The learner's own take, for "Your recording" (#509, ADR-0054).

  /// The take kept for replay: the audio of the last listen when the engine
  /// kept it, or the last "Hear yourself" recording. In memory only, never
  /// stored or sent, and dropped when the card is left. Null before there is
  /// one.
  Recording? _take;
  Duration? _takeLength;
  bool _replaying = false;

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

  // ---------------------------------------------------------------------------
  // Teaching (ADR-0024)

  /// Whether the phone has a voice for the current card's language: whether
  /// its speaker shows. With sound off in Settings it still shows, greyed
  /// out ([soundOn]).
  bool get canPlay => _state.hasVoice(deck.language);

  /// Whether sound is on in Settings.
  bool get soundOn => _state.settings.soundOn;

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

  _ClozeRun? _clozeRun;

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
  /// where it has one ([AppState.pairOf], ADR-0034). Then come the card's
  /// hand-picked wrong alternatives, its [Card.confusables] that name a card
  /// of the course, in random order (a confusable written out as a word is
  /// not a card, so it is not used here). The rest are drawn from
  /// [AppState.choicePool], those sharing most with the card (its word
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

  /// The current match's items by their targets, and by their meanings,
  /// each in an order of its own.
  List<SessionItem> get matchTargets =>
      _matchTargets ??= <SessionItem>[...item.group]..shuffle(_random);
  List<SessionItem> get matchMeanings =>
      _matchMeanings ??= <SessionItem>[...item.group]..shuffle(_random);

  final Set<String> _matched = <String>{};
  final Set<String> _missed = <String>{};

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

  List<String>? _tiles;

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

  final List<int> _placed = <int>[];

  /// The [tiles] placed so far, by index, in the order placed.
  List<int> get placed => List<int>.unmodifiable(_placed);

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

  /// Whether the order can be checked: as many tiles are placed as the
  /// answer has (#348). With extra tiles that is fewer than all of them, and
  /// more can be placed, which can only be wrong.
  bool get canCheck =>
      ask == Ask.rearrange &&
      _phase == DrillPhase.prompt &&
      _placed.length >= answerWords.length;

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

  final Set<(Skill, String?)> _notNow = <(Skill, String?)>{};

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
