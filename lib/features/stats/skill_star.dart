import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/progress/mastery.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/skill_ink.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/whole_words.dart';
import 'skill_lines.dart';

/// How long the star takes to grow from the centre, once, on open.
const Duration kStarGrowTime = Duration(milliseconds: 400);

/// "Mastery by skill": the six-axis star of grammar, script, read, write,
/// hear and say (#678), and a button that opens the charts over time.
///
/// The filled shape is known ÷ the B1 total, with no edge; the solid blue
/// outline is known ÷ taught, which sits at the centre for a skill with
/// nothing taught. It grows once, in [kStarGrowTime], and not at all under
/// reduced motion. Over it, one line says what each skill's two numbers are
/// (#2491); nothing is written under it.
class SkillStarCard extends StatelessWidget {
  const SkillStarCard({super.key, required this.mastery, required this.onTap});

  final Mastery mastery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasPlaced = mastery.hasPlaced;
    final details = <String>[
      l10n.progressStarKey,
      for (final skill in kStarSkills)
        mastery[skill].placed > 0
            ? l10n.progressStarSkillPlaced(
                masterySkillLabel(l10n, skill),
                mastery[skill].fill,
                mastery[skill].outline == null
                    ? l10n.progressNothingTaught
                    : l10n.commonPercent(mastery[skill].outline!),
                mastery[skill].placedFill,
              )
            : l10n.progressStarSkill(
                masterySkillLabel(l10n, skill),
                mastery[skill].fill,
                mastery[skill].outline == null
                    ? l10n.progressNothingTaught
                    : l10n.commonPercent(mastery[skill].outline!),
              ),
      if (hasPlaced) l10n.progressStarLegendSemantics(mastery.placedOverall),
    ].join(l10n.commonListSeparator);
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: l10n.progressStarSemantics(
        l10n.progressStarTitle,
        mastery.overall,
        details,
      ),
      onTap: onTap,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: AppCards.shape(scheme),
        clipBehavior: Clip.antiAlias,
        // hint-ok: shows text
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              HeaderBand(
                badge: const CardBadge(icon: Icons.insights_outlined),
                title: Text(l10n.progressStarTitle),
                // "Over time" goes under the overall number where the two do
                // not fit a line, so that the title keeps the band's width.
                subtitle: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: <Widget>[
                      Text(l10n.progressStarOverall(mastery.overall)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              l10n.progressOverTime,
                              style: theme.textTheme.labelLarge!.copyWith(
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: scheme.onSecondaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      l10n.progressStarKey,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _Star(mastery: mastery),
                    if (hasPlaced) _PlacedLegend(mastery: mastery),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.mastery});

  final Mastery mastery;

  static const double _maxRadius = 84;
  static const double _minRadius = 48;

  /// The least width a label beside the star is given, so the star shrinks
  /// to leave it, rather than the label running out of the card.
  static const double _sideWidth = 76;
  static const double _gap = 6;

  /// The empty space kept above the star's first label, besides the card's
  /// 8 px: 16 px in all, and the card's own padding below (#847, owner,
  /// 2026-10-25: "Trim to 16 px").
  static const double _pad = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final style = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurface,
      height: 1.25,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final nameSize = math.max(14.0, style.fontSize!);
    final line = (scaler.scale(style.fontSize!) * style.height!).ceilToDouble();
    final direction = Directionality.of(context);

    InlineSpan spanOf(int i) {
      final skill = kStarSkills[i];
      final outline = mastery[skill].outline;
      // A dash while nothing is taught.
      final shownOutline = outline == null
          ? '–' // ui-literal-ok: a dash for "nothing taught" is not language
          : l10n.commonPercent(outline);
      return TextSpan(
        style: style,
        children: <InlineSpan>[
          // The name is always in its skill's colour (owner, 2026-10-26),
          // the same on every theme.
          TextSpan(
            text: masterySkillLabel(l10n, skill),
            style: TextStyle(
              color: skillInk(skill),
              fontWeight: FontWeight.w700,
              fontSize: nameSize,
            ),
          ),
          TextSpan(
            text:
                '\n${l10n.progressStarAxis(l10n.commonPercent(mastery[skill].fill), shownOutline)}',
          ),
        ],
      );
    }

    // How tall a label is at [width]: what its text takes, measured, so that
    // the star keeps no room a label does not use.
    double heightOf(int i, double width) {
      final painter = TextPainter(
        text: spanOf(i),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      // Drawn smaller where a word is wider than its side of the star, as
      // [WholeWords] does.
      final word = painter.minIntrinsicWidth;
      final scale = word > width ? width / word : 1.0;
      painter.layout(maxWidth: width / scale);
      final h = (painter.height * scale).ceilToDouble() + 1;
      painter.dispose();
      return h;
    }

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final cx = width / 2;
        final radius = math
            .min(_maxRadius, (cx - _sideWidth - _gap) / math.cos(math.pi / 6))
            .clamp(_minRadius, _maxRadius);
        final topWidth = math.min(width, 2 * radius * math.cos(math.pi / 6));
        final sideWidth = cx - radius * math.cos(math.pi / 6) - _gap;
        final heights = <double>[
          for (var i = 0; i < 6; i++)
            heightOf(i, i == 0 || i == 3 ? topWidth : sideWidth),
        ];
        // The first label above the star, the upper side labels on their
        // vertex and the lower hanging from theirs, and the last below it.
        final cy =
            _pad +
            math.max(
              heights[0] + _gap + radius,
              math.max(heights[1], heights[5]) - line + radius / 2,
            );
        final height =
            cy +
            math.max(
              radius + _gap + heights[3],
              radius / 2 - line + math.max(heights[2], heights[4]),
            );
        final star = _StarShape(
          center: Offset(cx, cy),
          radius: radius,
          rtl: rtl,
        );

        Widget label(int i) {
          final p = star.at(i);
          final h = heights[i];
          final double left;
          final double top;
          final double boxWidth;
          final TextAlign align;
          final Alignment alignment;
          if (i == 0 || i == 3) {
            boxWidth = topWidth;
            left = cx - boxWidth / 2;
            top = i == 0 ? p.dy - _gap - h : p.dy + _gap;
            align = TextAlign.center;
            alignment = i == 0 ? Alignment.bottomCenter : Alignment.topCenter;
          } else {
            final right = p.dx > cx;
            if (right) {
              left = p.dx + _gap;
              boxWidth = width - left;
              align = TextAlign.left;
            } else {
              left = 0;
              boxWidth = p.dx - _gap;
              align = TextAlign.right;
            }
            // The upper labels sit on their vertex and the lower hang from
            // theirs, so that two on one side never overlap.
            final upper = i == 1 || i == 5;
            top = upper ? p.dy - h + line : p.dy - line;
            alignment = upper
                ? (right ? Alignment.bottomLeft : Alignment.bottomRight)
                : (right ? Alignment.topLeft : Alignment.topRight);
          }
          return Positioned(
            left: left,
            top: top,
            width: boxWidth,
            height: h,
            child: Align(
              alignment: alignment,
              child: WholeWords(
                child: Text.rich(
                  spanOf(i),
                  key: ValueKey<String>('star-label-$i'),
                  textAlign: align,
                  style: style,
                ),
              ),
            ),
          );
        }

        return SizedBox(
          key: const ValueKey<String>('star'),
          height: height,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: reduced ? 1.0 : 0.0, end: 1.0),
                  duration: reduced ? Duration.zero : kStarGrowTime,
                  curve: Curves.easeOutCubic,
                  builder: (context, grow, _) => CustomPaint(
                    painter: _StarPainter(
                      fill: <double>[
                        for (final s in kStarSkills) mastery[s].fill,
                      ],
                      placed: <double>[
                        for (final s in kStarSkills) mastery[s].placedFill,
                      ],
                      outline: <double>[
                        for (final s in kStarSkills) mastery[s].outline ?? 0,
                      ],
                      taught: <bool>[
                        for (final s in kStarSkills) mastery[s].taught > 0,
                      ],
                      grow: grow,
                      shape: star,
                      grid: scheme.outlineVariant,
                      fillColour: scheme.primary.withValues(alpha: 0.38),
                      placedColour: starPlacedColour(theme.brightness),
                      outlineColour: starOutlineColour(theme.brightness),
                      markerFill: scheme.surface,
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < kStarSkills.length; i++) label(i),
            ],
          ),
        );
      },
    );
  }
}

