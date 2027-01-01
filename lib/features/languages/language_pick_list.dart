import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/learner_reading.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/language_catalog.dart' show B1Progress, CatalogNative;
import '../../core/languages/explaining.dart';
import '../../core/languages/language_finder.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/app_update_needed.dart';
import '../downloads/download_text.dart';
import '../private/private_widgets.dart';
import 'explaining_sheets.dart';
import 'finder_filters_sheet.dart';
import 'language_views.dart';
import 'verification_mark.dart';

/// How many languages the list shows before "Show all of them", and how many
/// of a search's matches.
const int finderListRows = 12;
const int finderSearchRows = 20;

/// What a chip keeps free around its label, both sides together: its padding
/// and its label's, 8 each at each side, and a little to spare for its border.
const double _chipPadding = 36;

/// The finder a learner picks a language from, shared by the Add a language
/// page and the first launch (wiki/Plan-Language-Selection.md, slice 5, the
/// approved mockup `language-selection.html`, in git history).
///
/// A search, then a "Filters" chip with one chip for each filter that is on,
/// which takes it off; then how many languages there are and in what order,
/// and the languages in one group of rows. A search ignores the filters.
/// "Explained in: A language I read" is on as the page opens where the
/// learner reads one, and what it hides is counted, with "Show them".
///
/// A row has the language's name in its own script, then its name in the
/// language lessons are explained in and in the app's; how far its course is
/// written, its size and what explains it; and its verification flag. A
/// language with no course is listed with "Coming soon" and cannot be picked,
/// and a course this app is too old to read says which app version it needs.
/// The app's language, written in one script, is not listed: the learner knows
/// it (owner, 2026-12-27).
///
/// A [ListView], so it fills the space it is given; the page around it owns
/// the title and what a pick does ([onPick]). The filters are its state, so
/// leaving the page resets them.
class LanguagePickList extends StatefulWidget {
  const LanguagePickList({
    super.key,
    required this.views,
    required this.onPick,
    required this.isAdded,
    this.initialQuery,
    this.opensAdded = false,
    this.below,
    this.keep,
    this.reading,
    this.header = const <Widget>[],
  });

  /// Every language, with its course where there is one, in the order of
  /// `assets/languages.yaml`.
  final List<LanguageView> views;

  /// Called with the language a tap picked; not called for one with no course,
  /// nor for a course this app is too old to read, whose row opens the app's
  /// download instead.
  final void Function(LanguageView view) onPick;

  /// Whether [view] is picked already: learned on the Add page, chosen in the
  /// first launch.
  final bool Function(LanguageView view) isAdded;

  /// What the search holds on opening, such as a course's name (#918).
  final String? initialQuery;

  /// Whether an added language says "Learning" and opens its page, as on the
  /// Add page, rather than showing a tick, as in the first launch.
  final bool opensAdded;

  /// What is shown under [view]'s row, such as a question about it, or null.
  final Widget? Function(LanguageView view)? below;

  /// The code of a language whose row stays in the list, such as one with a
  /// question open.
  final String? keep;

  /// What the list reads about the learner: setup's answers so far; null for
  /// what is saved.
  final LearnerReading? reading;

  /// What scrolls above the search, such as a step's question.
  final List<Widget> header;

  @override
  State<LanguagePickList> createState() => _LanguagePickListState();
}

class _LanguagePickListState extends State<LanguagePickList> {
  late final TextEditingController _search = TextEditingController(
    text: widget.initialQuery,
  );

  /// The filters the learner set; null while they are what the list opens
  /// with ([initialFilters]), which follows what the learner reads.
  FinderFilters? _chosen;

  /// "Show all of them" was tapped.
  bool _more = false;

  /// The search as last built, so that only a change to it folds the list.
  late String _query = _search.text.trim();

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final query = _search.text.trim();
      if (query == _query) return;
      setState(() {
        _query = query;
        _more = false;
      });
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SpokenLanguage> get _all => <SpokenLanguage>[
    for (final v in widget.views) v.language,
  ];

  LearnerReading? _learner(AppState? state) =>
      widget.reading ?? (state == null ? null : SavedReading(state));

  /// The languages [view]'s course is made in.
  Set<String> _offered(AppState? state, LanguageView view) => <String>{
    for (final native in view.course?.natives ?? const <CatalogNative>[])
      native.code,
    for (final option in state?.madeIn(view.code) ?? const <NativeOption>[])
      option.native.code,
  };

