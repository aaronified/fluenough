import 'package:flutter/material.dart';

import 'ipa_line.dart';

import '../../core/models/card.dart' as model;
import '../../core/models/deck.dart';
import '../theme.dart';
import 'target_text.dart';

/// A word for a language learned without its alphabet: its [reading] first,
/// as large as the word would be, then the word in its script, smaller.
/// Both always show, whatever Latin-letter readings says.
class ReadingFirst extends StatelessWidget {
  const ReadingFirst({
    super.key,
    required this.reading,
    required this.target,
    required this.language,
    required this.fontSize,
    this.card,
    this.color,
    this.alignment = CrossAxisAlignment.center,
    this.ipaFont = false,
    this.readingWrapper,
  });

  final String reading;
  final String target;
  final LanguageInfo language;

  /// The card [target] is the word of, which shows it in the script the
  /// learner learns, as [TargetText.card] does. Null shows it as given.
  final model.Card? card;

  /// The reading's size as a word, smaller for a phrase; the script is shown at two thirds of it.
  final double fontSize;

  /// The reading's colour; the script is muted.
  final Color? color;

  /// Where the two lines sit across each other: centred as a card's face,
  /// at the start where the word is left-aligned (the teach card).
  final CrossAxisAlignment alignment;

  /// The reading is the IPA (#697): its fonts are tried behind the theme's.
  final bool ipaFont;

  /// Wraps the reading line, to put the IPA's info dot beside it when the
  /// reading is the IPA.
  final Widget Function(Widget reading)? readingWrapper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A phrase or a sentence is smaller, as its script would be (#2453).
    final size = TargetSizes.forLength(reading, fontSize);
    final readingText = ReadingText(
      reading,
      swapped: ipaFont,
      textAlign: alignment == CrossAxisAlignment.start
          ? TextAlign.start
          : TextAlign.center,
      style: theme.textTheme.headlineMedium!.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: <Widget>[
        readingWrapper?.call(readingText) ?? readingText,
        TargetText.card(
          target,
          language: language,
          card: card,
          fontSize: size * 2 / 3,
          color: theme.colorScheme.onSurfaceVariant,
          textAlign: alignment == CrossAxisAlignment.start
              ? TextAlign.start
              : TextAlign.center,
        ),
      ],
    );
  }
}
