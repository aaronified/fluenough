import 'package:yaml/yaml.dart';

import '../models/author.dart';
import '../models/level.dart';
import '../models/card.dart';
import '../models/card_source.dart';
import '../models/card_set.dart';
import '../models/character.dart';
import '../models/deck.dart';
import '../models/drill_mode.dart';
import '../models/grammar_pattern.dart';
import '../models/proposal.dart';
import '../models/reading.dart';
import '../models/rule.dart';
import '../private/private_ids.dart';
import '../review/facets.dart' show Facet;
import '../review/published_facets.dart';
import 'yaml_tree.dart';

part 'deck_character.dart';
part 'deck_kinds.dart';
part 'deck_layers.dart';
part 'deck_parser_core.dart';
part 'deck_parser_deck.dart';
part 'deck_parser_fields.dart';
part 'deck_parser_layer.dart';
part 'deck_parser_notes.dart';
part 'deck_parser_passages.dart';

/// A deck file that could not be read, and where in it the problem is.
///
/// A deck that fails to parse is skipped and shown as broken. It must never
/// take the app down, so [DeckParser.parse] reports every problem it finds in
/// a deck as this, for the caller to catch.
class DeckParseException implements Exception {
  const DeckParseException(
    this.message, {
    required this.source,
    this.line,
    this.column,
  });

  /// What is wrong, without the position.
  final String message;

  /// The file name or label that was passed to [DeckParser.parse].
  final String source;

  /// 1-based line of the offending key or value, or null if unknown.
  final int? line;

  /// 1-based column of the offending key or value, or null if unknown.
  final int? column;

  /// `es-en-core-100.yaml:12:5: <message>`, the way a compiler reports it.
  @override
  String toString() {
    final at = line == null
        ? source
        : '$source:$line${column == null ? '' : ':$column'}';
    return '$at: $message';
  }
}

/// Reads a deck file into a [Deck]. The format is `docs/DECK-FORMAT.md`.
///
/// `tools/validate_decks.py` is the reference for what a valid deck is, and CI
/// runs it on every deck in the repository. This checks less than it does:
/// the structure, and the rules that protect card ids. It must never reject a
/// deck the validator accepts, or that deck would pass CI and then fail on a
/// device, so every rule here is one the validator enforces too. It is still
/// strict enough to fail clearly on a deck a user imports, which CI never saw.
///
/// The exception is YAML that PyYAML loads and package:yaml does not, which no
/// rule here decides: a tag package:yaml does not build, or builds more
/// strictly, like `!!timestamp`, `!!float 1` or `!!bool yes`; and oddities
/// such as a `"\uD800"` escape or a U+2028 line break. A deck using one
/// passes CI and fails here. Plain scalars are not among them: both read them
/// as YAML 1.2's core schema does ([_value]).
///
/// Parsing stops at the first problem.
abstract final class DeckParser {
  /// Parses [yaml] into a [Deck], or throws a [DeckParseException].
  ///
  /// [source] names the deck in error messages, and is usually its file name.
  /// It is not compared with the deck id.
  ///
  /// A grammar deck comes back with [Deck.pattern] set and no cards. Expanding
  /// the pattern into cards is a separate step.
  static Deck parse(String yaml, {required String source}) =>
      _Reader(source).deck(_load(yaml, source));

  /// Parses [yaml], a core file (`part: "core"`, DECK-FORMAT.md, Core and layer
  /// files), into a [DeckCore], or throws a [DeckParseException]. A core is not
  /// a deck: it is merged with each of its layers by [mergeLayer].
  static DeckCore parseCore(String yaml, {required String source}) =>
      _Reader(source).core(_load(yaml, source));

  /// Parses [yaml], a layer (`kind: "layer"`, DECK-FORMAT.md, Core and layer
  /// files), into a [DeckLayer], or throws a [DeckParseException]. What it says
  /// about its core's cards is checked when the two are merged, by
  /// [mergeLayer].
  static DeckLayer parseLayer(String yaml, {required String source}) =>
      _Reader(source).layer(_load(yaml, source));

