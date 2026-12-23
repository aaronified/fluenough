import 'dart:async';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/features.dart';
import '../../app/skill.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/skill_visuals.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/incoming.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/target_text.dart';
import 'leeches.dart';
import 'stats_numbers.dart';

/// Cards missed again and again, with Reset and Set aside. Behind `Feature.leeches`.
///
/// Design screen `leeches`. Lists every pair at or over [kLeechThreshold]
/// lapses, or only [language]'s when opened from that language's Progress.
/// Reset and Set aside are appended to [LeechActions], never taken out of the
/// review log; a card acted on stays listed, dimmed, so the action can be
/// undone.
///
/// One language at a time (ADR-0062), a language's page reads that language's
/// unit first, and the list of every language names the languages whose
/// cards are not read yet and reads one when it is tapped.
class LeechesPage extends StatefulWidget {
  const LeechesPage({super.key, this.language});

  /// The language whose leeches are listed, by code, or null for every
  /// language's.
  final String? language;

  @override
  State<LeechesPage> createState() => _LeechesPageState();
}

class _LeechesPageState extends State<LeechesPage> {
  @override
  void initState() {
    super.initState();
    final language = widget.language;
    if (language != null) {
      unawaited(AppScope.read(context).ensureLoaded(language));
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final actions = LeechActions.of(state.progress);
    final languageOf = languageLookupOf(state, language: language);
    final name = <String, String>{
      for (final l in state.languages)
        l.code: l10n.languageNameOf(l.code, l.name),
    }[language];
    final reading = language != null && state.isLanguageReading(language);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null ? l10n.leechesTitle : l10n.leechesTitleIn(name),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[state.progress, actions]),
          builder: (context, _) {
            if (reading) {
              return const Center(child: CircularProgressIndicator());
            }
            final cardOf = cardLookupOf(state, language: language);
            final leeches = <Leech>[
              for (final leech in findLeeches(state.progress, cardOf: cardOf))
                if (language == null ||
                    languageOf(leech.card.deckId) == language)
                  leech,
            ];
            // Every language's list: those whose cards are not read yet.
            final unread = language == null
                ? unreadLeeches(
                    state.progress,
                    cardOf: cardOf,
                    isUnread: (code) =>
                        !state.languageLoad(code).isLoaded &&
                        state.summaryOf(code) != null,
                  )
                : const <String, int>{};
            if (leeches.isEmpty && unread.isEmpty) {
              return EmptyState(
                icon: Icons.check_circle_outline,
                title: l10n.leechesEmpty,
              );
            }
            final theme = Theme.of(context);
            final incoming = state.features.isIncoming(Feature.leeches);
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 4),
                  child: Text(
                    l10n.leechesIntro(kLeechThreshold),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      fontSize: 15,
                      height: 22 / 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (incoming)
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(8, 4, 8, 0),
                      child: IncomingBadge(),
                    ),
                  ),
                for (final entry in unread.entries) ...<Widget>[
                  const SizedBox(height: 12),
                  _UnreadLeeches(
                    name: <String, String>{
                      for (final l in state.languages)
                        l.code: l10n.languageNameOf(l.code, l.name),
                    }[entry.key],
                    code: entry.key,
                    count: entry.value,
                  ),
                ],
                for (final leech in leeches) ...<Widget>[
                  const SizedBox(height: 12),
                  LeechCard(
                    leech: leech,
                    status: actions.statusOf(leech.key),
                    reset: actions.isReset(leech.key),
                    onReset: () =>
                        actions.toggleReset(leech.key, now: state.now()),
                    onSetAside: () =>
                        actions.toggleSetAside(leech.key, now: state.now()),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The leeches of a language whose cards are not read yet: how many there
/// are, and a tap that reads the language so that they are listed.
class _UnreadLeeches extends StatelessWidget {
  const _UnreadLeeches({
    required this.name,
    required this.code,
    required this.count,
  });

  final String? name;
  final String code;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: () => unawaited(AppScope.read(context).ensureLoaded(code)),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.leechesUnread(name ?? code, count),
                style: theme.textTheme.bodyLarge!.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.leechesUnreadOpen,
                style: theme.textTheme.bodySmall!.copyWith(
                  fontSize: 13,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One leech: its target, meaning, deck and skill, how often it was missed,
/// and Reset / Set aside. Dimmed once either is done, with the button that
/// was used becoming Undo or Bring back.
class LeechCard extends StatelessWidget {
  const LeechCard({
    super.key,
    required this.leech,
    required this.status,
    this.reset = false,
    required this.onReset,
    required this.onSetAside,
  });

  final Leech leech;
  final LeechStatus status;

  /// Whether a reset holds, which a pair set aside may also be: Undo is
  /// offered for it either way.
  final bool reset;
  final VoidCallback onReset;
  final VoidCallback onSetAside;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final AppState state = AppScope.of(context);
    final entry = state.deckById(leech.card.deckId)!;
    final deck = entry.deck.name;
    final skill = Skill.of(leech.key.mode).label(l10n);
    final meta = switch (status) {
      LeechStatus.active => l10n.leechesMeta(deck, skill),
      LeechStatus.reset => l10n.leechesMetaReset(deck, skill),
      LeechStatus.setAside => l10n.leechesMetaSetAside(deck, skill),
    };
    final incoming = state.features.isIncoming(Feature.leeches);

    Widget gate(String label, Widget button) => incoming
        ? IncomingFeature(
            feature: Feature.leeches,
            label: label,
            badge: IncomingBadgePlacement.none,
            child: button,
          )
        : button;

    final resetLabel = reset || status == LeechStatus.reset
        ? l10n.commonUndo
        : l10n.leechesReset;
    final setAsideLabel = status == LeechStatus.setAside
        ? l10n.leechesBringBack
        : l10n.leechesSetAside;

    final lapses = Semantics(
      label: l10n.leechesLapsesSemantics(leech.lapses),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28),
        alignment: Alignment.center,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        child: Text(
          l10n.leechesLapses(leech.lapses),
          style: theme.textTheme.labelLarge!.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: scheme.onErrorContainer,
          ),
        ),
      ),
    );

    return AnimatedOpacity(
      opacity: status == LeechStatus.active ? 1 : 0.6,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MergeSemantics(
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 64),
                      child: TargetText(
                        leech.card.target,
                        language: entry.language,
                        fontSize: 26,
                        textAlign: TextAlign.start,
                        card: leech.card,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          leech.card.native,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          meta,
                          style: theme.textTheme.bodySmall!.copyWith(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  lapses,
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                gate(
                  resetLabel,
                  OutlinedButton(
                    style: AppButtonStyles.compact(context),
                    onPressed: incoming ? null : onReset,
                    child: Text(resetLabel),
                  ),
                ),
                gate(
                  setAsideLabel,
                  FilledButton.tonal(
                    style: AppButtonStyles.compact(context),
                    onPressed: incoming ? null : onSetAside,
                    child: Text(setAsideLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
