// The drill card's band (owner, 2026-12-26: "I will go with A. Looks
// cleaner.") and the chevrons pinned beside the answer banner (owner,
// 2026-12-26: "Can we make the chevrons sync up with the positioning and size
// of the central band?").
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/features/drill/drill_page.dart';
import 'package:fluenough/features/drill/drill_preset.dart';
import 'package:fluenough/ui/skill_visuals.dart';
import 'package:fluenough/ui/widgets/drill_frame.dart';
import 'package:fluenough/ui/widgets/feedback_banner.dart';

import 'support/harness.dart';

/// [text] on the band.
Finder _onBand(Finder text) =>
    find.descendant(of: find.byType(DrillBand), matching: text);

/// The box of the chevron that says [label].
Rect _chevron(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.byTooltip(label), matching: find.byType(Material))
      .first,
);

/// A frame whose answer is in, its chevrons staying, with [feedback] and
/// [actions] in its foot.
Widget _answered({Widget? feedback, List<Widget> actions = const <Widget>[]}) =>
    DrillFrame(
      skill: Skill.recognition,
      deckName: 'Home',
      position: 2,
      total: 3,
      going: DrillGoing(onNext: () {}, onBack: () {}, pinned: true),
      card: const <Widget>[Text('la casa')],
      feedback: feedback,
      actions: actions,
    );

const FeedbackBanner _banner = FeedbackBanner(
  kind: FeedbackKind.wrong,
  title: 'Not quite',
  detail: 'The answer is the house, with the article that goes with it.',
);

void main() {
  testWidgets('the band of a drill card names its skill and its deck', (
    tester,
  ) async {
    usePhone(tester);
    final state = AppState.test(tts: FixedTtsEngine(<String>{'es'}));
    await pumpScreen(
      tester,
      DrillPage(
        request: DrillRequest.deck('es-en-core-100', skill: Skill.recognition),
        preset: const DrillPreset(target: 'la casa'),
      ),
      state: state,
    );
    final l10n = l10nOf(tester);
    final deck = state.deckById('es-en-core-100')!.deck.name;
    expect(_onBand(find.text(l10n.skillRecognition)), findsOneWidget);
    expect(_onBand(find.text(deck)), findsOneWidget);
    expect(_onBand(find.byIcon(Skill.recognition.icon)), findsOneWidget);
    // The band is the top of the card.
    final card = tester.getRect(find.byType(DrillCard));
    expect(tester.getRect(find.byType(DrillBand)).top, card.top);
    expect(tester.getRect(find.byType(DrillBand)).width, card.width);
  });

  testWidgets('a card taught says what is new, and a screen reader still '
      'hears the skill', (tester) async {
    usePhone(tester);
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      const DrillFrame(
        skill: Skill.recognition,
        bandLabel: 'New word',
        deckName: 'Home',
        position: 1,
        total: 3,
        card: <Widget>[Text('la casa')],
      ),
    );
    final l10n = l10nOf(tester);
    expect(_onBand(find.text('New word')), findsOneWidget);
    expect(_onBand(find.text(l10n.skillRecognition)), findsNothing);
    final heard = l10n.shellPillLabel('New word', l10n.skillRecognition);
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(heard))), findsOneWidget);
    handle.dispose();
  });

  testWidgets('with the keyboard open the band is slim, and keeps the skill '
      'and the deck', (tester) async {
    usePhone(tester);
    final state = AppState.test();
    await pumpScreen(
      tester,
      DrillPage(
        request: DrillRequest.untaught(
          'te-en-first-words',
          skill: Skill.production,
        ),
        preset: const DrillPreset(target: 'నమస్కారం'),
      ),
      state: state,
    );
    final l10n = l10nOf(tester);
    final deck = state.deckById('te-en-first-words')!.deck.name;
    final tall = tester.getRect(find.byType(DrillBand)).height;

    await tester.enterText(find.byType(TextField), 'nama');
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(DrillBand)).height, lessThan(tall));
    // One line of text, the skill and then the deck.
    expect(_onBand(find.textContaining(l10n.skillProduction)), findsOneWidget);
    expect(_onBand(find.textContaining(deck)), findsOneWidget);
    // The words typed are still there.
    expect(
      find.descendant(of: find.byType(TextField), matching: find.text('nama')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final scale in <double>[1.0, 1.4]) {
    testWidgets('the pinned chevrons are as tall as the answer banner at '
        '${scale}x', (tester) async {
      usePhone(tester, textScale: scale);
      await pumpScreen(tester, _answered(feedback: _banner));
      final l10n = l10nOf(tester);
      final banner = tester.getRect(find.byType(FeedbackBanner));
      for (final label in <String>[
        l10n.drillPreviousCard,
        l10n.drillNextCard,
      ]) {
        final chevron = _chevron(tester, label);
        expect(chevron.top, moreOrLessEquals(banner.top), reason: label);
        expect(chevron.bottom, moreOrLessEquals(banner.bottom), reason: label);
        expect(chevron.width, 48, reason: label);
        expect(chevron.overlaps(banner), isFalse, reason: label);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the chevrons stay where they are while the card is swiped', (
    tester,
  ) async {
    usePhone(tester);
    await pumpScreen(tester, _answered(feedback: _banner));
    final l10n = l10nOf(tester);
    final next = _chevron(tester, l10n.drillNextCard);
    final card = tester.getRect(find.byType(DrillCard));
    final banner = tester.getRect(find.byType(FeedbackBanner));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(DrillCard)),
    );
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();

    expect(tester.getRect(find.byType(DrillCard)).left, lessThan(card.left));
    expect(
      tester.getRect(find.byType(FeedbackBanner)).left,
      lessThan(banner.left),
    );
    expect(_chevron(tester, l10n.drillNextCard), next);
    await gesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('a lone next chevron has its own node for a screen reader', (
    tester,
  ) async {
    usePhone(tester);
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      DrillFrame(
        skill: Skill.recognition,
        deckName: 'Home',
        position: 1,
        total: 3,
        going: DrillGoing(onNext: () {}, pinned: true),
        card: const <Widget>[Text('la casa')],
        feedback: _banner,
      ),
    );
    final l10n = l10nOf(tester);
    final node = tester.getSemantics(find.byTooltip(l10n.drillNextCard));
    expect(node.rect.width, 48);
    handle.dispose();
  });

  testWidgets('with buttons and no banner the chevrons match the buttons', (
    tester,
  ) async {
    usePhone(tester);
    await pumpScreen(
      tester,
      _answered(
        actions: <Widget>[
          FilledButton(onPressed: () {}, child: const Text('One')),
          FilledButton(onPressed: () {}, child: const Text('Two')),
        ],
      ),
    );
    final l10n = l10nOf(tester);
    final buttons = find.byType(FilledButton);
    final chevron = _chevron(tester, l10n.drillNextCard);
    expect(chevron.top, moreOrLessEquals(tester.getRect(buttons.first).top));
    expect(
      chevron.bottom,
      moreOrLessEquals(tester.getRect(buttons.last).bottom),
    );
  });
}
