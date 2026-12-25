import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app.dart';
import 'package:fluenough/app/app_scope.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/memory_progress.dart';
import 'package:fluenough/app/repository_decks.dart';
import 'package:fluenough/app/routes.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/features/languages/language_skills_sheet.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/languages/skill_widgets.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/theme.dart';

/// Shared helpers for widget tests. Import from any test directory:
/// `import '../support/harness.dart';` (adjust the depth).

/// The height of Android's three-button navigation bar, in logical pixels.
const double navBarHeight = 48;

/// The design's phone: 390 × 844 logical pixels at 3×. Resets after the test.
///
/// [navBar] gives it Android's three-button navigation bar: 48 logical pixels
/// at the bottom that the app draws under and must keep its content clear of
/// (#489). Gesture navigation leaves far less, so it hides the same bug.
void usePhone(
  WidgetTester tester, {
  double textScale = 1.0,
  bool navBar = false,
}) {
  tester.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  if (navBar) {
    const bar = FakeViewPadding(bottom: navBarHeight * 3);
    tester.view
      ..padding = bar
      ..viewPadding = bar;
  }
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps the whole app on [state] (default: `AppState.test()`, the real
/// bundled decks, no voices, a fixed clock) and waits for the catalog.
Future<AppState> pumpApp(WidgetTester tester, {AppState? state}) async {
  final s = state ?? AppState.test();
  // A fresh tree: a test that draws more than one app keeps no state of
  // the one before.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(FluenoughApp(state: s));
  await tester.pumpAndSettle();
  return s;
}

/// Pumps [child] as a screen of its own, with the app's theme, strings and
/// routes, on [state] (loaded first). For testing one page or widget.
Future<AppState> pumpScreen(
  WidgetTester tester,
  Widget child, {
  AppState? state,
  ThemeMode themeMode = ThemeMode.light,
  bool settle = true,
}) async {
  final s = state ?? AppState.test();
  // A state a test loaded outside the test body (a setUp) is not awaited
  // again: awaiting a future the real zone finished from inside the test's
  // fake-async zone leaves the next pump waiting for ever (the pump never
  // returns and the test times out).
  if (s.status == CatalogStatus.loading) await s.load();
  // A fresh tree: a test that draws more than one screen keeps no state of
  // the one before.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    AppScope(
      state: s,
      child: MaterialApp(
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        builder: capTextScale,
        home: child,
      ),
    ),
  );
  // A screen that waits on a spinner never settles: [settle] false draws one
  // frame and leaves the rest to the test.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return s;
}

/// How far [text]'s first line of glyphs starts from the start edge of the
/// [width]-wide screen: from the left in left-to-right text, from the right
/// in right-to-left. Measures the glyphs, not the text's box, which a
/// stretched column makes as wide as the column whatever the alignment.
/// Spaces are left out: a line's trailing space hangs past its edge.
double textStart(WidgetTester tester, Finder text, {double width = 390}) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final plain = paragraph.text.toPlainText();
  // The first line's band, from the runs; then its words, which leave the
  // spaces out and keep a script's clusters whole.
  final runs = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: plain.length),
  );
  final band = runs.reduce((a, b) => a.top <= b.top ? a : b);
  final line = <TextBox>[
    for (final word in RegExp(r'\S+').allMatches(plain))
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ))
        if ((box.top + box.bottom) / 2 < band.bottom) box,
  ];
  final origin = paragraph.localToGlobal(Offset.zero).dx;
  final edge = paragraph.textDirection == TextDirection.rtl
      ? width -
            origin -
            line.map((b) => b.right).reduce((a, b) => a > b ? a : b)
      : origin + line.map((b) => b.left).reduce((a, b) => a < b ? a : b);
  // Glyph boxes land on fractions of a pixel.
  return edge.roundToDouble();
}

/// The interface strings, for asserting on tokens rather than English.
AppLocalizations l10nOf(WidgetTester tester, [Finder? under]) =>
    AppLocalizations.of(tester.element(under ?? find.byType(Scaffold).first))!;

/// The repository's decks, except that the first listing fails: a catalog
/// that fails to load, then loads on "Try again" (`AppState.reload`).
class FailOnceDeckSource implements DeckSource {
  final DeckSource _decks = RepositoryDeckSource();
  bool _failed = false;

  @override
  Future<List<String>> list() async {
    if (!_failed) {
      _failed = true;
      throw StateError('no manifest');
    }
    return _decks.list();
  }

  @override
  Future<String> read(String path) => _decks.read(path);
}

/// The state [build] makes, with the first [count] words of each of
/// [languages]'s next lesson taught three days ago, so that they are due:
/// new words come in lessons (ADR-0024), so a fresh learner has nothing to
/// review. [build] is called twice, the first time to find the words.
Future<AppState> withReviewsDue(
  AppState Function(MemoryProgress progress) build,
  List<String> languages, {
  int count = 4,
}) async {
  final base = build(MemoryProgress());
  await base.load();
  final progress = MemoryProgress();
  for (final code in languages) {
    for (final card in base.untaughtCards(code).take(count)) {
      progress.record(
        deckId: card.deckId,
        cardId: card.id,
        mode: DrillMode.recognition,
        grade: 4,
        now: base.now().subtract(const Duration(days: 3)),
      );
    }
  }
  return build(progress);
}

