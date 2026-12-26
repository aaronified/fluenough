/// How the Languages pages name a language: its own name first, then what it
/// is called in the language lessons are explained in and in the app's, and
/// the skills short, with the chips that filter a list by one.
library;

import 'package:flutter/material.dart';

import '../../app/interface_locale.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';

/// The app's own words in [code], where it ships that translation.
AppLocalizations? _translation(String? code) {
  final locale = shippedLocale(code == null ? null : Locale(code));
  return locale == null ? null : lookupAppLocalizations(locale);
}

/// A language the app is translated into, as that translation calls itself,
/// where it is known or explains: "हिंदी", while the course is "हिन्दुस्तानी".
/// Null for the rest.
String? shippedName(String code) => _translation(code)?.localeOwnName;

/// [code]'s name in [explained], the language its lessons are in, where the
/// app is translated into it; else in the interface language.
String nameInLessons(
  AppLocalizations l10n,
  String? explained,
  String code,
  String name,
) => (_translation(explained) ?? l10n).languageNameOf(code, name);

/// [language]'s own name, in the one script lessons practise where there is
/// one, else its name in the interface language.
String ownTitle(
  AppLocalizations l10n,
  SpokenLanguage language, [
  Iterable<SkillKey> practised = const <SkillKey>[],
]) {
  final scripts = <String>{for (final key in practised) ?key.script};
  final own = language.ownNameIn(scripts.length == 1 ? scripts.first : null);
  return own.isEmpty ? l10n.languageNameOf(language.code, language.name) : own;
}

/// The other names of [language], after [ownTitle]: in [explainedIn], the
/// language its lessons are in, and in the interface language, each once.
List<String> otherNames(
  AppLocalizations l10n,
  SpokenLanguage language,
  String own, [
  String? explainedIn,
]) {
  return <String>{
    nameInLessons(l10n, explainedIn, language.code, language.name),
    l10n.languageNameOf(language.code, language.name),
  }.where((name) => name != own).toList();
}

/// The short name of a skill: Understand, Speak, Read, Write or Sign.
String shortSkillName(AppLocalizations l10n, SkillKind kind) => switch (kind) {
  SkillKind.hear => l10n.skillUnderstand,
  SkillKind.speak => l10n.skillSpeak,
  SkillKind.read => l10n.skillRead,
  SkillKind.write => l10n.skillWrite,
  SkillKind.gesture => l10n.skillSign,
};

/// The order the short names are listed in.
const List<SkillKind> skillOrder = <SkillKind>[
  SkillKind.hear,
  SkillKind.speak,
  SkillKind.read,
  SkillKind.write,
  SkillKind.gesture,
];

/// The chips over a long list, "All" and each skill, one chosen at a time;
/// [sign] adds Sign.
class SkillFilter extends StatelessWidget {
  const SkillFilter({
    super.key,
    required this.label,
    required this.sign,
    required this.selected,
    required this.onSelected,
  });

  /// What the chips filter, said above them.
  final String label;
  final bool sign;

  /// Null for "All".
  final SkillKind? selected;
  final ValueChanged<SkillKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget chip(SkillKind? kind, String text) => ChoiceChip(
      key: ValueKey<String>('skill-filter-${kind?.name ?? 'all'}'),
      label: Text(text),
      selected: selected == kind,
      onSelected: (_) => onSelected(kind),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: 8,
            children: <Widget>[
              chip(null, l10n.decksFilterAll),
              for (final kind in skillOrder)
                if (sign || kind != SkillKind.gesture)
                  chip(kind, shortSkillName(l10n, kind)),
            ],
          ),
        ],
      ),
    );
  }
}
