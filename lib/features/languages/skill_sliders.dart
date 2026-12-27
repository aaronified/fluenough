/// The skill sliders of the mockup `language-selection`: a card per pair of
/// skills, Understand with Speak and each script's Read with Write, with one
/// knob a skill on one shared track, the first above and the second below.
/// Each level has its colour and icon ([LevelLook]). A locked skill, one of
/// the app's own language, is drawn greyed at Know it and does not move, as
/// the mockup `skills-practise` draws it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import 'language_views.dart';
import 'level_look.dart';
import 'skill_widgets.dart';

/// Whether [shape] has more than one script, so that a skill of one of them
/// says which.
bool hasSeveralScripts(List<SkillKey> shape) =>
    <String>{for (final key in shape) ?key.script}.length > 1;

/// The name of [key]'s slider: "Understand it spoken", "Read it", or "Read
/// Devanagari" where [language] has more than one script to read.
String skillSliderName(
  AppLocalizations l10n,
  SkillKey key, {
  required List<SkillKey> shape,
  required String language,
  bool notation = false,
}) {
  final script = key.script;
  final several = notation || shape.where((k) => k.kind == key.kind).length > 1;
  final named = script == null ? '' : l10n.scriptNameOr(script, language);
  return switch (key.kind) {
    SkillKind.hear => l10n.skillUnderstandSpoken,
    SkillKind.speak => l10n.skillSpeakIt,
    SkillKind.gesture => l10n.skillSignIt,
    SkillKind.read =>
      several ? l10n.skillReadScriptIn(named) : l10n.skillReadIt,
    SkillKind.write =>
      several ? l10n.skillWriteScriptIn(named) : l10n.skillWriteIt,
  };
}

/// The name of stop [stop] on the track of a [course], or of a language only
/// known.
String stopName(AppLocalizations l10n, int stop, {required bool course}) {
  final names = <String>[
    if (course) ...<String>[
      l10n.levelSkip,
      l10n.levelNew,
      l10n.levelLittle,
      l10n.levelGetBy,
      l10n.levelKnowIt,
    ] else ...<String>[
      l10n.levelNotYet,
      l10n.levelLittle,
      l10n.levelGetBy,
      l10n.levelWell,
    ],
  ];
  return names[stop];
}

/// The name of a kept level, 0 to 3.
String levelName(AppLocalizations l10n, int level) =>
    stopName(l10n, level, course: false);

/// What an end stop of a course's track says of the skill, or ''.
String _offText(AppLocalizations l10n, int stop, {required bool course}) {
  if (!course) return '';
  if (stop == skipStop) return l10n.levelOffHint;
  if (stop == knowItStop) return l10n.levelKnownOff;
  return '';
}

/// The sliders of [standing], one card per track. [onSet] is called with a
/// skill and the stop its knob was put on, never for a [locked] skill.
class SkillSliders extends StatelessWidget {
  const SkillSliders({
    super.key,
    required this.standing,
    required this.shape,
    required this.course,
    required this.language,
    required this.onSet,
    this.notation = false,
    this.inCard = false,
    this.locked = const <SkillKey>{},
    this.noSkip = const <SkillKey>{},
  });

  final LanguageStanding standing;
  final List<SkillKey> shape;

  /// A language learned, whose track has Skip and Know it at its ends.
  final bool course;

  /// The language's name, for a script with none.
  final String language;
  final bool notation;

  /// Drawn inside another card, so that each track's card takes the page's
  /// surface.
  final bool inCard;

  /// The skills drawn greyed at Know it, with no way to move them, and a line
  /// that says why ([lockedSkills]). Whole tracks: a skill and its partner.
  final Set<SkillKey> locked;

  /// The skills whose knob does not go to Skip on a course's track.
  final Set<SkillKey> noSkip;

