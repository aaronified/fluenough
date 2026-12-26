import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/situations.dart';
import '../../core/models/situation.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import 'fitted_label.dart';
import 'situation_visuals.dart';

/// The popup behind the pencil on Today's Situations card (#1145; owner,
/// 2026-11-13: "kinda like how One UI have edit for the notification drawer
/// dropdown icons"). Two sections, mockup `docs/mockups/situations-picker`:
/// "On Today" holds at most [situationsOnCard] filled tiles in their order
/// (a long press lifts one, and the others make way as it passes over the
/// places; a tap removes it) and dashed empty slots for what is left;
/// "More situations" holds the rest as muted
/// tiles a tap adds; while Today is full they are dimmed, and a tap says to
/// remove one first (#2499). Done saves, per language.
Future<void> showSituationsEditor(BuildContext context, String language) =>
    showDialog<void>(
      context: context,
      builder: (context) => SituationsEditor(language: language),
    );

class SituationsEditor extends StatefulWidget {
  const SituationsEditor({super.key, required this.language});

  final String language;

  @override
  State<SituationsEditor> createState() => _SituationsEditorState();
}

class _SituationsEditorState extends State<SituationsEditor> {
  /// The ids on Today, in order: never more than [situationsOnCard].
  late List<String> _chosen;

  /// The id under the finger and the order Today shows while it is dragged,
  /// or null. [_chosen] keeps the order from before the drag until a drop on
  /// Today takes the preview.
  String? _dragged;
  List<String>? _preview;

  List<String> get _today => _preview ?? _chosen;

  /// A tile's key by its id, so that it keeps its state, and a running drag,
  /// as it moves from one place to another.
  final Map<String, GlobalKey> _tiles = <String, GlobalKey>{};

  /// Today's six places, which a tile is dragged over. They stay put while
  /// the tiles move, so the order cannot flicker under a still finger.
  final List<GlobalKey> _places = <GlobalKey>[
    for (var i = 0; i < situationsOnCard; i++) GlobalKey(),
  ];

  /// The latest slide of each tile that changed place, as (serial, from).
  final Map<String, (int, Offset)> _slides = <String, (int, Offset)>{};
  int _serial = 0;

  AppState get _state => AppScope.read(context);

  List<Situation> get _all =>
      _state.situationsOf(widget.language)?.situations ?? const <Situation>[];

  List<String> get _defaults => <String>[
    for (final s in _all.take(situationsOnCard)) s.id,
  ];

  @override
  void initState() {
    super.initState();
    // A list stored with more than six keeps its first six on Today; the
    // rest wait in More situations, so nothing is lost.
    _chosen = <String>[
      for (final s in _state.pickedSituations(widget.language)) s.id,
    ].take(situationsOnCard).toList();
  }

  bool get _full => _chosen.length >= situationsOnCard;

  /// Whether a tile was tapped with no room for it on Today.
  bool _noRoom = false;

  void _toggle(String id) {
    final on = !_chosen.contains(id);
    // Never more than six on Today.
    if (on && _full) {
      setState(() => _noRoom = true);
      return;
    }
    _state.haptics.toggle(on);
    setState(() {
      _forgetDrag();
      _noRoom = false;
      on ? _chosen.add(id) : _chosen.remove(id);
    });
  }

  void _shift(String id, int by) {
    final from = _chosen.indexOf(id);
    final to = from + by;
    if (from < 0 || to < 0 || to >= _chosen.length) return;
    setState(() {
      _forgetDrag();
      _chosen.insert(to, _chosen.removeAt(from));
    });
  }

  /// Drops a drag that another action overtakes, so that letting the tile go
  /// changes nothing.
  void _forgetDrag() {
    _dragged = null;
    _preview = null;
  }

  void _startDrag(String id) {
    if (_dragged != null) return;
    setState(() {
      _dragged = id;
      _preview = List<String>.of(_chosen);
    });
  }

