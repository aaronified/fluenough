import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../core/achievements/achievement.dart';
import '../core/achievements/achievement_evaluator.dart';
import '../core/achievements/achievement_facts.dart';
import '../core/achievements/achievement_news.dart';
import '../core/data/course_path.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/models/card.dart';
import '../core/models/deck.dart';
import '../core/models/drill_mode.dart';
import '../core/models/review_event.dart';
import '../core/progress/unlocks.dart' show tableOf;
import '../core/scheduling/fsrs.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'deck_catalog.dart';
import 'memory_progress.dart' show dateOnly;
import 'skill.dart';

/// The scope the app-wide badges (streaks, answer counts) are kept under in
/// the settings, beside the language codes of the course badges.
const String kAppAchievements = '*';

/// What the achievements of one language need worked out (#322), as plain
/// data: it crosses to an isolate, which copies it as it is sent, so it holds
/// the facts of the language's decks and the review log and nothing that
/// needs [AppState] or a closure.
class AchievementJob {
  const AchievementJob({
    required this.language,
    required this.facts,
    required this.log,
    required this.parameters,
    this.earnedBefore = const <String, DateTime>{},
    this.now,
  });

  /// The moment the streaks are counted at: a streak in progress is the
  /// current one, which a missed day resets.
  final DateTime? now;

  /// The language counted, or null for the app-wide badges alone.
  final String? language;

  /// Its decks and path, or null when it has none loaded or no path.
  final AchievementFacts? facts;

  /// Every answer in every language, oldest first: streaks and answer counts
  /// are the app's, and a language's own reviews are cut from it by the
  /// evaluator. Packed, so that it crosses to the isolate as a few blocks.
  final PackedLog log;

  /// The parameters that schedule each mode in [language], so that "known"
  /// here is Progress's known.
  final Map<DrillMode, List<double>> parameters;

  /// The badges already earned and when, from what the app kept (#323): they
  /// stay earned even if a deck has grown since, so that none is ever lost.
  final Map<String, DateTime> earnedBefore;
}

/// Works out [job]'s report. Pure: no state, no Flutter, so that
/// [achievementsInIsolate] runs it on an isolate and [achievementsInPlace]
/// gives the same result.
AchievementReport computeAchievements(AchievementJob job) {
  List<double> parametersOf(ReviewEvent e) => job.parameters[e.mode] ?? Fsrs.w;
  return evaluateAchievements(
    log: job.log.events,
    facts: job.facts,
    parametersOf: parametersOf,
    earnedBefore: job.earnedBefore,
    now: job.now,
  );
}

/// Runs an [AchievementJob], somewhere.
typedef AchievementRunner = Future<AchievementReport> Function(AchievementJob);

/// [computeAchievements] on the calling isolate: for tests, which run on a
/// fake clock, and the web, which has no isolates.
Future<AchievementReport> achievementsInPlace(AchievementJob job) async =>
    computeAchievements(job);

/// [computeAchievements] on an isolate of its own: the replay of a
/// language's whole log is the heavy part, and on the UI isolate it would
/// stutter a screen (#857, #1699). If the isolate cannot start or fails, it
/// works the report out in place, so the result is the same either way.
Future<AchievementReport> achievementsInIsolate(AchievementJob job) async {
  try {
    return await Isolate.run(() => computeAchievements(job));
  } catch (_) {
    return computeAchievements(job);
  }
}

/// The achievements by language, kept good and read without waiting.
///
/// Derived, never stored: [of] returns what was worked out last, and, when
/// what it comes from has changed (the review log, the language's decks or
/// the skills marked Leave), starts working it out again through the runner
/// and notifies when done. Until the first is back [of] returns null. One job
/// runs at a time for each language: asked again while one runs, the holder
/// works out only the latest once it ends. Nothing here walks the log or the
/// cards on the UI isolate except the pass that packs the answers given since
/// the last job ([PackedLog]), and the facts, built once for as long as the
/// language's decks are the same ones.
///
/// **Rate limit (#323).** Nothing here listens to the review log: a report is
/// worked out only when a screen asks for it with [of], and the screens that
/// ask are the Progress badges (once opened, and visible) and the session
/// summary (the end of a session), never a lesson or a drill. So an answer
/// costs nothing here, and a session costs at most one job per language.
class AchievementsHolder extends ChangeNotifier {
  AchievementsHolder({
    required this._state,
    this._runner = achievementsInIsolate,
  });

