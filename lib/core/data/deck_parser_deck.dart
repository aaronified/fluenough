part of 'deck_parser.dart';

/// Reading a deck file: its header, its language and its cards.
extension _DeckReading on _Reader {
  /// Refuses a core, a layer, and what only they have, in a single-file
  /// deck, in the order the validator tells them apart (DECK-FORMAT.md, Core
  /// and layer files).
  void refuseCoreAndLayer(_Fields fields, YamlNode? kindNode) {
    if (kindNode != null && _value(kindNode) == 'layer') {
      fail(kindNode, 'this is a layer; it is read with DeckParser.parseLayer');
    }
    final partNode = fields.node('part');
    if (partNode != null) {
      if (_value(partNode) == 'core') {
        fail(
          partNode,
          'this is a core file; it is read with DeckParser.parseCore and '
          'merged with a layer',
        );
      }
      fail(
        partNode,
        'part must be "core", or left out on a single-file deck; got '
        '${_describe(partNode)}',
      );
    }
    if (fields.has('core')) {
      fail(fields.keyNode('core'), 'only a layer names a core (kind: "layer")');
    }
    for (final key in const <String>['table', 'rules']) {
      if (fields.has(key)) {
        fail(
          fields.keyNode(key),
          'only a rules core has $key; a rules deck is written as a core and '
          'layers',
        );
      }
    }
    if (kindNode != null && _value(kindNode) == 'rules') {
      fail(kindNode, 'a rules deck is written as a core and layers');
    }
  }

  Deck deck(YamlNode root) {
    final fields = top(root);

    final kindNode = fields.node('kind');
    refuseCoreAndLayer(fields, kindNode);
    final kind = kindNode == null
        ? DeckKind.vocab
        : switch (_value(kindNode)) {
            'vocab' => DeckKind.vocab,
            'grammar' => DeckKind.grammar,
            'reading' => DeckKind.reading,
            // Valid, but not a deck: its facts are not drilled, and a caller
            // loading a directory routes such files elsewhere (#48).
            'facts' => fail(
              kindNode,
              'this is a facts file, not a deck; it is read by the facts '
              'loader, not DeckParser',
            ),
            'situations' => fail(
              kindNode,
              'this is a situations file, not a deck; the catalog reads it '
              'with parseSituations',
            ),
            'themes' => fail(
              kindNode,
              'this is the themes file, not a deck; the catalog reads it '
              'with parseThemes',
            ),
            'sections' => fail(
              kindNode,
              'this is the sections file, not a deck; the catalog reads it '
              'with parseSections',
            ),
            'topics' => fail(
              kindNode,
              'this is a topics file, not a deck; the catalog reads it '
              'with parseTopics',
            ),
            'creators' => fail(
              kindNode,
              'this is a creators file, not a deck; the catalog reads it '
              'with parseCreators',
            ),
            'recommendations' => fail(
              kindNode,
              'this is a recommendations file, not a deck; the catalog reads '
              'it with parseRecommendations',
            ),
            _ => fail(
              kindNode,
              'kind must be vocab, grammar or reading, got '
              '${_describe(kindNode)}',
            ),
          };

    // After the kind, so that a facts file, whose `facts` is no deck field,
    // is refused as a facts file rather than for an unknown field.
    fields.allowOnly(_headerFields);

    final id = this.id(fields.require('id'), 'id');
    final name = fields.string('name');
    final license = fields.string('license');
    final language = this.language(
      fields.require('language'),
      'language',
      full: true,
    );
    lang = language.code;
    final native = this.language(
      fields.require('native'),
      'native',
      full: false,
    );
    final tags = fields.strings('tags');
    final authors = this.authors(fields.node('authors'));
    final description = fields.optionalString('description');
    final deckSource = fields.optionalString('source');
    final theme = fields.has('theme')
        ? this.id(fields.require('theme'), 'theme')
        : null;
    final kinds = kindHeader(fields);

    var cards = const <Card>[];
    var refs = const <CardRef>[];
    GrammarPattern? pattern;
    var passages = const <Passage>[];
    if (kind != DeckKind.reading && fields.has('passages')) {
      fail(
        fields.keyNode('passages'),
        'passages are only for a reading deck; add "kind: reading" or '
        'remove them',
      );
    }
    switch (kind) {
      case DeckKind.vocab:
        if (fields.has('pattern')) {
          fail(
            fields.keyNode('pattern'),
            'pattern is only for a grammar deck; add "kind: grammar" or '
            'remove it',
          );
        }
        (:cards, :refs) = this.cards(fields.require('cards'), id);
      case DeckKind.grammar:
        if (fields.has('cards')) {
          fail(
            fields.keyNode('cards'),
            'a grammar deck has a pattern, not cards',
          );
        }
        pattern = this.pattern(fields.require('pattern'));
      case DeckKind.reading:
        for (final key in const <String>['cards', 'pattern']) {
          if (fields.has(key)) {
            fail(fields.keyNode(key), 'a reading deck has passages, not $key');
          }
        }
        passages = this.passages(fields.require('passages'));
        // Each question is a card, so that it is scheduled and recorded as
        // every card is (ADR-0019).
        cards = List<Card>.unmodifiable(<Card>[
          for (final passage in passages)
            for (final question in passage.questions)
              QuestionCard(
                deckId: id,
                passage: passage,
                question: question,
                source: passage.source ?? deckSource,
              ),
        ]);
      case DeckKind.rules:
        // Refused above, with the reason, before the fields are read.
        fail(kindNode!, 'a rules deck is written as a core and layers');
    }

    return Deck(
      id: id,
      name: name,
      kind: kind,
      language: language,
      native: native,
      license: license,
      cards: cards,
      pattern: pattern,
      passages: passages,
      description: description,
      tags: tags,
      authors: authors,
      source: deckSource,
      theme: theme,
      refs: refs,
      proposals: fields.has('cards')
          ? proposalsIn(fields.require('cards'))
          : const <String, List<Proposal>>{},
      checkedBy: fields.has('cards')
          ? checkedByIn(fields.require('cards'))
          : const <String, List<String>>{},
      verified: fields.has('cards')
          ? verifiedIn(fields.require('cards'))
          : const <String, List<String>>{},
      facetChecks: fields.has('cards')
          ? facetChecksIn(fields.require('cards'))
          : const <String, Map<Facet, PublishedFacet>>{},
      genre: kinds.genre,
      level: kinds.level,
      hidden: kinds.hidden,
      professional: kinds.professional,
      section: kinds.section,
      weave: kinds.weave,
      patternFamily: kinds.patternFamily,
      characterScheme: characterScheme(fields),
      kindProblems: List<String>.unmodifiable(kindProblems),
    );
  }

