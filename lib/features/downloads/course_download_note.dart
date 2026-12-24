import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/course_download.dart';
import '../../app/deck_downloads.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/snack.dart';
import 'download_text.dart';

/// What stands in for a deck that is not here yet: "Downloading" while it
/// comes, else that it is not downloaded.
String deckToDownloadText(AppLocalizations l10n, CourseDownload? download) =>
    download == CourseDownload.downloading
    ? l10n.pathDownloading
    : l10n.pathNotDownloaded;

/// What is said of a [language] with nothing to learn on this device: that
/// its lessons are still to download, where the course has some (#2441), or
/// else that it has none (#2406). It follows the download.
class NoLessonsText extends StatelessWidget {
  const NoLessonsText({
    super.key,
    required this.language,
    required this.builder,
  });

  final String language;
  final Widget Function(BuildContext context, String text) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[state.deckDownloads]),
      builder: (context, _) {
        final native = state.courseNative(language);
        final waiting =
            native != null &&
            state.decksToDownload(language, native).isNotEmpty;
        return builder(
          context,
          waiting
              ? deckToDownloadText(l10n, state.courseDownloadOf(language))
              : l10n.todayNoLessonsBody,
        );
      },
    );
  }
}

/// Says that [language]'s course is still downloading, or that only part of
/// it is here, with a button that fetches the rest (#2441). It sits above
/// what scrolls on Today, Decks and the badges, and is nothing once the
/// whole course is here. New decks of a course that was finished are an
/// update, which the update prompt and Languages I'm learning offer.
class CourseDownloadNote extends StatelessWidget {
  const CourseDownloadNote({super.key, required this.language});

  /// The language's code, or null when none is shown.
  final String? language;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final downloads = state.deckDownloads;
    final code = language;
    if (downloads == null || code == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[downloads, state.settings]),
      builder: (context, _) {
        final download = state.courseDownloadOf(code);
        if (download == null ||
            (download == CourseDownload.partial &&
                downloads.isFinished(code))) {
          return const SizedBox.shrink();
        }
        final scheme = Theme.of(context).colorScheme;
        return Material(
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSizes.gutter,
              vertical: 4,
            ),
            child: download == CourseDownload.downloading
                ? _coming(context, downloads, code)
                : _stopped(context, downloads, code, download),
          ),
        );
      },
    );
  }

  Widget _coming(BuildContext context, DeckDownloads downloads, String code) {
    final l10n = AppLocalizations.of(context)!;
    final progress = downloads.progressOf(code);
    final how = progress == null
        ? null
        : downloadProgressText(l10n, downloads, code, progress);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: <Widget>[
          Text(
            how == null
                ? l10n.deckDownloadsRowDownloading
                : l10n.pathMetaJoin(l10n.deckDownloadsRowDownloading, how),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (progress != null && progress.totalBytes > 0)
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: progress.bytes / progress.totalBytes,
              ),
            ),
        ],
      ),
    );
  }

  Widget _stopped(
    BuildContext context,
    DeckDownloads downloads,
    String code,
    CourseDownload download,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final failed = download == CourseDownload.failed;
    final failure = downloads.failureOf(code);
    // No connection is the plain case, and its text is long: the button
    // gives it when it fails again. Any other reason is said here.
    final why = failure == null || failure == DeckDownloadFailure.offline
        ? null
        : downloadFailureText(l10n, failure);
    final text = failed
        ? l10n.courseDownloadFailed
        : l10n.courseDownloadPartial;
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              why == null ? text : '$text\n$why',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: downloads.updating
              ? null
              : () => unawaited(_fetch(context, downloads, code)),
          child: Text(failed ? l10n.commonRetry : l10n.deckDownloadsGetRest),
        ),
      ],
    );
  }

  Future<void> _fetch(
    BuildContext context,
    DeckDownloads downloads,
    String code,
  ) async {
    final state = AppScope.read(context);
    final l10n = AppLocalizations.of(context)!;
    final failure = downloads.languagesOnPhone.contains(code)
        ? await downloads.retry(code, state.settings.spokenLanguages)
        : await state.downloadLanguage(code);
    if (failure != null && context.mounted) {
      showAppSnackBar(context, downloadFailureText(l10n, failure));
    }
  }
}
