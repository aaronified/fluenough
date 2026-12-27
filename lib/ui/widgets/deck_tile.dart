import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/deck_catalog.dart';
import '../../core/models/deck.dart';
import '../../l10n/app_localizations.dart';
import '../language_name.dart';
import '../theme.dart';
import 'borrowed_tag.dart';
import 'incoming.dart';
import 'whole_words.dart';

/// A deck's one character on a rounded `secondaryContainer` tile, or with
/// [filled], on a `primary` one, for the header band of a card
/// (`HeaderCard`), which is `secondaryContainer` itself.
///
/// Sizes in the design: 56 on the deck list, 52 on Today and the import
/// preview, 64 on a deck's screen, 48 in a header band. [language] sets the
/// locale the glyph is drawn in, so a CJK character takes the right regional
/// form.
class DeckGlyph extends StatelessWidget {
  const DeckGlyph({
    super.key,
    required this.glyph,
    this.language,
    this.size = 56,
    this.filled = false,
    this.muted = false,
  });

  final String glyph;
  final LanguageInfo? language;
  final double size;
  final bool filled;

  /// Grey, for a language that cannot be changed.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final code = language?.code;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: muted
              ? scheme.surfaceContainerHighest
              : filled
              ? scheme.primary
              : scheme.secondaryContainer,
          // Follows the tile's size on purpose, so a glyph tile keeps its shape
          // at any size.
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Text(
          glyph,
          locale: code == null ? null : Locale(code),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: muted
                ? scheme.onSurfaceVariant
                : filled
                ? scheme.onPrimary
                : scheme.onSecondaryContainer,
            fontSize: size * 0.43,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

/// The pill at the end of a deck row.
enum DeckBadgeKind {
  /// "9 due", in `primary`: reviews due now. New cards are not due, so a
  /// deck never studied is not "due".
  due,

  /// "Pending": nothing is due, and the deck is in a unit Today is teaching
  /// new cards from, the current unit of its course's path or the next
  /// (ADR-0013).
  pending,

  /// "Not done": nothing is due, but some cards are not yet learned. A deck
  /// starts here, and stays here once the day's new cards are spent.
  notDone,

  /// "Done": every card learned, in every skill the learner has on, and
  /// nothing due, or placed as known (ADR-0013). The deck can still be
  /// revised, or a placed one studied.
  done,

  /// "Feature incoming", for a deck this version cannot drill at all: one
  /// whose cards' drills are all incoming, such as a grammar deck before its
  /// drill (#14). Never "Done", which would claim it had been studied. Drawn as the app's
  /// [IncomingBadge], under the deck's meta line: too wide to share a phone
  /// row with the name.
  incoming,

  /// "Start", for a deck in a language the profile does not learn.
  start,

  /// A deck file that could not be read.
  error,
}

/// The badge on a deck row.
class DeckBadge extends StatelessWidget {
  const DeckBadge({super.key, required this.kind, this.count = 0});

  /// [entry]'s badge on the Decks tab and Today. A deck with nothing this
  /// version can drill is incoming. For a language the current profile
  /// learns: the reviews due now; else Done if placement placed it; else
  /// Pending if Today is teaching its unit; else Not done while any card is
  /// still to learn, whatever today's new-card cap allows, or nothing is
  /// learned yet; else Done. Otherwise Start.
  factory DeckBadge.forEntry(AppState state, DeckEntry entry) {
    if (!state.canDrill(entry)) {
      return const DeckBadge(kind: DeckBadgeKind.incoming);
    }
    if (!state.currentProfile.learns(entry.language.code)) {
      return const DeckBadge(kind: DeckBadgeKind.start);
    }
    final counts = state.countsFor(entry);
    if (counts.due > 0) {
      return DeckBadge(kind: DeckBadgeKind.due, count: counts.due);
    }
    if (state.isPlaced(entry)) {
      return const DeckBadge(kind: DeckBadgeKind.done);
    }
    if (state.isPending(entry) && state.hasNotStudied(entry)) {
      return const DeckBadge(kind: DeckBadgeKind.pending);
    }
    // A deck with nothing learned is never Done, even when the skills on
    // leave nothing in it to drill.
    return state.hasNotStudied(entry) || counts.learned == 0
        ? const DeckBadge(kind: DeckBadgeKind.notDone)
        : const DeckBadge(kind: DeckBadgeKind.done);
  }

  final DeckBadgeKind kind;

  /// For [DeckBadgeKind.due].
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final pill = switch (kind) {
      DeckBadgeKind.due => (
        l10n.commonDueBadge(count),
        scheme.primary,
        scheme.onPrimary,
      ),
      DeckBadgeKind.pending => (
        l10n.commonPendingBadge,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      DeckBadgeKind.notDone => (
        l10n.commonNotDoneBadge,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      DeckBadgeKind.done => (
        l10n.commonDoneBadge,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      DeckBadgeKind.start => (
        l10n.commonStartBadge,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      DeckBadgeKind.incoming => null,
      DeckBadgeKind.error => (
        l10n.decksBrokenBadge,
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };
    if (pill == null) return const IncomingBadge();
    final (text, bg, fg) = pill;
    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      // Sized to the text, not to whatever width the row allows.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: WholeWords(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge!
                .copyWith(color: fg, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

/// A deck row, as Today and the deck list draw it: glyph, name, a meta line
/// ("Hindi (hin) · 40 cards"), and a badge: at the end of the row, or under
/// the meta line when it is [DeckBadgeKind.incoming]. Put it inside a
/// `GroupedList`, which gives it its background and corners.
class DeckTile extends StatelessWidget {
  const DeckTile({
    super.key,
    required this.entry,
    required this.badge,
    this.onTap,
    this.glyphSize = 56,
    this.meta,
    this.borrowed,
  });

  final DeckEntry entry;
  final DeckBadge badge;
  final VoidCallback? onTap;

  /// The second line, when it is not [metaFor]'s: a theme deck shows its
  /// place on the path and its progress instead.
  final String? meta;

  /// The language [entry] is explained in, when its course borrows it from
  /// another than its own (ADR-0064): it is marked "in English".
  final LanguageInfo? borrowed;

  /// 56 on the deck list, 52 on Today.
  final double glyphSize;

  /// The meta line for [entry]: its language, ISO 639-3 code and size, in
  /// passages for a reading deck (#98).
  static String metaFor(AppLocalizations l10n, DeckEntry entry) {
    final language = entry.language;
    final name = l10n.languageNameOf(language.code, language.name);
    if (entry.deck.kind == DeckKind.reading && entry.bundled) {
      return l10n.deckMetaReading(
        name,
        language.iso639_3,
        entry.deck.passages.length,
      );
    }
    return entry.bundled
        ? l10n.deckMeta(name, language.iso639_3, entry.itemCount)
        : l10n.deckMetaImported(name, language.iso639_3, entry.itemCount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final incoming = badge.kind == DeckBadgeKind.incoming;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: <Widget>[
              DeckGlyph(
                glyph: entry.glyph,
                language: entry.language,
                size: glyphSize,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    WholeWords(
                      child: Text(
                        entry.deck.name,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 2),
                    WholeWords(
                      child: Text(
                        meta ?? metaFor(l10n, entry),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (borrowed case final language?) ...<Widget>[
                      const SizedBox(height: 4),
                      BorrowedTag(language: language),
                    ],
                    if (incoming) ...<Widget>[const SizedBox(height: 8), badge],
                  ],
                ),
              ),
              if (!incoming) ...<Widget>[
                const SizedBox(width: 12),
                // A long label, or a large text size, wraps rather than
                // squeezing out the name.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: badge,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
