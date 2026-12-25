import 'package:flutter/material.dart';

import '../../core/models/deck.dart' show LanguageInfo;
import '../../l10n/app_localizations.dart';
import '../language_name.dart';
import '../theme.dart';
import 'whole_words.dart';

/// The mark on a unit or a deck explained in another language than its
/// course (ADR-0064): "in English", read out as "Explained in English".
class BorrowedTag extends StatelessWidget {
  const BorrowedTag({super.key, required this.language});

  /// The language it is explained in.
  final LanguageInfo language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = l10n.languageNameOf(language.code, language.name);
    return Semantics(
      label: l10n.explainedInBorrowedLabel(name),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 1,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        child: WholeWords(
          child: Text(
            l10n.explainedInBorrowed(name),
            style: theme.textTheme.labelSmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
