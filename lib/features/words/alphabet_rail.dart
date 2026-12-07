import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/dictionary/rail_letters.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import 'words_text.dart';

/// The alphabet fast-scroll rail of the Words tab (the approved mockup,
/// words-tab.md, section 2): one slider along the right edge of the list, not
/// one button per letter.
///
/// At rest only a small edge handle shows; the whole rail appears while the
/// list scrolls ([scroll]) or a finger touches the edge, and fades about two
/// seconds after the last move. A finger anywhere in its 48 px wide column
/// picks the letter at that height and calls [onPick] as it moves; a bubble
/// with the letter follows the finger. For a screen reader it is one slider
/// that moves a letter at a time.
class AlphabetRail extends StatefulWidget {
  const AlphabetRail({
    super.key,
    required this.sections,
    required this.active,
    required this.onPick,
    this.scroll,
  });

  /// The letters, in order, and how many words each holds.
  final List<RailSection> sections;

  /// The letter the list is at, as an index into [sections].
  final int active;

  /// A letter was picked: its index in [sections].
  final ValueChanged<int> onPick;

  /// The list's controller: its moves wake the rail.
  final ScrollController? scroll;

  /// The width of the touch column.
  static const double width = 48;

  /// A cell shorter than this draws only every third letter, with dots
  /// between (a short window, split screen).
  static const double thinBelow = 15;

  @override
  State<AlphabetRail> createState() => _AlphabetRailState();
}

class _AlphabetRailState extends State<AlphabetRail> {
  bool _awake = false;
  bool _dragging = false;
  double _fingerY = 0;
  int? _picked;
  Timer? _sleep;

  @override
  void initState() {
    super.initState();
    widget.scroll?.addListener(_wake);
  }

