import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/data/daos.dart' show RecommendationMarksDao;
import '../core/data/database.dart';
import '../core/data/replay_isolate.dart';
import '../core/data/review_log.dart';
import '../core/models/drill_mode.dart';
import '../core/scheduling/ask.dart';
import '../core/scheduling/replay.dart';
import '../core/scheduling/fsrs.dart';
import '../core/scheduling/skill_map.dart';
import 'app_info.dart';
import 'memory_progress.dart';

/// A profile's progress, kept in its own database file (#3, #5) and read
/// into memory when the app opens ([open], or [opening] to read in the
/// background).
///
/// Screens read synchronously, so reads come from memory. The database is
/// the record: opening rebuilds its state cache from the review log and
/// replays the log into memory, so log, cache and memory agree. Each
/// [record] updates memory at once and is written to the database in the
/// order it was recorded. An answer given in the instant before the app is
/// killed can be lost; nothing already written can be. A write that fails
/// (a full disk) is kept and tried again with the next one, and until it is
/// written [persists] is false, so that Today says progress is not saved.
class DatabaseProgress extends ChangeNotifier implements ProgressStore {
  DatabaseProgress._(
    this._db,
    this._log,
    this._memory,
    this._replayer,
    this._snapshotter,
    this._app,
    this._snapshotAfter,
    this._stage,
    this._skillsGate,
    this._skillsRunner,
  ) {
    _memory.addListener(notifyListeners);
  }

  /// Progress over [db], read from the review log: completes once it has
  /// been. [close] closes the database.
  static Future<DatabaseProgress> open(
    AppDatabase db, {
    ReplayRunner replayer = replayInIsolate,
    SnapshotRunner snapshotter = snapshotInIsolate,
    String app = AppInfo.version,
    Duration? snapshotAfter,
    void Function(String stage)? onStage,
    bool awaitSkills = false,
    SkillsRunner skillsRunner = skillsInIsolate,
  }) async {
    final progress = DatabaseProgress.opening(
      db,
      replayer: replayer,
      snapshotter: snapshotter,
      app: app,
      snapshotAfter: snapshotAfter,
      onStage: onStage,
      awaitSkills: awaitSkills,
      skillsRunner: skillsRunner,
    );
    await progress.ready;
    return progress;
  }

  /// Progress over [db] at once, read from the review log in the background
  /// so that the first frame need not wait for it (#857). Until [ready]
  /// completes it holds nothing: whatever reads it waits for [ready] first
  /// (`AppState` does before it shows anything), and no write reaches the
  /// database before the log has been read. If the log cannot be read,
  /// [ready] still completes and this falls back to what a profile whose
  /// database cannot be opened has: progress kept in memory only, [persists]
  /// false so that Today says it is not saved, and nothing written to the
  /// database, whose log is left as it is.
  ///
  /// The log is sorted and replayed by [replayer], on an isolate by default
  /// (#857), so that a long log does not freeze the app: only reading rows
  /// and writing the state cache stay here, in the order they always had.
  /// When the database holds a snapshot of the replay made from this very
  /// log, fitted parameters and app version (`ReviewLog.openCached`,
  /// ADR-0051), it is read, on an isolate by [snapshotter], in place of the
  /// replay, and the result is the same; anything else replays and then
  /// keeps a new snapshot, queued behind the read. After a change a new one
  /// is made once the learner has paused for [snapshotAfter] (never, when it
  /// is null) and by [saveSnapshot].
  ///
  /// With [awaitSkills] the replay of the log waits for the first skill map
  /// ([skills]'s setter, which `AppState` calls once the catalog is read), so
  /// that the replay, or the kept snapshot of it, is made under the map the
  /// app will use and nothing replays on the UI isolate afterwards (#1699).
  /// The wait ends after [skillsWait] without one, and the replay goes ahead
  /// with an empty map. A later map that differs is replayed on an isolate by
  /// [skillsRunner] ([replaceSkills]).
  ///
  /// [onStage] hears when the replay is back ('review log replayed') or the
  /// snapshot is ('snapshot loaded'), and when the state cache is written
  /// ('state cache written'), for the startup timing.
  factory DatabaseProgress.opening(
    AppDatabase db, {
    ReplayRunner replayer = replayInIsolate,
    SnapshotRunner snapshotter = snapshotInIsolate,
    String app = AppInfo.version,
    Duration? snapshotAfter,
    void Function(String stage)? onStage,
    bool awaitSkills = false,
    SkillsRunner skillsRunner = skillsInIsolate,
  }) {
    final progress = DatabaseProgress._(
      db,
      ReviewLog(db),
      MemoryProgress(),
      replayer,
      snapshotter,
      app,
      snapshotAfter,
      onStage,
      awaitSkills ? Completer<SkillMap>() : null,
      skillsRunner,
    );
    final ready = progress._read();
    progress._ready = ready;
    // Every write is queued behind the read, whether it succeeds or not.
    progress._writes = ready.then<void>((_) {}, onError: (_) {});
    return progress;
  }

