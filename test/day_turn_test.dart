// The day on Today: it turns at midnight in an app left open and when the app
// is shown again (#2408), a review is there from the start of its day (#2407),
// a day finished early is met on Progress with its real minutes (#2403), and a
// course with nothing to learn never claims a finished day (#2406).
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:fluenough/app/achievements_holder.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/progress/practice_week.dart';
import 'package:fluenough/core/tts/tts_engine.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/stats/progress_numbers.dart';
import 'package:fluenough/features/today/today_page.dart';

import 'support/harness.dart';

String _deck(String id, {bool script = false}) =>
    '''
schema: 1
id: hi-en-$id
name: "$id"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
${script ? 'tags: [script]\n' : ''}cards:
  - { id: hi-en-$id-0001, target: "क", native: "one", reading: "ka" }
  - { id: hi-en-$id-0002, target: "ख", native: "two", reading: "kha" }
  - { id: hi-en-$id-0003, target: "ग", native: "three", reading: "ga" }
''';

AppState _state(
  DateTime Function() clock, {
  String deck = 'words',
  bool script = false,
  MemoryProgress? progress,
}) => AppState(
  catalog: DeckCatalog(
    MemoryDeckSource(<String, String>{
      'decks/hi/hi-en-$deck.yaml': _deck(deck, script: script),
      'decks/hi/hi-path.yaml':
          '''
schema: 1
kind: path
id: hi-path
language: hi
${script ? 'alphabet:\n  - hi-$deck\n' : ''}units:
  - [hi-$deck]
''',
    }),
  ),
  progress: progress ?? MemoryProgress(),
  tts: const NullTtsEngine(),
  clock: clock,
  progressRunner: progressInPlace,
  achievementsRunner: achievementsInPlace,
  settings: SettingsNotifier(
    spokenLanguages: const <String>['en'],
    learningLanguages: const <String>['hi'],
    learningChosen: true,
  ),
);

String _date(DateTime day) => DateFormat.MMMMEEEEd('en').format(day);

void main() {
  test('a card reviewed one morning is due from the start of its day, not '
      'from that time of day (#2407)', () async {
    var at = DateTime(2026, 3, 14, 9, 30);
    final progress = MemoryProgress()
      ..record(
        deckId: 'hi-en-words',
        cardId: 'hi-en-words-0001',
        mode: DrillMode.recognition,
        grade: 1,
        now: at,
      );
    final state = _state(() => at, progress: progress);
    addTearDown(state.dispose);
    await state.load();
    final deck = state.deckById('hi-en-words')!;
    expect(state.countsFor(deck).due, 0);
    expect(state.dueTomorrow(), 1);
    at = DateTime(2026, 3, 15, 0, 5);
    expect(state.countsFor(deck).due, 1);
    expect(
      state
          .buildSession(const DrillRequest.today(language: 'hi'))
          .due
          .map((i) => i.card.id),
      <String>['hi-en-words-0001'],
    );
  });

  testWidgets('Today moves to the new day at midnight, and when the app is '
      'shown again (#2408)', (tester) async {
    usePhone(tester);
    var at = DateTime(2026, 5, 5, 23, 59);
    final state = _state(
      () => at,
      progress: MemoryProgress()
        ..record(
          deckId: 'hi-en-words',
          cardId: 'hi-en-words-0001',
          mode: DrillMode.recognition,
          grade: 4,
          now: at,
        ),
    );
    addTearDown(state.dispose);
    await pumpApp(tester, state: state);
    final l10n = l10nOf(tester);
    expect(find.text(_date(DateTime(2026, 5, 5))), findsOneWidget);
    expect(find.text(l10n.todayNewWords(1)), findsOneWidget);

    at = DateTime(2026, 5, 6, 0, 0, 2);
    await tester.pump(const Duration(seconds: 62));
    await tester.pumpAndSettle();
    expect(find.text(_date(DateTime(2026, 5, 6))), findsOneWidget);
    expect(find.text(_date(DateTime(2026, 5, 5))), findsNothing);
    expect(find.text(l10n.todayNewWords(0)), findsOneWidget);

    // Left for two days with the phone asleep, no timer running.
    for (final lifecycle in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(lifecycle);
    }
    at = DateTime(2026, 5, 8, 10);
    for (final lifecycle in <AppLifecycleState>[
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(lifecycle);
    }
    await tester.pumpAndSettle();
    expect(find.text(_date(DateTime(2026, 5, 8))), findsOneWidget);
  });

  testWidgets('a course with nothing to learn says so on Today and on Decks, '
      'and claims no finished day (#2406)', (tester) async {
    usePhone(tester, textScale: 1.4);
    final now = DateTime(2026, 5, 5, 10);
    // Only letters, and the learner does not learn to read them, as with a
    // sign language learned without SignWriting.
    final state = _state(() => now, deck: 'letters', script: true);
    addTearDown(state.dispose);
    state.settings.setLearnsAlphabet('hi', false);
    await pumpScreen(tester, const TodayPage(), state: state);
    final l10n = l10nOf(tester);
    final plan = state.dailyPlanFor(state.languages.single);
    expect(plan.done, isFalse);
    expect(plan.fraction, 0);
    expect(find.text(l10n.todayNoLessons), findsOneWidget);
    expect(find.text(l10n.todayNoLessonsBody), findsOneWidget);
    expect(find.text(l10n.todayDailyDone), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text(l10n.todayNoLessons),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);

    await pumpScreen(tester, const DecksPage(), state: state);
    expect(find.text(l10n.todayNoLessons), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the week on Progress counts the minutes Today counts, and a finished '
      'day as met (#2403)', () async {
    final now = DateTime(2026, 5, 5, 10);
    final progress = MemoryProgress()
      ..record(
        deckId: 'hi-en-words',
        cardId: 'hi-en-words-0001',
        mode: DrillMode.recognition,
        grade: 4,
        now: now,
        elapsed: const Duration(seconds: 20),
      );
    final state = _state(() => now, progress: progress);
    addTearDown(state.dispose);
    await state.load();
    PracticeDay today() => state.progressNumbers.of('hi')!.mastery.week.last;
    expect(today().spent.inMinutes, 0);
    expect(today().mark, DayMark.some);

    state.settings.addClockTime('hi', now, const Duration(minutes: 4));
    expect(today().spent.inMinutes, 4);
    expect(
      today().spent.inMinutes,
      state.dailyPlanFor(state.languages.single).totalMinutes,
    );
    expect(today().mark, DayMark.some);

    state.settings.finishDay('hi', now, 15);
    expect(today().spent.inMinutes, 4);
    expect(today().mark, DayMark.met);

    // Deleting the day's study data takes both.
    state.settings.clearStudyTime('hi');
    expect(today().spent.inMinutes, 0);
    expect(today().mark, DayMark.some);
  });
}