  /// The finger is over place [place]: the dragged tile takes it at once and
  /// the others make way. An empty place stands for the last one.
  void _hover(String id, int place) {
    final preview = _preview;
    if (preview == null || id != _dragged) return;
    final to = math.min(place, preview.length - 1);
    if (preview[to] == id) return;
    final next = List<String>.of(preview)
      ..remove(id)
      ..insert(to, id);
    _slideTo(next);
    _state.haptics.select();
    setState(() => _preview = next);
  }

  /// The drag of [id] is over: [keep] takes the order shown; otherwise the
  /// tiles go back to the order from before the drag.
  void _endDrag(String id, {required bool keep}) {
    if (!mounted || id != _dragged) return;
    _dragged = null;
    if (!keep) _slideTo(_chosen);
    setState(() {
      if (keep) _chosen = _preview ?? _chosen;
      _preview = null;
    });
  }

  /// Notes how far each tile that [next] puts in another place has to slide.
  /// The dragged one is under the finger, so it does not.
  void _slideTo(List<String> next) {
    final at = <Offset?>[for (final key in _places) _originOf(key)];
    for (final (to, id) in next.indexed) {
      final from = _today.indexOf(id);
      if (id == _dragged || from < 0 || from == to) continue;
      if ((at[from], at[to]) case (final a?, final b?)) {
        _slides[id] = (++_serial, a - b);
      }
    }
  }