  /// [node] as a mapping, failing if it is anything else.
  _Fields fields(YamlNode node, String path) {
    if (node is! YamlMap) fail(node, _wrongType(node, path, 'a mapping'));
    return _Fields(this, node, path);
  }

  /// [node] as a list, failing if it is anything else or, unless
  /// [allowEmpty], if it has no items.
  List<YamlNode> list(YamlNode node, String path, {bool allowEmpty = false}) {
    if (node is! YamlList) fail(node, _wrongType(node, path, 'a list'));
    if (!allowEmpty && node.nodes.isEmpty) {
      fail(node, '$path must not be empty');
    }
    return node.nodes;
  }

  /// A three-letter ISO 639-3 code, such as `hin`.
  String iso639_3(YamlNode node, String name) {
    final code = text(node, name);
    if (!_iso639_3Pattern.hasMatch(code)) {
      fail(
        node,
        '$name must be the language\'s three-letter ISO 639-3 code, like '
        '"hin" for Hindi; got "$code"',
      );
    }
    return code;
  }

  LanguageInfo language(YamlNode node, String path, {required bool full}) {
    final fields = this.fields(node, path);
    return LanguageInfo(
      code: fields.string('code'),
      iso639_3: iso639_3(fields.require('iso639_3'), '$path.iso639_3'),
      name: fields.string('name'),
      // Any script name is accepted, so that a new one needs no parser change.
      script: full
          ? fields.string('script')
          : fields.optionalString('script', allowEmpty: false) ?? 'latin',
      scripts: scripts(fields, path),
      tts: fields.optionalString('tts', allowEmpty: false),
      rtl: fields.optionalBool('rtl') ?? false,
      icon: fields.optionalString('icon', allowEmpty: false),
      typed: fields.optionalBool('typed') ?? true,
    );
  }

