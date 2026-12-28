/// Today's card for the review tests waiting (wiki/Plan-Onboarding.md,
/// section 7).
library;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/app_state.dart';
import '../../app/review_tests.dart';
import '../../core/models/deck.dart' show LanguageInfo;
import '../../core/onboarding/intros.dart';
import '../../core/onboarding/pace.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/deck_tile.dart' show DeckGlyph;
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/download_text.dart';
import '../review/review_course_actions.dart' show reviewLanguageName;
import '../review/review_test_flow.dart';
import '../review/review_waiting.dart' show courseDownloadSize, courseOnPhone;

/// The most rows the card shows before "Show all".
const int _kRows = 3;

/// One card holds every review test waiting: one test with its button, or a
/// row a language. Its cross reads as "Not now" and turns it into where to
/// find the tests, until "Got it" or leaving Today. It comes back a week
/// later, at most twice ([reviewCardShows]). It is a reminder, not an
/// invitation: it needs no gap, but none is shown to a learner catching up,
/// on the first day back, or in an open with What's New, the deck update
/// question or the font check. The web install hint comes before it.
class TodayTestsCard extends StatefulWidget {
  const TodayTestsCard({
    super.key,
    required this.state,
    required this.catchingUp,
  });

  final AppState state;

  /// Whether Today says a course is catching up.
  final bool catchingUp;

  @override
  State<TodayTestsCard> createState() => _TodayTestsCardState();
}

class _TodayTestsCardState extends State<TodayTestsCard> {
  /// The languages of the tests just put off, while the card says where they
  /// are. Null otherwise.
  List<String>? _putOff;

  /// Whether the card will show them again.
  bool _comesBack = false;

