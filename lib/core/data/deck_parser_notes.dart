part of 'deck_parser.dart';

/// Reading a card's notes, bases and rule ids.
extension _NoteReading on _Reader {
  /// A card's notes (DECK-FORMAT.md, Notes): text, read as one note of kind
  /// `note`, or a list of typed notes, their placeholders filled. Blank text is
  /// no notes.
  List<CardNote> notes(YamlNode? node, String path) =>
      List<CardNote>.unmodifiable(<CardNote>[
        for (final note in noteItems(node, path, core: false))
          CardNote(
            id: note.id,
            kind: note.kind,
            text: _filled(note.text!, note.words),
            ref: note.ref,
            source: note.source,
            regions: note.regions,
          ),
      ]);

  /// A core card's notes (DECK-FORMAT.md, Notes): each with its id and its
  /// language facts, its text being in each layer.
  List<CoreNote> coreNotes(YamlNode? node, String path) =>
      List<CoreNote>.unmodifiable(<CoreNote>[
        for (final note in noteItems(node, path, core: true))
          CoreNote(
            id: note.id,
            kind: note.kind,
            ref: note.ref,
            source: note.source,
            words: note.words,
            regions: note.regions,
          ),
      ]);

  List<_NoteItem> noteItems(YamlNode? node, String path, {required bool core}) {
    if (node == null || _value(node) == null) return const <_NoteItem>[];
    if (core && node is! YamlList) {
      fail(
        node,
        '$path must be a list of notes in a core file; their text is in each '
        'layer',
      );
    }
    if (node is YamlScalar) {
      final value = _value(node);
      if (value is! String) fail(node, _notText(node, path));
      // Today's validator accepts a blank note, which must not become one
      // empty note.
      if (_blank.hasMatch(value)) return const <_NoteItem>[];
      return <_NoteItem>[
        (
          id: '1',
          kind: NoteKind.note,
          text: value,
          ref: null,
          source: null,
          words: const <NoteWord>[],
          regions: const <String>[],
        ),
      ];
    }
    if (node is! YamlList) {
      fail(
        node,
        '$path must be text, or a list of notes, each with a kind and its '
        'text',
      );
    }
    if (node.nodes.isEmpty) {
      fail(node, '$path must not be an empty list; leave it out');
    }
    final ids = <String, YamlNode>{};
    return <_NoteItem>[
      for (final (i, item) in node.nodes.indexed)
        noteItem(item, '$path[$i]', i, ids, core: core),
    ];
  }

