/// "Languages I know" (wiki/Plan-Language-Selection.md): the app's language
/// and the others the learner knows and is not learning, each with its level,
/// and adding one.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/system_bar.dart';
import 'language_names.dart';
import 'language_page.dart';
import 'language_sheets.dart';
import 'language_views.dart';
import 'skill_sliders.dart';
import '../../ui/widgets/fit_title.dart';

/// The languages the learner knows: the app's first, then those listed that
/// no course is learned of, in their order, else by name.
List<LanguageView> knownViews(
  AppState state,
  List<LanguageView> views,
  AppLocalizations l10n,
) {
  final app = state.appLanguageCode;
  final known = <LanguageView>[
    for (final v in views)
      if (!state.skillsOf(v.language).anyLearn &&
          (v.code == app || state.listsLanguage(v.language)))
        v,
  ];
  final spoken = state.settings.spokenLanguages;
  int rank(LanguageView v) {
    if (v.code == app) return -1;
    final i = spoken.indexOf(v.code);
    return i < 0 ? 1 << 20 : i;
  }

  known.sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.nameIn(l10n).compareTo(b.nameIn(l10n));
  });
  return known;
}

/// The skills [standing] has a level in, grouped from the highest level:
/// "Understand, Speak: Well · Read: A little". Empty for none.
String levelsSummary(AppLocalizations l10n, LanguageStanding standing) {
  final groups = <String>[];
  for (var level = SkillLevel.well; level > SkillLevel.notYet; level--) {
    final skills = <String>[
      for (final kind in skillOrder)
        if (standing.levels.entries.any(
          (e) => e.key.kind == kind && e.value == level,
        ))
          shortSkillName(l10n, kind),
    ];
    if (skills.isEmpty) continue;
    groups.add(
      l10n.knownSkillsAt(
        skills.join(l10n.commonListSeparator),
        levelName(l10n, level),
      ),
    );
  }
  return groups.join(' · ');
}

class KnownLanguagesPage extends StatefulWidget {
  const KnownLanguagesPage({super.key, required this.all});

  /// The catalog of languages.
  final List<SpokenLanguage> all;

  @override
  State<KnownLanguagesPage> createState() => _KnownLanguagesPageState();
}

class _KnownLanguagesPageState extends State<KnownLanguagesPage> {
  /// The skill whose languages are shown, or null for all.
  SkillKind? _can;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: FitTitle(l10n.knownTitle)),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: state.settings,
          builder: (context, _) {
            final known = knownViews(
              state,
              languageViews(state, widget.all),
              l10n,
            );
            final app = state.appLanguageCode;
            final standings = <String, LanguageStanding>{
              for (final v in known) v.code: state.standingOf(v.language),
            };
            final can = known.length > 5 ? _can : null;
            final shown = <LanguageView>[
              for (final v in known)
                if (can == null ||
                    standings[v.code]!.levels.entries.any(
                      (e) => e.key.kind == can && e.value > SkillLevel.notYet,
                    ))
                  v,
            ];
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                16,
                8,
                16,
                24,
              ).clearingSystemBar(context),
              children: <Widget>[
                if (known.length > 5)
                  SkillFilter(
                    label: l10n.filterCan,
                    sign: known.any((v) => v.language.isSign),
                    selected: _can,
                    onSelected: (kind) => setState(() => _can = kind),
                  ),
                GroupedList(
                  children: <Widget>[
                    for (final v in shown)
                      _row(context, v, standings[v.code]!, app),
                    if (shown.isEmpty)
                      GroupedTile(title: l10n.learningFilterNone),
                    GroupedTile(
                      key: const ValueKey<String>('known-add'),
                      leading: const Icon(Icons.add),
                      title: l10n.knownAdd,
                      titleColor: theme.colorScheme.primary,
                      onTap: () =>
                          unawaited(showAddKnownSheet(context, widget.all)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.knownAddSub,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    LanguageView view,
    LanguageStanding standing,
    String app,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final own = shippedName(view.code) ?? ownTitle(l10n, view.language);
    final others = otherNames(
      l10n,
      view.language,
      own,
      AppScope.read(context).usualExplaining,
    );
    final levels = levelsSummary(l10n, standing);
    final status = <String>[
      if (view.code == app) l10n.settingsAppLanguage,
      if (levels.isNotEmpty) levels else if (view.code != app) l10n.levelNotYet,
    ].join(' · ');
    return GroupedTile(
      key: ValueKey<String>('known-${view.code}'),
      leading: DeckGlyph(glyph: view.glyph, size: 40),
      title: own,
      subtitleLines: <String>[
        if (others.isNotEmpty) others.join(' · '),
        status,
      ],
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(showLanguagePage(context, widget.all, view)),
    );
  }
}
