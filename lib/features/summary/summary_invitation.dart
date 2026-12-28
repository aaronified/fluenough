/// The invitation a summary shows (wiki/Plan-Onboarding.md, sections 6 and
/// 8): find your level, the cards kept missing, the Latin reading, the
/// reviewing question and the test it offers, the daily reminder, the
/// languages known, the home-screen widget or a backup. It takes no focus, and
/// nothing on it goes away on a timer.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/invitations.dart';
import '../../app/language_directory_loader.dart';
import '../../app/reminder_service.dart';
import '../../app/review_ask.dart';
import '../../app/review_tests.dart';
import '../../app/routes.dart';
import '../../core/models/deck.dart' show LanguageInfo;
import '../../core/onboarding/intros.dart';
import '../../core/onboarding/pace.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/script_name.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/whole_words.dart';
import '../languages/language_sheets.dart';
import '../placement/find_level_entry.dart';
import '../review/review_ask.dart';
import '../review/review_course_actions.dart';
import '../review/review_test_flow.dart';
import '../settings/backup_section.dart';
import '../settings/reminders_page.dart' show showReminderRefused;

/// The card of [invitation]. [onClose] takes it off the summary, once it is
/// answered; leaving the summary without answering ends the offer too.
class SummaryInvitationCard extends StatefulWidget {
  const SummaryInvitationCard({
    super.key,
    required this.invitation,
    this.courses = const <ReviewPair>[],
    this.language,
    required this.onClose,
  });

  final Introduction invitation;

  /// The language the session was of, which the level test and the Latin
  /// reading are about.
  final LanguageInfo? language;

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

  /// Whether an answer is being acted on, so that a second tap does nothing.
  bool _asking = false;

  /// What was answered stays as it is while the card is scrolled away.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final code = widget.language?.code;
    return switch (widget.invitation) {
      Introduction.level when code != null => _level(l10n, state, code),
      Introduction.hardCards => _hardCards(l10n, state),
      Introduction.reading when code != null => _reading(l10n, state, code),
      Introduction.reminder => _reminder(l10n),
      Introduction.languages => _languages(l10n, state),
      Introduction.widget => _homeWidget(l10n, state),
      Introduction.backup => _backup(l10n, state),
      Introduction.reviewing => _review(l10n, state),
      _ => const SizedBox.shrink(),
    };
  }

  /// A card of a question with its two answers, [no] turning it down.
  Widget _offer({
    required IconData icon,
    required String title,
    required String body,
    required String yes,
    required VoidCallback onYes,
    required String no,
    required VoidCallback onNo,
  }) => _card(
    icon: icon,
    title: title,
    children: <Widget>[
      Text(body, style: Theme.of(context).textTheme.bodyMedium),
      FilledButton(
        key: const ValueKey<String>('summary-yes'),
        onPressed: _asking ? null : onYes,
        child: Text(yes, textAlign: TextAlign.center),
      ),
      Center(
        child: TextButton(
          key: const ValueKey<String>('summary-no'),
          onPressed: _asking ? null : onNo,
          child: Text(no, textAlign: TextAlign.center),
        ),
      ),
    ],
  );

  /// Turns [id] down for good and closes the card.
  void _refuse(String id) {
    AppScope.read(context).endIntro(id, IntroOutcome.refused);
    widget.onClose();
  }

  Widget _level(AppLocalizations l10n, AppState state, String code) {
    final name = l10n.languageNameOf(
      code,
      state.summaryOf(code)?.info.name ?? code,
    );
    return _offer(
      icon: Icons.bar_chart,
      title: l10n.offerLevelTitle(name),
      body: l10n.offerLevelBody,
      yes: l10n.languagesFindLevel,
      onYes: () => unawaited(_findLevel(state, code, name)),
      no: l10n.todaySkillNotNow,
      // "Not now" leaves it to Today's card of tests.
      onNo: widget.onClose,
    );
  }

  Future<void> _findLevel(AppState state, String code, String name) async {
    setState(() => _asking = true);
    await openFindLevel(context, state: state, code: code, name: name);
    if (mounted) widget.onClose();
  }

  Widget _hardCards(AppLocalizations l10n, AppState state) => _offer(
    icon: Icons.local_fire_department_outlined,
    title: l10n.hardCardsTitle(state.leechedCards),
    body: l10n.hardCardsBody,
    yes: l10n.hardCardsSee,
    onYes: () {
      state.endIntro(IntroId.hardCards, IntroOutcome.done);
      unawaited(AppNavigator.openLeeches(context));
      widget.onClose();
    },
    no: l10n.todaySkillNotNow,
    onNo: () => _refuse(IntroId.hardCards),
  );

  Widget _reading(AppLocalizations l10n, AppState state, String code) => _offer(
    icon: Icons.visibility_outlined,
    title: l10n.readingHideTitle(
      l10n.scriptNameOr(
        state.primaryScript(code),
        widget.language?.name ?? code,
      ),
    ),
    body: l10n.readingHideBody,
    yes: l10n.readingHideYes,
    onYes: () {
      state.settings.showRomanisation = false;
      state.endIntro(IntroId.reading(code), IntroOutcome.done);
      widget.onClose();
    },
    no: l10n.offerKeepThem,
    onNo: () => _refuse(IntroId.reading(code)),
  );

  Widget _languages(AppLocalizations l10n, AppState state) => _offer(
    icon: Icons.translate,
    title: l10n.knowOtherTitle,
    body: l10n.knowOtherBody,
    yes: l10n.knownAdd,
    onYes: () => unawaited(_addKnown(state)),
    no: l10n.knowOtherNone,
    onNo: () => _refuse(IntroId.languages),
  );

  /// Opens "Add a language you know"; picking one opens its page, which asks
  /// what that language allows.
  Future<void> _addKnown(AppState state) async {
    setState(() => _asking = true);
    final all = await loadLanguageDirectory(
      DefaultAssetBundle.of(context),
      state,
    );
    if (!mounted) return;
    await showAddKnownSheet(context, all);
    if (mounted) widget.onClose();
  }

  Widget _homeWidget(AppLocalizations l10n, AppState state) => _offer(
    icon: Icons.widgets_outlined,
    title: l10n.widgetOfferTitle,
    body: l10n.widgetOfferBody,
    yes: l10n.widgetOfferAdd,
    onYes: () {
      state.endIntro(IntroId.widget, IntroOutcome.done);
      unawaited(state.homeWidget.add());
      widget.onClose();
    },
    no: l10n.todaySkillNotNow,
    onNo: () => _refuse(IntroId.widget),
  );

  Widget _backup(AppLocalizations l10n, AppState state) => _offer(
    icon: Icons.save_outlined,
    title: l10n.backupOfferTitle,
    body: l10n.backupOfferBody,
    yes: l10n.backupOfferYes,
    onYes: () => unawaited(_backUp(state)),
    no: l10n.todaySkillNotNow,
    onNo: () => _refuse(IntroId.backup),
  );

  /// Back up now: a saved file marks the offer done; one not saved leaves the
  /// card's offer shown, which ends it.
  Future<void> _backUp(AppState state) async {
    setState(() => _asking = true);
    await BackupSection.backUpNow(context, state);
    if (mounted) widget.onClose();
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
