import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/features.dart';
import '../card_text_scale.dart';
import '../theme.dart';
import 'incoming.dart';
import 'whole_words.dart';

/// How a [GroupedList]'s heading looks.
enum GroupHeaderStyle {
  /// 14 px bold in `primary`, indented 16: Settings' "Learning", "Sound".
  label,

  /// 16/24 semibold, indented 8: a deck's "Practise one skill", "Cards".
  title,
}

/// Rows in one rounded group, as the design draws every list: a small gap
/// between rows, large outer corners, small inner ones.
///
/// Each child gets its own [Material] in [color] with its corners, so an
/// [InkWell] inside ripples within its row. Children are usually
/// [GroupedTile]s, but anything works.
///
/// The defaults are the design's content groups (deck skills, cards, voices,
/// import sources, summary rows): 3 px gaps, 28 px outside, 6 px inside.
/// [GroupedList.settings] is the Settings variant: 2 px gaps, 24 px outside,
/// square inside.
class GroupedList extends StatelessWidget {
  const GroupedList({
    super.key,
    required this.children,
    this.header,
    this.headerStyle = GroupHeaderStyle.title,
    this.headerTrailing,
    this.outerRadius = AppRadii.group,
    this.innerRadius = AppRadii.control,
    this.gap = 3,
    this.color,
  });

  /// The Settings look: a label heading, 2 px gaps, 24 px outer corners and
  /// square rows.
  const GroupedList.settings({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.color,
  }) : headerStyle = GroupHeaderStyle.label,
       outerRadius = AppRadii.card,
       innerRadius = 0,
       gap = 2;

  final List<Widget> children;

  /// A heading above the group, or null for none.
  final String? header;
  final GroupHeaderStyle headerStyle;

  /// Something at the end of the heading's line, like an [IncomingBadge].
  final Widget? headerTrailing;

  final double outerRadius;
  final double innerRadius;
  final double gap;

  /// The rows' colour. Defaults to `surfaceContainerLow`.
  final Color? color;

  BorderRadius _radiusFor(int i, int n) {
    final outer = Radius.circular(outerRadius);
    final inner = Radius.circular(innerRadius);
    return BorderRadius.vertical(
      top: i == 0 ? outer : inner,
      bottom: i == n - 1 ? outer : inner,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fill = color ?? theme.colorScheme.surfaceContainerLow;
    final n = children.length;

    final group = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < n; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : gap),
            child: Material(
              color: fill,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: _radiusFor(i, n)),
              child: children[i],
            ),
          ),
      ],
    );

    final title = header;
    if (title == null) return group;
    final isLabel = headerStyle == GroupHeaderStyle.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: isLabel ? 16 : 8,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: WholeWords(
                    child: Text(
                      title,
                      style: isLabel
                          ? theme.textTheme.groupLabel.copyWith(
                              color: theme.colorScheme.primary,
                            )
                          : theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
              ?headerTrailing,
            ],
          ),
        ),
        SizedBox(height: isLabel ? 8 : 10),
        group,
      ],
    );
  }
}

/// One row: optional leading icon, a title and subtitle, and an optional
/// trailing control. The design's settings, voice, import and skill rows.
///
/// Give it a [feature] and it handles the incoming state itself: leading,
/// text and trailing dimmed to 38%, the badge at full contrast, taps showing
/// the SnackBar, and one screen-reader node, "[title], feature incoming".
/// The badge sits between the text and the trailing control, as the design
/// draws it, when it takes at most 40% of the room the text and badge share
/// once [leading] and [trailing] are laid out; otherwise it goes under the
/// text, so a 2.0 text scale, a wide trailing control or a long translation
/// never squeezes the title. Measuring that room needs a `LayoutBuilder`
/// while incoming, so do not
/// put an incoming tile where intrinsic sizes are asked, such as in
/// `DrillFrame`'s card. When the feature is available, the row is live.
///
/// Live, a screen reader hears it as:
///
/// - with [onTap], or as [GroupedTile.toggle]: one node for the whole row, a
///   button or a switch, trailing included. So its [trailing] should be
///   decoration (a chevron, a value) or do what the row does (a radio);
/// - otherwise: the title and subtitle as one node, and [trailing] as its
///   own, so a "Start" or "Set up" button keeps its own label and action.
///
/// [GroupedTile.toggle] is the switch row: the whole row toggles, and the
/// switch is disabled M3-style while the feature is incoming. It takes a
/// line for each state, [subtitleOn] and [subtitleOff], and shows the one
/// for its value, so the line says what happens now and changes the moment
/// the switch is flipped (docs/plans/settings-wording.md).
class GroupedTile extends StatelessWidget {
  const GroupedTile({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleLines,
    this.subtitleMaxLines,
    this.leading,
    this.trailing,
    this.action,
    this.onTap,
    this.feature,
    this.opensWhileIncoming = false,
    this.titleColor,
    this.selected = false,
    this.expanded,
    this.padding = defaultPadding,
    this.leadingGap = 16,
    this.trailingGap = 16,
  }) : subtitleOn = null,
       subtitleOff = null,
       _toggle = null;

