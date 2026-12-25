import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/deck_downloads.dart';
import '../../app/features.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/app_language_picker.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/incoming.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/deck_update_controls.dart';
import '../downloads/download_text.dart';
import '../private/private_widgets.dart';
import 'add_language_page.dart';
import 'explaining_sheets.dart';
import 'known_languages_page.dart';
import 'language_names.dart';
import 'language_sheets.dart';
import 'language_views.dart';
import 'languages_menu.dart';
import 'learning_card.dart';
import 'skill_widgets.dart';
import '../../app/language_directory_loader.dart';

/// How many course cards show before "Show all".
const int shownCourses = 5;

/// "Languages" (wiki/Plan-Language-Selection.md, the mockup
/// `language-selection`): the app's language, the usual language lessons are
/// explained in and the languages the learner knows; then a card for each
/// course learned, and the deck updates. Cards above ask about what has
/// changed, and move nothing by themselves.
class LanguagesPage extends StatefulWidget {
  const LanguagesPage({super.key, this.spokenList, this.initialQuery});

  /// A language's name to open Add a language at, its search holding it, as
  /// the deck search's shortcut to a course does (#918), or empty to open it
  /// at every language; null opens the list.
  final String? initialQuery;

  /// The languages of `assets/languages.yaml`, for a test; null reads them
  /// from the asset bundle.
  final List<SpokenLanguage>? spokenList;

  @override
  State<LanguagesPage> createState() => _LanguagesPageState();
}

class _LanguagesPageState extends State<LanguagesPage> {
  List<SpokenLanguage>? _all;
  bool _asked = false;
  bool _queryOpened = false;

  /// "Show all" under Learning was tapped.
  bool _showAll = false;

  /// The skill whose courses are shown while all are, or null for all.
  SkillKind? _practising;

  @override
  void initState() {
    super.initState();
    _all = widget.spokenList;
    if (_all != null) _openQuery();
    final downloads = AppScope.read(context).deckDownloads;
    if (downloads != null && downloads.index == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(downloads.refreshIndex()),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked || _all != null) return;
    _asked = true;
    loadLanguageDirectory(
      DefaultAssetBundle.of(context),
      AppScope.maybeRead(context),
    ).then((list) {
      if (!mounted) return;
      setState(() => _all = list);
      _openQuery();
    }, onError: (Object _) {});
  }

