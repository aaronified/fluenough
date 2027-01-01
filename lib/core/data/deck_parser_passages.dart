part of 'deck_parser.dart';

/// Reading passages, patterns and table entries.
extension _PassageReading on _Reader {
  Passage passage(YamlNode node, String path, Map<String, YamlNode> seen) {
    final fields = this.fields(node, path);
    fields.allowOnly(_passageFields);
    final id = newId(fields.require('id'), '$path.id', seen);
    final title = fields.string('title');
    final sentences = [
      for (final (i, item) in list(
        fields.require('sentences'),
        '$path.sentences',
      ).indexed)
        sentence(item, '$path.sentences[$i]'),
    ];
    // A culture passage's `source` is a mapping; any other is the text.
    final sourceNode = fields.node('source');
    final source = sourceNode is YamlMap
        ? null
        : fields.optionalString('source', allowEmpty: false);
    final kinds = kindCard(fields, path, textSourceOk: true);
    final theme = fields.has('theme')
        ? this.id(fields.require('theme'), '$path.theme')
        : null;
    final questions = [
      for (final (i, item) in list(
        fields.require('questions'),
        '$path.questions',
      ).indexed)
        question(item, '$path.questions[$i]', seen),
    ];
    final glossaryNode = fields.node('glossary');
    final glossary = glossaryNode == null || _value(glossaryNode) == null
        ? const <GlossEntry>[]
        : [
            for (final (i, item) in list(
              glossaryNode,
              '$path.glossary',
              allowEmpty: true,
            ).indexed)
              gloss(item, '$path.glossary[$i]', sentences),
          ];
    return Passage(
      id: id,
      title: title,
      sentences: List.unmodifiable(sentences),
      questions: List.unmodifiable(questions),
      source: source,
      theme: theme,
      glossary: List.unmodifiable(glossary),
      level: kinds.level,
      creators: kinds.creators,
      sourceBlock: kinds.source,
      legacy: kinds.legacy,
    );
  }