  static YamlNode _load(String yaml, String source) {
    final YamlNode root;
    try {
      // PyYAML, and so CI, skips a byte order mark. package:yaml does not.
      root = loadYamlTree(yaml.startsWith('\uFEFF') ? yaml.substring(1) : yaml);
    } on YamlException catch (e) {
      final start = e.span?.start;
      throw DeckParseException(
        'not valid YAML: ${e.message}',
        source: source,
        line: start == null ? null : start.line + 1,
        column: start == null ? null : start.column + 1,
      );
    } catch (e) {
      // package:yaml fails in other ways too, with no position: a RangeError
      // on `!!float 1`, an ArgumentError on a tag like `!<%ZZ>`, and a
      // StackOverflowError on nesting thousands of levels deep.
      throw DeckParseException('could not be read as YAML: $e', source: source);
    }
    return root;
  }
}

/// Walks one deck, knowing its [source] so that any failure can name it.
class _Reader {
  _Reader(this.source);

  final String source;

  /// The code of the language the file teaches, once it is known: what its
  /// rule ids start with. A layer, which has no language block, takes it
  /// from its id.
  String lang = '';

  /// What in the deck's kind fields could not be read and was left out
  /// (deck_kinds.dart); the deck still loads, and the app logs them.
  final List<String> kindProblems = <String>[];

  Never fail(YamlNode node, String message) {
    final start = node.span.start;
    throw DeckParseException(
      message,
      source: source,
      line: start.line + 1,
      column: start.column + 1,
    );
  }

  /// The top-level fields of a deck, a core or a layer, its schema checked.
  _Fields top(YamlNode root) {
    if (root is! YamlMap) {
      fail(
        root,
        _value(root) == null
            ? 'the deck is empty'
            : 'a deck must be a mapping of fields, starting with "schema: 1"',
      );
    }
    final fields = _Fields(this, root, '');
    final schemaNode = fields.require('schema');
    final schema = _value(schemaNode);
    if (!_isNumber(schema) || schema != 1) {
      fail(schemaNode, 'schema must be 1, got ${_describe(schemaNode)}');
    }
    return fields;
  }

  /// [node] as text, failing on anything else, and on blank text unless
  /// [allowEmpty].
  String text(YamlNode node, String name, {bool allowEmpty = false}) {
    final value = _value(node);
    if (value is! String) fail(node, _notText(node, name));
    if (!allowEmpty && _blank.hasMatch(value)) {
      fail(node, '$name must not be empty');
    }
    return value;
  }

  /// A deck or card id. Card ids key every learner's review history, so a
  /// malformed one is refused rather than tidied.
  String id(YamlNode node, String name) {
    final id = text(node, name);
    if (!_idPattern.hasMatch(id)) {
      fail(
        node,
        '$name must be lowercase letters and digits joined by single hyphens, '
        'like "es-en-core-0001"; got "$id"',
      );
    }
    return id;
  }

  /// The cards a deck writes, and the ones it lists by ref, each ref with
  /// its place in the list.
  ({List<Card> cards, List<CardRef> refs}) cards(YamlNode node, String deckId) {
    final seen = <String, YamlNode>{};
    final cards = <Card>[];
    final refs = <CardRef>[];
    for (final (i, item) in list(node, 'cards').indexed) {
      if (item is YamlMap && item.nodes.containsKey('ref')) {
        refs.add(ref(item, 'cards[$i]', i, seen));
      } else {
        cards.add(card(item, 'cards[$i]', deckId, seen));
      }
    }
    return (cards: List.unmodifiable(cards), refs: List.unmodifiable(refs));
  }
}

/// One mapping in the deck, named by its [path] in messages.
class _Fields {
  _Fields(this.reader, this.map, this.path);

  final _Reader reader;
  final YamlMap map;

  /// Where [map] is, like `cards[3]`. Empty for the top level of the deck.
  final String path;

  String _name(String key) => path.isEmpty ? key : '$path.$key';

  String get _prefix => path.isEmpty ? '' : '$path: ';

