/// The invitations (wiki/Plan-Onboarding.md, section 8): the one the summary
/// of a session shows and the speaking offer before a lesson, by the pace
/// rules, and what is kept once one has been shown.
library;

import '../core/models/deck.dart' show LanguageInfo;
import '../core/models/drill_mode.dart';
import '../core/onboarding/intros.dart';
import '../core/onboarding/pace.dart';
import '../core/progress/streak.dart' show dateOnly;
import 'app_state.dart';
import 'features.dart';
import 'language_offer.dart';
import 'language_skills.dart';
import 'private_languages.dart';
import 'review_ask.dart';
import 'settings.dart';
import 'skill.dart';

extension Invitations on AppState {
  /// What to invite the learner to after a session in [language], or null:
  /// the reviewing question before the daily reminder.
  Introduction? summaryInvitation(LanguageInfo language) {
    final today = now();
    // The day of an update or a restore shows nothing from the plan.
    if (!invitationDayReached(settings.intros.filled, today)) return null;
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
    if (!reviewAskHeld && reviewAskCourses().isNotEmpty) {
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

  /// Whether "Say the words too?" comes before the next lesson of
  /// [language]: from the second day of practice, with a word learned,
  /// speaking off and never used, and a phone that may recognise it.
  bool speakingOfferDue(LanguageInfo language) {
    final code = language.code;
    if (!hasRecogniser ||
        language.isNotation ||
        privateNoVoice(language) ||
        !features.isAvailable(Feature.drillSpeaking) ||
        settings.isEnabled(Skill.speaking) ||
        speechReady == false ||
        settings.speechUnsupported.contains(code) ||
        !lessonRulesOf(code).speak ||
        progress.log.any((event) => event.mode == DrillMode.speaking)) {
      return false;
    }
    final today = now();
    // As on the summary: none on the day of an update or a restore.
    if (!invitationDayReached(settings.intros.filled, today)) return false;
    final practised = practiceDays(progress.log);
    if (!practised.any((day) => day.isBefore(dateOnly(today))) ||
        learnedWords(code) == 0) {
      return false;
    }
    return invitationAllowed(
          today: today,
          shownOn: invitationDays(settings.intros),
          practised: practised,
          catchingUp: dailyPlanFor(language).split.catchingUp,
          busyOpen: promptedThisOpen.value,
        ) &&
        mayOffer(
          settings.intros[IntroId.speaking],
          today: today,
          practised: practised,
        );
  }

  /// Keeps that [invitation] was shown today, so that leaving it unanswered
  /// counts.
  void invitationShown(Introduction invitation) {
    final id = switch (invitation) {
      Introduction.speaking => IntroId.speaking,
      Introduction.reviewing => IntroId.reviewAsk,
      Introduction.reminder => IntroId.reminder,
      _ => null,
    };
    if (id == null) return;
    settings.intros = settings.intros.shownOn(id, now());
  }
}
