// What an update and a restore leave of the offers, the wish to review and
// the review tests (wiki/Plan-Onboarding.md, section 11).

import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/backup_files.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/setup.dart';
import 'package:fluenough/core/backup/app_backup.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/review/review_pairs.dart';

import 'support/picker.dart';
import 'support/review_fixture.dart';

final DateTime _now = DateTime(2026, 9, 28, 19);

/// An app on a small course, loaded, with [settings] and [progress].
Future<AppState> _app({
  SettingsNotifier? settings,
  MemoryProgress? progress,
}) async {
  final state = AppState.test(
    decks: MemoryDeckSource(reviewCourse()),
    settings: settings ?? SettingsNotifier(),
    progress: progress,
    now: _now,
    // As on a phone: no hint counts as met before anything was answered.
    freshHints: true,
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

/// A phone in use before the offers were kept: Hindustani answered, setup
/// finished, the reminder on.
Future<AppState> _used({SettingsNotifier? settings}) async {
  final progress = MemoryProgress()
    ..record(
      deckId: 'hi-en-first-words',
      cardId: 'hi-0231',
      mode: DrillMode.recognition,
      grade: 3,
      now: _now.subtract(const Duration(days: 1)),
      elapsed: const Duration(seconds: 2),
    );
  return _app(
    settings:
        settings ??
        (SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: const <String>['hi'],
          learningChosen: true,
        )..reminder = true),
    progress: progress,
  );
}

AppBackup _backup(String log, Map<String, String> settings) => AppBackup(
  appVersion: '0.5.0',
  schemaVersion: 7,
  createdAt: _now,
  log: log,
  settings: settings,
);

/// The ids of the offers [state] holds as [outcome].
Set<String> _ended(AppState state, IntroOutcome outcome) => <String>{
  for (final MapEntry(:key, :value) in state.settings.intros.entries.entries)
    if (value.outcome == outcome) key,
};

void main() {
  group('an update', () {
    test('marks what the history shows as met, so that nothing is offered '
        'twice', () async {
      final state = await _used();
      expect(state.settings.intros.version, kIntroVersion);
      expect(_ended(state, IntroOutcome.done), <String>{
        IntroId.swipe,
        IntroId.sound,
        IntroId.languageBar,
        IntroId.level('hi'),
        IntroId.levelCard('hi'),
        IntroId.languages,
        IntroId.speaking,
        IntroId.reminder,
      });
    });

    test('marks nothing on a new install', () async {
      final state = await _app();
      expect(state.settings.intros.version, kIntroVersion);
      expect(state.settings.intros.entries, isEmpty);
    });

    test('is filled once: history since is left to the offers', () async {
      final state = await _used(
        settings: SettingsNotifier(
          learningLanguages: const <String>['hi'],
          learningChosen: true,
        )..intros = Intros(version: kIntroVersion, filled: DateTime(2026, 9)),
      );
      expect(state.settings.intros.entries, isEmpty);
    });
  });

  group('a restore', () {
    test('of a backup from before the offers were kept marks what its history '
        'shows, and keeps what this phone refused', () async {
      final source = await _used();
      final old = _backup(
        source.progress.exportJsonl(),
        <String, String>{...source.settings.toStored()}..remove('intros'),
      );
      final phone = await _app();
      phone.settings.intros = phone.settings.intros.ended(
        IntroId.reminder,
        IntroOutcome.refused,
      );

      await phone.backups.restore(old, fromFile: true);
      await pumpEventQueue();

      expect(_ended(phone, IntroOutcome.refused), <String>{IntroId.reminder});
      expect(
        _ended(phone, IntroOutcome.done),
        containsAll(<String>[IntroId.level('hi'), IntroId.speaking]),
      );
    });

    test('of a backup from before an answer keeps the answer', () async {
      final phone = await _app();
      phone.settings
        ..reviewWish = true
        ..intros = phone.settings.intros.ended(
          IntroId.reviewAsk,
          IntroOutcome.done,
        );

      await phone.backups.restore(
        _backup(phone.progress.exportJsonl(), const <String, String>{}),
        fromFile: true,
      );
      await pumpEventQueue();

      expect(phone.settings.reviewWish, isTrue);
      expect(
        phone.settings.intros[IntroId.reviewAsk]?.outcome,
        IntroOutcome.done,
      );
    });

    test('takes reviewing left on with no code as a wish to review', () async {
      final phone = await _app();
      expect(phone.settings.reviewWish, isFalse);
      await phone.backups.restore(
        _backup(phone.progress.exportJsonl(), const <String, String>{
          'review_decks': 'true',
        }),
        fromFile: true,
      );
      await pumpEventQueue();
      expect(phone.settings.reviewWish, isTrue);
    });

    test(
      'adds the backup\'s review tests to this phone\'s, which stand',
      () async {
        final phone = await _app();
        final here = (day: DateTime(2026, 9, 20), native: 'en', result: 'B1');
        final there = (day: DateTime(2026, 9, 1), native: 'en', result: 'A2');
        phone.settings.reviewTests = <String, ReviewTestRecord>{'te': here};

        await phone.backups.restore(
          _backup(phone.progress.exportJsonl(), <String, String>{
            'review_tests': reviewTestsToStored(<String, ReviewTestRecord>{
              'te': there,
              'hi': there,
            }),
          }),
          fromFile: true,
        );
        await pumpEventQueue();

        expect(phone.settings.reviewTests, <String, ReviewTestRecord>{
          'te': here,
          'hi': there,
        });
      },
    );
  });

  test('a backup of the learner\'s own, made or restored, is remembered: the '
      'kept ones are pruned and cannot say', () async {
    final made = AppState.test(
      decks: MemoryDeckSource(reviewCourse()),
      backupFiles: FixedBackupFiles(),
    );
    addTearDown(made.dispose);
    await made.load();
    expect(made.settings.intros[IntroId.backup], isNull);
    expect(await made.backups.backUpNow(), isTrue);
    expect(made.settings.intros[IntroId.backup]?.outcome, IntroOutcome.done);

    final restored = await _app();
    await restored.backups.restore(
      _backup(restored.progress.exportJsonl(), const <String, String>{}),
      fromFile: true,
    );
    await pumpEventQueue();
    expect(
      restored.settings.intros[IntroId.backup]?.outcome,
      IntroOutcome.done,
    );
  });

  test('setup\'s answers make the same reviewer before they are saved as '
      'after', () async {
    const teEn = ReviewPair('te', 'en');
    final state = await _app();
    final setup = SetupAnswers(
      state,
      draft: SetupDraft()
        ..app = 'en'
        ..known['te'] = <String, int>{
          'speak': SkillLevel.getBy,
          'hear': SkillLevel.getBy,
          'read:telugu': SkillLevel.getBy,
          'write:telugu': SkillLevel.getBy,
        },
    )..begin(pickerSpokenList);
    expect(setup.reviewer.canReview(teEn), isTrue);
    setup.save();
    expect(state.reviewerLanguages().canReview(teEn), isTrue);
  });

  test('the wish and the tests are the reviewer\'s part of a backup', () {
    expect(
      AppBackup.reviewerKeys,
      containsAll(<String>['review_wish', 'review_tests']),
    );
    expect(AppBackup.reviewerKeys, isNot(contains('intros')));
  });
}