  bool has(String key) => map.nodes.containsKey(key);

  YamlNode? node(String key) => map.nodes[key];

  YamlNode keyNode(String key) =>
      map.nodes.keys.cast<YamlNode>().firstWhere((k) => k.value == key);

  /// Fails on the first key that is not one of [allowed].
  void allowOnly(Set<String> allowed) {
    for (final key in map.nodes.keys.cast<YamlNode>()) {
      final name = _value(key);
      if (name is! String || !allowed.contains(name)) {
        reader.fail(key, '${_prefix}unknown field ${_describe(key)}');
      }
    }
  }

  /// The value of [key], failing at this mapping if there is no such key.
  YamlNode require(String key) =>
      map.nodes[key] ??
      reader.fail(map, '${_prefix}missing required field "$key"');

  /// A required, non-blank text field.
  String string(String key) => reader.text(require(key), _name(key));

  /// An optional text field, null when absent or empty in the YAML.
  String? optionalString(String key, {bool allowEmpty = true}) {
    final node = map.nodes[key];
    if (node == null || _value(node) == null) return null;
    return reader.text(node, _name(key), allowEmpty: allowEmpty);
  }

  /// An optional list of non-blank text, empty when absent.
  List<String> strings(String key) {
    final node = map.nodes[key];
    if (node == null) return const <String>[];
    final name = _name(key);
    return List.unmodifiable([
      for (final (i, item) in reader.list(node, name, allowEmpty: true).indexed)
        reader.text(item, '$name[$i]'),
    ]);
  }

  bool? optionalBool(String key) {
    final node = map.nodes[key];
    if (node == null) return null;
    final value = _value(node);
    if (value is bool) return value;
    reader.fail(
      node,
      '${_name(key)} must be true or false, got ${_describe(node)}',
    );
  }
}

/// A note as read, before it becomes a [CardNote] or a [CoreNote]: [text] is
/// null in a core.
typedef _NoteItem = ({
  String id,
  NoteKind kind,
  String? text,
  String? ref,
  String? source,
  List<NoteWord> words,
  List<String> regions,
});

const _pictureAskRule = 'true, unquoted, or left out';
const _phrasebookRule = 'true, unquoted, or left out';
const _wiktionaryRule = 'true, or left out where Wiktionary has no entry';

/// [text] with each placeholder replaced by the word it counts to, shown
/// with its reading (DECK-FORMAT.md, Notes). One past [words] stays as written;
/// the reader refuses it first.
/// Whether [node], an item of a deck's cards, is a set card.
bool _isSet(YamlNode node) =>
    node is YamlMap &&
    node.nodes['kind'] is YamlScalar &&
    _value(node.nodes['kind']!) == 'set';

String _filled(String text, List<NoteWord> words) =>
    text.replaceAllMapped(_placeholder, (m) {
      final n = int.tryParse(m[1]!);
      return n != null && n <= words.length ? words[n - 1].shown : m[0]!;
    });

/// A rule id of the language [lang]: `te-rule-lo`, or `fnpd-te-rule-lo` in a
/// private package (#1017).
RegExp _ruleId(String lang) =>
    RegExp('^(?:fnpd-)?${RegExp.escape(lang)}-rule-[a-z0-9]+(?:-[a-z0-9]+)*\$');

/// A core id of the language [lang]: `te-home`, or `fnpd-te-home` in a
/// private package (#1017).
RegExp _coreId(String lang) =>
    RegExp('^(?:fnpd-)?${RegExp.escape(lang)}-[a-z0-9]+(?:-[a-z0-9]+)*\$');

/// How Python, and so the validator, writes [key]'s value: `True`, `1`.
String _pythonRepr(YamlNode key) => switch (_value(key)) {
  true => 'True',
  false => 'False',
  null => 'None',
  final int value => '$value',
  final BigInt value => '$value',
  final double value when value.isNaN => 'nan',
  final double value when value.isInfinite => value > 0 ? 'inf' : '-inf',
  final double value => '$value',
  _ => _plainText(key),
};

