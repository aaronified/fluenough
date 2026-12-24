import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/unlocks.dart';
import '../../app/features.dart';
import '../../app/routes.dart';
import '../../core/progress/practice_week.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/bar_row.dart';
import '../../ui/widgets/incoming.dart';
import '../../ui/widgets/language_bar.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/visible_listenable_builder.dart';
import '../achievements/recent_badge_line.dart';
import 'hours_tiles.dart';
import 'leeches.dart';
import 'practice_week_card.dart';
import 'progress_numbers.dart';
import 'progress_tiles.dart';
import 'skill_star.dart';
import 'stats_numbers.dart';
import 'stats_section.dart';
import 'tag_names.dart';

/// The Progress tab (#678): the words mastered and the course's level, the
/// last seven days, the six-skill star (which opens the charts over time),
/// the weakest tags and the leeches. Shows a disabled empty state while
/// `Feature.stats` is incoming.
///
/// Design screen `stats`. Every number is computed from the review log, the
/// decks and the paths (`ProgressMastery`), none from the design.
///
/// The numbers are the language the language bar at the top shows (#528),
/// or with the bar's All button on, every review together, those whose
/// language cannot be told too.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);

    if (state.features.isIncoming(Feature.stats)) {
      return _Frame(
        child: EmptyState(
          icon: Icons.insights_outlined,
          title: l10n.statsIncomingTitle,
          body: l10n.statsIncomingBody,
          action: const IncomingBadge(),
        ),
      );
    }

    final actions = LeechActions.of(state.progress);
    return VisibleListenableBuilder(
      warmUp: true,
      label: 'stats', // ui-literal-ok: diagnostic tab name in the start marks, never shown
      listenable: Listenable.merge(<Listenable>[
        state.progress,
        actions,
        // The numbers come back from an isolate (#857).
        state.progressNumbers,
      ]),
      builder: (context, _) {
        final language = state.progressLanguage;
        final languageOf = languageLookupOf(state, language: language);
        final numbers = state.progressNumbers.of(language);
        if (numbers == null) {
          // The first visit: the numbers are being worked out.
          return const _Frame(child: _Working());
        }
        if (numbers.none) {
          return _Frame(
            child: EmptyState(
              icon: Icons.insights_outlined,
              title: l10n.statsNoReviews,
            ),
          );
        }
        return _Frame(
          child: _StatsBody(
            state: state,
            actions: actions,
            language: language,
            languageOf: languageOf,
            numbers: numbers,
          ),
        );
      },
    );
  }
}

/// What a tab shows on its first visit while its numbers are worked out off
/// the UI isolate (#857).
class _Working extends StatelessWidget {
  const _Working();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// The language bar (#528), fixed over the tab's scrolling content.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: LanguageBarFrame(screen: LanguageBarScreen.progress, child: child),
    ),
  );
}

/// How many of the weakest tags the tab shows; All tags shows the rest.
const int _weakestShown = 3;

class _StatsBody extends StatelessWidget {
  const _StatsBody({
    required this.state,
    required this.actions,
    required this.language,
    required this.languageOf,
    required this.numbers,
  });

  final AppState state;
  final LeechActions actions;
  final ProgressNumbers numbers;

  /// The language counted, by code, or null for every review.
  final String? language;
  final LanguageLookup languageOf;

  bool _counts(String deckId) =>
      language == null || languageOf(deckId) == language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final cardOf = cardLookupOf(state, language: language);
    final mastery = numbers.mastery;
    final chosen = language;
    final counts = chosen == null
        ? state.unlockCountsAll
        : state.unlockCountsFor(chosen);
    // The weakest tags are over all time: the star is not ranged.
    const range = StatsRange.all;
    // Only the tags with a name a learner can read.
    final weakest = <(String, Tally)>[
      for (final MapEntry(key: tag, value: tally)
          in numbers.weakestTags.entries)
        if (tagName(l10n, tag) case final name?) (name, tally),
    ].take(_weakestShown);
    final leeches = findLeeches(state.progress, cardOf: cardOf)
        .where(
          (l) =>
              _counts(l.card.deckId) &&
              actions.statusOf(l.key) == LeechStatus.active,
        )
        .length;

