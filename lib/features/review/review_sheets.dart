import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/card_sets.dart';
import '../../app/deck_catalog.dart';
import '../../core/models/card.dart';
import '../../core/models/card_set.dart';
import '../../core/models/deck.dart';
import '../../core/models/proposal.dart';
import '../../core/review/added_item.dart';
import '../../core/review/card_fields.dart';
import '../../core/review/deck_review.dart';
import '../../core/review/move_targets.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/indic_script.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/card_picture.dart';
import '../../ui/widgets/hint.dart';
import '../../ui/widgets/target_text.dart';
import '../decks/card_bases.dart';
import '../decks/card_notes.dart';
import '../decks/card_top_line.dart';
import '../decks/checked_by_line.dart';
import '../decks/path_parts.dart' show joinParts;
import 'alike_warning.dart';
import 'move_sheet.dart';
import 'proposal_card.dart';
import 'review_warning_sheet.dart';
import 'review_words.dart';
import 'suggest_bases.dart';

part 'review_sheets_card.dart';
part 'review_sheets_rate.dart';
part 'review_sheets_suggest_boxes.dart';
part 'review_sheets_suggest_results.dart';

/// What a reviewer can do from a card's sheet: the sheet closes, then the
/// review screen opens the next one.
enum ReviewCardAction { suggest, rate, checkAlike }

/// Opens "Suggest a change" on [card] of [deck], or, [from] another
/// reviewer's proposal, to edit it into one of this reviewer's own.
Future<void> showSuggestSheet(
  BuildContext context, {
  required DeckEntry deck,
  required Card card,
  Proposal? from,
}) => showModalBottomSheet<void>(
  context: context,
  // Not dragged away: a drag closes a sheet without asking, and what was
  // typed would be lost with it.
  enableDrag: false,
  showDragHandle: false,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => SuggestSheet(deck: deck, card: card, from: from),
);

/// "Suggest a change" (#468): one card a part of the card under review,
/// each with its name, what it says now, and a pencil. The pencil turns
/// that part into a field of its own, with its own why, started from the
/// reviewer's suggestion on it or from what it says now; nothing is shared
/// between parts, so no text carries over from one to another. A part
/// with a suggestion shows it under what it says now, marked, with a way
/// to remove it. The tick saves every part edited at once, and a line under
/// it says what is missing while it cannot; the cross discards them, after
/// asking when anything has been typed or changed. Kept on the phone until
/// the review is sent.
///
/// Base words (#476, docs/mockups/reviewer-mode.html, section 2): each of
/// the card's bases has a box whose pencil changes its form, reading and
/// meaning, and whose delete marks it to be removed, with Undo until the
/// tick. "Add a base" opens a box for a new one, for a word of the card
/// that has none. Each is a suggestion of its own, with its own why.
///
/// A new word for the card makes it a new identity: under the Word box a
/// panel says the card keeps its id and meaning, offers to replace the
/// bases and to keep the old word as an accepted answer (ticked at first),
/// and the parts that hung on the old word are tagged "Check". All of it
/// is sent as one review, which the review bot applies at once.
///
/// Opened [from] another reviewer's proposal (ADR-0038), the proposal's
/// part starts edited, with the proposal's text; saved, it is this
/// reviewer's own suggestion, which becomes a new proposal, and the answer
/// to [from] is "edit". The proposal edited keeps waiting.
class SuggestSheet extends StatefulWidget {
  const SuggestSheet({
    super.key,
    required this.deck,
    required this.card,
    this.from,
  });

  final DeckEntry deck;
  final Card card;
  final Proposal? from;

  /// The key of the suggestion field of [part], and for a base, of the
  /// base for [word].
  static Key textKey(CardPart part, {String? word}) =>
      ValueKey<String>('suggest-text-${part.name}-${word ?? ''}');

  /// The key of the why field of [part].
  static Key whyKey(CardPart part, {String? word}) =>
      ValueKey<String>('suggest-why-${part.name}-${word ?? ''}');

  /// The key of [field] (form, reading, meaning, why or link) of the base
  /// for [word] while it is changed, or its why while it is removed.
  static Key baseKey(String word, String field) =>
      ValueKey<String>('suggest-base-$field-$word');

  /// The key of [field] of the [index]th new base, from 0.
  static Key newBaseKey(int index, String field) =>
      ValueKey<String>('suggest-newbase-$field-$index');

  /// The key of the [index]th new base's chip for [word].
  static Key chipKey(int index, String word) =>
      ValueKey<String>('suggest-newbase-chip-$index-$word');

  /// The rule shown above the Meaning field while it is edited (#477).
  static const Key meaningRuleKey = ValueKey<String>('suggest-meaning-rule');

  /// The Place box's pencil, which opens Move this card.
  static const Key placeKey = ValueKey<String>('suggest-place');

  /// The Place box's why field, once a unit is chosen.
  static const Key placeWhyKey = ValueKey<String>('suggest-place-why');

  /// The line that says why the tick is grey.
  static const Key missingKey = ValueKey<String>('suggest-missing');

  /// "Add a base".
  static const Key addBaseKey = ValueKey<String>('suggest-add-base');

  /// The checkbox of the Also heard box, once a new word is suggested.
  static const Key keepAltKey = ValueKey<String>('suggest-keep-alt');