/// Where the star's six vertices are: the first at the top, the rest
/// clockwise, or anticlockwise when [rtl], which mirrors the star.
class _StarShape {
  const _StarShape({
    required this.center,
    required this.radius,
    required this.rtl,
  });

  final Offset center;
  final double radius;
  final bool rtl;

  Offset at(int i, [double value = 1]) {
    final a = -math.pi / 2 + i * math.pi / 3;
    final x = radius * value * math.cos(a);
    return Offset(
      center.dx + (rtl ? -x : x),
      center.dy + radius * value * math.sin(a),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _StarShape &&
      other.center == center &&
      other.radius == radius &&
      other.rtl == rtl;

  @override
  int get hashCode => Object.hash(center, radius, rtl);
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.placed,
    required this.outline,
    required this.taught,
    required this.grow,
    required this.shape,
    required this.grid,
    required this.fillColour,
    required this.placedColour,
    required this.outlineColour,
    required this.markerFill,
  });

  final List<double> fill;
  final List<double> placed;
  final Color placedColour;
  final List<double> outline;
  final List<bool> taught;
  final double grow;
  final _StarShape shape;
  final Color grid;
  final Color fillColour;
  final Color outlineColour;
  final Color markerFill;

  Offset _at(int i, double value) => shape.at(i, value);

