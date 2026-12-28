// The first run (wiki/Plan-Onboarding.md, sections 4, 5 and 13): the app's
// language and the course, then the first lesson. What setup no longer asks
// is asked where it matters: a swipe hint and the no-voice line on the first
// teach card, "Can you hear this?" before the first listening card, and "Say
// the words too?" before a lesson of a later day. The questions setup still
// holds, and setup gone through again, are in onboarding_test.dart.

import 'dart:io';

import 'package:fluenough/app.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/backup_store.dart';
import 'package:fluenough/app/backup_files.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/invitations.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/memory_progress.dart' hide SkillKey;
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/speech/speech_engine.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/features/drill/drill_page.dart';
import 'package:fluenough/features/drill/teach_drill.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/features/onboarding/speaking_offer_page.dart';
import 'package:fluenough/features/summary/summary_page.dart';
import 'package:fluenough/features/today/today_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/script_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'support/backup_fixture.dart';
import 'support/deck_remote.dart';
import 'support/harness.dart';
import 'support/picker.dart';

/// The day the speaking tests run on.
final DateTime _today = DateTime(2026, 9, 28, 19);

/// A tiny Spanish course of three words, and a tiny Telugu one of two letters
/// and two words, both taught from English: with fewer cards a lesson can
/// teach nothing, as a card is chosen among two others. The card ids are
/// test-only.
Map<String, String> _courses() => const <String, String>{
  'decks/es/es-path.yaml': '''
schema: 1
kind: path
id: es-path
language: es
units:
  - [es-a]
''',
  'decks/es/es-en-a.yaml': '''
schema: 1
id: es-en-a
name: "A"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: es-9001, target: "hola", native: "hello" }
  - { id: es-9002, target: "gracias", native: "thanks" }
  - { id: es-9003, target: "casa", native: "house" }
''',
  'decks/te/te-path.yaml': '''
schema: 1
kind: path
id: te-path
language: te
alphabet:
  - te-letters
units:
  - [te-letters]
  - [te-words]
''',
  'decks/te/te-en-letters.yaml': '''
schema: 1
id: te-en-letters
name: "Letters"
language: { code: te, iso639_3: tel, name: Telugu, script: telugu }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: te-9001, target: "అ", native: "a", reading: "a" }
  - { id: te-9003, target: "ఆ", native: "aa", reading: "ā" }
''',
  'decks/te/te-en-words.yaml': '''
schema: 1
id: te-en-words
name: "Words"
language: { code: te, iso639_3: tel, name: Telugu, script: telugu }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: te-9002, target: "అమ్మ", native: "mother", reading: "amma" }
  - { id: te-9004, target: "నాన్న", native: "father", reading: "nānna" }
''',
};

