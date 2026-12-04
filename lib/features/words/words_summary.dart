import 'package:flutter/material.dart';

import '../../core/dictionary/pack_manifest.dart';
import '../../core/models/deck.dart' show LanguageInfo;
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/deck_tile.dart';
import 'words_text.dart';

/// How many of a language's deck words stand at each level.
typedef WordStanding = ({int known, int learning, int fresh});

/// The summary card at the top of the Words tab, like the course card of
/// Decks (the approved mockup, words-tab.md, section 1): the dictionary, its
/// headword count, how many of its words are in the learner's decks, a bar of
/// those words by standing, and, as its last row, where the words come from
/// with the info button.
class WordsSummary extends StatelessWidget {
  const WordsSummary({
    super.key,
    required this.glyph,
    required this.language,
    required this.languageName,
    required this.headwords,
    required this.standing,
    required this.sources,
    required this.onInfo,
  });

  final String glyph;
  final LanguageInfo? language;
  final String languageName;
  final int headwords;

  /// The standing of the words in the decks, or null while it is worked out.
  final WordStanding? standing;

  /// The pack's sources, by code.
  final Map<String, PackSource> sources;

  /// Opens the info sheet.
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final counts = standing;
    final inDecks = counts == null
        ? 0
        : counts.known + counts.learning + counts.fresh;
    final source = sourceLine(l10n, sources);
    return Container(
      margin: const EdgeInsetsDirectional.only(top: 4, bottom: 12),
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MergeSemantics(
            child: Row(
              children: <Widget>[
                DeckGlyph(glyph: glyph, language: language, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.wordsSummaryTitle(languageName),
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        l10n.wordsSummaryHeadwords(wordCount(l10n, headwords)),
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (counts != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.wordsSummaryInDecks(wordCount(l10n, inDecks)),
              style: theme.textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (inDecks > 0) ...<Widget>[
              const SizedBox(height: 10),
              _Bar(standing: counts),
              const SizedBox(height: 8),
              _Legend(standing: counts),
            ],
          ],
          const SizedBox(height: 4),
          Divider(height: 16, color: scheme.outlineVariant),
          InkWell(
            onTap: onInfo,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      source ?? l10n.wordsInfoTooltip,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.wordsInfoTooltip,
                    icon: const Icon(Icons.info_outline),
                    onPressed: onInfo,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Words and meanings from Wiktionary (CC BY-SA 4.0); examples from Tatoeba
/// (CC BY 2.0 FR)": only the sources the pack has, each with its licence.
/// It says where the content comes from, nothing about how it was checked.
String? sourceLine(AppLocalizations l10n, Map<String, PackSource> sources) {
  String? named(String code) {
    final source = sources[code];
    if (source == null || source.name.isEmpty) return null;
    final licence = source.licence;
    return licence == null || licence.isEmpty
        ? source.name
        : l10n.wordsSourceLicence(source.name, licence);
  }

  final words = named('w');
  final examples = named('t');
  if (words != null && examples != null) {
    return l10n.wordsSourceBoth(
      l10n.wordsSourceWords(words),
      l10n.wordsSourceExamples(examples),
    );
  }
  if (words != null) return l10n.wordsSourceWords(words);
  if (examples != null) return l10n.wordsSourceExamplesOnly(examples);
  return null;
}

/// The bar of the deck words by standing: Known solid, Learning striped, New
/// an empty track, each as long as its count.
class _Bar extends StatelessWidget {
  const _Bar({required this.standing});

  final WordStanding standing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    Widget part(int count, Widget child) => count == 0
        ? const SizedBox.shrink()
        : Expanded(flex: count, child: child);
    return Semantics(
      image: true,
      label: l10n.wordsBarLabel(
        standing.known,
        standing.learning,
        standing.fresh,
      ),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 10,
          child: Row(
            spacing: 2,
            children: <Widget>[
              part(
                standing.known,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(AppRadii.mark),
                  ),
                ),
              ),
              part(
                standing.learning,
                CustomPaint(
                  painter: _Stripes(scheme.primary),
                  child: const SizedBox.expand(),
                ),
              ),
              part(
                standing.fresh,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadii.mark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The diagonal stripes of the Learning segment, inside an outline, so that
/// its shape differs from Known's and not only its colour.
class _Stripes extends CustomPainter {
  const _Stripes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppRadii.mark),
    );
    canvas.save();
    canvas.clipRRect(box);
    final line = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (var x = -size.height; x < size.width + size.height; x += 6) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
    canvas.restore();
    canvas.drawRRect(
      box.deflate(0.75),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_Stripes old) => old.color != color;
}

/// The bar's legend: a word and a number for each segment.
class _Legend extends StatelessWidget {
  const _Legend({required this.standing});

  final WordStanding standing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String item(String name, int count) =>
        l10n.wordsLegendItem(name, wordCount(l10n, count));
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: <Widget>[
        Text(item(l10n.unitKnown, standing.known), style: style),
        Text(item(l10n.wordsLearning, standing.learning), style: style),
        Text(item(l10n.unitNew, standing.fresh), style: style),
      ],
    );
  }
}