  /// A language block's `scripts` (#623): every script it is written in,
  /// the block's `script` first, none twice. Empty where it gives none.
  List<String> scripts(_Fields fields, String path) {
    final node = fields.node('scripts');
    if (node == null) return const <String>[];
    final name = '$path.scripts';
    final scripts = <String>[
      for (final (i, item) in list(node, name).indexed) text(item, '$name[$i]'),
    ];
    if (scripts.toSet().length != scripts.length) {
      fail(node, '$name lists a script twice');
    }
    final first = fields.optionalString('script', allowEmpty: false);
    if (first != null && scripts.first != first) {
      fail(node, '$name starts with the block\'s script, "$first"');
    }
    return List<String>.unmodifiable(scripts);
  }

  /// A card's `target_scripts` (#623): its spelling in each of the
  /// language's other scripts, by script id. Which scripts a language has
  /// is the validator's to check; here each key is a script id and each
  /// text is not blank and is not the card's own [target].
  Map<String, String> targetScripts(
    YamlNode? node,
    String path,
    String target,
  ) {
    if (node == null) return const <String, String>{};
    if (node is! YamlMap) fail(node, _wrongType(node, path, 'a mapping'));
    if (node.nodes.isEmpty) fail(node, '$path must not be empty');
    final spellings = <String, String>{};
    for (final entry in node.nodes.entries) {
      final key = entry.key as YamlNode;
      final value = entry.value;
      final id = _value(key);
      if (id is! String || !_scriptId.hasMatch(id)) {
        fail(key, '$path: ${_describe(key)} is not a script id');
      }
      final spelling = text(value, '$path.$id');
      if (spelling == target) {
        fail(value, '$path.$id is the same as the card\'s target');
      }
      spellings[id] = spelling;
    }
    return Map<String, String>.unmodifiable(spellings);
  }

  List<Author> authors(YamlNode? node) {
    if (node == null || _value(node) == null) return const <Author>[];
    return List.unmodifiable([
      for (final (i, item) in list(node, 'authors', allowEmpty: true).indexed)
        author(item, 'authors[$i]'),
    ]);
  }

  Author author(YamlNode node, String path) {
    final fields = this.fields(node, path);
    fields.allowOnly(_authorFields);
    return Author(
      name: fields.string('name'),
      url: fields.optionalString('url'),
    );
  }

  /// A card written in another deck, listed here (ADR-0018).
  CardRef ref(
    YamlNode node,
    String path,
    int position,
    Map<String, YamlNode> seen,
  ) {
    final fields = this.fields(node, path);
    fields.allowOnly(_refFields);
    final idNode = fields.require('ref');
    final id = this.id(idNode, '$path.ref');
    final first = seen[id];
    if (first != null) {
      fail(
        idNode,
        '$path.ref: card "$id" is already in the deck, ${_firstUsed(first)}',
      );
    }
    seen[id] = idNode;
    return CardRef(
      id: id,
      position: position,
      native: fields.has('native') ? fields.string('native') : null,
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      altNative: fields.has('alt_native') ? fields.strings('alt_native') : null,
      notSynonyms: fields.has('not_synonyms')
          ? fields.strings('not_synonyms')
          : null,
      tags: fields.has('tags') ? fields.strings('tags') : null,
      notes: fields.has('notes')
          ? notes(fields.node('notes'), '$path.notes')
          : null,
      examples: fields.has('examples')
          ? examples(fields.node('examples'), '$path.examples')
          : null,
      modes: fields.has('modes')
          ? modes(fields.node('modes'), '$path.modes')
          : null,
      wiktionary: mark(fields, 'wiktionary', path, _wiktionaryRule)
          ? true
          : null,
    );
  }

