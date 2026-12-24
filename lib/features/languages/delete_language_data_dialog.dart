import 'package:flutter/material.dart';

import '../../app/language_data_deletion.dart';
import '../../core/review/fix_text.dart' show nfc;
import '../../l10n/app_localizations.dart';

/// What the dialog gives back: the ticks, with the decks, which the sheet
/// removes itself.
typedef DeleteLanguageDataChoice = ({LanguageDataChoice data, bool decks});

/// The dialog of the red bin on a language's sheet (#861; mockup
/// `docs/mockups/languages-learning.html`): what will go, one tick for each,
/// the reviews with an optional range of days, and the language's name to be
/// typed before Delete is enabled. Gives null when cancelled.
Future<DeleteLanguageDataChoice?> showDeleteLanguageDataDialog(
  BuildContext context, {
  required String name,
  required DateTime today,
}) => showDialog<DeleteLanguageDataChoice>(
  context: context,
  builder: (_) => DeleteLanguageDataDialog(name: name, today: today),
);

class DeleteLanguageDataDialog extends StatefulWidget {
  const DeleteLanguageDataDialog({
    required this.name,
    required this.today,
    super.key,
  });

  /// The language's name, which must be typed: in any case, and without the
  /// joiners no ordinary keyboard types (#2518).
  final String name;

  /// Today, the last day a range can reach and where it starts.
  final DateTime today;

  @override
  State<DeleteLanguageDataDialog> createState() =>
      _DeleteLanguageDataDialogState();
}

class _DeleteLanguageDataDialogState extends State<DeleteLanguageDataDialog> {
  final TextEditingController _typed = TextEditingController();
  bool _reviews = false;
  bool _someDates = false;
  bool _placement = false;
  bool _settings = false;
  bool _decks = false;
  late DateTime _from = _day(widget.today);
  late DateTime _to = _day(widget.today);

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  bool get _rangeOk => !_reviews || !_someDates || !_from.isAfter(_to);

  bool get _anything => _reviews || _placement || _settings || _decks;

  // The name is in the interface language, which a keyboard may type
  // composed or not, and a phone's keyboard adds a space after a word.
  static final RegExp _joiners = RegExp('[\u200b-\u200d\u2060\ufeff]');
  static String _plain(String name) =>
      nfc(name.replaceAll(_joiners, '').trim().toLowerCase());

  bool get _named => _plain(_typed.text) == _plain(widget.name);

  bool get _canDelete => _named && _anything && _rangeOk;

  /// Why Delete is off, or null; a wrong range says so by its days.
  String? _hint(AppLocalizations l10n) => !_anything
      ? l10n.languagesDeleteHintTick
      : _named
      ? null
      : l10n.languagesDeleteHintName(widget.name);

