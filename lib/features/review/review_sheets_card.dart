part of 'review_sheets.dart';

/// Opens [card] of [deck] as a lesson shows it, with "Looks right" and
/// "Suggest a change" (the approved card in reviewer mode); a rude word
/// with its level, type, friendliness and region note, and "Rate this
/// word"; a word like a rude one with the warning a learner sees, or, in
/// the [offensive] words review, with the rude word named and the pair to
/// check.
Future<ReviewCardAction?> showReviewCard(
  BuildContext context, {
  required DeckEntry deck,
  required Card card,
  bool offensive = false,
}) => showModalBottomSheet<ReviewCardAction>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ReviewCardSheet(deck: deck, card: card, offensive: offensive),
);

/// The text of [part] of [card], as "Suggest a change" shows it under Now,
/// or null when the card has none. For [CardPart.base], the meaning of the
/// base written in full for [word], as it stands in the target.
String? partText(Card card, CardPart part, {String? word}) => switch (part) {
  CardPart.word => card.target,
  CardPart.reading => card.reading,
  CardPart.ipa => card.ipa,
  CardPart.meaning => card.native,
  CardPart.notes => notesText(card),
  CardPart.example => switch (card.examples.firstOrNull) {
    null => null,
    final e => '${e.target}\n${e.reading ?? ''}\n${e.native}'.replaceAll(
      '\n\n',
      '\n',
    ),
  },
  CardPart.picture => card.picture,
  CardPart.base => inlineBaseOf(card, word)?.meaning,
  CardPart.alt => card.altTarget.isEmpty ? null : card.altTarget.join('\n'),
  CardPart.place => card.deckId,
  CardPart.gender => card.gender,
  CardPart.register => card.register,
  CardPart.hears => card.hears,
  CardPart.warning => card.warning,
  // A list's items are named by key ([itemsOf]), a flag-only part has no
  // text to change.
  _ => null,
};

/// [card]'s base written in full for [word], the word as it stands in its
/// target, or null. A base given by ref is not one: its meaning is the
/// card's it names, and a change to it is suggested there.
CardBase? inlineBaseOf(Card card, String? word) {
  if (word == null) return null;
  for (final base in card.bases) {
    if (base.word == word && base.base != null) return base;
  }
  return null;
}

/// The bases of [card] a reviewer can suggest a meaning for: those written
/// in full, in order, every one of them, though the card's base line shows
/// a base and meaning only once ([shownBases]).
List<CardBase> inlineBasesOf(Card card) => <CardBase>[
  for (final base in card.bases)
    if (base.base != null && base.base!.trim().isNotEmpty) base,
];

/// Whether another base [card] writes in full has the same base as the one
/// for [word], so that the base alone does not say which it is.
bool baseIsShared(Card card, String? word) {
  final base = inlineBaseOf(card, word)?.base;
  if (base == null) return false;
  return inlineBasesOf(card)
      .any((b) => b.word != word && b.base!.trim() == base.trim());
}

/// The name of the base [card] writes in full for [word]: "Base: जाना", or
/// "Base of गया: जाना" when another of its bases is also जाना.
String baseName(AppLocalizations l10n, Card card, String? word) {
  final base = inlineBaseOf(card, word)?.base ?? word ?? '';
  return word != null && baseIsShared(card, word)
      ? l10n.reviewPartBaseOfWord(word, base)
      : l10n.reviewPartBaseOf(base);
}

/// Why an item typed into a list the reviewer adds to cannot be sent.
String addedItemProblemText(AppLocalizations l10n, AddedItemProblem problem) =>
    switch (problem) {
      AddedItemProblem.empty => l10n.reviewAddedEmpty,
      AddedItemProblem.severalAnswers => l10n.reviewAddedSeveral,
      AddedItemProblem.alreadyThere => l10n.reviewAddedAlreadyThere,
      AddedItemProblem.ownAnswer => l10n.reviewAddedOwnAnswer,
      AddedItemProblem.refusedByCard => l10n.reviewAddedRefused,
      AddedItemProblem.notEnglish => l10n.reviewAddedNotEnglish,
    };

