import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A page's title on its app bar, whole: where it is wider than the room
/// beside the bar's buttons it is set smaller to fit on its line, down to
/// [smallest]; a title too long even for that takes two lines at that size.
/// Only one longer than two such lines is cut, with an ellipsis.
///
/// An app bar draws its title on one line and cuts it, and at large text, or
/// in a language with long words, few titles fit at the design's 22.
class FitTitle extends StatelessWidget {
  const FitTitle(this.text, {super.key, this.style});

  final String text;

  /// Merged over the app bar's title style, as a [Text]'s is.
  final TextStyle? style;

  /// The smallest size a title is set at, before the learner's text size.
  static const double smallest = 14;

  /// The room kept after the title: an app bar gives its title all the width
  /// up to 4 px from its buttons, or from the screen's edge where it has none.
  static const double _after = 12;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: _after),
    child: LayoutBuilder(builder: _fitted),
  );

  Widget _fitted(BuildContext context, BoxConstraints constraints) {
    var style = DefaultTextStyle.of(context).style.merge(this.style);
    // A text is drawn bold under the Bold text setting, so it is measured so.
    if (MediaQuery.boldTextOf(context)) {
      style = style.copyWith(fontWeight: FontWeight.bold);
    }
    final size = style.fontSize;
    final room = constraints.maxWidth;
    if (size == null || size <= smallest || !room.isFinite || room <= 0) {
      return _text(style, lines: 2);
    }
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    final least = smallest / size;
    var factor = 1.0;
    // Text does not narrow exactly as its size does, so a size is tried, and
    // taken down again while the line is still too wide.
    for (var tries = 0; tries < 4; tries++) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _sized(style, factor)),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      if (width <= room) return _text(_sized(style, factor), lines: 1);
      if (factor <= least) break;
      factor = math.max(least, factor * room / width * 0.995);
    }
    return _text(_sized(style, least), lines: 2);
  }

  static TextStyle _sized(TextStyle style, double factor) => factor == 1
      ? style
      : style.apply(fontSizeFactor: factor, letterSpacingFactor: factor);

  Widget _text(TextStyle style, {required int lines}) => Text(
    text,
    style: style,
    maxLines: lines,
    softWrap: lines > 1,
    overflow: TextOverflow.ellipsis,
  );
}
