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
    this.child,
  });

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
