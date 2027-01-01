import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';

/// One choice of a multiple-choice question, the whole width. Once
/// answered, the right one is marked, and the one chosen if it was wrong,
/// each in words for screen readers as well as by colour and icon.
///
/// [label] builds what the choice shows in the style it is given, which
/// carries the colour of its state.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.right,
    required this.chosen,
    required this.answered,
    required this.onTap,
  });

  final Widget Function(TextStyle style) label;
  final bool right;
  final bool chosen;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final look = ChoiceLook.of(
      context,
      right: right,
      chosen: chosen,
      answered: answered,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: !answered,
        selected: chosen,
        value: look.value,
        child: look.surface(
          onTap: onTap,
          minHeight: AppSizes.primaryButton,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: <Widget>[
                Icon(look.icon, color: look.foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: label(
                    theme.textTheme.bodyLarge!.copyWith(
                      color: look.foreground,
                      fontWeight: FontWeight.w600,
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

/// How a choice is drawn and said in its state, for [ChoiceTile] and
/// `PictureTile`: the right one, the one chosen wrongly, or any other, each
/// with its colours, its icon and its word for screen readers.
class ChoiceLook {
  const ChoiceLook._({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.value,
    required this.border,
    required this.answered,
  });

  factory ChoiceLook.of(
    BuildContext context, {
    required bool right,
    required bool chosen,
    required bool answered,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final wrong = chosen && !right;
    final (Color bg, Color fg, IconData icon) = right
        ? (
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
            Icons.check_circle_outline,
          )
        : wrong
        ? (scheme.errorContainer, scheme.onErrorContainer, Icons.highlight_off)
        : (
            scheme.surfaceContainerLow,
            scheme.onSurface,
            Icons.radio_button_unchecked,
          );
    return ChoiceLook._(
      background: bg,
      foreground: fg,
      icon: icon,
      value: right
          ? l10n.readingChoiceRight
          : wrong
          ? l10n.readingChoiceChosen
          : null,
      border: answered && !right && !wrong
          ? scheme.outlineVariant
          : scheme.outline,
      answered: answered,
    );
  }

  final Color background;
  final Color foreground;
  final IconData icon;

  /// What a screen reader says of its state: right, chosen, or nothing.
  final String? value;

  final Color border;
  final bool answered;

  /// The choice's surface around [child], at least [minHeight] tall: it takes
  /// a tap until the question is answered.
  Widget surface({
    required VoidCallback onTap,
    required double minHeight,
    required Widget child,
  }) => Material(
    color: background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      side: BorderSide(color: border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: answered ? null : onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: child,
      ),
    ),
  );
}
