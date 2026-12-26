// One language bar over the tabs (owner, 2026-12-26: "The top bar need not
// get swiped when the tabs are changing (except when reaching settings)."):
// it stays still while the pages move among Today, Decks, Words and
// Progress, and goes with Progress as Settings comes in.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/shell_tab.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/settings/settings_page.dart';
import 'package:fluenough/features/stats/stats_page.dart';
import 'package:fluenough/features/today/today_page.dart';
import 'package:fluenough/ui/widgets/language_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Future<AppState> _pumpShell(WidgetTester tester) {
  usePhone(tester, textScale: 1.4);
  // A status bar above the bar, as on a phone.
  tester.view
    ..padding = const FakeViewPadding(top: 40 * 3)
    ..viewPadding = const FakeViewPadding(top: 40 * 3);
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

final Finder _bar = find.byType(LanguageBar);

/// Holds [page] dragged [part] of its width to the left (to the right where
/// negative).
Future<TestGesture> _drag(WidgetTester tester, Type page, double part) async {
  final width = tester.getSize(find.byType(page)).width;
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(page)),
  );
  // Wins the drag, then moves the pages.
  await gesture.moveBy(Offset(-24 * part.sign, 0));
  await tester.pump();
  await gesture.moveBy(Offset(-width * part, 0));
  await tester.pump();
  return gesture;
}

Future<void> _release(WidgetTester tester, TestGesture gesture) async {
  await gesture.cancel();
  await tester.pumpAndSettle(const Duration(seconds: 2));
}

void main() {
  testWidgets('the one language bar stays still between the tabs that have '
      'it, and over the page keeps their room', (tester) async {
    final state = await _pumpShell(tester);
    expect(_bar, findsOneWidget);
    final rest = tester.getTopLeft(_bar);
    expect(rest, const Offset(0, 40));
    // The page's content starts under the bar.
    expect(
      tester
          .getTopLeft(
            find
                .descendant(
                  of: find.byType(TodayPage),
                  matching: find.byType(SingleChildScrollView),
                )
                .first,
          )
          .dy,
      greaterThanOrEqualTo(tester.getBottomLeft(_bar).dy),
    );

    // Half way from Today to Decks.
    var gesture = await _drag(tester, TodayPage, 0.5);
    expect(tester.getTopLeft(find.byType(DecksPage)).dx, greaterThan(0));
    expect(tester.getTopLeft(find.byType(TodayPage)).dx, lessThan(0));
    expect(_bar, findsOneWidget);
    expect(tester.getTopLeft(_bar), rest);
    await _release(tester, gesture);

    // Past Today, where the pages only stretch.
    gesture = await _drag(tester, TodayPage, -0.5);
    expect(tester.getTopLeft(find.byType(TodayPage)).dx, greaterThan(0));
    expect(tester.getTopLeft(_bar), rest);
    await _release(tester, gesture);

    // A tap on the bottom bar, three tabs on.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.insert_chart_outlined),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_bar, findsOneWidget);
    expect(tester.getTopLeft(_bar), rest);
    await tester.pumpAndSettle();
    expect(state.shellTab.value, ShellTab.progress);
    expect(_bar, findsOneWidget);
  });

  testWidgets('the bar goes with Progress as Settings comes in, and comes '
      'back with it', (tester) async {
    final state = await _pumpShell(tester);
    // The bar's words may go on to say that there is work to do.
    final said = find.bySemanticsLabel(
      RegExp(
        RegExp.escape(l10nOf(tester).languageBarLabel('Hindustani', 1, 2)),
      ),
    );
    state.shellTab.value = ShellTab.progress;
    await tester.pumpAndSettle();
    expect(said, findsOneWidget);

    var gesture = await _drag(tester, StatsPage, 0.5);
    final page = tester.getTopLeft(find.byType(StatsPage)).dx;
    expect(page, lessThan(0));
    expect(tester.getTopLeft(_bar).dx, closeTo(page, 0.5));
    await _release(tester, gesture);
    expect(tester.getTopLeft(_bar).dx, 0);

    state.shellTab.value = ShellTab.settings;
    await tester.pumpAndSettle();
    expect(_bar, findsNothing);
    expect(said, findsNothing);

    // Half way back, it is half way in.
    gesture = await _drag(tester, SettingsPage, -0.5);
    expect(_bar, findsOneWidget);
    expect(
      tester.getTopLeft(_bar).dx,
      closeTo(tester.getTopLeft(find.byType(StatsPage)).dx, 0.5),
    );
    await _release(tester, gesture);
  });

  testWidgets('the one bar draws the line of the page on screen, once that '
      'page has scrolled under it', (tester) async {
    final state = await _pumpShell(tester);
    bool under() => tester.widget<LanguageBar>(_bar).scrolledUnder;
    expect(under(), isFalse);
    state.shellTab.value = ShellTab.decks;
    await tester.pumpAndSettle();
    await tester.drag(find.byType(DecksPage), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(under(), isTrue);
    state.shellTab.value = ShellTab.today;
    await tester.pumpAndSettle();
    expect(under(), isFalse);
    state.shellTab.value = ShellTab.decks;
    await tester.pumpAndSettle();
    expect(under(), isTrue);
  });
}
