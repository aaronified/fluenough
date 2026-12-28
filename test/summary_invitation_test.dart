// The summary's invitation (wiki/Plan-Onboarding.md, sections 6, 8 and 13):
// the reviewing question and the daily reminder, one at a time, by the pace
// rules.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/invitations.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/reminder_scheduler.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/onboarding/pace.dart';
import 'package:fluenough/core/review/review_pairs.dart';
import 'package:fluenough/features/placement/find_level_preparing.dart';
import 'package:fluenough/features/summary/summary_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';

import 'support/fake_reminder_scheduler.dart';
import 'support/harness.dart';
import 'support/picker.dart';
import 'support/review_fixture.dart';
import 'support/v3_small_bank.dart';

/// The day the tests start on.
final DateTime _start = DateTime(2026, 9, 28, 19);

/// Offers filled before [_start], as an install some weeks old has them: its
/// Telugu course was started, so that course's level test is offered no more.
Intros _filled() => Intros(
  version: kIntroVersion,
  filled: DateTime(2026, 9, 1),
).ended(IntroId.level('te'), IntroOutcome.done);

/// Learns Telugu and speaks English only, so has no course to review.
SettingsNotifier _learner() => SettingsNotifier(
  spokenLanguages: const <String>['en'],
  learningLanguages: const <String>['te'],
  learningChosen: true,
)..intros = _filled();

/// Learns Telugu, speaks it and English, and reads both: can review it.
SettingsNotifier _reviewer() =>
    SettingsNotifier(
        spokenLanguages: const <String>['en', 'te'],
        learningLanguages: const <String>['te'],
        learningChosen: true,
      )
      ..scriptsRead = const <String, bool>{'en': true, 'te': true}
      ..intros = _filled();