/// The name Python gives [value]'s type, as the validator says it.
String _pythonType(Object? value) => switch (value) {
  bool() => 'bool',
  int() || BigInt() => 'int',
  double() => 'float',
  null => 'NoneType',
  Map() => 'dict',
  List() => 'list',
  _ => value.runtimeType.toString(),
};

/// What [node] holds, typed the way the validator types it.
///
/// `tools/validate_decks.py` reads plain scalars as YAML 1.2's core schema
/// does (its `DeckResolver`; DECK-FORMAT.md, YAML values): only `true` and
/// `false` in three spellings are booleans, so a bare `no`, `yes`, `on` or
/// `off` is text; digits are a decimal integer (`060` is 60), `0o` and `0x`
/// octal and hexadecimal; `1_000`, `1:30` and `0b101` are text. package:yaml
/// reads nearly the same, but builds a few scalars by Dart's rules rather than
/// the schema's, so an unquoted scalar is retyped here by the validator's
/// patterns, character for character, and the two can never disagree.
///
/// A tag types a scalar in both parsers, as in `!!str 007`. The bare `!` is
/// the exception: after it PyYAML types even a quoted scalar by its look,
/// with the same patterns.
Object? _value(YamlNode node) {
  final value = node.value;
  if (node is! YamlScalar) return value;
  final tag = _tag(node);
  if (tag == null ? node.style != ScalarStyle.PLAIN : tag != '!') return value;

  final text = _plainText(node);
  if (_coreNull.hasMatch(text)) return null;
  if (_coreTrue.hasMatch(text)) return true;
  if (_coreFalse.hasMatch(text)) return false;
  if (_coreInt.hasMatch(text)) return _coreInteger(text);
  if (_coreFloat.hasMatch(text)) return _coreDouble(text);
  return text;
}

/// [text], which the validator reads as an integer, as the same integer:
/// decimal even with leading zeros, `0o` octal, `0x` hexadecimal. One too
/// long for an `int` is a [BigInt], as Python's int has no limit.
Object _coreInteger(String text) {
  final (digits, radix) = text.startsWith('0o')
      ? (text.substring(2), 8)
      : text.startsWith('0x')
      ? (text.substring(2), 16)
      : (text.startsWith('+') ? text.substring(1) : text, 10);
  return int.tryParse(digits, radix: radix) ??
      BigInt.parse(digits, radix: radix);
}

/// Whether [value] is a number: a Dart [num], or a [BigInt] for an integer
/// too long for an `int`.
bool _isNumber(Object? value) => value is num || value is BigInt;

/// [text], which the validator reads as a float, as the same double.
double _coreDouble(String text) {
  final lower = text.toLowerCase();
  final sign = lower.startsWith('-') ? -1.0 : 1.0;
  final unsigned = lower.startsWith('-') || lower.startsWith('+')
      ? lower.substring(1)
      : lower;
  if (unsigned == '.inf') return sign * double.infinity;
  if (unsigned == '.nan') return double.nan;
  return sign * double.parse(unsigned);
}

/// A scalar's text as written, without its anchor, tag or quotes.
String _plainText(YamlNode node) {
  final value = node.value;
  if (value is String) return value;
  // Only a tag makes a quoted scalar anything but text: `!!int "5"`.
  final written = node.span.text.replaceFirst(_properties, '').trim();
  return node is YamlScalar && node.style.isQuoted
      ? written.substring(1, written.length - 1)
      : written;
}

/// The tag [node] was written with, like `!!str`, or null if it has none.
String? _tag(YamlNode node) => _tagged.firstMatch(node.span.text)?[1];

/// How [node] reads in a message: `"text"`, `007`, `a list`.
String _describe(YamlNode node) {
  if (node is YamlMap) return 'a mapping';
  if (node is YamlList) return 'a list';
  final value = _value(node);
  if (value == null) return 'nothing';
  if (value is String) return '"$value"';
  return _plainText(node);
}

