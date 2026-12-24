import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../decks/path_parts.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import 'today_numbers.dart';

/// The streak, the cards and the letters taught today, and the last seven
/// days, each ticked if practised.
///
/// Design screen `today`, the section named "Streak". The week is drawn in
/// colour, so each day also carries a screen-reader label (`todayWeekDay`).
/// It shows the seven days ending today, today last, as the design does; the
/// letters come from the locale, so they follow the real dates.
class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.numbers});

  final TodayNumbers numbers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // After a break: how long the streak was, and a fresh start (#2410).
    final ended = numbers.streak == 0 && numbers.pastStreak.last > 0;
    final cards = math.max(0, numbers.newWords - numbers.newLetters);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.todayStreakSection,
      child: Container(
        padding: const EdgeInsetsDirectional.all(20),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.group),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  child: Icon(
                    Icons.local_fire_department_outlined,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          ended
                              ? l10n.todayStreakEnded(numbers.pastStreak.last)
                              : l10n.todayStreak(numbers.streak),
                          style: theme.textTheme.sectionTitle,
                        ),
                        if (ended)
                          Text(
                            l10n.todayStreakRestart(numbers.pastStreak.best),
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        Text(
                          joinParts(l10n, <String>[
                            // Letters are counted as letters (#2480).
                            if (cards > 0 || numbers.newLetters == 0)
                              l10n.todayNewWords(cards),
                            if (numbers.newLetters > 0)
                              l10n.todayNewLetters(numbers.newLetters),
                          ]),
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Week(days: numbers.week),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.days});

  final List<WeekDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final letter = DateFormat.EEEEE(locale);
    final name = DateFormat.EEEE(locale);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      // Fixed 36 px columns, the first and last at the card's padding.
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        for (final day in days)
          SizedBox(
            width: 36,
            child: Semantics(
              container: true,
              label: l10n.todayWeekDay(name.format(day.date), day.status.name),
              excludeSemantics: true,
              child: Column(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: day.status == WeekDayStatus.done
                          ? scheme.primary
                          : null,
                      border: Border.all(
                        width: 2,
                        color: day.status == WeekDayStatus.other
                            ? scheme.outlineVariant
                            : scheme.primary,
                      ),
                    ),
                    child: day.status == WeekDayStatus.done
                        ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    letter.format(day.date),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
