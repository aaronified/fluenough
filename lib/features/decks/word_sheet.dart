import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/culture.dart';
import '../../app/letter_cards.dart';
import '../../app/unlocks.dart';
import '../../app/deck_catalog.dart';
import '../../core/decks/adult_gate.dart';
import '../../core/decks/other_meanings.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/scheduling/skill_difficulty.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/card_picture.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/content_report.dart';
import '../../ui/widgets/speaker.dart';
import '../../ui/widgets/target_text.dart';
import '../../ui/theme.dart';
import '../culture/creator_sheet.dart';
import '../culture/culture_parts.dart';
import '../drill/ipa_examples.dart';
import '../review/alike_warning.dart';
import '../review/review_flow_page.dart' show showReviewCard;
import '../review/review_source.dart' show mayReviewCard;
import '../review/review_waiting.dart' show pairOf;
import '../review/review_words.dart';
import '../../core/review/review_session.dart' show QueueCardRef;
import 'card_bases.dart';
import 'card_blocks.dart';
import 'card_facts.dart';
import 'card_notes.dart';
import 'checked_by_line.dart';
import 'ipa_info_dot.dart';
import 'path_model.dart' show untaughtSentence;
import 'path_parts.dart' show joinParts, masteryName;
import 'wiktionary_links.dart';

/// Opens [card]'s card in a sheet over a unit's screen.
Future<void> showWordSheet(
  BuildContext context, {
  required Card card,
  required LanguageInfo language,
}) {
  AppScope.read(context).offerFonts(language);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => WordSheet(card: card, language: language),
  );
}

/// The tag that marks a rude card: one an `audience: adult` deck would hold
/// (#96, docs/plans/offensive-words.md). No bundled card carries it yet.
const String rudeTag = adultTag;

/// Whether [card] is a rude word: tagged so, or in a deck tagged so.
bool isRude(Card card, DeckEntry? deck) => isRudeCard(card, deck?.deck);

/// Whether the learner has turned adult content on, in Settings' "Adult
/// content (18+)" (#96). Off, a rude word is hidden. Read it inside a
/// `ListenableBuilder` on the settings, so that switching it off hides the
/// word at once.
bool adultContentOn(AppState state) => state.settings.adultContent;

/// The word sheet: everything a card has, inline and unfolded, from a word's
/// row on a deck's or a unit's screen (owner, 2026-10-22, #691; it replaces
/// Inspect). Top to bottom: the word large, its reading, a speaker and its
/// IPA with an info dot, whose popup has each sound of the IPA, from the IPA
/// course, with its practice; the
/// meaning, its part of speech and gender, other meanings and accepted
/// answers; its picture; whose words a culture card quotes; its notes; the base words of its forms; the
/// warnings, each with its title; the dictionary entry; every example; the
/// facts that name it; its tags; how hard it has been in each skill, for
/// the learner; and last its id, where the learner stands with it, and
/// Report.
///
/// Where a minimal-pair partner, a word that sounds almost the same (its
/// `pair` or a pair note's), is rude, it carries the warning the drill cards
/// carry, "Careful when speaking" ([AlikeWarning]), which names the rude
/// word only with adult content on (docs/plans/offensive-words.md). Any
/// other partner it names is a "Sounds like another word" block, a
/// lookalike or homograph note a "Looks like another word" block
/// ([SimilarBlock]).
class WordSheet extends StatelessWidget {
  const WordSheet({
    super.key,
    required this.card,
    required this.language,
    this.showRude,
  });

  final Card card;
  final LanguageInfo language;

  /// Whether a rude partner is named; by default, whether adult content is
  /// on. For tests and the gallery.
  final bool? showRude;

  /// "Review this card", for a reviewer of the card's course.
  static const Key reviewCardKey = ValueKey<String>('word-review-card');

  /// Opens the review screen at this card, over the sheet: closing it
  /// returns to the card.
  void _reviewCard(BuildContext context, AppState state) {
    final deck = state.deckOf(card);
    if (deck == null) return;
    showReviewCard(
      context,
      pairOf(deck),
      QueueCardRef(deckId: deck.id, cardId: card.id),
    );
  }

