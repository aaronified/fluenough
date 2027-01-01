// The app's own records in the settings (a fact shown, a badge earned, the
// update check's answers, the version whose news was seen) are read by no
// queue, so their notifications keep what is kept for the queues and for
// Today (wiki/Plan-Refactor.md, batch 2). What is kept must be what a fresh
// state works out, and an answer, a setting and a deck change must still
// work everything out again. Counts of builds, never time.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_work.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/speech/speech_engine.dart';
import 'package:fluenough/features/today/today_numbers.dart';
import 'package:flutter_test/flutter_test.dart';

// The queues are stamped with the clock in 30 s steps: a fixed clock keeps
// the stamp from changing in the middle of a test.
final DateTime _now = DateTime(2026, 10, 31, 9);

const List<String> _codes = <String>['xa', 'xb', 'xc'];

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
${[for (var i = 1; i <= 8; i++) '  - { id: $code-en-words-${i.toString().padLeft(4, '0')}, target: "t$i", native: "n$i", reading: "r$i" }'].join('\n')}
''',
};

/// Two words of each language answered long ago, so that each has reviews
/// due and new words left.
MemoryProgress _progress() {
  final progress = MemoryProgress();
  for (final code in _codes) {
    for (final n in <int>[1, 2]) {
      progress.record(
        deckId: '$code-en-words',
        cardId: '$code-en-words-000$n',
        mode: DrillMode.recognition,
        grade: 4,
        now: DateTime(2026, 1, 1, 9),
      );
    }
  }
  return progress;
}

SettingsNotifier _settings() => SettingsNotifier(
  spokenLanguages: const <String>['en'],
  learningLanguages: _codes,
  learningChosen: true,
);

/// Each own record, by what it is, as the app writes it.
final Map<String, void Function(SettingsNotifier)> _records =
    <String, void Function(SettingsNotifier)>{
      'a fact shown': (s) => s.markFactShown('xa', 'fact-1', _now),
      'a badge earned': (s) =>
          s.rememberAchievements('xa', <String, DateTime>{'level-a1': _now}),
      'the time of the update check': (s) => s.lastUpdateCheck = _now,
      'the newest release': (s) => s.latestRelease = '99.0.0',
      'an update downloaded': (s) => s.pendingUpdate = '99.0.0',
      'the version whose news was seen': (s) => s.lastSeenVersion = '0.21.0',
    };

void main() {
  Future<AppState> make(SettingsNotifier settings) async {
    final state = AppState.test(
      now: _now,
      decks: MemoryDeckSource(_course()),
      progress: _progress(),
      speech: FixedSpeechEngine(onDevice: const <String>{}),
      settings: settings,
    );
    addTearDown(state.dispose);
    await state.load();
    state.lazyOff = true;
    // The launch's voice check has answered before anything is kept.
    await state.refreshVoices();
    return state;
  }

  DrillRequest today(String code) => DrillRequest.today(language: code);

  List<String> idsOf(AppState state, String code) => <String>[
    for (final item in state.buildSession(today(code)).items)
      '${item.card.id}/${item.mode.name}',
  ];

  Map<String, int> buildAll(AppState state) {
    for (final code in _codes) {
      state.buildSession(today(code));
    }
    return Map<String, int>.of(state.sessionBuilds);
  }

  /// What of Today's numbers a queue decides.
  List<Object?> told(TodayNumbers numbers) => <Object?>[
    numbers.hasDecks,
    numbers.due,
    numbers.bySkill,
    numbers.dueIn,
    numbers.revisable,
    numbers.noVoice,
    numbers.streak,
    numbers.newWords,
    numbers.newLetters,
    <Object?>[
      for (final plan in numbers.daily)
        (plan.language.code, plan.due, plan.newAvailable, plan.goalMinutes),
    ],
  ];

  test(
    'the fixture has reviews due, so a kept queue is not an empty one',
    () async {
      final state = await make(_settings());
      for (final code in _codes) {
        expect(idsOf(state, code), isNotEmpty, reason: code);
        expect(state.languageHasWork(code), isTrue, reason: code);
      }
      expect(TodayNumbers.of(state).due, greaterThan(0));
    },
  );

  for (final MapEntry(key: what, value: write) in _records.entries) {
    test('$what keeps the queues and Today, which are what a fresh state '
        'works out', () async {
      final state = await make(_settings());
      final first = state.buildSession(today('xa'));
      final numbers = TodayNumbers.of(state);
      final work = <bool>[
        for (final code in _codes) state.languageHasWork(code),
      ];
      // Taken last: Today's numbers build more queues than the three here.
      final before = buildAll(state);
      final worked = Map<String, int>.of(state.queueCounts.todayWorked);
      final dropped = Map<String, int>.of(state.queueCounts.keptDropped);

      var settingsTold = 0;
      final during = <bool>[];
      state.settings.addListener(() {
        settingsTold++;
        during.add(state.settings.notifyingOwnRecord);
      });
      write(state.settings);

      expect(settingsTold, 1, reason: 'the store and the screens are told');
      expect(during, <bool>[true]);
      expect(state.settings.notifyingOwnRecord, isFalse);

      // Nothing was built again, and the very same values are handed out.
      expect(buildAll(state), before);
      expect(state.buildSession(today('xa')), same(first));
      expect(TodayNumbers.of(state), same(numbers));
      expect(<bool>[
        for (final code in _codes) state.languageHasWork(code),
      ], work);
      expect(state.queueCounts.todayWorked, worked);
      expect(state.queueCounts.keptDropped, dropped);

      // A state that starts with the record written works out the same.
      final settings = _settings();
      write(settings);
      final fresh = await make(settings);
      for (final code in _codes) {
        expect(idsOf(state, code), idsOf(fresh, code), reason: code);
        expect(
          state.languageHasWork(code),
          fresh.languageHasWork(code),
          reason: code,
        );
      }
      expect(told(TodayNumbers.of(state)), told(TodayNumbers.of(fresh)));
    });
  }

  test('an answer works its language and Today out again', () async {
    final state = await make(_settings());
    // Today first: its numbers build more queues than the three counted.
    final numbers = TodayNumbers.of(state);
    final before = buildAll(state);
    // A record written first must not keep what the answer changes.
    state.settings.latestRelease = '99.0.0';

    state.record(state.buildSession(today('xa')).items.first, 4);

    final after = buildAll(state);
    expect(after['xa'], before['xa']! + 1);
    expect(after['xb'], before['xb'], reason: 'another language is kept');
    final next = TodayNumbers.of(state);
    expect(next, isNot(same(numbers)));
    expect(
      state.queueCounts.todayWorked.keys.where((why) => why.contains('answer')),
      hasLength(1),
    );
  });

  test('a setting the learner changes works every language and Today out '
      'again', () async {
    final state = await make(_settings());
    // Today first: its numbers build more queues than the three counted.
    final numbers = TodayNumbers.of(state);
    final before = buildAll(state);

    state.settings.autoAdjust = !state.settings.autoAdjust;

    final after = buildAll(state);
    for (final code in _codes) {
      expect(after[code], before[code]! + 1, reason: code);
    }
    expect(TodayNumbers.of(state), isNot(same(numbers)));
    expect(
      state.queueCounts.todayWorked.keys.where(
        (why) => why.contains('settings'),
      ),
      hasLength(1),
    );
    expect(
      state.queueCounts.keptDropped.keys.every(
        (why) => why.contains('settings'),
      ),
      isTrue,
    );
    expect(state.queueCounts.keptDropped, isNotEmpty);
  });

  test('a deck change works every language and Today out again', () async {
    final state = await make(_settings());
    // Today first: its numbers build more queues than the three counted.
    final numbers = TodayNumbers.of(state);
    final before = buildAll(state);

    await state.reloadDecks();

    final after = buildAll(state);
    for (final code in _codes) {
      expect(after[code], before[code]! + 1, reason: code);
    }
    expect(TodayNumbers.of(state), isNot(same(numbers)));
    expect(state.queueCounts.structural['decks reloaded'], 1);
  });

  test('a setting changed by a listener while a record is told still works '
      'everything out again', () async {
    final state = await make(_settings());
    // Today first: its numbers build more queues than the three counted.
    final numbers = TodayNumbers.of(state);
    final before = buildAll(state);

    var changed = false;
    state.settings.addListener(() {
      if (changed) return;
      changed = true;
      state.settings.autoAdjust = !state.settings.autoAdjust;
    });
    state.settings.latestRelease = '99.0.0';

    expect(changed, isTrue);
    final after = buildAll(state);
    for (final code in _codes) {
      expect(after[code], before[code]! + 1, reason: code);
    }
    expect(TodayNumbers.of(state), isNot(same(numbers)));
  });

  group('the settings say which notification is a record\'s', () {
    test('only while a record is told', () {
      final settings = SettingsNotifier();
      final seen = <bool>[];
      settings.addListener(() => seen.add(settings.notifyingOwnRecord));

      settings.autoAdjust = !settings.autoAdjust;
      settings.latestRelease = '99.0.0';
      settings.autoAdjust = !settings.autoAdjust;

      expect(seen, <bool>[false, true, false]);
      expect(settings.notifyingOwnRecord, isFalse);
    });

    test('a setting changed inside a record\'s notification is told as a '
        'setting, and the record\'s carries on as a record\'s', () {
      final settings = SettingsNotifier();
      final seen = <String>[];
      var nested = false;
      settings
        ..addListener(() {
          seen.add('first ${settings.notifyingOwnRecord}');
          if (nested) return;
          nested = true;
          settings.autoAdjust = !settings.autoAdjust;
        })
        ..addListener(() => seen.add('second ${settings.notifyingOwnRecord}'));

      settings.pendingUpdate = '99.0.0';

      expect(seen, <String>[
        // The record's notification reaches the first listener,
        'first true',
        // which changes a setting: both are told of it as a setting,
        'first false',
        'second false',
        // and the record's then reaches the second.
        'second true',
      ]);
      expect(settings.notifyingOwnRecord, isFalse);
    });
  });
}
