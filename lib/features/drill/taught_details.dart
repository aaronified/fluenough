import 'package:flutter/material.dart' hide Card;

import '../../app/app_state.dart';
import '../../app/letter_cards.dart';
import '../../app/app_scope.dart';
import '../../app/settings.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/reading_first.dart';
import '../../ui/widgets/target_text.dart';
import '../decks/card_bases.dart';
import '../decks/card_blocks.dart';
import '../decks/card_notes.dart';
import '../review/alike_warning.dart';
import 'drill_session.dart';
import 'ipa_examples.dart';
import 'one_note.dart';
import 'pair_compare.dart';
import '../decks/ipa_info_dot.dart';

/// How [TaughtDetails] shows a word's reading.
enum TaughtReading {
  /// The reading first, as large as the word would be, with the word in its
  /// script smaller under it: a language learned without its alphabet, or
  /// one whose script is not yet expected. Both always show, whatever Show
  /// romanisation says.
  first,

  /// The word in its script, its reading under it, always: the lesson's
  /// teach card.
  always,

  /// The word in its script, its reading under it while Latin-letter readings
  /// is on: a review of a language learned with its alphabet.
  bySetting;

  /// How a review shows the reading of the word [session] asks: reading
  /// first for a language learned without its alphabet (as recognition
  /// does), else under the word as Latin-letter readings says.
  static TaughtReading inReview(DrillSession session) =>
      session.readsFirst ? first : bySetting;
}

/// What a word's lesson showed of it (ADR-0024), shown again in a review once
/// the question is answered, as the lesson's teach card showed it before the
/// one-screen `TeachCard` (#691) replaced that: the word, its reading and its IPA while IPA pronunciations is on, its meaning, its notes, its base words
/// on one line ([BaseLine], #410) and its first example, 12 apart and
/// centred. Its note is one of its notes but a pair note ([shownNoteList]), shown one at a time
/// ([OneNote]); a pair note's text is the care note of the warning below.
///
/// A review shows it once the question is answered, never before, so that it
/// gives nothing away:
/// leave out the [word] where the question showed it all along, and the
/// [meaning] where it asked for it. A card with no note and no example has
/// neither. With nothing at all to show, this is empty, so keep it off the
/// drill's card then, or the card's spacing leaves a gap.
///
/// A word that sounds or looks like a rude word ends with the warning
/// ([AlikeWarning]), which is why this shows only once the word is shown
/// or answered: seen, heard, spoken and written words alike.
///
/// Put it on the drill's card, which scrolls, not in the frame's fixed
/// foot. It measures like any other child of the card (see `DrillFrame`):
/// the note is padded, not boxed, so that the frame measures it at the
/// width it is laid out at.
class TaughtDetails extends StatelessWidget {
  const TaughtDetails({
    super.key,
    required this.card,
    required this.language,
    required this.reading,
    this.word = true,
    this.wordSize,
    this.wordColor,
    this.meaning = true,
    this.between,
  });

  final Card card;
  final LanguageInfo language;

  /// How the card's reading shows, if it has one.
  final TaughtReading reading;

  /// Whether to show the word and its reading.
  final bool word;

  /// The word's size at a card text scale of 1, or null for the big text
  /// of the teach card, sized by its length.
  final double? wordSize;

  /// The word's colour, or null for the card's own.
  final Color? wordColor;

  /// Whether to show the meaning.
  final bool meaning;