/// [part]'s name on its chip.
String partName(AppLocalizations l10n, CardPart part) => switch (part) {
  CardPart.word => l10n.reviewPartWord,
  CardPart.reading => l10n.reviewPartReading,
  CardPart.ipa => l10n.reviewPartIpa,
  CardPart.meaning => l10n.reviewPartMeaning,
  CardPart.notes => l10n.reviewPartNotes,
  CardPart.example => l10n.reviewPartExample,
  CardPart.picture => l10n.reviewPartPicture,
  CardPart.base => l10n.reviewPartBase,
  CardPart.alt => l10n.reviewPartAlt,
  CardPart.place => l10n.reviewPartPlace,
  CardPart.phonetic => l10n.reviewPartPhonetic,
  CardPart.gender => l10n.reviewPartGender,
  CardPart.register => l10n.reviewPartRegister,
  CardPart.hears => l10n.reviewPartHears,
  CardPart.frequency => l10n.reviewPartFrequency,
  CardPart.warning => l10n.reviewPartWarning,
  CardPart.senses => l10n.reviewPartSenses,
  CardPart.examples => l10n.reviewPartExamples,
  CardPart.synonyms => l10n.reviewPartSynonyms,
  CardPart.antonyms => l10n.reviewPartAntonyms,
  CardPart.confusables => l10n.reviewPartConfusables,
  CardPart.forms => l10n.reviewPartForms,
  CardPart.collocations => l10n.reviewPartCollocations,
  CardPart.pairs => l10n.reviewPartPairs,
  CardPart.facts => l10n.reviewPartFacts,
  CardPart.dictionary => l10n.reviewPartDictionary,
  CardPart.image => l10n.reviewPartImage,
  CardPart.recording => l10n.reviewPartRecording,
  CardPart.setCard => l10n.reviewPartSetCard,
  CardPart.altNative => l10n.reviewPartAltNative,
  CardPart.notSynonyms => l10n.reviewPartNotSynonyms,
};

/// What a suggestion on [part] is about, by name: [partName], or for a base
/// word's meaning, "Base: जाना" with the base [card] writes for [word].
String suggestionPartName(
  AppLocalizations l10n,
  Card card,
  CardPart part, {
  String? word,
}) => part == CardPart.base ? baseName(l10n, card, word) : partName(l10n, part);

/// Where [review] stands, as a card's top line says it.
String reviewStateName(AppLocalizations l10n, CardReview? review) =>
    switch (review) {
      CardReview(suggestions: [_, ...]) => l10n.reviewStateSuggested,
      CardReview(flagged: true) => l10n.reviewFlaggedPillFlagged,
      CardReview(right: true) => l10n.reviewStateRight,
      _ => l10n.reviewStateNot,
    };

/// A card in review, in a sheet.
class ReviewCardSheet extends StatelessWidget {
  const ReviewCardSheet({
    super.key,
    required this.deck,
    required this.card,
    this.offensive = false,
  });

  final DeckEntry deck;
  final Card card;