  /// Opens Add a language at [LanguagesPage.initialQuery], once, when the
  /// languages are known (#918).
  void _openQuery() {
    final query = widget.initialQuery;
    if (_queryOpened || query == null) return;
    _queryOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final all = _all;
      if (mounted && all != null) _add(all, query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final all = _all;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.languagesTitle),
        actions: <Widget>[LanguagesMenu(spokenList: all)],
      ),
      body: SafeArea(
        bottom: false,
        child: all == null
            ? const Center(child: CircularProgressIndicator())
            : ListenableBuilder(
                listenable: Listenable.merge(<Listenable?>[
                  state.settings,
                  state.deckDownloads,
                ]),
                builder: (context, _) => _body(context, state, all),
              ),
      ),
    );
  }

  /// The courses learned, the last studied first, then those never studied in
  /// the learner's order.
  List<LanguageView> _learning(AppState state, List<LanguageView> views) {
    final studied = state.progress.parameters.lastStudied;
    final order = state.learningCodes.toList();
    return <LanguageView>[
      for (final v in views)
        if (state.listsLanguage(v.language) &&
            state.skillsOf(v.language).anyLearn)
          v,
    ]..sort((a, b) {
      final x = studied[a.code];
      final y = studied[b.code];
      if (x != null && y != null) return y.compareTo(x);
      if (x != null) return -1;
      if (y != null) return 1;
      return order.indexOf(a.code).compareTo(order.indexOf(b.code));
    });
  }

  Widget _body(BuildContext context, AppState state, List<SpokenLanguage> all) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final views = languageViews(state, all);
    final names = <String, String>{for (final l in all) l.code: l.name};
    final learning = _learning(state, views);
    final known = knownViews(state, views, l10n);
    final downloads = state.deckDownloads;
    final offline =
        downloads != null &&
        ((downloads.indexStatus == IndexStatus.failed &&
                downloads.indexFailure == DeckDownloadFailure.offline) ||
            learning.any(
              (v) => downloads.failureOf(v.code) == DeckDownloadFailure.offline,
            ));
    final made = state.newlyMade;
    final ask = state.appLanguageAsk;
    final usual = explainerName(state, all, state.usualExplaining);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String courses(Iterable<String> codes) =>
        <String>[for (final c in codes) courseName(l10n, state, all, c)]
            .join(l10n.commonListSeparator);

    final filtering = _showAll && learning.length > shownCourses;
    final can = filtering ? _practising : null;
    final matching = <LanguageView>[
      for (final v in learning)
        if (can == null ||
            state.standingOf(v.language).practised.any((k) => k.kind == can))
          v,
    ];
    final shown = _showAll ? matching : matching.take(shownCourses).toList();

    final knownNames = <String>[
      for (final v in known.take(4))
        shippedName(v.code) ?? ownTitle(l10n, v.language),
    ].join(l10n.commonListSeparator);

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        16,
        8,
        16,
        24,
      ).clearingSystemBar(context),
      children: <Widget>[
        if (offline)
          _Note(
            key: const ValueKey<String>('languages-offline'),
            text: l10n.offlineNote,
            warn: true,
          ),
        if (made != null)
          _Note(
            text: l10n.cardUpdate(
              explainerName(state, all, made.to),
              courses(made.courses),
              explainerName(state, all, made.from),
            ),
            actions: <Widget>[
              OutlinedButton(
                key: const ValueKey<String>('card-switch'),
                onPressed: () => _switchTo(state, all, made.to),
                child: Text(
                  l10n.cardSwitch(explainerName(state, all, made.to)),
                ),
              ),
              OutlinedButton(
                key: const ValueKey<String>('card-keep'),
                onPressed: () {
                  state.keepNewlyMade(made);
                  state.haptics.tap();
                },
                child: Text(
                  l10n.explainKeep(explainerName(state, all, made.from)),
                ),
              ),
            ],
          ),
        // The card above already asks about this language.
        if (ask != null && made?.to != ask)
          _Note(
            text: l10n.cardAppMoved(explainerName(state, all, ask), usual),
            actions: <Widget>[
              OutlinedButton(
                key: const ValueKey<String>('card-app-move'),
                onPressed: () => _switchTo(state, all, ask),
                child: Text(l10n.cardAppMove(explainerName(state, all, ask))),
              ),
              OutlinedButton(
                key: const ValueKey<String>('card-app-keep'),
                onPressed: () {
                  state.answerAppLanguage(move: false);
                  state.haptics.tap();
                },
                child: Text(l10n.explainKeep(usual)),
              ),
            ],
          ),
        GroupedList(
          children: <Widget>[
            _HubRow(
              key: const ValueKey<String>('languages-app'),
              icon: Icons.translate,
              label: l10n.settingsAppLanguage,
              value: AppLanguagePicker.ownName(
                AppLanguagePicker.current(context),
              ),
              feature: Feature.uiLanguage,
              onTap: () => unawaited(showAppLanguageSheet(context)),
            ),
            _HubRow(
              key: const ValueKey<String>('languages-usual'),
              icon: Icons.school_outlined,
              label: l10n.explainedIn,
              value: usual,
              sub: l10n.explainTitleSub,
              onTap: () => unawaited(showUsualExplainSheet(context, all: all)),
            ),
            _HubRow(
              key: const ValueKey<String>('languages-known'),
              icon: Icons.check,
              label: l10n.knownTitleCount(known.length),
              value: known.length > 4
                  ? '$knownNames +${known.length - 4}'
                  : knownNames,
              onTap: () => unawaited(
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: '/languages/known'),
                    builder: (_) => KnownLanguagesPage(all: all),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: LanguageSection(
                  text: l10n.languagesSectionLearning(learning.length),
                ),
              ),
            ),
            if (learning.isNotEmpty)
              // hint-ok: shows text
              Semantics(
                container: true,
                button: true,
                label: l10n.languagesAdd,
                excludeSemantics: true,
                onTap: () => _add(all),
                child: FilledButton.tonalIcon(
                  key: const ValueKey<String>('languages-add'),
                  onPressed: () => _add(all),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.searchAdd),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (learning.isEmpty) ...<Widget>[
          Text(l10n.learningNone, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const ValueKey<String>('languages-add'),
              onPressed: () => _add(all),
              icon: const Icon(Icons.add),
              label: Text(l10n.languagesAdd),
            ),
          ),
        ],
        if (learning.length > shownCourses)
          if (_showAll)
            SkillFilter(
              label: l10n.filterPractised,
              sign: learning.any((v) => v.language.isSign),
              selected: _practising,
              onSelected: (kind) => setState(() => _practising = kind),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: Text(l10n.learningRecent, style: muted),
            ),
        for (final view in shown)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: LearningCard(
              key: ValueKey<String>('course-${view.code}'),
              view: view,
              all: all,
            ),
          ),
        if (learning.isNotEmpty && shown.isEmpty)
          Text(l10n.learningFilterNone, style: muted),
        if (learning.length > shownCourses)
          GroupedList(
            children: <Widget>[
              GroupedTile(
                key: const ValueKey<String>('languages-show-all'),
                title: _showAll
                    ? l10n.unitShowFewer
                    : l10n.unitShowAll(learning.length),
                expanded: _showAll,
                titleColor: Theme.of(context).colorScheme.primary,
                trailing: Icon(
                  _showAll ? Icons.expand_less : Icons.expand_more,
                ),
                onTap: () => setState(() => _showAll = !_showAll),
              ),
            ],
          ),
        const SizedBox(height: 16),
        GroupedList(
          children: <Widget>[
            GroupedTile(
              key: const ValueKey<String>('languages-deck-updates'),
              leading: const Icon(Icons.sync),
              title: l10n.deckUpdatesRow,
              subtitle: downloads == null
                  ? l10n.settingsSumDecks(state.ownDeckCount)
                  : deckUpdateStatus(context, downloads, names: names),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(showDeckUpdatesSheet(context, names)),
            ),
          ],
        ),
      ],
    );
  }

  /// Makes [code] the usual language, from one of the cards, with Undo.
  void _switchTo(AppState state, List<SpokenLanguage> all, String code) {
    final l10n = AppLocalizations.of(context)!;
    final undo = state.languageUndo();
    state.chooseUsualExplaining(code);
    showAppSnackBar(
      context,
      l10n.toastExplainedAll(explainerName(state, all, code)),
      actionLabel: l10n.commonUndo,
      onAction: undo,
    );
    state.haptics.select();
  }

  Future<void> _add(List<SpokenLanguage> all, [String? query]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/languages/add'),
          builder: (_) => AddLanguagePage(spokenList: all, initialQuery: query),
        ),
      );
}

