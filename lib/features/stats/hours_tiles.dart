import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_state.dart';
import '../../core/models/deck.dart';
import '../../core/scheduling/study_hours.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/language_glyph.dart';
import '../../ui/widgets/whole_words.dart';
import '../decks/course_hours.dart';
import 'progress_tiles.dart';

/// One language's hours: spent, and about how many are left to the end of
/// B1 (null where the language has no decks to count).
typedef LanguageHours = ({
  LanguageInfo language,
  String glyph,
  double spent,
  double? left,
});

/// The hours Progress shows (#227): for [language], or with null, for every
/// language together; and each language's own, for the popup.
class ProgressHours {
  const ProgressHours({
    required this.spent,
    required this.left,
    required this.rows,
  });

  final double spent;
  final double? left;
  final List<LanguageHours> rows;

  factory ProgressHours.of(AppState state, String? language) {
    final rows = <LanguageHours>[
      for (final choice in state.languageChoices)
        (
          language: choice,
          glyph: languageGlyph(choice, state),
          spent: courseHours(state, choice.code).spent,
          left: hoursLeftToB1(state, choice.code),
        ),
    ];
    if (language != null) {
      for (final row in rows) {
        if (row.language.code == language) {
          return ProgressHours(spent: row.spent, left: row.left, rows: rows);
        }
      }
    }
    final counted = <double>[for (final row in rows) ?row.left];
    return ProgressHours(
      // Every review, those whose language cannot be told too.
      spent: StudyHours.hours(
        StudyHours.spent(state.progress.log) +
            state.settings.teachTimeTotal().time,
      ),
      left: counted.isEmpty ? null : counted.fold<double>(0, (a, b) => a + b),
      rows: rows,
    );
  }
}

/// The row of two tiles under the mastery star: "Hours spent" and "Hours
/// left", to the end of B1. A tap opens the hours of each language.
class HoursTiles extends StatelessWidget {
  const HoursTiles({super.key, required this.hours});

  final ProgressHours hours;

