part of 'review_sheets.dart';

/// [span], an interface string quoting deck content as [quotingTarget]
/// marks it, in capitals but for the content quoted, whose case is its
/// language's own.
TextSpan _smallCaps(TextSpan span) => TextSpan(
  children: <TextSpan>[
    for (final child in span.children!.cast<TextSpan>())
      TextSpan(
        text: child.locale == null ? capitalsFor(child.text!) : child.text,
        locale: child.locale,
      ),
  ],
);

/// Opens "Rate this word" on the rude word [card] of [deck]. True if the
/// rater chose "Suggest a change" from it.
Future<bool?> showRateSheet(
  BuildContext context, {
  required DeckEntry deck,
  required Card card,
}) => showModalBottomSheet<bool>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => RateSheet(deck: deck, card: card),
);

/// "Rate this word": how offensive it is to native speakers in general, 1
/// to 9; where the rater speaks the language, from its regions and then
/// Elsewhere; and whether it can be friendly among friends.
class RateSheet extends StatefulWidget {
  const RateSheet({super.key, required this.deck, required this.card});

  final DeckEntry deck;
  final Card card;

  @override
  State<RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<RateSheet> {
  int? _score;
  String? _region;
  Friendly? _friendly;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final old = AppScope.read(context).reviewing
        .reviewOf(widget.deck, widget.card)
        ?.rating;
    _score = old?.score;
    _region = old?.region;
    _friendly = old?.friendly;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = widget.deck.language;
    final regions = raterRegions(
      AppScope.read(context),
      language.code,
      code: Localizations.localeOf(context).languageCode,
    );
    final score = _score;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return _FormSheet(
      title: l10n.reviewRate,
      about: _about(context, widget.card, language),
      extra: TextButton.icon(
        onPressed: () => Navigator.of(context).pop(true),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: Text(l10n.reviewSuggest),
      ),
      onSave: score == null
          ? null
          : () {
              AppScope.read(context).reviewing.rate(
                widget.deck,
                widget.card,
                WordRating(score: score, region: _region, friendly: _friendly),
              );
              Navigator.of(context).pop();
            },
      children: <Widget>[
        Text(l10n.reviewRateQuestion, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        _Scale(score: score, onChosen: (n) => setState(() => _score = n)),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Expanded(child: Text(l10n.reviewRateLow, style: muted)),
            Expanded(
              child: Text(
                l10n.reviewRateHigh,
                textAlign: TextAlign.end,
                style: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.reviewRateNote, style: muted),
        if (regions.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Text(
            l10n.reviewRateWhere(
              l10n.languageNameOf(language.code, language.name),
            ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          for (final (id, name) in <(String, String)>[
            for (final r in regions) (r.id, r.name),
            (WordRating.elsewhere, l10n.reviewRateElsewhere),
          ])
            _Choice(
              label: name,
              selected: _region == id,
              onTap: () => setState(() => _region = id),
            ),
        ],
        const SizedBox(height: 16),
        Text(l10n.reviewRateFriendly, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final (value, label) in <(Friendly, String)>[
              (Friendly.yes, l10n.reviewFriendlyYes),
              (Friendly.no, l10n.reviewFriendlyNo),
              (Friendly.sometimes, l10n.reviewFriendlySometimes),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _friendly == value,
                onSelected: (_) => setState(() => _friendly = value),
              ),
          ],
        ),
      ],
    );
  }
}

/// The 1 to 9 of "Rate this word", as the design draws it: nine numbers,
/// one of them chosen, none at first, so that no score is given before the
/// rater picks one. They share one row, so that the words under its ends
/// stand below 1 and 9; each is 48 high and as wide as the row allows.
class _Scale extends StatelessWidget {
  const _Scale({required this.score, required this.onChosen});

  final int? score;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      spacing: 2,
      children: <Widget>[
        for (var n = WordRating.minScore; n <= WordRating.maxScore; n++)
          Expanded(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              checked: score == n,
              button: true,
              label: l10n.reviewRateScore(n),
              child: Material(
                color: score == n
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                child: InkWell(
                  onTap: () => onChosen(n),
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  child: SizedBox(
                    height: 48,
                    // The label above says "4 of 9"; the bare number is not
                    // read as well. The tap stays the InkWell's own.
                    child: ExcludeSemantics(
                      child: Center(
                        child: Text(
                          '$n',
                          style: theme.textTheme.titleMedium!.copyWith(
                            color: score == n
                                ? scheme.onPrimary
                                : scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Opens the pair check on [card] of [deck] and its rude partner.
Future<void> showAlikeSheet(
  BuildContext context, {
  required DeckEntry deck,
  required Card card,
  required RudeAlike pair,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => AlikeSheet(deck: deck, card: card, pair: pair),
);

/// A sound-alike or look-alike pair the check found: is it a real risk,
/// and if so the care note learners read, at most 40 letters, counted as
/// the reviewer types.
class AlikeSheet extends StatefulWidget {
  const AlikeSheet({
    super.key,
    required this.deck,
    required this.card,
    required this.pair,
  });

  final DeckEntry deck;
  final Card card;
  final RudeAlike pair;

  @override
  State<AlikeSheet> createState() => _AlikeSheetState();
}

class _AlikeSheetState extends State<AlikeSheet> {
  bool? _real;
  final TextEditingController _care = TextEditingController();
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final old = AppScope.read(context).reviewing
        .reviewOf(widget.deck, widget.card)
        ?.alike;
    _real = old?.real;
    _care.text = old?.care ?? '';
  }

  @override
  void dispose() {
    _care.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = widget.deck.language;
    final real = _real;
    final care = _care.text.trim();
    final ready = real == false || (real == true && care.isNotEmpty);
    return _FormSheet(
      title: l10n.reviewAlikeCheck,
      about: _about(context, widget.card, language),
      onSave: ready
          ? () {
              AppScope.read(context).reviewing.checkAlike(
                widget.deck,
                widget.card,
                AlikeCheck(
                  partner: widget.pair.partner.id,
                  kind: widget.pair.kind,
                  real: real!,
                  care: real ? care : '',
                ),
              );
              Navigator.of(context).pop();
            }
          : null,
      children: <Widget>[
        _AlikeFound(pair: widget.pair, language: language, check: null),
        const SizedBox(height: 16),
        Text(l10n.reviewAlikeReal, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          emptySelectionAllowed: true,
          segments: <ButtonSegment<bool>>[
            ButtonSegment<bool>(
              value: true,
              label: Text(l10n.reviewAlikeConfirm),
            ),
            ButtonSegment<bool>(
              value: false,
              label: Text(l10n.reviewAlikeReject),
            ),
          ],
          selected: <bool>{?real},
          onSelectionChanged: (chosen) =>
              setState(() => _real = chosen.firstOrNull),
        ),
        if (real == true) ...<Widget>[
          const SizedBox(height: 16),
          TextField(
            controller: _care,
            maxLength: AlikeCheck.careLimit,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.reviewAlikeCare,
              hintText: l10n.reviewAlikeCareHint,
              helperText: l10n.reviewAlikeCareHelp,
              border: AppRadii.fieldBorder,
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => Text(
                  l10n.reviewAlikeCareCount(
                    currentLength,
                    maxLength ?? AlikeCheck.careLimit,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
          ),
        ],
      ],
    );
  }
}

/// Rule 2 above the Meaning field while it is edited (#477, docs/plans/
/// reviewing-scope.md): the meaning never changes, and a card in the wrong
/// place is moved under Place instead.
class _MeaningRule extends StatelessWidget {
  const _MeaningRule({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: <Widget>[
            Icon(
              Icons.info_outline,
              size: 18,
              color: scheme.onTertiaryContainer,
            ),
            Expanded(
              child: Text(
                l10n.reviewMeaningRule,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
