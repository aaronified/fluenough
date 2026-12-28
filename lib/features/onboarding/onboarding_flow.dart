import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/deck_downloads.dart';
import '../../app/interface_locale.dart';
import '../../app/language_directory_loader.dart';
import '../../app/language_skills.dart';
import '../../app/review_courses.dart';
import '../../app/setup.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/setup_draft.dart';
import '../../core/onboarding/review_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/snack.dart';
import '../review/review_ask.dart';
import 'app_language_step.dart';
import 'explain_step.dart';
import 'first_download_screen.dart';
import 'known_step.dart';
import 'learn_step.dart';
import 'onboarding_step.dart';
import 'sound_check_step.dart';
import 'step_widgets.dart';
import 'summary_step.dart';
import 'tour_step.dart';
import 'welcome_step.dart';

/// Setup, in order (#118, wiki/Plan-Language-Selection.md): the app's
/// language, the first launch's welcome, tour and sound check, then what
/// explains lessons, the languages known, what to learn, and the summary.
/// The first lessons and placement (#117) follow it (`lib/app.dart`).
final List<OnboardingStep> onboardingSteps = <OnboardingStep>[
  appLanguageStep,
  welcomeStep,
  tourStep,
  soundCheckStep,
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
    this.page = 0,
    this.redo = false,
    this.draft,
    this.choices,
  });

  /// For tests. Null: [onboardingSteps].
  final List<OnboardingStep>? steps;

  /// A step's id, for the gallery and tests. Null: the step the draft was
  /// left on, else the first.
  final String? startAt;

  /// The page of [startAt] to open on.
  final int page;

  /// Going through setup again: the first launch's welcome, tour and sound
  /// check are left out, and the answers are filled from what is saved.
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
  late final List<OnboardingStep> _steps = <OnboardingStep>[
    for (final step in widget.steps ?? onboardingSteps)
      if (!widget.redo || !step.firstRunOnly) step,
  ];
  SetupAnswers? _setup;
  DeckDownloads? _downloads;
  int _step = 0;
  late int _page = widget.page;

  /// Whether the last step was left for an earlier one: the button then goes
  /// back to it.
  bool _returning = false;

  /// Whether the answers are saved and the first lessons are coming.
  bool _downloading = false;

  /// Which way the last step change went, for the transition.
  bool _forward = true;

  /// The page each step was left on, so that Back returns to it.
  final Map<String, int> _leftOn = <String, int>{};

  final Set<String> _visited = <String>{};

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
    var at = widget.startAt ?? kept?.step;
    if (at == SetupSteps.download) {
      _downloading = true;
      at = SetupSteps.check;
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
    setup.begin(choices);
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
  }

  /// A course's question is drawn only under it, on "What to learn": the last
  /// step with one open goes back there, and Done returns to it.
  void _askUnderCourse() {
    if (_downloading || _current.id != SetupSteps.check) return;
    if (setup.openQuestion != null) _jump(SetupSteps.learn);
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
  bool get _atStart => _step == 0 && _page == 0 && !_returning;

  int _indexOf(String id) => math.max(0, _steps.indexWhere((s) => s.id == id));

  void _go(int step, int page, {required bool forward}) {
    setState(() {
      _visited.add(_current.id);
      _leftOn[_current.id] = _page;
      _forward = forward;
      _step = step;
      _page = page;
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
    _go(_indexOf(SetupSteps.check), 0, forward: true);
  }

  void _jump(String id) {
    _returning = true;
    _go(_indexOf(id), 0, forward: false);
  }

  /// [from] is where the button was drawn, so a second tap in the same frame
  /// cannot also skip the next page or step.
  void _next((int, int) from) {
    if (from != (_step, _page)) return;
    if (_page < _current.pages - 1) return setState(() => _page++);
    if (!_leave()) return;
    if (_returning) return _toSummary();
    if (_current.id == SetupSteps.check) return _finish();
    if (_step < _steps.length - 1) _go(_step + 1, 0, forward: true);
  }

  void _back() {
    if (_downloading) return _change();
    if (_page > 0) return setState(() => _page--);
    if (_returning) {
      if (setup.waitFor(_current.id) != null || !_leave()) return;
      return _toSummary();
    }
    if (_step == 0) {
      if (widget.redo) unawaited(_quit());
      return;
    }
    final previous = _steps[_step - 1];
    _go(_step - 1, _leftOn[previous.id] ?? previous.pages - 1, forward: false);
  }

  /// [from] as for [_next]: a second tap before the next frame is ignored,
  /// rather than skipping past the last step.
  void _skip((int, int) from) {
    if (from != (_step, _page) || _step >= _steps.length - 1) return;
    _go(_step + 1, 0, forward: true);
  }

  /// The last button: Start on the first launch, Save gone through again.
  void _finish() {
    final state = setup.state;
    if (!widget.redo) {
      state.haptics.confirm();
      setup.save();
      if (state.deckDownloads == null) return setup.finish();
      setState(() => _downloading = true);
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

  /// "Change my answers" on the download screen.
  void _change() {
    setState(() => _downloading = false);
    setup.arrive(SetupSteps.check);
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
                          onStart: setup.finish,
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

  Widget _topBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final step = _current;
    final number = SetupSteps.numbered.indexOf(step.id);
    final from = (_step, _page);
    final skippable =
        step.skippable && (_page < step.pages - 1 || step.pages == 1);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      // 8 + the button's 12 px inset puts the arrow's stroke on the 24 px
      // line; 12 + Skip's own 12 puts its label's end on it too.
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
        child: Row(
          children: <Widget>[
            if (_atStart)
              const SizedBox(width: AppSizes.iconButton)
            else
              BackButton(onPressed: _back),
            Expanded(
              child: number < 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                      ),
                      child: _Steps(
                        at: number,
                        label: l10n.setupStep(
                          number + 1,
                          SetupSteps.numbered.length,
                        ),
                      ),
                    ),
            ),
            if (skippable)
              TextButton(
                onPressed: () => _skip(from),
                child: Text(l10n.onboardingSkip),
              )
            else if (widget.redo)
              IconButton(
                key: const ValueKey<String>('setup-close'),
                tooltip: l10n.commonClose,
                icon: const Icon(Icons.close),
                onPressed: () => unawaited(_quit()),
              )
            else
              const SizedBox(width: AppSizes.iconButton),
          ],
        ),
      ),
    );
  }

  /// The note at the top of each question of setup gone through again.
  Widget? _lead(AppLocalizations l10n, OnboardingStep step) {
    if (!widget.redo || step.id == SetupSteps.check) return null;
    return StepWarning(
      l10n.setupSafe,
      action: _returning
          ? null
          : ActionChip(
              key: const ValueKey<String>('setup-straight'),
              label: Text(l10n.setupStraight),
              onPressed: () {
                if (!setup.begun || !_leave()) return;
                setup.state.haptics.tap();
                _toSummary();
              },
            ),
    );
  }

  Listenable get _answers =>
      Listenable.merge(<Listenable?>[setup, setup.state.deckDownloads]);

  Widget _content(BuildContext context, bool still) {
    final step = _current;
    final drawnFor = _step;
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
                  page: _page,
                  // A step on its way out may still be settling a swipe; its
                  // page is no longer the flow's.
                  onPage: (page) {
                    if (_step == drawnFor) setState(() => _page = page);
                  },
                  setup: setup,
                  jump: _jump,
                  firstVisit: !_visited.contains(step.id),
                  lead: _lead(l10n, step),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, bool still) {
    final l10n = AppLocalizations.of(context)!;
    final step = _current;
    final from = (_step, _page);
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
        } else if (step.id == SetupSteps.check && !starting) {
          label = !widget.redo
              ? l10n.setupStart
              : setup.changed
              ? l10n.setupSave
              : l10n.commonDone;
        } else {
          label = step.action?.call(l10n) ?? l10n.onboardingNext;
        }
        final Widget slot = switch (step.marker) {
          final marker? => Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
            child: marker(context, _page),
          ),
          null => const SizedBox(width: double.infinity, height: 8),
        };
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              slot,
              FilledButton(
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
            ],
          ),
        );
      },
    );
  }
}

/// The five questions, this one and those before it filled.
class _Steps extends StatelessWidget {
  const _Steps({required this.at, required this.label});

  final int at;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < SetupSteps.numbered.length; i++)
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
