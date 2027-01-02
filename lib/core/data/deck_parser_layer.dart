part of 'deck_parser.dart';

/// Reading a layer file.
extension _LayerReading on _Reader {
  // A layer (DECK-FORMAT.md, Core and layer files).

  DeckLayer layer(YamlNode root) {
    final fields = top(root);
    final kindNode = fields.require('kind');
    if (_value(kindNode) != 'layer') {
      fail(
        kindNode,
        'a layer is marked kind: "layer", got ${_describe(kindNode)}',
      );
    }
    final coreNode = fields.require('core');
    final core = text(coreNode, 'core');
    if (!_idPattern.hasMatch(core)) {
      fail(
        coreNode,
        "core must be the id of a core file, such as 'te-home', got \"$core\"",
      );
    }
    for (final (key, message) in <(String, String)>[
      ('language', 'a layer takes its language from its core, $core'),
      ('theme', 'a layer takes its theme from its core, $core'),
      ('part', 'a layer has no part; only a core is marked part: "core"'),
    ]) {
      if (fields.has(key)) fail(fields.keyNode(key), message);
    }
    fields.allowOnly(_layerHeaderFields);

    final idNode = fields.require('id');
    final id = this.id(idNode, 'id');
    // A layer has no language block: its id starts with the language's
    // code, which merging checks against the core's.
    lang = languageOfId(id);
    final native = language(fields.require('native'), 'native', full: false);
    final name = fields.string('name');
    final license = fields.string('license');
    return DeckLayer(
      id: id,
      core: core,
      native: native,
      name: name,
      description: fields.optionalString('description'),
      license: license,
      authors: authors(fields.node('authors')),
      source: fields.optionalString('source'),
      tags: fields.strings('tags'),
      cards: fields.has('cards')
          ? layerCards(fields.require('cards'), id)
          : const <String, LayerCard>{},
      pattern: fields.has('pattern')
          ? layerPattern(fields.require('pattern'))
          : null,
      table: fields.has('table') ? layerTable(fields.require('table')) : null,
      rules: fields.has('rules')
          ? layerRules(fields.require('rules'))
          : const <String, LayerRule>{},
      node: fields.map,
      idNode: idNode,
      coreNode: coreNode,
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
    );
  }

  /// A layer's cards, by id: what this language gives each card of the
  /// core, or, for an entry with a target, a card only this layer has.
  Map<String, LayerCard> layerCards(YamlNode node, String deckId) {
    final cards = <String, LayerCard>{};
    for (final (id, key, value) in keyed(
      node,
      'cards',
      "a layer's cards is a mapping of card id to what this language gives it",
    )) {
      final path = 'cards.$id';
      this.id(key, path);
      cards[id] = value is YamlMap && value.nodes.containsKey('target')
          ? LayerOnlyCard(
              card: card(value, path, deckId, <String, YamlNode>{}, key: key),
              key: key,
            )
          : layerEntry(value, path, key);
    }
    return Map<String, LayerCard>.unmodifiable(cards);
  }

  LayerEntry layerEntry(YamlNode node, String path, YamlNode key) {
    final fields = this.fields(node, path);
    for (final (name, at, _) in keyed(node, path, 'must be a mapping')) {
      if (!_layerEntryFields.contains(name)) {
        fail(
          at,
          '$path: "$name" belongs to the word, in the core; a layer gives '
          'native, alt_native, notes, examples, bases, wiktionary and '
          'dictionary',
        );
      }
    }
    return LayerEntry(
      native: fields.has('native') ? fields.string('native') : null,
      explanation: fields.has('explanation')
          ? fields.string('explanation')
          : null,
      altNative: fields.has('alt_native') ? fields.strings('alt_native') : null,
      notSynonyms: fields.has('not_synonyms')
          ? fields.strings('not_synonyms')
          : null,
      notes: fields.has('notes')
          ? layerTexts(
              fields.require('notes'),
              '$path.notes',
              "a mapping of the core note's id to its text",
            )
          : null,
      examples: fields.has('examples')
          ? layerExamples(fields.require('examples'), '$path.examples')
          : null,
      bases: fields.has('bases')
          ? layerBases(fields.require('bases'), '$path.bases')
          : null,
      wiktionary: mark(fields, 'wiktionary', path, _wiktionaryRule)
          ? true
          : null,
      items: <String, Map<String, LayerText>>{
        for (final key in _itemFields.keys)
          if (fields.node(key) case final node?)
            key: layerItems(node, '$path.$key', key),
      },
      senses: fields.has('senses')
          ? layerSenses(fields.require('senses'), '$path.senses')
          : null,
      dictionary: fields.has('dictionary')
          ? layerDictionary(fields.require('dictionary'), '$path.dictionary')
          : null,
      key: key,
    );
  }

