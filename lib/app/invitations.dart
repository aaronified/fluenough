/// The invitations (wiki/Plan-Onboarding.md, section 8): the one the summary
/// of a session shows, "Make the day shorter?" on Today and the speaking
/// offer before a lesson, by the pace rules, the level tests that wait, and
/// what is kept once one has been shown.
library;

import '../core/data/spoken_languages.dart';
import '../core/languages/explaining.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/models/deck.dart' show LanguageInfo;
import '../core/models/drill_mode.dart';
import '../core/onboarding/intros.dart';
import '../core/onboarding/pace.dart';
import '../core/onboarding/review_rules.dart';
import '../core/placement/declaration_options.dart' show builtA1;
import '../core/progress/practice_week.dart' show dayKeyOf;
import '../core/progress/streak.dart' show dateOnly;
import '../core/scheduling/daily_budget.dart';
import 'app_state.dart';
import 'course_explaining.dart';
import 'features.dart';
import 'language_offer.dart';
import 'language_skills.dart';
import 'placement_recheck.dart';
import 'private_languages.dart';
import 'review_ask.dart';
import 'settings.dart';
import 'skill.dart';

/// A script a course still teaches that the learner now reads.
typedef LetterSkip = ({String course, String script});

/// A course that could be explained in [to], now [from].
typedef ExplainOffer = ({String course, String from, String to});

extension Invitations on AppState {
  /// What to invite the learner to after a session in [language], or null:
  /// the first of the introductions that is due, learning help before habit
  /// and habit before keeping things. A level test is offered only after a
  /// [lesson] or a day's session.
  Introduction? summaryInvitation(LanguageInfo language, {bool lesson = true}) {
    final code = language.code;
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
    // Before the next check: a fresh install is stamped on the day of its
    // first lesson, after which its level is offered. A course started before
    // an update or a restore is marked as offered then (section 11).
    if (lesson && levelOfferDue(code)) return Introduction.level;
    // The day of an update or a restore shows nothing else from the plan.
    if (!invitationDayReached(settings.intros.filled, today)) return null;
    if (settings.intros[IntroId.hardCards] == null &&
        leechedCards >= kHardCards) {
      return Introduction.hardCards;
    }
    if (readingOfferDue(code)) return Introduction.reading;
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
    if (practised.length >= kLanguagesPracticeDay &&
        !knowsAnotherLanguage &&
        mayOffer(
          settings.intros[IntroId.languages],
          today: today,
          practised: practised,
        )) {
      return Introduction.languages;
    }
    if (practised.length >= kWidgetPracticeDay &&
        settings.intros[IntroId.widget] == null &&
        homeWidget.canAdd) {
      return Introduction.widget;
    }
    if (practised.length >= kBackupPracticeDay &&
        features.isAvailable(Feature.localBackup) &&
        settings.intros[IntroId.backup] == null) {
      return Introduction.backup;
    }
    return null;
  }

  /// Whether [code]'s course has a level test: one written, with a path built
  /// to A1.
  bool hasLevelTest(String code) =>
      !(summaryOf(code)?.info.isNotation ?? false) &&
      builtLevelOf(code) >= builtA1;

  /// Whether "Do you already know some X?" may be asked of [code]: once, and
  /// never for a level already taken, placed, answered "Beginner" or asked.
  bool levelOfferDue(String code) =>
      learningCodes.contains(code) &&
      hasLevelTest(code) &&
      !holdsPlacement(code) &&
      settings.intros[IntroId.level(code)] == null &&
      settings.intros[IntroId.levelCard(code)] == null;

  /// The courses whose level test waits on Today: the offer was left or "Start
  /// at the beginning" was chosen, and the card was not dismissed.
  List<String> levelTestsWaitingNow() {
    final intros = settings.intros;
    return <String>[
      for (final code in levelTestsWaiting(
        learning: learningCodes,
        hasTest: hasLevelTest,
        placed: holdsPlacement,
        skipped: (code) =>
            (intros[IntroId.level(code)]?.days.isNotEmpty ?? false) ||
            intros[IntroId.levelCard(code)] != null,
        intros: intros,
      ))
        if (levelCardShows(
          intros[IntroId.levelCard(code)]?.days ?? const <DateTime>[],
        ))
          code,
    ];
  }