  /// Whether the sheet is opened from a language's Offensive words review,
  /// past its 18+ question: only there does it name the rude word a card
  /// is like, and offer to check the pair. Elsewhere, the ordinary review
  /// of a deck or unit, it shows the warning a learner sees, the rude word
  /// hidden, adult content on or off (owner, 2026-10-10: offensive words
  /// are reviewed "only when the reviewer intentionally wants to check
  /// them").
  final bool offensive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final language = deck.language;
    final review = state.reviewing.reviewOf(deck, card);
    final rude = isRudeIn(deck, card);
    final alikes = rudeAlikesOf(state, card);
    final status = reviewStateName(l10n, review);
    final pos = card.pos;
    final rating = review?.rating;
    final alike = review?.alike;
    final here = state.decksOf(deck.language.code);
    final proposals = waitingProposals(here, deck, card);
    final checked = checkedByOf(here, card, deck: deck).length;
    void close(ReviewCardAction? action) => Navigator.of(context).pop(action);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CardTopLine(
              text: pos == null
                  ? l10n.reviewCardLine(card.id, status)
                  : l10n.reviewCardLinePos(card.id, pos, status),
              card: card,
              language: language,
            ),
            CardFace(card: card, language: language),
            if (checked > 0) ...<Widget>[
              const SizedBox(height: 8),
              CheckedByLine(count: checked),
            ],
            for (final proposal in proposals) ...<Widget>[
              const SizedBox(height: 16),
              ProposalCard(deck: deck, card: card, proposal: proposal),
            ],
            if (rude) ...<Widget>[
              const SizedBox(height: 16),
              _RudeFacts(
                rating: rating,
                region: regionNote(
                  state,
                  language.code,
                  card,
                  code: Localizations.localeOf(context).languageCode,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.reviewRudeOnly,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            for (final pair in alikes) ...<Widget>[
              const SizedBox(height: 16),
              if (offensive)
                _AlikeFound(pair: pair, language: language, check: alike)
              else
                AlikeWarning(kind: pair.kind, care: pair.care),
            ],
            const SizedBox(height: 20),
            if (rude)
              FilledButton.icon(
                style: _tall,
                onPressed: () => close(ReviewCardAction.rate),
                icon: const Icon(Icons.bar_chart),
                label: Text(l10n.reviewRate),
              )
            else
              FilledButton.icon(
                style: _tall,
                onPressed: () {
                  state.reviewing.markRight(deck, card);
                  close(null);
                },
                icon: const Icon(Icons.check),
                label: Text(l10n.reviewLooksRight),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.primaryButton),
              ),
              onPressed: () => close(ReviewCardAction.suggest),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.reviewSuggest),
            ),
            if (offensive && alikes.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.primaryButton),
                ),
                onPressed: () => close(ReviewCardAction.checkAlike),
                icon: const Icon(Icons.hearing_outlined),
                label: Text(l10n.reviewAlikeCheck),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static final ButtonStyle _tall = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSizes.primaryButton),
  );
}

/// A card as a lesson shows it: its picture, the word, its reading and IPA,
/// its meaning, its note, its base words ([BaseLine]) and its first example.
/// The base words are here so that a reviewer can check their meanings,
/// which agents wrote (#410), and suggest a change to one.
class CardFace extends StatelessWidget {
  const CardFace({super.key, required this.card, required this.language});

