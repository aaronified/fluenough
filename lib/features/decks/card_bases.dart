import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../core/decks/script_fonts.dart' show privateUseScripts;
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/target_text.dart';

/// One of a card's base words as a card shows it (#410): the base, its
/// reading and its meaning in the learner's language.
///
/// [word] is the word as it stands in the card's target, the key a layer
/// gives an inline base's meaning by; [inline] says whether the base is
/// written in full on the card, or taught by the card [ref] names, whose
/// target, reading and meaning these are.
typedef ShownBase = ({
  String word,
  String base,
  String? reading,
  String? meaning,
  bool inline,
  String? ref,
});

/// [card]'s base words as its face shows them, in order: each written in
/// full with its own meaning, or by ref as the card [find] finds for its id
/// teaches it. A ref to a card that is not on the phone, or to [card]
/// itself, is left out, and a base shown once is not shown again.
///
/// That last is for the line alone: two words of the target with the same
/// base and meaning, such as two forms of one verb, read as one base. A
/// reviewer can still suggest a meaning for each of them, as "Suggest a
/// change" offers every base written in full, by its
/// word.
List<ShownBase> shownBases(Card card, Card? Function(String id) find) {
  final seen = <String>{};
  final out = <ShownBase>[];
  for (final b in card.bases) {
    final ShownBase shown;
    final base = b.base;
    final ref = b.ref;
    if (base != null && base.trim().isNotEmpty) {
      shown = (
        word: b.word,
        base: base,
        reading: b.reading,
        meaning: _text(b.meaning),
        inline: true,
        ref: null,
      );
    } else if (ref != null && ref != card.id) {
      final taught = find(ref);
      if (taught == null) continue;
      shown = (
        word: b.word,
        base: taught.target,
        reading: taught.reading,
        meaning: _text(taught.native),
        inline: false,
        ref: ref,
      );
    } else {
      continue;
    }
    if (seen.add('${shown.base}\u0000${shown.meaning}')) out.add(shown);
  }
  return out;
}

String? _text(String? text) =>
    text == null || text.trim().isEmpty ? null : text.trim();

/// Finds a card a base names by its id: from a deck of [language] taught
/// from [native] first, so that its meaning is in the learner's language,
/// then from any deck of [language].
Card? Function(String id) baseFinder(
  AppState state, {
  required String language,
  String? native,
}) => (id) {
  Card? other;
  for (final entry in state.decksOf(language)) {
    if (entry.language.code != language) continue;
    for (final c in entry.cards) {
      if (c.id != id) continue;
      if (native == null || entry.deck.native.code == native) return c;
      other ??= c;
    }
  }
  return other;
};

/// [card]'s base words, found as [baseFinder] finds them for the deck that
/// holds it, each written in the script the learner reads ([baseShown]).
List<ShownBase> basesOf(AppState state, Card card, LanguageInfo language) {
  if (card.bases.isEmpty) return const <ShownBase>[];
  final find = baseFinder(
    state,
    language: language.code,
    native: state.deckOf(card)?.deck.native.code,
  );
  return <ShownBase>[
    for (final base in shownBases(card, find))
      baseShown(state, base, language, find: find),
  ];
}

/// [base] in the script [language]'s text is shown in to the learner (#2418):
/// as the card that teaches it spells it, else as another card of the course
/// with the same word does, else its reading alone, since the spelling it has
/// is one they do not read. Unchanged where they read [language]'s own script,
/// and where nothing better is known.
ShownBase baseShown(
  AppState state,
  ShownBase base,
  LanguageInfo language, {
  required Card? Function(String id) find,
}) {
  final spelled = spellingShown(
    state,
    base.base,
    language,
    card: base.ref == null ? null : find(base.ref!),
  );
  final reading = base.reading;
  final text = spelled ?? reading;
  if (text == null || text == base.base) return base;
  return (
    word: base.word,
    base: text,
    reading: spelled == null ? null : reading,
    meaning: base.meaning,
    inline: base.inline,
    ref: base.ref,
  );
}

/// [word], written in [language]'s own script, in the script the learner
/// reads: as [card], the one that teaches it, or else the first card of the
/// course that is this word, spells it. [word] itself where they read
/// [language]'s own; null where no card spells it for them.
String? spellingShown(
  AppState state,
  String word,
  LanguageInfo language, {
  Card? card,
}) {
  final script = state.languageShown(language).script;
  // Glyphs of a private-use script need a font that may not be there yet.
  if (script == language.script || privateUseScripts.contains(script)) {
    return word;
  }
  String? of(Card c, LanguageInfo own) =>
      c.target != word ? null : c.targetIn(script, firstScript: own.script);
  if (card != null) {
    if (of(card, state.deckOf(card)?.language ?? language) case final text?) {
      return text;
    }
  }
  for (final entry in state.decksOf(language.code)) {
    if (entry.language.code != language.code) continue;
    for (final c in entry.cards) {
      if (of(c, entry.language) case final text?) return text;
    }
  }
  return null;
}

/// One base as its line says it: "जाना (jānā) · to go", its reading only
/// where [reading] is true.
String baseText(AppLocalizations l10n, ShownBase base, {bool reading = true}) {
  final r = reading ? base.reading : null;
  final meaning = base.meaning;
  return switch ((r, meaning)) {
    (null, null) => base.base,
    (final r?, null) => l10n.cardBaseReading(base.base, r),
    (null, final m?) => l10n.cardBase(base.base, m),
    (final r?, final m?) => l10n.cardBaseReadingMeaning(base.base, r, m),
  };
}

/// A card's base words on one line, under its meaning and notes:
/// "Base: जाना (jānā) · to go", or "Bases: …" for several, the bases in the
/// language's own font. Nothing for a card without bases.
///
/// One line, small and muted, so that it does not crowd a drill's card; it
/// wraps when it must. [reading] says whether the bases' readings show.
class BaseLine extends StatelessWidget {
  const BaseLine({
    super.key,
    required this.bases,
    required this.language,
    this.reading = true,
    this.fontSize,
  });

  final List<ShownBase> bases;
  final LanguageInfo language;
  final bool reading;

  /// The text's size, or null for the theme's body size.
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    if (bases.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final parts = <String>[
      for (final b in bases) baseText(l10n, b, reading: reading),
    ];
    final list = parts.skip(1).fold(parts.first, l10n.cardBasesJoin);
    return Text.rich(
      quotingTarget(l10n.cardBases(bases.length, list), <String>[
        for (final b in bases) b.base,
      ], AppScope.maybeRead(context)?.languageShown(language) ?? language),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium!.copyWith(
        fontSize: fontSize,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