  final AppState _state;
  final AchievementRunner _runner;
  final Map<String, _Entry> _entries = <String, _Entry>{};
  bool _disposed = false;

  bool get _inPlace => identical(_runner, achievementsInPlace);

  /// The achievements of [language] and the app (the app's alone when null),
  /// as worked out last, or null before the first time. Asking starts
  /// working them out again if what they come from has changed.
  AchievementReport? of(String? language) {
    final key = _keyOf(language);
    final entry = _entries[language ?? ''] ??= _Entry();
    if (entry.key == key) return entry.value;
    if (entry.running != null) {
      // Worked out again when the running job ends, from what is there then.
      if (entry.running != key) entry.askedAgain = true;
      return entry.value;
    }
    final job = _jobFor(language);
    if (_inPlace) {
      final report = computeAchievements(job);
      entry
        ..value = report
        ..key = key;
      // Not while a widget builds: saving notifies the settings' listeners.
      scheduleMicrotask(() => _remember(language, report));
      return entry.value;
    }
    entry.running = key;
    _work(language, entry, key, job);
    return entry.value;
  }

  /// What the report of [language] is worked out from, as it is now: a
  /// report is current when it was worked out from this.
  Object _keyOf(String? language) {
    final state = _state;
    final progress = state.progress;
    return (
      progress: progress,
      version: progress.version,
      // A streak runs out with the day, though nothing is answered.
      day: dateOnly(state.now()),
      decks: language == null ? null : state.decksKeyOf(language),
      native: language == null ? null : state.courseKeyOf(language),
      skills: language == null
          ? null
          : '${state.settings.languageSkillsOf(language)}',
    );
  }

  /// [of], but only a report worked out from what is there now, else null
  /// (the summary of a session waits for the one that counts its answers).
  AchievementReport? currentOf(String language) {
    final report = of(language);
    return _entries[language]?.key == _keyOf(language) ? report : null;
  }

  /// What the summary of a session that began at [since] announces for
  /// [language] (#323): the badges earned since the learner last looked, which
  /// the holder knows from what the settings keep as seen. Null until the
  /// report is back. The badges already earned when the learner is first
  /// looked at are the past reviews' (decision 4). Null until the report
  /// worked out from this session's answers is back.
  AchievementNews? newsFor(String language, {required DateTime since}) {
    final report = currentOf(language);
    if (report == null) return null;
    final settings = _state.settings;
    return AchievementNews.of(
      report,
      seenCourse: settings.achievementsSeenOf(language),
      seenApp: settings.achievementsSeenOf(kAppAchievements),
      since: since,
    );
  }

  /// Records that [news] was shown, so that it is not announced again.
  void markSeen(String language, AchievementNews news) {
    final settings = _state.settings;
    settings.markAchievementsSeen(language, news.courseIds);
    settings.markAchievementsSeen(kAppAchievements, news.appIds);
  }

