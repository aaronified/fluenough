import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../core/progress/mastery.dart';

/// One colour per skill, the same on a light and a dark theme and on every
/// seed (owner, 2026-10-26: "The skill colours must not change with theme"),
/// which marks a skill everywhere. They are the hues of the Today
/// tile pills (blue, orange, purple, green, teal, pink) at HCT tone 53 and
/// chroma 56, the tone where the contrast against a light and a dark surface
/// is best and equal: about 3.1 to 3.8:1, enough for icons and bars. A name is
/// written in [skillTextInk].
///
/// Script has no pill of its own; pink is the match-pairs set's hue.
Color skillInk(MasterySkill skill) => switch (skill) {
  MasterySkill.read => const Color(0xFF2F80D9),
  MasterySkill.write => const Color(0xFFC06800),
  MasterySkill.hear => const Color(0xFF7E70DB),
  MasterySkill.say => const Color(0xFF518D2C),
  MasterySkill.grammar => const Color(0xFF008F7C),
  MasterySkill.script => const Color(0xFFBC5CA6),
};

/// The contrast between two opaque colours, from 1 to 21 (WCAG 2).
double contrastOf(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// [skillInk] for small text [on] a surface: the same hue, made lighter on a
/// dark surface or darker on a light one only as far as 4.5:1 asks (#2469).
Color skillTextInk(MasterySkill skill, {required Color on}) {
  final hue = HSLColor.fromColor(skillInk(skill));
  final step = on.computeLuminance() < 0.18 ? 0.01 : -0.01;
  var ink = hue;
  while (contrastOf(ink.toColor(), on) < 4.5) {
    final next = ink.lightness + step;
    if (next <= 0 || next >= 1) break;
    ink = ink.withLightness(next);
  }
  return ink.toColor();
}
