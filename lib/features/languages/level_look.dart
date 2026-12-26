/// How a level looks (owner, 2026-12-26): a colour and an icon, from yellow
/// for "New" to green for "Know it", on the course cards' pills and on the
/// sliders. The one place that says which stop gets which.
library;

import 'package:flutter/material.dart';

import '../../ui/theme.dart';

enum LevelLook {
  fresh(Icons.school_outlined),
  little(Icons.keyboard_arrow_up),
  getBy(Icons.keyboard_double_arrow_up),
  know(Icons.star);

  const LevelLook(this.icon);

  final IconData icon;

  /// The look of stop [stop] on the track of a [course] (New, A little, I get
  /// by, Know it) or of a language only known (A little, I get by, Well, which
  /// is "Know it"); null for Skip and for "Not yet", which are no level.
  static LevelLook? of(int stop, {required bool course}) =>
      stop <= 0 ? null : values[course ? stop - 1 : stop];

  ModeColor colours(ModeColors modes) => switch (this) {
    fresh => modes.levelNew,
    little => modes.levelLittle,
    getBy => modes.levelGetBy,
    know => modes.levelKnow,
  };
}
