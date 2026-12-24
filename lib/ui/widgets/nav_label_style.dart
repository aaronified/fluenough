import 'package:flutter/material.dart';

/// The text scale Flutter's [NavigationBar] caps its labels at.
const double _barMaxScale = 1.3;

/// The navigation bar's label style, with the text made smaller when the
/// longest of [labels] is wider than its tab (#2389): a label that wraps
/// breaks inside the word and lifts its icon above the others. Null when they
/// all fit, for the theme's own style.
WidgetStateProperty<TextStyle?>? navLabelStyle(
  BuildContext context,
  List<String> labels,
) {
  final themed = NavigationBarTheme.of(context).labelTextStyle;
  if (themed == null) return null;
  // What the theme's style leaves out, its size among it, comes from the text
  // around the label: the bar's own Material.
  final around = Theme.of(context).textTheme.bodyMedium!;
  TextStyle styleIn(Set<WidgetState> states) =>
      around.merge(themed.resolve(states));
  final style = styleIn(<WidgetState>{WidgetState.selected});
  final media = MediaQuery.of(context);
  // A point to spare on each side, for rounding.
  final room =
      (media.size.width - media.padding.horizontal) / labels.length - 2;
  final scaler = media.textScaler.clamp(maxScaleFactor: _barMaxScale);
  var widest = 0.0;
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  if (widest <= room || room <= 0) return null;
  final share = room / widest;
  return WidgetStateProperty.resolveWith(
    (states) =>
        styleIn(states)
            .apply(fontSizeFactor: share, letterSpacingFactor: share),
  );
}
