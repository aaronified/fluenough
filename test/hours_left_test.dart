// The hours left of a course: a grammar table counts for the few forms a
// lesson asks, not for every form its words make (#2485), a miss among the
// first answers does not blow the figure up, and Decks shows the figure
// Progress shows, or none while it cannot be told (#2486).
import 'dart:io';

import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/progress/unlocks.dart' show tableOf;
import 'package:fluenough/core/scheduling/fsrs.dart';
import 'package:fluenough/core/scheduling/study_hours.dart';
import 'package:fluenough/features/decks/course_card.dart';
import 'package:fluenough/features/decks/course_hours.dart';
import 'package:fluenough/features/decks/path_model.dart';
import 'package:fluenough/features/stats/hours_tiles.dart';

import 'support/harness.dart';

const String _fixture = 'test/fixtures/b1/appendix-a';

/// Five nouns more than the example course has, each with its row in the
/// rules deck's table, so that each rule has more forms than a lesson asks.
const List<String> _nouns = <String>['క', 'ఖ', 'గ', 'ఘ', 'చ'];

String _withMoreNouns(String path, String text) {
  String lines(String Function(int n, String noun) line) =>
      <String>[for (final (n, noun) in _nouns.indexed) line(n, noun)].join();
  if (path.endsWith('/zz-home.yaml')) {
    return '$text${lines((n, noun) => '  - { id: "zz-920$n", target: "$noun$noun", reading: "noun $n", pos: "noun" }\n')}';
  }
  if (path.endsWith('/zz-en-home.yaml')) {
    return '$text${lines((n, _) => '  "zz-920$n": { native: "noun $n" }\n')}';
  }
  if (path.endsWith('/zz-grammar-case-endings.yaml')) {
    return text.replaceFirst(
      '\nrules:\n',
      '\n${lines((n, noun) => '''
    - word: "zz-920$n"
      forms: { "lo": "$noun$nounలో", "ki": "$noun$nounకి", "to": "$noun$nounతో", "nunci": "$noun$noun నుంచి" }
      readings: { "lo": "noun $n lo", "ki": "noun $n ki", "to": "noun $n to", "nunci": "noun $n nunci" }
''')}rules:\n',
    );
  }
  return text;
}

/// A learner of the B1 format's example course: words, and a rules deck
/// whose table has a row for each word.
Future<AppState> _learner(MemoryProgress progress) async {
  final state = AppState.test(
    decks: MemoryDeckSource(<String, String>{
      for (final file in Directory(_fixture).listSync(recursive: true))
        if (file is File && file.path.endsWith('.yaml'))
          'decks/${file.path.substring(_fixture.length + 1)}': _withMoreNouns(
            file.path,
            file.readAsStringSync(),
          ),
    }),
    progress: progress,
    settings: SettingsNotifier(
      spokenLanguages: const <String>['en'],
      learningLanguages: const <String>['zz'],
      learningChosen: true,
    ),
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

void main() {
  test('a table counts for three of its forms in each skill, and studying '
      'takes hours off', () async {
    final progress = MemoryProgress();
    final state = await _learner(progress);
    final single = <DrillMode>[];
    final tables = <(String, DrillMode), int>{};
    final seen = <String>{};
    ({String id, String deck, DrillMode mode})? cell;
    for (final unit in state.courseUnits('zz')) {
      for (final entry in unit) {
        for (final card in entry.cards) {
          if (!seen.add(card.id)) continue;
          final table = tableOf(card);
          for (final mode in state.drillableModes(card)) {
            if (table == null) {
              single.add(mode);
            } else {
              cell ??= (id: card.id, deck: entry.id, mode: mode);
              tables.update((table, mode), (n) => n + 1, ifAbsent: () => 1);
            }
          }
        }
      }
    }
    expect(
      tables.values.any((n) => n > 3),
      isTrue,
      reason: 'the fixture has a table with more forms than a lesson asks',
    );
    double hours(Iterable<DrillMode> modes) => StudyHours.hours(
      StudyHours.left(<(DrillMode, FsrsState?)>[
        for (final mode in modes) (mode, null),
      ], times: const <DrillMode, Duration>{}),
    );
    final left = courseHours(state, 'zz').left;
    expect(
      left,
      closeTo(
        hours(<DrillMode>[
          ...single,
          for (final MapEntry(key: (_, mode), value: n) in tables.entries)
            for (var i = 0; i < n && i < 3; i++) mode,
        ]),
        1e-6,
      ),
    );

    progress.record(
      deckId: cell!.deck,
      cardId: cell.id,
      mode: cell.mode,
      grade: 4,
      now: state.now(),
      elapsed: const Duration(seconds: 20),
    );
    expect(courseHours(state, 'zz').left, lessThan(left));
  });

  test('one miss among the first answers counts as one in twenty', () {
    final progress = MemoryProgress()
      ..record(
        deckId: 'zz-en-home',
        cardId: 'zz-1',
        mode: DrillMode.recognition,
        grade: 0,
        now: DateTime(2026, 9, 1),
      );
    expect(StudyHours.missShare(progress.log), closeTo(0.05, 1e-9));
  });

  testWidgets('the course card shows the hours Progress shows, or only those '
      'spent when the rest cannot be told', (tester) async {
    usePhone(tester, textScale: 1.4);
    final state = await _learner(MemoryProgress());
    final left = hoursLeftToB1(state, 'zz')!;
    expect(ProgressHours.of(state, 'zz').left, left);
    final view = courseView(state, 'zz')!;
    Future<void> pump(double? left) => pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: CourseCard(
            view: view,
            glyph: 'T',
            hours: (spent: 2, left: left),
          ),
        ),
      ),
      state: state,
    );
    await pump(left);
    final l10n = l10nOf(tester);
    expect(
      find.textContaining(l10n.pathHoursLeft(left.ceil())),
      findsOneWidget,
    );
    await pump(null);
    expect(find.text(l10n.pathHoursSpent(2)), findsOneWidget);
    expect(find.textContaining(l10n.pathHoursLeft(left.ceil())), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