  /// A layer's text for a core card's items of [field], by id: a
  /// confusable's `{ why }`, a collocation's meaning or `{ native, note }`,
  /// any other item's text.
  Map<String, LayerText> layerItems(YamlNode node, String path, String field) {
    final texts = <String, LayerText>{};
    for (final (id, key, value) in keyed(
      node,
      path,
      "a mapping of the core item's id to its text",
    )) {
      final where = '$path.$id';
      if (field == 'confusables' ||
          (field == 'collocations' && value is YamlMap)) {
        final fields = this.fields(value, where);
        final name = field == 'confusables' ? 'why' : 'native';
        fields.allowOnly({name, if (field == 'collocations') 'note'});
        texts[id] = LayerText(
          text: fields.string(name),
          note: fields.optionalString('note', allowEmpty: false),
          key: key,
          node: fields.require(name),
        );
      } else {
        texts[id] = LayerText(text: text(value, where), key: key, node: value);
      }
    }
    return Map<String, LayerText>.unmodifiable(texts);
  }

  /// A layer's Wiktionary entry for a card: `{ senses, etymology, source }`.
  /// Showing it is later work; the parser only reads it.
  LayerDictionary layerDictionary(YamlNode node, String path) {
    final fields = this.fields(node, path);
    fields.allowOnly(const {'senses', 'etymology', 'source'});
    final senses = fields.strings('senses');
    if (senses.isEmpty) {
      fail(node, '$path.senses must be a non-empty list of text');
    }
    return LayerDictionary(
      senses: senses,
      etymology: fields.optionalString('etymology', allowEmpty: false),
      source: fields.string('source'),
    );
  }

  /// A layer's senses of a core card (#517), by id: `{ native, examples }`.
  Map<String, LayerSense> layerSenses(YamlNode node, String path) {
    final senses = <String, LayerSense>{};
    for (final (id, key, value) in keyed(
      node,
      path,
      "a mapping of the core sense's id to { native, examples }",
    )) {
      final where = '$path.$id';
      final fields = this.fields(value, where);
      fields.allowOnly(const {'native', 'examples'});
      senses[id] = LayerSense(
        native: fields.string('native'),
        examples: fields.has('examples')
            ? layerExamples(fields.require('examples'), '$where.examples')
            : const <String, LayerExample>{},
        key: key,
      );
    }
    return Map<String, LayerSense>.unmodifiable(senses);
  }

  /// A mapping of keys to text in the learner's language.
  Map<String, LayerText> layerTexts(YamlNode node, String path, String what) =>
      Map<String, LayerText>.unmodifiable(<String, LayerText>{
        for (final (name, key, value) in keyed(node, path, what))
          name: LayerText(
            text: text(value, '$path.$name'),
            key: key,
            node: value,
          ),
      });

  Map<String, LayerExample> layerExamples(YamlNode node, String path) {
    final examples = <String, LayerExample>{};
    for (final (target, key, value) in keyed(
      node,
      path,
      "a mapping of an example's target, as the core writes it, to its "
      'translation',
    )) {
      final where = '$path.$target';
      if (value is YamlMap) {
        final fields = this.fields(value, where);
        fields.allowOnly(const {'native', 'bases'});
        examples[target] = LayerExample(
          native: fields.string('native'),
          bases: fields.has('bases')
              ? layerBases(fields.require('bases'), '$where.bases')
              : const <String, LayerBase>{},
          key: key,
        );
      } else {
        examples[target] = LayerExample(native: text(value, where), key: key);
      }
    }
    return Map<String, LayerExample>.unmodifiable(examples);
  }

