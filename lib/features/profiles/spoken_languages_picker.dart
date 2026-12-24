import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// A language family's row, folded or open, with how many languages it
/// holds: Languages you know and Languages I'm learning (#626) group their
/// languages the same way.
class FamilyRow extends StatelessWidget {
  const FamilyRow({
    super.key,
    required this.id,
    required this.count,
    required this.open,
    required this.onToggle,
  });

  /// The family's id in `assets/languages.yaml`, or `other`.
  final String id;
  final int count;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = l10n.knownFamily(id);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: open
          ? l10n.knownFamilyExpanded(name, count)
          : l10n.knownFamilyCollapsed(name, count),
      onTap: onToggle,
      child: ListTile(
        key: ValueKey<String>('family-$id'),
        contentPadding: EdgeInsetsDirectional.only(
          start: PickerGutter.of(context),
          end: PickerGutter.of(context) - 8,
        ),
        title: Text(name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.knownFamilyCount(count),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Icon(open ? Icons.expand_less : Icons.expand_more),
          ],
        ),
        onTap: onToggle,
      ),
    );
  }
}

/// A group's label on the 24 px line, with a note at its end.
class PickerHeading extends StatelessWidget {
  const PickerHeading(this.text, {super.key, this.note});

  final String text;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        PickerGutter.of(context),
        16,
        PickerGutter.of(context),
        4,
      ),
      // A wrap, not a row: at large text a note too long for the line goes
      // under the label instead of overflowing.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 12,
        runSpacing: 2,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              text,
              style: theme.textTheme.titleSmall!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          if (note != null)
            Text(
              note!,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// A note under the list: a 20 px icon on the 24 px line, its text on 72.
class PickerNote extends StatelessWidget {
  const PickerNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        PickerGutter.of(context),
        12,
        PickerGutter.of(context),
        4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: colour),
          const SizedBox(width: 28),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(color: colour),
            ),
          ),
        ],
      ),
    );
  }
}

/// The side padding the picker's rows, headings and notes use, set by
/// the page around the rows (24 in onboarding).
class PickerGutter extends InheritedWidget {
  const PickerGutter({super.key, required this.gutter, required super.child});

  /// Onboarding's 24 px line.
  static const double onboarding = 24;

  final double gutter;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PickerGutter>()?.gutter ??
      onboarding;

  @override
  bool updateShouldNotify(PickerGutter old) => gutter != old.gutter;
}
