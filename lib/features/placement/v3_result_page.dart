import 'package:flutter/material.dart';

import '../../core/placement/joint_model.dart' show PlacementConfidence;
import '../../core/placement/placement_questions.dart' show PlacementSkill;
import '../../core/placement/v3_result.dart';
import '../../core/placement/v3_session.dart' show V3ScriptStart, V3Why;
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import 'find_level_labels.dart' show FindLevelRecheck;
import 'find_level_labels.dart' show findLevelSkillName;
import 'path_places.dart';

/// The name of a level (Beginner to Expert).
String findLevelLevelName(AppLocalizations l10n, V3LevelName level) =>
    switch (level) {
      V3LevelName.beginner => l10n.findLevelLevelBeginner,
      V3LevelName.amateur => l10n.findLevelLevelAmateur,
      V3LevelName.fluent => l10n.findLevelLevelFluent,
      V3LevelName.expert => l10n.findLevelLevelExpert,
    };

/// "30% to 45% of the path" (or one percent when the range is a point).
String findLevelPercentText(AppLocalizations l10n, V3PercentRange r) =>
    r.high <= r.low
    ? l10n.findLevelPercentOne(r.low)
    : l10n.findLevelPercentRange(r.low, r.high);

/// The headline of a skill that is not placed: "Say: self-rated, not placed".
String findLevelResultHeadline(AppLocalizations l10n, V3SkillResult s) {
  final name = findLevelSkillName(l10n, s.skill);
  return switch (s.status) {
    V3Status.placed => name,
    V3Status.selfRated => l10n.findLevelResultSelfRated(name),
    V3Status.needsScript => l10n.findLevelResultNeedsScript(name),
    V3Status.notTested => l10n.findLevelResultNotTested(name, switch (s.why) {
      V3Why.noDevice =>
        s.skill == PlacementSkill.say
            ? l10n.findLevelReasonNoMic
            : l10n.findLevelReasonNoSound,
      _ => l10n.findLevelReasonNotEnough,
    }),
  };
}

