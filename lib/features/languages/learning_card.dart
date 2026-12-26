/// One course learned on the Languages page (wiki/Plan-Language-Selection.md,
/// the mockup `language-selection`): its names, a tile for what explains it,
/// its minutes a day and its skills, and what its download is doing.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_download.dart';
import '../../app/course_explaining.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/header_card.dart';
import '../downloads/download_text.dart';
import '../private/private_widgets.dart';
import 'explaining_sheets.dart';
import 'language_names.dart';
import 'language_page.dart';
import 'language_sheets.dart';
import 'language_views.dart';

class LearningCard extends StatelessWidget {
  const LearningCard({super.key, required this.view, required this.all});

  final LanguageView view;

  /// The catalog of languages.
  final List<SpokenLanguage> all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final code = view.code;
    final language = view.language;
    final standing = state.standingOf(language);
    final use =
        state.courseNative(code) ??
        state.settings.courseUse(code) ??
        state.downloadChain(code).firstOrNull;
    final own = ownTitle(l10n, language, standing.practised);
    final others = otherNames(l10n, language, own, use);
    final course = view.nameIn(l10n);
    final practised = <String>[
      for (final kind in skillOrder)
        if (standing.practised.any((key) => key.kind == kind))
          shortSkillName(l10n, kind),
    ];
    final explainer = use == null ? '—' : explainerName(state, all, use);
    final why = use == null ? '' : explainWhyLine(l10n, state, all, code, use);
    final minutes = l10n.minutesValue(state.settings.dailyMinutesFor(code));
    final skills = practised.isEmpty
        ? l10n.skillsNone
        : practised.join(l10n.commonListSeparator);
    void felt(void Function() open) {
      open();
      state.haptics.tap();
    }

