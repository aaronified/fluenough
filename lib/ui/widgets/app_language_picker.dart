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
/// Settings' App language row and the new-profile screen's "I speak" are
/// this one list. Settings' row also offers [followPhone], as its first
/// entry. It is disabled while `Feature.uiLanguage` is incoming; wrap it in
/// the incoming layout its screen uses.
class AppLanguagePicker extends StatelessWidget {
  const AppLanguagePicker({
    super.key,
    this.value,
    required this.onChanged,
    this.decoration,
    this.fullWidth = false,
    this.followPhone = false,
  });

  /// The locale shown as chosen. Null shows the interface language in use,
  /// as [current] finds it, or, with [followPhone], "Phone language".
  final Locale? value;

  /// Called with the locale picked, null for "Phone language". Null here, or
  /// `Feature.uiLanguage` incoming, disables the picker.
  final ValueChanged<Locale?>? onChanged;

  /// Whether the first entry follows the phone's own language
  /// (`appLanguageSystem`).
  final bool followPhone;

  /// Null draws the compact outlined box at the end of a Settings row, 45%
  /// of the screen wide. Otherwise a form field as wide as it is given, with
  /// this decoration: its label, border and help.
  final InputDecoration? decoration;

  /// Whether the compact box takes the width it is given, for a row that
  /// puts it under its title at large text, instead of 45% of the screen.
  final bool fullWidth;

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

  /// The translation that ships for [locale]'s language, or null when there
  /// is none, or [locale] is null.
  static Locale? supported(Locale? locale) => AppLocalizations.supportedLocales
      .where((l) => l.languageCode == locale?.languageCode)
      .firstOrNull;

  /// [locale]'s name for itself, such as "English".
  static String ownName(Locale locale) =>
      lookupAppLocalizations(locale).localeOwnName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A stored language that no longer ships follows the phone.
    final chosen = followPhone ? supported(value) : value ?? current(context);
    final picked = isIncoming(context, Feature.uiLanguage) ? null : onChanged;
    final items = <DropdownMenuItem<Locale?>>[
      if (followPhone)
        DropdownMenuItem<Locale?>(
          child: Text(
            l10n.appLanguageSystem,
            overflow: TextOverflow.ellipsis,
          ),
        ),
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
    ];

    final field = decoration;
    if (field != null) {
      return DropdownButtonFormField<Locale?>(
        initialValue: chosen,
        isExpanded: true,
        decoration: field,
        borderRadius: BorderRadius.circular(AppRadii.field),
        onChanged: picked,
        items: items,
      );
    }

    return SizedBox(
      width: fullWidth
          ? double.infinity
          : MediaQuery.sizeOf(context).width * 0.45,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.compactButton),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Locale?>(
            value: chosen,
            isExpanded: true,
            borderRadius: BorderRadius.circular(AppRadii.chip),
            onChanged: picked,
            items: items,
          ),
        ),
      ),
    );
  }
}
