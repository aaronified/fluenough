import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/browser_words.dart';
import '../../app/own_decks.dart';
import '../../app/private_languages.dart';
import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../decks/import_page.dart' show saveDeckTemplate;
import '../private/private_decks_section.dart';
import '../../ui/theme.dart';
import 'settings_controls.dart';
import 'settings_section_page.dart';

/// Settings' Your decks page (#475, #495, #1017): the private language
/// packages first (Add a private language, a group for each package); then
/// Upload a deck, which opens the
/// page that checks a file and adds it; Get a template, which saves the
/// single-deck template; and the decks the learner added, grouped by the
/// language learned and then the language it is taught from, each with Open
/// and Remove, which asks first and is in the error colour. Sending a deck to
/// the project is retired (#1017): nothing leaves the phone.
class YourDecksPage extends StatefulWidget {
  const YourDecksPage({super.key});

  @override
  State<YourDecksPage> createState() => _YourDecksPageState();
}

class _YourDecksPageState extends State<YourDecksPage> {
  PrivatePackagesController? _private;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_private == null) {
      _private = PrivatePackagesController(AppScope.read(context));
      unawaited(_private!.load());
    }
  }

  @override
  void dispose() {
    _private?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    // Grouped by "language › from native", in the order first met, from the
    // language directory: no unit is read for the page.
    final groups = <(String, String), List<OwnDeck>>{};
    for (final entry in state.ownDecks) {
      groups
          .putIfAbsent((entry.language, entry.native), () => <OwnDeck>[])
          .add(entry);
    }
    return SettingsSectionPage(
      title: l10n.settingsRowDecks,
      listenable: _private,
      builder: (context) => <Widget>[
        // Private language packages (#1017): their own part of the page.
        ..._private!.rows(context),
        GroupedList.settings(
          children: <Widget>[
            GroupedTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: l10n.settingsDecksUpload,
              subtitle: l10n.settingsDecksUploadDesc,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => AppNavigator.openImport(context),
            ),
            GroupedTile(
              leading: const Icon(Icons.description_outlined),
              title: l10n.settingsDecksTemplate,
              // The starter package is only where private languages are.
              subtitle: state.canAddPrivate
                  ? l10n.settingsDecksTemplateDesc
                  : l10n.settingsDecksTemplateDescOnly,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(saveDeckTemplate(context)),
            ),
          ],
        ),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSizes.textInset,
            ),
            child: Text(
              l10n.settingsDecksNone,
              style: settingsHelpStyle(Theme.of(context)),
            ),
          )
        else
          for (final entries in groups.values)
            GroupedList.settings(
              header: l10n.settingsDecksGroup(
                l10n.languageNameOf(
                  entries.first.languageCode,
                  entries.first.language,
                ),
                l10n.languageNameOf(
                  entries.first.nativeCode,
                  entries.first.native,
                ),
              ),
              children: <Widget>[
                for (final entry in entries) _OwnDeck(entry: entry),
              ],
            ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.textInset,
          ),
          child: Text(
            decksAboutText(l10n),
            style: settingsHelpStyle(Theme.of(context)),
          ),
        ),
      ],
    );
  }
}

/// A deck the learner added: its name and size, then Open and Remove.
class _OwnDeck extends StatelessWidget {
  const _OwnDeck({required this.entry});

  final OwnDeck entry;

  Future<void> _remove(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.read(context);
    final name = entry.name;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deckRemoveTitle(name)),
        content: Text(l10n.deckRemoveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.deckRemoveConfirm,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (remove != true || !context.mounted) return;
    showAppSnackBar(context, l10n.deckRemoved(name));
    try {
      await state.removeDeck(entry.id);
    } on Object {
      state.haptics.error();
      rethrow;
    }
    state.haptics.danger();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(entry.name, style: theme.textTheme.titleMedium),
          Text(
            l10n.settingsDecksCards(entry.cards),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: <Widget>[
              TextButton(
                onPressed: () => AppNavigator.openDeck(context, entry.id),
                child: Text(l10n.settingsDecksOpen),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                onPressed: () => _remove(context),
                child: Text(l10n.settingsDecksRemove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
