import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_downloads.dart';
import '../../app/interface_locale.dart';
import '../../app/language_directory_loader.dart';
import '../../app/language_skills.dart';
import '../../app/review_courses.dart';
import '../../app/routes.dart';
import '../../app/session.dart';
import '../../app/setup.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/setup_draft.dart';
import '../../core/onboarding/review_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/snack.dart';
import '../fonts/font_check_sheet.dart';
import '../languages/language_names.dart';
import '../review/review_ask.dart';
import 'app_language_step.dart';
import 'explain_step.dart';
import 'first_download_screen.dart';
import 'known_step.dart';
import 'learn_step.dart';
import 'onboarding_step.dart';
import 'step_widgets.dart';
import 'summary_step.dart';

/// Setup, in order (#118, wiki/Plan-Onboarding.md, section 5): the app's
/// language, what explains lessons, the languages known, what to learn, and
/// the summary. The first run asks the app's language and what to learn, and
/// what explains lessons only where no course is made in the app's language.
/// Gone through again, it opens on the summary, whose rows open the others.
/// The first lesson, or placement (#117), follows it.
final List<OnboardingStep> onboardingSteps = <OnboardingStep>[
  appLanguageStep,
  explainStep,
  knownStep,
  learnStep,
  summaryStep,
];

/// Setup: the app's home until it is finished (`lib/app.dart`), and, with
/// [redo], a page opened from Languages to go through it again.
///
/// It draws the frame once, Back and the progress bar at the top, the button
/// at the bottom, and only the content between them changes. On the first
/// launch nothing is written but the draft until Start; going through it
/// again writes nothing until Save.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    this.steps,
    this.startAt,
    this.redo = false,
    this.draft,
    this.choices,
  });

  /// For tests. Null: [onboardingSteps].
  final List<OnboardingStep>? steps;

  /// A step's id, for the gallery and tests. Null: the step the draft was
  /// left on, else the first, or the summary where [redo].
  final String? startAt;

  /// Going through setup again: the answers are filled from what is saved.
  final bool redo;

  /// Answers to start from, for the gallery and tests. Null: the draft kept,
  /// else what is saved.
  final SetupDraft? draft;

  /// For tests. Null reads `assets/languages.yaml` once, as the flow starts,
  /// so a question never waits for it.
  final List<SpokenLanguage>? choices;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  late final List<OnboardingStep> _steps = widget.steps ?? onboardingSteps;
  SetupAnswers? _setup;
  DeckDownloads? _downloads;
  int _step = 0;

  /// Whether the last step was left for an earlier one: the button then goes
  /// back to it.
  bool _returning = false;

  /// Whether the answers are saved and the first lessons are coming.
  bool _downloading = false;

  /// Whether setup is being left for the first lesson.
  bool _opening = false;

  /// Which way the last step change went, for the transition.
  bool _forward = true;

  /// The steps left so far.
  final Set<String> _visited = <String>{};

  /// Whether what explains lessons was passed before this flow began: the
  /// draft was left on a later step.
  bool _passedExplain = false;

  SetupAnswers get setup => _setup!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_setup != null) return;
    final state = AppScope.read(context);
    _setup = SetupAnswers(state, redo: widget.redo, draft: widget.draft);
    final kept = widget.redo
        ? null
        : widget.draft ?? SetupDraft.fromJson(state.settings.setupDraft);
    var at = widget.startAt ?? (widget.redo ? SetupSteps.check : kept?.step);
    _passedExplain = const <String>{
      SetupSteps.known,
      SetupSteps.learn,
      SetupSteps.check,
      SetupSteps.download,
    }.contains(kept?.step);
    if (at == SetupSteps.download) {
      _downloading = true;
      at = SetupSteps.learn;
    } else if (!widget.redo &&
        widget.startAt == null &&
        (at == SetupSteps.known || at == SetupSteps.check)) {
      // Left there by a setup that asked those on the first run.
      at = SetupSteps.learn;
    }
    _step = math.max(0, _steps.indexWhere((s) => s.id == at));
    _downloads = state.deckDownloads?..addListener(_listed);
    if (widget.choices case final choices?) {
      // After the frame: taking up the draft sets the interface language.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _begin(choices);
      });
      return;
    }
    loadLanguageDirectory(DefaultAssetBundle.of(context), state).then((
      choices,
    ) {
      if (mounted) _begin(choices);
    });
  }

  void _begin(List<SpokenLanguage> choices) {
    setup.begin(choices, phone: phoneAppLanguage());
    unawaited(setup.fetchListing());
    _listed();
  }

  /// The list of courses may arrive after the question it answers.
  void _listed() {
    if (!mounted || !setup.begun) return;
    if (!setup.needsListing && _current.id != SetupSteps.app) {
      setup.settleExplaining();
    }
    _askUnderCourse();
    _askToExplain();
  }

  /// A course's question is drawn only under it, on "What to learn": the last
  /// step with one open goes back there, and Done returns to it.
  void _askUnderCourse() {
    if (_downloading || _current.id != SetupSteps.check) return;
    if (setup.openQuestion != null) _jump(SetupSteps.learn);
  }

  /// The list of courses may arrive after the first run is past what
  /// explains lessons: it goes back to ask where no course is made in the
  /// app's language.
  void _askToExplain() {
    if (widget.redo || _downloading || _current.id != SetupSteps.learn) return;
    if (_passedExplain ||
        _visited.contains(SetupSteps.explain) ||
        !_asks(SetupSteps.explain)) {
      return;
    }
    _go(_indexOf(SetupSteps.explain), forward: false);
  }

  @override
  void dispose() {
    _downloads?.removeListener(_listed);
    // A redo left some other way still lets go of the language it showed.
    if (widget.redo && _setup != null) {
      final settings = setup.state.settings;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        settings.heldLocale = null;
      });
    }
    _setup?.dispose();
    super.dispose();
  }

  OnboardingStep get _current => _steps[_step];

  /// Whether the first run asks [id]: the app's language, what to learn, and
  /// what explains lessons where no course is made in the app's language.
  bool _asks(String id) => switch (id) {
    SetupSteps.app || SetupSteps.learn => true,
    SetupSteps.explain =>
      setup.begun &&
          !setup.needsListing &&
          setup.made.isNotEmpty &&
          setup.courseCount(setup.appLanguageCode) == 0,
    _ => false,
  };

  /// The steps the first run asks, by where they stand.
  List<int> get _asked => <int>[
    for (final (i, step) in _steps.indexed)
      if (_asks(step.id)) i,
  ];

  bool get _atStart =>
      !_returning &&
      (widget.redo
          ? _current.id == SetupSteps.check
          : !_asked.any((i) => i < _step));

  int _indexOf(String id) => math.max(0, _steps.indexWhere((s) => s.id == id));

  void _go(int step, {required bool forward}) {
    setState(() {
      _visited.add(_current.id);
      _forward = forward;
      _step = step;
    });
    setup.arrive(_current.id);
    _listed();
  }

  /// What leaving this step settles; false where it keeps the learner.
  bool _leave() {
    switch (_current.id) {
      case SetupSteps.app:
        setup.leaveApp();
      case SetupSteps.known:
        if (setup.needsLevel case final code?) {
          setup.state.haptics.error();
          setup.openKnown(code, warn: true);
          return false;
        }
    }
    return true;
  }

  void _toSummary() {
    _returning = false;
    _go(_indexOf(SetupSteps.check), forward: true);
  }

  void _jump(String id) {
    _returning = true;
    _go(_indexOf(id), forward: false);
  }

  /// [from] is where the button was drawn, so a second tap in the same frame
  /// cannot also skip the next step.
  void _next(int from) {
    if (from != _step) return;
    if (!_leave()) return;
    if (_returning) return _toSummary();
    if (_current.id == SetupSteps.check) return _finish();
    if (widget.redo) return _toSummary();
    final next = _asked.where((i) => i > _step).firstOrNull;
    next == null ? _finish() : _go(next, forward: true);
  }

  void _back() {
    if (_downloading) return _change();
    if (_returning) {
      if (setup.waitFor(_current.id) != null || !_leave()) return;
      return _toSummary();
    }
    if (widget.redo) {
      _current.id == SetupSteps.check ? unawaited(_quit()) : _toSummary();
      return;
    }
    final previous = _asked.where((i) => i < _step).lastOrNull;
    if (previous != null) _go(previous, forward: false);
  }

  /// The last button: Start on the first launch, Save gone through again.
  void _finish() {
    final state = setup.state;
    if (!widget.redo) {
      state.haptics.confirm();
      setup.save();
      _passedExplain = true;
      if (state.deckDownloads == null) {
        unawaited(_open());
      } else {
        setState(() => _downloading = true);
      }
      return;
    }
    // A Save that gives the first course to review asks about it, over the
    // screen setup was opened from.
    final reviewable = reviewableCoursesOf(state);
    final known = state.reviewerLanguages().known;
    if (setup.changed) {
      final undo = setup.saveChanges();
      final said = lookupAppLocalizations(
        interfaceLocale(
          state.settings.appLocale,
          PlatformDispatcher.instance.locales,
        ),
      );
      showAppSnackBar(
        context,
        said.setupSaved,
        actionLabel: said.commonUndo,
        onAction: undo,
      );
      state.haptics.confirm();
    } else {
      setup.release();
    }
    final navigator = Navigator.of(context);
    navigator.pop();
    if (gaveFirstCourse(reviewable, reviewableCoursesOf(state))) {
      unawaited(
        askAboutReviewing(
          navigator.context,
          state,
          justSaved: state
              .reviewerLanguages()
              .known
              .difference(known)
              .firstOrNull,
        ),
      );
    }
  }

  /// Setup is over: the phone's font is asked about where the course needs
  /// it, the home takes setup's place, and the first lesson opens over it.
  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    final state = setup.state;
    final code = setup.draft.learn.firstOrNull;
    final navigator = Navigator.of(context);
    // Asked over setup, not over the lesson.
    while (mounted) {
      final script = state.fontCheck.pending;
      if (script == null) break;
      state.promptedThisOpen.value = true;
      await showFontCheckSheet(context, script);
    }
    if (!mounted) return;
    setup.finish();
    // A setup begun before this one queued a level offer, which comes first.
    if (code == null || state.settings.placementOffers.isNotEmpty) return;
    await _startLesson(state, navigator, code);
  }

  static Future<void> _startLesson(
    AppState state,
    NavigatorState navigator,
    String code,
  ) async {
    final request = DrillRequest.daily(language: code);
    await state.catalogSettled();
    await state.ensureRequestLoaded(request);
    final language = state.languageByCode(code);
    if (!navigator.mounted ||
        language == null ||
        !state.dailyPlanFor(language).hasLessons) {
      return;
    }
    unawaited(navigator.pushNamed(AppRoutes.drill, arguments: request));
  }

  /// "Change my answers" on the download screen.
  void _change() {
    setState(() {
      _downloading = false;
      _returning = false;
      _step = _indexOf(SetupSteps.learn);
    });
    setup.arrive(SetupSteps.learn);
  }

  /// Closes setup gone through again; asked first only after an edit.
  Future<void> _quit() async {
    if (setup.begun && setup.changed) {
      final l10n = AppLocalizations.of(context)!;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.discardTitle),
          content: Text(l10n.discardBody),
          actions: <Widget>[
            TextButton(
              key: const ValueKey<String>('setup-keep'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.keepEditing),
            ),
            FilledButton(
              key: const ValueKey<String>('setup-discard'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.discard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    setup.release();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: !widget.redo && !_downloading && _atStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: _downloading
              ? ListenableBuilder(
                  listenable: setup,
                  builder: (context, _) => setup.begun
                      ? FirstDownloadScreen(
                          setup: setup,
                          onStart: () => unawaited(_open()),
                          onChange: _change,
                        )
                      : const Center(child: CircularProgressIndicator()),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _topBar(context),
                    Expanded(child: _content(context, still)),
                    _bottomBar(context, still),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => ListenableBuilder(
    listenable: _answers,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final Widget leading;
      final Widget middle;
      Widget trailing = const SizedBox(width: AppSizes.iconButton);
      if (widget.redo) {
        // A title and Close, with Back on a question opened from the summary.
        final close = IconButton(
          key: const ValueKey<String>('setup-close'),
          tooltip: l10n.commonClose,
          icon: const Icon(Icons.close),
          onPressed: () => unawaited(_quit()),
        );
        if (_current.id == SetupSteps.check) {
          leading = close;
        } else {
          leading = BackButton(onPressed: _back);
          trailing = close;
        }
        middle = Text(
          l10n.restartSetup,
          style: Theme.of(context).textTheme.titleMedium,
        );
      } else {
        leading = _atStart
            ? const SizedBox(width: AppSizes.iconButton)
            : BackButton(onPressed: _back);
        final asked = _asked;
        final at = asked.indexOf(_step);
        middle = at < 0
            ? const SizedBox.shrink()
            : _Steps(
                at: at,
                of: asked.length,
                label: l10n.setupStep(at + 1, asked.length),
              );
      }
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        // 8 + the button's 12 px inset puts the arrow's stroke on the 24 px
        // line.
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
          child: Row(
            children: <Widget>[
              leading,
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                  child: middle,
                ),
              ),
              trailing,
            ],
          ),
        ),
      );
    },
  );

  /// The note at the top of each screen of setup gone through again.
  Widget? _lead(AppLocalizations l10n) =>
      widget.redo ? StepWarning(l10n.setupSafe) : null;

  Listenable get _answers =>
      Listenable.merge(<Listenable?>[setup, setup.state.deckDownloads]);

  Widget _content(BuildContext context, bool still) {
    final step = _current;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedSwitcher(
      duration: still ? Duration.zero : Durations.medium2,
      switchInCurve: Easing.emphasizedDecelerate,
      switchOutCurve: Easing.emphasizedAccelerate,
      // A step on its way out takes no taps, focus or screen-reader
      // attention. Same wrapper either way, so the arriving step keeps its
      // state.
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: <Widget>[
          for (final child in previous) _Inert(key: child.key, child: child),
          if (current != null)
            _Inert(key: current.key, live: true, child: current),
        ],
      ),
      // M3's shared axis: the new step slides in from the side it lies on.
      transitionBuilder: (child, animation) {
        final arriving = child.key == ValueKey<String>(step.id);
        final side = (_forward == arriving ? 1.0 : -1.0) * (rtl ? -1 : 1);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0.08 * side, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>(step.id),
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: ListenableBuilder(
            listenable: _answers,
            builder: (context, _) {
              final l10n = AppLocalizations.of(context)!;
              // The questions after the first need the list of languages.
              if (SetupSteps.numbered.indexOf(step.id) > 0 && !setup.begun) {
                return const Center(child: CircularProgressIndicator());
              }
              return step.content(
                context,
                OnboardingPosition(
                  setup: setup,
                  jump: _jump,
                  lead: _lead(l10n),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// "Start Español", naming the first course picked.
  String _startLabel(AppLocalizations l10n) {
    final code = setup.draft.learn.firstOrNull;
    final language = code == null ? null : setup.language(code);
    if (language == null) return l10n.onboardingNext;
    return l10n.setupStartNamed(
      ownTitle(l10n, language, setup.courseStanding(language).practised),
    );
  }

  Widget _bottomBar(BuildContext context, bool still) {
    final l10n = AppLocalizations.of(context)!;
    final step = _current;
    final from = _step;
    return ListenableBuilder(
      listenable: _answers,
      builder: (context, _) {
        final asked = SetupSteps.numbered.indexOf(step.id);
        final starting = asked > 0 && !setup.begun;
        final wait = starting ? null : setup.waitFor(step.id);
        // Why the button is held, said on it.
        final held = switch (wait) {
          null => null,
          SetupWait.app => l10n.setupAppLanguage,
          SetupWait.listing => l10n.listGetting,
          SetupWait.listFailed => l10n.listFailed,
          SetupWait.read => l10n.setupNeedRead,
          SetupWait.yes => l10n.setupNeedYes,
          SetupWait.answer => l10n.setupNeedAnswer,
          SetupWait.learn => l10n.setupNeedLearn,
        };
        final String label;
        if (held != null) {
          label = held;
        } else if (_returning) {
          label = l10n.commonDone;
        } else if (starting) {
          label = l10n.onboardingNext;
        } else if (widget.redo) {
          label = step.id == SetupSteps.check && setup.changed
              ? l10n.setupSave
              : l10n.commonDone;
        } else {
          label = switch (step.id) {
            SetupSteps.check => l10n.setupStart,
            SetupSteps.learn => _startLabel(l10n),
            _ => l10n.onboardingNext,
          };
        }
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
          child: FilledButton(
            key: const ValueKey<String>('setup-next'),
            style: AppButtonStyles.tall(context),
            onPressed: wait == null && !starting ? () => _next(from) : null,
            child: AnimatedSwitcher(
              duration: still ? Duration.zero : Durations.short3,
              child: Text(
                label,
                key: ValueKey<String>(label),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The questions the first run asks, this one and those before it filled.
class _Steps extends StatelessWidget {
  const _Steps({required this.at, required this.of, required this.label});

  final int at;
  final int of;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < of; i++)
            Expanded(
              child: Container(
                height: 6,
                margin: const EdgeInsetsDirectional.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= at
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadii.mark),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A child of the step switcher. Only the [live] one takes taps, focus and
/// the screen reader's attention.
class _Inert extends StatelessWidget {
  const _Inert({super.key, required this.child, this.live = false});

  final Widget child;
  final bool live;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !live,
    child: ExcludeFocus(
      excluding: !live,
      child: ExcludeSemantics(excluding: !live, child: child),
    ),
  );
}
