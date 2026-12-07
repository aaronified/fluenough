// The Words tab's alphabet rail: its letter sets as data, how a pack's jump
// letters group under them, and the rail as one slider.

import 'dart:io';

import 'package:fluenough/core/dictionary/pack_reader.dart';
import 'package:fluenough/core/dictionary/rail_letters.dart';
import 'package:fluenough/features/words/alphabet_rail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Future<DictionaryPackReader> _open(String language) =>
    DictionaryPackReader.open((file) async {
      final f = File('test/fixtures/dictionary/$language/$file');
      return f.existsSync() ? f.readAsBytesSync() : null;
    });

void main() {
  group('the rail letters of a pack', () {
    test('Spanish has its own set; a letter the set lacks groups before it, '
        'and the sections cover the pack', () async {
      final reader = await _open('es');
      final sections = railSections(reader.manifest, railSets['es']);
      expect(sections, isNotEmpty);
      final starts = sections.map((s) => s.start).toList();
      expect(starts, orderedEquals(<int>[...starts]..sort()));
      expect(
        sections.first.start + sections.fold(0, (a, s) => a + s.count),
        reader.manifest.entryCount,
      );
    });

    test(
      'a language with no set falls back to the pack\'s own letters',
      () async {
        final reader = await _open('bn');
        final sections = railSections(reader.manifest, null);
        expect(
          sections.map((s) => s.letter),
          reader.manifest.jump.map((j) => j.letter),
        );
      },
    );

    test('es, bn and hi have sets of the sizes the mockup draws', () {
      expect(railSets['es']!.letters, hasLength(27));
      expect(railSets['bn']!.letters, hasLength(24));
      expect(railSets['hi']!.letters, hasLength(25));
      expect(railSets['bn']!.groups['আ'], 'অ');
      expect(railSets['bn']!.groups['ফ'], 'প');
    });
  });

  group('the rail as one slider', () {
    const sections = <RailSection>[
      (letter: 'A', start: 0, count: 10),
      (letter: 'B', start: 10, count: 10),
      (letter: 'C', start: 20, count: 10),
      (letter: 'Ñ', start: 30, count: 5),
    ];

    Future<List<int>> pump(WidgetTester tester) async {
      usePhone(tester, textScale: 1.4);
      final picked = <int>[];
      await pumpScreen(
        tester,
        Scaffold(
          body: AlphabetRail(sections: sections, active: 1, onPick: picked.add),
        ),
      );
      return picked;
    }

    testWidgets('is one slider node that says the letter and moves a letter '
        'at a time', (tester) async {
      final picked = await pump(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpAndSettle();
      final l10n = l10nOf(tester);
      final node = tester.getSemantics(
        find.bySemanticsLabel(l10n.wordsRailLabel),
      );
      expect(node.value, l10n.wordsRailValue('B', 2, 4));
      tester.semantics.increase(find.semantics.byLabel(l10n.wordsRailLabel));
      tester.semantics.decrease(find.semantics.byLabel(l10n.wordsRailLabel));
      expect(picked, <int>[2, 0]);
      handle.dispose();
    });

    testWidgets('a touch on the right edge wakes it, and a drag over it picks '
        'the letter at the finger', (tester) async {
      final picked = await pump(tester);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final edge = Offset(size.width - 20, size.height / 2);
      final gesture = await tester.startGesture(edge);
      await tester.pump();
      await gesture.moveTo(Offset(size.width - 20, size.height - 30));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(picked, isNotEmpty);
      expect(picked.last, 3);
    });

    testWidgets('a drag from the edge handle keeps picking letters all the way '
        'down, through rebuilds', (tester) async {
      final picked = await pump(tester);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      final gesture = await tester.startGesture(
        Offset(size.width - 20, size.height / 2),
      );
      await tester.pump();
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 16));
        // A rebuild of the rail's parent in the middle of the drag.
        tester.element(find.byType(AlphabetRail)).markNeedsBuild();
      }
      expect(picked.last, 3);
      for (var i = 0; i < 24; i++) {
        await gesture.moveBy(const Offset(0, -40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Down to the last letter and all the way up to the first: the
      // detector under the finger lived through every rebuild.
      expect(picked.toSet(), containsAll(<int>[0, 3]));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a drag on the awake rail itself keeps picking letters', (
      tester,
    ) async {
      final picked = await pump(tester);
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      // Wake it with a touch on the edge, then lift.
      final wake = await tester.startGesture(
        Offset(size.width - 20, size.height / 2),
      );
      await wake.up();
      await tester.pump();
      picked.clear();
      final gesture = await tester.startGesture(Offset(size.width - 17, 40));
      for (var i = 0; i < 14; i++) {
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(picked.toSet().length, greaterThanOrEqualTo(3));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