  /// Where the place of [key] is on the screen, or null before it is drawn.
  Offset? _originOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero)
        : null;
  }

  void _save() {
    // The default is stored as no choice, so that it follows the deck.
    _state.settings.setSituationsShown(
      widget.language,
      listEquals(_chosen, _defaults) ? null : _chosen,
    );
    Navigator.of(context).pop();
  }

  String _languageName(AppLocalizations l10n) {
    var name = widget.language;
    for (final info in _state.languageChoices) {
      if (info.code == widget.language) name = info.name;
    }
    return l10n.languageNameOf(widget.language, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spoken = _state.settings.spokenLanguages;
    final byId = <String, Situation>{for (final s in _all) s.id: s};
    final on = <Situation>[for (final id in _today) ?byId[id]];
    final more = <Situation>[
      for (final s in _all)
        if (!_chosen.contains(s.id)) s,
    ];
    return AlertDialog(
      title: Text(l10n.situationsEditTitle),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      // The mockup's 16 dp sides: a tile is about 93 dp wide at 360 dp.
      titlePadding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - _gap * (_columns - 1)) / _columns;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _LanguageChip(name: _languageName(l10n)),
                  const SizedBox(height: 8),
                  _SectionHeader(
                    title: l10n.situationsEditOnToday,
                    count: _chosen.length,
                    full: _full,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.drag_indicator,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l10n.situationsEditReorder,
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // The whole of Today takes the drop, so that one let go
                  // between two places keeps the order shown.
                  DragTarget<String>(
                    onWillAcceptWithDetails: (details) =>
                        _chosen.contains(details.data),
                    builder: (context, _, _) => _grid(<Widget>[
                      for (var i = 0; i < situationsOnCard; i++)
                        _place(
                          i,
                          i < on.length
                              ? _onTile(l10n, on[i], i, spoken, width)
                              : const _EmptySlot(),
                        ),
                    ], even: true),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(title: l10n.situationsEditMore),
                  const SizedBox(height: 8),
                  _grid(<Widget>[
                    for (final s in more) _moreTile(l10n, s, spoken, width),
                  ]),
                ],
              );
            },
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      actions: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (_noRoom)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.situationsEditNoRoom,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ),
              ),
            // One row at any width: a long word shrinks to its third.
            Row(
              spacing: 8,
              children: <Widget>[
                Expanded(
                  child: TextButton(
                    style: _narrow,
                    onPressed: () => setState(() {
                      _forgetDrag();
                      _noRoom = false;
                      _chosen = _defaults;
                    }),
                    child: _ButtonText(l10n.situationsEditReset),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    style: _narrow,
                    onPressed: () => Navigator.of(context).pop(),
                    child: _ButtonText(l10n.commonCancel),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    style: _narrow,
                    // At least one, or the card would be empty.
                    onPressed: _chosen.isEmpty ? null : _save,
                    child: _ButtonText(l10n.commonDone),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static const ButtonStyle _narrow = ButtonStyle(
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: 8),
    ),
  );

  static const double _gap = 8;
  static const int _columns = 3;

  /// [cells] in rows of three, every cell as tall as the tallest of its row,
  /// so that an empty slot is the size of a filled tile. With [even] both
  /// rows are as tall as the tallest of all the cells, so that no row moves
  /// under the finger when a tall tile crosses to the other one.
  Widget _grid(List<Widget> cells, {bool even = false}) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (
          var start = 0;
          start < cells.length;
          start += _columns
        ) ...<Widget>[
          if (start > 0) const SizedBox(height: _gap),
          if (even)
            Expanded(child: _row(cells, start))
          else
            IntrinsicHeight(child: _row(cells, start)),
        ],
      ],
    );
    return even ? IntrinsicHeight(child: column) : column;
  }

  Widget _row(List<Widget> cells, int start) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gap,
    children: <Widget>[
      for (var i = start; i < start + _columns; i++)
        Expanded(child: i < cells.length ? cells[i] : const SizedBox.shrink()),
    ],
  );

  /// One of Today's places, [child] the tile or the empty slot in it.
  Widget _place(int place, Widget child) => DragTarget<String>(
    key: _places[place],
    onWillAcceptWithDetails: (details) => _chosen.contains(details.data),
    onMove: (details) => _hover(details.data, place),
    builder: (context, _, _) => child,
  );

  /// A tile on Today: a tap removes it, a long press drags it.
  Widget _onTile(
    AppLocalizations l10n,
    Situation s,
    int index,
    List<String> spoken,
    double width,
  ) {
    final title = s.titleFor(spoken);
    final face = _TileFace(
      situation: s,
      title: title,
      width: width,
      on: true,
      onTap: () => _toggle(s.id),
    );
    final semantic = Semantics(
      button: true,
      selected: true,
      label: l10n.situationsEditShown(title, index + 1),
      excludeSemantics: true,
      onTap: () => _toggle(s.id),
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        if (index > 0)
          CustomSemanticsAction(label: l10n.situationsEditEarlier): () =>
              _shift(s.id, -1),
        if (index < _today.length - 1)
          CustomSemanticsAction(label: l10n.situationsEditLater): () =>
              _shift(s.id, 1),
      },
      child: face,
    );
    return _Slide(
      key: _tiles.putIfAbsent(s.id, GlobalKey.new),
      move: _slides[s.id],
      child: LongPressDraggable<String>(
        data: s.id,
        // One tile is dragged at a time.
        maxSimultaneousDrags: _dragged == null || _dragged == s.id ? 1 : 0,
        onDragStarted: () => _startDrag(s.id),
        onDragCompleted: () => _endDrag(s.id, keep: true),
        onDraggableCanceled: (_, _) => _endDrag(s.id, keep: false),
        feedback: SizedBox(
          width: width,
          child: Material(
            color: Colors.transparent,
            // The overlay gives no height: the tile takes its own.
            child: IntrinsicHeight(
              child: _TileFace(
                situation: s,
                title: title,
                width: width,
                on: true,
                onTap: null,
              ),
            ),
          ),
        ),
        // The gap the others have made for it.
        childWhenDragging: Opacity(opacity: 0, child: face),
        child: semantic,
      ),
    );
  }

  /// A tile under More situations: a tap adds it, or, while Today is full,
  /// says to remove one first.
  Widget _moreTile(
    AppLocalizations l10n,
    Situation s,
    List<String> spoken,
    double width,
  ) {
    final title = s.titleFor(spoken);
    final enabled = !_full;
    return Semantics(
      button: true,
      enabled: enabled,
      label: enabled
          ? l10n.situationsEditHidden(title)
          : l10n.situationsEditFull(title),
      excludeSemantics: true,
      onTap: () => _toggle(s.id),
      child: _TileFace(
        situation: s,
        title: title,
        width: width,
        on: false,
        disabled: !enabled,
        onTap: () => _toggle(s.id),
      ),
    );
  }
}

