import 'package:flutter/widgets.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/language_offer.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/font_check.dart';
import '../../core/decks/language_catalog.dart';
import '../../core/decks/script_fonts.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';

/// One language as the Languages page shows it: its entry in
/// `assets/languages.yaml`, and its course where decks exist for it.
@immutable
class LanguageView {
  const LanguageView(this.language, this.course);

  final SpokenLanguage language;

  /// Null where there is no course: Know only.
  final CatalogLanguage? course;

  String get code => language.code;
  String get name => language.name;

  /// [name] in the interface language.
  String nameIn(AppLocalizations l10n) => l10n.languageNameOf(code, name);

  /// Whether Learn is offered: a course has decks to download, and this
  /// app is new enough to read them. The gate is language-level only: a
  /// language's own `min_app` greys the row, while a deck's or a file's
  /// `min_app` does not (the language stays learnable; ADR-0052).
  bool get canLearn => course != null && needsApp == null;

  /// The app version the course needs, when this app is older (ADR-0052).
  String? get needsApp => course?.needsApp;

  /// "Hindustani · हिन्दुस्तानी", the name in the interface language first, or
  /// that name alone where both are the same or the app is in this language:
  /// one spelling is enough then (#2515).
  String titleIn(AppLocalizations l10n) {
    final named = nameIn(l10n);
    return language.ownName.isEmpty ||
            language.ownName == named ||
            l10n.localeName == code
        ? named
        : '$named · ${language.ownName}';
  }

  /// The glyph on the language's tile: the first letter of its own name, or
  /// for a notation its own mark (`ə` for the IPA, `⠃` for braille).
  String get glyph {
    final mark = language.isNotation ? notationGlyphs[language.script] : null;
    if (mark != null) return mark;
    final own = language.ownName.isEmpty ? name : language.ownName;
    return own.characters.first;
  }
}

/// The glyph a notation's script is shown by: the IPA's schwa, and the braille
/// cell of dot 1 and 2, as the courses' icons are (ADR-0041, ADR-0043).
const Map<String, String> notationGlyphs = <String, String>{
  'ipa': 'ə',
  'braille': '⠃',
  'morse': '•',
};

/// The families the app names, in the order the Add a language page lists
/// them; a language with none, or an unknown one, goes last there and shows
/// no family tag in its details (#698).
const List<String> languageFamilies = <String>[
  'indo_aryan',
  'iranian',
  'dravidian',
  'tibeto_burman',
  'austroasiatic',
  'germanic',
  'romance',
  'sinitic',
  'koreanic',
  'japonic',
  'constructed',
  'slavic',
  'hellenic',
  'italic',
  'celtic',
  'uralic',
  'turkic',
  'afroasiatic',
  'austronesian',
  'kra_dai',
  'niger_congo',
  'quechuan',
  'indo_european',
  'isolate',
  'sign',
];

/// Every language of [all] with its course, in [all]'s order.
List<LanguageView> languageViews(AppState state, List<SpokenLanguage> all) {
  final courses = <String, CatalogLanguage>{
    for (final c in state.catalogLanguages(
      ownNames: <String, String>{for (final l in all) l.code: l.ownName},
      noCulture: <String>{
        for (final l in all)
          if (!l.hasCulture) l.code,
      },
    ))
      c.code: c,
  };
  // A language the decks teach has a course only where its decks are named
  // by the index or on the phone.
  return <LanguageView>[
    for (final language in all) LanguageView(language, courses[language.code]),
  ];
}

/// The dialect the app teaches for [language]: named in the list, else
/// "Standard" and its name, in the interface language.
String dialectOf(AppLocalizations l10n, SpokenLanguage language) {
  final dialect = language.dialect;
  return dialect == null
      ? l10n.languagesDialectStandard(
          l10n.languageNameOf(language.code, language.name),
        )
      : l10n.dialectNameOf(language.code, dialect);
}

/// A letter of the scripts with no sample that a language offers beside
/// another, so that their glyph is not the first Latin letter of their name.
const Map<String, String> _unsampledGlyphs = <String, String>{
  'cyrillic': 'Я',
  'shahmukhi': 'ش',
};

/// The glyph of a script's tile: the first letter of its sample, or of its
/// name for a script with no sample.
String scriptGlyph(String script, String name) {
  if (script == 'latin') return 'A';
  if (notationGlyphs[script] ?? _unsampledGlyphs[script] case final mark?) {
    return mark;
  }
  final sample = scriptSamples[script]?.text;
  final text = sample == null || sample.isEmpty ? name : sample;
  return text.isEmpty ? '' : text.characters.first;
}

/// The scripts whose tile glyph is a character that most phones have no
/// font for (sitelen pona's are private-use code points; Brahmi, Kaithi and
/// Meitei Mayek are rare): drawn only in their downloaded font, else as the first
/// letter of the script's name.
const Set<String> fontOnlyGlyphScripts = <String>{
  'sitelen_pona',
  'signwriting',
  'brahmi',
  'kaithi',
  'meitei_mayek',
  'cuneiform',
  'egyptian_hieroglyphs',
  'linear_b',
  'ol_chiki',
};

/// What a script's tile or pill draws, and in which font: the glyph of
/// [scriptGlyph] in the script's downloaded font where one is loaded (a
/// script that shares another's font, Shahmukhi's, takes that one's); else,
/// for a script in [fontOnlyGlyphScripts], the first letter of its [name],
/// so that the phone never draws a box; else the glyph in the phone's font.
({String text, String? family}) scriptGlyphFace(
  BuildContext context,
  String script,
  String name,
) {
  final glyph = scriptGlyph(script, name);
  final fonts = AppScope.maybeRead(context)?.deckDownloads?.fonts;
  final family = fonts?.familyFor(fontScriptFor('', script));
  if (family != null) return (text: glyph, family: family);
  if (fontOnlyGlyphScripts.contains(script) && name.isNotEmpty) {
    return (text: name.characters.first.toUpperCase(), family: null);
  }
  return (text: glyph, family: null);
}

/// The notifier that says a script font was loaded, so that a tile or pill
/// drawn by [scriptGlyphFace] is drawn again, or null without one.
Listenable? scriptFontsOf(BuildContext context) =>
    AppScope.maybeRead(context)?.deckDownloads?.fonts;

/// The letter of [script] on a pill or a slider of a language written in
/// several, in the script's downloaded font once it is loaded. Decoration: a
/// screen reader hears the script's [name] beside it, not the letter.
class ScriptMark extends StatelessWidget {
  const ScriptMark({
    super.key,
    required this.script,
    required this.name,
    this.style,
  });

  final String script;
  final String name;

  /// Over the style around it.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(<Listenable?>[scriptFontsOf(context)]),
    builder: (context, _) {
      final face = scriptGlyphFace(context, script, name);
      return ExcludeSemantics(
        child: Text(
          face.text,
          key: ValueKey<String>('script-mark-$script'),
          style: (style ?? const TextStyle()).copyWith(fontFamily: face.family),
        ),
      );
    },
  );
}