Finder _byKey(String key) => find.byKey(ValueKey<String>(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await scrollListTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, _byKey(key));

/// A phone that has not set up, on the two tiny courses.
AppState _fresh({
  FixedTtsEngine? tts,
  bool freshHints = true,
  SettingsNotifier? settings,
}) {
  final state = AppState.test(
    decks: MemoryDeckSource(_courses()),
    tts: tts ?? FixedTtsEngine(const <String>{}),
    settings: settings ?? SettingsNotifier(),
    freshHints: freshHints,
  );
  addTearDown(state.dispose);
  return state;
}

/// A phone that has not set up and downloads the two tiny courses; with
/// [levels], the deck list says how far each is written, so that there is a
/// level to find.
AppState _downloading({bool levels = false}) {
  final remote = FakeDeckRemote(_courses());
  if (levels) remote.index = withUnits(indexFor(remote.files));
  final phone = MemoryDownloadedDecks();
  final state = AppState.test(
    decks: DeckSources(<DeckSource>[
      MemoryDeckSource(<String, String>{
        'decks/themes.yaml': File('decks/themes.yaml').readAsStringSync(),
      }),
      phone,
    ]),
    deckDownloads: DeckDownloads(
      fetcher: remote,
      files: phone,
      clock: () => _today,
    ),
    settings: SettingsNotifier(),
    freshHints: true,
    now: _today,
  );
  addTearDown(state.dispose);
  return state;
}

Future<void> _openSetup(WidgetTester tester, AppState state) =>
    pumpScreen(tester, OnboardingFlow(choices: pickerSpokenList), state: state);

/// Sets up [code]: the phone's language is already picked.
Future<void> _setUp(WidgetTester tester, String code) async {
  await _tapKey(tester, 'setup-next');
  await _tapKey(tester, 'add-$code');
  await _tapKey(tester, 'setup-next');
}

/// The lesson's next card: the chevron, as a swipe.
Future<void> _goOn(WidgetTester tester) async {
  await tester.tap(find.byTooltip(l10nOf(tester).drillNextCard));
  await tester.pumpAndSettle();
}

void main() {
  // A cached asset's future belongs to the test that first read it.
  setUp(rootBundle.clear);

  group('the first run', () {
    testWidgets('asks the app\'s language and the course, with the welcome '
        'under the tiles, and opens the first lesson', (tester) async {
      usePhone(tester);
      final state = _fresh();
      await _openSetup(tester, state);
      final l10n = l10nOf(tester);

      // The phone's language is picked, so nothing holds Next.
      expect(find.text(l10n.onboardingWelcomeNote), findsOneWidget);
      expect(_byKey('setup-backup'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(_byKey('setup-next')).onPressed,
        isNotNull,
      );
      await _tapKey(tester, 'setup-next');
      expect(find.text(l10n.setupLearn), findsOneWidget);
      expect(_byKey('setup-backup'), findsNothing);
      await _tapKey(tester, 'add-es');
      expect(find.text(l10n.setupStartNamed('Español')), findsOneWidget);
      await _tapKey(tester, 'setup-next');

      // No tour, sound check, summary or level offer between.
      expect(find.byType(TeachDrill), findsOneWidget);
      expect(state.settings.learningChosen, isTrue);
      expect(state.settings.placementOffers, isEmpty);
      expect(state.learningCodes, <String>{'es'});
    });

    testWidgets('the first teach card says how to go on, and that the phone '
        'has no voice for the course; going on ends both', (tester) async {
      usePhone(tester);
      final state = _fresh();
      await _openSetup(tester, state);
      final l10n = l10nOf(tester);
      await _setUp(tester, 'es');

      expect(_byKey('hint-swipe'), findsOneWidget);
      expect(find.text(l10n.drillSwipeHint), findsOneWidget);
      expect(_byKey('hint-no-voice'), findsOneWidget);
      expect(state.settings.intros[IntroId.swipe]?.outcome, isNull);

      await _goOn(tester);
      expect(state.settings.intros[IntroId.swipe]?.outcome, IntroOutcome.done);
      expect(
        state.settings.intros[IntroId.noVoice('es')]?.outcome,
        IntroOutcome.done,
      );
      expect(_byKey('hint-swipe'), findsNothing);
      expect(_byKey('hint-no-voice'), findsNothing);
    });

    testWidgets('with a voice for the course, only the swipe hint shows', (
      tester,
    ) async {
      usePhone(tester);
      final state = _fresh(tts: FixedTtsEngine(const <String>{'es'}));
      await _openSetup(tester, state);
      await _setUp(tester, 'es');

      expect(_byKey('hint-swipe'), findsOneWidget);
      expect(_byKey('hint-no-voice'), findsNothing);
    });

    testWidgets('one who has swiped before is not told how', (tester) async {
      usePhone(tester);
      final state = _fresh(freshHints: false);
      await _openSetup(tester, state);
      await _setUp(tester, 'es');

      expect(find.byType(TeachDrill), findsOneWidget);
      expect(_byKey('hint-swipe'), findsNothing);
    });

    // The script chip decides whether the first lesson is letters or words.
    for (final ticked in <bool>[true, false]) {
      testWidgets(
        'a course in another script, '
        '${ticked ? 'ticked as read and written: its words first' : 'not ticked: its letters first'}',
        (tester) async {
          usePhone(tester);
          final state = _fresh();
          await _openSetup(tester, state);
          final l10n = l10nOf(tester);
          await _tapKey(tester, 'setup-next');
          await _tapKey(tester, 'add-te');
          final chip = _byKey('setup-read-script-te-telugu');
          await scrollListTo(tester, chip);
          expect(chip, findsOneWidget);
          expect(tester.widget<FilterChip>(chip).selected, isFalse);
          expect(
            find.text(
              l10n.setupReadScript(l10n.scriptNameOr('telugu', 'Telugu')),
            ),
            findsOneWidget,
          );
          if (ticked) {
            await _tap(tester, chip);
            expect(tester.widget<FilterChip>(chip).selected, isTrue);
          }
          await _tapKey(tester, 'setup-next');

          expect(find.byType(TeachDrill), findsOneWidget);
          expect(
            find.text('అమ్మ'),
            ticked ? findsWidgets : findsNothing,
            reason: 'the word',
          );
          expect(
            find.text('అ'),
            ticked ? findsNothing : findsWidgets,
            reason: 'the letter',
          );
          final standing = state.standingOf(
            pickerSpokenList.firstWhere((l) => l.code == 'te'),
          );
          for (final kind in <SkillKind>[SkillKind.read, SkillKind.write]) {
            expect(
              standing.level(SkillKey(kind, 'telugu')) == SkillLevel.well,
              ticked,
              reason: '$kind',
            );
          }
        },
      );
    }

    // Start marks the letters of a ticked script known. Where the answers are
    // changed after it and the tick is gone, they are taught all the same.
    for (final (name, closed, picked) in const <(String, bool, bool)>[
      ('the tick taken off', false, false),
      ('the course taken out and picked again', false, true),
      ('the tick taken off once the app was closed', true, false),
    ]) {
      testWidgets('after Start, $name: the letters are taught', (tester) async {
        usePhone(tester);
        final state = _downloading();
        await _openSetup(tester, state);
        final l10n = l10nOf(tester);
        const chip = 'setup-read-script-te-telugu';
        await _tapKey(tester, 'setup-next');
        await _tapKey(tester, 'add-te');
        await _tapKey(tester, chip);
        await _tapKey(tester, 'setup-next');
        expect(_byKey('setup-first-action'), findsOneWidget);
        if (closed) await _openSetup(tester, state);

        // Back to the answers, as "Change my answers".
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        if (picked) {
          await _tap(tester, find.byTooltip('${l10n.stopLearning}: Telugu'));
          await _tapKey(tester, 'add-te');
        } else {
          await _tapKey(tester, chip);
        }
        await scrollListTo(tester, _byKey(chip));
        expect(tester.widget<FilterChip>(_byKey(chip)).selected, isFalse);
        await _tapKey(tester, 'setup-next');
        await _tapKey(tester, 'setup-first-action');

        expect(find.byType(TeachDrill), findsOneWidget);
        expect(find.text('అ'), findsWidgets, reason: 'the letter');
        final standing = state.standingOf(
          pickerSpokenList.firstWhere((l) => l.code == 'te'),
        );
        for (final kind in <SkillKind>[SkillKind.read, SkillKind.write]) {
          expect(
            standing.level(SkillKey(kind, 'telugu')),
            SkillLevel.notYet,
            reason: '$kind',
          );
        }
        // The retry timer of the download screen goes with it.
        await tester.pumpWidget(const SizedBox());
      });
    }

    // The download screen's link is for the first course picked only, and a
    // fresh install is stamped on the day of its first lesson.
    for (final (course, name) in const <(String, String)>[
      ('es', 'Spanish'),
      ('te', 'Telugu'),
    ]) {
      testWidgets('after a lesson of $name on the first day, its level is '
          'offered', (tester) async {
        usePhone(tester);
        final state = _downloading(levels: true);
        await _openSetup(tester, state);
        await _tapKey(tester, 'setup-next');
        await _tapKey(tester, 'add-es');
        await _tapKey(tester, 'add-te');
        await _tapKey(tester, 'setup-next');
        await _tapKey(tester, 'setup-first-action');
        expect(find.byType(DrillPage), findsOneWidget);
        expect(state.settings.intros.filled, DateTime(2026, 9, 28));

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
              startedAt: _today.subtract(const Duration(minutes: 2)),
              endedAt: _today,
              language: course,
              dayDone: true,
            ),
          ),
          state: state,
        );
        await scrollListTo(tester, _byKey('summary-invitation'));
        expect(find.text(l10nOf(tester).offerLevelTitle(name)), findsOneWidget);
      });
    }

    testWidgets('a course in Latin letters offers no script chip', (
      tester,
    ) async {
      usePhone(tester);
      final state = _fresh();
      await _openSetup(tester, state);
      await _tapKey(tester, 'setup-next');
      await _tapKey(tester, 'add-es');
      expect(find.byType(FilterChip), findsNothing);
    });

    testWidgets('"I have a backup file" restores it and ends setup', (
      tester,
    ) async {
      usePhone(tester);
      final files = FixedBackupFiles(
        toOpen: fixtureBackup(
          at: DateTime(2026, 9, 1),
          settings: const <String, String>{
            'learning_languages': 'es',
            'learning_chosen': 'true',
          },
          downloads: const <String>['es'],
        ).encode(),
      );
      final state = AppState.test(
        decks: MemoryDeckSource(_courses()),
        backupFiles: files,
        backupStore: MemoryBackupStore(),
        settings: SettingsNotifier(),
        freshHints: true,
      );
      addTearDown(state.dispose);
      await tester.pumpWidget(
        withLanguageList(FluenoughApp(key: UniqueKey(), state: state)),
      );
      await tester.pumpAndSettle();

      await _tapKey(tester, 'setup-backup');
      expect(files.opened, 1);
      expect(state.settings.learningChosen, isFalse, reason: 'not confirmed');
      await _tapKey(tester, 'restore-confirm');

      expect(state.settings.learningChosen, isTrue);
      expect(state.settings.setupDraft, isNull);
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(find.byType(TodayPage), findsOneWidget);
      // Said as in Settings, though the screen that asked is gone.
      expect(find.text(l10nOf(tester).settingsDataRestored), findsOneWidget);
    });

    testWidgets('a picker closed without a file leaves setup as it is', (
      tester,
    ) async {
      usePhone(tester);
      final files = FixedBackupFiles();
      final state = AppState.test(
        decks: MemoryDeckSource(_courses()),
        backupFiles: files,
        settings: SettingsNotifier(),
      );
      addTearDown(state.dispose);
      await _openSetup(tester, state);

      await _tapKey(tester, 'setup-backup');
      expect(files.opened, 1);
      expect(_byKey('restore-confirm'), findsNothing);
      expect(state.settings.learningChosen, isFalse);
      expect(_byKey('setup-backup'), findsOneWidget);
    });
  });

  group('"Can you hear this?"', () {
    Future<(AppState, FixedTtsEngine)> listening(WidgetTester tester) async {
      usePhone(tester);
      final tts = FixedTtsEngine(const <String>{'es'});
      final state = _fresh(tts: tts);
      await pumpScreen(
        tester,
        DrillPage(
          request: DrillRequest.untaught('es-en-a', skill: Skill.listening),
        ),
        state: state,
      );
      return (state, tts);
    }

    testWidgets('comes before the first listening card, and "Yes" goes on to '
        'it', (tester) async {
      final (state, tts) = await listening(tester);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.drillHearQuestion), findsOneWidget);
      expect(tts.spoken, isNotEmpty, reason: 'it plays as it shows');

      await _tapKey(tester, 'hear-yes');
      expect(find.text(l10n.drillHearQuestion), findsNothing);
      expect(state.settings.intros[IntroId.sound]?.outcome, IntroOutcome.done);
      expect(state.settings.isEnabled(Skill.listening), isTrue);
    });

    testWidgets('"No" asks to check the volume and try again, or to turn '
        'listening off', (tester) async {
      final (state, tts) = await listening(tester);
      final l10n = l10nOf(tester);

      await _tapKey(tester, 'hear-no');
      expect(find.text(l10n.drillCheckVolume), findsOneWidget);
      final played = tts.spoken.length;
      await _tapKey(tester, 'hear-retry');
      expect(tts.spoken.length, greaterThan(played));
      expect(find.text(l10n.drillCheckVolume), findsNothing);
      expect(state.settings.intros[IntroId.sound]?.outcome, isNull);

      await _tapKey(tester, 'hear-no');
      await _tapKey(tester, 'hear-off');
      expect(state.settings.isEnabled(Skill.listening), isFalse);
      expect(find.text(l10n.drillListeningOff), findsOneWidget);
      expect(find.text(l10n.drillHearQuestion), findsNothing);
    });
  });

  group('"Say the words too?"', () {
    /// A learner of Spanish with a word answered on [daysAgo] days ago,
    /// whose phone can recognise it.
    Future<AppState> learner(
      WidgetTester tester, {
      int daysAgo = 1,
      SettingsNotifier? settings,
      MemoryProgress? progress,
    }) async {
      usePhone(tester);
      final log =
          progress ??
          (MemoryProgress()..record(
            deckId: 'es-en-a',
            cardId: 'es-9001',
            mode: DrillMode.recognition,
            grade: 4,
            now: _today.subtract(Duration(days: daysAgo)),
          ));
      final state = AppState.test(
        decks: MemoryDeckSource(_courses()),
        speech: FixedSpeechEngine(onDevice: const <String>{'es'}),
        progress: log,
        settings:
            settings ??
            (SettingsNotifier(
                spokenLanguages: const <String>['en'],
                learningLanguages: const <String>['es'],
                learningChosen: true,
              )
              ..intros = Intros(
                version: kIntroVersion,
                filled: DateTime(2026, 9, 1),
              )),
        now: _today,
      );
      addTearDown(state.dispose);
      await pumpApp(tester, state: state);
      return state;
    }

    Future<void> start(WidgetTester tester) async {
      await _tap(tester, find.text(l10nOf(tester).todayDailyStart));
    }

    testWidgets('comes before a lesson of a later day; "Not now" goes on to '
        'it, and it is not asked again the next time', (tester) async {
      final state = await learner(tester);
      await start(tester);
      expect(find.byType(SpeakingOfferPage), findsOneWidget);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.speakingOfferTitle), findsOneWidget);
      expect(find.byType(DrillPage), findsNothing);

      await _tapKey(tester, 'speak-no');
      expect(find.byType(DrillPage), findsOneWidget);
      expect(find.byType(SpeakingOfferPage), findsNothing);
      expect(state.settings.isEnabled(Skill.speaking), isFalse);
      expect(state.settings.intros[IntroId.speaking]?.days, hasLength(1));

      await learner(tester, settings: state.settings);
      await start(tester);
      expect(find.byType(SpeakingOfferPage), findsNothing);
      expect(find.byType(DrillPage), findsOneWidget);
    });

    testWidgets('"Continue" turns speaking on and goes on to the lesson', (
      tester,
    ) async {
      final state = await learner(tester);
      await start(tester);
      await _tapKey(tester, 'speak-yes');

      expect(state.settings.isEnabled(Skill.speaking), isTrue);
      expect(
        state.settings.intros[IntroId.speaking]?.outcome,
        IntroOutcome.done,
      );
      expect(find.byType(DrillPage), findsOneWidget);
    });

    testWidgets('is not asked on the day the offers were filled, as an '
        'update or a restore fills them', (tester) async {
      await learner(
        tester,
        settings: SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: const <String>['es'],
          learningChosen: true,
        )..intros = Intros(version: kIntroVersion, filled: _today),
      );
      await start(tester);
      expect(find.byType(SpeakingOfferPage), findsNothing);
      expect(find.byType(DrillPage), findsOneWidget);
    });

    testWidgets('is due from the second day of practice', (tester) async {
      bool due(AppState state) => state.speakingOfferDue(
        state.languages.firstWhere((l) => l.code == 'es'),
      );
      expect(due(await learner(tester, daysAgo: 0)), isFalse);
      expect(due(await learner(tester)), isTrue);
    });
  });

  group('at 1.4x text, in every app language', () {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the new and changed screens fit, ${mode.name}', (
        tester,
      ) async {
        usePhone(tester, textScale: 1.4);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        Future<void> fits(
          Widget screen,
          AppState state, {
          String? scrollTo,
          required String reason,
        }) async {
          await pumpScreen(tester, screen, state: state, themeMode: mode);
          expect(tester.takeException(), isNull, reason: reason);
          if (scrollTo != null) {
            await scrollListTo(tester, _byKey(scrollTo));
            expect(tester.takeException(), isNull, reason: reason);
          }
        }

        for (final locale in AppLocalizations.supportedLocales) {
          tester.platformDispatcher.localesTestValue = <Locale>[locale];
          final code = locale.languageCode;
          SetupDraft draft() => SetupDraft()
            // Past what explains lessons, so that it is not asked again.
            ..step = SetupSteps.learn
            ..app = code
            ..settledApp = code
            ..answer = SetupAnswer.yes
            ..explain = 'en'
            ..known['en'] = <String, int>{'speak': 2, 'hear': 2}
            ..learn.add('te');

          await fits(
            OnboardingFlow(
              startAt: SetupSteps.app,
              draft: draft(),
              choices: pickerSpokenList,
            ),
            _fresh(),
            scrollTo: 'setup-backup',
            reason: 'app language, $code',
          );
          await fits(
            OnboardingFlow(
              startAt: SetupSteps.learn,
              draft: draft(),
              choices: pickerSpokenList,
            ),
            _fresh(),
            scrollTo: 'setup-read-script-te-telugu',
            reason: 'what to learn, $code',
          );
          await fits(
            OnboardingFlow(
              startAt: SetupSteps.download,
              draft: draft(),
              choices: pickerSpokenList,
            ),
            _downloading(levels: true),
            reason: 'first download, $code',
          );
          expect(
            _byKey('setup-first-level').hitTestable(),
            findsOneWidget,
            reason: 'the level link, $code',
          );
          await fits(
            const SpeakingOfferPage(
              request: DrillRequest.daily(language: 'es'),
            ),
            _fresh(),
            reason: 'speaking offer, $code',
          );
          await fits(
            DrillPage(
              request: DrillRequest.untaught('es-en-a', skill: Skill.listening),
            ),
            _fresh(tts: FixedTtsEngine(const <String>{'es'})),
            reason: 'hearing check, $code',
          );
          await _tapKey(tester, 'hear-no');
          expect(tester.takeException(), isNull, reason: 'no sound, $code');
          await fits(
            const DrillPage(request: DrillRequest.daily(language: 'es')),
            _fresh(
              settings: SettingsNotifier(
                spokenLanguages: const <String>['en'],
                learningLanguages: const <String>['es'],
                learningChosen: true,
              ),
            ),
            reason: 'first teach card, $code',
          );
        }
      });
    }
  });
}
