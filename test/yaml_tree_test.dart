// A kept YAML tree reads as the YAML itself does (#875, ADR-0048): every
// parser asks `nodes.containsKey` of it, and package yaml's own wrapper
// answers that wrongly.
import 'dart:convert';

import 'package:fluenough/core/data/yaml_tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

const String _text = '''
name: Greetings
empty:
nothing: ~
flag: true
count: 3
nested:
  ref: abc
  list:
    - one
    - 2
    - null
    - [a, b]
    - {k: v}
  deeper:
    target: x
rows:
  - id: a
    native: hi
  - id: b
    ref: a
1: one
2: {3: three}
"~pairs": [[1, 2]]
odd:
  "~pairs": text
  other: 1
only:
  "~pairs": {deep: [1.5, "1.5", 15, "~pairs"]}
numbers:
  0.5: half
  true: yes
  ~: nothing
''';

/// The tree of [text] as a snapshot keeps it and `jsonDecode` gives it back.
Object? _json(String text) =>
    jsonDecode(jsonEncode(treeToJson(plainTree(loadYamlNode(text)))));

/// The same, as the nodes made of the tree a snapshot gives back, which is
/// read as it is.
YamlNode _kept(String text) =>
    YamlTreeScope(<String, Object?>{text: _json(text)})
        .run(() => loadYamlTree(text));

const List<Object?> _asked = <Object?>[
  'name',
  'empty',
  'nothing',
  'ref',
  'target',
  'missing',
  1,
  2,
  3,
  '1',
  '~pairs',
  'other',
  'deep',
  0.5,
  true,
  null,
];

Object? _key(Object? k) => '${k.runtimeType}:${(k as YamlNode).value}';

/// Everything a parser can ask of [node], as plain values, to compare.
Object? _probe(YamlNode node) {
  if (node is YamlMap) {
    return <Object?>[
      'map',
      node.value is YamlMap,
      node.length,
      [for (final k in node.nodes.keys) _key(k)],
      [for (final k in node.keys) k],
      for (final key in _asked)
        [
          key,
          node.containsKey(key),
          node.nodes.containsKey(key),
          node[key] is YamlNode ? 'node' : node[key],
          node.nodes[key] == null ? null : _probe(node.nodes[key]!),
        ],
      [
        for (final e in node.nodes.entries) [_key(e.key), _probe(e.value)],
      ],
    ];
  }
  if (node is YamlList) {
    return <Object?>[
      'list',
      node.length,
      node.nodes.length,
      [for (final item in node.nodes) _probe(item)],
      [for (final item in node) item is YamlNode ? 'node' : item],
    ];
  }
  return <Object?>['scalar', node.value, node.value.runtimeType.toString()];
}