/// The range of a skill drawn as a bar: its span of the whole path.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.range});

  final V3PercentRange range;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final start = width * range.low / 100;
          // A point still shows: the span is never thinner than the bar is
          // tall.
          final span = (width * (range.high - range.low) / 100)
              .clamp(_barHeight, width)
              .toDouble();
          return SizedBox(
            height: _barHeight,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(_barHeight / 2),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: start.clamp(0, width - span).toDouble(),
                  width: span,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(_barHeight / 2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

const double _barHeight = 12;

/// The end of a V3 run (wiki/Plan-Placement-V3.md, step 7): per skill a level
/// name and the range of the whole path the run is 80% sure of, drawn as a
/// bar, or the reason it was not placed; a way to change a start; and, when
/// Read and Write wait for the script, why and the way to check again.
class V3ResultPage extends StatefulWidget {
  const V3ResultPage({
    super.key,
    required this.result,
    required this.onDone,
    required this.onRestart,
    this.recheck,
    this.failed = false,
    this.onKeepGoing,
    this.extra,
    this.places = PathPlaces.none,
    this.untested = const <PlacementSkill>[],
  });

  /// The units of the path, to name where a skill starts.
  final PathPlaces places;

  /// The skills the learner has in play that this phone cannot check: said to
  /// be not tested, under the ones the run asked about.
  final List<PlacementSkill> untested;

  /// Something quiet under the result, such as the reviewer check's offer.
  final Widget? extra;

  /// "Keep going" for a sharper answer: given while the run is at its soft
  /// stop.
  final VoidCallback? onKeepGoing;

  final V3Result result;

  /// Writes the result with the learner's changes (how many word decks
  /// each skill starts after).
  final void Function(Map<PlacementSkill, int> overrides) onDone;

  /// "I do read it" and "Check the letters again": a new run.
  final ValueChanged<V3ScriptStart> onRestart;

  /// A Check again over credit nobody confirmed: the two choices replace
  /// Done, and [FindLevelRecheck.before] says what the learner held.
  final FindLevelRecheck? recheck;

  /// Writing the result threw: say so (the run is kept, so Done tries again).
  final bool failed;

  @override
  State<V3ResultPage> createState() => _V3ResultPageState();
}

class _V3ResultPageState extends State<V3ResultPage> {
  /// The learner's changed starts, as how many word decks they start after.
  final Map<PlacementSkill, int> _overrides = <PlacementSkill, int>{};

  V3Result get _r => widget.result;

  /// The letters the path opens next with these [overrides]: those of a
  /// result that read no words, else null.
  PathPlace? _letters(Map<PlacementSkill, int> overrides) =>
      _r.readsWords(overrides) ? null : widget.places.letters;

  Future<void> _change(V3SkillResult s) async {
    final l10n = AppLocalizations.of(context)!;
    // One step is one unit of the path.
    final steps = widget.places.steps(_r.totalUnits);
    final start = _overrides[s.skill] ?? s.startUnit;
    var first = 0;
    for (final (i, known) in steps.indexed) {
      if (known <= start) first = i;
    }
    var at = first;
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // The very beginning is the letters, while no words are read.
          final place =
              (steps[at] == 0
                  ? _letters(<PlacementSkill, int>{..._overrides, s.skill: 0})
                  : null) ??
              widget.places.at(steps[at]);
          final theme = Theme.of(context);
          return AlertDialog(
            title: Text(
              l10n.findLevelChangeTitle(findLevelSkillName(l10n, s.skill)),
            ),
            content: Row(
              children: <Widget>[
                IconButton(
                  key: const ValueKey<String>('find-level-change-less'),
                  tooltip: l10n.findLevelChangeLess,
                  onPressed: at > 0 ? () => setState(() => at--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  // Said again at each step.
                  child: Semantics(
                    liveRegion: true,
                    label: PathPlaces.textOf(l10n, place),
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '${place.number}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          if (place.name case final name?)
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey<String>('find-level-change-more'),
                  tooltip: l10n.findLevelChangeMore,
                  onPressed: at < steps.length - 1
                      ? () => setState(() => at++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonCancel),
              ),
              TextButton(
                key: const ValueKey<String>('find-level-change-use'),
                // The same unit is no change: the start inside it stays.
                onPressed: () =>
                    Navigator.of(context).pop(at == first ? null : steps[at]),
                child: Text(l10n.findLevelChangeUse),
              ),
            ],
          );
        },
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _overrides[s.skill] = chosen);
    }
  }

  Widget _skill(BuildContext context, V3SkillResult s) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final changed = _overrides[s.skill];
    final shown = changed == null
        ? s
        : V3SkillResult(
            skill: s.skill,
            status: V3Status.placed,
            startUnit: changed,
            lowUnit: changed,
            highUnit: changed,
            confidence: PlacementConfidence.high,
          );
    final headline = findLevelResultHeadline(l10n, shown);
    final range = shown.placed ? shown.percentRange(_r.totalUnits) : null;
    final levelName = range == null
        ? null
        : findLevelLevelName(l10n, range.level);
    final lines = <String>[
      if (range != null) findLevelPercentText(l10n, range),
      if (range != null && !widget.places.isEmpty)
        l10n.findLevelStartAt(
          PathPlaces.textOf(
            l10n,
            _letters(_overrides) ?? widget.places.at(shown.startUnit),
          ),
        ),
      if (s.status == V3Status.selfRated) l10n.findLevelResultSelfRatedBody,
      if (s.status == V3Status.needsScript) l10n.findLevelResultNeedsScriptBody,
    ];
    // One reading for a screen reader: "Read: Fluent, 37% to 57% of the path".
    final spoken = <String>[
      if (levelName == null) headline else '$headline: $levelName',
      ...lines,
    ].join(', ');
    return Semantics(
      container: true,
      child: Padding(
        key: ValueKey<String>('find-level-result-${s.skill.name}'),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              label: spoken,
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          headline,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (levelName != null)
                        Text(
                          levelName,
                          key: ValueKey<String>(
                            'find-level-name-${s.skill.name}',
                          ),
                          style: theme.textTheme.titleMedium!.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                    ],
                  ),
                  if (range != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _RangeBar(range: range),
                    ),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        line,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (s.placed)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: ValueKey<String>('find-level-change-${s.skill.name}'),
                  onPressed: () => _change(s),
                  child: Text(l10n.findLevelChange),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final recheck = widget.recheck;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.gutter),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.findLevelResultTitle,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final s in _r.skills) _skill(context, s),
                  for (final skill in widget.untested)
                    if (_r.of(skill) == null)
                      _skill(
                        context,
                        V3SkillResult(
                          skill: skill,
                          status: V3Status.notTested,
                          why: V3Why.noDevice,
                        ),
                      ),
                  if (recheck != null)
                    for (final s in _r.skills)
                      if (recheck.before[s.skill] case final before?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.findLevelCompareLine(
                              findLevelSkillName(l10n, s.skill),
                              l10n.findLevelCompareUnit(
                                widget.places.at(before + 1).number,
                              ),
                              s.startUnit <= 0
                                  ? l10n.findLevelCompareStart
                                  : l10n.findLevelCompareUnit(
                                      widget.places.at(s.startUnit).number,
                                    ),
                              s.placed
                                  ? findLevelLevelName(
                                      l10n,
                                      s.percentRange(_r.totalUnits).level,
                                    )
                                  : '',
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                  if (_r.scriptPartly)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        l10n.findLevelScriptPartly,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (_r.needsScript) ...<Widget>[
                    FilledButton(
                      key: const ValueKey<String>('find-level-i-read-it'),
                      style: AppButtonStyles.tall(context),
                      onPressed: () => widget.onRestart(V3ScriptStart.skip),
                      child: Text(l10n.findLevelIReadIt),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      key: const ValueKey<String>('find-level-check-letters'),
                      style: AppButtonStyles.tall(context),
                      onPressed: () => widget.onRestart(V3ScriptStart.ask),
                      child: Text(l10n.findLevelCheckLetters),
                    ),
                  ],
                  if (widget.onKeepGoing != null) ...<Widget>[
                    if (_r.needsScript) const SizedBox(height: 8),
                    OutlinedButton(
                      key: const ValueKey<String>('find-level-keep-going'),
                      style: AppButtonStyles.tall(context),
                      onPressed: widget.onKeepGoing,
                      child: Text(l10n.findLevelKeepGoing),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (widget.extra case final extra?)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: extra,
                    ),
                  if (widget.failed)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        l10n.findLevelFinishFailed,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.gutter),
              child: recheck == null
                  ? SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey<String>('find-level-done'),
                        style: AppButtonStyles.tall(context),
                        onPressed: () => widget.onDone(_overrides),
                        child: Text(l10n.languagesDone),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        FilledButton(
                          key: const ValueKey<String>('find-level-use-new'),
                          style: AppButtonStyles.tall(context),
                          onPressed: () => widget.onDone(_overrides),
                          child: Text(l10n.findLevelUseNew),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          key: const ValueKey<String>('find-level-keep-old'),
                          style: AppButtonStyles.tall(context),
                          onPressed: recheck.onKeep,
                          child: Text(l10n.findLevelKeepOld),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
