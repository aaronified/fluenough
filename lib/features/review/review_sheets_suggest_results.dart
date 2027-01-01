part of 'review_sheets.dart';

/// What "Suggest a change" reads from the card and what it would send.
extension _SuggestResults on _SuggestSheetState {
  /// The two lists the reviewer only adds to (ADR-0050), in the order they
  /// are shown: those the sheet offers for this card.
  List<CardPart> get _addOnlyParts => <CardPart>[
    for (final part in const <CardPart>[
      CardPart.altNative,
      CardPart.notSynonyms,
    ])
      if (_addOnlyShown(part)) part,
  ];

  bool get _isPhrase => widget.card.pos == 'phrase';

  bool get _genderShown =>
      widget.card.gender != null ||
      (widget.card.pos == 'noun' &&
          widget.deck.cards.any((c) => c.gender != null));

  bool get _hearsShown =>
      widget.card.hears != null || widget.card.isLetterOrDigit;

  /// Whether the list [part] is shown: always for a word, and for a phrase
  /// only the lists its type carries, or one it has items in.
  bool _listShown(CardPart part) {
    if (part == CardPart.dictionary) return widget.card.dictionary != null;
    if ((_items[part] ?? const <FieldItem>[]).isNotEmpty) return true;
    if (_newItems[part]?.isNotEmpty ?? false) return true;
    return !_isPhrase ||
        part == CardPart.examples ||
        part == CardPart.synonyms ||
        part == CardPart.confusables ||
        part == CardPart.facts;
  }

  CardBaseShown? _baseOf(String word) =>
      _bases.where((b) => b.word == word).firstOrNull;

  /// [s], a change to a base's meaning as kept before #476, as a change to
  /// that base; any other as it is.
  Suggestion _readBase(AppLocalizations l10n, Suggestion s) {
    if (s.part != CardPart.base || s.action != null) return s;
    final b = _baseOf(s.word!);
    if (b == null || b.form.byRef) return s;
    final base = BaseForm(
      base: b.form.base,
      reading: b.form.reading,
      meaning: s.text,
    );
    return Suggestion(
      part: CardPart.base,
      word: s.word,
      action: BaseAction.edit,
      was: b.form,
      base: base,
      now: _line(l10n, s.word!, b.form),
      text: _line(l10n, s.word!, base),
      why: s.why,
    );
  }

  /// [form] of the base for [word] as its line says it: "आना (ānā) · to
  /// come", a base by ref as the card it names.
  ShownBase _shown(String word, BaseForm form) {
    if (form.ref case final ref?) {
      final taught = _find(ref);
      return (
        word: word,
        base: taught?.target ?? ref,
        reading: taught?.reading,
        meaning: taught?.native,
        inline: false,
        ref: ref,
      );
    }
    return (
      word: word,
      base: form.base ?? '',
      reading: form.reading,
      meaning: form.meaning,
      inline: true,
      ref: null,
    );
  }

  String _line(AppLocalizations l10n, String word, BaseForm form) =>
      baseText(l10n, _shown(word, form));

  /// The fields of the base for [word] started from [form]: a base by ref
  /// from the card it names, linked. [link] is whether a base written in
  /// full whose form is a card's word starts linked.
  _BaseEdit _fieldsFor(
    String word,
    BaseForm form,
    String why, {
    required bool link,
  }) {
    final shown = _shown(word, form);
    return _BaseEdit(
      word: word,
      form: form.byRef ? (_find(form.ref!)?.target ?? '') : shown.base,
      reading: shown.reading ?? '',
      meaning: shown.meaning ?? '',
      why: why,
      link: form.byRef || (link && form.link != false),
    );
  }

  /// The card whose word [form] is, which a base of that form can link.
  Card? _match(String form) => cardForForm(
    _state,
    form,
    language: widget.deck.language.code,
    except: widget.card.id,
    native: widget.deck.deck.native.code,
  );

  /// The base [edit]'s fields give, or null while it has no form.
  BaseForm? _formOf(_BaseEdit edit) {
    final form = edit.form.text.trim();
    if (form.isEmpty) return null;
    final match = _match(form);
    if (match != null && edit.link) return BaseForm(ref: match.id);
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    return BaseForm(
      base: form,
      reading: text(edit.reading),
      meaning: text(edit.meaning),
      link: match != null ? false : null,
    );
  }

  String? _now(_Part p) {
    if (!p.part.isList) return partText(widget.card, p.part, word: p.word);
    return (_items[p.part] ?? const <FieldItem>[])
        .where((i) => i.key == p.word)
        .firstOrNull
        ?.text;
  }

