/// The invitation a summary shows (wiki/Plan-Onboarding.md, sections 6 and
/// 8): the reviewing question and the test it offers, or the daily reminder.
/// It takes no focus, and nothing on it goes away on a timer.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/reminder_service.dart';
import '../../app/review_ask.dart';
import '../../app/review_tests.dart';
import '../../core/onboarding/pace.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/whole_words.dart';
import '../review/review_ask.dart';
import '../review/review_course_actions.dart';
import '../review/review_test_flow.dart';
import '../settings/reminders_page.dart' show showReminderRefused;

/// The card of [invitation], the reviewing question or the daily reminder.
/// [onClose] takes it off the summary, once it is answered.
class SummaryInvitationCard extends StatefulWidget {
  const SummaryInvitationCard({
    super.key,
    required this.invitation,
    this.courses = const <ReviewPair>[],
    required this.onClose,
  });

  final Introduction invitation;

  /// The courses the reviewing question is about.
  final List<ReviewPair> courses;

  final VoidCallback onClose;

  @override
  State<SummaryInvitationCard> createState() => _SummaryInvitationCardState();
}

/// What the reviewing question's card holds: the question, then after "Yes"
/// the test it offers, or that reviewing is on where there is none.
enum _Step { ask, test, on }

class _SummaryInvitationCardState extends State<SummaryInvitationCard>
    with AutomaticKeepAliveClientMixin {
  _Step _step = _Step.ask;

  /// The course whose test "Yes" offers.
  ReviewPair? _test;

  /// Whether the phone is being asked to allow the reminder.
  bool _asking = false;

  /// What was answered stays as it is while the card is scrolled away.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return widget.invitation == Introduction.reminder
        ? _reminder(l10n)
        : _review(l10n, state);
  }

  Widget _card({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) => HeaderCard(
    key: const ValueKey<String>('summary-invitation'),
    badge: CardBadge(icon: icon),
    title: WholeWords(child: Text(title)),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    ),
  );

  Widget _reminder(AppLocalizations l10n) => _card(
    icon: Icons.notifications_outlined,
    title: l10n.settingsReminder,
    children: <Widget>[
      Text(
        l10n.settingsRemindersAbout,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      FilledButton(
        key: const ValueKey<String>('summary-remind'),
        onPressed: _asking ? null : () => unawaited(_remind()),
        child: Text(l10n.reminderRemindMe, textAlign: TextAlign.center),
      ),
      Center(
        child: TextButton(
          onPressed: _asking ? null : widget.onClose,
          child: Text(l10n.todaySkillNotNow),
        ),
      ),
    ],
  );

  Widget _review(AppLocalizations l10n, AppState state) {
    final course = questionCourse(widget.courses);
    if (course == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    Widget answers(List<Widget> buttons) => OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: 8,
      overflowSpacing: 4,
      children: buttons,
    );
    return switch (_step) {
      _Step.ask => _card(
        icon: Icons.rate_review_outlined,
        title: l10n.reviewAskTitle,
        children: <Widget>[
          Text(
            reviewAskBodyOf(l10n, state, course),
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            reviewAskNoteOf(l10n, state, widget.courses),
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          answers(<Widget>[
            TextButton(
              onPressed: () => _answer(course, false),
              child: Text(l10n.reviewQuestionNo),
            ),
            FilledButton(
              onPressed: () => _answer(course, true),
              child: Text(l10n.reviewQuestionYes),
            ),
          ]),
        ],
      ),
      _Step.test => _card(
        icon: Icons.rate_review_outlined,
        title: l10n.reviewTestOfferTitle,
        children: <Widget>[
          ReviewTestWords(state: state, course: _test!),
          answers(<Widget>[
            TextButton(
              onPressed: widget.onClose,
              child: Text(l10n.webInstallLater),
            ),
            FilledButton(
              onPressed: () {
                // Asked for before the card goes, while there is a screen to
                // show the test over.
                unawaited(takeReviewTest(context, state, _test!));
                widget.onClose();
              },
              child: Text(l10n.reviewTestTake, textAlign: TextAlign.center),
            ),
          ]),
        ],
      ),
      _Step.on => _card(
        icon: Icons.rate_review_outlined,
        title: l10n.reviewAskOnTitle(l10n.reviewSettingsSwitch),
        children: <Widget>[
          Text(
            l10n.reviewAskOnWhere(l10n.navSettings, l10n.navDecks),
            style: theme.textTheme.bodyMedium,
          ),
          answers(<Widget>[
            FilledButton(
              onPressed: widget.onClose,
              child: Text(l10n.commonGotIt),
            ),
          ]),
        ],
      ),
    };
  }

  void _answer(ReviewPair course, bool yes) {
    final state = AppScope.read(context);
    state.answerReviewAsk(yes);
    if (!yes) return widget.onClose();
    final test = state.reviewTestOffer(inQuestion: course);
    if (test == null) state.reviewing.turnOn();
    setState(() {
      _test = test;
      _step = test == null ? _Step.on : _Step.test;
    });
    final l10n = AppLocalizations.of(context)!;
    // A screen reader is told what the card turned into.
    SemanticsService.sendAnnouncement(
      View.of(context),
      test == null
          ? l10n.reviewAskOnTitle(l10n.reviewSettingsSwitch)
          : l10n.reviewTestOfferTitle,
      Directionality.of(context),
    );
  }

  /// Turns the reminder on, at the time it has, after the phone allows
  /// notifications; where it does not, says how to allow them.
  Future<void> _remind() async {
    final reminders = AppScope.read(context).reminders;
    setState(() => _asking = true);
    final setup = await reminders.setOn(true);
    if (!mounted) return;
    if (setup == ReminderSetup.refused) {
      await showReminderRefused(context, reminders);
    }
    if (mounted) widget.onClose();
  }
}