  final void Function(SkillKey key, int stop) onSet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final modes = ModeColors.of(context);
    final several = hasSeveralScripts(shape);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final pair in skillPairs(shape))
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: Material(
              color: inCard ? scheme.surface : scheme.surfaceContainerLow,
              shape: AppCards.shape(scheme),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _Track(
                  pair: pair,
                  standing: standing,
                  shape: shape,
                  course: course,
                  names: <String>[
                    for (final key in pair)
                      skillSliderName(
                        l10n,
                        key,
                        shape: shape,
                        language: language,
                        notation: notation,
                      ),
                  ],
                  scripts: <String?>[
                    for (final key in pair) several ? key.script : null,
                  ],
                  language: language,
                  locked: locked,
                  noSkip: noSkip,
                  onSet: onSet,
                ),
              ),
            ),
          ),
        if (locked.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 6, 8),
            child: Text(
              shape.every(locked.contains)
                  ? l10n.languagesAppLocked(language)
                  : l10n.languagesAppLockedSkills,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        if (course)
          ExcludeSemantics(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                // Not "Know it", which lessons leave out.
                _Swatch(
                  colors: <Color>[
                    for (final look in LevelLook.values)
                      if (look != LevelLook.know) look.colours(modes).container,
                  ],
                ),
                Text(l10n.levelLegendOn, style: theme.textTheme.bodySmall),
                const SizedBox(width: 4),
                const _Swatch(dashed: true),
                Text(l10n.levelOffHint, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({this.colors = const <Color>[], this.dashed = false});

  /// Side by side, in this order.
  final List<Color> colors;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      foregroundPainter: dashed
          ? DashedOutline(scheme.outline, AppRadii.mark)
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.mark),
        child: SizedBox(
          width: 24,
          height: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final color in colors)
                Expanded(child: ColoredBox(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// One track: its skills' names, its rail of stops and its knobs.
class _Track extends StatefulWidget {
  const _Track({
    required this.pair,
    required this.standing,
    required this.shape,
    required this.course,
    required this.names,
    required this.scripts,
    required this.language,
    required this.locked,
    required this.noSkip,
    required this.onSet,
  });

  final List<SkillKey> pair;
  final LanguageStanding standing;
  final List<SkillKey> shape;
  final bool course;
  final List<String> names;

  /// The script whose letter each name shows, where there are several.
  final List<String?> scripts;
  final String language;
  final Set<SkillKey> locked;
  final Set<SkillKey> noSkip;
  final void Function(SkillKey key, int stop) onSet;

  @override
  State<_Track> createState() => _TrackState();
}

class _TrackState extends State<_Track> {
  /// How much of a level's colour a stop has with no knob on it.
  static const double _tint = 0.3;

  /// The knob under the finger and where it is, while it is dragged.
  (SkillKey, int)? _drag;

  int get _stops => widget.course ? courseStops : knownStops;

  bool _locked(SkillKey key) => widget.locked.contains(key);

  /// Whether the whole track is locked, and so drawn with no colour.
  bool get _greyed => widget.pair.every(_locked);

  /// The furthest down [key]'s knob goes.
  int _lowest(SkillKey key) =>
      widget.course && widget.noSkip.contains(key) ? skipStop + 1 : 0;

  /// What the track shows: the standing, or what it would be with the dragged
  /// knob let go, so that its partner is pushed or pulled before the
  /// learner's eyes.
  LanguageStanding get _shown => switch (_drag) {
    (final key, final stop) => widget.standing.atStop(
      key,
      stop,
      shape: widget.shape,
      course: widget.course,
    ),
    null => widget.standing,
  };

  /// Where [key]'s knob is: on the last stop, "Know it" or "Well", where it is
  /// locked.
  int _stopOf(SkillKey key) => _locked(key)
      ? _stops - 1
      : _drag?.$1 == key
      ? _drag!.$2
      : _shown.stopOf(key, course: widget.course);

  /// The stop of [key]'s knob at [x].
  int _stopAt(SkillKey key, double x, double width) {
    final stop = (x / (width / _stops)).floor().clamp(0, _stops - 1);
    final from = Directionality.of(context) == TextDirection.rtl
        ? _stops - 1 - stop
        : stop;
    return math.max(from, _lowest(key));
  }

  void _set(SkillKey key, int stop) {
    setState(() => _drag = null);
    widget.onSet(key, stop.clamp(_lowest(key), _stops - 1));
  }

  @override
  Widget build(BuildContext context) {
    final two = widget.pair.length == 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _label(context, 0),
        SizedBox(
          height: two ? 112 : 72,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final segment = width / _stops;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  PositionedDirectional(
                    top: 40,
                    start: 0,
                    end: 0,
                    height: 32,
                    child: ExcludeSemantics(child: _rail(context, segment)),
                  ),
                  for (final (i, key) in widget.pair.indexed)
                    PositionedDirectional(
                      top: i == 0 ? 2 : 72,
                      start: (_stopOf(key) + 0.5) * segment - 16,
                      width: 32,
                      height: 38,
                      child: ExcludeSemantics(
                        child: _Pin(
                          icon: key.kind.icon,
                          stop: _stopOf(key),
                          course: widget.course,
                          pointsDown: i == 0,
                          locked: _locked(key),
                        ),
                      ),
                    ),
                  for (final (i, key) in widget.pair.indexed)
                    Positioned(
                      top: i == 0 ? 0 : 56,
                      left: 0,
                      right: 0,
                      height: two ? 56 : 72,
                      child: _control(context, i, key, width),
                    ),
                ],
              );
            },
          ),
        ),
        if (two) _label(context, 1),
      ],
    );
  }

  /// The part of the track that moves [key]'s knob, and what a screen reader
  /// reads and does of it.
  Widget _control(BuildContext context, int i, SkillKey key, double width) {
    final l10n = AppLocalizations.of(context)!;
    final stop = _stopOf(key);
    String value(int at) {
      final off = _offText(l10n, at, course: widget.course);
      final name = stopName(l10n, at, course: widget.course);
      return off.isEmpty ? name : '$name, $off';
    }

    if (_locked(key)) {
      // A slider a screen reader reads and cannot move.
      return Semantics(
        container: true,
        slider: true,
        enabled: false,
        label: widget.names[i],
        value: stopName(l10n, stop, course: widget.course),
        child: SizedBox.expand(key: ValueKey<String>('slider-${key.id}')),
      );
    }

    final less = stop > _lowest(key) ? () => _set(key, stop - 1) : null;
    final more = stop < _stops - 1 ? () => _set(key, stop + 1) : null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      slider: true,
      label: widget.names[i],
      value: value(stop),
      increasedValue: more == null ? null : value(stop + 1),
      decreasedValue: less == null ? null : value(stop - 1),
      onIncrease: more,
      onDecrease: less,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          final step = switch (event.logicalKey) {
            LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
            LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
            _ => 0,
          };
          if (step == 0) return KeyEventResult.ignored;
          _set(key, stop + step);
          return KeyEventResult.handled;
        },
        child: Builder(
          builder: (context) => DecoratedBox(
            decoration: BoxDecoration(
              border: Focus.of(context).hasPrimaryFocus
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: GestureDetector(
              key: ValueKey<String>('slider-${key.id}'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) =>
                  _set(key, _stopAt(key, details.localPosition.dx, width)),
              onHorizontalDragStart: (details) => setState(
                () => _drag = (
                  key,
                  _stopAt(key, details.localPosition.dx, width),
                ),
              ),
              onHorizontalDragUpdate: (details) {
                final at = _stopAt(key, details.localPosition.dx, width);
                if (_drag?.$2 != at) setState(() => _drag = (key, at));
              },
              onHorizontalDragEnd: (_) {
                if (_drag case (_, final at)) _set(key, at);
              },
              onHorizontalDragCancel: () => setState(() => _drag = null),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  /// The skill's name over (or under) the track, on a red band where lessons
  /// leave it out.
  Widget _label(BuildContext context, int i) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final modes = ModeColors.of(context);
    final key = widget.pair[i];
    final stop = _stopOf(key);
    final locked = _locked(key);
    final skipped = widget.course && stop == skipStop;
    final known = widget.course && stop == knowItStop;
    final off = locked ? '' : _offText(l10n, stop, course: widget.course);
    final ink = skipped
        ? modes.pillLeave.onContainer
        : locked
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    final name = Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Icon(key.kind.icon, size: 18, color: ink),
        if (widget.scripts[i] case final script?)
          ScriptMark(
            script: script,
            name: l10n.scriptNameOr(script, widget.language),
            style: theme.textTheme.titleSmall!.copyWith(color: ink),
          ),
        Text(
          widget.names[i],
          style: theme.textTheme.titleSmall!.copyWith(color: ink),
        ),
        if (off.isNotEmpty)
          Container(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: known ? modes.levelKnow.container : scheme.error,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Text(
              off,
              style: theme.textTheme.labelSmall!.copyWith(
                color: known ? modes.levelKnow.onContainer : scheme.onError,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 2,
        ),
        alignment: AlignmentDirectional.centerStart,
        decoration: skipped
            ? BoxDecoration(
                color: modes.pillLeave.container,
                borderRadius: BorderRadius.circular(AppRadii.control),
              )
            : null,
        child: !locked
            ? name
            : Row(
                children: <Widget>[
                  Expanded(child: name),
                  Icon(Icons.lock, size: 18, color: ink),
                ],
              ),
      ),
    );
  }

  /// The stops, their names inside them under their level's icon, the two
  /// ends of a course's track dashed boxes apart from the lesson zone. A
  /// level has its colour, full where a knob stands and soft elsewhere.
  /// Narrow stops scale every name of the row down together, never wrapping
  /// one.
  Widget _rail(BuildContext context, double segment) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall!.copyWith(
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      height: 1,
    );
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (var i = 0; i < _stops; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: stopName(l10n, i, course: widget.course),
          style: style,
        ),
        textScaler: scaler,
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final fit = widest <= segment - 6 ? 1.0 : (segment - 6) / widest;
    final chosen = <int>{for (final key in widget.pair) _stopOf(key)};
    return Row(
      children: <Widget>[
        for (var i = 0; i < _stops; i++)
          Expanded(
            child: _stop(
              context,
              i,
              selected: chosen.contains(i),
              style: style.copyWith(fontSize: 10.5 * fit),
            ),
          ),
      ],
    );
  }

  Widget _stop(
    BuildContext context,
    int i, {
    required bool selected,
    required TextStyle style,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final modes = ModeColors.of(context);
    final end = widget.course && (i == skipStop || i == knowItStop);
    final skip = widget.course && i == skipStop;
    final look = LevelLook.of(i, course: widget.course);
    final colors = look?.colours(modes);
    final (Color fill, Color ink) = switch (colors) {
      _ when _greyed && selected => (_lockedFill(scheme), scheme.onSurface),
      _ when _greyed => (
        Color.alphaBlend(
          scheme.onSurface.withValues(alpha: 0.08),
          scheme.surface,
        ),
        scheme.onSurfaceVariant,
      ),
      final level? when selected => (level.container, level.onContainer),
      final level? => (
        level.container.withValues(alpha: _tint),
        scheme.onSurface,
      ),
      null when selected && skip => (scheme.error, scheme.onError),
      null when selected => (scheme.primary, scheme.onPrimary),
      null when skip => (Colors.transparent, scheme.onSurfaceVariant),
      null => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    const round = Radius.circular(AppRadii.control);
    final first = widget.course ? 1 : 0;
    final last = widget.course ? knowItStop - 1 : _stops - 1;
    final radius = end
        ? const BorderRadius.all(round)
        : BorderRadiusDirectional.horizontal(
            start: i == first ? round : Radius.zero,
            end: i == last ? round : Radius.zero,
          ).resolve(Directionality.of(context));
    final box = Container(
      key: ValueKey<String>('stop-${widget.pair.first.id}-$i'),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, borderRadius: radius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (look != null) Icon(look.icon, size: 13, color: ink),
          Text(
            stopName(l10n, i, course: widget.course),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: style.copyWith(color: ink),
          ),
        ],
      ),
    );
    if (!end) return box;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: CustomPaint(
        foregroundPainter: selected
            ? null
            : DashedOutline(scheme.outline, AppRadii.control),
        child: box,
      ),
    );
  }
}

