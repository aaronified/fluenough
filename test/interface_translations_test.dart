// The interface in Bengali, Gujarati, Hindi, Tamil and Telugu (#46): each
// loads and counts, a language is found and listed by the name shown, and
// the phone's language is followed where the learner chose none the app has.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/home_widget_words.dart';
import 'package:fluenough/app/interface_locale.dart';
import 'package:fluenough/app/reminder_words.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/achievements/achievement.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/features/achievements/achievement_texts.dart';
import 'package:fluenough/features/languages/language_pick_list.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/language_name.dart';

import 'support/harness.dart';
import 'support/picker.dart';

void main() {
  test('each translation loads and shows the number for 0, 1 and 2', () {
    for (final code in <String>['bn', 'gu', 'hi', 'ta', 'te']) {
      expect(AppLocalizations.supportedLocales, contains(Locale(code)));
      final l10n = lookupAppLocalizations(Locale(code));
      expect(l10n.localeName, code);
      // Hindi, Bengali and Gujarati give 0 the form of 1: it must still
      // read 0.
      for (final count in <int>[0, 1, 2]) {
        expect(
          l10n.reminderNotificationBody(count),
          contains('$count'),
          reason: '$code, $count',
        );
      }
    }
  });

  test('the sets of a course are named in each interface language', () {
    // Spanish's, as its path chooses them (#2513).
    const sets = <String>[
      'pronouns',
      'numbers-1-20',
      'everyday-words',
      'nouns-and-adjectives',
      'present-tense',
      'food',
      'places',
      'weather',
      'eating-out',
      'preterite',
      'imperfect',
      'health',
      'abstract-words',
      'subjunctive',
      'the-passive',
    ];
    final latin = RegExp('[A-Za-z]');
    for (final code in <String>['bn', 'gu', 'hi', 'ta', 'te']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final set in sets) {
        final badge = AchievementDef.deckSet(set, grammar: false);
        for (final name in <String>[badge.name(l10n), badge.fullName(l10n)]) {
          expect(name, isNot(contains(latin)), reason: '$code, $set');
        }
      }
    }
  });

  test('a set name reads well inside the sentences about its badge', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final keigo = AchievementDef.deckSet('keigo', grammar: true);
    for (final line in <String>[keigo.how(l10n), keigo.done(l10n, cards: 40)]) {
      expect(line, contains('keigo (respectful speech)'));
    }
    // Several past-tense decks, not the one table.
    final past = AchievementDef.deckSet('past-tenses', grammar: true);
    expect(past.fullName(l10n), 'Past tenses');
  });

  test('a set the app has no name for is its id as words', () {
    final badge = AchievementDef.deckSet('sea-songs', grammar: false);
    expect(badge.name(lookupAppLocalizations(const Locale('en'))), 'Sea songs');
  });

  testWidgets('a language is found by the name shown, and listed by it', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('hi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LanguagePickList(
            views: <LanguageView>[
              for (final code in <String>['es', 'ta', 'te'])
                LanguageView(
                  pickerSpokenList.singleWhere((l) => l.code == code),
                  null,
                ),
            ],
            onPick: (_) {},
            isAdded: (_) => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Finder row(String code) => find.byKey(ValueKey<String>('soon-$code'));
    Future<void> search(String text) async {
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        text,
      );
      await tester.pumpAndSettle();
    }

    // By name, set in the filters: Tamil, Telugu, Spanish in Hindi; Spanish
    // is first in English.
    for (final chip in <String>[
      'finder-filters',
      'finder-order-az',
      'finder-show',
    ]) {
      final found = find.byKey(ValueKey<String>(chip));
      await tester.ensureVisible(found);
      await tester.pumpAndSettle();
      await tester.tap(found);
      await tester.pumpAndSettle();
    }
    double top(String code) => tester.getTopLeft(row(code)).dy;
    expect(top('ta'), lessThan(top('te')));
    expect(top('te'), lessThan(top('es')));

    final hindi = lookupAppLocalizations(const Locale('hi'));
    for (final query in <String>[
      hindi.languageNameOf('te', 'Telugu'),
      'Telugu',
      'తెలుగు',
    ]) {
      await search(query);
      expect(row('te'), findsOneWidget, reason: query);
      expect(row('ta'), findsNothing, reason: query);
      expect(row('es'), findsNothing, reason: query);
    }
  });

  testWidgets('choosing what to learn, a language is found by the name shown', (
    tester,
  ) async {
    usePhone(tester);
    final settings =
        SettingsNotifier(
            spokenLanguages: const <String>['en'],
            appLocale: const Locale('hi'),
          )
          ..setupDraft =
              (SetupDraft()
                    ..step = SetupSteps.learn
                    ..app = 'hi'
                    ..settledApp = 'hi'
                    ..answer = SetupAnswer.yes
                    ..explain = 'hi')
                  .toJson();
    final state = AppState.test(settings: settings);
    addTearDown(state.dispose);
    await tester.pumpWidget(withLanguageList(FluenoughApp(state: state)));
    await tester.pumpAndSettle();
    final hindi = lookupAppLocalizations(const Locale('hi'));
    await tester.enterText(
      find.byKey(const ValueKey<String>('languages-add-search')),
      hindi.languageNameOf('te', 'Telugu'),
    );
    await tester.pumpAndSettle();
    Finder row(String code) => find.byWidgetPredicate(
      (w) =>
          w.key == ValueKey<String>('add-$code') ||
          w.key == ValueKey<String>('soon-$code'),
    );
    expect(row('te'), findsOneWidget);
    expect(row('ta'), findsNothing);
  });

  testWidgets('a chosen language this build does not have follows the phone', (
    tester,
  ) async {
    usePhone(tester);
    tester.platformDispatcher.localesTestValue = const <Locale>[
      Locale('hi', 'IN'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final settings = SettingsNotifier(
      spokenLanguages: const <String>['en'],
      learningChosen: true,
      appLocale: const Locale('fr'),
    );
    await pumpApp(tester, state: AppState.test(settings: settings));
    final hindi = lookupAppLocalizations(const Locale('hi'));
    expect(find.text(hindi.navSettings), findsWidgets);
  });

  test("reminders and the widget read the phone's whole language list", () {
    const phone = <Locale>[Locale('de', 'DE'), Locale('hi', 'IN')];
    final hindi = lookupAppLocalizations(const Locale('hi'));
    for (final chosen in <Locale?>[null, const Locale('fr')]) {
      final locale = interfaceLocale(chosen, phone);
      expect(reminderWordsFor(locale).title, hindi.reminderNotificationTitle);
      expect(homeWidgetTextsFor(locale).start, hindi.homeWidgetStart);
    }
    expect(interfaceLocale(const Locale('ta'), phone), const Locale('ta'));
  });
}
