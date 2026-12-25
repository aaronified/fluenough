import 'package:flutter/material.dart';

import '../../app/features.dart';
import '../../l10n/app_localizations.dart';
import '../theme.dart';
import 'incoming.dart';

/// The interface-language picker (#46): every translation that ships, from
/// `AppLocalizations.supportedLocales`, each by its own name and ISO 639-3
/// code (`localeOwnName`, `localeOwnIso639_3`). Nothing is hard-coded, so a
/// new ARB file adds itself.
///
/// The new-profile screen's "I speak"; the app's own language is chosen on
/// Languages. It is disabled while `Feature.uiLanguage` is incoming; wrap it
/// in the incoming layout its screen uses.
class AppLanguagePicker extends StatelessWidget {
  const AppLanguagePicker({
    super.key,
    this.value,
    required this.onChanged,
    required this.decoration,
  });

  /// The locale shown as chosen. Null shows the interface language in use,
  /// as [current] finds it.
  final Locale? value;

  /// Called with the locale picked. Null here, or `Feature.uiLanguage`
  /// incoming, disables the picker.
  final ValueChanged<Locale?>? onChanged;

  /// The form field's label, border and help.
  final InputDecoration decoration;

  /// The translation that ships closest to the interface language in use:
  /// the same language, or else the first supported locale.
  static Locale current(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    const all = AppLocalizations.supportedLocales;
    return all.firstWhere(
      (l) => l.languageCode == language,
      orElse: () => all.first,
    );
  }

  /// [locale]'s name for itself, such as "English".
  static String ownName(Locale locale) =>
      lookupAppLocalizations(locale).localeOwnName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DropdownButtonFormField<Locale?>(
      initialValue: value ?? current(context),
      isExpanded: true,
      decoration: decoration,
      borderRadius: BorderRadius.circular(AppRadii.field),
      onChanged: isIncoming(context, Feature.uiLanguage) ? null : onChanged,
      items: <DropdownMenuItem<Locale?>>[
        for (final locale in AppLocalizations.supportedLocales)
          DropdownMenuItem<Locale?>(
            value: locale,
            child: Text(
              l10n.settingsAppLanguageOption(
                lookupAppLocalizations(locale).localeOwnName,
                lookupAppLocalizations(locale).localeOwnIso639_3,
              ),
              locale: locale,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