  static String _spent(AppLocalizations l10n, double hours) =>
      NumberFormat.decimalPatternDigits(
        locale: l10n.localeName,
        decimalDigits: 1,
      ).format(hours);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final left = hours.left;
    final leftText = left == null
        ? l10n.progressHoursNone
        : NumberFormat.decimalPattern(l10n.localeName).format(left.ceil());
    Widget fit(Widget child) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: child,
    );
    final figure = theme.textTheme.headlineMedium!.copyWith(
      fontWeight: FontWeight.w800,
      color: scheme.onSurface,
    );
    final label = left == null
        ? l10n.progressHoursNoneSemantics
        : l10n.progressHoursLeftSemantics(left.ceil());
    // One tile a row at large text, where half a row is too narrow for
    // either's title (#2463).
    final large = MediaQuery.textScalerOf(context).scale(10) > 12.5;
    final soft = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final tiles = <Widget>[
      ProgressTile(
        icon: Icons.schedule,
        color: scheme.surfaceContainerHigh,
        title: l10n.progressHoursSpentTitle,
        titleColor: scheme.onSurfaceVariant,
        child: fit(Text(_spent(l10n, hours.spent), maxLines: 1, style: figure)),
      ),
      ProgressTile(
        icon: Icons.hourglass_empty,
        color: scheme.surfaceContainerHigh,
        title: l10n.progressHoursLeftTitle,
        titleColor: scheme.onSurfaceVariant,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            fit(
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    if (left != null)
                      TextSpan(
                        text: '${l10n.progressHoursAbout} ',
                        style: soft,
                      ),
                    TextSpan(text: leftText, style: figure),
                  ],
                ),
                maxLines: 1,
              ),
            ),
            WholeWords(child: Text(l10n.progressHoursToB1, style: soft)),
          ],
        ),
      ),
    ];
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: '${l10n.progressHoursSpentSemantics(hours.spent)}. $label',
      onTap: () => showHoursPopup(context, hours),
      // hint-ok: shows text
      child: InkWell(
        key: const ValueKey<String>('hours-tiles'),
        borderRadius: BorderRadius.circular(AppRadii.group),
        onTap: () => showHoursPopup(context, hours),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: tiles,
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: <Widget>[
                    for (final tile in tiles) Expanded(child: tile),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The popup the hours tiles open: hours spent and left, a row a language.
Future<void> showHoursPopup(BuildContext context, ProgressHours hours) =>
    showDialog<void>(
      context: context,
      builder: (context) => _HoursPopup(hours: hours),
    );

class _HoursPopup extends StatelessWidget {
  const _HoursPopup({required this.hours});

  final ProgressHours hours;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = NumberFormat.decimalPattern(l10n.localeName);
    final valueStyle = theme.textTheme.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
    );
    final captionStyle = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    Widget figure(String value, String caption) => Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(value, style: valueStyle),
        WholeWords(
          child: Text(caption, textAlign: TextAlign.end, style: captionStyle),
        ),
      ],
    );
    String leftText(double? left) =>
        left == null ? l10n.progressHoursNone : count.format(left.ceil());
    // The two figures beside the name; or under it, each in its half, where
    // their captions (long in Tamil, at large text) would leave the name no
    // room, or run past the popup's edge.
    Widget row(Widget name, double spent, double? left, {required bool wide}) {
      final spentFigure = figure(
        HoursTiles._spent(l10n, spent),
        l10n.progressHoursSpentCaption,
      );
      final leftFigure = figure(leftText(left), l10n.progressHoursLeftCaption);
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        child: wide
            ? Row(
                children: <Widget>[
                  Expanded(child: name),
                  const SizedBox(width: 12),
                  spentFigure,
                  const SizedBox(width: 16),
                  leftFigure,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: <Widget>[
                  name,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Flexible(child: spentFigure),
                      const SizedBox(width: 16),
                      Flexible(child: leftFigure),
                    ],
                  ),
                ],
              ),
      );
    }

    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    double widest(Iterable<String> values, String caption) => <double>[
      widthOf(caption, captionStyle),
      for (final value in values) widthOf(value, valueStyle),
    ].reduce((a, b) => a > b ? a : b);
    final totalSpent = hours.rows.fold<double>(0, (a, r) => a + r.spent);
    final double? totalLeft = hours.rows.any((r) => r.left != null)
        ? hours.rows.fold<double>(0, (a, r) => a + (r.left ?? 0))
        : null;
    // The figures' room, their gaps (12 and 16), and 96 for a name.
    final needed =
        widest(<String>[
          for (final r in hours.rows) HoursTiles._spent(l10n, r.spent),
          HoursTiles._spent(l10n, totalSpent),
        ], l10n.progressHoursSpentCaption) +
        widest(<String>[
          for (final r in hours.rows) leftText(r.left),
          leftText(totalLeft),
        ], l10n.progressHoursLeftCaption) +
        12 +
        16 +
        96;
    return AlertDialog(
      // A long word of the title is drawn smaller, never broken.
      title: WholeWords(child: Text(l10n.progressHoursPopupTitle)),
      content: SizedBox(
        width: double.maxFinite,
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = needed <= box.maxWidth;
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final entry in hours.rows)
                    row(
                      Row(
                        children: <Widget>[
                          LanguageGlyphTile(
                            glyph: entry.glyph,
                            language: entry.language,
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.languageNameOf(
                                entry.language.code,
                                entry.language.name,
                              ),
                            ),
                          ),
                        ],
                      ),
                      entry.spent,
                      entry.left,
                      wide: wide,
                    ),
                  const Divider(),
                  row(
                    Text(
                      l10n.progressHoursTotal,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    totalSpent,
                    totalLeft,
                    wide: wide,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.progressHoursPopupNote,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