  /// The suggestion kept on [p]: not a flag, which is kept apart.
  Suggestion? _savedOn(_Part p) => _saved
      .where((s) => s.part == p.part && s.word == p.word && !s.flag)
      .firstOrNull;

  void _retire(Iterable<TextEditingController> fields) =>
      _retired.addAll(fields);

  /// The suggestion [p] has once saved: its edit, when the text differs
  /// from what the part says now, or the one kept, unless removed.
  Suggestion? _resultOn(_Part p) {
    final edit = _edits[p];
    if (edit == null) return _removed.contains(p) ? null : _savedOn(p);
    final now = _now(p) ?? '';
    final text = edit.text.text.trim();
    if (text.isEmpty || text == now) return null;
    return Suggestion(
      part: p.part,
      now: now,
      text: text,
      why: edit.why.text.trim(),
      word: p.word,
      action: p.part.isList ? BaseAction.edit : null,
    );
  }

  /// The items added to the list [part], once saved: each with text, named
  /// `new-N` by its place among them.
  List<Suggestion> _addedResults(CardPart part) => <Suggestion>[
    for (final (i, edit) in (_newItems[part] ?? const <_Edit>[]).indexed)
      if (edit.text.text.trim().isNotEmpty)
        Suggestion(
          part: part,
          word: 'new-${i + 1}',
          action: BaseAction.add,
          now: '',
          text: part.isAddOnly
              ? addedItemText(edit.text.text)
              : edit.text.text.trim(),
          why: edit.why.text.trim(),
        ),
  ];

  /// The language the card's native side is in.
  String get _nativeCode => widget.deck.deck.native.code;

  /// Whether the sheet offers [part], a list the reviewer only adds to:
  /// "Another accepted answer" always, "Not a synonym" for English meanings.
  bool _addOnlyShown(CardPart part) =>
      part != CardPart.notSynonyms || offersNotSynonyms(_nativeCode);

  /// Why the [index]th item typed into the list [part] cannot be sent, or
  /// null when it can, or when it is still empty.
  AddedItemProblem? _problemOf(CardPart part, int index) {
    final edits = _newItems[part] ?? const <_Edit>[];
    final typed = edits[index].text.text;
    if (addedItemText(typed).isEmpty) return null;
    return checkAddedItem(
      part: part,
      typed: typed,
      card: widget.card,
      nativeCode: _nativeCode,
      alsoAdded: <String>[
        for (final (i, e) in edits.indexed)
          if (i < index) e.text.text,
      ],
    );
  }

  /// Whether an item typed into a list the reviewer only adds to cannot be
  /// sent: the sheet cannot be saved until it is fixed or dropped.
  bool get _hasProblem => _addOnlyParts.any(
    (part) => List<int>.generate(
      (_newItems[part] ?? const <_Edit>[]).length,
      (i) => i,
    ).any((i) => _problemOf(part, i) != null),
  );

  /// The teach-card warning picked, once saved, or null when none is picked
  /// or it is the one the card has.
  Suggestion? _warningResult() {
    final id = _warning;
    if (id == null || id == widget.card.warning) return null;
    return Suggestion(
      part: CardPart.warning,
      now: widget.card.warning ?? '',
      text: id,
      why: _warningWhy.trim(),
    );
  }

  /// A flag on each part flagged and not changed instead.
  List<Suggestion> _flagResults() => <Suggestion>[
    for (final part in CardPart.values)
      if (_flagged.contains(part) &&
          _resultOn((part: part, word: null)) == null)
        Suggestion(part: part, now: '', text: '', flag: true),
  ];

  /// The items checked "Looks right" once saved: not an item the reviewer
  /// suggests a change to, as a card is not right with a suggestion.
  Set<String> _rightKeys(List<Suggestion> result) {
    final suggested = <String>{
      for (final s in result)
        if (s.part.isList && !s.flag && s.word != null)
          CardReview.itemKey(s.part, s.word!),
    };
    return <String>{
      for (final key in _checked)
        if (!suggested.contains(key)) key,
    };
  }

  /// The move suggested for the card, once saved, or null (#477).
  Suggestion? _placeResult() {
    final to = _moveTo;
    if (to == null || to == widget.card.deckId) return null;
    return Suggestion(
      part: CardPart.place,
      now: widget.card.deckId,
      text: to,
      label: _moveLabel,
      why: _moveWhy.text.trim(),
    );
  }

  /// The new word suggested for the card, once saved, or null.
  String? get _newWord => _resultOn(_wordPart)?.text;