  /// The table of the recommended works the learner marked completed (deck-kinds
  /// plan, D13, T25), which lives in this profile's database beside the log.
  RecommendationMarksDao get recommendationMarksDao =>
      _db.recommendationMarksDao;

  /// Completes once the review log has been read into memory, and the state
  /// cache rebuilt from it, or once reading it has failed ([persists]). Never
  /// throws: a failed read must not leave the catalog failed for good.
  @override
  Future<void> get ready => _ready;
  late final Future<void> _ready;

  Future<void> _read() async {
    try {
      await _readLog();
    } catch (error, stack) {
      // Fall back to in-memory progress, unsaved, rather than no app: the
      // empty memory is never written over the database's log.
      _readFailed = true;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'fluenough progress',
          context: ErrorDescription('while reading the review log'),
        ),
      );
    } finally {
      _isReady = true;
      // A map given in the instant between the read and here is used now.
      final pending = _pendingSkills;
      if (pending != null && pending != _memory.skills) {
        _memory.skills = pending;
      }
    }
  }

  Future<void> _readLog() async {
    final log = _log;
    final fitted = await log.fitted();
    // The skill map, when the replay is to be made under it (#1699).
    final gate = _skillsGate;
    var skills = const SkillMap();
    if (gate != null) {
      skills = await gate.future.timeout(
        skillsWait,
        onTimeout: () => const SkillMap(),
      );
      _gateClosed = true;
    }
    // Reading the kept snapshot, or else sorting, replaying (twice) and
    // indexing the whole log, is one job on an isolate; its result is what
    // the state cache and memory both come from.
    final opening = await log.openCached(
      fitted: fitted,
      app: _app,
      run: _replayer,
      fromSnapshot: _snapshotter,
      skills: skills,
    );
    final opened = opening.opened;
    _stage?.call(
      opening.fromSnapshot ? 'snapshot loaded' : 'review log replayed',
    );
    await log.putStates(opened.cacheStates);
    _stage?.call('state cache written');
    final stamp = opening.stamp;
    final bytes = opening.bytes;
    if (stamp != null && bytes != null) {
      // Kept for the next launch, behind this read and before every write
      // after it; a failure costs only that launch's replay.
      _snapshotTask(
        () => log.putSnapshot(stamp, bytes, app: _app, skills: skills),
      );
    }
    // The reviews the withdrawals leave out of the replay are read apart, a
    // second at a time, for an export; nothing at all without a withdrawal.
    final withdrawn = opened.withdrawals.isEmpty
        ? const <LoggedReview>[]
        : await log.withdrawnReviews(opened.withdrawals);
    final memory = MemoryProgress.opened(
      opened,
      fitted: fitted,
      withdrawn: withdrawn,
      skills: skills,
    );
    final discarded = _memory;
    discarded.removeListener(notifyListeners);
    _memory = memory..addListener(notifyListeners);
    discarded.dispose();
    // A map given while the log was being read that is not the one it was
    // replayed under: as before, replayed now, in place.
    final pending = _pendingSkills;
    if (pending != null && pending != memory.skills) memory.skills = pending;
    notifyListeners();
  }

  /// How long the replay waits for the first skill map ([awaitSkills]).
  static const Duration skillsWait = Duration(seconds: 30);

  final Completer<SkillMap>? _skillsGate;
  final SkillsRunner _skillsRunner;
  bool _gateClosed = false;
  SkillMap? _pendingSkills;

  /// The last map asked for after the log was read, which may still be
  /// replaying; null until one is asked for.
  SkillMap? _requestedSkills;
  Future<void>? _skillsApplying;

  /// Ends the wait for the first skill map ([awaitSkills]) with an empty one,
  /// when it is still waiting. Nothing once the log is read: a progress that
  /// is ready is never replayed under an empty map by this.
  void releaseSkillsWait() {
    final gate = _skillsGate;
    if (gate != null && !_gateClosed && !gate.isCompleted) {
      gate.complete(const SkillMap());
    }
  }

  /// Completes once the last skill map given has been replayed into memory.
  Future<void> get skillsSettled => _skillsApplying ?? Future<void>.value();

  final AppDatabase _db;
  final ReviewLog _log;
  final ReplayRunner _replayer;
  final SnapshotRunner _snapshotter;
  final String _app;
  final Duration? _snapshotAfter;
  final void Function(String stage)? _stage;
  Timer? _snapshotTimer;
  Future<void>? _snapshotRun;
  bool _snapshotAgain = false;
  bool _snapshotKept = false;
  bool _disposed = false;
  MemoryProgress _memory;
  late Future<void> _writes;

  /// The first error of a change still not in the database; null when every
  /// change is.
  Object? _writeError;

  /// The changes whose write failed, oldest first, each with what it was
  /// doing: kept in memory and tried again with the next write ([_drain]).
  final _unsaved = <(Future<Object?> Function(), String)>[];
  bool _isReady = false;

  /// Whether reading the log failed: progress is then in memory only.
  bool _readFailed = false;

  /// False after a failed read, and while a change could not be written
  /// (APP-LAYER-001): Today then says progress is not being saved, and says
  /// nothing again once the change has been written.
  @override
  bool get persists => !_readFailed && _writeError == null;

  @override
  int get version => _memory.version;

  @override
  int versionOf(String language) => _memory.versionOf(language);

  @override
  ProgressIndex get index => _memory.index;

  @override
  FsrsState? stateOf(String cardId, DrillMode mode) =>
      _memory.stateOf(cardId, mode);

  @override
  Map<ProgressKey, FsrsState> get states => _memory.states;

  @override
  List<ReviewEvent> get log => _memory.log;

  @override
  Map<ScriptKey, FsrsState> get scriptStates => _memory.scriptStates;

  @override
  List<ReviewEvent> get scriptLog => _memory.scriptLog;

  @override
  List<LeechAction> get leechActions => _memory.leechActions;

  /// Kept in memory only: `card_states` caches each pair's own reviews, and
  /// what other skills imply is worked out again from the log when the app
  /// opens.
  @override
  SkillMap get skills => _memory.skills;

  /// Before the log is read, the map is kept for the read ([awaitSkills]) or
  /// for the moment it is done. After it, a map equal to the one in use does
  /// nothing, and, with [awaitSkills], a different one is replayed on an
  /// isolate ([MemoryProgress.replaceSkills]), never on the UI isolate
  /// (#1699); without it, in place, as it always was.
  @override
  set skills(SkillMap value) {
    final gate = _skillsGate;
    if (gate != null && !_gateClosed) {
      _pendingSkills = value;
      if (!gate.isCompleted) gate.complete(value);
      return;
    }
    if (!_isReady) {
      _pendingSkills = value;
      return;
    }
    final memory = _memory;
    // Against the last map asked for, not the one applied: while X replays,
    // asking for the old map Y again is a change.
    if (value == (_requestedSkills ?? memory.skills)) return;
    if (gate == null) {
      // Not opened to wait for the map (tests, the web): replayed in place,
      // as it always was.
      memory.skills = value;
      return;
    }
    _requestedSkills = value;
    _skillsApplying = (_skillsApplying ?? Future<void>.value())
        .then<void>((_) async {
          // A map asked for since is the one to replay: this one is skipped.
          if (_requestedSkills != value) return;
          await memory.replaceSkills(value, run: _skillsRunner);
        })
        .then<void>((_) => _scheduleSnapshot())
        .catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'fluenough progress',
              context: ErrorDescription('while replaying with new skills'),
            ),
          );
        });
  }

  @override
  SkillParameters get parameters => _memory.parameters;

  /// Kept in the database with `card_states` rebuilt from it, in the order
  /// of every write before it.
  @override
  Future<void> putFitted(SkillKey key, FittedParameters value) async {
    assert(_isReady, 'putFitted before ready');
    await _memory.putFitted(key, value);
    if (_readFailed) return;
    final parameters = _memory.parameters;
    _write(
      () => _log.putFitted(key, value, parameters: parameters),
      'while saving fitted parameters',
    );
    _scheduleSnapshot();
    await _writes;
  }

  @override
  List<PlacementWithdrawal> get withdrawals => _memory.withdrawals;

  @override
  List<LoggedReview> get withdrawnReviews => _memory.withdrawnReviews;

  /// Memory changes at once, and the withdrawal is written to the database
  /// in the order of every write before it, with `card_states` rebuilt from
  /// the log without the credit it takes back. No review is touched.
  @override
  void withdrawCredit(PlacementWithdrawal w) {
    assert(_isReady, 'withdrawCredit before ready');
    _memory.withdrawCredit(w);
    final parameters = _memory.parameters;
    _write(
      () => _log.withdraw(w, parameters: parameters),
      'while saving a placement withdrawal',
    );
    _scheduleSnapshot();
  }

  @override
  LeechAction actOnLeech(
    ProgressKey key,
    LeechActionKind kind, {
    required DateTime now,
  }) {
    assert(_isReady, 'actOnLeech before ready');
    final action = _memory.actOnLeech(key, kind, now: now);
    final parameters = _memory.parameters;
    _write(
      () => _log.act(action, parameters: parameters),
      'while saving a leech action',
    );
    _scheduleSnapshot();
    return action;
  }

  @override
  ReviewEvent record({
    required String deckId,
    required String cardId,
    required DrillMode mode,
    required int grade,
    required DateTime now,
    Duration elapsed = Duration.zero,
    String? answerGiven,
    String? script,
    Ask? asked,
    bool attempt = false,
  }) {
    assert(_isReady, 'record before ready');
    final chosen = _memory.parameters;
    final event = _memory.record(
      deckId: deckId,
      cardId: cardId,
      mode: mode,
      grade: grade,
      now: now,
      elapsed: elapsed,
      answerGiven: answerGiven,
      script: script,
      asked: asked,
      attempt: attempt,
    );
    _write(
      () => _log.record(
        deckId: deckId,
        cardId: cardId,
        mode: mode,
        grade: grade,
        now: now,
        elapsed: elapsed,
        answerGiven: answerGiven,
        script: script,
        asked: asked,
        attempt: attempt,
        parameters: chosen.forPair((cardId: cardId, mode: mode)),
      ),
      'while saving a review',
    );
    // This review changed which set schedules some pairs: the cache is
    // rebuilt with the new choice, as memory was.
    final current = _memory.parameters;
    if (!current.sameAs(chosen)) {
      _write(
        () => _log.rebuildStates(parameters: current),
        'while rescheduling',
      );
    }
    _scheduleSnapshot();
    return event;
  }

  /// Queues [write] after every write before it. A failure is reported
  /// through [FlutterError], makes [persists] false, and the change is kept
  /// to be tried again ([_drain]).
  void _write(Future<Object?> Function() write, String context) {
    // After a failed read memory holds only what was recorded since: it is
    // never written to a database whose log it does not match.
    if (_readFailed) return;
    _writes = _writes.then<void>((_) {
      _unsaved.add((write, context));
      return _drain();
    });
  }

  /// Writes the changes not yet saved, oldest first, and stops at the first
  /// that fails again: it and every change after it stay queued, in order,
  /// so that no change reaches the log before one recorded earlier (the
  /// state cache is worked out from the state stored before each write, and
  /// a withdrawal names the reviews before it). A change that fails with an
  /// [Error] (a bad argument or a bug, not a full disk) would fail for ever:
  /// it is reported and dropped, never retried. A storage failure is
  /// reported once, when saving stops, with how many changes wait, and
  /// again only after a drain that saved everything. Listeners are told
  /// when [persists] changes. While the disk stays full each write tries
  /// the queue again from its oldest change: simple, and enough. Never
  /// throws.
  Future<void> _drain() async {
    final wasSaving = _writeError == null;
    Object? failed;
    while (_unsaved.isNotEmpty) {
      final entry = _unsaved.first;
      final (write, context) = entry;
      try {
        await write();
        _unsaved.remove(entry);
      } on Error catch (error, stack) {
        _unsaved.remove(entry);
        _report(error, stack, '$context; not retried, it cannot be written');
      } on Object catch (error, stack) {
        failed = error;
        if (wasSaving) {
          _report(
            error,
            stack,
            '$context (${_unsaved.length} changes not saved yet)',
          );
        }
        break;
      }
    }
    if (failed == null) {
      _writeError = null;
    } else {
      _writeError ??= failed;
    }
    if (wasSaving != (_writeError == null) && !_disposed) notifyListeners();
  }

  void _report(Object error, StackTrace? stack, String context) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'fluenough progress',
        context: ErrorDescription(context),
      ),
    );
  }

  /// Tries the changes not yet saved once more, after every write queued so
  /// far ([_drain]). Never throws.
  Future<void> _tryUnsaved() async {
    _writes = _writes.then<void>((_) => _drain());
    await _writes;
  }

  /// Forgets the changes that still could not be written, because the log
  /// they were for has just been replaced or erased, and reports how many.
  /// Returns whether there were any.
  bool _forgetUnsaved(String why) {
    final count = _unsaved.length;
    final wasFailing = _writeError != null;
    _unsaved.clear();
    _writeError = null;
    if (count > 0) {
      _report(
        StateError('$count changes not saved were dropped: $why'),
        null,
        'while saving progress',
      );
    }
    if (wasFailing && !_disposed) notifyListeners();
    return count > 0;
  }

  @override
  Future<int> importLog(
    List<LoggedReview> reviews,
    List<LeechAction> leechActions, {
    Map<SkillKey, FittedParameters> fitted =
        const <SkillKey, FittedParameters>{},
    List<PlacementWithdrawal> withdrawals = const <PlacementWithdrawal>[],
  }) async {
    if (_readFailed) {
      return _memory.importLog(
        reviews,
        leechActions,
        fitted: fitted,
        withdrawals: withdrawals,
      );
    }
    // The changes not saved are tried once first. Those that still cannot
    // be written stay queued, to be written after the import once the
    // database takes writes; memory is read from the database below, so
    // until then they are not counted. Only the import's own write
    // failing throws, with both stores as they were.
    await _tryUnsaved();
    final imported = await _log.importAll(
      reviews,
      leechActions,
      fitted: fitted,
      withdrawals: withdrawals,
    );
    final taken = await _log.withdrawals();
    _memory.replaceWith(
      await _log.events(),
      await _log.leechActions(),
      fitted: imported.fitted,
      withdrawals: taken,
      withdrawn: await _log.withdrawnReviews(taken),
    );
    _scheduleSnapshot();
    return imported.added;
  }

  /// Restores a backup: the one exception to `reviews` and `leech_actions`
  /// being append-only (AGENTS.md rule 9; owner, 2026-10-17: "Logged
  /// exception"), kept in `restores` as [restore], in the transaction that
  /// replaces them ([ReviewLog.replaceAll]). Then memory is read again from
  /// the database. A failure leaves both as they were.
  @override
  Future<void> replaceAll(
    List<LoggedReview> reviews,
    List<LeechAction> leechActions, {
    Map<SkillKey, FittedParameters> fitted =
        const <SkillKey, FittedParameters>{},
    List<PlacementWithdrawal> withdrawals = const <PlacementWithdrawal>[],
    required RestoreRecord restore,
  }) async {
    if (_readFailed) {
      return _memory.replaceAll(
        reviews,
        leechActions,
        fitted: fitted,
        withdrawals: withdrawals,
        restore: restore,
      );
    }
    await _writes;
    await _log.replaceAll(
      reviews,
      leechActions,
      fitted: fitted,
      withdrawals: withdrawals,
      restore: restore,
    );
    // The backup replaced the log, and memory is read from it: a change
    // that could not be written before is replaced with the rest, never
    // written over the restored log.
    _forgetUnsaved('a backup was restored');
    final taken = await _log.withdrawals();
    _memory.replaceWith(
      await _log.events(),
      await _log.leechActions(),
      fitted: await _log.fitted(),
      withdrawals: taken,
      withdrawn: await _log.withdrawnReviews(taken),
    );
    _scheduleSnapshot();
  }

  /// Deletes the reviews [erasure] selects (#861): after every write queued
  /// so far, in the database ([ReviewLog.eraseReviews], which rebuilds the
  /// state cache and drops the language's fits), then memory is read again
  /// from the database, so log, cache and memory agree. A failure leaves
  /// both as they were. Changes not yet saved never block it: they are
  /// tried once first, so that the erasure sees them, and those that still
  /// cannot be written are dropped once it is done, as memory is read
  /// again from the database.
  @override
  Future<int> eraseReviews(ReviewErasure erasure) async {
    if (_readFailed) return _memory.eraseReviews(erasure);
    await _tryUnsaved();
    final removed = await _log.eraseReviews(erasure);
    final dropped = _forgetUnsaved('reviews were erased');
    if (removed == 0 && !erasure.placement && !dropped) return 0;
    final taken = await _log.withdrawals();
    _memory.replaceWith(
      await _log.events(),
      await _log.leechActions(),
      fitted: await _log.fitted(),
      withdrawals: taken,
      withdrawn: await _log.withdrawnReviews(taken),
    );
    _scheduleSnapshot();
    return removed;
  }

  /// Runs [task] after every write queued so far. Keeping the snapshot is a
  /// cache: if it fails, nothing is reported to the learner and the next
  /// launch replays the log, so the failure is only printed.
  void _snapshotTask(Future<Object?> Function() task) {
    _writes = _writes.then<void>((_) async {
      try {
        await task();
      } on Object catch (error) {
        debugPrint('Could not keep the review-log snapshot: $error');
      }
    });
  }

  /// Arms the snapshot to be made once the learner pauses: each change
  /// restarts the wait, so a session is one snapshot, not one per answer.
  void _scheduleSnapshot() {
    final after = _snapshotAfter;
    if (after == null || _readFailed || _disposed) return;
    _snapshotTimer?.cancel();
    _snapshotTimer = Timer(after, () {
      unawaited(saveSnapshot());
    });
  }

  /// Makes and keeps a snapshot of the log as it is now, after every write
  /// queued so far, by replaying the log from the database
  /// (`ReviewLog.saveSnapshot`), not from memory: the snapshot is the
  /// replay's result and can be nothing else. One runs at a time; a change
  /// during one starts another after it. Returns whether the last one kept
  /// its snapshot. Never throws.
  Future<bool> saveSnapshot() async {
    if (_readFailed || _disposed) return false;
    final running = _snapshotRun;
    if (running != null) {
      _snapshotAgain = true;
      await running;
      return _snapshotKept;
    }
    final run = () async {
      do {
        _snapshotAgain = false;
        try {
          await _writes;
          _snapshotKept = await _log.saveSnapshot(
            app: _app,
            run: _replayer,
            skills: _memory.skills,
          );
        } on Object catch (error) {
          _snapshotKept = false;
          debugPrint('Could not make the review-log snapshot: $error');
        }
      } while (_snapshotAgain && !_disposed);
    }();
    _snapshotRun = run;
    await run;
    _snapshotRun = null;
    return _snapshotKept;
  }

  /// Completes once every review recorded so far is in the database, after
  /// trying again the changes whose write failed. Throws the first error of
  /// a change that is still not saved.
  Future<void> flush() async {
    await _tryUnsaved();
    final error = _writeError;
    if (error != null) throw error;
  }

  /// Finishes the writes in flight and closes the database.
  Future<void> close() async {
    _snapshotTimer?.cancel();
    _disposed = true;
    await _writes;
    await _snapshotRun;
    await _db.close();
  }

  @override
  void dispose() {
    _snapshotTimer?.cancel();
    _disposed = true;
    _memory.removeListener(notifyListeners);
    _memory.dispose();
    super.dispose();
  }
}
