/// Where reviewing is found (wiki/Plan-Onboarding.md, section 9): a card for
/// each course a person can review on the Review decks page, or what is
/// missing where there is none, and the row at the top of Decks.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/language_skills.dart';
import '../../app/review_courses.dart';
import '../../app/review_tests.dart';
import '../../app/routes.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/models/deck.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/page_parts.dart';
import '../decks/path_parts.dart' show joinParts;
import '../downloads/download_text.dart';
import '../downloads/language_download_row.dart';
import '../languages/language_page.dart';
import '../languages/language_sheets.dart';
import '../languages/language_views.dart';
import '../languages/verification_mark.dart' show verificationDetail;
import 'review_course_actions.dart';
import 'review_test_flow.dart';
import 'review_waiting.dart';

/// The courses the Review decks page and the Decks row show: Fluenough's own
/// that this person can review, and those their reviewer key unlocks.
List<ReviewPair> reviewDecksCourses(AppState state) {
  final reviewer = state.reviewerLanguages();
  final keyed = keyPairsOf(state);
  // A course takes two languages: with one known, there is none.
  if (reviewer.known.length < 2) return keyed.toList();
  return <ReviewPair>{
    ...reviewableCourses(ownCoursesOf(state), reviewer),
    ...keyed,
  }.toList();
}

/// A course to review: its language and the one it is explained in, how far
/// it is checked, its download where it is not on the phone, and one question
/// or the review test (wiki/Plan-Onboarding.md, section 7).
class ReviewCourseCard extends StatelessWidget {
  const ReviewCourseCard({super.key, required this.pair, this.view});

  final ReviewPair pair;

  /// The language reviewed, from the list of languages; null until that is
  /// read, or where it is not in it.
  final LanguageView? view;

  static Key oneKey(ReviewPair pair) =>
      ValueKey<String>('review-one-${pair.key}');

  /// The key of "Take the test", or "Take again".
  static Key testKey(ReviewPair pair) =>
      ValueKey<String>('review-test-${pair.key}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final code = pair.target;
    final name = reviewLanguageName(l10n, state, code);
    final downloads = state.deckDownloads;
    final coming =
        downloads != null &&
        (downloads.isDownloading(code) || downloads.failureOf(code) != null);
    // With a code or a key no test is needed, and one already taken can be
    // taken again. Without, a course with a test offers it in the question's
    // place; one with none says so where another has one, and else the code
    // comes with the question, as before.
    final identity = state.needsNoReviewTest;
    final hasTest = state.hasReviewTest(pair);
    final taken = state.settings.reviewTests[code];
    final testFirst = !identity && hasTest;
    final noTest =
        !identity &&
        !hasTest &&
        reviewableCoursesOf(state).any(state.hasReviewTest);
    return HeaderCard(
      badge: DeckGlyph(
        glyph:
            downloads?.index?.language(code)?.icon ??
            view?.glyph ??
            name.characters.first,
        language: LanguageInfo(
          code: code,
          iso639_3: code,
          name: name,
          script: view?.language.script ?? 'latin',
        ),
        size: CardBadge.size,
        filled: true,
      ),
      title: Text(name),
      subtitle: Text(
        l10n.reviewCourseFrom(reviewLanguageName(l10n, state, pair.native)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: <Widget>[
            if (view case final view?)
              Text(verificationDetail(l10n, view.language.verification)),
            if (coming) ...<Widget>[
              Text(
                languageDownloadLine(
                  l10n,
                  downloads,
                  code,
                  state.settings.spokenLanguages,
                ),
                style: muted,
              ),
              LanguageDownloadActions(code: code, name: name),
            ] else if (!courseOnPhone(state, pair) && !noTest)
              Text(
                l10n.setupSize(
                  formatSize(l10n, courseDownloadSize(state, pair)),
                ),
                style: muted,
              ),
            if (taken != null)
              Text(
                l10n.reviewTestTakenOn(
                  MaterialLocalizations.of(context).formatMediumDate(taken.day),
                ),
                style: muted,
              ),
            if (testFirst)
              FilledButton(
                key: testKey(pair),
                onPressed: () => takeReviewTest(context, state, pair),
                child: Text(l10n.reviewTestTake, textAlign: TextAlign.center),
              )
            else if (noTest)
              ReviewBanner(l10n.reviewTestNone(name))
            else ...<Widget>[
              FilledButton(
                key: oneKey(pair),
                onPressed: () => answerOneQuestion(context, state, pair),
                child: Text(l10n.reviewAnswerOne, textAlign: TextAlign.center),
              ),
              if (identity && hasTest)
                TextButton(
                  key: testKey(pair),
                  onPressed: () => takeReviewTest(context, state, pair),
                  child: Text(
                    taken == null
                        ? l10n.reviewTestTake
                        : l10n.reviewTestTakeAgain,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// What the Review decks page says where there is no course to review: that a
/// script was never asked about, or that a language is missing.
class NoReviewCourses extends StatelessWidget {
  const NoReviewCourses({super.key, required this.all});

  /// The list of languages; empty until it is read.
  final List<SpokenLanguage> all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final unanswered = unansweredScript(state.reviewerLanguages());
    if (unanswered != null) {
      final view = languageViews(
        state,
        all,
      ).where((v) => v.code == unanswered).firstOrNull;
      return EmptyState(
        icon: Icons.translate_outlined,
        title: l10n.reviewScriptsGateTitle,
        body: l10n.reviewScriptsGateBody,
        action: view == null
            ? null
            : FilledButton(
                onPressed: () => showLanguagePage(context, all, view),
                child: Text(view.nameIn(l10n), textAlign: TextAlign.center),
              ),
      );
    }
    return EmptyState(
      icon: Icons.rate_review_outlined,
      title: l10n.reviewNoCourses,
      body: l10n.reviewNoCoursesWhy,
      action: FilledButton(
        onPressed: all.isEmpty ? null : () => showAddKnownSheet(context, all),
        child: Text(l10n.knownAdd, textAlign: TextAlign.center),
      ),
    );
  }
}

/// The row at the top of Decks, for a person who can review: it opens the
/// Review decks page. Nothing for anyone else. While a test is to be taken
/// first, the row says so, naming the test that would be offered.
class ReviewDecksRow extends StatelessWidget {
  const ReviewDecksRow({super.key});

  static const Key rowKey = ValueKey<String>('decks-review');

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        state,
        state.settings,
        ?state.deckDownloads,
        state.reviewing.keyringNotifier,
      ]),
      builder: (context, _) => _build(context, state),
    );
  }

  Widget _build(BuildContext context, AppState state) {
    final courses = reviewDecksCourses(state);
    if (courses.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    String name(String code) => reviewLanguageName(l10n, state, code);
    final waiting = state.waitsForReviewCode
        ? state.reviewTestOffer(tickedFirst: true)
        : null;
    final line = waiting != null
        ? l10n.reviewWaitingDecks(name(waiting.target))
        : switch (courses) {
            [final only] => joinParts(l10n, <String>[
              name(only.target),
              l10n.reviewCourseFrom(name(only.native)),
            ]),
            _ => joinParts(l10n, <String>[
              for (final course in courses)
                l10n.reviewPairName(name(course.target), name(course.native)),
            ]),
          };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: GroupedList(
        children: <Widget>[
          GroupedTile(
            key: rowKey,
            leading: const Icon(Icons.rate_review_outlined),
            title: l10n.reviewSettingsSwitch,
            subtitle: line,
            subtitleMaxLines: 2,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => AppNavigator.openSettingsPage(
              context,
              AppRoutes.settingsReviewing,
            ),
          ),
        ],
      ),
    );
  }
}
