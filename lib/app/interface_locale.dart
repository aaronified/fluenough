import 'dart:ui' show Locale;

import 'package:flutter/widgets.dart' show basicLocaleListResolution;

import '../l10n/app_localizations.dart';

/// The translation that ships for [locale]'s language, or null when there is
/// none, or [locale] is null.
Locale? shippedLocale(Locale? locale) => AppLocalizations.supportedLocales
    .where((l) => l.languageCode == locale?.languageCode)
    .firstOrNull;

/// The interface language in use where no screen is there to ask: the one
/// the learner [chosen], when this build ships it, else the [phone]'s, from
/// its whole list of languages, resolved as the app's screens resolve it.
Locale interfaceLocale(Locale? chosen, List<Locale> phone) =>
    shippedLocale(chosen) ??
    basicLocaleListResolution(phone, AppLocalizations.supportedLocales);
