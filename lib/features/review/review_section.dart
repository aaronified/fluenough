import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/routes.dart';
import '../../core/placement/reviewer_check_rules.dart';
import '../../core/review/review_pairs.dart';
import '../../core/review/reviewer_key.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../decks/path_parts.dart' show joinParts;
import 'daily_questions_page.dart';
import 'flagged_page.dart' show flaggedQueueOf;
import 'how_reviewing_works.dart';
import 'questions_per_day.dart';
import 'review_queue_page.dart';
import 'reviewer_check_page.dart';
import 'reviewer_key_sheet.dart';
import 'review_loader.dart';
import 'review_waiting.dart';
import 'review_words.dart' show hasOrdinaryCards;
import 'review_languages_page.dart';

/// Settings' Reviewing group (docs/plans/deck-browser.md): the "Review
/// decks" switch, which asks once and then shows the rater code the phone
/// made, with Copy; the languages the reviewer reviews, and what waits for
/// review in them; "Reviews to send", the one row for everything waiting to
/// send and the mails already sent (owner, 2026-11-22); the decks the
/// reviewer helped build; and "How reviewing works", which opens by itself
/// the first time reviewing is turned on.
///
/// Turning reviewing off keeps the code and the reviews.
class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, this.heading = true});

  /// Whether the group has its own heading: not on Settings' Reviewing
  /// page, whose title names it.
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // What it shows is kept in the settings, which notify on their own.
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        state.settings,
        state.reviewing.keyringNotifier,
      ]),
      builder: (context, _) => _build(context, state),
    );
  }

  Widget _build(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context)!;
    final reviewing = state.reviewing;
    final code = reviewing.code;
    final on = reviewing.on && code != null;
    final waiting = reviewing.unsent.length;
    final answersWaiting = reviewing.unsentAnswers.length;
    final mailed = reviewing.sentMails.isNotEmpty;
    final flagged = on ? flaggedQueueOf(state).count : 0;
    final reviewed = on ? reviewPairsOf(state) : const <ReviewPair>{};
    final names = l10n.languageNamesByCode(languageNamesOf(state));
    // Read one language at a time, the decks of the languages read so far:
    // the reviewer's screens read a course when they open it (P-C3).
    final toReview = <String>{
      for (final deck in state.decks)
        // A deck of offensive words only is reviewed apart, on purpose.
        if (reviewed.contains(pairOf(deck)) &&
            awaitsReview(state, deck) &&
            hasOrdinaryCards(deck))
          deck.id,
    }.length;
    final helped = <String>[
      if (code != null)
        for (final entry in state.decks)
          if (reviewing.helpedBuild(entry))
            l10n.reviewSettingsHelpedDeck(
              entry.deck.name,
              l10n.languageNameOf(entry.language.code, entry.language.name),
            ),
    ];
    final list = GroupedList.settings(
      header: heading ? l10n.reviewSettingsSection : null,
      children: <Widget>[
        GroupedTile.toggle(
          leading: const Icon(Icons.rate_review_outlined),
          title: l10n.reviewSettingsSwitch,
          subtitleOn: l10n.reviewSettingsSwitchOn,
          subtitleOff: l10n.reviewSettingsSwitchOff,
          value: on,
          onChanged: (value) =>
              value ? _turnOn(context, state) : reviewing.turnOff(),
        ),
        // Signed reviewer keys (ADR-0058, W7): the row is there only once the
        // owner has shipped a public key, and a new reviewer needs no other
        // step than pasting it.
        if (reviewing.keysEnabled)
          GroupedTile(
            leading: const Icon(Icons.vpn_key_outlined),
            title: reviewing.key == null
                ? l10n.reviewKeyRow
                : l10n.reviewKeyTitle,
            subtitle: switch (reviewing.keyCheck) {
              final check? when check.ok => reviewerTierLabel(
                l10n,
                check.key!.tier,
              ),
              final check? when check.status == ReviewerKeyStatus.revoked =>
                l10n.reviewKeyRevoked,
              _ => null,
            },
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showReviewerKey(context),
          ),
        // The reviewer check (ADR-0058, W6): off until the launch gate has
        // passed, then a row for every reviewer.
        if (kReviewerCheckEnabled)
          GroupedTile(
            leading: const Icon(Icons.verified_outlined),
            title: l10n.reviewerCheckRow,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: '/reviewer-check-courses'),
                builder: (_) => const ReviewerCheckCoursesPage(),
              ),
            ),
          ),
        if (on)
          GroupedTile(
            leading: const Icon(Icons.key_outlined),
            title: l10n.reviewSettingsCode,
            subtitle: '$code',
            trailing: IconButton(
              tooltip: l10n.reviewSettingsCopy,
              icon: const Icon(Icons.copy_outlined),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: '$code'));
                if (context.mounted) {
                  showAppSnackBar(context, l10n.reviewSettingsCopied);
                }
              },
            ),
          ),
        if (on) ...<Widget>[
          GroupedTile(
            leading: const Icon(Icons.translate_outlined),
            title: l10n.reviewSettingsLanguages,
            subtitle: reviewed.isEmpty
                ? l10n.reviewSettingsLanguagesNone
                : joinParts(l10n, <String>[
                    for (final p in offeredPairs(state))
                      if (reviewed.contains(p))
                        l10n.reviewPairName(
                          names[p.target] ?? p.target,
                          names[p.native] ?? p.native,
                        ),
                  ]),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showReviewLanguages(context),
          ),
          GroupedTile(
            leading: const Icon(Icons.pending_actions_outlined),
            title: l10n.reviewSettingsWaiting,
            subtitle: l10n.reviewSettingsWaitingDesc(toReview),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => AppNavigator.openWaitingForReview(context),
          ),
          GroupedTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: l10n.reviewQueueRow,
            subtitle: flagged > 0 ? '$flagged' : null,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showReviewQueuePage(context),
          ),
          GroupedTile(
            leading: const Icon(Icons.quiz_outlined),
            title: l10n.reviewQuestionsSettings,
            subtitle: reviewing.questionsPerDay == 0
                ? l10n.reviewQuestionsSettingsOff
                : reviewed.isEmpty
                ? l10n.reviewQuestionsSettingsNoLanguage
                : l10n.reviewQuestionsSettingsLeft(
                    reviewing.questionsLeftToday,
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showDailyQuestions(context),
          ),
          GroupedTile(
            leading: const Icon(Icons.tune_outlined),
            title: l10n.reviewQuestionsPerDayTitle,
            subtitle: l10n.reviewQuestionsPerDayValue(
              reviewing.questionsPerDay,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showQuestionsPerDay(context),
          ),
        ],
        if (waiting > 0 || answersWaiting > 0 || mailed)
          GroupedTile(
            leading: const Icon(Icons.mail_outline),
            title: l10n.reviewSettingsToSend,
            subtitle: waiting == 0 && answersWaiting == 0
                ? null
                : joinParts(l10n, <String>[
                    if (waiting > 0) l10n.reviewToSendDecks(waiting),
                    if (answersWaiting > 0)
                      l10n.reviewToSendAnswers(answersWaiting),
                  ]),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => AppNavigator.openReviewedNotSent(context),
          ),
        if (helped.isNotEmpty)
          GroupedTile(
            leading: const Icon(Icons.favorite_outline),
            title: l10n.reviewSettingsHelped,
            subtitle: helped.join('\n'),
          ),
        GroupedTile(
          leading: const Icon(Icons.info_outline),
          title: l10n.reviewSettingsHow,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showHowReviewingWorks(context),
        ),
      ],
    );
    // One language at a time, what waits and what is flagged is counted over
    // the units read: a reviewer's languages are read while this is shown.
    return on ? ReviewLoader(child: list) : list;
  }

  /// Asks once, then turns reviewing on, and the first time opens "How
  /// reviewing works" by itself.
  static Future<void> _turnOn(BuildContext context, AppState state) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        final muted = Theme.of(context).textTheme.bodyMedium!
            .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
        return AlertDialog(
          title: Text(l10n.reviewTurnOnTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: <Widget>[
                Text(l10n.reviewTurnOnBody, style: muted),
                Text(l10n.reviewTurnOnMany, style: muted),
                Text(l10n.reviewTurnOnPublic, style: muted),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.reviewTurnOn),
            ),
          ],
        );
      },
    );
    if (yes != true) return;
    final first = state.reviewing.turnOn();
    if (first && context.mounted) await showHowReviewingWorks(context);
  }
}
