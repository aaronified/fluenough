/// What a reviewer does with one course: tick it, have its decks come, turn
/// reviewing on for it and answer a question about it.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/review_tests.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../downloads/download_text.dart';
import 'daily_questions_page.dart';
import 'review_test_flow.dart';
import 'review_waiting.dart';

/// The language [code], by its name in the interface language.
String reviewLanguageName(AppLocalizations l10n, AppState state, String code) =>
    l10n.languageNameOf(code, languageNamesOf(state)[code] ?? code);

/// Asks whether to download [pair]'s decks, for reviewing only.
Future<bool> confirmReviewDownload(
  BuildContext context,
  AppState state,
  ReviewPair pair,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name = reviewLanguageName(l10n, state, pair.target);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.reviewDownloadTitle(name)),
      content: Text(
        l10n.reviewDownloadBody(
          formatSize(l10n, courseDownloadSize(state, pair)),
          name,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.reviewDownload),
        ),
      ],
    ),
  );
  return yes == true;
}

/// Ticks [pair] in Languages you review, or unticks it with [on] false. Decks
/// that are not on the phone then come, for reviewing only: the language is
/// never added to those learned.
void tickReviewCourse(AppState state, ReviewPair pair, {bool on = true}) {
  final fetch = on && !courseOnPhone(state, pair);
  // From what was ticked, not only what can be reviewed now: a course whose
  // language or script was unticked for a while keeps its tick.
  final chosen =
      state.settings.reviewPairs ??
      <String>{for (final p in reviewPairsOf(state)) p.key};
  state.settings.reviewPairs = <String>{
    for (final key in chosen)
      if (key != pair.key) key,
    if (on) pair.key,
  };
  // After the tick, so that the download takes the course ticked.
  if (fetch) {
    unawaited(state.downloadLanguage(pair.target));
  } else if (state.deckDownloads case final downloads?
      when on && downloads.hasJob(pair.target)) {
    // The one under way was asked before the tick: this one follows it.
    unawaited(
      downloads.downloadRest(pair.target, state.settings.spokenLanguages),
    );
  }
}

/// Asks once before reviewing is turned on. With a [test] to take first it
/// offers that, and says there is no reviewer code until then; with a code or
/// a key it says only what reviewing is. [forCheck] says, below, what will
/// download for it.
Future<bool> confirmTurnOnReviewing(
  BuildContext context,
  AppState state, {
  ReviewPair? test,
  String? forCheck,
}) async {
  final hasCode = state.needsNoReviewTest;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final muted = _mutedStyle(context);
      return AlertDialog(
        title: Text(l10n.reviewTurnOnTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Text(switch ((test, hasCode)) {
                (_?, _) => l10n.reviewTurnOnTestBody,
                (null, true) => l10n.reviewTurnOnCodeBody,
                (null, false) => l10n.reviewTurnOnBody,
              }, style: muted),
              if (test == null) Text(l10n.reviewTurnOnMany, style: muted),
              Text(l10n.reviewTurnOnPublic, style: muted),
              if (forCheck != null) ReviewBanner(forCheck),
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
            child: Text(test == null ? l10n.reviewTurnOn : l10n.reviewTestTake),
          ),
        ],
      );
    },
  );
  return yes == true;
}

/// What will download for [course], said before it does, or null when it is
/// on the phone.
String? reviewForCheckLine(
  AppLocalizations l10n,
  AppState state,
  ReviewPair course,
) => courseOnPhone(state, course)
    ? null
    : l10n.reviewForCheck(
        reviewLanguageName(l10n, state, course.target),
        formatSize(l10n, courseDownloadSize(state, course)),
      );

/// Turns reviewing on for someone who switched it on: by way of the review
/// test where one is to be taken first ([ReviewTests.reviewTestOffer], the
/// ticked courses first), else at once.
Future<void> turnOnReviewingByHand(BuildContext context, AppState state) async {
  final l10n = AppLocalizations.of(context)!;
  final test = state.needsNoReviewTest
      ? null
      : state.reviewTestOffer(tickedFirst: true);
  final forCheck = test == null ? null : reviewForCheckLine(l10n, state, test);
  if (!await confirmTurnOnReviewing(
    context,
    state,
    test: test,
    forCheck: forCheck,
  )) {
    return;
  }
  if (test == null) {
    state.reviewing.turnOn();
  } else if (context.mounted) {
    await takeReviewTest(context, state, test);
  }
}

/// Opens one question about [pair]'s words. Reviewing is turned on first
/// where it is off, and decks not on the phone come, each after asking; the
/// course is ticked. Someone who has a review test to take first is offered
/// that instead.
Future<void> answerOneQuestion(
  BuildContext context,
  AppState state,
  ReviewPair pair,
) async {
  final l10n = AppLocalizations.of(context)!;
  final reviewing = state.reviewing;
  if (!reviewing.on || reviewing.code == null) {
    final test = state.needsNoReviewTest
        ? null
        : state.reviewTestOffer(inQuestion: pair);
    final forCheck = reviewForCheckLine(l10n, state, test ?? pair);
    if (!await confirmTurnOnReviewing(
      context,
      state,
      test: test,
      forCheck: forCheck,
    )) {
      return;
    }
    if (test != null) {
      if (context.mounted) await takeReviewTest(context, state, test);
      return;
    }
    reviewing.turnOn();
  } else if (!courseOnPhone(state, pair) &&
      !await confirmReviewDownload(context, state, pair)) {
    return;
  }
  tickReviewCourse(state, pair);
  if (!context.mounted) return;
  await showDailyQuestions(context, course: pair);
}

TextStyle _mutedStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyMedium!.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// What is said about a review download or test, on a tinted box.
class ReviewBanner extends StatelessWidget {
  const ReviewBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

/// The unit's Review button for someone who waits for the reviewer code:
/// "First, one short test", with "Not now" and "Take the test".
Future<void> offerReviewTestForUnit(
  BuildContext context,
  AppState state,
  ReviewPair test,
) async {
  final l10n = AppLocalizations.of(context)!;
  final take = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.fact_check_outlined),
      title: Text(l10n.reviewTestOfferTitle),
      content: SingleChildScrollView(
        child: ReviewTestWords(state: state, course: test),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.reviewFirstNotNow),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.reviewTestTake),
        ),
      ],
    ),
  );
  if (take == true && context.mounted) {
    await takeReviewTest(context, state, test);
  }
}

/// What "First, one short test" says of [course]'s test, and what downloads
/// for it.
class ReviewTestWords extends StatelessWidget {
  const ReviewTestWords({super.key, required this.state, required this.course});

  final AppState state;
  final ReviewPair course;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final forCheck = reviewForCheckLine(l10n, state, course);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        Text(
          l10n.reviewTestOfferBody(
            reviewLanguageName(l10n, state, course.target),
          ),
        ),
        if (forCheck != null) ReviewBanner(forCheck),
      ],
    );
  }
}
