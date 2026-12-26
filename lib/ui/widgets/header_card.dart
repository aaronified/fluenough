import 'package:flutter/material.dart';

import '../theme.dart';

/// The design language's card with a header band (wiki/Design-Language.md): a
/// [HeaderBand] of [badge], [title] and the line under it, then [child] on the
/// card's own fill.
///
/// The card adds no label of its own, and the caller keeps its semantics. A
/// card that is one target as a whole draws the [HeaderBand] in its own ink.
class HeaderCard extends StatelessWidget {
  const HeaderCard({
    super.key,
    required this.badge,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.bandKey,
    this.child,
  });

  /// The [HeaderBand]'s key, so that a test taps the band and not the tiles
  /// under it.
  final Key? bandKey;

  /// A `DeckGlyph` of [CardBadge.size], filled, or a [CardBadge].
  final Widget badge;
  final Widget title;
  final Widget? subtitle;

  /// A chevron or one icon button, at the end of the band.
  final Widget? trailing;

  /// A tap anywhere on the band, which ripples on it.
  final VoidCallback? onTap;

  /// Under the band. It pads itself.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: AppCards.shape(scheme),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeaderBand(
            key: bandKey,
            badge: badge,
            title: title,
            subtitle: subtitle,
            trailing: trailing,
            onTap: onTap,
          ),
          ?child,
        ],
      ),
    );
  }
}

/// The tinted band at the top of a card: [badge], [title] and a line under it
/// on `secondaryContainer`. It is an [Ink], so it needs a [Material] around it.
///
/// The band's text is `onSecondaryContainer`: [title] in `titleMedium`,
/// [subtitle] in `bodySmall`, both without a style of their own that sets a
/// colour, and the icons of [trailing] take it too. An `IconButton` or a
/// `TargetText` there is given the colour by its caller.
///
/// The title and the line under it are read as one, with the band's tap where
/// it has one.
class HeaderBand extends StatelessWidget {
  const HeaderBand({
    super.key,
    required this.badge,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Widget badge;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = scheme.onSecondaryContainer;
    final heading = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DefaultTextStyle(
          style: theme.textTheme.titleMedium!.copyWith(color: ink),
          child: title,
        ),
        if (subtitle case final line?) ...<Widget>[
          const SizedBox(height: 2),
          DefaultTextStyle(
            style: theme.textTheme.bodySmall!.copyWith(color: ink),
            child: line,
          ),
        ],
      ],
    );
    final band = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      child: ConstrainedBox(
        // With the padding, at least 64 tall, and taller where the text is.
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: <Widget>[
            badge,
            const SizedBox(width: 12),
            Expanded(
              // A band that opens something is one node with its tap already,
              // and a merged node of its own would take the words out of it.
              child: onTap == null ? MergeSemantics(child: heading) : heading,
            ),
            if (trailing case final end?) ...<Widget>[
              const SizedBox(width: 12),
              IconTheme.merge(
                data: IconThemeData(color: ink),
                child: end,
              ),
            ],
          ],
        ),
      ),
    );
    return Ink(
      color: scheme.secondaryContainer,
      child: onTap == null ? band : InkWell(onTap: onTap, child: band),
    );
  }
}

/// The badge of a [HeaderCard] that is about no one language: [icon] on a
/// `primary` square.
class CardBadge extends StatelessWidget {
  const CardBadge({super.key, required this.icon});

  /// A header badge's width and height. It does not follow the text size.
  static const double size = 48;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Icon(icon, color: scheme.onPrimary),
    );
  }
}

/// The tiles of a [HeaderCard], in its child: two to a row, a [CardTile.wide]
/// one alone, the tiles of a row as tall as the taller.
class CardTiles extends StatelessWidget {
  const CardTiles({super.key, required this.tiles});

  final List<CardTile> tiles;

  @override
  Widget build(BuildContext context) {
    final rows = <List<CardTile>>[];
    for (final tile in tiles) {
      final last = rows.lastOrNull;
      if (tile.wide || last == null || last.length == 2 || last.first.wide) {
        rows.add(<CardTile>[tile]);
      } else {
        last.add(tile);
      }
    }
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          for (final row in rows)
            if (row.first.wide)
              _CardTileView(row.first)
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: <Widget>[
                    for (final tile in row)
                      Expanded(child: _CardTileView(tile)),
                    if (row.length == 1) const Spacer(),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// One setting of a card: [icon] and [label], then [value] with a drop arrow
/// where a tap changes it.
class CardTile {
  const CardTile({
    this.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.semanticsLabel,
    this.onTap,
    this.wide = false,
  });

  /// The key of the tile's tap target.
  final Key? key;
  final IconData icon;
  final String label;

  /// A [Text], or a [Wrap] of [CardChip]s.
  final Widget value;

  /// All a screen reader says of the tile.
  final String semanticsLabel;
  final VoidCallback? onTap;

  /// Whether it takes a row of its own.
  final bool wide;
}

class _CardTileView extends StatelessWidget {
  const _CardTileView(this.tile);

  final CardTile tile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      button: tile.onTap != null,
      label: tile.semanticsLabel,
      onTap: tile.onTap,
      excludeSemantics: true,
      child: Material(
        color: scheme.surface,
        borderRadius: AppRadii.fieldRadius,
        // hint-ok: shows text
        child: InkWell(
          key: tile.key,
          borderRadius: AppRadii.fieldRadius,
          onTap: tile.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  Row(
                    spacing: 6,
                    children: <Widget>[
                      Icon(tile.icon, size: 16, color: scheme.primary),
                      Expanded(
                        child: Text(
                          tile.label,
                          style: theme.textTheme.labelSmall!.copyWith(
                            fontWeight: FontWeight.w400,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: DefaultTextStyle(
                          style: theme.textTheme.titleSmall!.copyWith(
                            color: scheme.onSurface,
                          ),
                          child: tile.value,
                        ),
                      ),
                      if (tile.onTap != null)
                        Icon(
                          Icons.arrow_drop_down,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of a tile's values where there are several.
class CardChip extends StatelessWidget {
  const CardChip(
    this.label, {
    super.key,
    required this.colors,
    this.leading = const <Widget>[],
  });

  final String label;

  /// The chip's fill, and what is written on it.
  final ModeColor colors;

  /// Drawn before the label, in its colour: an icon, a letter.
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium!.copyWith(
      fontWeight: FontWeight.w500,
      color: colors.onContainer,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.onContainer, size: 16),
          child: DefaultTextStyle.merge(
            style: style,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: <Widget>[
                ...leading,
                Flexible(child: Text(label, style: style)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