/// Why [node] is not the text that [name] should be. When YAML typed the
/// value as a boolean or a number, says why and how to fix it: an unquoted
/// value is typed by how it looks, and a tagged one by its tag.
String _notText(YamlNode node, String name) {
  final value = _value(node);
  if (value is! bool && !_isNumber(value)) {
    return value == null
        ? '$name has no value'
        : '$name must be text, not ${_describe(node)}';
  }
  final text = _plainText(node);
  final why = switch (_tag(node)) {
    // Quoting alone is not enough, because a tag types a quoted value too.
    final tag? => 'it is tagged $tag. Remove the tag and quote it',
    null when value is bool =>
      'YAML reads a bare true or false as a boolean. Quote it',
    null => 'YAML reads a bare $text as a number. Quote it',
  };
  final read = value is bool ? 'the boolean $value' : 'a number';
  return '$name was read as $read, not as text: $why: "$text"';
}

String _wrongType(YamlNode node, String name, String expected) =>
    _value(node) == null
    ? '$name has no value'
    : '$name must be $expected, not ${_describe(node)}';

String _firstUsed(YamlNode node) =>
    'first used on line ${node.span.start.line + 1}';

/// Blank as Python's `str.strip()` sees it, which is what the validator tests.
/// Dart's `trim()` differs: it also strips U+FEFF, and not U+001C to U+001F.
final _blank = RegExp(
  r'^[\t-\r\x1C-\x20\x85\xA0\u1680\u2000-\u200A'
  r'\u2028\u2029\u202F\u205F\u3000]*$',
);

/// The anchor and tag in front of a node, in either order.
final _properties = RegExp(r'^(?:[&!]\S*(?:\s+|$))*');

/// A node that starts with a tag, or with an anchor and then a tag. The tag
/// is the first group.
final _tagged = RegExp(r'^(?:&\S+\s+)?(!\S*)');

// The validator's resolvers for plain scalars, `DeckResolver` in
// tools/validate_decks.py: YAML 1.2's core schema.
final _coreNull = RegExp(r'^(?:null|Null|NULL|~|)$');
final _coreTrue = RegExp(r'^(?:true|True|TRUE)$');
final _coreFalse = RegExp(r'^(?:false|False|FALSE)$');
final _coreInt = RegExp(r'^(?:[-+]?[0-9]+|0o[0-7]+|0x[0-9a-fA-F]+)$');
final _coreFloat = RegExp(
  r'^(?:[-+]?(?:\.[0-9]+|[0-9]+(?:\.[0-9]*)?)(?:[eE][-+]?[0-9]+)?'
  r'|[-+]?\.(?:inf|Inf|INF)|\.(?:nan|NaN|NAN))$',
);

/// The proposals on the cards of [cards], a deck's `cards` list or a
/// layer's `cards` mapping, by card id (ADR-0038). Read leniently: a
/// proposal is not deck content, and one that cannot be read is left out
/// rather than failing the deck for learners. The validator checks them.
Map<String, List<Proposal>> proposalsIn(YamlNode cards) {
  final out = <String, List<Proposal>>{};
  void read(String? card, Object? entry) {
    if (card == null || entry is! YamlMap) return;
    final items = entry.nodes['proposed'];
    if (items is! YamlList) return;
    for (final item in items.nodes) {
      final proposal = _proposal(card, item);
      if (proposal != null) (out[card] ??= <Proposal>[]).add(proposal);
    }
  }

  if (cards is YamlList) {
    for (final entry in cards.nodes) {
      if (entry is! YamlMap) continue;
      final id = _value(
        entry.nodes['id'] ?? entry.nodes['ref'] ?? YamlScalar.wrap(null),
      );
      read(id is String ? id : null, entry);
    }
  } else if (cards is YamlMap) {
    for (final MapEntry(:key, :value) in cards.nodes.entries) {
      final id = key is YamlNode ? _value(key) : key;
      read(id is String ? id : null, value);
    }
  }
  return Map<String, List<Proposal>>.unmodifiable(<String, List<Proposal>>{
    for (final MapEntry(:key, :value) in out.entries)
      key: List<Proposal>.unmodifiable(value),
  });
}