/// The grey of a locked knob and the stop it is on.
Color _lockedFill(ColorScheme scheme) =>
    Color.alphaBlend(scheme.onSurface.withValues(alpha: 0.26), scheme.surface);

/// A knob: the skill's icon in a drop whose tip is on its stop, in the colour
/// of the level there, or grey where it is locked.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.icon,
    required this.stop,
    required this.course,
    required this.pointsDown,
    required this.locked,
  });

  final IconData icon;
  final int stop;
  final bool course;
  final bool pointsDown;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = LevelLook.of(
      stop,
      course: course,
    )?.colours(ModeColors.of(context));
    final (Color fill, Color ink) = switch (colors) {
      _ when locked => (_lockedFill(scheme), scheme.onSurface),
      final level? => (level.container, level.onContainer),
      null when course => (scheme.error, scheme.onError),
      null => (scheme.primary, scheme.onPrimary),
    };
    // The icon sits in the drop's circle, which is as deep as it is wide.
    return CustomPaint(
      painter: _Drop(fill, down: pointsDown),
      child: Padding(
        padding: EdgeInsets.only(
          top: pointsDown ? 0 : 6,
          bottom: pointsDown ? 6 : 0,
        ),
        child: Center(child: Icon(icon, size: 19, color: ink)),
      ),
    );
  }
}