  Path _shape(List<double> values, double scale) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = _at(i, values[i].clamp(0.0, 1.0) * scale);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final ring in const <double>[0.25, 0.5, 0.75, 1]) {
      canvas.drawPath(_shape(List<double>.filled(6, ring), 1), line);
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(shape.center, _at(i, 1), line);
    }
    // Placed, not yet earned: hatched, under the solid fill, no edge.
    if (<bool>[for (var i = 0; i < placed.length; i++) placed[i] > fill[i]]
        .contains(true)) {
      drawPlacedHatch(canvas, _shape(placed, grow), placedColour);
    }
    // The fill has no edge: a fill only.
    canvas.drawPath(_shape(fill, grow), Paint()..color = fillColour);
    canvas.drawPath(
      _shape(outline, grow),
      Paint()
        ..color = outlineColour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < 6; i++) {
      if (!taught[i]) continue;
      final p = _at(i, outline[i].clamp(0.0, 1.0) * grow);
      canvas.drawCircle(p, 3, Paint()..color = markerFill);
      canvas.drawCircle(
        p,
        3,
        Paint()
          ..color = outlineColour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.grow != grow ||
      old.shape != shape ||
      old.fill != fill ||
      old.placed != placed ||
      old.placedColour != placedColour ||
      old.outline != outline ||
      old.fillColour != fillColour ||
      old.outlineColour != outlineColour;
}

/// The colour of the star's hatched placed layer: not the outline's blue, so
/// that placed is never read as earned, and at least 3:1 on the card in both
/// themes (the hatch is a graphic, WCAG 1.4.11).
Color starPlacedColour(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFE0A458)
    : const Color(0xFF8A5A00);

/// Draws diagonal lines clipped to [area]: the hatch of a placed layer.
void drawPlacedHatch(Canvas canvas, Path area, Color colour) {
  final box = area.getBounds();
  canvas.save();
  canvas.clipPath(area);
  final paint = Paint()
    ..color = colour
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  const gap = 6.0;
  for (var x = box.left - box.height; x < box.right; x += gap) {
    canvas.drawLine(
      Offset(x, box.bottom),
      Offset(x + box.height, box.top),
      paint,
    );
  }
  canvas.restore();
}

/// The legend under the star while anything is placed: a hatched swatch and
/// "Placed X%", the share the star would show with placement and earning
/// together.
class _PlacedLegend extends StatelessWidget {
  const _PlacedLegend({required this.mastery});

  final Mastery mastery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colour = starPlacedColour(theme.brightness);
    return Padding(
      key: const ValueKey<String>('star-legend'),
      padding: const EdgeInsets.only(top: 8),
      // The star's own label already says it: no second announcement.
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            CustomPaint(
              size: const Size(20, 14),
              painter: _SwatchPainter(colour),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.progressStarLegend(mastery.placedOverall),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Path()..addRect(Offset.zero & size);
    drawPlacedHatch(canvas, area, colour);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.colour != colour;
}