  /// The key of [field] (`text` or `why`) of the [index]th new item of the
  /// list [part], from 0 (#508).
  static Key newItemKey(CardPart part, int index, String field) =>
      ValueKey<String>('suggest-newitem-${part.name}-$field-$index');

  /// The Looks right button of the item [key] of the list [part].
  static Key itemRightKey(CardPart part, String key) =>
      ValueKey<String>('suggest-right-${part.name}-$key');

  /// "Add" at the end of the list [part].
  static Key addItemKey(CardPart part) =>
      ValueKey<String>('suggest-add-${part.name}');

  /// "Flag as missing" (or the part's own flag) of [part].
  static Key flagKey(CardPart part) =>
      ValueKey<String>('suggest-flag-${part.name}');

  /// The Teach-card warning box's pencil, which opens the picker.
  static const Key warningKey = ValueKey<String>('suggest-warning');

  @override
  State<SuggestSheet> createState() => _SuggestSheetState();
}

/// A part of a card a suggestion can be about: for a base word, the base's
/// [word] as it stands in the target; null for any other part.
typedef _Part = ({CardPart part, String? word});

const _Part _wordPart = (part: CardPart.word, word: null);

/// The fields of a part being edited.
class _Edit {
  _Edit(String text, String why)
    : text = TextEditingController(text: text),
      why = TextEditingController(text: why);

  final TextEditingController text;
  final TextEditingController why;

  void dispose() {
    text.dispose();
    why.dispose();
  }
}

/// The fields of a base being changed or added: for a new base, the word
/// of the card it explains, chosen by its chip.
class _BaseEdit {
  _BaseEdit({
    this.word,
    String form = '',
    String reading = '',
    String meaning = '',
    String why = '',
    this.link = true,
  }) : form = TextEditingController(text: form),
       reading = TextEditingController(text: reading),
       meaning = TextEditingController(text: meaning),
       why = TextEditingController(text: why);

  String? word;
  final TextEditingController form;
  final TextEditingController reading;
  final TextEditingController meaning;
  final TextEditingController why;

  /// Whether a form that is another card's word is given by ref to it.
  bool link;

  List<TextEditingController> get all => <TextEditingController>[
    form,
    reading,
    meaning,
    why,
  ];
}

class _SuggestSheetState extends State<SuggestSheet> {
  /// The suggestions already kept on the card, a base's meaning from
  /// before #476 read as a change to that base.
  List<Suggestion> _saved = const <Suggestion>[];

  /// The parts being edited, each with its own fields.
  final Map<_Part, _Edit> _edits = <_Part, _Edit>{};

  /// The parts whose kept suggestion is removed when the sheet is saved.
  final Set<_Part> _removed = <_Part>{};
  bool _seeded = false;

  late final AppState _state;
  late final Card? Function(String id) _find;

  /// The card's bases, every one, in order.
  List<CardBaseShown> _bases = const <CardBaseShown>[];

  /// The bases being changed, by word.
  final Map<String, _BaseEdit> _baseEdits = <String, _BaseEdit>{};

  /// The bases marked to be removed, by word, each with its why.
  final Map<String, TextEditingController> _baseRemoved =
      <String, TextEditingController>{};

  /// The bases being added, in the order they were opened.
  final List<_BaseEdit> _added = <_BaseEdit>[];

  /// The unit the card is moved to, once chosen (#477): its deck's id and
  /// its name as shown, with the why.
  String? _moveTo;
  String? _moveLabel;
  final TextEditingController _moveWhy = TextEditingController();

  /// Whether the old word stays an accepted answer, once a new word is
  /// suggested: ticked at first, and the reviewer may untick it.
  bool _keepAlt = true;

  /// The items of each list field the card has (#508), in the deck's order.
  Map<CardPart, List<FieldItem>> _items = const <CardPart, List<FieldItem>>{};

  /// The items checked "Looks right", each as [CardReview.itemKey] writes
  /// it, and the set kept on the card, to tell whether anything changed.
  final Set<String> _checked = <String>{};
  Set<String> _checkedSaved = const <String>{};

  /// The parts flagged as missing or wrong.
  final Set<CardPart> _flagged = <CardPart>{};

  /// The items being added to each list field, in the order they were
  /// opened.
  final Map<CardPart, List<_Edit>> _newItems = <CardPart, List<_Edit>>{};

  /// The teach-card warning the reviewer picked, as `warning` holds it, and
  /// why; null while none is picked.
  String? _warning;
  String _warningWhy = '';

  /// Fields no longer shown, disposed with the sheet: a field may still be
  /// in the tree in the frame that drops it.
  final List<TextEditingController> _retired = <TextEditingController>[];

  /// The list fields, in the order their suggestions are kept.
  static const List<CardPart> _listParts = <CardPart>[
    CardPart.senses,
    CardPart.examples,
    CardPart.synonyms,
    CardPart.antonyms,
    CardPart.confusables,
    CardPart.pairs,
    CardPart.forms,
    CardPart.collocations,
    CardPart.facts,
    CardPart.dictionary,
  ];

  /// The parts changed as one text each, the ones the card's type carries
  /// (DECK-FORMAT.md, "What applies to which card type"): gender only for a
  /// noun of a language that has it.
  late final List<_Part> _parts = <_Part>[
    for (final part in <CardPart>[
      CardPart.word,
      CardPart.reading,
      CardPart.ipa,
      if (_genderShown) CardPart.gender,
      CardPart.register,
      if (_hearsShown) CardPart.hears,
      CardPart.meaning,
      CardPart.notes,
      CardPart.picture,
    ])
      (part: part, word: null),
  ];