  /// An inline base's meaning, by its word: text, or `{ meaning,
  /// wiktionary }`.
  Map<String, LayerBase> layerBases(YamlNode node, String path) {
    final bases = <String, LayerBase>{};
    for (final (word, key, value) in keyed(
      node,
      path,
      "a mapping of an inline base's word to its meaning",
    )) {
      final where = '$path.$word';
      if (value is YamlMap) {
        final fields = this.fields(value, where);
        fields.allowOnly(const {'meaning', 'wiktionary'});
        bases[word] = LayerBase(
          meaning: fields.string('meaning'),
          wiktionary: mark(fields, 'wiktionary', where, _wiktionaryRule),
          key: key,
        );
      } else {
        bases[word] = LayerBase(meaning: text(value, where), key: key);
      }
    }
    return Map<String, LayerBase>.unmodifiable(bases);
  }

  LayerPattern layerPattern(YamlNode node) {
    final fields = this.fields(node, 'pattern');
    keyed(node, 'pattern', 'must be a mapping');
    fields.allowOnly(_patternFields);
    return LayerPattern(
      name: fields.string('name'),
      slotName: fields.string('slot_name'),
      prompt: fields.optionalString('prompt'),
      slots: fields.has('slots')
          ? layerTexts(
              fields.require('slots'),
              'pattern.slots',
              'a mapping of a slot of the core to its label',
            )
          : const <String, LayerText>{},
      entries: layerTexts(
        fields.require('entries'),
        'pattern.entries',
        "a mapping of each core entry's id part to its gloss",
      ),
      notes: fields.optionalString('notes'),
    );
  }

  LayerTable layerTable(YamlNode node) {
    final fields = this.fields(node, 'table');
    keyed(node, 'table', 'must be a mapping');
    fields.allowOnly(const {'slot_name', 'slots', 'prompts'});
    final promptsNode = fields.node('prompts');
    return LayerTable(
      slotName: fields.string('slot_name'),
      labels: layerTexts(
        fields.require('slots'),
        'table.slots',
        'a mapping of each slot of the core to its label',
      ),
      prompts: promptsNode == null
          ? const <String, LayerPrompts>{}
          : Map<String, LayerPrompts>.unmodifiable(<String, LayerPrompts>{
              for (final (word, key, value) in keyed(
                promptsNode,
                'table.prompts',
                "a mapping of a row's word to its prompts, by slot",
              ))
                word: LayerPrompts(
                  texts: layerTexts(
                    value,
                    'table.prompts.$word',
                    'a mapping of a slot to its prompt',
                  ),
                  key: key,
                ),
            }),
    );
  }

  Map<String, LayerRule> layerRules(YamlNode node) {
    final rules = <String, LayerRule>{};
    for (final (id, key, value) in keyed(
      node,
      'rules',
      'a mapping of each rule id to its name and explanation',
    )) {
      final where = 'rules.$id';
      final fields = this.fields(value, where);
      fields.allowOnly(const {'name', 'explanation'});
      final explanation = fields.require('explanation');
      rules[id] = LayerRule(
        name: fields.string('name'),
        explanation: text(explanation, '$where.explanation'),
        key: key,
        node: explanation,
      );
    }
    return Map<String, LayerRule>.unmodifiable(rules);
  }

  /// A reading deck's passages. Passage and question ids share one
  /// namespace, and each must be new: a question id keys its review history.
  List<Passage> passages(YamlNode node) {
    final seen = <String, YamlNode>{};
    return List.unmodifiable([
      for (final (i, item) in list(node, 'passages').indexed)
        passage(item, 'passages[$i]', seen),
    ]);
  }

  /// A passage or question id, failing if [seen] has it already.
  String newId(YamlNode node, String path, Map<String, YamlNode> seen) {
    final id = this.id(node, path);
    final first = seen[id];
    if (first != null) {
      fail(node, '$path: duplicate id "$id", ${_firstUsed(first)}');
    }
    seen[id] = node;
    return id;
  }
}