/// The state [build] makes, with the first [count] words of [deckId], or
/// all of them, taught in [mode] three days ago, so that they are due and
/// their other skills can be drilled on the deck's screen (ADR-0024).
/// [build] is called twice, the first time to find the words.
Future<AppState> withDeckTaught(
  AppState Function(MemoryProgress progress) build,
  String deckId, {
  int? count,
  DrillMode mode = DrillMode.recognition,
}) async {
  final base = build(MemoryProgress());
  await base.load();
  final cards = base.deckById(deckId)!.cards;
  final progress = MemoryProgress();
  for (final card in cards.take(count ?? cards.length)) {
    progress.record(
      deckId: card.deckId,
      cardId: card.id,
      mode: mode,
      grade: 4,
      now: base.now().subtract(const Duration(days: 3)),
    );
  }
  return build(progress);
}

/// Adds [name] (language [code]) on the first launch's list of languages as
/// one the learner already knows: Add a language, the search, the row, then
/// the skills sheet, whose pills start at Learn, tapped on to Hear and Speak
/// and, where it [reads], to Read for its first script ([reads] false takes
/// every script to Leave).
Future<void> knowLanguage(
  WidgetTester tester,
  String code,
  String name, {
  bool reads = true,
}) async {
  final add = find.byKey(const ValueKey<String>('onboarding-add-language'));
  await scrollListTo(tester, add);
  await tester.ensureVisible(add);
  await tester.pumpAndSettle();
  await tester.tap(add);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey<String>('languages-add-search')),
    name,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey<String>('add-$code')));
  await tester.pumpAndSettle();
  Future<void> tapTo(Finder pill, Set<SkillMark> marks) async {
    for (var i = 0; i < 4; i++) {
      if (marks.contains(tester.widget<SkillBadge>(pill).mark)) return;
      await tester.ensureVisible(pill);
      await tester.pumpAndSettle();
      await tester.tap(pill);
      await tester.pumpAndSettle();
    }
  }

  await tapTo(
    find.byKey(const ValueKey<String>('skill-spoken')),
    const <SkillMark>{SkillMark.knowBoth},
  );
  final scripts = find
      .byWidgetPredicate(
        (w) => w is SkillBadge && w.key.toString().contains("'skill-script:"),
      )
      .evaluate()
      .map((e) => find.byKey(e.widget.key!))
      .toList();
  for (final (i, script) in scripts.indexed) {
    await tapTo(
      script,
      reads && i == 0
          ? const <SkillMark>{SkillMark.know, SkillMark.knowBoth}
          : const <SkillMark>{SkillMark.leave},
    );
  }
  await tester.tap(
    find.widgetWithText(
      FilledButton,
      AppLocalizations.of(tester.element(find.byType(Scaffold).first))!
          .languagesAddLanguage(name),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the first scrollable down until [finder] is built, if it ever
/// is: a note sits at the foot of the list.
Future<void> scrollToFind(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
}

/// Brings [finder] into the tree by scrolling the page's vertical list, if it
/// is not built yet: back to the top first, then down a step at a time. At a
/// large text size a list builds only the children near the screen, so a
/// button below its heading (the onboarding list's "Add a language") and a
/// row above the screen both need scrolling before they can be tapped.
Future<void> scrollListTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final list = find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;
  await tester.drag(list, const Offset(0, 4000));
  await tester.pumpAndSettle();
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(list, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
}

/// A drill card's target [text], drawn whole and never given breaks.
Finder findTarget(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && widget.data == text,
  description: 'target "$text"',
);

/// Taps stop [stop], counted from 0, on the track of the skill [key], which
/// has [stops]: 5 for a language learned, 4 for one only known.
Future<void> tapStop(
  WidgetTester tester,
  String key,
  int stop, {
  required int stops,
}) async {
  final track = find.byKey(ValueKey<String>('slider-$key'));
  await tester.ensureVisible(track);
  await tester.pumpAndSettle();
  final rect = tester.getRect(track);
  await tester.tapAt(
    Offset(rect.left + rect.width * (stop + 0.5) / stops, rect.center.dy),
  );
  await tester.pumpAndSettle();
}

/// The setup's pills for [view] over the screen, opened as the first launch
/// opens them, saving what is confirmed.
Future<void> openSetupPills(
  WidgetTester tester,
  AppState state,
  LanguageView view, {
  bool draft = false,
  Map<String, LanguageSkills> others = const <String, LanguageSkills>{},
}) async {
  unawaited(
    showModalBottomSheet<bool>(
      context: tester.element(find.byType(Scaffold).first),
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LanguageSkillsSheet(
        view: view,
        draft: draft,
        others: others,
        initial: draft ? null : state.skillsOf(view.language),
        onSet: (skills) => state.applySkills(view.language, skills),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the setup sheet's button [label], scrolled to first.
Future<void> confirmSetupPills(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