  _NoteItem noteItem(
    YamlNode node,
    String path,
    int index,
    Map<String, YamlNode> ids, {
    required bool core,
  }) {
    final fields = this.fields(node, path);
    fields.allowOnly(_noteFields);
    final kindNode = fields.require('kind');
    final kind = switch (_value(kindNode)) {
      'pair' => NoteKind.pair,
      'culture' => NoteKind.culture,
      'usage' => NoteKind.usage,
      'behaviour' => NoteKind.behaviour,
      'homograph' => NoteKind.homograph,
      'lookalike' => NoteKind.lookalike,
      'note' => NoteKind.note,
      _ => fail(
        kindNode,
        '$path.kind must be one of behaviour, culture, homograph, lookalike, '
        'note, pair, usage, '
        'got ${_describe(kindNode)}',
      ),
    };

    final idNode = fields.node('id');
    final String id;
    if (idNode == null) {
      if (core) {
        fail(
          node,
          '$path.id is required in a core file: each layer names the note by '
          'it',
        );
      }
      // A note written without an id has its position: digits, which a
      // written id, starting with a letter, never is.
      id = '${index + 1}';
    } else {
      id = text(idNode, '$path.id');
      if (!_letterKey.hasMatch(id) || _yaml11Words.contains(id)) {
        fail(
          idNode,
          '$path.id must start with a letter and match [a-z0-9-]+, and not '
          'be a YAML 1.1 boolean word, got ${_describe(idNode)}',
        );
      }
      if (ids[id] case final first?) {
        fail(idNode, '$path.id "$id" is used twice, ${_firstUsed(first)}');
      }
      ids[id] = idNode;
    }

    String? noteText;
    final textNode = fields.node('text');
    if (core) {
      if (textNode != null) {
        fail(
          fields.keyNode('text'),
          "$path.text: a core note's text is in each layer, under "
          'cards.<id>.notes.$id',
        );
      }
    } else {
      noteText = text(fields.require('text'), '$path.text');
    }

    final refNode = fields.node('ref');
    String? ref;
    if (kind == NoteKind.pair ||
        kind == NoteKind.homograph ||
        kind == NoteKind.lookalike) {
      ref = this.id(
        refNode ??
            fail(
              node,
              '$path.ref: a ${kind.name} note names '
              '${kind == NoteKind.pair ? 'its partner' : 'the other word'}, '
              'the id of another $lang card',
            ),
        '$path.ref',
      );
    } else if (refNode != null) {
      fail(
        fields.keyNode('ref'),
        '$path.ref is only for a pair, homograph or lookalike note',
      );
    }

    final String? source;
    if (kind == NoteKind.culture && !fields.has('source')) {
      fail(
        node,
        '$path.source: a culture note names where its claims can be checked',
      );
    }
    source = fields.has('source')
        ? text(fields.require('source'), '$path.source')
        : null;

    final words = noteWords(fields.node('words'), '$path.words');
    if (noteText != null) {
      placeholders(textNode!, noteText, words.length, '$path.text', 'note');
    }
    return (
      id: id,
      kind: kind,
      text: noteText,
      ref: ref,
      source: source,
      words: words,
      regions: noteRegions(fields.node('region'), '$path.region'),
    );
  }

  /// A region note's regions (DECK-FORMAT.md, Regions): a region id, or a
  /// non-empty list of them. Whether each is a region of the language's path is
  /// the validator's to say.
  List<String> noteRegions(YamlNode? node, String path) {
    if (node == null) return const <String>[];
    final items = node is YamlList ? node.nodes : <YamlNode>[node];
    final regions = <String>[];
    for (final item in items) {
      final value = _value(item);
      if (value is! String ||
          !_letterKey.hasMatch(value) ||
          _yaml11Words.contains(value)) {
        fail(
          item,
          '$path must be a region id, or a list of them, such as '
          '"telangana", got ${_describe(node)}',
        );
      }
      if (regions.contains(value)) {
        fail(item, '$path lists "$value" twice');
      }
      regions.add(value);
    }
    if (regions.isEmpty) {
      fail(
        node,
        '$path must be a region id, or a list of them, such as "telangana", '
        'got ${_describe(node)}',
      );
    }
    return List<String>.unmodifiable(regions);
  }

  /// The language facts a note or a rule quotes: `{ word, reading, ipa? }`.
  List<NoteWord> noteWords(YamlNode? node, String path) {
    if (node == null || _value(node) == null) return const <NoteWord>[];
    if (node is! YamlList) {
      fail(node, '$path must be a list of { word, reading }');
    }
    return List<NoteWord>.unmodifiable(<NoteWord>[
      for (final (k, item) in node.nodes.indexed) noteWord(item, '$path[$k]'),
    ]);
  }

