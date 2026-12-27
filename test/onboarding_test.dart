// Onboarding: the app opens on Today with real decks and the bar switches
// tabs; the tour walks, skips, goes back as Android back does, and claims
// only what ships; a double tap cannot skip a step; the sound check asks for
// the microphone only on Record and saves speaking and listening as it
// found them; setup asks five questions, holds each until answered, writes
// nothing until Start (or Save, gone through again), keeps the answers when
// the app is closed or a download fails, finds a language by its English or
// own name or an alias, and reads saves from before skills as skills.

import 'dart:io';

import 'package:fluenough/app.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/course_explaining.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/features.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/profile.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/setup.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/core/sound/sound_check.dart';
import 'package:fluenough/core/speech/speech_engine.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/onboarding/explain_step.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/features/onboarding/onboarding_step.dart';
import 'package:fluenough/features/onboarding/sound_check_step.dart';
import 'package:fluenough/features/onboarding/tour_step.dart';
import 'package:fluenough/features/placement/onboarding_placement.dart';
import 'package:fluenough/features/settings/settings_page.dart';
import 'package:fluenough/features/stats/stats_page.dart';
import 'package:fluenough/features/words/words_page.dart';
import 'package:fluenough/features/today/today_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/widgets/fluenough_mark.dart';
import 'package:fluenough/ui/widgets/language_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'support/deck_remote.dart';
import 'support/harness.dart';
import 'support/picker.dart';
import 'support/setup_courses.dart';

// From app_shell_test.dart.
/// Whether [page] is the tab on screen, rather than kept alive offstage.
bool showing(WidgetTester tester, Type page) =>
    find.byType(page).hitTestable().evaluate().isNotEmpty;

// From sound_check_test.dart.
/// The first launch's microphone and sound check (#89): record two seconds,
/// play them back, and keep speaking or listening off where either failed.