/// A circle whose two sides run on, as its tangents, to a tip below it (or
/// above it): one outline, with its shadow.
class _Drop extends CustomPainter {
  _Drop(this.color, {required this.down});

  final Color color;
  final bool down;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final centre = Offset(radius, down ? radius : size.height - radius);
    // Half the angle the circle leaves to the tip: from the line to the tip
    // to where a side leaves the circle.
    final half = math.acos(radius / (size.height - radius));
    final toTip = down ? math.pi / 2 : -math.pi / 2;
    final path = Path()
      ..moveTo(radius, down ? size.height : 0)
      ..arcTo(
        Rect.fromCircle(center: centre, radius: radius),
        toTip + half,
        2 * math.pi - 2 * half,
        false,
      )
      ..close();
    canvas.drawPath(
      path.shift(const Offset(0, 1)),
      const BoxShadow(color: Color(0x66000000), blurRadius: 3).toPaint(),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Drop old) => old.color != color || old.down != down;
}

/// Says to a screen reader which other skills moved with [moved].
void announceLinked(
  BuildContext context,
  List<SkillKey> moved, {
  required LanguageStanding standing,
  required List<SkillKey> shape,
  required bool course,
  required String language,
  bool notation = false,
}) {
  if (moved.isEmpty) return;
  final l10n = AppLocalizations.of(context)!;
  SemanticsService.sendAnnouncement(
    View.of(context),
    l10n.levelLinked(
      <String>[
        for (final key in moved)
          '${skillSliderName(l10n, key, shape: shape, language: language, notation: notation)}: '
              '${stopName(l10n, standing.stopOf(key, course: course), course: course)}',
      ].join(' · '),
    ),
    Directionality.of(context),
  );
}