  NoteWord noteWord(YamlNode node, String path) {
    final fields = this.fields(node, path);
    fields.allowOnly(_noteWordFields);
    return NoteWord(
      word: fields.string('word'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
    );
  }

  /// Fails on a placeholder in [text] past its [count] words, and on a
  /// braced number that is not a placeholder, such as `{0}` or `{01}`
  /// (DECK-FORMAT.md, Notes). [owner] is what has the words: a note or a rule.
  void placeholders(
    YamlNode node,
    String text,
    int count,
    String path,
    String owner,
  ) {
    for (final match in _bracedNumber.allMatches(text)) {
      final token = match[0]!;
      if (_placeholder.matchAsPrefix(token)?.end != token.length) {
        fail(
          node,
          '$path: $token is not a placeholder: placeholders count from {1}, '
          'without leading zeros',
        );
      }
      final n = int.tryParse(match[1]!);
      if (n == null || n > count) {
        fail(node, '$path uses $token, but the $owner has $count words');
      }
    }
  }

  /// A card's or an example's base words (DECK-FORMAT.md, Base words). A [core]
  /// file gives a base written in full without its meaning, which is in each
  /// layer.
  List<CardBase> bases(YamlNode? node, String path, {required bool core}) {
    if (node == null || _value(node) == null) return const <CardBase>[];
    if (node is! YamlList) {
      fail(
        node,
        '$path must be a list of { word, ref } or { word, base, reading }',
      );
    }
    return List<CardBase>.unmodifiable(<CardBase>[
      for (final (i, item) in node.nodes.indexed)
        base(item, '$path[$i]', core: core),
    ]);
  }

  CardBase base(YamlNode node, String path, {required bool core}) {
    final fields = this.fields(node, path);
    fields.allowOnly(_baseFields);
    final word = fields.string('word');
    final byRef = fields.has('ref');
    final inFull = fields.has('base');
    if (byRef && inFull) fail(node, '$path gives ref or base, not both');
    if (!byRef && !inFull) {
      fail(node, '$path needs ref, or base and its reading');
    }
    if (byRef) {
      for (final key in const <String>[
        'reading',
        'ipa',
        'meaning',
        'wiktionary',
      ]) {
        if (fields.has(key)) {
          fail(
            fields.keyNode(key),
            '$path.$key is only for a base written in full',
          );
        }
      }
      return CardBase(word: word, ref: id(fields.require('ref'), '$path.ref'));
    }
    if (core) {
      for (final key in const <String>['meaning', 'wiktionary']) {
        if (fields.has(key)) {
          fail(
            fields.keyNode(key),
            "$path.$key: a core file's meanings are in each layer, under "
            'cards.<id>.bases',
          );
        }
      }
    } else if (!fields.has('meaning')) {
      fail(node, '$path.meaning is required beside base');
    }
    return CardBase(
      word: word,
      base: fields.string('base'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      meaning: core ? null : fields.string('meaning'),
      wiktionary: !core && mark(fields, 'wiktionary', path, _wiktionaryRule),
    );
  }

  /// The rules a sentence uses, by rule id (DECK-FORMAT.md, Sentences and their
  /// rules).
  List<String> ruleIds(YamlNode? node, String path) {
    if (node == null || _value(node) == null) return const <String>[];
    if (node is! YamlList) {
      fail(
        node,
        '$path must be a list of rule ids, such as ["$lang-rule-past"]',
      );
    }
    final ids = <String>[];
    for (final (i, item) in node.nodes.indexed) {
      final id = text(item, '$path[$i]');
      if (!_ruleId(lang).hasMatch(id)) {
        fail(
          item,
          '$path[$i] must be a $lang rule id, $lang-rule- and a name, got '
          '"$id"',
        );
      }
      if (ids.contains(id)) fail(item, '$path lists "$id" twice');
      ids.add(id);
    }
    return List<String>.unmodifiable(ids);
  }

  /// The key of a mapping entry as text. A key YAML reads as anything else
  /// is refused, so that `1:` is never the number 1 (DECK-FORMAT.md, Core and
  /// layer files).
  String keyText(YamlNode key, String path) {
    final value = _value(key);
    if (value is String) return value;
    fail(
      key,
      '$path: key ${_pythonRepr(key)} was read as ${_pythonType(value)}; '
      'quote it',
    );
  }

  /// The entries of the mapping [node], each key read as text. [what] says
  /// what the mapping should be, for a node that is not one.
  List<(String, YamlNode, YamlNode)> keyed(
    YamlNode node,
    String path,
    String what,
  ) {
    if (node is! YamlMap) fail(node, '$path: $what');
    return <(String, YamlNode, YamlNode)>[
      for (final entry in node.nodes.entries)
        (
          keyText(entry.key as YamlNode, path),
          entry.key as YamlNode,
          entry.value,
        ),
    ];
  }
}