void main() {
  group('the app shell', () {
    testWidgets(
      'starts on Today with the real decks; the bar switches tabs, and back '
      'returns to Today',
      (tester) async {
        usePhone(tester);
        final state = await pumpApp(tester);

        expect(state.status, CatalogStatus.ready);
        expect(state.deckById('es-en-core-100'), isNotNull);
        expect(state.deckById('hi-en-script-vowels'), isNotNull);
        expect(state.brokenDecks, isEmpty);
        expect(state.currentProfile.id, Profile.defaultProfile.id);

        expect(showing(tester, TodayPage), isTrue);
        final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(bar.selectedIndex, ShellTab.today.index);

        {
          final l10n = l10nOf(tester);

          for (final (label, page, tab) in <(String, Type, ShellTab)>[
            (l10n.navDecks, DecksPage, ShellTab.decks),
            (l10n.navWords, WordsPage, ShellTab.words),
            (l10n.navProgress, StatsPage, ShellTab.progress),
            (l10n.navSettings, SettingsPage, ShellTab.settings),
            (l10n.navToday, TodayPage, ShellTab.today),
          ]) {
            await tester.tap(
              find.descendant(
                of: find.byType(NavigationBar),
                matching: find.text(label),
              ),
            );
            await tester.pumpAndSettle();
            expect(showing(tester, page), isTrue, reason: label);
            expect(state.shellTab.value, tab);
          }

          await tester.tap(find.text(l10n.navDecks));
          await tester.pumpAndSettle();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(showing(tester, TodayPage), isTrue);
        }
      },
    );

    testWidgets(
      'a sideways swipe changes tab and stops at the ends; the language bar '
      'and an upright drag keep theirs (#683)',
      (tester) async {
        usePhone(tester);
        final state = await pumpApp(
          tester,
          state: AppState.test(
            settings: SettingsNotifier(
              spokenLanguages: const <String>['en'],
              learningLanguages: const <String>['hi', 'bn'],
              learningChosen: true,
              languageChoice: 'hi',
            ),
          ),
        );
        Future<void> swipeOn(Type page, Offset by) async {
          await tester.dragFrom(
            tester.getCenter(find.byType(page).hitTestable()),
            by,
          );
          await tester.pumpAndSettle(const Duration(seconds: 2));
        }

        int selected() => tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .selectedIndex;

        // Left on Home: Decks, and the bar follows. Right: back to Home.
        await swipeOn(TodayPage, const Offset(-250, 0));
        expect(state.shellTab.value, ShellTab.decks);
        expect(showing(tester, DecksPage), isTrue);
        expect(selected(), ShellTab.decks.index);
        await swipeOn(DecksPage, const Offset(250, 0));
        expect(state.shellTab.value, ShellTab.today);
        // Right on Home: nothing before it.
        await swipeOn(TodayPage, const Offset(250, 0));
        expect(state.shellTab.value, ShellTab.today);

        // An upright drag scrolls, and the tab stays.
        await swipeOn(TodayPage, const Offset(30, -300));
        expect(state.shellTab.value, ShellTab.today);

        // A swipe on the language bar changes the language, not the tab.
        await tester.drag(
          find
              .descendant(
                of: find.byType(LanguageBar),
                matching: find.byType(GestureDetector),
              )
              .hitTestable()
              .first,
          const Offset(-44, 0),
        );
        await tester.pumpAndSettle(const Duration(seconds: 2));
        expect(state.shownLanguage, 'bn');
        expect(state.shellTab.value, ShellTab.today);

        // Left on Settings: nothing after it.
        state.shellTab.value = ShellTab.settings;
        await tester.pumpAndSettle();
        await swipeOn(SettingsPage, const Offset(-250, 0));
        expect(state.shellTab.value, ShellTab.settings);
        expect(selected(), ShellTab.settings.index);
      },
    );

    testWidgets(
      'the pages follow the finger and the bar follows them; a short slow '
      'drag springs back, a tap on the bar slides to the tab (#683)',
      (tester) async {
        usePhone(tester);
        final state = await pumpApp(
          tester,
          state: AppState.test(
            settings: SettingsNotifier(
              spokenLanguages: const <String>['en'],
              learningLanguages: const <String>['hi', 'bn'],
              learningChosen: true,
              languageChoice: 'hi',
            ),
          ),
        );
        int selected() => tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .selectedIndex;
        final width = tester.getSize(find.byType(TodayPage)).width;

        // Held a little way across, the pages are between the two tabs, and
        // the bar is on the nearer one.
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(TodayPage)),
        );
        // The first move only wins the drag: the pages follow the finger from
        // where it won, like a finger that moves in many small steps.
        await gesture.moveBy(const Offset(-24, 0));
        await tester.pump();
        await gesture.moveBy(Offset(-width * 0.3, 0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.byType(DecksPage)).dx,
          closeTo(width * 0.7, 30),
        );
        expect(selected(), ShellTab.today.index);
        await gesture.moveBy(Offset(-width * 0.3, 0));
        await tester.pump();
        expect(selected(), ShellTab.decks.index);

        // Let go slowly, less than half a page from Home: it springs back.
        await gesture.moveBy(Offset(width * 0.4, 0));
        await tester.pump(const Duration(seconds: 1));
        await gesture.up();
        await tester.pumpAndSettle(const Duration(seconds: 2));
        expect(state.shellTab.value, ShellTab.today);
        expect(selected(), ShellTab.today.index);
        expect(tester.getTopLeft(find.byType(TodayPage)).dx, 0);

        // A tap on the bar slides there.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.byIcon(Icons.insert_chart_outlined),
          ),
        );
        await tester.pump(); // the slide's first frame starts its clock
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.getTopLeft(find.byType(StatsPage)).dx, greaterThan(0));
        await tester.pumpAndSettle(const Duration(seconds: 2));
        expect(state.shellTab.value, ShellTab.progress);
        expect(showing(tester, StatsPage), isTrue);
        expect(tester.getTopLeft(find.byType(StatsPage)).dx, 0);
      },
    );
  });

  group('the tab pager', () {
    Future<AppState> pumpPager(WidgetTester tester) async {
      usePhone(tester);
      return pumpApp(
        tester,
        state: AppState.test(
          settings: SettingsNotifier(
            spokenLanguages: const <String>['en'],
            learningLanguages: const <String>['hi', 'bn'],
            learningChosen: true,
            languageChoice: 'hi',
          ),
        ),
      );
    }

    int selected(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    Finder barIcon(IconData icon) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    );

    List<String> opened(AppState state) => <String>[
      for (final e in state.log.entries)
        if (e.message.startsWith('Opened tab')) e.message,
    ];

    testWidgets('a fast fling commits to the next tab however short it is', (
      tester,
    ) async {
      final state = await pumpPager(tester);
      await tester.fling(find.byType(TodayPage), const Offset(-60, 0), 1500);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(state.shellTab.value, ShellTab.decks);
      expect(showing(tester, DecksPage), isTrue);
      expect(selected(tester), ShellTab.decks.index);
    });

    testWidgets('a cancelled drag springs back to the page it started on', (
      tester,
    ) async {
      final state = await pumpPager(tester);
      final width = tester.getSize(find.byType(TodayPage)).width;
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(TodayPage)),
      );
      await gesture.moveBy(const Offset(-24, 0)); // wins the drag
      await tester.pump();
      await gesture.moveBy(Offset(-width * 0.7, 0));
      await tester.pump();
      expect(selected(tester), ShellTab.decks.index);
      await gesture.cancel();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(state.shellTab.value, ShellTab.today);
      expect(selected(tester), ShellTab.today.index);
      expect(tester.getTopLeft(find.byType(TodayPage)).dx, 0);
    });

    testWidgets('with reduce motion a tap on the bar switches at once', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final state = await pumpPager(tester);
      await tester.tap(barIcon(Icons.insert_chart_outlined));
      await tester.pump();
      expect(state.shellTab.value, ShellTab.progress);
      expect(tester.getTopLeft(find.byType(StatsPage)).dx, 0);
      expect(showing(tester, StatsPage), isTrue);
    });

    testWidgets('a touch catches the pages mid-slide and sets them down on '
        'the nearest tab', (tester) async {
      final state = await pumpPager(tester);
      // Today is offstage once the pages slide away: read its width first.
      final width = tester.getSize(find.byType(TodayPage)).width;
      await tester.tap(barIcon(Icons.insert_chart_outlined));
      await tester.pump(); // the slide's first frame starts its clock
      await tester.pump(const Duration(milliseconds: 100));
      final caught = tester.getTopLeft(find.byType(StatsPage)).dx;
      expect(caught, greaterThan(0));
      final gesture = await tester.startGesture(const Offset(200, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getTopLeft(find.byType(StatsPage)).dx, closeTo(caught, 1));
      // Stats is the fourth page: its left edge is three pages less the
      // offset.
      final nearest = ShellTab.values[((3 * width - caught) / width).round()];
      await gesture.up();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(state.shellTab.value, nearest);
      expect(selected(tester), nearest.index);
      expect(
        tester
            .getTopLeft(
              find.byType(switch (nearest) {
                ShellTab.decks => DecksPage,
                ShellTab.words => WordsPage,
                _ => StatsPage,
              }),
            )
            .dx,
        0,
      );
    });

    testWidgets('a tap on the bar selects the target throughout, with no '
        'flicker back and no walk through the middle tabs', (tester) async {
      final state = await pumpPager(tester);
      await tester.tap(barIcon(Icons.settings_outlined));
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(selected(tester), ShellTab.settings.index);
        expect(state.shellTab.value, ShellTab.settings);
      }
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(showing(tester, SettingsPage), isTrue);
    });

    testWidgets('only the tab the pages settle on is logged', (tester) async {
      final state = await pumpPager(tester);
      final width = tester.getSize(find.byType(TodayPage)).width;

      // Over halfway and back: the bar passes Decks, nothing is logged.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(TodayPage)),
      );
      await gesture.moveBy(Offset(-width * 0.7, 0));
      await tester.pump();
      await gesture.moveBy(Offset(width * 0.6, 0));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(state.shellTab.value, ShellTab.today);
      expect(opened(state), isEmpty);

      // A tap two tabs away logs the target once, not Decks on the way.
      await tester.tap(barIcon(Icons.settings_outlined));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(opened(state), <String>['Opened tab settings']);

      // A swipe back one tab logs that tab once.
      await tester.fling(find.byType(SettingsPage), const Offset(300, 0), 1500);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(opened(state), <String>[
        'Opened tab settings',
        'Opened tab progress',
      ]);
    });
  });

  group('the tour', () {
    // A cached asset's future belongs to the test that first read it.
    setUp(rootBundle.clear);

    Future<SettingsNotifier> firstLaunch(WidgetTester tester) async {
      usePhone(tester);
      final settings = SettingsNotifier();
      final state = AppState.test(settings: settings);
      addTearDown(state.dispose);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        withLanguageList(FluenoughApp(key: UniqueKey(), state: state)),
      );
      await tester.pumpAndSettle();
      return settings;
    }

    String title(AppLocalizations l10n, int slide) =>
        tourSlides[slide].title(l10n);

    Future<void> tapKey(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(ValueKey<String>(key)));
      await tester.pumpAndSettle();
    }

    test('the tour claims only what ships (ADR-0008)', () {
      expect(Feature.available, containsAll(tourClaims));
      for (final skill in tourSkills) {
        expect(tourClaims, contains(skill.feature), reason: skill.name);
      }
      expect(tourClaims, isNot(contains(Feature.drillPair)));
      expect(tourStep.pages, tourSlides.length);
    });

    testWidgets('Next walks the app language, the welcome, every slide, the '
        'sound check and the first question; a swipe turns the slide, Skip '
        'skips, back returns where it left', (tester) async {
      final semantics = tester.ensureSemantics();
      final settings = await firstLaunch(tester);
      final l10n = l10nOf(tester);

      expect(find.byType(BackButton), findsNothing);
      await tapKey(tester, 'setup-app-en');
      await tapKey(tester, 'setup-next');
      expect(find.text(l10n.appTitle), findsOneWidget);
      expect(find.byType(FluenoughMark), findsOneWidget, reason: 'the logo');
      await tester.tap(find.text(l10n.onboardingStart));
      await tester.pumpAndSettle();

      final count = tourSlides.length;
      for (var i = 0; i < count; i++) {
        expect(find.text(title(l10n, i)), findsOneWidget, reason: '$i');
        expect(
          find.bySemanticsLabel(
            l10n.onboardingTourPosition(i + 1, count, title(l10n, i)),
          ),
          findsOneWidget,
        );
        expect(
          find.text(l10n.onboardingSkip),
          i == count - 1 ? findsNothing : findsOneWidget,
          reason: 'no Skip on the last slide',
        );
        await tester.tap(find.text(l10n.onboardingNext));
        await tester.pumpAndSettle();
      }

      // The sound check (#89), which Next passes without asking anything.
      expect(find.text(l10n.onboardingSoundTitle), findsOneWidget);
      await tester.tap(find.text(l10n.onboardingNext));
      await tester.pumpAndSettle();
      expect(find.byType(ExplainContent), findsOneWidget);
      expect(settings.spokenLanguages, isEmpty, reason: 'nothing saved yet');
      semantics.dispose();

      {
        final settings = await firstLaunch(tester);
        final l10n = l10nOf(tester);
        await tapKey(tester, 'setup-app-en');
        await tapKey(tester, 'setup-next');
        await tester.tap(find.text(l10n.onboardingStart));
        await tester.pumpAndSettle();

        await tester.drag(find.byType(PageView), const Offset(-300, 0));
        await tester.pumpAndSettle();
        expect(find.text(title(l10n, 1)), findsOneWidget);

        await tester.tap(find.text(l10n.onboardingSkip));
        await tester.pumpAndSettle();
        expect(find.text(l10n.onboardingSoundTitle), findsOneWidget);

        // Android back: the slide it was left on, the one before, the welcome.
        for (final expected in <String>[
          title(l10n, 1),
          title(l10n, 0),
          l10n.onboardingStart,
        ]) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text(expected), findsOneWidget);
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('setup-app-en')),
          findsOneWidget,
        );
        final scope = tester.widget<PopScope<Object?>>(
          find.byWidgetPredicate((w) => w is PopScope && w.child is Scaffold),
        );
        expect(scope.canPop, isTrue, reason: 'back on the first step leaves');
        expect(settings.spokenLanguages, isEmpty);
      }
    });

    testWidgets('on a small phone at large text the button holds its words '
        '(#2434)', (tester) async {
      usePhone(tester, textScale: 1.4);
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      await pumpScreen(tester, OnboardingFlow(choices: pickerSpokenList));
      final l10n = l10nOf(tester);
      final button = find.byKey(const ValueKey<String>('setup-next'));
      final said = find.descendant(
        of: button,
        matching: find.text(l10n.setupAppLanguage),
      );
      final label = tester.getRect(said);
      final around = tester.getRect(button);
      expect(label.top - around.top, greaterThanOrEqualTo(8));
      expect(around.bottom - label.bottom, greaterThanOrEqualTo(8));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'the on-screen Back does what Android back does, and a double tap '
      'cannot skip a step',
      (tester) async {
        usePhone(tester);
        await pumpScreen(
          tester,
          const OnboardingFlow(startAt: 'tour', page: 2),
        );
        final l10n = l10nOf(tester);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text(title(l10n, 1)), findsOneWidget);

        {
          usePhone(tester);
          await pumpScreen(tester, OnboardingFlow(choices: pickerSpokenList));
          final l10n = l10nOf(tester);
          await tapKey(tester, 'setup-app-en');
          final next = find.byKey(const ValueKey<String>('setup-next'));
          await tester.tap(next);
          await tester.tap(next);
          await tester.pumpAndSettle();
          expect(find.text(l10n.onboardingStart), findsOneWidget);
          await tester.tap(find.text(l10n.onboardingStart));
          await tester.tap(next);
          await tester.pumpAndSettle();
          expect(find.text(title(l10n, 0)), findsOneWidget);
        }
      },
    );

    // The words come first: at 1.0 they all fit beside the picture; larger,
    // the picture shrinks and then goes before a single word is cut, and what
    // still does not fit scrolls, with a scrollbar to say so.

    testWidgets('right to left, the frame and the pages mirror', (
      tester,
    ) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: OnboardingFlow(startAt: 'tour'),
        ),
      );
      final l10n = l10nOf(tester);
      expect(textStart(tester, find.text(title(l10n, 0))), 24);
      expect(
        tester.getTopRight(find.text(title(l10n, 0))).dx,
        390 - 24,
        reason: 'the inset is directional',
      );
      expect(tester.getCenter(find.byType(BackButton)).dx, greaterThan(195));
      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text(title(l10n, 1)), findsOneWidget);
    });
  });

  group('the sound check', () {
    setUp(rootBundle.clear);

    final choices = pickerSpokenList;

    /// Answers as far as the sound check: the app in English, and lessons in
    /// it.
    SetupDraft answered() => SetupDraft()
      ..app = 'en'
      ..settledApp = 'en'
      ..answer = SetupAnswer.yes
      ..explain = 'en';

    /// A first launch at the sound check, on [sound] and a recogniser that
    /// hears Spanish (or none, with [recogniser] false).
    Future<AppState> atSoundCheck(
      WidgetTester tester,
      FixedSoundCheck sound, {
      bool recogniser = true,
    }) async {
      usePhone(tester);
      final settings = SettingsNotifier();
      addTearDown(settings.dispose);
      final state = AppState.test(
        settings: settings,
        soundCheck: sound,
        speech: recogniser
            ? FixedSpeechEngine(onDevice: <String>{'es'})
            : FixedSpeechEngine(),
      );
      await pumpScreen(
        tester,
        OnboardingFlow(startAt: 'sound', choices: choices, draft: answered()),
        state: state,
      );
      return state;
    }

    /// Scrolls the check until [finder] is built: at a large text size, or
    /// with a long message, part of it starts below the fold.
    Future<void> reveal(WidgetTester tester, Finder finder) async {
      final check = find.descendant(
        of: find.byType(SoundCheckContent),
        matching: find.byType(Scrollable),
      );
      if (finder.evaluate().isEmpty && check.evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(finder, 120, scrollable: check.first);
      }
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await reveal(tester, finder);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> record(WidgetTester tester) => tap(
      tester,
      find.bySemanticsLabel(l10nOf(tester).onboardingSoundRecord),
    );

    /// Goes on through the questions, picks Bengali to learn and starts.
    Future<void> finish(WidgetTester tester) async {
      final next = find.byKey(const ValueKey<String>('setup-next'));
      await tap(tester, next); // to what explains lessons
      await tap(tester, next); // to the languages known
      await tap(tester, next); // to what to learn
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'Bengali',
      );
      await tester.pumpAndSettle();
      final bengali = find.byKey(const ValueKey<String>('add-bn'));
      await scrollListTo(tester, bengali);
      await tap(tester, bengali);
      await tap(tester, next); // to the summary
      await tap(tester, next); // Start
    }

    testWidgets(
      'it asks for the microphone only when Record is tapped, and heard '
      'switches speaking and listening on',
      (tester) async {
        final sound = FixedSoundCheck();
        await atSoundCheck(tester, sound);
        final l10n = l10nOf(tester);
        expect(find.text(l10n.onboardingSoundTitle), findsOneWidget);
        expect(sound.recordings, 0);
        await record(tester);
        expect(sound.recordings, 1);

        {
          final sound = FixedSoundCheck();
          final state = await atSoundCheck(tester, sound);
          final l10n = l10nOf(tester);
          await record(tester);
          expect(sound.playbacks, 1);
          expect(find.text(l10n.onboardingSoundHeardYou), findsOneWidget);
          await tap(tester, find.text(l10n.onboardingSoundYes));
          expect(find.text(l10n.onboardingSoundSpeakingOn), findsOneWidget);
          expect(find.text(l10n.onboardingSoundListeningOn), findsOneWidget);
          expect(find.text(l10n.commonRetry), findsNothing);
          expect(
            state.settings.isEnabled(Skill.speaking),
            isFalse,
            reason: 'nothing is saved before the last step',
          );
          await finish(tester);
          expect(state.settings.isEnabled(Skill.speaking), isTrue);
          expect(state.settings.isEnabled(Skill.listening), isTrue);
        }
      },
    );

    testWidgets('refused or silent: speaking stays off', (tester) async {
      final sound = FixedSoundCheck(grants: false);
      final state = await atSoundCheck(tester, sound);
      final l10n = l10nOf(tester);
      await record(tester);
      // Nothing recorded, so a beep tests the sound.
      expect(find.text(l10n.onboardingSoundHeardBeep), findsOneWidget);
      await tap(tester, find.text(l10n.onboardingSoundYes));
      expect(find.text(l10n.onboardingSoundRefused), findsOneWidget);
      expect(find.text(l10n.onboardingSoundListeningOn), findsOneWidget);

      sound.grants = true;
      await tap(tester, find.text(l10n.commonRetry));
      expect(sound.recordings, 2, reason: 'asked again');
      expect(find.text(l10n.onboardingSoundHeardYou), findsOneWidget);
      await tap(tester, find.text(l10n.onboardingSoundYes));
      expect(find.text(l10n.onboardingSoundSpeakingOn), findsOneWidget);
      await finish(tester);
      expect(state.settings.isEnabled(Skill.speaking), isTrue);

      {
        final sound = FixedSoundCheck(records: RecordFailure.silent);
        await atSoundCheck(tester, sound);
        final l10n = l10nOf(tester);
        await record(tester);
        await tap(tester, find.text(l10n.onboardingSoundYes));
        expect(find.text(l10n.onboardingSoundSilent), findsOneWidget);
      }
    });

    testWidgets('playback failing: listening is saved off without asking', (
      tester,
    ) async {
      final sound = FixedSoundCheck(plays: false);
      final state = await atSoundCheck(tester, sound);
      final l10n = l10nOf(tester);
      await record(tester);
      expect(find.text(l10n.onboardingSoundHeardYou), findsNothing);
      expect(find.text(l10n.onboardingSoundListeningOff), findsOneWidget);
      await finish(tester);
      expect(state.settings.isEnabled(Skill.listening), isFalse);
    });
  });

  group('setup', () {
    // A cached asset's future belongs to the test that first read it.
    setUp(rootBundle.clear);

    // Setup without the welcome, the tour and the sound check, which the
    // groups above walk.
    final questions = <OnboardingStep>[
      for (final step in onboardingSteps)
        if (!step.firstRunOnly) step,
    ];

    Finder byKey(String key) => find.byKey(ValueKey<String>(key));

    Future<void> tapKey(WidgetTester tester, String key) async {
      await scrollListTo(tester, byKey(key));
      await tester.ensureVisible(byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(byKey(key));
      await tester.pumpAndSettle();
    }

    bool held(WidgetTester tester) =>
        tester.widget<FilledButton>(byKey('setup-next')).onPressed == null;

    Future<(AppState, SettingsNotifier)> open(
      WidgetTester tester, {
      ThemeMode themeMode = ThemeMode.light,
      double textScale = 1.0,
    }) async {
      usePhone(tester, textScale: textScale);
      final settings = SettingsNotifier();
      final state = AppState.test(
        decks: MemoryDeckSource(setupCourses()),
        settings: settings,
      );
      addTearDown(state.dispose);
      addTearDown(settings.dispose);
      await pumpScreen(
        tester,
        OnboardingFlow(steps: questions, choices: pickerSpokenList),
        state: state,
        themeMode: themeMode,
      );
      return (state, settings);
    }

    // The mockup's shortest ways: seven taps with the app in Hindi, which
    // courses are taught from, and eight in Tamil, which none is.
    for (final (app, taps) in <(String, List<String>)>[
      (
        'hi',
        <String>[
          'setup-app-hi',
          'setup-next',
          'setup-next',
          'setup-next',
          'add-es',
          'setup-next',
          'setup-next',
        ],
      ),
      (
        'ta',
        <String>[
          'setup-app-ta',
          'setup-next',
          'setup-read-in-none',
          'setup-next',
          'setup-next',
          'add-es',
          'setup-next',
          'setup-next',
        ],
      ),
    ]) {
      testWidgets('with the app in $app, ${taps.length} taps set up a course, '
          'written at Start', (tester) async {
        final (state, settings) = await open(tester);
        for (final key in taps) {
          await tapKey(tester, key);
        }
        expect(settings.learningChosen, isTrue);
        expect(settings.setupDraft, isNull);
        expect(state.learningCodes, <String>{'es'});
        expect(settings.appLocale?.languageCode, app);
        expect(settings.spokenLanguages, contains(app));
      });
    }

    for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the questions fit and save at 1.4x text in ${mode.name}', (
        tester,
      ) async {
        final (state, _) = await open(tester, themeMode: mode, textScale: 1.4);
        for (final key in <String>[
          'setup-app-en',
          'setup-next',
          'setup-next',
          'setup-next',
          'add-es',
          'setup-next',
          'setup-next',
        ]) {
          await tapKey(tester, key);
          expect(tester.takeException(), isNull, reason: key);
        }
        expect(state.learningCodes, <String>{'es'});
      });
    }

    testWidgets('each question holds Next until it is answered, and an open '
        'question about a course survives Back', (tester) async {
      await open(tester);
      final l10n = l10nOf(tester);
      expect(held(tester), isTrue);
      expect(find.text(l10n.setupAppLanguage), findsWidgets);
      await tapKey(tester, 'setup-app-en');
      expect(held(tester), isFalse);
      await tapKey(tester, 'setup-next');
      await tapKey(tester, 'setup-next');

      // A language added and given no level keeps the step.
      await tapKey(tester, 'setup-add-hi');
      await tapKey(tester, 'setup-next');
      expect(byKey('setup-known-hi'), findsOneWidget);
      expect(byKey('setup-finder'), findsNothing);
      await tapKey(tester, 'setup-forget-hi');
      expect(byKey('setup-known-hi'), findsNothing);
      await tapKey(tester, 'setup-next');

      expect(held(tester), isTrue);
      expect(find.text(l10n.setupNeedLearn), findsOneWidget);
      // French is taught from Hindi only, which was never asked about.
      await tester.enterText(byKey('languages-add-search'), 'French');
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-fr');
      expect(byKey('add-ask'), findsOneWidget);
      expect(held(tester), isTrue);
      expect(find.text(l10n.setupNeedAnswer), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapKey(tester, 'setup-next');
      expect(byKey('add-ask'), findsOneWidget, reason: 'still to be answered');
      expect(held(tester), isTrue);

      await tapKey(tester, 'ask-level-2');
      expect(byKey('add-ask'), findsNothing);
      expect(held(tester), isFalse);
    });

    testWidgets('a change that opens a question about a course goes back to '
        'the course, and Done returns', (tester) async {
      await open(tester);
      for (final key in <String>[
        'setup-app-hi',
        'setup-next',
        'setup-next',
        'setup-next',
      ]) {
        await tapKey(tester, key);
      }
      // French is explained in Hindi, which the app is in.
      await tester.enterText(byKey('languages-add-search'), 'French');
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-fr');
      await tapKey(tester, 'setup-next');

      // With the app in English, Hindi was never asked about.
      await tapKey(tester, 'setup-edit-app');
      await tapKey(tester, 'setup-app-en');
      await tapKey(tester, 'setup-next');
      expect(byKey('add-ask'), findsOneWidget);
      expect(held(tester), isTrue);

      await tapKey(tester, 'ask-level-2');
      await tapKey(tester, 'setup-next');
      expect(byKey('setup-edit-app'), findsOneWidget);
      expect(held(tester), isFalse);
    });

    testWidgets('a killed app comes back to its step with its answers', (
      tester,
    ) async {
      final (state, settings) = await open(tester);
      for (final key in <String>[
        'setup-app-en',
        'setup-next',
        'setup-next',
        'setup-next',
        'add-es',
      ]) {
        await tapKey(tester, key);
      }
      expect(settings.setupDraft, isNotNull);
      expect(state.learningCodes, isEmpty, reason: 'nothing written yet');

      // Closed, and opened again.
      settings.heldLocale = null;
      await pumpScreen(
        tester,
        OnboardingFlow(steps: questions, choices: pickerSpokenList),
        state: state,
      );
      expect(byKey('setup-learning-es'), findsOneWidget);
      expect(held(tester), isFalse);
    });

    testWidgets('a learner who has set up is asked nothing again', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(
        tester,
        state: AppState.test(
          settings: SettingsNotifier(
            spokenLanguages: const <String>['en'],
            learningLanguages: const <String>['hi'],
            learningChosen: true,
          ),
        ),
      );
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(showing(tester, TodayPage), isTrue);
    });

    testWidgets('going through setup again saves nothing until Save; Discard '
        'leaves it as it was, and Undo takes a save back', (tester) async {
      usePhone(tester);
      final settings = SettingsNotifier(
        appLocale: const Locale('en'),
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      );
      final state = AppState.test(
        decks: MemoryDeckSource(setupCourses()),
        settings: settings,
      );
      addTearDown(state.dispose);
      addTearDown(settings.dispose);
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OnboardingFlow(redo: true, choices: pickerSpokenList),
                ),
              ),
              child: const Text('Redo'),
            ),
          ),
        ),
        state: state,
      );

      // Takes the course off, and leaves the rest as it is.
      Future<void> takeSpanishOff() async {
        await tester.tap(find.text('Redo'));
        await tester.pumpAndSettle();
        await tapKey(tester, 'setup-straight');
        await tapKey(tester, 'setup-add-course');
        await tapKey(tester, 'add-es');
        await tapKey(tester, 'setup-next');
      }

      await takeSpanishOff();
      expect(state.learningCodes, <String>{'es'}, reason: 'not saved yet');
      expect(settings.setupDraft, isNull, reason: 'kept in memory only');
      await tapKey(tester, 'setup-close');
      await tapKey(tester, 'setup-discard');
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(state.learningCodes, <String>{'es'});

      await takeSpanishOff();
      final l10n = l10nOf(tester, byKey('setup-next'));
      expect(find.text(l10n.setupSave), findsOneWidget);
      await tapKey(tester, 'setup-next');
      expect(state.learningCodes, isEmpty);
      await tester.tap(find.text(l10n.commonUndo));
      await tester.pumpAndSettle();
      expect(state.learningCodes, <String>{'es'});
    });

    for (final (name, fail, title)
        in <
          (
            String,
            void Function(FakeDeckRemote, MemoryDownloadedDecks),
            String Function(AppLocalizations),
          )
        >[
          (
            'no internet',
            (remote, _) => remote.failAll = FetchFailure.offline,
            (l10n) => l10n.firstOffline,
          ),
          (
            'a rate limit',
            (remote, _) => remote.failAll = FetchFailure.rateLimited,
            (l10n) => l10n.firstStopped,
          ),
          (
            'a full phone',
            (_, phone) => phone.failPut = StateError('no space left'),
            (l10n) => l10n.firstNoSpace,
          ),
        ]) {
      testWidgets('$name on the first download keeps the answers, and they can '
          'be changed', (tester) async {
        usePhone(tester);
        final remote = FakeDeckRemote(setupCourses());
        final phone = MemoryDownloadedDecks();
        final settings = SettingsNotifier();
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
            clock: () => DateTime(2026, 12, 25),
          ),
          settings: settings,
        );
        addTearDown(state.dispose);
        addTearDown(settings.dispose);
        await pumpScreen(
          tester,
          OnboardingFlow(steps: questions, choices: pickerSpokenList),
          state: state,
        );
        for (final key in <String>[
          'setup-app-en',
          'setup-next',
          'setup-next',
          'setup-next',
          'add-es',
          'setup-next',
        ]) {
          await tapKey(tester, key);
        }
        fail(remote, phone);
        await tapKey(tester, 'setup-next');

        expect(find.text(title(l10nOf(tester))), findsOneWidget);
        expect(byKey('setup-first-action'), findsOneWidget);
        expect(settings.setupDraft, isNotNull);

        await tapKey(tester, 'setup-first-change');
        expect(byKey('setup-course-es'), findsOneWidget);
        // The retry timer of the download screen is gone with it.
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('the finder finds a language by its English or own name or an '
        'alias, and leaves English out', (tester) async {
      usePhone(tester);
      await pumpScreen(
        tester,
        OnboardingFlow(
          startAt: SetupSteps.learn,
          draft: SetupDraft()
            ..app = 'en'
            ..settledApp = 'en'
            ..answer = SetupAnswer.yes
            ..explain = 'en',
          choices: pickerSpokenList,
        ),
      );
      for (final (text, code) in <(String, String)>[
        ('Bengali', 'bn'),
        ('বাং', 'bn'),
        ('Urdu', 'hi'),
      ]) {
        await tester.enterText(byKey('languages-add-search'), text);
        await tester.pumpAndSettle();
        expect(byKey('add-$code'), findsOneWidget, reason: text);
      }
      await tester.enterText(byKey('languages-add-search'), 'Engl');
      await tester.pumpAndSettle();
      expect(byKey('add-en'), findsNothing);
    });

    testWidgets('the app offers Find my level for a language learned on the '
        'first launch before it opens, and starting at the beginning goes on '
        'to the app', (tester) async {
      usePhone(tester);
      final settings = SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['hi'],
        learningChosen: true,
      )..placementOffers = const <String>['hi'];
      final state = await pumpApp(
        tester,
        state: AppState.test(settings: settings),
      );
      final l10n = l10nOf(tester);
      expect(find.byType(OnboardingPlacementOffer), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text(l10n.placementStartAtBeginning));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPlacementOffer), findsNothing);
      expect(showing(tester, TodayPage), isTrue);
      expect(state.settings.placementOffers, isEmpty);
      expect(state.settings.placedDecks, isEmpty);
    });

    testWidgets('a language the catalogue has no entry for is not offered, so '
        'the app opens instead of waiting on a spinner', (tester) async {
      usePhone(tester);
      final settings = SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['hi', 'zz'],
        learningChosen: true,
      )..placementOffers = const <String>['zz'];
      await pumpApp(tester, state: AppState.test(settings: settings));
      expect(find.byType(OnboardingPlacementOffer), findsNothing);
      expect(showing(tester, TodayPage), isTrue);
    });

    SpokenLanguage language(String code) =>
        pickerSpokenList.firstWhere((l) => l.code == code);

    const devanagariAnswer = 'मुझे देवनागरी लिपि पढ़नी आती है';
    const urduAnswer = 'مجھے فارسی-عربی (اردو) رسم الخط پڑھنا آتا ہے';

    test('an answer is marked and drawn by its own script: Perso-Arabic is '
        'Urdu and right to left where it is a second script', () {
      expect(SpokenLanguage.isRtlText(urduAnswer), isTrue);
      expect(SpokenLanguage.isRtlText(devanagariAnswer), isFalse);
      expect(language('hi').localeCodeFor(urduAnswer), 'ur');
      expect(language('hi').localeCodeFor(devanagariAnswer), 'hi');
      // Punjabi's Shahmukhi answer is written in Gurmukhi: left to right.
      final shahmukhi = language('pa').canReadIn('shahmukhi')!;
      expect(SpokenLanguage.isRtlText(shahmukhi), isFalse);
      expect(language('pa').localeCodeFor(shahmukhi), 'pa');
      // Where Perso-Arabic is the language's own script, its own code.
      expect(language('sd').localeCodeFor(urduAnswer), 'sd');
    });
  });

  group('the older lists and skills agree', () {
    final choices = pickerSpokenList;
    SpokenLanguage language(String code) =>
        choices.firstWhere((l) => l.code == code);

    /// The answers of a first launch in [app], saved at Start.
    Future<AppState> started(SetupDraft draft) async {
      final state = AppState.test(settings: SettingsNotifier());
      addTearDown(state.dispose);
      await state.load();
      SetupAnswers(state, draft: draft)
        ..begin(choices)
        ..save();
      return state;
    }

    test('setup saves the levels and skills, and the older lists the other '
        'screens read are kept right', () async {
      final state = await started(
        SetupDraft()
          ..app = 'en'
          ..known['en'] = <String, int>{
            'speak': SkillLevel.getBy,
            'hear': SkillLevel.getBy,
            'read:latin': SkillLevel.getBy,
            'write:latin': SkillLevel.getBy,
          }
          ..known['bn'] = <String, int>{
            'speak': SkillLevel.getBy,
            'hear': SkillLevel.getBy,
            'read:bengali': SkillLevel.getBy,
          }
          ..learn.add('es')
          ..skills['es'] = (
            levels: <String, int>{'read:latin': 0, 'write:latin': 0},
            practised: <String>['read:latin', 'write:latin'],
            auto: const <String>[],
          ),
      );

      expect(
        state.skillsOf(language('bn')),
        LanguageSkills()
            .withSpokenLevel(SpokenLevel.hearSpeak)
            .withScriptLevel('bengali', ScriptLevel.read),
      );
      expect(
        state.skillsOf(language('es')),
        LanguageSkills().withScriptLevel('latin', ScriptLevel.learn),
      );
      expect(state.skillsOf(language('en')), englishKnownByDefault());
      // What the review-languages, fact-languages and script-offers screens
      // read: who speaks what, which scripts are read, what is learned.
      expect(state.settings.spokenLanguages, ['en', 'bn']);
      // The Latin letters of Spanish are known with the app in English.
      expect(state.settings.scriptsRead, <String, bool>{
        'en': true,
        'bn': true,
        'es': true,
      });
      expect(state.learningCodes, {'es'});
      final readers = scriptReaders(choices, state.settings.scriptsRead);
      expect(readers.keys, unorderedEquals(<String>['bengali', 'latin']));
      expect(readers['bengali'], <String>['bn']);
      expect(readers['latin'], unorderedEquals(<String>['en', 'es']));
    });

    test('a language with no level is not saved, and English never asked '
        'about is not taken as read', () async {
      // With the app in Gujarati, English is assumed until setup says it was
      // not; in Hindi nothing is assumed, so nothing is written over it.
      for (final app in <String>['gu', 'hi']) {
        final state = await started(
          SetupDraft()
            ..app = app
            ..known['bn'] = <String, int>{},
        );
        expect(state.settings.languageSkillsOf('bn'), isNull);
        expect(
          state.settings.languageSkillsOf('en'),
          app == 'gu' ? isEmpty : isNull,
        );
        expect(state.skillsOf(language('en')).isAllLeave, isTrue);
        expect(state.readLevelOf('en'), isNull);
      }
    });

    test(
      'saves from before skills read as skills until they are edited',
      () async {
        final settings = SettingsNotifier(
          spokenLanguages: const <String>['bn', 'en'],
          learningLanguages: const <String>['es'],
          learningChosen: true,
        )..restore(const {'scripts_read': '{"bn":true,"en":true}'});
        final state = AppState.test(settings: settings);
        addTearDown(state.dispose);
        await state.load();

        final bn = state.skillsOf(language('bn'));
        expect(bn.spokenLevel, SpokenLevel.hearSpeak);
        expect(bn.scriptLevelOf('bengali'), ScriptLevel.read);
        expect(state.skillsOf(language('es')).anyLearn, isTrue);
        expect(state.skillsOf(language('hi')).isAllLeave, isTrue);
        // Nothing was written by reading.
        expect(settings.languageSkillsOf('bn'), isNull);
      },
    );
  });

  group('what setup writes', () {
    Future<AppState> loaded(
      SettingsNotifier settings, {
      DeckSource? decks,
      DeckDownloads? downloads,
    }) async {
      final state = AppState.test(
        decks: decks ?? MemoryDeckSource(setupCourses()),
        deckDownloads: downloads,
        settings: settings,
      );
      addTearDown(state.dispose);
      await state.load();
      return state;
    }

    /// A learner of Spanish with the app in English.
    SettingsNotifier learner() => SettingsNotifier(
      appLocale: const Locale('en'),
      spokenLanguages: const <String>['en'],
      learningLanguages: const <String>['es'],
      learningChosen: true,
    )..languageModel = '2';

    test('Start again after changing the app language moves the course, and '
        'forgets the language setup added itself', () async {
      final state = await loaded(SettingsNotifier());
      final answers = SetupAnswers(state)
        ..begin(pickerSpokenList)
        ..chooseApp('en')
        ..leaveApp()
        ..learn('es')
        ..save();
      expect(state.settings.courseUse('es'), 'en');

      answers
        ..chooseApp('hi')
        ..leaveApp()
        ..save();
      expect(state.settings.courseUse('es'), 'hi');
      expect(state.settings.spokenLanguages, <String>['hi']);
    });

    test('a redo that takes back the language of one course shows the usual '
        'one before Save', () async {
      final state = await loaded(
        learner()
          ..setCourseNative('es', 'hi')
          ..setCourseUse('es', 'hi'),
      );
      final answers = SetupAnswers(state, redo: true)
        ..begin(pickerSpokenList)
        ..chooseCourseNative('es', null);
      expect(answers.explaining('es', answers.made['es']!), 'en');
      expect(answers.explainedBefore('es'), 'hi');
    });

    test(
      'a course dropped in a redo keeps its decks, so Undo has them',
      () async {
        final phone = MemoryDownloadedDecks();
        final state = await loaded(
          learner(),
          decks: DeckSources(<DeckSource>[
            MemoryDeckSource(<String, String>{
              'decks/themes.yaml': File('decks/themes.yaml').readAsStringSync(),
            }),
            phone,
          ]),
          downloads: DeckDownloads(
            fetcher: FakeDeckRemote(setupCourses()),
            files: phone,
            clock: () => DateTime(2026, 12, 25),
          ),
        );
        expect(await state.downloadLanguage('es'), isNull);
        await pumpEventQueue();

        final answers = SetupAnswers(state, redo: true)
          ..begin(pickerSpokenList)
          ..unlearn('es');
        final undo = answers.saveChanges();
        await pumpEventQueue();
        undo();
        await pumpEventQueue();
        expect(state.learningCodes, <String>{'es'});
        expect(phone.files.keys, contains('decks/es/es-a.yaml'));
      },
    );
  });
}
