/// The skills of a course card, as the mockup `skills-practise` draws them:
/// Understand, Speak and Sign in their level's colour with its icon, a
/// script's Read and Write as whether lessons practise them, then a pill of
/// how well each script's letters are known. A dashed outline is a skill
/// lessons do not practise, and a grey pill with a lock one of the app's own
/// language. What Settings has off changes no pill.
library;

import 'dart:math' as math;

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
import 'skill_widgets.dart';

/// How a pill is drawn.
enum PillKind {
  /// In its level's colour.
  level,

  /// Lessons practise it, and it has no level of its own.
  practised,

  /// A dashed outline: lessons do not practise it.
  off,

  /// Grey with a lock: of the app's own language, so known.
  locked,
}

/// One pill.
class CoursePill {
  const CoursePill({
    required this.id,
    required this.name,
    required this.kind,
    this.stop,
    this.script,
  });

  /// The skill's id, or `letters:<script>`.
  final String id;

  /// "Understand", "Read", "Write Devanagari", "Devanagari letters".
  final String name;
  final PillKind kind;

  /// The level shown, on the course's track; null where the pill shows none.
  final int? stop;

  /// The script whose letter the pill shows, where the language has several.
  final String? script;
}

/// The pills of [standing]: its skills in the order of the cards, then the
/// letters of each script. [locked] skills are shown as known, and [untaught]
/// ones, never practised, have no Read or Write pill. [language] is the
/// language's name, for a script with none.
List<CoursePill> coursePills(
  AppLocalizations l10n,
  LanguageStanding standing,
  List<SkillKey> shape, {
  required String language,
  Set<SkillKey> locked = const <SkillKey>{},
  Set<SkillKey> untaught = const <SkillKey>{},
}) {
  final several = hasSeveralScripts(shape);
  final pairs = skillPairs(shape);
  final pills = <CoursePill>[];
  for (final key in pairs.expand((pair) => pair)) {
    final script = several ? key.script : null;
    final name = switch ((key.kind, script)) {
      (SkillKind.read, final s?) => l10n.skillReadScriptIn(
        l10n.scriptNameOr(s, language),
      ),
      (SkillKind.write, final s?) => l10n.skillWriteScriptIn(
        l10n.scriptNameOr(s, language),
      ),
      _ => shortSkillName(l10n, key.kind),
    };
    final practised = standing.practises(key);
    final level = standing.level(key);
    final PillKind kind;
    int? stop;
    if (key.kind.isScript) {
      if (untaught.contains(key)) continue;
      kind = practised ? PillKind.practised : PillKind.off;
    } else if (untaught.contains(key)) {
      kind = PillKind.locked;
    } else if (practised) {
      kind = PillKind.level;
      stop = level;
    } else if (level == SkillLevel.notYet) {
      continue;
    } else {
      kind = PillKind.off;
      stop = level;
    }
    pills.add(
      CoursePill(
        id: key.id,
        name: name,
        kind: kind,
        stop: stop,
        script: script,
      ),
    );
  }
  for (final pair in pairs) {
    final script = pair.first.script;
    if (script == null) continue;
    final greyed = pair.every(locked.contains);
    pills.add(
      CoursePill(
        id: 'letters:$script',
        name: l10n.coursePillLetters(l10n.scriptNameOr(script, language)),
        kind: greyed ? PillKind.locked : PillKind.level,
        // How well they are read and written, whichever is less.
        stop: greyed ? null : pair.map(standing.level).reduce(math.min),
        script: several ? script : null,
      ),
    );
  }
  return pills;
}

/// What a screen reader says of one pill.
String _said(AppLocalizations l10n, CoursePill pill) {
  final state = <String>[
    if (pill.kind == PillKind.locked) ...<String>[
      l10n.levelKnowIt,
      l10n.skillLockedState,
    ] else if (pill.stop case final stop?)
      stopName(l10n, stop, course: true),
  ].join(l10n.commonListSeparator);
  final said = state.isEmpty
      ? pill.name
      : l10n.languagesSkillState(pill.name, state);
  return pill.kind == PillKind.off
      ? <String>[said, l10n.skillNotPractised].join(l10n.commonListSeparator)
      : said;
}

/// What a screen reader says of [pills].
String coursePillsSaid(AppLocalizations l10n, List<CoursePill> pills) =>
    pills.isEmpty
    ? l10n.skillsNone
    : <String>[for (final pill in pills) _said(l10n, pill)]
          .join(l10n.commonListSeparator);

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
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: <Widget>[for (final pill in pills) _chip(context, pill)],
    );
  }

  Widget _chip(BuildContext context, CoursePill pill) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final stop = pill.stop;
    final look = stop == null ? null : LevelLook.of(stop, course: true);
    final colors = switch (pill.kind) {
      PillKind.level => look!.colours(ModeColors.of(context)),
      PillKind.practised => ModeColor(
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      PillKind.off => ModeColor(Colors.transparent, scheme.onSurface),
      PillKind.locked => ModeColor(
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    final key = ValueKey<String>('course-pill-${pill.id}');
    final chip = CardChip(
      pill.name,
      key: pill.kind == PillKind.off ? null : key,
      colors: colors,
      leading: <Widget>[
        if (pill.kind == PillKind.locked) const Icon(Icons.lock),
        if (look != null) Icon(look.icon),
        if (pill.script case final script?)
          ScriptMark(script: script, name: l10n.scriptNameOr(script, language)),
      ],
    );
    if (pill.kind != PillKind.off) return chip;
    return CustomPaint(
      key: key,
      foregroundPainter: DashedOutline(scheme.outline, AppRadii.control),
      child: chip,
    );
  }
}