  /// Every item of every list field, as a part to suggest on.
  List<_Part> get _itemParts => <_Part>[
    for (final part in _listParts)
      for (final item in _items[part] ?? const <FieldItem>[])
        (part: part, word: item.key),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    _state = AppScope.read(context);
    final language = widget.deck.language.code;
    final native = widget.deck.deck.native.code;
    _find = baseFinder(_state, language: language, native: native);
    _bases = basesShown(widget.card, _find);
    final l10n = AppLocalizations.of(context)!;
    _saved = <Suggestion>[
      for (final s
          in _state.reviewing.reviewOf(widget.deck, widget.card)?.suggestions ??
              const <Suggestion>[])
        _readBase(l10n, s),
    ];
    for (final s in _saved) {
      final word = s.word;
      if (s.part != CardPart.base || word == null) continue;
      if (s.action == BaseAction.remove && _baseOf(word) != null) {
        _baseRemoved[word] = TextEditingController(text: s.why);
      } else if (s.action == BaseAction.add) {
        _added.add(_fieldsFor(word, s.base!, s.why, link: true));
      }
    }
    if (_saved.where((s) => s.part == CardPart.place).firstOrNull
        case final move?) {
      _moveTo = move.text;
      _moveLabel = move.label ?? move.text;
      _moveWhy.text = move.why;
    }
    _keepAlt =
        !_saved.any((s) => s.part == CardPart.word) ||
        _saved.any((s) => s.part == CardPart.alt);
    _items = <CardPart, List<FieldItem>>{
      for (final part in _listParts)
        part: itemsOf(
          widget.card,
          part,
          _find,
          facts: <({String id, String text})>[
            for (final f in _state.factsNaming(
              widget.card,
              widget.deck.language,
            ))
              (id: f.fact.id, text: f.texts.isEmpty ? '' : f.texts.first.text),
          ],
        ),
    };
    _checked.addAll(
      _state.reviewing.reviewOf(widget.deck, widget.card)?.itemsRight ??
          const <String>{},
    );
    _checkedSaved = Set<String>.of(_checked);
    for (final s in _saved) {
      if (s.flag) {
        _flagged.add(s.part);
      } else if (s.part == CardPart.warning) {
        _warning = s.text;
        _warningWhy = s.why;
      } else if ((s.part.isList || s.part.isAddOnly) &&
          s.action == BaseAction.add) {
        (_newItems[s.part] ??= <_Edit>[]).add(_Edit(s.text, s.why));
      }
    }
    if (widget.from case final from?) {
      final _Part part = (part: partOf(from.field), word: null);
      if (part.part.isAddOnly) {
        // An item to add: Edit opens it as a new item with the proposal's
        // text, to be changed or kept.
        (_newItems[part.part] ??= <_Edit>[]).add(
          _Edit(from.text, _savedOn(part)?.why ?? ''),
        );
      } else if (part.part == CardPart.warning) {
        // The warning is picked, not typed: Edit opens with the proposal's.
        _warning = from.text == widget.card.warning ? null : from.text;
        _warningWhy = _savedOn(part)?.why ?? '';
      } else {
        _edits[part] = _Edit(from.text, _savedOn(part)?.why ?? '');
      }
    }
    _opened = _draft(l10n);
  }

