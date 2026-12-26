import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

/// The teach card's way of going on (owner, 2026-10-22, #691): no Back and
/// Continue, but a swipe and two chevrons.
///
/// - **The card follows the finger** and settles on the tab-swipe spring
///   (damping ratio 0.75, stiffness 400, mass 1; the chevron tap uses it from
///   rest). A fling of at least 200 px/s, or a drag past half the width,
///   goes on; a slow release damps critically, and the damping ramps to 0.75
///   as the release speed rises to 1500 px/s. Toward a card that is not there
///   the card is held back, as on a rubber band.
/// - **Two chevrons**, one on either edge, hidden unless the card is being
///   swiped (owner, 2026-10-29): they show for 1 s when the card
///   first appears, to teach that they exist, and again as a horizontal drag
///   moves; stay while the card is dragged and settles, and go 1 s
///   after the drag ends. A tap, a vertical scroll or a press on the speaker
///   shows nothing. They can be tapped whether shown or not, and a quick tap
///   on a hidden one both moves the card and shows them for the same 1 s.
/// - **Beside a foot** ([beside], owner, 2026-12-26), the chevrons that stay
///   are as tall as what is in it: a [TeachFoot] in [child] draws them, and
///   only what is in a [TeachSlide] follows the finger.
///
/// [onNext] runs once the card has settled on the next one; [onBack], when it
/// is given, on the previous one. With no [onBack] there is no back chevron.
/// Both are in the reading direction: a swipe toward the start edge goes on
/// in a left-to-right layout, and toward the end edge in a right-to-left one.
class TeachSwipe extends StatefulWidget {
  const TeachSwipe({
    super.key,
    required this.child,
    required this.onNext,
    this.onBack,
    this.enabled = true,
    this.pinned = false,
    this.beside = false,
    this.atFoot = false,
    this.intro = true,
  });

  /// Whether the chevrons, staying in view, stand beside the foot of [child]
  /// and as tall as it: a [TeachFoot] there draws them and the [TeachSlide]s
  /// move, while this draws none and moves nothing itself.
  final bool beside;

  /// Whether the chevrons stand at the foot of the screen, in the room the
  /// caller leaves there ([tabRoom] at the sides of a foot, [tabStrip] under
  /// a card without one); else halfway up its edges.
  final bool atFoot;

  /// Whether the chevrons show for a moment as the card appears.
  final bool intro;

  /// The room at the side of a foot for a chevron: its 48 and a gap.
  static const double tabRoom = 56;

  /// The height of a strip that holds the chevrons and nothing else.
  static const double tabStrip = 64;

  /// Whether the chevrons stay in view while [enabled], instead of showing
  /// for a second as the card is swiped: the drill has no Continue button,
  /// so on an answered question and on a set the chevron is how the
  /// learner sees there is a way on (owner, 2026-10-31, doubt 15).
  final bool pinned;

  final Widget child;
  final VoidCallback onNext;
  final VoidCallback? onBack;

  /// Whether a swipe or the chevron goes on. Off, the child is drawn as it
  /// would be, but nothing moves it and no chevron shows: the review's
  /// answer page uses it so that its card keeps its state as the answer
  /// comes in.
  final bool enabled;

  @override
  State<TeachSwipe> createState() => _TeachSwipeState();
}

class _TeachSwipeState extends State<TeachSwipe> with TickerProviderStateMixin {
  /// Stiffness and mass of the tab-swipe spring; the damping comes from the
  /// ratio, `2 × ratio × √(stiffness × mass)`.
  static const double _stiffness = 400;
  static const double _mass = 1;
  static const double _chevronRatio = 0.75;

  /// The slowest release that is a fling, and the one at which the damping
  /// ratio has fallen to 0.75, in px/s.
  static const double _minFling = 200;
  static const double _fastFling = 1500;

  late final AnimationController _spring = AnimationController.unbounded(
    vsync: this,
  );

  /// How far the card is from rest, in px, positive toward the right.
  double _dx = 0;

  /// Where the finger has taken it, before the rubber band.
  double _raw = 0;

  bool _dragging = false;

  /// Whether a spring is carrying the card to a neighbour.
  bool _leaving = false;

