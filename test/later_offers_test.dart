// The later offers and the remaining cards (wiki/Plan-Onboarding.md, sections
// 8 and 10): the level test, the cards kept missing, the Latin reading, the
// languages known, the home-screen widget and a backup on the summary, "Make
// the day shorter?" and the level tests on Today, the offer for a course just
// added, what a language known lets a course skip or be explained in, and the
// hint about changing language.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/backup_files.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/home_widget_gateway.dart';
import 'package:fluenough/app/invitations.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/memory_progress.dart' hide SkillKey;
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/onboarding/pace.dart';
import 'package:fluenough/features/placement/added_course_offer.dart';
import 'package:fluenough/features/placement/onboarding_placement.dart';
import 'package:fluenough/features/review/review_ask.dart';
import 'package:fluenough/features/stats/leeches_page.dart';
import 'package:fluenough/features/summary/summary_page.dart';
import 'package:fluenough/features/today/today_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/widgets/language_bar.dart';

import 'support/fake_home_widget_gateway.dart';
import 'support/fake_reminder_scheduler.dart';
import 'support/harness.dart';
import 'support/hindi_courses.dart';
import 'support/picker.dart';
import 'support/review_fixture.dart';
import 'support/v3_small_bank.dart';

/// The day the tests are on.
final DateTime _today = DateTime(2026, 9, 28, 19);

/// The letters and words of a Tamil course, by its path.
const Map<String, String> _tamil = <String, String>{
  'decks/ta/ta-path.yaml': '''
schema: 1
kind: path
id: ta-path
language: ta
alphabet: [ta-script]
units:
  - [ta-script]
  - [ta-words]
''',
  'decks/ta/ta-en-script.yaml': '''
schema: 1
id: ta-en-script
name: "Letters"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: ta-9001, target: "அ", native: "a", reading: "a", pos: letter }
''',
  'decks/ta/ta-en-words.yaml': '''
schema: 1
id: ta-en-words
name: "Words"
language: { code: ta, iso639_3: tam, name: Tamil, script: tamil }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: ta-0001, target: "நீர்", native: "water", reading: "neer" }
''',
};

/// The letters and words of a Marathi course, by its path.
final Map<String, String> _marathi = <String, String>{
  'decks/mr/mr-path.yaml': '''
schema: 1
kind: path
id: mr-path
language: mr
alphabet: [mr-script]
units:
  - [mr-script]
  - [mr-words]
''',
  'decks/mr/mr-en-script.yaml': _marathiDeck('script', 'mr-9001'),
  'decks/mr/mr-en-words.yaml': _marathiDeck('words', 'mr-0001'),
};

String _marathiDeck(String kind, String card) =>
    '''
schema: 1
id: mr-en-$kind
name: "Marathi $kind"
language: { code: mr, iso639_3: mar, name: Marathi, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
${kind == 'script' ? 'tags: [script]\n' : ''}cards:
  - { id: $card, target: "अ", native: "a", reading: "a"${kind == 'script' ? ', pos: letter' : ''} }
''';

/// Offers filled some weeks before [_today], with nothing offered yet.
Intros _filled() =>
    Intros(version: kIntroVersion, filled: DateTime(2026, 9, 1));

/// [_filled] with Telugu's level test already offered or taken.
Intros _past() => _filled().ended(IntroId.level('te'), IntroOutcome.done);

/// Speaks English only and learns [learning].
SettingsNotifier _learner({
  List<String> learning = const <String>['te'],
  Intros? intros,
  bool reminder = false,
}) =>
    SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: learning,
        learningChosen: true,
      )
      ..intros = intros ?? _filled()
      ..reminder = reminder;

/// The last [days] days, today included, as offsets from [_today].
List<int> _last(int days) => <int>[for (var i = days - 1; i >= 0; i--) -i];

