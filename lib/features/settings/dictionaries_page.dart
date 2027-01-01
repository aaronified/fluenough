import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/dictionary_service.dart';
import '../../app/routes.dart';
import '../../core/dictionary/dictionary_index.dart';
import '../../core/dictionary/dictionary_packs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import '../words/words_parts.dart';
import '../words/words_text.dart';
import 'settings_controls.dart';
import 'settings_section_page.dart';

/// Settings' Dictionaries page (docs/mockups/dictionary.md, screen 5): every
/// language with a dictionary on offer or on the phone, with its size, words
/// and version; Download, Update and Remove (which asks first); and a check
/// for updates. There is no Wi-Fi-only switch: the downloads are small.
class DictionariesPage extends StatefulWidget {
  const DictionariesPage({super.key});

  @override
  State<DictionariesPage> createState() => _DictionariesPageState();
}

class _DictionariesPageState extends State<DictionariesPage> {
  bool _started = false;
  bool _checking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // After this build: loading tells its listeners at once, and the pages
    // under this one are among them, which may not be marked while the tree
    // is being built.
    final service = AppScope.read(context).dictionaries;
    unawaited(Future<void>.microtask(service.load));
  }

  Future<void> _check(DictionaryService service) async {
    setState(() => _checking = true);
    try {
      await service.load(fresh: true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _remove(
    BuildContext context,
    DictionaryService service,
    String language,
    String name,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.dictionariesRemoveTitle(name)),
        content: Text(l10n.dictionariesRemoveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.dictionariesRemove,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (remove != true) return;
    await service.delete(language);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final service = state.dictionaries;
    return SettingsSectionPage(
      title: l10n.settingsRowDictionaries,
      listenable: service,
      builder: (context) {
        final theme = Theme.of(context);
        final languages = service.languages;
        return <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSizes.textInset,
            ),
            child: Text(
              l10n.dictionariesIntro,
              style: settingsHelpStyle(theme),
            ),
          ),
          if (!service.available)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSizes.textInset,
              ),
              child: Text(l10n.wordsUnavailableBody),
            )
          else if (!service.loaded ||
              (service.loadingIndex && languages.isEmpty))
            const Center(child: CircularProgressIndicator())
          else if (languages.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSizes.textInset,
              ),
              child: Text(
                service.indexFailure == null
                    ? l10n.dictionariesNone
                    : dictionaryFailureText(l10n, service.indexFailure),
              ),
            )
          else
            GroupedList.settings(
              children: <Widget>[
                for (final language in languages)
                  _PackRow(
                    language: language,
                    state: state,
                    onRemove: (name) =>
                        _remove(context, service, language, name),
                  ),
              ],
            ),
          if (service.available)
            GroupedList.settings(
              children: <Widget>[
                GroupedTile(
                  leading: const Icon(Icons.refresh),
                  title: _checking
                      ? l10n.dictionariesChecking
                      : l10n.dictionariesCheck,
                  onTap: _checking ? null : () => _check(service),
                ),
                GroupedTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: l10n.dictionariesSources,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppNavigator.openResearch(context),
                ),
              ],
            ),
        ];
      },
    );
  }
}

/// One language: its name, what is on the phone and on offer, and the one
/// button that fits: Download, Update, or Remove.
class _PackRow extends StatelessWidget {
  const _PackRow({
    required this.language,
    required this.state,
    required this.onRemove,
  });

  final String language;
  final AppState state;
  final Future<void> Function(String name) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final service = state.dictionaries;
    final PackListing? listing = service.listingOf(language);
    final installed = service.installedOf(language);
    final name = l10n.languageNameOf(
      language,
      listing?.name ?? state.languageByCode(language)?.name ?? language,
    );
    final status = service.stateOf(language);
    final progress = service.progressOf(language);
    final failure = service.failureOf(language);

    final lines = <String>[
      if (installed != null)
        l10n.dictionariesRowInstalled(
          sizeText(l10n, installed.bytes),
          installed.version,
        )
      else if (listing != null)
        l10n.dictionariesRowOffered(
          wordCount(l10n, listing.words),
          sizeText(l10n, listing.bytes),
        ),
      if (status == DictionaryPackState.updateReady && listing != null)
        l10n.dictionariesUpdateReady(
          listing.version,
          sizeText(l10n, listing.bytes),
        ),
      if (status == DictionaryPackState.appTooOld) l10n.wordsFailureAppTooOld,
      if (failure != null) dictionaryFailureText(l10n, failure),
    ];

    final Widget action;
    if (progress != null) {
      action = SizedBox(
        width: 40,
        height: 40,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: CircularProgressIndicator(
            value: progress.totalBytes <= 0
                ? null
                : (progress.bytes / progress.totalBytes).clamp(0.0, 1.0),
            semanticsLabel: l10n.wordsDownloadingLabel(name),
          ),
        ),
      );
    } else if (installed == null) {
      action = status == DictionaryPackState.appTooOld
          ? const SizedBox.shrink()
          : TextButton(
              onPressed: () => service.download(language),
              child: Text(l10n.dictionariesDownload),
            );
    } else if (status == DictionaryPackState.updateReady) {
      action = TextButton(
        onPressed: () => service.download(language),
        child: Text(l10n.wordsUpdateButton),
      );
    } else {
      action = const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
              action,
            ],
          ),
          for (final line in lines)
            Text(
              line,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          if (installed != null && progress == null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => onRemove(name),
                child: Text(
                  l10n.dictionariesRemove,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
