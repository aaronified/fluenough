import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/grading/self_grade.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';

/// The one shared self-rating row: Again, Hard, Okay, Easy, each with when
/// the card would next be due. Recognition, the only question type the
/// learner judges for themselves, uses it (owner, 2026-11-13: "one shared
/// Again / Hard / Okay / Easy rater"). The Okay button is `SelfGrade.good`.
///
/// One connected row, 64 tall and 4 apart, round (28) at the group's outer
/// ends and 10 inside, at every text size (owner, 2026-10-29: "four buttons
/// in one row", where the Continue button sits on the other drills). The four
/// labels are always one size and on one line, as are the four intervals:
/// where the widest is wider than its button, all four are drawn smaller.
class RatingButtons extends StatelessWidget {
  const RatingButtons({
    super.key,
    required this.intervalFor,
    required this.onRate,
  });

  /// Days until the card is next due if rated so: `ProgressStore.preview`.
  /// Null in a session that records nothing, number practice: no interval is
  /// shown.
  final int Function(SelfGrade grade)? intervalFor;

  final ValueChanged<SelfGrade> onRate;

  static const double _outer = AppRadii.group;
  static const double _inner = AppRadii.chip;
  static const double _gap = 4;

  /// Each side of a button's text.
  static const double _side = 4;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _row(context, box.maxWidth));

  /// [style], smaller where the widest of [texts] is wider than [room].
  TextStyle _fitted(
    BuildContext context,
    TextStyle style,
    Iterable<String> texts,
    double room,
  ) {
    var widest = 0.0;
    for (final text in texts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    if (widest <= room) return style;
    final scale = room / widest;
    return style.apply(fontSizeFactor: scale, letterSpacingFactor: scale);
  }

  Widget _row(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    const grades = SelfGrade.values;
    // What a button leaves its text, less a pixel for rounding.
    final room = math.max(
      1.0,
      (width - _gap * (grades.length - 1)) / grades.length - 2 * _side - 1,
    );
    final labelStyle = _fitted(
      context,
      theme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
      <String>[for (final grade in grades) _label(l10n, grade)],
      room,
    );
    final intervalStyle = _fitted(
      context,
      theme.labelMedium!.copyWith(fontWeight: FontWeight.w400),
      <String>[
        if (intervalFor case final interval?)
          for (final grade in grades) l10n.rateInterval(interval(grade)),
      ],
      room,
    );

    Widget button(SelfGrade grade, BorderRadiusDirectional radius) => Expanded(
      child: _RatingButton(
        grade: grade,
        label: _label(l10n, grade),
        interval: switch (intervalFor) {
          final interval? => l10n.rateInterval(interval(grade)),
          null => null,
        },
        labelStyle: labelStyle,
        intervalStyle: intervalStyle,
        radius: radius,
        onPressed: () => onRate(grade),
      ),
    );

    Widget row(List<Widget> buttons) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < buttons.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: _gap),
            buttons[i],
          ],
        ],
      ),
    );

    const o = Radius.circular(_outer);
    const n = Radius.circular(_inner);
    final Widget content = row(<Widget>[
      button(
        SelfGrade.again,
        const BorderRadiusDirectional.horizontal(start: o, end: n),
      ),
      button(SelfGrade.hard, const BorderRadiusDirectional.all(n)),
      button(SelfGrade.good, const BorderRadiusDirectional.all(n)),
      button(
        SelfGrade.easy,
        const BorderRadiusDirectional.horizontal(start: n, end: o),
      ),
    ]);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.drillRateGroup,
      child: content,
    );
  }

  static String _label(AppLocalizations l10n, SelfGrade grade) =>
      switch (grade) {
        SelfGrade.again => l10n.rateAgain,
        SelfGrade.hard => l10n.rateHard,
        SelfGrade.good => l10n.rateGood,
        SelfGrade.easy => l10n.rateEasy,
      };
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.grade,
    required this.label,
    required this.interval,
    required this.labelStyle,
    required this.intervalStyle,
    required this.radius,
    required this.onPressed,
  });

  final SelfGrade grade;
  final String label;

  /// Null when nothing is scheduled: the button is its label alone.
  final String? interval;

  /// The sizes the row's four buttons share.
  final TextStyle labelStyle;
  final TextStyle intervalStyle;
  final BorderRadiusDirectional radius;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = switch (grade) {
      SelfGrade.again => (scheme.errorContainer, scheme.onErrorContainer),
      SelfGrade.hard => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      SelfGrade.good => (scheme.primary, scheme.onPrimary),
      SelfGrade.easy => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    };
    // A rating finishes the card: confirm, felt after it is recorded.
    final haptics = AppScope.maybeRead(context)?.haptics;
    return FilledButton(
      onPressed: () {
        onPressed();
        haptics?.confirm();
      },
      style: FilledButton.styleFrom(
        enableFeedback: AppScope.maybeRead(context)?.haptics.ownFeedback,
        backgroundColor: bg,
        foregroundColor: fg,
        minimumSize: const Size(0, 64),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: RatingButtons._side,
          vertical: 8,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: Semantics(
        label: switch (interval) {
          final interval? => l10n.rateButtonSemantics(label, interval),
          null => label,
        },
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              textAlign: TextAlign.center,
              style: labelStyle.copyWith(color: fg),
            ),
            if (interval case final interval?) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                interval,
                textAlign: TextAlign.center,
                style: intervalStyle.copyWith(
                  color: fg.withValues(alpha: 0.85),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