/// Draws [child] sliding in from where it was: each new [move] starts it that
/// far away and brings it to its place in 200 ms, or at once when the phone
/// asks for reduced motion.
class _Slide extends StatefulWidget {
  const _Slide({required super.key, required this.move, required this.child});

  final (int, Offset)? move;
  final Widget child;

  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: 1,
  );

  /// Where the running slide started, from the tile's place.
  Offset _from = Offset.zero;

  Offset get _offset =>
      _from * (1 - Curves.easeOutCubic.transform(_controller.value));

  @override
  void didUpdateWidget(_Slide old) {
    super.didUpdateWidget(old);
    final move = widget.move;
    if (move == null || move == old.move) return;
    // From where it is drawn now, should an earlier slide still run.
    _from = move.$2 + _offset;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        Transform.translate(offset: _offset, child: child),
    child: widget.child,
  );
}

/// A button's word on one line, shrunk where its button is too narrow.
class _ButtonText extends StatelessWidget {
  const _ButtonText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

/// The learner's language the situations belong to (they are per language).
class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.translate, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              style: theme.textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A section's title, and for On Today the counter ("4 of 6"), which turns
/// solid at six.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.count, this.full = false});

  final String title;
  final int? count;
  final bool full;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final n = count;
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (n != null)
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: full ? scheme.primary : scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.chip),
              ),
              child: Text(
                l10n.situationsEditCount(n, situationsOnCard),
                style: theme.textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: full ? scheme.onPrimary : scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A free place on Today: a dashed outline as big as a filled tile.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.textScalerOf(context)
              .scale(situationTileMinHeight),
        ),
        child: CustomPaint(
          painter: _DashedBorder(color: scheme.outline),
          child: Center(
            child: Icon(
              Icons.add,
              size: 20,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 1.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            inset,
            inset,
            size.width - 2 * inset,
            size.height - 2 * inset,
          ),
          const Radius.circular(AppRadii.chip),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// One tile. On Today ([on]) it is filled in the situation's colours with an
/// x; under More it is muted: the surface, a thin outline, the icon alone in
/// the situation's colour and a + (mockup `situations-picker`). The icon sits
/// at the top; the name is centred in the space below it.
class _TileFace extends StatelessWidget {
  const _TileFace({
    required this.situation,
    required this.title,
    required this.width,
    required this.on,
    required this.onTap,
    this.disabled = false,
  });

  /// Whether it is drawn as one that cannot be added now.
  final bool disabled;

  final Situation situation;
  final String title;
  final double width;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = situation.icon.situationColor(context);
    final Color ink = on
        ? colors.onContainer
        : disabled
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    final iconColor = on
        ? colors.onContainer
        : disabled
        ? scheme.onSurfaceVariant.withValues(alpha: 0.7)
        : situation.icon.situationAccent(context);
    final radius = BorderRadius.circular(AppRadii.chip);
    return Material(
      color: on ? colors.container : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: on ? BorderSide.none : BorderSide(color: scheme.outlineVariant),
      ),
      // The surface under a muted tile, so that it reads as a plain tile.
      child: Ink(
        decoration: BoxDecoration(
          color: on || disabled ? null : scheme.surface,
          borderRadius: radius,
        ),
        // hint-ok: shows text
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context)
                  .scale(situationTileMinHeight),
            ),
            child: Stack(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 10, bottom: 8),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: on
                              ? colors.onContainer.withValues(alpha: 0.12)
                              : null,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          situation.icon.situationIcon,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Center(
                          child: FittedLabel(
                            text: title,
                            width: width,
                            color: ink,
                            fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!disabled)
                  PositionedDirectional(
                    top: 3,
                    end: 3,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on
                            ? colors.onContainer.withValues(alpha: 0.16)
                            : null,
                        border: on ? null : Border.all(color: scheme.outline),
                      ),
                      child: Icon(
                        on ? Icons.close : Icons.add,
                        size: 16,
                        color: on
                            ? colors.onContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
