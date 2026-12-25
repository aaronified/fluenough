import 'package:flutter/material.dart';

import '../../core/decks/language_catalog.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/whole_words.dart';

/// A course's stage as the Alpha, Beta or Complete tag says it, with what a
/// screen reader reads for it; null for no course. A course whose path has no
/// B1 plan is Alpha without claiming that A1 is unfinished ([planned]), and
/// Complete, for a notation, without speaking of levels.
({String text, String label})? stageTag(
  AppLocalizations l10n,
  CourseStage? stage, {
  required bool planned,
}) => switch (stage) {
  CourseStage.alpha => (
    text: l10n.pickerAlpha,
    label: planned ? l10n.pickerAlphaLabel : l10n.pickerAlphaUnplannedLabel,
  ),
  CourseStage.beta => (text: l10n.pickerBeta, label: l10n.pickerBetaLabel),
  CourseStage.complete => (
    text: l10n.pickerComplete,
    label: planned
        ? l10n.pickerCompleteLabel
        : l10n.pickerCompleteNotationLabel,
  ),
  null => null,
};

/// The Alpha, Beta or Complete tag.
class StageTag extends StatelessWidget {
  const StageTag({super.key, required this.tag});

  final ({String text, String label}) tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: tag.label,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          child: WholeWords(
            child: Text(
              tag.text,
              style: theme.textTheme.labelLarge!.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
