import 'package:yaml/yaml.dart';

import 'deck_parser.dart';
import 'yaml_tree.dart';

/// The sentence bank and the answers of a course (Plan-Sentence-Building in
/// the wiki, "File format"): deck-owned data, downloaded with the decks. Pure
/// Dart, no Flutter.
///
/// * `decks/sentence-bank-en.yaml` is one English bank: for each sentence a
///   permanent id, the English text, its type tags, the grammar steps it
///   needs and a difficulty.
/// * `decks/<lang>/<lang>-sentence-answers.yaml` is a course's answers, keyed
///   by the bank's ids: the sentence in the language, its reading, the tiles
///   it is built from and every other order of those tiles that is right.
///
/// Both are read tolerantly: an entry that cannot be read costs itself, is
/// named in `problems`, and the rest is used. Only a file that is not of its
/// kind, or is of a newer schema, is refused whole. The learner answers with
/// tiles only (owner, 2026-11-27), so there is no typed answer here.

/// The newest schema of these files this app reads.
const int supportedSentenceBankSchema = 1;

/// The type tags a bank sentence may carry (the plan's list).
const Set<String> sentenceTypeTags = <String>{
  'statement',
  'question',
  'negative',
  'command',
  'present',
  'past',
  'future',
  'continuous',
  'perfect',
  'active',
  'passive',
  'direct',
  'indirect',
  'conditional',
  'relative',
  'comparison',
};

/// Difficulty runs from [minSentenceDifficulty] to [maxSentenceDifficulty].
const int minSentenceDifficulty = 1;
const int maxSentenceDifficulty = 3;

/// Most tiles one answer may have.
const int maxSentenceTiles = 20;

final _bankId = RegExp(r'^sb-\d{4,}$');
final _slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
final _code = RegExp(r'^[a-z]{2,3}$');

/// What is left out when tiles are compared with a sentence: spaces and
/// punctuation.
final _skipped = RegExp(r'[\s\p{P}]', unicode: true);

String _letters(String text) => text.replaceAll(_skipped, '');

/// One sentence of the bank.
class BankSentence {
  const BankSentence({
    required this.id,
    required this.text,
    required this.types,
    required this.steps,
    required this.difficulty,
  });

  /// `sb-0001`: permanent, like a card id.
  final String id;

  /// The English sentence.
  final String text;

  /// Tags from [sentenceTypeTags].
  final List<String> types;

  /// The grammar steps it needs, as ids of the courses' grammar steps.
  final List<String> steps;

  /// [minSentenceDifficulty] to [maxSentenceDifficulty].
  final int difficulty;
}

/// The bank as the app reads it.
class SentenceBank {
  const SentenceBank({
    this.language = 'en',
    this.sentences = const <BankSentence>[],
    this.problems = const <String>[],
  });

  /// The language the sentences are written in.
  final String language;
  final List<BankSentence> sentences;

  /// What could not be read and was left out, one line each, for the log.
  final List<String> problems;

  Set<String> get ids => <String>{for (final s in sentences) s.id};

