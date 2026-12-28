/// What a reviewer does with one course: tick it, have its decks come, turn
/// reviewing on for it and answer a question about it.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../downloads/download_text.dart';
import 'daily_questions_page.dart';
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

/// Asks once before reviewing is turned on. [forCheck] says, above, what will
/// download for it.
Future<bool> confirmTurnOnReviewing(
  BuildContext context, {
  String? forCheck,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final muted = theme.textTheme.bodyMedium!.copyWith(
        color: scheme.onSurfaceVariant,
      );
      return AlertDialog(
        title: Text(l10n.reviewTurnOnTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              if (forCheck != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadii.chip),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(12),
                    child: Text(
                      forCheck,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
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
  return yes == true;
}

/// Opens one question about [pair]'s words. Reviewing is turned on first
/// where it is off, and decks not on the phone come, each after asking; the
/// course is ticked.
Future<void> answerOneQuestion(
  BuildContext context,
  AppState state,
  ReviewPair pair,
) async {
  final l10n = AppLocalizations.of(context)!;
  final reviewing = state.reviewing;
  final onPhone = courseOnPhone(state, pair);
  if (!reviewing.on || reviewing.code == null) {
    final forCheck = onPhone
        ? null
        : l10n.reviewForCheck(
            reviewLanguageName(l10n, state, pair.target),
            formatSize(l10n, courseDownloadSize(state, pair)),
          );
    if (!await confirmTurnOnReviewing(context, forCheck: forCheck)) return;
    reviewing.turnOn();
  } else if (!onPhone && !await confirmReviewDownload(context, state, pair)) {
    return;
  }
  tickReviewCourse(state, pair);
  if (!context.mounted) return;
  await showDailyQuestions(context, course: pair);
}