    return HeaderCard(
      badge: DeckGlyph(
        glyph: view.glyph,
        language: state.languages.where((l) => l.code == code).firstOrNull,
        size: CardBadge.size,
        filled: true,
      ),
      bandKey: ValueKey<String>('language-$code'),
      title: Text(own),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (others.isNotEmpty) Text(others.join(' · ')),
          PrivateLanguageTag(language: language),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => felt(() => unawaited(showLanguagePage(context, all, view))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CardTiles(
            tiles: <CardTile>[
              CardTile(
                key: ValueKey<String>('tile-explained-$code'),
                icon: Icons.school_outlined,
                label: l10n.tileExplained,
                value: Text(explainer),
                semanticsLabel: l10n.courseTileExplained(course, explainer),
                onTap: use == null
                    ? null
                    : () => felt(
                        () => unawaited(
                          showCourseExplainSheet(
                            context,
                            all: all,
                            course: code,
                          ),
                        ),
                      ),
              ),
              CardTile(
                key: ValueKey<String>('tile-minutes-$code'),
                icon: Icons.timer_outlined,
                label: l10n.minutesTitle,
                value: Text(minutes),
                semanticsLabel: l10n.courseTileMinutes(course, minutes),
                onTap: () => felt(
                  () => unawaited(
                    showMinutesSheet(
                      context,
                      code,
                      courseTitle(l10n, state, all, code),
                    ),
                  ),
                ),
              ),
              CardTile(
                key: ValueKey<String>('tile-skills-$code'),
                icon: Icons.tune,
                label: l10n.topicSkills,
                value: practised.isEmpty
                    ? Text(l10n.skillsNone)
                    : Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          for (final name in practised) CardChip(name),
                        ],
                      ),
                semanticsLabel: l10n.courseTileSkills(course, skills),
                wide: true,
                onTap: () => felt(
                  () => unawaited(showSkillsSliders(context, all, view)),
                ),
              ),
            ],
          ),
          if (why.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 10),
              child: Text(
                why,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ?_status(context, l10n, state),
        ],
      ),
    );
  }

  /// What the course's download is doing, or waits for, with what can be
  /// done about it; null where there is nothing to say.
  Widget? _status(BuildContext context, AppLocalizations l10n, AppState state) {
    final downloads = state.deckDownloads;
    if (downloads == null) return null;
    final code = view.code;
    final spoken = state.settings.spokenLanguages;
    final next = state.settings.courseNext(code);
    final use = state.settings.courseUse(code);
    final failure = downloads.failureOf(code);
    final progress = downloads.progressOf(code);
    Widget retry(VoidCallback onPressed, [String? label]) => _StatusAction(
      key: ValueKey<String>('course-retry-$code'),
      label: label ?? l10n.commonRetry,
      onPressed: onPressed,
    );
    void download() => unawaited(state.downloadLanguage(code));

    if (next != null && use != null) {
      final from = explainerName(state, all, use);
      final to = explainerName(state, all, next);
      final bytes = downloads
          .missingIn(code, state.courseChain(code, next))
          .fold(0, (sum, file) => sum + file.size);
      return _StatusBox(
        // Without internet the change only waits; it has not failed.
        text: failure != null && failure != DeckDownloadFailure.offline
            ? l10n.downloadStillIn(to, from)
            : l10n.explainWaiting(to, formatSize(l10n, bytes)),
        progress: progress,
        actions: <Widget>[
          if (!downloads.hasJob(code))
            retry(() => unawaited(_fetchWaiting(state, downloads))),
          _StatusAction(
            key: ValueKey<String>('course-keep-$code'),
            label: l10n.explainKeep(from),
            onPressed: () => state.chooseNative(code, use),
          ),
        ],
      );
    }
    final onPhone = downloads.languagesOnPhone.contains(code);
    int missingBytes() =>
        downloads.missing(code, spoken).fold(0, (sum, file) => sum + file.size);
    switch (state.courseDownloadOf(code)) {
      case CourseDownload.failed:
        return _StatusBox(
          text: failure == DeckDownloadFailure.offline && !onPhone
              ? l10n.courseWaiting(formatSize(l10n, missingBytes()))
              : l10n.courseDownloadFailed,
          actions: <Widget>[retry(download)],
        );
      case CourseDownload.downloading:
        return _StatusBox(
          text: progress == null
              ? l10n.pathDownloading
              : l10n.downloadingNamed(
                  l10n.pickerDownloadSize(
                    formatSize(l10n, progress.bytes),
                    formatSize(l10n, progress.totalBytes),
                  ),
                ),
          progress: progress,
        );
      case CourseDownload.partial:
        return _StatusBox(
          text: l10n.courseDownloadPartial,
          actions: <Widget>[retry(download)],
        );
      case null:
        if (onPhone || downloads.missing(code, spoken).isEmpty) return null;
        return _StatusBox(
          text: l10n.pathNotDownloaded,
          actions: <Widget>[retry(download, l10n.languagesDownloadGo)],
        );
    }
  }

  /// "Try again" for the language the course waits for.
  Future<void> _fetchWaiting(AppState state, DeckDownloads downloads) async {
    await downloads.downloadRest(view.code, state.settings.spokenLanguages);
    await state.settleDownloads();
  }
}

/// A line about the course's download on the card, in the Learn yellow.
class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.text,
    this.progress,
    this.actions = const <Widget>[],
  });

  final String text;
  final DownloadProgress? progress;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ModeColors.of(context).pillLearn;
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 10),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onContainer,
              ),
            ),
          ),
          if (progress case final at?)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 8),
              child: LinearProgressIndicator(
                value: at.total == 0 ? null : at.done / at.total,
              ),
            ),
          if (actions.isNotEmpty)
            TextButtonTheme(
              data: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: colors.onContainer,
                  minimumSize: const Size(48, 48),
                ),
              ),
              child: Wrap(spacing: 8, children: actions),
            ),
        ],
      ),
    );
  }
}

class _StatusAction extends StatelessWidget {
  const _StatusAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () {
      onPressed();
      AppScope.read(context).haptics.tap();
    },
    child: Text(label),
  );
}