  /// One glossary entry. Its word must occur in the passage exactly as
  /// written, and like the passage, nothing in it is trimmed or normalised.
  GlossEntry gloss(
    YamlNode node,
    String path,
    List<PassageSentence> sentences,
  ) {
    final fields = this.fields(node, path);
    fields.allowOnly(_glossFields);
    final wordNode = fields.require('word');
    final word = text(wordNode, '$path.word');
    if (!sentences.any((s) => s.text.contains(word))) {
      fail(
        wordNode,
        '$path.word: "$word" does not occur in the passage, letter for letter',
      );
    }
    final noteNode = fields.node('note');
    return GlossEntry(
      word: word,
      modern: fields.string('modern'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
      meaning: byLanguage(fields.require('meaning'), '$path.meaning'),
      note: noteNode == null || _value(noteNode) == null
          ? const <String, String>{}
          : byLanguage(noteNode, '$path.note'),
    );
  }

  /// One sentence. Its text is kept exactly as written, a quotation that
  /// must stay letter for letter: [text] neither trims nor normalises it.
  PassageSentence sentence(YamlNode node, String path) {
    final fields = this.fields(node, path);
    fields.allowOnly(_sentenceFields);
    return PassageSentence(
      text: fields.string('text'),
      reading: fields.optionalString('reading', allowEmpty: false),
      ipa: fields.optionalString('ipa', allowEmpty: false),
    );
  }

  ReadingQuestion question(
    YamlNode node,
    String path,
    Map<String, YamlNode> seen,
  ) {
    final fields = this.fields(node, path);
    fields.allowOnly(_questionFields);
    final id = newId(fields.require('id'), '$path.id', seen);
    final prompt = byLanguage(fields.require('prompt'), '$path.prompt');
    final optionsNode = fields.node('options');
    final options = optionsNode == null
        ? const <Map<String, String>>[]
        : [
            for (final (i, item) in list(optionsNode, '$path.options').indexed)
              byLanguage(item, '$path.options[$i]'),
          ];
    if (optionsNode != null && (options.length < 2 || options.length > 4)) {
      fail(optionsNode, '$path.options: a question has 2 to 4 options');
    }
    final answerNode = fields.require('answer');
    final answer = _value(answerNode);
    final int index;
    if (options.isEmpty) {
      if (answer is! bool) {
        fail(
          answerNode,
          '$path.answer: a question without options is true or false, so '
          'its answer is true or false, got ${_describe(answerNode)}',
        );
      }
      index = answer ? 0 : 1;
    } else {
      if (answer is! int || answer < 1 || answer > options.length) {
        fail(
          answerNode,
          '$path.answer: the number of the right option, from 1 to '
          '${options.length}, got ${_describe(answerNode)}',
        );
      }
      index = answer - 1;
    }
    return ReadingQuestion(
      id: id,
      prompt: prompt,
      options: List.unmodifiable(options),
      answer: index,
    );
  }

  /// Text keyed by language code, as a fact's is: `{ en: ..., bn: ... }`.
  /// English is required, so that every learner can be shown it.
  Map<String, String> byLanguage(YamlNode node, String path) {
    final map = fields(node, path).map;
    final texts = <String, String>{};
    for (final entry in map.nodes.entries) {
      final key = entry.key as YamlNode;
      final code = _value(key);
      if (code is bool || _isNumber(code)) {
        fail(key, _notText(key, 'the key ${_plainText(key)} in $path'));
      }
      if (code is! String || !_languageCode.hasMatch(code)) {
        fail(key, '$path: ${_describe(key)} is not a language code like "en"');
      }
      texts[code] = text(entry.value, '$path.$code');
    }
    if (!texts.containsKey('en')) {
      fail(node, '$path: missing "en"; English is required');
    }
    return Map.unmodifiable(texts);
  }

  GrammarPattern pattern(YamlNode node) {
    final fields = this.fields(node, 'pattern');
    fields.allowOnly(_patternFields);
    final name = fields.string('name');
    final slotName = fields.string('slot_name');
    final prompt = fields.optionalString('prompt');
    final notes = fields.optionalString('notes');
    final slots = this.slots(fields.require('slots'));

    final lemmas = <String, YamlNode>{};
    final keys = <String, YamlNode>{};
    final entries = [
      for (final (i, item) in list(
        fields.require('entries'),
        'pattern.entries',
      ).indexed)
        entry(item, 'pattern.entries[$i]', slots, lemmas, keys),
    ];

    return GrammarPattern(
      name: name,
      slotName: slotName,
      slots: slots,
      prompt: prompt ?? kPatternPrompt,
      entries: List.unmodifiable(entries),
      notes: notes,
    );
  }

  /// The slot labels, in order. An expanded card's id includes its slot's
  /// index, so the order is kept exactly as written.
  List<String> slots(YamlNode node) {
    final slots = <String>[];
    for (final (i, item) in list(node, 'pattern.slots').indexed) {
      final slot = text(item, 'pattern.slots[$i]');
      if (slots.contains(slot)) {
        fail(item, 'pattern.slots[$i]: duplicate slot "$slot"');
      }
      slots.add(slot);
    }
    return List.unmodifiable(slots);
  }

  /// One pattern row. [lemmas] and [keys] map each lemma and id part so far
  /// to where it was declared: the id part, the row's `key` or else its
  /// lemma, is in every expanded card id in its row.
  ///
  /// A [core] pattern's entry has no gloss: each layer gives it, keyed by
  /// the entry's id part, and until then it is empty.
  PatternEntry entry(
    YamlNode node,
    String path,
    List<String> slots,
    Map<String, YamlNode> lemmas,
    Map<String, YamlNode> keys, {
    bool core = false,
  }) {
    final fields = this.fields(node, path);
    fields.allowOnly(_entryFields);

    final lemmaNode = fields.require('lemma');
    final lemma = text(lemmaNode, '$path.lemma');
    final first = lemmas[lemma];
    if (first != null) {
      fail(
        lemmaNode,
        '$path.lemma: duplicate lemma "$lemma", ${_firstUsed(first)}',
      );
    }
    lemmas[lemma] = lemmaNode;

    // A card id is ASCII (AGENTS.md rule 1), so a lemma that cannot go into
    // one, like जाना, names its row with a key instead.
    final keyNode = fields.node('key');
    final String? key;
    final YamlNode idNode;
    if (keyNode != null) {
      key = id(keyNode, '$path.key');
      idNode = keyNode;
    } else {
      if (!_idPattern.hasMatch(lemma)) {
        fail(
          lemmaNode,
          '$path: the lemma "$lemma" cannot go into a card id; give the '
          'entry a key of lowercase letters and digits, like "jaanaa"',
        );
      }
      key = null;
      idNode = lemmaNode;
    }
    final idPart = key ?? lemma;
    final clash = keys[idPart];
    if (clash != null) {
      fail(
        idNode,
        '$path: "$idPart" already names a row, ${_firstUsed(clash)}',
      );
    }
    keys[idPart] = idNode;
    if (core && fields.has('gloss')) {
      fail(
        fields.keyNode('gloss'),
        "$path: a core entry's gloss is in each layer, under "
        'pattern.entries.$idPart',
      );
    }

    final (:forms, :alternatives) = this.forms(
      fields.require('forms'),
      '$path.forms',
      slots,
    );
    return PatternEntry(
      lemma: lemma,
      key: key,
      gloss: core ? '' : fields.string('gloss'),
      forms: forms,
      alternatives: alternatives,
      reading: fields.has('reading')
          ? text(fields.require('reading'), '$path.reading')
          : null,
      readings: fields.has('readings')
          ? readings(fields.require('readings'), '$path.readings', forms)
          : const <String, List<String>>{},
      ipa: fields.has('ipa') ? text(fields.require('ipa'), '$path.ipa') : null,
      ipas: fields.has('ipas')
          ? ipas(fields.require('ipas'), '$path.ipas', forms)
          : const <String, String>{},
    );
  }

  /// Each form romanised (#47): a reading or a list of them for every slot
  /// with a form, and none for a slot without: left out, or null.
  Map<String, List<String>> readings(
    YamlNode node,
    String path,
    Map<String, String?> forms,
  ) {
    final map = fields(node, path).map;
    final found = <String, List<String>>{};
    for (final entry in map.nodes.entries) {
      final key = entry.key as YamlNode;
      final slot = _value(key);
      if (slot is! String || !forms.containsKey(slot)) {
        fail(key, '$path: ${_describe(key)} is not a slot');
      }
      final value = entry.value;
      if (forms[slot] == null) {
        // A null reading under a null form is a reading left out, as the
        // validator reads it (DECK-FORMAT.md, Rules decks).
        if (value is YamlScalar && _value(value) == null) continue;
        fail(key, '$path: "$slot" has no form, so it has no reading');
      }
      found[slot] = value is YamlList
          ? List.unmodifiable(<String>[
              for (final (i, item) in list(value, '$path.$slot').indexed)
                text(item, '$path.$slot[$i]'),
            ])
          : List.unmodifiable(<String>[text(value, '$path.$slot')]);
    }
    final missing = [
      for (final MapEntry(key: slot, value: form) in forms.entries)
        if (form != null && !found.containsKey(slot)) '"$slot"',
    ];
    if (missing.isNotEmpty) {
      fail(node, '$path: no reading for ${missing.join(', ')}');
    }
    return Map.unmodifiable(found);
  }

  /// The form shown in each slot, in the IPA (ADR-0025): one for every slot
  /// with a form, and none for a slot without: left out, or null.
  Map<String, String> ipas(
    YamlNode node,
    String path,
    Map<String, String?> forms,
  ) {
    final map = fields(node, path).map;
    final found = <String, String>{};
    for (final entry in map.nodes.entries) {
      final key = entry.key as YamlNode;
      final slot = _value(key);
      if (slot is! String || !forms.containsKey(slot)) {
        fail(key, '$path: ${_describe(key)} is not a slot');
      }
      if (forms[slot] == null) {
        // As a null reading under a null form: left out.
        if (entry.value is YamlScalar && _value(entry.value) == null) continue;
        fail(key, '$path: "$slot" has no form, so it has no IPA');
      }
      found[slot] = text(entry.value, '$path.$slot');
    }
    final missing = [
      for (final MapEntry(key: slot, value: form) in forms.entries)
        if (form != null && !found.containsKey(slot)) '"$slot"',
    ];
    if (missing.isNotEmpty) {
      fail(node, '$path: no IPA for ${missing.join(', ')}');
    }
    return Map.unmodifiable(found);
  }

  /// One form per slot, in slot order, and the other forms accepted for a
  /// slot whose cell lists several (#144). A null form is a cell with no
  /// valid form, and is kept so that the expander can skip it.
  ({Map<String, String?> forms, Map<String, List<String>> alternatives}) forms(
    YamlNode node,
    String path,
    List<String> slots,
  ) {
    final map = fields(node, path).map;
    final found = <String, String?>{};
    final alternatives = <String, List<String>>{};
    for (final entry in map.nodes.entries) {
      final key = entry.key as YamlNode;
      final slot = _value(key);
      if (slot is bool || _isNumber(slot)) {
        fail(key, _notText(key, 'the key ${_plainText(key)} in $path'));
      }
      if (slot is! String || !slots.contains(slot)) {
        fail(
          key,
          '$path: ${_describe(key)} is not a slot; the slots are '
          '${slots.join(', ')}',
        );
      }
      final value = entry.value;
      if (value is YamlList) {
        final listed = [
          for (final (i, item) in list(value, '$path.$slot').indexed)
            text(item, '$path.$slot[$i]'),
        ];
        if (listed.toSet().length != listed.length) {
          fail(value, '$path.$slot lists a form twice');
        }
        found[slot] = listed.first;
        if (listed.length > 1) {
          alternatives[slot] = List.unmodifiable(listed.skip(1));
        }
      } else {
        found[slot] = _value(value) == null ? null : text(value, '$path.$slot');
      }
    }

    final missing = [
      for (final slot in slots)
        if (!found.containsKey(slot)) '"$slot"',
    ];
    if (missing.isNotEmpty) {
      fail(
        node,
        '$path: missing ${missing.length == 1 ? 'slot' : 'slots'} '
        '${missing.join(', ')}',
      );
    }
    if (found.values.every((form) => form == null)) {
      fail(node, '$path: every form is null, so there is nothing to drill');
    }
    return (
      forms: Map.unmodifiable({for (final slot in slots) slot: found[slot]}),
      alternatives: Map.unmodifiable(alternatives),
    );
  }
}