  @override
  void didUpdateWidget(AlphabetRail old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll?.removeListener(_wake);
      widget.scroll?.addListener(_wake);
    }
  }

  @override
  void dispose() {
    widget.scroll?.removeListener(_wake);
    _sleep?.cancel();
    super.dispose();
  }

  void _wake() {
    if (!mounted) return;
    if (!_awake) setState(() => _awake = true);
    _sleep?.cancel();
    if (_dragging) return;
    _sleep = Timer(const Duration(seconds: 2), () {
      if (mounted && !_dragging) setState(() => _awake = false);
    });
  }

  int get _count => widget.sections.length;

  /// The cell [dy] falls in, of a rail [height] tall.
  int _cellAt(double dy, double height) {
    if (_count == 0 || height <= 0) return 0;
    return math.max(0, math.min((dy / height * _count).floor(), _count - 1));
  }

  void _pick(double dy, double height) {
    final i = _cellAt(dy, height);
    setState(() => _fingerY = math.max(0.0, math.min(dy, height)));
    if (i == _picked) return;
    _picked = i;
    AppScope.read(context).haptics.select();
    widget.onPick(i);
  }

  void _start(double dy, double height) {
    // A tap down and the drag that follows it are one gesture.
    if (_dragging) return;
    _dragging = true;
    _awake = true;
    _sleep?.cancel();
    _picked = null;
    _pick(dy, height);
  }

  void _end() {
    if (!mounted) return;
    setState(() => _dragging = false);
    _picked = null;
    _wake();
  }

  void _release() {
    if (_dragging) _end();
  }

  void _step(int by) {
    final to = math.max(0, math.min(widget.active + by, _count - 1));
    if (to == widget.active) return;
    widget.onPick(to);
  }

  @override
  Widget build(BuildContext context) {
    if (_count < 2) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    final fade = still ? Duration.zero : const Duration(milliseconds: 180);
    final shownIndex = _dragging && _picked != null ? _picked! : widget.active;
    final index = math.max(0, math.min(shownIndex, _count - 1));
    final section = widget.sections[index];
    return Semantics(
      container: true,
      slider: true,
      label: l10n.wordsRailLabel,
      value: l10n.wordsRailValue(section.letter, index + 1, _count),
      // The value, and what it becomes a step either way: at an end the step
      // is not offered, and its value is the current one.
      increasedValue: l10n.wordsRailValue(
        widget.sections[math.min(index + 1, _count - 1)].letter,
        math.min(index + 2, _count),
        _count,
      ),
      decreasedValue: l10n.wordsRailValue(
        widget.sections[math.max(index - 1, 0)].letter,
        math.max(index, 1),
        _count,
      ),
      onIncrease: index + 1 < _count ? () => _step(1) : null,
      onDecrease: index > 0 ? () => _step(-1) : null,
      child: LayoutBuilder(
        builder: (context, box) {
          final height = box.maxHeight;
          final railHeight = math.max(0.0, height - 16);
          final cell = railHeight / _count;
          final thin = cell < AlphabetRail.thinBelow;
          // Whatever the gesture arena decided, a finger that lifts or is
          // cancelled lets the rail go: the bubble must never outlive it.
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: Stack(
              alignment: AlignmentDirectional.centerEnd,
              children: <Widget>[
                // The bubble, left of the rail, at the finger. Every child
                // is keyed: the bubble comes and goes as the finger touches,
                // and without keys the children after it would be matched to
                // the wrong elements, and the detector holding the finger
                // would be torn down the moment the bubble appeared.
                if (_dragging)
                  PositionedDirectional(
                    key: const ValueKey<String>('rail-bubble'),
                    end: AlphabetRail.width + 12,
                    top: math.max(0.0, math.min(_fingerY - 32, height - 64)),
                    child: ExcludeSemantics(
                      child: Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(AppRadii.field),
                        ),
                        child: Text(
                          section.letter,
                          style: TextStyle(
                            color: scheme.onPrimary,
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                // At rest: the edge handle and its touch area. It stays in the
                // tree while the rail shows, under it, so that a drag that
                // began on it goes on.
                PositionedDirectional(
                  key: const ValueKey<String>('rail-handle'),
                  end: 0,
                  top: math.max(0.0, (height - 64) / 2),
                  width: AlphabetRail.width,
                  height: 64,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    excludeFromSemantics: true,
                    onTap: _wake,
                    onVerticalDragStart: (d) => _start(
                      d.localPosition.dy + math.max(0.0, (height - 64) / 2),
                      railHeight,
                    ),
                    onVerticalDragUpdate: (d) =>
                        _pick(_fingerY + d.delta.dy, railHeight),
                    onVerticalDragEnd: (_) => _end(),
                    onVerticalDragCancel: _end,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Container(
                        width: 6,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _awake ? Colors.transparent : scheme.outline,
                          borderRadius:
                              const BorderRadiusDirectional.horizontal(
                                start: Radius.circular(AppRadii.mark),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The rail itself: the full height, 48 px wide.
                PositionedDirectional(
                  key: const ValueKey<String>('rail-column'),
                  end: 0,
                  top: 0,
                  bottom: 0,
                  width: AlphabetRail.width,
                  child: IgnorePointer(
                    ignoring: !_awake,
                    child: AnimatedOpacity(
                      opacity: _awake ? 1 : 0,
                      duration: fade,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTapDown: (d) =>
                            _start(d.localPosition.dy - 8, railHeight),
                        onTapUp: (_) => _end(),
                        onTapCancel: _end,
                        onVerticalDragStart: (d) =>
                            _start(d.localPosition.dy - 8, railHeight),
                        onVerticalDragUpdate: (d) =>
                            _pick(d.localPosition.dy - 8, railHeight),
                        onVerticalDragEnd: (_) => _end(),
                        onVerticalDragCancel: _end,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            0,
                            8,
                            4,
                            8,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Container(
                              width: 26,
                              decoration: BoxDecoration(
                                color: _dragging
                                    ? scheme.surfaceContainerHigh
                                    : null,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.chip,
                                ),
                              ),
                              child: ExcludeSemantics(
                                child: Column(
                                  children: <Widget>[
                                    for (final (i, s)
                                        in widget.sections.indexed)
                                      Expanded(
                                        child: _Cell(
                                          text: thin && i % 3 != 0
                                              ? '·'
                                              : s.letter,
                                          active: i == index,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.text, required this.active});

  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
          alignment: Alignment.center,
          decoration: active
              ? BoxDecoration(color: scheme.primary, shape: BoxShape.circle)
              : null,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontSize: 10,
              height: 1,
              fontWeight: FontWeight.w500,
              color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// How many words a letter holds, as its sticky header says it.
String letterWords(AppLocalizations l10n, int count) =>
    l10n.wordsLetterWords(count, wordCount(l10n, count));
