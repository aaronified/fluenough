import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/routes.dart';
import '../../app/unlocks.dart';
import '../../core/progress/unlocks.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../decks/path_model.dart';

/// Under a button that cannot be tapped yet: the words and rules that open
/// what it would start, and a way to the unit that teaches the first of them
/// (#2490).
class LearnFirst extends StatelessWidget {
  const LearnFirst({super.key, required this.needs});

  /// What to learn first, in the order to learn it. At most [shown] are named.
  final List<Need> needs;

  static const int shown = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final unit = _unitOf(state);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const SizedBox(height: 6),
        Text(
          l10n.learnTheseFirst(
            needs.take(shown).map(state.needName).join(', '),
          ),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (unit != null)
          TextButton(
            style: AppButtonStyles.inline(context),
            onPressed: () => AppNavigator.openUnit(context, unit.deckId),
            child: Text(l10n.learnFirstOpenUnit(unit.number)),
          ),
      ],
    );
  }

  /// The unit that teaches the first of [needs] some unit teaches.
  ({String deckId, int number})? _unitOf(AppState state) {
    for (final need in needs) {
      final card = need.kind == NeedKind.word ? state.cardById(need.id) : null;
      final deckId = card == null
          ? state.ruleOf(need.id)?.deck.id
          : state.deckOf(card)?.id;
      if (deckId == null) continue;
      final unit = unitOfDeck(state, deckId);
      if (unit != null) return (deckId: deckId, number: unit.number);
    }
    return null;
  }
}
