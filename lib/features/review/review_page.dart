import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_catalog.dart';
import '../../app/routes.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/private/private_ids.dart' show languageOfId;
import '../../core/review/deck_review.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/bottom_actions.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/target_text.dart';
import '../decks/checked_by_line.dart';
import '../decks/path_model.dart';
import 'how_reviewing_works.dart' show FirstReviewGuide;
import 'proposal_card.dart';
import 'review_loader.dart';
import 'review_sheets.dart';
import 'review_waiting.dart';
import 'review_words.dart';
import '../../ui/card_text_scale.dart';

/// Reviewing a unit (the owner's design, "Review a unit"): the rater code
/// and how far the review has got at the top; each card with "Suggest a
/// change" and Right, or Check while not yet marked, or Suggested; tapping
/// a card opens it whole. Sign off once every card is checked; Send review
/// opens the send sheet, which sends every deck waiting, in one mail.
///
/// Offensive words never show here, adult content on or off: they are
/// reviewed apart, in their language's Offensive words review, and only on
/// purpose (docs/plans/deck-browser.md, owner, 2026-10-10). The screen says
/// how many it leaves out, and they do not count as left to check. A deck
/// of offensive words only is signed off there, not here. Nor is a rude
/// word named here through a word like it: such a word shows the warning
/// a learner sees, and its pair is checked in the Offensive words review.
class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key, required this.deckId, this.plan});

  /// A deck in the unit, by id: the unit is the one holding it.
  final String deckId;

  /// The course's plan, for tests and the gallery, as [UnitPage] takes it.
  final CoursePlan? plan;

  /// One language at a time, the unit of the deck's language is read as the
  /// screen opens (ADR-0062): the screen draws a spinner until it is there.
  @override
  Widget build(BuildContext context) => FirstReviewGuide(
    child: ReviewLoader(
      languages: (_) => <String>{languageOfId(deckId)},
      child: Builder(builder: _screen),
    ),
  );

  Widget _screen(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final unit = unitOfDeck(state, deckId, plan: plan);
    if (unit == null) {
      return Scaffold(
        appBar: AppBar(),
        body: state.isLanguageReading(languageOfId(deckId))
            ? Center(
                child: CircularProgressIndicator(
                  semanticsLabel: l10n.commonLoadingDecks,
                ),
              )
            : EmptyState(icon: Icons.style_outlined, title: l10n.deckNotFound),
      );
    }
    return ListenableBuilder(
      listenable: state.settings,
      builder: (context, _) =>
          _build(context, state, unitTitle(state, unit.decks), unit.decks),
    );
  }

  Widget _build(
    BuildContext context,
    AppState state,
    String title,
    List<DeckEntry> decks,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reviewing = state.reviewing;
    final code = reviewing.code;
    var total = 0;
    var done = 0;
    var apart = 0;
    for (final deck in decks) {
      for (final card in deck.cards) {
        if (isRudeIn(deck, card)) {
          apart++;
          continue;
        }
        total++;
        if (cardChecked(state, deck, card)) done++;
      }
    }
    final left = total - done;
    // The decks this review signs off: a deck of offensive words only is
    // signed off in the Offensive words review.
    final ordinary = <DeckEntry>[
      for (final deck in decks)
        if (hasOrdinaryCards(deck)) deck,
    ];
    final signed = ordinary.every(
      (d) => reviewing.reviews.of(d.id)?.signedOff != null,
    );
    final waiting = reviewing.unsent.length;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        titleSpacing: 0,
        // Room for a unit's name on two lines and the code, at any text size.
        toolbarHeight: MediaQuery.textScalerOf(context).scale(68) + 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.reviewPageTitle(title),
              style: theme.textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (code != null)
              Text(
                '$code',
                style: theme.textTheme.bodySmall!.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: <Widget>[
          Semantics(
            label: l10n.reviewPageProgressLabel(done, total),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
              child: Text(
                l10n.reviewPageProgress(done, total),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                borderRadius: BorderRadius.circular(AppRadii.mark),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          16,
          12,
          16,
          24,
        ).clearingSystemBar(context),
        children: <Widget>[
          ReviewInfo(text: l10n.reviewPageInfo, icon: Icons.info_outline),
          if (apart > 0) ...<Widget>[
            const SizedBox(height: 8),
            ReviewInfo(
              text: l10n.reviewOffensiveApart(apart),
              icon: Icons.visibility_off_outlined,
            ),
          ],
          for (final deck in decks)
            ..._deck(context, state, deck, single: decks.length == 1),
        ],
      ),
      bottomNavigationBar: ReviewFoot(
        left: left,
        signed: signed,
        waiting: waiting,
        showSignOff: ordinary.isNotEmpty,
        onSignOff: left == 0 && !signed
            ? () {
                for (final deck in ordinary) {
                  reviewing.signOff(deck);
                }
                showAppSnackBar(context, l10n.reviewSignedOffDone);
              }
            : null,
        onSend: hasReviewsToSend(state)
            ? () => AppNavigator.openReviewedNotSent(context)
            : null,
      ),
    );
  }

  /// A deck's heading, its tally, and its cards.
  List<Widget> _deck(
    BuildContext context,
    AppState state,
    DeckEntry deck, {
    required bool single,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cards = <Card>[
      for (final card in deck.cards)
        if (!isRudeIn(deck, card)) card,
    ];
    if (cards.isEmpty) return const <Widget>[];
    final reviews = state.reviewing.reviews.of(deck.id);
    final right = reviews?.cards.values.where((c) => c.right).length ?? 0;
    final suggested =
        reviews?.cards.values.where((c) => c.suggestions.isNotEmpty).length ??
        0;
    return <Widget>[
      const SizedBox(height: 20),
      Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(deck.deck.name, style: theme.textTheme.titleMedium),
            ),
            Text(
              l10n.reviewSectionCards(cards.length),
              style: theme.textTheme.labelMedium,
            ),
            Text(
              l10n.reviewSectionTally(right, suggested),
              style: theme.textTheme.labelMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      GroupedList(
        children: <Widget>[
          for (final card in cards)
            _ReviewRow(
              deck: deck,
              card: card,
              review: state.reviewing.reviewOf(deck, card),
              onOpen: () => _open(context, deck, card),
              onSuggest: () => _suggest(context, state, deck, card),
            ),
        ],
      ),
    ];
  }

  /// Opens [card], then whatever its sheet asked for.
  Future<void> _open(BuildContext context, DeckEntry deck, Card card) async {
    final action = await showReviewCard(context, deck: deck, card: card);
    if (!context.mounted || action == null) return;
    switch (action) {
      case ReviewCardAction.suggest:
        await showSuggestSheet(context, deck: deck, card: card);
      case ReviewCardAction.rate:
        final suggest = await showRateSheet(context, deck: deck, card: card);
        if (suggest == true && context.mounted) {
          await showSuggestSheet(context, deck: deck, card: card);
        }
      case ReviewCardAction.checkAlike:
        // Offered only in the Offensive words review, which names the
        // rude word: never from here.
        break;
    }
  }

  Future<void> _suggest(
    BuildContext context,
    AppState state,
    DeckEntry deck,
    Card card,
  ) => showSuggestSheet(context, deck: deck, card: card);
}

/// A tinted line with an icon: what reviewing asks, or what is hidden.
class ReviewInfo extends StatelessWidget {
  const ReviewInfo({super.key, required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card in review: the word, its reading and meaning, which open it;
/// the pencil, "Suggest a change"; and Right, Check or Suggested.
class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.deck,
    required this.card,
    required this.review,
    required this.onOpen,
    required this.onSuggest,
  });

  final DeckEntry deck;
  final Card card;
  final CardReview? review;
  final VoidCallback onOpen;
  final VoidCallback onSuggest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.read(context);
    final reading = card.reading;
    final review = this.review;
    final LanguageInfo language = deck.language;
    // The label inside each button, so that the button keeps its own tap
    // for screen readers. It starts with the button's word, for voice
    // control, and names the card, as a list of rows reads alike.
    Widget said(String text, String label) =>
        Semantics(label: label, excludeSemantics: true, child: Text(text));
    final meaning = card.native;
    // At large text the word beside the icon took half the row, and the
    // controls fell into ragged columns: the mark is the icon alone, its
    // word kept as tooltip and spoken label.
    final large = isLargeText(context);
    Widget markButton({
      required IconData icon,
      required String word,
      required String label,
      required VoidCallback onPressed,
      required bool tonal,
      ButtonStyle? style,
    }) {
      if (large) {
        final button = tonal
            ? IconButton.filledTonal(
                tooltip: word,
                onPressed: onPressed,
                style: style,
                icon: Icon(icon, size: 20, semanticLabel: label),
              )
            : IconButton.filled(
                tooltip: word,
                onPressed: onPressed,
                style: style,
                icon: Icon(icon, size: 20, semanticLabel: label),
              );
        return button;
      }
      final iconWidget = Icon(icon, size: 18);
      return tonal
          ? FilledButton.tonalIcon(
              style: style,
              onPressed: onPressed,
              icon: iconWidget,
              label: said(word, label),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: iconWidget,
              label: said(word, label),
            );
    }

    final Widget mark = switch (review) {
      CardReview(suggestions: [_, ...]) => markButton(
        icon: Icons.edit_outlined,
        word: l10n.reviewSuggested,
        label: l10n.reviewSuggestedFor(meaning),
        onPressed: onSuggest,
        tonal: true,
      ),
      // A part of the card is flagged: the card opens, where "Looks right"
      // takes the flag back.
      CardReview(flagged: true) => markButton(
        icon: Icons.flag_outlined,
        word: l10n.reviewFlaggedPillFlagged,
        label: l10n.reviewFlaggedFor(meaning),
        onPressed: onOpen,
        tonal: true,
      ),
      CardReview(right: true) => markButton(
        icon: Icons.check,
        word: l10n.reviewRight,
        label: l10n.reviewRightFor(meaning),
        onPressed: () => state.reviewing.markRight(deck, card, right: false),
        tonal: false,
      ),
      _ => markButton(
        icon: Icons.check,
        word: l10n.reviewCheck,
        label: l10n.reviewCheckFor(meaning),
        onPressed: () => state.reviewing.markRight(deck, card),
        tonal: true,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHighest,
          foregroundColor: scheme.onSurface,
        ),
      ),
    };
    final here = state.decksOf(deck.language.code);
    final proposals = waitingProposals(here, deck, card).length;
    final checked = checkedByOf(here, card, deck: deck).length;
    final extra = <String>[
      if (checked > 0) l10n.cardCheckedBy(checked),
      if (proposals > 0) l10n.reviewProposalsWaiting(proposals),
      if (review?.alike case final a?)
        a.real ? l10n.reviewAlikeConfirmed : l10n.reviewAlikeRejected,
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              hint: l10n.unitOpenWord,
              child: MergeSemantics(
                child: InkWell(
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        10,
                        6,
                        8,
                        6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          TargetText(
                            card.target,
                            language: language,
                            fontSize: 20,
                            textAlign: TextAlign.start,
                            card: card,
                          ),
                          if (reading != null)
                            Text(
                              reading,
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          Text(card.native, style: theme.textTheme.bodyMedium),
                          for (final line in extra)
                            Text(
                              line,
                              style: theme.textTheme.labelSmall!.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            label: l10n.reviewSuggestOn(card.native),
            button: true,
            excludeSemantics: true,
            onTap: onSuggest,
            child: IconButton.outlined(
              tooltip: l10n.hintEdit,
              onPressed: onSuggest,
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ),
          const SizedBox(width: 8),
          mark,
        ],
      ),
    );
  }
}

/// The foot: how many decks wait to send, then Sign off and Send review.
/// Without [showSignOff], Send review alone: nothing on the screen is
/// signed off from it.
class ReviewFoot extends StatelessWidget {
  const ReviewFoot({
    super.key,
    required this.left,
    required this.signed,
    required this.waiting,
    required this.onSignOff,
    required this.onSend,
    this.showSignOff = true,
  });

  final int left;
  final bool signed;
  final int waiting;
  final VoidCallback? onSignOff;

  /// Opens Reviews to send; null while nothing waits there.
  final VoidCallback? onSend;
  final bool showSignOff;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final signOff = OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, AppSizes.primaryButton),
      ),
      onPressed: onSignOff,
      child: Text(
        signed
            ? l10n.reviewSignedOff
            : left == 0
            ? l10n.reviewSignOffReady
            : l10n.reviewSignOff(left),
        textAlign: TextAlign.center,
      ),
    );
    final send = FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, AppSizes.primaryButton),
      ),
      onPressed: onSend,
      icon: const Icon(Icons.send_outlined, size: 20),
      label: Text(l10n.reviewSend, textAlign: TextAlign.center),
    );
    final stacked = isLargeText(context);
    return BottomActions(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          if (waiting > 0)
            Text(
              l10n.reviewDecksWaiting(waiting),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          if (!showSignOff)
            send
          else if (stacked) ...<Widget>[signOff, send] else
            Row(
              spacing: 12,
              children: <Widget>[
                Expanded(child: signOff),
                Expanded(child: send),
              ],
            ),
        ],
      ),
    );
  }
}
