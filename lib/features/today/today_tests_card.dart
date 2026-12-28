/// Today's card for the placement tests waiting (wiki/Plan-Onboarding.md,
/// section 7).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/app_state.dart';
import '../../app/invitations.dart';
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
import '../languages/language_names.dart' show shippedName;
import '../placement/find_level_entry.dart';
import '../review/review_course_actions.dart' show reviewLanguageName;
import '../review/review_test_flow.dart';
import '../review/review_waiting.dart' show courseDownloadSize, courseOnPhone;

/// The most rows the card shows before "Show all".
const int _kRows = 3;

/// A test waiting: the level test of the course in [code], or, with [review],
/// the review test of that course.
typedef _Test = ({String code, ReviewPair? review});

/// A test just put off, as the card says where it is: its language's name in
/// the app, its own name, and whether it is a level test.
typedef _PutOff = ({String name, String ownName, bool level});

/// One card holds every placement test waiting: one test with its button, or a
/// row a language, level tests first. Its cross reads as "Not now" and turns
/// it into where to find the tests, until "Got it" or leaving Today. A level
/// test never comes back; a review test comes back a week later, at most twice
/// ([reviewCardShows]). It is a reminder, not an invitation: it needs no gap,
/// but none is shown to a learner catching up, on the first day back, or in an
/// open with What's New, the deck update question or the font check. The web
/// install hint and "Make the day shorter?" come before it.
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
  /// The tests just put off, while the card says where they are. Null
  /// otherwise.
  List<_PutOff>? _putOff;

  /// Whether the card will show a review test again.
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
    // Today holds one card that can be dismissed: the install hint is first,
    // then "Make the day shorter?".
    if (state.webInstall.hintVisible ||
        state.shorterDaysOffer(catchingUp: widget.catchingUp) != null) {
      return const SizedBox.shrink();
    }
    final Widget card;
    if (_putOff case final tests?) {
      card = _where(context, tests);
    } else {
      final waiting = _waiting();
      if (waiting.isEmpty || !_due()) return const SizedBox.shrink();
      card = _tests(context, waiting);
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: card,
    );
  }

  List<_Test> _waiting() {
    final state = widget.state;
    final dismissed = state.settings.intros[IntroId.reviewCard]?.days;
    return <_Test>[
      for (final code in state.levelTestsWaitingNow())
        (code: code, review: null),
      if (reviewCardShows(dismissed ?? const <DateTime>[], state.now()))
        for (final course in state.reviewTestsWaitingNow())
          (code: course.target, review: course),
    ];
  }

  bool _due() {
    final state = widget.state;
    return invitationAllowed(
      today: state.now(),
      shownOn: const <DateTime>[],
      practised: practiceDays(state.progress.log),
      catchingUp: widget.catchingUp,
      busyOpen: state.promptedThisOpen.value,
    );
  }

  String _name(String code) =>
      reviewLanguageName(AppLocalizations.of(context)!, widget.state, code);

  /// [code]'s name for itself, as Your languages lists it.
  String _ownName(String code) =>
      shippedName(code) ??
      widget.state.deckDownloads?.index?.language(code)?.ownName ??
      _name(code);

  void _take(_Test test) {
    if (test.review case final course?) {
      takeReviewTest(context, widget.state, course);
    } else {
      unawaited(
        openFindLevel(
          context,
          state: widget.state,
          code: test.code,
          name: _name(test.code),
        ),
      );
    }
  }

  Widget _tests(BuildContext context, List<_Test> waiting) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final one = waiting.length == 1 ? waiting.single : null;
    final String title;
    final IconData icon;
    if (one == null) {
      title = l10n.reviewTestsShortMany;
      icon = Icons.assessment_outlined;
    } else if (one.review == null) {
      title = l10n.offerLevelTitle(_name(one.code));
      icon = Icons.bar_chart;
    } else {
      title = l10n.reviewTestShort(_name(one.code));
      icon = Icons.rate_review_outlined;
    }
    return HeaderCard(
      key: const ValueKey<String>('today-tests'),
      badge: CardBadge(icon: icon),
      title: WholeWords(child: Text(title)),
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

  Widget _one(BuildContext context, _Test test) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final course = test.review;
    return Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          Text(
            course == null
                ? l10n.offerLevelBody
                : courseOnPhone(state, course)
                ? l10n.reviewTestCardBody
                : l10n.reviewTestCardBodySize(
                    formatSize(l10n, courseDownloadSize(state, course)),
                  ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          FilledButton(
            key: const ValueKey<String>('today-test-take'),
            onPressed: () => _take(test),
            child: Text(
              course == null ? l10n.languagesFindLevel : l10n.reviewTestTake,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rows(BuildContext context, List<_Test> waiting) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    String line(_Test test) {
      final course = test.review;
      if (course == null) return l10n.testCardForLessons;
      return courseOnPhone(state, course)
          ? l10n.reviewTestCardRow
          : l10n.reviewTestCardRowSize(
              formatSize(l10n, courseDownloadSize(state, course)),
            );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final test in _all ? waiting : waiting.take(_kRows))
          ListTile(
            key: ValueKey<String>(
              test.review == null
                  ? 'today-level-${test.code}'
                  : 'today-test-${test.code}',
            ),
            leading: _glyph(test.code),
            title: Text(_name(test.code)),
            subtitle: Text(line(test)),
            trailing: Text(
              l10n.todayDailyStart,
              style: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            onTap: () => _take(test),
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
    final name = _name(code);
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

  /// Where each test just put off is found, and whether the card brings a
  /// review test back.
  Widget _where(BuildContext context, List<_PutOff> tests) {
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
          tests.length == 1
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
            if (tests.length <= 2)
              for (final test in tests)
                line(
                  test.name,
                  test.level
                      ? l10n.testCardLevelPath(
                          l10n.navSettings,
                          l10n.settingsRowLanguages,
                          test.ownName,
                          l10n.languagesFindLevel,
                        )
                      : l10n.reviewTestPath(
                          l10n.navSettings,
                          l10n.reviewSettingsSwitch,
                        ),
                )
            else ...<Widget>[
              Text(l10n.reviewTestInSettings, style: body),
              if (tests.any((test) => test.level))
                line(l10n.testCardLevelTests, l10n.settingsRowLanguages),
              if (tests.any((test) => !test.level))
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
  void _notNow(List<_Test> waiting) {
    final state = widget.state;
    final l10n = AppLocalizations.of(context)!;
    final today = state.now();
    var intros = state.settings.intros;
    for (final test in waiting) {
      if (test.review == null) {
        intros = intros.shownOn(IntroId.levelCard(test.code), today);
      }
    }
    final review = waiting.any((test) => test.review != null);
    if (review) intros = intros.shownOn(IntroId.reviewCard, today);
    final putOff = <_PutOff>[
      for (final test in waiting)
        (
          name: _name(test.code),
          ownName: _ownName(test.code),
          level: test.review == null,
        ),
    ];
    setState(() {
      _putOff = putOff;
      _comesBack = review && intros[IntroId.reviewCard]!.days.length <= 2;
    });
    state.settings.intros = intros;
    SemanticsService.sendAnnouncement(
      View.of(context),
      putOff.length == 1 ? l10n.reviewTestLaterOne : l10n.reviewTestLaterMany,
      Directionality.of(context),
    );
  }
}
