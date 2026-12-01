import 'dart:async';

import 'package:flutter/widgets.dart';

/// What [VisibleListenableBuilder.onSlowBuild] is told.
typedef SlowBuildCallback = void Function(
  String label,
  int ms, {
  required bool warm,
});

/// A [ListenableBuilder] that sleeps while its tab is hidden.
///
/// The tab pager keeps every tab built and sets [TickerMode] off on the ones
/// out of view. While it is off, notifications from [listenable] are only
/// remembered; the builder runs once when the tab is shown again, if anything
/// changed meanwhile. A tab that starts hidden is not built for the first
/// frame (#857), so the app starts cheaply, and afterwards keeps its state.
///
/// With [warmUp] a hidden tab is then built in the background, one tab per
/// frame, starting right after the frame that first showed it, so the first
/// swipe to it finds a built page instead of doing the heavy first build
/// while the finger moves. Without it a hidden tab is built only when first
/// shown. A tab built in the background still catches up once when shown, if
/// its listenable changed meanwhile. A tab whose [label] has had a build of
/// [slowBuild] or more is not built in the background again: it is built when
/// shown, never behind the learner's taps.
class VisibleListenableBuilder extends StatefulWidget {
  const VisibleListenableBuilder({
    super.key,
    required this.listenable,
    required this.builder,
    this.child,
    this.warmUp = false,
    this.label,
  });

  /// How long after a tab asks to be warmed the first background build
  /// waits. The app sets a few seconds, so that the tabs are not built in the
  /// launch window, where a build of 2 to 3 s on a phone starves the font
  /// reads and a tab the learner opens meanwhile (device log, 0.13.1). Zero
  /// builds them right after the first frame, as tests expect.
  static Duration warmUpDelay = Duration.zero;

  /// How long the screen must have gone untouched before the next hidden tab
  /// is built in the background: a build on the UI isolate is never started
  /// under a finger, the learner may be about to tap (device log, 0.13.2:
  /// a 4 s warm-up build landed as Settings was tapped). Zero does not wait,
  /// as in tests.
  static Duration warmQuiet = Duration.zero;

  /// Told when a build here took [slowBuild] or longer, with the tab's
  /// [label] and whether it was a background build: the start's marks use
  /// it to name what held the UI isolate.
  static SlowBuildCallback? onSlowBuild;

  /// Forgets that the warm-up delay has passed and clears [warmUpDelay], for
  /// a test that sets it.
  @visibleForTesting
  static void resetWarmUp() {
    warmUpDelay = Duration.zero;
    warmQuiet = Duration.zero;
    _VisibleListenableBuilderState._reset();
  }

  /// The build time reported to [onSlowBuild].
  static const Duration slowBuild = Duration(milliseconds: 100);

  /// What [onSlowBuild] names this builder as.
  final String? label;

  /// Whether a tab that starts hidden is built in the background, one per
  /// frame, after the first frame, rather than only when first shown.
  final bool warmUp;

  final Listenable listenable;
  final TransitionBuilder builder;
  final Widget? child;

  @override
  State<VisibleListenableBuilder> createState() =>
      _VisibleListenableBuilderState();
}

class _VisibleListenableBuilderState extends State<VisibleListenableBuilder> {
  bool _visible = true;
  bool _stale = true;
  Widget? _built;
  bool _warming = false;

  // Hidden tabs waiting to be built, shared so that one is built per frame.
  static final List<_VisibleListenableBuilderState> _warmQueue =
      <_VisibleListenableBuilderState>[];
  static bool _warmScheduled = false;
  static bool _warmDelayed = false;

  // Labels that have had a slow build, and when the screen was last touched.
  static final Set<String> _slowLabels = <String>{};
  static DateTime? _lastTouch;
  static bool _watchingTouch = false;

  static void _reset() {
    _warmDelayed = false;
    _warmScheduled = false;
    _warmQueue.clear();
    _slowLabels.clear();
    _lastTouch = null;
  }

  static void _watchTouch() {
    if (_watchingTouch) return;
    _watchingTouch = true;
    WidgetsBinding.instance.pointerRouter.addGlobalRoute((event) {
      _lastTouch = DateTime.now();
    });
  }

  static void _pumpWarmQueue() {
    if (_warmScheduled || _warmQueue.isEmpty) return;
    _warmScheduled = true;
    final delay = VisibleListenableBuilder.warmUpDelay;
    if (delay > Duration.zero && !_warmDelayed) {
      Timer(delay, () {
        _warmDelayed = true;
        _warmScheduled = false;
        _pumpWarmQueue();
      });
      return;
    }
    final quiet = VisibleListenableBuilder.warmQuiet;
    if (quiet > Duration.zero) {
      _watchTouch();
      final touched = _lastTouch;
      final wait = touched == null
          ? Duration.zero
          : quiet - DateTime.now().difference(touched);
      if (wait > Duration.zero) {
        Timer(wait, () {
          _warmScheduled = false;
          _pumpWarmQueue();
        });
        return;
      }
    }
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      _warmScheduled = false;
      if (_warmQueue.isEmpty) return;
      _warmQueue.removeAt(0)._warm();
      // The next tab waits for the frame this one asks for.
      _pumpWarmQueue();
    });
    binding.ensureVisualUpdate();
  }

  void _warm() {
    if (!mounted || _visible || _built != null) return;
    final label = widget.label;
    if (label != null && _slowLabels.contains(label)) return;
    setState(() => _warming = true);
  }

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(VisibleListenableBuilder old) {
    super.didUpdateWidget(old);
    if (old.listenable != widget.listenable) {
      old.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
    // A new builder or child from the parent always rebuilds.
    _stale = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Showing the tab again rebuilds only if something changed meanwhile.
    final now = TickerMode.valuesOf(context).enabled;
    // Any other inherited change (theme, locale) must still rebuild.
    if (now == _visible) _stale = true;
    _visible = now;
    if (widget.warmUp &&
        !_visible &&
        _built == null &&
        !_warmQueue.contains(this)) {
      _warmQueue.add(this);
      _pumpWarmQueue();
    }
  }

  @override
  void dispose() {
    _warmQueue.remove(this);
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!_visible) {
      _stale = true;
      return;
    }
    _stale = true;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // A hidden tab keeps what it showed, or shows nothing yet, and works
    // out the rest once it is shown, even when its parent rebuilds.
    if (!_visible && !(_warming && _built == null)) {
      return _built ?? const SizedBox.shrink();
    }
    final warm = !_visible;
    _warming = false;
    if (_stale || _built == null) {
      _stale = false;
      final watch = Stopwatch()..start();
      _built = widget.builder(context, widget.child);
      final took = watch.elapsed;
      if (took >= VisibleListenableBuilder.slowBuild) {
        final label = widget.label;
        if (label != null) _slowLabels.add(label);
        VisibleListenableBuilder.onSlowBuild?.call(
          widget.label ?? 'tab',
          took.inMilliseconds,
          warm: warm,
        );
      }
    }
    return _built!;
  }
}
