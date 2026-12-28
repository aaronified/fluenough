import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';

import '../../app/app_scope.dart';
import '../../app/invitations.dart';
import '../../app/memory_progress.dart';
import '../../app/review_ask.dart';
import '../../app/routes.dart';
import '../../app/session.dart';
import '../../app/shell_tab.dart';
import '../../app/unlocks.dart';
import '../../core/models/deck.dart';
import '../../core/onboarding/pace.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/skill_visuals.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/bottom_actions.dart';
import '../../ui/widgets/expressive_shape.dart';
import '../../ui/widgets/mode_pill.dart';
import '../../ui/widgets/stat_tile.dart';
import '../achievements/achievement_announcement.dart';
import '../today/today_numbers.dart';
import 'summary_invitation.dart';

/// The end of a session: a pill per skill with its right answers, the streak, what is due tomorrow.
///
/// Design screen `summary`. The numbers come from [result] and from the
/// progress store, never from the design's sample (whose streak, 13, did not
/// match Today's 12). Done returns to Today; the language's lesson, today's
/// or another, is offered once no other language waits (ADR-0024).
///
/// After one language's part of Today, it is the break between languages:
/// that language is done for today, and each other language with something
/// left is offered next, one at a time; starting one switches the language
/// bar to it (#528).
class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key, required this.result});

  /// The finished session, from the drill.
  final SessionResult result;

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  /// The one invitation this summary shows, decided as it opens, or null
  /// (wiki/Plan-Onboarding.md, section 8).
  Introduction? _invitation;

  /// The courses the reviewing question is about, read before the offer that
  /// shows them is recorded.
  List<ReviewPair> _courses = const <ReviewPair>[];

  /// The language the session was of, which the card may be about.
  LanguageInfo? _finished;

  @override
  void initState() {
    super.initState();
    final result = widget.result;
    if (result.total == 0) return;
    final state = AppScope.read(context);
    final finished = state.languages
        .where((language) => language.code == result.language)
        .firstOrNull;
    if (finished == null) return;
    final invitation = state.summaryInvitation(
      finished,
      lesson: result.lesson || result.dayDone,
    );
    if (invitation == null) return;
    _invitation = invitation;
    _finished = finished;
    if (invitation == Introduction.reviewing) {
      _courses = state.reviewAskCourses();
    }
    // It is on the summary, wherever it stands on it: leaving without an
    // answer counts as the offer.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) state.invitationShown(invitation, code: finished.code);
    });
  }

  void _done() => AppNavigator.backToShell(context, tab: ShellTab.today);

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = state.now();
    // A day's session that ended with no answer of its own is not a blank
    // screen: the summary is the end screen, and shows the day so far
    // (#1009), with Keep going.
    final shown = result.total == 0 && result.language != null
        ? state.dailyResult(result.language!)
        : result;
    final empty = shown.total == 0;
    final finished = <LanguageInfo>[
      for (final language in state.languages)
        if (language.code == result.language) language,
    ].firstOrNull;
    final next = finished == null
        ? const <LanguageInfo>[]
        : state.nextTodayLanguages(finished.code);
    // A lesson in the language just finished (ADR-0024), once no other
    // language is waiting for its reviews: today's, or another.
    final lesson = finished == null || next.isNotEmpty
        ? null
        : DrillRequest.lesson(language: finished.code);
    final offersLesson = lesson != null && state.lessonFor(lesson).isNotEmpty;
    final unlocked = result.total == 0 || finished == null
        ? null
        : state.unlockedSince(finished.code, result.startedAt);
    // Keep going is always on the summary of a language's day (mockup
    // today-minutes: "Keep going always present"), and the day's total
    // includes its time.
    final plan = finished == null ? null : state.dailyPlanFor(finished);
    final total = plan?.totalMinutes ?? 0;
    // Keep going is offered while it has something to serve; else the summary
    // says so (#1010).
    // After a sheet, a lesson or practice the day may not be done yet: then
    // it goes on with the day's own session.
    final dayDone = plan?.done ?? false;
    final keepGoingWork =
        finished != null &&
        ((plan!.hasLessons && !dayDone) ||
            state.keepGoingHasWork(finished.code));

    // "All caught up" only when Today's tiles say so too (#2413).
    final caughtUp =
        finished != null &&
        !keepGoingWork &&
        !TodayNumbers.of(state, onScreen: false).anyWaiting;

    return _Reward(
      earned: !empty,
      child: Scaffold(
        // Always in reach, whatever the badges and buttons above it need
        // (#2488).
        // With a card to answer, Done is the quieter button.
        bottomNavigationBar: BottomActions(
          child: _invitation == null
              ? FilledButton(
                  style: AppButtonStyles.closing(context),
                  onPressed: _done,
                  child: Text(l10n.commonDone),
                )
              : OutlinedButton(
                  style: AppButtonStyles.closing(context),
                  onPressed: _done,
                  child: Text(l10n.commonDone),
                ),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 56, 16, 0),
                sliver: SliverList.list(
                  children: <Widget>[
                    const _Tick(),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        _heading(l10n, result, finished),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (empty && finished == null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        l10n.summaryEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (!empty) ...<Widget>[
                      const SizedBox(height: 24),
                      _BySkill(result: shown),
                    ],
                    if (total > 0) ...<Widget>[
                      const SizedBox(height: 24),
                      Text(
                        l10n.todayDailyTotal(total),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                    if (!empty || finished != null) ...<Widget>[
                      const SizedBox(height: 24),
                      _Streak(streak: state.progress.streakAt(now)),
                    ],
                    if (unlocked != null) ...<Widget>[
                      const SizedBox(height: 24),
                      _Unlocked(unlocked: unlocked),
                    ],
                    if (finished != null && result.total > 0)
                      AchievementAnnouncement(
                        language: finished.code,
                        since: result.startedAt,
                      ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.summaryNextDue(state.dueTomorrow()),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (_invitation case final invitation?) ...<Widget>[
                      const SizedBox(height: 24),
                      SummaryInvitationCard(
                        invitation: invitation,
                        courses: _courses,
                        language: _finished,
                        onClose: () => setState(() => _invitation = null),
                      ),
                    ],
                  ],
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: <Widget>[
                      if (next.isNotEmpty) ...<Widget>[
                        Text(
                          l10n.summaryNextLanguage,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        for (final language in next)
                          FilledButton.tonal(
                            style: AppButtonStyles.secondary(context),
                            onPressed: () {
                              // The bar follows: Today, Decks and Progress
                              // show the language started (#528).
                              state.showLanguage(language.code);
                              AppNavigator.nextDrill(
                                context,
                                DrillRequest.today(language: language.code),
                              );
                            },
                            child: Text(
                              l10n.summaryStartLanguage(
                                l10n.languageNameOf(
                                  language.code,
                                  language.name,
                                ),
                                state
                                    .buildSession(
                                      DrillRequest.today(
                                        language: language.code,
                                      ),
                                    )
                                    .length,
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                      if (finished != null && !keepGoingWork)
                        Text(
                          caughtUp
                              ? l10n.summaryAllCaughtUp
                              : l10n.summaryEnoughToday,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      if (finished != null && keepGoingWork)
                        FilledButton.tonal(
                          style: AppButtonStyles.secondary(context),
                          onPressed: () => AppNavigator.startDrill(
                            context,
                            DrillRequest.daily(
                              language: finished.code,
                              keepGoing: dayDone,
                            ),
                          ),
                          child: Text(l10n.summaryKeepGoing),
                        ),
                      if (offersLesson)
                        FilledButton.tonal(
                          style: AppButtonStyles.secondary(context),
                          onPressed: () =>
                              AppNavigator.startDrill(context, lesson),
                          child: Text(
                            state.lessonDoneToday(lesson.language!)
                                ? l10n.summaryAnotherLesson
                                : l10n.summaryLesson,
                          ),
                        ),
                    ],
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

/// What the session finished (#2405): the language's day only when the day's
/// own session ran to its end, else the situation, culture item or topic by
/// its name, the lesson, or just the session.
String _heading(
  AppLocalizations l10n,
  SessionResult result,
  LanguageInfo? language,
) {
  if (result.dayDone && language != null) {
    return l10n.summaryLanguageDone(
      l10n.languageNameOf(language.code, language.name),
    );
  }
  if (result.title case final title?) return l10n.summaryItemDone(title);
  return result.lesson ? l10n.summaryLessonDone : l10n.summaryTitle;
}

/// Plays the one reward the app has, `success`, once, as the summary of a
/// finished session first shows (Plan-Haptics, principle 5).
class _Reward extends StatefulWidget {
  const _Reward({required this.earned, required this.child});

  /// False for a summary of nothing answered.
  final bool earned;
  final Widget child;

  @override
  State<_Reward> createState() => _RewardState();
}

class _RewardState extends State<_Reward> {
  @override
  void initState() {
    super.initState();
    if (!widget.earned) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).haptics.success();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Unlocked in this lesson": how many words and rules became known and how
/// many sentences opened (#418, owner, 2026-10-23: "the lesson end shows
/// counts"), each line only where there is something.
class _Unlocked extends StatelessWidget {
  const _Unlocked({required this.unlocked});

  final ({int words, int rules, int sentences}) unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      decoration: AppCards.decoration(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.summaryUnlockedTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (unlocked.words > 0)
            Text(l10n.summaryUnlockedWords(unlocked.words)),
          if (unlocked.rules > 0)
            Text(l10n.summaryUnlockedRules(unlocked.rules)),
          if (unlocked.sentences > 0)
            Text(l10n.summaryUnlockedSentences(unlocked.sentences)),
        ],
      ),
    );
  }
}

/// The design's tick in a sunny shape, in `tertiaryContainer`. Decorative:
/// the title says the same.
class _Tick extends StatelessWidget {
  const _Tick();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: ShapeDecoration(
            color: scheme.tertiaryContainer,
            shape: const ExpressiveShapeBorder(ExpressiveShape.sunny),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 52,
            color: scheme.onTertiaryContainer,
          ),
        ),
      ),
    );
  }
}

/// The streak, in one tile.
class _Streak extends StatelessWidget {
  const _Streak({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return StatTile(
      value: count.format(streak),
      label: l10n.summaryStreak(streak),
      variant: StatTileVariant.summary,
    );
  }
}

/// How each skill did (#486): one pill per skill that had answers, in the
/// skill's own icon and colour, with "3 right of 4" beside it, centred. Only
/// graded answers are counted; a taught card is not one. The pill and its
/// text wrap onto two lines at large text rather than overflow.
class _BySkill extends StatelessWidget {
  const _BySkill({required this.result});

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      spacing: 12,
      children: <Widget>[
        for (final score in result.bySkill)
          Semantics(
            container: true,
            label: l10n.summaryScoreSemantics(
              score.skill.label(l10n),
              score.correct,
              score.total,
            ),
            child: ExcludeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: <Widget>[
                  ModePill(skill: score.skill),
                  Text(
                    l10n.summaryScore(score.correct, score.total),
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
