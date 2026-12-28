import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/daily_plan.dart' show DailyRun;
import '../../app/routes.dart';
import '../../app/session.dart';
import '../../app/situations.dart';
import '../../app/skill.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/models/drill_mode.dart';
import '../../core/models/reading.dart';
import '../../core/models/script_guide.dart';
import '../../core/onboarding/intros.dart';
import '../../core/scheduling/session_queue.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/drill_frame.dart'
    show DrillClockScope, DrillHeaderScope;
import '../../ui/widgets/feedback_banner.dart';
import '../../ui/widgets/page_parts.dart';
import '../script/script_guide_page.dart';
import '../summary/summary_page.dart';
import 'choice_drill.dart';
import 'cloze_drill.dart';
import 'drill_preset.dart';
import 'drill_session.dart';
import 'grammar_drill.dart';
import 'hearing_check.dart';
import 'match_drill.dart';
import 'rearrange_drill.dart';
import 'reading_drill.dart';
import 'picture_choice_drill.dart';
import 'recognition_drill.dart';
import 'set_drill.dart';
import 'sounds_of_word.dart';
import 'speaking_drill.dart';
import 'teach_drill.dart';
import 'typed_drill.dart';

/// A drill session: recognition, production and listening, one card at a
/// time, recording each answer as it is given, then the summary. A reading
/// question, read or heard, is a `ReadingDrill` (#98).
///
/// Design screens `drill-recognition`, `drill-recognition-revealed`,
/// `drill-production-accent`, `drill-production-typo`,
/// `drill-production-script`, `drill-production-translit`, `drill-listening`
/// and `drill-rtl`.
///
/// The queue is built once, when the catalog and the voice check are in,
/// from `AppState.buildSession`; a [DrillSession] owned by this page's
/// `State` runs it. An empty queue shows the empty state. Closing part-way
/// asks first, saying whether the answers so far are recorded.
///
/// Grammar and minimal pairs are B4's, in `grammar_drill.dart` and
/// `pair_drill.dart`; no live session contains them yet.
class DrillPage extends StatefulWidget {
  const DrillPage({super.key, required this.request, this.preset});

  /// What the session covers.
  final DrillRequest request;

  /// Starts part-way through: the gallery's states. Null for a real session.
  final DrillPreset? preset;

  @override
  State<DrillPage> createState() => _DrillPageState();
}

class _DrillPageState extends State<DrillPage> {
  DrillSession? _session;

  /// The script guides to show before the session (#30, ADR-0016), in
  /// turn: one for each language with script cards in it whose guide is
  /// unseen, in the order the session reaches them.
  final List<(ScriptGuide, LanguageInfo)> _guides =
      <(ScriptGuide, LanguageInfo)>[];

  /// The queue, kept until the last guide is closed. The session is built
  /// then, so that its clock doesn't time the reading as the first answer.
  List<SessionItem> _items = const <SessionItem>[];

  /// The day's session's clock and tally (#886), for a daily request.
  DailyRun? _daily;
  bool _loaded = false;
  bool _failed = false;
  bool _summaryShown = false;

  /// The position of the question whose answer made its word learned.
  int? _learnedAt;

