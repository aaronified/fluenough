import 'package:flutter/material.dart';

import '../../app/placement_run_setup.dart' show placementModesOf;
import '../../app/settings.dart';
import '../../core/placement/assurance_readout.dart';
import '../../core/placement/placement_questions.dart';
import '../../l10n/app_localizations.dart';
import 'find_level_labels.dart';
import 'path_places.dart';

/// Where a skill whose level check starts it after [known] word decks starts:
/// "Beginner" for the very beginning, else the unit of the path. Null while
/// the course's decks are not read, as the unit is not known then.
String? findLevelPlace(
  AppLocalizations l10n,
  PathPlaces places,
  int known, {
  bool named = false,
}) => known <= 0
    ? l10n.findLevelLevelBeginner
    : places.isEmpty
    ? null
    : named
    ? places.text(l10n, known)
    : l10n.findLevelCompareUnit(places.at(known).number);

/// How sure the last Find my level run was of each of [skills] in [language],
/// from the settings: its stored name, or Verified when the skill carries
/// the mark. A skill the learner has never been placed in is left out, so a
/// language with no run shows nothing new (wiki/Plan-Placement-V2.md,
/// section 5.5).
Map<PlacementSkill, AssuranceLabel> placedLabelsOf(
  SettingsNotifier settings,
  String language,
  Iterable<PlacementSkill> skills,
) {
  final verified = settings.verifiedSkillsOf(language);
  final stored = settings.skillLabelsOf(language);
  final out = <PlacementSkill, AssuranceLabel>{};
  for (final skill in skills) {
    if (verified.contains(skill.name)) {
      out[skill] = AssuranceLabel.verified;
      continue;
    }
    for (final label in AssuranceLabel.values) {
      // A stored `verified` is not enough: only the skill's Verified mark
      // (set with the run's write) shows as Verified.
      if (label != AssuranceLabel.notTested &&
          label != AssuranceLabel.verified &&
          stored[skill.name] == label.name) {
        out[skill] = label;
      }
    }
  }
  return out;
}

/// The small line under a skill row of the Languages sheet: "Hear: Sure ·
/// Say: Fairly sure", or with the V3 range "Read: unit 14, Food, likely 11 to
/// 17 · Fairly sure"; an earlier version's Verified mark reads "Earlier check
/// (not verified)". Under a script, whether its letters are known. Nothing at
/// all when [labels] is empty.
class SkillLabelsLine extends StatelessWidget {
  const SkillLabelsLine({
    super.key,
    required this.labels,
    this.ranges = const <String, PlacementRange>{},
    this.places = PathPlaces.none,
  });

  final Map<PlacementSkill, AssuranceLabel> labels;

  /// Where the last V3 run started each skill, by the skill's name, counted
  /// in word decks: [places] says which unit of the path that is.
  final Map<String, PlacementRange> ranges;
  final PathPlaces places;

  String? _line(
    AppLocalizations l10n,
    PlacementSkill skill,
    AssuranceLabel label,
  ) {
    final range = ranges[skill.name];
    if (placementModesOf(skill).isEmpty && label != AssuranceLabel.verified) {
      // A script: its letters are known or not. An earlier version kept only
      // how sure it was, which says neither.
      return range == null
          ? null
          : range.start > 0
          ? l10n.findLevelSheetLettersKnown
          : l10n.findLevelSheetLettersNew;
    }
    final name = findLevelSkillName(l10n, skill);
    // An earlier version's Verified mark is never shown with a range: it
    // says only that there was an earlier check.
    if (range == null || label == AssuranceLabel.verified) {
      return l10n.findLevelSheetLabel(name, findLevelLabelName(l10n, label));
    }
    final sure = findLevelLabelName(l10n, label);
    final place = findLevelPlace(l10n, places, range.start, named: true);
    if (place == null) return l10n.findLevelSheetLabel(name, sure);
    final low = places.at(range.low).number;
    final high = places.at(range.high).number;
    // From the very beginning the range adds nothing but doubt.
    return range.start <= 0 || high <= low
        ? l10n.findLevelSheetPlace(name, place, sure)
        : l10n.findLevelSheetRange(
            name,
            place,
            l10n.findLevelSheetRangeBetween(low, high),
            sure,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = <String>[
      for (final MapEntry(:key, :value) in labels.entries)
        ?_line(l10n, key, value),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final line in lines)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[Flexible(child: Text(line, style: style))],
          ),
      ],
    );
  }
}