  /// Between the word and its meaning, and the note: the speaker, which the
  /// teach card has there. Keep its key stable, so that it does not play
  /// again.
  final Widget? between;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final settings = state.settings;
    // Live, as the reading's line follows Latin-letter readings, the IPA's
    // IPA pronunciations, and the warnings name a rude word only while adult content
    // is on.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final warnings = AlikeWarning.forCard(state, card, language);
        final theme = Theme.of(context);
        final bases = basesOf(state, card, language);
        // The word it sounds almost like, with Compare (#423): only once the
        // question is answered, which is when this shows.
        // A card told to show no warning shows none (as the teach card does).
        final compare = card.warning == 'none'
            ? null
            : pairPartnerOf(state, card);
        final lines = readingLines(
          context,
          reading: card.reading,
          ipa: card.ipa,
          target: card.target,
          showReading: _showsReading(settings),
        );
        final children = <Widget>[
          if (word) ...<Widget>[
            ..._word(state, theme, lines.reading, lines.swapped),
            // How it is said, under the word and its reading (ADR-0025).
            if (lines.ipa case final ipa?)
              IpaWithInfo(ipa, card: card, fontSize: 16),
          ],
          if (meaning)
            Text(
              card.native,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
          ?between,
          // Padding, not a max-width box: DrillFrame measures the card's
          // intrinsic height, and a ConstrainedBox reports its child's
          // height at the full width, so wrapped notes would overflow.
          // 19 each side is the design's 280 on a phone's 318 card.
          if (shownNoteList(card).isNotEmpty)
            OneNote(card: card, notes: shownNoteList(card)),
          // One line, padded as a note is, so as not to crowd the card.
          if (bases.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 19),
              child: BaseLine(
                bases: bases,
                language: language,
                reading: _showsReading(settings),
                fontSize: 14,
              ),
            ),
          // An IPA card shows every example, each marked as sounding as the
          // card says or not, and each with its own voice (ADR-0041).
          if (card.examples.isNotEmpty && language.isIpa)
            IpaExamples(card: card, language: language)
          else if (card.examples.isNotEmpty)
            // Read as the word above it is (#2479).
            TaughtExample(
              example: card.examples.first,
              language: language,
              showReading: _showsReading(settings),
            ),
          ...warnings,
          if (compare != null)
            SimilarBlock(
              similar: (
                kind: SimilarKind.sound,
                partner: compare.partner,
                text: compare.care,
                meanings: const <String>[],
              ),
              language: language,
              titled: false,
              action: PairCompareButton(
                card: card,
                partner: compare.partner,
                language: language,
              ),
            ),
        ];
        if (children.isEmpty) return const SizedBox.shrink();
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: children,
        );
      },
    );
  }

  bool _showsReading(SettingsNotifier settings) => switch (reading) {
    TaughtReading.first || TaughtReading.always => true,
    TaughtReading.bySetting => settings.showRomanisation,
  };

  /// The word, or its reading first, and its reading under it when it shows.
  List<Widget> _word(
    AppState state,
    ThemeData theme,
    String? shownReading,
    bool swapped,
  ) {
    final reading = shownReading;
    final size = wordSize;
    // A letter stays the large line, as on the card that taught it (#2476).
    if (reading != null &&
        this.reading == TaughtReading.first &&
        !isLetterCard(state, card)) {
      return <Widget>[
        ReadingFirst(
          reading: reading,
          target: card.target,
          card: card,
          language: language,
          fontSize: size ?? 48,
          color: wordColor,
          ipaFont: swapped,
          readingWrapper: (r) =>
              ReadingWithInfo(reading: r, card: card, swapped: swapped),
        ),
      ];
    }
    return <Widget>[
      if (size == null)
        TargetText.hero(
          card.target,
          language: language,
          color: wordColor,
          card: card,
          // Answered: the meaning is shown.
          semanticLabel: card.native,
        )
      else
        TargetText.card(
          card.target,
          language: language,
          fontSize: size,
          color: wordColor,
          card: card,
          semanticLabel: card.native,
        ),
      if (reading != null)
        ReadingWithInfo(
          swapped: swapped,
          card: card,
          reading: ReadingText(
            reading,
            swapped: swapped,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge!.copyWith(
              fontSize: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
    ];
  }
}

/// An example sentence under the meaning: the target sentence, bold, its
/// IPA while IPA pronunciations is on, over its translation. With
/// [showReading], the example's reading under the sentence, as the teach card
/// shows it.
class TaughtExample extends StatelessWidget {
  const TaughtExample({
    super.key,
    required this.example,
    required this.language,
    this.showReading = false,
  });

  final CardExample example;
  final LanguageInfo language;
  final bool showReading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = readingLines(
      context,
      reading: example.reading,
      ipa: example.ipa,
      target: example.target,
      showReading: showReading,
    );
    final reading = lines.reading;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context)!.drillExample,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (example.targetScripts.isEmpty)
              TargetText.card(
                example.target,
                language: language,
                fontSize: 16,
                color: scheme.onSurface,
              )
            else
              _SpelledExample(example: example, language: language),
            if (reading != null)
              ReadingText(
                reading,
                swapped: lines.swapped,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (lines.ipa case final ipa?) IpaLine(ipa),
            const SizedBox(height: 2),
            Text(
              example.native,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An example with more than one spelling (`target_scripts`, ADR-0053), in
/// the script the learner learns, with the other beneath it, smaller: a
/// Japanese example in kanji with its kana line, as a card shows its other
/// spellings (`TargetText`).
class _SpelledExample extends StatelessWidget {
  const _SpelledExample({required this.example, required this.language});

  final CardExample example;
  final LanguageInfo language;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final color = Theme.of(context).colorScheme.onSurface;
    return ListenableBuilder(
      listenable: state.settings,
      builder: (context, _) {
        final shown = state.exampleShown(example, language);
        final others = state.exampleOtherSpellings(example, language);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TargetText.card(
              shown.text,
              language: shown.language,
              fontSize: 16,
              color: color,
            ),
            for (final other in others)
              TargetText.card(
                other.text,
                language: other.language,
                fontSize: 12,
                color: color,
              ),
          ],
        );
      },
    );
  }
}
