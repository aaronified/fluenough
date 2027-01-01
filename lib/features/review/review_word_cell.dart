import 'package:flutter/material.dart' hide Card;

import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/target_text.dart';

/// The word of a row of a review list, taking the room its button leaves:
/// [card]'s word, its reading and its meaning, then [lines], which together
/// open the word whole when tapped ([onOpen]). [ownFont] draws the word as
/// its own card asks ([TargetText.card]).
Widget reviewWordCell(
  BuildContext context, {
  required Card card,
  required LanguageInfo language,
  required VoidCallback onOpen,
  bool ownFont = false,
  List<Widget> lines = const <Widget>[],
}) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final reading = card.reading;
  return Expanded(
    child: Semantics(
      hint: l10n.unitOpenWord,
      child: MergeSemantics(
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TargetText(
                    card.target,
                    language: language,
                    fontSize: 20,
                    textAlign: TextAlign.start,
                    card: ownFont ? card : null,
                  ),
                  if (reading != null)
                    Text(
                      reading,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Text(card.native, style: theme.textTheme.bodyMedium),
                  ...lines,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
