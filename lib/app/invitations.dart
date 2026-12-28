/// The invitation the summary of a session shows (wiki/Plan-Onboarding.md,
/// section 8): at most one, by the pace rules, and what is kept once it has
/// been shown.
library;

import '../core/models/deck.dart' show LanguageInfo;
import '../core/onboarding/intros.dart';
import '../core/onboarding/pace.dart';
import '../core/onboarding/review_rules.dart';
import '../core/progress/streak.dart' show dateOnly;
import 'app_state.dart';
import 'features.dart';
import 'review_ask.dart';
import 'settings.dart';

extension Invitations on AppState {
  /// What to invite the learner to after a session in [language], or null:
  /// the reviewing question before the daily reminder.
  Introduction? summaryInvitation(LanguageInfo language) {
    final today = now();
    final practised = practiceDays(progress.log);
    if (!invitationAllowed(
      today: today,
      shownOn: invitationDays(settings.intros),
      practised: practised,
      catchingUp: dailyPlanFor(language).split.catchingUp,
      busyOpen: promptedThisOpen.value,
    )) {
      return null;
    }
    if (reviewCardDayReached(settings.intros.filled, today) &&
        reviewAskHeldOn != dateOnly(today) &&
        reviewAskCourses().isNotEmpty) {
      return Introduction.reviewing;
    }
    if (reminders.supported &&
        features.isAvailable(Feature.reminder) &&
        reminderOfferDue(
          asked: settings.intros[IntroId.reminder],
          today: today,
          practised: practised,
          on: settings.reminder,
          timeChanged:
              settings.reminderTime != SettingsNotifier.defaultReminderTime,
        )) {
      return Introduction.reminder;
    }
    return null;
  }

  /// Keeps that [invitation] was shown today, so that leaving it unanswered
  /// counts.
  void invitationShown(Introduction invitation) {
    final id = switch (invitation) {
      Introduction.reviewing => IntroId.reviewAsk,
      Introduction.reminder => IntroId.reminder,
      _ => null,
    };
    if (id == null) return;
    settings.intros = settings.intros.shownOn(id, now());
  }
}