  /// Held while the page is open: a course goes on in the language it began
  /// in (ADR-0064).
  late final AppState _lesson;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    _lesson = state..beginLesson();
    // `load` also waits for the voice check, which decides whether
    // listening cards are in the queue. It is safe to call again.
    _await(state, _ready(state));
  }

  /// The catalog and the voice check are in, and so are the units the session
  /// draws on: one language at a time, a language not read yet is read first
  /// (ADR-0062).
  Future<void> _ready(AppState state, {bool reload = false}) async {
    await (reload ? state.reload() : state.load());
    await state.ensureRequestLoaded(widget.request);
  }

  void _await(AppState state, Future<void> loading) {
    loading.then((_) {
      if (mounted) setState(() => _start(state));
    });
  }

  /// "Try again" after the catalog failed: back to the spinner, then start
  /// on whatever the reload brings.
  void _retry() {
    final state = AppScope.read(context);
    setState(() {
      _loaded = false;
      _failed = false;
    });
    _await(state, _ready(state, reload: true));
  }

  void _start(AppState state) {
    _loaded = true;
    if (state.status == CatalogStatus.failed) {
      _failed = true;
      return;
    }
    final request = widget.request;
    final preset = widget.preset;
    if (request.numbers) {
      final deck = state.deckById(request.deckIds!.single);
      final items = deck == null
          ? const <SessionItem>[]
          : state.numberPracticeFor(deck);
      if (items.isEmpty) return;
      _session = DrillSession(state: state, items: items, recorded: false)
        ..addListener(_onSession);
      return;
    }
    // A situation sheet: its new cards taught, the others revised (#724).
    if (request.sheet) {
      final items = state.sheetSession(request);
      if (items.isEmpty) return;
      _items = items;
      _begin(state);
      return;
    }
    // The sounds of a word: its IPA cards, each taught, checked and
    // practised, and recorded in the IPA course (ADR-0041).
    if (request.cardIds != null) {
      final items = state.soundsItems(request);
      if (items.isEmpty) return;
      _items = items;
      _begin(state);
      return;
    }
    // A preset keeps each item asked its own way, but for its first.
    if (request.daily) {
      _daily = state.startDaily(
        request.language!,
        keepGoing: request.keepGoing,
      );
    }
    final run = _daily;
    var items = request.daily
        ? (run == null ? const <SessionItem>[] : state.nextDailyRound(run))
        : request.lesson
        ? state.lessonFor(request)
        : preset == null
        ? state.sessionItems(request)
        : state.buildSession(request).items;
    if (preset != null) {
      final ids = request.deckIds;
      items = preset.reorder(
        items,
        cards: <Card>[
          for (final entry in state.decks)
            if (ids == null || ids.contains(entry.id)) ...entry.cards,
        ],
        mode: request.skill?.mode ?? DrillMode.recognition,
        stateOf: (card, mode) => state.progress.stateOf(card.id, mode),
      );
    }
    if (items.isEmpty) return;
    if (preset == null) {
      // One guide per script, so a deck in a language's second script
      // shows that script's guide, and each is shown once.
      final seen = <String>{};
      for (final item in items) {
        final entry = state.deckOf(item.card);
        if (entry == null || !entry.isScript) continue;
        final language = entry.language;
        final guide = state.scriptGuideFor(language);
        if (guide == null || !seen.add(guide.key)) continue;
        if (!state.settings.hasSeenScriptGuide(guide.key)) {
          _guides.add((guide, language));
        }
      }
    }
    _items = items;
    if (_guides.isEmpty) _begin(state);
  }

  void _begin(AppState state) {
    final request = widget.request;
    final preset = widget.preset;
    final session = DrillSession(
      state: state,
      items: _items,
      inputMode: preset?.inputMode,
      recorded: !request.revise,
      revising: request.revise,
      recordsRevision: request.recordsRevision,
      daily: _daily,
    );
    preset?.apply(session);
    _session = session..addListener(_onSession);
  }

  /// Start, on a guide: it is seen, and the next one, or the session,
  /// follows.
  void _guideRead(AppState state, ScriptGuide guide) {
    state.settings.markScriptGuideSeen(guide.key);
    setState(() {
      _guides.removeAt(0);
      if (_guides.isEmpty) _begin(state);
    });
  }

  void _onSession() {
    final session = _session!;
    // Said in the answer's own banner, never over the next card (#2456). A
    // miss needs no word besides "Not quite" (#2455).
    if (session.takeLearnNotice() == LearnNotice.learned &&
        session.phase == DrillPhase.feedback) {
      _learnedAt = session.position;
    }
    if (session.finished && !_summaryShown) {
      _summaryShown = true;
      final request = widget.request;
      if (request.lesson || request.daily) {
        final state = AppScope.read(context);
        // The day it started on: past midnight, the new day keeps its own.
        state.settings.markLessonDone(request.language!, session.startedAt);
      }
      AppNavigator.showSummary(context, session.result.of(widget.request));
    }
  }

  @override
  void dispose() {
    _session
      ?..removeListener(_onSession)
      ..dispose();
    _lesson.endLesson();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  Future<void> _confirmEnd() async {
    final l10n = AppLocalizations.of(context)!;
    final end = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.drillEndTitle),
        content: Text(switch (_session) {
          DrillSession(recorded: false, recordsRevision: false) =>
            l10n.drillEndBodyNotRecorded,
          _ => l10n.drillEndBody,
        }),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.drillEndKeepGoing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.drillEndSession),
          ),
        ],
      ),
    );
    if (end == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!_loaded) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n.commonLoadingDecks,
          ),
        ),
      );
    }
    if (_guides.isNotEmpty) {
      final (guide, language) = _guides.first;
      return ScriptGuideView(
        key: ValueKey<String>(guide.key),
        guide: guide,
        language: language,
        actionLabel: l10n.scriptGuideStart,
        onAction: () => _guideRead(AppScope.read(context), guide),
        onClose: _close,
      );
    }
    final session = _session;
    // A day's session with nothing left to ask ends on the summary, with
    // Keep going, not on a blank screen (#1009).
    final request = widget.request;
    if (session == null && !_failed && request.daily && !request.lesson) {
      final state = AppScope.read(context);
      return SummaryPage(result: state.dailyResult(request.language!));
    }
    if (session == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _close,
            tooltip: l10n.commonClose,
            icon: const Icon(Icons.close),
          ),
        ),
        body: _failed
            ? EmptyState(
                icon: Icons.error_outline,
                title: l10n.commonDecksFailed,
                body: l10n.commonDecksFailedBody,
                action: FilledButton(
                  onPressed: _retry,
                  child: Text(l10n.commonRetry),
                ),
              )
            : EmptyState(
                icon: Icons.event_available_outlined,
                title: l10n.drillEmptyTitle,
                body: l10n.drillEmptyBody,
              ),
      );
    }
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => PopScope(
        canPop: !session.hasAnswers || session.finished,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) {
            session.leave();
          } else {
            _confirmEnd();
          }
        },
        child: _clocked(
          session,
          DrillHeaderScope(
            action: SoundsOfWordButton(card: session.item.card),
            child: FeedbackNote(
              note: _learnedAt == session.position && !session.readOnly
                  ? AppLocalizations.of(context)!.learnLearned
                  : null,
              child: _drill(session),
            ),
          ),
        ),
      ),
    );
  }

  /// [child] under the day's clock, for a timed session (#886).
  Widget _clocked(DrillSession session, Widget child) {
    final clock = session.clock;
    if (clock == null) return child;
    return DrillClockScope(
      clock: clock,
      now: AppScope.read(context).now,
      child: child,
    );
  }

  /// Whether "Can you hear this?" comes before the current card: the first
  /// listening card there ever is.
  bool _asksHearing(DrillSession session) =>
      session.skill == Skill.listening &&
      session.phase == DrillPhase.prompt &&
      !session.readOnly &&
      session.canPlay &&
      AppScope.read(context).settings.intros[IntroId.sound]?.outcome == null;

  /// The drill for the session's current item.
  Widget _drill(DrillSession session) {
    if (_asksHearing(session)) {
      return HearingCheck(
        key: ValueKey<String>('hearing-${session.position}'),
        session: session,
        onClose: _close,
      );
    }
    return switch (session.item.mode) {
      // A reading question, read or heard (#98).
      _ when session.item.card is QuestionCard => ReadingDrill(
        key: ValueKey<(int, bool)>((session.position, session.showsPassage)),
        session: session,
        onClose: _close,
      ),
      // A lesson teaching a word, and the questions asked another way
      // than the mode's own (ADR-0024).
      // A set card, or one part of it (#515).
      _ when session.ask == Ask.showSet => SetDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ when session.ask == Ask.teach || session.ask == Ask.teachRule =>
        TeachDrill(
          key: ValueKey<int>(session.position),
          session: session,
          onClose: _close,
        ),
      _ when session.ask.choosesPicture => PictureChoiceDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ when session.ask.chooses => ChoiceDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ when session.ask == Ask.matchPairs => MatchDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ when session.ask == Ask.cloze => ClozeDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ when session.ask == Ask.rearrange => RearrangeDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      DrillMode.recognition => RecognitionDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      // A pattern deck's cell, with its table; a rules table's cell, or a
      // word asked its form by its siblings, typed is a typed word, its
      // word and meaning the prompt (spec 4.6).
      DrillMode.grammar
          when session.item.card.rule == null &&
              session.deck.deck.pattern != null =>
        GrammarDrill.live(
          key: ValueKey<int>(session.position),
          session: session,
          onClose: _close,
        ),
      DrillMode.speaking => SpeakingDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
      ),
      _ => TypedDrill(
        key: ValueKey<int>(session.position),
        session: session,
        onClose: _close,
        initialText: session.position == 1 ? widget.preset?.typed : null,
      ),
    };
  }
}