  @override
  void dispose() {
    for (final edit in _edits.values) {
      edit.dispose();
    }
    for (final c in <TextEditingController>[
      for (final e in _baseEdits.values) ...e.all,
      for (final e in _added) ...e.all,
      ..._baseRemoved.values,
      for (final edits in _newItems.values)
        for (final e in edits) ...<TextEditingController>[e.text, e.why],
      ..._retired,
      _moveWhy,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static bool _same(BaseForm a, BaseForm b) =>
      a.ref == b.ref &&
      (a.ref != null ||
          (a.base == b.base &&
              a.reading == b.reading &&
              a.meaning == b.meaning));

  void _edit(_Part p) => setState(() {
    final saved = _removed.remove(p) ? null : _savedOn(p);
    _edits[p] = _Edit(saved?.text ?? _now(p) ?? '', saved?.why ?? '');
  });

  /// The suggestion on the base [b] once saved: removed, changed, or the
  /// change kept on it.
  Suggestion? _baseResult(AppLocalizations l10n, CardBaseShown b) {
    final word = b.word;
    if (_baseRemoved[word] case final why?) {
      return Suggestion(
        part: CardPart.base,
        word: word,
        action: BaseAction.remove,
        was: b.form,
        now: _line(l10n, word, b.form),
        text: '',
        why: why.text.trim(),
      );
    }
    if (_baseEdits[word] case final edit?) {
      final form = _formOf(edit);
      if (form == null || _same(form, b.form)) return null;
      return Suggestion(
        part: CardPart.base,
        word: word,
        action: BaseAction.edit,
        was: b.form,
        base: form,
        now: _line(l10n, word, b.form),
        text: _line(l10n, word, form),
        why: edit.why.text.trim(),
      );
    }
    if (_removed.contains((part: CardPart.base, word: word))) return null;
    return _saved
        .where(
          (s) =>
              s.part == CardPart.base &&
              s.word == word &&
              s.action == BaseAction.edit,
        )
        .firstOrNull;
  }

  /// Every suggestion the card keeps once saved, those on parts this sheet
  /// does not show (a base no longer on the card) left as they are.
  List<Suggestion> _result(AppLocalizations l10n) => <Suggestion>[
    for (final p in _parts) ?_resultOn(p),
    for (final p in _itemParts) ?_resultOn(p),
    for (final part in _listParts) ..._addedResults(part),
    for (final part in _addOnlyParts) ..._addedResults(part),
    ?_warningResult(),
    ..._flagResults(),
    ?_altResult(),
    for (final b in _bases) ?_baseResult(l10n, b),
    for (final edit in _added) ?_addResult(l10n, edit),
    ?_placeResult(),
    for (final s in _saved)
      if (!_shows(s)) s,
  ];

  /// [_draft] as the sheet opened.
  late final String _opened;

  void _addBase() => setState(() {
    final free = _freeWords();
    final word = free.length == 1 ? free.single : null;
    _added.add(_BaseEdit(word: word, form: word ?? ''));
  });

  /// Marks every base removed, and opens a new base for the new word.
  void _replaceBases() => setState(() {
    for (final b in _bases) {
      _baseRemoved.putIfAbsent(b.word, TextEditingController.new);
      if (_baseEdits.remove(b.word) case final edit?) _retire(edit.all);
    }
    final free = _freeWords();
    if (free.isNotEmpty) {
      _added.add(_BaseEdit(word: free.first, form: free.first));
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final changed = _changed(l10n);
    // Why the tick is grey, while it is.
    final missing = _hasProblem
        ? l10n.reviewSuggestFixFirst
        : changed
        ? null
        : _whyAlone(l10n)
        ? l10n.reviewSuggestWhyAlone
        : l10n.reviewSuggestUnchanged;
    final newWord = _newWord;
    final editingWord = _edits.containsKey(_wordPart);
    final free = _freeWords();
    final check = newWord != null;
    // A box and the space under it.
    List<Widget> spaced(Widget box) => <Widget>[box, const SizedBox(height: 8)];
    List<Widget> scalar(CardPart part) => <Widget>[
      if (_parts.any((p) => p.part == part))
        ...spaced(_partCard(context, (part: part, word: null), check: check)),
    ];
    List<Widget> lists(List<CardPart> parts) => <Widget>[
      for (final part in parts)
        if (_listShown(part)) ...spaced(_listBox(context, part, check: check)),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close(l10n));
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => _close(l10n),
                      tooltip: l10n.reviewSuggestDiscard,
                      icon: const Icon(Icons.close),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.reviewSuggest,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: changed && !_hasProblem
                          ? () => _save(l10n)
                          : null,
                      tooltip: l10n.reviewSuggestSaveAll,
                      icon: const Icon(Icons.check),
                    ),
                  ],
                ),
                if (missing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 8),
                    child: Text(
                      missing,
                      key: SuggestSheet.missingKey,
                      textAlign: TextAlign.end,
                      style: muted,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                  ),
                  child: _about(context, widget.card, widget.deck.language),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(l10n.reviewSuggestRule, style: muted),
                      ),
                    ],
                  ),
                ),
                _group(context, l10n.reviewGroupWord),
                ...scalar(CardPart.word),
                if (editingWord && newWord != null) ...<Widget>[
                  IdentityPanel(
                    card: widget.card,
                    language: widget.deck.language,
                    bases: <ShownBase>[
                      for (final b in _bases)
                        if (!_baseRemoved.containsKey(b.word)) b.shown,
                    ],
                    onReplace:
                        _bases.every((b) => _baseRemoved.containsKey(b.word))
                        ? null
                        : _replaceBases,
                    keepAlt: _keepAlt,
                    onKeepAlt: (v) => setState(() => _keepAlt = v),
                  ),
                  const SizedBox(height: 8),
                ],
                ...scalar(CardPart.reading),
                ...scalar(CardPart.ipa),
                if (widget.card.ipa != null || widget.card.phonetic != null)
                  ...spaced(_phoneticBox(context)),
                if (!editingWord && newWord != null)
                  ...spaced(_altBox(context))
                else if (widget.card.altTarget.isNotEmpty)
                  ...spaced(_altSeen(context)),
                ...scalar(CardPart.gender),
                ...scalar(CardPart.register),
                ...scalar(CardPart.hears),
                if (!_isPhrase || widget.card.frequency != null)
                  ...spaced(_frequencyBox(context)),
                _group(context, l10n.reviewGroupMeaning),
                ...scalar(CardPart.meaning),
                ...lists(<CardPart>[CardPart.senses]),
                for (final part in _addOnlyParts)
                  ...spaced(_addOnlyBox(context, part)),
                _group(context, l10n.reviewGroupExamples),
                ...lists(<CardPart>[CardPart.examples]),
                _group(context, l10n.reviewSuggestBases),
                for (final b in _bases) ...<Widget>[
                  _baseBox(context, b, check: newWord != null),
                  const SizedBox(height: 8),
                ],
                for (final (i, edit) in _added.indexed) ...<Widget>[
                  _newBaseBox(context, i, edit),
                  const SizedBox(height: 8),
                ],
                if (free.isNotEmpty)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: SuggestSheet.addBaseKey,
                      onPressed: _addBase,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.reviewBaseAdd),
                    ),
                  ),
                _group(context, l10n.reviewGroupRelated),
                ...lists(<CardPart>[
                  CardPart.synonyms,
                  CardPart.antonyms,
                  CardPart.confusables,
                  CardPart.pairs,
                  CardPart.forms,
                  CardPart.collocations,
                ]),
                _group(context, l10n.reviewGroupNotes),
                ...scalar(CardPart.notes),
                ...spaced(_warningBox(context)),
                _group(context, l10n.reviewGroupMedia),
                ...scalar(CardPart.picture),
                if (widget.card.hasPicture) ...spaced(_imageBox(context)),
                ...spaced(_recordingBox(context)),
                _group(context, l10n.reviewGroupFacts),
                ...lists(<CardPart>[CardPart.facts, CardPart.dictionary]),
                ...spaced(_setBox(context)),
                _group(context, l10n.reviewPartPlace),
                _placeBox(context),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                  ),
                  child: Text(l10n.reviewSuggestKept, style: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One part: its name in small capitals, what it says now, and the
  /// reviewer's suggestion on it, or its own fields while edited. [check]
  /// tags the notes and example, when the card has them: they may name the
  /// old word.
  Widget _partCard(BuildContext context, _Part p, {bool check = false}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = widget.deck.language;
    final name = suggestionPartName(l10n, widget.card, p.part, word: p.word);
    final now = _now(p);
    final edit = _edits[p];
    final saved = _removed.contains(p) ? null : _savedOn(p);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final Widget value = now == null
        ? Text(
            l10n.reviewSuggestNotSet,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: scheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          )
        : Text.rich(
            quotingTarget(now, <String>[
              if (p.part == CardPart.word) now,
            ], language),
            style: theme.textTheme.bodyLarge,
          );
    return _box(
      outlined: edit != null,
      label: _label(name, const <String>[]),
      actions: <Widget>[
        if (edit == null &&
            check &&
            now != null &&
            (p.part == CardPart.notes || p.part == CardPart.example))
          const CheckTag(),
        if (edit == null)
          LabelledIconButton(
            onPressed: () => _edit(p),
            label: l10n.reviewSuggestEditPart(name),
            hint: l10n.hintEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
      ],
      body: edit == null
          ? <Widget>[
              value,
              if (now == null &&
                  (p.part == CardPart.picture || p.part == CardPart.gender))
                _flagRow(context, p.part, l10n.reviewFlagMissing),
              if (saved != null) ...<Widget>[
                const SizedBox(height: 8),
                _yours(
                  context,
                  p,
                  saved,
                  name,
                  quotes: <String>[if (p.part == CardPart.word) saved.text],
                ),
              ],
              if (_removed.contains(p))
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(l10n.reviewSuggestRemoved, style: muted),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _removed.remove(p)),
                      child: Text(l10n.commonUndo),
                    ),
                  ],
                ),
            ]
          : <Widget>[
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.reviewSuggestNow, style: muted),
                    value,
                  ],
                ),
              ),
              if (p.part == CardPart.meaning) ...<Widget>[
                const SizedBox(height: 12),
                const _MeaningRule(key: SuggestSheet.meaningRuleKey),
              ],
              const SizedBox(height: 12),
              TextField(
                key: SuggestSheet.textKey(p.part, word: p.word),
                controller: edit.text,
                minLines: 1,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.reviewSuggestYours,
                  border: AppRadii.fieldBorder,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: SuggestSheet.whyKey(p.part, word: p.word),
                controller: edit.why,
                minLines: 1,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.reviewSuggestWhy,
                  border: AppRadii.fieldBorder,
                ),
              ),
            ],
    );
  }

  /// "Flagged. It goes with your review." with Undo, or the button that
  /// flags [part] as [label] says.
  Widget _flagRow(BuildContext context, CardPart part, String label) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (_flagged.contains(part)) {
      return Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.reviewFlagged,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _flagged.remove(part)),
            child: Text(l10n.commonUndo),
          ),
        ],
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: SuggestSheet.flagKey(part),
        onPressed: () => setState(() => _flagged.add(part)),
        icon: const Icon(Icons.flag_outlined),
        label: Text(label),
      ),
    );
  }

  /// One list field (#508): each item with its pencil and Looks right, how
  /// many are left to check, and Add at the end; with no item, "not set"
  /// with Add and Flag as missing. [check] tags the examples, which may
  /// name the old word.
  Widget _listBox(BuildContext context, CardPart part, {bool check = false}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = partName(l10n, part);
    final items = inReviewOrder(
      _items[part] ?? const <FieldItem>[],
      part,
      _checked,
    );
    final added = _newItems[part] ?? const <_Edit>[];
    final todo = items
        .where((i) => !_checked.contains(CardReview.itemKey(part, i.key)))
        .length;
    final empty = items.isEmpty && added.isEmpty;
    final add = _addLabel(l10n, part);
    return _box(
      label: _label(name, const <String>[]),
      actions: <Widget>[
        if (check && part == CardPart.examples && items.isNotEmpty)
          const CheckTag(),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: _mutedLine(context, l10n.reviewItemsToCheck(todo)),
          ),
      ],
      body: <Widget>[
        if (empty)
          Text(
            l10n.reviewSuggestNotSet,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: scheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        for (final item in items) _itemRow(context, part, item),
        for (final (i, edit) in added.indexed)
          _newItemBox(context, part, i, edit),
        if (add != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: SuggestSheet.addItemKey(part),
              onPressed: () => setState(
                () => (_newItems[part] ??= <_Edit>[]).add(_Edit('', '')),
              ),
              icon: const Icon(Icons.add),
              label: Text(add),
            ),
          ),
        if (empty && part != CardPart.dictionary)
          _flagRow(context, part, l10n.reviewFlagMissing),
      ],
    );
  }

  /// One item of a list: its text, with its pencil; below it, Looks right,
  /// or "You checked this", or the reviewer's own suggestion on it.
  Widget _itemRow(BuildContext context, CardPart part, FieldItem item) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = widget.deck.language;
    final name = partName(l10n, part);
    final p = (part: part, word: item.key);
    final edit = _edits[p];
    final saved = _removed.contains(p) ? null : _savedOn(p);
    final key = CardReview.itemKey(part, item.key);
    final done = _checked.contains(key);
    final detail = item.detail;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text.rich(
                        quotingTarget(item.title, <String>[
                          ?item.quote,
                        ], language),
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      if (item.wiktionary) _wiktionaryTag(context),
                    ],
                  ),
                ),
              ),
              if (edit == null)
                LabelledIconButton(
                  onPressed: () => _edit(p),
                  label: l10n.reviewSuggestEditPart(name),
                  hint: l10n.hintEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          if (edit != null)
            ..._itemEditor(context, p, item.text, edit)
          else ...<Widget>[
            if (saved != null) ...<Widget>[
              const SizedBox(height: 8),
              _yours(context, p, saved, name),
            ],
            if (_removed.contains(p))
              Row(
                children: <Widget>[
                  Expanded(
                    child: _mutedLine(context, l10n.reviewSuggestRemoved),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _removed.remove(p)),
                    child: Text(l10n.commonUndo),
                  ),
                ],
              )
            else if (saved == null && done)
              Row(
                children: <Widget>[
                  Icon(Icons.check_circle, color: scheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.reviewItemChecked,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _checked.remove(key)),
                    child: Text(l10n.commonUndo),
                  ),
                ],
              )
            else if (saved == null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Tooltip(
                  message: l10n.reviewItemLooksRight(item.title),
                  child: TextButton.icon(
                    key: SuggestSheet.itemRightKey(part, item.key),
                    onPressed: () => setState(() => _checked.add(key)),
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.reviewLooksRight),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// The fields of an item being changed: what it says now, the
  /// suggestion, and why.
  List<Widget> _itemEditor(
    BuildContext context,
    _Part p,
    String now,
    _Edit edit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return <Widget>[
      const SizedBox(height: 8),
      MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _mutedLine(context, l10n.reviewSuggestNow),
            Text.rich(
              quotingTarget(now, const <String>[], widget.deck.language),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: SuggestSheet.textKey(p.part, word: p.word),
        controller: edit.text,
        minLines: 1,
        maxLines: 5,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: l10n.reviewSuggestYours,
          border: AppRadii.fieldBorder,
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: SuggestSheet.whyKey(p.part, word: p.word),
        controller: edit.why,
        minLines: 1,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: l10n.reviewSuggestWhy,
          border: AppRadii.fieldBorder,
        ),
      ),
    ];
  }

  /// An item being added to the list [part]: its text and why, outlined,
  /// with a button that drops it.
  Widget _newItemBox(
    BuildContext context,
    CardPart part,
    int index,
    _Edit edit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final add = _addLabel(l10n, part) ?? partName(l10n, part);
    final addOnly = part.isAddOnly;
    final problem = addOnly ? _problemOf(part, index) : null;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8, bottom: 8),
      child: _box(
        outlined: true,
        label: _label(add, const <String>[]),
        actions: <Widget>[
          LabelledIconButton(
            onPressed: () => setState(() {
              final list = _newItems[part]!;
              _retire(<TextEditingController>[edit.text, edit.why]);
              list.removeAt(index);
            }),
            label: l10n.reviewAddRemove,
            hint: l10n.hintRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
        body: <Widget>[
          TextField(
            key: SuggestSheet.newItemKey(part, index, 'text'),
            controller: edit.text,
            minLines: 1,
            maxLines: addOnly ? 2 : 5,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: addOnly
                  ? (part == CardPart.altNative
                        ? l10n.reviewAltNativeField
                        : l10n.reviewNotSynonymsField)
                  : l10n.reviewSuggestYours,
              errorText: problem == null
                  ? null
                  : addedItemProblemText(l10n, problem),
              errorMaxLines: 3,
              border: AppRadii.fieldBorder,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: SuggestSheet.newItemKey(part, index, 'why'),
            controller: edit.why,
            minLines: 1,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.reviewSuggestWhy,
              border: AppRadii.fieldBorder,
            ),
          ),
        ],
      ),
    );
  }

  /// One of the two lists a reviewer only adds to (ADR-0050): what the card
  /// has now, read only, what the list is for, each item being added, and
  /// the button that adds one. Never an edit or a removal.
  Widget _addOnlyBox(BuildContext context, CardPart part) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final have = itemsOfAddOnly(widget.card, part);
    final added = _newItems[part] ?? const <_Edit>[];
    final altNative = part == CardPart.altNative;
    return _box(
      outlined: added.isNotEmpty,
      label: _label(partName(l10n, part), const <String>[]),
      body: <Widget>[
        _mutedLine(
          context,
          altNative ? l10n.reviewAltNativeAbout : l10n.reviewNotSynonymsAbout,
        ),
        if (have.isEmpty)
          Text(
            l10n.reviewSuggestNotSet,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: scheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          )
        else
          for (final item in have) Text(item, style: theme.textTheme.bodyLarge),
        for (final (i, edit) in added.indexed)
          _newItemBox(context, part, i, edit),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: SuggestSheet.addItemKey(part),
            onPressed: () => setState(
              () => (_newItems[part] ??= <_Edit>[]).add(_Edit('', '')),
            ),
            icon: const Icon(Icons.add),
            label: Text(_addLabel(l10n, part)!),
          ),
        ),
      ],
    );
  }

  /// The warning the teach card shows (#691), and the one the reviewer
  /// picked in its place: its pencil opens the picker, which offers only
  /// the warnings the card has.
  Widget _warningBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = l10n.reviewPartWarning;
    final id = _warning ?? widget.card.warning;
    final option = warningOptionsOf(widget.card)
        .where((o) => o.id == id)
        .firstOrNull;
    final picked = _warning != null && _warning != widget.card.warning;
    return _box(
      outlined: picked,
      label: _label(name, const <String>[]),
      actions: <Widget>[
        LabelledIconButton(
          key: SuggestSheet.warningKey,
          onPressed: _pickWarning,
          label: l10n.reviewSuggestEditPart(name),
          hint: l10n.hintEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        if (picked)
          LabelledIconButton(
            onPressed: () => setState(() {
              _warning = null;
              _warningWhy = '';
            }),
            label: l10n.reviewSuggestRemove(name),
            hint: l10n.hintRemove,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      body: <Widget>[
        if (option == null)
          Text(l10n.reviewWarningAuto, style: theme.textTheme.bodyMedium)
        else
          Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: <Widget>[
                Icon(warningIcon(option), color: scheme.onSurfaceVariant),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        warningName(l10n, option),
                        style: theme.textTheme.labelLarge,
                      ),
                      if (option.text.isNotEmpty)
                        Text(option.text, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        _mutedLine(context, l10n.reviewWarningBox),
      ],
    );
  }

  Future<void> _pickWarning() async {
    final choice = await showWarningSheet(
      context,
      card: widget.card,
      language: widget.deck.language,
      current: _warning ?? widget.card.warning,
      why: _warningWhy,
    );
    if (choice == null || !mounted) return;
    setState(() {
      _warning = choice.id == widget.card.warning ? null : choice.id;
      _warningWhy = _warning == null ? '' : choice.why;
    });
  }

  Future<void> _chooseMove() async {
    final l10n = AppLocalizations.of(context)!;
    final targets = _moveTargets();
    final pick = await showMoveSheet(
      context,
      targets: targets,
      languageName: l10n.languageNameOf(
        widget.deck.language.code,
        widget.deck.language.name,
      ),
      chosen: _moveTo,
    );
    if (pick == null || !mounted) return;
    setState(() {
      _moveTo = pick.deckId;
      _moveLabel = l10n.reviewPlaceUnit(pick.unit, pick.name);
    });
  }

  /// PLACE (#477): the card's unit, last among the boxes. Its pencil opens
  /// Move this card, which offers only the units of the course's B1 plan,
  /// never free text; the unit chosen shows under it with its own why, and
  /// a button to take the move back.
  Widget _placeBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = partName(l10n, CardPart.place);
    final to = _moveTo;
    final moving = to != null && to != widget.card.deckId;
    return _box(
      outlined: moving,
      label: _label(name, const <String>[]),
      actions: <Widget>[
        if (!moving)
          LabelledIconButton(
            key: SuggestSheet.placeKey,
            onPressed: _chooseMove,
            label: l10n.reviewSuggestEditPart(name),
            hint: l10n.hintEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
      ],
      body: <Widget>[
        Text(_placeNow(l10n), style: theme.textTheme.bodyLarge),
        if (moving) ...<Widget>[
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.reviewPlaceMoveTo,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(_moveLabel ?? to, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
              LabelledIconButton(
                onPressed: _chooseMove,
                label: l10n.reviewSuggestEditPart(name),
                hint: l10n.hintEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              LabelledIconButton(
                onPressed: () => setState(() {
                  _moveTo = null;
                  _moveLabel = null;
                  _moveWhy.clear();
                }),
                label: l10n.reviewSuggestRemove(name),
                hint: l10n.hintRemove,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: SuggestSheet.placeWhyKey,
            controller: _moveWhy,
            minLines: 1,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.reviewSuggestWhy,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ],
    );
  }

  /// One of the card's bases: as it is, with a pencil and a delete button;
  /// its fields while changed; struck through, with Undo and why, while
  /// marked removed. [check] tags it, once the card has a new word.
  Widget _baseBox(BuildContext context, CardBaseShown b, {bool check = false}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final name = _baseName(l10n, b);
    final label = _label(name, <String>[if (_shared(b)) b.word, b.shown.base]);
    final word = b.word;
    if (_baseRemoved[word] case final why?) {
      return _box(
        outlined: true,
        label: label,
        body: <Widget>[
          ..._baseLines(b.shown, strike: true),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Expanded(child: Text(l10n.reviewBaseRemoved, style: muted)),
              TextButton(
                onPressed: () => setState(() {
                  if (_baseRemoved.remove(word) case final c?) _retire([c]);
                }),
                child: Text(l10n.commonUndo),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextField(
            key: SuggestSheet.baseKey(word, 'why'),
            controller: why,
            minLines: 1,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.reviewSuggestWhy,
              border: AppRadii.fieldBorder,
            ),
          ),
        ],
      );
    }
    if (_baseEdits[word] case final edit?) {
      return _box(
        outlined: true,
        label: label,
        body: <Widget>[
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.reviewSuggestNow, style: muted),
                ..._baseLines(b.shown),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _fields(edit, (f) => SuggestSheet.baseKey(word, f)),
        ],
      );
    }
    final p = (part: CardPart.base, word: word);
    final saved = _removed.contains(p) ? null : _baseResult(l10n, b);
    return _box(
      label: label,
      actions: <Widget>[
        if (check) const CheckTag(),
        LabelledIconButton(
          onPressed: () => setState(() {
            _removed.remove(p);
            _baseEdits[word] = _fieldsFor(
              word,
              saved?.base ?? b.form,
              saved?.why ?? '',
              link: false,
            );
          }),
          label: l10n.reviewSuggestEditPart(name),
          hint: l10n.hintEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        LabelledIconButton(
          onPressed: () =>
              setState(() => _baseRemoved[word] = TextEditingController()),
          label: l10n.reviewBaseRemove(b.shown.base),
          hint: l10n.hintRemove,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      body: <Widget>[
        ..._baseLines(b.shown),
        if (saved != null) ...<Widget>[
          const SizedBox(height: 8),
          _yours(
            context,
            p,
            saved,
            name,
            quotes: <String>[_shown(word, saved.base!).base],
          ),
        ],
        if (_removed.contains(p))
          Row(
            children: <Widget>[
              Expanded(child: Text(l10n.reviewSuggestRemoved, style: muted)),
              TextButton(
                onPressed: () => setState(() => _removed.remove(p)),
                child: Text(l10n.commonUndo),
              ),
            ],
          ),
      ],
    );
  }

  /// [edit]'s fields, with the link row when its form is a card's word.
  Widget _fields(_BaseEdit edit, Key Function(String field) keyOf) =>
      BaseFields(
        keyOf: keyOf,
        form: edit.form,
        reading: edit.reading,
        meaning: edit.meaning,
        why: edit.why,
        language: widget.deck.language,
        match: _match(edit.form.text),
        link: edit.link,
        onLink: (v) => setState(() => edit.link = v),
        onChanged: () => setState(() {}),
      );

  /// A new base: which word of the card it explains, as chips, then its
  /// fields.
  Widget _newBaseBox(BuildContext context, int index, _BaseEdit edit) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = widget.deck.language;
    final words = <String>{?edit.word, ..._freeWords(edit)}.toList();
    return _box(
      outlined: true,
      label: _label(l10n.reviewBaseNew, const <String>[]),
      actions: <Widget>[
        LabelledIconButton(
          onPressed: () => setState(() {
            _added.remove(edit);
            _retire(edit.all);
          }),
          label: l10n.reviewBaseNewRemove,
          hint: l10n.hintRemove,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      body: <Widget>[
        Text(
          l10n.reviewBaseWhich,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final w in words)
              FilterChip(
                key: SuggestSheet.chipKey(index, w),
                label: Text.rich(quotingTarget(w, <String>[w], language)),
                selected: edit.word == w,
                onSelected: (_) => setState(() {
                  edit.word = w;
                  if (edit.form.text.trim().isEmpty) edit.form.text = w;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _fields(edit, (f) => SuggestSheet.newBaseKey(index, f)),
      ],
    );
  }

  /// Also heard, once a new word is suggested: the card's accepted
  /// answers, and the old word, ticked to stay one.
  Widget _altBox(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = widget.deck.language;
    final target = widget.card.target;
    return _box(
      label: _label(l10n.reviewPartAlt, const <String>[]),
      actions: const <Widget>[CheckTag(), SizedBox(width: 12)],
      body: <Widget>[
        for (final alt in widget.card.altTarget)
          Text.rich(
            quotingTarget(alt, <String>[alt], language),
            style: theme.textTheme.bodyLarge,
          ),
        if (!widget.card.altTarget.contains(target))
          CheckRow(
            key: SuggestSheet.keepAltKey,
            value: _keepAlt,
            onChanged: (v) => setState(() => _keepAlt = v),
            label: quotingTarget(l10n.reviewAltOld(target), <String>[
              target,
            ], language),
          ),
      ],
    );
  }

  /// The reviewer's suggestion kept on [p], marked as theirs, with a
  /// button that removes it. [quotes] are the deck content its text has.
  Widget _yours(
    BuildContext context,
    _Part p,
    Suggestion saved,
    String name, {
    List<String> quotes = const <String>[],
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.reviewSuggestYours,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  Text.rich(
                    quotingTarget(saved.text, quotes, widget.deck.language),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  if (saved.why.isNotEmpty)
                    Text(
                      saved.why,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ),
          LabelledIconButton(
            onPressed: () => setState(() => _removed.add(p)),
            label: l10n.reviewSuggestRemove(name),
            hint: l10n.hintRemove,
            color: scheme.onPrimaryContainer,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

/// One answer of a list where one is chosen: a row with a radio mark, for
/// answers too long for a chip, such as Bengali's regions.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
                  child: Text(label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
