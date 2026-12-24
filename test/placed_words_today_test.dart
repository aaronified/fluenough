// Placed words are not today's work: they are no answer, no new word and no
// milestone (#2411); what is due, the tiles and the plan follow the course's
// choice for them (#2412, #2413); spot checks are a few a day (#2414); and
// the hours left count what Today still teaches (#2415).
import 'package:fluenough/app/achievements_holder.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/fsrs_tuner.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/pacing.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/progress/recent_answers.dart';
import 'package:fluenough/core/scheduling/placed_review.dart';
import 'package:fluenough/core/tts/tts_engine.dart';
import 'package:fluenough/features/decks/course_hours.dart';
import 'package:fluenough/features/stats/progress_numbers.dart';
import 'package:fluenough/features/today/today_numbers.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _now = DateTime(2026, 9, 28, 19);

const List<String> _sounds = <String>[
  'ka',
  'kha',
  'ga',
  'gha',
  'ca',
  'cha',
  'ja',
  'jha',
  'ta',
  'tha',
];

const List<String> _letters = <String>[
  'क',
  'ख',
  'ग',
  'घ',
  'च',
  'छ',
  'ज',
  'झ',
  'ट',
  'ठ',
];

/// The placed decks, each of [_perDeck] words, and the deck after them.
const int _placedDecks = 12;
const int _perDeck = 5;

String _cardId(int deck, int n) =>
    'hi-en-u$deck-${n.toString().padLeft(4, '0')}';

String _deck(int deck) =>
    '''
schema: 1
id: hi-en-u$deck
name: "u$deck"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
${<String>[for (var n = 1; n <= _perDeck; n++) '  - { id: ${_cardId(deck, n)}, target: "${_letters[deck % 10]}${_letters[n]}${_letters[deck ~/ 10]}", native: "u$deck word $n", reading: "${_sounds[deck % 10]}${_sounds[n]}${_sounds[deck ~/ 10]}" }'].join('\n')}
''';

/// A learner whose first [_placedDecks] units placement credited [daysAgo]
/// days ago in Recognition, one unit still to learn. The credit is recorded
/// as placement writes it: grade 5, no time, no answer.
/// The app's clock is [clock], or stands at [_now].
Future<AppState> _placed({
  int daysAgo = 0,
  bool byDeck = true,
  DateTime Function()? clock,
}) async {
  final at = _now.subtract(Duration(days: daysAgo));
  final progress = MemoryProgress();
  for (var d = 0; d < _placedDecks; d++) {
    for (var n = 1; n <= _perDeck; n++) {
      progress.record(
        deckId: 'hi-en-u$d',
        cardId: _cardId(d, n),
        mode: DrillMode.recognition,
        grade: 5,
        now: at,
      );
    }
  }
  final state = AppState(
    catalog: DeckCatalog(
      MemoryDeckSource(<String, String>{
        for (var d = 0; d <= _placedDecks; d++)
          'decks/hi/hi-en-u$d.yaml': _deck(d),
        'decks/hi/hi-path.yaml':
            '''
schema: 1
kind: path
id: hi-path
language: hi
units:
${<String>[for (var d = 0; d <= _placedDecks; d++) '  - [hi-u$d]'].join('\n')}
''',
      }),
    ),
    progress: progress,
    tts: const NullTtsEngine(),
    clock: clock ?? () => _now,
    fitRunner: fitInPlace,
    paceRunner: paceInPlace,
    progressRunner: progressInPlace,
    achievementsRunner: achievementsInPlace,
    settings: SettingsNotifier(
      spokenLanguages: const <String>['en'],
      learningLanguages: const <String>['hi'],
      learningChosen: true,
    ),
  );
  addTearDown(state.dispose);
  await state.load();
  state.settings.addPlacedAt('hi', at.millisecondsSinceEpoch ~/ 1000);
  if (byDeck) {
    state.settings.placedDecks = <String>{
      for (var d = 0; d < _placedDecks; d++) 'hi-en-u$d',
    };
  }
  return state;
}