  /// What explains [view]'s course, or would once taken up.
  String? _explains(AppState? state, LanguageView view) =>
      state == null || view.course == null
      ? null
      : _learner(state)!.explaining(view.code, _offered(state, view));

  /// How much of [view]'s course is written, as the learner would take it.
  B1Progress? _progress(AppState? state, LanguageView view) =>
      view.course?.progressFor(
        _learner(state)?.spokenLanguages ?? const <String>[],
        native: _explains(state, view),
      );

  /// What [view]'s download takes, its course and the fonts still to come.
  int _bytes(AppState? state, LanguageView view) {
    final size = view.course?.size ?? 0;
    return size == 0
        ? 0
        : size + (state?.deckDownloads?.fontBytesToFetch(view.code) ?? 0);
  }

  /// Whether [view] is the app's language in its one script, which there is
  /// nothing to learn of.
  bool _known(AppState? state, LanguageView view) =>
      view.code == (_learner(state)?.appLanguageCode ?? englishCode) &&
      view.language.scripts.length < 2;

  List<FinderEntry> _entries(AppLocalizations l10n, AppState? state) =>
      <FinderEntry>[
        for (final view in widget.views)
          if (!_known(state, view))
            FinderEntry(
              language: view.language,
              shownName: view.nameIn(l10n),
              names: languageNamesEverywhere(view.code, view.name),
              explainedIn: view.course == null
                  ? null
                  : (_offered(state, view)..remove(view.code)),
              ready: view.language.isNotation || view.language.isSign
                  ? 0
                  : _progress(state, view)?.builtLevel ?? 0,
              onPhone:
                  state != null &&
                  ((state.deckDownloads?.hasDecks(view.code) ?? false) ||
                      state.nativesOnPhone(view.code).isNotEmpty),
            ),
      ];

  /// What the learner reads and knows, for the filters.
  FinderReader _reader(AppState? state) {
    final learner = _learner(state);
    if (learner == null) return FinderReader(reads: (_) => false);
    final app = learner.appLanguageCode;
    final scripts = <String>{if (assumesEnglish(app)) latinScript};
    final families = <String>{};
    for (final view in widget.views) {
      final language = view.language;
      final code = language.code;
      if (code == app) {
        if (language.script case final script?) scripts.add(script);
      }
      scripts.addAll(language.scriptsReadIn(learner.scriptsRead) ?? const []);
      for (final MapEntry(:key, :value)
          in (learner.languageLevelsOf(code) ?? const <String, int>{})
              .entries) {
        final skill = SkillKey.parse(key);
        if (skill?.kind == SkillKind.read && value >= SkillLevel.getBy) {
          scripts.add(skill!.script!);
        }
      }
      final known =
          code == app ||
          (learner.spokenLanguages.contains(code) &&
              !learner.learningCodes.contains(code));
      final family = language.family;
      // Invented languages and isolates are kin to none.
      if (known &&
          family != null &&
          family != 'constructed' &&
          family != 'isolate') {
        families.add(family);
      }
    }
    return FinderReader(
      reads: (code) =>
          code == app ||
          (learner.readLevelOf(code) ?? ReadLevel.notYet) >= ReadLevel.getBy,
      readScripts: scripts,
      knownFamilies: families,
      usual: learner.usualExplaining,
    );
  }

  /// The choices of "Explained in": a language I read, then each language a
  /// course is explained in, the app's and English first, then any.
  List<(String, String)> _explainedChoices(
    AppLocalizations l10n,
    AppState? state,
    List<FinderEntry> entries,
  ) {
    String name(String code) =>
        state == null ? code : explainerName(state, _all, code);
    final app = _learner(state)?.appLanguageCode;
    int rank(String code) => code == app
        ? 0
        : code == englishCode
        ? 1
        : 2;
    final codes = <String>{for (final e in entries) ...?e.explainedIn}.toList()
      ..sort((a, b) {
        final by = rank(a).compareTo(rank(b));
        return by != 0 ? by : name(a).compareTo(name(b));
      });
    return <(String, String)>[
      (explainedInMine, l10n.filterMine),
      for (final code in codes) (code, name(code)),
      (explainedInAny, l10n.filterAny),
    ];
  }

