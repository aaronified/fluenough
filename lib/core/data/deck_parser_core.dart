part of 'deck_parser.dart';

/// Reading a core file.
extension _CoreReading on _Reader {
  // A core file (DECK-FORMAT.md, Core and layer files).

  DeckCore core(YamlNode root) {
    final fields = top(root);
    final partNode = fields.node('part');
    final kindNode = fields.node('kind');
    if (kindNode != null && _value(kindNode) == 'layer') {
      fail(
        partNode ?? kindNode,
        'a layer has no part; only a core is marked part: "core"',
      );
    }
    if (partNode == null || _value(partNode) != 'core') {
      fail(
        partNode ?? fields.map,
        'a core file is marked part: "core"${partNode == null ? '' : ', got ${_describe(partNode)}'}',
      );
    }
    final kind = kindNode == null
        ? DeckKind.vocab
        : switch (_value(kindNode)) {
            'vocab' => DeckKind.vocab,
            'grammar' => DeckKind.grammar,
            'rules' => DeckKind.rules,
            'reading' => fail(
              kindNode,
              'a core is vocab, grammar or rules, got "reading"; a reading '
              'deck stays a single-file deck',
            ),
            _ => fail(
              kindNode,
              'a core is vocab, grammar or rules, got ${_describe(kindNode)}',
            ),
          };
    final language = this.language(
      fields.require('language'),
      'language',
      full: true,
    );
    lang = language.code;
    for (final (key, message) in <(String, String)>[
      (
        'native',
        'a core file has no native: the language it is taught from is in '
            'each layer, in decks/$lang/<native>/',
      ),
      (
        'name',
        "a core file's name is in each layer, in the learner's language",
      ),
      (
        'description',
        "a core file's description is in each layer, in the learner's "
            'language',
      ),
    ]) {
      if (fields.has(key)) fail(fields.keyNode(key), message);
    }
    fields.allowOnly(_coreHeaderFields);

    final idNode = fields.require('id');
    final id = this.id(idNode, 'id');
    if (!_coreId(lang).hasMatch(id)) {
      fail(
        idNode,
        'id must be $lang- and a name, the filename stem, got "$id"',
      );
    }
    final license = fields.string('license');
    final tags = fields.strings('tags');
    final authors = this.authors(fields.node('authors'));
    final coreSource = fields.optionalString('source');

    void refuse(String key, String message) {
      if (fields.has(key)) fail(fields.keyNode(key), message);
    }

    var cards = const <CoreCard>[];
    CorePattern? pattern;
    RuleTable? table;
    var rules = const <CoreRule>[];
    switch (kind) {
      case DeckKind.vocab:
        refuse(
          'pattern',
          'pattern is only for a grammar deck; add "kind: grammar" or remove '
              'it',
        );
        refuse('table', 'only a rules core has table');
        refuse('rules', 'only a rules core has rules');
        cards = coreCards(fields.require('cards'));
      case DeckKind.grammar:
        refuse('cards', 'a grammar deck has a pattern, not cards');
        refuse('table', 'only a rules core has table');
        refuse('rules', 'only a rules core has rules');
        pattern = corePattern(fields.require('pattern'));
      case DeckKind.rules:
        refuse('cards', 'a rules deck has a table and rules, not cards');
        refuse('pattern', 'a rules deck has a table and rules, not a pattern');
        refuse('theme', 'a rules deck has no theme');
        table = ruleTable(fields.require('table'));
        rules = coreRules(fields.require('rules'), table.slots);
      case DeckKind.reading:
        fail(kindNode!, 'a core is vocab, grammar or rules');
    }
    final theme = fields.has('theme')
        ? this.id(fields.require('theme'), 'theme')
        : null;
    final kinds = kindHeader(fields);

    return DeckCore(
      id: id,
      kind: kind,
      language: language,
      license: license,
      authors: authors,
      source: coreSource,
      tags: tags,
      theme: theme,
      cards: cards,
      pattern: pattern,
      table: table,
      rules: rules,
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

  /// A core's cards: each written, with the language side only, or listed
  /// by ref (DECK-FORMAT.md, Core and layer files).
  List<CoreCard> coreCards(YamlNode node) {
    final seen = <String, YamlNode>{};
    return List<CoreCard>.unmodifiable(<CoreCard>[
      for (final (i, item) in list(node, 'cards').indexed)
        if (_isSet(item))
          coreSet(item, 'cards[$i]', seen)
        else if (item is YamlMap && item.nodes.containsKey('ref'))
          coreRef(item, 'cards[$i]', seen)
        else
          coreCard(item, 'cards[$i]', seen),
    ]);
  }

  /// [node]'s card id, failing if [seen] has it already.
  String cardId(YamlNode node, String path, Map<String, YamlNode> seen) {
    final id = this.id(node, path);
    final first = seen[id];
    if (first != null) {
      fail(
        node,
        '$path: card "$id" is already in the deck, ${_firstUsed(first)}',
      );
    }
    seen[id] = node;
    return id;
  }

  CoreWritten coreCard(YamlNode node, String path, Map<String, YamlNode> seen) {
    final fields = this.fields(node, path);
    final id = cardId(fields.require('id'), '$path.id', seen);
    for (final key in const <String>[
      'native',
      'alt_native',
      'not_synonyms',
      'wiktionary',
    ]) {
      if (fields.has(key)) {
        fail(
          fields.keyNode(key),
          '$path: a core card\'s "$key" is in each layer, under cards.$id',
        );
      }
    }
    if (fields.has('pair')) {
      fail(
        fields.keyNode('pair'),
        '$path: pair: in a core file a pair note names the partner, '
        '{ kind: "pair", ref: ... }; Hear takes its sound-alike from there',
      );
    }
    fields.allowOnly(_coreCardFields);
    final ownRoot = isOwnRoot(fields.node('bases'));
    final kinds = kindCard(fields, path);
    return CoreWritten(
      id: id,
      target: fields.string('target'),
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
      pos: fields.optionalString('pos', allowEmpty: false),
      hears: hears(fields, path),
      warning: fields.optionalString('warning', allowEmpty: false),
      notSoundsLike: fields.strings('not_sounds_like'),
      notLooksLike: fields.strings('not_looks_like'),
      gender: fields.optionalString('gender'),
      tags: fields.strings('tags'),
      audio: fields.optionalString('audio'),
      audioCredit: mediaCredit(
        fields.node('audio_credit'),
        '$path.audio_credit',
      ),
      examples: coreExamples(fields.node('examples'), '$path.examples'),
      modes: modes(fields.node('modes'), '$path.modes'),
      picture: fields.optionalString('picture', allowEmpty: false),
      pictureAsk: pictureAsk(fields, path),
      image: fields.optionalString('image', allowEmpty: false),
      imageCredit: mediaCredit(
        fields.node('image_credit'),
        '$path.image_credit',
      ),
      notes: coreNotes(fields.node('notes'), '$path.notes'),
      phrasebook: mark(fields, 'phrasebook', path, _phrasebookRule),
      bases: ownRoot
          ? const <CardBase>[]
          : bases(fields.node('bases'), '$path.bases', core: true),
      rules: ruleIds(fields.node('rules'), '$path.rules'),
      ownRoot: ownRoot,
      register: fields.optionalString('register', allowEmpty: false),
      frequency: frequency(fields.node('frequency'), '$path.frequency'),
      character: character(fields.node('character'), '$path.character'),
      items: <String, List<CardItem>>{
        for (final MapEntry(key: key, value: allowed) in _itemFields.entries)
          if (fields.node(key) case final node?)
            key: coreItems(node, '$path.$key', allowed),
      },
      senses: coreSenses(fields.node('senses'), '$path.senses'),
      level: kinds.level,
      creators: kinds.creators,
      sourceBlock: kinds.source,
      legacy: kinds.legacy,
    );
  }

  /// A core card's items of one field (DECK-FORMAT.md, Card data), their
  /// text being in each layer, by id.
  List<CardItem> coreItems(YamlNode node, String path, Set<String> allowed) {
    final ids = <String>{};
    return List<CardItem>.unmodifiable(<CardItem>[
      for (final (i, item) in list(node, path).indexed)
        coreItem(item, '$path[$i]', allowed, ids),
    ]);
  }

  CardItem coreItem(
    YamlNode node,
    String path,
    Set<String> allowed,
    Set<String> ids,
  ) {
    final fields = this.fields(node, path);
    fields.allowOnly(allowed);
    final idNode = fields.require('id');
    final id = text(idNode, '$path.id');
    if (!ids.add(id)) fail(idNode, '$path.id "$id" is used twice');
    if (fields.has('ref') == fields.has('word')) {
      fail(node, '$path gives word or ref, one of them');
    }
    return CardItem(
      id: id,
      ref: fields.has('ref')
          ? this.id(fields.require('ref'), '$path.ref')
          : null,
      word: fields.optionalString('word', allowEmpty: false),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      kind: fields.optionalString('kind', allowEmpty: false),
      source: fields.optionalString('source', allowEmpty: false),
    );
  }

  /// A core card's senses (#517), their meanings being in each layer, by id.
  List<CoreSense> coreSenses(YamlNode? node, String path) {
    if (node == null) return const <CoreSense>[];
    final senses = <CoreSense>[];
    final ids = <String>{};
    for (final (i, item) in list(node, path).indexed) {
      final where = '$path[$i]';
      final fields = this.fields(item, where);
      fields.allowOnly(_senseFields);
      final idNode = fields.require('id');
      final id = text(idNode, '$where.id');
      if (!ids.add(id)) fail(idNode, '$where.id "$id" is used twice');
      senses.add(
        CoreSense(
          id: id,
          pos: fields.optionalString('pos', allowEmpty: false),
          source: fields.optionalString('source', allowEmpty: false),
          examples: coreExamples(fields.node('examples'), '$where.examples'),
        ),
      );
    }
    return List<CoreSense>.unmodifiable(senses);
  }

  /// A set card (DECK-FORMAT.md, Set cards): its id and its members, by
  /// ref, or a rule and one fixed value of its table ("Rule + axis",
  /// owner, 2026-10-16). Its name and explanation are in each layer.
  CoreSet coreSet(YamlNode node, String path, Map<String, YamlNode> seen) {
    final fields = this.fields(node, path);
    final id = cardId(fields.require('id'), '$path.id', seen);
    for (final key in fields.map.nodes.keys.cast<YamlNode>()) {
      if (!const {'id', 'kind', 'members', 'shown'}.contains(_value(key))) {
        fail(
          key,
          '$path: a set card has only id, kind, members and shown, its name '
          'and explanation in each layer; got ${_describe(key)}',
        );
      }
    }
    final membersNode = fields.require('members');
    final where = '$path.members';
    final shownNode = fields.map.nodes['shown'];
    if (membersNode is YamlMap) {
      final ruleNode =
          membersNode.nodes['rule'] ??
          fail(membersNode, '$where: missing required field "rule"');
      final rule = text(ruleNode, '$where.rule');
      final axes = <(String, YamlNode, YamlNode)>[
        for (final entry in keyed(membersNode, where, 'must be a mapping'))
          if (entry.$1 != 'rule') entry,
      ];
      if (axes.length != 1) {
        fail(
          membersNode,
          "$where: a rule's set fixes one value of its table beside rule, as "
          '{ rule: ..., verb: "..." }',
        );
      }
      final (axis, _, valueNode) = axes.single;
      final fixed = SetRule(
        rule: rule,
        axis: axis,
        value: text(valueNode, '$where.$axis'),
      );
      if (fixed.fixesRow) {
        if (shownNode != null) {
          fail(
            shownNode,
            '$path.shown: only a set of one slot across the words names the '
            'rows its card shows; this set shows every form of its row',
          );
        }
        return CoreSet(id: id, rule: fixed);
      }
      // One slot across the words: its card shows a few rows the deck
      // chooses (owner, 2026-10-16, #515: "A few curated verbs should be
      // good enough"), its Full list every row.
      return CoreSet(
        id: id,
        rule: fixed,
        shown: refList(
          shownNode ??
              fail(
                fields.map,
                '$path: missing required field "shown": the rows its card '
                'shows, as [{ ref: "..." }, ...]',
              ),
          '$path.shown',
          what: 'row',
        ),
      );
    }
    if (shownNode != null) {
      fail(
        shownNode,
        '$path.shown: only a set of one slot across the words names the rows '
        'its card shows; a set by refs shows its members',
      );
    }
    return CoreSet(
      id: id,
      members: refList(membersNode, where, what: 'member', self: id),
    );
  }

  /// A set card's list of `{ ref }`, its members or the rows it shows: at
  /// least two, each once, none [self].
  List<String> refList(
    YamlNode node,
    String where, {
    required String what,
    String? self,
  }) {
    final refs = <String>[];
    for (final (i, item) in list(node, where).indexed) {
      final member = fields(item, '$where[$i]');
      member.allowOnly(const {'ref'});
      final ref = id(member.require('ref'), '$where[$i].ref');
      if (ref == self || refs.contains(ref)) {
        fail(item, '$where[$i]: $ref is a $what already, or the set itself');
      }
      refs.add(ref);
    }
    if (refs.length < 2) {
      fail(node, '$where: a set has at least 2 ${what}s');
    }
    return List<String>.unmodifiable(refs);
  }

  CoreRef coreRef(YamlNode node, String path, Map<String, YamlNode> seen) {
    final fields = this.fields(node, path);
    final id = cardId(fields.require('ref'), '$path.ref', seen);
    for (final key in const <String>[
      'native',
      'alt_native',
      'not_synonyms',
      'wiktionary',
    ]) {
      if (fields.has(key)) {
        fail(
          fields.keyNode(key),
          '$path: a core card\'s "$key" is in each layer, under cards.$id',
        );
      }
    }
    fields.allowOnly(_coreRefFields);
    return CoreRef(
      id: id,
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      tags: fields.has('tags') ? fields.strings('tags') : null,
      modes: fields.has('modes')
          ? modes(fields.node('modes'), '$path.modes')
          : null,
      examples: fields.has('examples')
          ? coreExamples(fields.node('examples'), '$path.examples')
          : null,
      notes: fields.has('notes')
          ? coreNotes(fields.node('notes'), '$path.notes')
          : null,
    );
  }

  /// A core card's examples, without their translations, which each layer
  /// gives keyed by the example's target: so no two targets are the same.
  List<CoreExample> coreExamples(YamlNode? node, String path) {
    if (node == null || _value(node) == null) return const <CoreExample>[];
    final targets = <String, int>{};
    final examples = <CoreExample>[];
    for (final (j, item) in list(node, path, allowEmpty: true).indexed) {
      final where = '$path[$j]';
      final fields = this.fields(item, where);
      if (fields.has('native')) {
        fail(
          fields.keyNode('native'),
          "$where: a core example's translation is in each layer, keyed by "
          'its target',
        );
      }
      fields.allowOnly(_coreExampleFields);
      final targetNode = fields.require('target');
      final target = text(targetNode, '$where.target');
      if (targets[target] case final k?) {
        fail(
          targetNode,
          '$where has the same target as $path[$k]; a layer names an example '
          'by its target',
        );
      }
      targets[target] = j;
      examples.add(
        CoreExample(
          target: target,
          targetScripts: targetScripts(
            fields.node('target_scripts'),
            '$where.target_scripts',
            target,
          ),
          reading: fields.optionalString('reading', allowEmpty: false),
          ipa: fields.optionalString('ipa', allowEmpty: false),
          bases: bases(fields.node('bases'), '$where.bases', core: true),
          source: fields.optionalString('source', allowEmpty: false),
          language: exampleLanguage(fields, where),
          sounds: exampleSounds(fields, where),
          words: words(fields, where),
        ),
      );
    }
    return List<CoreExample>.unmodifiable(examples);
  }

  /// A grammar core's pattern: its slots and its entries' forms, without
  /// the names, prompt, notes and glosses, which each layer gives.
  CorePattern corePattern(YamlNode node) {
    final fields = this.fields(node, 'pattern');
    for (final key in const <String>['name', 'slot_name', 'prompt', 'notes']) {
      if (fields.has(key)) {
        fail(
          fields.keyNode(key),
          'pattern: a core pattern\'s "$key" is in each layer, under pattern',
        );
      }
    }
    fields.allowOnly(const {'slots', 'entries'});
    final slots = this.slots(fields.require('slots'));
    final lemmas = <String, YamlNode>{};
    final keys = <String, YamlNode>{};
    return CorePattern(
      slots: slots,
      entries: List<PatternEntry>.unmodifiable(<PatternEntry>[
        for (final (i, item) in list(
          fields.require('entries'),
          'pattern.entries',
        ).indexed)
          entry(item, 'pattern.entries[$i]', slots, lemmas, keys, core: true),
      ]),
    );
  }

  /// A rules core's table (DECK-FORMAT.md, Rules decks): which words are its
  /// rows, its slots, and each row's forms. Its labels are each layer's.
  RuleTable ruleTable(YamlNode node) {
    final fields = this.fields(node, 'table');
    keyed(node, 'table', 'must be a mapping');
    fields.allowOnly(_tableFields);
    final appliesTo = this.appliesTo(fields.require('applies_to'));
    final slots = slotKeys(fields.require('slots'));
    final words = <String, YamlNode>{};
    final parts = <String, YamlNode>{};
    return RuleTable(
      appliesTo: appliesTo,
      slots: slots,
      slotName: '',
      labels: const <String, String>{},
      rows: List<RuleRow>.unmodifiable(<RuleRow>[
        for (final (i, item) in list(
          fields.require('rows'),
          'table.rows',
        ).indexed)
          ruleRow(item, 'table.rows[$i]', slots, words, parts),
      ]),
    );
  }

  AppliesTo appliesTo(YamlNode node) {
    final fields = this.fields(node, 'table.applies_to');
    keyed(node, 'table.applies_to', 'must be a mapping');
    fields.allowOnly(_appliesToFields);
    final posNode = fields.require('pos');
    final pos = fields.strings('pos');
    if (pos.isEmpty) {
      fail(
        posNode,
        'table.applies_to.pos must be a non-empty list of parts of speech',
      );
    }
    final exceptNode = fields.node('except');
    return AppliesTo(
      pos: pos,
      tags: fields.strings('tags'),
      except: Set<String>.unmodifiable(<String>{
        if (exceptNode != null && _value(exceptNode) != null)
          for (final (i, item) in list(
            exceptNode,
            'table.applies_to.except',
            allowEmpty: true,
          ).indexed)
            id(item, 'table.applies_to.except[$i]'),
      }),
    );
  }

  /// A rules table's slot keys, in order: each starts with a letter, so it
  /// is never a number, and is not a YAML 1.1 boolean word.
  List<String> slotKeys(YamlNode node) {
    final slots = <String>[];
    for (final (i, item) in list(node, 'table.slots').indexed) {
      final slot = text(item, 'table.slots[$i]');
      if (!_letterKey.hasMatch(slot) || _yaml11Words.contains(slot)) {
        fail(
          item,
          'table.slots[$i] must start with a letter and match [a-z0-9-]+, and '
          'not be a YAML 1.1 boolean word, got "$slot"',
        );
      }
      if (slots.contains(slot)) {
        fail(item, 'table.slots contains duplicates: "$slot"');
      }
      slots.add(slot);
    }
    return List<String>.unmodifiable(slots);
  }

  RuleRow ruleRow(
    YamlNode node,
    String path,
    List<String> slots,
    Map<String, YamlNode> words,
    Map<String, YamlNode> parts,
  ) {
    final fields = this.fields(node, path);
    keyed(node, path, 'must be a mapping');
    fields.allowOnly(_rowFields);
    final wordNode = fields.require('word');
    final word = id(wordNode, '$path.word');
    final where = 'table.rows[$word]';
    if (words[word] case final first?) {
      fail(wordNode, '$where: $word has a row already, ${_firstUsed(first)}');
    }
    words[word] = wordNode;
    final keyNode = fields.node('key');
    final key = keyNode == null ? null : id(keyNode, '$where.key');
    final part = key ?? word.substring(word.lastIndexOf('-') + 1);
    if (parts[part] != null) {
      fail(
        keyNode ?? wordNode,
        '$where: "$part" already names another row; give one of them a key',
      );
    }
    parts[part] = keyNode ?? wordNode;
    final (:forms, :alternatives) = this.forms(
      fields.require('forms'),
      '$where.forms',
      slots,
    );
    return RuleRow(
      word: word,
      key: key,
      forms: forms,
      alternatives: alternatives,
      readings: fields.has('readings')
          ? readings(fields.require('readings'), '$where.readings', forms)
          : const <String, List<String>>{},
      ipas: fields.has('ipas')
          ? ipas(fields.require('ipas'), '$where.ipas', forms)
          : const <String, String>{},
    );
  }

  /// A rules core's rules: each owns one or more of the table's slots, and
  /// every slot belongs to exactly one rule.
  List<CoreRule> coreRules(YamlNode node, List<String> slots) {
    final owner = <String, String>{};
    final ids = <String, YamlNode>{};
    final rules = <CoreRule>[];
    for (final (i, item) in list(node, 'rules').indexed) {
      final path = 'rules[$i]';
      final fields = this.fields(item, path);
      keyed(item, path, 'must be a mapping');
      fields.allowOnly(_ruleFields);
      final idNode = fields.require('id');
      final id = text(idNode, '$path.id');
      if (!_ruleId(lang).hasMatch(id)) {
        fail(
          idNode,
          '$path: id must be $lang-rule- and a name, such as $lang-rule-past, '
          'got "$id"',
        );
      }
      if (ids[id] case final first?) {
        fail(idNode, 'rule $id: duplicate rule id, ${_firstUsed(first)}');
      }
      ids[id] = idNode;
      final slotsNode = fields.require('slots');
      if (slotsNode is! YamlList || slotsNode.nodes.isEmpty) {
        fail(
          slotsNode,
          "rule $id: slots must be a non-empty list of the table's slots",
        );
      }
      final own = <String>[];
      for (final (k, item) in slotsNode.nodes.indexed) {
        final slot = text(item, 'rule $id: slots[$k]');
        if (!slots.contains(slot)) {
          fail(item, 'rule $id: "$slot" is not a slot of the table');
        }
        if (owner[slot] case final other?) {
          fail(
            item,
            'rule $id: "$slot" is also in rule $other; a slot belongs to one '
            'rule',
          );
        }
        owner[slot] = id;
        own.add(slot);
      }
      rules.add(
        CoreRule(
          id: id,
          slots: List<String>.unmodifiable(own),
          words: noteWords(fields.node('words'), 'rule $id: words'),
        ),
      );
    }
    for (final slot in slots) {
      if (!owner.containsKey(slot)) {
        fail(node, 'table.slots: "$slot" belongs to no rule');
      }
    }
    return List<CoreRule>.unmodifiable(rules);
  }
}
