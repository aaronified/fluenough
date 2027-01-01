// The snapshot's trees are read as JSON gives them back, with no copy
// (Plan-Refactor, batch 3): every file of the sample deck must then give the
// catalog from a snapshot round trip that it gives from its YAML.
import 'dart:convert';
import 'dart:io';

import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_files.dart';
import 'package:fluenough/app/language_unit_job.dart';
import 'package:fluenough/core/data/catalog_snapshot.dart';
import 'package:fluenough/core/data/yaml_tree.dart';
import 'package:fluenough/core/decks/language_summary.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

const String _root = 'test/fixtures/sample-decks';

/// Every YAML file of the sample deck, by catalog path, whether its index
/// lists it or not.
Map<String, String> _sample() {
  final files = <String, String>{};
  for (final entity in Directory('$_root/decks').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.yaml')) continue;
    final path = entity.path.replaceAll(r'\', '/').substring(_root.length + 1);
    files[path] = entity.readAsStringSync();
  }
  return <String, String>{
    for (final path in files.keys.toList()..sort()) path: files[path]!,
  };
}

List<Object?> _card(Card c) => <Object?>[
  c.id,
  c.deckId,
  c.target,
  c.native,
  c.reading,
  c.ipa,
  c.phonetic,
  c.phoneticSource,
  c.altReading,
  c.altTarget,
  c.altNative,
  c.notSynonyms,
  c.targetScripts,
  c.words,
  c.pos,
  c.hears,
  c.warning,
  c.gender,
  c.tags,
  c.notes.length,
  c.audio,
  c.examples.length,
  c.modes.map((m) => m.name).toList()..sort(),
  c.pair,
  c.picture,
  c.pictureAsk,
  c.image,
  c.phrasebook,
  c.bases.length,
  c.rules,
  c.wiktionary,
  c.ownRoot,
  c.practiceOnly,
  c.heardAs,
  c.register,
  c.synonyms.length,
  c.antonyms.length,
  c.collocations.length,
  c.confusables.length,
  c.forms.length,
  c.senses.length,
  c.creators,
  c.legacy,
];

List<Object?> _entry(DeckEntry d) => <Object?>[
  d.path,
  d.id,
  d.bundled,
  d.private,
  d.deck.name,
  d.deck.kind.name,
  d.deck.language.code,
  d.deck.native.code,
  d.deck.license,
  d.deck.description,
  d.deck.tags,
  d.deck.source,
  d.deck.theme,
  d.deck.genre,
  d.deck.hidden,
  d.deck.professional,
  d.deck.section,
  d.deck.weave,
  d.deck.patternFamily,
  d.deck.kindProblems,
  d.deck.passages.length,
  d.deck.refs.length,
  d.deck.rules.length,
  d.deck.sets.length,
  d.deck.authors.length,
  d.deck.checkedBy,
  d.deck.verified,
  d.cards.map(_card).toList(),
];

/// What the catalog holds, as JSON text to compare.
String _describe(Catalog c) => jsonEncode(<String, Object?>{
  'decks': <Object?>[for (final d in c.decks) _entry(d)],
  'hidden': <Object?>[for (final d in c.hidden) _entry(d)],
  'broken': <Object?>[
    for (final b in c.broken) <Object?>[b.path, b.error.message, b.error.line],
  ],
  'themes': <Object?>[for (final t in c.themes) t.id],
  'dataProblems': c.dataProblems,
  'facts': <String, Object?>{
    for (final e in c.facts.entries)
      e.key: <Object?>[
        for (final f in e.value.facts)
          <Object?>[f.id, f.text, f.contrast, f.tags, f.source, f.cards],
      ],
  },
  'situations': c.situations.keys.toList(),
  'topics': c.topics.keys.toList(),
  'creators': c.creators.keys.toList(),
  'recommendations': c.recommendations.keys.toList(),
  'scriptFeatures': <String, Object?>{
    for (final e in c.scriptFeatures.entries) e.key: e.value.toList()..sort(),
  },
  'numbers': <String, Object?>{
    for (final e in c.numberRules.entries)
      e.key: <Object?>[
        e.value.join,
        e.value.tensAndUnits,
        e.value.words.entries.map((w) => '${w.key}:${w.value}').toList(),
      ],
  },
  'paths': <String, Object?>{
    for (final e in c.paths.entries)
      e.key: <Object?>[
        e.value.units,
        e.value.open.toList()..sort(),
        e.value.alphabet.toList()..sort(),
        e.value.plan.length,
        e.value.coveredUnits,
        e.value.writtenUnits,
      ],
  },
  'languagePaths': <String, Object?>{
    for (final e in c.languagePaths.entries)
      e.key: <Object?>[
        e.value.alphabet.toList()..sort(),
        e.value.plan.length,
        e.value.genders,
      ],
  },
  'sounds': <String, Object?>{
    for (final e in c.sounds.entries)
      e.key: <Object?>[
        for (final s in e.value.contrasts)
          <Object?>[
            s.id,
            s.name,
            s.withinWord,
            s.pairs.map((p) => '${p.$1}|${p.$2}').toList(),
          ],
      ],
  },
  'romanisations': <String, Object?>{
    for (final e in c.romanisations.entries)
      e.key: <Object?>[
        e.value.scheme,
        e.value.standard,
        e.value.typed.map((p) => '${p.$1}|${p.$2}').toList(),
        e.value.equivalents,
      ],
  },
  'scriptGuides': <String, Object?>{
    for (final e in c.scriptGuides.entries)
      e.key: <Object?>[
        e.value.name,
        e.value.intro,
        e.value.script,
        <Object?>[
          for (final f in e.value.features)
            <Object?>[
              f.id,
              f.name,
              f.term,
              f.reading,
              f.ipa,
              f.example,
              f.text,
              f.letters,
            ],
        ],
      ],
  },
  // Everything the screens that list languages read, worked out from the
  // catalog: counts of words, units, credits and the rest.
  'summaries': <String, Object?>{
    for (final code in <String>{
      for (final d in <DeckEntry>[...c.decks, ...c.hidden]) d.language.code,
    })
      code: summariseLanguage(
        c,
        code,
        const SummaryStamp(format: 0, filesDigest: '', app: ''),
      ).toJson(),
  },
});

void main() {
  test('the sample deck is the same catalog from YAML and from a snapshot', () {
    final files = _sample();
    final fromYaml = DeckCatalog.parseAll(files);
    expect(fromYaml.decks, isNotEmpty);
    expect(fromYaml.numberRules, isNotEmpty, reason: 'maps with number keys');

    // The first read keeps a snapshot; nothing is known of the files, so
    // each is hashed.
    final first = runCatalogJob(
      CatalogJob(
        files: files,
        shas: const <String, String>{},
        snapshot: null,
        app: '1.0.0',
      ),
    );
    final snapshot = first.snapshot!;
    expect(_describe(first.catalog), _describe(fromYaml));

    final kept = (jsonDecode(snapshot) as Map<String, dynamic>)['files'] as Map;
    final broken = <String>{for (final b in fromYaml.broken) b.path};
    expect(kept.keys.toSet(), files.keys.toSet().difference(broken));

    // The second read is given text that is not YAML for every file the
    // snapshot holds: it is right only by reading the kept trees.
    final spoiled = <String, String>{
      for (final e in files.entries)
        e.key: kept.containsKey(e.key) ? ': : not yaml [ ${e.key}' : e.value,
    };
    final shas = <String, String>{
      for (final e in kept.entries)
        e.key as String: (e.value as Map)['sha'] as String,
    };
    final second = runCatalogJob(
      CatalogJob(files: spoiled, shas: shas, snapshot: snapshot, app: '1.0.0'),
    );
    expect(second.reused, kept.length);
    expect(_describe(second.catalog), _describe(fromYaml));
    expect(second.snapshot, isNull, reason: 'the stored one is still right');
  });

  test('each language of the sample deck is the same unit both ways', () {
    final files = _sample();
    final codes = <String>{
      for (final path in files.keys)
        if (path.split('/').length > 2) path.split('/')[1],
    };
    expect(codes, isNotEmpty);
    for (final code in codes) {
      final unit = <String, String>{
        for (final e in files.entries)
          if (e.key.startsWith('decks/$code/') || e.key.split('/').length == 2)
            e.key: e.value,
      };
      final fromYaml = DeckCatalog.parseLanguage(code, unit);
      final first = runLanguageJob(
        LanguageJob(
          code: code,
          files: unit,
          shas: const <String, String>{},
          app: '1.0.0',
        ),
      );
      expect(_describe(first.catalog), _describe(fromYaml), reason: code);
      final snapshot = first.snapshot!;
      final kept =
          (jsonDecode(snapshot) as Map<String, dynamic>)['files'] as Map;
      final second = runLanguageJob(
        LanguageJob(
          code: code,
          files: <String, String>{
            for (final e in unit.entries)
              e.key: kept.containsKey(e.key)
                  ? ': : not yaml [ ${e.key}'
                  : e.value,
          },
          shas: <String, String>{
            for (final e in kept.entries)
              e.key as String: (e.value as Map)['sha'] as String,
          },
          app: '1.0.0',
          snapshot: MemorySnapshotReader(snapshot),
        ),
      );
      expect(second.reused, kept.length, reason: code);
      expect(_describe(second.catalog), _describe(fromYaml), reason: code);
      expect(
        jsonEncode(second.summary.toJson()),
        jsonEncode(first.summary.toJson()),
        reason: code,
      );
      expect(second.snapshot, isNull, reason: code);
    }
  });

  test('a snapshot keeps each file\'s tree as its YAML reads', () {
    final files = _sample();
    final snapshot = runCatalogJob(
      CatalogJob(
        files: files,
        shas: const <String, String>{},
        snapshot: null,
        app: '1.0.0',
      ),
    ).snapshot!;
    final decoded = CatalogSnapshot.tryDecode(snapshot)!;
    expect(decoded.files, isNotEmpty);
    for (final e in decoded.files.entries) {
      final text = withoutBom(files[e.key]!);
      final plain = plainTree(loadYamlNode(text));
      // As the copy the app used to make of it...
      expect(treeFromJson(e.value.tree), plain, reason: e.key);
      // ...and as the nodes that now read it where it is.
      final node = YamlTreeScope(<String, Object?>{text: e.value.tree})
          .run(() => loadYamlTree(text));
      expect(plainTree(node), plain, reason: e.key);
    }
    // Written again, it is the same text: nothing is lost on the way.
    expect(decoded.encode(), snapshot);
  });
}
