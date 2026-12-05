import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/dictionary/dictionary_entry.dart';
import '../../core/progress/recent_answers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/target_text.dart';
import 'words_parts.dart';
import 'words_text.dart';

/// A word of the Words tab's list, as a card in the Decks style (the approved
/// mockup, words-tab.md, section 1): the headword large, its reading and IPA
/// with the part of speech as a chip, a one-line meaning, and at the top end
/// where the word stands in the learner's decks, or a quiet note that it is
/// in none. Entries that share one headword (mañana, banco) are one card,
/// with a numbered line for each meaning.
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.entries,
    required this.level,
    required this.standingKnown,
    required this.onlyInside,
    required this.onTap,
    this.matchedForm,
  });

  /// The entries of the headword, in pack order; never empty.
  final List<DictionaryEntry> entries;

  /// The word's standing, or null when it is in none of the decks.
  final MasteryLevel? level;

  /// Whether the standing has been worked out: before it, no marker shows.
  final bool standingKnown;

  /// Whether the word is in the decks only inside phrases or sentences, so it
  /// is New and says it is in the decks, not that a card is that word.
  final bool onlyInside;

  /// Opens the entry of [number].
  final ValueChanged<int> onTap;

  /// The inflected form the learner typed, when it brought this word.
  final String? matchedForm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.read(context);
    final first = entries.first;
    final info = state.shownLanguage == null
        ? null
        : state.languageByCode(state.shownLanguage!);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final sound = <String>[
      ?first.reading,
      if (first.ipa != null) '/${first.ipa}/',
    ].join(l10n.commonListSeparator);
    final many = entries.length > 1;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(first.number),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (matchedForm != null)
                      Text(l10n.wordsMatchedForm(matchedForm!), style: muted),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: info == null
                              ? Text(
                                  first.headword,
                                  style: theme.textTheme.titleLarge,
                                )
                              : TargetText(
                                  first.headword,
                                  language: info,
                                  fontSize: 22,
                                  textAlign: TextAlign.start,
                                ),
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 140),
                          child: _standing(l10n, theme),
                        ),
                      ],
                    ),
                    if (sound.isNotEmpty || !many)
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (sound.isNotEmpty) Text(sound, style: muted),
                          if (!many) _PosChip(entry: first),
                        ],
                      ),
                    if (!many)
                      Text(
                        _gloss(first),
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      for (final (i, e) in entries.indexed)
                        Container(
                          margin: const EdgeInsetsDirectional.only(top: 6),
                          padding: const EdgeInsetsDirectional.only(top: 6),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              Text('${i + 1}', style: muted),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _gloss(e),
                                  style: theme.textTheme.bodyMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _PosChip(entry: e),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _gloss(DictionaryEntry e) =>
      e.senses.isEmpty ? '' : e.senses.first.gloss;

  Widget _standing(AppLocalizations l10n, ThemeData theme) {
    if (!standingKnown) return const SizedBox.shrink();
    final scheme = theme.colorScheme;
    final value = level;
    if (value == null) {
      return Text(
        l10n.wordsNotInDeck,
        textAlign: TextAlign.end,
        style: theme.textTheme.labelSmall!.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    if (onlyInside && value == MasteryLevel.fresh) {
      return Container(
        constraints: const BoxConstraints(minHeight: 26),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outline),
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        child: Text(
          l10n.wordsInDecksNew,
          style: theme.textTheme.labelMedium!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return StatusPill(level: value);
  }
}

/// The part of speech, as a small outlined chip.
class _PosChip extends StatelessWidget {
  const _PosChip({required this.entry});

  final DictionaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 7,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadii.mark),
      ),
      child: Text(
        posLine(l10n, entry.pos, entry.gender),
        style: theme.textTheme.labelSmall!.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
