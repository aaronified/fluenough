// What the Decks tab works out for the path (device log, 0.13.2: 2.5 to 4 s
// per build): a unit nothing was taught in builds no queue for its due
// count, a deck is told unfinished by its first card left, and the course's
// path is worked out once for what it reads. Counts of builds, never time.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/speech/speech_engine.dart';
import 'package:fluenough/features/decks/path_model.dart';

const List<String> _codes = <String>['xa', 'xb'];

Map<String, String> _course() => <String, String>{
  for (final code in _codes)
    'decks/$code/$code-en-words.yaml':
        '''
schema: 1
id: $code-en-words
name: "Words"
language: { code: $code, iso639_3: ${code}x, name: "Language $code", script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
${[for (var i = 1; i <= 5; i++) '  - { id: $code-en-words-000$i, target: "t$i", native: "n$i", reading: "r$i" }'].join('\n')}
''',
};

void main() {
  late AppState state;

  setUp(() async {
    // Only xa has been studied: one answer, long overdue by the fixed clock.
    final progress = MemoryProgress()
      ..record(
        deckId: 'xa-en-words',
        cardId: 'xa-en-words-0001',
        mode: DrillMode.recognition,
        grade: 4,
        now: DateTime(2026, 1, 1, 9),
      );
    state = AppState.test(
      decks: MemoryDeckSource(_course()),
      progress: progress,
      speech: FixedSpeechEngine(onDevice: const <String>{}),
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: _codes,
        learningChosen: true,
      ),
    );
    addTearDown(state.dispose);
    await state.load();
    state.lazyOff = true;
  });

  test('a deck nothing was taught in builds no queue for its due count', () {
    final before = Map<String, int>.of(state.sessionBuilds);
    final untouched = state.decks.where((d) => d.language.code == 'xb');
    expect(state.dueInDecks(untouched.toList()), 0);
    expect(state.sessionBuilds['xb'], before['xb'], reason: 'no queue built');

    final studied = state.decks.where((d) => d.language.code == 'xa');
    expect(state.dueInDecks(studied.toList()), 1);
    expect(state.sessionBuilds['xa'], (before['xa'] ?? 0) + 1);
  });

  test('whether a deck is finished stops at the first card left to learn', () {
    final deck = state.deckById('xa-en-words')!;
    // A second answer drops what was worked out so far.
    state.progress.record(
      deckId: 'xa-en-words',
      cardId: 'xa-en-words-0002',
      mode: DrillMode.recognition,
      grade: 4,
      now: DateTime(2026, 1, 1, 9),
    );
    final before = state.learnChecks;
    expect(state.isFinished(deck), isFalse);
    expect(state.learnChecks - before, 1, reason: 'not all three left');
    expect(state.notStudiedIn(deck), 3);
  });

  test('the path is worked out once until what it reads changes', () {
    final first = courseView(state, 'xa')!;
    expect(courseView(state, 'xa'), same(first));
    expect(state.courseMemoComputed, 1);
    expect(first.units.single.due, 1);

    final today = state.buildSession(const DrillRequest.today(language: 'xa'));
    state.record(today.items.first, 4);
    final next = courseView(state, 'xa')!;
    expect(next, isNot(same(first)));
    expect(state.courseMemoComputed, 2);
  });
}
