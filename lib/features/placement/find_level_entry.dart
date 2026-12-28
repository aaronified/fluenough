import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_directory_loader.dart';
import '../../app/language_offer.dart';
import '../../app/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/download_text.dart';
import 'find_level_flow.dart';

/// Find my level for a language named by its [code] alone, with the skills
/// the learner has set for it: what the offer after the first setup and the
/// language list open (#2416). The Languages sheet opens [startFindLevel]
/// itself, as it holds the language already.
Future<FindLevelEnd> openFindLevel(
  BuildContext context, {
  required AppState state,
  required String code,
  required String name,
}) async {
  final directory = await loadLanguageDirectory(
    DefaultAssetBundle.of(context),
    state,
  );
  final language = directory.where((l) => l.code == code).firstOrNull;
  if (!context.mounted) return FindLevelEnd.cancelled;
  if (language == null) {
    showAppSnackBar(
      context,
      AppLocalizations.of(context)!.findLevelNoCourse(name),
    );
    return FindLevelEnd.cancelled;
  }
  if (!await downloadForLevel(context, state, code)) {
    return FindLevelEnd.cancelled;
  }
  if (!context.mounted) return FindLevelEnd.cancelled;
  return startFindLevel(
    context,
    state: state,
    code: code,
    name: name,
    built: state.builtLevelOf(code),
    skills: state.skillsOf(language),
    shape: state.skillShape(language),
  );
}

/// Downloads all of [code]'s decks that are not on the phone, showing the
/// progress: a level check asks about the whole course. False when the
/// download failed, after saying why. True at once when nothing is missing.
///
/// A review test gives the progress its own [title] and [message], and a
/// Cancel button ([cancellable]) that stops the download and returns false.
Future<bool> downloadForLevel(
  BuildContext context,
  AppState state,
  String code, {
  String? title,
  String? message,
  bool cancellable = false,
}) async {
  final downloads = state.deckDownloads;
  final spoken = state.settings.spokenLanguages;
  if (downloads == null ||
      (downloads.hasDecks(code) &&
          !downloads.isDownloading(code) &&
          downloads.missingShown(code, spoken).isEmpty)) {
    return true;
  }
  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context, rootNavigator: true);
  var cancelled = false;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LevelDownloadDialog(
        downloads: downloads,
        code: code,
        title: title,
        message: message,
        onCancel: cancellable
            ? () {
                cancelled = true;
                navigator.pop();
                unawaited(downloads.cancel(code));
              }
            : null,
      ),
    ),
  );
  var failure = downloads.hasDecks(code)
      ? null
      : await state.downloadLanguage(code);
  // The rest of the course follows the first decks; placement waits for it.
  if (!cancelled &&
      failure == null &&
      downloads.missingShown(code, spoken).isNotEmpty) {
    failure = await downloads.downloadRest(code, spoken);
  }
  // Cancel has closed the progress already.
  if (cancelled) return false;
  if (navigator.canPop()) navigator.pop();
  if (failure == null) return true;
  if (context.mounted) {
    showAppSnackBar(context, downloadFailureText(l10n, failure));
  }
  return false;
}

/// The progress shown while Find my level waits for a language's decks.
class _LevelDownloadDialog extends StatelessWidget {
  const _LevelDownloadDialog({
    required this.downloads,
    required this.code,
    this.title,
    this.message,
    this.onCancel,
  });

  final DeckDownloads downloads;
  final String code;
  final String? title;

  /// What is said until the progress is known.
  final String? message;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: title == null ? null : Text(title!),
        actions: <Widget>[
          if (onCancel != null)
            TextButton(onPressed: onCancel, child: Text(l10n.commonCancel)),
        ],
        content: ListenableBuilder(
          listenable: downloads,
          builder: (context, _) {
            final progress = downloads.progressOf(code);
            return Row(
              children: <Widget>[
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: <Widget>[
                      if (message != null) Text(message!),
                      if (progress != null)
                        Text(
                          downloadProgressText(l10n, downloads, code, progress),
                        )
                      else if (message == null)
                        Text(l10n.languagesLevelDownloading),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