const DrillRequest _today = DrillRequest.today(language: 'hi');

void main() {
  group('on the day of placement (#2411)', () {
    test('nothing was practised, and no word is new today', () async {
      final state = await _placed();
      expect(state.progress.practisedOn(_now), isFalse);
      expect(state.progress.streakAt(_now), 0);
      expect(state.newWordsToday(_now), 0);
      expect(state.dailyResult('hi').total, 0);
      expect(TodayNumbers.of(state).newWords, 0);
      expect(
        TodayNumbers.of(state).week.last.status,
        isNot(WeekDayStatus.done),
      );
    });

    test(
      'a letter placement credited is no new letter, one learned is (#2480)',
      () async {
        final progress = MemoryProgress()
          ..record(
            deckId: 'hi-en-letters',
            cardId: 'hi-en-letters-0001',
            mode: DrillMode.recognition,
            grade: 5,
            now: _now,
          );
        final state = AppState.test(
          decks: MemoryDeckSource(const <String, String>{
            'decks/hi/hi-en-letters.yaml': '''
schema: 1
id: hi-en-letters
name: "Letters"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: hi-en-letters-0001, target: "क", native: "ka", reading: "ka" }
  - { id: hi-en-letters-0002, target: "ख", native: "kha", reading: "kha" }
''',
            'decks/hi/hi-path.yaml': '''
schema: 1
kind: path
id: hi-path
language: hi
alphabet:
  - hi-letters
units:
  - [hi-letters]
''',
          }),
          progress: progress,
          now: _now,
        );
        addTearDown(state.dispose);
        await state.load();
        expect(state.newWordsToday(_now), 0);
        expect(state.newLettersToday(_now), 0);
        progress.record(
          deckId: 'hi-en-letters',
          cardId: 'hi-en-letters-0002',
          mode: DrillMode.recognition,
          grade: 4,
          now: _now,
          elapsed: const Duration(seconds: 4),
        );
        expect(state.newWordsToday(_now), 1);
        expect(state.newLettersToday(_now), 1);
      },
    );

    test('a real answer the same day counts, and is the only one', () async {
      final state = await _placed();
      state.progress.record(
        deckId: 'hi-en-u$_placedDecks',
        cardId: _cardId(_placedDecks, 1),
        mode: DrillMode.recognition,
        grade: 4,
        now: _now,
        elapsed: const Duration(seconds: 4),
      );
      expect(state.progress.streakAt(_now), 1);
      expect(state.newWordsToday(_now), 1);
      expect(state.dailyResult('hi').total, 1);
    });

    test('a placed word answered later is dated by the answer, not by the '
        'credit', () async {
      final state = await _placed(daysAgo: 30);
      final card = _cardId(0, 1);
      expect(RecentAnswers(state.progress.log).firstPassed(card), isNull);
      expect(RecentAnswers(state.progress.log).firstAnswered(card), isNull);
      state.progress.record(
        deckId: 'hi-en-u0',
        cardId: card,
        mode: DrillMode.recognition,
        grade: 4,
        now: _now,
        elapsed: const Duration(seconds: 4),
      );
      expect(RecentAnswers(state.progress.log).firstPassed(card), _now);
    });
  });

  group('when the credit falls due', () {
    test('Keep reviewing makes every placed word due', () async {
      final state = await _placed(daysAgo: 400);
      state.settings.setPlacedReview('hi', PlacedReview.keepReviewing);
      expect(
        state.buildSession(_today).due,
        hasLength(_placedDecks * _perDeck),
      );
    });

    test(
      'Spot-check asks at most ten words of the course a day, those '
      'already asked today included, and none is a backlog (#2414)',
      () async {
        final state = await _placed(daysAgo: 400);
        final due = state.buildSession(_today).due;
        expect(due, hasLength(kSpotChecksPerDay));
        final plan = state.dailyPlanFor(state.languages.single);
        expect(plan.split.catchingUp, isFalse);

        for (final item in due.take(4)) {
          state.record(item, 4, elapsed: const Duration(seconds: 4));
        }
        expect(
          state.buildSession(_today).due,
          hasLength(kSpotChecksPerDay - 4),
        );
      },
    );

    test(
      'credit in decks that are not placed follows the choice too',
      () async {
        final state = await _placed(daysAgo: 400, byDeck: false);
        expect(state.buildSession(_today).due, hasLength(kSpotChecksPerDay));
        state.settings.setPlacedReview('hi', PlacedReview.setInStone);
        expect(state.buildSession(_today).due, isEmpty);
      },
    );

    test('in decks that are not placed, the words asked today still count '
        'toward the ten, and later reviews of a word do not (#2414)', () async {
      final state = await _placed(daysAgo: 400, byDeck: false);
      for (final item in state.buildSession(_today).due.take(4)) {
        state.record(item, 4, elapsed: const Duration(seconds: 4));
      }
      expect(state.buildSession(_today).due, hasLength(kSpotChecksPerDay - 4));

      // A word asked long ago is the learner's own: reviewed again today, it
      // is no spot check.
      final other = await _placed(daysAgo: 400, byDeck: false);
      for (final at in <DateTime>[
        _now.subtract(const Duration(days: 300)),
        _now,
      ]) {
        other.progress.record(
          deckId: 'hi-en-u0',
          cardId: _cardId(0, 1),
          mode: DrillMode.recognition,
          grade: 4,
          now: at,
          elapsed: const Duration(seconds: 4),
        );
      }
      expect(other.buildSession(_today).due, hasLength(kSpotChecksPerDay));
    });

    test('the badges follow the clock, as the day does, with no answer '
        'between (#2412)', () async {
      var at = _now;
      final state = await _placed(clock: () => at);
      state.settings.setPlacedReview('hi', PlacedReview.keepReviewing);
      final deck = state.deckById('hi-en-u0')!;
      expect(state.countsFor(deck).due, 0);
      at = _now.add(const Duration(days: 400));
      expect(state.countsFor(deck).due, _perDeck);
    });

    test('Set in stone leaves no badge, tile or widget count, and the deck '
        'can still be practised (#2412)', () async {
      final state = await _placed(daysAgo: 400);
      state.settings.setPlacedReview('hi', PlacedReview.setInStone);
      final deck = state.deckById('hi-en-u0')!;
      expect(state.countsFor(deck).due, 0);
      expect(TodayNumbers.of(state).bySkill[Skill.recognition], 0);
      expect(TodayNumbers.of(state).anyWaiting, isFalse);
      expect(state.homeWidgetSummary()!.dueToday, 0);
      expect(
        state.buildSession(DrillRequest.deck('hi-en-u0')).due,
        hasLength(_perDeck),
      );
    });

    test('the badges of the decks add up to what the day asks', () async {
      final state = await _placed(daysAgo: 400);
      var badges = 0;
      for (var d = 0; d <= _placedDecks; d++) {
        badges += state.countsFor(state.deckById('hi-en-u$d')!).due;
      }
      expect(badges, state.buildSession(_today).due.length);
    });

    test('the tiles count the words the plan spot-checks, and not the '
        'skills of placed words never asked (#2413)', () async {
      final state = await _placed(daysAgo: 400);
      final tiles = TodayNumbers.of(state).bySkill;
      expect(tiles[Skill.recognition], kSpotChecksPerDay);
      expect(tiles[Skill.production], 0);
    });
  });

  group('hours left (#2415)', () {
    test('count the words still to learn, however quick the credit was, and '
        'leave out what is set in stone', () async {
      final state = await _placed(daysAgo: 1);
      final spot = courseHours(state, 'hi').left;
      state.settings.setPlacedReview('hi', PlacedReview.setInStone);
      final stone = courseHours(state, 'hi').left;
      expect(stone, greaterThan(0), reason: 'one unit is still to learn');
      expect(stone, lessThan(spot));
    });
  });
}
