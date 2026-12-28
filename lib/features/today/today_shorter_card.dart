/// "Make the day shorter?" (wiki/Plan-Onboarding.md, section 8).
library;

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/invitations.dart';
import '../../core/onboarding/intros.dart';
import '../../core/onboarding/pace.dart';
import '../../core/scheduling/daily_budget.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/whole_words.dart';

/// The card for the course Today shows when the last days did not fit: fewer
/// minutes, or the minutes as they are. It is offered once for a course, stays
/// for the rest of the day it was first shown, and is the only dismissible card
/// on Today after the web install hint.
class TodayShorterCard extends StatelessWidget {
  const TodayShorterCard({
    super.key,
    required this.state,
    required this.catchingUp,
  });

  final AppState state;

  /// Whether Today says a course is catching up.
  final bool catchingUp;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        state.webInstall,
        state.promptedThisOpen,
      ]),
      builder: (context, _) => _card(context),
    );
  }

  Widget _card(BuildContext context) {
    if (state.webInstall.hintVisible) return const SizedBox.shrink();
    final code = state.shorterDaysOffer(catchingUp: catchingUp);
    if (code == null) return const SizedBox.shrink();
    final id = IntroId.shorterDays(code);
    // Kept once it is on screen, so that leaving it counts.
    if (state.settings.intros[id] == null &&
        TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted &&
            !state.promptedThisOpen.value &&
            state.settings.intros[id] == null) {
          state.invitationShown(Introduction.shorterDays, code: code);
        }
      });
    }
    final l10n = AppLocalizations.of(context)!;
    final minutes = state.settings.dailyMinutesFor(code);
    final less = DailyBudget.clampMinutes(minutes - DailyBudget.stepMinutes);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: HeaderCard(
        key: const ValueKey<String>('today-shorter'),
        badge: const CardBadge(icon: Icons.tune),
        title: WholeWords(child: Text(l10n.shorterTitle)),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: <Widget>[
              Text(
                l10n.shorterBody(less),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              FilledButton(
                key: const ValueKey<String>('today-shorter-use'),
                onPressed: () {
                  state.settings.setDailyMinutes(code, less);
                  state.endIntro(id, IntroOutcome.done);
                },
                child: Text(l10n.shorterUse(less), textAlign: TextAlign.center),
              ),
              Center(
                child: TextButton(
                  key: const ValueKey<String>('today-shorter-keep'),
                  onPressed: () => state.endIntro(id, IntroOutcome.refused),
                  child: Text(
                    l10n.shorterKeep(minutes),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