  /// How many cards the learner keeps missing.
  int get leechedCards =>
      <String>{for (final leech in progress.index.leeches()) leech.key.cardId}
          .length;

  /// Whether "You can read X now" is due for [code]: its letters were learned
  /// in lessons, the Latin reading is still shown, and no other course learned
  /// still needs it, as "Hide them" turns it off for every course.
  bool readingOfferDue(String code) =>
      settings.showRomanisation &&
      settings.intros[IntroId.reading(code)] == null &&
      primaryScript(code) != latinScript &&
      courseUnits(code).any(isScriptUnit) &&
      scriptLearned(code) &&
      learningCodes.every(
        (other) => other == code || _readsWithoutLatin(other),
      );

  /// Whether [course] can do without the Latin reading: it is written in Latin
  /// letters, its letters were learned in lessons, or each script it practises
  /// is read "I get by" or better. A course whose decks are not read shows
  /// nothing of its lessons, so it goes by what is said of its scripts.
  bool _readsWithoutLatin(String course) {
    final primary = primaryScript(course);
    if (primary == latinScript) return true;
    if (courseUnits(course).any(isScriptUnit) && scriptLearned(course)) {
      return true;
    }
    final rules = lessonRulesOf(course);
    final levels = settings.languageLevelsOf(course) ?? const <String, int>{};
    final practised = <String>[
      for (final script in rules.scripts)
        if (script != latinScript && rules.practises(script)) script,
    ];
    return (practised.isEmpty ? <String>[primary] : practised).every(
      (script) =>
          rules.readKnown.contains(script) ||
          (levels[SkillKey(SkillKind.read, script).id] ?? 0) >=
              SkillLevel.getBy,
    );
  }

  /// Whether a language other than the app's, not being learned, is already
  /// said to be understood or spoken. One only read does not count.
  bool get knowsAnotherLanguage {
    final app = appLanguageCode;
    for (final code in <String>{
      ...settings.languagesWithLevels,
      ...settings.spokenLanguages,
    }) {
      if (code == app || learningCodes.contains(code)) continue;
      final levels = settings.languageLevelsOf(code);
      if (levels == null) {
        if (settings.spokenLanguages.contains(code)) return true;
      } else if (<SkillKind>[
        SkillKind.hear,
        SkillKind.speak,
      ].any((kind) => (levels[SkillKey(kind).id] ?? 0) > SkillLevel.notYet)) {
        return true;
      }
    }
    return false;
  }

  /// Whether two of the last three days [language]'s daily session was opened
  /// ended neither finished nor with their minutes used.
  bool shorterDaysDue(String language) {
    if (settings.dailyMinutesFor(language) <= DailyBudget.minMinutes) {
      return false;
    }
    final today = dateOnly(now());
    final practised = practiceDays(progress.log);
    if (practised.where((day) => day.isBefore(today)).length <
        kShorterDaysPracticeDay - 1) {
      return false;
    }
    final opened = settings.openedDaysOf(language);
    final before = <String>[
      for (final key in opened.keys)
        if (key.compareTo(dayKeyOf(today)) < 0) key,
    ]..sort();
    return shorterDayDue(
      before.reversed.map((key) {
        final day = DateTime.parse(key);
        final minutes = opened[key]!;
        return !settings.isDayFinished(language, day, minutes) &&
            dailySpent(language, on: day).inSeconds < minutes * 60;
      }),
    );
  }

  /// The course "Make the day shorter?" is about on Today now, or null: the
  /// course shown, due, and allowed by the pace. The card stays for the rest of
  /// the day it was first shown, and is never offered again.
  String? shorterDaysOffer({required bool catchingUp}) {
    final code = shownLanguage;
    if (code == null ||
        !learningCodes.contains(code) ||
        catchingUp ||
        promptedThisOpen.value) {
      return null;
    }
    final today = dateOnly(now());
    final intro = settings.intros[IntroId.shorterDays(code)];
    if (intro != null) {
      if (intro.outcome != null ||
          intro.days.length != 1 ||
          intro.days.single != today) {
        return null;
      }
    } else if (!invitationDayReached(settings.intros.filled, today) ||
        !invitationAllowed(
          today: today,
          shownOn: invitationDays(settings.intros),
          practised: practiceDays(progress.log),
        )) {
      return null;
    }
    return shorterDaysDue(code) ? code : null;
  }

