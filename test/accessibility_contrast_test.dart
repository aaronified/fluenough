// Split out of accessibility_test.dart so that CI can spread it over its shards;
// the tests and their names are unchanged. This file holds: the first launch meets contrast in every colour, standard and high contrast, light and dark.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/features/onboarding/tour_step.dart';

import 'support/harness.dart';
import 'support/accessibility_shared.dart';
import 'support/picker.dart';

void main() {
  testWidgets('the first launch meets contrast in every colour, standard and '
      'high contrast, light and dark', (tester) async {
    usePhone(tester);
    final semantics = tester.ensureSemantics();
    for (final seed in ThemeSeed.values) {
      for (final high in <bool>[false, true]) {
        for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
          rootBundle.clear();
          final settings = SettingsNotifier(
            seed: seed,
            highContrast: high,
            themeMode: mode,
          );
          final state = AppState.test(settings: settings);
          addTearDown(state.dispose);
          addTearDown(settings.dispose);
          await tester.pumpWidget(
            withLanguageList(FluenoughApp(key: UniqueKey(), state: state)),
          );
          await tester.pumpAndSettle();
          Future<void> next() async {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            await tester.tap(find.byKey(const ValueKey<String>('setup-next')));
            await tester.pumpAndSettle();
          }

          await tapShown(
            tester,
            find.byKey(const ValueKey<String>('setup-app-en')),
          );
          await tester.pumpAndSettle();
          // The app's language, the welcome, the tour's slides, the sound
          // check (#89), what explains lessons and the languages known.
          for (var i = 0; i < 5 + tourSlides.length; i++) {
            await next();
          }
          await tester.enterText(
            find.byKey(const ValueKey<String>('languages-add-search')),
            'Bengali',
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await tapShown(tester, find.byKey(const ValueKey<String>('add-bn')));
          await tester.pumpAndSettle();
          await next(); // what to learn
          await next(); // the summary, and Start
        }
      }
    }
    semantics.dispose();
  });
}