  /// One card. [seen] maps each card id so far to where it was declared.
  /// A layer-only card is written without an id: its [key] in the layer's
  /// `cards` is its id.
  Card card(
    YamlNode node,
    String path,
    String deckId,
    Map<String, YamlNode> seen, {
    YamlNode? key,
  }) {
    final fields = this.fields(node, path);
    if (_isSet(node)) {
      fail(
        fields.keyNode('kind'),
        '$path: a set card is written in a vocab core, kind: "set", its name '
        'and explanation in each layer (DECK-FORMAT.md, Set cards)',
      );
    }
    fields.allowOnly(key == null ? _cardFields : _layerCardFields);

    final idNode = key ?? fields.require('id');
    final id = this.id(idNode, key == null ? '$path.id' : path);
    final first = seen[id];
    if (first != null) {
      fail(idNode, '$path.id: duplicate card id "$id", ${_firstUsed(first)}');
    }
    seen[id] = idNode;

    final notes = this.notes(fields.node('notes'), '$path.notes');
    final ownRoot = isOwnRoot(fields.node('bases'));
    final kinds = kindCard(fields, path);
    return Card(
      id: id,
      deckId: deckId,
      target: fields.string('target'),
      native: fields.string('native'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      phonetic: fields.optionalString('phonetic', allowEmpty: false),
      phoneticSource: fields.optionalString(
        'phonetic_source',
        allowEmpty: false,
      ),
      altTarget: fields.strings('alt_target'),
      targetScripts: targetScripts(
        fields.node('target_scripts'),
        '$path.target_scripts',
        fields.string('target'),
      ),
      words: words(fields, path),
      altNative: fields.strings('alt_native'),
      notSynonyms: fields.strings('not_synonyms'),
      pos: fields.optionalString('pos', allowEmpty: false),
      hears: hears(fields, path),
      gender: fields.optionalString('gender'),
      tags: fields.strings('tags'),
      notes: notes,
      audio: fields.optionalString('audio'),
      audioCredit: mediaCredit(
        fields.node('audio_credit'),
        '$path.audio_credit',
      ),
      examples: examples(fields.node('examples'), '$path.examples'),
      modes: modes(fields.node('modes'), '$path.modes'),
      // Pair notes are the one source of pairs (DECK-FORMAT.md, Notes); a
      // written pair stays valid, and comes first.
      pair:
          fields.optionalString('pair', allowEmpty: false) ??
          notes.where((n) => n.kind == NoteKind.pair).firstOrNull?.ref,
      picture: fields.optionalString('picture', allowEmpty: false),
      pictureAsk: pictureAsk(fields, path),
      image: fields.optionalString('image', allowEmpty: false),
      imageCredit: mediaCredit(
        fields.node('image_credit'),
        '$path.image_credit',
      ),
      phrasebook: mark(fields, 'phrasebook', path, _phrasebookRule),
      bases: ownRoot
          ? const <CardBase>[]
          : bases(fields.node('bases'), '$path.bases', core: false),
      rules: ruleIds(fields.node('rules'), '$path.rules'),
      wiktionary: mark(fields, 'wiktionary', path, _wiktionaryRule),
      ownRoot: ownRoot,
      register: fields.optionalString('register', allowEmpty: false),
      frequency: frequency(fields.node('frequency'), '$path.frequency'),
      character: character(fields.node('character'), '$path.character'),
      level: kinds.level,
      creators: kinds.creators,
      sourceBlock: kinds.source,
      legacy: kinds.legacy,
    );
  }

  /// Whether a card's `bases` says its word is its own root, `self` (#513).
  bool isOwnRoot(YamlNode? node) => node != null && _value(node) == 'self';

  /// Where a card's recording or image came from (#518, #523): `{ source,
  /// license, credit }`.
  MediaCredit? mediaCredit(YamlNode? node, String path) {
    if (node == null) return null;
    final fields = this.fields(node, path);
    fields.allowOnly(const {'source', 'license', 'credit'});
    return MediaCredit(
      source: fields.string('source'),
      license: fields.string('license'),
      credit: fields.string('credit'),
    );
  }

  /// A card's frequency (#516): `{ rank, source }`.
  CardFrequency? frequency(YamlNode? node, String path) {
    if (node == null) return null;
    final fields = this.fields(node, path);
    fields.allowOnly(const {'rank', 'source'});
    final rankNode = fields.require('rank');
    final rank = _value(rankNode);
    if (rank is! int || rank < 1) {
      fail(
        rankNode,
        '$path.rank must be a whole number from 1, got ${_describe(rankNode)}',
      );
    }
    return CardFrequency(rank: rank, source: fields.string('source'));
  }

  List<CardExample> examples(YamlNode? node, String path) {
    if (node == null || _value(node) == null) return const <CardExample>[];
    return List.unmodifiable([
      for (final (i, item) in list(node, path, allowEmpty: true).indexed)
        example(item, '$path[$i]'),
    ]);
  }

  CardExample example(YamlNode node, String path) {
    final fields = this.fields(node, path);
    fields.allowOnly(_exampleFields);
    final target = fields.string('target');
    return CardExample(
      target: target,
      targetScripts: targetScripts(
        fields.node('target_scripts'),
        '$path.target_scripts',
        target,
      ),
      native: fields.string('native'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      bases: bases(fields.node('bases'), '$path.bases', core: false),
      source: fields.optionalString('source', allowEmpty: false),
      language: exampleLanguage(fields, path),
      sounds: exampleSounds(fields, path),
      words: words(fields, path),
    );
  }

  /// A card's or an example's `words` (DECK-FORMAT.md, Base words): its
  /// target's words in order, for a script written without spaces. Null
  /// where not given. That they join to the target is the validator's to
  /// check; the app falls back to splitting at spaces where they do not
  /// ([tilesOfWords]).
  List<String>? words(_Fields fields, String path) {
    if (!fields.has('words')) return null;
    final node = fields.node('words')!;
    final words = fields.strings('words');
    if (words.isEmpty) fail(node, '$path.words must not be empty');
    return words;
  }

  /// An example's `language`: a language code, such as `en`.
  String? exampleLanguage(_Fields fields, String path) {
    final language = fields.optionalString('language', allowEmpty: false);
    if (language != null && !_languageCodePattern.hasMatch(language)) {
      fail(
        fields.node('language')!,
        '$path.language: "$language" is not a language code',
      );
    }
    return language;
  }

  /// An example's `sounds`: a boolean, true when left out.
  bool exampleSounds(_Fields fields, String path) =>
      fields.optionalBool('sounds') ?? true;

  /// A card's `hears`: only `form`, or left out (#522, step 7).
  String? hears(_Fields fields, String path) {
    final value = fields.optionalString('hears', allowEmpty: false);
    if (value != null && value != 'form') {
      fail(fields.node('hears')!, '$path.hears must be "form", got "$value"');
    }
    return value;
  }

  /// Empty, meaning every applicable mode, when the card names none.
  Set<DrillMode> modes(YamlNode? node, String path) {
    if (node == null || _value(node) == null) return const <DrillMode>{};
    return Set.unmodifiable({
      for (final (i, item) in list(node, path, allowEmpty: true).indexed)
        mode(item, '$path[$i]'),
    });
  }

  DrillMode mode(YamlNode node, String path) {
    final name = text(node, path);
    final mode = DrillMode.tryParse(name);
    // Grammar understood is asked of a rules table's cells, which the
    // expander makes; a card cannot declare it (DECK-FORMAT.md, Rules decks).
    if (mode == DrillMode.grammarUnderstood) {
      fail(node, "$path: grammarUnderstood is only for a rules table's cells");
    }
    // Only a reading deck's questions are read; a card has nothing to read.
    if (mode == null || mode == DrillMode.reading || mode.isScript) {
      final modes = <String>[
        for (final m in DrillMode.drills)
          if (m != DrillMode.reading && m != DrillMode.grammarUnderstood)
            m.name,
      ];
      fail(
        node,
        '$path: unknown mode "$name"; the modes are ${modes.join(', ')}',
      );
    }
    return mode;
  }

  // The B1 format's card fields (DECK-FORMAT.md, Vocab decks).

  /// `picture_ask: true`: the picture wears a "?" badge. It needs a
  /// `picture`, as the validator requires.
  bool pictureAsk(_Fields fields, String path) {
    final ask = mark(fields, 'picture_ask', path, _pictureAskRule);
    if (ask && fields.optionalString('picture', allowEmpty: false) == null) {
      fail(fields.node('picture_ask')!, '$path: picture_ask needs a picture');
    }
    return ask;
  }

  /// A mark such as `phrasebook: true`: true, or left out. False is refused
  /// too, as the validator refuses it. [rule] says what it must be.
  bool mark(_Fields fields, String key, String path, String rule) {
    final node = fields.node(key);
    if (node == null) return false;
    if (_value(node) == true) return true;
    fail(node, '$path: $key must be $rule; got ${_describe(node)}');
  }
}
