part of 'review_sheets.dart';

/// The boxes of "Suggest a change" that change nothing by themselves.
extension _SuggestBoxes on _SuggestSheetState {
  /// A part's name in small capitals, the deck content it quotes in its
  /// language's own case and font.
  Widget _label(String name, List<String> quotes) {
    final theme = Theme.of(context);
    return Text.rich(
      _smallCaps(quotingTarget(name, quotes, widget.deck.language)),
      semanticsLabel: name,
      style: theme.textTheme.labelMedium!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: letterSpacingFor(name, 0.8),
      ),
    );
  }

  /// A part's box: on surfaceContainerHigh, or outlined while edited; its
  /// name and buttons in a 48 dp row, then [body].
  Widget _box({
    required Widget label,
    required List<Widget> body,
    List<Widget> actions = const <Widget>[],
    bool outlined = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 12),
      decoration: BoxDecoration(
        color: outlined ? null : scheme.surfaceContainerHigh,
        border: outlined ? Border.all(color: scheme.outline) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: <Widget>[
                Expanded(child: label),
                ...actions,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: body,
            ),
          ),
        ],
      ),
    );
  }

  /// A group's heading: "The word", "Meaning" and the rest (#508).
  Widget _group(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 12, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  /// The label of "Add" at the end of the list [part], or null for a list
  /// the reviewer adds nothing to (the imported dictionary entry).
  String? _addLabel(AppLocalizations l10n, CardPart part) => switch (part) {
    CardPart.senses => l10n.reviewAddSense,
    CardPart.examples => l10n.reviewAddExample,
    CardPart.synonyms => l10n.reviewAddSynonym,
    CardPart.antonyms => l10n.reviewAddAntonym,
    CardPart.confusables => l10n.reviewAddConfusable,
    CardPart.pairs => l10n.reviewAddPair,
    CardPart.forms => l10n.reviewAddForm,
    CardPart.collocations => l10n.reviewAddCollocation,
    CardPart.facts => l10n.reviewAddFact,
    CardPart.altNative => l10n.reviewAddAltNative,
    CardPart.notSynonyms => l10n.reviewAddNotSynonym,
    _ => null,
  };

  /// A box of a part a reviewer only flags: [body], then [flagLabel].
  Widget _flagBox(
    BuildContext context,
    CardPart part,
    List<Widget> body,
    String flagLabel,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return _box(
      label: _label(partName(l10n, part), const <String>[]),
      body: <Widget>[...body, _flagRow(context, part, flagLabel)],
    );
  }

  Text _mutedLine(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  /// The mark on an item taken from Wiktionary.
  Widget _wiktionaryTag(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: <Widget>[
          Icon(
            Icons.menu_book_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          Flexible(child: _mutedLine(context, l10n.reviewWiktionary)),
        ],
      ),
    );
  }

  /// The narrow IPA, written by a tool: flagged, never changed.
  Widget _phoneticBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final phonetic = widget.card.phonetic;
    return _flagBox(context, CardPart.phonetic, <Widget>[
      Text(
        phonetic ?? l10n.reviewSuggestNotSet,
        style: phonetic == null
            ? theme.textTheme.bodyLarge!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              )
            : theme.textTheme.bodyLarge,
      ),
      _mutedLine(context, l10n.reviewToolWritten),
    ], l10n.reviewFlagPhonetic);
  }

  /// The frequency, counted by a tool: flagged, never changed.
  Widget _frequencyBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final frequency = widget.card.frequency;
    return _flagBox(context, CardPart.frequency, <Widget>[
      Text(
        frequency == null
            ? l10n.reviewFrequencyNone
            : l10n.reviewFrequencyRank(frequency.rank, frequency.source),
        style: theme.textTheme.bodyLarge,
      ),
      _mutedLine(context, l10n.reviewToolWritten),
    ], l10n.reviewFlagRank);
  }

  /// Also heard, as the card has it, for a card whose word is not being
  /// changed: seen, not changed here.
  Widget _altSeen(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return _box(
      label: _label(l10n.reviewPartAlt, const <String>[]),
      body: <Widget>[
        for (final alt in widget.card.altTarget)
          Text.rich(
            quotingTarget(alt, <String>[alt], widget.deck.language),
            style: theme.textTheme.bodyLarge,
          ),
      ],
    );
  }

  /// The card's image, with its credit: flagged, never drawn or replaced.
  Widget _imageBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final card = widget.card;
    final credit = card.imageCredit;
    return _flagBox(context, CardPart.image, <Widget>[
      if (card.image == null)
        Text(
          l10n.reviewImageNone,
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else ...<Widget>[
        CardPicture(card, size: 72),
        if (credit != null)
          _mutedLine(
            context,
            l10n.reviewMediaCredit(credit.credit, credit.license),
          ),
      ],
    ], l10n.reviewFlagImage);
  }

  /// The card's recording and its credit: reviewers can only flag it, and
  /// a flagged recording is dropped for text-to-speech (owner, 2026-10-13).
  Widget _recordingBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final card = widget.card;
    final credit = card.audioCredit;
    return _flagBox(context, CardPart.recording, <Widget>[
      if (card.audio == null)
        Text(
          l10n.reviewRecordingNone,
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else ...<Widget>[
        if (credit != null)
          _mutedLine(
            context,
            l10n.reviewMediaCredit(credit.credit, credit.license),
          ),
        // Every recording is imported from Wiktionary (#518): semi-verified.
        if (credit != null) _wiktionaryTag(context),
      ],
    ], l10n.reviewFlagRecording);
  }

  /// The set cards the card is a member of, with their members.
  Widget _setBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sets = <ResolvedSet>[
      for (final set in _state.courseSets(
        widget.deck.language.code,
        widget.deck.deck.native.code,
      ))
        if (set.has(widget.card)) set,
    ];
    return _flagBox(context, CardPart.setCard, <Widget>[
      if (sets.isEmpty)
        Text(l10n.reviewSetNone, style: Theme.of(context).textTheme.bodyMedium),
      for (final set in sets) ...<Widget>[
        Text(
          l10n.reviewSetIn(set.set.name, set.members.length),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Text.rich(
          quotingTarget(set.members.map((m) => m.target).join(', '), <String>[
            for (final m in set.members) m.target,
          ], widget.deck.language),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ], sets.isEmpty ? l10n.reviewFlagMissing : l10n.reviewFlagSet);
  }

  /// The units the card may be moved to: the course path's, with the
  /// planned ones shown but not offered (#477). Empty when the course has
  /// no path on the phone.
  List<MoveTarget> _moveTargets() {
    final path = _state.pathOf(widget.deck);
    if (path == null) return const <MoveTarget>[];
    DeckEntry? deck(String id) =>
        _state.reviewDeckById(id) ?? _state.deckById(id);
    return moveTargets(
      path,
      from: widget.card.deckId,
      nameOf: (id) => deck(id)?.deck.name,
      // A card is never moved into the offensive words: they are rated apart.
      isVocab: (id) =>
          deck(id)?.deck.kind == DeckKind.vocab &&
          !deck(id)!.deck.tags.contains('offensive'),
    );
  }

  /// "Unit 7 · About me": where the card is now.
  String _placeNow(AppLocalizations l10n) {
    final path = _state.pathOf(widget.deck);
    final unit = path == null ? null : unitNumberOf(path, widget.card.deckId);
    final name = widget.deck.deck.name;
    return unit == null ? name : l10n.reviewPlaceUnit(unit, name);
  }

  /// "Base: शुभ", or "Base of गया: जाना" when another base of the card
  /// has the same form.
  String _baseName(AppLocalizations l10n, CardBaseShown b) => _shared(b)
      ? l10n.reviewPartBaseOfWord(b.word, b.shown.base)
      : l10n.reviewPartBaseOf(b.shown.base);

  bool _shared(CardBaseShown b) =>
      _bases.any((o) => o.word != b.word && o.shown.base == b.shown.base);

  /// A base's two lines: its form and reading, then its meaning and, when
  /// it is not the word itself, the word it explains, or for a base by
  /// ref, the card that teaches it. [strike] draws them struck through.
  List<Widget> _baseLines(ShownBase base, {bool strike = false}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = widget.deck.language;
    final through = strike ? TextDecoration.lineThrough : null;
    final meaning = base.meaning ?? '';
    final second = switch (base.ref) {
      final ref? => l10n.reviewBaseByCard(meaning, ref),
      null when base.word != base.base => l10n.reviewBaseFor(
        meaning,
        base.word,
      ),
      null => meaning,
    };
    return <Widget>[
      Text.rich(
        quotingTarget(
          switch (base.reading) {
            final r? => l10n.cardBaseReading(base.base, r),
            null => base.base,
          },
          <String>[base.base],
          language,
        ),
        style: theme.textTheme.bodyLarge!.copyWith(decoration: through),
      ),
      if (second.isNotEmpty)
        Text.rich(
          quotingTarget(second, <String>[
            if (base.ref == null && base.word != base.base) base.word,
          ], language),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: scheme.onSurfaceVariant,
            decoration: through,
          ),
        ),
    ];
  }
}