  Future<void> _pick({required bool first}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: first ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: _day(widget.today),
    );
    if (picked == null || !mounted) return;
    setState(() => first ? _from = picked : _to = picked);
  }

  void _delete() => Navigator.of(context).pop((
    data: LanguageDataChoice(
      reviews: _reviews,
      from: _reviews && _someDates ? _from : null,
      to: _reviews && _someDates ? _to : null,
      placement: _placement,
      settings: _settings,
    ),
    decks: _decks,
  ));

  Widget _tick({
    required Key key,
    required bool value,
    required String title,
    required String subtitle,
    required ValueChanged<bool> onChanged,
  }) => CheckboxListTile(
    key: key,
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    value: value,
    onChanged: (v) => setState(() => onChanged(v ?? false)),
    title: Text(title),
    subtitle: Text(subtitle),
  );

  // Everything but the box and the buttons scrolls, the title too, so that
  // the box and what is missing stay in view with the keyboard up (#2518).
  // Narrower margins than a dialog's own make room for them on a small phone
  // at large text, where the hint wraps and the buttons stack.
  static const EdgeInsets _margin = EdgeInsets.symmetric(
    horizontal: 24,
    vertical: 8,
  );
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(24, 16, 24, 24);

  /// The least height the box and the buttons can be kept in view in, with
  /// some of the ticks above them.
  static const double _pinnedRoom = 320;

  Widget _nameBox(AppLocalizations l10n, String name) => TextField(
    key: const ValueKey<String>('delete-name'),
    controller: _typed,
    autocorrect: false,
    decoration: InputDecoration(
      labelText: l10n.languagesDeleteType(name),
      helper: switch (_hint(l10n)) {
        final hint? => Semantics(
          liveRegion: true,
          child: Text(hint, key: const ValueKey<String>('delete-hint')),
        ),
        null => null,
      },
      border: const OutlineInputBorder(),
    ),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final name = widget.name;
    return LayoutBuilder(
      builder: (context, constraints) {
        // What the keyboard and the dialog's own margins leave it.
        final room =
            constraints.maxHeight -
            MediaQuery.viewInsetsOf(context).bottom -
            _margin.vertical;
        // On a phone held sideways with the keyboard up, the box and the
        // buttons alone are taller than that: everything scrolls then. The
        // tree is the same either way, so that the box keeps its focus and
        // its text as the keyboard comes and goes.
        final pinned = room >= _pinnedRoom;
        return AlertDialog(
          insetPadding: _margin,
          contentPadding: _padding,
          content: SingleChildScrollView(
            key: const ValueKey<String>('delete-scroll'),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: pinned ? room - _padding.vertical : double.infinity,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Flexible(
                    child: SingleChildScrollView(child: _ticks(context)),
                  ),
                  const SizedBox(height: 12),
                  _nameBox(l10n, name),
                  const SizedBox(height: 12),
                  // As the dialog's own actions are laid out.
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: 8,
                    overflowAlignment: OverflowBarAlignment.end,
                    children: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                      TextButton(
                        key: const ValueKey<String>('delete-confirm'),
                        onPressed: _canDelete ? _delete : null,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        child: Text(l10n.commonDelete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The title, and what can be deleted.
  Widget _ticks(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final material = MaterialLocalizations.of(context);
    final name = widget.name;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l10n.languagesDeleteTitle(name),
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.languagesDeleteBody),
        const SizedBox(height: 8),
        _tick(
          key: const ValueKey<String>('delete-reviews'),
          value: _reviews,
          title: l10n.languagesDeleteReviews,
          subtitle: l10n.languagesDeleteReviewsSub(name),
          onChanged: (v) => _reviews = v,
        ),
        if (_reviews)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    ChoiceChip(
                      key: const ValueKey<String>('delete-all-dates'),
                      label: Text(l10n.languagesDeleteAllDates),
                      selected: !_someDates,
                      onSelected: (_) => setState(() => _someDates = false),
                    ),
                    ChoiceChip(
                      key: const ValueKey<String>('delete-some-dates'),
                      label: Text(l10n.languagesDeleteSomeDates),
                      selected: _someDates,
                      onSelected: (_) => setState(() => _someDates = true),
                    ),
                  ],
                ),
                if (_someDates)
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      Semantics(
                        label: l10n.languagesDeleteFromLabel(
                          material.formatMediumDate(_from),
                        ),
                        excludeSemantics: true,
                        button: true,
                        child: TextButton(
                          key: const ValueKey<String>('delete-from'),
                          onPressed: () => _pick(first: true),
                          child: Text(
                            l10n.languagesDeleteFrom(
                              material.formatMediumDate(_from),
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        label: l10n.languagesDeleteToLabel(
                          material.formatMediumDate(_to),
                        ),
                        excludeSemantics: true,
                        button: true,
                        child: TextButton(
                          key: const ValueKey<String>('delete-to'),
                          onPressed: () => _pick(first: false),
                          child: Text(
                            l10n.languagesDeleteTo(
                              material.formatMediumDate(_to),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (!_rangeOk)
                  Text(
                    l10n.languagesDeleteRangeOrder,
                    key: const ValueKey<String>('delete-range-order'),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.error,
                    ),
                  ),
              ],
            ),
          ),
        _tick(
          key: const ValueKey<String>('delete-placement'),
          value: _placement,
          title: l10n.languagesDeletePlacement,
          subtitle: l10n.languagesDeletePlacementSub(name),
          onChanged: (v) => _placement = v,
        ),
        _tick(
          key: const ValueKey<String>('delete-settings'),
          value: _settings,
          title: l10n.languagesDeleteSettings,
          subtitle: l10n.languagesDeleteSettingsSub(name),
          onChanged: (v) => _settings = v,
        ),
        _tick(
          key: const ValueKey<String>('delete-decks'),
          value: _decks,
          title: l10n.languagesDeleteDecks,
          subtitle: l10n.languagesDeleteDecksSub(name),
          onChanged: (v) => _decks = v,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.languagesDeleteBackupNote,
          style: theme.textTheme.bodySmall!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
