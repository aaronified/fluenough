import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/progress/recent_answers.dart';
import '../../l10n/app_localizations.dart';
import '../decks/path_parts.dart';

/// How big a download is, in the reader's digits: "820 KB", "2.4 MB".
String sizeText(AppLocalizations l10n, int bytes) {
  if (bytes < 1024 * 1024) {
    final kb = (bytes / 1024).ceil().clamp(1, 1023);
    return l10n.wordsSizeKb(
      NumberFormat.decimalPattern(l10n.localeName).format(kb),
    );
  }
  final mb = bytes / (1024 * 1024);
  final text = NumberFormat('#,##0.0', l10n.localeName).format(mb);
  return l10n.wordsSizeMb(text);
}

/// Where a word stands, as the pills of the decks say it: New, Learning,
/// Known. The same colours as the deck and unit chips ([MasteryChip]).
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.level});

  final MasteryLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (text, bg, fg) = switch (level) {
      MasteryLevel.known => (
        l10n.unitKnown,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      MasteryLevel.learning => (
        l10n.wordsLearning,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      MasteryLevel.fresh => (
        l10n.unitNew,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return Pill(text: text, background: bg, foreground: fg);
  }
}