  /// Keeping the old word as an accepted answer, with a new word.
  Suggestion? _altResult() {
    final alts = widget.card.altTarget;
    if (_newWord == null || !_keepAlt || alts.contains(widget.card.target)) {
      return null;
    }
    return Suggestion(
      part: CardPart.alt,
      now: alts.join('\n'),
      text: <String>[...alts, widget.card.target].join('\n'),
    );
  }

  Suggestion? _addResult(AppLocalizations l10n, _BaseEdit edit) {
    final word = edit.word;
    final form = _formOf(edit);
    if (word == null || form == null) return null;
    return Suggestion(
      part: CardPart.base,
      word: word,
      action: BaseAction.add,
      base: form,
      now: '',
      text: _line(l10n, word, form),
      why: edit.why.text.trim(),
    );
  }

  /// Whether the sheet shows [s], and so writes it again on saving.
  bool _shows(Suggestion s) => s.flag
      ? true
      : switch (s.part) {
          CardPart.alt => true,
          CardPart.base => switch (s.action) {
            null => false,
            BaseAction.add => true,
            _ => _baseOf(s.word!) != null,
          },
          // One on the card's first example before #508 stays as it was.
          CardPart.example => false,
          _ when s.part.isAddOnly => _addOnlyShown(s.part),
          _ when s.part.isList =>
            s.action == BaseAction.add ||
                (_items[s.part] ?? const <FieldItem>[]).any(
                  (i) => i.key == s.word,
                ),
          _ => true,
        };

  bool _changed(AppLocalizations l10n) {
    String key(List<Suggestion> list) =>
        jsonEncode(<Object?>[for (final s in list) s.toJson()]);
    final result = _result(l10n);
    final right = _rightKeys(result);
    return key(result) != key(_saved) ||
        right.length != _checkedSaved.length ||
        !right.containsAll(_checkedSaved);
  }

  /// Whether a why was written on something with no suggestion beside it.
  bool _whyAlone(AppLocalizations l10n) {
    bool written(TextEditingController c, [String before = '']) =>
        c.text.trim().isNotEmpty && c.text.trim() != before;
    return _edits.entries.any(
          (e) =>
              _resultOn(e.key) == null &&
              written(e.value.why, _savedOn(e.key)?.why ?? ''),
        ) ||
        _bases.any(
          (b) => switch (_baseEdits[b.word]) {
            final edit? => _baseResult(l10n, b) == null && written(edit.why),
            null => false,
          },
        ) ||
        _newItems.values
            .expand((items) => items)
            .any((e) => e.text.text.trim().isEmpty && written(e.why));
  }

  /// Everything the sheet holds that closing it would lose: the suggestions
  /// it would save, the items checked, and what is typed but cannot be saved
  /// yet. Compared with [_opened].
  String _draft(AppLocalizations l10n) {
    final result = _result(l10n);
    return jsonEncode(<Object?>[
      for (final s in result) s.toJson(),
      _rightKeys(result).toList()..sort(),
      _whyAlone(l10n),
      for (final edit in _added)
        if (_addResult(l10n, edit) == null &&
            edit.all.any((c) => c.text.trim().isNotEmpty))
          <String>[for (final c in edit.all) c.text.trim()],
    ]);
  }

  /// Closes the sheet, asking first when that would lose something.
  Future<void> _close(AppLocalizations l10n) async {
    if (_draft(l10n) != _opened) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.reviewSuggestDiscardTitle),
          content: Text(l10n.reviewSuggestDiscardBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.reviewSuggestKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.reviewSuggestDiscard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  void _save(AppLocalizations l10n) {
    final reviewing = AppScope.read(context).reviewing;
    final result = _result(l10n);
    reviewing.suggest(
      widget.deck,
      widget.card,
      result,
      itemsRight: _rightKeys(result),
    );
    if (widget.from case final from?) {
      final part = partOf(from.field);
      if (result.any(
        (s) => s.part == part && (s.word == null || part.isAddOnly),
      )) {
        reviewing.answer(widget.deck, widget.card, from, ProposalVerdict.edit);
      }
    }
    Navigator.of(context).pop();
  }

  /// The words of the card's target, or of the new word suggested, that
  /// have no base and no new base other than [own].
  List<String> _freeWords([_BaseEdit? own]) {
    final taken = <String>{
      for (final b in _bases)
        if (!_baseRemoved.containsKey(b.word)) b.word,
      for (final e in _added)
        if (!identical(e, own) && e.word != null) e.word!,
    };
    final words = switch (_newWord) {
      final word? => wordsForBases(word),
      null => widget.card.words ?? wordsForBases(widget.card.target),
    };
    return <String>{...words}.where((w) => !taken.contains(w)).toList();
  }
}