  /// Sets [language]'s minutes a day as the learner chose them by hand, after
  /// which "Make the day shorter?" is not offered.
  void changeDailyMinutes(String language, int minutes) {
    final before = settings.dailyMinutesFor(language);
    settings.setDailyMinutes(language, minutes);
    if (settings.dailyMinutesFor(language) != before) {
      endIntro(IntroId.shorterDays(language), IntroOutcome.done);
    }
  }

  /// Keeps [outcome] as what became of the offer [id].
  void endIntro(String id, IntroOutcome outcome) =>
      settings.intros = settings.intros.ended(id, outcome);

  /// The scripts the courses learned still teach that [saved] is read in "I
  /// get by" or better: what "Skip the X letters in Y?" asks about.
  List<LetterSkip> letterSkipsFor(SpokenLanguage saved) {
    final standing = standingOf(saved);
    final scripts = <String>{
      for (final MapEntry(:key, :value) in standing.levels.entries)
        if (key.kind == SkillKind.read && value >= SkillLevel.getBy)
          ?key.script,
    };
    return <LetterSkip>[
      for (final course in learningCodes)
        if (course != saved.code)
          for (final script in scripts)
            if (lessonRulesOf(course).scripts.contains(script) &&
                lessonRulesOf(course).teaches(script) &&
                _hasLetterDecks(course))
              (course: course, script: script),
    ];
  }

  bool _hasLetterDecks(String course) =>
      deckDownloads?.index?.language(course)?.scriptDecks ??
      courseUnits(course).any(isScriptUnit);

  /// Marks Read and Write of [script] as known in [course], so that its letter
  /// cards are no longer asked. The review log is untouched.
  void skipLetters(SpokenLanguage course, String script) {
    final standing = standingOf(course);
    applyStanding(
      course,
      LanguageStanding(
        levels: <SkillKey, int>{
          ...standing.levels,
          for (final key in skillShape(course))
            if (key.script == script) key: SkillLevel.well,
        },
        practised: standing.practised,
        auto: standing.auto,
      ),
    );
  }

  /// The courses with no explaining language chosen by hand that are made in
  /// [language], which is read "I get by" or better, and shown in another.
  List<ExplainOffer> explainOffersFor(String language) {
    if ((readLevelOf(language) ?? ReadLevel.notYet) < ReadLevel.getBy) {
      return const <ExplainOffer>[];
    }
    final offers = <ExplainOffer>[];
    for (final course in learningCodes) {
      if (course == language || settings.courseNative(course) != null) continue;
      if (!madeIn(course).any((o) => o.native.code == language)) continue;
      final from = settings.courseNext(course) ?? settings.courseUse(course);
      if (from == null || from == language) continue;
      offers.add((course: course, from: from, to: language));
    }
    return offers;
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

  /// The id [invitation] is kept by, about [code] for those a course has.
  String? invitationId(Introduction invitation, {String? code}) =>
      switch (invitation) {
        Introduction.level => code == null ? null : IntroId.level(code),
        Introduction.shorterDays =>
          code == null ? null : IntroId.shorterDays(code),
        Introduction.hardCards => IntroId.hardCards,
        Introduction.reading => code == null ? null : IntroId.reading(code),
        Introduction.speaking => IntroId.speaking,
        Introduction.reviewing => IntroId.reviewAsk,
        Introduction.reminder => IntroId.reminder,
        Introduction.languages => IntroId.languages,
        Introduction.widget => IntroId.widget,
        Introduction.backup => IntroId.backup,
      };

  /// Keeps that [invitation], about [code]'s course where it is, was shown
  /// today, so that leaving it unanswered counts.
  void invitationShown(Introduction invitation, {String? code}) {
    final id = invitationId(invitation, code: code);
    if (id == null) return;
    settings.intros = settings.intros.shownOn(id, now());
  }
}