  /// What the chip of [filter], which is on, says of its value.
  String _chipText(
    AppLocalizations l10n,
    AppState? state,
    FinderFilters filters,
    FinderFilter filter,
  ) {
    final value = switch (filter) {
      FinderFilter.explained =>
        filters.explained == explainedInMine
            ? l10n.filterMine
            : state == null
            ? filters.explained
            : explainerName(state, _all, filters.explained),
      FinderFilter.ready => finderReadyName(l10n, filters.ready),
      FinderFilter.script => finderScriptName(l10n, filters.script),
      FinderFilter.region => finderRegionName(l10n, filters.region),
      FinderFilter.kind => finderKindName(l10n, filters.kind),
      FinderFilter.onPhone => null,
    };
    final name = finderFilterName(l10n, filter);
    return value == null ? name : '$name: $value';
  }

  void _set(FinderFilters? filters) => setState(() {
    _chosen = filters;
    _more = false;
  });

  Future<void> _openFilters(FinderFilters filters) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.maybeRead(context);
    final entries = _entries(l10n, state);
    final reader = _reader(state);
    return showFinderFilters(
      context,
      filters: filters,
      explained: _explainedChoices(l10n, state, entries),
      count: (f) => finderResults(entries, f, reader).length,
      onChanged: _set,
      onClear: () {
        _set(null);
        return initialFilters(entries, reader);
      },
    );
  }

  /// What a tap on [view] does: picks it, or opens the app's download for a
  /// course this app is too old to read.
  void _pick(LanguageView view) {
    final haptics = AppScope.maybeRead(context)?.haptics;
    if (view.needsApp == null) {
      widget.onPick(view);
    } else {
      openAppUpdate(context);
    }
    haptics?.tap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.maybeRead(context);
    final searching = _query.isNotEmpty;
    final entries = _entries(l10n, state);
    final reader = _reader(state);
    final filters = _chosen ?? initialFilters(entries, reader);
    var results = searching
        ? finderSearch(entries, _query)
        : finderResults(entries, filters, reader);
    final count = results.length;
    final limit = searching ? finderSearchRows : finderListRows;
    if (widget.keep case final keep?
        when !results.take(_more ? count : limit).any((e) => e.code == keep)) {
      results = <FinderEntry>[
        ...entries.where((e) => e.code == keep),
        ...results.where((e) => e.code != keep),
      ];
    }
    final shown = _more ? results : results.take(limit).toList();
    final hidden = searching ? 0 : finderHiddenCount(entries, filters, reader);
    final views = <String, LanguageView>{
      for (final v in widget.views) v.code: v,
    };
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    // Every side of the list is padded by its children.
    Widget pad(Widget child) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: child,
    );
    return ListView(
      padding: EdgeInsetsDirectional.only(
        top: 8,
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: <Widget>[
        ...widget.header,
        pad(_searchBar(l10n)),
        // Kept in place while searching, so that the search keeps its focus.
        pad(searching ? const SizedBox.shrink() : _chips(l10n, state, filters)),
        if (count > 0)
          pad(
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  <String>[
                    l10n.finderCount(count),
                    if (!searching) finderOrderName(l10n, filters.order),
                  ].join(' · '),
                  style: muted,
                ),
              ),
            ),
          ),
        if (hidden > 0) pad(_hiddenNote(l10n, hidden, filters)),
        if (count == 0 && searching)
          pad(_empty(l10n.finderNoName(_query), l10n.finderTryOther))
        else if (count == 0)
          pad(
            _empty(
              l10n.finderNone,
              l10n.finderWithout(
                finderResults(
                  entries,
                  initialFilters(entries, reader),
                  reader,
                ).length,
              ),
              action: FilledButton.tonal(
                key: const ValueKey<String>('finder-clear'),
                onPressed: () => _set(null),
                child: Text(l10n.finderClear, textAlign: TextAlign.center),
              ),
            ),
          ),
        if (shown.isNotEmpty)
          pad(
            GroupedList(
              children: <Widget>[
                for (final entry in shown)
                  _row(context, state, views[entry.code]!),
                if (results.length > shown.length)
                  GroupedTile(
                    key: const ValueKey<String>('finder-more'),
                    title: l10n.finderShow(results.length),
                    titleColor: scheme.primary,
                    onTap: () => setState(() => _more = true),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _searchBar(AppLocalizations l10n) {
    final theme = Theme.of(context);
    // One screen-reader node, the bar's full height, named by its hint even
    // once the hint gives way to a search.
    return MergeSemantics(
      child: Semantics(
        label: _query.isEmpty ? null : l10n.languagesAddSearch,
        child: Theme(
          // A long hint keeps its last word, the verb in Tamil (#2461).
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              hintMaxLines: 2,
            ),
          ),
          child: SearchBar(
            key: const ValueKey<String>('languages-add-search'),
            controller: _search,
            hintText: l10n.languagesAddSearch,
            elevation: const WidgetStatePropertyAll<double>(0),
            constraints: const BoxConstraints(minHeight: 52),
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              EdgeInsetsDirectional.symmetric(horizontal: 16),
            ),
            leading: const Icon(Icons.search),
          ),
        ),
      ),
    );
  }

  /// "Filters", then each filter that is on, which a tap takes off.
  Widget _chips(AppLocalizations l10n, AppState? state, FinderFilters filters) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8),
      child: LayoutBuilder(
        builder: (context, box) => _chipWrap(l10n, state, filters, box),
      ),
    );
  }

  /// The chips of [_chips], in the width of [box].
  Widget _chipWrap(
    AppLocalizations l10n,
    AppState? state,
    FinderFilters filters,
    BoxConstraints box,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = theme.textTheme.labelLarge!;
    // A chip measures its label unbounded first and keeps that height when
    // the label then has to wrap further, which cuts the last line off. So
    // the label is never wider than a chip as wide as the row can hold: the
    // row less the chip's own padding at both sides.
    final labelWidth = box.maxWidth.isFinite && box.maxWidth > _chipPadding
        ? box.maxWidth - _chipPadding
        : double.infinity;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        ActionChip(
          key: const ValueKey<String>('finder-filters'),
          avatar: Icon(Icons.tune, color: scheme.primary),
          label: Text(l10n.finderFilters),
          labelStyle: label.copyWith(color: scheme.primary),
          side: BorderSide(color: scheme.primary),
          onPressed: () => _openFilters(filters),
        ),
        for (final filter in filters.active)
          ActionChip(
            key: ValueKey<String>('finder-chip-${filter.name}'),
            tooltip: l10n.searchChipRemove(
              _chipText(l10n, state, filters, filter),
            ),
            color: WidgetStatePropertyAll<Color>(scheme.secondaryContainer),
            side: BorderSide(color: scheme.secondaryContainer),
            labelStyle: label.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
            label: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: labelWidth),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      _chipText(l10n, state, filters, filter),
                      softWrap: true,
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.close,
                    size: 18,
                    color: scheme.onSecondaryContainer,
                  ),
                ],
              ),
            ),
            onPressed: () => _set(filters.without(filter)),
          ),
      ],
    );
  }

  /// What "Explained in" hides, and the way to show it.
  Widget _hiddenNote(AppLocalizations l10n, int hidden, FinderFilters filters) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Material(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8),
          child: Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                l10n.finderHidden(hidden),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
              ActionChip(
                key: const ValueKey<String>('finder-show-hidden'),
                label: Text(l10n.finderShowHidden),
                onPressed: () => _set(filters.without(FinderFilter.explained)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Nothing found: what happened, what to try, and a way out.
  Widget _empty(String title, String body, {Widget? action}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
      child: Semantics(
        liveRegion: true,
        child: Column(
          children: <Widget>[
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...<Widget>[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }

  /// How far [view]'s course is written, or null for a script or a sign
  /// language, which has no levels.
  String? _readyLine(
    AppLocalizations l10n,
    AppState? state,
    LanguageView view,
  ) {
    final language = view.language;
    if (language.isNotation || language.isSign) return null;
    final progress = _progress(state, view);
    if (progress == null) return null;
    return switch (progress.builtLevel) {
      3 => l10n.readyB1,
      2 => l10n.readyA2,
      1 => l10n.readyA1,
      _ =>
        progress.levels.isNotEmpty && progress.levels.first > 0
            ? l10n.languagesTileStatusBeginner
            : l10n.readyFirstWords,
    };
  }

  /// The language's names: its own, in the script practised where there are
  /// several, then its name in the language lessons are explained in and in
  /// the app's.
  (String, String) _names(
    AppLocalizations l10n,
    AppState? state,
    LanguageView view,
    String? explains,
  ) {
    final language = view.language;
    final learner = _learner(state);
    final scripts = <String>{
      if (learner != null && learner.learningCodes.contains(view.code))
        for (final key in learner.practisedOf(language)) ?key.script,
    };
    final own = language.ownNameIn(scripts.length == 1 ? scripts.first : null);
    final main = own.isEmpty ? view.nameIn(l10n) : own;
    final others = <String>{
      for (final locale in AppLocalizations.supportedLocales)
        if (locale.languageCode == explains)
          lookupAppLocalizations(locale).languageNameOf(view.code, view.name),
      view.nameIn(l10n),
    }..remove(main);
    return (main, others.join(' · '));
  }

  /// One language: a glyph, its names, what there is of its course, and
  /// whether it is added.
  Widget _row(BuildContext context, AppState? state, LanguageView view) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final course = view.course;
    final needs = view.needsApp;
    final added = course != null && widget.isAdded(view);
    final explains = _explains(state, view);
    final (main, sub) = _names(l10n, state, view, explains);
    final small = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final ready = course == null ? null : _readyLine(l10n, state, view);
    final bytes = added && widget.opensAdded ? 0 : _bytes(state, view);
    final about = <String>[
      ?ready,
      if (bytes > 0) formatSize(l10n, bytes),
    ].join(' · ');
    // Muted where it is explained in a language hardly read.
    final learner = _learner(state);
    final understood =
        learner != null &&
        explains != null &&
        (explains == learner.appLanguageCode ||
            (learner.readLevelOf(explains) ?? ReadLevel.notYet) >=
                ReadLevel.getBy);
    Widget line(String text, TextStyle style) =>
        WholeWords(child: Text(text, style: style));
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        line(
          main,
          theme.textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: course == null || needs != null
                ? scheme.onSurfaceVariant
                : null,
          ),
        ),
        if (sub.isNotEmpty)
          line(
            sub,
            theme.textTheme.bodyMedium!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        PrivateLanguageTag(language: view.language),
        if (needs != null)
          line(l10n.appUpdateNeeded(needs), small)
        else if (course == null)
          line(l10n.languagesComingSoon, small)
        else ...<Widget>[
          if (about.isNotEmpty) line(about, small),
          if (state != null && explains != null)
            line(
              l10n.explainedInBorrowedLabel(
                explainerName(state, _all, explains),
              ),
              understood
                  ? small.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w500,
                    )
                  : small,
            ),
        ],
      ],
    );
    final glyph = ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: course == null || needs != null
              ? scheme.surfaceContainerHighest
              : scheme.secondaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          view.glyph,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: 16,
            height: 1,
            color: course == null || needs != null
                ? scheme.onSurfaceVariant
                : scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
    if (course == null) {
      // Nothing to learn yet: its names, and no press.
      return MergeSemantics(
        key: ValueKey<String>('soon-${view.code}'),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              glyph,
              const SizedBox(width: 12),
              Expanded(child: names),
            ],
          ),
        ),
      );
    }
    final Widget status = needs != null
        ? Text(
            l10n.appUpdateAction,
            style: theme.textTheme.labelLarge!.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          )
        : added && widget.opensAdded
        ? _learningTag(l10n)
        : _plus(added);
    final haptics = AppScope.maybeRead(context)?.haptics;
    final below = widget.below?.call(view);
    final row = Semantics(
      container: true,
      button: true,
      selected: added && !widget.opensAdded ? true : null,
      // hint-ok: shows text
      child: InkWell(
        key: ValueKey<String>('add-${view.code}'),
        enableFeedback: haptics?.takesOverFeedback != true,
        onTap: () => _pick(view),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
          child: Row(
            children: <Widget>[
              glyph,
              const SizedBox(width: 12),
              Expanded(child: names),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  status,
                  // A script has no native speakers to check it.
                  if (!view.language.isNotation)
                    VerificationFlagButton(
                      key: ValueKey<String>('flag-${view.code}'),
                      state: view.language.verification,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (below == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[row, below],
    );
  }

  /// "Learning", and the way into the language's page.
  Widget _learningTag(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(maxWidth: 104),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 8,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          child: WholeWords(
            child: Text(
              l10n.languagesPillLearning,
              style: theme.textTheme.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      ],
    );
  }

  /// The plus of a row not added, the tick of one chosen.
  Widget _plus(bool on) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? scheme.primary : null,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.primary, width: 1.5),
        ),
        child: Icon(
          on ? Icons.check : Icons.add,
          size: 20,
          color: on ? scheme.onPrimary : scheme.primary,
        ),
      ),
    );
  }
}
