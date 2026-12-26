/// The skills of a course card (owner, 2026-12-26): a pill for each skill
/// lessons practise or the learner knows, in its level's colour with its
/// icon, a script's Read and Write each on its own. A skipped skill has none.
library;

import 'package:flutter/material.dart';

import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/header_card.dart';
import 'language_names.dart';
import 'language_views.dart';
import 'level_look.dart';
import 'skill_sliders.dart';

/// One pill.
class CoursePill {
  const CoursePill({
    required this.skill,
    required this.name,
    required this.stop,
    this.script,
  });

  final SkillKey skill;

  /// "Understand", "Read", "Write Devanagari".
  final String name;

  /// Where the skill's knob is on the course's track, never [skipStop].
  final int stop;

  /// The script whose letter the pill shows, where the language has several.
  final String? script;

  LevelLook get look => LevelLook.of(stop, course: true)!;
}

/// The pills of [standing], in the order of the sliders' tracks. [language] is
/// the language's name, for a script with none.
List<CoursePill> coursePills(
  AppLocalizations l10n,
  LanguageStanding standing,
  List<SkillKey> shape, {
  required String language,
}) {
  final several = hasSeveralScripts(shape);
  CoursePill pill(SkillKey key, int stop) {
    final script = several ? key.script : null;
    return CoursePill(
      skill: key,
      stop: stop,
      script: script,
      name: switch ((key.kind, script)) {
        (SkillKind.read, final s?) => l10n.skillReadScriptIn(
          l10n.scriptNameOr(s, language),
        ),
        (SkillKind.write, final s?) => l10n.skillWriteScriptIn(
          l10n.scriptNameOr(s, language),
        ),
        _ => shortSkillName(l10n, key.kind),
      },
    );
  }

  return <CoursePill>[
    for (final key in skillPairs(shape).expand((pair) => pair))
      if (standing.stopOf(key, course: true) case final stop
          when stop != skipStop)
        pill(key, stop),
  ];
}

/// What a screen reader says of [pills]: each skill with its level.
String coursePillsSaid(AppLocalizations l10n, List<CoursePill> pills) =>
    pills.isEmpty
    ? l10n.skillsNone
    : <String>[
        for (final pill in pills)
          l10n.languagesSkillState(
            pill.name,
            stopName(l10n, pill.stop, course: true),
          ),
      ].join(l10n.commonListSeparator);

/// The tile's value: the pills, or that there are none.
class CoursePills extends StatelessWidget {
  const CoursePills(this.pills, {super.key, required this.language});

  final List<CoursePill> pills;

  /// The language's name, for a script with none.
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (pills.isEmpty) return Text(l10n.skillsNone);
    final modes = ModeColors.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: <Widget>[
        for (final pill in pills)
          CardChip(
            pill.name,
            key: ValueKey<String>('course-pill-${pill.skill.id}'),
            colors: pill.look.colours(modes),
            leading: <Widget>[
              Icon(pill.look.icon),
              if (pill.script case final script?)
                ScriptMark(
                  script: script,
                  name: l10n.scriptNameOr(script, language),
                ),
            ],
          ),
      ],
    );
  }
}