  /// Whose words a culture card quotes (#2438): its source line, author, work,
  /// date and why it may be quoted, and under it the creator, who opens in
  /// their card, unless the language's "Show creator and legacy" is off.
  /// Nothing for a card that quotes no work.
  List<Widget> _work(BuildContext context, AppState state) {
    final line = cultureSourceLine(
      AppLocalizations.of(context)!,
      card.sourceBlock,
    );
    final creator =
        card.creators.isEmpty ||
            !state.settings.cultureFor(language.code).creators
        ? null
        : state.creatorsOf(language.code)?.byId(card.creators.first);
    final theme = Theme.of(context);
    return <Widget>[
      if (line != null)
        Text(
          line,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      if (creator != null)
        CreatorChip(language: language.code, creatorId: creator.id),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // Adult content is a setting: off again, the word hides at once.
    listenable: AppScope.of(context).settings,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    // With "IPA replaces transliteration" on, the IPA is the reading and its
    // small line goes (#697).
    final lines = readingLines(
      context,
      reading: card.reading,
      ipa: card.ipa,
      target: card.target,
    );
    final reading = lines.reading;
    final notes = proseNotes(card);
    final bases = basesOf(state, card, language);
    final rudeAlikes = rudeAlikesOf(state, card);
    final rudeIds = <String>{for (final a in rudeAlikes) a.partner.id};
    final similar = similarOf(state, card, except: rudeIds);
    final named = showRude ?? adultContentOn(state);
    final status = masteryName(
      l10n,
      state.recentAnswers.of(card.id),
      untaught: untaughtSentence(state, card),
    );
    final line = joinParts(l10n, <String>[?card.pos, ?card.gender]);
    // Only what adds to the meaning above it (#2481). A letter has none: its
    // other spellings are said below (#2480).
    final also = isLetterCard(state, card) && !isHanCharacter(card)
        ? const <String>[]
        : otherMeanings(card.native, card.altNative);
    final checked = checkedByOf(state.decksOf(language.code), card).length;
    final facts = state.factsNaming(card, language);
    final dictionary = card.dictionary;
    final wiktionary = wiktionaryLinksFor(state, card, language);
    final difficulties = SkillDifficulty.of(card.id, state.progress.stateOf);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // A word too wide for the sheet shrinks to fit; a phrase is
                // set smaller and wraps, never squeezed onto one line
                // (#2454).
                TargetText(
                  card.target,
                  language: language,
                  fontSize: TargetSizes.forLength(card.target, 52),
                  fontWeight: FontWeight.w500,
                  textAlign: listTextAlign(context),
                  card: card,
                  semanticLabel: card.native,
                ),
                if (reading != null)
                  ReadingWithInfo(
                    swapped: lines.swapped,
                    card: card,
                    reading: ReadingText(
                      reading,
                      swapped: lines.swapped,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                Row(
                  children: <Widget>[
                    if (state.hasVoice(language))
                      SpeakerIcon(
                        onPlay: () => state.speakCard(card, language),
                        label: l10n.drillPlay,
                      ),
                    if (lines.ipa case final line?) ...<Widget>[
                      Flexible(
                        child: IpaLine(line, textAlign: TextAlign.start),
                      ),
                      IpaInfoDot(card: card),
                    ],
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  card.native,
                  style: theme.textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (line.isNotEmpty)
                  Text(
                    line,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (also.isNotEmpty)
                  Text(
                    l10n.cardAlsoMeans(also.join(l10n.commonListSeparator)),
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (card.altTarget.isNotEmpty)
                  Text(
                    l10n.cardAlsoAccepted(
                      card.altTarget.join(l10n.commonListSeparator),
                    ),
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (card.hasPicture) Center(child: CardPicture(card, size: 120)),
            ..._work(context, state),
            for (final note in notes) NoteBlock(text: note, titled: true),
            if (bases.isNotEmpty) BaseLine(bases: bases, language: language),
            for (final alike in rudeAlikes)
              AlikeWarning(
                kind: alike.kind,
                named: named ? alike.partner : null,
                language: language,
                care: alike.care,
              ),
            for (final warning in similar)
              SimilarBlock(similar: warning, language: language),
            if (dictionary != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: <Widget>[
                  CardLabel(l10n.cardDictionaryHeading),
                  DictionaryView(
                    senses: dictionary.senses,
                    etymology: dictionary.etymology,
                    source: dictionary.source,
                  ),
                ],
              ),
            if (wiktionary.isNotEmpty)
              WiktionaryLinks(links: wiktionary, language: language),
            if (card.examples.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: <Widget>[
                  CardLabel(l10n.cardExamples),
                  // An IPA card shows every example, each marked as sounding
                  // as the card says or not, and each with its own voice
                  // (ADR-0041).
                  if (language.isIpa)
                    IpaExamples(card: card, language: language)
                  else
                    for (final example in card.examples)
                      ExampleBlock(example: example, language: language),
                ],
              ),
            // Under the example, small and muted: how many speakers checked
            // the card (frame 6 of the reviewer mockup).
            if (checked > 0)
              CheckedByLine(count: checked, alignment: MainAxisAlignment.start),
            // For a reviewer of this course (frame 4b), every detail of the
            // card on the review screen.
            if (mayReviewCard(state, state.deckOf(card), card))
              FilledButton.tonalIcon(
                key: WordSheet.reviewCardKey,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _reviewCard(context, state),
                icon: const Icon(Icons.flag_outlined, size: 20),
                label: Text(l10n.reviewThisCard),
              ),
            // After the examples and notes (#546), and only when a fact names
            // the card.
            if (facts.isNotEmpty) CardFacts(facts: facts),
            if (card.tags.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: <Widget>[
                  CardLabel(l10n.cardTags),
                  CardTags(tags: card.tags),
                ],
              ),
            if (difficulties.isNotEmpty) _Difficulties(difficulties),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.wordSheetLine(card.id, status),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showContentReport(
                    context,
                    ContentTarget.card(card.id, deck: state.deckOf(card)?.deck),
                  ),
                  icon: const Icon(Icons.bug_report_outlined, size: 20),
                  label: Text(l10n.cardReport),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How hard a card has been in each skill it has been answered in: a
/// heading, then a line a skill, "Hear: 7 of 10, harder" (FSRS's D,
/// docs/plans/difficulty-by-skill.md). Moved here from Inspect. Built only
/// for a card with at least one skill answered.
class _Difficulties extends StatelessWidget {
  const _Difficulties(this.difficulties);

  final List<SkillDifficulty> difficulties;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: <Widget>[
        CardLabel(l10n.cardDifficulty),
        for (final d in difficulties)
          Text(
            l10n.cardDifficultyIn(d.mode.name, d.shown, d.lean.name),
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}