  double _width = 0;
  bool _chevronsShown = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _spring.addListener(() => setState(() => _dx = _spring.value));
    if (widget.enabled && widget.intro) _intro();
  }

  /// The intro: shown for 1 s as the card first appears, or as swiping is
  /// first turned on, to teach that the chevrons exist.
  void _intro() {
    _chevronsShown = true;
    _holdChevrons();
  }

  @override
  void didUpdateWidget(TeachSwipe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled == oldWidget.enabled) return;
    if (widget.enabled) {
      if (widget.intro) _intro();
    } else {
      _hideTimer?.cancel();
      _chevronsShown = false;
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _spring.dispose();
    super.dispose();
  }

  /// The sign of the offset that moves the card toward the next one.
  double get _nextSign =>
      Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  double _rubber(double x) => 0.3 * x / (1 + x / (0.9 * _width));

  /// What the card shows for a finger [raw] px from rest: held back on a
  /// rubber band toward a card that is not there.
  double _shown(double raw) {
    final back = -_nextSign;
    if (widget.onBack == null && raw * back > 0) {
      return back * _rubber(raw.abs());
    }
    return raw;
  }

  void _go(double target, double velocity, int step, double ratio) {
    _leaving = step != 0;
    _spring.value = _dx;
    final simulation = SpringSimulation(
      SpringDescription(
        mass: _mass,
        stiffness: _stiffness,
        damping: 2 * ratio * math.sqrt(_stiffness * _mass),
      ),
      _dx,
      target,
      velocity,
      // As the card settles to within a third of a pixel, stop.
      tolerance: const Tolerance(distance: 0.3, velocity: 8),
    );
    _spring.animateWith(simulation).whenComplete(() => _settled(step));
  }

  void _settled(int step) {
    if (!mounted) return;
    _leaving = false;
    if (step == 1) {
      widget.onNext();
    } else if (step == -1) {
      widget.onBack?.call();
    }
    if (mounted && step != 0) {
      // The card is still here: show it at rest.
      _spring.value = 0;
    }
  }

  void _start(DragStartDetails details) {
    _spring.stop();
    _leaving = false;
    _dragging = true;
    _raw = _dx;
  }

  void _update(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    // Not in [_start]: with no other gesture in the arena (a tap on bare
    // card) the drag wins at once and starts without a finger moving.
    if (delta != 0) _showChevrons(holding: false);
    _raw += delta;
    setState(() => _dx = _shown(_raw));
  }

  void _end(DragEndDetails details) {
    _dragging = false;
    _holdChevrons();
    final velocity = details.primaryVelocity ?? 0;
    final toward = velocity * _nextSign;
    var step = 0;
    if (toward.abs() >= _minFling) {
      step = toward > 0 ? 1 : -1;
    } else if (_width > 0 && _dx.abs() >= _width / 2) {
      step = _dx * _nextSign > 0 ? 1 : -1;
    }
    if (step == -1 && widget.onBack == null) step = 0;
    final ratio = 1 - 0.25 * (velocity.abs() / _fastFling).clamp(0.0, 1.0);
    _go(step * _nextSign * _width, velocity, step, ratio);
  }

  void _cancel() {
    _dragging = false;
    _holdChevrons();
    _go(0, 0, 0, 1);
  }

  /// A chevron's tap: the card moves a step from rest, on the spring.
  void _tapped(int step) {
    if (_dragging || _leaving) return;
    if (step == -1 && widget.onBack == null) return;
    _showChevrons(holding: true);
    _go(step * _nextSign * _width, 0, step, _chevronRatio);
  }

  /// Shows the chevrons, fading in unless they already are shown. While
  /// [holding] is false they stay until [_holdChevrons] is called.
  void _showChevrons({required bool holding}) {
    _hideTimer?.cancel();
    if (!_chevronsShown) {
      setState(() => _chevronsShown = true);
    }
    if (holding) _holdChevrons();
  }

  /// Hides the chevrons 1 s from now, restarting that wait.
  void _holdChevrons() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _chevronsShown = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: widget.enabled ? _start : null,
                onHorizontalDragUpdate: widget.enabled ? _update : null,
                onHorizontalDragEnd: widget.enabled ? _end : null,
                onHorizontalDragCancel: widget.enabled ? _cancel : null,
                child: ClipRect(
                  child: Transform.translate(
                    // Beside its foot the parts move one by one.
                    offset: Offset(widget.beside ? 0 : _dx, 0),
                    child: _SwipeScope(
                      slide: widget.beside ? _dx : 0,
                      beside: widget.beside,
                      back: widget.onBack != null,
                      onTap: _tapped,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
            if (widget.enabled && !widget.beside && widget.onBack != null)
              _Chevron(
                next: false,
                atFoot: widget.atFoot,
                shown: _chevronsShown || widget.pinned,
                label: l10n.drillPreviousCard,
                onTap: () => _tapped(-1),
              ),
            if (widget.enabled && !widget.beside)
              _Chevron(
                next: true,
                atFoot: widget.atFoot,
                shown: _chevronsShown || widget.pinned,
                label: l10n.drillNextCard,
                onTap: () => _tapped(1),
              ),
          ],
        );
      },
    );
  }
}