/// Who checked each card of [cards], a deck's `cards` list or a layer's
/// `cards` mapping, by card id: each entry's `checked_by` (#449). Read
/// leniently, as proposals are: what is not text is left out, and the
/// validator checks the codes.
Map<String, List<String>> checkedByIn(YamlNode cards) =>
    _stringListsIn(cards, 'checked_by');

/// Which data points of each card of [cards] are settled (#519): each
/// entry's `verified`, read as `checked_by` is.
Map<String, List<String>> verifiedIn(YamlNode cards) =>
    _stringListsIn(cards, 'verified');

/// What reviewers said about each facet of each card of [cards], by card id
/// (ADR-0058, W9): each entry's `facet_checks`, read leniently as
/// `checked_by` is: what is not of the shape is reported and left out, and
/// the validator checks the rest. A deck without the key gives an empty map.
PublishedFacets facetChecksIn(YamlNode cards) {
  final out = <String, Map<Facet, PublishedFacet>>{};
  void read(String? card, Object? entry) {
    if (card == null || entry is! YamlMap) return;
    final node = entry.nodes['facet_checks'];
    if (node == null) return;
    final found = publishedFacetsFrom(node);
    if (found.isNotEmpty) {
      out[card] = Map<Facet, PublishedFacet>.unmodifiable(found);
    }
  }

  if (cards is YamlList) {
    for (final entry in cards.nodes) {
      if (entry is! YamlMap) continue;
      final id = _value(
        entry.nodes['id'] ?? entry.nodes['ref'] ?? YamlScalar.wrap(null),
      );
      read(id is String ? id : null, entry);
    }
  } else if (cards is YamlMap) {
    for (final MapEntry(:key, :value) in cards.nodes.entries) {
      final id = key is YamlNode ? _value(key) : key;
      read(id is String ? id : null, value);
    }
  }
  return Map<String, Map<Facet, PublishedFacet>>.unmodifiable(out);
}

Map<String, List<String>> _stringListsIn(YamlNode cards, String key) {
  final out = <String, List<String>>{};
  void read(String? card, Object? entry) {
    if (card == null || entry is! YamlMap) return;
    final codes = entry.nodes[key];
    if (codes is! YamlList) return;
    final found = <String>[
      for (final code in codes.nodes)
        if (_value(code) case final String text) text,
    ];
    if (found.isNotEmpty) out[card] = List<String>.unmodifiable(found);
  }

  if (cards is YamlList) {
    for (final entry in cards.nodes) {
      if (entry is! YamlMap) continue;
      final id = _value(
        entry.nodes['id'] ?? entry.nodes['ref'] ?? YamlScalar.wrap(null),
      );
      read(id is String ? id : null, entry);
    }
  } else if (cards is YamlMap) {
    for (final MapEntry(:key, :value) in cards.nodes.entries) {
      final id = key is YamlNode ? _value(key) : key;
      read(id is String ? id : null, value);
    }
  }
  return Map<String, List<String>>.unmodifiable(out);
}

Proposal? _proposal(String card, YamlNode item) {
  if (item is! YamlMap) return null;
  String? text(String key) {
    final node = item.nodes[key];
    if (node == null) return null;
    final value = _value(node);
    return value is String ? value : null;
  }

  final id = text('id');
  final field = ProposalField.fromWire(text('field'));
  final now = text('now');
  final proposed = text('text');
  final by = text('by');
  final date = text('date');
  if (id == null ||
      field == null ||
      now == null ||
      proposed == null ||
      by == null ||
      date == null) {
    return null;
  }
  final accepted = item.nodes['accepted'];
  return Proposal(
    id: id,
    card: card,
    field: field,
    now: now,
    text: proposed,
    by: by,
    date: date,
    why: text('why') ?? '',
    accepted: accepted is YamlList
        ? List<String>.unmodifiable(<String>[
            for (final a in accepted.nodes)
              if (_value(a) case final String code) code,
          ])
        : const <String>[],
  );
}