  bool _all = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Leaving Today clears it, as "Got it" does.
    if (!TickerMode.valuesOf(context).enabled) _putOff = null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        state.webInstall,
        state.deckDownloads,
        state.promptedThisOpen,
      ]),
      builder: (context, _) => _card(context),
    );
  }

  Widget _card(BuildContext context) {
    final state = widget.state;
    // Today holds one card that can be dismissed, and the install hint is
    // first.
    if (state.webInstall.hintVisible) return const SizedBox.shrink();
    final Widget card;
    if (_putOff case final names?) {
      card = _where(context, names);
    } else {
      final waiting = state.reviewTestsWaitingNow();
      if (waiting.isEmpty || !_due()) return const SizedBox.shrink();
      card = _tests(context, waiting);
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: card,
    );
  }

  bool _due() {
    final state = widget.state;
    final today = state.now();
    final dismissed = state.settings.intros[IntroId.reviewCard]?.days;
    return reviewCardShows(dismissed ?? const <DateTime>[], today) &&
        invitationAllowed(
          today: today,
          shownOn: const <DateTime>[],
          practised: practiceDays(state.progress.log),
          catchingUp: widget.catchingUp,
          busyOpen: state.promptedThisOpen.value,
        );
  }

  Widget _tests(BuildContext context, List<ReviewPair> waiting) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    final one = waiting.length == 1 ? waiting.single : null;
    return HeaderCard(
      key: const ValueKey<String>('today-tests'),
      badge: CardBadge(
        icon: one == null
            ? Icons.assessment_outlined
            : Icons.rate_review_outlined,
      ),
      title: WholeWords(
        child: Text(
          one == null
              ? l10n.reviewTestsShortMany
              : l10n.reviewTestShort(
                  reviewLanguageName(l10n, state, one.target),
                ),
        ),
      ),
      trailing: IconButton(
        key: const ValueKey<String>('today-tests-not-now'),
        tooltip: l10n.todaySkillNotNow,
        color: theme.colorScheme.onSecondaryContainer,
        onPressed: () => _notNow(waiting),
        icon: const Icon(Icons.close),
      ),
      child: one == null ? _rows(context, waiting) : _one(context, one),
    );
  }

  Widget _one(BuildContext context, ReviewPair course) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    return Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          Text(
            courseOnPhone(state, course)
                ? l10n.reviewTestCardBody
                : l10n.reviewTestCardBodySize(
                    formatSize(l10n, courseDownloadSize(state, course)),
                  ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          FilledButton(
            key: const ValueKey<String>('today-test-take'),
            onPressed: () => takeReviewTest(context, state, course),
            child: Text(l10n.reviewTestTake, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _rows(BuildContext context, List<ReviewPair> waiting) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final course in _all ? waiting : waiting.take(_kRows))
          ListTile(
            key: ValueKey<String>('today-test-${course.target}'),
            leading: _glyph(course.target),
            title: Text(reviewLanguageName(l10n, state, course.target)),
            subtitle: Text(
              courseOnPhone(state, course)
                  ? l10n.reviewTestCardRow
                  : l10n.reviewTestCardRowSize(
                      formatSize(l10n, courseDownloadSize(state, course)),
                    ),
            ),
            trailing: Text(
              l10n.todayDailyStart,
              style: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            onTap: () => takeReviewTest(context, state, course),
          ),
        if (!_all && waiting.length > _kRows)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(l10n.reviewTestShowAll),
            ),
          ),
      ],
    );
  }

  /// [code]'s mark, as its course's card on Review decks draws it.
  Widget _glyph(String code) {
    final state = widget.state;
    final name = reviewLanguageName(AppLocalizations.of(context)!, state, code);
    final language = LanguageInfo(
      code: code,
      iso639_3: code,
      name: name,
      script: 'latin',
    );
    final known = state.glyphOf(language);
    return DeckGlyph(
      glyph:
          state.deckDownloads?.index?.language(code)?.icon ??
          (known.isEmpty ? name.characters.first : known),
      language: language,
      size: 40,
    );
  }

  /// Where each test just put off is found, and whether the card brings them
  /// back.
  Widget _where(BuildContext context, List<String> names) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium!;
    final strong = body.copyWith(fontWeight: FontWeight.w700);
    // A line for each of one or two tests; full paths for more push "Got it"
    // off the screen.
    Widget line(String head, String rest) => Text.rich(
      TextSpan(
        style: body,
        children: <InlineSpan>[
          TextSpan(text: '$head:', style: strong),
          TextSpan(text: ' $rest'),
        ],
      ),
    );
    return HeaderCard(
      key: const ValueKey<String>('today-tests-where'),
      badge: const CardBadge(icon: Icons.info_outline),
      title: WholeWords(
        child: Text(
          names.length == 1
              ? l10n.reviewTestLaterOne
              : l10n.reviewTestLaterMany,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: <Widget>[
            if (names.length <= 2)
              for (final name in names)
                line(
                  name,
                  l10n.reviewTestPath(
                    l10n.navSettings,
                    l10n.reviewSettingsSwitch,
                  ),
                )
            else ...<Widget>[
              Text(l10n.reviewTestInSettings, style: body),
              line(l10n.reviewTestsLabel, l10n.reviewSettingsSwitch),
            ],
            if (_comesBack)
              Text(
                l10n.reviewTestComesBack,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => setState(() => _putOff = null),
                child: Text(l10n.commonGotIt),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The cross: kept as one "Not now" for every test on the card, and a
  /// screen reader is told what the card turned into.
  void _notNow(List<ReviewPair> waiting) {
    final state = widget.state;
    final l10n = AppLocalizations.of(context)!;
    final intros = state.settings.intros.shownOn(
      IntroId.reviewCard,
      state.now(),
    );
    final names = <String>[
      for (final course in waiting)
        reviewLanguageName(l10n, state, course.target),
    ];
    setState(() {
      _putOff = names;
      _comesBack = intros[IntroId.reviewCard]!.days.length <= 2;
    });
    state.settings.intros = intros;
    SemanticsService.sendAnnouncement(
      View.of(context),
      names.length == 1 ? l10n.reviewTestLaterOne : l10n.reviewTestLaterMany,
      Directionality.of(context),
    );
  }
}