  Future<void> _work(
    String? language,
    _Entry entry,
    Object key,
    AchievementJob job,
  ) async {
    try {
      final report = await _runner(job);
      if (_disposed) return;
      entry
        ..value = report
        ..key = key;
      _remember(language, report);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'fluenough achievements',
          context: ErrorDescription('while working out the achievements'),
        ),
      );
      // Not tried again until something changes.
      entry.key = key;
    } finally {
      entry.running = null;
    }
    if (_disposed) return;
    if (entry.askedAgain) {
      entry.askedAgain = false;
      of(language);
    }
    notifyListeners();
  }

  /// Keeps the badges [report] shows as earned, with their dates, in the
  /// settings, which the profile's database holds (#323): the next run is
  /// given them as `earnedBefore`, so that no badge is lost when a deck grows
  /// or the app restarts. The review log is never touched.
  void _remember(String? language, AchievementReport report) {
    if (_disposed) return;
    final course = <String, DateTime>{};
    final app = <String, DateTime>{};
    for (final result in report.results) {
      final at = result.earnedAt;
      if (!result.isEarned || at == null) continue;
      (result.def.isAppWide ? app : course)[result.def.id] = at;
    }
    final settings = _state.settings;
    settings.rememberAchievements(kAppAchievements, app);
    if (language != null) settings.rememberAchievements(language, course);
  }

  AchievementJob _jobFor(String? language) {
    final progress = _state.progress;
    final settings = _state.settings;
    return AchievementJob(
      language: language,
      now: _state.now(),
      earnedBefore: <String, DateTime>{
        ...settings.achievementsEarnedOf(kAppAchievements),
        if (language != null) ...settings.achievementsEarnedOf(language),
      },
      facts: language == null ? null : achievementFactsOf(_state, language),
      log: _packedLog(),
      parameters: <DrillMode, List<double>>{
        if (language != null)
          for (final mode in DrillMode.values)
            mode: progress.parameters.of(language, mode),
      },
    );
  }

  // The answers packed for the jobs (APP-LAYER-007), kept so that a new
  // answer packs only itself: the log grows at its end, and anything else
  // (an import, a restore, a replay) makes new events, which packs it again.
  final PackedLogBuilder _packed = PackedLogBuilder();
  Object? _packedStore;
  int _packedSeen = 0;
  ReviewEvent? _packedLast;
  int _packedEvents = 0;

  /// How many answers were packed for a job so far, for the tests: an answer
  /// adds one, never the whole log again.
  @visibleForTesting
  int get packedEvents => _packedEvents;

  PackedLog _packedLog() {
    final progress = _state.progress;
    final log = progress.log;
    final seen = _packedSeen;
    final grown =
        identical(progress, _packedStore) &&
        log.length >= seen &&
        (seen == 0 || identical(log[seen - 1], _packedLast));
    if (!grown) {
      _packed.clear();
      _packedStore = progress;
      _packedSeen = 0;
    }
    for (var i = _packedSeen; i < log.length; i++) {
      final e = log[i];
      if (e.isView || e.attempt) continue;
      _packed.add(e);
      _packedEvents++;
    }
    _packedSeen = log.length;
    _packedLast = log.isEmpty ? null : log.last;
    return _packed.build();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class _Entry {
  Object? key;
  Object? running;
  bool askedAgain = false;
  AchievementReport? value;
}

final Expando<Map<String, AchievementFacts?>> _factsTables =
    Expando<Map<String, AchievementFacts?>>('AchievementFacts');

/// The facts of [code]'s course for the achievements, or null when its decks
/// are not loaded or it has no path. Built in one pass over the path's decks
/// and kept for as long as the language's list of decks is the same one; only
/// the skills lessons leave are read again.
AchievementFacts? achievementFactsOf(AppState state, String code) {
  final entries = state.decksOf(code);
  if (entries.isEmpty) return null;
  final native = state.courseNative(code);
  final byCourse = _factsTables[entries] ??= <String, AchievementFacts?>{};
  final key = '$code/${state.courseKeyOf(code) ?? ''}';
  if (!byCourse.containsKey(key)) {
    byCourse[key] = _buildFacts(state, code, native, entries);
  }
  final base = byCourse[key];
  if (base == null) return null;
  final stored = state.settings.languageSkillsOf(code);
  if (stored == null) return base;
  final chosen = LanguageSkills.fromStored(stored);
  return base.withLeave(<SkillKey>{
    for (final skill in base.skills)
      if (chosen.stateOf(skill) == SkillState.leave ||
          _switchedOff(state, code, skill))
        skill,
  });
}

/// Whether [skill] is Understand or Speak switched off for [code], and not
/// known well enough to count without practice.
bool _switchedOff(AppState state, String code, SkillKey skill) {
  final setting = switch (skill.kind) {
    SkillKind.hear => Skill.listening,
    SkillKind.speak => Skill.speaking,
    _ => null,
  };
  if (setting == null || !state.settings.isOffFor(setting, code)) return false;
  final level = state.settings.languageLevelsOf(code)?[skill.id];
  return (level ?? SkillLevel.notYet) < SkillLevel.getBy;
}

AchievementFacts? _buildFacts(
  AppState state,
  String code,
  String? native,
  List<DeckEntry> entries,
) {
  if (native == null) return null;
  final course = state.courseDecksOf(code, native: native, from: entries);
  if (course.isEmpty) return null;
  final path = state.coursePathOf(code, native: native);
  if (path == null) return null;
  final decks = <String, AchievementDeck>{};
  final unitDecks = <List<String>>[];
  final unitWritten = <bool>[];
  for (final unit in path.plan) {
    unitDecks.add(unit.decks);
    unitWritten.add(!unit.isComing && unit.decks.isNotEmpty);
    for (final id in unit.decks) {
      if (decks.containsKey(id)) continue;
      final entry = state.deckById(id);
      if (entry == null) continue;
      decks[id] = _deckFacts(entry, path.alphabet.contains(id));
    }
  }
  final language = course.first.language;
  final skills = skillsOfLanguage(
    language.allScripts,
    scriptOnly: language.isNotation,
    sign: language.script == 'signwriting',
    typed: language.typed,
  );
  return AchievementFacts(
    language: code,
    unitDecks: unitDecks,
    unitWritten: unitWritten,
    marks: <Milestone, int>{
      for (final level in Milestone.values)
        if (path.milestoneIndex(level) case final index?) level: index + 1,
    },
    decks: decks,
    sets: path.achievementSets,
    skills: skills,
  );
}

AchievementDeck _deckFacts(DeckEntry entry, bool isScript) {
  final deck = entry.deck;
  final reading = deck.kind == DeckKind.reading;
  return AchievementDeck(
    id: deck.id,
    isScript: isScript,
    script: isScript ? deck.language.script : null,
    cards: <AchievementCard>[
      for (final card in entry.cards)
        AchievementCard(
          card.id,
          reading ? 0 : _modeMask(card),
          isWord: !isScript && countsAsWord(card, deck.kind),
          rule: tableOf(card),
        ),
    ],
  );
}

/// The vocabulary skills [card] is asked in, whatever the phone's voices:
/// the data decides, not the device.
int _modeMask(Card card) {
  final modes = card.modesIn(ttsAvailable: true, speechAvailable: true);
  return AchievementCard.maskOf(modes.where(DrillMode.vocabulary.contains));
}

/// The answers the achievements read, packed for the trip to an isolate
/// (APP-LAYER-007): a few typed lists, each copied as one block, in place of
/// a graph of events and their states, copied object by object on the UI
/// isolate. Only what the rules read is kept: the card, its skill and
/// script, the moment, the grade, whether it has the shape of placement
/// credit, and the stability, last review and due moment of the state before
/// it: all that [Fsrs.retrievability] reads.
///
/// The web build packs too (in place, on the one isolate there), so every
/// list must be one JavaScript has: no `Int64List` or `Uint64List`. The
/// moments are kept as doubles, exact for any microsecond count below 2^53
/// (the year 2255).
class PackedLog {
  const PackedLog._({
    required this.cardIds,
    required this.scripts,
    required this.card,
    required this.script,
    required this.mode,
    required this.grade,
    required this.flags,
    required this.at,
    required this.stability,
    required this.lastReviewAt,
    required this.dueAt,
  });

  /// [events], packed at once.
  factory PackedLog.of(Iterable<ReviewEvent> events) =>
      (PackedLogBuilder()..addAll(events)).build();

  /// The card ids, each once; [card] indexes them.
  final List<String> cardIds;

  /// The scripts, each once; [script] indexes them, -1 for none.
  final List<String> scripts;

  final Int32List card;
  final Int32List script;

  /// [DrillMode.index].
  final Uint8List mode;
  final Uint8List grade;

  /// [_credit], [_before], [_atUtc] and [_lastUtc].
  final Uint8List flags;

  /// Microseconds since the epoch, as doubles (web-safe; exact).
  final Float64List at;

  /// Of the state before, where [_before] is set; [lastReviewAt] and
  /// [dueAt] in microseconds since the epoch, as [at] is. The due moment
  /// counts: a pair answered on its due day, before the due hour, counts as
  /// answered when it fell due (#2407).
  final Float64List stability;
  final Float64List lastReviewAt;
  final Float64List dueAt;

  static const int _credit = 1;
  static const int _before = 2;
  static const int _atUtc = 4;
  static const int _lastUtc = 8;
  static const Duration _aMoment = Duration(milliseconds: 1);

  /// How many answers it holds.
  int get length => card.length;

  /// The answers as events the evaluator reads. What the rules do not read
  /// is left empty: no deck, and no state after.
  List<ReviewEvent> get events => <ReviewEvent>[
    for (var i = 0; i < length; i++) _event(i),
  ];

  ReviewEvent _event(int i) {
    final f = flags[i];
    FsrsState? before;
    if ((f & _before) != 0) {
      final last = DateTime.fromMicrosecondsSinceEpoch(
        lastReviewAt[i].toInt(),
        isUtc: (f & _lastUtc) != 0,
      );
      before = FsrsState(
        stability: stability[i],
        difficulty: 0,
        intervalDays: 0,
        dueAt: DateTime.fromMicrosecondsSinceEpoch(
          dueAt[i].toInt(),
          isUtc: last.isUtc,
        ),
        lastReviewAt: last,
      );
    }
    final s = script[i];
    final utc = (f & _atUtc) != 0;
    // No time and no answer is the shape of credit; any other answer is
    // given a moment, which is all the rules read of its time.
    final credit = (f & _credit) != 0;
    return ReviewEvent(
      at: DateTime.fromMicrosecondsSinceEpoch(at[i].toInt(), isUtc: utc),
      deckId: '',
      cardId: cardIds[card[i]],
      mode: DrillMode.values[mode[i]],
      grade: grade[i],
      elapsed: credit ? Duration.zero : _aMoment,
      script: s < 0 ? null : scripts[s],
      before: before,
      after: before ?? _noState,
    );
  }
}

final FsrsState _noState = FsrsState(
  stability: 0,
  difficulty: 0,
  intervalDays: 0,
  dueAt: DateTime.utc(1970),
  lastReviewAt: DateTime.utc(1970),
);

/// Packs answers one at a time into a [PackedLog].
class PackedLogBuilder {
  final Map<String, int> _cardIndex = <String, int>{};
  final List<String> _cards = <String>[];
  final Map<String, int> _scriptIndex = <String, int>{};
  final List<String> _scripts = <String>[];
  final List<int> _card = <int>[];
  final List<int> _script = <int>[];
  final List<int> _mode = <int>[];
  final List<int> _grade = <int>[];
  final List<int> _flags = <int>[];
  final List<double> _at = <double>[];
  final List<double> _stability = <double>[];
  final List<double> _last = <double>[];
  final List<double> _due = <double>[];

  int _cardAt(String id) => _cardIndex[id] ??= (_cards..add(id)).length - 1;

  int _scriptAt(String s) => _scriptIndex[s] ??= (_scripts..add(s)).length - 1;

  void add(ReviewEvent e) {
    final before = e.before;
    final script = e.script;
    _card.add(_cardAt(e.cardId));
    _script.add(script == null ? -1 : _scriptAt(script));
    _mode.add(e.mode.index);
    _grade.add(e.grade);
    var flags = 0;
    if (e.hasCreditShape) flags |= PackedLog._credit;
    if (before != null) flags |= PackedLog._before;
    if (e.at.isUtc) flags |= PackedLog._atUtc;
    if (before?.lastReviewAt.isUtc ?? false) flags |= PackedLog._lastUtc;
    _flags.add(flags);
    _at.add(e.at.microsecondsSinceEpoch.toDouble());
    _stability.add(before?.stability ?? 0);
    _last.add(before?.lastReviewAt.microsecondsSinceEpoch.toDouble() ?? 0);
    _due.add(before?.dueAt.microsecondsSinceEpoch.toDouble() ?? 0);
  }

  void addAll(Iterable<ReviewEvent> events) {
    for (final e in events) {
      add(e);
    }
  }

  void clear() {
    for (final list in <List<Object>>[
      _cards,
      _scripts,
      _card,
      _script,
      _mode,
      _grade,
      _flags,
      _at,
      _stability,
      _last,
      _due,
    ]) {
      list.clear();
    }
    _cardIndex.clear();
    _scriptIndex.clear();
  }

  /// What was added so far, as a [PackedLog] of its own.
  PackedLog build() => PackedLog._(
    cardIds: List<String>.of(_cards),
    scripts: List<String>.of(_scripts),
    card: Int32List.fromList(_card),
    script: Int32List.fromList(_script),
    mode: Uint8List.fromList(_mode),
    grade: Uint8List.fromList(_grade),
    flags: Uint8List.fromList(_flags),
    at: Float64List.fromList(_at),
    stability: Float64List.fromList(_stability),
    lastReviewAt: Float64List.fromList(_last),
    dueAt: Float64List.fromList(_due),
  );
}
