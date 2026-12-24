import 'package:flutter/material.dart';

import '../../app/skill.dart';
import '../../l10n/app_localizations.dart';
import '../skill_visuals.dart';
import '../theme.dart';
import 'hint.dart';
import 'whole_words.dart';

/// The three sizes the design draws a skill's pill in.
enum ModePillSize {
  /// 32 px, icon and label: the drill header.
  label,

  /// 36 × 28, icon only: Today's skill tiles.
  small,

  /// 52 × 36, icon only: a deck's skill rows.
  large,
}

/// A skill's pill, in its fixed [ModeColors] colour.
///
/// Always carries the skill's icon, and in [ModePillSize.label] its name, so
/// the mode never depends on colour alone. The icon-only sizes are
/// decorative to screen readers (they sit beside the skill's name, which
/// they read), but a long press shows the skill's name as a [Hint].
///
/// [muted] draws it greyed, for a skill the phone cannot do (no voice).
///
/// Given less width than its label needs, [ModePillSize.label] wraps the
/// label onto more lines rather than overflowing, so put it in a `Flexible`
/// in a row.
class ModePill extends StatelessWidget {
  const ModePill({
    super.key,
    required this.skill,
    this.size = ModePillSize.label,
    this.muted = false,
    this.prefix,
  });

  /// What the label says before the skill's name, "New word · Recognition":
  /// a card taught is drawn in the colour of the skill it leads into.
  final String? prefix;

  final Skill skill;
  final ModePillSize size;
  final bool muted;

  String _label(AppLocalizations l10n) => prefix == null
      ? skill.label(l10n)
      : l10n.shellPillLabel(prefix!, skill.label(l10n));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = ModeColors.of(context).forSkill(skill);
    final bg = muted
        ? theme.colorScheme.surfaceContainerHighest
        : colours.container;
    final fg = muted ? theme.colorScheme.onSurfaceVariant : colours.onContainer;

    if (size == ModePillSize.label) {
      return Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(skill.icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: WholeWords(
                child: Text(
                  _label(AppLocalizations.of(context)!),
                  textAlign: TextAlign.start,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: fg,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final (double w, double h, double icon) = size == ModePillSize.small
        ? (36, 28, 20)
        : (52, 36, 22);
    return ExcludeSemantics(
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: bg,
          // A stadium on purpose: the pill follows its height.
          borderRadius: BorderRadius.circular(h / 2),
        ),
        child: Hint(
          message: skill.label(AppLocalizations.of(context)!),
          child: Center(
            child: Icon(skill.icon, size: icon, color: fg),
          ),
        ),
      ),
    );
  }
}