  BankSentence? byId(String id) {
    for (final s in sentences) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// One course's answer to a bank sentence.
class SentenceAnswer {
  const SentenceAnswer({
    required this.id,
    required this.target,
    required this.reading,
    required this.tiles,
    this.ipa,
    this.orders = const <List<String>>[],
  });

  /// The bank sentence's id.
  final String id;

  /// The sentence in the language learned.
  final String target;

  /// Its reading (transliteration).
  final String reading;

  /// Its IPA, when written.
  final String? ipa;

  /// The tiles, in the order of [target].
  final List<String> tiles;

  /// Other orders of the same tiles that are right, written out. Never
  /// generated: a free-word-order language lists the ones it accepts.
  final List<List<String>> orders;

  /// [tiles] first, then [orders].
  List<List<String>> get acceptedOrders => <List<String>>[tiles, ...orders];

  /// Whether [built] (tile texts, in the order the learner put them) is an
  /// accepted order.
  bool accepts(List<String> built) {
    for (final order in acceptedOrders) {
      if (_sameList(order, built)) return true;
    }
    return false;
  }
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A course's answers as the app reads them.
class SentenceAnswers {
  const SentenceAnswers({
    required this.language,
    this.bank = 'en',
    this.answers = const <SentenceAnswer>[],
    this.problems = const <String>[],
  });

  /// The language learned.
  final String language;

  /// The language of the bank answered.
  final String bank;
  final List<SentenceAnswer> answers;
  final List<String> problems;

  SentenceAnswer? byId(String id) {
    for (final a in answers) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// These answers kept to the sentences [bank] has: an answer for an id it
  /// does not have is left out and named in `problems`.
  SentenceAnswers forBank(SentenceBank bank) {
    final ids = bank.ids;
    final kept = <SentenceAnswer>[];
    final problems = <String>[...this.problems];
    for (final answer in answers) {
      if (ids.contains(answer.id)) {
        kept.add(answer);
      } else {
        problems.add(
          'answer ${answer.id} is for a sentence the bank does not have, '
          'left out',
        );
      }
    }
    return SentenceAnswers(
      language: language,
      bank: this.bank,
      answers: kept,
      problems: problems,
    );
  }
}

/// The YAML root of [text] when it is a mapping of [kind] of a schema this
/// app reads; throws [DeckParseException] otherwise.
YamlMap _root(String text, String source, String kind) {
  DeckParseException bad(String message, [YamlNode? at]) => DeckParseException(
    message,
    source: source,
    line: at == null ? null : at.span.start.line + 1,
    column: at == null ? null : at.span.start.column + 1,
  );

  final YamlNode root;
  try {
    root = loadYamlTree(withoutBom(text));
  } on YamlException catch (e) {
    throw bad(e.message);
  }
  if (root is! YamlMap || root['kind'] != kind) {
    throw bad('a $kind file is a mapping with "kind: $kind"', root);
  }
  final schema = root['schema'];
  if (schema is int && schema > supportedSentenceBankSchema) {
    throw bad(
      '$kind schema $schema is newer than this app reads '
      '($supportedSentenceBankSchema)',
      root,
    );
  }
  return root;
}

/// The mapping items of [key] in [file], each as plain Dart; one that is not
/// a mapping costs itself.
List<Map<Object?, Object?>> _items(
  YamlMap file,
  String key,
  List<String> problems,
) {
  final node = file.nodes[key];
  if (node == null || node.value == null) return const [];
  if (node is! YamlList) {
    problems.add('$key is not a list, left out');
    return const [];
  }
  final out = <Map<Object?, Object?>>[];
  for (final (i, item) in node.nodes.indexed) {
    try {
      final tree = plainTree(item);
      if (tree is Map) {
        out.add(tree);
      } else {
        problems.add('$key[$i] is not a mapping, left out');
      }
    } on Object catch (e) {
      problems.add('$key[$i] could not be read ($e), left out');
    }
  }
  return out;
}

/// A non-empty string, or null.
String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

/// A list of non-empty strings, or null when it is not one.
List<String>? _strings(Object? value) {
  if (value is! List) return null;
  final out = <String>[];
  for (final v in value) {
    final s = _text(v);
    if (s == null) return null;
    out.add(s);
  }
  return out;
}

/// The bank in [text]. Throws [DeckParseException] when it is not a bank or
/// is of a later schema; reads every sentence tolerantly otherwise.
SentenceBank parseSentenceBank(
  String text, {
  String source = 'sentence-bank-en.yaml',
}) {
  final file = _root(text, source, 'sentence-bank');
  final problems = <String>[];
  final language = file['language'];
  final sentences = <BankSentence>[];
  final seen = <String>{};
  for (final (i, item) in _items(file, 'sentences', problems).indexed) {
    final id = item['id'];
    if (id is! String || !_bankId.hasMatch(id)) {
      problems.add('sentences[$i] has no id like sb-0001, left out');
      continue;
    }
    if (!seen.add(id)) {
      problems.add('sentence $id is listed twice, the later one left out');
      continue;
    }
    final sentence = _text(item['text']);
    final types = _strings(item['types']);
    final steps = _strings(item['steps']);
    final level = item['difficulty'] is int ? item['difficulty'] as int : 0;
    final inRange =
        level >= minSentenceDifficulty && level <= maxSentenceDifficulty;
    String? why;
    if (sentence == null) {
      why = 'has no text';
    } else if (types == null || types.isEmpty) {
      why = 'has no types';
    } else if (types.any((t) => !sentenceTypeTags.contains(t))) {
      why = 'has a type the plan does not list';
    } else if (steps == null ||
        steps.isEmpty ||
        steps.any((s) => !_slug.hasMatch(s))) {
      why = 'has no grammar steps of lowercase words';
    } else if (!inRange) {
      why = 'has a difficulty outside the range';
    }
    if (why != null) {
      problems.add('sentence $id $why, left out');
      continue;
    }
    sentences.add(
      BankSentence(
        id: id,
        text: sentence!,
        types: types!,
        steps: steps!,
        difficulty: level,
      ),
    );
  }
  return SentenceBank(
    language: language is String ? language : 'en',
    sentences: sentences,
    problems: problems,
  );
}

/// The answers in [text]. Throws [DeckParseException] when it is not an
/// answers file, is of a later schema or names no language; reads every
/// answer tolerantly otherwise. Call [SentenceAnswers.forBank] to keep only
/// the answers the bank has.
SentenceAnswers parseSentenceAnswers(
  String text, {
  String source = 'sentence-answers.yaml',
}) {
  final file = _root(text, source, 'sentence-answers');
  final language = file['language'];
  if (language is! String || !_code.hasMatch(language)) {
    throw DeckParseException(
      'a sentence-answers file names its language, such as "te"',
      source: source,
    );
  }
  final bank = file['bank'];
  final problems = <String>[];
  final answers = <SentenceAnswer>[];
  final seen = <String>{};
  for (final (i, item) in _items(file, 'answers', problems).indexed) {
    final id = item['id'];
    if (id is! String || !_bankId.hasMatch(id)) {
      problems.add('answers[$i] has no id like sb-0001, left out');
      continue;
    }
    if (!seen.add(id)) {
      problems.add('answer $id is listed twice, the later one left out');
      continue;
    }
    final target = _text(item['target']);
    final reading = _text(item['reading']);
    final tiles = _strings(item['tiles']);
    final ipa = item['ipa'];
    final orders = _orders(item['orders'], tiles);
    String? why;
    if (target == null) {
      why = 'has no target';
    } else if (reading == null) {
      why = 'has no reading';
    } else if (tiles == null || tiles.isEmpty) {
      why = 'has no tiles';
    } else if (tiles.length > maxSentenceTiles) {
      why = 'has more than $maxSentenceTiles tiles';
    } else if (_letters(tiles.join()) != _letters(target)) {
      why = 'has tiles that do not make up the target';
    } else if (ipa != null && _text(ipa) == null) {
      why = 'has an ipa that is not text';
    } else if (orders == null) {
      why = 'has an order that is not a rearranging of the tiles';
    }
    if (why != null) {
      problems.add('answer $id $why, left out');
      continue;
    }
    answers.add(
      SentenceAnswer(
        id: id,
        target: target!,
        reading: reading!,
        ipa: ipa as String?,
        tiles: tiles!,
        orders: orders!,
      ),
    );
  }
  return SentenceAnswers(
    language: language,
    bank: bank is String ? bank : 'en',
    answers: answers,
    problems: problems,
  );
}

/// The extra orders in [value]: each a rearranging of [tiles]. Null when one
/// is not (or [value] is not a list of lists); empty when there are none.
List<List<String>>? _orders(Object? value, List<String>? tiles) {
  if (value == null) return const <List<String>>[];
  if (value is! List || tiles == null) return null;
  final wanted = [...tiles]..sort();
  final out = <List<String>>[];
  for (final entry in value) {
    final order = _strings(entry);
    if (order == null) return null;
    final sorted = [...order]..sort();
    if (!_sameList(sorted, wanted)) return null;
    if (_sameList(order, tiles) || out.any((o) => _sameList(o, order))) {
      return null;
    }
    out.add(order);
  }
  return out;
}