/// What a [TeachSwipe] tells the [TeachSlide]s and the [TeachFoot] in it.
class _SwipeScope extends InheritedWidget {
  const _SwipeScope({
    required this.slide,
    required this.beside,
    required this.back,
    required this.onTap,
    required super.child,
  });

  /// How far the parts that move are from rest.
  final double slide;

  /// Whether the foot draws the chevrons.
  final bool beside;

  /// Whether there is a card to go back to.
  final bool back;

  /// A chevron's tap, a step on (1) or back (-1).
  final ValueChanged<int> onTap;

  static _SwipeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SwipeScope>();

  @override
  bool updateShouldNotify(_SwipeScope old) =>
      slide != old.slide || beside != old.beside || back != old.back;
}

/// What follows the finger under a [TeachSwipe.beside], where the chevrons
/// stay. Anywhere else it is just [child].
class TeachSlide extends StatelessWidget {
  const TeachSlide({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(_SwipeScope.maybeOf(context)?.slide ?? 0, 0),
    child: child,
  );
}

/// The foot of a drill: [child], the answer's banner or else the buttons, and
/// [below] it, with 16 at the sides. Under a [TeachSwipe.beside] the chevrons
/// stand at those sides, each with the top, bottom and height of [child]
/// (owner, 2026-12-26: "Can we make the chevrons sync up with the positioning
/// and size of the central band? That would look more polished."), and the
/// sides make room for them. [child] keeps its place in the tree whether they
/// are there or not.
class TeachFoot extends StatelessWidget {
  const TeachFoot({super.key, required this.child, this.below});

  final Widget child;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = _SwipeScope.maybeOf(context);
    final sides = EdgeInsetsDirectional.only(
      start: scope != null && scope.beside && scope.back
          ? TeachSwipe.tabRoom
          : 16,
      end: scope != null && scope.beside ? TeachSwipe.tabRoom : 16,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // The stack is as tall as the child, and the chevrons as the stack.
        Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            Padding(
              padding: sides,
              child: TeachSlide(child: child),
            ),
            if (scope != null && scope.beside && scope.back)
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: 48,
                child: _ChevronTab(
                  next: false,
                  shown: true,
                  label: l10n.drillPreviousCard,
                  onTap: () => scope.onTap(-1),
                ),
              ),
            if (scope != null && scope.beside)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: 48,
                child: _ChevronTab(
                  next: true,
                  shown: true,
                  label: l10n.drillNextCard,
                  onTap: () => scope.onTap(1),
                ),
              ),
          ],
        ),
        if (below case final under?) ...<Widget>[
          const SizedBox(height: 10),
          Padding(
            padding: sides,
            child: TeachSlide(child: under),
          ),
        ],
      ],
    );
  }
}

/// One chevron over the card: at the foot or halfway up its edge.
class _Chevron extends StatelessWidget {
  const _Chevron({
    required this.next,
    required this.atFoot,
    required this.shown,
    required this.label,
    required this.onTap,
  });

  /// Whether it is the chevron to the next card, on the end edge.
  final bool next;
  final bool atFoot;
  final bool shown;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    start: 0,
    end: 0,
    top: 0,
    // As high as the foot's own padding.
    bottom: atFoot ? 20 : 0,
    child: Align(
      alignment: AlignmentDirectional(next ? 1 : -1, atFoot ? 1 : 0),
      child: _ChevronTab(next: next, shown: shown, label: label, onTap: onTap),
    ),
  );
}

/// The tab itself: `secondaryContainer`, 48 wide and at least 48 tall,
/// rounded on its inner side, at 92 percent while shown and clear while
/// hidden, but tappable either way.
class _ChevronTab extends StatelessWidget {
  const _ChevronTab({
    required this.next,
    required this.shown,
    required this.label,
    required this.onTap,
  });

  final bool next;
  final bool shown;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const radius = Radius.circular(AppRadii.card);
    // A node of its own: a lone chevron's tap would else merge into the
    // swipe's node, the size of the whole card.
    return Semantics(
      container: true,
      child: AnimatedOpacity(
        opacity: shown ? 0.92 : 0,
        duration: const Duration(milliseconds: 150),
        // Hidden is for the eye: a screen reader still has the chevron.
        alwaysIncludeSemantics: true,
        child: Material(
          color: scheme.secondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: next
                ? const BorderRadiusDirectional.horizontal(start: radius)
                : const BorderRadiusDirectional.horizontal(end: radius),
          ),
          clipBehavior: Clip.antiAlias,
          child: Tooltip(
            message: label,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  next ? Icons.chevron_right : Icons.chevron_left,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