void main() {
  test('a kept tree answers every question as the loaded YAML does', () {
    final real = loadYamlNode(_text);
    final kept = _kept(_text);
    expect(kept, isA<YamlMap>());
    expect(_probe(kept), _probe(real));

    final keptMap = kept as YamlMap;
    // The case the wrapper of package yaml got wrong.
    expect(keptMap.nodes.containsKey('name'), isTrue);
    expect(keptMap.nodes.containsKey('missing'), isFalse);
    expect(keptMap.nodes.containsKey(1), isTrue);
    expect(keptMap.nodes.containsKey('nothing'), isTrue);
    expect(keptMap.nodes['nothing'], isA<YamlScalar>());
    expect(keptMap.nodes['nothing']!.value, isNull);
    expect(keptMap.nodes['nested'], isA<YamlMap>());
    expect(keptMap.nodes['rows'], isA<YamlList>());
    final nested = keptMap.nodes['nested']! as YamlMap;
    expect(nested.nodes.containsKey('ref'), isTrue);
  });

  test('a kept tree is the tree that was kept, whatever its keys', () {
    final plain = plainTree(loadYamlNode(_text));
    final json = _json(_text);
    // The copy the app used to make of a snapshot's tree says what the
    // nodes must read the JSON as.
    expect(treeFromJson(json), plain);
    expect(plainTree(_kept(_text)), plain);

    final kept = _kept(_text) as YamlMap;
    // A map whose keys are numbers is kept as pairs, and read as a map.
    expect(kept.keys, contains(1));
    expect(kept[1], 'one');
    expect((kept.nodes[2]! as YamlMap)[3], 'three');
    expect(kept['1'], isNull);
    final numbers = kept.nodes['numbers']! as YamlMap;
    expect(numbers.keys, <Object?>[0.5, true, null]);
    expect(numbers[0.5], 'half');
    expect(numbers.containsKey(null), isTrue);
    // A key spelt as the pairs' own is a key like any other.
    expect(kept.nodes['~pairs'], isA<YamlList>());
    expect((kept.nodes['odd']! as YamlMap)['~pairs'], 'text');
    expect((kept.nodes['odd']! as YamlMap)['other'], 1);
    final only = kept.nodes['only']! as YamlMap;
    expect(only.keys, <Object?>['~pairs']);
    // The keys take any value, as a YAML map's do, though the kept map's
    // own (of `nested`, all strings) are an Iterable<String>.
    final nested = kept.nodes['nested']! as YamlMap;
    for (final map in <YamlMap>[loadYamlNode(_text) as YamlMap, kept, nested]) {
      expect(
        map.keys.firstWhere((k) => k == #none, orElse: () => null),
        isNull,
      );
      expect(map.keys.toList()..add(1), hasLength(map.length + 1));
    }
    final deep = (only.nodes['~pairs']! as YamlMap).nodes['deep']! as YamlList;
    expect(deep.toList(), <Object?>[1.5, '1.5', 15, '~pairs']);
    expect(deep[0], isA<double>());
    expect(deep[2], isA<int>());
  });

  test('the tree a snapshot gives back is not copied', () {
    const text = 'rows:\n  - native: hi\n';
    final json = _json(text) as Map<String, dynamic>;
    final rows = json['rows'] as List<dynamic>;
    final kept = YamlTreeScope(<String, Object?>{
      text: json,
    }).run(() => loadYamlTree(text)) as YamlMap;
    // The nodes read the decoded JSON itself: what is put in it afterwards
    // is what they answer with.
    (rows[0] as Map<String, dynamic>)['native'] = 'changed';
    final row = (kept.nodes['rows']! as YamlList).nodes[0] as YamlMap;
    expect(row['native'], 'changed');
  });

  test(
    'pairs that are not pairs are a damaged tree, and the scope says so',
    () {
      for (final bad in <Object?>[
        <String, Object?>{'~pairs': 7},
        <String, Object?>{'~pairs': 'text'},
        <String, Object?>{
          '~pairs': <Object?>[7],
        },
        <String, Object?>{
          '~pairs': <Object?>[
            <Object?>[1],
          ],
        },
        <String, Object?>{
          '~pairs': <Object?>[
            <Object?>[1, 2, 3],
          ],
        },
        <String, Object?>{
          '~pairs': <Object?>[
            <Object?>[
              <Object?>[1],
              2,
            ],
          ],
        },
      ]) {
        // At the root, where the text is asked for.
        final root = YamlTreeScope(<String, Object?>{'x': bad});
        expect(
          () => root.run(() => loadYamlTree('x')),
          throwsFormatException,
          reason: '$bad',
        );
        expect(root.damaged, isTrue, reason: '$bad');

        // Deeper, where it is found only when it is reached, and even when
        // the reader makes nothing of the error.
        final deep = YamlTreeScope(<String, Object?>{
          'x': <String, Object?>{
            'ok': 1,
            'bad': <Object?>[bad],
          },
        });
        final read = deep.run(() {
          final node = loadYamlTree('x') as YamlMap;
          expect(node['ok'], 1);
          try {
            return (node.nodes['bad']! as YamlList).nodes.first.value;
          } on Object {
            return 'swallowed';
          }
        });
        expect(read, 'swallowed', reason: '$bad');
        expect(deep.damaged, isTrue, reason: '$bad');
      }

      final sound = YamlTreeScope(<String, Object?>{
        'x': <String, Object?>{
          '~pairs': <Object?>[
            <Object?>[1, 'one'],
          ],
        },
      });
      expect((sound.run(() => loadYamlTree('x')) as YamlMap)[1], 'one');
      expect(sound.damaged, isFalse);
    },
  );

  test('a kept tree is read only', () {
    final map = _kept(_text) as YamlMap;
    expect(() => map['x'] = 1, throwsUnsupportedError);
    expect(() => map.nodes['x'] = YamlScalar.wrap(1), throwsUnsupportedError);
    final list = map.nodes['rows']! as YamlList;
    expect(() => list.add(1), throwsUnsupportedError);
  });

  test('a scalar and an empty collection are kept as they are', () {
    expect(_probe(_kept('7')), _probe(loadYamlNode('7')));
    expect(_probe(_kept('[]')), _probe(loadYamlNode('[]')));
    expect(_probe(_kept('{}')), _probe(loadYamlNode('{}')));
  });
}