/// An app [day] days after [_start], on the small Telugu course, with an
/// answer on each of the days [practised], counted the same way. Without
/// [bankReady], a test's questions are never made, so it stays on the screen
/// that says they are being made.
Future<AppState> _state(
  SettingsNotifier settings, {
  int day = 0,
  List<int> practised = const <int>[0],
  ReminderScheduler? scheduler,
  bool testable = true,
  bool bankReady = true,
}) async {
  final progress = MemoryProgress();
  for (final at in practised) {
    progress.record(
      deckId: wordsDeck,
      cardId: plainCard,
      mode: DrillMode.recognition,
      grade: 4,
      now: _start.add(Duration(days: at)),
    );
  }
  final state = AppState.test(
    bankRunner: bankReady ? (_, _, _, _) async => smallV3Bank() : null,
    decks: MemoryDeckSource(reviewCourse(testable: testable)),
    progress: progress,
    settings: settings,
    reminderScheduler: scheduler ?? FakeReminderScheduler(),
    now: _start.add(Duration(days: day)),
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

/// The summary of a lesson of Telugu just finished, [answered] or not.
SessionResult _lesson(AppState state, {bool answered = true}) => SessionResult(
  answers: <SessionAnswer>[
    if (answered)
      const SessionAnswer(
        skill: Skill.recognition,
        grade: 4,
        time: Duration(seconds: 4),
      ),
  ],
  startedAt: state.now().subtract(const Duration(minutes: 2)),
  endedAt: state.now(),
  language: 'te',
  lesson: true,
);

final Finder _card = find.byKey(const ValueKey<String>('summary-invitation'));

Future<void> _open(
  WidgetTester tester,
  AppState state, {
  bool answered = true,
  ThemeMode mode = ThemeMode.light,
}) async {
  await pumpScreen(
    tester,
    SummaryPage(result: _lesson(state, answered: answered)),
    state: state,
    themeMode: mode,
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The summary shows no invitation: with one, Done is the quieter button.
void _expectNone(WidgetTester tester) {
  expect(_card, findsNothing);
  expect(
    find.widgetWithText(FilledButton, l10nOf(tester).commonDone),
    findsOneWidget,
  );
}

Intro? _offer(AppState state, String id) => state.settings.intros[id];

const List<int> _fourDays = <int>[-3, -2, -1, 0];

void main() {
  group('the reviewing question on the summary', () {
    testWidgets('comes from a day after the offers were filled, and leaving '
        'it counts as asked', (tester) async {
      usePhone(tester);
      // As the fill leaves a course already started: no level to offer.
      final settings = _reviewer()
        ..intros = Intros(
          version: kIntroVersion,
          filled: _start,
        ).ended(IntroId.level('te'), IntroOutcome.done);
      final same = await _state(settings);
      await _open(tester, same);
      _expectNone(tester);

      final state = await _state(_reviewer());
      await _open(tester, state);
      expect(_offer(state, IntroId.reviewAsk)?.days, <DateTime>[
        DateTime(2026, 9, 28),
      ]);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewAskTitle), findsOneWidget);
      expect(
        find.text(l10n.reviewAskBody('Telugu', 'English')),
        findsOneWidget,
      );
      expect(find.text(l10n.reviewQuestionNo), findsOneWidget);
      expect(find.text(l10n.reviewQuestionYes), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, l10n.commonDone),
        findsOneWidget,
      );

      await _open(tester, state);
      _expectNone(tester);
    });

    testWidgets('No ends it', (tester) async {
      usePhone(tester);
      final state = await _state(_reviewer());
      await _open(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      await _tap(tester, find.text(l10n.reviewQuestionNo));
      expect(_card, findsNothing);
      expect(_offer(state, IntroId.reviewAsk)?.outcome, IntroOutcome.refused);
      expect(state.settings.reviewWish, isFalse);
      expect(
        find.widgetWithText(FilledButton, l10n.commonDone),
        findsOneWidget,
      );
    });

    testWidgets('Yes holds the test offer in the card; Later closes it', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state(_reviewer());
      await _open(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      await _tap(tester, find.text(l10n.reviewQuestionYes));
      expect(find.text(l10n.reviewTestOfferTitle), findsOneWidget);
      expect(find.text(l10n.reviewTestOfferBody('Telugu')), findsOneWidget);
      expect(state.settings.reviewWish, isTrue);
      expect(state.reviewing.code, isNull);

      await _tap(tester, find.text(l10n.webInstallLater));
      expect(_card, findsNothing);
      expect(state.settings.reviewPairs, isNull);
    });

    testWidgets('Take the test ticks the course and opens it', (tester) async {
      usePhone(tester);
      final state = await _state(_reviewer(), bankReady: false);
      await pumpScreen(
        tester,
        withLanguageList(SummaryPage(result: _lesson(state))),
        state: state,
      );
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      await _tap(tester, find.text(l10n.reviewQuestionYes));
      await _tap(tester, find.text(l10n.reviewTestTake));
      await settleAssets(tester);
      // The first screen of the run, while its questions are made.
      expect(find.byType(FindLevelPreparingPage), findsOneWidget);
      expect(state.settings.reviewPairs, <String>{
        const ReviewPair('te', 'en').key,
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('Yes turns reviewing on where no course has a test', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state(_reviewer(), testable: false);
      await _open(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewAskNoteNoTest), findsOneWidget);
      await _tap(tester, find.text(l10n.reviewQuestionYes));
      expect(
        find.text(l10n.reviewAskOnTitle(l10n.reviewSettingsSwitch)),
        findsOneWidget,
      );
      expect(state.reviewing.on, isTrue);
      expect(state.reviewing.code, isNotNull);
      await _tap(tester, find.text(l10n.commonGotIt));
      expect(_card, findsNothing);
    });
  });

  group('the day the offers were filled', () {
    testWidgets('as an update or a restore fills them, brings no invitation', (
      tester,
    ) async {
      // As the fill leaves a course already started: no level to offer.
      final settings = _learner()
        ..intros = Intros(
          version: kIntroVersion,
          filled: _start,
        ).ended(IntroId.level('te'), IntroOutcome.done);
      final same = await _state(settings, practised: _fourDays);
      expect(same.summaryInvitation(same.languages.single), isNull);

      final next = await _state(
        settings,
        day: 1,
        practised: <int>[..._fourDays, 1],
      );
      expect(
        next.summaryInvitation(next.languages.single),
        Introduction.reminder,
      );
    });
  });

  group('the daily reminder on the summary', () {
    testWidgets('comes on the fourth day of practice, not before', (
      tester,
    ) async {
      usePhone(tester);
      final early = await _state(_learner(), practised: <int>[-2, -1, 0]);
      await _open(tester, early);
      _expectNone(tester);

      final state = await _state(_learner(), practised: _fourDays);
      await _open(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.settingsReminder), findsOneWidget);
      expect(find.text(l10n.settingsRemindersAbout), findsOneWidget);
      expect(find.text(l10n.reminderRemindMe), findsOneWidget);
      expect(find.text(l10n.todaySkillNotNow), findsOneWidget);
    });

    testWidgets('a session with nothing answered has none', (tester) async {
      usePhone(tester);
      final state = await _state(_learner(), practised: _fourDays);
      await _open(tester, state, answered: false);
      _expectNone(tester);
      expect(_offer(state, IntroId.reminder), isNull);
    });

    testWidgets('Remind me asks the phone, then turns it on at 19:30', (
      tester,
    ) async {
      usePhone(tester);
      final scheduler = FakeReminderScheduler(allowed: false);
      final state = await _state(
        _learner(),
        practised: _fourDays,
        scheduler: scheduler,
      );
      await _open(tester, state);
      await scrollListTo(tester, _card);
      await _tap(tester, find.text(l10nOf(tester).reminderRemindMe));
      expect(scheduler.asked, 1);
      expect(state.settings.reminder, isTrue);
      expect(
        state.settings.reminderTime,
        const TimeOfDay(hour: 19, minute: 30),
      );
      expect(_offer(state, IntroId.reminder)?.outcome, IntroOutcome.done);
      expect(_card, findsNothing);
    });

    testWidgets('where the phone refuses, says how to allow notifications', (
      tester,
    ) async {
      usePhone(tester);
      final scheduler = FakeReminderScheduler(allowed: false, askGrants: false);
      final state = await _state(
        _learner(),
        practised: _fourDays,
        scheduler: scheduler,
      );
      await _open(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      await _tap(tester, find.text(l10n.reminderRemindMe));
      expect(find.text(l10n.reminderRefusedTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.reminderOpenSettings));
      expect(scheduler.settingsOpened, 1);
      expect(state.settings.reminder, isFalse);
      expect(_card, findsNothing);
    });

    testWidgets('"Not now" ends that offer, which comes once more 30 days and '
        '10 days of practice later', (tester) async {
      usePhone(tester);
      final settings = _learner();
      final state = await _state(settings, practised: _fourDays);
      await _open(tester, state);
      await scrollListTo(tester, _card);
      await _tap(tester, find.text(l10nOf(tester).todaySkillNotNow));
      expect(_card, findsNothing);
      expect(_offer(state, IntroId.reminder)?.outcome, isNull);
      await _open(tester, state);
      _expectNone(tester);

      final later = <int>[..._fourDays, for (var i = 22; i <= 31; i++) i];
      final then = await _state(settings, day: 31, practised: later);
      expect(
        then.summaryInvitation(then.languages.single),
        Introduction.reminder,
      );
    });

    testWidgets('is not offered with the reminder on, or where there are '
        'none', (tester) async {
      final on = await _state(
        _learner()..reminder = true,
        practised: _fourDays,
      );
      expect(on.summaryInvitation(on.languages.single), isNull);
      final web = await _state(
        _learner(),
        practised: _fourDays,
        scheduler: const NullReminderScheduler(),
      );
      expect(web.summaryInvitation(web.languages.single), isNull);
    });
  });

  group('the pace', () {
    testWidgets('the question wins over the reminder, which waits for a day '
        'of practice between them', (tester) async {
      final settings = _reviewer();
      final first = await _state(settings, practised: _fourDays);
      expect(
        first.summaryInvitation(first.languages.single),
        Introduction.reviewing,
      );
      first.invitationShown(Introduction.reviewing);
      expect(first.summaryInvitation(first.languages.single), isNull);

      final next = await _state(
        settings,
        day: 1,
        practised: <int>[..._fourDays, 1],
      );
      expect(next.summaryInvitation(next.languages.single), isNull);

      final after = await _state(
        settings,
        day: 2,
        practised: <int>[..._fourDays, 1, 2],
      );
      expect(
        after.summaryInvitation(after.languages.single),
        Introduction.reminder,
      );
    });

    testWidgets('nothing in an open that already asked something', (
      tester,
    ) async {
      final state = await _state(_reviewer(), practised: _fourDays);
      state.promptedThisOpen.value = true;
      expect(state.summaryInvitation(state.languages.single), isNull);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('both cards fit, ${mode.name}', (tester) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];

          final review = await _state(_reviewer(), practised: _fourDays);
          await _open(tester, review, mode: mode);
          await scrollListTo(tester, _card);
          expect(tester.takeException(), isNull, reason: 'ask, $locale');
          await _tap(tester, find.text(l10nOf(tester).reviewQuestionYes));
          expect(tester.takeException(), isNull, reason: 'test, $locale');

          final reminder = await _state(_learner(), practised: _fourDays);
          await _open(tester, reminder, mode: mode);
          await scrollListTo(tester, _card);
          expect(tester.takeException(), isNull, reason: 'reminder, $locale');
          await tester.ensureVisible(
            find.text(l10nOf(tester).todaySkillNotNow),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'bottom, $locale');
        }
      });
    }
  });
}