/// An app on [decks] (the small Telugu course, which has a level test), with
/// an answer on each of the days [practised], counted from today.
Future<AppState> _state(
  SettingsNotifier settings, {
  List<int> practised = const <int>[0],
  Map<String, String>? decks,
  MemoryProgress? progress,
  HomeWidgetGateway widget = const NullHomeWidgetGateway(),
  BackupFiles? files,
}) async {
  final log = progress ?? MemoryProgress();
  for (final at in practised) {
    log.record(
      deckId: wordsDeck,
      cardId: plainCard,
      mode: DrillMode.recognition,
      grade: 4,
      now: _today.add(Duration(days: at)),
    );
  }
  final state = AppState.test(
    bankRunner: (_, _, _, _) async => smallV3Bank(),
    decks: MemoryDeckSource(decks ?? reviewCourse(testable: true)),
    progress: log,
    settings: settings,
    reminderScheduler: FakeReminderScheduler(),
    homeWidgetGateway: widget,
    backupFiles: files ?? FixedBackupFiles(),
    now: _today,
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

/// The summary of a lesson of [language] just finished.
Future<void> _openSummary(
  WidgetTester tester,
  AppState state, {
  String language = 'te',
  bool lesson = true,
  ThemeMode mode = ThemeMode.light,
}) async {
  await pumpScreen(
    tester,
    SummaryPage(
      result: SessionResult(
        answers: const <SessionAnswer>[
          SessionAnswer(
            skill: Skill.recognition,
            grade: 4,
            time: Duration(seconds: 4),
          ),
        ],
        startedAt: state.now().subtract(const Duration(minutes: 2)),
        endedAt: state.now(),
        language: language,
        lesson: lesson,
      ),
    ),
    state: state,
    themeMode: mode,
  );
}

Finder _key(String key) => find.byKey(ValueKey<String>(key));

final Finder _card = _key('summary-invitation');

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Intro? _offer(AppState state, String id) => state.settings.intros[id];

void main() {
  group('the level test', () {
    testWidgets('is offered first, after a lesson; "Not now" leaves it on '
        'Today', (tester) async {
      usePhone(tester);
      final state = await _state(_learner());
      await _openSummary(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.offerLevelTitle('Telugu')), findsOneWidget);
      await _tap(tester, find.text(l10n.todaySkillNotNow));
      expect(_card, findsNothing);
      expect(_offer(state, IntroId.level('te'))?.days, hasLength(1));
      expect(_offer(state, IntroId.level('te'))?.outcome, isNull);

      await pumpScreen(tester, const TodayPage(), state: state);
      await scrollListTo(tester, _key('today-tests'));
      expect(
        find.text(l10nOf(tester).offerLevelTitle('Telugu')),
        findsOneWidget,
      );
      expect(_key('today-test-take'), findsOneWidget);
    });

    testWidgets('is not offered after practice, or for a course already '
        'started before the offers', (tester) async {
      usePhone(tester);
      final practice = await _state(_learner());
      await _openSummary(tester, practice, lesson: false);
      expect(_card, findsNothing);

      // A log with no offers kept yet: the course is taken as started.
      final old = await _state(_learner(intros: const Intros()));
      expect(old.levelOfferDue('te'), isFalse);
      expect(old.levelTestsWaitingNow(), isEmpty);
    });

    testWidgets('the card on Today goes for good with its cross', (
      tester,
    ) async {
      usePhone(tester);
      final settings = _learner(
        intros: _filled().noted(IntroId.levelCard('te')),
      );
      final state = await _state(settings);
      await pumpScreen(tester, const TodayPage(), state: state);
      await scrollListTo(tester, _key('today-tests'));
      await _tap(tester, _key('today-tests-not-now'));
      final l10n = l10nOf(tester);
      expect(find.textContaining(l10n.settingsRowLanguages), findsOneWidget);
      expect(find.text(l10n.reviewTestComesBack), findsNothing);
      await _tap(tester, find.text(l10n.commonGotIt));
      expect(_key('today-tests'), findsNothing);
      expect(state.levelTestsWaitingNow(), isEmpty);
    });

    testWidgets('a course just added is offered it once; "Start at the '
        'beginning" leaves it on Today', (tester) async {
      usePhone(tester);
      final state = await _state(_learner(), practised: const <int>[]);
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => offerLevelForAddedCourse(context, 'te'),
              child: const Text('added'),
            ),
          ),
        ),
        state: state,
      );
      await _tap(tester, find.text('added'));
      expect(find.byType(LevelOffer), findsOneWidget);
      await _tap(tester, _key('offer-start-beginning'));
      expect(find.byType(LevelOffer), findsNothing);
      expect(state.levelTestsWaitingNow(), <String>['te']);

      await _tap(tester, find.text('added'));
      expect(find.byType(LevelOffer), findsNothing);
    });

    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('two waiting are a row each, and say where they are, at 1.4x '
          'text in every app language, ${mode.name}', (tester) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];
          final state = AppState.test(
            bankRunner: (_, _, _, _) async => smallV3Bank(),
            settings: _learner(
              learning: const <String>['hi', 'es'],
              intros: _filled()
                  .noted(IntroId.levelCard('hi'))
                  .noted(IntroId.levelCard('es')),
            ),
          );
          addTearDown(state.dispose);
          await state.load();
          await pumpScreen(
            tester,
            const TodayPage(),
            state: state,
            themeMode: mode,
          );
          await scrollListTo(tester, _key('today-tests'));
          await tester.ensureVisible(_key('today-level-es'));
          await tester.pumpAndSettle();
          expect(_key('today-level-hi'), findsOneWidget);
          expect(
            find.text(l10nOf(tester).testCardForLessons),
            findsNWidgets(2),
          );
          expect(tester.takeException(), isNull, reason: 'rows, $locale');
          await _tap(tester, _key('today-tests-not-now'));
          expect(tester.takeException(), isNull, reason: 'where, $locale');
          expect(state.levelTestsWaitingNow(), isEmpty);
        }
      });
    }
  });

  group('the cards kept missing', () {
    /// Three cards, each forgotten five times after being known.
    MemoryProgress missed() {
      final progress = MemoryProgress();
      var minute = 40;
      for (final card in const <String>[plainCard, alikeCard, rudeCard]) {
        for (final grade in const <int>[4, 1, 4, 1, 4, 1, 4, 1, 4, 1]) {
          progress.record(
            deckId: wordsDeck,
            cardId: card,
            mode: DrillMode.recognition,
            grade: grade,
            now: _today.subtract(Duration(minutes: minute--)),
          );
        }
      }
      return progress;
    }

    testWidgets('are offered together once three; "See them" opens them', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state(_learner(intros: _past()), progress: missed());
      expect(state.leechedCards, 3);
      await _openSummary(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.hardCardsTitle(3)), findsOneWidget);
      // The achievements on the same page have a "See them" of their own.
      await _tap(
        tester,
        find.descendant(of: _card, matching: find.text(l10n.hardCardsSee)),
      );
      expect(find.byType(LeechesPage), findsOneWidget);
      expect(_offer(state, IntroId.hardCards)?.outcome, IntroOutcome.done);
    });
  });

  group('the Latin reading', () {
    testWidgets('once the letters are learned, "Hide them" hides it', (
      tester,
    ) async {
      usePhone(tester);
      final progress = MemoryProgress()
        ..record(
          deckId: 'ta-en-script',
          cardId: 'ta-9001',
          mode: DrillMode.recognition,
          grade: 4,
          now: _today,
        );
      final state = await _state(
        _learner(learning: const <String>['ta']),
        decks: _tamil,
        progress: progress,
        practised: const <int>[],
      );
      expect(state.settings.showRomanisation, isTrue);
      await _openSummary(tester, state, language: 'ta');
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.readingHideBody), findsOneWidget);
      await _tap(tester, find.text(l10n.readingHideYes));
      expect(state.settings.showRomanisation, isFalse);
      expect(_offer(state, IntroId.reading('ta'))?.outcome, IntroOutcome.done);
    });

    testWidgets('not while another course still needs it, as it is one switch '
        'for them all', (tester) async {
      usePhone(tester);
      final progress = MemoryProgress()
        ..record(
          deckId: 'ta-en-script',
          cardId: 'ta-9001',
          mode: DrillMode.recognition,
          grade: 4,
          now: _today,
        );
      final state = await _state(
        _learner(learning: const <String>['ta', 'mr']),
        decks: <String, String>{..._tamil, ..._marathi},
        progress: progress,
        practised: const <int>[],
      );
      await _openSummary(tester, state, language: 'ta');
      expect(_card, findsNothing);

      // Marathi's script is then said to be read without help.
      state.settings.setLanguageLevels('mr', <String, int>{
        const SkillKey(SkillKind.read, 'devanagari').id: SkillLevel.getBy,
      });
      await _openSummary(tester, state, language: 'ta');
      await scrollListTo(tester, _card);
      expect(find.text(l10nOf(tester).readingHideBody), findsOneWidget);
    });
  });

  group('the languages known', () {
    testWidgets('are asked about from the sixth day; "No other language" is '
        'kept for good', (tester) async {
      usePhone(tester);
      SettingsNotifier settings() => _learner(intros: _past(), reminder: true);
      final early = await _state(settings(), practised: _last(5));
      await _openSummary(tester, early);
      expect(_card, findsNothing);

      final state = await _state(settings(), practised: _last(6));
      await _openSummary(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.knowOtherTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.knowOtherNone));
      expect(_card, findsNothing);
      expect(_offer(state, IntroId.languages)?.outcome, IntroOutcome.refused);
    });

    testWidgets('not where another language is already understood', (
      tester,
    ) async {
      final settings = _learner(intros: _past(), reminder: true)
        ..setLanguageLevels('hi', <String, int>{
          const SkillKey(SkillKind.hear).id: SkillLevel.getBy,
        });
      final state = await _state(settings, practised: _last(6));
      expect(state.summaryInvitation(state.languages.single), isNull);
    });

    /// A button whose tap saves [standing] of [saved], as a language's page
    /// does when it is closed, and asks what that allows.
    Future<void> openSave(
      WidgetTester tester,
      AppState state,
      SpokenLanguage saved,
      Map<SkillKey, int> levels,
    ) => pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => askAfterLanguages(
              context,
              () async {
                var standing = state.standingOf(saved);
                for (final MapEntry(:key, :value) in levels.entries) {
                  standing = standing.withLevel(
                    key,
                    value,
                    shape: state.skillShape(saved),
                  );
                }
                state.applyStanding(saved, standing);
              },
              justSaved: saved.code,
              all: pickerSpokenList,
            ),
            child: const Text('save'),
          ),
        ),
      ),
      state: state,
    );

    SpokenLanguage named(String code) =>
        pickerSpokenList.firstWhere((l) => l.code == code);

    testWidgets('a script read in the language saved may be skipped', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state(
        _learner(learning: const <String>['mr']),
        decks: _marathi,
        practised: const <int>[],
      );
      expect(state.lessonRulesOf('mr').teaches('devanagari'), isTrue);
      await openSave(tester, state, named('hi'), <SkillKey, int>{
        const SkillKey(SkillKind.read, 'devanagari'): SkillLevel.getBy,
      });
      await _tap(tester, find.text('save'));
      final l10n = l10nOf(tester);
      expect(find.text(l10n.lettersSkipBody('Devanagari')), findsOneWidget);
      await _tap(tester, find.text(l10n.lettersSkipYes));
      expect(state.lessonRulesOf('mr').teaches('devanagari'), isFalse);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a course made in a language now understood and read may be '
        'explained in it', (tester) async {
      usePhone(tester);
      final state = await _state(
        _learner(learning: const <String>['hi']),
        decks: hindi(bengali: const <String>{'a', 'b', 'c'}),
        practised: const <int>[],
      );
      expect(state.settings.courseNative('hi'), isNull);
      await openSave(tester, state, named('bn'), <SkillKey, int>{
        const SkillKey(SkillKind.hear): SkillLevel.getBy,
        const SkillKey(SkillKind.read, 'bengali'): SkillLevel.getBy,
      });
      await _tap(tester, find.text('save'));
      final l10n = l10nOf(tester);
      expect(find.text(l10n.explainNoLoss), findsOneWidget);
      // Neither English nor Bengali is a course here: both are still named.
      expect(
        find.text(l10n.explainInTitle('Hindustani', 'Bengali')),
        findsOneWidget,
      );
      expect(find.text(l10n.explainKeep('English')), findsOneWidget);
      await _tap(tester, find.text(l10n.cardSwitch('Bengali')));
      expect(state.settings.courseNative('hi'), 'bn');
    });
  });

  group('the home-screen widget', () {
    testWidgets('is offered from the twelfth day; "Add it" asks the phone', (
      tester,
    ) async {
      usePhone(tester);
      final phone = FakeHomeWidgetGateway()..addable = true;
      final state = await _state(
        _learner(
          intros: _past().ended(IntroId.languages, IntroOutcome.refused),
          reminder: true,
        ),
        practised: _last(12),
        widget: phone,
      );
      await state.homeWidget.checkCanAdd();
      await _openSummary(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.widgetOfferTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.widgetOfferAdd));
      expect(phone.adds, 1);
      expect(_offer(state, IntroId.widget)?.outcome, IntroOutcome.done);
      // The widget's own wait before it stores what it shows.
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('one already on the home screen is not offered, even once '
        'taken off', (tester) async {
      usePhone(tester);
      final phone = FakeHomeWidgetGateway()..added = true;
      final state = await _state(
        _learner(
          intros: _past().ended(IntroId.languages, IntroOutcome.refused),
          reminder: true,
        ),
        practised: _last(12),
        widget: phone,
      );
      await state.homeWidget.checkCanAdd();
      expect(_offer(state, IntroId.widget)?.outcome, IntroOutcome.done);

      phone
        ..added = false
        ..addable = true;
      await state.homeWidget.checkCanAdd();
      await _openSummary(tester, state);
      expect(_card, findsNothing);
      await tester.pump(const Duration(seconds: 11));
    });
  });

  group('a backup', () {
    testWidgets('is offered from the 21st day; "Back up" saves a file', (
      tester,
    ) async {
      usePhone(tester);
      final files = FixedBackupFiles();
      final state = await _state(
        _learner(
          intros: _past().ended(IntroId.languages, IntroOutcome.refused),
          reminder: true,
        ),
        practised: _last(21),
        files: files,
      );
      await _openSummary(tester, state);
      await scrollListTo(tester, _card);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.backupOfferTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.backupOfferYes));
      expect(files.saved, hasLength(1));
      expect(_offer(state, IntroId.backup)?.outcome, IntroOutcome.done);
    });
  });

  group('"Make the day shorter?"', () {
    test('is due when two of the last three days did not fit', () {
      expect(shorterDayDue(const <bool>[true, false, true]), isTrue);
      expect(shorterDayDue(const <bool>[true, false, false, true]), isFalse);
      expect(shorterDayDue(const <bool>[true]), isFalse);
    });

    /// Telugu opened on the two days before today, and neither finished.
    Future<AppState> missed() async {
      final settings = _learner(intros: _past())
        ..noteDayOpened('te', _today.subtract(const Duration(days: 2)), 15)
        ..noteDayOpened('te', _today.subtract(const Duration(days: 1)), 15);
      return _state(settings, practised: _last(4));
    }

    testWidgets('"Use" shortens the day', (tester) async {
      usePhone(tester);
      final state = await missed();
      await pumpScreen(tester, const TodayPage(), state: state);
      await scrollListTo(tester, _key('today-shorter'));
      final l10n = l10nOf(tester);
      expect(find.text(l10n.shorterBody(10)), findsOneWidget);
      await _tap(tester, _key('today-shorter-use'));
      expect(state.settings.dailyMinutesFor('te'), 10);
      expect(_key('today-shorter'), findsNothing);
      expect(
        _offer(state, IntroId.shorterDays('te'))?.outcome,
        IntroOutcome.done,
      );
    });

    testWidgets('"Keep" keeps it, and is not asked again', (tester) async {
      usePhone(tester);
      final state = await missed();
      await pumpScreen(tester, const TodayPage(), state: state);
      await scrollListTo(tester, _key('today-shorter'));
      await _tap(tester, _key('today-shorter-keep'));
      expect(state.settings.dailyMinutesFor('te'), 15);
      expect(_key('today-shorter'), findsNothing);
      expect(state.shorterDaysOffer(catchingUp: false), isNull);
    });

    testWidgets('is not first offered on the day the offers were filled', (
      tester,
    ) async {
      final settings =
          _learner(
              intros: Intros(
                version: kIntroVersion,
                filled: _today,
              ).ended(IntroId.level('te'), IntroOutcome.done),
            )
            ..noteDayOpened('te', _today.subtract(const Duration(days: 2)), 15)
            ..noteDayOpened('te', _today.subtract(const Duration(days: 1)), 15);
      final state = await _state(settings, practised: _last(4));
      expect(state.shorterDaysDue('te'), isTrue);
      expect(state.shorterDaysOffer(catchingUp: false), isNull);
    });

    testWidgets('is not offered once the minutes were set by hand', (
      tester,
    ) async {
      final state = await missed();
      expect(state.shorterDaysOffer(catchingUp: false), 'te');
      state.changeDailyMinutes('te', 20);
      expect(state.shorterDaysOffer(catchingUp: false), isNull);
    });

    testWidgets('the day\'s session records that it was opened', (
      tester,
    ) async {
      final state = await _state(_learner(intros: _past()));
      expect(state.settings.openedDaysOf('te'), isEmpty);
      state.startDaily('te');
      expect(state.settings.openedDaysOf('te'), <String, int>{
        '2026-09-28': 15,
      });
    });
  });

  group('changing language', () {
    testWidgets('a line on Today says how, until it is first done', (
      tester,
    ) async {
      usePhone(tester);
      final state = AppState.test(
        settings: _learner(learning: const <String>['es', 'hi']),
      );
      addTearDown(state.dispose);
      await pumpApp(tester, state: state);
      expect(_key('today-language-hint'), findsOneWidget);
      final shown = state.shownLanguage;

      final bar = find
          .descendant(
            of: find.byType(LanguageBar),
            matching: find.byType(GestureDetector),
          )
          .hitTestable()
          .first;
      await tester.drag(bar, const Offset(-44, 0));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(state.shownLanguage, isNot(shown));
      expect(_key('today-language-hint'), findsNothing);
      expect(_offer(state, IntroId.languageBar)?.outcome, IntroOutcome.done);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the new summary cards and the shorter day fit, '
          '${mode.name}', (tester) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];

          Future<void> fits(AppState state, String what) async {
            await _openSummary(tester, state, mode: mode);
            await scrollListTo(tester, _card);
            await tester.ensureVisible(_key('summary-no'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$what, $locale');
          }

          await fits(await _state(_learner()), 'level');
          await fits(
            await _state(
              _learner(intros: _past(), reminder: true),
              practised: _last(6),
            ),
            'languages',
          );
          await fits(
            await _state(
              _learner(
                intros: _past().ended(IntroId.languages, IntroOutcome.refused),
                reminder: true,
              ),
              practised: _last(21),
            ),
            'backup',
          );

          final shorter = await _state(
            _learner(intros: _past())
              ..noteDayOpened(
                'te',
                _today.subtract(const Duration(days: 2)),
                15,
              )
              ..noteDayOpened(
                'te',
                _today.subtract(const Duration(days: 1)),
                15,
              ),
            practised: _last(4),
          );
          await pumpScreen(
            tester,
            const TodayPage(),
            state: shorter,
            themeMode: mode,
          );
          await scrollListTo(tester, _key('today-shorter'));
          await tester.ensureVisible(_key('today-shorter-keep'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'shorter, $locale');
        }
      });
    }
  });
}