  final Card card;
  final LanguageInfo language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reading = card.reading;
    final ipa = card.ipa;
    final notes = shownNotes(card);
    final example = card.examples.firstOrNull;
    final bases = basesOf(AppScope.read(context), card, language);
    final muted = theme.textTheme.bodyLarge!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: <Widget>[
        if (card.hasPicture) Center(child: CardPicture(card, size: 72)),
        TargetText(card.target, language: language, fontSize: 40, card: card),
        if (reading != null)
          Text(
            reading,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        if (ipa != null)
          Text(
            l10n.wordSheetIpa(ipa),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          card.native,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        if (notes.isNotEmpty) const SizedBox(height: 4),
        for (final note in notes)
          Text(note, textAlign: TextAlign.center, style: muted),
        if (bases.isNotEmpty) ...<Widget>[
          const SizedBox(height: 4),
          BaseLine(bases: bases, language: language),
        ],
        if (example != null) ...<Widget>[
          const SizedBox(height: 8),
          Semantics(
            container: true,
            label: l10n.drillExample,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadii.field),
              ),
              child: Column(
                children: <Widget>[
                  TargetText(
                    example.target,
                    language: language,
                    fontSize: 17,
                    color: scheme.onSurface,
                  ),
                  if (example.reading case final r?)
                    Text(
                      r,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    example.native,
                    textAlign: TextAlign.center,
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A rude word's level, type, whether it can be friendly among peers and
/// its region note (docs/plans/offensive-words.md), and this rater's
/// rating once made.
///
/// The region note is the card's own, a note naming regions of its
/// language's path (ADR-0036). The deck format has no fields for the
/// other three yet: they come with the offensive words, set from several
/// native raters' medians. Until then each, and a card with no region
/// note, reads "Not set yet".
class _RudeFacts extends StatelessWidget {
  const _RudeFacts({required this.rating, this.region});

  final WordRating? rating;

  /// The card's region note, its regions named ([regionNote]), or null.
  final ({String text, List<String> regions})? region;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rating = this.rating;
    final rows = <(String, String)>[
      (l10n.reviewRudeLevel, l10n.reviewRudeNotSet),
      (l10n.reviewRudeType, l10n.reviewRudeNotSet),
      (l10n.reviewRudeFriends, l10n.reviewRudeNotSet),
      (
        l10n.reviewRudeRegion,
        switch (region) {
          null => l10n.reviewRudeNotSet,
          final r => l10n.reviewRudeRegionNote(
            joinParts(l10n, r.regions),
            r.text,
          ),
        },
      ),
    ];
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: <Widget>[
          for (final (key, value) in rows)
            MergeSemantics(
              child: Wrap(
                spacing: 12,
                children: <Widget>[
                  Text(
                    key,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(value, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          if (rating != null)
            Text(
              l10n.reviewRated(rating.score),
              style: theme.textTheme.titleSmall,
            ),
        ],
      ),
    );
  }
}

/// In the Offensive words review: the rude word the check found,
/// and where the reviewer's answer on the pair stands.
class _AlikeFound extends StatelessWidget {
  const _AlikeFound({
    required this.pair,
    required this.language,
    required this.check,
  });

  final RudeAlike pair;
  final LanguageInfo language;
  final AlikeCheck? check;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final check = this.check;
    final title = alikeTitle(l10n, pair);
    final style = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onTertiaryContainer,
    );
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.warning_amber_rounded,
              size: 20,
              color: scheme.onTertiaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  Text.rich(
                    quotingTarget(title, <String>[
                      pair.partner.target,
                    ], language),
                    style: style.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    pair.kind == AlikeKind.sound
                        ? l10n.reviewAlikeSoundsAbout
                        : l10n.reviewAlikeLooksAbout,
                    style: style,
                  ),
                  if (check != null)
                    Text(
                      check.real
                          ? l10n.reviewAlikeConfirmed
                          : l10n.reviewAlikeRejected,
                      style: style.copyWith(fontWeight: FontWeight.w600),
                    ),
                  if (check != null && check.care.isNotEmpty)
                    Text(check.care, style: style),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Sounds like వెధవ (vedhava)": the rude word, with its reading where it
/// has one.
String alikeTitle(AppLocalizations l10n, RudeAlike pair) {
  final reading = pair.partner.reading;
  final word = pair.partner.target;
  return switch ((pair.kind, reading)) {
    (AlikeKind.sound, null) => l10n.reviewAlikeSoundsNoReading(word),
    (AlikeKind.sound, final r?) => l10n.reviewAlikeSounds(word, r),
    (AlikeKind.look, null) => l10n.reviewAlikeLooksNoReading(word),
    (AlikeKind.look, final r?) => l10n.reviewAlikeLooks(word, r),
  };
}

/// The bottom sheet's frame for the three forms: a title, what the card
/// is, the form, and Cancel and Save.
class _FormSheet extends StatelessWidget {
  const _FormSheet({
    required this.title,
    required this.about,
    required this.children,
    required this.onSave,
    this.extra,
  });

  final String title;
  final Widget about;
  final List<Widget> children;
  final VoidCallback? onSave;

  /// A button before Cancel, such as "Suggest a change" on the rating.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                    const SizedBox(height: 4),
                    about,
                    const SizedBox(height: 16),
                    ...children,
                  ],
                ),
              ),
            ),
            // Under the form and not in it, so that Save is always in sight.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ?extra,
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  FilledButton(onPressed: onSave, child: Text(l10n.reviewSave)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "వెధవ · vedhava · idiot · te-0900": the card under a form's title, the
/// word read out in its language.
Widget _about(BuildContext context, Card card, LanguageInfo language) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final reading = card.reading;
  final text = reading == null
      ? l10n.reviewCardAboutNoReading(card.target, card.native, card.id)
      : l10n.reviewCardAbout(card.target, reading, card.native, card.id);
  return Text.rich(
    quotingTarget(text, <String>[card.target], language),
    style: theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );
}
