// The dictionary's pack reader: lookups and searches over a tiny pack built
// by the real pack builder (test/fixtures/dictionary), and the join of a
// language's words to the learner's standing.

import 'dart:io';
import 'dart:typed_data';

import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/core/dictionary/dictionary_entry.dart';
import 'package:fluenough/core/dictionary/dictionary_key.dart';
import 'package:fluenough/core/dictionary/dictionary_standing.dart';
import 'package:fluenough/core/dictionary/pack_reader.dart';
import 'package:fluenough/core/dictionary/rail_letters.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/progress/recent_answers.dart';
import 'package:flutter_test/flutter_test.dart';

PackFileRead _fixture(String language) => (file) async {
  final f = File('test/fixtures/dictionary/$language/$file');
  return f.existsSync() ? f.readAsBytesSync() : null;
};

Future<DictionaryPackReader> _open(String language) =>
    DictionaryPackReader.open(_fixture(language));

Future<List<String>> _ids(
  DictionaryPackReader reader,
  String query, {
  DictionaryMatch? match,
}) async => <String>[
  for (final hit in await reader.search(query))
    if (match == null || hit.match == match) hit.entry.id,
];

void main() {
  group('words per letter', () {
    test('an entry that shares its headword with the one before joins its '
        'card, and a letter counts cards', () async {
      final reader = await DictionaryPackReader.open((file) async {
        final f = File('test/fixtures/dictionary_dupes/es/$file');
        return f.existsSync() ? f.readAsBytesSync() : null;
      });
      final starts = await reader.cardStarts();
      expect(starts, hasLength(25));
      expect(starts.fold<int>(0, (a, b) => a + b), 17);
      // a0000 is two entries (0, 1): the second joins the first.
      expect(starts.sublist(0, 3), <int>[1, 0, 1]);
      final sections = railSections(reader.manifest, railSets['es']);
      expect(<int>[for (final s in sections) s.count], <int>[3, 3, 7, 1, 9, 2]);
      expect(sectionWords(sections, starts), <int>[2, 3, 4, 1, 5, 2]);
    });
  });

  group('reading shards', () {
    test(
      'a supplied decoder reads the shards, and gives the same words',
      () async {
        final decoded = <int>[];
        final plain = await _open('es');
        final reader = await DictionaryPackReader.open(
          _fixture('es'),
          decoder: (bytes) async {
            decoded.add(bytes.length);
            return decodeShardLines(bytes);
          },
        );
        final a = await plain.entry(0);
        final b = await reader.entry(0);
        expect(b.id, a.id);
        expect(decoded, isNotEmpty);
      },
    );

    test('a decoder that fails is a format error, then tried again', () async {
      var failing = true;
      final reader = await DictionaryPackReader.open(
        _fixture('es'),
        decoder: (bytes) async {
          if (failing) throw StateError('no isolate');
          return decodeShardLines(bytes);
        },
      );
      await expectLater(
        reader.entry(0),
        throwsA(isA<DictionaryFormatException>()),
      );
      failing = false;
      expect((await reader.entry(0)).id, isNotEmpty);
    });

    test('many entries asked at once on a cold shard read it once', () async {
      final reads = <String>[];
      Future<Uint8List?> read(String file) {
        reads.add(file);
        return _fixture('es')(file);
      }

      final reader = await DictionaryPackReader.open(read);
      reads.clear();
      final entries = await Future.wait(<Future<DictionaryEntry>>[
        for (var i = 0; i < 50; i++) reader.entry(i % 3),
      ]);
      expect(entries, hasLength(50));
      expect(reads.where((f) => f == 'e0000.jsonl.gz'), hasLength(1));
    });

    test('a failed read is tried again by the next call', () async {
      var failing = true;
      var reads = 0;
      Future<Uint8List?> read(String file) async {
        if (file.startsWith('e')) {
          reads++;
          if (failing) return null;
        }
        return _fixture('es')(file);
      }

      final reader = await DictionaryPackReader.open(read);
      await expectLater(
        reader.entry(0),
        throwsA(isA<DictionaryFormatException>()),
      );
      failing = false;
      expect((await reader.entry(0)).number, 0);
      expect(reads, 2);
    });
  });

  group('searching', () {
    test('an accent is optional, and the spelling typed comes first', () async {
      final reader = await _open('es');
      expect(await _ids(reader, 'nino'), <String>['nino#noun', 'niño#noun']);
      expect(await _ids(reader, 'niño'), <String>['niño#noun', 'nino#noun']);
    });

    test(
      'an inflected form lands on its base word and says which form',
      () async {
        final reader = await _open('es');
        final hits = await reader.search('niños');
        expect(hits, hasLength(1));
        expect(hits.single.entry.id, 'niño#noun');
        expect(hits.single.match, DictionaryMatch.form);
        expect(hits.single.form?.form, 'niños');
        expect(hits.single.form?.tags, <String>['plural']);
        // A form two words share lands on both.
        expect(
          await _ids(reader, 'pies'),
          unorderedEquals(<String>['pie#noun', 'piar#verb']),
        );
      },
    );

    test('a word that is a headword and a form of another is both', () async {
      final reader = await _open('es');
      expect(await _ids(reader, 'casa'), <String>['casa#noun', 'casar#verb']);
      final hits = await reader.search('casa');
      expect(hits[0].match, DictionaryMatch.headword);
      expect(hits[1].match, DictionaryMatch.form);
    });

    test('a prefix finds headwords, and English finds the word', () async {
      final reader = await _open('es');
      expect(await _ids(reader, 'ca', match: DictionaryMatch.prefix), <String>[
        'casa#noun',
        'casar#verb',
      ]);
      expect(await _ids(reader, 'water'), <String>['agua#noun']);
      expect(await _ids(reader, 'to marry'), <String>['casar#verb']);
      expect(await reader.search('xyzzy'), isEmpty);
      expect(await reader.search('   '), isEmpty);
    });

    test('marks that are letters are kept, a reading and a second script '
        'find the same entry', () async {
      final reader = await _open('bn');
      expect(await _ids(reader, 'বই'), <String>['বই#noun', 'বইমেলা#noun']);
      expect(await _ids(reader, 'boi'), <String>['বই#noun', 'বইমেলা#noun']);
      expect(await _ids(reader, 'kitab'), <String>['কিতাব#noun']);
      expect(await _ids(reader, 'كتاب'), <String>['কিতাব#noun']);
    });
  });

  group('a short English query', () {
    test('leaves room for the entries whose gloss it is', () async {
      final reader = await _open('prefix');
      // Five headwords start with cat; gato is the cat.
      final all = await _ids(reader, 'cat', match: DictionaryMatch.prefix);
      expect(all, hasLength(5));
      final hits = await reader.search('cat', limit: 4);
      // Two prefix hits (half the limit), then the one gloss hit.
      expect(hits, hasLength(3));
      expect(
        hits.where((h) => h.match == DictionaryMatch.prefix),
        hasLength(2),
      );
      expect(
        hits.singleWhere((h) => h.match == DictionaryMatch.gloss).entry.id,
        'gato#noun',
      );
    });
  });

  group('an entry', () {
    test('has its senses, forms, examples, origin and related words', () async {
      final reader = await _open('es');
      final entry = (await reader.byHeadword('niño')).single;
      expect(entry.gender, 'm');
      expect(entry.ipa, 'niɲo');
      expect(entry.narrowIpa, '[ˈni.ɲo]');
      expect(entry.senses.single.gloss, 'child; boy');
      expect(entry.senses.single.tags, <String>['colloquial']);
      expect(entry.senses.single.examples.single.translation, 'The boy plays.');
      expect(entry.forms.map((f) => f.form), <String>['niños', 'niña']);
      expect(entry.forms.last.tags, <String>['feminine']);
      expect(entry.etymology, 'From Latin ninnus.');
      expect(entry.related, <String>['pie']);
      final tatoeba = entry.examples.single;
      expect((tatoeba.source, tatoeba.id, tatoeba.by), ('t', 1, 'ana'));
      expect((tatoeba.translationId, tatoeba.translationBy), (2, 'ben'));
    });

    test('a headword that is only a form of another has no entry', () async {
      final reader = await _open('es');
      expect((await reader.byHeadword('casa')).map((e) => e.pos), <String>[
        'noun',
      ]);
      expect(await reader.byHeadword('niños'), isEmpty);
    });

    test(
      'the language order and its jump letters need no collation here',
      () async {
        final reader = await _open('es');
        final words = await reader.range(0, 8);
        expect(words.map((e) => e.headword), <String>[
          'a',
          'agua',
          'casa',
          'casar',
          'nino',
          'niño',
          'piar',
          'pie',
        ]);
        expect(
          reader.manifest.jump.map((j) => (j.letter, j.entry)),
          <(String, int)>[('a', 0), ('c', 2), ('n', 4), ('p', 6)],
        );
        expect(await reader.notice(), contains('CC BY-SA 4.0'));
      },
    );
  });

  group('a pack that cannot be read', () {
    test('is refused with a reason, never a crash', () async {
      Future<Uint8List?> without(String name) async =>
          name == 'manifest.json' ? null : _fixture('es')(name);
      await expectLater(
        DictionaryPackReader.open(without),
        throwsA(isA<DictionaryFormatException>()),
      );
      final reader = await DictionaryPackReader.open(
        (file) async => file.startsWith('i') ? null : _fixture('es')(file),
      );
      await expectLater(
        reader.search('casa'),
        throwsA(isA<DictionaryFormatException>()),
      );
      await expectLater(
        DictionaryPackReader.open(
          (file) async => Uint8List.fromList('{"format":9}'.codeUnits),
        ),
        throwsA(isA<DictionaryFormatException>()),
      );
    });
  });

  test('keys fold marks only where the language says so', () {
    String key(String s, {required bool marks}) =>
        foldKey(s, stripMarks: marks, lowercase: true);
    expect(key('Niño', marks: true), 'nino');
    expect(key('Niño', marks: false), 'niño');
    expect(key('bhāt', marks: true), 'bhat');
    expect(key('বই', marks: false), 'বই');
  });

  group('the learner\'s standing with the words', () {
    Card word(String id, String target) =>
        Card(id: id, deckId: 'es-core', target: target, native: id);

    void answer(MemoryProgress progress, String id, List<int> grades) {
      for (final (i, grade) in grades.indexed) {
        progress.record(
          deckId: 'es-core',
          cardId: id,
          mode: DrillMode.recognition,
          grade: grade,
          now: DateTime(2026, 9, 1, 9).add(Duration(minutes: i)),
        );
      }
    }

    test('a word in a deck is new, learning or known; a word in no deck '
        'has no standing', () async {
      final reader = await _open('es');
      final progress = MemoryProgress();
      answer(progress, 'es-0001', <int>[4, 4, 4]); // known
      answer(progress, 'es-0002', <int>[4, 4, 1]); // learning
      final standing = DictionaryStanding(<Card>[
        word('es-0001', 'casa'),
        word('es-0002', 'agua'),
        word('es-0003', 'a'), // never answered
        word('es-0004', 'niño'),
        word('es-0005', 'unknown-to-the-pack'),
      ], RecentAnswers(progress.log));
      final joined = await standing.join(reader);
      final byWord = <String, MasteryLevel>{
        for (final e in joined.entries)
          (await reader.entry(e.key)).headword: e.value,
      };
      expect(byWord, <String, MasteryLevel>{
        'casa': MasteryLevel.known,
        'agua': MasteryLevel.learning,
        'a': MasteryLevel.fresh,
        'niño': MasteryLevel.fresh,
      });
      // An accent-folded sibling is not in a deck: spelling must match.
      expect(byWord.containsKey('nino'), isFalse);
    });

    Future<Map<String, MasteryLevel>> byHeadword(
      DictionaryPackReader reader,
      DictionaryStanding standing,
    ) async => <String, MasteryLevel>{
      for (final e in (await standing.join(reader)).entries)
        (await reader.entry(e.key)).headword: e.value,
    };

    test(
      'the best of the decks counts, and a form counts for its word',
      () async {
        final reader = await _open('bn');
        final progress = MemoryProgress();
        answer(progress, 'bn-0001', <int>[4, 4, 4]); // known
        answer(progress, 'bn-0005', <int>[4, 4, 1]); // learning
        final standing = DictionaryStanding(<Card>[
          word('bn-0001', 'বই'),
          // The same card in a second deck, never answered here.
          const Card(
            id: 'bn-0001',
            deckId: 'bn-more',
            target: 'বই',
            native: 'book',
          ),
          word('bn-0004', 'কিতাব'),
          const Card(
            id: 'bn-0005',
            deckId: 'es-core',
            target: 'কিতাবের',
            native: 'of the book',
            bases: <CardBase>[CardBase(word: 'কিতাব', ref: 'bn-0004')],
          ),
        ], RecentAnswers(progress.log));
        expect(standing.ofWord('বই'), MasteryLevel.known);
        expect(standing.ofWord('nothing'), isNull);
        expect(await byHeadword(reader, standing), <String, MasteryLevel>{
          'বই': MasteryLevel.known,
          'কিতাব': MasteryLevel.learning,
        });
      },
    );

    test(
      'an entry has its standing and the deck cards that spell it',
      () async {
        final reader = await _open('bn');
        final progress = MemoryProgress();
        answer(progress, 'bn-0006', <int>[4, 4, 4]);
        final standing = DictionaryStanding(<Card>[
          const Card(
            id: 'bn-0006',
            deckId: 'es-core',
            target: 'কিতাব',
            native: 'book',
            targetScripts: <String, String>{'arab': 'كتاب'},
          ),
          word('bn-0007', 'unrelated'),
        ], RecentAnswers(progress.log));
        final entry = (await reader.byHeadword('কিতাব')).single;
        expect(standing.ofEntry(entry), MasteryLevel.known);
        expect(standing.cardsOf(entry).map((c) => c.id), <String>['bn-0006']);
        final other = (await reader.byHeadword('বই')).single;
        expect(standing.ofEntry(other), isNull);
        expect(standing.cardsOf(other), isEmpty);
      },
    );

    group('a word inside a phrase or sentence', () {
      Card card(String id, String target, {List<CardBase>? bases}) => Card(
        id: id,
        deckId: 'es-core',
        target: target,
        native: id,
        bases: bases ?? const <CardBase>[],
      );

      test('is in the decks at New, however much the sentence is known', () {
        final progress = MemoryProgress();
        answer(progress, 'es-0001', <int>[4, 4, 4]); // known sentence
        final standing = DictionaryStanding(<Card>[
          card('es-0001', 'el desayuno es bueno'),
        ], RecentAnswers(progress.log));
        expect(standing.ofWord('desayuno'), MasteryLevel.fresh);
        expect(standing.ofWord('el'), MasteryLevel.fresh);
        expect(standing.ofWord('bueno'), MasteryLevel.fresh);
        expect(standing.ofWord('nothing'), isNull);
      });

      test('a card that is the word gives the level, in any order', () {
        final progress = MemoryProgress();
        answer(progress, 'es-0001', <int>[4, 4, 4]); // known word
        answer(progress, 'es-0002', <int>[4, 4, 1]); // learning sentence
        for (final cards in <List<Card>>[
          <Card>[card('es-0001', 'agua'), card('es-0002', 'el agua fría')],
          <Card>[card('es-0002', 'el agua fría'), card('es-0001', 'agua')],
        ]) {
          final standing = DictionaryStanding(
            cards,
            RecentAnswers(progress.log),
          );
          expect(standing.ofWord('agua'), MasteryLevel.known);
          expect(standing.ofWord('fría'), MasteryLevel.fresh);
        }
      });

      test('splits on punctuation, apostrophes, hyphens and Unicode '
          'punctuation, and lowers the case', () {
        expect(DictionaryStanding.tokensOf("L'eau, s'il vous plaît!"), <String>[
          'l',
          'eau',
          's',
          'il',
          'vous',
          'plaît',
        ]);
        expect(DictionaryStanding.tokensOf('¿Cómo está-s?'), <String>[
          'cómo',
          'está',
          's',
        ]);
        expect(DictionaryStanding.tokensOf('ঘর। বই'), <String>['ঘর', 'বই']);
        expect(DictionaryStanding.tokensOf('你好,世界。'), <String>['你好', '世界']);
        expect(DictionaryStanding.tokensOf('日本語'), <String>['日本語']);
        expect(DictionaryStanding.tokensOf('  ¡! '), isEmpty);
      });

      test('a capitalised whole-word card is the word: listed, with its '
          'level, as the list counts it', () async {
        final reader = await _open('es');
        final progress = MemoryProgress();
        answer(progress, 'es-0001', <int>[4, 4, 4]);
        final standing = DictionaryStanding(<Card>[
          card('es-0001', 'Casa'),
        ], RecentAnswers(progress.log));
        final entry = (await reader.byHeadword('casa')).single;
        expect(standing.ofEntry(entry), MasteryLevel.known);
        expect(standing.ofWord('casa'), MasteryLevel.known);
        final found = standing.cardsContaining(entry);
        expect(found.map((e) => e.card.id), <String>['es-0001']);
        expect(found.single.fit, CardFit.word);
        expect(standing.levelsOf(await standing.wordMap(reader)), {
          entry.number: MasteryLevel.known,
        });
      });

      test('looking up the deck words reads each index shard once, however '
          'the decks order the words', () async {
        final reads = <String>[];
        Future<Uint8List?> read(String file) {
          reads.add(file);
          return _fixture('es')(file);
        }

        final reader = await DictionaryPackReader.open(read, cacheShards: 1);
        // Words that alternate between the two index shards (a-niño, piar-).
        final standing = DictionaryStanding(<Card>[
          card('es-0001', 'pie'),
          card('es-0002', 'agua'),
          card('es-0003', 'piar'),
          card('es-0004', 'casa'),
          card('es-0005', 'pio'),
          card('es-0006', 'a'),
        ], RecentAnswers(MemoryProgress().log));
        reads.clear();
        final map = await standing.wordMap(reader);
        expect(map.keys, unorderedEquals(<int>[0, 1, 2, 6, 7]));
        expect(reads.where((f) => f.startsWith('i')), hasLength(2));
      });

      test('one word with punctuation after it is a word, not a phrase', () {
        final progress = MemoryProgress();
        answer(progress, 'es-0001', <int>[4, 4, 4]);
        final standing = DictionaryStanding(<Card>[
          card('es-0001', 'Gracias.'),
        ], RecentAnswers(progress.log));
        expect(standing.ofWord('gracias'), MasteryLevel.known);
      });

      test('the word is marked as a whole token only', () {
        String marked(String text, String word) => <String>[
          for (final s in DictionaryStanding.wordSpansIn(text, word))
            text.substring(s.start, s.end),
        ].join('|');
        expect(marked('a la agua, a todo', 'a'), 'a|a');
        expect(
          DictionaryStanding.wordSpansIn(
            'el bueno es el mejor',
            'el',
          ).map((s) => s.start),
          <int>[0, 12],
        );
        expect(DictionaryStanding.wordSpansIn('agua', 'a'), isEmpty);
        expect(marked('Quiero tener que ir', 'tener que'), 'tener|que');
        expect(marked("L'eau est froide", 'EAU'), 'eau');
      });

      test('a written base is in the decks at New, never at its form\'s '
          'level', () {
        final progress = MemoryProgress();
        answer(progress, 'es-0001', <int>[4, 4, 4]);
        final standing = DictionaryStanding(<Card>[
          card(
            'es-0001',
            'comiendo',
            bases: const <CardBase>[CardBase(word: 'comiendo', base: 'comer')],
          ),
        ], RecentAnswers(progress.log));
        expect(standing.ofWord('comiendo'), MasteryLevel.known);
        expect(standing.ofWord('comer'), MasteryLevel.fresh);
      });

      test('an entry lists the cards that are the word, then phrases, then '
          'sentences', () async {
        final reader = await _open('es');
        final standing = DictionaryStanding(<Card>[
          card('es-0001', 'Quiero beber mucha agua fría hoy'),
          card('es-0002', 'agua con gas'),
          card('es-0003', 'agua'),
          card('es-0004', 'casa'),
        ], RecentAnswers(MemoryProgress().log));
        final entry = (await reader.byHeadword('agua')).single;
        final found = standing.cardsContaining(entry);
        expect(found.map((e) => e.card.id), <String>[
          'es-0003',
          'es-0002',
          'es-0001',
        ]);
        expect(found.map((e) => e.fit), <CardFit>[
          CardFit.word,
          CardFit.phrase,
          CardFit.sentence,
        ]);
        expect(standing.ofEntry(entry), MasteryLevel.fresh);
      });
    });

    test('a capital the pack does not have is the same word', () async {
      final reader = await _open('es');
      final progress = MemoryProgress();
      answer(progress, 'es-0001', <int>[4, 4, 4]);
      final standing = DictionaryStanding(<Card>[
        word('es-0001', 'Casa'),
      ], RecentAnswers(progress.log));
      expect(await byHeadword(reader, standing), <String, MasteryLevel>{
        'casa': MasteryLevel.known,
      });
    });

    test('a second script of a word is the same word', () async {
      final reader = await _open('bn');
      final progress = MemoryProgress();
      answer(progress, 'bn-0006', <int>[4, 4, 4]);
      final standing = DictionaryStanding(<Card>[
        const Card(
          id: 'bn-0006',
          deckId: 'es-core',
          target: 'কিতাব',
          native: 'book',
          targetScripts: <String, String>{'arab': 'كتاب'},
        ),
      ], RecentAnswers(progress.log));
      expect(standing.ofWord('كتاب'), MasteryLevel.known);
      expect(await byHeadword(reader, standing), <String, MasteryLevel>{
        'কিতাব': MasteryLevel.known,
      });
    });
  });
}