  /// A row with a [Switch] at its end. Pass null [onChanged] for a switch
  /// that cannot change.
  ///
  /// [subtitleOn] is the line while [value] is true, [subtitleOff] while it
  /// is false: what happens now, in each state. A line that depends on the
  /// phone, such as a missing voice, goes after the state in both.
  const GroupedTile.toggle({
    super.key,
    required this.title,
    required String this.subtitleOn,
    required String this.subtitleOff,
    this.leading,
    required bool value,
    required ValueChanged<bool>? onChanged,
    this.feature,
    this.titleColor,
    this.padding = defaultPadding,
    this.leadingGap = 16,
  }) : subtitle = null,
       subtitleLines = null,
       subtitleMaxLines = null,
       expanded = null,
       trailing = null,
       action = null,
       onTap = null,
       opensWhileIncoming = false,
       selected = false,
       trailingGap = 16,
       _toggle = (value: value, onChanged: onChanged);

  /// A 24 px blank for [leading], on a tile with no icon in a group whose
  /// other tiles have one, so the titles share one left edge.
  static const Widget noIcon = SizedBox(width: 24);

  /// The design's rows: 20 at the sides, 14 above and below.
  static const EdgeInsetsGeometry defaultPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 14);

  final String title;

  /// The line under the title. For [GroupedTile.toggle], see [line].
  final String? subtitle;

  /// Lines under the title, each its own text with a 6 px gap between them,
  /// in place of [subtitle]: one source to a line (#844, owner, 2026-10-25).
  final List<String>? subtitleLines;

  /// With a number, [subtitle] shows at most that many lines and ends in an
  /// ellipsis; null lets it wrap in full.
  final int? subtitleMaxLines;

  /// A [GroupedTile.toggle]'s line while it is on, and while it is off.
  /// Null for any other row.
  final String? subtitleOn;
  final String? subtitleOff;

  /// The line shown now: for a switch, the one for its value.
  String? get line => switch (_toggle) {
    null => subtitle,
    final toggle => toggle.value ? subtitleOn : subtitleOff,
  };

  /// A switch's value, or null for any other row.
  bool? get toggleValue => _toggle?.value;

  /// Usually an [Icon]; drawn in [titleColor], or `onSurfaceVariant`, unless
  /// it sets a colour.
  final Widget? leading;

  final Widget? trailing;

  /// A button under the text, which keeps the row's whole width: beside a
  /// long text it leaves a column a word wide, or a letter (#2464).
  final Widget? action;
  final VoidCallback? onTap;

  /// The feature this row belongs to, or null for a row that is always live.
  final Feature? feature;

  /// While [feature] is incoming, [onTap] still opens its page, which marks
  /// its own controls incoming: Reminders (the Settings mockup, decision 1a).
  /// Otherwise an incoming row only says so.
  final bool opensWhileIncoming;

  /// The title's colour, and the leading icon's, such as `error` for "Delete
  /// this profile", or `onSurfaceVariant` for a skill the phone cannot do.
  final Color? titleColor;

  /// Draws the row in `secondaryContainer`: the chosen import source.
  final bool selected;

  /// For a row that folds and unfolds what is under it, whether it is
  /// unfolded now, which a screen reader announces; null for any other row.
  final bool? expanded;

  final EdgeInsetsGeometry padding;

  /// Between [leading] and the text.
  final double leadingGap;

  /// Between the text, or the badge, and [trailing].
  final double trailingGap;

  final ({bool value, ValueChanged<bool>? onChanged})? _toggle;

  @override
  Widget build(BuildContext context) {
    final f = feature;
    if (f != null && isIncoming(context, f)) {
      return IncomingNode(
        label: title,
        child: InkWell(
          onTap: opensWhileIncoming && onTap != null
              ? onTap
              : () => showIncomingSnackBar(context),
          child: _row(context, incoming: true),
        ),
      );
    }

    final toggle = _toggle;
    if (toggle != null) {
      final change = _felt(context, toggle.onChanged);
      return MergeSemantics(
        child: InkWell(
          enableFeedback:
              AppScope.maybeRead(context)?.haptics.takesOverFeedback != true,
          onTap: change == null ? null : () => change(!toggle.value),
          child: _row(context, change: change),
        ),
      );
    }
    final open = onTap;
    if (open != null) {
      // The row's own haptic, after what it does (Plan-Haptics): a tap.
      final haptics = AppScope.maybeRead(context)?.haptics;
      return MergeSemantics(
        child: Semantics(
          button: true,
          expanded: expanded,
          child: InkWell(
            enableFeedback:
                AppScope.maybeRead(context)?.haptics.takesOverFeedback != true,
            onTap: () {
              open();
              haptics?.tap();
            },
            child: _row(context),
          ),
        ),
      );
    }
    return _row(context, mergeText: true);
  }

  /// A switch's [change], followed by the feel of the new value: pressed on,
  /// a tap off. Taken after the change, so that the Vibrate on touch row
  /// turning itself on is felt and turning itself off is not. The row and
  /// its switch both go through it.
  ValueChanged<bool>? _felt(BuildContext context, ValueChanged<bool>? change) {
    if (change == null) return null;
    final haptics = AppScope.maybeRead(context)?.haptics;
    return (value) {
      change(value);
      haptics?.toggle(value);
    };
  }

  Widget _row(
    BuildContext context, {
    bool incoming = false,
    bool mergeText = false,
    ValueChanged<bool>? change,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onSecondaryContainer : null;
    Widget dimmed(Widget child) =>
        incoming ? Opacity(opacity: kIncomingOpacity, child: child) : child;

    final Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        WholeWords(
          child: Text(
            title,
            style: theme.textTheme.titleMedium!.copyWith(
              color: titleColor ?? foreground,
            ),
          ),
        ),
        if (line case final line? when line.isNotEmpty)
          WholeWords(
            child: Text(
              line,
              maxLines: subtitleMaxLines,
              overflow: subtitleMaxLines == null ? null : TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: foreground ?? scheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (i, extra) in (subtitleLines ?? const <String>[]).indexed)
          Padding(
            padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : 6),
            child: WholeWords(
              child: Text(
                extra,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: foreground ?? scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );

    final toggle = _toggle;
    final Widget? end = toggle != null
        ? Switch(value: toggle.value, onChanged: incoming ? null : change)
        : trailing;

    // With large text the text block is tall, and an icon centred on it
    // floats mid-tile: it sits beside the title instead. The trailing
    // control follows it, so the row has one top edge.
    final topAligned = isLargeText(context) || incoming;
    final titleStyle = theme.textTheme.titleMedium!;
    final titleLine = MediaQuery.textScalerOf(context)
        .scale(titleStyle.fontSize! * (titleStyle.height ?? 1.3));
    Widget onTitleLine(Widget child) => topAligned
        ? ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(titleLine, 24)),
            child: Center(child: child),
          )
        : child;
    final row = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: topAligned
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: <Widget>[
          if (leading != null) ...<Widget>[
            onTitleLine(
              dimmed(
                IconTheme.merge(
                  data: IconThemeData(
                    color: titleColor ?? foreground ?? scheme.onSurfaceVariant,
                  ),
                  child: leading!,
                ),
              ),
            ),
            SizedBox(width: leadingGap),
          ],
          Expanded(
            child: incoming
                // Measured here, after the leading and trailing widgets have
                // taken their room, so the rule is judged against the space
                // the text and badge actually share. Judged against the whole
                // row, a wide trailing control (the language picker) left the
                // title a letter wide.
                ? LayoutBuilder(
                    builder: (context, constraints) =>
                        incomingBadgeFitsBeside(context, constraints.maxWidth)
                        ? Row(
                            children: <Widget>[
                              Expanded(child: dimmed(text)),
                              const SizedBox(width: 12),
                              const IncomingBadge(),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              dimmed(text),
                              const SizedBox(height: 8),
                              const IncomingBadge(),
                            ],
                          ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      mergeText ? MergeSemantics(child: text) : dimmed(text),
                      if (action != null) ...<Widget>[
                        const SizedBox(height: 12),
                        action!,
                      ],
                    ],
                  ),
          ),
          if (end != null) ...<Widget>[
            SizedBox(width: trailingGap),
            // In a 48 px slot, aligned to the end, so that a switch, a
            // chevron and a value end on one right edge (#848, owner,
            // 2026-10-25).
            onTitleLine(
              dimmed(
                IgnorePointer(
                  ignoring: incoming,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 48),
                    alignment: AlignmentDirectional.centerEnd,
                    child: end,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return selected ? Ink(color: scheme.secondaryContainer, child: row) : row;
  }
}
