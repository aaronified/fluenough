/// The filters of Add a language (the mockup `language-selection`): what each
/// is called, and the sheet that sets them.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/data/course_path.dart' show Milestone;
import '../../core/languages/language_finder.dart';
import '../../l10n/app_localizations.dart';

/// The name of the filter [filter] has in the chips and the sheet.
String finderFilterName(AppLocalizations l10n, FinderFilter filter) =>
    switch (filter) {
      FinderFilter.explained => l10n.filterExplained,
      FinderFilter.ready => l10n.filterReady,
      FinderFilter.script => l10n.filterScript,
      FinderFilter.region => l10n.filterRegion,
      FinderFilter.kind => l10n.filterKind,
      FinderFilter.onPhone => l10n.filterOnPhone,
    };

/// "Any", "A1 or more", "A2 or more" or "B1".
String finderReadyName(AppLocalizations l10n, int ready) => switch (ready) {
  0 => l10n.filterAny,
  1 => l10n.filterOrMore(Milestone.a1.name.toUpperCase()),
  2 => l10n.filterOrMore(Milestone.a2.name.toUpperCase()),
  _ => Milestone.b1.name.toUpperCase(),
};

String finderScriptName(AppLocalizations l10n, ScriptFilter script) =>
    switch (script) {
      ScriptFilter.any => l10n.filterAny,
      ScriptFilter.read => l10n.filterScriptRead,
      ScriptFilter.unread => l10n.filterScriptNew,
    };

String finderRegionName(AppLocalizations l10n, String region) =>
    switch (region) {
      nearRegion => l10n.filterNear,
      'south_asia' => l10n.regionSouthAsia,
      'east_asia' => l10n.regionEastAsia,
      'west_asia_africa' => l10n.regionWestAsiaAfrica,
      'europe' => l10n.regionEurope,
      'americas' => l10n.regionAmericas,
      'none' => l10n.regionNone,
      _ => l10n.filterAny,
    };

String finderKindName(AppLocalizations l10n, LanguageKind? kind) =>
    switch (kind) {
      null => l10n.filterAny,
      LanguageKind.spoken => l10n.kindSpoken,
      LanguageKind.sign => l10n.kindSign,
      LanguageKind.ancient => l10n.kindAncient,
      LanguageKind.invented => l10n.kindInvented,
      LanguageKind.scripts => l10n.kindScripts,
    };

String finderOrderName(AppLocalizations l10n, FinderOrder order) =>
    switch (order) {
      FinderOrder.popular => l10n.orderPopular,
      FinderOrder.near => l10n.orderNear,
      FinderOrder.az => l10n.orderAz,
    };

/// Opens the filters over the list: each change reaches [onChanged] at once,
/// and the button at the foot says how many languages [count] finds.
/// [explained] is the choices of "Explained in" in order, each with its name;
/// [onClear] takes every filter back and returns what the list opens with.
Future<void> showFinderFilters(
  BuildContext context, {
  required FinderFilters filters,
  required List<(String, String)> explained,
  required int Function(FinderFilters filters) count,
  required ValueChanged<FinderFilters> onChanged,
  required FinderFilters Function() onClear,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _FinderSheet(
    filters: filters,
    explained: explained,
    count: count,
    onChanged: onChanged,
    onClear: onClear,
  ),
);

class _FinderSheet extends StatefulWidget {
  const _FinderSheet({
    required this.filters,
    required this.explained,
    required this.count,
    required this.onChanged,
    required this.onClear,
  });

  final FinderFilters filters;
  final List<(String, String)> explained;
  final int Function(FinderFilters filters) count;
  final ValueChanged<FinderFilters> onChanged;
  final FinderFilters Function() onClear;

  @override
  State<_FinderSheet> createState() => _FinderSheetState();
}

class _FinderSheetState extends State<_FinderSheet> {
  late FinderFilters _filters = widget.filters;

  void _set(FinderFilters filters) {
    setState(() => _filters = filters);
    widget.onChanged(filters);
    AppScope.maybeRead(context)?.haptics.select();
  }

  /// One filter: its name and its choices, one of them on.
  Widget _group<T>(
    String name,
    String keyName,
    List<(T, String)> choices,
    T selected,
    FinderFilters Function(T value) apply,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(name, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final (value, label) in choices)
                ChoiceChip(
                  key: ValueKey<String>(
                    'finder-$keyName-'
                    '${value is Enum ? value.name : value ?? 'any'}',
                  ),
                  label: Text(label, softWrap: true, maxLines: 3),
                  selected: value == selected,
                  onSelected: (_) => _set(apply(value)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final f = _filters;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.finderFilters,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey<String>('finder-close'),
                tooltip: l10n.commonClose,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _group<String>(
                  l10n.filterExplained,
                  'explained',
                  widget.explained,
                  f.explained,
                  (v) => f.copyWith(explained: v),
                ),
                _group<int>(
                  l10n.filterReady,
                  'ready',
                  <(int, String)>[
                    for (var i = 0; i <= 3; i++) (i, finderReadyName(l10n, i)),
                  ],
                  f.ready,
                  (v) => f.copyWith(ready: v),
                ),
                _group<ScriptFilter>(
                  l10n.filterScript,
                  'script',
                  <(ScriptFilter, String)>[
                    for (final v in ScriptFilter.values)
                      (v, finderScriptName(l10n, v)),
                  ],
                  f.script,
                  (v) => f.copyWith(script: v),
                ),
                _group<String>(
                  l10n.filterRegion,
                  'region',
                  <(String, String)>[
                    for (final v in const <String>[
                      anyRegion,
                      nearRegion,
                      'south_asia',
                      'east_asia',
                      'west_asia_africa',
                      'europe',
                      'americas',
                      'none',
                    ])
                      (v, finderRegionName(l10n, v)),
                  ],
                  f.region,
                  (v) => f.copyWith(region: v),
                ),
                _group<LanguageKind?>(
                  l10n.filterKind,
                  'kind',
                  <(LanguageKind?, String)>[
                    for (final v in <LanguageKind?>[
                      null,
                      ...LanguageKind.values,
                    ])
                      (v, finderKindName(l10n, v)),
                  ],
                  f.kind,
                  (v) => f.copyWith(kind: () => v),
                ),
                _group<FinderOrder>(
                  l10n.filterOrder,
                  'order',
                  <(FinderOrder, String)>[
                    for (final v in FinderOrder.values)
                      (v, finderOrderName(l10n, v)),
                  ],
                  f.order,
                  (v) => f.copyWith(order: v),
                ),
                FilterChip(
                  key: const ValueKey<String>('finder-on-phone'),
                  label: Text(l10n.filterOnPhone, softWrap: true, maxLines: 3),
                  selected: f.onPhone,
                  onSelected: (on) => _set(f.copyWith(onPhone: on)),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        // Clear of the phone's navigation bar, which the sheet is drawn under.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton(
                  key: const ValueKey<String>('finder-show'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.finderShow(widget.count(f)),
                    textAlign: TextAlign.center,
                  ),
                ),
                TextButton(
                  key: const ValueKey<String>('finder-sheet-clear'),
                  onPressed: () {
                    final cleared = widget.onClear();
                    setState(() => _filters = cleared);
                  },
                  child: Text(l10n.finderClear, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
