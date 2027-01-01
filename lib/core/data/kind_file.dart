import 'package:yaml/yaml.dart';

import 'deck_parser.dart';
import 'yaml_tree.dart';

// What the readers of the small data files beside the decks share
// (`sections.yaml`, the sentence bank and its answers): each is a mapping
// with a `kind`, a `schema` and lists of mappings.

/// The YAML root of [text] when it is a mapping of [kind] whose schema is at
/// most [supported]; throws [DeckParseException], naming [source], otherwise.
YamlMap kindFileRoot(
  String text, {
  required String source,
  required String kind,
  required int supported,
}) {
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
  if (schema is int && schema > supported) {
    throw bad(
      '$kind schema $schema is newer than this app reads '
      '($supported)',
      root,
    );
  }
  return root;
}

/// The mapping items of [key] in [file], each as plain Dart; one that is not
/// a mapping costs itself, and is told in [problems].
List<Map<Object?, Object?>> mappingItems(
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