    BarRow bar(String label, Tally tally, {Color? color}) => BarRow(
      label: label,
      value: tally.ratio,
      valueText: l10n.commonPercent(tally.ratio),
      semanticsLabel: l10n.statsBarSemantics(label, tally.ratio),
      color: color,
    );

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
      children: <Widget>[
        ProgressTiles(
          counts: counts,
          level: mastery.level,
          levelPlaced: mastery.levelPlaced,
          started: mastery.started,
          allLanguages: language == null,
        ),
        RecentBadgeEntry(language: language),
        const SizedBox(height: 8),
        PracticeWeekCard(week: mastery.week, quota: kDefaultDailyQuota),
        const SizedBox(height: 16),
        SkillStarCard(
          mastery: mastery.now,
          onTap: () => AppNavigator.openOverTime(context),
        ),
        // Under the star, so that the three counts, the Level tile and the
        // week leave the star on the screen at 1.4x text.
        const SizedBox(height: 8),
        // The hours left wait for a course that is downloading (#2486).
        ListenableBuilder(
          listenable: Listenable.merge(<Listenable?>[state.deckDownloads]),
          builder: (context, _) =>
              HoursTiles(hours: ProgressHours.of(state, language)),
        ),
        if (weakest.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          StatsSection(
            title: l10n.statsWeakestTags,
            trailing: TextButton(
              style: AppButtonStyles.trailing(context),
              onPressed: () => AppNavigator.openAllTags(context, range),
              child: Text(l10n.statsAllTags),
            ),
            children: <Widget>[
              for (final (name, tally) in weakest)
                bar(name, tally, color: scheme.tertiary),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _LeechesRow(count: leeches, language: language),
      ],
    );
  }
}

/// "4 leeches · Cards you keep missing", which opens Leeches, in
/// [language] when one is counted. While `Feature.leeches` is incoming it is
/// dimmed, with the badge under its text so that it still fits at large text
/// sizes.
class _LeechesRow extends StatelessWidget {
  const _LeechesRow({required this.count, required this.language});

  final int count;
  final String? language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final incoming = isIncoming(context, Feature.leeches);
    final title = l10n.statsLeeches(count);
    // The error colour is for leeches there are; with none it is a plain card
    // like the ones above it, not a problem that is not there (#500).
    final hasLeeches = count > 0;
    final fg = hasLeeches ? scheme.onErrorContainer : scheme.onSurface;
    final subtitleFg = hasLeeches
        ? scheme.onErrorContainer
        : scheme.onSurfaceVariant;
    Widget dim(Widget child) =>
        incoming ? Opacity(opacity: kIncomingOpacity, child: child) : child;

    final row = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 16, 16),
      child: Row(
        children: <Widget>[
          dim(
            Icon(
              // A check when there are none (owner, 2026-10-26), not a
              // warning about a problem that is not there.
              hasLeeches
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_outline,
              color: fg,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                dim(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.statsLeechesSubtitle,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: subtitleFg,
                        ),
                      ),
                    ],
                  ),
                ),
                if (incoming) ...<Widget>[
                  const SizedBox(height: 8),
                  const IncomingBadge(),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          dim(Icon(Icons.chevron_right, color: fg)),
        ],
      ),
    );

    final tile = Material(
      color: hasLeeches ? scheme.errorContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadii.group),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: incoming
            ? () => showIncomingSnackBar(context)
            : () => AppNavigator.openLeeches(context, language: language),
        child: row,
      ),
    );

    return incoming
        ? Semantics(
            container: true,
            button: true,
            enabled: false,
            label: l10n.incomingSemanticsLabel(title),
            hint: l10n.incomingSemanticsHint,
            excludeSemantics: true,
            onTap: () => showIncomingSnackBar(context),
            child: tile,
          )
        : MergeSemantics(child: tile);
  }
}
