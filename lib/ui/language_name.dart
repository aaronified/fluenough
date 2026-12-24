import '../l10n/app_localizations.dart';

/// The names of the language [code], whose English name is [name], in every
/// interface language, for a search: whoever uses the app in one may type a
/// name in another (#2452).
Iterable<String> languageNamesEverywhere(String code, String name) =>
    AppLocalizations.supportedLocales
        .map((locale) => lookupAppLocalizations(locale))
        .map((l10n) => l10n.languageNameOf(code, name));

/// A language or dialect named in the interface language.
///
/// The data (`assets/languages.yaml`, the decks, the dictionaries) names each
/// in English. English shows those names as the data gives them; every other
/// interface language has its own, and keeps the data's for a code it has no
/// name for.
extension LanguageNames on AppLocalizations {
  /// The language [code], whose English name is [name].
  String languageNameOf(String code, String name) =>
      localeName == 'en' ? name : languageName(code, name);

  /// The dialect of the language [code] that is taught, whose English name is
  /// [dialect].
  String dialectNameOf(String code, String dialect) =>
      localeName == 'en' ? dialect : dialectName(code, dialect);

  /// [english], language names by code, in the interface language.
  Map<String, String> languageNamesByCode(Map<String, String> english) =>
      <String, String>{
        for (final MapEntry(key: code, value: name) in english.entries)
          code: languageNameOf(code, name),
      };
}