/// A card above the settings: what changed or is missing, and what can be
/// done about it.
class _Note extends StatelessWidget {
  const _Note({
    super.key,
    required this.text,
    this.actions = const <Widget>[],
    this.warn = false,
  });

  final String text;
  final List<Widget> actions;

  /// In the Learn yellow: something is not working. Otherwise tinted: a
  /// card that asks for a choice.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = ModeColors.of(context).pillLearn;
    final ink = warn ? colors.onContainer : scheme.onSecondaryContainer;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Material(
        color: warn ? colors.container : scheme.secondaryContainer,
        shape: AppCards.shape(scheme),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium!.copyWith(color: ink),
                ),
              ),
              const SizedBox(height: 4),
              if (actions.isNotEmpty)
                OutlinedButtonTheme(
                  data: OutlinedButtonThemeData(
                    style: theme.outlinedButtonTheme.style!.copyWith(
                      foregroundColor: WidgetStatePropertyAll<Color>(ink),
                      side: WidgetStatePropertyAll<BorderSide>(
                        BorderSide(color: ink),
                      ),
                    ),
                  ),
                  child: Wrap(spacing: 8, runSpacing: 4, children: actions),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the three rows at the top: [label] in small muted letters, [value]
/// under it, [sub] under that where there is one, and a chevron.
class _HubRow extends StatelessWidget {
  const _HubRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.sub,
    this.feature,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? sub;
  final Feature? feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    if (feature case final f? when isIncoming(context, f)) {
      return GroupedTile(leading: Icon(icon), title: label, feature: f);
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        // hint-ok: shows text
        child: InkWell(
          onTap: () {
            onTap();
            AppScope.read(context).haptics.tap();
          },
          child: Padding(
            padding: GroupedTile.defaultPadding,
            child: Row(
              children: <Widget>[
                Icon(icon, color: scheme.onSurfaceVariant),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(label, style: small),
                      Text(
                        value,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (sub case final line?) Text(line, style: small),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A heading of the list, "Learning · 2" or "Know · 3". Public for the first
/// launch, which lists the languages the same way.
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12, bottom: 2),
      child: WholeWords(
        child: Text(
          text,
          style: theme.textTheme.titleSmall!.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// One language of the list: its tile and names, the dialect where it is
/// spoken, its four skills as read-only chips (one for each script of Read
/// and Write), and for a language learned its minutes a day and size.
class LanguageRow extends StatelessWidget {
  const LanguageRow({
    super.key,
    required this.view,
    required this.skills,
    required this.onTap,
  });

  final LanguageView view;
  final LanguageSkills skills;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final downloads = state.deckDownloads;
    final scripts = state.skillScripts(view.language);
    final found = state.levelFound(view.code);
    final learns = skills.anyLearn;
    final speaks =
        !view.language.isSign && skills.spokenLevel != SpokenLevel.leave;
    final hasDecks = downloads?.hasDecks(view.code) ?? false;
    final progress = downloads?.progressOf(view.code);
    final pending =
        hasDecks &&
        !learns &&
        state.settings.languageSkillsOf(view.code) != null &&
        !state.reviewsLanguage(view.code);
    final dialect =
        !view.language.scriptOnly && !view.language.isNotation && speaks
        ? dialectOf(l10n, view.language)
        : null;
    final size = downloads == null ? 0 : downloads.sizeOnPhone(view.code);
    // hint-ok: shows text
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: <Widget>[
                  ExcludeSemantics(
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: learns
                            ? scheme.primaryContainer
                            : scheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        view.glyph,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1,
                          color: learns
                              ? scheme.onPrimaryContainer
                              : scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        WholeWords(
                          child: Text(
                            view.titleIn(l10n),
                            style: theme.textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (dialect != null)
                          Text(
                            dialect,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        PrivateLanguageTag(language: view.language),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48),
              child: Wrap(
                spacing: 5,
                runSpacing: 4,
                children: <Widget>[
                  if (view.language.isSign) _gestureChip(context, found),
                  if (!view.language.isSign && !view.language.scriptOnly)
                    _spokenChip(context, found),
                  for (final script in scripts)
                    _scriptChip(context, script, found),
                ],
              ),
            ),
            if (progress != null && learns)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 48, top: 6),
                child: LinearProgressIndicator(
                  value: progress.total == 0
                      ? null
                      : progress.done / progress.total,
                ),
              )
            else if (learns)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 48, top: 4),
                child: Wrap(
                  spacing: 12,
                  children: <Widget>[
                    _Meta(
                      icon: Icons.timer_outlined,
                      text: l10n.minutesValue(
                        state.settings.dailyMinutesFor(view.code),
                      ),
                    ),
                    if (size > 0)
                      _Meta(
                        icon: Icons.smartphone,
                        text: formatSize(l10n, size),
                      ),
                  ],
                ),
              ),
            if (learns && downloads?.failureOf(view.code) != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 48, top: 2),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        downloadFailureText(
                          l10n,
                          downloads!.failureOf(view.code),
                        ),
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          unawaited(state.downloadLanguage(view.code)),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
            if (pending)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 48, top: 4),
                child: Text(
                  l10n.languagesDecksRemoved,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _covered(SkillState know, bool found) =>
      know == SkillState.know &&
      levelCovers(
        levelFound: found,
        taught: view.canLearn,
        english: view.code == englishCode,
      );

  /// The one chip of a sign language's Gestures skill: its own icon, with the
  /// tick once known.
  Widget _gestureChip(BuildContext context, bool found) {
    final l10n = AppLocalizations.of(context)!;
    final st = skills.stateOf(const SkillKey(SkillKind.gesture));
    final covered = _covered(st, found);
    final name = l10n.languagesSkillGestures;
    return SkillBadge(
      kind: SkillKind.gesture,
      mark: markOf(st, covered: covered),
      name: name,
    );
  }

  /// The one chip of Speak and Hear: the ear alone at Hear, with the
  /// microphone at Hear and Speak.
  Widget _spokenChip(BuildContext context, bool found) {
    final l10n = AppLocalizations.of(context)!;
    final level = skills.spokenLevel;
    final covered = _covered(
      level.isKnow ? SkillState.know : SkillState.leave,
      found,
    );
    final name = l10n.languagesSkillSpoken;
    return SkillBadge(
      kind: SkillKind.hear,
      combined: true,
      mark: spokenMarkOf(level, covered: covered),
      name: name,
      richIcons: true,
    );
  }

  /// The one chip of a script's Read and Write: the eye alone at Read, with the
  /// keyboard at Read and Write.
  Widget _scriptChip(BuildContext context, String script, bool found) {
    final l10n = AppLocalizations.of(context)!;
    final level = skills.scriptLevelOf(script);
    final covered = _covered(
      level.isKnow ? SkillState.know : SkillState.leave,
      found,
    );
    final name = scriptPillName(l10n, script, view.nameIn(l10n));
    // The glyph is drawn again once the script's font is loaded.
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[scriptFontsOf(context)]),
      builder: (context, _) {
        final face = scriptGlyphFace(
          context,
          script,
          l10n.scriptNameOr(script, view.nameIn(l10n)),
        );
        return SkillBadge(
          kind: SkillKind.read,
          mark: scriptMarkOf(level, covered: covered),
          name: name,
          combined: true,
          richIcons: true,
          glyph: face.text,
          glyphFamily: face.family,
        );
      },
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 4),
        Text(text, style: theme.textTheme.bodyMedium!.copyWith(color: color)),
      ],
    );
  }
}
